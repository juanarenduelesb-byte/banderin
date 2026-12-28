-- Banderín Social · 28/12/2026
-- 1) Reservas de profesores y caddies: el servidor manda (precio, duración y horario), caducan a las 24 h, clases en
--    grupo, bonos, sello de titulación, notas después de la clase, recordatorio y correo de respaldo.
-- 2) Lista y perfil público sin cuenta.  3) Partidas en directo para quien te sigue.  4) «Busco partida».  5) La Pool.
-- Ejecutar después de migracion-2026-12-20-profesionales.sql. Compatible con la app 1.6.
-- Los pagos siguen siendo en el campo: aquí solo se lleva la cuenta.

-- ═══ 1. Profesionales ═══════════════════════════════════════════════════════════════════════════════════════════════

alter table public.social_pros
  add column if not exists web boolean not null default false,            -- lo enciende cada profesional: banderin.es/pro/<usuario> y lista sin cuenta
  add column if not exists verificado boolean not null default false,     -- titulación comprobada por Banderín
  add column if not exists zona_horaria text not null default 'Europe/Madrid';

alter table public.social_reservas
  add column if not exists bono uuid,
  add column if not exists aceptada_en timestamptz,
  add column if not exists recordado timestamptz;
alter table public.social_reservas drop constraint if exists social_reservas_estado_check;
alter table public.social_reservas add constraint social_reservas_estado_check
  check (estado in ('pendiente', 'aceptada', 'rechazada', 'cancelada', 'caducada'));

create or replace function public.social_pro_guard() returns trigger language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); t jsonb;
begin
  new.actualizado := now();
  if yo is null then return new; end if;   -- cambios de Banderín desde el panel (los permisos ya impiden el resto)
  new.user_id := yo;
  if not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  if not exists (select 1 from social_privado where user_id = yo and nacimiento <= (current_date - interval '18 years')::date) then
    raise exception 'profesional: mayor de edad';
  end if;
  if not exists (select 1 from pg_timezone_names where name = new.zona_horaria) then new.zona_horaria := 'Europe/Madrid'; end if;
  for t in select * from jsonb_array_elements(new.tarifas) loop
    if jsonb_typeof(t) <> 'object' or coalesce(length(t ->> 'nombre'), 0) not between 1 and 80
       or coalesce(t ->> 'precio', '') !~ '^\d{1,4}$' or coalesce(t ->> 'minutos', '') !~ '^\d{2,3}$'
       or (t ->> 'minutos')::int not between 15 and 720
       or coalesce(t ->> 'plazas', '1') !~ '^\d{1,2}$' or coalesce(t ->> 'clases', '1') !~ '^\d{1,2}$' then
      raise exception 'tarifa';
    end if;
  end loop;
  if tg_op = 'INSERT' then
    new.creado := now(); new.verificado := false;
  else
    new.creado := old.creado;
    -- El sello es de una titulación concreta: si cambia el título, hay que volver a comprobarlo.
    new.verificado := old.verificado and new.titulo = old.titulo;
  end if;
  return new;
end $$;

-- Una solicitud sin contestar deja de ocupar el hueco a las 24 h (o cuando llega la hora).
create or replace function social_priv.social_reserva_viva(r public.social_reservas) returns boolean
language sql stable set search_path = public as $$
  select r.estado = 'aceptada' or (r.estado = 'pendiente' and r.creado > now() - interval '24 hours' and r.inicio > now());
$$;

-- La tarifa del profesional por su nombre (la que usa la app si aún no ha puesto ninguna, incluida).
create or replace function social_priv.social_tarifa(pr public.social_pros, p_nombre text) returns jsonb
language sql immutable set search_path = public as $$
  select t from jsonb_array_elements(case when jsonb_array_length(pr.tarifas) > 0 then pr.tarifas
      else jsonb_build_array(jsonb_build_object('nombre', case pr.rol when 'caddie' then '18 hoyos' else 'Clase 60 min' end,
                                                'precio', pr.precio, 'minutos', case pr.rol when 'caddie' then 270 else 60 end)) end) t
  where t ->> 'nombre' = p_nombre limit 1;
$$;

-- ¿Cabe la clase entera en su horario, sin tocar horas bloqueadas?
create or replace function social_priv.social_pro_cabe(pr public.social_pros, p_inicio timestamptz, p_minutos int) returns boolean
language sql stable set search_path = public as $$
  select not exists (
    select 1 from generate_series(date_trunc('hour', p_inicio at time zone pr.zona_horaria),
                                  (p_inicio at time zone pr.zona_horaria) + make_interval(mins => p_minutos) - interval '1 minute', interval '1 hour') h
    where not coalesce(pr.horario -> (extract(dow from h)::int + 1)::text, '[]'::jsonb) @> to_jsonb(extract(hour from h)::int)
       or to_char(h, 'YYYY-MM-DD"T"HH24') = any (pr.bloqueos));
$$;

-- Bonos: varias clases a un precio. Se paga en el campo; el profesional lo activa cuando lo cobra.
create table if not exists public.social_bonos (
  id       uuid primary key default gen_random_uuid(),
  pro      uuid not null references auth.users (id) on delete cascade,
  rol      text not null check (rol in ('profesor', 'caddie')),
  cliente  uuid not null references auth.users (id) on delete cascade,
  nombre   text not null check (length(nombre) between 1 and 80),
  clases   int not null check (clases between 2 and 50),
  minutos  int not null check (minutos between 15 and 720),
  precio   int not null check (precio between 0 and 9999),
  estado   text not null default 'pedido' check (estado in ('pedido', 'activo', 'cancelado')),
  creado   timestamptz not null default now(),
  check (pro <> cliente)
);
create index if not exists social_bonos_pro on public.social_bonos (pro, creado desc);
create index if not exists social_bonos_cliente on public.social_bonos (cliente, creado desc);
alter table public.social_bonos enable row level security;
revoke all on public.social_bonos from anon, authenticated;
grant select on public.social_bonos to authenticated;
drop policy if exists "bonos: los míos" on public.social_bonos;
create policy "bonos: los míos" on public.social_bonos for select to authenticated
  using (pro = (select auth.uid()) or cliente = (select auth.uid()));
