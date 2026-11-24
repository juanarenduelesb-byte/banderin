import SwiftUI

@main
struct BanderinApp: App {
    @StateObject private var datos = DataStore()
    @StateObject private var perfil = PerfilStore()
    @StateObject private var cuenta: CuentaStore
    @StateObject private var social: SocialStore
    @StateObject private var nav = Navegacion()
    @Environment(\.scenePhase) private var fase

    init() {
        Tema.registrarFuentes()
        let c = CuentaStore()
        _cuenta = StateObject(wrappedValue: c)
        _social = StateObject(wrappedValue: SocialStore(cuenta: c))
    }

    var body: some Scene {
        WindowGroup {
            RaizView()
                .environmentObject(datos)
                .environmentObject(perfil)
                .environmentObject(cuenta)
                .environmentObject(social)
                .environmentObject(nav)
                .tint(Tema.acento)
                .preferredColorScheme(.dark)
                .task {
                    cuenta.conectar(perfil)
                    async let a: Void = datos.refrescar()
                    async let b: Void = cuenta.sincronizar()
                    async let c: Void = social.cargar()
                    _ = await (a, b, c)
                }
                .onChange(of: fase) { _, nueva in
                    // Al volver a la app se traen los torneos del día y lo que se haya cambiado en la web.
                    if nueva == .active { Task { await datos.refrescar() }; Task { await cuenta.sincronizar() }; Task { await social.cargar() } }
                }
                .onChange(of: cuenta.usuario) { _, _ in Task { await social.cargar() } }
        }
    }
}

/// Estado de navegación compartido: qué pestaña está abierta y con qué filtro se abre Explorar.
@MainActor
final class Navegacion: ObservableObject {
    enum Pestana: Hashable { case inicio, explorar, crear, partidas, perfil }
    @Published var pestana: Pestana = .inicio
    @Published var filtroExplorar: Set<FiltroRapido> = []
    @Published var explorarEnMapa = false
    @Published var crear = false
    @Published var torneoParaPartida: Torneo?

    func explorar(_ f: FiltroRapido? = nil, mapa: Bool = false) {
        filtroExplorar = f.map { [$0] } ?? []
        explorarEnMapa = mapa
        pestana = .explorar
    }

    /// Abre «Crear partida», opcionalmente ya con un torneo elegido.
    func crearPartida(torneo: Torneo? = nil) {
        torneoParaPartida = torneo
        crear = true
    }
}

struct RaizView: View {
    @EnvironmentObject var nav: Navegacion
    @EnvironmentObject var social: SocialStore

    var body: some View {
        TabView(selection: Binding(get: { nav.pestana }, set: { nueva in
            // La pestaña central no es una pantalla: abre «Crear partida».
            if nueva == .crear { nav.crearPartida() } else { nav.pestana = nueva }
        })) {
            InicioView()
                .tabItem { Label("Inicio", systemImage: "house") }
                .tag(Navegacion.Pestana.inicio)
            ExplorarView()
                .tabItem { Label("Explorar", systemImage: "magnifyingglass") }
                .tag(Navegacion.Pestana.explorar)
            Color.clear
                .tabItem { Label("Crear", systemImage: "plus.circle.fill") }
                .tag(Navegacion.Pestana.crear)
            PartidasView()
                .tabItem { Label("Partidas", systemImage: "person.2") }
                .tag(Navegacion.Pestana.partidas)
                .badge(social.pendientesMias + social.peticionesAmistad.count)
            PerfilView()
                .tabItem { Label("Perfil", systemImage: "person.crop.circle") }
                .tag(Navegacion.Pestana.perfil)
        }
        .sheet(isPresented: $nav.crear) {
            CrearPartidaView(torneo: nav.torneoParaPartida)
                .presentationDragIndicator(.visible)
        }
    }
}

/// Cabecera flotante con el logotipo, como la barra superior de la web.
struct BarraLogo: View {
    var body: some View {
        HStack(spacing: 8) {
            Banderin(color: Tema.acento).scaleEffect(1.3)
            Text("banderín").font(Tema.logo(22)).foregroundStyle(Tema.tinta)
            Spacer()
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
        .background(Tema.superficie, in: Capsule())
        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Banderín")
    }
}
