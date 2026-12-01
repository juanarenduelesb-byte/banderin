import SwiftUI

// MARK: - Feed de Inicio

/// Feed de la red: partidas jugadas (con resultado, likes y comentarios), partidas abiertas para unirse,
/// torneos por parejas que buscan gente y «Gente que quizá conozcas».
struct FeedView: View {
    @EnvironmentObject var avisos: AvisosStore
    @AppStorage("feed.cartaAvisos") private var cartaAvisosVista = false
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var nav: Navegacion
    @State private var modo: RedStore.Modo = .siguiendo
    @State private var comentando: ItemFeed?
    @State private var acceso: AccesoView.Modo?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !social.conectado {
                Invitacion(icono: "person.2", titulo: "Tu red de golf",
                           texto: "Entra para seguir a otros golfistas, ver sus partidas y resultados, y apuntarte a las que tienen plazas.",
                           boton: "Entrar") { acceso = .entrar }
            } else if !red.disponible {
                Invitacion(icono: "hammer", titulo: "Muy pronto",
                           texto: "La red de Banderín se está activando. Mientras tanto, tienes las partidas abiertas en la pestaña Partidas.",
                           boton: "Ver partidas") { nav.pestana = .partidas }
            } else {
                selectorModo
                if avisos.permiso == .notDetermined && !cartaAvisosVista { cartaAvisos.padding(.horizontal, 16) }
                let items = red.feed[modo] ?? []
                if items.isEmpty && red.cargando {
                    ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(30)
                }
                if !red.solicitudes.isEmpty { SolicitudesSeguir().padding(.horizontal, 16) }
                if items.isEmpty && !red.cargando {
                    Invitacion(icono: modo == .siguiendo ? "person.badge.plus" : "flag",
                               titulo: modo == .siguiendo ? "Sigue a gente con la que juegas" : "Aún no hay nada por aquí",
                               texto: modo == .siguiendo ? "Verás sus partidas, sus resultados y cuándo buscan compañeros." : "Publica tu próxima partida y aparecerá aquí.",
                               boton: modo == .siguiendo ? "Ver «Para ti»" : "Crear partida") {
                        if modo == .siguiendo { modo = .paraTi } else { nav.crearPartida() }
                    }
                }
                LazyVStack(spacing: 14) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { i, item in
                        if item.jugada, let d = item.marcador {
                            PublicacionFeed(item: item, datos: d) { comentando = item }
                        } else {
                            TarjetaFeed(item: item) { comentando = item }
                        }
                        if i == 2 || (items.count < 3 && i == items.count - 1) { Sugerencias() }
                        if i == items.count - 1 && items.count >= 30 {
                            Color.clear.frame(height: 1).task { await red.cargarFeed(modo, mas: true) }
                        }
                    }
                }
                .padding(.horizontal, 16)
                if items.isEmpty { Sugerencias().padding(.horizontal, 16) }
            }
        }
        .task(id: "\(modo.rawValue)\(social.conectado)") {
            guard social.conectado else { return }
            await red.cargarFeed(modo)
            if red.sugerencias.isEmpty { await red.cargarSugerencias() }
        }
        .sheet(item: $comentando) { ComentariosView(partida: $0.partida).presentationDetents([.medium, .large]) }
        .sheet(item: $acceso) { AccesoView(modo: $0) }
        .sensoryFeedback(.selection, trigger: modo)
    }

    /// Antes del aviso de iOS, explicamos para qué sirven (iOS solo lo pregunta una vez).
    private var cartaAvisos: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "bell.badge.fill").font(.system(size: 20, weight: .semibold)).foregroundStyle(Tema.acento)
                    .frame(width: 44, height: 44).background(Tema.tinte, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Entérate al momento").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                    Text("Mensajes de tus partidas, quién quiere jugar contigo y partidas nuevas en tu club.")
                        .font(Tema.sans(14)).foregroundStyle(Tema.apagado).fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 10) {
                Button { Task { await avisos.pedirPermiso(); cartaAvisosVista = true } } label: {
                    Text("Activar avisos").font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                        .frame(maxWidth: .infinity).padding(.vertical, 10).background(Tema.acento, in: Capsule())
                }
                Button { cartaAvisosVista = true } label: {
                    Text("Ahora no").font(Tema.sans(15, .semibold)).foregroundStyle(Tema.apagado)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(16).tarjetaCrema(radio: 22)
    }

    private var selectorModo: some View {
        HStack(spacing: 22) {
            ForEach(RedStore.Modo.allCases) { m in
                Button { withAnimation(.snappy) { modo = m } } label: {
                    Text(m.titulo).font(Tema.sans(17, .bold))
                        .foregroundStyle(modo == m ? Tema.crema : Tema.crema.opacity(0.45))
                        .padding(.bottom, 6)
                        .overlay(alignment: .bottom) { Capsule().fill(modo == m ? Tema.oroClaro : .clear).frame(height: 3) }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(modo == m ? .isSelected : [])
            }
            Spacer()
            Button { nav.crearPartida() } label: {
                Label("Crear", systemImage: "plus").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta)
                    .padding(.horizontal, 14).padding(.vertical, 8).background(Tema.crema, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Busca gente para una partida o empieza una ahora")
        }
        .padding(.horizontal, 24)
    }
}

/// Una partida en el feed: quién, dónde, el resultado o las plazas libres, y debajo corazón y comentarios.
struct TarjetaFeed: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    let item: ItemFeed
    let comentar: () -> Void
    @State private var latido = false

    var body: some View {
        let autor = social.jugadores[item.autor]
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                NavigationLink(value: autor ?? Jugador(user_id: item.autor, nombre: "Jugador")) {
                    HStack(spacing: 10) {
                        AvatarMini(jugador: autor, tam: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 4) {
                                Text(autor?.usuario ?? autor?.nombre ?? "Jugador").font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta)
                                if autor?.verificado == true { Verificado(tam: 15) }
                            }
                            Text(subtitulo).font(Tema.sans(12)).foregroundStyle(Tema.apagado).lineLimit(1)
                        }
                    }
                }
                .buttonStyle(.plain)
                Spacer()
                Text(item.jugada ? "JUGADA" : item.torneo != nil ? "TORNEO" : "BUSCA GENTE")
                    .font(Tema.sans(10, .bold)).tracking(1)
                    .foregroundStyle(item.jugada ? Tema.oro : Tema.acento)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background((item.jugada ? Tema.arena.opacity(0.35) : Tema.tinte), in: Capsule())
            }
            .padding(14)

            NavigationLink { CargarPartida(id: item.partida) } label: { cuerpo }.buttonStyle(.plain)

            HStack(spacing: 18) {
                Button {
                    let ahora = !item.me_gusta
                    latido.toggle()
                    Task { try? await red.alternarMeGusta(item.partida, ahora: ahora) }
                } label: {
                    Label("\(item.likes)", systemImage: item.me_gusta ? "heart.fill" : "heart")
                        .foregroundStyle(item.me_gusta ? Tema.critico : Tema.tinta)
                        .symbolEffect(.bounce, value: latido)
                }
                .accessibilityLabel(item.me_gusta ? "Quitar me gusta, \(item.likes)" : "Me gusta, \(item.likes)")
                Button(action: comentar) {
                    Label("\(item.comentarios)", systemImage: "bubble.right").foregroundStyle(Tema.tinta)
                }
                .accessibilityLabel("Comentarios, \(item.comentarios)")
                Spacer()
                if !item.jugada {
                    NavigationLink { CargarPartida(id: item.partida) } label: {
                        Text(item.autor == social.miId ? "Ver" : item.libres > 0 ? "Unirme" : "Ver").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.crema)
                            .padding(.horizontal, 16).padding(.vertical, 8).background(Tema.acento, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .font(Tema.sans(15, .semibold))
            .buttonStyle(.plain)
            .padding(.horizontal, 14).padding(.vertical, 12)
        }
        .tarjetaCrema(radio: 22)
        .sensoryFeedback(.impact(weight: .light), trigger: latido)
    }

    private var subtitulo: String {
        [item.provincia, RedFecha.hace(item.cuando)].compactMap { $0 }.joined(separator: " · ")
    }

    @ViewBuilder private var cuerpo: some View {
        VStack(alignment: .leading, spacing: 8) {
            if item.jugada {
                if let d = item.marcador {
                    TarjetaJugada(datos: d, campo: item.campo, fecha: item.fecha)
                } else {
                    if let m = item.nombreModalidad { Antetitulo(texto: m) }
                    Text(item.resultado ?? "Partida terminada").font(Tema.serif(24)).foregroundStyle(Tema.tinta)
                        .fixedSize(horizontal: false, vertical: true)
                    Label("\(item.campo) · \(Fecha.corta(item.fecha))", systemImage: "flag").font(Tema.sans(14)).foregroundStyle(Tema.apagado)
                }
            } else {
                Text(item.torneo ?? item.campo).font(Tema.serif(24)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
                if item.torneo != nil { Label(item.campo, systemImage: "flag").font(Tema.sans(14)).foregroundStyle(Tema.apagado) }
                HStack(spacing: 8) {
                    Label(Fecha.corta(item.fecha) + (item.horaCorta.map { " · \($0)" } ?? ""), systemImage: "calendar")
                    Text("·")
                    Text(item.libres == 0 ? "Completa" : item.libres == 1 ? "1 plaza" : "\(item.libres) plazas")
                        .foregroundStyle(item.libres == 0 ? Tema.apagado : Tema.acento).fontWeight(.semibold)
                    if let p = Partida.textoPrecio(item.precio) { Text("·"); Text(p) }
                }
                .font(Tema.sans(14)).foregroundStyle(Tema.apagado).lineLimit(1).minimumScaleFactor(0.8)
                if let n = item.nota, !n.isEmpty {
                    Text(n).font(Tema.sans(14)).foregroundStyle(Tema.tinta).lineLimit(3)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14).padding(.bottom, 4)
        .background(alignment: .topTrailing) {
            EmptyView()
        }
    }
}

/// Abre una partida a partir de su id (el feed solo trae lo justo para pintarla).
struct CargarPartida: View {
    @EnvironmentObject var social: SocialStore
    let id: String
    @State private var partida: Partida?
    @State private var fallo = false
    var body: some View {
        Group {
            if let partida { PartidaView(partida: partida) }
            else if fallo { Text("Esta partida ya no está disponible.").font(Tema.sans(15)).foregroundStyle(Tema.superficie).frame(maxWidth: .infinity, maxHeight: .infinity).fondoWeb() }
            else { ProgressView().tint(Tema.crema).frame(maxWidth: .infinity, maxHeight: .infinity).fondoWeb() }
        }
        .task {
            if let p = try? await social.partida(id) { partida = p } else { fallo = true }
        }
    }
}

// MARK: - Sugerencias y seguir

struct Sugerencias: View {
    @EnvironmentObject var red: RedStore
    var body: some View {
        if !red.sugerencias.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Gente que quizá conozcas").font(Tema.serif(22)).foregroundStyle(Tema.superficie).padding(.horizontal, 8)
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 10) {
                        ForEach(red.sugerencias) { s in TarjetaSugerencia(s: s) }
                    }
                    .padding(.horizontal, 2)
                }
                .padding(.horizontal, -16).contentMargins(.horizontal, 16, for: .scrollContent)
            }
            .padding(.vertical, 4)
        }
    }
}