alter table public.social_reservas drop constraint if exists social_reservas_bono_fkey;
alter table public.social_reservas add constraint social_reservas_bono_fkey foreign key (bono) references public.social_bonos (id) on delete set null;
create index if not exists social_reservas_bono on public.social_reservas (bono) where bono is not null;

create or replace function social_priv.social_bono_gastadas(b uuid) returns int
language sql stable security definer set search_path = public as $$
  select count(*)::int from social_reservas r where r.bono = b and social_priv.social_reserva_viva(r);
$$;

-- Correo de respaldo: solo reservas y bonos, y solo si esa persona no tiene la app con avisos en ningún móvil.
create or replace function social_priv.social_correo_reserva(p_destino uuid, p_tipo text, p_quien uuid, p_concepto text, p_cuando text, p_lugar text)
returns void language plpgsql security definer set search_path = public as $$
declare correo text; secreto text;
begin
  if p_destino is null or exists (select 1 from social_dispositivos where user_id = p_destino) then return; end if;
  if not coalesce((select avisos from social_perfiles where user_id = p_destino), true) then return; end if;
  if social_priv.social_bloqueo(p_destino, p_quien) then return; end if;
  if (select count(*) from social_avisos_log where destino = p_destino and tipo like 'correo:%' and creado > now() - interval '1 day') >= 10 then return; end if;
  if to_regnamespace('net') is null or to_regnamespace('vault') is null then return; end if;
  execute 'select decrypted_secret from vault.decrypted_secrets where name = ''social_aviso_secreto'' limit 1' into secreto;
  if secreto is null or length(secreto) < 24 then return; end if;
  select email into correo from auth.users where id = p_destino;
  if correo is null then return; end if;
  insert into social_avisos_log (destino, tipo) values (p_destino, 'correo:' || p_tipo);
  execute 'select net.http_post(url := $1, body := $2, headers := $3, timeout_milliseconds := 8000)'
    using 'https://banderin.es/api/social/reserva',
          jsonb_build_object('para', correo, 'tipo', p_tipo, 'quien', social_priv.social_nombre(p_quien), 'concepto', p_concepto, 'cuando', p_cuando, 'lugar', p_lugar),
          jsonb_build_object('Content-Type', 'application/json', 'X-Aviso-Secreto', secreto);
exception when others then raise warning 'social_correo_reserva: %', sqlerrm;
end $$;

-- Aviso de una reserva: push si puede, correo si no.
create or replace function social_priv.social_aviso_reserva(p_destino uuid, p_quien uuid, p_tipo text, p_texto text, r public.social_reservas)
returns void language plpgsql security definer set search_path = public as $$
declare zona text := coalesce((select zona_horaria from social_pros where user_id = r.pro and rol = r.rol), 'Europe/Madrid'); cuando text;
begin
  cuando := to_char(r.inicio at time zone zona, 'DD/MM HH24:MI');
  perform social_priv.social_push(array[p_destino], 'mensaje', p_quien, social_priv.social_nombre(p_quien),
    p_texto || r.concepto || ' · ' || cuando, 'directo', p_quien::text, 'reserva:' || p_tipo || ':' || r.id, 0);
  perform social_priv.social_correo_reserva(p_destino, p_tipo, p_quien, r.concepto, cuando, r.lugar);
end $$;

drop function if exists public.social_reservar(uuid, text, timestamptz, int, text, int, text);
create or replace function public.social_reservar(p_pro uuid, p_rol text, p_inicio timestamptz, p_minutos int,
                                                  p_concepto text, p_precio int, p_nota text, p_bono uuid default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); pr social_pros; t jsonb; b social_bonos; mins int; prec int; plazas int := 1; concepto_ text; n int; nueva social_reservas;
begin
  if yo is null then raise exception 'no permitido'; end if;
  if yo = p_pro then raise exception 'reserva: propia'; end if;
  if not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  if social_priv.social_bloqueo(p_pro, yo) then raise exception 'no permitido'; end if;
  -- De uno en uno por profesional: dos personas no pueden quedarse la misma hora.
  perform pg_advisory_xact_lock(hashtextextended('reserva:' || p_pro::text, 0));
  select * into pr from social_pros where user_id = p_pro and rol = p_rol and visible;
  if not found then raise exception 'reserva: no disponible'; end if;
  if p_inicio is null or p_inicio < now() or p_inicio > now() + interval '120 days' or extract(minute from p_inicio) not in (0, 30) or extract(second from p_inicio) <> 0 then
    raise exception 'fecha';
  end if;

  if p_bono is not null then
    select * into b from social_bonos where id = p_bono and cliente = yo and pro = p_pro and rol = p_rol and estado = 'activo';
    if not found then raise exception 'bono: no activo'; end if;
    if social_priv.social_bono_gastadas(b.id) >= b.clases then raise exception 'bono: gastado'; end if;
    mins := b.minutos; prec := 0; concepto_ := left(b.nombre, 80);
  else
    -- El precio y la duración salen de la tarifa guardada, nunca del móvil.
    t := social_priv.social_tarifa(pr, p_concepto);
    if t is null then raise exception 'reserva: tarifa'; end if;
    if coalesce((t ->> 'clases')::int, 1) > 1 then raise exception 'reserva: es un bono'; end if;
    mins := (t ->> 'minutos')::int; prec := (t ->> 'precio')::int; plazas := greatest(1, coalesce((t ->> 'plazas')::int, 1)); concepto_ := t ->> 'nombre';
    if prec is distinct from p_precio or mins is distinct from p_minutos then raise exception 'reserva: precio cambiado'; end if;
  end if;

  if not social_priv.social_pro_cabe(pr, p_inicio, mins) then raise exception 'reserva: fuera de horario'; end if;
  if exists (select 1 from social_reservas r where r.pro = p_pro and social_priv.social_reserva_viva(r)
             and r.inicio < p_inicio + make_interval(mins => mins) and r.inicio + make_interval(mins => r.minutos) > p_inicio
             and not (plazas > 1 and r.rol = p_rol and r.inicio = p_inicio and r.minutos = mins and r.concepto = concepto_ and r.cliente <> yo)) then
    raise exception 'reserva: ocupado';
  end if;
  if plazas > 1 then
    select count(*) into n from social_reservas r where r.pro = p_pro and r.inicio = p_inicio and r.concepto = concepto_ and social_priv.social_reserva_viva(r);
    if n >= plazas then raise exception 'reserva: ocupado'; end if;
  end if;
  if (select count(*) from social_reservas where cliente = yo and creado > now() - interval '1 day') >= 15 then raise exception 'limite'; end if;

  insert into social_reservas (pro, rol, cliente, inicio, minutos, concepto, lugar, precio, nota, bono)
  values (p_pro, p_rol, yo, p_inicio, mins, concepto_, pr.club, prec, left(coalesce(p_nota, ''), 300), p_bono)
  returning * into nueva;
  perform social_priv.social_aviso_reserva(p_pro, yo, 'solicitud', 'Quiere reservar: ', nueva);
  return nueva.id;
