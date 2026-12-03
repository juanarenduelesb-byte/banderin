-- Banderín Social · Mensajes directos, segunda parte: responder a un mensaje, notas de voz y denunciar un mensaje.
-- Ejecutar después de migracion-2026-12-03-directos.sql.

alter table public.social_directos add column if not exists responde bigint references public.social_directos (id) on delete set null;
alter table public.social_directos add column if not exists audio text;
alter table public.social_directos add column if not exists audio_seg smallint check (audio_seg is null or audio_seg between 1 and 120);
do $$ begin
  alter table public.social_directos add constraint social_directos_audio_ok
    check (audio is null or audio ~ ('^' || de::text || '/[0-9]{10,16}\.m4a$'));
exception when duplicate_object then null; end $$;

-- Un mensaje puede ser solo una nota de voz.
do $$ declare c text; begin
  for c in select conname from pg_constraint
           where conrelid = 'public.social_directos'::regclass and contype = 'c'
             and pg_get_constraintdef(oid) like '%length(texto) > 0%' and pg_get_constraintdef(oid) not like '%audio%'
  loop execute format('alter table public.social_directos drop constraint %I', c); end loop;
end $$;
do $$ begin
  alter table public.social_directos add constraint social_directos_algo
    check (length(texto) > 0 or adjunto is not null or audio is not null);
exception when duplicate_object then null; end $$;

-- Solo se responde a mensajes de la misma conversación.
create or replace function public.social_directo_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.de := auth.uid();
  new.creado := now();
  new.leido := null;
  if new.de is null then raise exception 'no permitido'; end if;
  if (select count(*) from social_directos where de = new.de and creado > now() - interval '1 day') >= 300 then
    raise exception 'limite';
  end if;
  if new.responde is not null and not exists (
    select 1 from social_directos r where r.id = new.responde
      and ((r.de = new.de and r.para = new.para) or (r.de = new.para and r.para = new.de))) then
    new.responde := null;
  end if;
  return new;
end $$;
revoke execute on function public.social_directo_guard() from public, anon, authenticated;

create or replace function public.social_directo_push() returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform social_priv.social_push(array[new.para], 'mensaje', new.de, social_priv.social_nombre(new.de),
    case when new.texto <> '' then new.texto
         when new.audio is not null then 'Nota de voz'
         else 'Te ha enviado: ' || coalesce(new.adjunto, 'algo') end,
    'directo', new.de::text, 'dm:' || new.de, 60);
  return new;
exception when others then
  raise warning 'social_directo_push: %', sqlerrm;
  return new;
end $$;
revoke execute on function public.social_directo_push() from public, anon, authenticated;

-- Notas de voz: almacenamiento privado; solo las oyen quien la manda y quien la recibe.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('notas', 'notas', false, 1500000, array['audio/mp4', 'audio/m4a', 'audio/x-m4a'])
on conflict (id) do update set public = false, file_size_limit = 1500000, allowed_mime_types = array['audio/mp4', 'audio/m4a', 'audio/x-m4a'];
drop policy if exists "notas: oír las mías" on storage.objects;
create policy "notas: oír las mías" on storage.objects for select to authenticated using (
  bucket_id = 'notas' and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or exists (select 1 from public.social_directos d where d.audio = objects.name and d.para = (select auth.uid()))));
drop policy if exists "notas: subir la mía" on storage.objects;
create policy "notas: subir la mía" on storage.objects for insert to authenticated
  with check (bucket_id = 'notas' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists "notas: borrar la mía" on storage.objects;
create policy "notas: borrar la mía" on storage.objects for delete to authenticated
  using (bucket_id = 'notas' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Denunciar un mensaje concreto.
alter table public.social_denuncias add column if not exists directo bigint references public.social_directos (id) on delete set null;
grant insert (directo) on public.social_denuncias to authenticated;
