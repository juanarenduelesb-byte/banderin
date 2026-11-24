import SwiftUI

/// Perfil: todo lo tuyo en un sitio. Tu tarjeta de golfista (hándicap, provincia), tus partidas,
/// favoritos, lo que sigues, lo que has jugado y, al final, los ajustes.
struct PerfilView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var cuenta: CuentaStore
    @EnvironmentObject var nav: Navegacion
    @Environment(\.openURL) private var abrir
    @State private var acceso: AccesoView.Modo?
    @State private var perfilJugador = false

    var body: some View {
        NavigationStack {
            let hoy = Fecha.hoy
            let favoritos = datos.torneos.filter { $0.fin >= hoy && perfil.estaGuardado($0) }
            let proximas = social.proximasMias
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    tarjeta
                    HStack(spacing: 10) {
                        Cifra(n: proximas.count, texto: "Partidas") { nav.pestana = .partidas }
                        NavigationLink { FavoritosView() } label: { CifraEtiqueta(n: favoritos.count, texto: "Favoritos") }.buttonStyle(.plain)
                        NavigationLink { ResultadosView() } label: { CifraEtiqueta(n: perfil.jugados.count, texto: "Jugados") }.buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)

                    if !proximas.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Antetitulo(texto: "Tus próximas partidas")
                                Spacer()
                                Button("Ver todas") { nav.pestana = .partidas }.font(Tema.sans(14, .semibold)).foregroundStyle(Tema.oroClaro)
                            }
                            .padding(.horizontal, 24)
                            ListaPartidas(partidas: Array(proximas.prefix(3)))
                        }
                    }

                    Panel(titulo: "Lo tuyo") {
                        Fila(icono: "star", titulo: "Favoritos", detalle: favoritos.isEmpty ? "Guarda torneos con la estrella" : "\(favoritos.count) torneos") { FavoritosView() }
                        Linea()
                        Fila(icono: "flag", titulo: "Siguiendo", detalle: seguidos) { SiguiendoView() }
                        Linea()
                        Fila(icono: "trophy", titulo: "Historial y resultados", detalle: perfil.jugados.isEmpty ? "Marca los torneos que has jugado" : "\(perfil.jugados.count) jugados") { ResultadosView() }
                    }
                    .padding(.horizontal, 16)

                    Panel(titulo: "Ajustes") {
                        Fila(icono: "bell", titulo: "Notificaciones", detalle: "Inscripciones, torneos y partidas") { AvisosView() }
                        Linea()
                        Fila(icono: "figure.golf", titulo: "Perfil de golfista", detalle: "Hándicap, edad y federación: para «Encajan contigo»") { DatosGolfistaView() }
                        if social.conectado {
                            Linea()
                            Button { perfilJugador = true } label: {
                                FilaContenido(icono: "person.2", titulo: "Perfil de jugador", detalle: social.tienePerfil ? "Lo que ven en Partidas" : "Créalo para jugar con otros")
                            }.buttonStyle(.plain)
                        }
                        Linea()
                        Fila(icono: "person.crop.circle", titulo: "Cuenta", detalle: cuenta.usuario?.email ?? "Sin entrar") {
                            ScrollView { CuentaPanel().padding(16) }.fondoWeb().navigationTitle("Cuenta").navigationBarTitleDisplayMode(.inline)
                        }
                        Linea()
                        Button { abrir(DataStore.base) } label: { FilaContenido(icono: "safari", titulo: "banderin.es", detalle: "Aviso legal, privacidad y fuentes", externo: true) }.buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)

                    Color.clear.frame(height: 20)
                }
                .padding(.top, 8)
            }
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await cuenta.sincronizar(); await social.cargar() }
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .navigationDestination(for: Partida.self) { PartidaView(partida: $0) }
            .sheet(item: $acceso) { AccesoView(modo: $0) }
            .sheet(isPresented: $perfilJugador) { PerfilJugadorForm() }
        }
    }

    private var seguidos: String {
        let t = perfil.provincias + perfil.clubs
        return t.isEmpty ? "Clubes y provincias que te interesan" : t.prefix(3).joined(separator: ", ") + (t.count > 3 ? "…" : "")
    }

    /// La tarjeta de arriba: quién eres y tu hándicap, bien grande.
    @ViewBuilder private var tarjeta: some View {
        let nombre = social.yo?.nombre ?? cuenta.usuario?.email?.components(separatedBy: "@").first ?? "Tu perfil"
        let hcp = social.yo?.hcp ?? perfil.handicap
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                if cuenta.usuario == nil {
                    Image(systemName: "person.fill").font(.system(size: 26)).foregroundStyle(Tema.crema)
                        .frame(width: 60, height: 60).background(Tema.acento, in: Circle())
                } else {
                    Button { perfilJugador = true } label: {
                        AvatarMini(jugador: social.yo ?? Jugador(user_id: "", nombre: nombre), tam: 60)
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "camera.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(Tema.tinta)
                                    .frame(width: 22, height: 22).background(Tema.arena, in: Circle())
                                    .overlay(Circle().strokeBorder(Tema.crema, lineWidth: 2))
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Cambiar foto de perfil")
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(nombre).font(Tema.serif(28)).foregroundStyle(Tema.tinta).lineLimit(1)
                    Text([social.yo?.provincia ?? perfil.provincias.first, perfil.federacion.map { "Federado en \($0)" }].compactMap { $0 }.joined(separator: " · "))
                        .font(Tema.sans(14)).foregroundStyle(Tema.apagado).lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            HStack(alignment: .lastTextBaseline) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("HÁNDICAP").font(Tema.sans(12, .semibold)).tracking(1.4).foregroundStyle(Tema.oro)
                    if let hcp { Text(PerfilStore.formatoHcp(hcp)).font(Tema.serif(46)).foregroundStyle(Tema.tinta) }
                    else { Text("Sin indicar").font(Tema.serif(26)).foregroundStyle(Tema.apagado).padding(.top, 4) }
                }
                Spacer()
                if cuenta.usuario == nil {
                    Button("Entrar") { acceso = .entrar }.buttonStyle(.borderedProminent).tint(Tema.acento).font(Tema.sans(15, .semibold))
                } else {
                    NavigationLink("Editar") { DatosGolfistaView() }.font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                }
            }
            if cuenta.usuario == nil {
                Text("Entra con tu cuenta de banderin.es para tenerlo todo igual en la web y en el teléfono.")
                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
            }
        }
        .padding(20)
        .tarjetaCrema()
        .padding(.horizontal, 16)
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
