-- Perfil verificado (✓). Solo se puede poner desde aquí (SQL Editor): nadie puede marcarse a sí mismo.
alter table public.social_perfiles add column if not exists verificado boolean not null default false;
grant select (verificado) on public.social_perfiles to authenticated;
revoke insert (verificado), update (verificado) on public.social_perfiles from authenticated, anon;
-- El creador de Banderín:
update public.social_perfiles set verificado = true where user_id = '812026df-6d33-4c30-8f2e-d74791a1c537';
