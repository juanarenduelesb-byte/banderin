import SwiftUI
import MapKit

// MARK: - Mapa

struct MapaView: View {
    enum Plazo: String, CaseIterable, Identifiable {
        case mes = "30 días", trimestre = "3 meses", todo = "Todo"
        var id: String { rawValue }
        var dias: Int? { self == .mes ? 30 : self == .trimestre ? 90 : nil }
    }

    @EnvironmentObject var datos: DataStore
    @State private var seleccion: Torneo?
    @State private var plazo: Plazo = .mes
    @State private var soloAbiertas = false
    @State private var ubicacion = CLLocationManager()
    @State private var posicion: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.6, longitude: -3.7),
        span: MKCoordinateSpan(latitudeDelta: 11, longitudeDelta: 12)))

    private var visibles: [Torneo] {
        let hoy = Fecha.hoy
        let limite = plazo.dias.map { Fecha.sumar(dias: $0, a: hoy) } ?? "9999"
        return datos.torneos.filter { $0.fin >= hoy && $0.s <= limite && $0.coordenada != nil && (!soloAbiertas || $0.estado().estaAbierta) }
    }

    var body: some View {
        NavigationStack {
            let lista = visibles
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Antetitulo(texto: "Mapa de torneos")
                    Text("El golf de España, campo a campo.").font(Tema.serif(28)).foregroundStyle(Tema.superficie)
                }
                .padding(.horizontal, 24)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Plazo.allCases) { p in
                            Pastilla(titulo: p.rawValue, activa: plazo == p) { plazo = p }
                        }
                        Pastilla(titulo: "Solo abiertas", activa: soloAbiertas) { soloAbiertas.toggle() }
                    }
                    .padding(.horizontal, 24)
                }

                Map(position: $posicion, selection: $seleccion) {
                    ForEach(lista) { t in
                        Annotation(t.n, coordinate: t.coordenada!, anchor: .center) {
                            Circle()
                                .fill(t.estado().estaAbierta ? Tema.acento : Tema.fondoOscuro)
                                .frame(width: 12, height: 12)
                                .overlay(Circle().strokeBorder(Tema.crema, lineWidth: 1.5))
                        }
                        .annotationTitles(.hidden)
                        .tag(t)
                    }
                    UserAnnotation()
                }
                .mapStyle(.standard(emphasis: .muted, pointsOfInterest: .excludingAll))
                .mapControls { MapUserLocationButton(); MapCompass() }
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    Text("\(lista.count) torneos")
                        .font(Tema.sans(13, .semibold)).foregroundStyle(Tema.tinta)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Tema.crema, in: Capsule())
                        .padding(14)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
            .padding(.top, 8)
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { ubicacion.requestWhenInUseAuthorization() }
            .sheet(item: $seleccion) { t in
                NavigationStack { DetalleTorneoView(torneo: t) }
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

struct Separador: View {
    var body: some View {
        Rectangle().fill(Tema.linea).frame(height: 0.5).padding(.leading, 48)
            .background(Tema.crema).padding(.horizontal, 16)
    }
}

// MARK: - Siguiendo

struct SiguiendoView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore

    var body: some View {
        Group {
            let hoy = Fecha.hoy
            let futuros = datos.torneos.filter { $0.fin >= hoy }
            let guardados = futuros.filter(perfil.estaGuardado)
            let seguidos = futuros.filter(perfil.sigue)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        Antetitulo(texto: "Lo tuyo")
                        Text("Lo que sigues y guardas.").font(Tema.serif(30)).foregroundStyle(Tema.superficie)
                    }
                    .padding(.horizontal, 8).padding(.top, 8)

                    if !guardados.isEmpty {
                        Panel(titulo: "Guardados") {
                            ForEach(guardados) { t in
                                NavigationLink(value: t) { FilaTorneo(torneo: t) }.buttonStyle(.plain)
                                if t.id != guardados.last?.id { Linea() }
                            }
                        }
                    }

                    Panel(titulo: "De lo que sigues") {
                        if seguidos.isEmpty {
                            Text("Sigue un club desde la ficha de un torneo, o una provincia aquí abajo, y sus torneos aparecerán aquí.")
                                .font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(18)
                        }
                        ForEach(seguidos.prefix(60)) { t in
                            NavigationLink(value: t) { FilaTorneo(torneo: t) }.buttonStyle(.plain)
                            if t.id != seguidos.prefix(60).last?.id { Linea() }
                        }
                    }

                    Panel(titulo: "Clubes y provincias") {
                        ForEach(perfil.clubs, id: \.self) { c in
                            FilaSeguida(nombre: c, tipo: "Club", icono: "flag") { perfil.alternarClub(c) }
                            Linea()
                        }
                        ForEach(perfil.provincias, id: \.self) { p in
                            FilaSeguida(nombre: p, tipo: "Provincia", icono: "map") { perfil.alternarProvincia(p) }
                            Linea()
                        }
                        Menu {
                            ForEach(Array(Set(datos.torneos.map(\.provincia))).sorted(), id: \.self) { p in
                                Button(p) { perfil.alternarProvincia(p) }
                            }
                        } label: {
                            Label("Seguir una provincia", systemImage: "plus")
                                .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(18)
                        }
                    }
                }
                .padding(16)
            }
            .fondoWeb()
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// Panel crema con antetítulo, como los bloques de la web.
struct Panel<C: View>: View {
    let titulo: String
    @ViewBuilder let contenido: C
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Antetitulo(texto: titulo, sobreVerde: false)
                .padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 6)
            contenido
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarjetaCrema()
    }
}

