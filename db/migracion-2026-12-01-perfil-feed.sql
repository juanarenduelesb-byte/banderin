-- Feed: siempre de lo más reciente a lo más antiguo (también en «Para ti»).
-- social_perfil_feed(u): las partidas de una persona (organizadas o jugadas por ella) con el mismo formato
-- que el feed, para enseñarlas así en su perfil. Las ocultas solo las ve ella.
create or replace function public.social_feed(modo text default 'siguiendo', antes timestamptz default null, cuantos int default 30)
returns table (partida uuid, autor uuid, tipo text, campo text, provincia text, fecha date, hora time, torneo text, plazas smallint,
               libres int, precio smallint, nota text, modalidad text, resultado text, cuando timestamptz,
               likes int, comentarios int, me_gusta boolean, marcador jsonb)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id),
  base as (
    select p.*, j.terminada, j.modalidad as jm, j.resultado as jr, j.actualizado as ja
    from social_partidas p left join social_juegos j on j.partida = p.id, yo
    where yo.id is not null and not p.oculta and social_priv.social_ve_partida(p.id)
      and ((j.terminada) or (p.fecha >= current_date and not p.cerrada))
      and (modo <> 'siguiendo' or p.autor = yo.id or social_priv.social_sigue(yo.id, p.autor)
           or exists (select 1 from social_solicitudes s where s.partida = p.id and s.estado = 'aceptada' and social_priv.social_sigue(yo.id, s.jugador)))
  )
  select b.id, b.autor, case when b.terminada then 'jugada' else 'abierta' end, b.campo, b.provincia, b.fecha, b.hora, b.torneo, b.plazas,
         greatest(0, b.plazas - (select count(*) from social_solicitudes s where s.partida = b.id and s.estado = 'aceptada'))::int,
         b.precio, b.nota, b.jm, b.jr,
         coalesce(case when b.terminada then b.ja end, b.creado) as cuando,
         (select count(*) from social_me_gusta g where g.partida = b.id)::int,
         (select count(*) from social_comentarios c where c.partida = b.id and not social_priv.social_bloqueo((select id from yo), c.autor))::int,
         exists (select 1 from social_me_gusta g where g.partida = b.id and g.usuario = (select id from yo)),
         case when b.terminada then social_priv.social_marcador(b.id) end
  from base b, yo
  where antes is null or coalesce(case when b.terminada then b.ja end, b.creado) < antes
  order by cuando desc
  limit least(greatest(cuantos, 1), 50);
$$;

create or replace function public.social_perfil_feed(u uuid, cuantos int default 50)
returns table (partida uuid, autor uuid, tipo text, campo text, provincia text, fecha date, hora time, torneo text, plazas smallint,
               libres int, precio smallint, nota text, modalidad text, resultado text, cuando timestamptz,
               likes int, comentarios int, me_gusta boolean, marcador jsonb, oculta boolean)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id),
  base as (
    select p.*, j.terminada, j.modalidad as jm, j.resultado as jr, j.actualizado as ja
    from social_partidas p left join social_juegos j on j.partida = p.id, yo
    where yo.id is not null and social_priv.social_ve_partida(p.id)
      and (p.autor = u
           or exists (select 1 from social_solicitudes s where s.partida = p.id and s.jugador = u and s.estado = 'aceptada')
           or exists (select 1 from jsonb_array_elements(j.jugadores) x where x ->> 'u' = u::text))
      and ((j.terminada) or (p.fecha >= current_date and not p.cerrada))
      and (not p.oculta or yo.id = u)
  )
  select b.id, b.autor, case when b.terminada then 'jugada' else 'abierta' end, b.campo, b.provincia, b.fecha, b.hora, b.torneo, b.plazas,
         greatest(0, b.plazas - (select count(*) from social_solicitudes s where s.partida = b.id and s.estado = 'aceptada'))::int,
         b.precio, b.nota, b.jm, b.jr,
         coalesce(case when b.terminada then b.ja end, b.creado) as cuando,
         (select count(*) from social_me_gusta g where g.partida = b.id)::int,
         (select count(*) from social_comentarios c where c.partida = b.id and not social_priv.social_bloqueo((select id from yo), c.autor))::int,
         exists (select 1 from social_me_gusta g where g.partida = b.id and g.usuario = (select id from yo)),
         case when b.terminada then social_priv.social_marcador(b.id) end,
         b.oculta
  from base b
  order by cuando desc
  limit least(greatest(cuantos, 1), 100);
$$;
revoke execute on function public.social_perfil_feed(uuid, int) from public, anon;
grant execute on function public.social_perfil_feed(uuid, int) to authenticated;
