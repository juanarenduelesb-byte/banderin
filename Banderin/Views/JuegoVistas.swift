import SwiftUI
import UIKit

// Pantallas del juego en directo: preparar (campo, jugadores, modalidad), hoyo a hoyo, tarjeta y final.
// Inspiradas en las apps de marcador de golf: un hoyo por pantalla, botones grandes y la pantalla siempre encendida.

struct JuegoView: View {
    enum Pestana: String, CaseIterable, Identifiable { case juego = "En juego", tarjeta = "Tarjeta", final = "Final", ajustes = "Modalidad"; var id: String { rawValue } }

    @EnvironmentObject var social: SocialStore
    @StateObject private var store: JuegoStore
    @State private var pestana: Pestana = .juego
    @State private var hoyo = 0

    @Environment(\.dismiss) private var cerrar
    @State private var guardando = false
    @State private var descartar = false

    init(partida: Partida, social: SocialStore, demo: Bool = false, edicion: Bool = false) {
        let s = JuegoStore(partida: partida, social: social, demo: demo)
        s.edicion = edicion
        _store = StateObject(wrappedValue: s)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                cabecera
                if store.cargando && store.e == nil {
                    ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(40)
                } else if let error = store.error {
                    Text(error).font(Tema.sans(15)).foregroundStyle(Tema.arena)
                    BotonPrincipal(titulo: "Reintentar") { Task { await store.cargar() } }
                } else if let e = store.e {
                    if store.demo {
                        Text("Ejemplo para probar: nada se guarda en Banderín. Crea una partida en Social para jugarla de verdad con tus amigos.")
                            .font(Tema.sans(14)).foregroundStyle(Tema.tinta).padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Tema.arena, in: RoundedRectangle(cornerRadius: 16))
                    }
                    if e.nuevo {
                        AjustesJuego(store: store) { pestana = .juego; hoyo = store.e?.primerHoyoLibre ?? 0 }
                    } else {
                        Picker("", selection: $pestana) { ForEach(Pestana.allCases) { Text($0.rawValue).tag($0) } }
                            .pickerStyle(.segmented)
                        switch pestana {
                        case .juego: HoyoPanel(store: store, hoyo: $hoyo) { pestana = .final }
                        case .tarjeta: TarjetaTabla(e: e)
                        case .final: FinalJuego(store: store)
                        case .ajustes: AjustesJuego(store: store) { pestana = .juego }
                        }
                    }
                }
                if let a = store.aviso {
                    Text(a).font(Tema.sans(14, .medium)).foregroundStyle(Tema.arena)
                        .task(id: a) { try? await Task.sleep(for: .seconds(4)); if store.aviso == a { store.aviso = nil } }
                }
            }
            .padding(16)
            .padding(.bottom, 30)
        }
        .scrollDismissesKeyboard(.interactively)
        .fondoWeb()
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await store.cargar()
            hoyo = store.e?.primerHoyoLibre ?? 0
            await TarjetasStore.compartido.cargar(cuenta: social.cuenta)
        }
        .task { await store.seguir() }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(store.edicion)
        .toolbar {
            if store.edicion {
                ToolbarItem(placement: .topBarLeading) {
                    Button { if store.cambiosSinGuardar { descartar = true } else { cerrar() } } label: { Image(systemName: "chevron.left").fontWeight(.semibold) }
                        .tint(Tema.crema).accessibilityLabel("Volver")
                }
                ToolbarItem(placement: .principal) { Text("Editar vuelta").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.crema) }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        guardando = true
                        Task { if await store.guardarEdicion() { cerrar() }; guardando = false }
                    } label: { if guardando { ProgressView() } else { Text("Guardar").fontWeight(.semibold) } }
                    .tint(Tema.arena).disabled(!store.cambiosSinGuardar || guardando)
                }
            }
        }
        .confirmationDialog("Tienes cambios sin guardar", isPresented: $descartar, titleVisibility: .visible) {
            Button("Guardar y salir") { Task { if await store.guardarEdicion() { cerrar() } } }
            Button("Salir sin guardar", role: .destructive) { cerrar() }
            Button("Seguir editando", role: .cancel) {}
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: 6) {
            Antetitulo(texto: store.e.map { $0.nuevo ? "Nuevo juego" : $0.fmt.nombre } ?? "Juego en directo")
            Text(store.partida.campo).font(Tema.serif(30)).foregroundStyle(Tema.superficie).fixedSize(horizontal: false, vertical: true)
            if let j = store.e?.juegan, !j.isEmpty {
                Text("Se juegan: \(j)").font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.75))
            }
        }
        .padding(.horizontal, 8)
    }
}

// MARK: - Hoyo a hoyo

private struct HoyoPanel: View {
    @ObservedObject var store: JuegoStore
    @Binding var hoyo: Int
    let alFinal: () -> Void

    var body: some View {
        if let e = store.e {
            let h = hoyo, c = e.calcular()
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 14) {
                        Text("\(h + 1)").font(.system(size: 56, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(Tema.tinta)
                            .frame(minWidth: 64, alignment: .leading).contentTransition(.numericText())
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Par \(e.par[h])").font(Tema.sans(18, .bold)).foregroundStyle(Tema.tinta)
                            Text("Hándicap del hoyo \(e.si[h])").font(Tema.sans(14)).foregroundStyle(Tema.apagado)
                        }
                        Spacer()
                        BotonIcono(icono: "chevron.left", etiqueta: "Hoyo anterior", activo: h > 0) { withAnimation { hoyo -= 1 } }
                        BotonIcono(icono: "chevron.right", etiqueta: "Hoyo siguiente", activo: h < 17) { withAnimation { hoyo += 1 } }
                    }
                    TiraHoyos(e: e, actual: $hoyo)
                    ForEach(e.jugadores.indices, id: \.self) { i in
                        FilaGolpes(e: e, i: i, h: h) { v in store.apuntar(i, h, v) }
                        if i < e.n - 1 { Rectangle().fill(Tema.linea).frame(height: 0.5) }
                    }
                    BotonPrincipal(titulo: h == 17 ? "Ver el final" : "Siguiente hoyo") {
                        for i in e.jugadores.indices where e.g(i, h) == nil { store.apuntar(i, h, e.par[h]) }
                        if h == 17 { alFinal() } else { withAnimation { hoyo += 1 } }
                    }
                    .sensoryFeedback(.impact(weight: .light), trigger: hoyo)
                    Text("Los puntos (•) son los golpes que recibe cada uno en este hoyo. Todos los de la partida pueden apuntar y lo veis a la vez.")
                        .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                }
                .padding(18).tarjetaCrema()

                TableroMarcador(e: e, c: c, hoyo: h)
            }
        }
    }
}

