-- Banderín Social · Centro de notificaciones y menciones (app 1.3 build 8).
-- Ejecutar UNA vez en Supabase → SQL Editor. Se puede repetir sin romper nada.
-- 1) Menciones en vueltas: un jugador de la tarjeta puede llevar la cuenta de otra persona ("u").
--    La guarda solo deja mencionar a quien puede ver tu perfil y no te tiene bloqueado.
-- 2) social_notificaciones(): junta lo que te interesa (comentarios, me gusta, menciones, seguidores,
--    solicitudes y vueltas nuevas de quien sigues) sin tabla nueva: todo sale de lo que ya existe.
-- 3) social_notificaciones_vistas(): marca la hora hasta la que las has visto (para el número rojo).

alter table public.social_perfiles add column if not exists notif_vistas timestamptz;

-- ───────── Menciones: limpiar cuentas que no se pueden mencionar ─────────
create or replace function public.social_juego_guard() returns trigger language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); lim jsonb := '[]'::jsonb; x jsonb; u uuid;
begin
  if not social_priv.social_en_partida(new.partida, yo) then raise exception 'no permitido'; end if;
  if tg_op = 'UPDATE' then new.partida := old.partida; new.creado := old.creado; end if;
  new.actualizado := now();
  if jsonb_array_length(new.campo -> 'par') <> 18 or jsonb_array_length(new.campo -> 'si') <> 18 then raise exception 'campo'; end if;
  for x in select * from jsonb_array_elements(new.jugadores) loop
    begin u := nullif(x ->> 'u', '')::uuid; exception when others then u := null; end;
    if u is not null and u <> yo and not social_priv.social_en_partida(new.partida, u)
       and (social_priv.social_bloqueo(yo, u) or not social_priv.social_ve_perfil(u, yo)
            or not exists (select 1 from social_perfiles where user_id = u)) then
      x := x - 'u';
    end if;
    lim := lim || jsonb_build_array(x);
  end loop;
  new.jugadores := lim;
  return new;
end $$;

-- Quien sale mencionado ve la vuelta aunque no esté apuntado a la partida.
create or replace function social_priv.social_mencionado(pid uuid, u uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select u is not null and exists (select 1 from social_juegos j, jsonb_array_elements(j.jugadores) x
                                   where j.partida = pid and x ->> 'u' = u::text);
$$;
revoke execute on function social_priv.social_mencionado(uuid, uuid) from public, anon, authenticated;

-- ───────── Centro de notificaciones ─────────
drop function if exists public.social_notificaciones(int);
create function public.social_notificaciones(cuantos int default 60)
returns table (tipo text, quien uuid, partida uuid, campo text, texto text, cuando timestamptz)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id, (select usuario from social_perfiles where user_id = auth.uid()) as usuario),
  todo as (
    -- Comentarios en mis partidas
    select 'comentario'::text as tipo, c.autor, c.partida, p.campo, left(c.texto, 140) as texto, c.creado
      from social_comentarios c join social_partidas p on p.id = c.partida, yo
     where p.autor = yo.id and c.autor <> yo.id
    union all
    -- Me mencionan en un comentario (@usuario)
    select 'mencion_comentario', c.autor, c.partida, p.campo, left(c.texto, 140), c.creado
      from social_comentarios c join social_partidas p on p.id = c.partida, yo
     where yo.usuario is not null and c.autor <> yo.id and p.autor <> yo.id
       and c.texto ~* ('(^|[^a-z0-9._])@' || regexp_replace(yo.usuario, '([.])', '\\\1', 'g') || '($|[^a-z0-9._])')
       and social_priv.social_ve_partida(c.partida)
    union all
    -- Me gusta en mis partidas
    select 'me_gusta', g.usuario, g.partida, p.campo, null, g.creado
      from social_me_gusta g join social_partidas p on p.id = g.partida, yo
     where p.autor = yo.id and g.usuario <> yo.id
    union all
    -- Me mencionan en la tarjeta de una vuelta
    select 'mencion', p.autor, p.id, p.campo, j.resultado, j.creado
      from social_juegos j join social_partidas p on p.id = j.partida, yo
     where p.autor <> yo.id and social_priv.social_mencionado(p.id, yo.id)
    union all
    -- Me siguen o lo piden
    select case when s.estado = 'pendiente' then 'seguir_pide' else 'seguir' end, s.seguidor, null::uuid, null, null, s.creado
      from social_seguir s, yo where s.seguido = yo.id
    union all
    -- Quieren unirse a mi partida
    select 'solicitud', s.jugador, s.partida, p.campo, s.mensaje, s.creado
      from social_solicitudes s join social_partidas p on p.id = s.partida, yo
     where p.autor = yo.id and s.estado = 'pendiente'
    union all
    -- Me han aceptado en una partida
    select 'aceptada', p.autor, p.id, p.campo, null, s.creado
      from social_solicitudes s join social_partidas p on p.id = s.partida, yo
     where s.jugador = yo.id and s.estado = 'aceptada'
    union all
    -- Vueltas nuevas de gente que sigo
    select 'vuelta', p.autor, p.id, p.campo, j.resultado, j.actualizado
      from social_juegos j join social_partidas p on p.id = j.partida, yo
     where j.terminada and not p.oculta and p.autor <> yo.id
       and j.actualizado > now() - interval '30 days'
       and social_priv.social_sigue(yo.id, p.autor) and social_priv.social_ve_partida(p.id)
       and not social_priv.social_mencionado(p.id, yo.id)
  )
  select t.tipo, t.autor, t.partida, t.campo, t.texto, t.creado from todo t, yo
   where yo.id is not null and t.autor is not null and not social_priv.social_bloqueo(yo.id, t.autor)
   order by t.creado desc
   limit least(greatest(cuantos, 1), 100);
