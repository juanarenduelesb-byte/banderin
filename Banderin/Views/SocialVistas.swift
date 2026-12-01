import SwiftUI
import PhotosUI

// MARK: - Pestaña Partidas

struct PartidasView: View {
    enum Modo: String, CaseIterable, Identifiable { case abiertas = "Abiertas", mias = "Las mías", amigos = "Amigos"; var id: String { rawValue } }

    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var cuenta: CuentaStore
    @EnvironmentObject var nav: Navegacion
    @State private var modo: Modo = .abiertas
    @State private var provincia = ""
    @State private var acceso: AccesoView.Modo?
    @State private var editarPerfil = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        Antetitulo(texto: "Banderín Social")
                        Text("Encuentra con quién jugar.").font(Tema.serif(32)).foregroundStyle(Tema.superficie)
                    }
                    .padding(.horizontal, 24).padding(.top, 8)

                    if !social.conectado {
                        Invitacion(icono: "person.2", titulo: "Entra para jugar con otros",
                                   texto: "Con tu cuenta de banderín puedes apuntarte a partidas, publicar las tuyas y hablar con tus compañeros. Es la misma cuenta que en banderin.es.",
                                   boton: "Entrar o crear cuenta") { acceso = .entrar }
                        if !social.escaparate.isEmpty {
                            Antetitulo(texto: "Ahora mismo buscan compañeros").padding(.horizontal, 24).padding(.top, 6)
                            VStack(spacing: 0) {
                                ForEach(social.escaparate) { p in
                                    Button { acceso = .entrar } label: {
                                        HStack(spacing: 12) {
                                            SelloFecha(fecha: p.fecha).scaleEffect(0.75).frame(width: 40, height: 42)
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(p.torneo ?? p.campo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                                                Text([p.hora.map { String($0.prefix(5)) }, p.torneo == nil ? p.provincia : p.campo, p.precioTexto].compactMap { $0 }.joined(separator: " · "))
                                                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                                            }
                                            Spacer()
                                            Text("\(p.libres) libre\(p.libres == 1 ? "" : "s")").font(Tema.sans(13, .semibold)).foregroundStyle(Tema.acento)
                                        }
                                        .padding(.horizontal, 16).padding(.vertical, 12).contentShape(Rectangle())
                                    }.buttonStyle(.plain)
                                    if p.id != social.escaparate.last?.id { Linea() }
                                }
                            }
                            .tarjetaCrema(radio: 22).padding(.horizontal, 16)
                        }
                        ComoFunciona()
                        ProbarJuego().padding(.horizontal, 16)
                    } else if !social.tienePerfil && !social.cargando {
                        Invitacion(icono: "person.crop.circle.badge.plus", titulo: "Crea tu perfil de jugador",
                                   texto: "Tu nombre y tu hándicap, para que sepan con quién juegan. Solo lo ven otros golfistas con cuenta.",
                                   boton: "Crear perfil") { editarPerfil = true }
                    } else {
                        Picker("", selection: $modo) {
                            ForEach(Modo.allCases) { m in Text(etiqueta(m)).tag(m) }
                        }
                        .pickerStyle(.segmented).padding(.horizontal, 16)

                        switch modo {
                        case .abiertas: abiertas
                        case .mias: mias
                        case .amigos: AmigosLista()
                        }
                        ProbarJuego().padding(.horizontal, 16)
                    }
                    if let e = social.error { Text(e).font(Tema.sans(13)).foregroundStyle(Tema.arena).padding(.horizontal, 24) }
                    Color.clear.frame(height: 30)
                }
            }
            .fondoWeb()
            .toolbar(.hidden, for: .navigationBar)
            .refreshable { await social.cargar(); await social.cargarEscaparate() }
            .task { if !social.conectado { await social.cargarEscaparate() } }
            .navigationDestination(for: Partida.self) { PartidaView(partida: $0) }
            .navigationDestination(for: Jugador.self) { JugadorView(jugador: $0) }
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .sheet(item: $acceso) { AccesoView(modo: $0) }
            .fullScreenCover(isPresented: $editarPerfil) { PerfilJugadorForm() }
        }
    }

    private func etiqueta(_ m: Modo) -> String {
        switch m {
        case .mias: return social.pendientesMias > 0 ? "Las mías · \(social.pendientesMias)" : m.rawValue
        case .amigos: return social.peticionesAmistad.isEmpty ? m.rawValue : "Amigos · \(social.peticionesAmistad.count)"
        default: return m.rawValue
        }
    }

    @ViewBuilder private var abiertas: some View {
        let provs = Array(Set(social.abiertas.compactMap(\.provincia))).sorted()
        let lista = social.abiertas.filter { provincia.isEmpty || $0.provincia == provincia }
        if !provs.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Pastilla(titulo: "Toda España", activa: provincia.isEmpty) { provincia = "" }
                    if let mia = social.yo?.provincia, provs.contains(mia), provincia != mia {
                        Pastilla(titulo: mia, activa: false) { provincia = mia }
                    }
                    Menu { ForEach(provs, id: \.self) { p in Button(p) { provincia = p } } } label: {
                        Pastilla(titulo: provincia.isEmpty ? "Provincia" : provincia, activa: !provincia.isEmpty) {}.allowsHitTesting(false)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        if lista.isEmpty {
            Invitacion(icono: "flag", titulo: "No hay partidas abiertas" + (provincia.isEmpty ? "" : " en \(provincia)"),
                       texto: "Sé el primero: publica dónde y cuándo juegas y deja que otros se apunten.",
                       boton: "Crear partida") { nav.crearPartida() }
        } else {
            ListaPartidas(partidas: lista)
        }
    }

    @ViewBuilder private var mias: some View {
        let hoy = Fecha.hoy
        let organizo = social.mias.filter { $0.fecha >= hoy }.sorted { $0.fecha < $1.fecha }
        let apuntado = social.meApunto.filter { $0.fecha >= hoy }
        let pasadas = (social.mias + social.meApunto).filter { $0.fecha < hoy }.sorted { $0.fecha > $1.fecha }
        if organizo.isEmpty && apuntado.isEmpty {
            Invitacion(icono: "plus.circle", titulo: "Aún no tienes partidas",
                       texto: "Publica una o apúntate a alguna de las abiertas.", boton: "Crear partida") { nav.crearPartida() }
        }
        if !organizo.isEmpty { Grupo(titulo: "Organizas", partidas: organizo) }
        if !apuntado.isEmpty { Grupo(titulo: "Te has apuntado", partidas: apuntado) }
        if !pasadas.isEmpty { Grupo(titulo: "Ya jugadas", partidas: Array(pasadas.prefix(10))) }
    }

    private struct Grupo: View {
        let titulo: String, partidas: [Partida]
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                Antetitulo(texto: titulo).padding(.horizontal, 24)
                ListaPartidas(partidas: partidas)
            }
        }
    }
}

