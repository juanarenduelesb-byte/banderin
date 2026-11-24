import Foundation

/// Perfil, seguimientos y guardados. Se guardan en el teléfono, igual que la web
/// los guarda en el navegador (banderin.perfil, banderin.sigo).
@MainActor
final class PerfilStore: ObservableObject {
    enum Sexo: String, CaseIterable, Identifiable {
        case ninguno = "", femenino = "F", masculino = "M"
        var id: String { rawValue }
        var nombre: String { self == .ninguno ? "Sin indicar" : self == .femenino ? "Mujer" : "Hombre" }
    }

    @Published var sexo: Sexo { didSet { guardar() } }
    @Published var nacimiento: Int? { didSet { guardar() } }
    @Published var handicap: Double? { didSet { guardar() } }
    @Published private(set) var clubs: [String]
    @Published private(set) var provincias: [String]
    @Published private(set) var guardados: Set<String>

    private let ud = UserDefaults.standard

    init() {
        sexo = Sexo(rawValue: ud.string(forKey: "perfil.sexo") ?? "") ?? .ninguno
        nacimiento = ud.object(forKey: "perfil.nac") as? Int
        handicap = ud.object(forKey: "perfil.hcp") as? Double
        clubs = ud.stringArray(forKey: "sigo.clubs") ?? []
        provincias = ud.stringArray(forKey: "sigo.prov") ?? []
        guardados = Set(ud.stringArray(forKey: "guardados") ?? [])
    }

    var tienePerfil: Bool { sexo != .ninguno || nacimiento != nil || handicap != nil }

    func sigueClub(_ c: String) -> Bool { clubs.contains(c) }
    func sigueProvincia(_ p: String) -> Bool { provincias.contains(p) }
    func sigue(_ t: Torneo) -> Bool { sigueClub(t.nombreClub) || sigueProvincia(t.provincia) }
    func estaGuardado(_ t: Torneo) -> Bool { guardados.contains(t.id) }

    func alternarClub(_ c: String) { clubs = alternar(c, en: clubs); guardar() }
    func alternarProvincia(_ p: String) { provincias = alternar(p, en: provincias); guardar() }
    func alternarGuardado(_ t: Torneo) {
        if guardados.contains(t.id) { guardados.remove(t.id) } else { guardados.insert(t.id) }
        guardar()
    }

    /// Borra todo lo guardado en el teléfono.
    func borrarTodo() {
        sexo = .ninguno; nacimiento = nil; handicap = nil
        clubs = []; provincias = []; guardados = []
        guardar()
    }

    /// Misma comprobación que `fit()` en site/app.js. Devuelve nil si no hay perfil.
    func encaja(_ t: Torneo) -> (ok: Bool, motivos: [String])? {
        guard tienePerfil else { return nil }
        var why: [String] = []
        let c = t.cond
        if sexo == .femenino && t.sex == "Masculino" { why.append("torneo masculino") }
        if sexo == .masculino && t.sex == "Femenino" { why.append("torneo femenino") }
        if let nac = nacimiento, let anio = Int(t.s.prefix(4)) {
            let edad = anio - nac
            if let max = c?.edadMax { if edad > max { why.append("hasta \(max) años") } }
            else if t.cat == "Juvenil" && edad > 21 { why.append("torneo juvenil") }        }
        if let h = handicap, let max = c?.hcp, h > max {
            why.append("hándicap máximo \(max.formatted(.number.precision(.fractionLength(0...1))))")
        }
        return (why.isEmpty, why)
    }

    private func alternar(_ x: String, en a: [String]) -> [String] {
        a.contains(x) ? a.filter { $0 != x } : (a + [x]).sorted()
    }

    private func guardar() {
        ud.set(sexo.rawValue, forKey: "perfil.sexo")
        ud.set(nacimiento, forKey: "perfil.nac")
        ud.set(handicap, forKey: "perfil.hcp")
        ud.set(clubs, forKey: "sigo.clubs")
        ud.set(provincias, forKey: "sigo.prov")
        ud.set(Array(guardados), forKey: "guardados")
    }
}
