import Foundation
import UIKit

/// Banderín Social: las mismas tablas de Supabase que banderin.es/social (perfiles de jugador,
/// partidas, solicitudes para unirse, amigos y chat de cada partida). La seguridad la pone la base
/// de datos (RLS y disparadores), así que la app sigue exactamente las mismas reglas que la web.

struct Jugador: Codable, Identifiable, Hashable {
    var user_id: String
    var nombre: String
    /// @usuario único (sin la @). nil solo en datos de ejemplo.
    var usuario: String? = nil
    var hcp: Double?
    var provincia: String?
    var campos: [String]?
    var bio: String?
    var visible: Bool?
    var foto: String?
    /// Cuenta verificada (✓). Solo se pone desde la base de datos.
    var verificado: Bool?
    var id: String { user_id }
    var iniciales: String {
        nombre.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }.joined().uppercased()
    }
}

struct Partida: Codable, Identifiable, Hashable {
    var id: String
    var autor: String
    var campo: String
    var provincia: String?
    var fecha: String
    var hora: String?
    var tipo: String
    var torneo: String?
    var torneo_url: String?
    var plazas: Int
    var hcp_min: Double?
    var hcp_max: Double?
    var nota: String?
    var solo_amigos: Bool
    var cerrada: Bool
    var creado: String?
    /// Euros por jugador (green fee o inscripción); 0 = sin coste; nil en partidas antiguas.
    var precio: Int?
    /// Solo la ven quien organiza y quien juega (partidas de «Jugar ahora» que no se publican).
    var oculta: Bool?

    var esTorneo: Bool { tipo == "torneo" }
    var precioTexto: String? { Partida.textoPrecio(precio) }
    static func textoPrecio(_ p: Int?) -> String? { p.map { $0 == 0 ? "Sin coste" : "\($0) € / jugador" } }
    var horaCorta: String? { hora.map { String($0.prefix(5)) } }
    var rangoHcp: String? {
        switch (hcp_min, hcp_max) {
        case let (a?, b?): return "Hcp \(PerfilStore.hcpCorto(a))–\(PerfilStore.hcpCorto(b))"
        case let (a?, nil): return "Hcp desde \(PerfilStore.hcpCorto(a))"
        case let (nil, b?): return "Hcp hasta \(PerfilStore.hcpCorto(b))"
        default: return nil
        }
    }
}

struct Solicitud: Codable, Hashable {
    var partida: String
    var jugador: String
    var mensaje: String?
    var estado: String
    var creado: String?
}

struct Amistad: Codable, Hashable {
    var de: String
    var para: String
    var estado: String
}

struct Mensaje: Codable, Identifiable, Hashable {
    var id: Int
    var autor: String
    var texto: String
    var creado: String
}

/// Partida del escaparate público: sin nombres, notas ni contacto (función social_escaparate).
struct PartidaPublica: Codable, Hashable, Identifiable {
    var campo: String
    var provincia: String?
    var fecha: String
    var hora: String?
    var tipo: String
    var torneo: String?
    var plazas: Int
    var libres: Int
    var hcp_min: Double?
    var hcp_max: Double?
    var precio: Int?
    var precioTexto: String? { Partida.textoPrecio(precio) }
    var id: String { campo + fecha + (hora ?? "") + (torneo ?? "") }
}

struct EstadoSocial: Codable { var edad: Bool; var mayor: Bool; var perfil: Bool; var avisos: Bool? }

@MainActor
final class SocialStore: ObservableObject {
    static let colPartida = "id,autor,campo,provincia,fecha,hora,tipo,torneo,torneo_url,plazas,hcp_min,hcp_max,nota,solo_amigos,cerrada,creado,precio,oculta"
    static let colJugador = "user_id,nombre,usuario,verificado,hcp,provincia,campos,bio,visible,foto"

