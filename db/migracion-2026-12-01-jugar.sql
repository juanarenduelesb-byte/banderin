-- Banderín Social · «Jugar ahora» y partidas solo para ti.
-- oculta = true: la partida solo la ven quien la organiza y quien juega en ella (no sale en el feed,
-- ni en el escaparate, ni avisa a nadie). Al terminar el juego se elige: publicar u ocultar.
-- El feed trae el marcador de cada partida jugada para pintar la tarjeta con los resultados.
-- Sonido: el normal de iOS para todos mientras se buscan sonidos mejores.

alter table public.social_partidas add column if not exists oculta boolean not null default false;
grant select (oculta), insert (oculta, cerrada), update (oculta) on public.social_partidas to authenticated;

alter table public.social_perfiles alter column sonido set default 'default';
update public.social_perfiles set sonido = 'default' where sonido <> 'default';

create or replace function social_priv.social_ve_partida(pid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_partidas p where p.id = pid and (p.autor = auth.uid() or social_priv.social_en_partida(pid, auth.uid())
                 or (not p.oculta and social_priv.social_ve_perfil(auth.uid(), p.autor) and (not p.solo_amigos or social_priv.social_amigos(auth.uid(), p.autor)))));
$$;
drop policy if exists "partidas: ver" on public.social_partidas;
create policy "partidas: ver" on public.social_partidas for select to authenticated
  using (autor = (select auth.uid()) or (not social_priv.social_bloqueo((select auth.uid()), autor)
         and (social_priv.social_en_partida(id, (select auth.uid()))
              or (not oculta and social_priv.social_ve_perfil((select auth.uid()), autor) and (not solo_amigos or social_priv.social_amigos((select auth.uid()), autor))))));

create or replace function public.social_escaparate()
returns table (campo text, provincia text, fecha date, hora time, tipo text, torneo text, plazas smallint, libres int, hcp_min numeric, hcp_max numeric, precio smallint)
language sql stable security definer set search_path = public as $$
  select p.campo, p.provincia, p.fecha, p.hora, p.tipo, p.torneo, p.plazas,
         greatest(0, p.plazas - (select count(*) from social_solicitudes s where s.partida = p.id and s.estado = 'aceptada'))::int,
         p.hcp_min, p.hcp_max, p.precio
  from social_partidas p
  where p.fecha >= current_date and not p.solo_amigos and not p.cerrada and not p.oculta and not social_priv.social_privado(p.autor)
  order by p.fecha, p.hora nulls last limit 12;
$$;
grant execute on function public.social_escaparate() to anon, authenticated;

-- Marcador: [{"n": nombre, "g": golpes, "h": hoyos jugados}] en el orden del juego.
create or replace function social_priv.social_marcador(pid uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('n', x ->> 'n',
           'g', (select coalesce(sum(g.golpes), 0) from social_golpes g where g.partida = pid and g.jugador = (o - 1)),
           'h', (select count(*) from social_golpes g where g.partida = pid and g.jugador = (o - 1))) order by o), '[]'::jsonb)
  from social_juegos j, jsonb_array_elements(j.jugadores) with ordinality as e(x, o)
  where j.partida = pid;
$$;
revoke execute on function social_priv.social_marcador(uuid) from public, anon, authenticated;

