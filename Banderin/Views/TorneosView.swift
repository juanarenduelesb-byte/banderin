import SwiftUI

enum FiltroRapido: String, CaseIterable, Identifiable {
    case abiertas = "Abiertas", finde = "Este finde", cierran = "Cierran pronto", encajan = "Para mí"
    var id: String { rawValue }
}

struct TorneosView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @State private var busqueda = ""
    @State private var comunidad = ""
    @State private var categoria = ""
    @State private var rapidos: Set<FiltroRapido> = []
    @State private var dias: [(String, [Torneo])] = []
    @State private var total = 0
    @State private var ruta = NavigationPath()
    @State private var limiteDias = 7
    @EnvironmentObject var nav: Navegacion

    private var comunidades: [String] { Array(Set(datos.torneos.compactMap(\.ccaa))).sorted() }
    private var categorias: [String] { Array(Set(datos.torneos.compactMap(\.cat))).sorted() }

    /// Filtra y agrupa por día solo cuando cambia algo (no en cada dibujado).
    private func recalcular() {
        let hoy = Fecha.hoy
        let q = busqueda.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        let (sab, dom) = Self.finDeSemana()
        let lista = datos.torneos.filter { t in
            guard t.fin >= hoy else { return false }
            if !comunidad.isEmpty && t.ccaa != comunidad { return false }
            if !categoria.isEmpty && t.cat != categoria { return false }
            if rapidos.contains(.abiertas) && !t.estado(hoy: hoy).estaAbierta { return false }
            if rapidos.contains(.cierran) && !t.cierraPronto { return false }
            if rapidos.contains(.finde) && !(t.s <= dom && t.fin >= sab) { return false }
            if rapidos.contains(.encajan) && perfil.encaja(t)?.ok != true { return false }
            if !q.isEmpty {
                let texto = [t.n, t.club, t.city, t.prov].compactMap { $0 }.joined(separator: " ")
                    .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
                if !texto.contains(q) { return false }
            }
            return true
        }
        // Los que ya han empezado se muestran en «hoy», como en la web.
        let grupos = Dictionary(grouping: lista) { max($0.s, hoy) }
        dias = grupos.keys.sorted().map { ($0, grupos[$0]!.sorted { $0.n < $1.n }) }
        total = lista.count
    }

    /// Filtro con el que se llega desde Inicio («Ver todos»).
    private func aplicarNav() {
        guard !nav.filtroExplorar.isEmpty else { return }
        rapidos = nav.filtroExplorar
        nav.filtroExplorar = []
    }

    static func finDeSemana() -> (String, String) {
        let dia = Calendar(identifier: .gregorian).component(.weekday, from: Date()) // 1 = domingo
        let hoy = Fecha.hoy
        let sab = dia == 1 ? Fecha.sumar(dias: -1, a: hoy) : Fecha.sumar(dias: 7 - dia, a: hoy)
        return (sab, Fecha.sumar(dias: 1, a: sab))
    }

    var body: some View {
        NavigationStack(path: $ruta) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    cabecera
                    if let error = datos.error {
                        Label(error, systemImage: "wifi.exclamationmark")
                            .font(Tema.sans(13)).foregroundStyle(Tema.arena)
                            .padding(.horizontal, 24).padding(.bottom, 12)
                    }
                    if datos.torneos.isEmpty && datos.cargando {
                        ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(40)
                    } else if dias.isEmpty && !datos.torneos.isEmpty {
                        Text("Ningún torneo con estos filtros.")
                            .font(Tema.sans(16)).foregroundStyle(Tema.apagado)
                            .frame(maxWidth: .infinity).padding(40)
                            .tarjetaCrema().padding(.horizontal, 16)
                    }
                    ForEach(dias.prefix(limiteDias), id: \.0) { dia, torneos in
                        Section {
                            ForEach(torneos) { t in
                                Button { ruta.append(t) } label: { FilaTorneo(torneo: t) }
                                    .buttonStyle(FilaEstilo())
                                Rectangle().fill(Tema.linea).frame(height: 0.5).padding(.leading, 56)
                                    .background(Tema.crema).padding(.horizontal, 16)
                            }
                        } header: {
                            CabeceraDia(dia: dia, n: torneos.count)
                        }
                    }
                    if dias.count > limiteDias {
                        let siguientes = dias.dropFirst(limiteDias).prefix(7)
                        Button { withAnimation { limiteDias += 7 } } label: {
                            Text("Ver los \(siguientes.count) días siguientes · \(siguientes.reduce(0) { $0 + $1.1.count }) torneos")
                                .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                                .frame(maxWidth: .infinity).padding(.vertical, 15)
                                .overlay(Capsule().strokeBorder(Tema.crema.opacity(0.35)))
                        }
                        .buttonStyle(.plain).padding(.horizontal, 16).padding(.top, 18)
                    }
                    Color.clear.frame(height: 90)
                }
            }
            .fondoWeb()
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .searchable(text: $busqueda, prompt: "Torneo, club o ciudad")
            .refreshable { await datos.refrescar() }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { aplicarNav(); recalcular() }
            .onChange(of: nav.filtroExplorar) { _, _ in aplicarNav() }
            .onChange(of: datos.torneos) { _, _ in recalcular() }
            .onChange(of: busqueda) { _, _ in recalcular() }
            .onChange(of: comunidad) { _, _ in recalcular() }
            .onChange(of: categoria) { _, _ in recalcular() }
            .onChange(of: rapidos) { _, _ in limiteDias = 7; recalcular() }
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Explorar torneos").font(Tema.serif(32)).foregroundStyle(Tema.superficie)
            Text("\(total) torneo\(total == 1 ? "" : "s")" + (comunidad.isEmpty ? " en toda España" : " en \(comunidad)") +
                 (datos.actualizado.map { ", revisados el \(Fecha.corta($0))" } ?? "") + ".")
                .font(Tema.sans(15)).foregroundStyle(Tema.superficie.opacity(0.75))
            pastillas
            .padding(.horizontal, -24)
        }
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 18)
    }

    private var pastillas: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(FiltroRapido.allCases) { f in
                    if f != .encajan || perfil.tienePerfil {
                        Pastilla(titulo: f.rawValue, activa: rapidos.contains(f)) {
                            if rapidos.contains(f) { rapidos.remove(f) } else { rapidos.insert(f) }
                        }
                    }
                }
                menuComunidad
                menuCategoria
            }
            .padding(.horizontal, 24)
        }
    }

    private var menuComunidad: some View {
        Menu {
            Picker("Comunidad", selection: $comunidad) {
                Text("Toda España").tag("")
                ForEach(comunidades, id: \.self) { Text($0).tag($0) }
            }
        } label: {
            Pastilla(titulo: comunidad.isEmpty ? "Comunidad" : comunidad, activa: !comunidad.isEmpty) {}.allowsHitTesting(false)
        }
    }

    private var menuCategoria: some View {
        Menu {
            Picker("Categoría", selection: $categoria) {
                Text("Todas las categorías").tag("")
                ForEach(categorias, id: \.self) { Text($0).tag($0) }
            }
        } label: {
            Pastilla(titulo: categoria.isEmpty ? "Categoría" : categoria, activa: !categoria.isEmpty) {}.allowsHitTesting(false)
        }
    }

    private var menuFiltros: some View {
        Menu {
            Picker("Comunidad", selection: $comunidad) {
                Text("Toda España").tag("")
                ForEach(comunidades, id: \.self) { Text($0).tag($0) }
            }
            Picker("Categoría", selection: $categoria) {
                Text("Todas las categorías").tag("")
                ForEach(categorias, id: \.self) { Text($0).tag($0) }
            }
        } label: {
            Image(systemName: comunidad.isEmpty && categoria.isEmpty
                  ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                .foregroundStyle(Tema.crema)
        }
        .accessibilityLabel("Filtros")
    }
}

