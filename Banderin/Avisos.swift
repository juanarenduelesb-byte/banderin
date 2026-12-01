import Foundation
import UserNotifications
import BackgroundTasks
import UIKit
import AVFoundation

/// Notificaciones de Banderín.
///
/// 1. Programadas en el propio teléfono (no necesitan servidor): para los torneos guardados, cuándo abre
///    la inscripción, que cierra mañana y que el torneo es mañana; y un recordatorio de tus partidas.
/// 2. De Social: la app mira en segundo plano si alguien ha pedido plaza, si te han aceptado o si te
///    piden amistad, y te avisa. (Para avisos al instante haría falta push con una llave de Apple.)
@MainActor
final class AvisosStore: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let tareaFondo = "es.banderin.app.social"
    /// Una sola instancia: iOS necesita el receptor de avisos desde el primer instante del arranque.
    static let compartido = AvisosStore()

    enum Tipo: String, CaseIterable, Identifiable {
        case abre, cierra, torneo, partida, social
        var id: String { rawValue }
        var titulo: String {
            switch self {
            case .abre: return "Abre la inscripción"
            case .cierra: return "Cierra la inscripción mañana"
            case .torneo: return "El torneo es mañana"
            case .partida: return "Recordatorio de tus partidas"
            case .social: return "Partidas y amigos"
            }
        }
        var detalle: String {
            switch self {
            case .abre: return "De los torneos que tienes en Favoritos"
            case .cierra: return "Para que no se te pase apuntarte"
            case .torneo: return "La víspera de cada favorito"
            case .partida: return "La víspera y dos horas antes"
            case .social: return "Quién pide plaza, si te aceptan, peticiones de amistad"
            }
        }
    }

    @Published private(set) var permiso: UNAuthorizationStatus = .notDetermined
    /// Identificador de push de este iPhone (lo da Apple tras aceptar las notificaciones).
    @Published var tokenPush: String? { didSet { if let tokenPush { ud.set(tokenPush, forKey: "avisos.tokenPush") } } }
    @Published private(set) var programados = 0
    @Published var activos: Set<Tipo> { didSet { ud.set(activos.map(\.rawValue), forKey: "avisos.activos") } }

    /// Lo que pidió abrir la persona al tocar un aviso (lo lee la navegación).
    @Published var destino: Destino?
    enum Destino: Equatable { case torneo(String), partida(String), amigos, perfil(String) }

    // MARK: Sonido y avisos de Social (push)

    /// Sonido de los avisos. Los de golf van dentro de la app (Sonidos/*.caf); «default» es el normal del iPhone.
    enum Sonido: String, CaseIterable, Identifiable {
        case drive, hierro, putt, normal = "default"
        var id: String { rawValue }
        var titulo: String {
            switch self {
            case .drive: return "Drive"
            case .hierro: return "Hierro"
            case .putt: return "Putt al hoyo"
            case .normal: return "El normal del iPhone"
            }
        }
        var detalle: String {
            switch self {
            case .drive: return "Golpe de madera y la bola que se aleja"
            case .hierro: return "Impacto seco de hierro"
            case .putt: return "Toque suave, rueda y cae al hoyo"
            case .normal: return "El sonido de avisos de tu iPhone"
            }
        }
        var notificacion: UNNotificationSound {
            self == .normal ? .default : UNNotificationSound(named: UNNotificationSoundName(rawValue + ".caf"))
        }
    }

    /// Avisos de Social que llegan al instante (push). La preferencia se guarda en tu perfil, así vale en todos tus iPhone.
    enum Push: String, CaseIterable, Identifiable {
        case mensaje, solicitud, aceptada, seguidor, me_gusta, comentario, seguidos, cerca
        var id: String { rawValue }
        var titulo: String {
            switch self {
            case .mensaje: return "Mensajes del chat"
            case .solicitud: return "Te piden plaza"
            case .aceptada: return "Te aceptan en una partida"
            case .seguidor: return "Nuevos seguidores"
            case .me_gusta: return "Me gusta en tus partidas"
            case .comentario: return "Comentarios en tus partidas"
            case .seguidos: return "Partidas de quien sigues"
            case .cerca: return "Partidas nuevas cerca"
            }
        }
        var detalle: String {
            switch self {
            case .mensaje: return "En las partidas en las que juegas"
            case .solicitud: return "Alguien quiere unirse a tu partida"
            case .aceptada: return "Ya tienes partida"
            case .seguidor: return "Y solicitudes si tu cuenta es privada"
            case .me_gusta: return "Como mucho uno cada diez minutos"
            case .comentario: return "Lo que te escriben debajo de tus partidas"
            case .seguidos: return "Cuando publican una partida"
            case .cerca: return "En tus clubes o en tu provincia"
            }
        }
    }
    enum Zona: String, CaseIterable, Identifiable {
        case clubes, provincia, nada
        var id: String { rawValue }
        var titulo: String { self == .clubes ? "Mis clubes" : self == .provincia ? "Mis clubes y mi provincia" : "Ninguna" }
    }

    @Published var sonido: Sonido { didSet { ud.set(sonido.rawValue, forKey: "avisos.sonido") } }
    @Published private(set) var pushApagados: Set<Push> = []
    @Published private(set) var zona: Zona = .clubes
    private var reproductor: AVAudioPlayer?

    /// Suena el sonido elegido para probarlo (respeta el modo silencio del iPhone).
    func probar(_ s: Sonido) {
        if s == .normal { AudioServicesPlaySystemSound(1007); return }
        guard let u = Bundle.main.url(forResource: s.rawValue, withExtension: "caf") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        reproductor = try? AVAudioPlayer(contentsOf: u); reproductor?.play()
    }

    /// Lee del perfil el sonido y qué avisos de Social quieres.
    func cargarPreferencias(_ cuenta: CuentaStore) async {
        guard let me = cuenta.usuario?.id else { return }
        struct Fila: Decodable { var avisos_push: [String: Bool]?; var sonido: String?; var avisos_zona: String? }
        guard let d = try? await cuenta.api("rest/v1/social_perfiles?select=avisos_push,sonido,avisos_zona&user_id=eq.\(me)"),
              let f = (try? JSONDecoder().decode([Fila].self, from: d))?.first else { return }
        pushApagados = Set((f.avisos_push ?? [:]).filter { !$0.value }.compactMap { Push(rawValue: $0.key) })
        if let z = f.avisos_zona.flatMap(Zona.init) { zona = z }
        // De momento siempre el sonido normal de iOS (los de golf están en Sonidos-borrador hasta tener unos buenos).
        sonido = .normal; _ = f.sonido
    }

    func cambiar(_ p: Push, activo: Bool, _ cuenta: CuentaStore) async {
        if activo { pushApagados.remove(p) } else { pushApagados.insert(p) }
        await guardarPreferencias(cuenta)
    }
    func cambiar(zona z: Zona, _ cuenta: CuentaStore) async { zona = z; await guardarPreferencias(cuenta) }
    func cambiar(sonido so: Sonido, _ cuenta: CuentaStore) async { sonido = so; probar(so); await guardarPreferencias(cuenta) }

    private func guardarPreferencias(_ cuenta: CuentaStore) async {
        guard let me = cuenta.usuario?.id else { return }
        let mapa = Dictionary(uniqueKeysWithValues: pushApagados.map { ($0.rawValue, false) })
        _ = try? await cuenta.api("rest/v1/social_perfiles?user_id=eq.\(me)", metodo: "PATCH",
                                  cuerpo: ["avisos_push": mapa, "sonido": sonido.rawValue, "avisos_zona": zona.rawValue], prefer: "return=minimal")
    }

    private let ud = UserDefaults.standard
    private let centro = UNUserNotificationCenter.current()

    private override init() {
        let guardados = UserDefaults.standard.stringArray(forKey: "avisos.activos")
        activos = guardados.map { Set($0.compactMap(Tipo.init)) } ?? Set(Tipo.allCases)
        tokenPush = UserDefaults.standard.string(forKey: "avisos.tokenPush")
        sonido = UserDefaults.standard.string(forKey: "avisos.sonido").flatMap(Sonido.init) ?? .normal
        super.init()
        centro.delegate = self
        Task { await actualizarPermiso() }
    }

    func actualizarPermiso() async {
        permiso = await centro.notificationSettings().authorizationStatus
        // Con permiso, se pide (o renueva) el identificador de push: Apple puede cambiarlo.
        if permiso == .authorized || permiso == .provisional { UIApplication.shared.registerForRemoteNotifications() }
    }

    /// Guarda el identificador de push en la cuenta, para que la web pueda avisar a este iPhone.
    func registrarDispositivo(_ cuenta: CuentaStore) async {
        guard let t = tokenPush, cuenta.usuario != nil else { return }
        #if DEBUG
        let entorno = "pruebas"
        #else
        let entorno = "produccion"
        #endif
        do {
            _ = try await cuenta.api("rest/v1/social_dispositivos?on_conflict=token", metodo: "POST",
                                     cuerpo: ["token": t, "entorno": entorno], prefer: "resolution=merge-duplicates,return=minimal")
        } catch {
            NSLog("PUSH no se pudo guardar el dispositivo: \(error)")   // p. ej. si aún no se ha ejecutado la migración
        }
    }

    /// Al cerrar sesión, este iPhone deja de recibir los avisos de esa cuenta.
    func olvidarDispositivo(_ cuenta: CuentaStore) async {
        guard let t = tokenPush ?? ud.string(forKey: "avisos.tokenPush") else { return }
        _ = try? await cuenta.api("rest/v1/social_dispositivos?token=eq.\(t)", metodo: "DELETE")
    }

    @discardableResult
    func pedirPermiso() async -> Bool {
        let ok = (try? await centro.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        await actualizarPermiso()
        return ok
    }

    // MARK: Avisos programados

    /// Vuelve a programar todos los avisos de fecha. iOS admite 64 pendientes: se quedan los más próximos.
    func programar(torneos: [Torneo], guardados: (Torneo) -> Bool, partidas: [Partida]) async {
        await actualizarPermiso()
        let previos = await centro.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix("fecha.") }
        centro.removePendingNotificationRequests(withIdentifiers: previos)
        guard permiso == .authorized || permiso == .provisional else { programados = 0; return }

        var lista: [(Date, UNNotificationRequest)] = []
        let ahora = Date()
        func añadir(_ id: String, _ cuando: Date?, _ titulo: String, _ cuerpo: String, _ info: [String: String]) {
            guard let cuando, cuando > ahora else { return }
            let c = UNMutableNotificationContent()
            c.title = titulo; c.body = cuerpo; c.sound = sonido.notificacion; c.userInfo = info
            c.threadIdentifier = info["tipo"] ?? "banderin"
            let comp = Calendar(identifier: .gregorian).dateComponents(in: TimeZone(identifier: "Europe/Madrid")!, from: cuando)
            let disparo = UNCalendarNotificationTrigger(dateMatching: DateComponents(year: comp.year, month: comp.month, day: comp.day, hour: comp.hour, minute: comp.minute), repeats: false)
            lista.append((cuando, UNNotificationRequest(identifier: "fecha." + id, content: c, trigger: disparo)))
        }

        for t in torneos where guardados(t) && t.fin >= Fecha.hoy {
            let info = ["tipo": "torneo", "url": t.url ?? ""]
            let donde = t.club ?? t.provincia
            if activos.contains(.abre), let op = t.op, op > Fecha.hoy, op < t.s {
                añadir("abre.\(t.id)", Self.a(op, hora: 9), "Abre la inscripción", "\(t.n) (\(donde)). Apúntate antes de que se llene.", info)
            }
            if activos.contains(.cierra), let cl = t.cl, t.estado().estaAbierta || (t.op ?? "") > Fecha.hoy {
                añadir("cierra.\(t.id)", Self.a(Fecha.sumar(dias: -1, a: cl), hora: 10), "Mañana cierra la inscripción", "\(t.n) (\(donde)).", info)
            }
            if activos.contains(.torneo) {
                añadir("torneo.\(t.id)", Self.a(Fecha.sumar(dias: -1, a: t.s), hora: 19), "Mañana juegas", "\(t.n) en \(donde). ¡Buena vuelta!", info)
            }
        }
        if activos.contains(.partida) {
            for p in partidas where p.fecha >= Fecha.hoy {
                let info = ["tipo": "partida", "id": p.id]
                let que = p.torneo ?? p.campo
                añadir("partida.v.\(p.id)", Self.a(Fecha.sumar(dias: -1, a: p.fecha), hora: 19), "Mañana tienes partida",
                       "\(que)" + (p.horaCorta.map { " a las \($0)" } ?? "") + ".", info)
                if let h = p.horaCorta, let salida = Self.a(p.fecha, horaTexto: h) {
                    añadir("partida.h.\(p.id)", salida.addingTimeInterval(-2 * 3600), "En dos horas sales", "\(que) a las \(h).", info)
                }
            }
        }
        let elegidos = lista.sorted { $0.0 < $1.0 }.prefix(60)
        for (_, r) in elegidos { try? await centro.add(r) }
        programados = elegidos.count
    }

    private static func a(_ dia: String, hora: Int) -> Date? {
        guard let d = Fecha.fecha(dia) else { return nil }
        return Calendar(identifier: .gregorian).date(byAdding: .hour, value: hora, to: d)
    }
    private static func a(_ dia: String, horaTexto: String) -> Date? {
        let p = horaTexto.split(separator: ":").compactMap { Int($0) }
        guard p.count >= 2, let d = Fecha.fecha(dia) else { return nil }
        return Calendar(identifier: .gregorian).date(byAdding: .minute, value: p[0] * 60 + p[1], to: d)
    }

    // MARK: Social (comprobado en segundo plano)

    /// Compara con lo que había la última vez y avisa de lo nuevo. Devuelve cuántos avisos ha enviado.
    @discardableResult
    func comprobarSocial(_ s: SocialStore, solicitudesMias: [Solicitud]) async -> Int {
        guard activos.contains(.social), s.conectado else { return 0 }
        let antes = ud.dictionary(forKey: "avisos.social") as? [String: [String]]
        let ahoraPend = solicitudesMias.filter { $0.estado == "pendiente" }.map { "\($0.partida)|\($0.jugador)" }
        let ahoraAcept = s.misSolicitudes.filter { $0.value == "aceptada" }.map(\.key)
        let ahoraAmist = s.peticionesAmistad
        ud.set(["pend": ahoraPend, "acept": ahoraAcept, "amist": ahoraAmist], forKey: "avisos.social")
        guard let antes else { return 0 }   // la primera vez solo se apunta lo que hay

        var enviados = 0
        func avisar(_ id: String, _ titulo: String, _ cuerpo: String, _ info: [String: String]) {
            let c = UNMutableNotificationContent()
            c.title = titulo; c.body = cuerpo; c.sound = sonido.notificacion; c.userInfo = info; c.threadIdentifier = "social"
            centro.add(UNNotificationRequest(identifier: "social." + id, content: c, trigger: nil))
            enviados += 1
        }
        for k in Set(ahoraPend).subtracting(antes["pend"] ?? []) {
            let partes = k.split(separator: "|").map(String.init)
            let quien = s.jugadores[partes[1]]?.nombre ?? "Un golfista"
            let p = s.mias.first { $0.id == partes[0] }
            avisar("pend.\(k)", "\(quien) quiere jugar contigo", p.map { "\($0.campo), \(Fecha.cabecera($0.fecha).lowercased())." } ?? "Mira tu partida.", ["tipo": "partida", "id": partes[0]])
        }
        for id in Set(ahoraAcept).subtracting(antes["acept"] ?? []) {
            let p = s.meApunto.first { $0.id == id }
            avisar("acept.\(id)", "¡Estás dentro!", p.map { "Te han aceptado en \($0.torneo ?? $0.campo), \(Fecha.cabecera($0.fecha).lowercased())." } ?? "Te han aceptado en una partida.", ["tipo": "partida", "id": id])
        }
        for id in Set(ahoraAmist).subtracting(antes["amist"] ?? []) {
            avisar("amist.\(id)", "Petición de amistad", "\(s.jugadores[id]?.nombre ?? "Un golfista") quiere ser tu amigo en Banderín.", ["tipo": "amigos"])
        }
        return enviados
    }

    // MARK: Tareas en segundo plano

    func programarFondo() {
        let r = BGAppRefreshTaskRequest(identifier: Self.tareaFondo)
        r.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60)
        try? BGTaskScheduler.shared.submit(r)
    }

    // MARK: Delegado: enseñar avisos con la app abierta y abrir lo que toca al tocarlos

    nonisolated func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }

    nonisolated func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse) async {
        let ui = r.notification.request.content.userInfo
        var datos: [String: String] = [:]
        for k in ["tipo", "id", "url"] { if let v = ui[k] as? String { datos[k] = v } }
        let info = datos
        await MainActor.run {
            switch info["tipo"] {
            case "torneo": if let u = info["url"], !u.isEmpty { destino = .torneo(u) }
            case "partida": if let id = info["id"] { destino = .partida(id) }
            case "amigos": destino = .amigos
            case "perfil": if let id = info["id"] { destino = .perfil(id) }
            default: break
            }
        }
    }
}

/// Pone el receptor de avisos nada más arrancar (si no, tocar un aviso con la app cerrada no hace nada).
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        MainActor.assumeIsolated { UNUserNotificationCenter.current().delegate = AvisosStore.compartido }
        return true
    }

    /// Apple da el identificador de este iPhone para el push: se guarda en la cuenta (tabla social_dispositivos).
    func application(_ app: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken t: Data) {
        let hex = t.map { String(format: "%02x", $0) }.joined()
        MainActor.assumeIsolated { AvisosStore.compartido.tokenPush = hex }
    }

    func application(_ app: UIApplication, didFailToRegisterForRemoteNotificationsWithError e: Error) {
        NSLog("PUSH no se pudo registrar: \(e.localizedDescription)")
    }
}
