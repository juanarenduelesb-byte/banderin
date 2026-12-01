import SwiftUI

/// Ajustes de notificaciones: permiso, qué avisos quieres y cuántos hay programados.
struct AvisosView: View {
    @EnvironmentObject var avisos: AvisosStore
    @EnvironmentObject var cuenta: CuentaStore
    @EnvironmentObject var social: SocialStore
    @Environment(\.openURL) private var abrir
    @Environment(\.scenePhase) private var fase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Antetitulo(texto: "Notificaciones")
                    Text("Que no se te escape ninguno.").font(Tema.serif(30)).foregroundStyle(Tema.superficie)
                    Text("Te avisamos de lo que importa de tus favoritos y tus partidas. Nada de publicidad.")
                        .font(Tema.sans(15)).foregroundStyle(Tema.superficie.opacity(0.75))
                }
                .padding(.horizontal, 8).padding(.top, 8)

                switch avisos.permiso {
                case .authorized, .provisional, .ephemeral:
                    Label(avisos.programados == 0 ? "Activadas. Guarda torneos para recibir avisos." : "Activadas · \(avisos.programados) avisos programados",
                          systemImage: "bell.badge.fill")
                        .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.arena).padding(.horizontal, 8)
                case .denied:
                    Invitacion(icono: "bell.slash", titulo: "Las tienes desactivadas",
                               texto: "Actívalas en los Ajustes del iPhone para recibir los avisos.",
                               boton: "Abrir Ajustes") { if let u = URL(string: UIApplication.openNotificationSettingsURLString) { abrir(u) } }
                        .padding(.horizontal, -16)
                default:
                    Invitacion(icono: "bell", titulo: "Activa las notificaciones",
                               texto: "Te avisaremos cuando abra o cierre la inscripción de tus favoritos y antes de tus partidas.",
                               boton: "Activar") { Task { await avisos.pedirPermiso() } }
                        .padding(.horizontal, -16)
                }

                Panel(titulo: "Torneos favoritos") {
                    fila(.abre); Linea(); fila(.cierra); Linea(); fila(.torneo)
                }
                Panel(titulo: "Tus partidas") {
                    fila(.partida)
                }

                if social.conectado {
                    Panel(titulo: "Banderín Social, al instante") {
                        ForEach(Array(AvisosStore.Push.allCases.enumerated()), id: \.element) { i, t in
                            if i > 0 { Linea() }
                            filaPush(t)
                        }
                        Linea()
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Partidas cerca: dónde").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                Text("Tus clubes salen de tu perfil de jugador").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                            }
                            Spacer()
                            Picker("Zona", selection: Binding(get: { avisos.zona }, set: { z in Task { await avisos.cambiar(zona: z, cuenta) } })) {
                                ForEach(AvisosStore.Zona.allCases) { Text($0.titulo).tag($0) }
                            }
                            .labelsHidden().tint(Tema.acento)
                        }
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .disabled(!permitido || avisos.pushApagados.contains(.cerca))
                    }
                }

                Panel(titulo: "Sonido") {
                    ForEach(Array(AvisosStore.Sonido.allCases.enumerated()), id: \.element) { i, so in
                        if i > 0 { Linea() }
                        Button {
                            Task { await avisos.cambiar(sonido: so, cuenta) }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: so == .normal ? "iphone" : so == .putt ? "flag.fill" : "figure.golf")
                                    .font(.system(size: 17, weight: .semibold)).foregroundStyle(Tema.acento).frame(width: 26)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(so.titulo + (so == .drive ? " · predeterminado" : "")).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                    Text(so.detalle).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                                }
                                Spacer()
                                Image(systemName: avisos.sonido == so ? "checkmark.circle.fill" : "play.circle")
                                    .font(.system(size: 22)).foregroundStyle(avisos.sonido == so ? Tema.acento : Tema.apagado)
                            }
                            .contentShape(Rectangle())
                            .padding(.horizontal, 18).padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(avisos.sonido == so ? .isSelected : [])
                        .accessibilityHint("Lo elige y lo hace sonar")
                    }
                }
                Text("Al tocar un sonido lo oyes (si el iPhone no está en silencio). Las notificaciones de Social de otras personas llegan con el sonido que tú elijas.")
                    .font(Tema.sans(13)).foregroundStyle(Tema.superficie.opacity(0.6)).padding(.horizontal, 8)
                Text("Los avisos por correo de la web (banderin.es) son aparte y se gestionan allí.")
                    .font(Tema.sans(13)).foregroundStyle(Tema.superficie.opacity(0.6)).padding(.horizontal, 8)
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: fase) { _, f in if f == .active { Task { await avisos.actualizarPermiso() } } }
        .task { await avisos.cargarPreferencias(cuenta) }
    }

    private var permitido: Bool { avisos.permiso == .authorized || avisos.permiso == .provisional }

    private func filaPush(_ t: AvisosStore.Push) -> some View {
        Toggle(isOn: Binding(get: { !avisos.pushApagados.contains(t) }, set: { on in Task { await avisos.cambiar(t, activo: on, cuenta) } })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(t.titulo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                Text(t.detalle).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
            }
        }
        .tint(Tema.acento)
        .padding(.horizontal, 18).padding(.vertical, 12)
        .disabled(!permitido)
    }

    private func fila(_ t: AvisosStore.Tipo) -> some View {
        Toggle(isOn: Binding(get: { avisos.activos.contains(t) }, set: { on in
            if on { avisos.activos.insert(t) } else { avisos.activos.remove(t) }
        })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(t.titulo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                Text(t.detalle).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
            }
        }
        .tint(Tema.acento)
        .padding(.horizontal, 18).padding(.vertical, 12)
        .disabled(!(avisos.permiso == .authorized || avisos.permiso == .provisional))
    }
}
