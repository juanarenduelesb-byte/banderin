<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 598 nodos: seccion 432, documento 93, habilidad 20, decision 19, agente 13, proceso 12, departamento 5, fuente 4.
- 535 relaciones: 79 % EXTRACTADAS (escritas en la fuente), 21 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 10 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 47 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 27 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 23 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 19 conexiones
5. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
6. **Estado del equipo** (`agentes/ESTADO.md`) · 18 conexiones
7. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
8. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 18 conexiones
9. **Estratega de producto** (`agentes/equipo/estratega.md`) · 18 conexiones
10. **Redes sociales** (`agentes/equipo/redes.md`) · 17 conexiones
11. **Operaciones (vigilante)** (`agentes/equipo/operaciones.md`) · 16 conexiones
12. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 15 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.364 · une la comunidad 3 con 1, 2, 4, 5, 6, 7
- **Registro de decisiones** · intermediación 0.158 · une la comunidad 2 con 3, 4, 5, 6
- **Atención a usuarios** · intermediación 0.091 · une la comunidad 7 con 0, 1, 2, 3, 4, 5
- **Equipo de agentes de Banderín** · intermediación 0.089 · une la comunidad 8 con 1, 3, 4, 5, 6, 7
- **Estratega de producto** · intermediación 0.085 · une la comunidad 6 con 0, 3, 4, 5, 7, 8
- **Comercial y alianzas** · intermediación 0.077 · une la comunidad 5 con 0, 1, 3, 4, 6, 7
- **Analista y estratega de negocio** · intermediación 0.077 · une la comunidad 4 con 0, 3, 5, 6, 7, 8
- **Redes sociales** · intermediación 0.072 · une la comunidad 1 con 3, 4, 6, 7, 8
- **Cerebro de Banderín** · intermediación 0.067 · une la comunidad 5 con 1, 2, 3, 4, 6, 8
- **Operaciones (vigilante)** · intermediación 0.06 · une la comunidad 7 con 0, 2, 3, 4, 5, 6

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/dev.md` › Desarrollo web  ↔  `cerebro/grafo/INFORME.md` › 3 · agentes/habilidades · Estratega de producto y Estratega de producto  [INFERIDA 0.75]
- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 7 · agentes · Equipo de agentes de Banderín y Operaciones (vigilante)  [INFERIDA 0.75]
- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]
- `agentes/tareas/tarjetas.md` › Tarea: completar las tarjetas de los campos de España  ↔  `cerebro/grafo/INFORME.md` › 1 · cerebro · Registro de decisiones y 01 · Fuentes y acuerdos  [INFERIDA 0.75]
- `agentes/equipo/atencion.md` › Cómo trabaja  ↔  `cerebro/grafo/INFORME.md` › 8 · agentes/habilidades · Atención a usuarios y Triaje de correo  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Estratega de producto

Cohesión 0.18 · 26 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta; Desarrollo web (y 18 más)

### 1 · agentes/habilidades · Redes sociales y Redes sociales

Cohesión 0.18 · 23 nodos: Redes sociales; Redes sociales; Tarea · Productor de la oficina (a las 9, 15 y 21); Calidad y revisión; Calidad y revisión; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Legal y privacidad; Motor de reels de Banderín (y 15 más)

### 2 · cerebro · Registro de decisiones y 01 · Fuentes y acuerdos

Cohesión 0.13 · 23 nodos: Registro de decisiones; 01 · Fuentes y acuerdos; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-011 · Ubicación de clubes desde `club_ubicacion.json`; Tarea: completar las tarjetas de los campos de España (y 15 más)

### 3 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.15 · 21 nodos: Informe del grafo de conocimiento; Procesos de Banderín; D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad (y 13 más)

### 4 · agentes/equipo · Reglas de todo el equipo y Analista y estratega de negocio

Cohesión 0.18 · 17 nodos: Reglas de todo el equipo; Analista y estratega de negocio; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Legal y privacidad; Director de Banderín; Registro de decisiones; Bibliotecario (y 9 más)

### 5 · cerebro · Comercial y alianzas y Cerebro de Banderín

Cohesión 0.18 · 17 nodos: Comercial y alianzas; Cerebro de Banderín; 02 · Arquitectura; Tarea · Comercial (días 8 y 22, 11:43); 03 · Producto (lo que puede hacer un usuario hoy); Oportunidades comerciales y alianzas; Prospección; 04 · Audiencia y mercado (y 9 más)

### 6 · agentes/habilidades · Estratega de producto y Estado del equipo

Cohesión 0.23 · 13 nodos: Estratega de producto; Estado del equipo; Desarrollo web; Banderín · contexto para Claude; Arreglar con cuidado; Tarea semanal · Estratega (jueves 10:51); Construir una propuesta aprobada; Propuestas de mejora (y 5 más)

### 7 · agentes/habilidades · Atención a usuarios y Operaciones (vigilante)

Cohesión 0.23 · 12 nodos: Atención a usuarios; Operaciones (vigilante); Registrar y aprender; Tarea · Atención (lunes y jueves, 09:13); Abrir una incidencia; Tarea · Operaciones (lunes y jueves, 07:47); Triaje de correo; Comprobar la salud de Banderín (y 4 más)

### 8 · agentes · Equipo de agentes de Banderín y Arranque y cierre común de todas las tareas programadas

Cohesión 0.33 · 10 nodos: Equipo de agentes de Banderín; Arranque y cierre común de todas las tareas programadas; Informe semanal · 2026-W49 (23–30/11/2026); 07 · Métricas; Tareas programadas de los agentes; Tarea semanal · Analista (lunes 08:16); Preguntas para Juan; Pendientes de montaje (y 2 más)

### 9 · agentes/equipo · Posicionamiento en Google y Tarea · Posicionamiento (días 1 y 15, 11:07)

Cohesión 0.83 · 4 nodos: Posicionamiento en Google; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Memoria · Posicionamiento en Google

## Huecos

- **Documentos sin ninguna relación** (0): ninguno
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (0): ninguna
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 3 con las comunidades 1, 2, 4, 5?**
  _Intermediación alta (0.364): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 2 con las comunidades 3, 4, 5, 6?**
  _Intermediación alta (0.158): es un puente entre temas._
- **¿Por qué «Atención a usuarios» conecta la comunidad 7 con las comunidades 0, 1, 2, 3?**
  _Intermediación alta (0.091): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 5 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/dev.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
