-- Banderín Social · Profesores y caddies (perfiles profesionales, reservas y reseñas).
-- Ejecutar después de migracion-2026-12-01-avisos.sql (usa social_priv.social_push y social_priv.social_nombre).
-- El pago se hace en el campo: aquí no se cobra nada. El chat con el profesional usa social_directos.

create table if not exists public.social_pros (
  user_id       uuid not null references auth.users (id) on delete cascade,
  rol           text not null check (rol in ('profesor', 'caddie')),
  titulo        text not null default '' check (length(titulo) <= 80),
  club          text not null default '' check (length(club) <= 120),
  zona          text not null default '' check (length(zona) <= 60),
  bio           text not null default '' check (length(bio) <= 600),
  idiomas       text not null default 'Español' check (length(idiomas) <= 80),
  especialidades text[] not null default '{}' check (cardinality(especialidades) <= 8),
  anios         int not null default 0 check (anios between 0 and 70),
  precio        int not null default 50 check (precio between 5 and 2000),
  tarifas       jsonb not null default '[]'::jsonb check (jsonb_typeof(tarifas) = 'array' and jsonb_array_length(tarifas) <= 10),
  -- Horas libres de cada día de la semana: {"1":[9,10,17], ...} (1 = domingo … 7 = sábado, como Calendar de iOS).
  horario       jsonb not null default '{}'::jsonb check (jsonb_typeof(horario) = 'object'),
  -- Días-hora concretos bloqueados: '2026-12-23T17'.
  bloqueos      text[] not null default '{}' check (cardinality(bloqueos) <= 400),
  visible       boolean not null default true,
  creado        timestamptz not null default now(),
  actualizado   timestamptz not null default now(),
  primary key (user_id, rol)
);
create index if not exists social_pros_rol on public.social_pros (rol, visible);

alter table public.social_pros enable row level security;
revoke all on public.social_pros from anon, authenticated;
grant select, insert, update, delete on public.social_pros to authenticated;

drop policy if exists "pros: ver" on public.social_pros;
create policy "pros: ver" on public.social_pros for select to authenticated
  using (visible or user_id = (select auth.uid()));
drop policy if exists "pros: el mío" on public.social_pros;
create policy "pros: el mío" on public.social_pros for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create or replace function public.social_pro_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.user_id := auth.uid();
  new.actualizado := now();
  if tg_op = 'INSERT' then new.creado := now(); end if;
  if new.user_id is null then raise exception 'no permitido'; end if;
  if not exists (select 1 from social_perfiles where user_id = new.user_id) then raise exception 'perfil: falta'; end if;
  return new;
end $$;
drop trigger if exists social_pro_guard on public.social_pros;
create trigger social_pro_guard before insert or update on public.social_pros for each row execute function public.social_pro_guard();
revoke execute on function public.social_pro_guard() from public, anon, authenticated;

-- Reservas: el cliente la pide (pendiente) y el profesional la acepta o la rechaza.
create table if not exists public.social_reservas (
  id        uuid primary key default gen_random_uuid(),
  pro       uuid not null references auth.users (id) on delete cascade,
  rol       text not null check (rol in ('profesor', 'caddie')),
  cliente   uuid not null references auth.users (id) on delete cascade,
  inicio    timestamptz not null,
  minutos   int not null check (minutos between 15 and 720),
  concepto  text not null check (length(concepto) between 1 and 80),
  lugar     text not null default '' check (length(lugar) <= 120),
  precio    int not null check (precio between 0 and 5000),
  nota      text not null default '' check (length(nota) <= 300),
  estado    text not null default 'pendiente' check (estado in ('pendiente', 'aceptada', 'rechazada', 'cancelada')),
  creado    timestamptz not null default now(),
  check (pro <> cliente)
);
create index if not exists social_reservas_pro on public.social_reservas (pro, inicio);
create index if not exists social_reservas_cliente on public.social_reservas (cliente, inicio);

alter table public.social_reservas enable row level security;
revoke all on public.social_reservas from anon, authenticated;
grant select on public.social_reservas to authenticated;

