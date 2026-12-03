-- Banderín Social · Fotos de una vuelta (hasta 4 por jugador y vuelta), en el feed y en el perfil.
-- Ejecutar después de migracion-2026-12-01-red.sql. Se puede repetir sin romper nada.
-- Las ve quien ve la vuelta (misma regla que los me gusta y los comentarios). Se guardan sin ubicación GPS.

create table if not exists public.social_fotos (
  id      bigint generated always as identity primary key,
  partida uuid not null references public.social_partidas (id) on delete cascade,
  autor   uuid not null default auth.uid() references auth.users (id) on delete cascade,
  ruta    text not null unique,
  ancho   smallint not null check (ancho between 100 and 4000),
  alto    smallint not null check (alto between 100 and 4000),
  orden   smallint not null default 0 check (orden between 0 and 3),
  creado  timestamptz not null default now(),
  check (ruta ~ ('^' || autor::text || '/[0-9]{10,16}\.jpg$'))
);
create index if not exists social_fotos_partida on public.social_fotos (partida, orden, id);
create index if not exists social_fotos_autor on public.social_fotos (autor, creado desc);

create or replace function public.social_foto_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.autor := auth.uid(); new.creado := now();
  if new.autor is null or not social_priv.social_tiene_perfil(new.autor) then raise exception 'perfil: crea tu perfil primero'; end if;
  if not (social_priv.social_autor(new.partida) = new.autor or social_priv.social_en_partida(new.partida, new.autor)) then
    raise exception 'no permitido';
  end if;
  if (select count(*) from social_fotos where partida = new.partida and autor = new.autor) >= 4 then raise exception 'limite: 4 fotos por vuelta'; end if;
  if (select count(*) from social_fotos where autor = new.autor and creado > now() - interval '1 day') >= 40 then raise exception 'limite'; end if;
  return new;
end $$;
drop trigger if exists social_foto_guard on public.social_fotos;
create trigger social_foto_guard before insert on public.social_fotos for each row execute function public.social_foto_guard();
revoke execute on function public.social_foto_guard() from public, anon, authenticated;

alter table public.social_fotos enable row level security;
revoke all on public.social_fotos from anon, authenticated;
grant select, insert (partida, ruta, ancho, alto, orden), delete on public.social_fotos to authenticated;

drop policy if exists "fotos: ver" on public.social_fotos;
create policy "fotos: ver" on public.social_fotos for select to authenticated
  using (social_priv.social_ve_partida(partida) and not social_priv.social_bloqueo((select auth.uid()), autor));
drop policy if exists "fotos: subir" on public.social_fotos;
create policy "fotos: subir" on public.social_fotos for insert to authenticated with check (autor = (select auth.uid()));
-- Borra la suya quien la subió, y quien organiza la vuelta cualquiera de su vuelta.
drop policy if exists "fotos: borrar" on public.social_fotos;
create policy "fotos: borrar" on public.social_fotos for delete to authenticated
  using (autor = (select auth.uid()) or social_priv.social_autor(partida) = (select auth.uid()));

-- Almacenamiento privado: solo con cuenta y solo si ves la vuelta.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', false, 900000, array['image/jpeg'])
on conflict (id) do update set public = false, file_size_limit = 900000, allowed_mime_types = array['image/jpeg'];
drop policy if exists "fotos vuelta: ver" on storage.objects;
create policy "fotos vuelta: ver" on storage.objects for select to authenticated using (
  bucket_id = 'fotos' and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or exists (select 1 from public.social_fotos f where f.ruta = objects.name and social_priv.social_ve_partida(f.partida)
               and not social_priv.social_bloqueo((select auth.uid()), f.autor))));
drop policy if exists "fotos vuelta: subir" on storage.objects;
create policy "fotos vuelta: subir" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "fotos vuelta: borrar" on storage.objects;
create policy "fotos vuelta: borrar" on storage.objects for delete to authenticated
  using (bucket_id = 'fotos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Denunciar una foto concreta.
alter table public.social_denuncias add column if not exists foto bigint references public.social_fotos (id) on delete set null;
grant insert (foto) on public.social_denuncias to authenticated;
