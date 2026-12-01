-- Banderín Social · Notificaciones push en el iPhone para todo lo social.
-- Ejecutar después de migracion-2026-11-24-push.sql (tabla social_dispositivos) y de las del 1/12.
-- Sin la llave de Apple configurada en Cloudflare no se envía nada; la base de datos queda lista igual.
--
-- Tipos de aviso (cada persona los enciende o apaga en la app):
--   mensaje       mensaje nuevo en el chat de una partida en la que juegas
--   solicitud     alguien pide plaza en tu partida        aceptada   te aceptan en una partida
--   seguidor      alguien empieza a seguirte (o te lo pide si tu cuenta es privada)
--   me_gusta      a alguien le gusta tu partida           comentario alguien comenta tu partida
--   cerca         partida nueva en tus clubes o en tu provincia
--   seguidos      partida nueva de alguien a quien sigues
-- Sonido: drive (por defecto), hierro, putt o default (el normal del iPhone).

-- ───────── Dispositivos (de migracion-2026-11-24-push.sql, sin su cambio del correo) ─────────
create table if not exists public.social_dispositivos (
  token       text primary key check (token ~ '^[0-9a-f]{64,200}$'),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  entorno     text not null default 'produccion' check (entorno in ('produccion', 'pruebas')),
  actualizado timestamptz not null default now()
);
create index if not exists social_dispositivos_user on public.social_dispositivos (user_id);
alter table public.social_dispositivos enable row level security;
revoke all on public.social_dispositivos from anon, authenticated;
grant select, insert, update, delete on public.social_dispositivos to authenticated;

drop policy if exists "dispositivos: los míos" on public.social_dispositivos;
create policy "dispositivos: los míos" on public.social_dispositivos for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Un mismo iPhone puede cambiar de cuenta: al guardarlo, pasa a ser de quien tiene la sesión.
create or replace function public.social_dispositivo_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.user_id := auth.uid();
  new.actualizado := now();
  if new.user_id is null then raise exception 'no permitido'; end if;
  delete from social_dispositivos where token = new.token and user_id <> new.user_id;
  -- Como mucho 10 dispositivos por persona (se quitan los más viejos).
  delete from social_dispositivos where user_id = new.user_id and token in (
    select token from social_dispositivos where user_id = new.user_id order by actualizado desc offset 9);
  return new;
end $$;
drop trigger if exists social_dispositivo_guard on public.social_dispositivos;
create trigger social_dispositivo_guard before insert or update on public.social_dispositivos for each row execute function public.social_dispositivo_guard();
revoke execute on function public.social_dispositivo_guard() from public, anon, authenticated;


-- ───────── Preferencias ─────────
alter table public.social_perfiles add column if not exists avisos_push jsonb not null default '{}'::jsonb;
alter table public.social_perfiles add column if not exists sonido text not null default 'drive';
alter table public.social_perfiles add column if not exists avisos_zona text not null default 'clubes';
do $$ begin
  alter table public.social_perfiles add constraint social_perfiles_sonido check (sonido in ('drive', 'hierro', 'putt', 'default'));
exception when duplicate_object then null; end $$;
do $$ begin
  alter table public.social_perfiles add constraint social_perfiles_zona check (avisos_zona in ('clubes', 'provincia', 'nada'));
exception when duplicate_object then null; end $$;
do $$ begin
  alter table public.social_perfiles add constraint social_perfiles_avisos_push check (jsonb_typeof(avisos_push) = 'object' and length(avisos_push::text) <= 400);
exception when duplicate_object then null; end $$;
grant select (avisos_push, sonido, avisos_zona), insert (avisos_push, sonido, avisos_zona), update (avisos_push, sonido, avisos_zona)
  on public.social_perfiles to authenticated;

-- Registro para no repetir avisos en ráfaga (p. ej. diez mensajes seguidos = un aviso).
create table if not exists public.social_push_log (
  destino uuid not null, clave text not null, creado timestamptz not null default now(),
  primary key (destino, clave)
);
alter table public.social_push_log enable row level security;
revoke all on public.social_push_log from anon, authenticated;

-- ───────── Envío ─────────
-- Manda un aviso a varias personas de una vez. Respeta: bloqueos, preferencias, ráfagas (espera en segundos
-- por persona y clave) y como mucho 60 avisos al día por persona. Nunca rompe la acción que lo dispara.
create or replace function social_priv.social_push(p_destinos uuid[], p_tipo text, p_quien uuid, p_titulo text, p_texto text,
                                                   p_abrir text, p_id text, p_clave text, p_espera int)
