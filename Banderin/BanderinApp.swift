import SwiftUI
import Security
import UserNotifications

@main
struct BanderinApp: App {
    @StateObject private var datos = DataStore()
    @StateObject private var perfil = PerfilStore()
    @StateObject private var cuenta: CuentaStore
    @StateObject private var social: SocialStore
    @StateObject private var red: RedStore
    @StateObject private var nav = Navegacion()
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @ObservedObject private var avisos = AvisosStore.compartido
    @Environment(\.scenePhase) private var fase

    init() {
        Tema.registrarFuentes()
        #if DEBUG
        Toques.activar()
        #endif
        let c = CuentaStore()
        _cuenta = StateObject(wrappedValue: c)
        let so = SocialStore(cuenta: c)
        _social = StateObject(wrappedValue: so)
        _red = StateObject(wrappedValue: RedStore(social: so))
    }

    var body: some Scene {
        WindowGroup {
            RaizView()
                .environmentObject(datos)
                .environmentObject(perfil)
                .environmentObject(cuenta)
                .environmentObject(social)
                .environmentObject(red)
                .environmentObject(nav)
                .environmentObject(avisos)
                .tint(Tema.acento)
                .preferredColorScheme(.dark)
                .task {
                    cuenta.conectar(perfil)
                    async let a: Void = datos.refrescar()
                    async let b: Void = cuenta.sincronizar()
                    async let c: Void = social.cargar()
                    _ = await (a, b, c)
                    await red.cargar()
                    await alDia()
                    #if DEBUG
                    if UserDefaults.standard.bool(forKey: "pruebaSocial") { await PruebaSocial.ejecutar(social) }
                    if UserDefaults.standard.bool(forKey: "pruebaFoto") { await PruebaSocial.foto(social) }
                    if UserDefaults.standard.bool(forKey: "capturaWidgets") { CapturaWidgets.guardar() }
                    if UserDefaults.standard.bool(forKey: "pruebaAvisos") {
                        await avisos.pedirPermiso()
                        await programarAvisos()
                        let p = await UNUserNotificationCenter.current().pendingNotificationRequests()
                        NSLog("PRUEBA avisos permiso=\(avisos.permiso.rawValue) programados=\(p.count)")
                        for r in p.prefix(6) {
                            let f = (r.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()
                            NSLog("PRUEBA aviso \(f.map { $0.formatted(date: .abbreviated, time: .shortened) } ?? "-") · \(r.content.title) · \(r.content.body)")
                        }
                    }
                    #endif
                }
                .onChange(of: fase) { _, nueva in
                    // Al volver a la app se traen los torneos del día y lo que se haya cambiado en la web.
                    if nueva == .active {
                        Task {
                            async let a: Void = datos.refrescar()
                            async let b: Void = cuenta.sincronizar()
                            async let c: Void = social.cargar()
                            _ = await (a, b, c)
                            await alDia()
                        }
                    }
                    if nueva == .background { avisos.programarFondo() }
                }
                .onChange(of: cuenta.usuario) { _, _ in Task { await social.cargar(); await red.cargar(); await alDia() } }
                .onChange(of: perfil.revision) { _, _ in Task { await programarAvisos() } }
                .onChange(of: avisos.activos) { _, _ in Task { await programarAvisos() } }
                .onChange(of: avisos.permiso) { _, _ in Task { await programarAvisos() } }
                .onChange(of: avisos.tokenPush) { _, _ in Task { await avisos.registrarDispositivo(cuenta) } }
                .onChange(of: social.proximasMias.map(\.id)) { _, _ in Task { await programarAvisos() } }
        }
        // En segundo plano (cuando iOS lo permite): mirar Social y avisar de lo nuevo.
        .backgroundTask(.appRefresh(AvisosStore.tareaFondo)) {
            await social.cargar()
            await avisos.comprobarSocial(social, solicitudesMias: social.solicitudesMias)
            await MainActor.run { avisos.programarFondo() }
        }
    }

    @MainActor private func alDia() async {
        await avisos.registrarDispositivo(cuenta)
        await avisos.cargarPreferencias(cuenta)
        await programarAvisos()
        await avisos.comprobarSocial(social, solicitudesMias: social.solicitudesMias)
    }

    @MainActor private func programarAvisos() async {
        await avisos.programar(torneos: datos.torneos, guardados: perfil.estaGuardado, partidas: social.proximasMias)
        actualizarWidgets()
    }

    /// Deja a los widgets tus próximas partidas y favoritos.
    @MainActor private func actualizarWidgets() {
        let hoy = Fecha.hoy
        let partidas = social.proximasMias.prefix(6).map { p in
            Instantanea.Partida(id: p.id, titulo: p.torneo ?? p.campo, campo: p.campo, fecha: p.fecha, hora: p.horaCorta,
                                plazas: p.plazas, dentro: social.aceptados[p.id] ?? 0, mia: p.autor == social.miId)
        }
        let favoritos = datos.torneos.filter { $0.fin >= hoy && perfil.estaGuardado($0) }.sorted { $0.s < $1.s }.prefix(8).map { t in
            Instantanea.Torneo(id: t.id, nombre: t.n, club: t.nombreClub, fecha: t.s, cierra: t.cl, url: t.url)
        }
        Instantanea(partidas: Array(partidas), favoritos: Array(favoritos), actualizado: Date()).guardar()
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
    @EnvironmentObject var avisos: AvisosStore
    @EnvironmentObject var datos: DataStore
    @State private var abierto: Abierto?
    enum Abierto: Identifiable { case torneo(Torneo), partida(Partida), jugador(Jugador)
        var id: String { switch self { case .torneo(let t): return t.id; case .partida(let p): return p.id; case .jugador(let j): return j.id } } }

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
        .onChange(of: avisos.destino) { _, d in
            guard let d else { return }
            avisos.destino = nil
            switch d {
            case .torneo(let u): if let t = datos.torneos.first(where: { $0.url == u }) { abierto = .torneo(t) }
            case .partida(let id): Task { if let p = try? await social.partida(id) { abierto = .partida(p) } }
            case .amigos: nav.pestana = .partidas
            case .perfil(let id): Task { await social.cargarJugadores([id]); abierto = .jugador(social.jugadores[id] ?? Jugador(user_id: id, nombre: "Jugador")) }
            }
        }
        // Enlaces banderin:// (widgets): banderin://partida/ID · banderin://torneo?u=URL · banderin://crear · banderin://explorar
        .onOpenURL { u in
            guard u.scheme == "banderin" else { return }
            switch u.host {
            case "partida": let id = u.lastPathComponent; Task { if let p = try? await social.partida(id) { abierto = .partida(p) } }
            case "torneo":
                let q = URLComponents(url: u, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "u" }?.value
                if let t = datos.torneos.first(where: { $0.url == q }) { abierto = .torneo(t) } else { nav.explorar() }
            case "crear": nav.crearPartida()
            case "explorar": nav.explorar()
            default: break
            }
        }
        .sheet(item: $abierto) { a in
            NavigationStack {
                switch a {
                case .torneo(let t): DetalleTorneoView(torneo: t)
                case .partida(let p): PartidaView(partida: p)
                case .jugador(let j): JugadorView(jugador: j)
                }
            }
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

#if DEBUG
/// Recorrido de prueba de Social contra la base de datos real. Solo en depuración, con -pruebaSocial YES.
enum PruebaSocial {
    @MainActor static func foto(_ s: SocialStore) async {
        func log(_ t: String) { NSLog("PRUEBA \(t)") }
        await s.cargar()
        guard let yo = s.yo else { log("sin perfil; conectado=\(s.conectado)"); return }
        if let f = yo.foto {
            log("ya tiene foto \(f); enlace=\(s.urlFoto(yo) != nil)")
            if let u = s.urlFoto(yo), let (d, r) = try? await URLSession.shared.data(from: u) {
                log("descarga \((r as? HTTPURLResponse)?.statusCode ?? 0), \(d.count) bytes, imagen=\(UIImage(data: d) != nil)")
            }
            return
        }
        let img = UIGraphicsImageRenderer(size: CGSize(width: 900, height: 600)).image { c in
            UIColor(red: 0.12, green: 0.42, blue: 0.27, alpha: 1).setFill(); c.fill(CGRect(x: 0, y: 0, width: 900, height: 600))
        }
        do {
            try await s.cambiarFoto(img)
            let y2 = s.yo
            log("subida OK ruta=\(y2?.foto ?? "-") enlace=\(s.urlFoto(y2) != nil)")
            if let u = s.urlFoto(y2), let (d, _) = try? await URLSession.shared.data(from: u) {
                let i = UIImage(data: d); log("descarga \(d.count) bytes, tamaño=\(i.map { "\(Int($0.size.width))x\(Int($0.size.height))" } ?? "-")")
            }
            try await s.cambiarFoto(nil)
            log("quitada OK foto=\(s.yo?.foto ?? "ninguna")")
        } catch { log("ERROR \(error) -> \(SocialStore.mensaje(error))") }
    }

    @MainActor static func ejecutar(_ s: SocialStore) async {
        func log(_ t: String) { NSLog("PRUEBA \(t)") }
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: "prueba"]
        SecItemDelete(q as CFDictionary)
        var a = q; a[kSecValueData as String] = Data([1]); a[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        log("llavero guardar=\(SecItemAdd(a as CFDictionary, nil))")
        await s.cargar()
        guard s.tienePerfil else { log("sin perfil; conectado=\(s.conectado) estado=\(String(describing: s.estado)) error=\(s.error ?? "ninguno")"); return }
        var n = SocialStore.NuevaPartida()
        n.campo = "Prueba app (se borra sola)"
        n.fecha = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        n.plazas = 1
        n.nota = "Prueba automática de la app; se borra en unos segundos."
        do {
            let id = try await s.publicar(n); log("publicar OK \(id)")
            guard let p = try await s.partida(id) else { log("leer FALLO"); return }
            log("leer OK campo=\(p.campo) fecha=\(p.fecha) en mias=\(s.mias.contains { $0.id == id })")
            try await s.escribir(p, "Mensaje de prueba"); let m = try await s.mensajes(p); log("chat OK \(m.count) mensaje(s): \(m.first?.texto ?? "-")")
            try await s.alternarCerrada(p); log("cerrar OK cerrada=\((try await s.partida(id))?.cerrada ?? false)")
            try await s.borrar(p); log("borrar OK queda=\((try await s.partida(id)) != nil)")
        } catch { log("ERROR \(error) -> \(SocialStore.mensaje(error))") }
    }
}
#endif

#if DEBUG
import WidgetKit
/// Pinta los widgets en imágenes (Documents/widget-*.png) para revisarlos sin colocarlos a mano.
enum CapturaWidgets {
    @MainActor static func guardar() {
        let e = Entrada(date: Date(), datos: Instantanea.leer() ?? Entrada.ejemplo.datos)
        let ej = Entrada.ejemplo
        let casos: [(String, CGSize, AnyView)] = [
            ("pequeno", CGSize(width: 170, height: 170), AnyView(VistaProxima(e: ej, forzada: .systemSmall))),
            ("mediano", CGSize(width: 364, height: 170), AnyView(VistaProxima(e: ej, forzada: .systemMedium))),
            ("agenda", CGSize(width: 364, height: 382), AnyView(VistaAgenda(e: e, forzada: .systemLarge))),
            ("vacio", CGSize(width: 170, height: 170), AnyView(VistaProxima(e: Entrada(date: Date(), datos: nil), forzada: .systemSmall))),
        ]
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        for (n, tam, v) in casos {
            let vista = v.padding(16).frame(width: tam.width, height: tam.height)
                .background(CW.fondo).clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            let r = ImageRenderer(content: vista); r.scale = 3
            if let d = r.uiImage?.pngData() { try? d.write(to: dir.appendingPathComponent("widget-\(n).png")) }
        }
        NSLog("WIDGETS \(dir.path)")
    }
}
#endif
