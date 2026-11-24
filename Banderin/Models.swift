import Foundation
import CoreLocation

/// Un torneo tal como lo publica banderin.es en `data.js` (window.TORNEOS).
struct Torneo: Codable, Identifiable, Hashable {
    struct Cond: Codable, Hashable {
        var priv: Bool?
        var hcp: Double?
        var edadMax: Int?
    }

    var n: String
    var s: String
    var e: String?
    var club: String?
    var city: String?
    var prov: String?
    var ccaa: String?
    var cat: String?
    var sex: String?
    var mod: String?
    var form: String?
    var campo: String?
    var org: String?
    var url: String?
    var direct: Bool?
    var src: String?
    var via: String?
    var ll: [Double]?
    var insNote: String?
    var price: Double?
    var priceNote: String?
    var op: String?
    var cl: String?
    var sace: Bool?
    var plazas: Int?
    var cond: Cond?
    var aviso: String?
    var st: String?
    var ok: String?

    var id: String { (url ?? "") + "|" + n + "|" + s }
    var fin: String { e ?? s }
    var provincia: String { prov ?? "Por confirmar" }
    var nombreClub: String { club ?? "Club por confirmar" }

    var coordenada: CLLocationCoordinate2D? {
        guard let ll, ll.count == 2 else { return nil }
        return CLLocationCoordinate2D(latitude: ll[0], longitude: ll[1])
    }

    var link: URL? { url.flatMap(URL.init(string:)) }
}

/// Un torneo de los últimos 45 días (window.PASADOS).
struct Pasado: Codable, Identifiable, Hashable {
    var n: String
    var s: String
    var e: String?
    var club: String?
    var prov: String?
    var ccaa: String?
    var cat: String?
    var url: String?
    var src: String?
    var res: Bool?

    var id: String { (url ?? "") + "|" + n + "|" + s }
}

struct Fuente: Codable, Hashable, Identifiable {
    var nombre: String
    var desc: String?
    var url: String?
    var n: Int?
    var id: String { nombre }
}

struct Cambio: Codable, Hashable, Identifiable {
    var d: String?
    var n: String
    var club: String?
    var url: String?
    var s: String?
    var k: String?
    var id: String { (url ?? "") + n + (k ?? "") }
}

/// Estado de inscripción, con la misma lógica que `status()` en site/app.js.
enum EstadoInscripcion {
    case finalizado, cerrada, abreEl(String), abiertaHasta(String), abierta, consultar

    var corto: String {
        switch self {
        case .finalizado: return "Finalizado"
        case .cerrada: return "Cerrada"
        case .abreEl(let d): return "Abre \(Fecha.corta(d))"
        case .abiertaHasta(let d): return "Hasta \(Fecha.corta(d))"
        case .abierta: return "Abierta"
        case .consultar: return "Consultar"
        }
    }

    var largo: String {
        switch self {
        case .finalizado: return "Finalizado"
        case .cerrada: return "Inscripción cerrada"
        case .abreEl(let d): return "Abre el \(Fecha.corta(d))"
        case .abiertaHasta(let d): return "Abierta hasta el \(Fecha.corta(d))"
        case .abierta: return "Inscripción abierta"
        case .consultar: return "Consultar inscripción"
        }
    }

    var estaAbierta: Bool {
        switch self { case .abierta, .abiertaHasta: return true; default: return false }
    }
}

extension Torneo {
    func estado(hoy: String = Fecha.hoy) -> EstadoInscripcion {
        if fin < hoy { return .finalizado }
        if st == "C" || (cl.map { hoy > $0 } ?? false) { return .cerrada }
        if let op, op >= s { return .consultar }
        if let op, hoy < op { return .abreEl(op) }
        if let cl { return .abiertaHasta(cl) }
        if op != nil || st == "A" { return .abierta }
        return .consultar
    }

    var cierraPronto: Bool {
        guard let cl, estado().estaAbierta else { return false }
        return cl <= Fecha.sumar(dias: 3, a: Fecha.hoy)
    }
}

enum Fecha {
    static let iso: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "Europe/Madrid")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    /// Hoy en formato yyyy-MM-dd. Se calcula como mucho una vez por minuto (se usa miles de veces al pintar la lista).
    nonisolated(unsafe) private static var hoyCache: (String, Date) = ("", .distantPast)
    static var hoy: String {
        let ahora = Date()
        if ahora.timeIntervalSince(hoyCache.1) > 60 { hoyCache = (iso.string(from: ahora), ahora) }
        return hoyCache.0
    }

    static func fecha(_ s: String) -> Date? { iso.date(from: s) }

    static func sumar(dias: Int, a s: String) -> String {
        guard let d = fecha(s), let r = Calendar(identifier: .gregorian).date(byAdding: .day, value: dias, to: d) else { return s }
        return iso.string(from: r)
    }

    static func corta(_ s: String) -> String {
        guard let d = fecha(s) else { return s }
        return d.formatted(.dateTime.day().month(.abbreviated).locale(Locale(identifier: "es_ES")))
    }

    static func cabecera(_ s: String) -> String {
        guard let d = fecha(s) else { return s }
        let t = d.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "es_ES")))
        return t.prefix(1).uppercased() + t.dropFirst()
    }
}
