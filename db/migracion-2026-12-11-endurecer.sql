-- Endurecer funciones de trigger (avisos del revisor de seguridad de Supabase)
alter function public.social_tarjetas_cambio() set search_path = public, pg_temp;
revoke execute on function public.social_comentario_aviso() from public, anon, authenticated;
revoke execute on function public.social_mencion_aviso() from public, anon, authenticated;
revoke execute on function public.social_tarjetas_cambio() from public, anon, authenticated;