struct TarjetaSugerencia: View {
    let s: Sugerencia
    var body: some View {
        VStack(spacing: 8) {
            NavigationLink(value: s.jugador) {
                VStack(spacing: 6) {
                    AvatarMini(jugador: s.jugador, tam: 64)
                    Text(s.nombre).font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                    if let u = s.usuario { Text("@" + u).font(Tema.sans(12)).foregroundStyle(Tema.oro).lineLimit(1) }
                    Text(s.motivo ?? s.provincia ?? "").font(Tema.sans(11)).foregroundStyle(Tema.apagado)
                        .lineLimit(2).multilineTextAlignment(.center).frame(height: 28, alignment: .top)
                }
            }
            .buttonStyle(.plain)
            BotonSeguir(id: s.user_id, compacto: true)
        }
        .padding(12).frame(width: 150)
        .tarjetaCrema(radio: 18)
    }
}

/// Seguir · Siguiendo · Solicitado, según el estado. Para perfiles privados queda «Solicitado» hasta que acepten.
struct BotonSeguir: View {
    @EnvironmentObject var red: RedStore
    let id: String
    var compacto = false
    var meSigue = false
    @State private var confirmar = false

    var body: some View {
        let estado = red.estado(de: id)
        Button {
            if estado == nil { Task { await red.seguir(id) } } else { confirmar = true }
        } label: {
            Text(estado == "aceptado" ? "Siguiendo" : estado == "pendiente" ? "Solicitado" : meSigue ? "Seguir también" : "Seguir")
                .font(Tema.sans(compacto ? 13 : 15, .semibold))
                .foregroundStyle(estado == nil ? Tema.crema : Tema.tinta)
                .frame(maxWidth: .infinity).padding(.vertical, compacto ? 7 : 11)
                .background(estado == nil ? Tema.acento : Tema.tinte, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: estado)
        .confirmationDialog(estado == "pendiente" ? "¿Retirar la solicitud?" : "¿Dejar de seguir?", isPresented: $confirmar, titleVisibility: .visible) {
            Button(estado == "pendiente" ? "Retirar solicitud" : "Dejar de seguir", role: .destructive) { Task { await red.dejarDeSeguir(id) } }
        }
    }
}

/// Quién quiere seguirte (si tu perfil es privado).
struct SolicitudesSeguir: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Antetitulo(texto: red.solicitudes.count == 1 ? "1 persona quiere seguirte" : "\(red.solicitudes.count) personas quieren seguirte")
                .padding(.horizontal, 14).padding(.top, 12)
            ForEach(red.solicitudes, id: \.self) { id in
                HStack(spacing: 8) {
                    NavigationLink(value: social.jugadores[id] ?? Jugador(user_id: id, nombre: "Jugador")) {
                        FilaJugador(jugador: social.jugadores[id])
                    }
                    .buttonStyle(.plain)
                    Button("Aceptar") { Task { await red.responder(id, aceptar: true) } }
                        .buttonStyle(.borderedProminent).tint(Tema.acento)
                    Button { Task { await red.responder(id, aceptar: false) } } label: { Image(systemName: "xmark") }
                        .buttonStyle(.bordered).tint(Tema.apagado).accessibilityLabel("Rechazar")
                }
                .font(Tema.sans(14, .semibold))
                .padding(.horizontal, 14).padding(.vertical, 8)
            }
        }
        .padding(.bottom, 6)
        .tarjetaCrema(radio: 22)
    }
}

