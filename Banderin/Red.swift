import Foundation

/// La red de Banderín Social: seguir, perfil privado, «me gusta», comentarios y el feed.
/// Usa las tablas y funciones de db/migracion-2026-12-01-red.sql. Si la migración aún no está
/// en Supabase, `disponible` queda en false y la app lo explica en vez de fallar.

struct ItemFeed: Decodable, Identifiable, Hashable {
    var partida: String
    var autor: String
    var tipo: String            // «abierta» o «jugada»
    var campo: String
    var provincia: String?
    var fecha: String
    var hora: String?
    var torneo: String?
    var plazas: Int
    var libres: Int
    var precio: Int?
    var nota: String?
    var modalidad: String?
    var resultado: String?
    var cuando: String
    var likes: Int
    var comentarios: Int
    var me_gusta: Bool
    /// Jugadas: nombre, golpes y hoyos jugados de cada uno, en el orden del juego.
    var marcador: DatosTarjeta?
    /// Solo en el perfil propio: la partida es «solo para ti».
    var oculta: Bool?

    var id: String { partida }
    var jugada: Bool { tipo == "jugada" }
    var horaCorta: String? { hora.map { String($0.prefix(5)) } }
    var nombreModalidad: String? { modalidad.map { Modalidad.de($0).nombre } }
}

struct Sugerencia: Decodable, Identifiable, Hashable {
    var user_id: String
    var nombre: String
    var usuario: String?
    var hcp: Double?
    var provincia: String?
    var foto: String?
    var privado: Bool?
    var motivo: String?
    var id: String { user_id }
    var jugador: Jugador { Jugador(user_id: user_id, nombre: nombre, usuario: usuario, hcp: hcp, provincia: provincia, foto: foto) }
}

struct Cifras: Decodable, Hashable {
    var seguidores: Int
    var siguiendo: Int
    var partidas: Int
    var yo_sigo: String?        // nil, «pendiente» o «aceptado»
    var me_sigue: Bool
    var privado: Bool
    var ve: Bool
}

struct Comentario: Decodable, Identifiable, Hashable {
    var id: Int
    var partida: String
    var autor: String
    var texto: String
    var creado: String
}

@MainActor
final class RedStore: ObservableObject {
    enum Modo: String, CaseIterable, Identifiable {
        case siguiendo, paraTi = "para_ti"
        var id: String { rawValue }
        var titulo: String { self == .siguiendo ? "Siguiendo" : "Para ti" }
    }

    let social: SocialStore
    init(social: SocialStore) { self.social = social }

    @Published private(set) var feed: [Modo: [ItemFeed]] = [:]
    /// Partidas de cada perfil, con el formato del feed (de la más reciente a la más antigua).
    @Published private(set) var perfil: [String: [ItemFeed]] = [:]
    @Published private(set) var sugerencias: [Sugerencia] = []
    /// A quién sigo: id → «aceptado» o «pendiente».
    @Published private(set) var sigo: [String: String] = [:]
    /// Quién me pide seguirme (perfil privado).
    @Published private(set) var solicitudes: [String] = []
    @Published private(set) var misCifras: Cifras?
    @Published private(set) var privado = false
    @Published private(set) var disponible = true
    @Published private(set) var cargando = false
    @Published var error: String?

    private var me: String? { social.miId }
    private var cuenta: CuentaStore { social.cuenta }

    // MARK: Carga

    func cargar() async {
        guard let me else { limpiar(); return }
        do {
            struct Fila: Decodable { var seguidor: String; var seguido: String; var estado: String }
            let filas: [Fila] = try await get("social_seguir?select=seguidor,seguido,estado&or=(seguidor.eq.\(me),and(seguido.eq.\(me),estado.eq.pendiente))")
            sigo = Dictionary(filas.filter { $0.seguidor == me }.map { ($0.seguido, $0.estado) }, uniquingKeysWith: { a, _ in a })
            solicitudes = filas.filter { $0.seguido == me }.map(\.seguidor)
            disponible = true
            async let c = cifras(me)
            async let p: [[String: Bool]] = get("social_perfiles?select=privado&user_id=eq.\(me)")
            misCifras = await c
            privado = (try? await p)?.first?["privado"] ?? false
            await social.cargarJugadores(Set(solicitudes))
        } catch {
            disponible = !Self.faltaMigracion(error)
        }
    }

