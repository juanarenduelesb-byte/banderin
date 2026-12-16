<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 693 nodos: seccion 512, documento 106, decision 21, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 634 relaciones: 78 % EXTRACTADAS (escritas en la fuente), 22 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 12 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 45 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 31 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 22 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 21 conexiones
5. **Estratega de producto** (`agentes/equipo/estratega.md`) · 21 conexiones
6. **Redes sociales** (`agentes/equipo/redes.md`) · 20 conexiones
7. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
8. **Estado del equipo** (`agentes/ESTADO.md`) · 18 conexiones
9. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
10. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 18 conexiones
11. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 18 conexiones
12. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 17 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.29 · une la comunidad 5 con 1, 2, 3, 4, 6, 7
- **Registro de decisiones** · intermediación 0.146 · une la comunidad 1 con 4, 5, 6, 7, 8, 9
- **Atención a usuarios** · intermediación 0.094 · une la comunidad 2 con 0, 1, 3, 4, 5, 6
- **Estratega de producto** · intermediación 0.09 · une la comunidad 4 con 0, 2, 5, 6, 7, 9
- **Redes sociales** · intermediación 0.088 · une la comunidad 3 con 0, 2, 5, 6, 9
- **Equipo de agentes de Banderín** · intermediación 0.071 · une la comunidad 6 con 2, 3, 4, 5, 7, 8
- **Comercial y alianzas** · intermediación 0.07 · une la comunidad 2 con 0, 5, 6, 7, 9
- **Analista y estratega de negocio** · intermediación 0.063 · une la comunidad 6 con 0, 2, 4, 5, 7, 8
- **Cerebro de Banderín** · intermediación 0.058 · une la comunidad 7 con 1, 2, 3, 4, 5, 6
- **01 · Fuentes y acuerdos** · intermediación 0.054 · une la comunidad 11 con 1, 2, 3, 4, 5, 7

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/leg.md` › Legal y privacidad  ↔  `cerebro/grafo/INFORME.md` › 10 · cerebro · 01 · Fuentes y acuerdos y Legal y privacidad  [INFERIDA 0.75]
- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 8 · agentes/habilidades · Operaciones (vigilante) y Memoria · Operaciones (vigilante)  [INFERIDA 0.75]
- `agentes/equipo/posicionamiento.md` › Posicionamiento en Google  ↔  `cerebro/grafo/INFORME.md` › 11 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender  [INFERIDA 0.75]
- `agentes/habilidades/voz-banderin.md` › Pasos  ↔  `cerebro/05-marca-y-voz.md` › 05 · Marca y voz  [INFERIDA 0.75]
- `agentes/memoria/analista.md` › Lecciones  ↔  `cerebro/grafo/INFORME.md` › 6 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)  [INFERIDA 0.75]
- `agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md` › P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia  ↔  `cerebro/grafo/INFORME.md` › 1 · agentes/habilidades · Estratega de producto y Estado del equipo  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/01-fuentes-y-acuerdos.md` › Federaciones  [INFERIDA 0.75]
- `agentes/equipo/atencion.md` › Cómo trabaja  ↔  `cerebro/grafo/INFORME.md` › 9 · agentes/habilidades · Atención a usuarios y Triaje de correo  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Estratega de producto

Cohesión 0.15 · 33 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 25 más)

### 1 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.13 · 19 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-011 · Ubicación de clubes desde `club_ubicacion.json`; D-017 · La oficina trabaja con autonomía alta (y 11 más)

### 2 · agentes/habilidades · Atención a usuarios y Comercial y alianzas

Cohesión 0.17 · 17 nodos: Atención a usuarios; Comercial y alianzas; Registrar y aprender; Voz de Banderín; Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43); Triaje de correo; Borrador de correo (y 9 más)

### 3 · agentes/habilidades · Redes sociales y Calidad y revisión

Cohesión 0.21 · 16 nodos: Redes sociales; Calidad y revisión; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Motor de reels de Banderín; Tarea semanal · Planificador de redes (domingo, 18:37); Hacer un reel; Memoria · Redes sociales; Programar en Metricool (y 8 más)

### 4 · agentes/tareas · Estratega de producto y D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan

Cohesión 0.27 · 16 nodos: Estratega de producto; D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Arranque y cierre común de todas las tareas programadas; Tarea · Productor de la oficina (a las 9, 15 y 21); D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; El Centro de control (panel de Juan); Preguntas para Juan; Tarea semanal · Estratega (jueves 10:51) (y 8 más)

### 5 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.25 · 15 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad; P06 · Copia de seguridad (y 7 más)

### 6 · agentes/equipo · Equipo de agentes de Banderín y Analista y estratega de negocio

Cohesión 0.24 · 15 nodos: Equipo de agentes de Banderín; Analista y estratega de negocio; Reglas de todo el equipo; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Director de Banderín; Registro de decisiones; Bibliotecario (y 7 más)

### 7 · cerebro · Cerebro de Banderín y P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia

Cohesión 0.2 · 12 nodos: Cerebro de Banderín; P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; 02 · Arquitectura; 07 · Métricas; 03 · Producto (lo que puede hacer un usuario hoy); P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas; 08 · Negocio; Banderín (y 4 más)

### 8 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)

Cohesión 0.45 · 11 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W51 (7/12–13/12/2026); Informe semanal · 2026-W49 (23–30/11/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Pendientes de montaje; D-005 · Actualización tres veces al día con programador en Cloudflare; Datos de la semana 2026-W48; Memoria · Analista y estratega de negocio (y 3 más)

### 9 · agentes/equipo · Estado del equipo y Posicionamiento en Google

Cohesión 0.25 · 11 nodos: Estado del equipo; Posicionamiento en Google; Desarrollo web; Banderín · contexto para Claude; Arreglar con cuidado; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Tarea: completar las tarjetas de los campos de España (y 3 más)

### 10 · agentes/habilidades · Operaciones (vigilante) y Memoria · Operaciones (vigilante)

Cohesión 0.38 · 7 nodos: Operaciones (vigilante); Memoria · Operaciones (vigilante); Tarea · Operaciones (lunes y jueves, 07:47); Abrir una incidencia; Comprobar la salud de Banderín; 09 · Riesgos; Comprobar la salud de Banderín

### 11 · cerebro · Legal y privacidad y 01 · Fuentes y acuerdos

Cohesión 0.5 · 4 nodos: Legal y privacidad; 01 · Fuentes y acuerdos; 10 · Legal y privacidad; Memoria · Legal y privacidad

## Huecos

- **Documentos sin ninguna relación** (1): `agentes/incidencias/README.md`
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (4): F-FED, F-GD, F-NC, F-RFEG
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 5 con las comunidades 1, 2, 3, 4?**
  _Intermediación alta (0.29): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 1 con las comunidades 4, 5, 6, 7?**
  _Intermediación alta (0.146): es un puente entre temas._
- **¿Por qué «Atención a usuarios» conecta la comunidad 2 con las comunidades 0, 1, 3, 4?**
  _Intermediación alta (0.094): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 12 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/leg.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
