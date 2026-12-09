<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 635 nodos: seccion 463, documento 99, habilidad 20, decision 19, agente 13, proceso 12, departamento 5, fuente 4.
- 565 relaciones: 77 % EXTRACTADAS (escritas en la fuente), 23 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 12 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 48 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 27 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 23 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 20 conexiones
5. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 19 conexiones
6. **Estratega de producto** (`agentes/equipo/estratega.md`) · 19 conexiones
7. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
8. **Estado del equipo** (`agentes/ESTADO.md`) · 18 conexiones
9. **Reglas de todo el equipo** (`agentes/REGLAS.md`) · 18 conexiones
10. **Redes sociales** (`agentes/equipo/redes.md`) · 17 conexiones
11. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 16 conexiones
12. **Operaciones (vigilante)** (`agentes/equipo/operaciones.md`) · 16 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.373 · une la comunidad 5 con 1, 2, 3, 4, 6, 7
- **Registro de decisiones** · intermediación 0.126 · une la comunidad 3 con 1, 2, 5, 6, 7, 9
- **Estratega de producto** · intermediación 0.091 · une la comunidad 1 con 2, 5, 9, 10, 11
- **Atención a usuarios** · intermediación 0.089 · une la comunidad 10 con 0, 1, 2, 3, 4, 5
- **Comercial y alianzas** · intermediación 0.081 · une la comunidad 8 con 0, 1, 2, 4, 5, 9
- **Equipo de agentes de Banderín** · intermediación 0.077 · une la comunidad 2 con 1, 4, 5, 6, 7, 8
- **Redes sociales** · intermediación 0.074 · une la comunidad 4 con 0, 1, 2, 5, 11
- **Analista y estratega de negocio** · intermediación 0.063 · une la comunidad 2 con 0, 1, 5, 7, 8, 9
- **Cerebro de Banderín** · intermediación 0.062 · une la comunidad 9 con 1, 2, 3, 4, 5, 6
- **Operaciones (vigilante)** · intermediación 0.057 · une la comunidad 6 con 0, 1, 2, 5, 9, 10

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md` › P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia  ↔  `cerebro/grafo/INFORME.md` › 5 · agentes/habilidades · Estratega de producto y Estratega de producto  [INFERIDA 0.75]
- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/01-fuentes-y-acuerdos.md` › Federaciones  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Operaciones (vigilante)

Cohesión 0.17 · 27 nodos: Analista y estratega de negocio; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta; Calidad y revisión (y 19 más)

### 1 · agentes/habilidades · Estratega de producto y Estado del equipo

Cohesión 0.17 · 21 nodos: Estratega de producto; Estado del equipo; Estratega de producto; Desarrollo web; Desarrollo web; Banderín · contexto para Claude; Arreglar con cuidado; Arreglar con cuidado (y 13 más)

### 2 · agentes/equipo · Equipo de agentes de Banderín y Reglas de todo el equipo

Cohesión 0.17 · 21 nodos: Equipo de agentes de Banderín; Reglas de todo el equipo; Analista y estratega de negocio; Legal y privacidad; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Calidad y revisión; Director de Banderín (y 13 más)

### 3 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.14 · 18 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-010 · Golf Directo autoriza el bot (Griñón, 11:10); D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-017 · La oficina trabaja con autonomía alta; D-009 · Condiciones de Golf Directo: (y 10 más)

### 4 · agentes/habilidades · Redes sociales y Tarea · Productor de la oficina (a las 9, 15 y 21)

Cohesión 0.32 · 14 nodos: Redes sociales; Tarea · Productor de la oficina (a las 9, 15 y 21); Tarea · Redes sociales (martes, jueves y sábado, 10:23); Motor de reels de Banderín; Voz de Banderín; Hacer un reel; Controles antes de publicar; 06 · Redes sociales (y 6 más)

### 5 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.27 · 14 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad; P06 · Copia de seguridad (y 6 más)

### 6 · agentes/tareas · Operaciones (vigilante) y 01 · Fuentes y acuerdos

Cohesión 0.29 · 11 nodos: Operaciones (vigilante); 01 · Fuentes y acuerdos; Arranque y cierre común de todas las tareas programadas; Preguntas para Juan; Memoria · Operaciones (vigilante); D-011 · Ubicación de clubes desde `club_ubicacion.json`; Tarea · Operaciones (lunes y jueves, 07:47); Tarea: completar las tarjetas de los campos de España (y 3 más)

### 7 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W49 (23–30/11/2026)

Cohesión 0.47 · 10 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W49 (23–30/11/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; 07 · Métricas; D-005 · Actualización tres veces al día con programador en Cloudflare; Pendientes de montaje; Tarea semanal · Analista (lunes 08:16); Datos de la semana 2026-W48 (y 2 más)

### 8 · agentes/bandeja · Comercial y alianzas y Oportunidades comerciales y alianzas

Cohesión 0.27 · 10 nodos: Comercial y alianzas; Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43); Prospección; Golf Las Américas (Tenerife) · borrador listo; Tecina Golf (La Gomera) · borrador listo · prioridad baja; Prospección; Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario (y 2 más)

### 9 · cerebro · Cerebro de Banderín y 02 · Arquitectura

Cohesión 0.24 · 10 nodos: Cerebro de Banderín; 02 · Arquitectura; 03 · Producto (lo que puede hacer un usuario hoy); 04 · Audiencia y mercado; 08 · Negocio; Banderín; 12 · Personas y contactos; 00 · Qué es Banderín (y 2 más)

### 10 · agentes/habilidades · Atención a usuarios y Triaje de correo

Cohesión 0.4 · 6 nodos: Atención a usuarios; Triaje de correo; Tarea · Atención (lunes y jueves, 09:13); Borrador de correo; Triaje de correo; Casos de atención y respuestas que ya funcionan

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
  _Intermediación alta (0.373): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 3 con las comunidades 1, 2, 5, 6?**
  _Intermediación alta (0.126): es un puente entre temas._
- **¿Por qué «Estratega de producto» conecta la comunidad 1 con las comunidades 2, 5, 9, 10?**
  _Intermediación alta (0.091): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 7 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/tareas/README.md» y «cerebro/02-arquitectura.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
