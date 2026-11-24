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
7. Para el push: activar Push Notifications en el identificador y seguir el README de banderin-web.

## Antes de enviar
- Probar en un iPhone real: arranque, acceso, publicar/apuntarse/chat con dos cuentas, fotos, avisos.
- Subir el número de versión (`MARKETING_VERSION`) y de compilación (`CURRENT_PROJECT_VERSION`) en `project.yml` en cada envío.