    @Published private(set) var estado: EstadoSocial?
    @Published private(set) var yo: Jugador?
    @Published private(set) var abiertas: [Partida] = []        // próximas, de cualquiera (las que RLS me deja ver)
    @Published private(set) var mias: [Partida] = []            // las que organizo
    @Published private(set) var meApunto: [Partida] = []        // en las que he pedido plaza
    @Published private(set) var misSolicitudes: [String: String] = [:]   // partida → estado
    @Published private(set) var aceptados: [String: Int] = [:]  // partida → jugadores aceptados
    @Published private(set) var pendientesMias = 0
    @Published private(set) var solicitudesMias: [Solicitud] = []   // en mis partidas próximas              // solicitudes por responder en mis partidas
    @Published private(set) var amistades: [Amistad] = []
    @Published private(set) var jugadores: [String: Jugador] = [:]
    @Published private(set) var cargando = false
    @Published var error: String?
    @Published private(set) var escaparate: [PartidaPublica] = []
    /// Fotos de perfil: ruta en el almacén → enlace firmado (caduca en 2 h, como en la web).
    @Published private(set) var fotos: [String: URL] = [:]

    func firmarFotos(_ rutas: [String]) async {
        let faltan = Array(Set(rutas).subtracting(fotos.keys))
        guard !faltan.isEmpty,
              let d = try? await cuenta.api("storage/v1/object/sign/avatares", metodo: "POST", cuerpo: ["expiresIn": 7200, "paths": faltan]),
              let r = try? JSONSerialization.jsonObject(with: d) as? [[String: Any]] else { return }
        for x in r {
            if let p = x["path"] as? String, let u = x["signedURL"] as? String,
               let url = URL(string: CuentaStore.url.absoluteString + "/storage/v1" + u) { fotos[p] = url }
        }
    }

    func urlFoto(_ j: Jugador?) -> URL? { j?.foto.flatMap { fotos[$0] } }

    /// Recorta a un cuadrado de 512 px y vuelve a codificar en JPEG (sin EXIF ni ubicación), como prepararFoto() de la web.
    static func prepararFoto(_ img: UIImage) -> Data? {
        let lado = min(img.size.width, img.size.height)
        let n = min(512, lado)
        let fmt = UIGraphicsImageRendererFormat(); fmt.scale = 1
        let cuadrado = UIGraphicsImageRenderer(size: CGSize(width: n, height: n), format: fmt).image { _ in
            let k = n / lado
            img.draw(in: CGRect(x: -(img.size.width - lado) / 2 * k, y: -(img.size.height - lado) / 2 * k,
                                width: img.size.width * k, height: img.size.height * k))
        }
        if let d = cuadrado.jpegData(compressionQuality: 0.86), d.count <= 400_000 { return d }
        return cuadrado.jpegData(compressionQuality: 0.7)
    }

    /// Cambia (o quita, con nil) la foto de perfil: sube la nueva, la apunta en el perfil y borra las antiguas.
    func cambiarFoto(_ img: UIImage?) async throws {
        guard let me = miId else { return }
        var ruta: String?
        if let img {
            guard let datos = Self.prepararFoto(img) else { throw CuentaStore.Fallo("foto: formato") }
            let r = "\(me)/\(Int(Date().timeIntervalSince1970 * 1000)).jpg"
            try await cuenta.subirArchivo("storage/v1/object/avatares/" + r, datos: datos, tipo: "image/jpeg")
            ruta = r
        }
        _ = try await cuenta.api("rest/v1/social_perfiles?user_id=eq.\(me)", metodo: "PATCH", cuerpo: ["foto": ruta as Any? ?? NSNull()], prefer: "return=minimal")
        // Borrar las fotos anteriores de su carpeta (las que no son la nueva).
        if let d = try? await cuenta.api("storage/v1/object/list/avatares", metodo: "POST", cuerpo: ["prefix": me, "limit": 50]),
           let lista = try? JSONSerialization.jsonObject(with: d) as? [[String: Any]] {
            let viejas = lista.compactMap { $0["name"] as? String }.map { me + "/" + $0 }.filter { $0 != ruta }
            if !viejas.isEmpty { _ = try? await cuenta.api("storage/v1/object/avatares", metodo: "DELETE", cuerpo: ["prefixes": viejas]) }
        }
        await cargar()
    }

