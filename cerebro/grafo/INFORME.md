<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 756 nodos: seccion 563, documento 116, decision 23, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 702 relaciones: 78 % EXTRACTADAS (escritas en la fuente), 22 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 12 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 46 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 35 conexiones
3. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 22 conexiones
4. **Estratega de producto** (`agentes/equipo/estratega.md`) · 22 conexiones
5. **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · 21 conexiones
6. **Equipo de agentes de Banderín** (`agentes/README.md`) · 21 conexiones
7. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
8. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 19 conexiones
9. **Comercial y alianzas** (`agentes/equipo/comercial.md`) · 19 conexiones
10. **Redes sociales** (`agentes/equipo/redes.md`) · 19 conexiones
11. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 19 conexiones
12. **Estado del equipo** (`agentes/ESTADO.md`) · 18 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.33 · une la comunidad 2 con 1, 3, 4, 5, 6, 7
- **Registro de decisiones** · intermediación 0.164 · une la comunidad 1 con 2, 3, 4, 5, 6, 7
- **Redes sociales** · intermediación 0.094 · une la comunidad 3 con 0, 2, 4, 8, 11
- **Estratega de producto** · intermediación 0.09 · une la comunidad 5 con 0, 2, 4, 7, 8, 9
- **Atención a usuarios** · intermediación 0.09 · une la comunidad 8 con 0, 1, 2, 3, 4, 5
- **Analista y estratega de negocio** · intermediación 0.063 · une la comunidad 9 con 0, 2, 4, 5, 6, 7
- **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · intermediación 0.062 · une la comunidad 5 con 1, 2, 3, 4, 6, 9
- **Equipo de agentes de Banderín** · intermediación 0.062 · une la comunidad 4 con 2, 3, 5, 6, 7, 8
- **Comercial y alianzas** · intermediación 0.061 · une la comunidad 7 con 0, 2, 4, 5, 8, 9
- **Cerebro de Banderín** · intermediación 0.054 · une la comunidad 7 con 1, 2, 3, 4, 5, 6

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/equipo/operaciones.md` › Operaciones (vigilante)  ↔  `cerebro/grafo/INFORME.md` › 10 · agentes/habilidades · Operaciones (vigilante) y Tarea · Operaciones (lunes y jueves, 07:47)  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/grafo/INFORME.md` › 7 · agentes/bandeja · Comercial y alianzas y Tarea · Comercial (días 8 y 22, 11:43)  [INFERIDA 0.75]
- `cerebro/decisiones.md` › Registro de decisiones  ↔  `marketing/reels/ganchos.md` › Ganchos: 26 fórmulas adaptadas a Banderín  [INFERIDA 0.75]
- `cerebro/decisiones.md` › Registro de decisiones  ↔  `marketing/reels/swipe.md` › Lo que funciona fuera (investigación mensual)  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Estratega de producto

Cohesión 0.15 · 33 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 25 más)

### 1 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.13 · 22 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; 01 · Fuentes y acuerdos; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; Memoria · Operaciones (vigilante); D-010 · Golf Directo autoriza el bot (Griñón, 11:10) (y 14 más)

### 2 · agentes/propuestas · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.15 · 21 nodos: Informe del grafo de conocimiento; Procesos de Banderín; P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales (y 13 más)

### 3 · marketing/reels · Tarea semanal · La semana de redes, entera (domingo) y Redes sociales

Cohesión 0.25 · 19 nodos: Tarea semanal · La semana de redes, entera (domingo); Redes sociales; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Ganchos: 26 fórmulas adaptadas a Banderín; Registro de piezas; Motor de reels de Banderín; Estilos de reel de Banderín; Ciclo de producción de una pieza (y 11 más)

### 4 · agentes/equipo · Equipo de agentes de Banderín y Estado del equipo