/// Tres pasos para quien aún no conoce Social.
private struct ComoFunciona: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Antetitulo(texto: "Cómo funciona", sobreVerde: false)
            Paso(n: 1, titulo: "Publica tu partida", texto: "Campo, día, hora y cuántos jugadores buscas. O una para ir juntos a un torneo.")
            Paso(n: 2, titulo: "Acepta a quien se apunte", texto: "Ves su nombre y su hándicap antes de decir que sí.")
            Paso(n: 3, titulo: "Quedad en el chat", texto: "Cada partida tiene su chat para la hora, los carros o quién reserva.")
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .tarjetaCrema(radio: 22).padding(.horizontal, 16)
    }
    private struct Paso: View {
        let n: Int, titulo: String, texto: String
        var body: some View {
            HStack(alignment: .top, spacing: 14) {
                Text("\(n)").font(Tema.serif(22)).foregroundStyle(Tema.crema).frame(width: 36, height: 36).background(Tema.acento, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(titulo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                    Text(texto).font(Tema.sans(14)).foregroundStyle(Tema.apagado).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Partidas agrupadas por día, en una tarjeta crema.
struct ListaPartidas: View {
    @EnvironmentObject var social: SocialStore
    let partidas: [Partida]
    var body: some View {
        let grupos = Dictionary(grouping: partidas, by: \.fecha)
        VStack(spacing: 0) {
            ForEach(grupos.keys.sorted(), id: \.self) { dia in
                CabeceraDiaSimple(dia: dia)
                ForEach(grupos[dia]!) { p in
                    NavigationLink(value: p) { FilaPartida(partida: p) }.buttonStyle(.plain)
                    if p.id != grupos[dia]!.last?.id { Linea() }
                }
            }
        }
        .tarjetaCrema(radio: 22).padding(.horizontal, 16)
    }
}

private struct CabeceraDiaSimple: View {
    let dia: String
    var body: some View {
        HStack {
            Text(Fecha.cabecera(dia)).font(Tema.sans(14, .bold)).foregroundStyle(Tema.tinta)
            Spacer()
            if dia == Fecha.hoy { Text("HOY").font(Tema.sans(12, .semibold)).tracking(1.2).foregroundStyle(Tema.oro) }
        }
        .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 6)
    }
}

struct FilaPartida: View {
    @EnvironmentObject var social: SocialStore
    let partida: Partida
    var body: some View {
        let libres = social.libres(partida)
        let estadoMio = social.misSolicitudes[partida.id]
        HStack(spacing: 12) {
            if partida.autor == social.miId { AvatarMini(jugador: social.yo, tam: 40) }
            else { AvatarMini(jugador: social.jugadores[partida.autor], tam: 40) }
            VStack(alignment: .leading, spacing: 3) {
                Text(partida.torneo ?? partida.campo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                Text([partida.horaCorta, partida.esTorneo ? partida.campo : partida.provincia, partida.rangoHcp, partida.precioTexto].compactMap { $0 }.joined(separator: " · "))
                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                Text(quien).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 4) {
                if let e = estadoMio { Etiqueta(texto: e == "aceptada" ? "Dentro" : e == "pendiente" ? "Pendiente" : "Rechazada", color: e == "aceptada" ? Tema.acento : Tema.apagado) }
                Text(partida.cerrada ? "Cerrada" : libres == 0 ? "Completa" : "\(libres)/\(partida.plazas) libres")
                    .font(Tema.sans(13, .semibold)).foregroundStyle(libres == 0 || partida.cerrada ? Tema.apagado : Tema.acento)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var quien: String {
        if partida.autor == social.miId { return "La organizas tú" }
        let n = social.jugadores[partida.autor]
        return "Organiza " + (n?.nombre ?? "un golfista") + (n?.hcp.map { " (hcp \(PerfilStore.formatoHcp($0)))" } ?? "")
    }
}

// MARK: - Ficha de partida

struct PartidaView: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var datos: DataStore
    @Environment(\.dismiss) private var cerrar
    @Environment(\.openURL) private var abrir
    @State var partida: Partida
    @State private var solicitudes: [Solicitud] = []
    @State private var mensaje = ""
    @State private var pidiendo = false
    @State private var aviso: String?
    @State private var confirmarBorrar = false
    @State private var ocupado = false
    @State private var denunciar = false
    /// Si la partida ya se jugó, su tarjeta: entonces se enseña como publicación (tarjeta, me gusta y comentarios).
    @State private var jugada: DatosTarjeta?

    private var soyAutor: Bool { partida.autor == social.miId }

    /// Partida ya jugada: quién la jugó, la tarjeta de los 18 hoyos y, fuera, me gusta y comentarios.
    @ViewBuilder private func publicacion(_ t: DatosTarjeta) -> some View {
        let autor = social.jugadores[partida.autor]
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                AvatarMini(jugador: autor, tam: 42)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 4) {
                        Text(autor?.usuario ?? autor?.nombre ?? "Jugador").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.crema)
                        if autor?.verificado == true { Verificado(tam: 16, sobreOscuro: true) }
                    }
                    Text([autor?.usuario.map { "@" + $0 }, partida.oculta == true ? "Solo para ti" : nil].compactMap { $0 }.joined(separator: " · "))
                        .font(Tema.sans(13)).foregroundStyle(Tema.superficie.opacity(0.7))
                }
                Spacer()
            }
            VStack(alignment: .leading, spacing: 12) {
                TarjetaJugada(datos: t, campo: partida.campo, fecha: partida.fecha)
                LeyendaTarjeta()
            }
            .padding(16).tarjetaCrema(radio: 22)
            if social.conectado && partida.oculta != true { BarraReacciones(partida: partida.id) }
            if soyAutor {
                Button {
                    Task {
                        let publicar = partida.oculta == true
                        try? await social.cambiarVisibilidad(partida.id, publicar: publicar)
                        partida.oculta = !publicar
                        aviso = publicar ? "Publicada en el feed" : "Ahora solo la ves tú"
                    }
                } label: {
                    Label(partida.oculta == true ? "Publicar en el feed" : "Quitar del feed (solo para mí)", systemImage: partida.oculta == true ? "paperplane.fill" : "eye.slash")
                        .font(Tema.sans(15, .semibold)).foregroundStyle(partida.oculta == true ? Tema.tinta : Tema.crema)
                        .frame(maxWidth: .infinity).padding(.vertical, 13)
                        .background(partida.oculta == true ? Tema.arena : Color.white.opacity(0.1), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            if dentro { SeccionJuego(partida: partida) }
            if soyAutor {
                Button(role: .destructive) { confirmarBorrar = true } label: {
                    Label("Eliminar partida", systemImage: "trash").font(Tema.sans(15, .semibold)).foregroundStyle(Color(hex: 0xF2A49F))
                        .frame(maxWidth: .infinity).padding(.vertical, 13)
                        .overlay(Capsule().strokeBorder(Color(hex: 0xF2A49F).opacity(0.5)))
                }
                .buttonStyle(.plain)
            }
            if let aviso { Text(aviso).font(Tema.sans(14, .medium)).foregroundStyle(Tema.arena) }
        }
        .padding(16)
        .task { await social.cargarJugadores([partida.autor]) }
    }
    private var miEstado: String? { social.misSolicitudes[partida.id] }
    private var dentro: Bool { soyAutor || miEstado == "aceptada" }

    var body: some View {
        ScrollView {
            if let t = jugada, case .bool(true)? = t.juego["terminada"] {
                publicacion(t)
            } else {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack(alignment: .topLeading) {
                        GreenDibujo(semilla: partida.id).frame(height: 130).clipped()
                        SelloFecha(fecha: partida.fecha).padding(16)
                    }
                    Rectangle().fill(Tema.linea).frame(height: 0.5)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(partida.esTorneo ? "TORNEO" : "PARTIDA").font(Tema.sans(12, .semibold)).tracking(1.4).foregroundStyle(Tema.oro)
                        Text(partida.torneo ?? partida.campo).font(Tema.serif(28)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
                        Text([Fecha.cabecera(partida.fecha), partida.horaCorta.map { "a las \($0)" }].compactMap { $0 }.joined(separator: ", "))
                            .font(Tema.sans(15)).foregroundStyle(Tema.apagado)
                        Text([partida.esTorneo ? partida.campo : nil, partida.provincia].compactMap { $0 }.joined(separator: " · "))
                            .font(Tema.sans(15)).foregroundStyle(Tema.tinta)
                        HStack(spacing: 8) {
                            Etiqueta(texto: partida.cerrada ? "Cerrada" : "\(social.libres(partida)) de \(partida.plazas) plazas libres",
                                     color: partida.cerrada || social.libres(partida) == 0 ? Tema.apagado : Tema.acento)
                            if let r = partida.rangoHcp { Etiqueta(texto: r, color: Tema.oro) }
                            if let pr = partida.precioTexto { Etiqueta(texto: pr, color: Tema.tinta) }
                            if partida.solo_amigos { Etiqueta(texto: "Solo amigos", color: Tema.apagado) }
                        }
                        .padding(.top, 4)
                    }
                    .padding(20)
                }
                .tarjetaCrema()

                organizador

                if let n = partida.nota { Bloque(titulo: "Nota") { Text(n).font(Tema.sans(15)).foregroundStyle(Tema.tinta) } }

                if let u = partida.torneo_url, let url = URL(string: u), url.scheme == "https" {
                    Button {
                        if let t = datos.torneos.first(where: { $0.url == u }) { _ = t }
                        abrir(url)
                    } label: {
                        Label("Ficha del torneo", systemImage: "arrow.up.right").font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                            .frame(maxWidth: .infinity).padding(.vertical, 14).overlay(Capsule().strokeBorder(Tema.crema.opacity(0.35)))
                    }.buttonStyle(.plain)
                }

                accion

                if soyAutor { gestion }
                if dentro { SeccionJuego(partida: partida) }
                if social.conectado && UUID(uuidString: partida.id) != nil { BarraReacciones(partida: partida.id) }
                if dentro { ChatPartida(partida: partida) }

                if let aviso { Text(aviso).font(Tema.sans(14, .medium)).foregroundStyle(Tema.arena) }
            }
            .padding(16)
            }
        }
        .fondoWeb()
        .task(id: partida.id) {
            if let d = try? await social.cuenta.api("rest/v1/rpc/social_tarjeta", metodo: "POST", cuerpo: ["pid": partida.id]),
               let t = try? JSONDecoder().decode(DatosTarjeta.self, from: d) { jugada = t }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !soyAutor {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Denunciar partida", systemImage: "flag", role: .destructive) { denunciar = true }
                        Button("Bloquear a quien organiza", systemImage: "hand.raised", role: .destructive) {
                            Task { try? await social.bloquear(partida.autor); aviso = "Has bloqueado a esta persona. Ya no verás sus partidas." }
                        }
                    } label: { Image(systemName: "ellipsis.circle").foregroundStyle(Tema.crema) }
                    .accessibilityLabel("Más opciones")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: URL(string: "https://banderin.es/social/#partida/\(partida.id)")!,
                          message: Text("¿Te vienes? \(partida.torneo ?? partida.campo), \(Fecha.cabecera(partida.fecha))")) {
                    Image(systemName: "square.and.arrow.up").foregroundStyle(Tema.crema)
                }
                .accessibilityLabel("Compartir partida")
            }
        }
        .task { await recargar() }
        .confirmationDialog("¿Por qué denuncias esta partida?", isPresented: $denunciar, titleVisibility: .visible) {
            ForEach([("spam", "Spam o publicidad"), ("contenido", "Contenido inapropiado"), ("acoso", "Acoso"), ("suplantacion", "Suplantación"), ("otro", "Otro motivo")], id: \.0) { m in
                Button(m.1) { Task { try? await social.denunciar(jugador: partida.autor, partida: partida.id, motivo: m.0, texto: nil); aviso = "Gracias. Lo revisaremos en menos de 24 horas." } }
            }
        }
        .confirmationDialog(jugada == nil ? "Se borra la partida con sus solicitudes y su chat." : "Se borra para siempre: la tarjeta, los golpes, los me gusta y los comentarios. No se puede deshacer.", isPresented: $confirmarBorrar, titleVisibility: .visible) {
            Button(jugada == nil ? "Borrar partida" : "Eliminar para siempre", role: .destructive) {
                Task { do { try await social.borrar(partida); red.quitar(partida.id); cerrar() } catch { aviso = SocialStore.mensaje(error) } }
            }
        }
    }

    private func recargar() async {
        if let p = try? await social.partida(partida.id) { partida = p }
        if soyAutor, let s = try? await social.solicitudes(de: partida) {
            solicitudes = s
            await social.cargarJugadores(Set(s.map(\.jugador)))
        }
        await social.cargarJugadores([partida.autor])
    }

    @ViewBuilder private var organizador: some View {
        let o = soyAutor ? social.yo : social.jugadores[partida.autor]
        Bloque(titulo: "Organiza") {
            if let o, !soyAutor {
                NavigationLink(value: o) { FilaJugador(jugador: o) }.buttonStyle(.plain)
            } else {
                FilaJugador(jugador: o, sufijo: soyAutor ? "(tú)" : nil)
            }
        }
    }

    @ViewBuilder private var accion: some View {
        if soyAutor { EmptyView() }
        else if let e = miEstado {
            VStack(alignment: .leading, spacing: 10) {
                Label(e == "aceptada" ? "Estás dentro. ¡A jugar!" : e == "pendiente" ? "Has pedido plaza. Te avisaremos cuando responda." : "Esta vez no ha podido ser.",
                      systemImage: e == "aceptada" ? "checkmark.seal.fill" : e == "pendiente" ? "hourglass" : "xmark.circle")
                    .font(Tema.sans(15, .semibold)).foregroundStyle(e == "aceptada" ? Tema.acento : Tema.tinta)
                if e != "rechazada" {
                    Button(e == "aceptada" ? "Dejar la partida" : "Retirar mi solicitud") {
                        Task { ocupado = true; defer { ocupado = false }
                            do { try await social.retirar(partida) } catch { aviso = SocialStore.mensaje(error) } }
                    }
                    .font(Tema.sans(14, .semibold)).foregroundStyle(Tema.critico)
                }
            }
            .padding(18).frame(maxWidth: .infinity, alignment: .leading).tarjetaCrema(radio: 22)
        } else if !partida.cerrada && social.libres(partida) > 0 {
            if pidiendo {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Mensaje para quien organiza (opcional)").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta)
                    TextField("Hola, juego con hcp 15 y voy con mi carro…", text: $mensaje, prompt: Text("Hola, me apunto…").foregroundStyle(Tema.apagado), axis: .vertical)
                        .lineLimit(2...4).font(Tema.sans(15)).foregroundStyle(Tema.tinta)
                        .padding(12).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 12))
                    BotonPrincipal(titulo: "Enviar solicitud", ocupado: ocupado) {
                        Task { ocupado = true; defer { ocupado = false }
                            do { try await social.pedirPlaza(partida, mensaje: String(mensaje.prefix(200))); pidiendo = false } catch { aviso = SocialStore.mensaje(error) } }
                    }
                }
                .padding(18).tarjetaCrema(radio: 22)
            } else {
                BotonPrincipal(titulo: "Quiero jugar") { if social.tienePerfil { pidiendo = true } else { aviso = "Primero crea tu perfil de jugador en la pestaña Partidas." } }
            }
        }
    }

    @ViewBuilder private var gestion: some View {
        Bloque(titulo: "Solicitudes") {
            if solicitudes.isEmpty {
                Text("Aún nadie ha pedido plaza. Comparte la partida para que te encuentren.").font(Tema.sans(14)).foregroundStyle(Tema.apagado)
            }
            ForEach(solicitudes, id: \.jugador) { s in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        FilaJugador(jugador: social.jugadores[s.jugador])
                        Spacer()
                        if s.estado != "pendiente" { Etiqueta(texto: s.estado == "aceptada" ? "Aceptado" : "Rechazado", color: s.estado == "aceptada" ? Tema.acento : Tema.apagado) }
                    }
                    if let m = s.mensaje { Text("«\(m)»").font(Tema.sans(14)).foregroundStyle(Tema.tinta) }
                    if s.estado == "pendiente" {
                        HStack(spacing: 10) {
                            Button("Aceptar") { responder(s, true) }.buttonStyle(.borderedProminent).tint(Tema.acento)
                            Button("Rechazar") { responder(s, false) }.buttonStyle(.bordered).tint(Tema.apagado)
                        }
                        .font(Tema.sans(14, .semibold))
                    }
                }
                .padding(.vertical, 8)
                .overlay(alignment: .bottom) { Rectangle().fill(Tema.linea).frame(height: 0.5) }
            }
            HStack(spacing: 16) {
                Button(partida.cerrada ? "Volver a abrir" : "Cerrar la partida") {
                    Task { do { try await social.alternarCerrada(partida); await recargar() } catch { aviso = SocialStore.mensaje(error) } }
                }
                Spacer()
                Button("Borrar", role: .destructive) { confirmarBorrar = true }.foregroundStyle(Tema.critico)
            }
            .font(Tema.sans(14, .semibold)).foregroundStyle(Tema.acento).padding(.top, 12)
        }
    }

    private func responder(_ s: Solicitud, _ si: Bool) {
        Task {
            do { try await social.responder(partida, jugador: s.jugador, aceptar: si); await recargar() }
            catch { aviso = SocialStore.mensaje(error) }
        }
    }
}