drop policy if exists "reservas: las mías" on public.social_reservas;
create policy "reservas: las mías" on public.social_reservas for select to authenticated
  using (pro = (select auth.uid()) or cliente = (select auth.uid()));

-- Huecos ocupados de un profesional (sin decir de quién): para pintar su agenda.
create or replace function public.social_pro_ocupado(p uuid, desde timestamptz, hasta timestamptz)
returns table (inicio timestamptz, minutos int) language sql stable security definer set search_path = public as $$
  select r.inicio, r.minutos from social_reservas r
  where r.pro = p and r.estado in ('pendiente', 'aceptada') and r.inicio < hasta and r.inicio + make_interval(mins => r.minutos) > desde
    and hasta - desde <= interval '45 days';
$$;
revoke execute on function public.social_pro_ocupado(uuid, timestamptz, timestamptz) from public, anon;
grant execute on function public.social_pro_ocupado(uuid, timestamptz, timestamptz) to authenticated;

create or replace function public.social_reservar(p_pro uuid, p_rol text, p_inicio timestamptz, p_minutos int,
                                                  p_concepto text, p_precio int, p_nota text)
returns uuid language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); pr social_pros; nueva uuid; cuando text;
begin
  if yo is null then raise exception 'no permitido'; end if;
  if yo = p_pro then raise exception 'reserva: propia'; end if;
  if not exists (select 1 from social_perfiles where user_id = yo) then raise exception 'perfil: falta'; end if;
  select * into pr from social_pros where user_id = p_pro and rol = p_rol and visible;
  if not found then raise exception 'reserva: no disponible'; end if;
  if p_inicio < now() - interval '10 minutes' or p_inicio > now() + interval '120 days' then raise exception 'fecha'; end if;
  if social_priv.social_bloqueo(p_pro, yo) then raise exception 'no permitido'; end if;
  if exists (select 1 from social_reservas r where r.pro = p_pro and r.estado in ('pendiente', 'aceptada')
             and r.inicio < p_inicio + make_interval(mins => p_minutos) and r.inicio + make_interval(mins => r.minutos) > p_inicio) then
    raise exception 'reserva: ocupado';
  end if;
  if (select count(*) from social_reservas where cliente = yo and creado > now() - interval '1 day') >= 15 then raise exception 'limite'; end if;

  insert into social_reservas (pro, rol, cliente, inicio, minutos, concepto, lugar, precio, nota)
  values (p_pro, p_rol, yo, p_inicio, p_minutos, left(p_concepto, 80), pr.club, greatest(p_precio, 0), left(coalesce(p_nota, ''), 300))
  returning id into nueva;

  cuando := to_char(p_inicio at time zone 'Europe/Madrid', 'DD/MM HH24:MI');
  perform social_priv.social_push(array[p_pro], 'mensaje', yo, social_priv.social_nombre(yo),
    'Quiere reservar: ' || p_concepto || ' · ' || cuando, 'directo', yo::text, 'dm:' || yo, 0);
  return nueva;
end $$;
revoke execute on function public.social_reservar(uuid, text, timestamptz, int, text, int, text) from public, anon;
grant execute on function public.social_reservar(uuid, text, timestamptz, int, text, int, text) to authenticated;

-- El profesional acepta o rechaza; cualquiera de los dos puede cancelar.
create or replace function public.social_reserva_estado(p_id uuid, p_estado text)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); r social_reservas; otro uuid; txt text;
begin
  select * into r from social_reservas where id = p_id;
  if not found or yo is null or yo not in (r.pro, r.cliente) then raise exception 'no permitido'; end if;
  if p_estado in ('aceptada', 'rechazada') then
    if yo <> r.pro or r.estado <> 'pendiente' then raise exception 'no permitido'; end if;
  elsif p_estado = 'cancelada' then
    if r.estado not in ('pendiente', 'aceptada') then raise exception 'no permitido'; end if;
  else
    raise exception 'no permitido';
  end if;
  update social_reservas set estado = p_estado where id = p_id;
  otro := case when yo = r.pro then r.cliente else r.pro end;
  txt := case p_estado when 'aceptada' then 'Ha aceptado tu reserva: ' when 'rechazada' then 'No puede en esa hora: ' else 'Ha cancelado la reserva: ' end
         || r.concepto || ' · ' || to_char(r.inicio at time zone 'Europe/Madrid', 'DD/MM HH24:MI');
  perform social_priv.social_push(array[otro], 'mensaje', yo, social_priv.social_nombre(yo), txt, 'directo', yo::text, 'reserva-estado:' || p_id, 0);
