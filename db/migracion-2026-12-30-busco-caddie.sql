-- «Busco caddie»: el golfista pone su partida y los caddies de Banderín se ofrecen con su precio. Elige uno y queda
-- como una reserva normal (social_reservas) ya aceptada: cancelar, recordatorio y reseña funcionan sin tocar nada.
-- Las dos tablas solo se usan por funciones: nadie las lee directamente. Necesita push.js con 'caddie' desplegado. Aplicada el 2026-12-30.
begin;

create table if not exists public.social_caddie_anuncios (
  id uuid primary key default gen_random_uuid(),
  jugador uuid not null references auth.users(id) on delete cascade,
  partida uuid references public.social_partidas(id) on delete cascade,
  campo text not null check (length(campo) between 2 and 120),
  provincia text check (length(provincia) <= 60),
  zona_horaria text not null default 'Europe/Madrid',
  inicio timestamptz not null,
  hoyos smallint not null default 18 check (hoyos in (9, 18)),
  nota text not null default '' check (length(nota) <= 300),
  estado text not null default 'abierto' check (estado in ('abierto', 'cubierto', 'cerrado')),
  creado timestamptz not null default now()
);
create index if not exists social_caddie_anuncios_abiertos on public.social_caddie_anuncios (inicio) where estado = 'abierto';
create index if not exists social_caddie_anuncios_jugador on public.social_caddie_anuncios (jugador);
create index if not exists social_caddie_anuncios_partida on public.social_caddie_anuncios (partida);

create table if not exists public.social_caddie_ofertas (
  id uuid primary key default gen_random_uuid(),
  anuncio uuid not null references public.social_caddie_anuncios(id) on delete cascade,
  caddie uuid not null references auth.users(id) on delete cascade,
  precio integer not null check (precio between 5 and 2000),
  nota text not null default '' check (length(nota) <= 300),
  estado text not null default 'pendiente' check (estado in ('pendiente', 'elegida', 'descartada')),
  creado timestamptz not null default now(),
  unique (anuncio, caddie)
);
create index if not exists social_caddie_ofertas_caddie on public.social_caddie_ofertas (caddie);

alter table public.social_caddie_anuncios enable row level security;
alter table public.social_caddie_ofertas enable row level security;
revoke all on public.social_caddie_anuncios, public.social_caddie_ofertas from public, anon, authenticated;

create or replace function social_priv.social_es_caddie(u uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_pros where user_id = u and rol = 'caddie' and visible);
$$;

create or replace function social_priv.social_caddie_cuando(a public.social_caddie_anuncios)
returns text language sql stable set search_path = public as $$
  select a.campo || ' · ' || to_char(a.inicio at time zone a.zona_horaria, 'DD/MM HH24:MI');
$$;

-- El día y la hora son los del campo; la zona sale de la provincia.
create or replace function public.social_caddie_anunciar(p_campo text, p_provincia text, p_fecha date, p_hora time, p_hoyos int, p_nota text, p_partida uuid default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); a social_caddie_anuncios; zona text;
begin
  if yo is null then raise exception 'no permitido'; end if;
  if not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  if p_partida is not null and not exists (select 1 from social_partidas where id = p_partida and autor = yo) then raise exception 'no permitido'; end if;
  perform pg_advisory_xact_lock(hashtextextended('caddie:' || yo::text, 0));
  if (select count(*) from social_caddie_anuncios where jugador = yo and creado > now() - interval '1 day') >= 10
     or (select count(*) from social_caddie_anuncios where jugador = yo and estado = 'abierto' and inicio > now()) >= 5 then raise exception 'limite'; end if;
  zona := case when p_provincia ~* '(palmas|tenerife)' then 'Atlantic/Canary' else 'Europe/Madrid' end;
  insert into social_caddie_anuncios (jugador, partida, campo, provincia, zona_horaria, inicio, hoyos, nota)
  values (yo, p_partida, btrim(p_campo), nullif(btrim(p_provincia), ''), zona, (p_fecha + p_hora) at time zone zona, p_hoyos, left(btrim(coalesce(p_nota, '')), 300))
  returning * into a;
  if a.inicio is null or a.inicio < now() or a.inicio > now() + interval '185 days' then raise exception 'fecha'; end if;
  perform social_priv.social_push(array(
      select p.user_id from social_pros p where p.rol = 'caddie' and p.visible and p.user_id <> yo
        and (lower(btrim(p.zona)) = lower(a.provincia) or lower(btrim(p.club)) = lower(a.campo)) limit 300),
    'caddie', yo, social_priv.social_nombre(yo) || ' busca caddie', social_priv.social_caddie_cuando(a) || ' · ' || a.hoyos || ' hoyos',
    'caddie', a.id::text, 'caddie:nuevo:' || a.id, 86400);
  return a.id;
