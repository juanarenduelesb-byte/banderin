<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 643 nodos: seccion 470, documento 100, habilidad 20, decision 19, agente 13, proceso 12, departamento 5, fuente 4.
- 574 relaciones: 76 % EXTRACTADAS (escritas en la fuente), 24 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 11 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 47 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 26 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 24 conexiones
4. **Estratega de producto** (`agentes/equipo/estratega.md`) · 21 conexiones
5. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 20 conexiones
6. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 20 conexiones
7. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
8. **Estado del equipo** (`agentes/ESTADO.md`) · 18 conexiones
9. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
10. **Redes sociales** (`agentes/equipo/redes.md`) · 17 conexiones
11. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 16 conexiones
12. **Operaciones (vigilante)** (`agentes/equipo/operaciones.md`) · 16 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.369 · une la comunidad 6 con 1, 2, 3, 4, 5, 7
- **Registro de decisiones** · intermediación 0.125 · une la comunidad 4 con 1, 2, 3, 6, 8, 9
- **Estratega de producto** · intermediación 0.102 · une la comunidad 1 con 2, 3, 6, 7, 10
- **Atención a usuarios** · intermediación 0.087 · une la comunidad 7 con 0, 1, 2, 3, 4, 5
- **Comercial y alianzas** · intermediación 0.084 · une la comunidad 2 con 0, 1, 3, 5, 6, 7
- **Equipo de agentes de Banderín** · intermediación 0.082 · une la comunidad 3 con 1, 2, 5, 6, 7, 8
- **Redes sociales** · intermediación 0.074 · une la comunidad 5 con 0, 1, 3, 6, 7
- **Analista y estratega de negocio** · intermediación 0.061 · une la comunidad 3 con 0, 1, 2, 6, 7, 8
- **Cerebro de Banderín** · intermediación 0.06 · une la comunidad 2 con 1, 3, 4, 5, 6, 7
- **Operaciones (vigilante)** · intermediación 0.057 · une la comunidad 7 con 0, 1, 2, 3, 6, 9

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 9 · cerebro · Operaciones (vigilante) y 01 · Fuentes y acuerdos  [INFERIDA 0.75]
- `agentes/historico/semanas/2026-W50.md` › Informe semanal · 2026-W50 (30/11–6/12/2026)  ↔  `cerebro/grafo/INFORME.md` › 8 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W49 (23–30/11/2026)  [INFERIDA 0.75]
- `agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md` › P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia  ↔  `cerebro/grafo/INFORME.md` › 5 · agentes/propuestas · Estratega de producto y Estratega de producto  [INFERIDA 0.75]
- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/01-fuentes-y-acuerdos.md` › Federaciones  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Operaciones (vigilante)

Cohesión 0.17 · 27 nodos: Analista y estratega de negocio; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta; Calidad y revisión (y 19 más)

### 1 · agentes/habilidades · Estratega de producto y Estado del equipo

Cohesión 0.16 · 22 nodos: Estratega de producto; Estado del equipo; Estratega de producto; Desarrollo web; Desarrollo web; P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; Banderín · contexto para Claude; Arreglar con cuidado (y 14 más)

### 2 · cerebro · Comercial y alianzas y Cerebro de Banderín

Cohesión 0.15 · 19 nodos: Comercial y alianzas; Cerebro de Banderín; 02 · Arquitectura; Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43); Prospección; Borrador de correo; 04 · Audiencia y mercado (y 11 más)

### 3 · agentes/equipo · Equipo de agentes de Banderín y Reglas de todo el equipo

Cohesión 0.2 · 18 nodos: Equipo de agentes de Banderín; Reglas de todo el equipo; Analista y estratega de negocio; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Calidad y revisión; Director de Banderín; Registro de decisiones (y 10 más)

### 4 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.14 · 18 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-017 · La oficina trabaja con autonomía alta; D-009 · Condiciones de Golf Directo: (y 10 más)

### 5 · agentes/habilidades · Redes sociales y Tarea · Productor de la oficina (a las 9, 15 y 21)

Cohesión 0.32 · 14 nodos: Redes sociales; Tarea · Productor de la oficina (a las 9, 15 y 21); Tarea · Redes sociales (martes, jueves y sábado, 10:23); Motor de reels de Banderín; Voz de Banderín; Hacer un reel; 06 · Redes sociales; Controles antes de publicar (y 6 más)

### 6 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.27 · 14 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad; P06 · Copia de seguridad (y 6 más)

### 7 · agentes/habilidades · Atención a usuarios y Operaciones (vigilante)

Cohesión 0.22 · 13 nodos: Atención a usuarios; Operaciones (vigilante); Arranque y cierre común de todas las tareas programadas; Registrar y aprender; Tarea · Operaciones (lunes y jueves, 07:47); Abrir una incidencia; Triaje de correo; Comprobar la salud de Banderín (y 5 más)

### 8 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W49 (23–30/11/2026)

Cohesión 0.44 · 10 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W49 (23–30/11/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; 07 · Métricas; D-005 · Actualización tres veces al día con programador en Cloudflare; Pendientes de montaje; Tarea semanal · Analista (lunes 08:16); Datos de la semana 2026-W49 (y 2 más)

### 9 · cerebro · 01 · Fuentes y acuerdos y Legal y privacidad

Cohesión 0.32 · 8 nodos: 01 · Fuentes y acuerdos; Legal y privacidad; Preguntas para Juan; Memoria · Operaciones (vigilante); D-011 · Ubicación de clubes desde `club_ubicacion.json`; 10 · Legal y privacidad; Tarea: completar las tarjetas de los campos de España; Memoria · Legal y privacidad

### 10 · agentes/equipo · Posicionamiento en Google y Tarea · Posicionamiento (días 1 y 15, 11:07)

Cohesión 0.6 · 5 nodos: Posicionamiento en Google; Tarea · Posicionamiento (días 1 y 15, 11:07); 03 · Producto (lo que puede hacer un usuario hoy); Mejora de posicionamiento; Memoria · Posicionamiento en Google

## Huecos

- **Documentos sin ninguna relación** (1): `agentes/incidencias/README.md`
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (4): F-FED, F-GD, F-NC, F-RFEG
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 6 con las comunidades 1, 2, 3, 4?**
  _Intermediación alta (0.369): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 4 con las comunidades 1, 2, 3, 6?**
  _Intermediación alta (0.125): es un puente entre temas._
- **¿Por qué «Estratega de producto» conecta la comunidad 1 con las comunidades 2, 3, 6, 7?**
  _Intermediación alta (0.102): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 7 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/historico/semanas/2026-W50.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