    func cargarFeed(_ modo: Modo, mas: Bool = false) async {
        guard me != nil else { return }
        cargando = true; defer { cargando = false }
        var cuerpo: [String: Any] = ["modo": modo.rawValue, "cuantos": 30]
        if mas, let ultimo = feed[modo]?.last?.cuando { cuerpo["antes"] = ultimo }
        do {
            let d = try await cuenta.api("rest/v1/rpc/social_feed", metodo: "POST", cuerpo: cuerpo)
            let nuevos = try JSONDecoder().decode([ItemFeed].self, from: d)
            feed[modo] = mas ? (feed[modo] ?? []) + nuevos.filter { n in !(feed[modo] ?? []).contains { $0.id == n.id } } : nuevos
            disponible = true
            await social.cargarJugadores(Set(nuevos.map(\.autor)))
        } catch {
            if Self.faltaMigracion(error) { disponible = false } else { self.error = SocialStore.mensaje(error) }
        }
    }

    func cargarSugerencias() async {
        guard me != nil else { return }
        do {
            let d = try await cuenta.api("rest/v1/rpc/social_sugerencias", metodo: "POST", cuerpo: ["cuantos": 12])
            sugerencias = try JSONDecoder().decode([Sugerencia].self, from: d)
            await social.firmarFotos(sugerencias.compactMap(\.foto))
        } catch {
            if Self.faltaMigracion(error) { disponible = false }
        }
    }

    func limpiar() {
        feed = [:]; sugerencias = []; sigo = [:]; solicitudes = []; misCifras = nil; privado = false
    }

    // MARK: Seguir

    func estado(de id: String) -> String? { sigo[id] }

    func seguir(_ id: String) async {
        sigo[id] = "aceptado"  // al momento; se corrige al recargar si era privado
        do {
            let d = try await cuenta.api("rest/v1/social_seguir?select=estado", metodo: "POST", cuerpo: ["seguido": id], prefer: "return=representation")
            let e = (try? JSONDecoder().decode([[String: String]].self, from: d))?.first?["estado"]
            sigo[id] = e ?? "aceptado"
            sugerencias.removeAll { $0.user_id == id }
            misCifras = await cifras(me ?? "")
        } catch {
            sigo[id] = nil
            self.error = SocialStore.mensaje(error)
        }
    }

    func dejarDeSeguir(_ id: String) async {
        guard let me else { return }
        let antes = sigo[id]; sigo[id] = nil
        do {
            _ = try await cuenta.api("rest/v1/social_seguir?seguidor=eq.\(me)&seguido=eq.\(id)", metodo: "DELETE")
            misCifras = await cifras(me)
        } catch { sigo[id] = antes; self.error = SocialStore.mensaje(error) }
    }

    func responder(_ id: String, aceptar: Bool) async {
        guard let me else { return }
        solicitudes.removeAll { $0 == id }
        do {
            if aceptar {
                _ = try await cuenta.api("rest/v1/social_seguir?seguidor=eq.\(id)&seguido=eq.\(me)", metodo: "PATCH", cuerpo: ["estado": "aceptado"], prefer: "return=minimal")
            } else {
                _ = try await cuenta.api("rest/v1/social_seguir?seguidor=eq.\(id)&seguido=eq.\(me)", metodo: "DELETE")
            }
            misCifras = await cifras(me)
        } catch { self.error = SocialStore.mensaje(error); await cargar() }
    }

    /// Quita a alguien de mis seguidores.
    func quitarSeguidor(_ id: String) async {
        guard let me else { return }
        _ = try? await cuenta.api("rest/v1/social_seguir?seguidor=eq.\(id)&seguido=eq.\(me)", metodo: "DELETE")
        misCifras = await cifras(me)
    }

    func cambiarPrivado(_ v: Bool) async {
        guard let me else { return }
        let antes = privado; privado = v
        do {
            _ = try await cuenta.api("rest/v1/social_perfiles?user_id=eq.\(me)", metodo: "PATCH", cuerpo: ["privado": v], prefer: "return=minimal")
            if !v { await cargar() }
        } catch { privado = antes; self.error = SocialStore.mensaje(error) }
    }