    /// Lo que ve quien aún no ha entrado: partidas abiertas sin datos personales.
    func cargarEscaparate() async {
        if let d = try? await cuenta.publico("rest/v1/rpc/social_escaparate", metodo: "POST", cuerpo: [:]),
           let r = try? JSONDecoder().decode([PartidaPublica].self, from: d) { escaparate = r }
    }

    let cuenta: CuentaStore
    init(cuenta: CuentaStore) { self.cuenta = cuenta }

    var conectado: Bool { cuenta.usuario != nil }
    var miId: String? { cuenta.usuario?.id }
    var tienePerfil: Bool { yo != nil }

    /// Mis próximas partidas: las que organizo y en las que me han aceptado, por fecha.
    var proximasMias: [Partida] {
        let hoy = Fecha.hoy
        let aceptadas = meApunto.filter { misSolicitudes[$0.id] == "aceptada" }
        return (mias + aceptadas).filter { $0.fecha >= hoy }.sorted { ($0.fecha, $0.hora ?? "") < ($1.fecha, $1.hora ?? "") }
    }
    var amigos: [String] {
        guard let me = miId else { return [] }
        return amistades.filter { $0.estado == "aceptada" }.map { $0.de == me ? $0.para : $0.de }
    }
    var peticionesAmistad: [String] {
        guard let me = miId else { return [] }
        return amistades.filter { $0.estado == "pendiente" && $0.para == me }.map(\.de)
    }
    func libres(_ p: Partida) -> Int { max(0, p.plazas - (aceptados[p.id] ?? 0)) }

    // MARK: Carga

    func cargar() async {
        guard let me = miId else { limpiar(); return }
        cargando = true
        defer { cargando = false }
        do {
            estado = try await rpc("social_mi_estado")
            let hoy = Fecha.hoy
            let desde = Fecha.sumar(dias: -30, a: hoy)
            async let a: [Partida] = get("social_partidas?select=\(Self.colPartida)&fecha=gte.\(hoy)&order=fecha,hora.nullsfirst&limit=200")
            async let m: [Partida] = get("social_partidas?select=\(Self.colPartida)&autor=eq.\(me)&fecha=gte.\(desde)&order=fecha.desc")
            async let s: [Solicitud] = get("social_solicitudes?select=partida,jugador,estado&jugador=eq.\(me)")
            async let am: [Amistad] = get("social_amistades?select=de,para,estado")
            async let y: [Jugador] = get("social_perfiles?select=\(Self.colJugador)&user_id=eq.\(me)&limit=1")
            let (abiertas, mias, sols, amist, yoL) = try await (a, m, s, am, y)
            self.abiertas = abiertas.filter { $0.autor != me && !$0.cerrada }
            self.mias = mias
            self.misSolicitudes = Dictionary(sols.map { ($0.partida, $0.estado) }, uniquingKeysWith: { a, _ in a })
            self.amistades = amist
            self.yo = yoL.first
            let idsApunto = sols.map(\.partida)
            self.meApunto = idsApunto.isEmpty ? [] :
                try await get("social_partidas?select=\(Self.colPartida)&id=in.(\(idsApunto.joined(separator: ",")))&fecha=gte.\(desde)&order=fecha")
            // Cuántos aceptados hay en cada partida visible, y cuántas solicitudes me esperan.
            let todas = Set(abiertas.map(\.id) + mias.map(\.id) + idsApunto)
            if !todas.isEmpty {
                let ss: [Solicitud] = try await get("social_solicitudes?select=partida,jugador,estado&partida=in.(\(todas.joined(separator: ",")))")
                var c: [String: Int] = [:]
                ss.filter { $0.estado == "aceptada" }.forEach { c[$0.partida, default: 0] += 1 }
                aceptados = c
                let misIds = Set(mias.filter { $0.fecha >= hoy }.map(\.id))
                solicitudesMias = ss.filter { misIds.contains($0.partida) }
                pendientesMias = solicitudesMias.filter { $0.estado == "pendiente" }.count
                await cargarJugadores(Set(solicitudesMias.map(\.jugador)))
            }
            if let f = yoL.first?.foto { await firmarFotos([f]) }
            await cargarJugadores(Set(abiertas.map(\.autor) + meApunto.map(\.autor) + amigos + peticionesAmistad))
            error = nil
        } catch {
            self.error = Self.mensaje(error)
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "modoVideo") { ponerEjemploVideo() }
        #endif
    }