/// Cabecera fija de cada día: «Domingo, 15 de noviembre · 85 torneos · HOY».
struct CabeceraDia: View {
    let dia: String
    let n: Int
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(Fecha.cabecera(dia)).font(Tema.sans(15, .bold)).foregroundStyle(Tema.tinta)
            Text("\(n) torneo\(n == 1 ? "" : "s")").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
            Spacer()
            if let marca = marca { Text(marca).font(Tema.sans(12, .semibold)).tracking(1.2).foregroundStyle(Tema.oro) }
        }
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(Tema.crema)
        .overlay(alignment: .bottom) { Rectangle().fill(Tema.linea).frame(height: 0.5) }
        .padding(.horizontal, 16)
        .padding(.top, 14)
    }

    private var marca: String? {
        if dia == Fecha.hoy { return "HOY" }
        if dia == Fecha.sumar(dias: 1, a: Fecha.hoy) { return "MAÑANA" }
        let (s, d) = TorneosView.finDeSemana()
        return dia == s || dia == d ? "FINDE" : nil
    }
}

struct FilaEstilo: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Tema.tinte : Tema.crema)
            .padding(.horizontal, 16)
    }
}

struct FilaTorneo: View {
    @EnvironmentObject var perfil: PerfilStore
    let torneo: Torneo

    var body: some View {
        let est = torneo.estado()
        HStack(alignment: .center, spacing: 14) {
            Banderin(color: color(est)).padding(.top, 2)
            VStack(alignment: .leading, spacing: 3) {
                Text(torneo.n).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                Text([torneo.nombreClub, torneo.city ?? torneo.provincia].joined(separator: " · "))
                    .font(Tema.sans(14)).foregroundStyle(Tema.apagado).lineLimit(1)
                if torneo.esGolfDirecto { FuenteGD() }
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 3) {
                Text(est.corto).font(Tema.sans(14, .semibold)).foregroundStyle(color(est)).lineLimit(1)
                if perfil.estaGuardado(torneo) {
                    Image(systemName: "star.fill").font(.caption2).foregroundStyle(Tema.oro)
                } else if let p = torneo.precioVisible {
                    Text(DetalleTorneoView.euros(p)).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                }
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func color(_ e: EstadoInscripcion) -> Color {
        switch e {
        case .cerrada: return Tema.critico
        case .abierta, .abiertaHasta: return torneo.cierraPronto ? Tema.aviso : Tema.acento
        case .abreEl: return Tema.oro
        default: return Tema.apagado
        }
    }
}

struct Etiqueta: View {
    let texto: String
    let color: Color
    var body: some View {
        Text(texto).font(Tema.sans(13, .semibold)).lineLimit(1)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .foregroundStyle(color)
            .background(color.opacity(0.1), in: Capsule())
    }
}


/// Etiqueta «golfdirecto.com» que pide Golf Directo en cada torneo suyo (lista, tarjetas y ficha).
struct FuenteGD: View {
    var body: some View {
        Text("golfdirecto.com").font(Tema.sans(12, .bold)).foregroundStyle(Tema.tinta)
            .padding(.horizontal, 9).padding(.vertical, 2)
            .background(Tema.tinte, in: Capsule())
            .overlay(Capsule().strokeBorder(Tema.linea))
            .accessibilityLabel("Fuente: golfdirecto.com")
    }
}