// MARK: - Comentarios

struct ComentariosView: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    @Environment(\.dismiss) private var cerrar
    let partida: String
    @State private var lista: [Comentario] = []
    @State private var texto = ""
    @State private var cargado = false
    @State private var aviso: String?
    @State private var autorPartida: String?
    @FocusState private var foco: Bool

    var body: some View {
        NavigationStack {
            ScrollViewReader { sv in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        if cargado && lista.isEmpty {
                            Text("Sé el primero en comentar.").font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(.top, 30).frame(maxWidth: .infinity)
                        }
                        ForEach(lista) { c in
                            HStack(alignment: .top, spacing: 10) {
                                AvatarMini(jugador: social.jugadores[c.autor], tam: 34)
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(social.jugadores[c.autor]?.nombre ?? "Jugador").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta)
                                        Text(RedFecha.hace(c.creado) ?? "").font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                                    }
                                    Text(c.texto).font(Tema.sans(15)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                            }
                            .id(c.id)
                            .contextMenu {
                                if c.autor == social.miId || autorPartida == social.miId {
                                    Button("Borrar", role: .destructive) {
                                        Task { try? await red.borrarComentario(c); lista.removeAll { $0.id == c.id } }
                                    }
                                }
                                if c.autor != social.miId {
                                    Button("Denunciar", role: .destructive) {
                                        Task { try? await social.denunciar(jugador: c.autor, partida: partida, motivo: "contenido", texto: c.texto); aviso = "Gracias. Lo revisaremos." }
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                }
                .onChange(of: lista.count) { _, _ in if let u = lista.last { withAnimation { sv.scrollTo(u.id, anchor: .bottom) } } }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 6) {
                    if let aviso { Text(aviso).font(Tema.sans(13)).foregroundStyle(Tema.aviso) }
                    HStack(spacing: 8) {
                        AvatarMini(jugador: social.yo, tam: 32)
                        TextField("Añade un comentario…", text: $texto, axis: .vertical)
                            .lineLimit(1...4).font(Tema.sans(15)).focused($foco)
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(Tema.tinte, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        Button { enviar() } label: {
                            Image(systemName: "arrow.up.circle.fill").font(.system(size: 30)).foregroundStyle(Tema.acento)
                        }
                        .disabled(texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel("Publicar comentario")
                    }
                }
                .padding(.horizontal, 12).padding(.vertical, 10).background(Tema.crema)
            }
            .background(Tema.crema)
            .navigationTitle("Comentarios")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
            .environment(\.colorScheme, .light)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cerrar") { cerrar() } } }
            .task {
                lista = await red.comentarios(partida); cargado = true
                autorPartida = (try? await social.partida(partida))?.autor
            }
        }
    }

    private func enviar() {
        let t = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        texto = ""; aviso = nil
        Task {
            do { try await red.comentar(partida, String(t.prefix(400))); lista = await red.comentarios(partida) }
            catch { texto = t; aviso = SocialStore.mensaje(error) }
        }
    }
}

/// Corazón y comentarios debajo de una partida (en su ficha).
struct BarraReacciones: View {
    @EnvironmentObject var red: RedStore
    let partida: String
    @State private var likes = 0
    @State private var meGusta = false
    @State private var comentarios = 0
    @State private var abrir = false

    var body: some View {
        if red.disponible {
            HStack(spacing: 20) {
                Button {
                    let ahora = !meGusta
                    meGusta = ahora; likes += ahora ? 1 : -1
                    Task { do { try await red.alternarMeGusta(partida, ahora: ahora) } catch { meGusta = !ahora; likes += ahora ? -1 : 1 } }
                } label: {
                    Label(likes == 1 ? "1 me gusta" : "\(likes) me gusta", systemImage: meGusta ? "heart.fill" : "heart")
                        .foregroundStyle(meGusta ? Tema.critico : Tema.tinta)
                        .symbolEffect(.bounce, value: meGusta)
                }
                Button { abrir = true } label: {
                    Label(comentarios == 1 ? "1 comentario" : "\(comentarios) comentarios", systemImage: "bubble.right").foregroundStyle(Tema.tinta)
                }
                Spacer()
            }
            .font(Tema.sans(15, .semibold)).buttonStyle(.plain)
            .padding(16).tarjetaCrema(radio: 22)
            .sensoryFeedback(.impact(weight: .light), trigger: meGusta)
            .task { await cargar() }
            .sheet(isPresented: $abrir, onDismiss: { Task { await cargar() } }) {
                ComentariosView(partida: partida).presentationDetents([.medium, .large])
            }
        }
    }

    private func cargar() async {
        (likes, meGusta) = await red.meGusta(partida)
        comentarios = await red.comentarios(partida).count
    }
}

// MARK: - Personas (Explorar)

struct PersonasView: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    @State private var busqueda = ""
    @State private var resultados: [Jugador] = []
    @State private var acceso: AccesoView.Modo?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Antetitulo(texto: "Personas")
                        Text("Golfistas para seguir.").font(Tema.serif(32)).foregroundStyle(Tema.superficie)
                    }
                    .padding(.horizontal, 8)

                    if !social.conectado {
                        Invitacion(icono: "person.2", titulo: "Entra para buscar golfistas", texto: "Sigue a la gente con la que juegas y mira sus partidas.", boton: "Entrar") { acceso = .entrar }
                            .padding(.horizontal, -16)
                    } else {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(Tema.apagado)
                            TextField("", text: $busqueda, prompt: Text("Buscar por nombre o @usuario").foregroundStyle(Tema.apagado))
                                .font(Tema.sans(16)).foregroundStyle(Tema.tinta).autocorrectionDisabled().submitLabel(.search)
                            if !busqueda.isEmpty {
                                Button { busqueda = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Tema.apagado) }
                                    .accessibilityLabel("Borrar búsqueda")
                            }
                        }
                        .padding(.horizontal, 16).padding(.vertical, 13).background(Tema.crema, in: Capsule())

                        if !red.solicitudes.isEmpty && busqueda.isEmpty { SolicitudesSeguir() }

                        if busqueda.count >= 2 {
                            VStack(spacing: 0) {
                                if resultados.isEmpty { Text("Nadie con ese nombre.").font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(18) }
                                ForEach(resultados) { j in filaPersona(j) }
                            }
                            .frame(maxWidth: .infinity).tarjetaCrema(radio: 22)
                        } else {
                            VStack(alignment: .leading, spacing: 8) {
                                Antetitulo(texto: "Gente que quizá conozcas").padding(.horizontal, 8)
                                VStack(spacing: 0) {
                                    if red.sugerencias.isEmpty { Text("Cuando haya más golfistas cerca, te los sugeriremos aquí.").font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(18) }
                                    ForEach(red.sugerencias) { s in filaPersona(s.jugador, motivo: s.motivo) }
                                }
                                .frame(maxWidth: .infinity).tarjetaCrema(radio: 22)
                            }
                        }
                    }
                    Color.clear.frame(height: 80)
                }
                .padding(16)
            }
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Jugador.self) { JugadorView(jugador: $0) }
            .navigationDestination(for: Partida.self) { PartidaView(partida: $0) }
            .task(id: busqueda) {
                try? await Task.sleep(for: .milliseconds(300))
                guard !Task.isCancelled else { return }
                resultados = await red.buscar(busqueda)
            }
            .task { if social.conectado { await red.cargar(); await red.cargarSugerencias() } }
            .refreshable { await red.cargar(); await red.cargarSugerencias() }
            .sheet(item: $acceso) { AccesoView(modo: $0) }
        }
    }

    private func filaPersona(_ j: Jugador, motivo: String? = nil) -> some View {
        HStack(spacing: 12) {
            NavigationLink(value: j) {
                HStack(spacing: 12) {
                    AvatarMini(jugador: j, tam: 46)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(j.nombre).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                        Text(motivo ?? [j.usuario.map { "@" + $0 }, j.hcp.map { "Hcp \(PerfilStore.formatoHcp($0))" }, j.provincia].compactMap { $0 }.joined(separator: " · "))
                            .font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
            BotonSeguir(id: j.user_id, compacto: true).frame(width: 112)
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
    }
}

// MARK: - Seguidores y seguidos

struct ListaSeguidoresView: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    let id: String
    let nombre: String
    @State var seguidores: Bool
    @State private var lista: [Jugador] = []
    @State private var cargado = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Picker("", selection: $seguidores) {
                    Text("Seguidores").tag(true)
                    Text("Siguiendo").tag(false)
                }
                .pickerStyle(.segmented)
                VStack(spacing: 0) {
                    if cargado && lista.isEmpty {
                        Text(seguidores ? "Todavía no le sigue nadie." : "Todavía no sigue a nadie.").font(Tema.sans(15)).foregroundStyle(Tema.apagado).padding(18)
                    }
                    ForEach(lista) { j in
                        HStack(spacing: 12) {
                            NavigationLink(value: j) { FilaJugador(jugador: j) }.buttonStyle(.plain)
                            if j.user_id != social.miId { BotonSeguir(id: j.user_id, compacto: true).frame(width: 112) }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .contextMenu {
                            if id == social.miId && seguidores {
                                Button("Quitar de mis seguidores", role: .destructive) {
                                    Task { await red.quitarSeguidor(j.user_id); lista.removeAll { $0.id == j.id } }
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity).tarjetaCrema(radio: 22)
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationTitle(nombre)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: seguidores) { cargado = false; lista = await red.lista(de: id, seguidores: seguidores); cargado = true }
    }
}

// MARK: - Utilidades

enum RedFecha {
    private static let iso: ISO8601DateFormatter = { let f = ISO8601DateFormatter(); f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]; return f }()
    private static let isoSimple = ISO8601DateFormatter()
    private static let relativa: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter(); f.locale = Locale(identifier: "es_ES"); f.unitsStyle = .short; return f
    }()

    static func fecha(_ s: String) -> Date? { iso.date(from: s) ?? isoSimple.date(from: s) }

    /// «hace 3 h», «hace 2 días»…
    static func hace(_ s: String) -> String? {
        guard let d = fecha(s) else { return nil }
        if Date().timeIntervalSince(d) < 60 { return "ahora" }
        return relativa.localizedString(for: d, relativeTo: Date())
    }
}


/// Las partidas de una persona en su perfil, tal como salen en el feed (lo más reciente arriba).
struct PartidasPerfil: View {
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var social: SocialStore
    let usuario: String
    var vacio: AnyView? = nil
    @State private var comentando: ItemFeed?
    @State private var cargado = false

    var body: some View {
        let lista = red.perfil[usuario] ?? []
        LazyVStack(spacing: 14) {
            if !cargado && lista.isEmpty { ProgressView().tint(Tema.crema).padding(30) }
            if cargado && lista.isEmpty, let vacio { vacio }
            ForEach(lista) { item in
                if item.jugada, let d = item.marcador {
                    PublicacionFeed(item: item, datos: d, comentar: { comentando = item }, gestion: usuario == social.miId)
                } else {
                    TarjetaFeed(item: item) { comentando = item }
                }
            }
        }
        .task(id: usuario) { await red.cargarPerfil(usuario); cargado = true }
        .sheet(item: $comentando) { ComentariosView(partida: $0.partida).presentationDetents([.medium, .large]) }
    }
}


/// Abre el juego en directo de una partida para corregir golpes (también si ya está terminada).
/// Al salir se vuelven a cargar el feed y el perfil para que la tarjeta salga actualizada.
struct CargarJuego: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var red: RedStore
    let id: String
    @State private var partida: Partida?
    var body: some View {
        Group {
            if let partida { JuegoView(partida: partida, social: social, edicion: true) }
            else { ProgressView().tint(Tema.crema).frame(maxWidth: .infinity, maxHeight: .infinity).fondoWeb() }
        }
        .task { partida = try? await social.partida(id) }
        .onDisappear {
            Task {
                await red.cargarFeed(.siguiendo); await red.cargarFeed(.paraTi)
                if let me = social.miId { await red.cargarPerfil(me) }
            }
        }
    }
}