struct FilaJugador: View {
    let jugador: Jugador?
    var sufijo: String?
    var body: some View {
        HStack(spacing: 12) {
            AvatarMini(jugador: jugador, tam: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text([jugador?.nombre ?? "Golfista", sufijo].compactMap { $0 }.joined(separator: " ")).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                HStack(spacing: 3) {
                    if let u = jugador?.usuario {
                        Text("@" + u).font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                        if jugador?.verificado == true { Verificado(tam: 12) }
                    }
                    let resto = [jugador?.hcp.map { "Hcp \(PerfilStore.formatoHcp($0))" }, jugador?.provincia].compactMap { $0 }.joined(separator: " · ")
                    Text((jugador?.usuario != nil && !resto.isEmpty ? "· " : "") + resto).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }
}

struct BotonPrincipal: View {
    let titulo: String
    var ocupado = false
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            ZStack {
                Text(titulo).opacity(ocupado ? 0 : 1)
                if ocupado { ProgressView().tint(Tema.tinta) }
            }
            .font(Tema.sans(17, .semibold)).foregroundStyle(Tema.tinta)
            .frame(maxWidth: .infinity).padding(.vertical, 16)
            .background(Tema.arena, in: Capsule())
        }
        .buttonStyle(.plain).disabled(ocupado)
    }
}

// MARK: - Chat

struct ChatPartida: View {
    @EnvironmentObject var social: SocialStore
    let partida: Partida
    @State private var mensajes: [Mensaje] = []
    @State private var texto = ""
    @State private var enviando = false

