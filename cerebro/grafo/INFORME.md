<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 740 nodos: seccion 550, documento 114, decision 22, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 689 relaciones: 78 % EXTRACTADAS (escritas en la fuente), 22 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 12 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 48 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 30 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 22 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 22 conexiones
5. **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · 21 conexiones
6. **Estratega de producto** (`agentes/equipo/estratega.md`) · 21 conexiones
7. **Estado del equipo** (`agentes/ESTADO.md`) · 19 conexiones
8. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
9. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 19 conexiones
10. **Redes sociales** (`agentes/equipo/redes.md`) · 19 conexiones
11. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 19 conexiones
12. **D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo** · 18 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.356 · une la comunidad 5 con 1, 2, 3, 4, 6, 7
- **Registro de decisiones** · intermediación 0.136 · une la comunidad 2 con 1, 3, 4, 5, 6, 7
- **Atención a usuarios** · intermediación 0.097 · une la comunidad 3 con 0, 1, 2, 4, 5, 7
- **Estratega de producto** · intermediación 0.086 · une la comunidad 7 con 0, 1, 3, 5, 8, 11
- **Redes sociales** · intermediación 0.076 · une la comunidad 4 con 0, 1, 3, 5, 11
- **Equipo de agentes de Banderín** · intermediación 0.063 · une la comunidad 1 con 3, 4, 5, 6, 7, 8
- **Analista y estratega de negocio** · intermediación 0.063 · une la comunidad 8 con 0, 1, 3, 5, 6, 7
- **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · intermediación 0.062 · une la comunidad 7 con 1, 2, 4, 5, 6, 8
- **Operaciones (vigilante)** · intermediación 0.056 · une la comunidad 10 con 0, 1, 2, 3, 5, 8
- **Cerebro de Banderín** · intermediación 0.054 · une la comunidad 3 con 1, 2, 4, 5, 6, 10

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 11 · agentes/habilidades · Operaciones (vigilante) y Memoria · Operaciones (vigilante)  [INFERIDA 0.75]
- `agentes/bandeja/2026-12-08-maspalomas-golf.md` › Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  ↔  `cerebro/grafo/INFORME.md` › 9 · agentes/bandeja · Oportunidades comerciales y alianzas y Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  [INFERIDA 0.75]
- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/grafo/INFORME.md` › 9 · agentes/bandeja · Oportunidades comerciales y alianzas y Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Estratega de producto

Cohesión 0.15 · 32 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 24 más)

### 1 · agentes/equipo · Equipo de agentes de Banderín y Estado del equipo

Cohesión 0.15 · 25 nodos: Equipo de agentes de Banderín; Estado del equipo; Reglas de todo el equipo; Legal y privacidad; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Desarrollo web; Calidad y revisión (y 17 más)

### 2 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.13 · 22 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; 01 · Fuentes y acuerdos; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-011 · Ubicación de clubes desde `club_ubicacion.json` (y 14 más)

### 3 · cerebro · Atención a usuarios y Cerebro de Banderín

Cohesión 0.14 · 21 nodos: Atención a usuarios; Cerebro de Banderín; Comercial y alianzas; 02 · Arquitectura; Voz de Banderín; 03 · Producto (lo que puede hacer un usuario hoy); Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43) (y 13 más)

### 4 · agentes/tareas · Arranque y cierre común de todas las tareas programadas y Redes sociales

Cohesión 0.21 · 21 nodos: Arranque y cierre común de todas las tareas programadas; Redes sociales; Tarea semanal · La semana de redes, entera (domingo); El Centro de control (panel de Juan); Tarea · Redes sociales (martes, jueves y sábado, 10:23); Motor de reels de Banderín; D-022 · Cuatro piezas a la semana en Instagram (martes, miércoles, viernes y domingo); Estilos de reel de Banderín (y 13 más)

### 5 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.23 · 16 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; Memoria · Analista y estratega de negocio; P05 · Vigilancia de seguridad (y 8 más)

### 6 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)

Cohesión 0.43 · 14 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W51 (7/12–13/12/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Informe semanal · 2026-W49 (23–30/11/2026); Informe semanal · 2026-W52 (14/12–20/12/2026); Tarea semanal · Analista (lunes 08:16); 07 · Métricas; Pendientes de montaje (y 6 más)

### 7 · agentes/habilidades · D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan y Estratega de producto

Cohesión 0.29 · 10 nodos: D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Estratega de producto; Tarea · Productor de la oficina (a las 9, 15 y 21); Tarea semanal · Estratega (jueves 10:51); P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; Construir una propuesta; P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas; Propuesta de mejora (y 2 más)

### 8 · agentes/habilidades · D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo y Analista y estratega de negocio

Cohesión 0.33 · 7 nodos: D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; Analista y estratega de negocio; Preguntas para Juan; Tres decisiones tomadas; Memoria · Estratega de producto; Informe semanal; Informe semanal

### 9 · agentes/bandeja · Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario y Golf Las Américas (Tenerife) · borrador listo

Cohesión 0.73 · 6 nodos: Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario; Golf Las Américas (Tenerife) · borrador listo; Golf del Sur (Tenerife) · borrador listo; Larrabea Golf (Álava) · borrador listo; Izki Golf (Álava) · borrador listo; Tecina Golf (La Gomera) · borrador listo · prioridad baja

### 10 · agentes/habilidades · Operaciones (vigilante) y Tarea · Operaciones (lunes y jueves, 07:47)

Cohesión 0.4 · 6 nodos: Operaciones (vigilante); Tarea · Operaciones (lunes y jueves, 07:47); Abrir una incidencia; Comprobar la salud de Banderín; 09 · Riesgos; Comprobar la salud de Banderín

### 11 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender

Cohesión 0.6 · 5 nodos: Posicionamiento en Google; Registrar y aprender; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Memoria · Posicionamiento en Google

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
  _Intermediación alta (0.356): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 2 con las comunidades 1, 3, 4, 5?**
  _Intermediación alta (0.136): es un puente entre temas._
- **¿Por qué «Atención a usuarios» conecta la comunidad 3 con las comunidades 0, 1, 2, 4?**
  _Intermediación alta (0.097): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 15 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/bandeja/2026-12-08-maspalomas-golf.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
