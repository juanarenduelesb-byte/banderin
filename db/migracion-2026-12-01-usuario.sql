-- Banderín Social · Nombre de usuario único (@usuario), como en Instagram.
-- Solo minúsculas, números, punto y guion bajo; de 3 a 20 caracteres; no se repite (da igual mayúsculas).
-- A quien ya tiene perfil se le crea uno a partir de su nombre, y puede cambiarlo cuando quiera.
-- Si una versión antigua de la app o la web crea un perfil sin usuario, se le pone uno automáticamente.
-- Se puede ejecutar dos veces sin problema.

alter table public.social_perfiles add column if not exists usuario text;

-- Propone un usuario libre a partir de un texto («Juan Álvarez» → juan.alvarez, juan.alvarez2…).
create or replace function social_priv.social_usuario_desde(txt text, yo uuid) returns text
language plpgsql stable security definer set search_path = public as $$
declare base text; cand text; n int := 1;
begin
  base := lower(coalesce(txt, ''));
  base := translate(base, 'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc');
  base := regexp_replace(base, '\s+', '.', 'g');
  base := regexp_replace(base, '[^a-z0-9._]', '', 'g');
  base := regexp_replace(base, '\.{2,}', '.', 'g');
  base := trim(both '.' from base);
  base := left(base, 16);
  if length(base) < 3 then base := 'golfista'; end if;
  cand := base;
  while exists (select 1 from social_perfiles where lower(usuario) = cand and user_id <> yo)
        or cand in ('banderin', 'admin', 'soporte', 'ayuda', 'social') loop
    n := n + 1; cand := left(base, 20 - length(n::text)) || n;
  end loop;
  return cand;
end $$;

-- A los perfiles que ya existen.
do $$ declare r record; begin
  for r in select user_id, nombre from public.social_perfiles where usuario is null order by creado loop
    update public.social_perfiles set usuario = social_priv.social_usuario_desde(r.nombre, r.user_id) where user_id = r.user_id;
  end loop;
end $$;

-- Al guardar: en minúsculas, con formato válido y, si falta, uno automático.
create or replace function public.social_usuario_guard() returns trigger language plpgsql security definer set search_path = public as $$
begin
  new.usuario := lower(btrim(coalesce(new.usuario, '')));
  if new.usuario = '' then
    new.usuario := case when tg_op = 'UPDATE' and old.usuario is not null then old.usuario else social_priv.social_usuario_desde(new.nombre, new.user_id) end;
  end if;
  if new.usuario !~ '^[a-z0-9._]{3,20}$' or new.usuario ~ '^\.|\.$|\.\.' then raise exception 'usuario: formato'; end if;
  if new.usuario in ('banderin', 'admin', 'soporte', 'ayuda', 'social') then raise exception 'usuario: ocupado'; end if;
  if exists (select 1 from social_perfiles where lower(usuario) = new.usuario and user_id <> new.user_id) then raise exception 'usuario: ocupado'; end if;
  return new;
end $$;
drop trigger if exists social_usuario_guard on public.social_perfiles;
create trigger social_usuario_guard before insert or update of usuario, nombre on public.social_perfiles for each row execute function public.social_usuario_guard();

alter table public.social_perfiles alter column usuario set not null;
create unique index if not exists social_perfiles_usuario on public.social_perfiles (lower(usuario));
grant select (usuario), insert (usuario), update (usuario) on public.social_perfiles to authenticated;

-- ¿Está libre? (para avisar mientras se escribe). true = libre o es el mío.
create or replace function public.social_usuario_libre(u text) returns boolean
language sql stable security definer set search_path = public as $$
  select lower(btrim(u)) ~ '^[a-z0-9._]{3,20}$' and lower(btrim(u)) !~ '^\.|\.$|\.\.'
     and lower(btrim(u)) not in ('banderin', 'admin', 'soporte', 'ayuda', 'social')
     and not exists (select 1 from social_perfiles where lower(usuario) = lower(btrim(u)) and user_id <> auth.uid());
$$;
revoke execute on function public.social_usuario_libre(text) from public, anon;
grant execute on function public.social_usuario_libre(text) to authenticated;
revoke execute on function public.social_usuario_guard() from public, anon, authenticated;
revoke execute on function social_priv.social_usuario_desde(text, uuid) from public, anon, authenticated;

-- Sugerencias con el @usuario.
drop function if exists public.social_sugerencias(int);
create function public.social_sugerencias(cuantos int default 12)
returns table (user_id uuid, nombre text, usuario text, hcp numeric, provincia text, foto text, privado boolean, motivo text)
language sql stable security definer set search_path = public as $$
  with yo as (select auth.uid() as id, (select provincia from social_perfiles where user_id = auth.uid()) as prov)
  select p.user_id, p.nombre, p.usuario, p.hcp, p.provincia, p.foto, p.privado,
         case when exists (select 1 from social_seguir a join social_seguir b on b.seguidor = a.seguido
                           where a.seguidor = yo.id and a.estado = 'aceptado' and b.seguido = p.user_id and b.estado = 'aceptado')
              then 'Lo siguen personas que sigues'
              when p.provincia is not distinct from yo.prov then 'Juega en ' || coalesce(p.provincia, 'tu zona')
              else 'Nuevo en Banderín' end
  from social_perfiles p, yo
  where yo.id is not null and p.user_id <> yo.id and p.visible
    and not social_priv.social_bloqueo(yo.id, p.user_id)
    and not exists (select 1 from social_seguir s where s.seguidor = yo.id and s.seguido = p.user_id)
  order by (exists (select 1 from social_seguir a join social_seguir b on b.seguidor = a.seguido
                    where a.seguidor = yo.id and a.estado = 'aceptado' and b.seguido = p.user_id and b.estado = 'aceptado')) desc,
           (p.provincia is not distinct from yo.prov) desc, p.creado desc
  limit least(greatest(cuantos, 1), 30);
$$;
revoke execute on function public.social_sugerencias(int) from public, anon;
grant execute on function public.social_sugerencias(int) to authenticated;