    var body: some View {
        Bloque(titulo: "Chat de la partida") {
            if mensajes.isEmpty { Text("Quedad aquí: hora, carros, quién reserva…").font(Tema.sans(14)).foregroundStyle(Tema.apagado).padding(.bottom, 8) }
            ForEach(mensajes) { m in
                let mio = m.autor == social.miId
                HStack {
                    if mio { Spacer(minLength: 40) }
                    VStack(alignment: mio ? .trailing : .leading, spacing: 2) {
                        if !mio { Text(social.jugadores[m.autor]?.nombre ?? "Golfista").font(Tema.sans(12, .semibold)).foregroundStyle(Tema.oro) }
                        Text(m.texto).font(Tema.sans(15)).foregroundStyle(mio ? Tema.crema : Tema.tinta)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(mio ? Tema.acento : Tema.tinte, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    if !mio { Spacer(minLength: 40) }
                }
                .padding(.vertical, 2)
            }
            HStack(spacing: 8) {
                TextField("Escribe un mensaje", text: $texto, prompt: Text("Escribe un mensaje").foregroundStyle(Tema.apagado), axis: .vertical)
                    .lineLimit(1...4).font(Tema.sans(15)).foregroundStyle(Tema.tinta)
                    .padding(10).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 14))
                Button {
                    let t = texto.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !t.isEmpty else { return }
                    Task { enviando = true; defer { enviando = false }
                        if (try? await social.escribir(partida, String(t.prefix(500)))) != nil { texto = ""; await leer() } }
                } label: {
                    Image(systemName: "arrow.up.circle.fill").font(.system(size: 32)).foregroundStyle(Tema.acento)
                }
                .disabled(enviando || texto.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel("Enviar")
            }
            .padding(.top, 8)
        }
        .task {
            // Mientras el chat está a la vista, se miran los mensajes nuevos cada 8 segundos.
            while !Task.isCancelled {
                await leer()
                try? await Task.sleep(for: .seconds(8))
            }
        }
    }

    private func leer() async {
        guard let nuevos = try? await social.mensajes(partida, despuesDe: mensajes.last?.id ?? 0), !nuevos.isEmpty else { return }
        mensajes += nuevos
        await social.cargarJugadores(Set(nuevos.map(\.autor)))
    }
}

// MARK: - Amigos y jugadores

private struct AmigosLista: View {
    @EnvironmentObject var social: SocialStore
    @State private var todos: [Jugador] = []
    @State private var busqueda = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !social.peticionesAmistad.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Antetitulo(texto: "Te piden amistad").padding(.horizontal, 24)
                    VStack(spacing: 0) {
                        ForEach(social.peticionesAmistad, id: \.self) { id in
                            HStack {
                                FilaJugador(jugador: social.jugadores[id])
                                Button("Aceptar") { Task { try? await social.aceptarAmistad(id) } }
                                    .buttonStyle(.borderedProminent).tint(Tema.acento).font(Tema.sans(14, .semibold))
                            }
                            .padding(14)
                        }
                    }
                    .tarjetaCrema(radio: 22).padding(.horizontal, 16)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Antetitulo(texto: "Tus amigos").padding(.horizontal, 24)
                VStack(spacing: 0) {
                    if social.amigos.isEmpty { Text("Añade a la gente con la que juegas para ver sus partidas «solo amigos».").font(Tema.sans(14)).foregroundStyle(Tema.apagado).padding(16) }
                    ForEach(social.amigos, id: \.self) { id in
                        if let j = social.jugadores[id] {
                            NavigationLink(value: j) { FilaJugador(jugador: j).padding(14) }.buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .tarjetaCrema(radio: 22).padding(.horizontal, 16)
            }
            VStack(alignment: .leading, spacing: 8) {
                Antetitulo(texto: "Golfistas en Banderín").padding(.horizontal, 24)
                TextField("Buscar por nombre o provincia", text: $busqueda, prompt: Text("Buscar por nombre o provincia").foregroundStyle(Tema.apagado))
                    .font(Tema.sans(15)).foregroundStyle(Tema.tinta).padding(12).background(Tema.crema, in: Capsule()).padding(.horizontal, 16)
                let q = busqueda.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
                let lista = todos.filter { !social.amigos.contains($0.user_id) && (q.isEmpty || ($0.nombre + " " + ($0.provincia ?? "")).folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(q)) }
                VStack(spacing: 0) {
                    ForEach(lista.prefix(40)) { j in NavigationLink(value: j) { FilaJugador(jugador: j).padding(14) }.buttonStyle(.plain) }
                }
                .tarjetaCrema(radio: 22).padding(.horizontal, 16)
            }
        }
        .task { todos = (try? await social.jugadoresVisibles()) ?? [] }
    }
}

struct JugadorView: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var red: RedStore
    let jugador: Jugador
    @State private var aviso: String?
    @State private var denunciar = false
    @State private var cifras: Cifras?
    @State private var partidas: [Partida] = []
    @State private var cargado = false

