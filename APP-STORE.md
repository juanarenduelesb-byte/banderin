# Banderín · lista para la App Store

## Ya está en la app
- Manifiesto de privacidad (`Banderin/PrivacyInfo.xcprivacy`): sin rastreo; datos: correo, nombre, id de usuario, foto y contenido de Social, todo para el funcionamiento de la app.
- Borrar la cuenta desde la app (Perfil → Cuenta → Eliminar mi cuenta) y descargar los datos.
- Contenido de usuarios (norma 1.2): aceptar términos al crear el perfil de Social, denunciar jugador y partida, bloquear jugador.
- Textos de permisos: ubicación (mapa), calendario (añadir torneos), notificaciones (se piden al guardar un favorito o publicar una partida).
- Cifrado: `ITSAppUsesNonExemptEncryption = NO` (solo HTTPS).
- Sin «Iniciar sesión con Apple» obligatorio: la app solo usa correo y contraseña propios.
- Icono 1024×1024, pantalla de arranque, solo iPhone y en vertical, iOS 17 o posterior.

## Lo tienes que hacer tú en App Store Connect
1. Crear la app con el identificador `es.banderin.app` (equipo X27PY796DJ).
2. Política de privacidad: https://banderin.es/#privacidad · Soporte: https://banderin.es (o avisos@banderin.es).
3. «Privacidad de la app»: marcar lo mismo que el manifiesto (correo, nombre, id de usuario, fotos, otro contenido del usuario; vinculado a la persona; no se usa para rastrear).
4. Clasificación por edades: tiene chat y contenido de otros usuarios → 16+ (Social exige 16 años).
5. Capturas de pantalla de iPhone 6,9" (y 6,5" si las pide): Inicio, Explorar, mapa, una partida y el Perfil.
6. Notas para la revisión: una cuenta de prueba con perfil de Social y una partida publicada, y explicar que la casilla de Cloudflare es la comprobación anti-robots.
7. Push e identificadores (con la cuenta de pago):
   - En Identifiers → `es.banderin.app`: activar **Push Notifications** y **App Groups** (`group.es.banderin.app`).
   - Crear el identificador `es.banderin.app.widgets` (el de los widgets) con **App Groups** (`group.es.banderin.app`).
   - Keys → «+» → *Apple Push Notifications service (APNs)* → descargar la `.p8` (solo se puede una vez).
   - Cloudflare Pages → banderin → Settings → Variables: `APNS_KEY` (texto de la .p8, como secreto), `APNS_KEY_ID`, `APNS_TEAM_ID`.
   - En `Banderin.entitlements`, `aps-environment` pasa a `production` al subir a la App Store (Xcode lo hace al archivar).

## Notificaciones, sonidos y widgets
- Push de Social: mensajes, te piden plaza, te aceptan, seguidores, me gusta, comentarios, partidas de quien sigues y partidas nuevas en tus clubes o provincia. Cada tipo se apaga en Perfil → Ajustes → Notificaciones.
- Sonidos propios (sintetizados, sin derechos de terceros): Drive (predeterminado), Hierro y Putt; o el normal del iPhone.
- Widgets: «Tu próxima partida» (pequeño, mediano y pantalla de bloqueo) y «Agenda de torneos» (mediano y grande).

## Antes de enviar
- Probar en un iPhone real: arranque, acceso, publicar/apuntarse/chat con dos cuentas, fotos, avisos.
- Subir el número de versión (`MARKETING_VERSION`) y de compilación (`CURRENT_PROJECT_VERSION`) en `project.yml` en cada envío.