end $$;
revoke execute on function public.social_reservar(uuid, text, timestamptz, int, text, int, text, uuid) from public, anon;
grant execute on function public.social_reservar(uuid, text, timestamptz, int, text, int, text, uuid) to authenticated;

create or replace function public.social_reserva_estado(p_id uuid, p_estado text)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); r social_reservas;
begin
  select * into r from social_reservas where id = p_id for update;
  if not found or yo is null or yo not in (r.pro, r.cliente) then raise exception 'no permitido'; end if;
  if p_estado in ('aceptada', 'rechazada') then
    if yo <> r.pro or r.estado not in ('pendiente', 'caducada') then raise exception 'no permitido'; end if;
    if not social_priv.social_reserva_viva(r) then raise exception 'reserva: caducada'; end if;
  elsif p_estado = 'cancelada' then
    if r.estado not in ('pendiente', 'aceptada') or r.inicio < now() then raise exception 'no permitido'; end if;
  else
    raise exception 'no permitido';
  end if;
  update social_reservas set estado = p_estado, aceptada_en = case when p_estado = 'aceptada' then now() else aceptada_en end where id = p_id;
  perform social_priv.social_aviso_reserva(case when yo = r.pro then r.cliente else r.pro end, yo, p_estado,
    case p_estado when 'aceptada' then 'Ha aceptado tu reserva: ' when 'rechazada' then 'No puede en esa hora: ' else 'Ha cancelado la reserva: ' end, r);
end $$;

-- Huecos ocupados. En una clase de grupo con sitio, `libres` dice cuántas plazas quedan y `concepto` cuál es.
drop function if exists public.social_pro_ocupado(uuid, timestamptz, timestamptz);
create or replace function public.social_pro_ocupado(p uuid, desde timestamptz, hasta timestamptz)
returns table (inicio timestamptz, minutos int, concepto text, libres int) language sql stable security definer set search_path = public as $$
  with v as (
    select r.inicio, r.minutos, r.concepto, r.rol, count(*)::int n from social_reservas r
    where r.pro = p and social_priv.social_reserva_viva(r) and r.inicio < hasta and r.inicio + make_interval(mins => r.minutos) > desde
      and hasta - desde <= interval '45 days'
    group by 1, 2, 3, 4)
  select v.inicio, v.minutos, case when g.plazas > 1 then v.concepto end, greatest(0, coalesce(g.plazas, 1) - v.n)
  from v left join lateral (
    select (social_priv.social_tarifa(pr, v.concepto) ->> 'plazas')::int plazas from social_pros pr where pr.user_id = p and pr.rol = v.rol) g on true
  where exists (select 1 from social_pros pr where pr.user_id = p and (pr.visible or pr.user_id = auth.uid()) and (auth.uid() is not null or pr.web));
$$;
revoke execute on function public.social_pro_ocupado(uuid, timestamptz, timestamptz) from public;
grant execute on function public.social_pro_ocupado(uuid, timestamptz, timestamptz) to anon, authenticated;

create or replace function public.social_bono_pedir(p_pro uuid, p_rol text, p_nombre text)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); pr social_pros; t jsonb; nuevo uuid;
begin
  if yo is null or yo = p_pro or not exists (select 1 from social_perfiles where user_id = yo) or social_priv.social_bloqueo(p_pro, yo) then raise exception 'no permitido'; end if;
  select * into pr from social_pros where user_id = p_pro and rol = p_rol and visible;
  if not found then raise exception 'reserva: no disponible'; end if;
  t := social_priv.social_tarifa(pr, p_nombre);
  if t is null or coalesce((t ->> 'clases')::int, 1) < 2 then raise exception 'reserva: tarifa'; end if;
  if exists (select 1 from social_bonos where cliente = yo and pro = p_pro and estado = 'pedido') then raise exception 'bono: ya pedido'; end if;
  insert into social_bonos (pro, rol, cliente, nombre, clases, minutos, precio)
  values (p_pro, p_rol, yo, t ->> 'nombre', (t ->> 'clases')::int, (t ->> 'minutos')::int, (t ->> 'precio')::int) returning id into nuevo;
  perform social_priv.social_push(array[p_pro], 'mensaje', yo, social_priv.social_nombre(yo), 'Quiere un bono: ' || (t ->> 'nombre'), 'directo', yo::text, 'bono:' || nuevo, 0);
  perform social_priv.social_correo_reserva(p_pro, 'bono_pedido', yo, t ->> 'nombre', '', pr.club);
  return nuevo;
end $$;

create or replace function public.social_bono_estado(p_id uuid, p_estado text)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); b social_bonos;
begin
  select * into b from social_bonos where id = p_id for update;
  if not found or yo is null or yo not in (b.pro, b.cliente) then raise exception 'no permitido'; end if;
  if p_estado = 'activo' then
    if yo <> b.pro or b.estado <> 'pedido' then raise exception 'no permitido'; end if;
  elsif p_estado = 'cancelado' then
    -- Pagado y activo, solo lo anula el profesional: el alumno no puede borrar lo que ya se ha cobrado.
    if b.estado = 'cancelado' or (b.estado = 'activo' and yo <> b.pro) then raise exception 'no permitido'; end if;
  else raise exception 'no permitido'; end if;
  update social_bonos set estado = p_estado where id = p_id;
  perform social_priv.social_push(array[case when yo = b.pro then b.cliente else b.pro end], 'mensaje', yo, social_priv.social_nombre(yo),
    case p_estado when 'activo' then 'Tu bono ya está activo: ' else 'Bono anulado: ' end || b.nombre, 'directo', yo::text, 'bono-estado:' || p_id, 0);
  if yo = b.pro and p_estado = 'activo' then perform social_priv.social_correo_reserva(b.cliente, 'bono_activo', yo, b.nombre, '', ''); end if;