    var body: some View {
        let j = social.jugadores[jugador.user_id] ?? jugador
        let esYo = j.user_id == social.miId
        let ve = cifras?.ve ?? true
        let hoy = Fecha.hoy
        let proximas = partidas.filter { $0.fecha >= hoy }.sorted { $0.fecha < $1.fecha }
        let pasadas = partidas.filter { $0.fecha < hoy }
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 18) {
                    AvatarMini(jugador: j, tam: 86)
                        .overlay(Circle().strokeBorder(Tema.oroClaro, lineWidth: 2).padding(-4))
                    HStack(spacing: 0) {
                        cifra(cifras?.partidas ?? pasadas.count, "Partidas")
                        NavigationLink { ListaSeguidoresView(id: j.user_id, nombre: j.nombre, seguidores: true) } label: { cifra(cifras?.seguidores, "Seguidores") }
                            .buttonStyle(.plain).disabled(!ve)
                        NavigationLink { ListaSeguidoresView(id: j.user_id, nombre: j.nombre, seguidores: false) } label: { cifra(cifras?.siguiendo, "Siguiendo") }
                            .buttonStyle(.plain).disabled(!ve)
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(j.nombre).font(Tema.serif(28)).foregroundStyle(Tema.superficie)
                        if cifras?.privado == true { Image(systemName: "lock.fill").font(.system(size: 14)).foregroundStyle(Tema.oroClaro).accessibilityLabel("Cuenta privada") }
                    }
                    if let u = j.usuario {
                        HStack(spacing: 5) {
                            Text("@" + u).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.oroClaro)
                            if j.verificado == true { Verificado(tam: 16, sobreOscuro: true) }
                        }
                    }
                    Text([j.hcp.map { "Hándicap \(PerfilStore.formatoHcp($0))" }, j.provincia].compactMap { $0 }.joined(separator: " · "))
                        .font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.8))
                    if let b = j.bio, !b.isEmpty { Text(b).font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.9)).padding(.top, 2) }
                    if cifras?.me_sigue == true && !esYo {
                        Text("Te sigue").font(Tema.sans(12, .semibold)).foregroundStyle(Tema.tinta)
                            .padding(.horizontal, 8).padding(.vertical, 3).background(Tema.arena, in: Capsule()).padding(.top, 4)
                    }
                }

                if !esYo {
                    if red.disponible {
                        if red.solicitudes.contains(j.user_id) {
                            HStack(spacing: 8) {
                                BotonPrincipal(titulo: "Aceptar solicitud") { Task { await red.responder(j.user_id, aceptar: true); await recargar() } }
                                Button("Rechazar") { Task { await red.responder(j.user_id, aceptar: false) } }.foregroundStyle(Tema.arena)
                            }
                        }
                        BotonSeguir(id: j.user_id, meSigue: cifras?.me_sigue == true)
                            .onChange(of: red.estado(de: j.user_id)) { _, _ in Task { await recargar() } }
                    } else {
                        Text("Seguir a otros golfistas llegará muy pronto.").font(Tema.sans(14)).foregroundStyle(Tema.arena)
                    }
                }

                if let c = j.campos, !c.isEmpty {
                    Bloque(titulo: "Suele jugar en") { Text(c.joined(separator: ", ")).font(Tema.sans(15)).foregroundStyle(Tema.tinta) }
                }

                if !ve {
                    VStack(spacing: 10) {
                        Image(systemName: "lock").font(.system(size: 30, weight: .light)).foregroundStyle(Tema.crema)
                            .frame(width: 64, height: 64).overlay(Circle().strokeBorder(Tema.crema, lineWidth: 1.5))
                        Text("Esta cuenta es privada").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.crema)
                        Text("Síguela para ver sus partidas.").font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.75))
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 30)
                } else {
                    PartidasPerfil(usuario: j.user_id, vacio: AnyView(
                        Text("Todavía no ha publicado partidas.").font(Tema.sans(14)).foregroundStyle(Tema.superficie.opacity(0.75))
                            .frame(maxWidth: .infinity).padding(.vertical, 20)))
                    Antetitulo(texto: "Estadísticas").padding(.top, 6)
                    EstadisticasView(usuario: j.user_id)
                }
                if let aviso { Text(aviso).font(Tema.sans(14)).foregroundStyle(Tema.arena) }
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationTitle(j.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .task { await social.cargarJugadores([jugador.user_id]); await recargar() }
        .refreshable { await recargar() }
        .toolbar {
            if !esYo {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if cifras?.me_sigue == true { Button("Quitar de mis seguidores") { Task { await red.quitarSeguidor(j.user_id); await recargar() } } }
                        Button("Denunciar", role: .destructive) { denunciar = true }
                        Button("Bloquear", role: .destructive) { Task { try? await social.bloquear(j.user_id); await red.cargar(); aviso = "Has bloqueado a \(j.nombre)." } }
                    } label: { Image(systemName: "ellipsis.circle") }
                }
            }
        }
        .confirmationDialog("¿Por qué lo denuncias?", isPresented: $denunciar, titleVisibility: .visible) {
            ForEach([("acoso", "Acoso"), ("spam", "Spam"), ("suplantacion", "Suplantación"), ("contenido", "Contenido inapropiado"), ("menor", "Parece menor"), ("otro", "Otro motivo")], id: \.0) { m in
                Button(m.1) { Task { try? await social.denunciar(jugador: j.user_id, partida: nil, motivo: m.0, texto: nil); aviso = "Gracias. Lo revisaremos." } }
            }
        }
    }

    private func recargar() async {
        async let c = red.cifras(jugador.user_id)
        async let p = red.partidas(de: jugador.user_id)
        cifras = await c
        partidas = await p
        cargado = true
    }

    private func cifra(_ n: Int?, _ t: String) -> some View {
        VStack(spacing: 2) {
            Text(n.map(String.init) ?? "–").font(Tema.sans(20, .bold)).foregroundStyle(Tema.crema)
            Text(t).font(Tema.sans(13)).foregroundStyle(Tema.crema.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Perfil de jugador (alta y edición)

struct PerfilJugadorForm: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var red: RedStore
    @EnvironmentObject var perfil: PerfilStore
    @Environment(\.dismiss) private var cerrar
    @State private var nombre = ""
    @State private var usuario = ""
    @State private var usuarioLibre: Bool?
    @State private var hcp: Double?
    @State private var provincia = ""
    @State private var bio = ""
    @State private var visible = true
    @State private var nacimiento = Calendar.current.date(byAdding: .year, value: -30, to: Date())!
    @State private var error: String?
    @State private var ocupado = false
    @State private var eleccion: PhotosPickerItem?
    @State private var fotoNueva: UIImage?
    @State private var quitarFoto = false
    @State private var aceptaNormas = false

    var body: some View {
        NavigationStack {
            Form {
                if social.tienePerfil {
                    Section {
                        HStack(spacing: 16) {
                            Group {
                                if let f = fotoNueva { Image(uiImage: f).resizable().scaledToFill().frame(width: 72, height: 72).clipShape(Circle()) }
                                else if quitarFoto { AvatarMini(jugador: Jugador(user_id: social.yo?.user_id ?? "", nombre: nombre), tam: 72) }
                                else { AvatarMini(jugador: social.yo, tam: 72) }
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                let textoFoto = social.yo?.foto == nil && fotoNueva == nil ? "Añadir foto" : "Cambiar foto"
                                PhotosPicker(selection: $eleccion, matching: .images) { Text(textoFoto) }
                                if (social.yo?.foto != nil && !quitarFoto) || fotoNueva != nil {
                                    Button("Quitar foto", role: .destructive) { fotoNueva = nil; eleccion = nil; quitarFoto = true }
                                }
                            }
                        }
                    } footer: { PieForm("Solo la ven golfistas con cuenta. Se recorta en cuadrado y se le quitan los datos de ubicación.") }
            .filaCrema()
                }
                Section {
                    TextField("Nombre", text: $nombre)
                    HStack(spacing: 2) {
                        Text("@").foregroundStyle(Tema.apagado)
                        TextField("usuario", text: $usuario)
                            .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.asciiCapable)
                            .onChange(of: usuario) { _, v in
                                let limpio = String(v.lowercased().filter { $0.isLetter && $0.isASCII || $0.isNumber || $0 == "." || $0 == "_" }.prefix(20))
                                if limpio != v { usuario = limpio }
                            }
                        if let l = usuarioLibre, !usuario.isEmpty {
                            Image(systemName: l ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(l ? Tema.acento : Tema.critico)
                                .accessibilityLabel(l ? "Disponible" : "No disponible")
                        }
                    }
                    .task(id: usuario) {
                        usuarioLibre = nil
                        guard usuario.count >= 3 else { return }
                        try? await Task.sleep(for: .milliseconds(350))
                        guard !Task.isCancelled else { return }
                        usuarioLibre = await social.usuarioLibre(usuario)
                    }
                    TextField("Hándicap", value: $hcp, format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.numbersAndPunctuation)
                    Picker("Provincia", selection: $provincia) {
                        Text("Sin indicar").tag("")
                        ForEach(Array(Capitales.porProvincia.keys).sorted(), id: \.self) { Text($0).tag($0) }
                    }
                } footer: { PieForm("Es lo que ven los demás golfistas con cuenta. Tu correo nunca se muestra.") }
            .filaCrema()

                if social.estado?.edad != true {
                    Section {
                        DatePicker("Fecha de nacimiento", selection: $nacimiento,
                                   in: Calendar.current.date(from: DateComponents(year: 1910))!...Calendar.current.date(byAdding: .year, value: -16, to: Date())!,
                                   displayedComponents: .date)
                            .environment(\.locale, Locale(identifier: "es_ES"))
                    } footer: { PieForm("Hay que tener 16 años o más. Solo la ves tú y no se puede cambiar después.") }
            .filaCrema()
                }

                if !social.tienePerfil {
                    Section {
                        Toggle(isOn: $aceptaNormas) {
                            Text("Acepto las normas de Banderín Social y la política de privacidad.")
                        }
                        Link("Leer los términos y la privacidad", destination: URL(string: "https://banderin.es/#terminos")!)
                    } footer: { PieForm("Respeto, nada de spam ni contenido ofensivo. Puedes denunciar y bloquear a cualquiera; revisamos cada denuncia.") }
            .filaCrema()
                }

                Section {
                    TextField("Sobre ti (opcional)", text: $bio, axis: .vertical).lineLimit(2...5)
                    Toggle("Aparecer en búsquedas y sugerencias", isOn: $visible).tint(Tema.acento)
                }
            .filaCrema()

                if social.tienePerfil && red.disponible {
                    Section {
                        Toggle("Cuenta privada", isOn: Binding(get: { red.privado }, set: { v in Task { await red.cambiarPrivado(v) } }))
                            .tint(Tema.acento)
                    } footer: {
                        PieForm(red.privado ? "Solo te siguen las personas que aceptes, y solo ellas ven tus partidas y tus listas." : "Cualquiera con cuenta puede seguirte y ver tus partidas. Si la haces privada, tendrás que aceptar a cada seguidor.")
                    }
            .filaCrema()
                }

                if let error { Section { Text(error).foregroundStyle(Tema.critico) }
            .filaCrema() }
            }
            .formularioBanderin()
            .navigationTitle(social.tienePerfil ? "Editar perfil" : "Crea tu perfil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() }.tint(Tema.crema) }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        let n = nombre.trimmingCharacters(in: .whitespaces)
                        guard n.count >= 2 else { error = "Escribe tu nombre (2 letras o más)."; return }
                        if !usuario.isEmpty && usuario.count < 3 { error = "El usuario tiene que tener al menos 3 caracteres."; return }
                        if usuarioLibre == false { error = "Ese nombre de usuario ya lo tiene otra persona. Prueba con otro."; return }
                        if !social.tienePerfil && !aceptaNormas { error = "Para crear tu perfil tienes que aceptar las normas y la política de privacidad."; return }
                        if let h = hcp, !(-10...54).contains(h) { error = "El hándicap tiene que estar entre +10 y 54."; return }
                        ocupado = true
                        Task {
                            defer { ocupado = false }
                            do {
                                try await social.guardarPerfil(nombre: String(n.prefix(40)), usuario: usuario.isEmpty ? nil : usuario, hcp: hcp, provincia: provincia.isEmpty ? nil : provincia,
                                                               bio: bio.isEmpty ? nil : String(bio.prefix(280)), visible: visible,
                                                               nacimiento: social.estado?.edad == true ? nil : nacimiento)
                                if let f = fotoNueva { try await social.cambiarFoto(f) }
                                else if quitarFoto { try await social.cambiarFoto(nil) }
                                cerrar()
                            } catch { self.error = SocialStore.mensaje(error) }
                        }
                    }
                    .tint(Tema.crema).fontWeight(.semibold)
                    .disabled(ocupado)
                }
            }
            .onAppear {
                if let y = social.yo {
                    nombre = y.nombre; usuario = y.usuario ?? ""; hcp = y.hcp; provincia = y.provincia ?? ""; bio = y.bio ?? ""; visible = y.visible ?? true
                } else {
                    // Lo que ya sabemos de su perfil de golfista.
                    hcp = perfil.handicap
                    if let n = perfil.nacimiento, let d = Calendar.current.date(from: DateComponents(year: n, month: 6, day: 15)) { nacimiento = d }
                    provincia = perfil.provincias.first ?? ""
                }
            }
        }
        .tint(Tema.acento)
        .preferredColorScheme(.light)
        .onChange(of: eleccion) { _, item in
            Task {
                if let d = try? await item?.loadTransferable(type: Data.self), let img = UIImage(data: d) {
                    fotoNueva = img; quitarFoto = false
                }
            }
        }
    }
}

