# Subir Banderín a la App Store, paso a paso

Orden pensado para que no falte nada. Lo marcado con 🤖 lo hace Claude (pídeselo); el resto lo haces tú en la web de Apple o en Cloudflare.

---

## Fase A · Cuenta de Apple (una vez)

1. **Apple Developer Program (99 €/año)**: https://developer.apple.com/programs/enroll → «Start your enrollment» con tu Apple ID. Como particular basta con el DNI; como empresa hace falta el número D-U-N-S. Apple tarda de unas horas a 2 días en aprobarlo.
2. Cuando esté aprobado, entra en https://developer.apple.com/account → **Membership details** y apunta el **Team ID** (10 letras y números). Pásaselo a Claude.
3. 🤖 Claude cambia el equipo de firma del proyecto (`DEVELOPMENT_TEAM`) a ese Team ID.
4. En el iPhone: **Ajustes → [tu nombre] → Contraseña y seguridad**: activa la verificación en dos pasos (Apple la exige).

## Fase B · Identificadores y llave de avisos (Certificates, IDs & Profiles)

En https://developer.apple.com/account/resources:

5. **Identifiers → «+» → App Groups** → Description `Banderin`, Identifier `group.es.banderin.app` → Register.
6. **Identifiers → «+» → App IDs → App** → Description `Banderin`, Bundle ID *Explicit* `es.banderin.app`. En Capabilities marca **App Groups** y **Push Notifications** → Continue → Register. Después ábrelo, en App Groups pulsa *Configure* y elige `group.es.banderin.app` → Save.
   (Si Xcode ya lo creó solo, ábrelo y marca esas dos casillas.)
7. **Identifiers → «+» → App IDs → App** → Description `Banderin Widgets`, Bundle ID `es.banderin.app.widgets`. Marca **App Groups** → configura `group.es.banderin.app` → Register.
8. **Keys → «+»** → Name `Banderin Push` → marca **Apple Push Notifications service (APNs)** → Configure: *Sandbox & Production* → Continue → Register → **Download** el archivo `AuthKey_XXXXXXXXXX.p8`. ⚠️ Solo se puede descargar una vez: guárdalo en un sitio seguro (no en GitHub). Apunta el **Key ID** (10 caracteres).

## Fase C · Llave de avisos en la web (Cloudflare)

9. https://dash.cloudflare.com → Workers & Pages → **banderin** → Settings → **Variables and Secrets** (entorno *Production*) → Add:
   - `APNS_KEY` → tipo **Secret** → pega el contenido completo del `.p8` (incluidas las líneas `-----BEGIN PRIVATE KEY-----` y `-----END PRIVATE KEY-----`).
   - `APNS_KEY_ID` → el Key ID del paso 8.
   - `APNS_TEAM_ID` → el Team ID del paso 2.
   Guarda y, en *Deployments*, pulsa **Retry deployment** del último para que las use.

## Fase D · Crear la app en App Store Connect

En https://appstoreconnect.apple.com → **Apps → «+» → Nueva app**:

10. Plataforma **iOS** · Nombre **Banderín** (si está cogido: «Banderín · Torneos de golf») · Idioma principal **Español (España)** · Bundle ID `es.banderin.app` · SKU `banderin-ios-1` · Acceso completo → Crear.

11. **Información de la app** (menú izquierdo):
    - Subtítulo (30 caracteres): `Torneos y partidas de golf`
    - Categoría principal **Deportes**; secundaria **Redes sociales**.
    - Derechos de contenido: «No contiene contenido de terceros que requiera derechos» → los torneos son datos públicos enlazados a su fuente.
    - **Clasificación por edades** → Editar y responde: violencia, sexo, drogas, apuestas… *Ninguno*; **Contenido generado por usuarios / chat sin restricciones: Sí**; acceso web sin restricciones: No. Saldrá 12+ o 17+; en *Override* elige **16+** (Social exige 16 años).

12. **Precios y disponibilidad** → Precio **Gratis** · Disponibilidad: todos los países (o solo España).

13. **Privacidad de la app**:
    - URL de la política: `https://banderin.es/#privacidad`
    - «¿Recopilas datos?» **Sí**. Marca exactamente esto, y en todos: *Vinculado a la identidad: Sí* · *Rastreo: No* · *Finalidad: Funcionalidad de la app*:
      - Información de contacto → **Dirección de correo electrónico** y **Nombre**
      - Contenido del usuario → **Fotos** y **Otro contenido del usuario** (partidas, mensajes, comentarios)
      - Identificadores → **ID de usuario**
      - Identificadores → **ID del dispositivo** (el identificador de avisos push)
      - Ubicación → **No** (la ubicación solo se usa en el mapa y no se guarda).
    - Publicar.

## Fase E · Subir la versión desde el Mac

14. 🤖 Claude prepara la versión: sube el número (`MARKETING_VERSION` 1.0, `CURRENT_PROJECT_VERSION` +1), comprueba que compila en Release, que el código de pruebas no entra y que lleva el equipo de pago.
15. En Xcode: **Xcode → Settings → Accounts** → «+» → Apple ID → entra con tu cuenta (la de pago). Selecciona el equipo y comprueba que no da error.
16. Abre `Banderin.xcodeproj`. Arriba, en el selector de destino, elige **Any iOS Device (arm64)**.
17. Menú **Product → Archive**. Tarda 1-3 minutos. Se abre el **Organizer**.
18. En el Organizer, con el archivo seleccionado: **Distribute App → App Store Connect → Upload** → deja todo marcado por defecto (firma automática) → Upload. Si pregunta por cifrado, ya está respondido en la app (solo HTTPS).
19. Espera el correo «The following build has completed processing» (10-30 min). Si llega un correo de problemas (ITMS-…), pásaselo a Claude.

