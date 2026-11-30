<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 595 nodos: seccion 429, documento 93, habilidad 20, decision 19, agente 13, proceso 12, departamento 5, fuente 4.
- 533 relaciones: 80 % EXTRACTADAS (escritas en la fuente), 20 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 12 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 45 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 27 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 23 conexiones
4. **Estado del equipo** (`agentes/ESTADO.md`) · 20 conexiones
5. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 19 conexiones
6. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
7. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
8. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 18 conexiones
9. **Estratega de producto** (`agentes/equipo/estratega.md`) · 18 conexiones
10. **Operaciones (vigilante)** (`agentes/equipo/operaciones.md`) · 17 conexiones
11. **Redes sociales** (`agentes/equipo/redes.md`) · 17 conexiones
12. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 15 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.342 · une la comunidad 2 con 1, 3, 4, 5, 6, 7
- **Registro de decisiones** · intermediación 0.149 · une la comunidad 1 con 2, 4, 8
- **Atención a usuarios** · intermediación 0.09 · une la comunidad 10 con 0, 1, 2, 3, 4, 5
- **Equipo de agentes de Banderín** · intermediación 0.087 · une la comunidad 4 con 2, 3, 5, 6, 7, 8
- **Estratega de producto** · intermediación 0.082 · une la comunidad 3 con 2, 4, 6, 8, 10, 11
- **Redes sociales** · intermediación 0.082 · une la comunidad 5 con 0, 2, 4, 11
- **Analista y estratega de negocio** · intermediación 0.079 · une la comunidad 6 con 0, 2, 4, 10, 11
- **Comercial y alianzas** · intermediación 0.078 · une la comunidad 7 con 0, 2, 3, 4, 5, 6
- **Estado del equipo** · intermediación 0.067 · une la comunidad 4 con 1, 2, 3, 5, 6, 7
- **Cerebro de Banderín** · intermediación 0.066 · une la comunidad 8 con 1, 2, 3, 4, 5, 6

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Operaciones (vigilante)

Cohesión 0.17 · 27 nodos: Analista y estratega de negocio; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta; Calidad y revisión (y 19 más)

### 1 · cerebro · Registro de decisiones y 01 · Fuentes y acuerdos

Cohesión 0.13 · 23 nodos: Registro de decisiones; 01 · Fuentes y acuerdos; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-011 · Ubicación de clubes desde `club_ubicacion.json`; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; Memoria · Operaciones (vigilante) (y 15 más)

### 2 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.15 · 21 nodos: Informe del grafo de conocimiento; Procesos de Banderín; D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad (y 13 más)

### 3 · agentes/habilidades · Estratega de producto y Estratega de producto

Cohesión 0.2 · 18 nodos: Estratega de producto; Estratega de producto; Desarrollo web; Desarrollo web; Arreglar con cuidado; Tarea semanal · Estratega (jueves 10:51); Arreglar con cuidado; Construir una propuesta aprobada (y 10 más)

### 4 · agentes/equipo · Equipo de agentes de Banderín y Estado del equipo

Cohesión 0.2 · 18 nodos: Equipo de agentes de Banderín; Estado del equipo; Reglas de todo el equipo; Leer y citar el cerebro; Legal y privacidad; Calidad y revisión; Director de Banderín; Registro de decisiones (y 10 más)

### 5 · agentes/habilidades · Redes sociales y Tarea · Productor de la oficina (a las 9, 15 y 21)

Cohesión 0.33 · 13 nodos: Redes sociales; Tarea · Productor de la oficina (a las 9, 15 y 21); Tarea · Redes sociales (martes, jueves y sábado, 10:23); Voz de Banderín; Hacer un reel; Motor de reels de Banderín; Controles antes de publicar; 06 · Redes sociales (y 5 más)

### 6 · agentes/habilidades · Analista y estratega de negocio y Separar hecho, hipótesis y propuesta

Cohesión 0.23 · 13 nodos: Analista y estratega de negocio; Separar hecho, hipótesis y propuesta; Informe semanal · 2026-W49 (23–30/11/2026); 07 · Métricas; Tarea semanal · Analista (lunes 08:16); Tres decisiones para Juan; Pendientes de montaje; 08 · Negocio (y 5 más)

### 7 · agentes/equipo · Comercial y alianzas y Tarea · Comercial (días 8 y 22, 11:43)

Cohesión 0.36 · 8 nodos: Comercial y alianzas; Tarea · Comercial (días 8 y 22, 11:43); Oportunidades comerciales y alianzas; Prospección; Bandeja de salida (borradores); 00 · Qué es Banderín; Prospección; Memoria · Comercial y alianzas

### 8 · cerebro · Cerebro de Banderín y Arranque y cierre común de todas las tareas programadas

Cohesión 0.43 · 8 nodos: Cerebro de Banderín; Arranque y cierre común de todas las tareas programadas; 02 · Arquitectura; Banderín · contexto para Claude; 03 · Producto (lo que puede hacer un usuario hoy); Banderín; 12 · Personas y contactos; 11 · Glosario

### 9 · agentes/habilidades · Operaciones (vigilante) y Abrir una incidencia

Cohesión 0.47 · 6 nodos: Operaciones (vigilante); Abrir una incidencia; Tarea · Operaciones (lunes y jueves, 07:47); Comprobar la salud de Banderín; 09 · Riesgos; Comprobar la salud de Banderín

### 10 · agentes/habilidades · Atención a usuarios y Tarea · Atención (lunes y jueves, 09:13)

Cohesión 0.4 · 6 nodos: Atención a usuarios; Tarea · Atención (lunes y jueves, 09:13); Triaje de correo; Borrador de correo; Triaje de correo; Casos de atención y respuestas que ya funcionan

### 11 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender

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
  _Intermediación alta (0.342): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 1 con las comunidades 2, 4, 8?**
  _Intermediación alta (0.149): es un puente entre temas._
- **¿Por qué «Atención a usuarios» conecta la comunidad 10 con las comunidades 0, 1, 2, 3?**
  _Intermediación alta (0.09): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 5 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/tareas/README.md» y «cerebro/02-arquitectura.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