drop function if exists public.social_feed(text, timestamptz, int);
create function public.social_feed(modo text default 'siguiendo', antes timestamptz default null, cuantos int default 30)
returns table (partida uuid, autor uuid, tipo text, campo text, provincia text, fecha date, hora time, torneo text, plazas smallint,
               libres int, precio smallint, nota text, modalidad text, resultado text, cuando timestamptz,
               likes int, comentarios int, me_gusta boolean, marcador jsonb)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id, (select provincia from social_perfiles where user_id = auth.uid()) as prov),
  base as (
    select p.*, j.terminada, j.modalidad as jm, j.resultado as jr, j.actualizado as ja
    from social_partidas p left join social_juegos j on j.partida = p.id, yo
    where yo.id is not null and not p.oculta and social_priv.social_ve_partida(p.id)
      and ((j.terminada) or (p.fecha >= current_date and not p.cerrada))
      and (modo <> 'siguiendo' or p.autor = yo.id or social_priv.social_sigue(yo.id, p.autor)
           or exists (select 1 from social_solicitudes s where s.partida = p.id and s.estado = 'aceptada' and social_priv.social_sigue(yo.id, s.jugador)))
  )
  select b.id, b.autor, case when b.terminada then 'jugada' else 'abierta' end, b.campo, b.provincia, b.fecha, b.hora, b.torneo, b.plazas,
         greatest(0, b.plazas - (select count(*) from social_solicitudes s where s.partida = b.id and s.estado = 'aceptada'))::int,
         b.precio, b.nota, b.jm, b.jr,
         coalesce(case when b.terminada then b.ja end, b.creado) as cuando,
         (select count(*) from social_me_gusta g where g.partida = b.id)::int,
         (select count(*) from social_comentarios c where c.partida = b.id and not social_priv.social_bloqueo((select id from yo), c.autor))::int,
         exists (select 1 from social_me_gusta g where g.partida = b.id and g.usuario = (select id from yo)),
         case when b.terminada then social_priv.social_marcador(b.id) end
  from base b, yo
  where antes is null or coalesce(case when b.terminada then b.ja end, b.creado) < antes
  order by (modo = 'para_ti' and b.provincia is not distinct from yo.prov) desc, cuando desc
  limit least(greatest(cuantos, 1), 50);
$$;
revoke execute on function public.social_feed(text, timestamptz, int) from public, anon;
grant execute on function public.social_feed(text, timestamptz, int) to authenticated;

-- Avisos: una partida oculta no avisa a nadie al crearse.
-- Al publicarla después de jugar, se avisa a quien te sigue con el resultado.
create or replace function public.social_publicada_trg() returns trigger language plpgsql security definer set search_path = public as $$
declare r text;
begin
  if old.oculta and not new.oculta then
    select resultado into r from social_juegos where partida = new.id and terminada;
    if r is not null then
      perform social_priv.social_push(array(select seguidor from social_seguir where seguido = new.autor and estado = 'aceptado'),
        'seguidos', new.autor, social_priv.social_nombre(new.autor) || ' ha jugado en ' || new.campo, r, 'partida', new.id::text, 'jug:' || new.id, 0);
    end if;
  end if;
  return new;
exception when others then return new;
end $$;
revoke execute on function public.social_publicada_trg() from public, anon, authenticated;
drop trigger if exists social_publicada_trg on public.social_partidas;
create trigger social_publicada_trg after update of oculta on public.social_partidas for each row execute function public.social_publicada_trg();