end $$;

create or replace function public.social_bonos_mios()
returns table (id uuid, pro uuid, rol text, cliente uuid, nombre text, clases int, minutos int, precio int, estado text, gastadas int, creado timestamptz)
language sql stable security definer set search_path = public as $$
  select b.id, b.pro, b.rol, b.cliente, b.nombre, b.clases, b.minutos, b.precio, b.estado, social_priv.social_bono_gastadas(b.id), b.creado
  from social_bonos b where auth.uid() in (b.pro, b.cliente) and b.estado <> 'cancelado' order by b.creado desc limit 200;
$$;

-- Titulación: el profesional manda su número o acreditación (privado); Banderín lo comprueba y pone el sello.
create table if not exists public.social_pro_titulos (
  user_id   uuid not null references auth.users (id) on delete cascade,
  rol       text not null check (rol in ('profesor', 'caddie')),
  titulo    text not null default '',
  licencia  text not null check (length(licencia) between 3 and 200),
  estado    text not null default 'pendiente' check (estado in ('pendiente', 'comprobado', 'rechazado')),
  creado    timestamptz not null default now(),
  primary key (user_id, rol)
);
alter table public.social_pro_titulos enable row level security;
revoke all on public.social_pro_titulos from anon, authenticated;
grant select on public.social_pro_titulos to authenticated;
drop policy if exists "títulos: el mío" on public.social_pro_titulos;
create policy "títulos: el mío" on public.social_pro_titulos for select to authenticated using (user_id = (select auth.uid()));

create or replace function public.social_titulo_pedir(p_rol text, p_licencia text)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); tit text;
begin
  select titulo into tit from social_pros where user_id = yo and rol = p_rol;
  if not found then raise exception 'no permitido'; end if;
  if length(btrim(coalesce(tit, ''))) < 3 or length(btrim(coalesce(p_licencia, ''))) < 3 then raise exception 'titulo: falta'; end if;
  insert into social_pro_titulos (user_id, rol, titulo, licencia) values (yo, p_rol, tit, left(btrim(p_licencia), 200))
  on conflict (user_id, rol) do update set titulo = excluded.titulo, licencia = excluded.licencia, estado = 'pendiente', creado = now();
end $$;

-- Solo desde el panel de Supabase:  select social_priv.social_titulo_resolver('usuario', 'profesor', true);
create or replace function social_priv.social_titulo_resolver(p_usuario text, p_rol text, p_ok boolean)
returns text language plpgsql security definer set search_path = public as $$
declare u uuid; tit text;
begin
  select user_id into u from social_perfiles where usuario = lower(p_usuario);
  select titulo into tit from social_pro_titulos where user_id = u and rol = p_rol;
  if tit is null then return 'No hay titulación pendiente de ' || p_usuario; end if;
  if p_ok and not exists (select 1 from social_pros where user_id = u and rol = p_rol and titulo = tit) then return 'Ha cambiado el título: tiene que volver a pedirlo'; end if;
  update social_pro_titulos set estado = case when p_ok then 'comprobado' else 'rechazado' end where user_id = u and rol = p_rol;
  update social_pros set verificado = p_ok where user_id = u and rol = p_rol;
  return p_usuario || case when p_ok then ': sello puesto' else ': rechazado' end;
end $$;

-- Después de la clase: notas, deberes y un vídeo. Solo los ven profesor y alumno.
create table if not exists public.social_clase_notas (
  reserva     uuid primary key references public.social_reservas (id) on delete cascade,
  pro         uuid not null references auth.users (id) on delete cascade,
  cliente     uuid not null references auth.users (id) on delete cascade,
  notas       text not null default '' check (length(notas) <= 2000),
  deberes     text not null default '' check (length(deberes) <= 1000),
  hechos      boolean not null default false,
  video       text check (length(video) <= 200),
  actualizado timestamptz not null default now()
);
create index if not exists social_clase_notas_cliente on public.social_clase_notas (cliente);
create index if not exists social_clase_notas_pro on public.social_clase_notas (pro);
create index if not exists social_clase_notas_video on public.social_clase_notas (video) where video is not null;
alter table public.social_clase_notas enable row level security;
revoke all on public.social_clase_notas from anon, authenticated;
grant select on public.social_clase_notas to authenticated;
drop policy if exists "notas clase: ver" on public.social_clase_notas;
create policy "notas clase: ver" on public.social_clase_notas for select to authenticated
  using (pro = (select auth.uid()) or cliente = (select auth.uid()));

create or replace function public.social_clase_guardar(p_reserva uuid, p_notas text, p_deberes text, p_video text)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); r social_reservas; nueva boolean;
begin
  select * into r from social_reservas where id = p_reserva;
  if not found or r.pro is distinct from yo or r.estado <> 'aceptada' or r.inicio > now() then raise exception 'no permitido'; end if;
  if p_video is not null and split_part(p_video, '/', 1) <> yo::text then raise exception 'no permitido'; end if;
  nueva := not exists (select 1 from social_clase_notas where reserva = p_reserva);
  insert into social_clase_notas (reserva, pro, cliente, notas, deberes, video)
  values (p_reserva, r.pro, r.cliente, left(coalesce(p_notas, ''), 2000), left(coalesce(p_deberes, ''), 1000), p_video)
  on conflict (reserva) do update set notas = excluded.notas, deberes = excluded.deberes, video = excluded.video, actualizado = now(),
    hechos = case when social_clase_notas.deberes = excluded.deberes then social_clase_notas.hechos else false end;
  if nueva then
    perform social_priv.social_aviso_reserva(r.cliente, yo, 'notas', 'Te ha dejado las notas de la clase: ', r);
  end if;