## Fase F · Probar con TestFlight (recomendado)

20. App Store Connect → tu app → **TestFlight**. La compilación aparece; en *Información de cumplimiento* ya va respondida.
21. **Pruebas internas** → «+» → crea un grupo («Yo») → añádete con tu correo → el iPhone recibe la invitación.
22. Instala **TestFlight** desde la App Store en el iPhone, acepta la invitación e instala Banderín. Esta versión **sí** tiene push y widgets.
23. Prueba: entrar, Feed, publicar partida, seguir, comentar, mensajes del chat (con otra cuenta, que te llegue el aviso con sonido de drive), widget en la pantalla de inicio, borrar cuenta (con una cuenta de prueba).

## Fase G · Ficha de la App Store

En tu app → **Distribución → iOS App 1.0 (Preparar para el envío)**:

24. **Capturas de pantalla** (obligatorias): iPhone **6,9"** (1320 × 2868 o 1290 × 2796), de 3 a 10. 🤖 Claude puede generarlas desde el simulador con datos de ejemplo. Recomendadas: Feed · Explorar lista · Mapa · Ficha de torneo · Partida con chat · Juego en directo · Perfil.
25. **Texto promocional** (170): `Todos los torneos de golf de España en un sitio, y la gente con la que jugarlos.`
26. **Descripción**:
    ```
    Banderín reúne cada mañana los torneos de golf de federaciones y clubes de toda España, y te ayuda a encontrar con quién jugarlos.

    TORNEOS
    • Más de mil torneos al día, por fecha, provincia, club y modalidad.
    • Mapa con los campos que tienes cerca y calendario mes a mes.
    • Guarda tus favoritos y te avisamos cuando abre o cierra la inscripción.

    BANDERÍN SOCIAL
    • Publica dónde y cuándo juegas y deja que se apunten.
    • Busca pareja para los torneos por parejas.
    • Sigue a otros golfistas, mira sus partidas, dales me gusta y comenta.
    • Chat de cada partida y avisos al instante, con sonido de drive.

    JUEGO EN DIRECTO
    • Apunta los golpes hoyo a hoyo en 12 modalidades: Stableford, Medal, Match play, Nassau, Skins, Sixes y más.
    • Tarjetas de cientos de campos con hándicap de juego calculado.
    • Marcador en vivo y una imagen del resultado para compartir.

    WIDGETS
    • Tu próxima partida y tus torneos en la pantalla de inicio y de bloqueo.

    Social es para mayores de 16 años. Puedes bloquear y denunciar a cualquier usuario, y borrar tu cuenta desde la app.
    ```
27. **Palabras clave** (100): `golf,torneos,partidas,handicap,stableford,campo,club,federación,green,golfista,tee,hoyo,medal`
28. **URL de soporte**: `https://banderin.es` · **URL de marketing**: `https://banderin.es`
29. **Compilación** → «+» → elige la que subiste en el paso 18.
30. **Información de la revisión de la app**:
    - Inicio de sesión necesario: **Sí** → crea antes una **cuenta de prueba** en banderin.es (p. ej. `revision@banderin.es`) con perfil de Social completo y una partida publicada, y pon aquí su correo y contraseña.
    - Contacto: tu nombre, teléfono y correo.
    - Notas (copiar tal cual):
      ```
      Banderín lists public golf tournaments in Spain and includes a social area (16+) to organise rounds with other players.
      Demo account above has a Social profile and a published round. To test: Inicio → Feed; Partidas → open a round → chat, like and comments; Explorar → people icon → follow a player.
      User-generated content: users accept the community rules when creating their profile, and can report (Denunciar) and block (Bloquear) any user from their profile, any round or any comment (long press). Reports are reviewed within 24 h.
      Account deletion: Perfil → Ajustes → Tu cuenta → Eliminar mi cuenta.
      The "Cloudflare" checkbox on the login screen is our anti-bot verification.
      Location is only used on the map to show nearby tournaments and is not stored.
      ```
31. **Publicación de la versión**: elige *Publicar manualmente* (tú decides el día) o *Automáticamente*.

## Fase H · Enviar

32. Botón **Añadir para revisión** → **Enviar para revisión**.
33. Revisión: normalmente 1-3 días. El estado cambia a *En revisión* y luego *Pendiente de publicación del desarrollador* o *Lista para distribución*.
34. Si Apple la rechaza, llega un mensaje en **Centro de resolución**: pásaselo a Claude, se corrige y se vuelve a enviar (no hay que crear la app de nuevo).
35. Aprobada → **Publicar esta versión** (si elegiste manual). En unas horas sale en la App Store.

## Cada actualización posterior

36. 🤖 Claude sube el número de versión y de compilación, y prepara los cambios.
37. Tú: Product → Archive → Distribute → Upload (pasos 16-19).
38. App Store Connect → «+ Versión o plataforma» → nueva versión → texto «Novedades» → elegir compilación → Enviar para revisión.

---

### Comprobado ya en la app
Borrar cuenta · denunciar y bloquear (perfiles, partidas y comentarios) · normas al crear el perfil · 16+ · manifiesto de privacidad · textos de permisos (ubicación, calendario) · notificaciones con explicación previa · sin rastreo · cifrado declarado · icono 1024 · solo iPhone vertical · iOS 17+ · compila en Release sin código de pruebas.
