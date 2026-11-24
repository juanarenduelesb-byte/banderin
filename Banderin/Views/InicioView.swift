import SwiftUI

/// Pantalla de inicio: lo que interesa hoy, en bloques cortos que se recorren de lado.
/// Cada bloque termina en «Ver todos», que abre Explorar ya filtrado. Nada de lista infinita.
struct InicioView: View {
    @EnvironmentObject var datos: DataStore
    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var cuenta: CuentaStore
    @EnvironmentObject var nav: Navegacion

    var body: some View {
        NavigationStack {
            let hoy = Fecha.hoy
            let futuros = datos.torneos.filter { $0.fin >= hoy }
            let (sab, dom) = TorneosView.finDeSemana()
            let finde = futuros.filter { $0.s <= dom && $0.fin >= max(sab, hoy) }.sorted(by: Self.orden(perfil))
            let cierran = futuros.filter(\.cierraPronto).sorted { ($0.cl ?? "", $0.s) < ($1.cl ?? "", $1.s) }
            let guardados = futuros.filter(perfil.estaGuardado).sorted { $0.s < $1.s }
            let sigo = futuros.filter(perfil.sigue).filter { !perfil.estaGuardado($0) }
            let paraMi = perfil.tienePerfil ? futuros.filter { perfil.encaja($0)?.ok == true && $0.estado().estaAbierta } : []

            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    cabecera(total: futuros.count)

                    if datos.torneos.isEmpty && datos.cargando {
                        ProgressView().tint(Tema.crema).frame(maxWidth: .infinity).padding(40)
                    }
                    if let e = datos.error {
                        Label(e, systemImage: "wifi.exclamationmark").font(Tema.sans(13)).foregroundStyle(Tema.arena).padding(.horizontal, 24)
                    }

                    if !social.proximasMias.isEmpty || !guardados.isEmpty {
                        Seccion(titulo: "Lo tuyo", subtitulo: "Tus partidas y torneos guardados") {
                            ForEach(social.proximasMias.prefix(6)) { p in
                                NavigationLink(value: p) { TarjetaPartida(partida: p) }.buttonStyle(.plain)
                            }
                            ForEach(guardados.prefix(8)) { t in
                                NavigationLink(value: t) { TarjetaTorneo(torneo: t) }.buttonStyle(.plain)
                            }
                        }
                    }

                    if !finde.isEmpty {
                        Seccion(titulo: "Este fin de semana", subtitulo: "\(finde.count) torneos", verTodos: { nav.explorar(.finde) }) {
                            ForEach(finde.prefix(10)) { t in NavigationLink(value: t) { TarjetaTorneo(torneo: t) }.buttonStyle(.plain) }
                        }
                    }

                    if !cierran.isEmpty {
                        Seccion(titulo: "Cierran pronto", subtitulo: "Inscripción abierta, pocos días", verTodos: { nav.explorar(.cierran) }) {
                            ForEach(cierran.prefix(10)) { t in NavigationLink(value: t) { TarjetaTorneo(torneo: t) }.buttonStyle(.plain) }
                        }
                    }

                    PartidasInicio()

                    if !paraMi.isEmpty {
                        Seccion(titulo: "Encajan contigo", subtitulo: "Abiertos y según tu perfil", verTodos: { nav.explorar(.encajan) }) {
                            ForEach(paraMi.prefix(10)) { t in NavigationLink(value: t) { TarjetaTorneo(torneo: t) }.buttonStyle(.plain) }
                        }
                    }

                    if !sigo.isEmpty {
                        Seccion(titulo: "De lo que sigues", subtitulo: seguidosTexto) {
                            ForEach(sigo.prefix(10)) { t in NavigationLink(value: t) { TarjetaTorneo(torneo: t) }.buttonStyle(.plain) }
                        }
                    } else {
                        Invitacion(icono: "star", titulo: "Sigue tu club o tu provincia",
                                   texto: "Sus torneos aparecerán aquí nada más publicarse.",
                                   boton: "Elegir") { nav.pestana = .perfil }
                    }

                    ResultadosInicio()

                    Button { nav.explorar(mapa: true) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "map").font(.system(size: 20, weight: .semibold)).foregroundStyle(Tema.acento)
                                .frame(width: 44, height: 44).background(Tema.tinte, in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Ver el mapa de torneos").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                                Text("Todos los campos de España, cerca de ti").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Tema.apagado)
                        }
                        .padding(16).tarjetaCrema(radio: 22)
                    }
                    .buttonStyle(.plain).padding(.horizontal, 16)

                    Color.clear.frame(height: 20)
                }
                .padding(.top, 4)
            }
            .fondoWeb()
            .refreshable {
                async let a: Void = datos.refrescar()
                async let b: Void = social.cargar()
                _ = await (a, b)
            }
            .navigationDestination(for: Torneo.self) { DetalleTorneoView(torneo: $0) }
            .navigationDestination(for: Partida.self) { PartidaView(partida: $0) }
            .navigationDestination(for: Pasado.self) { _ in ResultadosView() }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var seguidosTexto: String {
        (perfil.provincias + perfil.clubs).prefix(3).joined(separator: ", ")
    }

    private func cabecera(total: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 8) {
                    Banderin(color: Tema.crema).scaleEffect(1.25)
                    Text("banderín").font(Tema.logo(22)).foregroundStyle(Tema.crema)
                }
                Spacer()
                Button { nav.explorar() } label: {
                    Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .semibold)).foregroundStyle(Tema.crema)
                        .frame(width: 42, height: 42).background(Color.white.opacity(0.1), in: Circle())
                }
                .accessibilityLabel("Buscar torneos")
            }
            .padding(.bottom, 12)
            Antetitulo(texto: Fecha.cabecera(Fecha.hoy))
            Text(saludo).font(Tema.serif(32)).foregroundStyle(Tema.superficie).fixedSize(horizontal: false, vertical: true)
            Text(resumen(total: total))
                .font(Tema.sans(15)).foregroundStyle(Tema.superficie.opacity(0.75))
        }
        .padding(.horizontal, 24).padding(.top, 8)
    }

    /// Lo más útil en una línea: tu próxima partida si la hay; si no, cuántos torneos hay.
    private func resumen(total: Int) -> String {
        if let p = social.proximasMias.first {
            let cuando = p.fecha == Fecha.hoy ? "Hoy" : p.fecha == Fecha.sumar(dias: 1, a: Fecha.hoy) ? "Mañana" : "El \(Fecha.corta(p.fecha))"
            return "\(cuando) juegas en \(p.campo)" + (p.horaCorta.map { " a las \($0)" } ?? "") + "."
        }
        return "\(total) torneos de federaciones y clubes, revisados " + (datos.actualizado.map { "el \(Fecha.corta($0))" } ?? "cada mañana") + "."
    }

    private var saludo: String {
        if let n = social.yo?.nombre.split(separator: " ").first { return "Hola, \(n)." }
        return "Encuentra tu próximo torneo."
    }

    /// Primero lo abierto, luego por fecha: lo que se puede apuntar va delante.
    static func orden(_ perfil: PerfilStore) -> (Torneo, Torneo) -> Bool {
        { a, b in
            let ea = a.estado().estaAbierta, eb = b.estado().estaAbierta
            if ea != eb { return ea }
            return (a.s, a.n) < (b.s, b.n)
        }
    }
}

