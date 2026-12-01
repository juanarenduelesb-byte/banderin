-- Las partidas jugadas se guardan para siempre (tarjeta, estadísticas) y se pueden editar después:
-- 1) La fecha solo se comprueba al crear la partida o si se cambia el día (antes impedía editar el pie
--    o publicar/ocultar una vuelta de días pasados).
-- 2) La limpieza de los 30 días ya no borra partidas con juego terminado.
create or replace function public.social_partida_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    new.autor := auth.uid();
    if not social_priv.social_tiene_perfil(new.autor) then raise exception 'perfil: crea tu perfil primero'; end if;
    if (select count(*) from social_partidas where autor = new.autor and creado > now() - interval '1 day') >= 6 then raise exception 'limite'; end if;
    new.creado := now();
    -- Limpieza: las partidas que no se jugaron (sin juego terminado) se borran 30 días después de su fecha.
    delete from social_partidas p where p.fecha < current_date - 30
      and not exists (select 1 from social_juegos j where j.partida = p.id and j.terminada);
  else
    new.autor := old.autor; new.creado := old.creado;
  end if;
  if (tg_op = 'INSERT' or new.fecha is distinct from old.fecha) and (new.fecha < current_date or new.fecha > current_date + 180) then
    raise exception 'fecha: entre hoy y dentro de 6 meses';
  end if;
  if new.hcp_min is not null and new.hcp_max is not null and new.hcp_min > new.hcp_max then raise exception 'hcp: el mínimo es mayor que el máximo'; end if;
  return new;
end $$;