returns void language plpgsql security definer set search_path = public as $$
declare secreto text; lista jsonb;
begin
  if to_regclass('public.social_dispositivos') is null or to_regnamespace('net') is null or to_regnamespace('vault') is null then return; end if;
  execute 'select decrypted_secret from vault.decrypted_secrets where name = ''social_aviso_secreto'' limit 1' into secreto;
  if secreto is null or length(secreto) < 24 then return; end if;

  with d as (
    select distinct u as uid from unnest(p_destinos) u
    where u is not null and u is distinct from p_quien
  ), ok as (
    select d.uid, pf.sonido from d join social_perfiles pf on pf.user_id = d.uid
    where coalesce(pf.avisos_push ->> p_tipo, 'true') <> 'false'
      and (p_quien is null or not social_priv.social_bloqueo(d.uid, p_quien))
      and not exists (select 1 from social_push_log l where l.destino = d.uid and l.clave = p_clave and l.creado > now() - make_interval(secs => p_espera))
      and (select count(*) from social_push_log l where l.destino = d.uid and l.creado > now() - interval '1 day') < 60
    limit 300
  ), apunta as (
    insert into social_push_log (destino, clave, creado) select uid, p_clave, now() from ok
    on conflict (destino, clave) do update set creado = excluded.creado
    returning destino
  )
  select coalesce(jsonb_agg(jsonb_build_object('t', s.token, 'e', s.entorno, 's', ok.sonido)), '[]'::jsonb) into lista
  from ok join social_dispositivos s on s.user_id = ok.uid;

  delete from social_push_log where creado < now() - interval '3 days';
  if jsonb_array_length(lista) = 0 then return; end if;

  execute 'select net.http_post(url := $1, body := $2, headers := $3, timeout_milliseconds := 5000)'
    using 'https://banderin.es/api/social/push',
          jsonb_build_object('tipo', p_tipo, 'titulo', left(p_titulo, 80), 'texto', left(p_texto, 180), 'abrir', p_abrir, 'id', p_id, 'dispositivos', lista),
          jsonb_build_object('Content-Type', 'application/json', 'X-Aviso-Secreto', secreto);
exception when others then
  raise warning 'social_push: %', sqlerrm;
end $$;
revoke execute on function social_priv.social_push(uuid[], text, uuid, text, text, text, text, text, int) from public, anon, authenticated;

create or replace function social_priv.social_nombre(u uuid) returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select split_part(nombre, ' ', 1) from social_perfiles where user_id = u), 'Alguien');
$$;
create or replace function social_priv.social_jugadores(pid uuid) returns uuid[]
language sql stable security definer set search_path = public as $$
  select array_append(coalesce(array_agg(s.jugador), '{}'), (select autor from social_partidas where id = pid))
  from social_solicitudes s where s.partida = pid and s.estado = 'aceptada';
$$;
revoke execute on function social_priv.social_nombre(uuid), social_priv.social_jugadores(uuid) from public, anon, authenticated;

-- ───────── Qué dispara cada aviso ─────────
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

  elsif tg_table_name = 'social_partidas' and tg_op = 'INSERT' and not new.solo_amigos and not social_priv.social_privado(new.autor) then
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
revoke execute on function public.social_push_trg() from public, anon, authenticated;

drop trigger if exists social_push_trg on public.social_mensajes;
create trigger social_push_trg after insert on public.social_mensajes for each row execute function public.social_push_trg();
drop trigger if exists social_push_trg on public.social_solicitudes;
create trigger social_push_trg after insert or update of estado on public.social_solicitudes for each row execute function public.social_push_trg();
drop trigger if exists social_push_trg on public.social_seguir;
create trigger social_push_trg after insert or update of estado on public.social_seguir for each row execute function public.social_push_trg();
drop trigger if exists social_push_trg on public.social_me_gusta;
create trigger social_push_trg after insert on public.social_me_gusta for each row execute function public.social_push_trg();
drop trigger if exists social_push_trg on public.social_comentarios;
create trigger social_push_trg after insert on public.social_comentarios for each row execute function public.social_push_trg();
drop trigger if exists social_push_trg on public.social_partidas;
create trigger social_push_trg after insert on public.social_partidas for each row execute function public.social_push_trg();
