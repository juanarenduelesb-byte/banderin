import Foundation
import CoreLocation

/// Un torneo tal como lo publica banderin.es en `data.js` (window.TORNEOS).
struct Torneo: Codable, Identifiable, Hashable {
    struct Cond: Codable, Hashable {
        var priv: Bool?
        var hcp: Double?
        var edadMax: Int?
        var edadMin: Int?
        var fed: String?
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

    /// Como la web: coordenadas del torneo o, si no las hay, las de la capital de su provincia.
    var coordenada: CLLocationCoordinate2D? {
        if let ll, ll.count == 2 { return CLLocationCoordinate2D(latitude: ll[0], longitude: ll[1]) }
        guard let p = prov, let c = Capitales.porProvincia[p] else { return nil }
        return CLLocationCoordinate2D(latitude: c.0, longitude: c.1)
    }

    /// Golf Directo pide que en cada torneo suyo se vea que la fuente es golfdirecto.com, sin precios ni resultados.
    var esGolfDirecto: Bool { src == "Golf Directo" }
    /// Precio que se puede mostrar (nunca el de Golf Directo).
    var precioVisible: Double? { esGolfDirecto ? nil : price }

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
        return cl <= Fecha.enTresDias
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

    /// «Hoy + 3 días», calculado una sola vez al día (se consulta para cada torneo al pintar Inicio).
    nonisolated(unsafe) private static var tresDiasCache: (String, String) = ("", "")
    static var enTresDias: String {
        let h = hoy
        if tresDiasCache.0 != h { tresDiasCache = (h, sumar(dias: 3, a: h)) }
        return tresDiasCache.1
    }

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

/// Capitales de provincia (tabla PROV de site/app.js), para situar en el mapa los torneos sin coordenadas.
enum Capitales {
    static let porProvincia: [String: (Double, Double)] = [
        "A Coruña": (43.362, -8.411), "Albacete": (38.994, -1.858), "Alicante": (38.345, -0.481), "Almería": (36.834, -2.464),
        "Ávila": (40.656, -4.700), "Badajoz": (38.879, -6.970), "Barcelona": (41.385, 2.173), "Bizkaia": (43.263, -2.935),
        "Burgos": (42.344, -3.697), "Cáceres": (39.475, -6.372), "Cádiz": (36.527, -6.288), "Castellón": (39.986, -0.051),
        "Ceuta": (35.889, -5.321), "Ciudad Real": (38.985, -3.927), "Córdoba": (37.888, -4.779), "Cuenca": (40.070, -2.137),
        "Girona": (41.979, 2.821), "Granada": (37.177, -3.599), "Guadalajara": (40.633, -3.167), "Huelva": (37.261, -6.945),
        "Huesca": (42.136, -0.408), "Jaén": (37.779, -3.784), "Las Palmas": (28.124, -15.430), "León": (42.599, -5.567),
        "Lleida": (41.617, 0.620), "La Rioja": (42.465, -2.445), "Lugo": (43.012, -7.556), "Madrid": (40.417, -3.704),
        "Málaga": (36.721, -4.421), "Melilla": (35.292, -2.938), "Murcia": (37.992, -1.131), "Ourense": (42.336, -7.864),
        "Asturias": (43.362, -5.849), "Palencia": (42.010, -4.533), "Illes Balears": (39.570, 2.650), "Navarra": (42.812, -1.646),
        "Pontevedra": (42.431, -8.645), "Salamanca": (40.970, -5.664), "Gipuzkoa": (43.318, -1.981),
        "Santa Cruz de Tenerife": (28.464, -16.251), "Cantabria": (43.462, -3.810), "Segovia": (40.948, -4.118),
        "Sevilla": (37.389, -5.984), "Soria": (41.764, -2.465), "Tarragona": (41.119, 1.245), "Teruel": (40.344, -1.106),
        "Toledo": (39.863, -4.027), "Valencia": (39.470, -0.376), "Valladolid": (41.652, -4.724), "Álava": (42.847, -2.672),
        "Zamora": (41.503, -5.745), "Zaragoza": (41.649, -0.889),
    ]
}

extension String {
    func ifEmpty(_ otro: String) -> String { isEmpty ? otro : self }
}