// MARK: - Bloques

/// Un bloque de Inicio: título, subtítulo, «Ver todos» y tarjetas que se desplazan de lado.
struct Seccion<C: View>: View {
    let titulo: String
    var subtitulo: String?
    var verTodos: (() -> Void)?
    @ViewBuilder let contenido: C

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(titulo).font(Tema.serif(24)).foregroundStyle(Tema.superficie)
                    if let subtitulo { Text(subtitulo).font(Tema.sans(13)).foregroundStyle(Tema.superficie.opacity(0.65)).lineLimit(1) }
                }
                Spacer()
                if let verTodos {
                    Button("Ver todos", action: verTodos).font(Tema.sans(14, .semibold)).foregroundStyle(Tema.oroClaro)
                }
            }
            .padding(.horizontal, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 12) { contenido }
                    .padding(.horizontal, 16)
                    .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }
}

/// Tarjeta de torneo para los carruseles: dibujo del green, fecha, nombre, club y estado.
struct TarjetaTorneo: View {
    /// Todas las tarjetas de los carruseles miden lo mismo, sean torneos o partidas.
    static let alto: CGFloat = 230
    @EnvironmentObject var perfil: PerfilStore
    let torneo: Torneo
    var body: some View {
        let est = torneo.estado()
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                GreenDibujo(semilla: torneo.id).frame(height: 84).clipped()
                SelloFecha(fecha: torneo.s).scaleEffect(0.82, anchor: .topLeading).padding(10)
                if perfil.estaGuardado(torneo) {
                    Image(systemName: "star.fill").font(.system(size: 13)).foregroundStyle(Tema.oro)
                        .padding(8).background(Tema.crema, in: Circle())
                        .frame(maxWidth: .infinity, alignment: .trailing).padding(10)
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(est.largo).font(Tema.sans(13, .semibold)).foregroundStyle(colorEstado(est, torneo)).lineLimit(1)
                Text(torneo.n).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(2, reservesSpace: true)
                Text(torneo.nombreClub).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                HStack {
                    Text(torneo.provincia).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                    Spacer()
                    if let p = torneo.price { Text(DetalleTorneoView.euros(p)).font(Tema.sans(14, .bold)).foregroundStyle(Tema.tinta) }
                }
            }
            .padding(14)
            Spacer(minLength: 0)
        }
        .frame(width: 250, height: TarjetaTorneo.alto, alignment: .top)
        .tarjetaCrema(radio: 22)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

func colorEstado(_ e: EstadoInscripcion, _ t: Torneo) -> Color {
    switch e {
    case .cerrada: return Tema.critico
    case .abierta, .abiertaHasta: return t.cierraPronto ? Tema.aviso : Tema.acento
    case .abreEl: return Tema.oro
    default: return Tema.apagado
    }
}

/// Tarjeta de partida (social) para los carruseles.
struct TarjetaPartida: View {
    @EnvironmentObject var social: SocialStore
    let partida: Partida
    var body: some View {
        let libres = social.libres(partida)
        let mia = partida.autor == social.miId
        VStack(alignment: .leading, spacing: 0) {
            // Cabecera verde oscura: a simple vista se distingue una partida de un torneo.
            ZStack(alignment: .topLeading) {
                GreenDibujo(semilla: partida.id, oscuro: true).frame(height: 84).clipped().background(Tema.fondoOscuro)
                SelloFecha(fecha: partida.fecha).scaleEffect(0.82, anchor: .topLeading).padding(10)
                Text(partida.esTorneo ? "TORNEO EN GRUPO" : "PARTIDA").font(Tema.sans(11, .semibold)).tracking(1.2)
                    .foregroundStyle(Tema.fondoOscuro).padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Tema.arena, in: Capsule())
                    .frame(maxWidth: .infinity, alignment: .trailing).padding(12)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(partida.horaCorta.map { "Salida a las \($0)" } ?? "Hora por concretar").font(Tema.sans(13, .semibold)).foregroundStyle(Tema.acento)
                Text(partida.torneo ?? partida.campo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta).lineLimit(2, reservesSpace: true)
                Text(partida.esTorneo ? partida.campo : (partida.provincia ?? " ")).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                HStack(spacing: 6) {
                    if mia { Text("La organizas tú").font(Tema.sans(13)).foregroundStyle(Tema.apagado) }
                    else if let o = social.jugadores[partida.autor] { AvatarMini(jugador: o, tam: 20); Text(o.nombre).font(Tema.sans(13)).foregroundStyle(Tema.tinta).lineLimit(1) }
                    Spacer()
                    Text(partida.cerrada ? "Cerrada" : libres == 0 ? "Completa" : "\(libres) libre\(libres == 1 ? "" : "s")")
                        .font(Tema.sans(14, .bold)).foregroundStyle(libres == 0 || partida.cerrada ? Tema.apagado : Tema.acento)
                }
            }
            .padding(14)
            Spacer(minLength: 0)
        }
        .frame(width: 250, height: TarjetaTorneo.alto, alignment: .top)
        .tarjetaCrema(radio: 22)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Bloque de partidas abiertas en Inicio (la parte social).
private struct PartidasInicio: View {
    @EnvironmentObject var social: SocialStore
    @EnvironmentObject var nav: Navegacion
    var body: some View {
        if !social.conectado {
            Invitacion(icono: "person.2", titulo: "Encuentra con quién jugar",
                       texto: "Únete a partidas de otros golfistas o publica la tuya en un minuto.",
                       boton: "Ver partidas") { nav.pestana = .partidas }
        } else if social.abiertas.isEmpty {
            Invitacion(icono: "plus.circle", titulo: "Organiza una partida",
                       texto: "Di dónde y cuándo juegas y deja que otros se apunten.",
                       boton: "Crear partida") { nav.crearPartida() }
        } else {
            Seccion(titulo: "Partidas abiertas", subtitulo: "Golfistas buscando compañeros", verTodos: { nav.pestana = .partidas }) {
                ForEach(social.abiertas.prefix(10)) { p in NavigationLink(value: p) { TarjetaPartida(partida: p) }.buttonStyle(.plain) }
            }
        }
    }
}

/// Últimos resultados publicados (enlace a Resultados).
private struct ResultadosInicio: View {
    @EnvironmentObject var datos: DataStore
    var body: some View {
        let ultimos = datos.pasados.filter { $0.res == true }.prefix(3)
        if !ultimos.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Resultados").font(Tema.serif(24)).foregroundStyle(Tema.superficie)
                    Spacer()
                    NavigationLink("Ver todos") { ResultadosView() }.font(Tema.sans(14, .semibold)).foregroundStyle(Tema.oroClaro)
                }
                .padding(.horizontal, 24)
                VStack(spacing: 0) {
                    ForEach(Array(ultimos)) { p in
                        Link(destination: p.url.flatMap(URL.init(string:)) ?? DataStore.base) {
                            HStack(spacing: 12) {
                                Image(systemName: "trophy.fill").foregroundStyle(Tema.oro).frame(width: 18)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.n).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta).lineLimit(1)
                                    Text([p.club, Fecha.corta(p.s)].compactMap { $0 }.joined(separator: " · ")).font(Tema.sans(13)).foregroundStyle(Tema.apagado).lineLimit(1)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Tema.apagado)
                            }
                            .padding(.horizontal, 16).padding(.vertical, 13)
                        }
                        if p.id != ultimos.last?.id { Linea() }
                    }
                }
                .tarjetaCrema(radio: 22).padding(.horizontal, 16)
            }
        }
    }
}

