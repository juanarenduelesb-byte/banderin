-- Banderín Social · Red social de golf: seguir, perfil privado, likes, comentarios y feed.
-- Ejecutar UNA vez en Supabase → SQL Editor, después de db/social.sql y de las migraciones del 29/11.
-- Se puede repetir sin romper nada. No borra datos: las amistades aceptadas pasan a seguimiento mutuo
-- y «solo amigos» sigue funcionando (ahora significa «gente que sigo y me sigue»).

-- ───────── Perfil privado ─────────
-- Público: cualquiera con cuenta te sigue al momento. Privado: hay que aceptar a cada seguidor,
-- y tus partidas y tus listas de seguidores solo las ve quien te sigue.
alter table public.social_perfiles add column if not exists privado boolean not null default false;
grant select (privado), insert (privado), update (privado) on public.social_perfiles to authenticated;

-- ───────── Seguir ─────────
create table if not exists public.social_seguir (
  seguidor uuid not null references auth.users (id) on delete cascade,
  seguido  uuid not null references auth.users (id) on delete cascade,
  estado   text not null default 'aceptado' check (estado in ('pendiente', 'aceptado')),
  creado   timestamptz not null default now(),
  primary key (seguidor, seguido),
  check (seguidor <> seguido)
);
create index if not exists social_seguir_seguido on public.social_seguir (seguido, estado);

