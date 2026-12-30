-- La Pool configurable: ligas sin fecha de fin, terminar cuando se quiera y reglas a medida.
-- Aplicada en Supabase el 2026-12-30 (migración pool_configurable), tras un ensayo completo anulado con rollback.
-- La app 1.7 sigue funcionando igual: las funciones antiguas no se tocan salvo lo que se dice abajo, y una Pool sin fin le llega con hasta = 2099-12-31.
begin;

alter table public.social_pools add column if not exists sin_fin boolean not null default false;
alter table public.social_pools add column if not exists cerrada timestamptz;
alter table public.social_pools add column if not exists ajustes jsonb not null default '{}'::jsonb;

-- Fuera el máximo de 400 días y dentro el sistema «media».
do $$ declare c text; begin
  for c in select conname from pg_constraint where conrelid = 'public.social_pools'::regclass and contype = 'c'
             and (pg_get_constraintdef(oid) ilike '%hasta%' or pg_get_constraintdef(oid) ilike '%sistema%') loop
    execute format('alter table public.social_pools drop constraint %I', c);
  end loop;
end $$;
alter table public.social_pools add constraint social_pools_fechas check (hasta >= desde and hasta <= date '2099-12-31');
alter table public.social_pools add constraint social_pools_sistema check (sistema in ('stableford', 'puesto', 'media'));
alter table public.social_pools drop constraint if exists social_pools_ajustes;
alter table public.social_pools add constraint social_pools_ajustes check (jsonb_typeof(ajustes) = 'object' and length(ajustes::text) <= 1000);

-- Crear (p nulo) o guardar los cambios de una Pool propia. Guardar una terminada la reabre con las fechas nuevas.
create or replace function public.social_pool_guardar(p uuid, p_datos jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  yo uuid := auth.uid(); id_ uuid;
  v_fin boolean := (p_datos->>'hasta') is null;
  v_hasta date := coalesce((p_datos->>'hasta')::date, date '2099-12-31');
  v_ajustes jsonb := coalesce(p_datos->'ajustes', '{}'::jsonb);
  v_premio text := left(coalesce(btrim(p_datos->>'premio'), ''), 60);
begin
  if yo is null or not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  if p is null then
    if (select count(*) from social_pools where dueno = yo) >= 10 then raise exception 'pool: demasiadas'; end if;
    insert into social_pools (nombre, dueno, desde, hasta, sin_fin, sistema, mejores, premio, ajustes)
    values (btrim(p_datos->>'nombre'), yo, (p_datos->>'desde')::date, v_hasta, v_fin, p_datos->>'sistema', (p_datos->>'mejores')::int, v_premio, v_ajustes)
    returning id into id_;
    insert into social_pool_miembros (pool, jugador) values (id_, yo);
  else
    update social_pools set nombre = btrim(p_datos->>'nombre'), desde = (p_datos->>'desde')::date, hasta = v_hasta, sin_fin = v_fin, cerrada = null,
      sistema = p_datos->>'sistema', mejores = (p_datos->>'mejores')::int, premio = v_premio, ajustes = v_ajustes
    where id = p and dueno = yo returning id into id_;
    if id_ is null then raise exception 'no permitido'; end if;
  end if;
  return id_;
end $$;

create or replace function public.social_pool_terminar(p uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update social_pools set cerrada = now(), sin_fin = false, hasta = greatest(desde, least(hasta, (now() at time zone 'Europe/Madrid')::date))
  where id = p and dueno = auth.uid() and cerrada is null;
  if not found then raise exception 'no permitido'; end if;
end $$;

-- Igual que antes, más «solo invita quien la creó».
create or replace function public.social_pool_invitar(p uuid, p_jugadores uuid[])
returns int language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); u uuid; n int := 0; po social_pools;
begin
  if not social_priv.social_en_pool(p, yo) then raise exception 'no permitido'; end if;
  select * into po from social_pools where id = p;
  if po.ajustes->>'invita' = 'dueno' and po.dueno <> yo then raise exception 'no permitido'; end if;
  foreach u in array coalesce(p_jugadores, '{}') loop
    if (select count(*) from social_pool_miembros where pool = p) >= 40 then raise exception 'pool: llena'; end if;
    if u <> yo and exists (select 1 from social_perfiles where user_id = u) and not social_priv.social_bloqueo(yo, u)
       and (social_priv.social_sigue(yo, u) or social_priv.social_sigue(u, yo)) then
      insert into social_pool_miembros (pool, jugador, estado) values (p, u, 'invitado') on conflict do nothing;
      if found then
        n := n + 1;
        perform social_priv.social_push(array[u], 'pool', yo, '🏆 ' || po.nombre, social_priv.social_nombre(yo) || ' te invita a su Pool.', 'pool', p::text, 'pool:' || p, 86400);
      end if;
    end if;
  end loop;
  return n;
end $$;

do $$ declare f text; begin
  foreach f in array array['social_pool_guardar(uuid,jsonb)', 'social_pool_terminar(uuid)', 'social_pool_invitar(uuid,uuid[])'] loop
    execute 'revoke execute on function public.' || f || ' from public, anon';
    execute 'grant execute on function public.' || f || ' to authenticated';
  end loop;
end $$;
commit;
