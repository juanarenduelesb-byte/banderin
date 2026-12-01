import SwiftUI

/// Una partida jugada en el feed, como publicación: quién, dónde y cuándo; la tarjeta en grande con la
/// marca de Banderín, el resultado y los 18 hoyos; y debajo me gusta y comentarios.
struct PublicacionFeed: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    let item: ItemFeed
    let datos: DatosTarjeta
    let comentar: () -> Void
    /// En tu perfil: debajo, publicar en el feed, dejarla solo en tu perfil o eliminarla.
    var gestion = false
    @State private var latido = false
    @State private var confirmarBorrar = false
    @State private var ocupado = false

    var body: some View {
        let autor = social.jugadores[item.autor]
        let e = datos.estado
        let i = e.jugadores.firstIndex { $0.u == item.autor } ?? 0
        VStack(alignment: .leading, spacing: 0) {
            cabecera(autor)
            NavigationLink { CargarPartida(id: item.partida) } label: { lamina(e, i) }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
            reacciones
            if gestion && item.autor == social.miId { opciones }
        }
        .tarjetaCrema(radio: 24)
        .confirmationDialog("¿Eliminar esta vuelta?", isPresented: $confirmarBorrar, titleVisibility: .visible) {
            Button("Eliminar para siempre", role: .destructive) { Task { try? await red.borrar(item.partida) } }
        } message: { Text("Se borran la tarjeta, los golpes, los me gusta y los comentarios. No se puede deshacer.") }
        .sensoryFeedback(.impact(weight: .light), trigger: latido)
    }

    // MARK: Quién, dónde, cuándo

    private func cabecera(_ autor: Jugador?) -> some View {
        HStack(alignment: .center, spacing: 12) {
            NavigationLink(value: autor ?? Jugador(user_id: item.autor, nombre: "Jugador")) {
                HStack(spacing: 12) {
                    AvatarMini(jugador: autor, tam: 46)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(autor?.nombre ?? "Jugador").font(Tema.sans(17, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                        Text(item.campo).font(Tema.sans(14, .semibold)).foregroundStyle(Tema.acento).lineLimit(1)
                        Text(Fecha.corta(item.fecha) + (RedFecha.hace(item.cuando).map { " · \($0)" } ?? ""))
                            .font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                    }
                }
            }
            .buttonStyle(.plain)
            Spacer(minLength: 0)
            if item.oculta == true {
                Label("Solo para ti", systemImage: "lock.fill").font(Tema.sans(11, .semibold)).foregroundStyle(Tema.apagado)
                    .padding(.horizontal, 8).padding(.vertical, 4).background(Tema.tinte, in: Capsule())
            }
            if item.autor != social.miId && red.estado(de: item.autor) == nil {
                BotonSeguir(id: item.autor, compacto: true).frame(width: 92)
            }
        }
        .padding(14)
    }

    // MARK: La lámina: resultado y 18 hoyos

    private func lamina(_ e: EstadoJuego, _ i: Int) -> some View {
        let jug = (0..<18).filter { e.g(i, $0) != nil }
        let bruto = jug.reduce(0) { $0 + (e.g(i, $1) ?? 0) }
        let pts = jug.reduce(0) { $0 + (e.puntos(i, $1) ?? 0) }
        let parTotal = e.par.reduce(0, +)
        let barras = e.jugadores[i].b
        let detalle = ["\(jug.count == 18 ? 18 : jug.count) hoyos", "par \(parTotal)", barras.map { "barras \($0.lowercased())" }].compactMap { $0 }
        return VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Color(hex: 0x2B6E4A), Color(hex: 0x163D2B)], startPoint: .topLeading, endPoint: .bottomTrailing)
                GreenDibujo(semilla: item.partida).opacity(0.12).blendMode(.screen)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Spacer()
                        HStack(spacing: 5) {
                            Banderin(color: Tema.crema)
                            Text("banderín").font(Tema.logo(15)).foregroundStyle(Tema.crema)
                        }
                        .opacity(0.9)
                    }
                    Spacer(minLength: 26)
                    Text(Fecha.corta(item.fecha).uppercased()).font(Tema.sans(11, .bold)).tracking(1.2).foregroundStyle(Tema.crema.opacity(0.85))
                    HStack(alignment: .bottom, spacing: 10) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(e.campo?.nombre.ifEmpty(item.campo) ?? item.campo).font(Tema.sans(20, .bold)).foregroundStyle(Tema.crema)
                                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                            Text(detalle.joined(separator: " · ").uppercased()).font(Tema.sans(11, .semibold)).tracking(0.6).foregroundStyle(Tema.crema.opacity(0.85))
                            Text(e.fmt.nombre.uppercased()).font(Tema.sans(10, .bold)).tracking(1).foregroundStyle(Tema.crema)
                                .padding(.horizontal, 8).padding(.vertical, 4).background(Color.white.opacity(0.18), in: Capsule()).padding(.top, 4)
                        }
                        Spacer(minLength: 0)
                        HStack(alignment: .top, spacing: 2) {
                            Text("\(bruto)").font(.system(size: 50, weight: .bold, design: .rounded)).foregroundStyle(Tema.crema)
                            Text("\(pts)").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(Tema.oroClaro).padding(.top, 6)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(bruto) golpes, \(pts) puntos")
                    }
                    if e.n > 1, let r = datos.resultado {
                        Text(r.replacingOccurrences(of: "^[^·]+· ", with: "", options: .regularExpression))
                            .font(Tema.sans(13, .semibold)).foregroundStyle(Tema.crema).lineLimit(2).padding(.top, 2)
                    }
                }
                .padding(16)
            }
            .frame(minHeight: 200)
            fila(e, i, desde: 0, total: (0..<9).reduce(0) { $0 + (e.g(i, $1) ?? 0) })
            Rectangle().fill(Tema.crema.opacity(0.18)).frame(height: 0.5)
            fila(e, i, desde: 9, total: (9..<18).reduce(0) { $0 + (e.g(i, $1) ?? 0) })
        }
        .background(Color(hex: 0x163D2B))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    /// Nueve hoyos: número arriba y golpes con el símbolo de la tarjeta; el total a la derecha.
    private func fila(_ e: EstadoJuego, _ i: Int, desde: Int, total: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(desde..<(desde + 9), id: \.self) { h in
                VStack(spacing: 3) {
                    Text("\(h + 1)").font(.system(size: 10, weight: .semibold)).foregroundStyle(Tema.crema.opacity(0.7))
                    SimboloGolpe(golpes: e.g(i, h), par: e.par[h])
                }
                .frame(maxWidth: .infinity)
            }
            Rectangle().fill(Tema.crema.opacity(0.25)).frame(width: 0.5, height: 34).padding(.horizontal, 4)
            Text(total > 0 ? "\(total)" : "–").font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(Tema.crema).frame(width: 40)
        }
        .padding(.horizontal, 6).padding(.vertical, 9)
        .background(Color.black.opacity(0.12))
    }

    // MARK: Opciones de tu partida (en tu perfil)

    private var opciones: some View {
        let enFeed = item.oculta != true
        return HStack(spacing: 6) {
            opcion("En el feed", "globe", activa: enFeed) { cambiar(true) }
            opcion("Solo mi perfil", "lock", activa: !enFeed) { cambiar(false) }
            Spacer(minLength: 4)
            Button { confirmarBorrar = true } label: {
                Label("Eliminar", systemImage: "trash").font(Tema.sans(13, .semibold)).foregroundStyle(Tema.critico)
                    .padding(.horizontal, 10).padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Eliminar vuelta")
        }
        .padding(.horizontal, 12).padding(.bottom, 12)
        .overlay(alignment: .top) { Rectangle().fill(Tema.linea).frame(height: 0.5).padding(.horizontal, 12).offset(y: -6) }
        .disabled(ocupado)
    }

    private func opcion(_ t: String, _ icono: String, activa: Bool, _ accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Label(t, systemImage: activa ? icono + ".fill" : icono).font(Tema.sans(13, .semibold))
                .foregroundStyle(activa ? Tema.crema : Tema.tinta)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(activa ? Tema.acento : Tema.tinte, in: Capsule())
                .lineLimit(1).fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(activa ? .isSelected : [])
    }

    private func cambiar(_ publicar: Bool) {
        guard (item.oculta != true) != publicar else { return }
        ocupado = true
        Task { try? await red.cambiarVisibilidad(item.partida, publicar: publicar); ocupado = false }
    }

    // MARK: Me gusta y comentarios

    private var reacciones: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 18) {
                Button {
                    let ahora = !item.me_gusta
                    latido.toggle()
                    Task { try? await red.alternarMeGusta(item.partida, ahora: ahora) }
                } label: {
                    Image(systemName: item.me_gusta ? "heart.fill" : "heart").font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(item.me_gusta ? Tema.critico : Tema.tinta)
                        .symbolEffect(.bounce, value: latido)
                }
                .accessibilityLabel(item.me_gusta ? "Quitar me gusta" : "Me gusta")
                Button(action: comentar) {
                    HStack(spacing: 8) {
                        Image(systemName: "bubble.right").font(.system(size: 21, weight: .semibold))
                        Text(item.comentarios == 1 ? "1 comentario" : "\(item.comentarios) comentarios").font(Tema.sans(15, .semibold))
                    }
                    .foregroundStyle(Tema.tinta)
                }
            }
            .buttonStyle(.plain)
            Text(item.likes == 0 ? "Sé el primero en darle me gusta" : item.likes == 1 ? "A 1 golfista le gusta esto" : "A \(item.likes) golfistas les gusta esto")
                .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
        }
        .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 14)
    }
}

/// Golpes de un hoyo en blanco sobre verde: eagle doble círculo, birdie círculo, bogey cuadrado, doble bogey doble cuadrado.
struct SimboloGolpe: View {
    let golpes: Int?
    let par: Int
    var body: some View {
        if let g = golpes {
            let d = g - par
            Text("\(g)").font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(Tema.crema)
                .frame(width: 26, height: 26)
                .background {
                    if d <= -2 { Circle().strokeBorder(Tema.crema, lineWidth: 1.3).padding(-3); Circle().strokeBorder(Tema.crema, lineWidth: 1.3) }
                    else if d == -1 { Circle().strokeBorder(Tema.crema, lineWidth: 1.5) }
                    else if d == 1 { RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(Tema.crema, lineWidth: 1.3) }
                    else if d >= 2 { RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Tema.crema, lineWidth: 1.3).padding(-3); RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Tema.crema, lineWidth: 1.3) }
                }
                .padding(3)
        } else {
            Text("·").foregroundStyle(Tema.crema.opacity(0.4)).frame(width: 26, height: 32)
        }
    }
}