private struct BotonIcono: View {
    let icono: String, etiqueta: String, activo: Bool
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            Image(systemName: icono).font(.system(size: 17, weight: .semibold)).foregroundStyle(Tema.tinta)
                .frame(width: 44, height: 44).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain).disabled(!activo).opacity(activo ? 1 : 0.35)
        .accessibilityLabel(etiqueta)
    }
}

private struct TiraHoyos: View {
    let e: EstadoJuego
    @Binding var actual: Int
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<18, id: \.self) { k in
                Button { withAnimation { actual = k } } label: {
                    Text("\(k + 1)").font(.system(size: 11, weight: .semibold)).monospacedDigit()
                        .frame(maxWidth: .infinity).frame(height: 26)
                        .foregroundStyle(k == actual ? Tema.tinta : e.hecho(k) ? Tema.acento : Tema.apagado)
                        .background(Tema.tinte.opacity(e.hecho(k) || k == actual ? 1 : 0.6), in: RoundedRectangle(cornerRadius: 7))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(k == actual ? Tema.acento : .clear, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Hoyo \(k + 1)" + (e.hecho(k) ? ", apuntado" : ""))
            }
        }
    }
}

private struct FilaGolpes: View {
    let e: EstadoJuego
    let i: Int, h: Int
    let poner: (Int) -> Void

    var body: some View {
        let v = e.g(i, h), r = e.recibe(e.golpesRecibe(i), h), j = e.jugadores[i]
        HStack(spacing: 12) {
            Text(String(j.n.prefix(1)).uppercased()).font(Tema.sans(16, .bold)).foregroundStyle(.white)
                .frame(width: 36, height: 36).background(EstadoJuego.colores[i], in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(j.n).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                Text((e.fmt.parejas ? "Pareja \(j.p == 1 ? "B" : "A") · " : "") + (r > 0 ? "\(String(repeating: "•", count: r)) recibe \(r)" : "sin golpes aquí")
                     + (v != nil && r > 0 ? " · neto \(v! - r)" : ""))
                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(2).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            VStack(spacing: 4) {
                HStack(spacing: 0) {
                    Button { poner(v == nil ? e.par[h] - 1 : v! - 1) } label: { Image(systemName: "minus").frame(width: 46, height: 46) }
                        .accessibilityLabel("Un golpe menos para \(j.n)")
                    Text(v.map(String.init) ?? "\(e.par[h])")
                        .font(.system(size: 26, weight: .bold, design: .rounded)).monospacedDigit()
                        .foregroundStyle(v == nil ? Tema.apagado.opacity(0.6) : colorResultado(v!, e.par[h]))
                        .frame(width: 46).contentTransition(.numericText())
                    Button { poner(v == nil ? e.par[h] : v! + 1) } label: { Image(systemName: "plus").frame(width: 46, height: 46) }
                        .accessibilityLabel("Un golpe más para \(j.n)")
                }
                .font(.system(size: 18, weight: .bold)).foregroundStyle(Tema.tinta)
                .background(Tema.tinte, in: Capsule())
                .buttonStyle(.plain)
                .sensoryFeedback(.selection, trigger: v)
                Text(v.map { nombreResultado($0, e.par[h]) } ?? "toca + o −").font(Tema.sans(12, .semibold)).foregroundStyle(Tema.apagado)
            }
        }
        .padding(.vertical, 4)
    }
}

func nombreResultado(_ g: Int, _ par: Int) -> String {
    let d = g - par
    return d <= -2 ? "Eagle" : d == -1 ? "Birdie" : d == 0 ? "Par" : d == 1 ? "Bogey" : "+\(d)"
}

func colorResultado(_ g: Int, _ par: Int) -> Color {
    let d = g - par
    return d <= -2 ? Color(hex: 0x8A6400) : d == -1 ? Color(hex: 0x1F6B45) : d == 0 ? Tema.tinta : d == 1 ? Color(hex: 0x2F5E8C) : Color(hex: 0xB3141C)
}

// MARK: - Marcador

private struct TableroMarcador: View {
    let e: EstadoJuego
    let c: EstadoJuego.Marcador
    var hoyo: Int?

