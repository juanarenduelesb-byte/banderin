import SwiftUI

enum FiltroRapido: String, CaseIterable, Identifiable {
    case abiertas = "Abiertas", finde = "Este finde", cierran = "Cierran pronto", encajan = "Para mí"
    var id: String { rawValue }
}

struct TorneosView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var nav: Navegacion
    @State private var busqueda = ""
    @State private var f = FiltrosTorneos()
    @State private var diaElegido: String?
    @State private var dias: [(String, [Torneo])] = []
    @State private var tira: [(String, Int)] = []
    @State private var total = 0
    @State private var ruta = NavigationPath()
    @State private var limiteDias = 7
    @State private var verFiltros = false

    /// Filtra y agrupa por día solo cuando cambia algo (no en cada dibujado).
    private func recalcular() {
        let lista = f.aplicar(datos.torneos, busqueda: busqueda, perfil: perfil)
        let hoy = Fecha.hoy
        // Los que ya han empezado se muestran en «hoy», como en la web.
        let grupos = Dictionary(grouping: lista) { max($0.s, hoy) }
        let todos = grupos.keys.sorted().map { ($0, grupos[$0]!.sorted { orden($0, $1) }) }
        tira = todos.prefix(21).map { ($0.0, $0.1.count) }
        dias = diaElegido.map { d in todos.filter { $0.0 == d } } ?? todos
        total = lista.count
    }

    /// Primero lo que tiene inscripción abierta, después lo demás; dentro, por nombre.
    private func orden(_ a: Torneo, _ b: Torneo) -> Bool {
        let pa = a.estado().estaAbierta ? 0 : 1, pb = b.estado().estaAbierta ? 0 : 1
        return pa != pb ? pa < pb : a.n < b.n
    }

    /// Filtro con el que se llega desde Inicio («Ver todos»).
    private func aplicarNav() {
        guard !nav.filtroExplorar.isEmpty else { return }
        f.rapidos = nav.filtroExplorar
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
                LazyVStack(alignment: .leading, spacing: 10, pinnedViews: [.sectionHeaders]) {
                    Section {
                        if let error = datos.error {
                            Label(error, systemImage: "wifi.exclamationmark").font(Tema.sans(13)).foregroundStyle(Tema.arena).padding(.horizontal, 16)
                        }
                        if datos.torneos.isEmpty && datos.cargando {
                            ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(40)
                        } else if dias.isEmpty && !datos.torneos.isEmpty {
                            VStack(spacing: 10) {
                                Text("Ningún torneo con estos filtros.").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                Button("Quitar filtros") { f = FiltrosTorneos(); busqueda = ""; diaElegido = nil }
                                    .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                            }
                            .frame(maxWidth: .infinity).padding(30).tarjetaCrema().padding(.horizontal, 16)
                        }
                        ForEach(dias.prefix(limiteDias), id: \.0) { dia, torneos in
                            TituloDia(dia: dia, n: torneos.count).padding(.horizontal, 20).padding(.top, 8)
                            ForEach(torneos) { t in
                                Button { ruta.append(t) } label: { TarjetaLista(torneo: t) }
                                    .buttonStyle(Pulsable())
                                    .padding(.horizontal, 16)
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
                            .buttonStyle(.plain).padding(.horizontal, 16).padding(.top, 8)
                        }
                        Color.clear.frame(height: 90)
                    } header: {
                        barra
                    }
                }
            }
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .refreshable { await datos.refrescar() }
            .sheet(isPresented: $verFiltros) {
                HojaFiltros(f: $f, comunidades: Array(Set(datos.torneos.compactMap(\.ccaa))).filter { $0 != "Por confirmar" }.sorted(),
                            categorias: Array(Set(datos.torneos.compactMap(\.cat))).sorted(),
                            contar: { f.aplicar(datos.torneos, busqueda: busqueda, perfil: perfil).count })
                    .presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
            }
            .onAppear { aplicarNav(); recalcular() }
            .onChange(of: nav.filtroExplorar) { _, _ in aplicarNav() }
            .onChange(of: datos.torneos) { _, _ in recalcular() }
            .onChange(of: busqueda) { _, _ in recalcular() }
            .onChange(of: diaElegido) { _, _ in limiteDias = 7; recalcular() }
            .onChange(of: f) { _, _ in limiteDias = 7; recalcular() }
        }
    }

    /// Barra fija arriba: buscador, botón de filtros y tira de días.
    private var barra: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Tema.apagado)
                    TextField("", text: $busqueda, prompt: Text("Torneo, club o ciudad").foregroundStyle(Tema.apagado))
                        .font(Tema.sans(16)).foregroundStyle(Tema.tinta).autocorrectionDisabled().submitLabel(.search)
                    if !busqueda.isEmpty {
                        Button { busqueda = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Tema.apagado) }
                            .accessibilityLabel("Borrar búsqueda")
                    }
                }
                .padding(.horizontal, 14).frame(height: 46)
                .background(Tema.crema, in: Capsule())
                Button { verFiltros = true } label: {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 17, weight: .semibold)).foregroundStyle(Tema.tinta)
                        .frame(width: 46, height: 46).background(Tema.crema, in: Circle())
                        .overlay(alignment: .topTrailing) {
                            if f.activos > 0 {
                                Text("\(f.activos)").font(.system(size: 11, weight: .bold)).foregroundStyle(Tema.crema)
                                    .frame(width: 18, height: 18).background(Tema.acento, in: Circle()).offset(x: 2, y: -2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(f.activos > 0 ? "Filtros, \(f.activos) activos" : "Filtros")
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ChipDia(arriba: "TODOS", abajo: "\(total)", activo: diaElegido == nil) { diaElegido = nil }
                    ForEach(tira, id: \.0) { d, n in
                        ChipDia(arriba: etiquetaCorta(d), abajo: "\(Int(d.suffix(2)) ?? 0)", nota: "\(n)", activo: diaElegido == d) {
                            diaElegido = diaElegido == d ? nil : d
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.top, 8).padding(.bottom, 10)
        .background(Tema.fondo.opacity(0.96))
    }

    private func etiquetaCorta(_ d: String) -> String {
        if d == Fecha.hoy { return "HOY" }
        guard let x = Fecha.fecha(d) else { return "" }
        return x.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "es_ES"))).replacingOccurrences(of: ".", with: "").uppercased()
    }
}