end $$;

-- mios: mis anuncios con las ofertas. otros: los abiertos, solo si soy un caddie visible.
create or replace function public.social_caddie_anuncios()
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'mios', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'jugador', a.jugador, 'campo', a.campo, 'provincia', a.provincia,
        'cuando', to_char(a.inicio at time zone a.zona_horaria, 'YYYY-MM-DD"T"HH24:MI'), 'hoyos', a.hoyos, 'nota', a.nota,
        'ofertas', coalesce((select jsonb_agg(jsonb_build_object('id', o.id, 'caddie', o.caddie, 'precio', o.precio, 'nota', o.nota) order by o.creado)
                             from social_caddie_ofertas o where o.anuncio = a.id and o.estado = 'pendiente' and social_priv.social_es_caddie(o.caddie)
                               and not social_priv.social_bloqueo(o.caddie, a.jugador)), '[]'::jsonb)) order by a.inicio)
      from social_caddie_anuncios a where a.jugador = auth.uid() and a.estado = 'abierto' and a.inicio > now()), '[]'::jsonb),
    'otros', case when social_priv.social_es_caddie(auth.uid()) then coalesce((select jsonb_agg(x.j order by x.inicio) from (
        select a.inicio, jsonb_build_object('id', a.id, 'jugador', a.jugador, 'campo', a.campo, 'provincia', a.provincia,
          'cuando', to_char(a.inicio at time zone a.zona_horaria, 'YYYY-MM-DD"T"HH24:MI'), 'hoyos', a.hoyos, 'nota', a.nota,
          'mi_precio', o.precio) j
        from social_caddie_anuncios a left join social_caddie_ofertas o on o.anuncio = a.id and o.caddie = auth.uid()
        where a.estado = 'abierto' and a.inicio > now() and a.jugador <> auth.uid() and not social_priv.social_bloqueo(a.jugador, auth.uid())
        order by a.inicio limit 200) x), '[]'::jsonb) else '[]'::jsonb end);
$$;

-- Ofrecerse, cambiar el precio o (con precio nulo) retirarse.
create or replace function public.social_caddie_ofrecer(p_anuncio uuid, p_precio int, p_nota text default '')
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); a social_caddie_anuncios; nueva boolean;
begin
  if yo is null or not social_priv.social_es_caddie(yo) then raise exception 'no permitido'; end if;
  select * into a from social_caddie_anuncios where id = p_anuncio for update;
  if not found or a.jugador = yo or social_priv.social_bloqueo(a.jugador, yo) then raise exception 'no permitido'; end if;
  if a.estado <> 'abierto' or a.inicio < now() then raise exception 'caddie: cerrado'; end if;
  if p_precio is null then delete from social_caddie_ofertas where anuncio = a.id and caddie = yo; return; end if;
  if social_priv.social_caddie_ocupado(yo, a.inicio, a.hoyos) then raise exception 'caddie: ocupado'; end if;
  insert into social_caddie_ofertas (anuncio, caddie, precio, nota) values (a.id, yo, p_precio, left(btrim(coalesce(p_nota, '')), 300))
  on conflict (anuncio, caddie) do update set precio = excluded.precio, nota = excluded.nota
  returning xmax = 0 into nueva;
  if nueva then
    perform social_priv.social_push(array[a.jugador], 'caddie', yo, social_priv.social_nombre(yo) || ' se ofrece de caddie',
      p_precio || ' € · ' || social_priv.social_caddie_cuando(a), 'caddie', a.id::text, 'caddie:oferta:' || a.id || ':' || yo, 3600);
  end if;
end $$;

