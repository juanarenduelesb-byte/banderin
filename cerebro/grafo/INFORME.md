<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 580 nodos: seccion 418, documento 89, habilidad 20, decision 19, agente 13, proceso 12, departamento 5, fuente 4.
- 520 relaciones: 81 % EXTRACTADAS (escritas en la fuente), 19 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 11 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 46 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 26 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 23 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 19 conexiones
5. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
6. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
7. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 18 conexiones
8. **Estratega de producto** (`agentes/equipo/estratega.md`) · 18 conexiones
9. **Redes sociales** (`agentes/equipo/redes.md`) · 17 conexiones
10. **Estado del equipo** (`agentes/ESTADO.md`) · 16 conexiones
11. **Operaciones (vigilante)** (`agentes/equipo/operaciones.md`) · 16 conexiones
12. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 15 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.361 · une la comunidad 2 con 1, 3, 4, 5, 6, 7
- **Registro de decisiones** · intermediación 0.149 · une la comunidad 1 con 2, 3, 4
- **Atención a usuarios** · intermediación 0.095 · une la comunidad 8 con 0, 2, 3, 4, 5, 6
- **Estratega de producto** · intermediación 0.089 · une la comunidad 6 con 2, 3, 4, 7, 8, 10
- **Equipo de agentes de Banderín** · intermediación 0.088 · une la comunidad 3 con 2, 4, 5, 6, 7, 8
- **Redes sociales** · intermediación 0.084 · une la comunidad 5 con 0, 2, 3, 10
- **Analista y estratega de negocio** · intermediación 0.08 · une la comunidad 7 con 0, 2, 3, 4, 8, 10
- **Comercial y alianzas** · intermediación 0.08 · une la comunidad 4 con 0, 2, 3, 5, 7, 8
- **Cerebro de Banderín** · intermediación 0.069 · une la comunidad 4 con 1, 2, 3, 5, 7, 9
- **Operaciones (vigilante)** · intermediación 0.058 · une la comunidad 9 con 0, 1, 2, 3, 4, 8

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Operaciones (vigilante)

Cohesión 0.17 · 27 nodos: Analista y estratega de negocio; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta; Calidad y revisión (y 19 más)

### 1 · cerebro · Registro de decisiones y 01 · Fuentes y acuerdos

Cohesión 0.13 · 21 nodos: Registro de decisiones; 01 · Fuentes y acuerdos; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; Memoria · Operaciones (vigilante); D-011 · Ubicación de clubes desde `club_ubicacion.json`; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan (y 13 más)

### 2 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.15 · 21 nodos: Informe del grafo de conocimiento; Procesos de Banderín; D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad (y 13 más)

### 3 · agentes/equipo · Equipo de agentes de Banderín y Reglas de todo el equipo

Cohesión 0.19 · 20 nodos: Equipo de agentes de Banderín; Reglas de todo el equipo; Estado del equipo; Arranque y cierre común de todas las tareas programadas; Leer y citar el cerebro; Legal y privacidad; Desarrollo web; Director de Banderín (y 12 más)

### 4 · cerebro · Comercial y alianzas y Cerebro de Banderín

Cohesión 0.19 · 16 nodos: Comercial y alianzas; Cerebro de Banderín; 02 · Arquitectura; Tarea · Comercial (días 8 y 22, 11:43); 03 · Producto (lo que puede hacer un usuario hoy); Oportunidades comerciales y alianzas; Prospección; 04 · Audiencia y mercado (y 8 más)

### 5 · agentes/habilidades · Redes sociales y Tarea · Productor de la oficina (a las 9, 15 y 21)

Cohesión 0.28 · 15 nodos: Redes sociales; Tarea · Productor de la oficina (a las 9, 15 y 21); Calidad y revisión; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Voz de Banderín; Hacer un reel; Motor de reels de Banderín; Controles antes de publicar (y 7 más)

### 6 · agentes/habilidades · Estratega de producto y Estratega de producto

Cohesión 0.24 · 14 nodos: Estratega de producto; Estratega de producto; Desarrollo web; Tarea semanal · Estratega (jueves 10:51); Arreglar con cuidado; Construir una propuesta aprobada; Propuestas de mejora; Construir una propuesta aprobada (y 6 más)

### 7 · agentes/habilidades · Analista y estratega de negocio y Separar hecho, hipótesis y propuesta

Cohesión 0.24 · 10 nodos: Analista y estratega de negocio; Separar hecho, hipótesis y propuesta; 07 · Métricas; Tarea semanal · Analista (lunes 08:16); Tres decisiones para Juan; Pendientes de montaje; Informe semanal; Informe semanal (y 2 más)

### 8 · agentes/habilidades · Atención a usuarios y Tarea · Atención (lunes y jueves, 09:13)

Cohesión 0.33 · 7 nodos: Atención a usuarios; Tarea · Atención (lunes y jueves, 09:13); Triaje de correo; Borrador de correo; Triaje de correo; Casos de atención y respuestas que ya funcionan; Memoria · Atención a usuarios

### 9 · agentes/habilidades · Operaciones (vigilante) y Abrir una incidencia

Cohesión 0.47 · 6 nodos: Operaciones (vigilante); Abrir una incidencia; Tarea · Operaciones (lunes y jueves, 07:47); Comprobar la salud de Banderín; 09 · Riesgos; Comprobar la salud de Banderín

### 10 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender

Cohesión 0.5 · 5 nodos: Posicionamiento en Google; Registrar y aprender; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Memoria · Posicionamiento en Google

## Huecos

- **Documentos sin ninguna relación** (0): ninguno
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (0): ninguna
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 2 con las comunidades 1, 3, 4, 5?**
  _Intermediación alta (0.361): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 1 con las comunidades 2, 3, 4?**
  _Intermediación alta (0.149): es un puente entre temas._
- **¿Por qué «Atención a usuarios» conecta la comunidad 8 con las comunidades 0, 2, 3, 4?**
  _Intermediación alta (0.095): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 4 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/tareas/README.md» y «cerebro/02-arquitectura.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