/// Tarjeta que invita a hacer algo cuando un bloque está vacío.
struct Invitacion: View {
    let icono: String, titulo: String, texto: String, boton: String
    let accion: () -> Void
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icono).font(.system(size: 19, weight: .semibold)).foregroundStyle(Tema.acento)
                .frame(width: 44, height: 44).background(Tema.tinte, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(titulo).font(Tema.sans(16, .semibold)).foregroundStyle(Tema.tinta)
                Text(texto).font(Tema.sans(14)).foregroundStyle(Tema.apagado).fixedSize(horizontal: false, vertical: true)
                Button(boton, action: accion).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento).padding(.top, 6)
            }
            Spacer(minLength: 0)
        }
        .padding(16).tarjetaCrema(radio: 22).padding(.horizontal, 16)
    }
}

/// Foto del jugador o, si no tiene, círculo con sus iniciales (mismo color siempre para la misma persona).
struct AvatarMini: View {
    @EnvironmentObject var social: SocialStore
    let jugador: Jugador?
    var tam: CGFloat = 24
    var body: some View {
        ZStack {
            Circle().fill(AvatarMini.color(jugador?.user_id ?? ""))
            Text(jugador?.iniciales ?? "?").font(Tema.sans(tam * 0.42, .bold)).foregroundStyle(Tema.crema)
            if let u = social.urlFoto(jugador) {
                AsyncImage(url: u) { fase in
                    if let img = fase.image { img.resizable().scaledToFill() }
                }
            }
        }
        .frame(width: tam, height: tam)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }

    /// Paleta de verdes y tierras de la marca; el color sale del id, como colorOf() en la web.
    static func color(_ id: String) -> Color {
        let paleta = [Tema.acento, Color(hex: 0x2E6B4B), Color(hex: 0x8A6D3B), Color(hex: 0x4F6B5A), Color(hex: 0x6B4E2E), Color(hex: 0x24553C)]
        let h = id.unicodeScalars.reduce(UInt32(0)) { $0 &* 31 &+ $1.value }
        return paleta[Int(h % UInt32(paleta.count))]
    }
}