    var body: some View {
        let mx = max(1, c.filas.map { abs($0.v) }.max() ?? 1)
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle().fill(e.terminada ? Tema.apagado : Tema.critico).frame(width: 8, height: 8)
                Text((e.terminada ? "Terminada" : "En directo") + " · " + e.fmt.nombre).font(Tema.sans(12, .bold)).tracking(1).textCase(.uppercase).foregroundStyle(Tema.oro)
            }
            Text(c.linea).font(Tema.serif(24)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
            Text("Hándicap al \(Int(e.fmt.hcp * 100)) % · \(e.hoyosJugados) de 18 hoyos").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
            ForEach(Array(c.filas.enumerated()), id: \.offset) { k, f in
                HStack(alignment: .center, spacing: 12) {
                    Text("\(k + 1)").font(Tema.sans(15, .bold)).foregroundStyle(k == 0 ? Tema.oro : Tema.apagado).frame(width: 18)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 3).fill(f.color).frame(width: 10, height: 10)
                            Text(f.nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                        }
                        Text(f.sub).font(Tema.sans(12)).foregroundStyle(Tema.apagado).lineLimit(1)
                        GeometryReader { g in
                            Capsule().fill(Tema.tinte).overlay(alignment: .leading) {
                                Capsule().fill(f.color).frame(width: g.size.width * CGFloat(max(0, abs(f.v)) / mx))
                            }
                        }
                        .frame(height: 5)
                    }
                    Text(f.texto).font(.system(size: 18, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(Tema.tinta)
                }
                .padding(.vertical, 4)
                .animation(.snappy, value: f.v)
            }
            if let t = c.tramos {
                HStack(spacing: 8) {
                    ForEach(t, id: \.self) { s in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.titulo).font(Tema.sans(12, .bold)).foregroundStyle(Tema.tinta)
                            if !s.quien.isEmpty { Text(s.quien).font(Tema.sans(11)).foregroundStyle(Tema.apagado) }
                            Text(s.estado).font(Tema.sans(12)).foregroundStyle(Tema.tinta)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                        .background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            if let h = hoyo {
                let k = !c.notas[h].isEmpty ? h : (h > 0 && !c.notas[h - 1].isEmpty ? h - 1 : nil)
                if let k {
                    Text("**Hoyo \(k + 1):** \(c.notas[k])").font(Tema.sans(14)).foregroundStyle(Tema.tinta)
                        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(18).tarjetaCrema()
    }
}

// MARK: - Tarjeta

private struct TarjetaTabla: View {
    let e: EstadoJuego
    var body: some View {
        let sf = e.fmt.id == "stableford" || e.fmt.id == "fbstable", c = e.calcular()
        VStack(alignment: .leading, spacing: 14) {
            media(Array(0..<9), "Ida", sf)
            media(Array(9..<18), "Vuelta", sf)
            Text(c.linea).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta)
            HStack(spacing: 14) {
                leyenda("Birdie", Color(hex: 0x1F6B45)); leyenda("Eagle", Color(hex: 0x8A6400))
                leyenda("Bogey", Color(hex: 0x2F5E8C)); leyenda("Doble o más", Color(hex: 0xB3141C))
            }
        }
        .padding(18).tarjetaCrema()
    }

    private func leyenda(_ t: String, _ c: Color) -> some View {
        HStack(spacing: 4) { Circle().fill(c).frame(width: 8, height: 8); Text(t).font(Tema.sans(12)).foregroundStyle(Tema.apagado) }
    }

    private func media(_ hs: [Int], _ titulo: String, _ sf: Bool) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                GridRow {
                    celda("Hoyo", bold: true, ancho: 74, izq: true)
                    ForEach(hs, id: \.self) { celda("\($0 + 1)", bold: true) }
                    celda(titulo, bold: true, ancho: 56)
                }
                GridRow {
                    celda("Par", ancho: 74, izq: true)
                    ForEach(hs, id: \.self) { celda("\(e.par[$0])") }
                    celda("\(hs.reduce(0) { $0 + e.par[$1] })", bold: true, ancho: 56)
                }
                GridRow {
                    celda("Hcp", ancho: 74, izq: true, apagado: true)
                    ForEach(hs, id: \.self) { celda("\(e.si[$0])", apagado: true) }
                    celda("", ancho: 56)
                }
                ForEach(e.jugadores.indices, id: \.self) { i in
                    let jugados = hs.filter { e.g(i, $0) != nil }
                    GridRow {
                        HStack(spacing: 4) {
                            Circle().fill(EstadoJuego.colores[i]).frame(width: 8, height: 8)
                            Text(e.jugadores[i].n).font(Tema.sans(13, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                        }
                        .frame(width: 74, height: 40, alignment: .leading)
                        ForEach(hs, id: \.self) { h in
                            VStack(spacing: 1) {
                                if let v = e.g(i, h) {
                                    Text("\(v)").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(colorResultado(v, e.par[h]))
                                    if sf, let p = e.puntos(i, h) { Text("\(p)p").font(.system(size: 9)).foregroundStyle(Tema.apagado) }
                                }
                            }
                            .frame(width: 30, height: 40)
                        }
                        VStack(spacing: 1) {
                            Text(jugados.isEmpty ? "" : "\(jugados.reduce(0) { $0 + (e.g(i, $1) ?? 0) })").font(Tema.sans(14, .bold)).foregroundStyle(Tema.tinta)
                            if sf, !jugados.isEmpty { Text("\(jugados.reduce(0) { $0 + (e.puntos(i, $1) ?? 0) }) pts").font(.system(size: 9)).foregroundStyle(Tema.apagado) }
                        }
                        .frame(width: 56, height: 40)
                    }
                    .overlay(alignment: .top) { Rectangle().fill(Tema.linea).frame(height: 0.5) }
                }
            }
        }
    }

    private func celda(_ t: String, bold: Bool = false, ancho: CGFloat = 30, izq: Bool = false, apagado: Bool = false) -> some View {
        Text(t).font(Tema.sans(13, bold ? .bold : .regular)).foregroundStyle(apagado ? Tema.apagado : Tema.tinta)
            .frame(width: ancho, height: 28, alignment: izq ? .leading : .center)
    }
}

// MARK: - Final

private struct FinalJuego: View {
    @EnvironmentObject var nav: Navegacion
    @EnvironmentObject var red: RedStore
    @Environment(\.dismiss) private var cerrarJuego
    @EnvironmentObject var social: SocialStore
    @ObservedObject var store: JuegoStore
    @State private var imagen: Image?
    @State private var enlace: URL?
    @State private var ocupado = false
    @State private var elegirPublicar = false

    var body: some View {
        if let e = store.e {
            let c = e.calcular(), w = c.filas[0], empate = c.filas.count > 1 && c.filas[1].v == w.v, ultimo = c.filas.last!, x = e.destacados()
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Antetitulo(texto: e.hoyosJugados == 18 || c.fin ? "Resultado final" : "Provisional · \(e.hoyosJugados) de 18 hoyos")
                    Text(empate ? "Empate" : "\(w.nombre) \(w.nombre.contains(" y ") ? "ganan" : "gana")").font(Tema.serif(36)).foregroundStyle(Tema.superficie)
                    Text("\(e.fmt.nombre) · \(c.linea)").font(Tema.sans(15)).foregroundStyle(Tema.superficie.opacity(0.75))
                }
                .padding(.horizontal, 8)

                Panel(titulo: "Clasificación") {
                    ForEach(Array(c.filas.enumerated()), id: \.offset) { k, f in
                        HStack {
                            Text("\(k + 1)").font(Tema.sans(15, .bold)).foregroundStyle(k == 0 ? Tema.oro : Tema.apagado).frame(width: 20)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(f.nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                Text(f.sub).font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                            }
                            Spacer()
                            Text(f.texto).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(Tema.tinta)
                        }
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        if k < c.filas.count - 1 { Linea() }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(LocalizedStringKey("Se jugaban **\((e.juegan.isEmpty ? "el honor" : e.juegan).lowercased())**" +
                             (empate ? ": nadie paga, revancha." : ": \(ultimo.nombre.contains(" y ") ? "pagan" : "paga") \(ultimo.nombre).")))
                        Text("**Birdies:** \(x.birdies)")
                        if !x.golpe.isEmpty { Text("**Golpe del día:** \(x.golpe)") }
                        Text("**Menos golpes:** \(x.menos)")
                    }
                    .font(Tema.sans(14)).foregroundStyle(Tema.tinta)
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Tema.tinte, in: RoundedRectangle(cornerRadius: 14)).padding(14)
                }

                ImagenResultado(e: e, c: c, x: x, club: store.partida.campo)
                    .frame(width: 1080, height: 1350).scaleEffect(0.3).frame(width: 324, height: 405)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Imagen del resultado")

                HStack(spacing: 10) {
                    if let imagen {
                        ShareLink(item: imagen, preview: SharePreview("Banderín · \(e.fmt.nombre)", image: imagen)) {
                            Label("Compartir imagen", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                        }
                        .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta)
                        .padding(.vertical, 14).background(Tema.arena, in: Capsule())
                    }
                    if let enlace {
                        ShareLink(item: enlace, message: Text("Sigue nuestra partida en directo · \(e.fmt.nombre)")) {
                            Label("Enlace", systemImage: "link").frame(maxWidth: .infinity)
                        }
                        .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                        .padding(.vertical, 14).overlay(Capsule().strokeBorder(Tema.crema.opacity(0.35)))
                    } else {
                        Button { Task { enlace = await store.enlaceDirecto() } } label: {
                            Label("Enlace en directo", systemImage: "link").frame(maxWidth: .infinity)
                        }
                        .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                        .padding(.vertical, 14).overlay(Capsule().strokeBorder(Tema.crema.opacity(0.35)))
                        .buttonStyle(.plain)
                    }
                }

                BotonPrincipal(titulo: e.terminada ? "Reabrir la partida" : "Terminar partida", ocupado: ocupado) {
                    if e.terminada || store.partida.autor != social.miId || store.demo { Task { ocupado = true; await store.terminar(); ocupado = false } }
                    else { elegirPublicar = true }
                }
                .sheet(isPresented: $elegirPublicar) {
                    ElegirPublicar { publicar in
                        elegirPublicar = false
                        Task {
                            ocupado = true
                            await store.terminar(publicar: publicar)
                            ocupado = false
                            salir(publicada: publicar)
                        }
                    }
                    .presentationDetents([.height(400)])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(Tema.crema)
                }
                Text("Al terminarla queda en «Partidas jugadas» de vuestros perfiles.").font(Tema.sans(13)).foregroundStyle(Tema.crema.opacity(0.7))
            }
            .task(id: "\(e.golpes)\(e.modalidad)") { generarImagen(e, c, x) }
            .onAppear { if let p = e.publico { enlace = URL(string: "https://banderin.es/social/#directo/\(p)") } }
        }
    }

