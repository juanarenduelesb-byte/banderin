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
    @State private var editando = false
    @State private var corrigiendo = false
    @State private var imagen: Image?

    var body: some View {
        let autor = social.jugadores[item.autor]
        let e = datos.estado
        let i = e.jugadores.firstIndex { $0.u == item.autor } ?? 0
        VStack(alignment: .leading, spacing: 0) {
            cabecera(autor)
            if let pie = item.nota, !pie.isEmpty {
                Text(pie).font(Tema.sans(15)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 16).padding(.bottom, 10)
            }
            NavigationLink { CargarPartida(id: item.partida) } label: { lamina(e, i) }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
            reacciones
        }
        .tarjetaCrema(radio: 24)
        .confirmationDialog("¿Eliminar esta vuelta?", isPresented: $confirmarBorrar, titleVisibility: .visible) {
            Button("Eliminar para siempre", role: .destructive) { Task { try? await red.borrar(item.partida) } }
        } message: { Text("Se borran la tarjeta, los golpes, los me gusta y los comentarios. No se puede deshacer.") }
        .navigationDestination(isPresented: $corrigiendo) { CargarJuego(id: item.partida) }
        .sheet(isPresented: $editando) {
            EditarPie(texto: item.nota ?? "") { t in try await red.editarPie(item.partida, t) }
                .presentationDetents([.medium])
        }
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
                        HStack(spacing: 4) {
                            Text(autor?.usuario ?? autor?.nombre ?? "Jugador").font(Tema.sans(17, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                            if autor?.verificado == true { Verificado(tam: 16) }
                        }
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
            if item.autor == social.miId { menu }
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

    /// La lámina tal cual sale en el feed, como imagen para enviar (no como enlace).
    @MainActor private func generarImagen() {
        let e = datos.estado, i = e.jugadores.firstIndex { $0.u == item.autor } ?? 0
        let r = ImageRenderer(content: lamina(e, i).frame(width: 390).padding(12).background(Tema.crema))
        r.scale = 3
        if let ui = r.uiImage { imagen = Image(uiImage: ui) }
    }

    /// Tres puntos (solo en tus publicaciones): en el feed o solo en tu perfil, editar el pie y eliminar.
    private var menu: some View {
        let enFeed = item.oculta != true
        return Menu {
            Section("Quién la ve") {
                Button { cambiar(true) } label: { Label("En el feed", systemImage: enFeed ? "checkmark" : "globe") }
                Button { cambiar(false) } label: { Label("Solo mi perfil", systemImage: enFeed ? "lock" : "checkmark") }
            }
            Button { corrigiendo = true } label: { Label("Editar la vuelta", systemImage: "square.and.pencil") }
            Button { editando = true } label: { Label(item.nota?.isEmpty == false ? "Editar el texto" : "Añadir un texto", systemImage: "text.bubble") }
            Button(role: .destructive) { confirmarBorrar = true } label: { Label("Eliminar vuelta", systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis").font(.system(size: 18, weight: .bold)).foregroundStyle(Tema.tinta)
                .frame(width: 36, height: 36).contentShape(Rectangle())
        }
        .disabled(ocupado)
        .accessibilityLabel("Opciones de la publicación")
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
                Spacer()
                if let imagen {
                    ShareLink(item: imagen, preview: SharePreview("Mi vuelta en \(item.campo)", image: imagen)) {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 21, weight: .semibold)).foregroundStyle(Tema.tinta)
                    }
                    .accessibilityLabel("Compartir la tarjeta como imagen")
                }
            }
            .buttonStyle(.plain)
            .task(id: "\(item.partida)\(datos.golpes.count)") { generarImagen() }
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


/// Escribir o cambiar el texto que acompaña a la tarjeta.
struct EditarPie: View {
    @Environment(\.dismiss) private var cerrar
    @State var texto: String
    let guardar: (String) async throws -> Void
    @State private var ocupado = false
    @State private var error: String?
    @FocusState private var foco: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 10) {
                TextField("Cuenta algo de la vuelta…", text: $texto, axis: .vertical)
                    .lineLimit(3...8).font(Tema.sans(17)).foregroundStyle(Tema.tinta).focused($foco)
                    .padding(14).background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Tema.linea))
                    .onChange(of: texto) { _, v in if v.count > 280 { texto = String(v.prefix(280)) } }
                HStack {
                    if let error { Text(error).font(Tema.sans(13)).foregroundStyle(Tema.critico) }
                    Spacer()
                    Text("\(texto.count)/280").font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                }
                Spacer()
            }
            .padding(18)
            .background(Tema.crema)
            .environment(\.colorScheme, .light)
            .toolbarColorScheme(.light, for: .navigationBar)
            .navigationTitle("Texto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() }.tint(Tema.tinta) }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        ocupado = true
                        Task {
                            do { try await guardar(texto); cerrar() } catch { self.error = SocialStore.mensaje(error) }
                            ocupado = false
                        }
                    }
                    .fontWeight(.semibold).tint(Tema.acento).disabled(ocupado)
                }
            }
            .onAppear { foco = true }
        }
    }
}
