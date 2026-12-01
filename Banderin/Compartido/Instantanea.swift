import Foundation
import WidgetKit

/// Lo que la app deja preparado para los widgets: tus próximas partidas y tus torneos favoritos.
/// Se guarda en el contenedor compartido (App Group) y lo leen los widgets sin conexión.
struct Instantanea: Codable {
    struct Partida: Codable, Hashable, Identifiable {
        var id: String
        var titulo: String        // torneo o campo
        var campo: String
        var fecha: String         // aaaa-mm-dd
        var hora: String?         // hh:mm
        var plazas: Int
        var dentro: Int           // jugadores aceptados
        var mia: Bool
    }
    struct Torneo: Codable, Hashable, Identifiable {
        var id: String
        var nombre: String
        var club: String
        var fecha: String
        var cierra: String?       // aaaa-mm-dd en que cierra la inscripción
        var url: String?
    }

    var partidas: [Partida]
    var favoritos: [Torneo]
    var actualizado: Date

    static let grupo = "group.es.banderin.app"
    private static var archivo: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: grupo)?.appendingPathComponent("instantanea.json")
    }

    static func leer() -> Instantanea? {
        guard let u = archivo, let d = try? Data(contentsOf: u) else { return nil }
        let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
        return try? dec.decode(Instantanea.self, from: d)
    }

    /// Guarda y pide a iOS que redibuje los widgets (solo si ha cambiado algo, para no gastar su cupo).
    func guardar() {
        guard let u = Self.archivo else { return }
        let enc = JSONEncoder(); enc.dateEncodingStrategy = .iso8601
        if let previa = Self.leer(), previa.partidas == partidas, previa.favoritos == favoritos { return }
        guard let d = try? enc.encode(self) else { return }
        try? d.write(to: u, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: Enlaces que abren la app en el sitio justo

    static func enlace(partida id: String) -> URL { URL(string: "banderin://partida/\(id)")! }
    static func enlace(torneo url: String?) -> URL {
        guard let url, let q = url.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return URL(string: "banderin://explorar")! }
        return URL(string: "banderin://torneo?u=\(q)")!
    }
}

/// Fechas cortas en español para los widgets («sáb 6», «mañana»).
enum FechaWidget {
    private static let iso: DateFormatter = { let f = DateFormatter(); f.calendar = Calendar(identifier: .gregorian); f.locale = Locale(identifier: "en_US_POSIX"); f.timeZone = TimeZone(identifier: "Europe/Madrid"); f.dateFormat = "yyyy-MM-dd"; return f }()
    static func fecha(_ s: String) -> Date? { iso.date(from: s) }
    static func dias(hasta s: String, desde hoy: Date = Date()) -> Int? {
        guard let d = fecha(s) else { return nil }
        let cal = Calendar(identifier: .gregorian)
        return cal.dateComponents([.day], from: cal.startOfDay(for: hoy), to: cal.startOfDay(for: d)).day
    }
    static func corta(_ s: String, hoy: Date = Date()) -> String {
        switch dias(hasta: s, desde: hoy) {
        case 0: return "Hoy"
        case 1: return "Mañana"
        default:
            guard let d = fecha(s) else { return s }
            return d.formatted(.dateTime.weekday(.abbreviated).day().locale(Locale(identifier: "es_ES"))).capitalized
        }
    }
    static func diaSemana(_ s: String) -> String {
        fecha(s)?.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "es_ES"))).uppercased().replacingOccurrences(of: ".", with: "") ?? ""
    }
    static func numero(_ s: String) -> String { String(Int(s.suffix(2)) ?? 0) }
    static func mes(_ s: String) -> String {
        fecha(s)?.formatted(.dateTime.month(.abbreviated).locale(Locale(identifier: "es_ES"))).replacingOccurrences(of: ".", with: "") ?? ""
    }
}
