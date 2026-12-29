<!-- Generado por tools/brain_build.py (tools/grafo.py). No editar a mano. -->
# Informe del grafo de conocimiento

Cómo está conectado el cerebro de Varios: qué sostiene todo, qué temas forman grupos, qué conecta temas distintos, qué falta y qué preguntas conviene hacerse. Se regenera con el cerebro (D-018); no forma parte del grafo.

## Resumen

- 773 nodos: seccion 576, documento 118, decision 25, habilidad 20, agente 13, proceso 12, departamento 5, fuente 4.
- 736 relaciones: 76 % EXTRACTADAS (escritas en la fuente), 24 % INFERIDAS (temas compartidos, con puntuación) y 0 AMBIGUAS (para revisar).
- 11 comunidades de temas.

## Nodos centrales

Lo que más cosas conecta. Si cambia, cambia mucho.

1. **Informe del grafo de conocimiento** (`cerebro/grafo/INFORME.md`) · 46 conexiones
2. **Registro de decisiones** (`cerebro/decisiones.md`) · 35 conexiones
3. **Equipo de agentes de Banderín** (`agentes/README.md`) · 23 conexiones
4. **Atención a usuarios** (`agentes/equipo/atencion.md`) · 22 conexiones
5. **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · 21 conexiones
6. **Estratega de producto** (`agentes/equipo/estratega.md`) · 21 conexiones
7. **Tarea semanal · La semana de redes, entera (domingo)** (`agentes/tareas/planificador.md`) · 20 conexiones
8. **Cerebro de Banderín** (`cerebro/README.md`) · 19 conexiones
9. **Analista y estratega de negocio** (`agentes/equipo/analista.md`) · 19 conexiones
10. **Redes sociales** (`agentes/equipo/redes.md`) · 19 conexiones
11. **Arranque y cierre común de todas las tareas programadas** (`agentes/tareas/COMUN.md`) · 19 conexiones
12. **Estado del equipo** (`agentes/ESTADO.md`) · 18 conexiones

## Puentes entre temas

Nodos por los que pasa el camino entre comunidades distintas (intermediación).

- **Informe del grafo de conocimiento** · intermediación 0.325 · une la comunidad 3 con 1, 2, 4, 5, 6, 7
- **Registro de decisiones** · intermediación 0.159 · une la comunidad 2 con 1, 3, 4, 5, 6, 7
- **Redes sociales** · intermediación 0.094 · une la comunidad 4 con 0, 1, 3, 10
- **Atención a usuarios** · intermediación 0.093 · une la comunidad 1 con 0, 2, 3, 4, 5, 7
- **Estratega de producto** · intermediación 0.08 · une la comunidad 7 con 0, 1, 3, 5, 8, 10
- **Equipo de agentes de Banderín** · intermediación 0.075 · une la comunidad 1 con 3, 4, 5, 6, 7, 8
- **Analista y estratega de negocio** · intermediación 0.068 · une la comunidad 8 con 0, 1, 3, 5, 6, 7
- **D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan** · intermediación 0.066 · une la comunidad 7 con 1, 2, 3, 4, 6, 8
- **Cerebro de Banderín** · intermediación 0.056 · une la comunidad 5 con 1, 2, 3, 4, 6, 7
- **Tarea semanal · La semana de redes, entera (domingo)** · intermediación 0.056 · une la comunidad 4 con 2, 3, 6, 7, 8

## Conexiones sorprendentes

Secciones de carpetas y comunidades distintas que tratan lo mismo y no se enlazan. Relación INFERIDA: compruébala.

- `agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md` › P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia  ↔  `cerebro/grafo/INFORME.md` › 5 · cerebro · Cerebro de Banderín y Comercial y alianzas  [INFERIDA 0.75]
- `agentes/bandeja/2026-12-08-maspalomas-golf.md` › Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  ↔  `cerebro/grafo/INFORME.md` › 10 · agentes/bandeja · Oportunidades comerciales y alianzas y Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  [INFERIDA 0.75]
- `agentes/comercial/oportunidades.md` › Oportunidades comerciales y alianzas  ↔  `cerebro/grafo/INFORME.md` › 10 · agentes/bandeja · Oportunidades comerciales y alianzas y Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario  [INFERIDA 0.75]

## Comunidades

### 0 · Habilidades · Analista y estratega de negocio y Estratega de producto

Cohesión 0.15 · 32 nodos: Analista y estratega de negocio; Estratega de producto; Operaciones (vigilante); Redes sociales; Leer y citar el cerebro; Comercial y alianzas; Atención a usuarios; Separar hecho, hipótesis y propuesta (y 24 más)

### 1 · agentes/equipo · Equipo de agentes de Banderín y Atención a usuarios

Cohesión 0.15 · 28 nodos: Equipo de agentes de Banderín; Atención a usuarios; Operaciones (vigilante); Estado del equipo; Reglas de todo el equipo; Leer y citar el cerebro; Legal y privacidad; Separar hecho, hipótesis y propuesta (y 20 más)

### 2 · cerebro · Registro de decisiones y D-014 · Ningún agente escribe a terceros ni borra datos de usuarios

Cohesión 0.11 · 25 nodos: Registro de decisiones; D-014 · Ningún agente escribe a terceros ni borra datos de usuarios; 01 · Fuentes y acuerdos; D-018 · Las piezas para Instagram de Banderín se programan solas en Metricool; D-015 · Las mejoras de la web las propone el estratega y solo se construyen con el «ok» de Juan; D-023 · Probar ganchos con reels de prueba y repetir lo que gana; D-019 · Tarjetas de los campos (par y hándicap de cada hoyo) para el juego en directo; D-024 · Cada pieza, distinta (y 17 más)

