import Foundation

/// Perfil, lo que sigues, guardados y jugados.
///
/// Se guardan con EXACTAMENTE el mismo formato que la web (`perfiles.datos` en Supabase y
/// `banderin.perfil` / `banderin.sigo` / `banderin.saved` / `banderin.played` en el navegador):
///
///     { v:1, perfil:{v,hcp,nac,sexo,fed,clubs,ts}, sigo:{v,clubs,prov,ts},
///       saved:[url], played:[{url,n,s,club,prov,ccaa,cat,res}], avisos:{tok,email}|null, ts }
///
/// Así, con la cuenta iniciada, lo que se marca en la app aparece en la web y al revés.
/// Los campos que la app no conoce se conservan tal cual.
@MainActor
final class PerfilStore: ObservableObject {
    enum Sexo: String, CaseIterable, Identifiable {
        case ninguno = "", femenino = "F", masculino = "M"
        var id: String { rawValue }
        var nombre: String { self == .ninguno ? "Sin indicar" : self == .femenino ? "Mujer" : "Hombre" }
    }

    /// Mismas comunidades que `CCAA_ALL` en site/app.js (federación del perfil).
    static let federaciones = ["Andalucía", "Aragón", "Canarias", "Cantabria", "Castilla y León", "Castilla-La Mancha", "Cataluña",
                               "Comunidad de Madrid", "Comunidad Foral de Navarra", "Comunitat Valenciana", "Extremadura", "Galicia",
                               "Illes Balears", "La Rioja", "País Vasco", "Principado de Asturias", "Región de Murcia", "Ceuta", "Melilla"]

    /// El documento completo, como lo guarda la web.
    /// No se publica: SwiftUI tarda muchísimo en comparar un tipo recursivo. Se avisa con `revision`.
    private(set) var datos: [String: JSON] { didSet { revision &+= 1 } }
    /// Sube con cada cambio; las vistas observan esto.
    @Published private(set) var revision = 0

    /// Se llama tras cada cambio hecho por la persona (la cuenta lo sube a Supabase).
    var alCambiar: (() -> Void)?

    private let ud = UserDefaults.standard
    private let clave = "banderin.datos"

    init() {
        if let d = ud.data(forKey: clave), let j = try? JSONDecoder().decode([String: JSON].self, from: d) {
            datos = j
        } else {
            datos = Self.migrarAntiguo(ud)
        }
    }

    // MARK: Lectura

    private var perfilObj: [String: JSON] { datos["perfil"]?.object ?? [:] }
    private var sigoObj: [String: JSON] { datos["sigo"]?.object ?? [:] }

    var sexo: Sexo { Sexo(rawValue: perfilObj["sexo"]?.string ?? "") ?? .ninguno }
    var nacimiento: Int? { perfilObj["nac"]?.number.map { Int($0) }.flatMap { $0 > 0 ? $0 : nil } }
    var handicap: Double? { perfilObj["hcp"]?.number }
    var federacion: String? { perfilObj["fed"]?.string }
    /// Clubes de los que es socio (perfil.clubs): abren los torneos «solo socios».
    var clubsSocio: [String] { perfilObj["clubs"]?.strings ?? [] }
    /// Clubes y provincias que sigue (sigo.clubs, sigo.prov).
    var clubs: [String] { sigoObj["clubs"]?.strings ?? [] }
    var provincias: [String] { sigoObj["prov"]?.strings ?? [] }
    /// Guardados: la web los identifica por el enlace del torneo.
    var guardados: [String] { datos["saved"]?.strings ?? [] }
    var jugados: [[String: JSON]] { datos["played"]?.array?.compactMap(\.object) ?? [] }
    var jugadosURL: Set<String> { Set(jugados.compactMap { $0["url"]?.string }) }

    /// Igual que `hasPerf()` en la web.
    var tienePerfil: Bool { handicap != nil || nacimiento != nil || sexo != .ninguno || federacion != nil || !clubsSocio.isEmpty }
    var tieneAlgo: Bool { datos["perfil"].map { !$0.isNull } == true || !clubs.isEmpty || !provincias.isEmpty || !guardados.isEmpty || !jugados.isEmpty }

    func sigueClub(_ c: String) -> Bool { clubs.contains(c) }
    func sigueProvincia(_ p: String) -> Bool { provincias.contains(p) }
    func sigue(_ t: Torneo) -> Bool { (t.club.map(sigueClub) ?? false) || sigueProvincia(t.provincia) }
    func estaGuardado(_ t: Torneo) -> Bool { t.url.map(guardados.contains) ?? false }
    func jugado(_ url: String?) -> Bool { url.map(jugadosURL.contains) ?? false }

