import SwiftUI

/// Perfil: todo lo tuyo en un sitio. Tu tarjeta de golfista (hándicap, provincia), tus partidas,
/// favoritos, lo que sigues, lo que has jugado y, al final, los ajustes.
struct PerfilView: View {
    enum Seccion: String, CaseIterable, Identifiable {
        case partidas = "Partidas", favoritos = "Favoritos", clubes = "Clubes", estadisticas = "Estadísticas"
        var id: String { rawValue }
        var icono: String { switch self { case .partidas: "person.2"; case .favoritos: "star"; case .clubes: "flag"; case .estadisticas: "chart.bar" } }
    }

    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var cuenta: CuentaStore
    @EnvironmentObject var nav: Navegacion
    @EnvironmentObject var red: RedStore
    @State private var acceso: AccesoView.Modo?
    @State private var perfilJugador = false
    @State private var seccion: Seccion = .partidas

    var body: some View {
        NavigationStack {
            let hoy = Fecha.hoy
            let favoritos = datos.torneos.filter { $0.fin >= hoy && perfil.estaGuardado($0) }.sorted { $0.s < $1.s }
            let proximas = social.proximasMias
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    barraSuperior
                    cabecera(partidas: proximas.count, favoritos: favoritos.count)
                    botones
                    if !red.solicitudes.isEmpty { SolicitudesSeguir().padding(.horizontal, 16) }

                    // Pestañas de contenido, como la rejilla de Instagram
                    HStack(spacing: 0) {
                        ForEach(Seccion.allCases) { s in
                            Button { withAnimation(.snappy) { seccion = s } } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: s.icono + (seccion == s ? ".fill" : "")).font(.system(size: 18, weight: .semibold))
                                    Text(s.rawValue).font(Tema.sans(12, .semibold))
                                }
                                .foregroundStyle(seccion == s ? Tema.crema : Tema.crema.opacity(0.5))
                                .frame(maxWidth: .infinity).padding(.bottom, 8)
                                .overlay(alignment: .bottom) { Rectangle().fill(seccion == s ? Tema.crema : .clear).frame(height: 2) }
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(seccion == s ? .isSelected : [])
                        }
                    }
                    .overlay(alignment: .bottom) { Rectangle().fill(Tema.crema.opacity(0.15)).frame(height: 0.5) }
                    .padding(.horizontal, 16)