struct Linea: View {
    var body: some View { Rectangle().fill(Tema.linea).frame(height: 0.5).padding(.leading, 18) }
}

private struct FilaSeguida: View {
    let nombre: String, tipo: String, icono: String
    let quitar: () -> Void
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icono).foregroundStyle(Tema.acento).frame(width: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                Text(tipo).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
            }
            Spacer()
            Button(action: quitar) {
                Image(systemName: "xmark").font(.system(size: 13, weight: .semibold)).foregroundStyle(Tema.apagado)
                    .frame(width: 32, height: 32).background(Tema.tinte, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dejar de seguir \(nombre)")
        }
        .padding(.horizontal, 18).padding(.vertical, 12)
    }
}

// MARK: - Perfil

struct DatosGolfistaView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var cuenta: CuentaStore
    @Environment(\.openURL) private var abrir
    @State private var confirmarBorrado = false
    @State private var sexo: PerfilStore.Sexo = .ninguno
    @State private var nacimiento: Int?
    @State private var handicap: Double?
    @State private var federacion: String?
    @State private var socio: [String] = []
    @State private var nuevoClub = ""
    @State private var guardadoOK = false

    private var cambiado: Bool {
        sexo != perfil.sexo || nacimiento != perfil.nacimiento || handicap != perfil.handicap || federacion != perfil.federacion || socio != perfil.clubsSocio
    }

    var body: some View {
        Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        Antetitulo(texto: "Perfil de golfista")
                        Text("Tu perfil de golfista.").font(Tema.serif(30)).foregroundStyle(Tema.superficie)
                        Text(cuenta.usuario == nil
                             ? "Sirve para marcar los torneos que encajan contigo. Entra con tu cuenta de banderin.es para tenerlo igual en la web y en el teléfono."
                             : "Sirve para marcar los torneos que encajan contigo. Se guarda en tu cuenta: lo verás igual en banderin.es.")
                            .font(Tema.sans(15)).foregroundStyle(Tema.superficie.opacity(0.75))
                    }
                    .padding(.horizontal, 8).padding(.top, 8)

                    Panel(titulo: "Datos") {
                        FilaAjuste(titulo: "Juego en") {
                            Picker("Juego en", selection: $sexo) {
                                ForEach(PerfilStore.Sexo.allCases) { Text($0.nombre).tag($0) }
                            }
                        }
                        Linea()
                        FilaAjuste(titulo: "Año de nacimiento") {
                            Picker("Año de nacimiento", selection: $nacimiento) {
                                Text("Sin indicar").tag(Int?.none)
                                ForEach((1930...Calendar.current.component(.year, from: Date()) - 4).reversed(), id: \.self) {
                                    Text(String($0)).tag(Int?.some($0))
                                }
                            }
                        }
                        Linea()
                        FilaAjuste(titulo: "Hándicap") {
                            TextField("Hándicap", value: $handicap, format: .number.precision(.fractionLength(0...1)), prompt: Text("Sin indicar").foregroundStyle(Tema.apagado))
                                .keyboardType(.numbersAndPunctuation).multilineTextAlignment(.trailing)
                                .font(Tema.sans(16, .medium)).foregroundStyle(Tema.acento)
                                .frame(maxWidth: 120)
                        }
                        Linea()
                        FilaAjuste(titulo: "Federado en") {
                            Picker("Federado en", selection: $federacion) {
                                Text("Sin indicar").tag(String?.none)
                                ForEach(PerfilStore.federaciones, id: \.self) { Text($0).tag(String?.some($0)) }
                            }
                        }
                        Linea()
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Socio de").font(Tema.sans(16)).foregroundStyle(Tema.tinta)
                            Text("Para ver como tuyos los torneos solo para socios.").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                            ForEach(socio, id: \.self) { c in
                                HStack {
                                    Text(c).font(Tema.sans(15, .medium)).foregroundStyle(Tema.tinta)
                                    Spacer()
                                    Button { socio.removeAll { $0 == c } } label: {
                                        Image(systemName: "xmark").font(.system(size: 12, weight: .semibold)).foregroundStyle(Tema.apagado)
                                            .frame(width: 30, height: 30).background(Tema.tinte, in: Circle())
                                    }
                                    .buttonStyle(.plain).accessibilityLabel("Quitar \(c)")
                                }
                            }
                            HStack {
                                TextField("Añadir club", text: $nuevoClub, prompt: Text("Añadir club").foregroundStyle(Tema.apagado))
                                    .font(Tema.sans(15)).foregroundStyle(Tema.tinta)
                                    .submitLabel(.done).onSubmit(anadirClub)
                                if !nuevoClub.isEmpty {
                                    Button("Añadir", action: anadirClub).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                                }
                            }
                            .padding(12).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            let sugerencias = sugerenciasClub
                            if !sugerencias.isEmpty {
                                ForEach(sugerencias, id: \.self) { c in
                                    Button { nuevoClub = c; anadirClub() } label: {
                                        Label(c, systemImage: "plus").font(Tema.sans(14)).foregroundStyle(Tema.acento)
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(18)
                        Button(action: guardar) {
                            Text(guardadoOK && !cambiado ? "Perfil guardado" : "Guardar perfil")
                                .font(Tema.sans(16, .semibold)).foregroundStyle(cambiado ? Tema.crema : Tema.apagado)
                                .frame(maxWidth: .infinity).padding(.vertical, 14)
                                .background(cambiado ? Tema.acento : Tema.tinte, in: Capsule())
                        }
                        .buttonStyle(.plain).disabled(!cambiado)
                        .padding(.horizontal, 18).padding(.bottom, 18)
                    }

                    Panel(titulo: "De dónde salen los torneos") {
                        ForEach(datos.fuentes) { f in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(f.nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                    Spacer()
                                    if let n = f.n { Text("\(n)").font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento) }
                                }
                                if let d = f.desc { Text(d).font(Tema.sans(13)).foregroundStyle(Tema.apagado) }
                            }
                            .padding(.horizontal, 18).padding(.vertical, 12)
                            if f.id != datos.fuentes.last?.id { Linea() }
                        }
                    }

                    Panel(titulo: "Banderín") {
                        Enlace(titulo: "Abrir banderin.es") { abrir(DataStore.base) }
                        Linea()
                        Enlace(titulo: "Aviso legal") { abrir(URL(string: "https://banderin.es/#aviso-legal")!) }
                        Linea()
                        Enlace(titulo: "Privacidad") { abrir(URL(string: "https://banderin.es/#privacidad")!) }
                        if cuenta.usuario == nil {
                            Linea()
                            Button { confirmarBorrado = true } label: {
                                Text("Borrar mis datos de este teléfono").font(Tema.sans(16, .medium)).foregroundStyle(Tema.critico)
                                    .frame(maxWidth: .infinity, alignment: .leading).padding(18)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .fondoWeb()
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: cargar)
            .onChange(of: perfil.revision) { _, _ in cargar() }
            .refreshable { await cuenta.sincronizar() }
            .confirmationDialog("Se borrarán tu perfil, lo que sigues y tus guardados.", isPresented: $confirmarBorrado, titleVisibility: .visible) {
                Button("Borrar", role: .destructive) { perfil.borrarTodo() }
            }
        }
    }

    private var sugerenciasClub: [String] {
        let q = nuevoClub.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        guard q.count >= 2 else { return [] }
        let todos = Set(datos.torneos.compactMap(\.club) + datos.pasados.compactMap(\.club))
        return todos.filter { !socio.contains($0) && $0.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(q) }
            .sorted().prefix(4).map { $0 }
    }

    private func cargar() {
        sexo = perfil.sexo; nacimiento = perfil.nacimiento; handicap = perfil.handicap
        federacion = perfil.federacion; socio = perfil.clubsSocio
    }

    private func anadirClub() {
        let v = nuevoClub.trimmingCharacters(in: .whitespaces)
        guard !v.isEmpty else { return }
        let n = { (x: String) in x.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current) }
        let m = Set(datos.torneos.compactMap(\.club)).first { n($0) == n(v) } ?? v
        if !socio.contains(m) { socio.append(m) }
        nuevoClub = ""
    }

    private func guardar() {
        if !nuevoClub.isEmpty { anadirClub() }
        perfil.guardarPerfil(sexo: sexo, nacimiento: nacimiento, handicap: handicap, federacion: federacion, clubsSocio: socio)
        guardadoOK = true
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

private struct FilaAjuste<C: View>: View {
    let titulo: String
    @ViewBuilder let control: C
    var body: some View {
        HStack {
            Text(titulo).font(Tema.sans(16)).foregroundStyle(Tema.tinta)
            Spacer()
            control.tint(Tema.acento)
        }
        .padding(.horizontal, 18).padding(.vertical, 8)
        .frame(minHeight: 52)
    }
}

private struct Enlace: View {
    let titulo: String
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            HStack {
                Text(titulo).font(Tema.sans(16, .medium)).foregroundStyle(Tema.tinta)
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Tema.apagado)
            }
            .padding(18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
