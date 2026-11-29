-- Banderín Social · Juego en directo dentro de una partida (modalidad, golpes hoyo a hoyo, marcador).
-- Ejecutar UNA vez en Supabase → SQL Editor, después de db/social.sql. Se puede repetir sin romper nada.
-- Seguridad igual que el chat: solo quien organiza y los jugadores aceptados leen y apuntan.
-- Fuera de la partida solo se ve si alguien de dentro crea el enlace en directo (social_juego_publico),
-- y aun así sin cuentas ni datos personales: nombres tal como los escribieron, hándicap y golpes.

-- ───────── El juego de cada partida (uno por partida) ─────────
create table if not exists public.social_juegos (
  partida    uuid primary key references public.social_partidas (id) on delete cascade,
  modalidad  text not null check (modalidad in ('match','nassau','sindicato','stableford','medal','skins','mejorbola','fbstable','mejorpeor','sumamejor','vegas','sixes')),
  juegan     text check (char_length(juegan) <= 60),
  -- [{"n":"Juan","h":12,"p":0,"u":"<uuid o null>"}] · entre 2 y 4 jugadores
  jugadores  jsonb not null check (jsonb_typeof(jugadores) = 'array' and jsonb_array_length(jugadores) between 2 and 4 and length(jugadores::text) <= 1200),
  -- {"par":[18 números], "si":[18 números]} · par y hándicap de cada hoyo
  campo      jsonb not null check (jsonb_typeof(campo) = 'object' and length(campo::text) <= 600),
  terminada  boolean not null default false,
  resultado  text check (char_length(resultado) <= 140),
  publico    uuid unique,          -- enlace para seguirlo sin cuenta; null = privado
  creado     timestamptz not null default now(),
  actualizado timestamptz not null default now()
);

-- ───────── Golpes: una fila por jugador y hoyo (así dos móviles no se pisan) ─────────
create table if not exists public.social_golpes (
  partida   uuid not null references public.social_juegos (partida) on delete cascade,
  jugador   smallint not null check (jugador between 0 and 3),
  hoyo      smallint not null check (hoyo between 1 and 18),
  golpes    smallint not null check (golpes between 1 and 15),
  autor     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  actualizado timestamptz not null default now(),
  primary key (partida, jugador, hoyo)
);

-- ───────── Guardas: quién escribe y límites ─────────
create or replace function public.social_juego_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if not social_priv.social_en_partida(new.partida, auth.uid()) then raise exception 'no permitido'; end if;
  if tg_op = 'UPDATE' then new.partida := old.partida; new.creado := old.creado; end if;
  new.actualizado := now();
  if jsonb_array_length(new.campo -> 'par') <> 18 or jsonb_array_length(new.campo -> 'si') <> 18 then raise exception 'campo'; end if;
  return new;
end $$;
drop trigger if exists social_juego_guard on public.social_juegos;
create trigger social_juego_guard before insert or update on public.social_juegos for each row execute function public.social_juego_guard();

create or replace function public.social_golpe_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if not social_priv.social_en_partida(new.partida, auth.uid()) then raise exception 'no permitido'; end if;
  if new.jugador >= (select jsonb_array_length(jugadores) from social_juegos where partida = new.partida) then raise exception 'jugador'; end if;
  new.autor := auth.uid(); new.actualizado := now();
  return new;
end $$;
drop trigger if exists social_golpe_guard on public.social_golpes;
create trigger social_golpe_guard before insert or update on public.social_golpes for each row execute function public.social_golpe_guard();

-- ───────── Reglas de seguridad por filas ─────────
alter table public.social_juegos enable row level security;
alter table public.social_golpes enable row level security;
revoke all on public.social_juegos, public.social_golpes from anon, authenticated;
grant select, insert, delete on public.social_juegos to authenticated;
grant update (partida, modalidad, juegan, jugadores, campo, terminada, resultado, publico) on public.social_juegos to authenticated;  -- «partida» por el upsert; la guarda no deja cambiarla
grant select, insert, delete on public.social_golpes to authenticated;
grant update (partida, jugador, hoyo, golpes) on public.social_golpes to authenticated;  -- el upsert reescribe la clave; la guarda comprueba la partida

drop policy if exists "juegos: los de la partida" on public.social_juegos;
create policy "juegos: los de la partida" on public.social_juegos for all to authenticated
  using (social_priv.social_en_partida(partida, (select auth.uid())))
  with check (social_priv.social_en_partida(partida, (select auth.uid())));
drop policy if exists "golpes: los de la partida" on public.social_golpes;
create policy "golpes: los de la partida" on public.social_golpes for all to authenticated
  using (social_priv.social_en_partida(partida, (select auth.uid())))
  with check (social_priv.social_en_partida(partida, (select auth.uid())));

-- ───────── Enlace en directo (sin cuenta): solo con el código, sin ids de usuario ─────────
create or replace function public.social_juego_publico(t uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'modalidad', j.modalidad, 'juegan', j.juegan, 'terminada', j.terminada, 'resultado', j.resultado, 'campo', j.campo,
    'jugadores', (select coalesce(jsonb_agg(jsonb_build_object('n', x ->> 'n', 'h', x -> 'h', 'p', x -> 'p') order by o), '[]') from jsonb_array_elements(j.jugadores) with ordinality as e(x, o)),
    'club', p.campo, 'fecha', p.fecha, 'actualizado', j.actualizado,
    'golpes', (select coalesce(jsonb_agg(jsonb_build_array(g.jugador, g.hoyo, g.golpes)), '[]') from social_golpes g where g.partida = j.partida))
  from social_juegos j join social_partidas p on p.id = j.partida
  where t is not null and j.publico = t;
$$;
revoke execute on function public.social_juego_publico(uuid) from public;
grant execute on function public.social_juego_publico(uuid) to anon, authenticated;
revoke execute on function public.social_juego_guard(), public.social_golpe_guard() from public, anon, authenticated;

-- DESHACER: drop table public.social_golpes, public.social_juegos cascade; drop function public.social_juego_publico(uuid), public.social_juego_guard(), public.social_golpe_guard();