Cohesión 0.25 · 17 nodos: Equipo de agentes de Banderín; Estado del equipo; Reglas de todo el equipo; Leer y citar el cerebro; Separar hecho, hipótesis y propuesta; Legal y privacidad; Director de Banderín; Calidad y revisión (y 9 más)

### 5 · agentes/tareas · D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan y Estratega de producto

Cohesión 0.22 · 17 nodos: D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Estratega de producto; Arranque y cierre común de todas las tareas programadas; El Centro de control (panel de Juan); Tarea · Productor de la oficina (a las 9, 15 y 21); Desarrollo web; Arreglar con cuidado; Tarea semanal · Estratega (jueves 10:51) (y 9 más)

### 6 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)

Cohesión 0.36 · 16 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W51 (7/12–13/12/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Informe semanal · 2026-W52 (14/12–20/12/2026); Informe semanal · 2026-W49 (23–30/11/2026); Tarea semanal · Analista (lunes 08:16); 07 · Métricas; D-022 · Cuatro piezas a la semana en Instagram (martes, miércoles, viernes y domingo) (y 8 más)

### 7 · cerebro · Comercial y alianzas y Cerebro de Banderín

Cohesión 0.17 · 16 nodos: Comercial y alianzas; Cerebro de Banderín; 02 · Arquitectura; 03 · Producto (lo que puede hacer un usuario hoy); Banderín · contexto para Claude; Oportunidades comerciales y alianzas; Tarea · Comercial (días 8 y 22, 11:43); 04 · Audiencia y mercado (y 8 más)

### 8 · agentes/habilidades · Atención a usuarios y Operaciones (vigilante)

Cohesión 0.21 · 12 nodos: Atención a usuarios; Operaciones (vigilante); Voz de Banderín; Tarea · Operaciones (lunes y jueves, 07:47); Abrir una incidencia; Triaje de correo; Comprobar la salud de Banderín; Borrador de correo (y 4 más)

### 9 · agentes/habilidades · D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo y Analista y estratega de negocio

Cohesión 0.29 · 8 nodos: D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; Analista y estratega de negocio; Preguntas para Juan; Tres decisiones tomadas; Memoria · Estratega de producto; Memoria · Analista y estratega de negocio; Informe semanal; Informe semanal

### 10 · agentes/bandeja · Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario y Golf Las Américas (Tenerife) · borrador listo

Cohesión 0.73 · 6 nodos: Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario; Golf Las Américas (Tenerife) · borrador listo; Golf del Sur (Tenerife) · borrador listo; Larrabea Golf (Álava) · borrador listo; Izki Golf (Álava) · borrador listo; Tecina Golf (La Gomera) · borrador listo · prioridad baja

### 11 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender

Cohesión 0.6 · 5 nodos: Posicionamiento en Google; Registrar y aprender; Tarea · Posicionamiento (días 1 y 15, 11:07); Mejora de posicionamiento; Memoria · Posicionamiento en Google

## Huecos

- **Documentos sin ninguna relación** (1): `agentes/bandeja/README.md`
- **Decisiones que no cita ninguna sección** (0): ninguna
- **Procesos sin especialista responsable** (12): P01, P02, P03, P04, P05, P06, P07, P08, P09, P10, P11, P12
- **Fuentes registradas que nadie cita** (0): ninguna
- **Referencias rotas** (se citan pero no existen): ninguna
- **Enlaces ambiguos** (un nombre de archivo con varios destinos): 0

## Preguntas sugeridas

_Preguntas que este grafo ayuda a responder o que conviene decidir:_

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 2 con las comunidades 1, 3, 4, 5?**
  _Intermediación alta (0.33): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 1 con las comunidades 2, 3, 4, 5?**
  _Intermediación alta (0.164): es un puente entre temas._
- **¿Por qué «Redes sociales» conecta la comunidad 3 con las comunidades 0, 2, 4, 8?**
  _Intermediación alta (0.094): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 15 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/equipo/operaciones.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/comercial/oportunidades.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
