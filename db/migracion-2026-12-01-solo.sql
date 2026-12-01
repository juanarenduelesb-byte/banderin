-- Juego en directo: modalidad «Solo» (un jugador; cuenta Stableford y Medal a la vez).
alter table public.social_juegos drop constraint if exists social_juegos_jugadores_check;
alter table public.social_juegos add constraint social_juegos_jugadores_check
  check (jsonb_typeof(jugadores) = 'array' and jsonb_array_length(jugadores) between 1 and 4 and length(jugadores::text) <= 1200);
alter table public.social_juegos drop constraint if exists social_juegos_modalidad_check;
alter table public.social_juegos add constraint social_juegos_modalidad_check
  check (modalidad in ('solo','match','nassau','sindicato','stableford','medal','skins','mejorbola','fbstable','mejorpeor','sumamejor','vegas','sixes'));