                    Group {
                        switch seccion {
                        case .partidas: contenidoPartidas(proximas)
                        case .favoritos: contenidoFavoritos(favoritos)
                        case .clubes: contenidoSiguiendo
                        case .estadisticas:
                            if let me = social.miId { EstadisticasView(usuario: me, propia: true) }
                            else { Invitacion(icono: "chart.bar", titulo: "Tus estadísticas", texto: "Entra para ver la media de tus vueltas, tus birdies y tu mejor golpe.", boton: "Entrar") { acceso = .entrar }.padding(.horizontal, -16) }
                        }
                    }
                    .padding(.horizontal, 16)

                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await cuenta.sincronizar(); await social.cargar(); await red.cargar() }
            .task { await red.cargar() }
            .navigationDestination(for: Jugador.self) { JugadorView(jugador: $0) }
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .navigationDestination(for: Partida.self) { PartidaView(partida: $0) }
            .sheet(item: $acceso) { AccesoView(modo: $0) }
            .fullScreenCover(isPresented: $perfilJugador) { PerfilJugadorForm() }
        }
    }

    private var nombre: String { social.yo?.nombre ?? cuenta.usuario?.email?.components(separatedBy: "@").first ?? "Tu perfil" }

    /// Arriba: tu nombre y el engranaje de ajustes (como Instagram).
    private var barraSuperior: some View {
        HStack {
            Text(cuenta.usuario == nil ? "Perfil" : social.yo?.usuario ?? nombre).font(Tema.sans(22, .bold)).foregroundStyle(Tema.crema).lineLimit(1)
            Spacer()
            NavigationLink { AjustesView() } label: {
                Image(systemName: "gearshape").font(.system(size: 20, weight: .semibold)).foregroundStyle(Tema.crema)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Ajustes")
        }
        .padding(.horizontal, 16)
    }

    private func cabecera(partidas: Int, favoritos: Int) -> some View {
        let hcp = social.yo?.hcp ?? perfil.handicap
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 18) {
                Button { if cuenta.usuario == nil { acceso = .entrar } else { perfilJugador = true } } label: {
                    Group {
                        if cuenta.usuario == nil {
                            Image(systemName: "person.fill").font(.system(size: 34)).foregroundStyle(Tema.crema)
                                .frame(width: 86, height: 86).background(Tema.acento, in: Circle())
                        } else {
                            AvatarMini(jugador: social.yo ?? Jugador(user_id: "", nombre: nombre), tam: 86)
                        }
                    }
                    .overlay(Circle().strokeBorder(Tema.oroClaro, lineWidth: 2).padding(-4))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(cuenta.usuario == nil ? "Entrar" : "Cambiar foto de perfil")

                HStack(spacing: 0) {
                    cifra(red.misCifras?.partidas ?? partidas, "Partidas") { seccion = .partidas }
                    if let me = social.miId {
                        NavigationLink { ListaSeguidoresView(id: me, nombre: nombre, seguidores: true) } label: { etiquetaCifra(red.misCifras?.seguidores ?? 0, "Seguidores") }
                            .buttonStyle(.plain)
                        NavigationLink { ListaSeguidoresView(id: me, nombre: nombre, seguidores: false) } label: { etiquetaCifra(red.misCifras?.siguiendo ?? 0, "Siguiendo") }
                            .buttonStyle(.plain)
                    } else {
                        cifra(0, "Seguidores") { acceso = .entrar }
                        cifra(0, "Siguiendo") { acceso = .entrar }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(cuenta.usuario == nil ? "Invitado" : nombre).font(Tema.serif(26)).foregroundStyle(Tema.superficie)
                let linea = [social.yo?.provincia ?? perfil.provincias.first, perfil.federacion.map { "Federado en \($0)" }].compactMap { $0 }
                if !linea.isEmpty { Text(linea.joined(separator: " · ")).font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.75)) }
                HStack(spacing: 6) {
                    Text("HÁNDICAP").font(Tema.sans(11, .bold)).tracking(1.2).foregroundStyle(Tema.oroClaro)
                    Text(hcp.map(PerfilStore.formatoHcp) ?? "sin indicar").font(Tema.sans(15, .bold)).foregroundStyle(Tema.crema)
                }
                .padding(.top, 4)
                if let bio = social.yo?.bio, !bio.isEmpty { Text(bio).font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.9)).padding(.top, 2) }
            }
        }
        .padding(.horizontal, 16)
    }

    private func cifra(_ n: Int, _ t: String, _ accion: @escaping () -> Void) -> some View {
        Button(action: accion) { etiquetaCifra(n, t) }.buttonStyle(.plain)
    }

    private func etiquetaCifra(_ n: Int, _ t: String) -> some View {
        VStack(spacing: 2) {
            Text("\(n)").font(Tema.sans(20, .bold)).foregroundStyle(Tema.crema)
            Text(t).font(Tema.sans(13)).foregroundStyle(Tema.crema.opacity(0.75))
        }
        .frame(maxWidth: .infinity).contentShape(Rectangle())
    }

    @ViewBuilder private var botones: some View {
        HStack(spacing: 8) {
            if cuenta.usuario == nil {
                botonPerfil("Entrar", lleno: true) { acceso = .entrar }
                botonPerfil("Crear cuenta", lleno: false) { acceso = .crear }
            } else {
                botonPerfil("Editar perfil", lleno: false) { perfilJugador = true }
                NavigationLink { DatosGolfistaView() } label: { etiquetaBoton("Perfil de golfista", lleno: false) }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
    }

    private func botonPerfil(_ t: String, lleno: Bool, _ a: @escaping () -> Void) -> some View {
        Button(action: a) { etiquetaBoton(t, lleno: lleno) }.buttonStyle(.plain)
    }

    private func etiquetaBoton(_ t: String, lleno: Bool) -> some View {
        Text(t).font(Tema.sans(14, .semibold)).foregroundStyle(lleno ? Tema.tinta : Tema.crema)
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(lleno ? Tema.arena : Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: Contenido de cada pestaña

    @ViewBuilder private func contenidoPartidas(_ proximas: [Partida]) -> some View {
        if !social.conectado {
            Invitacion(icono: "person.2", titulo: "Juega con otros golfistas", texto: "Entra para apuntarte a partidas, publicar las tuyas y jugarlas con marcador.", boton: "Entrar") { acceso = .entrar }
                .padding(.horizontal, -16)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                if proximas.isEmpty {
                    Invitacion(icono: "flag", titulo: "No tienes partidas próximas", texto: "Publica dónde y cuándo juegas, o apúntate a una abierta.", boton: "Ver partidas") { nav.pestana = .partidas }
                        .padding(.horizontal, -16)
                } else {
                    ListaPartidas(partidas: Array(proximas.prefix(5))).padding(.horizontal, -16)
                }
                NavigationLink { PartidasJugadasView() } label: { filaEnlace("flag.2.crossed", "Partidas jugadas", "Las que habéis terminado con marcador") }.buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private func contenidoFavoritos(_ lista: [Torneo]) -> some View {
        if lista.isEmpty {
            Invitacion(icono: "star", titulo: "Aún no tienes favoritos", texto: "Pulsa «Guardar» en cualquier torneo y lo tendrás aquí, también en la web.", boton: "Explorar torneos") { nav.explorar() }
                .padding(.horizontal, -16)
        } else {
            VStack(spacing: 0) {
                ForEach(lista) { t in
                    NavigationLink(value: t) { FilaTorneo(torneo: t) }.buttonStyle(.plain)
                    if t.id != lista.last?.id { Linea() }
                }
            }
            .tarjetaCrema(radio: 22)
        }
    }

    @ViewBuilder private var contenidoSiguiendo: some View {
        let t = perfil.provincias.map { ("map", $0) } + perfil.clubs.map { ("flag", $0) }
        VStack(alignment: .leading, spacing: 10) {
            if t.isEmpty {
                Invitacion(icono: "flag", titulo: "Sigue tu club o tu provincia", texto: "Sus torneos te aparecerán en Inicio nada más publicarse.", boton: "Elegir") {}
                    .padding(.horizontal, -16).allowsHitTesting(false)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(t.enumerated()), id: \.offset) { k, x in
                        HStack(spacing: 12) {
                            Image(systemName: x.0).foregroundStyle(Tema.acento).frame(width: 20)
                            Text(x.1).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                            Spacer()
                        }
                        .padding(.horizontal, 18).padding(.vertical, 13)
                        if k < t.count - 1 { Linea() }
                    }
                }
                .tarjetaCrema(radio: 22)
            }
            NavigationLink { SiguiendoView() } label: { filaEnlace("slider.horizontal.3", "Gestionar lo que sigues", "Añadir o quitar clubes y provincias") }.buttonStyle(.plain)
        }
    }

    private func filaEnlace(_ icono: String, _ titulo: String, _ detalle: String) -> some View {
        FilaContenido(icono: icono, titulo: titulo, detalle: detalle).tarjetaCrema(radio: 18)
    }
}

/// Ajustes, detrás del engranaje del perfil y ordenados por grupos (como Instagram).
struct AjustesView: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var cuenta: CuentaStore
    @Environment(\.openURL) private var abrir
    @State private var perfilJugador = false
    @State private var acceso: AccesoView.Modo?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Ajustes").font(Tema.serif(32)).foregroundStyle(Tema.superficie).padding(.horizontal, 8)

                Panel(titulo: "Tu cuenta") {
                    Fila(icono: "person.crop.circle", titulo: "Cuenta", detalle: cuenta.usuario?.email ?? "Sin entrar") {
                        ScrollView { CuentaPanel().padding(16) }.fondoWeb().navigationTitle("Cuenta").navigationBarTitleDisplayMode(.inline)
                    }
                    if social.conectado {
                        Linea()
                        Button { perfilJugador = true } label: {
                            FilaContenido(icono: "person.2", titulo: "Perfil de jugador", detalle: social.tienePerfil ? "Nombre, foto y hándicap que ven en Partidas" : "Créalo para jugar con otros")
                        }.buttonStyle(.plain)
                    }
                    Linea()
                    Fila(icono: "figure.golf", titulo: "Perfil de golfista", detalle: "Hándicap, edad y federación: para «Encajan contigo»") { DatosGolfistaView() }
                }

                Panel(titulo: "Avisos") {
                    Fila(icono: "bell", titulo: "Notificaciones", detalle: "Inscripciones, torneos y partidas") { AvisosView() }
                }

                Panel(titulo: "Información") {
                    Button { abrir(DataStore.base) } label: { FilaContenido(icono: "safari", titulo: "banderin.es", detalle: "La web de Banderín", externo: true) }.buttonStyle(.plain)
                    Linea()
                    Button { abrir(URL(string: "https://banderin.es/#aviso-legal")!) } label: { FilaContenido(icono: "doc.text", titulo: "Aviso legal", detalle: "Quién está detrás de Banderín", externo: true) }.buttonStyle(.plain)
                    Linea()
                    Button { abrir(URL(string: "https://banderin.es/#privacidad")!) } label: { FilaContenido(icono: "lock", titulo: "Privacidad", detalle: "Qué datos guardamos y para qué", externo: true) }.buttonStyle(.plain)
                }

                if cuenta.usuario == nil {
                    BotonPrincipal(titulo: "Entrar o crear cuenta") { acceso = .entrar }
                }
                Text("Banderín · versión \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")")
                    .font(Tema.sans(12)).foregroundStyle(Tema.crema.opacity(0.5)).frame(maxWidth: .infinity)
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $perfilJugador) { PerfilJugadorForm() }
        .sheet(item: $acceso) { AccesoView(modo: $0) }
    }
}

