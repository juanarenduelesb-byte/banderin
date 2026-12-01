-- La tarjeta completa de una partida jugada, para pintarla en el feed y en la publicación:
-- modalidad, campo (par y hándicap de cada hoyo), jugadores y golpes. Solo para quien puede ver la partida.
create or replace function public.social_tarjeta(pid uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'juego', jsonb_build_object('modalidad', j.modalidad, 'juegan', j.juegan, 'campo', j.campo, 'jugadores', j.jugadores, 'terminada', j.terminada),
    'golpes', coalesce((select jsonb_agg(jsonb_build_object('jugador', g.jugador, 'hoyo', g.hoyo, 'golpes', g.golpes)) from social_golpes g where g.partida = pid), '[]'::jsonb),
    'resultado', j.resultado)
  from social_juegos j
  where j.partida = pid and social_priv.social_ve_partida(pid);
$$;
revoke execute on function public.social_tarjeta(uuid) from public, anon;
grant execute on function public.social_tarjeta(uuid) to authenticated;

-- El feed trae esa misma tarjeta en «marcador» (antes era solo nombre y golpes totales).
create or replace function social_priv.social_marcador(pid uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'juego', jsonb_build_object('modalidad', j.modalidad, 'juegan', j.juegan, 'campo', j.campo, 'jugadores', j.jugadores, 'terminada', j.terminada),
    'golpes', coalesce((select jsonb_agg(jsonb_build_object('jugador', g.jugador, 'hoyo', g.hoyo, 'golpes', g.golpes)) from social_golpes g where g.partida = pid), '[]'::jsonb),
    'resultado', j.resultado)
  from social_juegos j where j.partida = pid;
$$;