    /// Al terminar no hay que volver atrás: si se publica, al Feed (sale arriba); si no, a tu Perfil.
    private func salir(publicada: Bool) {
        guard store.e?.terminada == true else { return }
        UserDefaults.standard.set("Feed", forKey: "inicioVista")
        nav.crear = false
        cerrarJuego()
        nav.pestana = publicada ? .inicio : .perfil
        Task { await red.cargarFeed(.siguiendo) }
    }

    private func generarImagen(_ e: EstadoJuego, _ c: EstadoJuego.Marcador, _ x: EstadoJuego.Destacados) {
        let r = ImageRenderer(content: ImagenResultado(e: e, c: c, x: x, club: store.partida.campo).frame(width: 1080, height: 1350))
        r.scale = 1
        if let ui = r.uiImage { imagen = Image(uiImage: ui) }
    }
}

/// La imagen para Instagram o WhatsApp (1080 × 1350), como dibujar() en la web.
private struct ImagenResultado: View {
    let e: EstadoJuego, c: EstadoJuego.Marcador, x: EstadoJuego.Destacados, club: String
    var body: some View {
        let empate = c.filas.count > 1 && c.filas[1].v == c.filas[0].v
        let oro = Color(hex: 0xE9C77E), claro = Color(hex: 0xF4F1E8), suave = Color(hex: 0xBFCDC4)
        ZStack(alignment: .topLeading) {
            RadialGradient(colors: [Color(hex: 0x1F5139), Color(hex: 0x123323), Color(hex: 0x06140D)], center: UnitPoint(x: 0.8, y: 0), startRadius: 50, endRadius: 1300)
            Topografia(color: .white.opacity(0.06), semilla: 3)
            VStack(alignment: .leading, spacing: 0) {
                Text((e.fmt.nombre + (e.juegan.isEmpty ? "" : " · \(e.juegan)")).prefix(48)).font(Tema.sans(34, .bold)).foregroundStyle(oro).padding(.top, 96)
                Text(empate ? "Empate" : "\(c.filas[0].nombre) \(c.filas[0].nombre.contains(" y ") ? "ganan" : "gana")")
                    .font(Tema.serif(96)).foregroundStyle(claro).lineLimit(1).minimumScaleFactor(0.4).padding(.top, 30)
                Text(c.linea).font(Tema.sans(36)).foregroundStyle(suave).lineLimit(1).minimumScaleFactor(0.5).padding(.top, 10)
                VStack(spacing: 18) {
                    ForEach(Array(c.filas.enumerated()), id: \.offset) { _, f in
                        HStack {
                            Circle().fill(f.color).frame(width: 28, height: 28).padding(.leading, 36)
                            Text(f.nombre).font(Tema.sans(40, .semibold)).foregroundStyle(claro).lineLimit(1).minimumScaleFactor(0.5).padding(.leading, 16)
                            Spacer()
                            Text(f.texto).font(Tema.sans(42, .bold)).foregroundStyle(claro).padding(.trailing, 30)
                        }
                        .frame(height: 96).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 24))
                    }
                }
                .padding(.top, 50)
                Rectangle().fill(.white.opacity(0.16)).frame(height: 2).padding(.vertical, 40)
                ForEach([("Birdies", x.birdies), ("Golpe del día", x.golpe), ("Menos golpes", x.menos)].filter { !$0.1.isEmpty }, id: \.0) { a, b in
                    Text(a).font(Tema.sans(28, .bold)).foregroundStyle(oro)
                    Text(b).font(Tema.sans(38, .semibold)).foregroundStyle(claro).lineLimit(1).minimumScaleFactor(0.5).padding(.bottom, 30)
                }
                Spacer()
                HStack {
                    Text("\(club.prefix(40)) · \(e.hoyosJugados) hoyos").font(Tema.sans(30)).foregroundStyle(suave)
                    Spacer()
                    Text("banderín.es").font(Tema.logo(38)).foregroundStyle(claro)
                }
                .padding(.bottom, 70)
            }
            .padding(.horizontal, 80)
        }
        .frame(width: 1080, height: 1350)
    }
}

