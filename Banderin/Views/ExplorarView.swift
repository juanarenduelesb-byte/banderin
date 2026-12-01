import SwiftUI

/// Explorar: la lista de torneos, el mapa o el calendario, con un selector flotante abajo
/// (como Airbnb o las apps de mapas).
struct ExplorarView: View {
    enum Modo: String, CaseIterable, Identifiable {
        case lista = "Lista", mapa = "Mapa", calendario = "Calendario", personas = "Personas"
        var id: String { rawValue }
        var icono: String {
            switch self { case .lista: "list.bullet"; case .mapa: "map"; case .calendario: "calendar"; case .personas: "person.2" }
        }
    }

    @EnvironmentObject var nav: Navegacion
    @State private var otro: Modo?

    private var modo: Modo { nav.explorarEnMapa ? .mapa : otro ?? .lista }

    var body: some View {
        ZStack(alignment: .bottom) {
            switch modo {
            case .lista: TorneosView()
            case .mapa: MapaView()
            case .calendario: CalendarioView()
            case .personas: PersonasView()
            }
            HStack(spacing: 2) {
                ForEach(Modo.allCases) { m in
                    Button {
                        withAnimation(.snappy) { nav.explorarEnMapa = m == .mapa; otro = m == .calendario || m == .personas ? m : nil }
                    } label: {
                        Image(systemName: m.icono)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(modo == m ? Tema.tinta : Tema.crema)
                            .frame(width: 46, height: 38)
                            .background(modo == m ? Tema.crema : .clear, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(m.rawValue)
                    .accessibilityAddTraits(modo == m ? .isSelected : [])
                }
            }
            .padding(4)
            .background(Tema.tinta, in: Capsule())
            .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            .padding(.bottom, 14)
            .sensoryFeedback(.selection, trigger: modo)
        }
    }
}

/// Calendario mensual: cuántos torneos hay cada día; al tocar un día salen sus torneos (como #calendario en la web).
struct CalendarioView: View {
    @EnvironmentObject var datos: DataStore
    @State private var mes = Fecha.hoy.prefix(7) + "-01"
    @State private var dia = Fecha.hoy

    private static let semana = ["L", "M", "X", "J", "V", "S", "D"]

    var body: some View {
        NavigationStack {
            let porDia = Dictionary(grouping: datos.torneos.filter { $0.fin >= Fecha.hoy }, by: \.s)
            let maximo = max(1, porDia.values.map(\.count).max() ?? 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Antetitulo(texto: "Calendario")
                        Text("Mes a mes, día a día.").font(Tema.serif(32)).foregroundStyle(Tema.superficie)
                    }
                    .padding(.horizontal, 8)

                    VStack(spacing: 12) {
                        HStack {
                            Button { cambiarMes(-1) } label: { Image(systemName: "chevron.left").frame(width: 40, height: 40) }
                                .disabled(String(mes) <= Fecha.hoy.prefix(7) + "-01").accessibilityLabel("Mes anterior")
                            Spacer()
                            Text(titulo).font(Tema.serif(24)).foregroundStyle(Tema.tinta)
                            Spacer()
                            Button { cambiarMes(1) } label: { Image(systemName: "chevron.right").frame(width: 40, height: 40) }
                                .accessibilityLabel("Mes siguiente")
                        }
                        .font(.system(size: 16, weight: .semibold)).foregroundStyle(Tema.tinta).buttonStyle(.plain)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                            ForEach(Self.semana, id: \.self) { d in
                                Text(d).font(Tema.sans(12, .semibold)).foregroundStyle(Tema.apagado)
                            }
                            ForEach(0..<huecoInicial, id: \.self) { _ in Color.clear.frame(height: 44) }
                            ForEach(diasDelMes, id: \.self) { d in
                                let n = porDia[d]?.count ?? 0, pasado = d < Fecha.hoy
                                Button { withAnimation(.snappy) { dia = d } } label: {
                                    VStack(spacing: 2) {
                                        Text("\(Int(d.suffix(2)) ?? 0)").font(.system(size: 15, weight: d == dia ? .bold : .medium, design: .rounded))
                                        Text(n > 0 ? "\(n)" : " ").font(.system(size: 10, weight: .semibold))
                                    }
                                    .foregroundStyle(d == dia ? Tema.crema : pasado ? Tema.apagado.opacity(0.5) : Tema.tinta)
                                    .frame(maxWidth: .infinity).frame(height: 44)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(d == dia ? Tema.acento : n > 0 ? Tema.acento.opacity(0.08 + 0.32 * Double(n) / Double(maximo)) : .clear)
                                    )
                                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(d == Fecha.hoy && d != dia ? Tema.oro : .clear, lineWidth: 1.5))
                                }
                                .buttonStyle(.plain).disabled(pasado)
                                .accessibilityLabel("\(Fecha.cabecera(d)), \(n) torneo\(n == 1 ? "" : "s")")
                            }
                        }
                    }
                    .padding(16).tarjetaCrema()

                    let lista = (porDia[dia] ?? []).sorted { $0.n < $1.n }
                    VStack(alignment: .leading, spacing: 0) {
                        CabeceraDia(dia: dia, n: lista.count).padding(.horizontal, -16).padding(.top, -14)
                        if lista.isEmpty {
                            Text("Ese día no hay torneos publicados.").font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(18)
                        }
                        ForEach(lista) { t in
                            NavigationLink(value: t) { FilaTorneo(torneo: t) }.buttonStyle(.plain)
                            if t.id != lista.last?.id { Linea() }
                        }
                    }
                    .background(Tema.crema)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    Color.clear.frame(height: 80)
                }
                .padding(16)
            }
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .refreshable { await datos.refrescar() }
        }
    }

    private var fechaMes: Date { Fecha.fecha(String(mes)) ?? Date() }
    private var titulo: String {
        let t = fechaMes.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "es_ES")))
        return t.prefix(1).uppercased() + t.dropFirst()
    }
    private var diasDelMes: [String] {
        let cal = Calendar(identifier: .gregorian), n = cal.range(of: .day, in: .month, for: fechaMes)?.count ?? 30
        return (0..<n).map { Fecha.sumar(dias: $0, a: String(mes)) }
    }
    /// Huecos antes del día 1 (la semana empieza en lunes).
    private var huecoInicial: Int {
        let wd = Calendar(identifier: .gregorian).component(.weekday, from: fechaMes) // 1 = domingo
        return (wd + 5) % 7
    }
    private func cambiarMes(_ d: Int) {
        let cal = Calendar(identifier: .gregorian)
        guard let nuevo = cal.date(byAdding: .month, value: d, to: fechaMes) else { return }
        mes = Fecha.iso.string(from: nuevo).prefix(7) + "-01"
        dia = max(String(mes), Fecha.hoy)
    }
}