    #if DEBUG
    /// Solo para grabar el vídeo promocional: partidas de ejemplo (las mismas que enseña la demo de la web).
    /// No se escribe nada en Banderín; desaparecen al abrir la app sin «-modoVideo YES».
    func ponerEjemploVideo() {
        let hoy = Fecha.hoy
        let (sab, _) = TorneosView.finDeSemana()
        let U = [
            Jugador(user_id: "d1", nombre: "Lucía Martín", hcp: 14.2, provincia: "Madrid", campos: ["Club de Campo Villa de Madrid"], bio: "Juego los sábados por la mañana. Me encantan los scrambles."),
            Jugador(user_id: "d2", nombre: "Javier Ruiz", hcp: 22.5, provincia: "Madrid", campos: ["Golf Park"], bio: "Busco gente con paciencia y buen humor."),
            Jugador(user_id: "d3", nombre: "Marta Pons", hcp: 8.1, provincia: "Barcelona", campos: ["Real Club de Golf El Prat"], bio: "Siempre con ganas de un fourball."),
            Jugador(user_id: "d4", nombre: "Íñigo Sáez", hcp: 31.0, provincia: "Málaga", campos: ["Golf Torrequebrada"], bio: "¿Alguien para una partida entre semana?"),
        ]
        U.forEach { jugadores[$0.user_id] = $0 }
        func p(_ id: String, _ autor: String, _ campo: String, _ prov: String, _ f: String, _ h: String?, _ plazas: Int, _ hmin: Double?, _ hmax: Double?, _ precio: Int, _ nota: String) -> Partida {
            Partida(id: id, autor: autor, campo: campo, provincia: prov, fecha: f, hora: h, tipo: "partida", torneo: nil, torneo_url: nil, plazas: plazas,
                    hcp_min: hmin, hcp_max: hmax, nota: nota, solo_amigos: false, cerrada: false, creado: nil, precio: precio)
        }
        abiertas = [
            p("v1", "d1", "Club de Campo Villa de Madrid", "Madrid", sab, "09:30:00", 3, 10, 28, 85, "Partida tranquila de 18 hoyos y caña en el bar del club."),
            p("v3", "d2", "Golf Park", "Madrid", Fecha.sumar(dias: 3, a: hoy), "17:00:00", 2, 18, 36, 25, "Nueve hoyos al salir del trabajo. Nivel principiante."),
            p("v5", "d4", "Golf Torrequebrada", "Málaga", Fecha.sumar(dias: 5, a: hoy), "10:00:00", 2, nil, nil, 70, "Cualquier nivel. Yo pongo el buen rollo."),
            p("v4", "d3", "Real Club de Golf El Prat", "Barcelona", Fecha.sumar(dias: 9, a: hoy), "08:40:00", 3, nil, 15, 110, "Fourball con apuesta amistosa."),
        ]
        aceptados = ["v1": 1, "v4": 1]
    }
    #endif

    func cargarJugadores(_ ids: Set<String>) async {
        let faltan = ids.subtracting(jugadores.keys)
        guard !faltan.isEmpty else { return }
        if let js: [Jugador] = try? await get("social_perfiles?select=\(Self.colJugador)&user_id=in.(\(faltan.joined(separator: ",")))") {
            js.forEach { jugadores[$0.user_id] = $0 }
            await firmarFotos(js.compactMap(\.foto))
        }
    }