-- Las partidas ocultas no avisan al crearse.
create or replace function public.social_push_trg() returns trigger language plpgsql security definer set search_path = public as $$
declare pa social_partidas; quien text; donde text;
begin
  if tg_table_name = 'social_mensajes' then
    select * into pa from social_partidas where id = new.partida;
    perform social_priv.social_push(social_priv.social_jugadores(new.partida), 'mensaje', new.autor,
      coalesce(pa.torneo, pa.campo), social_priv.social_nombre(new.autor) || ': ' || new.texto,
      'partida', new.partida::text, 'chat:' || new.partida, 90);

  elsif tg_table_name = 'social_solicitudes' then
    select * into pa from social_partidas where id = new.partida;
    donde := coalesce(pa.torneo, pa.campo) || ' · ' || to_char(pa.fecha, 'DD/MM');
    if tg_op = 'INSERT' and new.estado = 'pendiente' then
      perform social_priv.social_push(array[pa.autor], 'solicitud', new.jugador, social_priv.social_nombre(new.jugador) || ' quiere jugar contigo',
        donde || coalesce(' · «' || left(new.mensaje, 80) || '»', ''), 'partida', new.partida::text, 'sol:' || new.partida || new.jugador, 0);
    elsif tg_op = 'UPDATE' and new.estado = 'aceptada' and old.estado <> 'aceptada' then
      perform social_priv.social_push(array[new.jugador], 'aceptada', pa.autor, '¡Estás dentro!',
        social_priv.social_nombre(pa.autor) || ' te ha aceptado en ' || donde || '.', 'partida', new.partida::text, 'acep:' || new.partida, 0);
    end if;

  elsif tg_table_name = 'social_seguir' then
    if tg_op = 'INSERT' then
      perform social_priv.social_push(array[new.seguido], 'seguidor', new.seguidor,
        case when new.estado = 'pendiente' then 'Solicitud para seguirte' else 'Nuevo seguidor' end,
        social_priv.social_nombre(new.seguidor) || case when new.estado = 'pendiente' then ' quiere seguirte.' else ' ha empezado a seguirte.' end,
        'perfil', new.seguidor::text, 'seg:' || new.seguidor, 86400);
    elsif new.estado = 'aceptado' and old.estado = 'pendiente' then
      perform social_priv.social_push(array[new.seguidor], 'seguidor', new.seguido, 'Solicitud aceptada',
        social_priv.social_nombre(new.seguido) || ' ha aceptado que le sigas.', 'perfil', new.seguido::text, 'segok:' || new.seguido, 86400);
    end if;

  elsif tg_table_name = 'social_me_gusta' then
    select * into pa from social_partidas where id = new.partida;
    perform social_priv.social_push(array[pa.autor], 'me_gusta', new.usuario, '❤️ ' || social_priv.social_nombre(new.usuario),
      'Le gusta tu partida en ' || coalesce(pa.torneo, pa.campo) || '.', 'partida', new.partida::text, 'lk:' || new.partida, 600);

  elsif tg_table_name = 'social_comentarios' then
    select * into pa from social_partidas where id = new.partida;
    perform social_priv.social_push(array[pa.autor], 'comentario', new.autor, social_priv.social_nombre(new.autor) || ' ha comentado',
      new.texto, 'partida', new.partida::text, 'cm:' || new.partida, 120);

  elsif tg_table_name = 'social_partidas' and tg_op = 'INSERT' and not new.oculta and not new.solo_amigos and not social_priv.social_privado(new.autor) then
    quien := social_priv.social_nombre(new.autor);
    donde := coalesce(new.torneo, new.campo) || ' · ' || to_char(new.fecha, 'DD/MM') || coalesce(' a las ' || to_char(new.hora, 'HH24:MI'), '');
    -- Quien le sigue
    perform social_priv.social_push(array(select seguidor from social_seguir where seguido = new.autor and estado = 'aceptado'),
      'seguidos', new.autor, quien || ' busca compañeros', donde, 'partida', new.id::text, 'pub:' || new.id, 0);
    -- Quien juega en ese club, o en esa provincia si lo ha elegido (sin repetir a los que ya lo han recibido)
    perform social_priv.social_push(array(
        select p.user_id from social_perfiles p
        where p.user_id <> new.autor and p.avisos_zona <> 'nada'
          and not social_priv.social_sigue(p.user_id, new.autor)
          and (new.campo = any(coalesce(p.campos, '{}')) or (p.avisos_zona = 'provincia' and p.provincia is not distinct from new.provincia and new.provincia is not null))
        limit 300),
      'cerca', new.autor, 'Partida nueva en ' || new.campo, quien || ' busca compañeros · ' || to_char(new.fecha, 'DD/MM') || coalesce(' a las ' || to_char(new.hora, 'HH24:MI'), '') ||
        case when new.precio = 0 then ' · sin coste' when new.precio is not null then ' · ' || new.precio || ' €' else '' end,
      'partida', new.id::text, 'pub:' || new.id, 0);
  end if;
  return new;
exception when others then
  raise warning 'social_push_trg: %', sqlerrm;
  return new;
end $$;
