import SwiftUI

/// Explorar: la lista de torneos o el mapa, con un botón flotante para cambiar (como las apps de mapas).
struct ExplorarView: View {
    @EnvironmentObject var nav: Navegacion

    var body: some View {
        ZStack(alignment: .bottom) {
            if nav.explorarEnMapa { MapaView() } else { TorneosView() }
            Button {
                withAnimation(.snappy) { nav.explorarEnMapa.toggle() }
            } label: {
                Label(nav.explorarEnMapa ? "Lista" : "Mapa", systemImage: nav.explorarEnMapa ? "list.bullet" : "map")
                    .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                    .padding(.horizontal, 20).padding(.vertical, 12)
                    .background(Tema.tinta, in: Capsule())
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 14)
            .sensoryFeedback(.selection, trigger: nav.explorarEnMapa)
            .accessibilityLabel(nav.explorarEnMapa ? "Ver como lista" : "Ver en el mapa")
        }
    }
}
