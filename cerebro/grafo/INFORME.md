<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 786 nodos: seccion 588, documento 119, decision 25, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 738 relaciones: 75 % EXTRACTADAS (escritas en la fuente), 25 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 13 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 43 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 35 conexiones
3. **Estratega de producto** (`agentes/equipo/estratega.md`) · 23 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 22 conexiones
5. **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · 21 conexiones
6. **Equipo de agentes de Banderín** (`agentes/README.md`) · 21 conexiones
7. **Tarea semanal · La semana de redes, entera (domingo)** (`agentes/tareas/planificador.md`) · 20 conexiones
8. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
9. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 19 conexiones
10. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 19 conexiones
11. **Redes sociales** (`agentes/equipo/redes.md`) · 19 conexiones
12. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 19 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.321 · une la comunidad 7 con 1, 2, 3, 4, 5, 6
- **Registro de decisiones** · intermediación 0.168 · une la comunidad 1 con 2, 3, 4, 5, 6, 7
- **Estratega de producto** · intermediación 0.094 · une la comunidad 6 con 0, 4, 5, 7, 8, 11
- **Redes sociales** · intermediación 0.09 · une la comunidad 3 con 0, 4, 5, 7, 8, 11
- **Atención a usuarios** · intermediación 0.087 · une la comunidad 8 con 0, 1, 3, 4, 5, 6
- **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · intermediación 0.065 · une la comunidad 6 con 1, 2, 3, 4, 5, 7
- **Analista y estratega de negocio** · intermediación 0.062 · une la comunidad 9 con 0, 2, 4, 5, 6, 7
- **Equipo de agentes de Banderín** · intermediación 0.061 · une la comunidad 5 con 2, 3, 4, 6, 7, 8
- **Cerebro de Banderín** · intermediación 0.06 · une la comunidad 4 con 1, 2, 3, 5, 6, 7
- **Comercial y alianzas** · intermediación 0.06 · une la comunidad 8 con 0, 4, 5, 6, 7, 9

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md` › P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia  ↔  `cerebro/grafo/INFORME.md` › 12 · agentes/propuestas · P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia y P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas  [INFERIDA 0.85]
- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 6 · cerebro · Cerebro de Banderín y Operaciones (vigilante)  [INFERIDA 0.75]
- `agentes/memoria/analista.md` › Lecciones  ↔  `cerebro/grafo/INFORME.md` › 3 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)  [INFERIDA 0.75]
- `agentes/bandeja/2026-12-08-maspalomas-golf.md` › Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  ↔  `cerebro/grafo/INFORME.md` › 9 · agentes/bandeja · Golf Las Américas (Tenerife) · borrador listo y Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  [INFERIDA 0.75]
- `agentes/tareas/README.md` › Automatizaciones sin IA (GitHub Actions, gratis, sin tokens)  ↔  `cerebro/02-arquitectura.md` › Seguridad y copias  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/grafo/INFORME.md` › 9 · agentes/bandeja · Golf Las Américas (Tenerife) · borrador listo y Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  [INFERIDA 0.75]

## Comunidades

### 0 · Agentes de la oficina · Analista y estratega de negocio y Estratega de producto

Cohesión 0.16 · 31 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 23 más)

### 1 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.11 · 25 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; 01 · Fuentes y acuerdos; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-023 · Probar ganchos con reels de prueba y repetir lo que gana; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-024 · Cada pieza, distinta (y 17 más)

### 2 · agentes/historico · Informe semanal · 2026-W51 (7/12–13/12/2026) y Informe semanal · 2026-W50 (30/11–6/12/2026)

Cohesión 0.33 · 18 nodos: Informe semanal · 2026-W51 (7/12–13/12/2026); Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W52 (14/12–20/12/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Informe semanal · 2026-W49 (23–30/11/2026); Informe semanal · 2026-W53 (21/12–27/12/2026); Tarea semanal · Analista (lunes 08:16); 07 · Métricas (y 10 más)

### 3 · marketing/reels · Tarea semanal · La semana de redes, entera (domingo) y Redes sociales

Cohesión 0.25 · 18 nodos: Tarea semanal · La semana de redes, entera (domingo); Redes sociales; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Ciclo de producción de una pieza; Registro de piezas; Ganchos: 26 fórmulas adaptadas a Banderín; Estilos de reel de Banderín; Memoria · Redes sociales (y 10 más)

### 4 · cerebro · Cerebro de Banderín y Operaciones (vigilante)

Cohesión 0.17 · 17 nodos: Cerebro de Banderín; Operaciones (vigilante); Desarrollo web; Arreglar con cuidado; 02 · Arquitectura; Banderín · contexto para Claude; Tarea · Operaciones (lunes y jueves, 07:47); Abrir una incidencia (y 9 más)

### 5 · agentes/equipo · Equipo de agentes de Banderín y Estado del equipo

Cohesión 0.25 · 17 nodos: Equipo de agentes de Banderín; Estado del equipo; Reglas de todo el equipo; Leer y citar el cerebro; Legal y privacidad; Separar hecho, hipótesis y propuesta; Director de Banderín; Calidad y revisión (y 9 más)

### 6 · agentes/tareas · D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan y Estratega de producto

Cohesión 0.22 · 16 nodos: D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Estratega de producto; Arranque y cierre común de todas las tareas programadas; El Centro de control (panel de Juan); Tarea · Productor de la oficina (a las 9, 15 y 21); Construir una propuesta; Tareas programadas de los agentes; Tarea semanal · Estratega (jueves 10:51) (y 8 más)

### 7 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.25 · 15 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad; P06 · Copia de seguridad (y 7 más)

### 8 · agentes/habilidades · Atención a usuarios y Comercial y alianzas

Cohesión 0.19 · 14 nodos: Atención a usuarios; Comercial y alianzas; Voz de Banderín; Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43); Triaje de correo; Prospección; 08 · Negocio (y 6 más)

### 9 · agentes/habilidades · D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo y Analista y estratega de negocio

Cohesión 0.33 · 7 nodos: D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; Analista y estratega de negocio; Preguntas para Juan; Tres decisiones tomadas; Memoria · Analista y estratega de negocio; Informe semanal; Informe semanal

### 10 · agentes/bandeja · Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario y Golf Las Américas (Tenerife) · borrador listo

Cohesión 0.8 · 6 nodos: Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario; Golf Las Américas (Tenerife) · borrador listo; Larrabea Golf (Álava) · borrador listo; Golf del Sur (Tenerife) · borrador listo; Izki Golf (Álava) · borrador listo; Tecina Golf (La Gomera) · borrador listo · prioridad baja

### 11 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender

Cohesión 0.6 · 5 nodos: Posicionamiento en Google; Registrar y aprender; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Memoria · Posicionamiento en Google

### 12 · agentes/propuestas · P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia y P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas

Cohesión 0.67 · 4 nodos: P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas; P-003 · «Avísame cuando abra» en la ficha de los torneos que aún no abren inscripción; 03 · Producto (lo que puede hacer un usuario hoy)

## Huecos

- **Documentos sin ninguna relación** (1): `agentes/incidencias/README.md`
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (4): F-FED, F-GD, F-NC, F-RFEG
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 7 con las comunidades 1, 2, 3, 4?**
  _Intermediación alta (0.321): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 1 con las comunidades 2, 3, 4, 5?**
  _Intermediación alta (0.168): es un puente entre temas._
- **¿Por qué «Estratega de producto» conecta la comunidad 6 con las comunidades 0, 4, 5, 7?**
  _Intermediación alta (0.094): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 15 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.85) pero no se citan._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
