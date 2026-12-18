<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 693 nodos: seccion 512, documento 106, decision 21, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 644 relaciones: 79 % EXTRACTADAS (escritas en la fuente), 21 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 12 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 52 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 30 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 22 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 21 conexiones
5. **Estratega de producto** (`agentes/equipo/estratega.md`) · 21 conexiones
6. **Redes sociales** (`agentes/equipo/redes.md`) · 20 conexiones
7. **Estado del equipo** (`agentes/ESTADO.md`) · 19 conexiones
8. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 19 conexiones
9. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
10. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
11. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 18 conexiones
12. **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · 17 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.352 · une la comunidad 1 con 2, 3, 4, 5, 6, 7
- **Registro de decisiones** · intermediación 0.135 · une la comunidad 2 con 1, 3, 4, 6, 8, 9
- **Redes sociales** · intermediación 0.096 · une la comunidad 7 con 0, 1, 4, 5, 6, 9
- **Atención a usuarios** · intermediación 0.089 · une la comunidad 5 con 0, 1, 2, 3, 4, 6
- **Estratega de producto** · intermediación 0.083 · une la comunidad 3 con 0, 1, 4, 5, 6, 9
- **Equipo de agentes de Banderín** · intermediación 0.066 · une la comunidad 6 con 1, 3, 4, 5, 7, 8
- **Comercial y alianzas** · intermediación 0.061 · une la comunidad 5 con 0, 1, 4, 6, 9
- **Cerebro de Banderín** · intermediación 0.058 · une la comunidad 4 con 1, 2, 3, 6, 7, 9
- **Operaciones (vigilante)** · intermediación 0.054 · une la comunidad 10 con 0, 1, 4, 5, 6, 9
- **Analista y estratega de negocio** · intermediación 0.047 · une la comunidad 6 con 0, 1, 3, 4, 5, 9

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/leg.md` › Legal y privacidad  ↔  `cerebro/grafo/INFORME.md` › 9 · cerebro · Operaciones (vigilante) y Legal y privacidad  [INFERIDA 0.75]
- `agentes/equipo/posicionamiento.md` › Posicionamiento en Google  ↔  `cerebro/grafo/INFORME.md` › 11 · agentes/equipo · Posicionamiento en Google y Tarea · Posicionamiento (días 1 y 15, 11:07)  [INFERIDA 0.75]
- `agentes/equipo/redes.md` › Redes sociales  ↔  `cerebro/grafo/INFORME.md` › 6 · agentes/habilidades · Redes sociales y Tarea · Redes sociales (martes, jueves y sábado, 10:23)  [INFERIDA 0.75]
- `agentes/habilidades/voz-banderin.md` › Pasos  ↔  `cerebro/05-marca-y-voz.md` › 05 · Marca y voz  [INFERIDA 0.75]
- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/01-fuentes-y-acuerdos.md` › Federaciones  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Estratega de producto

Cohesión 0.15 · 33 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 25 más)

### 1 · agentes/propuestas · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.13 · 24 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; 07 · Métricas; Memoria · Analista y estratega de negocio; P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas; P01 · Actualizar torneos; P02 · Avisos por correo (y 16 más)

### 2 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.13 · 19 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-011 · Ubicación de clubes desde `club_ubicacion.json`; D-017 · La oficina trabaja con autonomía alta (y 11 más)

### 3 · agentes/tareas · D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan y Estratega de producto

Cohesión 0.28 · 16 nodos: D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Estratega de producto; D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; Arranque y cierre común de todas las tareas programadas; Tarea · Productor de la oficina (a las 9, 15 y 21); El Centro de control (panel de Juan); Preguntas para Juan; Tarea semanal · Analista (lunes 08:16) (y 8 más)

### 4 · cerebro · Cerebro de Banderín y Legal y privacidad

Cohesión 0.15 · 16 nodos: Cerebro de Banderín; Legal y privacidad; 01 · Fuentes y acuerdos; Calidad y revisión; 02 · Arquitectura; 10 · Legal y privacidad; 05 · Marca y voz; Controles antes de publicar (y 8 más)

### 5 · agentes/habilidades · Atención a usuarios y Comercial y alianzas

Cohesión 0.18 · 16 nodos: Atención a usuarios; Comercial y alianzas; Registrar y aprender; Voz de Banderín; Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43); Triaje de correo; Borrador de correo (y 8 más)

### 6 · agentes/equipo · Equipo de agentes de Banderín y Reglas de todo el equipo

Cohesión 0.24 · 15 nodos: Equipo de agentes de Banderín; Reglas de todo el equipo; Analista y estratega de negocio; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Director de Banderín; Registro de decisiones; Bibliotecario (y 7 más)

### 7 · agentes/habilidades · Redes sociales y Tarea · Redes sociales (martes, jueves y sábado, 10:23)

Cohesión 0.3 · 12 nodos: Redes sociales; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Motor de reels de Banderín; Tarea semanal · Planificador de redes (domingo, 18:37); Hacer un reel; Memoria · Redes sociales; Programar en Metricool; 06 · Redes sociales (y 4 más)

### 8 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)

Cohesión 0.49 · 10 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W51 (7/12–13/12/2026); Informe semanal · 2026-W49 (23–30/11/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Pendientes de montaje; Datos de la semana 2026-W49; D-005 · Actualización tres veces al día con programador en Cloudflare; Datos de la semana 2026-W50 (y 2 más)

### 9 · agentes · Estado del equipo y Desarrollo web

Cohesión 0.33 · 7 nodos: Estado del equipo; Desarrollo web; Banderín · contexto para Claude; Arreglar con cuidado; Tarea: completar las tarjetas de los campos de España; Torneos sin coordenadas en el mapa (15,6 %); Memoria · Desarrollo web

### 10 · agentes/habilidades · Operaciones (vigilante) y Tarea · Operaciones (lunes y jueves, 07:47)

Cohesión 0.43 · 7 nodos: Operaciones (vigilante); Tarea · Operaciones (lunes y jueves, 07:47); Memoria · Operaciones (vigilante); Abrir una incidencia; Comprobar la salud de Banderín; 09 · Riesgos; Comprobar la salud de Banderín

### 11 · agentes/equipo · Posicionamiento en Google y Tarea · Posicionamiento (días 1 y 15, 11:07)

Cohesión 0.6 · 5 nodos: Posicionamiento en Google; Tarea · Posicionamiento (días 1 y 15, 11:07); 03 · Producto (lo que puede hacer un usuario hoy); Mejora de posicionamiento; Memoria · Posicionamiento en Google

## Huecos

- **Documentos sin ninguna relación** (1): `agentes/bandeja/README.md`
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (0): ninguna
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 1 con las comunidades 2, 3, 4, 5?**
  _Intermediación alta (0.352): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 2 con las comunidades 1, 3, 4, 6?**
  _Intermediación alta (0.135): es un puente entre temas._
- **¿Por qué «Redes sociales» conecta la comunidad 7 con las comunidades 0, 1, 4, 5?**
  _Intermediación alta (0.096): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 13 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/leg.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/equipo/posicionamiento.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