### 3 · cerebro/grafo · Informe del grafo de conocimiento y Procesos de Banderín

Cohesión 0.16 · 20 nodos: Informe del grafo de conocimiento; Procesos de Banderín; Memoria · Analista y estratega de negocio; P01 · Actualizar torneos; P02 · Avisos por correo; P03 · Salud; P04 · Métricas semanales; P05 · Vigilancia de seguridad (y 12 más)

### 4 · marketing/reels · Tarea semanal · La semana de redes, entera (domingo) y Redes sociales

Cohesión 0.23 · 20 nodos: Tarea semanal · La semana de redes, entera (domingo); Redes sociales; Tarea · Redes sociales (martes, jueves y sábado, 10:23); Ciclo de producción de una pieza; Ganchos: 26 fórmulas adaptadas a Banderín; Estilos de reel de Banderín; Registro de piezas; Motor de reels de Banderín (y 12 más)

### 5 · cerebro · Cerebro de Banderín y Comercial y alianzas

Cohesión 0.15 · 18 nodos: Cerebro de Banderín; Comercial y alianzas; P-001 · «Encajan conmigo» que funcione al primer toque: dos preguntas y la lista se limpia; 02 · Arquitectura; 03 · Producto (lo que puede hacer un usuario hoy); Banderín · contexto para Claude; Tarea · Comercial (días 8 y 22, 11:43); P-002 · «¿Te falta pareja?» en la ficha de cada torneo por parejas (y 10 más)

### 6 · agentes/historico · Informe semanal · 2026-W50 (30/11–6/12/2026) y Informe semanal · 2026-W51 (7/12–13/12/2026)

Cohesión 0.33 · 18 nodos: Informe semanal · 2026-W50 (30/11–6/12/2026); Informe semanal · 2026-W51 (7/12–13/12/2026); Informe semanal · 2026-W52 (14/12–20/12/2026); D-016 · Meta: 300 suscriptores activos antes del 1/03/2027; Informe semanal · 2026-W49 (23–30/11/2026); Informe semanal · 2026-W53 (21/12–27/12/2026); Tarea semanal · Analista (lunes 08:16); 07 · Métricas (y 10 más)

### 7 · agentes/tareas · D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan y Estratega de producto

Cohesión 0.23 · 17 nodos: D-020 · Autonomía total: la oficina trabaja sola, sin el ok de Juan; Estratega de producto; Arranque y cierre común de todas las tareas programadas; El Centro de control (panel de Juan); Tarea · Productor de la oficina (a las 9, 15 y 21); Desarrollo web; Tarea semanal · Estratega (jueves 10:51); Arreglar con cuidado (y 9 más)

### 8 · agentes/habilidades · D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo y Analista y estratega de negocio

Cohesión 0.33 · 7 nodos: D-021 · Nada queda pendiente de Juan: lo que esperaba su OK queda aprobado y desde hoy todo se aprueba solo; Analista y estratega de negocio; Preguntas para Juan; Tres decisiones tomadas; Memoria · Estratega de producto; Informe semanal; Informe semanal

### 9 · agentes/bandeja · Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario y Golf Las Américas (Tenerife) · borrador listo

Cohesión 0.8 · 6 nodos: Maspalomas Golf (Gran Canaria) · borrador listo, SIN destinatario; Golf Las Américas (Tenerife) · borrador listo; Larrabea Golf (Álava) · borrador listo; Golf del Sur (Tenerife) · borrador listo; Izki Golf (Álava) · borrador listo; Tecina Golf (La Gomera) · borrador listo · prioridad baja

### 10 · agentes/habilidades · Posicionamiento en Google y Registrar y aprender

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

- **¿Por qué «Informe del grafo de conocimiento» conecta la comunidad 3 con las comunidades 1, 2, 4, 5?**
  _Intermediación alta (0.325): es un puente entre temas._
- **¿Por qué «Registro de decisiones» conecta la comunidad 2 con las comunidades 1, 3, 4, 5?**
  _Intermediación alta (0.159): es un puente entre temas._
- **¿Por qué «Redes sociales» conecta la comunidad 4 con las comunidades 0, 1, 3, 10?**
  _Intermediación alta (0.094): es un puente entre temas._
- **¿Se aprueba D-016 · Meta: 300 suscriptores activos antes del 1/03/2027? Sigue en propuesta y la citan 15 secciones.**
  _Una decisión en propuesta que ya sostiene mucho contenido._
- **¿Deberían enlazarse «agentes/propuestas/P-001-encajan-conmigo-dos-preguntas.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._
- **¿Deberían enlazarse «agentes/bandeja/2026-12-08-maspalomas-golf.md» y «cerebro/grafo/INFORME.md»?**
  _Tratan lo mismo (relación INFERIDA 0.75) pero no se citan._

## Cómo usarlo

- En la oficina, cada agente recibe las secciones que encajan con su encargo **y lo conectado a ellas** (decisiones, procesos, fuentes y secciones relacionadas), con la etiqueta de confianza de cada relación.
- En local: `python3 tools/grafo.py consulta "pregunta"`, `camino "A" "B"` y `explica "X"`.
- Las relaciones INFERIDAS son pistas, no hechos: si una es buena, conviértela en un enlace en el documento y pasará a EXTRACTADA.
