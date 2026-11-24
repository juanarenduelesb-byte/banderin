import Foundation

/// Descarga los mismos ficheros que usa la web (que GitHub Actions regenera cada mañana)
/// y guarda la última copia para poder usar la app sin conexión.
@MainActor
final class DataStore: ObservableObject {
    static let base = URL(string: "https://banderin.es/")!

    @Published private(set) var torneos: [Torneo] = []
    @Published private(set) var pasados: [Pasado] = []
    @Published private(set) var fuentes: [Fuente] = []
    @Published private(set) var cambios: [Cambio] = []
    @Published private(set) var actualizado: String?
    @Published private(set) var cargando = false
    @Published private(set) var error: String?

    nonisolated private let cache = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]

    /// Lo que sale de leer data.js, preparado fuera del hilo principal.
    private struct Lectura: Sendable {
        var torneos: [Torneo]?
        var fuentes: [Fuente]?
        var cambios: [Cambio]?
        var actualizado: String?
    }

    private var ultimoData: Data?
    private var ultimoPasados: Data?

    init() {
        // La copia guardada se lee en segundo plano: la app se abre al momento y la lista aparece en cuanto está lista.
        let dir = cache
        Task.detached(priority: .userInitiated) {
            let d = try? Data(contentsOf: dir.appendingPathComponent("data.js"))
            let p = try? Data(contentsOf: dir.appendingPathComponent("pasados.js"))
            let l = d.map(Self.leerData)
            let ps = p.flatMap(Self.leerPasados)
            await MainActor.run {
                // Si mientras tanto ya ha llegado la descarga, no la pisamos con la copia antigua.
                if self.ultimoData == nil, let l, let d { self.ultimoData = d; self.aplicar(l) }
                if self.ultimoPasados == nil, let ps, let p { self.ultimoPasados = p; self.pasados = ps }
            }
        }
    }

    func refrescar() async {
        guard !cargando else { return }
        cargando = true
        defer { cargando = false }
        do {
            let data = try await descargar("data.js")
            if data != ultimoData {
                ultimoData = data
                let l = await Task.detached(priority: .userInitiated) { Self.leerData(data) }.value
                aplicar(l)
                let dir = cache
                Task.detached(priority: .utility) { try? data.write(to: dir.appendingPathComponent("data.js")) }
            }
            if let p = try? await descargar("pasados.js"), p != ultimoPasados {
                ultimoPasados = p
                if let ps = await Task.detached(priority: .utility, operation: { Self.leerPasados(p) }).value { pasados = ps }
                let dir = cache
                Task.detached(priority: .utility) { try? p.write(to: dir.appendingPathComponent("pasados.js")) }
            }
            error = nil
        } catch {
            self.error = torneos.isEmpty
                ? "No se han podido cargar los torneos. Comprueba la conexión."
                : "Sin conexión: mostrando los datos del \(actualizado.map(Fecha.corta) ?? "último día")."
        }
    }

    private func descargar(_ nombre: String) async throws -> Data {
        var req = URLRequest(url: Self.base.appendingPathComponent(nombre))
        req.cachePolicy = .reloadRevalidatingCacheData
        req.timeoutInterval = 30
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return data
    }

    private func aplicar(_ l: Lectura) {
        if let t = l.torneos { torneos = t }
        if let f = l.fuentes { fuentes = f }
        if let c = l.cambios { cambios = c }
        if let a = l.actualizado { actualizado = a }
    }

    nonisolated private static func leerData(_ data: Data) -> Lectura {
        let v = variables(data)
        let dec = JSONDecoder()
        return Lectura(
            torneos: v["TORNEOS"].flatMap { try? dec.decode([Torneo].self, from: $0) }?.sorted { ($0.s, $0.n) < ($1.s, $1.n) },
            fuentes: v["FUENTES"].flatMap { try? dec.decode([Fuente].self, from: $0) },
            cambios: v["CAMBIOS"].flatMap { try? dec.decode([Cambio].self, from: $0) },
            actualizado: v["ACTUALIZADO"].flatMap { try? dec.decode(String.self, from: $0) })
    }

    nonisolated private static func leerPasados(_ data: Data) -> [Pasado]? {
        variables(data)["PASADOS"].flatMap { try? JSONDecoder().decode([Pasado].self, from: $0) }?.sorted { $0.s > $1.s }
    }

    /// Convierte `window.NOMBRE=<json>;` (una variable por bloque) en un diccionario de JSON.
    nonisolated static func variables(_ data: Data) -> [String: Data] {
        guard let texto = String(data: data, encoding: .utf8) else { return [:] }
        var r: [String: Data] = [:]
        let partes = ("\n" + texto).components(separatedBy: "\nwindow.").dropFirst()
        for parte in partes {
            guard let igual = parte.firstIndex(of: "=") else { continue }
            let nombre = String(parte[..<igual])
            guard nombre.allSatisfy({ $0.isLetter || $0 == "_" }) else { continue }
            var cuerpo = parte[parte.index(after: igual)...].trimmingCharacters(in: .whitespacesAndNewlines)
            if cuerpo.hasSuffix(";") { cuerpo.removeLast() }
            r[nombre] = Data(cuerpo.utf8)
        }
        return r
    }
}
