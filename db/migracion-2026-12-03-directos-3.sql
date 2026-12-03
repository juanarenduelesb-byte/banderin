-- Banderín Social · Reacciones a mensajes directos (una por persona y mensaje, como en WhatsApp e Instagram).
-- Ejecutar después de migracion-2026-12-03-directos-2.sql.

create table if not exists public.social_directo_reacciones (
  mensaje bigint not null references public.social_directos (id) on delete cascade,
  quien   uuid not null default auth.uid() references auth.users (id) on delete cascade,
  emoji   text not null check (emoji in ('👍', '❤️', '😂', '😮', '😢', '⛳')),
  creado  timestamptz not null default now(),
  primary key (mensaje, quien)
);

alter table public.social_directo_reacciones enable row level security;
revoke all on public.social_directo_reacciones from anon, authenticated;
grant select, insert, delete on public.social_directo_reacciones to authenticated;
grant update (emoji) on public.social_directo_reacciones to authenticated;

create or replace function social_priv.directo_mio(m bigint) returns boolean
  language sql stable security definer set search_path = public as $$
  select exists (select 1 from social_directos d where d.id = m and (d.de = auth.uid() or d.para = auth.uid()))
$$;
revoke execute on function social_priv.directo_mio(bigint) from public, anon;
grant execute on function social_priv.directo_mio(bigint) to authenticated;

drop policy if exists "reacciones: ver" on public.social_directo_reacciones;
create policy "reacciones: ver" on public.social_directo_reacciones for select to authenticated
  using (social_priv.directo_mio(mensaje));
drop policy if exists "reacciones: poner" on public.social_directo_reacciones;
create policy "reacciones: poner" on public.social_directo_reacciones for insert to authenticated
  with check (quien = (select auth.uid()) and social_priv.directo_mio(mensaje));
drop policy if exists "reacciones: cambiar" on public.social_directo_reacciones;
create policy "reacciones: cambiar" on public.social_directo_reacciones for update to authenticated
  using (quien = (select auth.uid())) with check (quien = (select auth.uid()));
drop policy if exists "reacciones: quitar" on public.social_directo_reacciones;
create policy "reacciones: quitar" on public.social_directo_reacciones for delete to authenticated
  using (quien = (select auth.uid()));