create or replace function social_priv.social_caddie_ocupado(u uuid, p_inicio timestamptz, p_hoyos int)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_reservas r where r.pro = u and social_priv.social_reserva_viva(r)
    and r.inicio < p_inicio + make_interval(mins => case when p_hoyos = 9 then 150 else 270 end) and r.inicio + make_interval(mins => r.minutos) > p_inicio);
$$;

-- Elegir: nace una reserva aceptada con el precio que el golfista está viendo. Mismo cerrojo por caddie que social_reservar.
create or replace function public.social_caddie_elegir(p_oferta uuid, p_precio int)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); a social_caddie_anuncios; o social_caddie_ofertas; r social_reservas;
begin
  -- El anuncio se bloquea antes que la oferta, igual que en ofrecer y cerrar.
  select x.* into a from social_caddie_anuncios x where x.id = (select anuncio from social_caddie_ofertas where id = p_oferta) and x.jugador = yo for update;
  if not found then raise exception 'no permitido'; end if;
  if a.estado <> 'abierto' or a.inicio < now() then raise exception 'caddie: cerrado'; end if;
  select * into o from social_caddie_ofertas where id = p_oferta and estado = 'pendiente';
  if not found or not social_priv.social_es_caddie(o.caddie) or social_priv.social_bloqueo(o.caddie, yo) then raise exception 'caddie: retirada'; end if;
  if o.precio is distinct from p_precio then raise exception 'reserva: precio cambiado'; end if;
  perform pg_advisory_xact_lock(hashtextextended('reserva:' || o.caddie::text, 0));
  if social_priv.social_caddie_ocupado(o.caddie, a.inicio, a.hoyos) then raise exception 'reserva: ocupado'; end if;
  insert into social_reservas (pro, rol, cliente, inicio, minutos, concepto, lugar, precio, nota, estado, aceptada_en)
  values (o.caddie, 'caddie', yo, a.inicio, case when a.hoyos = 9 then 150 else 270 end, a.hoyos || ' hoyos', a.campo, o.precio, a.nota, 'aceptada', now())
  returning * into r;
  update social_caddie_ofertas set estado = case when id = o.id then 'elegida' else 'descartada' end where anuncio = a.id;
  update social_caddie_anuncios set estado = 'cubierto' where id = a.id;
  perform social_priv.social_aviso_reserva(o.caddie, yo, 'elegido', 'Te ha elegido de caddie: ', r);
  perform social_priv.social_push(array(select caddie from social_caddie_ofertas where anuncio = a.id and estado = 'descartada'), 'caddie', yo,
    'Ya tiene caddie', social_priv.social_nombre(yo) || ' ha elegido a otro para ' || social_priv.social_caddie_cuando(a), 'caddie', a.id::text, 'caddie:no:' || a.id, 0);
  return r.id;
end $$;

create or replace function public.social_caddie_cerrar(p_anuncio uuid)
returns void language plpgsql security definer set search_path = public as $$
declare a social_caddie_anuncios;
begin
  update social_caddie_anuncios set estado = 'cerrado' where id = p_anuncio and jugador = auth.uid() and estado = 'abierto' returning * into a;
  if not found then raise exception 'no permitido'; end if;
  perform social_priv.social_push(array(select caddie from social_caddie_ofertas where anuncio = a.id), 'caddie', a.jugador,
    'Ya no busca caddie', social_priv.social_nombre(a.jugador) || ' ha quitado su partida: ' || social_priv.social_caddie_cuando(a), 'caddie', a.id::text, 'caddie:no:' || a.id, 0);
end $$;

do $$ declare f text; begin
  foreach f in array array['public.social_caddie_anunciar(text,text,date,time,int,text,uuid)', 'public.social_caddie_anuncios()', 'public.social_caddie_ofrecer(uuid,int,text)',
                           'public.social_caddie_elegir(uuid,int)', 'public.social_caddie_cerrar(uuid)'] loop
    execute 'revoke execute on function ' || f || ' from public, anon';
    execute 'grant execute on function ' || f || ' to authenticated';
  end loop;
  foreach f in array array['social_es_caddie(uuid)', 'social_caddie_cuando(public.social_caddie_anuncios)', 'social_caddie_ocupado(uuid,timestamptz,int)'] loop
    execute 'revoke execute on function social_priv.' || f || ' from public, anon, authenticated';
  end loop;
end $$;
commit;