    func limpiar() {
        estado = nil; yo = nil; abiertas = []; mias = []; meApunto = []; misSolicitudes = [:]
        aceptados = [:]; pendientesMias = 0; amistades = []; jugadores = [:]; fotos = [:]
    }

    // MARK: Perfil de jugador (mismo alta que la web: primero la fecha de nacimiento, que no se puede cambiar)

    func guardarPerfil(nombre: String, usuario: String? = nil, hcp: Double?, provincia: String?, bio: String?, visible: Bool, nacimiento: Date?) async throws {
        guard let me = miId else { return }
        if estado?.edad != true {
            guard let nacimiento else { throw CuentaStore.Fallo("edad: falta la fecha de nacimiento") }
            _ = try await cuenta.api("rest/v1/social_privado", metodo: "POST",
                                     cuerpo: ["user_id": me, "nacimiento": Fecha.iso.string(from: nacimiento)], prefer: "return=minimal")
        }
        var fila: [String: Any] = ["user_id": me, "nombre": nombre.trimmingCharacters(in: .whitespaces), "hcp": hcp as Any? ?? NSNull(),
                                   "provincia": provincia as Any? ?? NSNull(), "bio": bio as Any? ?? NSNull(), "visible": visible]
        // Sin usuario no se toca el que ya tiene (la base de datos pone uno si es nuevo).
        if let u = usuario?.lowercased().trimmingCharacters(in: .whitespaces), !u.isEmpty { fila["usuario"] = u }
        _ = try await cuenta.api("rest/v1/social_perfiles?on_conflict=user_id", metodo: "POST", cuerpo: fila,
                                 prefer: "resolution=merge-duplicates,return=minimal")
        await cargar()
    }

    // MARK: Partidas

    struct NuevaPartida {
        var campo = ""
        var provincia: String?
        var fecha = Date()
        var hora: Date?
        var torneo: Torneo?
        var plazas = 3
        var hcpMin: Double?
        var hcpMax: Double?
        var nota = ""
        var soloAmigos = false
        /// Obligatorio al publicar, como en la web (0 = no cuesta nada).
        var precio: Int?
    }

    @discardableResult
    func publicar(_ n: NuevaPartida) async throws -> String {
        let h = DateFormatter(); h.dateFormat = "HH:mm"; h.locale = Locale(identifier: "en_US_POSIX")
        let fila: [String: Any] = [
            "campo": n.campo.trimmingCharacters(in: .whitespaces), "provincia": n.provincia ?? n.torneo?.prov ?? yo?.provincia ?? NSNull(),
            "fecha": Fecha.iso.string(from: n.fecha), "hora": n.hora.map(h.string(from:)) ?? NSNull(),
            "tipo": n.torneo == nil ? "partida" : "torneo", "plazas": n.plazas,
            "hcp_min": n.hcpMin ?? NSNull(), "hcp_max": n.hcpMax ?? NSNull(),
            "nota": n.nota.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? NSNull() : n.nota.trimmingCharacters(in: .whitespacesAndNewlines),
            "solo_amigos": n.soloAmigos,
            "precio": n.precio.map { min(max($0, 0), 2000) } ?? NSNull(),
            "torneo": n.torneo.map { String($0.n.prefix(160)) } ?? NSNull(),
            "torneo_url": n.torneo?.url.flatMap { $0.hasPrefix("https://") ? $0 : nil } ?? NSNull(),
        ]
        let d = try await cuenta.api("rest/v1/social_partidas?select=id", metodo: "POST", cuerpo: fila, prefer: "return=representation")
        let id = (try? JSONDecoder().decode([[String: String]].self, from: d))?.first?["id"] ?? ""
        await cargar()
        return id
    }