// MARK: - Preparar: campo, jugadores, modalidad y apuesta

private struct AjustesJuego: View {
    @EnvironmentObject var social: SocialStore
    @ObservedObject var store: JuegoStore
    @ObservedObject private var tarjetas = TarjetasStore.compartido
    let listo: () -> Void
    @State private var busqueda = ""
    @State private var opciones: [TarjetaCampo] = []
    @State private var ocupado = false
    @State private var proponiendo = false

    var body: some View {
        if let e = store.e {
            VStack(alignment: .leading, spacing: 16) {
                campo(e)
                jugadores(e)
                modalidades(e)
                apuesta(e)
                BotonPrincipal(titulo: e.nuevo ? "Empezar a jugar" : "Guardar cambios", ocupado: ocupado) { guardar() }
            }
            .task(id: tarjetas.campos.count) { autoTarjeta() }
        }
    }

    private func autoTarjeta() {
        guard let e = store.e, e.nuevo, e.campo == nil else { return }
        if let t = tarjetas.elegida[store.partida.id] { store.e?.aplicar(t); store.aviso = "Tarjeta cargada: \(t.titulo)"; return }
        guard !tarjetas.campos.isEmpty else { return }
        let c = tarjetas.automatica(para: store.partida.campo)
        if c.count == 1 { store.e?.aplicar(c[0]) } else if c.count > 1 { opciones = c }
    }

    // MARK: Campo

