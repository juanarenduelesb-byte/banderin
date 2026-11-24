import SwiftUI

@main
struct BanderinApp: App {
    @StateObject private var datos = DataStore()
    @StateObject private var perfil = PerfilStore()
    @StateObject private var cuenta = CuentaStore()
    @Environment(\.scenePhase) private var fase

    init() { Tema.registrarFuentes() }

    var body: some Scene {
        WindowGroup {
            RaizView()
                .environmentObject(datos)
                .environmentObject(perfil)
                .environmentObject(cuenta)
                .tint(Tema.acento)
                .preferredColorScheme(.dark)
                .task {
                    cuenta.conectar(perfil)
                    async let a: Void = datos.refrescar()
                    async let b: Void = cuenta.sincronizar()
                    _ = await (a, b)
                }
                .onChange(of: fase) { _, nueva in
                    // Al volver a la app se traen los torneos del día y lo que se haya cambiado en la web.
                    if nueva == .active { Task { await datos.refrescar() }; Task { await cuenta.sincronizar() } }
                }
        }
    }
}

struct RaizView: View {
    var body: some View {
        TabView {
            TorneosView()
                .tabItem { Label("Torneos", systemImage: "list.bullet.rectangle") }
            MapaView()
                .tabItem { Label("Mapa", systemImage: "map") }
            ResultadosView()
                .tabItem { Label("Resultados", systemImage: "trophy") }
            SiguiendoView()
                .tabItem { Label("Siguiendo", systemImage: "star") }
            PerfilView()
                .tabItem { Label("Perfil", systemImage: "person") }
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
