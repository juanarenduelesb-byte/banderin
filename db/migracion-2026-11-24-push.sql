-- Banderín Social · notificaciones push en la app de iPhone.
-- Ejecutar UNA vez en Supabase → SQL Editor, después de social.sql.
-- 1) Cada iPhone con la app guarda aquí su identificador de avisos (lo da Apple; no es un dato personal visible).
-- 2) social_avisar() lo manda junto al correo a /api/social/aviso, que envía el push con la llave de Apple.
-- Sin la llave de Apple configurada en Cloudflare, la web sigue mandando solo el correo: no se rompe nada.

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

-- Mismo aviso que antes, con los dispositivos del destinatario añadidos.
create or replace function social_priv.social_avisar(p_destino uuid, p_tipo text, p_quien uuid, p_partida uuid) returns void
language plpgsql security definer set search_path = public as $$
declare correo text; secreto text; nom text; pa social_partidas; disp jsonb;
begin
  if p_destino is null or p_destino = p_quien then return; end if;
  if not coalesce((select avisos from social_perfiles where user_id = p_destino), true) then return; end if;
  if social_priv.social_bloqueo(p_destino, p_quien) then return; end if;
  if (select count(*) from social_avisos_log where destino = p_destino and creado > now() - interval '1 day') >= 12 then return; end if;
  if to_regnamespace('net') is null or to_regnamespace('vault') is null then return; end if;
  execute 'select decrypted_secret from vault.decrypted_secrets where name = ''social_aviso_secreto'' limit 1' into secreto;
  if secreto is null or length(secreto) < 24 then return; end if;
  select email into correo from auth.users where id = p_destino;
  if correo is null then return; end if;
  select nombre into nom from social_perfiles where user_id = p_quien;
  if p_partida is not null then select * into pa from social_partidas where id = p_partida; end if;
  select coalesce(jsonb_agg(jsonb_build_object('t', token, 'e', entorno)), '[]'::jsonb) into disp
    from social_dispositivos where user_id = p_destino;
  insert into social_avisos_log (destino, tipo) values (p_destino, p_tipo);
  delete from social_avisos_log where creado < now() - interval '30 days';
  execute 'select net.http_post(url := $1, body := $2, headers := $3, timeout_milliseconds := 5000)'
    using 'https://banderin.es/api/social/aviso',
          jsonb_build_object('para', correo, 'tipo', p_tipo, 'quien', nom, 'campo', pa.campo, 'fecha', pa.fecha, 'partida', p_partida, 'dispositivos', disp),
          jsonb_build_object('Content-Type', 'application/json', 'X-Aviso-Secreto', secreto);
exception when others then
  raise warning 'social_avisar: %', sqlerrm;
end $$;
revoke execute on function social_priv.social_avisar(uuid, text, uuid, uuid) from public, anon, authenticated;

-- DESHACER: drop table public.social_dispositivos cascade; drop function public.social_dispositivo_guard();
--           y volver a ejecutar el bloque social_avisar de social.sql.
