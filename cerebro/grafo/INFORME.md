<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 729 nodos: seccion 542, documento 111, decision 22, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 673 relaciones: 79 % EXTRACTADAS (escritas en la fuente), 21 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 11 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 48 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 30 conexiones
3. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 22 conexiones
4. **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · 21 conexiones
5. **Equipo de agentes de Banderín** (`agentes/README.md`) · 21 conexiones
6. **Estratega de producto** (`agentes/equipo/estratega.md`) · 21 conexiones
7. **Estado del equipo** (`agentes/ESTADO.md`) · 19 conexiones
8. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
9. **Redes sociales** (`agentes/equipo/redes.md`) · 19 conexiones
10. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 19 conexiones
11. **D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo** · 18 conexiones
12. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 18 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.332 · une la comunidad 6 con 1, 2, 3, 4, 5, 7
- **Registro de decisiones** · intermediación 0.135 · une la comunidad 3 con 1, 2, 4, 5, 6, 7
- **Redes sociales** · intermediación 0.099 · une la comunidad 2 con 0, 1, 6, 8
- **Atención a usuarios** · intermediación 0.093 · une la comunidad 8 con 0, 1, 2, 3, 4, 6
- **Estratega de producto** · intermediación 0.09 · une la comunidad 7 con 0, 1, 4, 6, 8, 9
- **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · intermediación 0.065 · une la comunidad 7 con 1, 2, 3, 5, 6, 9
- **Comercial y alianzas** · intermediación 0.061 · une la comunidad 4 con 0, 1, 6, 8, 9
- **Cerebro de Banderín** · intermediación 0.055 · une la comunidad 4 con 1, 2, 3, 5, 6
- **Analista y estratega de negocio** · intermediación 0.054 · une la comunidad 9 con 0, 1, 4, 5, 7, 8
- **Operaciones (vigilante)** · intermediación 0.053 · une la comunidad 8 con 0, 1, 3, 4, 6, 9

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/leg.md` › Legal y privacidad  ↔  `cerebro/grafo/INFORME.md` › 7 · cerebro · Cerebro de Banderín y Legal y privacidad  [INFERIDA 0.75]
- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 10 · agentes/habilidades · Operaciones (vigilante) y Memoria · Operaciones (vigilante)  [INFERIDA 0.75]
- `agentes/memoria/operaciones.md` › Lecciones  ↔  `cerebro/01-fuentes-y-acuerdos.md` › RFEG (rfegolf.es)  [INFERIDA 0.75]
- `agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md` › P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia  ↔  `cerebro/grafo/INFORME.md` › 1 · cerebro · Informe del grafo de conocimiento y Procesos de Banderín  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/01-fuentes-y-acuerdos.md` › Federaciones  [INFERIDA 0.75]

## Comunidades

### 0 · Agentes de la oficina · Analista y estratega de negocio y Estratega de producto

Cohesión 0.16 · 31 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 23 más)

### 1 · agentes/equipo · Equipo de agentes de Banderín y Estado del equipo

Cohesión 0.16 · 25 nodos: Equipo de agentes de Banderín; Estado del equipo; Reglas de todo el equipo; Leer y citar el cerebro; Legal y privacidad; 01 · Fuentes y acuerdos; Desarrollo web; Separar hecho, hipótesis y propuesta (y 17 más)

### 2 · agentes/tareas · Arranque y cierre común de todas las tareas programadas y Redes sociales

Cohesión 0.21 · 21 nodos: Arranque y cierre común de todas las tareas programadas; Redes sociales; Tarea semanal · La semana de redes, entera (domingo); El Centro de control (panel de Juan); Tarea · Redes sociales (martes, jueves y sábado, 10:23); Motor de reels de Banderín; Estilos de reel de Banderín; Ciclo de producción de una pieza (y 13 más)

### 3 · agentes/memoria · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.13 · 20 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; Memoria · Operaciones (vigilante); D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-011 · Ubicación de clubes desde `club_ubicacion.json` (y 12 más)

### 4 · cerebro · Cerebro de Banderín y Comercial y alianzas

Cohesión 0.14 · 20 nodos: Cerebro de Banderín; Comercial y alianzas; 02 · Arquitectura; Oportunidades comerciales y alianzas; 03 · Producto (lo que puede hacer un usuario hoy); Tarea · Comercial (días 8 y 22, 11:43); Borrador de correo; 04 · Audiencia y mercado (y 12 más)

### 5 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)

Cohesión 0.36 · 16 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W51 (7/12–13/12/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Informe semanal · 2026-W52 (14/12–20/12/2026); Informe semanal · 2026-W49 (23–30/11/2026); Tarea semanal · Analista (lunes 08:16); 07 · Métricas; Datos de la semana 2026-W52 (y 8 más)

### 6 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.25 · 15 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad; P06 · Copia de seguridad (y 7 más)

### 7 · agentes/propuestas · D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan y Estratega de producto

Cohesión 0.25 · 11 nodos: D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Estratega de producto; Tarea · Productor de la oficina (a las 9, 15 y 21); Tarea semanal · Estratega (jueves 10:51); P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; Construir una propuesta; P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas; Propuesta de mejora (y 3 más)

### 8 · agentes/habilidades · Atención a usuarios y Operaciones (vigilante)

Cohesión 0.24 · 11 nodos: Atención a usuarios; Operaciones (vigilante); Registrar y aprender; Voz de Banderín; Tarea · Operaciones (lunes y jueves, 07:47); Abrir una incidencia; Triaje de correo; Comprobar la salud de Banderín (y 3 más)

### 9 · agentes/habilidades · D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo y Analista y estratega de negocio

Cohesión 0.29 · 8 nodos: D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; Analista y estratega de negocio; Preguntas para Juan; Tres decisiones tomadas; Memoria · Estratega de producto; Memoria · Analista y estratega de negocio; Informe semanal; Informe semanal

### 10 · agentes/equipo · Posicionamiento en Google y Tarea · Posicionamiento (días 1 y 15, 11:07)

Cohesión 0.83 · 4 nodos: Posicionamiento en Google; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Memoria · Posicionamiento en Google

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
  _Intermediación alta (0.332): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 3 con las comunidades 1, 2, 4, 5?**
  _Intermediación alta (0.135): es un puente entre temas._
- **¿Por qué «Redes sociales» conecta la comunidad 2 con las comunidades 0, 1, 6, 8?**
  _Intermediación alta (0.099): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 15 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/leg.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