$$;
revoke execute on function public.social_notificaciones(int) from public, anon;
grant execute on function public.social_notificaciones(int) to authenticated;

create or replace function public.social_notificaciones_vistas() returns void
language sql security definer set search_path = public as $$
  update social_perfiles set notif_vistas = now() where user_id = auth.uid();
$$;
revoke execute on function public.social_notificaciones_vistas() from public, anon;
grant execute on function public.social_notificaciones_vistas() to authenticated;

create or replace function public.social_notificaciones_hora() returns timestamptz
language sql stable security definer set search_path = public as $$
  select notif_vistas from social_perfiles where user_id = auth.uid();
$$;
revoke execute on function public.social_notificaciones_hora() from public, anon;
grant execute on function public.social_notificaciones_hora() to authenticated;

-- ───────── Avisos al móvil: comentarios y menciones ─────────
create or replace function public.social_comentario_aviso() returns trigger language plpgsql security definer set search_path = public as $$
declare a uuid := social_priv.social_autor(new.partida); m text;
begin
  perform social_priv.social_avisar(a, 'comentario', new.autor, new.partida);
  for m in select distinct lower(x[1]) from regexp_matches(new.texto, '@([A-Za-z0-9._]{2,30})', 'g') as x loop
    perform social_priv.social_avisar((select user_id from social_perfiles where lower(usuario) = m and user_id <> a), 'mencion', new.autor, new.partida);
  end loop;
  return null;
end $$;
drop trigger if exists social_comentario_aviso on public.social_comentarios;
create trigger social_comentario_aviso after insert on public.social_comentarios for each row execute function public.social_comentario_aviso();

create or replace function public.social_mencion_aviso() returns trigger language plpgsql security definer set search_path = public as $$
declare x jsonb; u uuid;
begin
  for x in select * from jsonb_array_elements(new.jugadores) loop
    begin u := nullif(x ->> 'u', '')::uuid; exception when others then u := null; end;
    if u is not null and (tg_op = 'INSERT' or not exists (select 1 from jsonb_array_elements(old.jugadores) o where o ->> 'u' = u::text)) then
      perform social_priv.social_avisar(u, 'mencion', auth.uid(), new.partida);
    end if;
  end loop;
  return null;
end $$;
drop trigger if exists social_mencion_aviso on public.social_juegos;
create trigger social_mencion_aviso after insert or update of jugadores on public.social_juegos for each row execute function public.social_mencion_aviso();

-- DESHACER: drop function public.social_notificaciones(int), public.social_notificaciones_vistas(), public.social_notificaciones_hora();
--           drop trigger social_comentario_aviso on public.social_comentarios; drop trigger social_mencion_aviso on public.social_juegos;
--           y volver a ejecutar social_juego_guard de migracion-2026-11-29-juego.sql.
