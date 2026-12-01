import SwiftUI

/// Una vuelta terminada en la que jugó la persona (de social_estadisticas).
struct RondaEstadistica: Decodable, Hashable, Identifiable {
    var partida: String
    var fecha: String
    var campo: String
    var tarjeta: DatosTarjeta?
    var id: String { partida }
}

/// Lo que se calcula con todas las vueltas guardadas.
struct Estadisticas {
    struct Vuelta: Hashable { var campo: String; var fecha: String; var golpes: Int; var puntos: Int; var partida: String }
    var vueltas = 0                 // terminadas
    var completas: [Vuelta] = []    // de 18 hoyos
    var hoyos = 0
    var eagles = 0, birdies = 0, pares = 0, bogeys = 0, dobles = 0
    var porPar: [Int: (golpes: Int, hoyos: Int)] = [:]
    var mejorGolpe: (d: Int, hoyo: Int, campo: String, golpes: Int, par: Int)?
    var campos: [(nombre: String, veces: Int)] = []

    init(_ rondas: [RondaEstadistica], de usuario: String) {
        var cuenta: [String: Int] = [:]
        for r in rondas {
            guard let t = r.tarjeta else { continue }
            let e = t.estado
            guard let i = e.jugadores.firstIndex(where: { $0.u == usuario }) else { continue }
            vueltas += 1
            let nombre = e.campo?.nombre.ifEmpty(r.campo) ?? r.campo
            cuenta[nombre, default: 0] += 1
            var tot = 0, pts = 0, n = 0
            for h in 0..<18 {
                guard let g = e.g(i, h) else { continue }
                let d = g - e.par[h]
                n += 1; tot += g; pts += e.puntos(i, h) ?? 0
                if d <= -2 { eagles += 1 } else if d == -1 { birdies += 1 } else if d == 0 { pares += 1 } else if d == 1 { bogeys += 1 } else { dobles += 1 }
                let p = porPar[e.par[h]] ?? (0, 0); porPar[e.par[h]] = (p.golpes + g, p.hoyos + 1)
                if mejorGolpe == nil || d < mejorGolpe!.d { mejorGolpe = (d, h + 1, nombre, g, e.par[h]) }
            }
            hoyos += n
            if n == 18 { completas.append(Vuelta(campo: nombre, fecha: r.fecha, golpes: tot, puntos: pts, partida: r.partida)) }
        }
        campos = cuenta.map { ($0.key, $0.value) }.sorted { ($0.veces, $1.nombre) > ($1.veces, $0.nombre) }
    }

    var media: Double? { completas.isEmpty ? nil : Double(completas.map(\.golpes).reduce(0, +)) / Double(completas.count) }
    var mediaPuntos: Double? { completas.isEmpty ? nil : Double(completas.map(\.puntos).reduce(0, +)) / Double(completas.count) }
    var mejor: Vuelta? { completas.min { $0.golpes < $1.golpes } }
    func pct(_ x: Int) -> Int { hoyos == 0 ? 0 : Int((Double(x) / Double(hoyos) * 100).rounded()) }
    func mediaPar(_ p: Int) -> String? { porPar[p].flatMap { $0.hoyos == 0 ? nil : String(format: "%.1f", Double($0.golpes) / Double($0.hoyos)).replacingOccurrences(of: ".", with: ",") } }
}