end $$;

create or replace function public.social_clase_hechos(p_reserva uuid, p_hechos boolean)
returns void language sql security definer set search_path = public as $$
  update social_clase_notas set hechos = coalesce(p_hechos, false) where reserva = p_reserva and cliente = auth.uid();
$$;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('clases', 'clases', false, 50000000, array['video/mp4', 'video/quicktime'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
drop policy if exists "clases: subir" on storage.objects;
create policy "clases: subir" on storage.objects for insert to authenticated
  with check (bucket_id = 'clases' and (storage.foldername(name))[1] = (select auth.uid())::text
              and exists (select 1 from public.social_pros p where p.user_id = (select auth.uid())));
drop policy if exists "clases: ver" on storage.objects;
create policy "clases: ver" on storage.objects for select to authenticated
  using (bucket_id = 'clases' and ((storage.foldername(name))[1] = (select auth.uid())::text
         or exists (select 1 from public.social_clase_notas n where n.video = objects.name and n.cliente = (select auth.uid()))));
drop policy if exists "clases: borrar" on storage.objects;
create policy "clases: borrar" on storage.objects for delete to authenticated
  using (bucket_id = 'clases' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- ═══ 2. Lista y perfil público ══════════════════════════════════════════════════════════════════════════════════════

drop function if exists public.social_pros_lista(text);
create or replace function public.social_pros_lista(p_rol text)
returns table (user_id uuid, rol text, nombre text, foto text, titulo text, club text, zona text, bio text, idiomas text,
               especialidades text[], anios int, precio int, tarifas jsonb, horario jsonb, bloqueos text[], visible boolean,
               nota numeric, resenas int, servicios int, usuario text, verificado boolean, web boolean, zona_horaria text)
language sql stable security definer set search_path = public as $$
  select p.user_id, p.rol, s.nombre, s.foto, p.titulo, p.club, p.zona, p.bio, p.idiomas, p.especialidades, p.anios, p.precio,
         p.tarifas, p.horario, p.bloqueos, p.visible,
         (select round(avg(n.nota)::numeric, 2) from social_resenas_pro n join social_reservas r on r.id = n.reserva where n.pro = p.user_id and r.rol = p.rol),
         (select count(*)::int from social_resenas_pro n join social_reservas r on r.id = n.reserva where n.pro = p.user_id and r.rol = p.rol),
         (select count(*)::int from social_reservas r where r.pro = p.user_id and r.rol = p.rol and r.estado = 'aceptada' and r.inicio < now()),
         s.usuario, p.verificado, p.web, p.zona_horaria
  from social_pros p join social_perfiles s on s.user_id = p.user_id
  where p.rol = p_rol and (p.visible or p.user_id = auth.uid()) and (p.web or auth.uid() is not null)
    and not coalesce(social_priv.social_bloqueo(p.user_id, auth.uid()), false)
  order by p.actualizado desc limit 200;
$$;
revoke execute on function public.social_pros_lista(text) from public;
grant execute on function public.social_pros_lista(text) to anon, authenticated;

-- banderin.es/pro/<usuario>: lo que el profesional publica de sí mismo. De las reseñas, solo la media (sin nombres).
create or replace function public.social_pro_publico(p_usuario text)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('usuario', s.usuario, 'nombre', s.nombre, 'foto', s.foto, 'perfiles', jsonb_agg(jsonb_build_object(
      'rol', p.rol, 'titulo', p.titulo, 'verificado', p.verificado, 'club', p.club, 'zona', p.zona, 'bio', p.bio, 'idiomas', p.idiomas,
      'especialidades', p.especialidades, 'anios', p.anios, 'precio', p.precio, 'tarifas', p.tarifas, 'dias', (select coalesce(jsonb_agg(k order by k), '[]') from jsonb_object_keys(p.horario) k),
      'nota', (select round(avg(n.nota)::numeric, 1) from social_resenas_pro n join social_reservas r on r.id = n.reserva where n.pro = p.user_id and r.rol = p.rol),
      'resenas', (select count(*) from social_resenas_pro n join social_reservas r on r.id = n.reserva where n.pro = p.user_id and r.rol = p.rol)) order by p.rol desc))
  from social_perfiles s join social_pros p on p.user_id = s.user_id
  where s.usuario = lower(p_usuario) and p.visible and p.web
  group by s.usuario, s.nombre, s.foto;
$$;
revoke execute on function public.social_pro_publico(text) from public;
grant execute on function public.social_pro_publico(text) to anon, authenticated;

-- La foto de un profesional que sale en la web se puede ver sin cuenta (el resto de fotos, no).
create or replace function public.social_foto_publica(ruta text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_perfiles s join social_pros p on p.user_id = s.user_id where s.foto = ruta and p.visible and p.web);
$$;
revoke execute on function public.social_foto_publica(text) from public;
grant execute on function public.social_foto_publica(text) to anon;
drop policy if exists "avatares: profesionales en la web" on storage.objects;
create policy "avatares: profesionales en la web" on storage.objects for select to anon
  using (bucket_id = 'avatares' and public.social_foto_publica(name));

-- ═══ 3. Partidas en directo para quien te sigue ═════════════════════════════════════════════════════════════════════

alter table public.social_juegos add column if not exists en_vivo boolean not null default false;   -- lo enciende quien organiza
grant insert (en_vivo), update (en_vivo) on public.social_juegos to authenticated;

create or replace function public.social_vivo_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  -- Solo quien organiza decide si se ve en directo.
  if auth.uid() is not null and auth.uid() is distinct from (select autor from social_partidas where id = new.partida) then
    new.en_vivo := case when tg_op = 'UPDATE' then old.en_vivo else false end;
  end if;
  return new;
end $$;
revoke execute on function public.social_vivo_guard() from public, anon, authenticated;
drop trigger if exists social_vivo_guard on public.social_juegos;
create trigger social_vivo_guard before insert or update on public.social_juegos for each row execute function public.social_vivo_guard();

-- Quien organiza, los aceptados y los que están en la tarjeta con su cuenta (social_juego_guard ya quita a quien no se deja).
create or replace function social_priv.social_quienes(pid uuid) returns uuid[]
language sql stable security definer set search_path = public as $$
  select array(select unnest(social_priv.social_jugadores(pid)) union
    select (x ->> 'u')::uuid from social_juegos j, jsonb_array_elements(j.jugadores) x
    where j.partida = pid and x ->> 'u' ~* '^[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}$');
$$;

-- ¿Puede ver `yo` esta partida en directo? Juega en ella, o sigue a quien juega (con la solicitud aceptada) y no hay bloqueos.
create or replace function social_priv.social_ve_vivo(yo uuid, pid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select yo is not null and exists (
    select 1 from social_partidas p join social_juegos j on j.partida = p.id, lateral (select social_priv.social_quienes(pid) js) q
    where p.id = pid
      and (yo = any (q.js)
           or (exists (select 1 from unnest(q.js) u where social_priv.social_sigue(yo, u))
               and not exists (select 1 from unnest(q.js) u where social_priv.social_bloqueo(yo, u))
               and ((not j.terminada and j.en_vivo) or (j.terminada and not p.oculta and social_priv.social_ve_partida(pid))))));
$$;

create or replace function public.social_en_vivo()
returns table (partida uuid, autor uuid, campo text, fecha date, terminada boolean, cuando timestamptz, sigo uuid[], marcador jsonb)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() id), c as (
    select p.id, p.autor, p.campo, p.fecha, j.terminada, social_priv.social_quienes(p.id) js,
           greatest(j.creado, j.actualizado, (select max(g.actualizado) from social_golpes g where g.partida = p.id)) cuando
    from social_partidas p join social_juegos j on j.partida = p.id
    where p.fecha >= current_date - 1)
  select c.id, c.autor, c.campo, c.fecha, c.terminada, c.cuando,
         (select coalesce(array_agg(u), '{}') from unnest(c.js) u where u = yo.id or social_priv.social_sigue(yo.id, u)), social_priv.social_marcador(c.id)
  from c, yo
  where c.cuando > now() - case when c.terminada then interval '24 hours' else interval '6 hours' end
    and social_priv.social_ve_vivo(yo.id, c.id)
  order by c.terminada, c.cuando desc limit 40;
$$;
revoke execute on function public.social_en_vivo() from public, anon;
grant execute on function public.social_en_vivo() to authenticated;

create or replace function public.social_vivo(pid uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select social_priv.social_marcador(pid) where social_priv.social_ve_vivo(auth.uid(), pid);
$$;
revoke execute on function public.social_vivo(uuid) from public, anon;
grant execute on function public.social_vivo(uuid) to authenticated;

-- ═══ 4. «Busco partida» ═════════════════════════════════════════════════════════════════════════════════════════════

create table if not exists public.social_busco (
  jugador    uuid primary key references auth.users (id) on delete cascade,
  dias       int[] not null default '{1,7}' check (cardinality(dias) between 1 and 7 and dias <@ array[1,2,3,4,5,6,7]),  -- 1 = domingo
  franja     text not null default 'todo' check (franja in ('todo', 'manana', 'tarde')),
  provincias text[] not null check (cardinality(provincias) between 1 and 10),
  hcp_min    numeric check (hcp_min between -10 and 54),   -- hándicap de quien organiza
  hcp_max    numeric check (hcp_max between -10 and 54),
  me_ven     boolean not null default true,                -- salgo en «Buscan partida»
  hasta      date not null default (current_date + 60),
  creado     timestamptz not null default now()
);
alter table public.social_busco enable row level security;
revoke all on public.social_busco from anon, authenticated;
grant select, insert, update, delete on public.social_busco to authenticated;
drop policy if exists "busco: el mío" on public.social_busco;
create policy "busco: el mío" on public.social_busco for all to authenticated
  using (jugador = (select auth.uid())) with check (jugador = (select auth.uid()) and hasta <= current_date + 90);

create or replace function public.social_buscan()
returns table (jugador uuid, dias int[], franja text, provincias text[], creado timestamptz)
language sql stable security definer set search_path = public as $$
  select b.jugador, b.dias, b.franja, b.provincias, b.creado
  from social_busco b join social_perfiles s on s.user_id = b.jugador
  where auth.uid() is not null and b.me_ven and s.visible and b.hasta >= current_date and b.jugador <> auth.uid()
    and social_priv.social_ve_perfil(auth.uid(), b.jugador)
    and exists (select 1 from social_perfiles yo left join social_busco mb on mb.jugador = yo.user_id
                where yo.user_id = auth.uid() and b.provincias && (coalesce(mb.provincias, '{}') || coalesce(yo.provincia, '')))
  order by b.creado desc limit 50;
$$;
revoke execute on function public.social_buscan() from public, anon;
grant execute on function public.social_buscan() to authenticated;

-- Se llama «zbusco» para ir después de social_push_trg: a quien ya se ha avisado por esa partida no se le repite.
create or replace function public.social_busco_trg() returns trigger language plpgsql security definer set search_path = public as $$
declare h numeric;
begin
  if new.oculta or new.cerrada or new.solo_amigos or social_priv.social_privado(new.autor) then return null; end if;
  select hcp into h from social_perfiles where user_id = new.autor;
  perform social_priv.social_push(array(
      select b.jugador from social_busco b join social_perfiles s on s.user_id = b.jugador
      where b.jugador <> new.autor and b.hasta >= new.fecha - 30 and b.hasta >= current_date
        and (extract(dow from new.fecha)::int + 1) = any (b.dias) and new.provincia = any (b.provincias)
        and (b.franja = 'todo' or new.hora is null or (b.franja = 'manana') = (new.hora < time '14:00'))
        and (h is null or ((b.hcp_min is null or h >= b.hcp_min) and (b.hcp_max is null or h <= b.hcp_max)))
        and (s.hcp is null or ((new.hcp_min is null or s.hcp >= new.hcp_min) and (new.hcp_max is null or s.hcp <= new.hcp_max)))
      limit 300),
    'busco', new.autor, '⛳️ Hay partida para ti',
    new.campo || ' · ' || to_char(new.fecha, 'DD/MM') || coalesce(' a las ' || to_char(new.hora, 'HH24:MI'), '') || ' · ' || social_priv.social_nombre(new.autor) || ' busca ' || new.plazas,
    'partida', new.id::text, 'pub:' || new.id, 86400);
  return null;
exception when others then raise warning 'social_busco_trg: %', sqlerrm; return null;
end $$;
revoke execute on function public.social_busco_trg() from public, anon, authenticated;
drop trigger if exists social_push_zbusco on public.social_partidas;
create trigger social_push_zbusco after insert on public.social_partidas for each row execute function public.social_busco_trg();

-- ═══ 5. La Pool: la liga de tus amigos ══════════════════════════════════════════════════════════════════════════════

create table if not exists public.social_pools (
  id       uuid primary key default gen_random_uuid(),
  nombre   text not null check (length(btrim(nombre)) between 2 and 40),
  dueno    uuid not null references auth.users (id) on delete cascade,
  codigo   text not null unique default upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)),
  desde    date not null default current_date,
  hasta    date not null default (current_date + 180),
  sistema  text not null default 'stableford' check (sistema in ('stableford', 'puesto')),
  mejores  int check (mejores between 1 and 50),          -- cuentan las N mejores; null = todas
  premio   text not null default '' check (length(premio) <= 60),
  creado   timestamptz not null default now(),
  check (hasta >= desde and hasta <= desde + 400)
);
create index if not exists social_pools_dueno on public.social_pools (dueno);
create table if not exists public.social_pool_miembros (
  pool     uuid not null references public.social_pools (id) on delete cascade,
  jugador  uuid not null references auth.users (id) on delete cascade,
  estado   text not null default 'dentro' check (estado in ('invitado', 'dentro')),
  creado   timestamptz not null default now(),
  primary key (pool, jugador)
);
create index if not exists social_pool_miembros_jugador on public.social_pool_miembros (jugador);
create table if not exists public.social_pool_partidas (
  pool     uuid not null references public.social_pools (id) on delete cascade,
  partida  uuid not null references public.social_partidas (id) on delete cascade,
  quien    uuid not null references auth.users (id) on delete cascade,
  creado   timestamptz not null default now(),
  primary key (pool, partida)
);
create index if not exists social_pool_partidas_partida on public.social_pool_partidas (partida);
create index if not exists social_pool_partidas_quien on public.social_pool_partidas (quien);
alter table public.social_pools enable row level security;
alter table public.social_pool_miembros enable row level security;
alter table public.social_pool_partidas enable row level security;
-- Todo pasa por las funciones de abajo.
revoke all on public.social_pools, public.social_pool_miembros, public.social_pool_partidas from anon, authenticated;

create or replace function social_priv.social_en_pool(p uuid, u uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_pool_miembros where pool = p and jugador = u and estado = 'dentro');
$$;

create or replace function public.social_pool_crear(p_nombre text, p_desde date, p_hasta date, p_sistema text, p_mejores int, p_premio text)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); nueva uuid;
begin
  if yo is null or not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  if (select count(*) from social_pools where dueno = yo) >= 10 then raise exception 'pool: demasiadas'; end if;
  insert into social_pools (nombre, dueno, desde, hasta, sistema, mejores, premio)
  values (btrim(p_nombre), yo, p_desde, p_hasta, p_sistema, p_mejores, left(coalesce(btrim(p_premio), ''), 60)) returning id into nueva;
  insert into social_pool_miembros (pool, jugador) values (nueva, yo);
  return nueva;
end $$;

create or replace function public.social_pool_editar(p uuid, p_nombre text, p_hasta date, p_mejores int, p_premio text)
returns void language plpgsql security definer set search_path = public as $$
begin
  update social_pools set nombre = btrim(p_nombre), hasta = p_hasta, mejores = p_mejores, premio = left(coalesce(btrim(p_premio), ''), 60)
  where id = p and dueno = auth.uid();
  if not found then raise exception 'no permitido'; end if;
end $$;

create or replace function public.social_pool_borrar(p uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  delete from social_pools where id = p and dueno = auth.uid();
  if not found then raise exception 'no permitido'; end if;
end $$;

-- Invita quien está dentro, a gente que sigue o que le sigue.
create or replace function public.social_pool_invitar(p uuid, p_jugadores uuid[])
returns int language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); u uuid; n int := 0; nom text;
begin
  if not social_priv.social_en_pool(p, yo) then raise exception 'no permitido'; end if;
  select nombre into nom from social_pools where id = p;
  foreach u in array coalesce(p_jugadores, '{}') loop
    if (select count(*) from social_pool_miembros where pool = p) >= 40 then raise exception 'pool: llena'; end if;
    if u <> yo and exists (select 1 from social_perfiles where user_id = u) and not social_priv.social_bloqueo(yo, u)
       and (social_priv.social_sigue(yo, u) or social_priv.social_sigue(u, yo)) then
      insert into social_pool_miembros (pool, jugador, estado) values (p, u, 'invitado') on conflict do nothing;
      if found then
        n := n + 1;
        perform social_priv.social_push(array[u], 'pool', yo, '🏆 ' || nom, social_priv.social_nombre(yo) || ' te invita a su Pool.', 'pool', p::text, 'pool:' || p, 86400);
      end if;
    end if;
  end loop;
  return n;
end $$;

create or replace function public.social_pool_entrar(p_codigo text)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); po social_pools;
begin
  if yo is null or not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  select * into po from social_pools where codigo = upper(btrim(p_codigo));
  if not found or social_priv.social_bloqueo(yo, po.dueno) then raise exception 'pool: codigo'; end if;
  if (select count(*) from social_pool_miembros where pool = po.id) >= 40 and not exists (select 1 from social_pool_miembros where pool = po.id and jugador = yo) then raise exception 'pool: llena'; end if;
  insert into social_pool_miembros (pool, jugador) values (po.id, yo) on conflict (pool, jugador) do update set estado = 'dentro';
  return po.id;