    private func campo(_ e: EstadoJuego) -> some View {
        Bloque(titulo: "El campo") {
            VStack(alignment: .leading, spacing: 10) {
                if let c = e.campo {
                    Text(c.nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                    Text((c.h9 ? "9 hoyos, se juegan dos vueltas · " : "") + "Par \(e.par.reduce(0, +))")
                        .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                    if let B = c.barras {
                        FlowChips(items: B.map { b in
                            (b.color, [b.nombre, b.metros.map { "\($0.formatted(.number.locale(Locale(identifier: "es_ES")))) m" },
                                       b.slope.map { "slope \(Int($0))" }, b.vc.map { "VC \(String(format: "%.1f", $0).replacingOccurrences(of: ".", with: ","))" }]
                                .compactMap { $0 }.joined(separator: " · "))
                        })
                    }
                    if c.sinSI { Text("Falta el hándicap de cada hoyo: cópialo de la tarjeta del club, abajo.").font(Tema.sans(13, .semibold)).foregroundStyle(Tema.aviso) }
                } else if !opciones.isEmpty {
                    Text("\(opciones[0].club ?? opciones[0].n) tiene varios recorridos. ¿Cuál jugáis?").font(Tema.sans(14)).foregroundStyle(Tema.tinta)
                    ForEach(opciones) { x in resultado(x) }
                } else {
                    Text("Busca el campo para cargar su tarjeta: par y hándicap de cada hoyo. Así salen bien los birdies, los bogeys y los golpes que recibe cada uno.")
                        .font(Tema.sans(14)).foregroundStyle(Tema.apagado)
                }
                TextField("", text: $busqueda, prompt: Text(e.campo == nil ? "Busca tu campo: nombre, pueblo o provincia" : "Cambiar de campo…").foregroundStyle(Tema.apagado))
                    .font(Tema.sans(15)).foregroundStyle(Tema.tinta).autocorrectionDisabled()
                    .padding(12).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12))
                if busqueda.trimmingCharacters(in: .whitespaces).count >= 2 {
                    let r = tarjetas.buscar(busqueda)
                    if r.isEmpty {
                        Text("Aún no tenemos la tarjeta de ese campo. Copia el par y el hándicap de cada hoyo abajo y proponla.").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                    }
                    ForEach(r) { x in resultado(x) }
                }

                Text("**Par de cada hoyo.** Toca un hoyo para cambiarlo (3, 4 o 5).").font(Tema.sans(13)).foregroundStyle(Tema.tinta).padding(.top, 6)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 9), spacing: 4) {
                    ForEach(0..<18, id: \.self) { h in
                        Button {
                            store.e?.par[h] = e.par[h] == 5 ? 3 : e.par[h] + 1
                            if store.e?.campo != nil { store.e?.campo?.src = "ajustada" }
                        } label: {
                            VStack(spacing: 0) {
                                Text("\(h + 1)").font(.system(size: 9)).foregroundStyle(Tema.apagado)
                                Text("\(e.par[h])").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(Tema.tinta)
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 5)
                            .background(e.par[h] == 3 ? Color(hex: 0xE2EDE4) : e.par[h] == 5 ? Color(hex: 0xF1E3C3) : Tema.tinte, in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Hoyo \(h + 1): par \(e.par[h])")
                    }
                }
                Text("Par \(e.par.reduce(0, +))").font(Tema.sans(13)).foregroundStyle(Tema.apagado)

                DisclosureGroup {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 6), spacing: 6) {
                        ForEach(0..<18, id: \.self) { h in
                            VStack(spacing: 2) {
                                Text("Hoyo \(h + 1)").font(.system(size: 9)).foregroundStyle(Tema.apagado)
                                TextField("", value: Binding(get: { store.e?.si[h] ?? 1 }, set: { store.e?.si[h] = min(18, max(1, $0)) }), format: .number)
                                    .keyboardType(.numberPad).multilineTextAlignment(.center)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(Tema.tinta)
                                    .padding(.vertical, 6).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    Text(Set(e.si).count == 18 ? "Del 1 (el más difícil) al 18, sin repetir." : "Revisa: hay hándicaps repetidos.")
                        .font(Tema.sans(12)).foregroundStyle(Set(e.si).count == 18 ? Tema.apagado : Tema.critico)
                } label: {
                    Text("Hándicap de cada hoyo").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta)
                }
                .tint(Tema.acento)

                if !store.demo {
                    Button { proponer() } label: {
                        Label(proponiendo ? "Enviando…" : "Proponer esta tarjeta para el campo", systemImage: "checkmark.seal")
                            .font(Tema.sans(14, .semibold)).foregroundStyle(Tema.acento)
                    }
                    .buttonStyle(.plain).disabled(proponiendo)
                }
            }
        }
    }

    private func resultado(_ x: TarjetaCampo) -> some View {
        Button {
            store.e?.aplicar(x); busqueda = ""; opciones = []
            store.aviso = "Tarjeta cargada: \(x.titulo)"
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(x.titulo).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta)
                Text(x.resumen).font(Tema.sans(12)).foregroundStyle(Tema.apagado)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(10)
            .background(Tema.tinte, in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func proponer() {
        guard let e = store.e else { return }
        let club = e.campo?.nombre ?? store.partida.campo
        guard let fila = e.propuesta(club: club) else { store.aviso = "Revisa el hándicap de los hoyos: del 1 al 18 sin repetir."; return }
        proponiendo = true
        Task {
            defer { proponiendo = false }
            do {
                _ = try await social.cuenta.api("rest/v1/social_tarjetas?on_conflict=campo,autor", metodo: "POST", cuerpo: fila,
                                                prefer: "resolution=merge-duplicates,return=minimal")
                store.aviso = "Gracias. Cuando otro jugador confirme la misma tarjeta, la verá todo el mundo."
            } catch {
                let m = (error as? CuentaStore.Fallo)?.mensaje ?? ""
                store.aviso = m.contains("Demasiadas") ? "Has propuesto muchas tarjetas hoy. Prueba mañana." : "No se ha podido enviar. Inténtalo de nuevo."
            }
        }
    }

    // MARK: Jugadores

    private func jugadores(_ e: EstadoJuego) -> some View {
        Bloque(titulo: "Jugadores") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Elige las barras de cada uno y su índice: calculamos el hándicap de campo con el slope. Si el campo no tiene esos datos, escribe el hándicap de campo a mano.")
                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                ForEach(e.jugadores.indices, id: \.self) { i in
                    FilaJugadorJuego(store: store, i: i)
                    if i < e.n - 1 { Rectangle().fill(Tema.linea).frame(height: 0.5) }
                }
                if e.n < 4 {
                    Button {
                        store.e?.jugadores.append(JugadorJuego(n: "Invitado", h: 18, p: e.n % 2, u: nil, i: nil, b: nil))
                        store.e?.golpes.append(Array(repeating: nil, count: 18))
                        store.e?.ajustarModalidad()
                    } label: {
                        Label("Añadir jugador", systemImage: "person.badge.plus").font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                            .frame(maxWidth: .infinity).padding(.vertical, 12).background(Tema.tinte, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Modalidad

    private func modalidades(_ e: EstadoJuego) -> some View {
        Bloque(titulo: "Modalidad") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Cada una aplica el porcentaje de hándicap que recomiendan las Reglas de Hándicap.").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                ForEach(Modalidad.grupos, id: \.self) { g in
                    Text(g.uppercased()).font(Tema.sans(11, .bold)).tracking(1).foregroundStyle(Tema.oro).padding(.top, 4)
                    ForEach(Modalidad.todas.filter { $0.grupo == g }) { m in
                        let ok = m.jugadores.contains(e.n), on = m.id == e.modalidad
                        Button { store.e?.modalidad = m.id; store.e?.ajustarModalidad() } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(m.nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                    Spacer()
                                    if on { Image(systemName: "checkmark.circle.fill").foregroundStyle(Tema.acento) }
                                }
                                Text(m.texto).font(Tema.sans(13)).foregroundStyle(Tema.apagado).fixedSize(horizontal: false, vertical: true)
                                Text(ok ? "Hándicap \(Int(m.hcp * 100)) %" : "Necesita \(m.jugadores.map(String.init).joined(separator: " o ")) jugadores")
                                    .font(Tema.sans(12, .semibold)).foregroundStyle(ok ? Tema.oro : Tema.apagado)
                            }
                            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                            .background(on ? Tema.tinte : .clear, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(on ? Tema.acento : Tema.linea, lineWidth: on ? 2 : 1))
                        }
                        .buttonStyle(.plain).disabled(!ok).opacity(ok ? 1 : 0.45)
                    }
                }
            }
        }
    }

    // MARK: Apuesta

    private func apuesta(_ e: EstadoJuego) -> some View {
        Bloque(titulo: "Qué os jugáis") {
            VStack(alignment: .leading, spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(EstadoJuego.apuestas, id: \.self) { a in
                            Button { store.e?.juegan = a } label: {
                                Text(a).font(Tema.sans(14, .medium)).padding(.horizontal, 12).padding(.vertical, 7)
                                    .foregroundStyle(e.juegan == a ? Tema.crema : Tema.tinta)
                                    .background(e.juegan == a ? Tema.acento : Tema.tinte, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                TextField("", text: Binding(get: { store.e?.juegan ?? "" }, set: { store.e?.juegan = String($0.prefix(60)) }),
                          prompt: Text("Las cañas, la comida, 1 € por punto…").foregroundStyle(Tema.apagado))
                    .font(Tema.sans(15)).foregroundStyle(Tema.tinta)
                    .padding(12).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12))
                Text("Banderín solo dice quién gana y quién paga: lo que os juguéis lo arregláis entre vosotros.").font(Tema.sans(12)).foregroundStyle(Tema.apagado)
            }
        }
    }

    private func guardar() {
        guard var e = store.e else { return }
        e.ajustarModalidad()
        if e.fmt.parejas { let (A, B) = e.parejas; if A.count != 2 || B.count != 2 { store.aviso = "Haced dos parejas de dos."; return } }
        if Set(e.si).count != 18 { store.aviso = "Revisa el hándicap de los hoyos: del 1 al 18 sin repetir." }
        store.e = e
        let nuevo = e.nuevo
        ocupado = true
        Task {
            defer { ocupado = false }
            if await store.guardar() {
                store.aviso = nuevo ? "¡A jugar! \(e.fmt.nombre)" : "Guardado"
                listo()
            }
        }
    }
}

private struct FilaJugadorJuego: View {
    @ObservedObject var store: JuegoStore
    let i: Int

    var body: some View {
        if let e = store.e, i < e.n {
            let j = e.jugadores[i], B = e.campo?.barras
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Text(String(j.n.prefix(1)).uppercased()).font(Tema.sans(15, .bold)).foregroundStyle(.white)
                        .frame(width: 32, height: 32).background(EstadoJuego.colores[i], in: Circle())
                    TextField("Nombre", text: Binding(get: { store.e?.jugadores[i].n ?? "" },
                                                      set: { store.e?.jugadores[i].n = String($0.prefix(30)).isEmpty ? "Jugador" : String($0.prefix(30)) }))
                        .font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                    Spacer()
                    if e.fmt.parejas {
                        Button { store.e?.jugadores[i].p = j.p == 1 ? 0 : 1 } label: {
                            Text("Pareja \(j.p == 1 ? "B" : "A")").font(Tema.sans(12, .bold)).foregroundStyle(.white)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(j.p == 1 ? Color(hex: 0xB8862B) : Color(hex: 0x1F6B45), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        store.e?.jugadores.remove(at: i); store.e?.golpes.remove(at: i); store.e?.ajustarModalidad()
                    } label: { Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Tema.apagado).frame(width: 30, height: 30).background(Tema.tinte, in: Circle()) }
                    .buttonStyle(.plain).disabled(e.n <= 1).opacity(e.n <= 1 ? 0.3 : 1)
                    .accessibilityLabel("Quitar a \(j.n)")
                }
                HStack(spacing: 8) {
                    Menu {
                        Button("Sin barras") { store.e?.jugadores[i].b = nil }
                        ForEach(B?.map(\.nombre) ?? ["Negras", "Blancas", "Amarillas", "Azules", "Rojas", "Naranjas", "Verdes"], id: \.self) { b in
                            Button(b) { store.e?.jugadores[i].b = b; recalcular() }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Circle().fill(BarraCampo(nombre: j.b ?? "").color).frame(width: 10, height: 10)
                            Text(j.b ?? "Barras…").font(Tema.sans(14)).foregroundStyle(Tema.tinta).lineLimit(1)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 8).background(Tema.tinte, in: Capsule())
                    }
                    TextField("Índice", value: Binding(get: { store.e?.jugadores[i].i }, set: { v in
                        store.e?.jugadores[i].i = v.map { min(54, max(-10, ($0 * 10).rounded() / 10)) }; recalcular()
                    }), format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.decimalPad).font(Tema.sans(14)).foregroundStyle(Tema.tinta).frame(width: 64)
                        .padding(.horizontal, 10).padding(.vertical, 8).background(Tema.tinte, in: Capsule())
                    Spacer()
                    Stepper("Hcp \(j.h)", value: Binding(get: { store.e?.jugadores[i].h ?? 0 }, set: { store.e?.jugadores[i].h = min(54, max(-5, $0)) }), in: -5...54)
                        .font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta).fixedSize()
                }
                if let c = e.hcpCampo(j), let x = B?.first(where: { $0.nombre == j.b }) {
                    Text("Hándicap de campo \(c): índice \(String(format: "%.1f", j.i ?? 0)) · slope \(Int(x.slope ?? 0)) · VC \(String(format: "%.1f", x.vc ?? 0))")
                        .font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                } else if B == nil {
                    Text("Sin slope de este campo: hándicap de campo a mano").font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                }
            }
        }
    }

    private func recalcular() {
        guard let e = store.e, i < e.n, let c = e.hcpCampo(e.jugadores[i]) else { return }
        store.e?.jugadores[i].h = c
    }
}