    func cifras(_ id: String) async -> Cifras? {
        guard !id.isEmpty, let d = try? await cuenta.api("rest/v1/rpc/social_cifras", metodo: "POST", cuerpo: ["u": id]) else { return nil }
        return try? JSONDecoder().decode(Cifras.self, from: d)
    }

    /// Seguidores (o seguidos) de alguien. La base de datos no los da si su perfil es privado y no le sigues.
    func lista(de id: String, seguidores: Bool) async -> [Jugador] {
        struct Fila: Decodable { var seguidor: String; var seguido: String }
        let campo = seguidores ? "seguido" : "seguidor"
        guard let filas: [Fila] = try? await get("social_seguir?select=seguidor,seguido&\(campo)=eq.\(id)&estado=eq.aceptado&order=creado.desc&limit=200") else { return [] }
        let ids = filas.map { seguidores ? $0.seguidor : $0.seguido }
        await social.cargarJugadores(Set(ids))
        return ids.compactMap { social.jugadores[$0] }
    }

    func buscar(_ texto: String) async -> [Jugador] {
        let t = texto.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "@", with: "")
        guard t.count >= 2, let me else { return [] }
        let patron = t.replacingOccurrences(of: "[,()*%]", with: " ", options: .regularExpression)
            .addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
        guard let js: [Jugador] = try? await get("social_perfiles?select=\(SocialStore.colJugador)&or=(nombre.ilike.*\(patron)*,usuario.ilike.*\(patron)*)&user_id=neq.\(me)&order=nombre&limit=30") else { return [] }
        await social.cargarJugadores(Set(js.map(\.user_id)))
        await social.firmarFotos(js.compactMap(\.foto))
        return js
    }

    /// Partidas de una persona que puedo ver (la base de datos filtra si es privada).
    func partidas(de id: String) async -> [Partida] {
        (try? await get("social_partidas?select=\(SocialStore.colPartida)&autor=eq.\(id)&order=fecha.desc&limit=60")) ?? []
    }

    func cargarPerfil(_ id: String) async {
        guard let d = try? await cuenta.api("rest/v1/rpc/social_perfil_feed", metodo: "POST", cuerpo: ["u": id, "cuantos": 60]),
              let l = try? JSONDecoder().decode([ItemFeed].self, from: d) else { return }
        perfil[id] = l
        await social.cargarJugadores(Set(l.map(\.autor)))
    }

    /// Publicar en el feed o dejarla solo en el perfil (la cambia quien la organiza).
    func cambiarVisibilidad(_ partida: String, publicar: Bool) async throws {
        _ = try await cuenta.api("rest/v1/social_partidas?id=eq.\(partida)", metodo: "PATCH", cuerpo: ["oculta": !publicar], prefer: "return=minimal")
        for k in perfil.keys { if let i = perfil[k]?.firstIndex(where: { $0.partida == partida }) { perfil[k]?[i].oculta = !publicar } }
        if !publicar { for m in Modo.allCases { feed[m]?.removeAll { $0.partida == partida } } }
    }

    /// Pie de la publicación (texto encima de la tarjeta). Solo lo puede cambiar quien la publicó.
    func editarPie(_ partida: String, _ texto: String) async throws {
        let t = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(280))
        _ = try await cuenta.api("rest/v1/social_partidas?id=eq.\(partida)", metodo: "PATCH", cuerpo: ["nota": t.isEmpty ? NSNull() as Any : t as Any], prefer: "return=minimal")
        let v: String? = t.isEmpty ? nil : t
        for m in Modo.allCases { if let i = feed[m]?.firstIndex(where: { $0.partida == partida }) { feed[m]?[i].nota = v } }
        for k in perfil.keys { if let i = perfil[k]?.firstIndex(where: { $0.partida == partida }) { perfil[k]?[i].nota = v } }
    }

    /// Borra la partida para siempre (con su tarjeta, golpes, me gusta y comentarios).
    func borrar(_ partida: String) async throws {
        _ = try await cuenta.api("rest/v1/social_partidas?id=eq.\(partida)", metodo: "DELETE")
        quitar(partida)
    }

    /// Tras borrar una partida: fuera del feed y de los perfiles.
    func quitar(_ partida: String) {
        for m in Modo.allCases { feed[m]?.removeAll { $0.partida == partida } }
        for k in perfil.keys { perfil[k]?.removeAll { $0.partida == partida } }
    }

    // MARK: Estadísticas

    /// Vueltas terminadas de alguien; nil si sus estadísticas no son visibles para mí.
    func estadisticas(de id: String) async -> [RondaEstadistica]? {
        guard let d = try? await cuenta.api("rest/v1/rpc/social_estadisticas", metodo: "POST", cuerpo: ["u": id]) else { return nil }
        return try? JSONDecoder().decode([RondaEstadistica].self, from: d)
    }
    func visibilidadEstadisticas() async -> String? {
        guard let me else { return nil }
        struct F: Decodable { var estadisticas: String? }
        let f: [F]? = try? await get("social_perfiles?select=estadisticas&user_id=eq.\(me)")
        return f?.first?.estadisticas
    }
    func cambiarEstadisticas(_ v: String) async {
        guard let me else { return }
        _ = try? await cuenta.api("rest/v1/social_perfiles?user_id=eq.\(me)", metodo: "PATCH", cuerpo: ["estadisticas": v], prefer: "return=minimal")
    }

    // MARK: Me gusta y comentarios

    func alternarMeGusta(_ partida: String, ahora: Bool) async throws {
        guard let me else { return }
        if ahora {
            _ = try await cuenta.api("rest/v1/social_me_gusta", metodo: "POST", cuerpo: ["partida": partida], prefer: "return=minimal")
        } else {
            _ = try await cuenta.api("rest/v1/social_me_gusta?partida=eq.\(partida)&usuario=eq.\(me)", metodo: "DELETE")
        }
        for m in Modo.allCases {
            if let i = feed[m]?.firstIndex(where: { $0.partida == partida }) {
                feed[m]?[i].me_gusta = ahora
                feed[m]?[i].likes += ahora ? 1 : -1
            }
        }
        for k in perfil.keys {
            if let i = perfil[k]?.firstIndex(where: { $0.partida == partida }) {
                perfil[k]?[i].me_gusta = ahora
                perfil[k]?[i].likes += ahora ? 1 : -1
            }
        }
    }

    /// Likes de una partida y si me gusta a mí.
    func meGusta(_ partida: String) async -> (Int, Bool) {
        struct Fila: Decodable { var usuario: String }
        let filas: [Fila] = (try? await get("social_me_gusta?select=usuario&partida=eq.\(partida)&limit=1000")) ?? []
        return (filas.count, filas.contains { $0.usuario == me })
    }

    func comentarios(_ partida: String) async -> [Comentario] {
        let cs: [Comentario] = (try? await get("social_comentarios?select=id,partida,autor,texto,creado&partida=eq.\(partida)&order=id&limit=300")) ?? []
        await social.cargarJugadores(Set(cs.map(\.autor)))
        return cs
    }

    func comentar(_ partida: String, _ texto: String) async throws {
        _ = try await cuenta.api("rest/v1/social_comentarios", metodo: "POST", cuerpo: ["partida": partida, "texto": texto], prefer: "return=minimal")
        sumarComentario(partida, 1)
    }

    func borrarComentario(_ c: Comentario) async throws {
        _ = try await cuenta.api("rest/v1/social_comentarios?id=eq.\(c.id)", metodo: "DELETE")
        sumarComentario(c.partida, -1)
    }

    private func sumarComentario(_ partida: String, _ n: Int) {
        for m in Modo.allCases {
            if let i = feed[m]?.firstIndex(where: { $0.partida == partida }) { feed[m]?[i].comentarios += n }
        }
    }

    // MARK: Utilidades

    private func get<T: Decodable>(_ ruta: String) async throws -> T {
        try JSONDecoder().decode(T.self, from: try await cuenta.api("rest/v1/" + ruta))
    }

    /// La tabla o la función aún no existen en Supabase (migración sin ejecutar).
    static func faltaMigracion(_ e: Error) -> Bool {
        let m = (e as? CuentaStore.Fallo)?.mensaje ?? e.localizedDescription
        return m.contains("PGRST202") || m.contains("PGRST205") || m.contains("42P01") || m.contains("42703")
            || m.contains("does not exist") || m.contains("Could not find")
    }
}