/// Todos los filtros de la lista en un solo valor (para la hoja y el contador).
struct FiltrosTorneos: Equatable {
    var rapidos: Set<FiltroRapido> = []
    var comunidad = ""
    var categoria = ""
    var conCerradas = false

    var activos: Int { rapidos.count + (comunidad.isEmpty ? 0 : 1) + (categoria.isEmpty ? 0 : 1) + (conCerradas ? 1 : 0) }

    @MainActor func aplicar(_ torneos: [Torneo], busqueda: String, perfil: PerfilStore) -> [Torneo] {
        let hoy = Fecha.hoy
        let q = busqueda.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        let (sab, dom) = TorneosView.finDeSemana()
        return torneos.filter { t in
            guard t.fin >= hoy else { return false }
            let e = t.estado(hoy: hoy)
            if !conCerradas, e.esCerrada { return false }
            if !comunidad.isEmpty && t.ccaa != comunidad { return false }
            if !categoria.isEmpty && t.cat != categoria { return false }
            if rapidos.contains(.abiertas) && !e.estaAbierta { return false }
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
    }
}

/// Hoja de filtros que sube desde abajo, con «Ver N torneos» (como Airbnb).
private struct HojaFiltros: View {
    @EnvironmentObject var perfil: PerfilStore
    @Environment(\.dismiss) private var cerrar
    @Binding var f: FiltrosTorneos
    let comunidades: [String]
    let categorias: [String]
    let contar: () -> Int

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    grupo("Cuándo e inscripción") {
                        FlujoPastillas {
                            ForEach(FiltroRapido.allCases) { r in
                                if r != .encajan || perfil.tienePerfil {
                                    PastillaClara(titulo: r.rawValue, activa: f.rapidos.contains(r)) {
                                        if f.rapidos.contains(r) { f.rapidos.remove(r) } else { f.rapidos.insert(r) }
                                    }
                                }
                            }
                        }
                        Toggle("Mostrar también los cerrados", isOn: $f.conCerradas).font(Tema.sans(15)).tint(Tema.acento)
                    }
                    grupo("Comunidad") {
                        FlujoPastillas {
                            PastillaClara(titulo: "Toda España", activa: f.comunidad.isEmpty) { f.comunidad = "" }
                            ForEach(comunidades, id: \.self) { c in PastillaClara(titulo: c, activa: f.comunidad == c) { f.comunidad = c } }
                        }
                    }
                    grupo("Categoría") {
                        FlujoPastillas {
                            PastillaClara(titulo: "Todas", activa: f.categoria.isEmpty) { f.categoria = "" }
                            ForEach(categorias, id: \.self) { c in PastillaClara(titulo: c, activa: f.categoria == c) { f.categoria = c } }
                        }
                    }
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Button("Quitar todo") { f = FiltrosTorneos() }.font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).underline()
                    Spacer()
                    Button { cerrar() } label: {
                        Text("Ver \(contar()) torneos").font(Tema.sans(16, .bold)).foregroundStyle(Tema.crema)
                            .padding(.horizontal, 22).padding(.vertical, 14).background(Tema.acento, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(Tema.crema.shadow(.drop(color: .black.opacity(0.08), radius: 6, y: -2)))
            }
            .background(Tema.crema)
            .navigationTitle("Filtros").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { cerrar() } label: { Image(systemName: "xmark") }.tint(Tema.tinta).accessibilityLabel("Cerrar") } }
        }
        .preferredColorScheme(.light)
    }

    private func grupo<C: View>(_ t: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(t).font(Tema.sans(18, .bold)).foregroundStyle(Tema.tinta)
            c()
        }
    }
}