/// Cifra grande con texto, como en los perfiles de las apps deportivas.
private struct Cifra: View {
    let n: Int, texto: String
    let accion: () -> Void
    var body: some View { Button(action: accion) { CifraEtiqueta(n: n, texto: texto) }.buttonStyle(.plain) }
}

private struct CifraEtiqueta: View {
    let n: Int, texto: String
    var body: some View {
        VStack(spacing: 2) {
            Text("\(n)").font(Tema.serif(28)).foregroundStyle(Tema.tinta)
            Text(texto).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .tarjetaCrema(radio: 18)
    }
}

private struct Fila<D: View>: View {
    let icono: String, titulo: String, detalle: String
    @ViewBuilder let destino: () -> D
    var body: some View {
        NavigationLink { destino() } label: { FilaContenido(icono: icono, titulo: titulo, detalle: detalle) }.buttonStyle(.plain)
    }
}

private struct FilaContenido: View {
    let icono: String, titulo: String, detalle: String
    var externo = false
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icono).font(.system(size: 16, weight: .semibold)).foregroundStyle(Tema.acento).frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                Text(detalle).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
            }
            Spacer()
            Image(systemName: externo ? "arrow.up.right" : "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Tema.apagado)
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

/// Torneos guardados con la estrella (los mismos que «Guardados» en la web).
struct FavoritosView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var nav: Navegacion
    var body: some View {
        let hoy = Fecha.hoy
        let lista = datos.torneos.filter { $0.fin >= hoy && perfil.estaGuardado($0) }.sorted { $0.s < $1.s }
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Favoritos").font(Tema.serif(32)).foregroundStyle(Tema.superficie).padding(.horizontal, 8)
                if lista.isEmpty {
                    Invitacion(icono: "star", titulo: "Aún no tienes favoritos", texto: "Pulsa «Guardar» en cualquier torneo y lo tendrás aquí, también en la web.", boton: "Explorar torneos") { nav.explorar() }
                        .padding(.horizontal, -16)
                } else {
                    VStack(spacing: 0) {
                        ForEach(lista) { t in
                            NavigationLink(value: t) { FilaTorneo(torneo: t) }.buttonStyle(.plain)
                            if t.id != lista.last?.id { Linea() }
                        }
                    }
                    .tarjetaCrema(radio: 22)
                }
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationBarTitleDisplayMode(.inline)
    }
}