create or replace function social_priv.social_sigue(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_seguir where seguidor = a and seguido = b and estado = 'aceptado');
$$;
create or replace function social_priv.social_privado(u uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select privado from social_perfiles where user_id = u), false);
$$;
-- ¿Puede «yo» ver el contenido de «u» (partidas, listas)? Siempre el suyo; si u es privado, solo sus seguidores.
create or replace function social_priv.social_ve_perfil(yo uuid, u uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select yo = u or (not social_priv.social_bloqueo(yo, u) and (not social_priv.social_privado(u) or social_priv.social_sigue(yo, u)));
$$;

-- «Amigos» = os seguís los dos (o una amistad antigua aceptada, para no romper la web mientras se actualiza).
create or replace function social_priv.social_amigos(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select (social_priv.social_sigue(a, b) and social_priv.social_sigue(b, a))
      or exists (select 1 from social_amistades where estado = 'aceptada' and ((de = a and para = b) or (de = b and para = a)));
$$;

-- Las amistades aceptadas pasan a seguimiento mutuo.
insert into public.social_seguir (seguidor, seguido, estado)
  select de, para, 'aceptado' from public.social_amistades where estado = 'aceptada'
  union select para, de, 'aceptado' from public.social_amistades where estado = 'aceptada'
on conflict do nothing;

create or replace function public.social_seguir_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.seguidor := auth.uid(); new.creado := now();
    if not social_priv.social_tiene_perfil(new.seguidor) then raise exception 'perfil: crea tu perfil primero'; end if;
    if not social_priv.social_tiene_perfil(new.seguido) or social_priv.social_bloqueo(new.seguidor, new.seguido) then raise exception 'no permitido'; end if;
    if (select count(*) from social_seguir where seguidor = new.seguidor and creado > now() - interval '1 day') >= 100 then raise exception 'limite'; end if;
    new.estado := case when social_priv.social_privado(new.seguido) then 'pendiente' else 'aceptado' end;
  else
    if new.seguidor <> old.seguidor or new.seguido <> old.seguido then raise exception 'no permitido'; end if;
    -- Solo quien es seguido acepta la solicitud.
    if new.estado <> old.estado and auth.uid() <> old.seguido then raise exception 'no permitido'; end if;
  end if;
  return new;
end $$;
drop trigger if exists social_seguir_guard on public.social_seguir;
create trigger social_seguir_guard before insert or update on public.social_seguir for each row execute function public.social_seguir_guard();

-- Al pasar a público, se aceptan las solicitudes pendientes.
create or replace function public.social_privado_cambio() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if old.privado and not new.privado then update social_seguir set estado = 'aceptado' where seguido = new.user_id and estado = 'pendiente'; end if;
  return new;
end $$;
drop trigger if exists social_privado_cambio on public.social_perfiles;
create trigger social_privado_cambio after update of privado on public.social_perfiles for each row execute function public.social_privado_cambio();

alter table public.social_seguir enable row level security;
revoke all on public.social_seguir from anon, authenticated;
grant select, insert (seguido), update (estado), delete on public.social_seguir to authenticated;
drop policy if exists "seguir: ver" on public.social_seguir;
create policy "seguir: ver" on public.social_seguir for select to authenticated
  using ((select auth.uid()) in (seguidor, seguido)
         or (estado = 'aceptado' and social_priv.social_ve_perfil((select auth.uid()), seguidor) and social_priv.social_ve_perfil((select auth.uid()), seguido)));
drop policy if exists "seguir: seguir" on public.social_seguir;
create policy "seguir: seguir" on public.social_seguir for insert to authenticated with check (seguidor = (select auth.uid()));
drop policy if exists "seguir: aceptar" on public.social_seguir;
create policy "seguir: aceptar" on public.social_seguir for update to authenticated
  using (seguido = (select auth.uid())) with check (seguido = (select auth.uid()) and estado = 'aceptado');
drop policy if exists "seguir: dejar" on public.social_seguir;
create policy "seguir: dejar" on public.social_seguir for delete to authenticated using ((select auth.uid()) in (seguidor, seguido));

-- ───────── Partidas: un perfil privado solo enseña sus partidas a sus seguidores ─────────
create or replace function social_priv.social_ve_partida(pid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_partidas p where p.id = pid and (p.autor = auth.uid() or social_priv.social_en_partida(pid, auth.uid())
                 or (social_priv.social_ve_perfil(auth.uid(), p.autor) and (not p.solo_amigos or social_priv.social_amigos(auth.uid(), p.autor)))));
$$;
drop policy if exists "partidas: ver" on public.social_partidas;
create policy "partidas: ver" on public.social_partidas for select to authenticated
  using (autor = (select auth.uid()) or (not social_priv.social_bloqueo((select auth.uid()), autor)
         and (social_priv.social_en_partida(id, (select auth.uid()))
              or (social_priv.social_ve_perfil((select auth.uid()), autor) and (not solo_amigos or social_priv.social_amigos((select auth.uid()), autor))))));

-- ───────── Me gusta ─────────
create table if not exists public.social_me_gusta (
  partida uuid not null references public.social_partidas (id) on delete cascade,
  usuario uuid not null default auth.uid() references auth.users (id) on delete cascade,
  creado  timestamptz not null default now(),
  primary key (partida, usuario)
);
alter table public.social_me_gusta enable row level security;
revoke all on public.social_me_gusta from anon, authenticated;
grant select, insert (partida), delete on public.social_me_gusta to authenticated;
drop policy if exists "me gusta: ver" on public.social_me_gusta;
create policy "me gusta: ver" on public.social_me_gusta for select to authenticated using (social_priv.social_ve_partida(partida));
drop policy if exists "me gusta: dar" on public.social_me_gusta;
create policy "me gusta: dar" on public.social_me_gusta for insert to authenticated
  with check (usuario = (select auth.uid()) and social_priv.social_ve_partida(partida));
drop policy if exists "me gusta: quitar" on public.social_me_gusta;
create policy "me gusta: quitar" on public.social_me_gusta for delete to authenticated using (usuario = (select auth.uid()));

-- ───────── Comentarios (públicos para quien ve la partida; el chat sigue siendo de los jugadores) ─────────
create table if not exists public.social_comentarios (
  id      bigint generated always as identity primary key,
  partida uuid not null references public.social_partidas (id) on delete cascade,
  autor   uuid not null default auth.uid() references auth.users (id) on delete cascade,
  texto   text not null check (char_length(btrim(texto)) between 1 and 400),
  creado  timestamptz not null default now()
);
create index if not exists social_comentarios_partida on public.social_comentarios (partida, id);
create or replace function public.social_comentario_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.autor := auth.uid(); new.creado := now(); new.texto := btrim(new.texto);
  if not social_priv.social_tiene_perfil(new.autor) then raise exception 'perfil: crea tu perfil primero'; end if;
  if not social_priv.social_ve_partida(new.partida) or social_priv.social_bloqueo(new.autor, social_priv.social_autor(new.partida)) then raise exception 'no permitido'; end if;
  if (select count(*) from social_comentarios where autor = new.autor and creado > now() - interval '1 hour') >= 40 then raise exception 'limite'; end if;
  return new;
end $$;
drop trigger if exists social_comentario_guard on public.social_comentarios;
create trigger social_comentario_guard before insert on public.social_comentarios for each row execute function public.social_comentario_guard();
alter table public.social_comentarios enable row level security;
revoke all on public.social_comentarios from anon, authenticated;
grant select, insert (partida, texto), delete on public.social_comentarios to authenticated;
drop policy if exists "comentarios: ver" on public.social_comentarios;
create policy "comentarios: ver" on public.social_comentarios for select to authenticated
  using (social_priv.social_ve_partida(partida) and not social_priv.social_bloqueo((select auth.uid()), autor));
drop policy if exists "comentarios: escribir" on public.social_comentarios;
create policy "comentarios: escribir" on public.social_comentarios for insert to authenticated with check (autor = (select auth.uid()));
-- Borra el suyo quien lo escribió, y cualquiera en su propia partida.
drop policy if exists "comentarios: borrar" on public.social_comentarios;
create policy "comentarios: borrar" on public.social_comentarios for delete to authenticated
  using (autor = (select auth.uid()) or social_priv.social_autor(partida) = (select auth.uid()));
alter table public.social_denuncias add column if not exists comentario bigint references public.social_comentarios (id) on delete set null;
grant insert (comentario) on public.social_denuncias to authenticated;

-- ───────── Al bloquear: también se deja de seguir en los dos sentidos ─────────
create or replace function public.social_bloqueo_limpia() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.quien <> auth.uid() then raise exception 'no permitido'; end if;
  delete from social_amistades where (de = new.quien and para = new.a_quien) or (de = new.a_quien and para = new.quien);
  delete from social_seguir where (seguidor = new.quien and seguido = new.a_quien) or (seguidor = new.a_quien and seguido = new.quien);
  delete from social_solicitudes s using social_partidas p where s.partida = p.id and
    ((p.autor = new.quien and s.jugador = new.a_quien) or (p.autor = new.a_quien and s.jugador = new.quien));
  return new;
end $$;

-- ───────── Cifras de un perfil (sin exponer listas de perfiles privados) ─────────
create or replace function public.social_cifras(u uuid) returns json
language sql stable security definer set search_path = public as $$
  select json_build_object(
    'seguidores', (select count(*) from social_seguir where seguido = u and estado = 'aceptado'),
    'siguiendo',  (select count(*) from social_seguir where seguidor = u and estado = 'aceptado'),
    'partidas',   (select count(*) from social_juegos j join social_partidas p on p.id = j.partida
                   where j.terminada and (p.autor = u or exists (select 1 from social_solicitudes s where s.partida = p.id and s.jugador = u and s.estado = 'aceptada'))),
    'yo_sigo',    (select estado from social_seguir where seguidor = auth.uid() and seguido = u),
    'me_sigue',   social_priv.social_sigue(u, auth.uid()),
    'privado',    social_priv.social_privado(u),
    've',         social_priv.social_ve_perfil(auth.uid(), u))
  where auth.uid() is not null and not social_priv.social_bloqueo(auth.uid(), u);
$$;
revoke execute on function public.social_cifras(uuid) from public, anon;
grant execute on function public.social_cifras(uuid) to authenticated;

-- ───────── Feed ─────────
-- modo «siguiendo»: lo de quien sigo (y lo mío). Modo «para_ti»: todo lo que puedo ver, primero mi provincia.
-- Cada fila es una partida: «abierta» (se puede uno apuntar) o «jugada» (con resultado del marcador).
create or replace function public.social_feed(modo text default 'siguiendo', antes timestamptz default null, cuantos int default 30)
returns table (partida uuid, autor uuid, tipo text, campo text, provincia text, fecha date, hora time, torneo text, plazas smallint,
               libres int, precio smallint, nota text, modalidad text, resultado text, cuando timestamptz,
               likes int, comentarios int, me_gusta boolean)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id, (select provincia from social_perfiles where user_id = auth.uid()) as prov),
  base as (
    select p.*, j.terminada, j.modalidad as jm, j.resultado as jr, j.actualizado as ja
    from social_partidas p left join social_juegos j on j.partida = p.id, yo
    where yo.id is not null and social_priv.social_ve_partida(p.id)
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
         exists (select 1 from social_me_gusta g where g.partida = b.id and g.usuario = (select id from yo))
  from base b, yo
  where antes is null or coalesce(case when b.terminada then b.ja end, b.creado) < antes
  order by (modo = 'para_ti' and b.provincia is not distinct from yo.prov) desc, cuando desc
  limit least(greatest(cuantos, 1), 50);
$$;
revoke execute on function public.social_feed(text, timestamptz, int) from public, anon;
grant execute on function public.social_feed(text, timestamptz, int) to authenticated;

-- ───────── Sugerencias: gente de tu provincia y gente a la que siguen los que sigues ─────────
create or replace function public.social_sugerencias(cuantos int default 12)
returns table (user_id uuid, nombre text, hcp numeric, provincia text, foto text, privado boolean, motivo text)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id, (select provincia from social_perfiles where user_id = auth.uid()) as prov)
  select p.user_id, p.nombre, p.hcp, p.provincia, p.foto, p.privado,
         case when exists (select 1 from social_seguir a join social_seguir b on b.seguidor = a.seguido
                           where a.seguidor = yo.id and a.estado = 'aceptado' and b.seguido = p.user_id and b.estado = 'aceptado')
              then 'Lo siguen personas que sigues'
              when p.provincia is not distinct from yo.prov then 'Juega en ' || coalesce(p.provincia, 'tu zona')
              else 'Nuevo en Banderín' end
  from social_perfiles p, yo
  where yo.id is not null and p.user_id <> yo.id and p.visible
    and not social_priv.social_bloqueo(yo.id, p.user_id)
    and not exists (select 1 from social_seguir s where s.seguidor = yo.id and s.seguido = p.user_id)
  order by (exists (select 1 from social_seguir a join social_seguir b on b.seguidor = a.seguido
                    where a.seguidor = yo.id and a.estado = 'aceptado' and b.seguido = p.user_id and b.estado = 'aceptado')) desc,
           (p.provincia is not distinct from yo.prov) desc, p.creado desc
  limit least(greatest(cuantos, 1), 30);
$$;
revoke execute on function public.social_sugerencias(int) from public, anon;
grant execute on function public.social_sugerencias(int) to authenticated;

-- ───────── Avisos: nuevo seguidor o solicitud para seguirte (usa social_avisar si existe) ─────────
create or replace function public.social_seguir_aviso() returns trigger language plpgsql security definer set search_path = public as $$
begin
  begin
    perform social_priv.social_avisar(new.seguido, case when new.estado = 'pendiente' then 'seguir_solicitud' else 'seguidor' end, new.seguidor, null);
  exception when others then null;  -- nunca rompe la acción del usuario
  end;
  return new;
end $$;
drop trigger if exists social_seguir_aviso on public.social_seguir;
create trigger social_seguir_aviso after insert on public.social_seguir for each row execute function public.social_seguir_aviso();

revoke execute on function public.social_seguir_guard(), public.social_privado_cambio(), public.social_comentario_guard(), public.social_seguir_aviso() from public, anon, authenticated;

-- DESHACER (si hiciera falta):
-- drop table public.social_comentarios, public.social_me_gusta, public.social_seguir cascade;
-- drop function public.social_feed(text, timestamptz, int), public.social_sugerencias(int), public.social_cifras(uuid);
-- alter table public.social_perfiles drop column privado;  (y volver a ejecutar db/social.sql para restaurar las funciones)