end $$;

create or replace function public.social_pool_responder(p uuid, p_si boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_si then update social_pool_miembros set estado = 'dentro' where pool = p and jugador = auth.uid();
  else delete from social_pool_miembros where pool = p and jugador = auth.uid() and estado = 'invitado'; end if;
end $$;

-- Salirse, o que quien la creó saque a alguien. Quien la creó no se sale: la borra.
create or replace function public.social_pool_quitar(p uuid, p_jugador uuid)
returns void language plpgsql security definer set search_path = public as $$
declare d uuid;
begin
  select dueno into d from social_pools where id = p;
  if d is null or auth.uid() is null or p_jugador = d or auth.uid() not in (p_jugador, d) then raise exception 'no permitido'; end if;
  delete from social_pool_miembros where pool = p and jugador = p_jugador;
  delete from social_pool_partidas pp where pp.pool = p and pp.quien = p_jugador
    and not exists (select 1 from social_pool_miembros m where m.pool = p and m.jugador = any (social_priv.social_quienes(pp.partida)));
end $$;

create or replace function public.social_pool_sumar(p uuid, p_partida uuid, p_quitar boolean default false)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); po social_pools; f date;
begin
  if not social_priv.social_en_pool(p, yo) then raise exception 'no permitido'; end if;
  select * into po from social_pools where id = p;
  if p_quitar then
    delete from social_pool_partidas where pool = p and partida = p_partida and (quien = yo or po.dueno = yo);
    return;
  end if;
  select fecha into f from social_partidas where id = p_partida;
  if f is null or not (yo = any (social_priv.social_quienes(p_partida))) then raise exception 'no permitido'; end if;
  if f not between po.desde and po.hasta then raise exception 'pool: fuera de temporada'; end if;
  if (select count(*) from social_pool_partidas where pool = p) >= 300 then raise exception 'limite'; end if;
  insert into social_pool_partidas (pool, partida, quien) values (p, p_partida, yo) on conflict do nothing;
  if found then
    perform social_priv.social_push(array(select jugador from social_pool_miembros where pool = p and estado = 'dentro'), 'pool', yo, '🏆 ' || po.nombre,
      social_priv.social_nombre(yo) || ' ha sumado una partida.', 'pool', p::text, 'pool-partida:' || p, 3600);
  end if;