    /// «Jugar ahora»: partida de hoy, cerrada y solo para ti hasta que al terminar decidas publicarla.
    func jugarAhora(campo: String, provincia: String?) async throws -> Partida {
        let h = DateFormatter(); h.dateFormat = "HH:mm"; h.locale = Locale(identifier: "en_US_POSIX")
        let fila: [String: Any] = [
            "campo": String(campo.trimmingCharacters(in: .whitespaces).prefix(80)), "provincia": provincia ?? yo?.provincia ?? NSNull(),
            "fecha": Fecha.hoy, "hora": h.string(from: Date()), "tipo": "partida", "plazas": 1, "precio": 0,
            "cerrada": true, "oculta": true, "solo_amigos": false,
        ]
        let d = try await cuenta.api("rest/v1/social_partidas?select=\(Self.colPartida)", metodo: "POST", cuerpo: fila, prefer: "return=representation")
        guard let p = try JSONDecoder().decode([Partida].self, from: d).first else { throw CuentaStore.Fallo("No se ha podido crear la partida.") }
        await cargar()
        return p
    }

    /// Publicar en el feed o dejarla solo para ti (la puede cambiar quien la organiza).
    func cambiarVisibilidad(_ id: String, publicar: Bool) async throws {
        _ = try await cuenta.api("rest/v1/social_partidas?id=eq.\(id)", metodo: "PATCH", cuerpo: ["oculta": !publicar], prefer: "return=minimal")
    }

    func solicitudes(de p: Partida) async throws -> [Solicitud] {
        try await get("social_solicitudes?select=partida,jugador,mensaje,estado,creado&partida=eq.\(p.id)&order=creado")
    }

    func pedirPlaza(_ p: Partida, mensaje: String) async throws {
        guard let me = miId else { return }
        let m = mensaje.trimmingCharacters(in: .whitespacesAndNewlines)
        _ = try await cuenta.api("rest/v1/social_solicitudes", metodo: "POST",
                                 cuerpo: ["partida": p.id, "jugador": me, "mensaje": m.isEmpty ? NSNull() as Any : m as Any], prefer: "return=minimal")
        await cargar()
    }

    func retirar(_ p: Partida) async throws {
        guard let me = miId else { return }
        _ = try await cuenta.api("rest/v1/social_solicitudes?partida=eq.\(p.id)&jugador=eq.\(me)", metodo: "DELETE")
        await cargar()
    }

    func responder(_ p: Partida, jugador: String, aceptar: Bool) async throws {
        _ = try await cuenta.api("rest/v1/social_solicitudes?partida=eq.\(p.id)&jugador=eq.\(jugador)", metodo: "PATCH",
                                 cuerpo: ["estado": aceptar ? "aceptada" : "rechazada"], prefer: "return=minimal")
        await cargar()
    }

    func alternarCerrada(_ p: Partida) async throws {
        _ = try await cuenta.api("rest/v1/social_partidas?id=eq.\(p.id)", metodo: "PATCH", cuerpo: ["cerrada": !p.cerrada], prefer: "return=minimal")
        await cargar()
    }

    func borrar(_ p: Partida) async throws {
        _ = try await cuenta.api("rest/v1/social_partidas?id=eq.\(p.id)", metodo: "DELETE")
        await cargar()
    }

    func partida(_ id: String) async throws -> Partida? {
        let r: [Partida] = try await get("social_partidas?select=\(Self.colPartida)&id=eq.\(id)&limit=1")
        return r.first
    }

    // MARK: Chat

    func mensajes(_ p: Partida, despuesDe ultimo: Int = 0) async throws -> [Mensaje] {
        try await get("social_mensajes?select=id,autor,texto,creado&partida=eq.\(p.id)&id=gt.\(ultimo)&order=id&limit=200")
    }

    func escribir(_ p: Partida, _ texto: String) async throws {
        _ = try await cuenta.api("rest/v1/social_mensajes", metodo: "POST", cuerpo: ["partida": p.id, "texto": texto], prefer: "return=minimal")
    }

    // MARK: Amigos

    func pedirAmistad(_ id: String) async throws {
        guard let me = miId else { return }
        _ = try await cuenta.api("rest/v1/social_amistades", metodo: "POST", cuerpo: ["de": me, "para": id], prefer: "return=minimal")
        await cargar()
    }