    // MARK: Cambios (los hace la persona)

    func guardarPerfil(sexo: Sexo, nacimiento: Int?, handicap: Double?, federacion: String?, clubsSocio: [String]) {
        var p = perfilObj
        p["v"] = .number(1)
        p["hcp"] = .of(handicap)
        p["nac"] = .of(nacimiento)
        p["sexo"] = sexo == .ninguno ? .null : .string(sexo.rawValue)
        p["fed"] = .of(federacion)
        p["clubs"] = .list(clubsSocio)
        p["ts"] = .number(Self.ahora)
        datos["perfil"] = .object(p)
        cambiado()
    }

    func alternarClub(_ c: String) { alternarSigo("clubs", c) }
    func alternarProvincia(_ p: String) { alternarSigo("prov", p) }

    private func alternarSigo(_ k: String, _ x: String) {
        var s = sigoObj
        var a = s[k]?.strings ?? []
        if let i = a.firstIndex(of: x) { a.remove(at: i) } else { a.append(x) }   // como toggleFollow(): al final
        s["v"] = .number(1)
        s["clubs"] = s["clubs"] ?? .array([]); s["prov"] = s["prov"] ?? .array([])
        s[k] = .list(a)
        s["ts"] = .number(Self.ahora)
        datos["sigo"] = .object(s)
        cambiado()
    }

    func alternarGuardado(_ t: Torneo) {
        guard let u = t.url else { return }
        var a = guardados
        if let i = a.firstIndex(of: u) { a.remove(at: i) } else { a.append(u) }
        datos["saved"] = .list(a)
        cambiado()
    }

    /// «Lo jugué», con los mismos campos que guarda la web.
    func alternarJugado(_ p: Pasado) {
        guard let u = p.url else { return }
        var a = jugados
        if let i = a.firstIndex(where: { $0["url"]?.string == u }) { a.remove(at: i) }
        else {
            var o: [String: JSON] = ["url": .string(u), "n": .string(p.n), "s": .string(p.s)]
            if let v = p.club { o["club"] = .string(v) }
            if let v = p.prov { o["prov"] = .string(v) }
            if let v = p.ccaa { o["ccaa"] = .string(v) }
            if let v = p.cat { o["cat"] = .string(v) }
            if let v = p.res { o["res"] = .bool(v) }
            a.append(o)
        }
        datos["played"] = .array(a.map(JSON.object))
        cambiado()
    }

    /// Borra todo lo guardado en el teléfono (como «Borrar mis datos» de la web).
    func borrarTodo() {
        datos = Self.vacio
        persistir()
    }

    private func cambiado() {
        datos["v"] = .number(1)
        datos["ts"] = .number(Self.ahora)
        persistir()
        alCambiar?()
    }

    // MARK: Sincronización con la cuenta

    /// Documento para subir a `perfiles.datos` (equivale a `cuLocal()` en site/cuenta.js).
    var documento: JSON {
        var d = datos
        d["v"] = .number(1)
        if d["perfil"] == nil { d["perfil"] = .null }
        if d["sigo"] == nil { d["sigo"] = .object(["v": .number(1), "clubs": .array([]), "prov": .array([])]) }
        if d["saved"] == nil { d["saved"] = .array([]) }
        if d["played"] == nil { d["played"] = .array([]) }
        if d["avisos"] == nil { d["avisos"] = .null }
        d["ts"] = .number(Self.ahora)
        return .object(d)
    }

    /// Sustituye lo local por lo que llega de la cuenta (ya fusionado). No dispara `alCambiar`.
    func aplicar(_ d: JSON) {
        guard let o = d.object else { return }
        datos = o
        persistir()
    }

    /// Fusión idéntica a `cuMerge(local, cuenta)` en site/cuenta.js.
    static func fusionar(local a: JSON, cuenta b: JSON) -> JSON {
        var out: [String: JSON] = ["v": .number(1)]
        let pa = a["perfil"].flatMap { $0.isNull ? nil : $0 }, pb = b["perfil"].flatMap { $0.isNull ? nil : $0 }
        if pa == nil { out["perfil"] = pb ?? .null }
        else if pb == nil { out["perfil"] = pa! }
        else { out["perfil"] = (pa!["ts"]?.number ?? 0) >= (pb!["ts"]?.number ?? 0) ? pa! : pb! }

        let sa = a["sigo"], sb = b["sigo"]
        out["sigo"] = .object(["v": .number(1),
                               "clubs": .list(unicos((sb?["clubs"]?.strings ?? []) + (sa?["clubs"]?.strings ?? []))),
                               "prov": .list(unicos((sb?["prov"]?.strings ?? []) + (sa?["prov"]?.strings ?? [])))])
        out["saved"] = .list(unicos((b["saved"]?.strings ?? []) + (a["saved"]?.strings ?? [])))

        // Map por url: primero los de la cuenta, los locales los pisan (mismo orden que un Map de JS).
        var orden: [String] = [], porURL: [String: JSON] = [:]
        for p in (b["played"]?.array ?? []) + (a["played"]?.array ?? []) {
            guard let u = p["url"]?.string else { continue }
            if porURL[u] == nil { orden.append(u) }
            porURL[u] = p
        }
        out["played"] = .array(orden.compactMap { porURL[$0] })

        let av = a["avisos"].flatMap { $0.isNull ? nil : $0 } ?? b["avisos"].flatMap { $0.isNull ? nil : $0 }
        out["avisos"] = av ?? .null
        out["ts"] = .number(ahora)
        return .object(out)
    }

