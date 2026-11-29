-- Banderín Social · Tarjetas de los campos propuestas por los jugadores (par y hándicap de cada hoyo).
-- Ejecutar UNA vez en Supabase → SQL Editor. Se puede repetir sin romper nada.
--
-- Las tarjetas base salen de OpenStreetMap (site/data/tarjetas.json, pipeline/tarjetas.py).
-- Cuando un jugador corrige o completa la tarjeta de su campo dentro de una partida, puede proponerla aquí.
-- Una propuesta pasa a ser la tarjeta del campo para todos cuando:
--   · dos jugadores distintos proponen exactamente la misma tarjeta (mismo par y hándicap en los 18 hoyos), o
--   · Juan marca «aprobada» en Supabase → Table Editor → social_tarjetas.
-- Nadie ve quién propuso qué: la función pública solo devuelve la tarjeta y cuántos coinciden.

create table if not exists public.social_tarjetas (
  id        bigint generated always as identity primary key,
  campo     text not null check (char_length(campo) between 3 and 80),     -- id de tarjetas.json o «club:<nombre del club>»
  club      text not null check (char_length(club) between 2 and 120),
  rec       text check (char_length(rec) <= 60),                           -- recorrido (A, Norte, Duchess…) o null
  par       smallint[] not null check (cardinality(par) in (9, 18) and 3 <= all (par) and 6 >= all (par)),
  si        smallint[] not null check (cardinality(si) = cardinality(par) and 1 <= all (si) and 18 >= all (si)),
  autor     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  aprobada  boolean not null default false,
  creado    timestamptz not null default now(),
  unique (campo, autor)
);
create index if not exists social_tarjetas_campo on public.social_tarjetas (campo);

alter table public.social_tarjetas enable row level security;
revoke all on public.social_tarjetas from anon, authenticated;
grant select, delete on public.social_tarjetas to authenticated;
grant insert (campo, club, rec, par, si), update (campo, club, rec, par, si) on public.social_tarjetas to authenticated;  -- «aprobada» solo desde Supabase

drop policy if exists "tarjetas: las mías" on public.social_tarjetas;
create policy "tarjetas: las mías" on public.social_tarjetas for all to authenticated
  using (autor = auth.uid()) with check (autor = auth.uid());

-- Máximo 30 propuestas al día por persona (evita que alguien llene la tabla)
create or replace function public.social_tarjetas_limite() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.social_tarjetas where autor = new.autor and creado > now() - interval '1 day') >= 30 then
    raise exception 'Demasiadas tarjetas hoy. Prueba mañana.';
  end if;
  new.aprobada := false; new.creado := now();
  return new;
end $$;
drop trigger if exists social_tarjetas_limite on public.social_tarjetas;
create trigger social_tarjetas_limite before insert on public.social_tarjetas for each row execute function public.social_tarjetas_limite();

-- Al cambiar una propuesta deja de estar aprobada (hay que volver a revisarla)
create or replace function public.social_tarjetas_cambio() returns trigger language plpgsql as $$
begin
  if new.par is distinct from old.par or new.si is distinct from old.si then new.aprobada := false; new.creado := now(); end if;
  return new;
end $$;
drop trigger if exists social_tarjetas_cambio on public.social_tarjetas;
create trigger social_tarjetas_cambio before update on public.social_tarjetas for each row execute function public.social_tarjetas_cambio();

-- Pública: tarjetas validadas (2 jugadores iguales o aprobada por Juan). Sin autores.
create or replace function public.social_tarjetas_validadas()
returns table (campo text, club text, rec text, par smallint[], si smallint[], votos int, aprobada boolean)
language sql stable security definer set search_path = public as $$
  select distinct on (t.campo) t.campo, min(t.club), min(t.rec), t.par, t.si, count(distinct t.autor)::int, bool_or(t.aprobada)
  from public.social_tarjetas t
  group by t.campo, t.par, t.si
  having count(distinct t.autor) >= 2 or bool_or(t.aprobada)
  order by t.campo, bool_or(t.aprobada) desc, count(distinct t.autor) desc
$$;
revoke all on function public.social_tarjetas_validadas() from public;
grant execute on function public.social_tarjetas_validadas() to anon, authenticated;

-- El campo de cada juego guarda ahora también las barras (slope y VC): más margen de tamaño
alter table public.social_juegos drop constraint if exists social_juegos_campo_check;
alter table public.social_juegos add constraint social_juegos_campo_check check (jsonb_typeof(campo) = 'object' and length(campo::text) <= 1500);