private struct PastillaClara: View {
    let titulo: String, activa: Bool
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            Text(titulo).font(Tema.sans(14, .medium)).foregroundStyle(activa ? Tema.crema : Tema.tinta)
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(activa ? Tema.tinta : Tema.crema, in: Capsule())
                .overlay(Capsule().strokeBorder(activa ? .clear : Tema.linea))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(activa ? .isSelected : [])
    }
}

/// Coloca las pastillas en filas que saltan de línea.
private struct FlujoPastillas: Layout {
    var espacio: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ancho = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, fila: CGFloat = 0
        for v in subviews {
            let t = v.sizeThatFits(.unspecified)
            if x + t.width > ancho, x > 0 { x = 0; y += fila + espacio; fila = 0 }
            x += t.width + espacio; fila = max(fila, t.height)
        }
        return CGSize(width: ancho, height: y + fila)
    }
    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = b.minX, y = b.minY, fila: CGFloat = 0
        for v in subviews {
            let t = v.sizeThatFits(.unspecified)
            if x + t.width > b.maxX, x > b.minX { x = b.minX; y += fila + espacio; fila = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(t))
            x += t.width + espacio; fila = max(fila, t.height)
        }
    }
}

/// Día de la tira de arriba: «MIÉ / 2 / 25 torneos».
private struct ChipDia: View {
    let arriba: String, abajo: String
    var nota: String?
    let activo: Bool
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            VStack(spacing: 1) {
                Text(arriba).font(Tema.sans(10, .bold)).tracking(0.8)
                Text(abajo).font(.system(size: 17, weight: .bold, design: .rounded))
                Text(nota ?? " ").font(Tema.sans(10, .semibold)).opacity(0.75)
            }
            .foregroundStyle(activo ? Tema.tinta : Tema.crema)
            .frame(width: arriba == "TODOS" ? 58 : 46).padding(.vertical, 7)
            .background(activo ? Tema.crema : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(arriba == "TODOS" ? "Todos los días, \(abajo) torneos" : "\(arriba) \(abajo), \(nota ?? "") torneos")
        .accessibilityAddTraits(activo ? .isSelected : [])
    }
}

/// Título de cada día en la lista: «Hoy · martes 1 de diciembre — 37».
private struct TituloDia: View {
    let dia: String, n: Int
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(Fecha.cabecera(dia)).font(Tema.serif(22)).foregroundStyle(Tema.superficie)
            if dia == Fecha.hoy { Text("HOY").font(Tema.sans(11, .bold)).tracking(1).foregroundStyle(Tema.oroClaro) }
            Spacer()
            Text("\(n) torneo\(n == 1 ? "" : "s")").font(Tema.sans(13)).foregroundStyle(Tema.superficie.opacity(0.7))
        }
    }
}

struct Pulsable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.98 : 1).animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

/// Tarjeta de la lista: nombre entero, sitio, estado como etiqueta y estrella para guardar.
struct TarjetaLista: View {
    @EnvironmentObject var perfil: PerfilStore
    let torneo: Torneo

    var body: some View {
        let est = torneo.estado(), color = colorEstado(est, torneo), guardado = perfil.estaGuardado(torneo)
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 4).padding(.vertical, 2)
            VStack(alignment: .leading, spacing: 6) {
                Text(torneo.n).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(2).multilineTextAlignment(.leading)
                Label {
                    Text([torneo.nombreClub, torneo.city ?? torneo.provincia].joined(separator: " · ")).lineLimit(1)
                } icon: { Image(systemName: "mappin").font(.system(size: 11)) }
                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                HStack(spacing: 6) {
                    Text(est.corto).font(Tema.sans(12, .bold)).foregroundStyle(color).lineLimit(1).fixedSize()
                        .padding(.horizontal, 8).padding(.vertical, 3).background(color.opacity(0.12), in: Capsule())
                    if let c = torneo.cat { Text(c).font(Tema.sans(12)).foregroundStyle(Tema.apagado).lineLimit(1) }
                    if torneo.esGolfDirecto { FuenteGD() }
                    Spacer(minLength: 0)
                    if let p = torneo.precioVisible, p > 0 { Text(DetalleTorneoView.euros(p)).font(Tema.sans(14, .bold)).foregroundStyle(Tema.tinta) }
                }
            }
            Button { withAnimation(.snappy) { perfil.alternarGuardado(torneo) } } label: {
                Image(systemName: guardado ? "star.fill" : "star").font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(guardado ? Tema.oro : Tema.apagado).frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .sensoryFeedback(.selection, trigger: guardado)
            .accessibilityLabel(guardado ? "Quitar de favoritos" : "Guardar en favoritos")
        }
        .padding(.leading, 12).padding(.trailing, 6).padding(.vertical, 12)
        .background(Tema.crema, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 18))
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
        Text("golfdirecto.com").font(Tema.sans(12, .bold)).foregroundStyle(Tema.tinta).lineLimit(1).fixedSize()
            .padding(.horizontal, 9).padding(.vertical, 2)
            .background(Tema.tinte, in: Capsule())
            .overlay(Capsule().strokeBorder(Tema.linea))
            .accessibilityLabel("Fuente: golfdirecto.com")
    }
}