/// Fichas de barras que saltan de línea.
private struct FlowChips: View {
    let items: [(Color, String)]
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, it in
                HStack(spacing: 6) {
                    Circle().fill(it.0).frame(width: 10, height: 10).overlay(Circle().strokeBorder(Tema.linea))
                    Text(it.1).font(Tema.sans(12)).foregroundStyle(Tema.tinta)
                }
                .padding(.horizontal, 10).padding(.vertical, 5).background(Tema.tinte, in: Capsule())
            }
        }
    }
}

// MARK: - En la ficha de la partida y en el perfil

/// Bloque «Juego en directo» dentro de una partida (seccion() en la web).
struct SeccionJuego: View {
    @EnvironmentObject var social: SocialStore
    let partida: Partida
    @State private var resumen: (modalidad: String, terminada: Bool, resultado: String?)?
    @State private var cargado = false

    var body: some View {
        Bloque(titulo: "Juego en directo") {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "flag.2.crossed.fill").font(.system(size: 18)).foregroundStyle(Tema.oro)
                        .frame(width: 44, height: 44).background(Tema.fondo, in: Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text(resumen.map { Modalidad.de($0.modalidad).nombre + ($0.terminada ? " · terminada" : " · en juego") } ?? "Jugad la partida con marcador")
                            .font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                        Text(resumen?.resultado ?? (resumen != nil ? "Apuntad los golpes hoyo a hoyo y el marcador se calcula solo." :
                                "Elegid modalidad (match play, sindicato, skins, mejor bola…), apuntad los golpes y Banderín cuenta los puntos con el hándicap."))
                            .font(Tema.sans(13)).foregroundStyle(Tema.apagado).fixedSize(horizontal: false, vertical: true)
                    }
                }
                NavigationLink { JuegoView(partida: partida, social: social) } label: {
                    Text(resumen == nil ? "Jugar en directo" : resumen!.terminada ? "Ver el resultado" : "Abrir el marcador")
                        .font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(resumen == nil ? Tema.arena : Tema.tinte, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .task {
            guard !cargado else { return }; cargado = true
            if let d = try? await social.cuenta.api("rest/v1/social_juegos?select=modalidad,terminada,resultado&partida=eq.\(partida.id)&limit=1"),
               let j = (try? JSONDecoder().decode([JSON].self, from: d))?.first {
                resumen = (j["modalidad"]?.string ?? "stableford", { if case .bool(let b)? = j["terminada"] { return b }; return false }(), j["resultado"]?.string)
            }
        }
    }
}

/// «Partidas jugadas» del perfil (lista() en la web).
struct PartidasJugadasView: View {
    @EnvironmentObject var social: SocialStore
    @State private var filas: [JSON] = []
    @State private var cargando = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Antetitulo(texto: "Tu historial")
                    Text("Partidas jugadas.").font(Tema.serif(30)).foregroundStyle(Tema.superficie)
                    Text("Las que habéis terminado con el marcador en directo.").font(Tema.sans(15)).foregroundStyle(Tema.superficie.opacity(0.75))
                }
                .padding(.horizontal, 8)
                if cargando { ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(30) }
                else if filas.isEmpty {
                    Text("Aún no has terminado ninguna. Abre una partida de Social y pulsa «Jugar en directo».")
                        .font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(20).frame(maxWidth: .infinity, alignment: .leading).tarjetaCrema()
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(filas.enumerated()), id: \.offset) { k, x in
                            let p = x["social_partidas"]
                            VStack(alignment: .leading, spacing: 3) {
                                Text(p?["campo"]?.string ?? "Partida").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                Text([p?["fecha"]?.string.map(Fecha.corta), x["modalidad"]?.string.map { Modalidad.de($0).nombre }].compactMap { $0 }.joined(separator: " · "))
                                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                                if let r = x["resultado"]?.string {
                                    Text(r.split(separator: "·", maxSplits: 1).dropFirst().joined().trimmingCharacters(in: .whitespaces))
                                        .font(Tema.sans(14)).foregroundStyle(Tema.tinta)
                                }
                            }
                            .padding(.horizontal, 18).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading)
                            if k < filas.count - 1 { Linea() }
                        }
                    }
                    .tarjetaCrema()
                }
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationBarTitleDisplayMode(.inline)
        .task {
            defer { cargando = false }
            if let d = try? await social.cuenta.api("rest/v1/social_juegos?select=partida,modalidad,resultado,terminada,actualizado,social_partidas(campo,fecha)&terminada=eq.true&order=actualizado.desc&limit=20") {
                filas = (try? JSONDecoder().decode([JSON].self, from: d)) ?? []
            }
        }
    }
}