    // MARK: Encaje (misma comprobación que `fit()` en site/app.js)

    func encaja(_ t: Torneo) -> (ok: Bool, motivos: [String])? {
        guard tienePerfil else { return nil }
        var why: [String] = []
        let c = t.cond
        if sexo == .femenino && t.sex == "Masculino" { why.append("torneo masculino") }
        if sexo == .masculino && t.sex == "Femenino" { why.append("torneo femenino") }
        if let nac = nacimiento, let anio = Int(t.s.prefix(4)) {
            let edad = anio - nac
            if let max = c?.edadMax { if edad > max { why.append("hasta \(max) años") } }
            else if t.cat == "Juvenil" && edad > 21 { why.append("torneo juvenil") }
            if let min = c?.edadMin { if edad < min { why.append("desde \(min) años") } }
            else if t.cat == "Senior" && edad < 50 { why.append("torneo senior") }
        }
        if let max = c?.hcp, let h = handicap, h > max { why.append("hándicap máximo \(Self.formatoHcp(max))") }
        if c?.priv == true && !(t.club.map(clubsSocio.contains) ?? false) { why.append("solo socios o grupo privado") }
        if let f = c?.fed, let mia = federacion, mia != f { why.append("solo federados de \(f)") }
        return (why.isEmpty, why)
    }

    /// Como `fmtH()`: un decimal y «+» para los hándicaps negativos.
    /// «0», «14», «+2», «12,5»: sin decimal cuando es redondo (para rangos).
    nonisolated static func hcpCorto(_ h: Double) -> String {
        h == h.rounded() ? (h < 0 ? "+" : "") + String(Int(abs(h))) : formatoHcp(h)
    }

    nonisolated static func formatoHcp(_ h: Double) -> String {
        (h < 0 ? "+" : "") + abs(h).formatted(.number.precision(.fractionLength(1)).locale(Locale(identifier: "es_ES")))
    }

    // MARK: Utilidades

    static var ahora: Double { (Date().timeIntervalSince1970 * 1000).rounded() }
    static let vacio: [String: JSON] = ["v": .number(1), "perfil": .null,
                                        "sigo": .object(["v": .number(1), "clubs": .array([]), "prov": .array([])]),
                                        "saved": .array([]), "played": .array([]), "avisos": .null]

    private static func unicos(_ a: [String]) -> [String] { var s = Set<String>(); return a.filter { s.insert($0).inserted } }

    private func persistir() {
        if let d = try? JSONEncoder().encode(datos) { ud.set(d, forKey: clave) }
    }

    /// Pasa el formato de la versión anterior de la app (claves sueltas) al de la web.
    private static func migrarAntiguo(_ ud: UserDefaults) -> [String: JSON] {
        var d = vacio
        let sexo = ud.string(forKey: "perfil.sexo") ?? ""
        let nac = ud.object(forKey: "perfil.nac") as? Int
        let hcp = ud.object(forKey: "perfil.hcp") as? Double
        if !sexo.isEmpty || nac != nil || hcp != nil {
            d["perfil"] = .object(["v": .number(1), "hcp": .of(hcp), "nac": .of(nac), "sexo": sexo.isEmpty ? .null : .string(sexo),
                                   "fed": .null, "clubs": .array([]), "ts": .number(ahora)])
        }
        d["sigo"] = .object(["v": .number(1), "clubs": .list(ud.stringArray(forKey: "sigo.clubs") ?? []),
                             "prov": .list(ud.stringArray(forKey: "sigo.prov") ?? [])])
        // Antes los guardados eran «url|nombre|fecha»; la web usa solo la url.
        let viejos = (ud.stringArray(forKey: "guardados") ?? []).compactMap { $0.split(separator: "|").first.map(String.init) }.filter { !$0.isEmpty }
        d["saved"] = .list(unicos(viejos))
        return d
    }
}