// MARK: - Crear partida (botón central)

struct CrearPartidaView: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var nav: Navegacion
    @EnvironmentObject var avisos: AvisosStore
    @Environment(\.dismiss) private var cerrar
    let torneo: Torneo?

    @State private var n = SocialStore.NuevaPartida()
    @State private var conHora = true
    @State private var hora = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
    @State private var conHcp = false
    @State private var hmin = 0.0
    @State private var hmax = 36.0
    @State private var error: String?
    @State private var ocupado = false
    @State private var acceso: AccesoView.Modo?
    @State private var perfilJugador = false
    enum ModoCrear: Hashable { case buscar, jugar }
    @State private var modo: ModoCrear = .buscar
    @State private var jugando: Partida?
    @State private var tarjeta: TarjetaCampo?
    @ObservedObject private var tarjetasCampo = TarjetasStore.compartido

    private var clubes: [String] { Array(Set(datos.torneos.compactMap(\.club) + perfil.clubs + perfil.clubsSocio)).sorted() }
    private var sugerencias: [String] {
        let q = n.campo.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        guard q.count >= 2, !clubes.contains(n.campo) else { return [] }
        return clubes.filter { $0.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current).contains(q) }.prefix(5).map { $0 }
    }

    var body: some View {
        NavigationStack {
            Group {
                if !social.conectado {
                    aviso(icono: "person.crop.circle", titulo: "Entra para publicar", texto: "Con tu cuenta de banderín (la misma de la web) puedes organizar partidas y que otros se apunten.", boton: "Entrar o crear cuenta") { acceso = .entrar }
                } else if !social.tienePerfil {
                    aviso(icono: "person.crop.circle.badge.plus", titulo: "Antes, tu perfil de jugador", texto: "Tu nombre y tu hándicap, para que sepan con quién van a jugar.", boton: "Crear perfil") { perfilJugador = true }
                } else {
                    formulario
                }
            }
            .navigationTitle(modo == .buscar ? "Nueva partida" : "Jugar ahora")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $jugando) { p in JuegoView(partida: p, social: social) }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } } }
        }
        .tint(Tema.acento)
        .sheet(item: $acceso) { AccesoView(modo: $0) }
        .fullScreenCover(isPresented: $perfilJugador) { PerfilJugadorForm() }
        .onAppear {
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "modoVideo"), torneo == nil, n.campo.isEmpty {
                n.provincia = "Barcelona"; n.plazas = 3
                n.nota = "Fourball el sábado por la mañana. Después, comida en el club."
                n.fecha = Calendar.current.date(byAdding: .day, value: 4, to: Date()) ?? Date()
            }
            #endif
            if let t = torneo {
                n.torneo = t; n.campo = t.club ?? ""; n.provincia = t.prov
                n.fecha = Fecha.fecha(max(t.s, Fecha.hoy)) ?? Date()
            }
        }
    }

    private var formulario: some View {
        Form {
            Section {
                Picker("Qué quieres", selection: $modo) {
                    Text("Buscar gente").tag(ModoCrear.buscar)
                    Text("Jugar ahora").tag(ModoCrear.jugar)
                }
                .pickerStyle(.segmented)
                .padding(3).background(Tema.crema, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
            } footer: {
                PieForm(modo == .buscar ? "Publica dónde y cuándo juegas para que se apunte gente." : "Empieza ya el juego en directo con quien estés. Al terminar eliges si la publicas o la guardas solo para ti.")
            }
            if modo == .buscar {

            Section {
                TextField("Campo o club", text: $n.campo)
                ForEach(sugerencias, id: \.self) { c in
                    Button { n.campo = c; n.provincia = datos.torneos.first { $0.club == c }?.prov } label: { Label(c, systemImage: "flag") }
                }
                Picker("Para un torneo", selection: Binding(get: { n.torneo }, set: { t in
                    n.torneo = t
                    if let t { n.campo = t.club ?? n.campo; n.provincia = t.prov; n.fecha = Fecha.fecha(max(t.s, Fecha.hoy)) ?? n.fecha }
                })) {
                    Text("No, es una partida").tag(Torneo?.none)
                    ForEach(torneosElegibles) { t in Text("\(Fecha.corta(t.s)) · \(t.n)").tag(Torneo?.some(t)) }
                }
            } header: { CabeceraForm("Dónde") }
            .filaCrema()
            Section {
                DatePicker("Día", selection: $n.fecha, in: Date()...Calendar.current.date(byAdding: .day, value: 180, to: Date())!, displayedComponents: .date)
                Toggle("Hora de salida", isOn: $conHora)
                if conHora { DatePicker("Hora", selection: $hora, displayedComponents: .hourAndMinute) }
            } header: { CabeceraForm("Cuándo") }
            .filaCrema()
            .environment(\.locale, Locale(identifier: "es_ES"))
            Section {
                Stepper("Busco \(n.plazas) jugador\(n.plazas == 1 ? "" : "es")", value: $n.plazas, in: 1...3)
                Toggle("Limitar por hándicap", isOn: $conHcp)
                if conHcp {
                    Stepper("Desde \(PerfilStore.hcpCorto(hmin))", value: $hmin, in: -10...hmax, step: 1)
                    Stepper("Hasta \(PerfilStore.hcpCorto(hmax))", value: $hmax, in: hmin...54, step: 1)
                }
                Toggle("Solo gente que sigo y me sigue", isOn: $n.soloAmigos)
            } header: { CabeceraForm("Con quién") }
            .filaCrema()
            Section {
                HStack {
                    Text("Precio por jugador")
                    Spacer()
                    TextField("Ej.: 65", value: $n.precio, format: .number)
                        .keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(maxWidth: 90)
                    Text("€").foregroundStyle(Tema.apagado)
                }
            } header: { CabeceraForm("Precio") } footer: {
                PieForm("Lo que paga cada uno: green fee, buggy si va incluido o la inscripción del torneo. Pon 0 si no cuesta nada.")
            }
            .filaCrema()
            Section {
                TextField("Ej.: salimos del tee 1, vamos en buggy…", text: $n.nota, axis: .vertical).lineLimit(2...5)
            } header: { CabeceraForm("Nota (opcional)") }
            .filaCrema()
            if let error { Section { Text(error).foregroundStyle(Tema.critico) }
            .filaCrema() }
            Section {
                BotonFormulario(titulo: "Publicar partida", ocupado: ocupado, activo: n.campo.trimmingCharacters(in: .whitespaces).count >= 2) { publicar() }
            } footer: { PieForm("La verán los golfistas con cuenta de banderín, en la app y en la web. Podrás aceptar o rechazar a quien se apunte.") }
        
            } else {
                Section {
                    if let t = tarjeta {
                        HStack(spacing: 10) {
                            Image(systemName: "flag.fill").foregroundStyle(Tema.acento)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(t.titulo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                Text(t.resumen).font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                            }
                            Spacer()
                            Button("Cambiar") { tarjeta = nil; n.campo = "" }.font(Tema.sans(14, .semibold))
                        }
                    } else {
                        TextField("Busca tu campo: nombre, pueblo o provincia", text: $n.campo).autocorrectionDisabled()
                        let q = n.campo.trimmingCharacters(in: .whitespaces)
                        if q.count >= 2 {
                            let r = tarjetasCampo.buscar(q, limite: 8)
                            ForEach(r) { x in
                                Button { tarjeta = x; n.campo = x.club ?? x.n; n.provincia = x.prov } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(x.titulo).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta)
                                        Text(x.resumen).font(Tema.sans(12)).foregroundStyle(Tema.apagado)
                                    }
                                }
                            }
                            if r.isEmpty {
                                Text(tarjetasCampo.campos.isEmpty ? "Cargando campos…" : "No tenemos la tarjeta de ese campo. Puedes jugar igual y poner el par de cada hoyo.")
                                    .font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                            }
                        }
                    }
                } header: { CabeceraForm("¿Dónde juegas?") } footer: {
                    PieForm(tarjeta == nil ? "Elige el campo y el recorrido: se carga su tarjeta con el par y el hándicap de cada hoyo." : "Con su tarjeta: par y hándicap de cada hoyo.")
                }
                .filaCrema()
                .task { await tarjetasCampo.cargar(cuenta: social.cuenta) }
                if let error { Section { Text(error).foregroundStyle(Tema.critico) }.filaCrema() }
                Section {
                    BotonFormulario(titulo: "Empezar a jugar", ocupado: ocupado, activo: n.campo.trimmingCharacters(in: .whitespaces).count >= 2) { jugarAhora() }
                } footer: { PieForm("Después eliges la modalidad, los jugadores y sus hándicaps. Nadie la ve hasta que tú decidas publicarla.") }
            }
        }
            .formularioBanderin()
    }

    /// Torneos a los que tiene sentido ir en grupo: guardados y de lo que sigue, próximos.
    private var torneosElegibles: [Torneo] {
        let hoy = Fecha.hoy, tope = Fecha.sumar(dias: 180, a: hoy)
        var r = datos.torneos.filter { $0.fin >= hoy && $0.s <= tope && (perfil.estaGuardado($0) || perfil.sigue($0)) }
        if let t = n.torneo, !r.contains(t) { r.insert(t, at: 0) }
        return Array(r.prefix(40))
    }

    private func jugarAhora() {
        ocupado = true; error = nil
        Task {
            defer { ocupado = false }
            do {
                let p = try await social.jugarAhora(campo: n.campo, provincia: n.provincia)
                if let t = tarjeta { TarjetasStore.compartido.elegida[p.id] = t }
                jugando = p
            }
            catch { self.error = SocialStore.mensaje(error) }
        }
    }

    private func publicar() {
        guard let pr = n.precio else { error = "Pon el precio por jugador (0 si no cuesta nada)."; return }
        guard (0...2000).contains(pr) else { error = "El precio tiene que estar entre 0 y 2.000 €."; return }
        n.hora = conHora ? hora : nil
        n.hcpMin = conHcp ? hmin : nil
        n.hcpMax = conHcp ? hmax : nil
        ocupado = true
        Task {
            defer { ocupado = false }
            do {
                try await social.publicar(n)
                if avisos.permiso == .notDetermined { await avisos.pedirPermiso() }
                cerrar()
                nav.pestana = .partidas
            } catch { self.error = SocialStore.mensaje(error) }
        }
    }

    private func aviso(icono: String, titulo: String, texto: String, boton: String, accion: @escaping () -> Void) -> some View {
        VStack(spacing: 14) {
            Image(systemName: icono).font(.system(size: 44)).foregroundStyle(Tema.acento)
            Text(titulo).font(Tema.serif(26)).foregroundStyle(Tema.tinta)
            Text(texto).font(Tema.sans(15)).foregroundStyle(Tema.apagado).multilineTextAlignment(.center)
            Button(boton, action: accion).buttonStyle(.borderedProminent).tint(Tema.acento).font(Tema.sans(16, .semibold)).padding(.top, 6)
        }
        .padding(30).frame(maxWidth: .infinity, maxHeight: .infinity).background(Tema.crema)
    }
}
