import XCTest

/// Recorrido por toda la app para grabar el vídeo de redes. Se ejecuta con
/// xcodebuild test -only-testing:BanderinTour/TourVideo/testTour mientras se graba la pantalla.
final class TourVideo: XCTestCase {
    let app = XCUIApplication()

    private func pausa(_ s: Double) { Thread.sleep(forTimeInterval: s) }

    /// Toca un punto de la pantalla (en puntos de un iPhone de 402 × 874).
    private func toca(_ x: Double, _ y: Double, espera: Double = 1.2) {
        app.coordinate(withNormalizedOffset: CGVector(dx: x / 402, dy: y / 874)).tap()
        pausa(espera)
    }

    private func toca(_ e: XCUIElement, espera: Double = 1.2) {
        if e.waitForExistence(timeout: 4) { e.tap() }
        pausa(espera)
    }

    /// Deslizar con el dedo, despacio, como una persona.
    private func desliza(desde: (Double, Double), hasta: (Double, Double), dur: Double = 0.35, espera: Double = 1.0) {
        let a = app.coordinate(withNormalizedOffset: CGVector(dx: desde.0 / 402, dy: desde.1 / 874))
        let b = app.coordinate(withNormalizedOffset: CGVector(dx: hasta.0 / 402, dy: hasta.1 / 874))
        a.press(forDuration: 0.05, thenDragTo: b, withVelocity: .slow, thenHoldForDuration: dur)
        pausa(espera)
    }

    private func pestana(_ nombre: String) { toca(app.tabBars.buttons[nombre], espera: 1.6) }

    private func marca(_ nombre: String) {
        // Marca de tiempo para el montaje (se lee del registro de la prueba).
        print("MARCA \(nombre) \(Date().timeIntervalSince1970)")
    }