end $$;

create or replace function public.social_pools_mias() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(to_jsonb(po) || jsonb_build_object('estado', m.estado,
      'miembros', (select jsonb_agg(jsonb_build_object('jugador', x.jugador, 'estado', x.estado) order by x.creado) from social_pool_miembros x where x.pool = po.id),
      'partidas', (select count(*) from social_pool_partidas pp where pp.pool = po.id)) order by po.creado desc), '[]')
  from social_pool_miembros m join social_pools po on po.id = m.pool where m.jugador = auth.uid();
$$;

-- Tarjetas de la temporada: la app hace la clasificación con el mismo motor de siempre.
create or replace function public.social_pool_tarjetas(p uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('partida', pa.id, 'fecha', pa.fecha, 'campo', pa.campo, 'quien', pp.quien, 'tarjeta', social_priv.social_marcador(pa.id)) order by pa.fecha desc, pp.creado desc), '[]')
  from social_pool_partidas pp join social_partidas pa on pa.id = pp.partida
  where pp.pool = p and social_priv.social_en_pool(p, auth.uid());
$$;

do $$ declare f text; begin
  foreach f in array array['social_bono_pedir(uuid,text,text)', 'social_bono_estado(uuid,text)', 'social_bonos_mios()', 'social_titulo_pedir(text,text)',
    'social_clase_guardar(uuid,text,text,text)', 'social_clase_hechos(uuid,boolean)', 'social_pool_crear(text,date,date,text,int,text)',
    'social_pool_editar(uuid,text,date,int,text)', 'social_pool_borrar(uuid)', 'social_pool_invitar(uuid,uuid[])', 'social_pool_entrar(text)',
    'social_pool_responder(uuid,boolean)', 'social_pool_quitar(uuid,uuid)', 'social_pool_sumar(uuid,uuid,boolean)', 'social_pools_mias()', 'social_pool_tarjetas(uuid)'] loop
    execute 'revoke execute on function public.' || f || ' from public, anon';
    execute 'grant execute on function public.' || f || ' to authenticated';
  end loop;