/// Pestaña de estadísticas del perfil (propio o de otra persona si lo permite).
struct EstadisticasView: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    let usuario: String
    var propia = false
    @State private var rondas: [RondaEstadistica]?
    @State private var privadas = false
    @State private var cargado = false
    @State private var visibilidad = "seguidores"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if propia { selectorPrivacidad }
            if !cargado {
                ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(30)
            } else if privadas {
                aviso("lock", "Sus estadísticas son privadas", "Esta persona solo las comparte con quien elige.")
            } else if let rondas {
                let s = Estadisticas(rondas, de: usuario)
                if s.vueltas == 0 {
                    aviso("chart.bar", propia ? "Aún no hay estadísticas" : "Todavía no hay vueltas", propia ? "Juega una partida con el juego en directo y termínala: aquí saldrán tu media, tus birdies y tu mejor vuelta." : "Cuando termine partidas con el juego en directo, saldrán aquí.")
                } else { panel(s) }
            }
        }
        .task(id: usuario) { await cargar() }
    }

    private var selectorPrivacidad: some View {
        HStack(spacing: 8) {
            Image(systemName: visibilidad == "yo" ? "lock.fill" : visibilidad == "seguidores" ? "person.2.fill" : "globe")
                .foregroundStyle(Tema.oroClaro)
            Text("Quién las ve").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.crema)
            Spacer()
            Picker("Quién ve tus estadísticas", selection: Binding(get: { visibilidad }, set: { v in visibilidad = v; Task { await red.cambiarEstadisticas(v) } })) {
                Text("Solo yo").tag("yo")
                Text("Mis seguidores").tag("seguidores")
                Text("Todo el mundo").tag("todos")
            }
            .tint(Tema.arena).fixedSize()
        }
        .lineLimit(1)
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func cargar() async {
        if propia, let v = await red.visibilidadEstadisticas() { visibilidad = v }
        let r = await red.estadisticas(de: usuario)
        privadas = r == nil; rondas = r; cargado = true
    }

    // MARK: Panel

    @ViewBuilder private func panel(_ s: Estadisticas) -> some View {
        // Cifras principales
        HStack(spacing: 8) {
            cifra("\(s.vueltas)", s.vueltas == 1 ? "vuelta" : "vueltas")
            cifra(s.media.map { String(format: "%.1f", $0).replacingOccurrences(of: ".", with: ",") } ?? "–", "media de golpes")
            cifra(s.mejor.map { "\($0.golpes)" } ?? "–", "mejor vuelta")
        }
        HStack(spacing: 8) {
            cifra(s.mediaPuntos.map { String(format: "%.1f", $0).replacingOccurrences(of: ".", with: ",") } ?? "–", "puntos Stableford de media")
            cifra("\(s.birdies + s.eagles)", s.birdies + s.eagles == 1 ? "birdie o mejor" : "birdies o mejor")
        }

        // Reparto de hoyos
        VStack(alignment: .leading, spacing: 10) {
            Antetitulo(texto: "Tus hoyos · \(s.hoyos)")
            barra("Eagle o mejor", s.eagles, s.pct(s.eagles), Color(hex: 0x0F5A36))
            barra("Birdie", s.birdies, s.pct(s.birdies), Tema.acento)
            barra("Par", s.pares, s.pct(s.pares), Color(hex: 0x6FA584))
            barra("Bogey", s.bogeys, s.pct(s.bogeys), Tema.arena)
            barra("Doble bogey o más", s.dobles, s.pct(s.dobles), Tema.critico.opacity(0.8))
        }
        .padding(16).tarjetaCrema(radio: 20)

        // Media por tipo de hoyo y mejor golpe
        VStack(alignment: .leading, spacing: 10) {
            Antetitulo(texto: "Media por hoyo")
            HStack(spacing: 8) {
                ForEach([3, 4, 5], id: \.self) { p in
                    VStack(spacing: 2) {
                        Text(s.mediaPar(p) ?? "–").font(Tema.serif(28)).foregroundStyle(Tema.tinta)
                        Text("en los par \(p)").font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 8)
                    .background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            if let m = s.mejorGolpe, m.d < 0 {
                HStack(spacing: 10) {
                    Image(systemName: "star.fill").foregroundStyle(Tema.oro)
                    Text("Mejor golpe: **\(m.d <= -3 ? "albatros" : m.d == -2 ? "eagle" : "birdie")** en el hoyo \(m.hoyo) de \(m.campo) (\(m.golpes) en un par \(m.par))")
                        .font(Tema.sans(14)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 4)
            }
        }
        .padding(16).tarjetaCrema(radio: 20)

        // Vueltas de 18 hoyos
        if !s.completas.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Antetitulo(texto: "Vueltas de 18 hoyos").padding(.bottom, 8)
                ForEach(Array(s.completas.prefix(12).enumerated()), id: \.offset) { k, v in
                    NavigationLink { CargarPartida(id: v.partida) } label: {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(v.campo).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                                Text(Fecha.corta(v.fecha)).font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                            }
                            Spacer()
                            Text("\(v.puntos) pts").font(Tema.sans(13)).foregroundStyle(Tema.acento)
                            Text("\(v.golpes)").font(Tema.serif(24)).foregroundStyle(v.partida == s.mejor?.partida ? Tema.acento : Tema.tinta).frame(minWidth: 36, alignment: .trailing)
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    if k < min(s.completas.count, 12) - 1 { Rectangle().fill(Tema.linea).frame(height: 0.5) }
                }
            }
            .padding(16).tarjetaCrema(radio: 20)
        }

        // Campos jugados
        VStack(alignment: .leading, spacing: 8) {
            Antetitulo(texto: "Campos jugados · \(s.campos.count)")
            ForEach(s.campos.prefix(10), id: \.nombre) { c in
                HStack {
                    Image(systemName: "flag.fill").font(.system(size: 12)).foregroundStyle(Tema.acento)
                    Text(c.nombre).font(Tema.sans(15)).foregroundStyle(Tema.tinta).lineLimit(1)
                    Spacer()
                    Text(c.veces == 1 ? "1 vuelta" : "\(c.veces) vueltas").font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                }
            }
        }
        .padding(16).tarjetaCrema(radio: 20)
    }

    private func cifra(_ v: String, _ t: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(v).font(Tema.serif(30)).foregroundStyle(Tema.tinta)
            Text(t).font(Tema.sans(12)).foregroundStyle(Tema.apagado).lineLimit(2).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14).tarjetaCrema(radio: 18)
    }

    private func barra(_ t: String, _ n: Int, _ pct: Int, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(t).font(Tema.sans(14)).foregroundStyle(Tema.tinta)
                Spacer()
                Text("\(n) · \(pct) %").font(Tema.sans(13, .semibold)).foregroundStyle(Tema.apagado)
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Tema.tinte)
                    Capsule().fill(color).frame(width: max(pct > 0 ? 6 : 0, g.size.width * CGFloat(pct) / 100))
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
    }

    private func aviso(_ icono: String, _ t: String, _ x: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icono).font(.system(size: 28, weight: .light)).foregroundStyle(Tema.crema)
                .frame(width: 60, height: 60).overlay(Circle().strokeBorder(Tema.crema, lineWidth: 1.2))
            Text(t).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.crema)
            Text(x).font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.75)).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 26)
    }
}