    func testTour() {
        app.launchArguments += ["-modoVideo", "YES"]
        app.launch()
        pausa(9) // arranque y datos del día

        // 1 · Inicio
        marca("inicio")
        pausa(1.5)
        desliza(desde: (200, 680), hasta: (200, 330), espera: 1.2)
        desliza(desde: (330, 460), hasta: (60, 460), espera: 1.0)
        desliza(desde: (200, 700), hasta: (200, 260), espera: 1.6)

        // 2 · Explorar: lista, día, filtros
        marca("explorar")
        pestana("Explorar")
        pausa(1)
        desliza(desde: (200, 650), hasta: (200, 380), espera: 1)
        toca(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'SÁB'")).firstMatch, espera: 1.8)
        desliza(desde: (200, 650), hasta: (200, 400), espera: 1)
        toca(app.buttons["Filtros"], espera: 1.6)
        toca(app.buttons["Abiertas"], espera: 1.2)
        toca(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Ver '")).firstMatch, espera: 1.6)

        // 3 · Ficha de un torneo
        marca("ficha")
        toca(200, 330, espera: 2.2)
        desliza(desde: (200, 700), hasta: (200, 300), espera: 1.4)
        toca(app.buttons["Guardar"], espera: 1.4)
        desliza(desde: (200, 300), hasta: (200, 720), espera: 0.8)
        toca(app.navigationBars.buttons.element(boundBy: 0), espera: 1.2)

        // 4 · Mapa
        marca("mapa")
        toca(app.buttons["Mapa"], espera: 3)
        toca(273, 191, espera: 2)
        desliza(desde: (330, 620), hasta: (70, 620), espera: 1.6)

        // 5 · Calendario
        marca("calendario")
        toca(app.buttons["Calendario"], espera: 2)
        toca(331, 344, espera: 1.8)
        desliza(desde: (200, 700), hasta: (200, 420), espera: 1.2)
        toca(app.buttons["Lista"], espera: 0.6)

        // 6 · Partidas de Social
        marca("partidas")
        pestana("Partidas")
        pausa(0.8)
        toca(200, 300, espera: 2.2)
        desliza(desde: (200, 700), hasta: (200, 320), espera: 1.4)
        toca(app.navigationBars.buttons.element(boundBy: 0), espera: 1.2)

        // 7 · Crear una partida
        marca("crear")
        pestana("Crear")
        let campo = app.textFields["Campo o club"]
        if campo.waitForExistence(timeout: 4) {
            campo.tap(); pausa(0.5)
            campo.typeText("Real Club de Golf El Prat")
            pausa(1)
        }
        desliza(desde: (200, 650), hasta: (200, 300), espera: 1.2)
        let precio = app.textFields["Ej.: 65"]
        if precio.waitForExistence(timeout: 2) { precio.tap(); pausa(0.4); precio.typeText("65"); pausa(1.2) }
        desliza(desde: (200, 650), hasta: (200, 300), espera: 1.6)
        // No se publica: se cierra sin guardar nada.
        if app.buttons["Cancelar"].exists { toca(app.buttons["Cancelar"], espera: 1) }
        else { app.swipeDown(velocity: .fast); pausa(1) }

        // 8 · Juego en directo (partida de ejemplo)
        marca("juego")
        pestana("Partidas")
        let probar = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Pruébalo'")).firstMatch
        if !probar.exists { desliza(desde: (200, 700), hasta: (200, 350), espera: 0.8) }
        toca(probar, espera: 2.2)
        for (i, veces) in [("Juan", 1), ("Carlos", 0), ("Marta", 2), ("Luis", 1)] {
            let mas = app.buttons["Un golpe más para \(i)"]
            for _ in 0..<(veces + 1) { if mas.exists { mas.tap(); pausa(0.45) } }
        }
        pausa(0.8)
        toca(app.buttons["Siguiente hoyo"], espera: 1.4)
        for i in ["Juan", "Carlos", "Marta", "Luis"] {
            let menos = app.buttons["Un golpe menos para \(i)"], mas = app.buttons["Un golpe más para \(i)"]
            if i == "Carlos" { if menos.exists { menos.tap(); pausa(0.45) } } else if mas.exists { mas.tap(); pausa(0.45) }
        }
        desliza(desde: (200, 720), hasta: (200, 300), espera: 1.6)
        desliza(desde: (200, 300), hasta: (200, 720), espera: 0.8)
        toca(app.buttons["Tarjeta"], espera: 2)
        toca(app.buttons["Final"], espera: 2)
        desliza(desde: (200, 720), hasta: (200, 260), espera: 2.2)
        desliza(desde: (200, 300), hasta: (200, 760), espera: 0.6)
        toca(app.navigationBars.buttons.element(boundBy: 0), espera: 1)

        // 9 · Perfil y ajustes
        marca("perfil")
        pestana("Perfil")
        pausa(0.8)
        toca(app.buttons["Favoritos"].firstMatch, espera: 1.6)
        toca(app.buttons["Siguiendo"].firstMatch, espera: 1.4)
        toca(app.buttons["Editar perfil"], espera: 2.2)
        app.swipeDown(velocity: .fast); pausa(1.2)
        toca(app.buttons["Ajustes"], espera: 2)
        toca(app.navigationBars.buttons.element(boundBy: 0), espera: 1)
        pestana("Inicio")
        pausa(1.5)
        marca("fin")
    }

    func testCalendario() {
        app.launchArguments += ["-modoVideo", "YES"]
        app.launch()
        pausa(9)
        pestana("Explorar")
        toca(app.buttons["Calendario"], espera: 2.5)
        print("MARCA cal \(Date().timeIntervalSince1970)")
        toca(331, 344, espera: 2.2)
        toca(331, 297, espera: 2.2)
        desliza(desde: (200, 720), hasta: (200, 380), espera: 2)
        print("MARCA calfin \(Date().timeIntervalSince1970)")
    }

    /// Pone el widget «Tu próxima partida» (mediano) en la pantalla de inicio para hacerle una captura.
    func testWidget() {
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        XCUIDevice.shared.press(.home); pausa(1)
        sb.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.62)).press(forDuration: 1.6); pausa(1.5)
        let editar = sb.buttons.matching(NSPredicate(format: "label IN {'Editar', 'Edit'}")).firstMatch
        if editar.waitForExistence(timeout: 3) { editar.tap(); pausa(1) }
        let anadir = sb.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Añadir widget' OR label BEGINSWITH 'Add Widget'")).firstMatch
        if anadir.waitForExistence(timeout: 3) { anadir.tap(); pausa(1.5) }
        let buscar = sb.searchFields.firstMatch
        if buscar.waitForExistence(timeout: 3) { buscar.tap(); buscar.typeText("Banderín"); pausa(1.5) }
        let app = sb.cells.matching(NSPredicate(format: "label CONTAINS 'Banderín'")).firstMatch
        if app.waitForExistence(timeout: 3) { app.tap() } else { sb.buttons.matching(NSPredicate(format: "label CONTAINS 'Banderín'")).firstMatch.tap() }
        pausa(2)
        print("MARCA galeria")
        sb.swipeLeft(); pausa(1.5)
        print("MARCA mediano")
        let poner = sb.buttons.matching(NSPredicate(format: "label IN {'Añadir widget', 'Add Widget'}")).firstMatch
        if poner.waitForExistence(timeout: 3) { poner.tap(); pausa(2) }
        XCUIDevice.shared.press(.home); pausa(2)
        print("MARCA puesto")
        pausa(3)
    }

