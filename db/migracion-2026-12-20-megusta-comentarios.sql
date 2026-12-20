-- Me gusta en los comentarios (app 1.6). Ya aplicada en Supabase.
create table if not exists public.social_comentario_megusta (
  comentario bigint not null references public.social_comentarios(id) on delete cascade,
  usuario uuid not null default auth.uid() references auth.users(id) on delete cascade,
  creado timestamptz not null default now(),
  primary key (comentario, usuario)
);
create index if not exists social_comentario_megusta_usuario on public.social_comentario_megusta(usuario);
alter table public.social_comentario_megusta enable row level security;
create policy "me gusta comentario: ver" on public.social_comentario_megusta for select to authenticated
  using (exists (select 1 from public.social_comentarios c where c.id = comentario));
create policy "me gusta comentario: dar" on public.social_comentario_megusta for insert to authenticated
  with check (usuario = (select auth.uid()) and exists (select 1 from public.social_comentarios c where c.id = comentario));
create policy "me gusta comentario: quitar" on public.social_comentario_megusta for delete to authenticated
  using (usuario = (select auth.uid()));
grant select, insert, delete on public.social_comentario_megusta to authenticated;
