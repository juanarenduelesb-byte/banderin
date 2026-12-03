-- Banderín Social · Mensajes directos (uno a uno), como los de Instagram.
-- Ejecutar después de migracion-2026-12-01-avisos.sql (usa social_priv.social_push y social_priv.social_bloqueo).
-- Cada mensaje lo ven solo quien lo manda y quien lo recibe. Se puede adjuntar una vuelta del feed (ref = id de la partida).

create table if not exists public.social_directos (
  id      bigint generated always as identity primary key,
  de      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  para    uuid not null references auth.users (id) on delete cascade,
  texto   text not null default '' check (length(texto) <= 1000),
  adjunto text check (adjunto is null or length(adjunto) <= 200),
  ref     uuid,
  creado  timestamptz not null default now(),
  leido   timestamptz,
  check (de <> para),
  check (length(texto) > 0 or adjunto is not null)
);
create index if not exists social_directos_para on public.social_directos (para, creado desc);
create index if not exists social_directos_de on public.social_directos (de, creado desc);

alter table public.social_directos enable row level security;
revoke all on public.social_directos from anon, authenticated;
grant select, insert, delete on public.social_directos to authenticated;
grant update (leido) on public.social_directos to authenticated;

drop policy if exists "directos: los míos" on public.social_directos;
create policy "directos: los míos" on public.social_directos for select to authenticated
  using (de = (select auth.uid()) or para = (select auth.uid()));

drop policy if exists "directos: escribir" on public.social_directos;
create policy "directos: escribir" on public.social_directos for insert to authenticated
  with check (de = (select auth.uid()) and not social_priv.social_bloqueo(para, (select auth.uid())));

drop policy if exists "directos: marcar leído" on public.social_directos;
create policy "directos: marcar leído" on public.social_directos for update to authenticated
  using (para = (select auth.uid())) with check (para = (select auth.uid()));

drop policy if exists "directos: borrar los míos" on public.social_directos;
create policy "directos: borrar los míos" on public.social_directos for delete to authenticated
  using (de = (select auth.uid()));

-- Como mucho 300 mensajes al día por persona (antispam).
create or replace function public.social_directo_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.de := auth.uid();
  new.creado := now();
  new.leido := null;
  if new.de is null then raise exception 'no permitido'; end if;
  if (select count(*) from social_directos where de = new.de and creado > now() - interval '1 day') >= 300 then
    raise exception 'limite';
  end if;
  return new;
end $$;
drop trigger if exists social_directo_guard on public.social_directos;
create trigger social_directo_guard before insert on public.social_directos for each row execute function public.social_directo_guard();
revoke execute on function public.social_directo_guard() from public, anon, authenticated;

-- Aviso push a quien lo recibe (tipo «mensaje», el mismo interruptor que los chats de partida).
create or replace function public.social_directo_push() returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform social_priv.social_push(array[new.para], 'mensaje', new.de, social_priv.social_nombre(new.de),
    case when new.texto <> '' then new.texto else 'Te ha enviado: ' || coalesce(new.adjunto, 'algo') end,
    'directo', new.de::text, 'dm:' || new.de, 60);
  return new;
exception when others then
  raise warning 'social_directo_push: %', sqlerrm;
  return new;
end $$;
drop trigger if exists social_directo_push on public.social_directos;
create trigger social_directo_push after insert on public.social_directos for each row execute function public.social_directo_push();
revoke execute on function public.social_directo_push() from public, anon, authenticated;