/// Tarjeta «Juego en directo» con la partida de ejemplo (escaparate de la web).
struct ProbarJuego: View {
    @EnvironmentObject var social: SocialStore
    var body: some View {
        NavigationLink { JuegoView(partida: JuegoStore.partidaDemo, social: social, demo: true) } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "flag.2.crossed.fill").font(.system(size: 18)).foregroundStyle(Tema.oro)
                    .frame(width: 44, height: 44).background(Tema.fondo, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text("NUEVO · JUEGO EN DIRECTO").font(Tema.sans(11, .bold)).tracking(1).foregroundStyle(Tema.oro)
                    Text("Jugad la partida con marcador.").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                    Text("Match play, sindicato, skins, mejor bola, Las Vegas… Cada uno apunta sus golpes y Banderín cuenta los puntos con el hándicap.")
                        .font(Tema.sans(13)).foregroundStyle(Tema.apagado).fixedSize(horizontal: false, vertical: true)
                    Text("Pruébalo con una partida de ejemplo →").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.acento).padding(.top, 2)
                }
            }
            .padding(18).frame(maxWidth: .infinity, alignment: .leading).tarjetaCrema()
        }
        .buttonStyle(.plain)
    }
}


/// Al terminar: publicar en el feed o guardarla solo para ti. Con el diseño de Banderín (crema y letra oscura).
private struct ElegirPublicar: View {
    let elegir: (Bool) -> Void
    @Environment(\.dismiss) private var cerrar
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Antetitulo(texto: "Partida terminada")
            Text("¿Qué hacemos con ella?").font(Tema.serif(28)).foregroundStyle(Tema.tinta)
            opcion("paperplane.fill", "Publicar en el feed", "Tus seguidores verán la tarjeta con los 18 hoyos y el resultado, y podrán darle me gusta y comentar.", lleno: true) { elegir(true) }
            opcion("lock.fill", "Solo para mí", "Se guarda en tu perfil, en «Partidas jugadas». La puedes publicar más tarde.", lleno: false) { elegir(false) }
            Button("Seguir jugando") { cerrar() }
                .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.apagado)
                .frame(maxWidth: .infinity).padding(.top, 2)
        }
        .padding(22)
        .environment(\.colorScheme, .light)
    }
    private func opcion(_ icono: String, _ titulo: String, _ texto: String, lleno: Bool, _ accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icono).font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(lleno ? Tema.crema : Tema.acento)
                    .frame(width: 40, height: 40).background(lleno ? Tema.crema.opacity(0.15) : Tema.tinte, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(titulo).font(Tema.sans(17, .semibold)).foregroundStyle(lleno ? Tema.crema : Tema.tinta)
                    Text(texto).font(Tema.sans(13)).foregroundStyle(lleno ? Tema.crema.opacity(0.85) : Tema.apagado)
                        .fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(lleno ? Tema.acento : Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(lleno ? .clear : Tema.linea))
        }
        .buttonStyle(.plain)
    }
}
