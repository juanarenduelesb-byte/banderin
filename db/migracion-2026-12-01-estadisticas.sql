-- Estadísticas del perfil: cada uno elige quién las ve (yo · seguidores · todos).
-- social_estadisticas(u) devuelve las vueltas terminadas en las que u ha jugado (con su tarjeta),
-- o null si quien pregunta no puede verlas.
alter table public.social_perfiles add column if not exists estadisticas text not null default 'seguidores';
do $$ begin
  alter table public.social_perfiles add constraint social_perfiles_estadisticas check (estadisticas in ('yo', 'seguidores', 'todos'));
exception when duplicate_object then null; end $$;
grant select (estadisticas), insert (estadisticas), update (estadisticas) on public.social_perfiles to authenticated;

create or replace function public.social_estadisticas(u uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select case
    when auth.uid() is null or social_priv.social_bloqueo(auth.uid(), u) then null
    when auth.uid() = u
      or (pf.estadisticas = 'todos' and social_priv.social_ve_perfil(auth.uid(), u))
      or (pf.estadisticas = 'seguidores' and social_priv.social_sigue(auth.uid(), u))
    then coalesce((
      select jsonb_agg(jsonb_build_object('partida', p.id, 'fecha', p.fecha, 'campo', p.campo, 'tarjeta', social_priv.social_marcador(p.id)) order by p.fecha desc)
      from social_juegos j join social_partidas p on p.id = j.partida
      where j.terminada and exists (select 1 from jsonb_array_elements(j.jugadores) x where x ->> 'u' = u::text)
      limit 300), '[]'::jsonb)
    else null end
  from social_perfiles pf where pf.user_id = u;
$$;
revoke execute on function public.social_estadisticas(uuid) from public, anon;
grant execute on function public.social_estadisticas(uuid) to authenticated;