end $$;
revoke execute on function public.social_reserva_estado(uuid, text) from public, anon;
grant execute on function public.social_reserva_estado(uuid, text) to authenticated;

-- Reseñas: solo quien tuvo una reserva aceptada que ya ha empezado, una por reserva.
create table if not exists public.social_resenas_pro (
  reserva  uuid primary key references public.social_reservas (id) on delete cascade,
  pro      uuid not null references auth.users (id) on delete cascade,
  autor    uuid not null references auth.users (id) on delete cascade,
  nota     int not null check (nota between 1 and 5),
  texto    text not null default '' check (length(texto) <= 500),
  creado   timestamptz not null default now()
);
create index if not exists social_resenas_pro_pro on public.social_resenas_pro (pro, creado desc);
alter table public.social_resenas_pro enable row level security;
revoke all on public.social_resenas_pro from anon, authenticated;
grant select on public.social_resenas_pro to authenticated;
drop policy if exists "reseñas pro: ver" on public.social_resenas_pro;
create policy "reseñas pro: ver" on public.social_resenas_pro for select to authenticated using (true);

create or replace function public.social_resenar_pro(p_reserva uuid, p_nota int, p_texto text)
returns void language plpgsql security definer set search_path = public as $$
declare yo uuid := auth.uid(); r social_reservas;
begin
  select * into r from social_reservas where id = p_reserva;
  if not found or r.cliente is distinct from yo or r.estado <> 'aceptada' or r.inicio > now() then raise exception 'no permitido'; end if;
  insert into social_resenas_pro (reserva, pro, autor, nota, texto) values (p_reserva, r.pro, yo, least(greatest(p_nota, 1), 5), left(coalesce(p_texto, ''), 500))
  on conflict (reserva) do update set nota = excluded.nota, texto = excluded.texto, creado = now();
end $$;
revoke execute on function public.social_resenar_pro(uuid, int, text) from public, anon;
grant execute on function public.social_resenar_pro(uuid, int, text) to authenticated;

-- Lista para la app: perfil profesional + nombre/foto + nota media.
create or replace function public.social_pros_lista(p_rol text)
returns table (user_id uuid, rol text, nombre text, foto text, titulo text, club text, zona text, bio text, idiomas text,
               especialidades text[], anios int, precio int, tarifas jsonb, horario jsonb, bloqueos text[], visible boolean,
               nota numeric, resenas int, servicios int)
language sql stable security definer set search_path = public as $$
  select p.user_id, p.rol, s.nombre, s.foto, p.titulo, p.club, p.zona, p.bio, p.idiomas, p.especialidades, p.anios, p.precio,
         p.tarifas, p.horario, p.bloqueos, p.visible,
         (select round(avg(n.nota)::numeric, 2) from social_resenas_pro n where n.pro = p.user_id),
         (select count(*)::int from social_resenas_pro n where n.pro = p.user_id),
         (select count(*)::int from social_reservas r where r.pro = p.user_id and r.estado = 'aceptada' and r.inicio < now())
  from social_pros p join social_perfiles s on s.user_id = p.user_id
  where p.rol = p_rol and (p.visible or p.user_id = auth.uid())
    and not social_priv.social_bloqueo(p.user_id, auth.uid())
  order by p.actualizado desc limit 200;
$$;
revoke execute on function public.social_pros_lista(text) from public, anon;
grant execute on function public.social_pros_lista(text) to authenticated;