    /// Capturas de Crear (buscar gente / jugar ahora) y Editar perfil.
    func testPantallas() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(8)
        pestana("Crear"); foto("1-crear")
        toca(app.buttons["Jugar ahora"], espera: 1); foto("2-jugar")
        toca(app.buttons["Cancelar"], espera: 1.5)
        pestana("Perfil")
        toca(app.buttons["Editar perfil"], espera: 2); foto("3-perfil")
    }

    /// Jugar ahora de principio a fin: buscar campo, elegir recorrido y empezar.
    func testJugarAhora() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(8)
        pestana("Crear")
        toca(app.buttons["Jugar ahora"], espera: 1)
        let campo = app.textFields["Busca tu campo: nombre, pueblo o provincia"]
        if campo.waitForExistence(timeout: 4) { campo.tap(); campo.typeText("Puerta de Hierro"); pausa(2) }
        foto("j1-buscar")
        let r = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Hierro'")).firstMatch
        toca(r, espera: 1.5); foto("j2-elegido")
        toca(app.buttons["Empezar a jugar"], espera: 5); foto("j3-juego")
        // En el juego: ya sale Solo; empezar, apuntar golpes en dos hoyos y ver el marcador
        let empezar = app.buttons["Empezar a jugar"]
        for _ in 0..<6 where !empezar.isHittable { app.swipeUp(); pausa(0.4) }
        foto("j4-modalidad")
        toca(empezar, espera: 3)
        let mas = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Un golpe más'")).firstMatch
        for _ in 0..<4 { if mas.exists { mas.tap(); pausa(0.3) } }
        toca(app.buttons["Siguiente hoyo"], espera: 1)
        for _ in 0..<3 { if mas.exists { mas.tap(); pausa(0.3) } }
        toca(app.buttons["Siguiente hoyo"], espera: 1.5)
        foto("j5-jugando")
        print("MARCA fin")
    }

    /// Publicación abierta desde el feed y ventana de terminar partida (con salida automática).
    func testPublicacion() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(9)
        toca(app.staticTexts["The Alto Club"].firstMatch, espera: 3); foto("p1-detalle")
        app.swipeUp(); pausa(1); foto("p2-detalle-abajo")
        toca(app.navigationBars.buttons.element(boundBy: 0), espera: 1.5)
        pestana("Crear")
        toca(app.buttons["Jugar ahora"], espera: 1)
        let campo = app.textFields["Busca tu campo: nombre, pueblo o provincia"]
        if campo.waitForExistence(timeout: 4) { campo.tap(); campo.typeText("Puerta de Hierro"); pausa(2) }
        toca(app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Campo de Abajo'")).firstMatch, espera: 1.5)
        toca(app.buttons["Empezar a jugar"], espera: 5)
        let empezar = app.buttons["Empezar a jugar"]
        for _ in 0..<6 where !empezar.isHittable { app.swipeUp(); pausa(0.4) }
        toca(empezar, espera: 3)
        let mas = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Un golpe más'")).firstMatch
        for _ in 0..<4 { if mas.exists { mas.tap(); pausa(0.3) } }
        toca(app.buttons["Final"], espera: 2)
        let terminar = app.buttons["Terminar partida"]
        for _ in 0..<8 where !terminar.isHittable { app.swipeUp(); pausa(0.4) }
        toca(terminar, espera: 2); foto("p3-ventana")
        toca(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Solo para mí'")).firstMatch, espera: 4); foto("p4-despues")
    }

    func testEstadisticas() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(9)
        pestana("Perfil")
        toca(app.buttons["Estadísticas"].firstMatch, espera: 3)
        app.swipeUp(); pausa(1); foto("e1")
        app.swipeUp(); pausa(1); foto("e2")
        app.swipeUp(); pausa(1); foto("e3")
    }

    func testPerfilFeed() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(9)
        pestana("Perfil"); pausa(3)
        app.swipeUp(); pausa(1); foto("f1")
        toca(app.staticTexts["La Reserva Club Sotogrande"].firstMatch, espera: 3)
        for _ in 0..<3 { app.swipeUp(); pausa(0.5) }
        foto("f2")
    }

    func testOpcionesPerfil() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        app.launch(); pausa(9)
        pestana("Perfil"); pausa(3)
        let el = app.buttons["Solo mi perfil"].firstMatch
        for _ in 0..<6 where !(el.exists && el.isHittable) { app.swipeUp(); pausa(0.6) }
        app.swipeUp(); pausa(1.5)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/o1.png"))
    }

    func testMenuPublicacion() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        app.launch(); pausa(10)
        let m = app.buttons["Opciones de la publicación"].firstMatch
        if m.waitForExistence(timeout: 6) { m.tap(); pausa(1.5) }
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/m1.png"))
        let ed = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Añadir un texto' OR label BEGINSWITH 'Editar el texto'")).firstMatch
        if ed.waitForExistence(timeout: 3) { ed.tap(); pausa(2) }
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/m2.png"))
    }

    func testCompartir() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        app.launch(); pausa(10)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/c1.png"))
        app.coordinate(withNormalizedOffset: CGVector(dx: 355.0 / 402, dy: 629.0 / 874)).tap(); pausa(5)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/c2.png"))
    }

    func testVerificado() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(10); foto("v1")
        let m = app.buttons["Opciones de la publicación"].firstMatch
        if m.waitForExistence(timeout: 5) { m.tap(); pausa(1.5) }
        foto("v2")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.05)).tap(); pausa(1)
        pestana("Perfil"); pausa(3); foto("v3")
    }

    func testEditarVuelta() {
        let dir = ProcessInfo.processInfo.environment["CAPTURAS"] ?? NSTemporaryDirectory()
        func foto(_ n: String) { pausa(1.5); try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir + "/" + n + ".png")) }
        app.launch(); pausa(9)
        pestana("Perfil"); pausa(3); foto("x0")
        let m = app.buttons["Opciones de la publicación"].firstMatch
        if m.waitForExistence(timeout: 5) { m.tap(); pausa(1.2) }
        toca(app.buttons["Editar la vuelta"].firstMatch, espera: 4); foto("x1")
        let mas = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Un golpe más'")).firstMatch
        if mas.exists { mas.tap(); pausa(1) }
        foto("x2")
        toca(app.buttons["Volver"].firstMatch, espera: 1.5); foto("x3")
        toca(app.buttons["Salir sin guardar"].firstMatch, espera: 2); foto("x4")
    }
}
