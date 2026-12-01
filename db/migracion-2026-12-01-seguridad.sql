-- Revisión de seguridad del 1/12: el escaparate público (sin cuenta) no enseña partidas de cuentas privadas,
-- y las funciones internas de las tarjetas no se pueden llamar desde fuera.
create or replace function public.social_escaparate()
returns table (campo text, provincia text, fecha date, hora time, tipo text, torneo text, plazas smallint, libres int, hcp_min numeric, hcp_max numeric, precio smallint)
language sql stable security definer set search_path = public as $$
  select p.campo, p.provincia, p.fecha, p.hora, p.tipo, p.torneo, p.plazas,
         greatest(0, p.plazas - (select count(*) from social_solicitudes s where s.partida = p.id and s.estado = 'aceptada'))::int,
         p.hcp_min, p.hcp_max, p.precio
  from social_partidas p
  where p.fecha >= current_date and not p.solo_amigos and not p.cerrada and not social_priv.social_privado(p.autor)
  order by p.fecha, p.hora nulls last limit 12;
$$;
grant execute on function public.social_escaparate() to anon, authenticated;
revoke execute on function public.social_tarjetas_limite(), public.social_tarjetas_cambio() from public, anon, authenticated;