end $$;

-- ═══ 6. Tareas cada 15 minutos: caducar solicitudes y recordar las de mañana ════════════════════════════════════════

create or replace function social_priv.social_tareas() returns void language plpgsql security definer set search_path = public as $$
declare r social_reservas;
begin
  for r in update social_reservas x set estado = 'caducada' where x.estado = 'pendiente' and not social_priv.social_reserva_viva(x) returning * loop
    perform social_priv.social_aviso_reserva(r.cliente, r.pro, 'caducada', 'No ha contestado a tiempo. Prueba otra hora: ', r);
  end loop;
  -- El día antes, en horas normales, y no si se acaba de confirmar.
  if extract(hour from now() at time zone 'Europe/Madrid') between 9 and 21 then
    for r in update social_reservas x set recordado = now()
             where x.estado = 'aceptada' and x.recordado is null and x.inicio between now() + interval '1 hour' and now() + interval '24 hours'
               and coalesce(x.aceptada_en, x.creado) < now() - interval '3 hours' returning * loop
      perform social_priv.social_aviso_reserva(r.cliente, r.pro, 'recordatorio', '⏰ Te espera: ', r);
      perform social_priv.social_aviso_reserva(r.pro, r.cliente, 'recordatorio', '⏰ Tienes: ', r);
    end loop;
  end if;
end $$;

revoke execute on function social_priv.social_tareas(), social_priv.social_titulo_resolver(text, text, boolean),
  social_priv.social_correo_reserva(uuid, text, uuid, text, text, text), social_priv.social_aviso_reserva(uuid, uuid, text, text, public.social_reservas),
  social_priv.social_bono_gastadas(uuid), social_priv.social_en_pool(uuid, uuid), social_priv.social_quienes(uuid), social_priv.social_ve_vivo(uuid, uuid) from public, anon, authenticated;

create extension if not exists pg_cron;
select cron.schedule('banderin-reservas', '*/15 * * * *', 'select social_priv.social_tareas()');