    func aceptarAmistad(_ id: String) async throws {
        guard let me = miId else { return }
        _ = try await cuenta.api("rest/v1/social_amistades?de=eq.\(id)&para=eq.\(me)", metodo: "PATCH", cuerpo: ["estado": "aceptada"], prefer: "return=minimal")
        await cargar()
    }

    func quitarAmistad(_ id: String) async throws {
        guard let me = miId else { return }
        _ = try await cuenta.api("rest/v1/social_amistades?or=(and(de.eq.\(me),para.eq.\(id)),and(de.eq.\(id),para.eq.\(me)))", metodo: "DELETE")
        await cargar()
    }

    func bloquear(_ id: String) async throws {
        guard let me = miId else { return }
        _ = try await cuenta.api("rest/v1/social_bloqueos", metodo: "POST", cuerpo: ["quien": me, "a_quien": id], prefer: "return=minimal")
        await cargar()
    }

    func denunciar(jugador: String?, partida: String?, motivo: String, texto: String?) async throws {
        _ = try await cuenta.api("rest/v1/social_denuncias", metodo: "POST",
                                 cuerpo: ["contra": jugador as Any? ?? NSNull(), "partida": partida as Any? ?? NSNull(), "motivo": motivo, "texto": texto as Any? ?? NSNull()],
                                 prefer: "return=minimal")
    }

    func jugadoresVisibles() async throws -> [Jugador] {
        guard let me = miId else { return [] }
        let js: [Jugador] = try await get("social_perfiles?select=\(Self.colJugador)&visible=eq.true&user_id=neq.\(me)&order=actualizado.desc&limit=100")
        js.forEach { jugadores[$0.user_id] = $0 }
        await firmarFotos(js.compactMap(\.foto))
        return js
    }

    /// ¿Está libre ese @usuario? (o es el mío)
    func usuarioLibre(_ u: String) async -> Bool? {
        guard let d = try? await cuenta.api("rest/v1/rpc/social_usuario_libre", metodo: "POST", cuerpo: ["u": u]) else { return nil }
        return try? JSONDecoder().decode(Bool.self, from: d)
    }

    // MARK: Utilidades

    private func get<T: Decodable>(_ ruta: String) async throws -> T {
        try JSONDecoder().decode(T.self, from: try await cuenta.api("rest/v1/" + ruta))
    }

    private func rpc<T: Decodable>(_ f: String) async throws -> T {
        try JSONDecoder().decode(T.self, from: try await cuenta.api("rest/v1/rpc/" + f, metodo: "POST", cuerpo: [:]))
    }

    /// Los mismos mensajes que errMsg() en site/social/social.js.
    static func mensaje(_ e: Error) -> String {
        let m = (e as? CuentaStore.Fallo)?.mensaje ?? e.localizedDescription
        if m.contains("limite") { return "Has llegado al límite de hoy. Prueba mañana." }
        if m.contains("edad") { return "Hay que tener al menos 16 años para usar Banderín Social." }
        if m.contains("plazas") { return "La partida ya está completa." }
        if m.contains("fecha") { return "La fecha tiene que estar entre hoy y dentro de 6 meses." }
        if m.contains("hcp") { return "El hándicap mínimo no puede ser mayor que el máximo." }
        if m.contains("usuario: ocupado") { return "Ese nombre de usuario ya lo tiene otra persona. Prueba con otro." }
        if m.contains("usuario: formato") { return "El usuario solo puede llevar letras minúsculas, números, punto y guion bajo (de 3 a 20)." }
        if m.hasPrefix("perfil:") { return "Primero crea tu perfil de jugador." }
        if m.range(of: "permission denied|row-level security", options: [.regularExpression, .caseInsensitive]) != nil {
            return "No se ha podido guardar. Inténtalo de nuevo; si sigue, escríbenos."
        }
        if m.contains("duplicate") || m.contains("unique") { return "Eso ya está hecho." }
        return CuentaStore.mensaje(e)
    }
}
