import Foundation
import Security

/// Cuenta de Banderín: la misma de banderin.es (Supabase Auth, región Frankfurt).
/// Lo que guarda la app va a la misma fila `perfiles` que la web, con la misma fusión (site/cuenta.js),
/// así que web y app enseñan siempre lo mismo.
@MainActor
final class CuentaStore: ObservableObject {
    // Configuración pública, idéntica a site/cuenta-config.js. La clave es pública por diseño (RLS protege los datos).
    static let url = URL(string: "https://jdyawzbvxucamibbqdzg.supabase.co")!
    static let clave = "sb_publishable_hepM5qxH6v3oaICMJLnPLw_Ynz7d7hw"
    static let web = "https://banderin.es/"

    struct Usuario: Codable, Equatable {
        var id: String
        var email: String?
        var email_confirmed_at: String?
        var created_at: String?
        var last_sign_in_at: String?
        var app_metadata: Meta?
        struct Meta: Codable, Equatable { var provider: String?; var providers: [String]? }
        var conGoogle: Bool { (app_metadata?.providers ?? [app_metadata?.provider].compactMap { $0 }).contains("google") }
    }

    struct Sesion: Codable {
        var access_token: String
        var refresh_token: String
        var expires_at: Double?
        var expires_in: Double?
        var user: Usuario
    }

    enum Estado: Equatable { case sinSincronizar, sincronizando, alDia(Date), error(String) }

    @Published private(set) var usuario: Usuario?
    @Published private(set) var estado: Estado = .sinSincronizar

    private var sesion: Sesion? { didSet { usuario = sesion?.user; Llavero.guardar(sesion) } }
    private weak var perfil: PerfilStore?
    private var subidaPendiente: Task<Void, Never>?
    private var aplicando = false

    init() {
        sesion = Llavero.leer()
        usuario = sesion?.user
    }

    /// Conecta el perfil: cada cambio se sube a la cuenta 1,2 s después (como `cuSoon()` en la web).
    func conectar(_ p: PerfilStore) {
        perfil = p
        p.alCambiar = { [weak self] in self?.programarSubida() }
    }

    // MARK: Acceso

    func entrar(email: String, contrasena: String, captcha cap: String) async throws {
        let s: Sesion = try await auth("token?grant_type=password", ["email": email, "password": contrasena, "gotrue_meta_security": ["captcha_token": cap]])
        sesion = conCaducidad(s)
        await sincronizar()
    }

    /// Devuelve true si la cuenta ya está lista; false si hay que confirmar el correo.
    func crear(email: String, contrasena: String, captcha cap: String) async throws -> Bool {
        let destino = Self.web + "?cuenta=verificada"
        let data = try await peticion("auth/v1/signup?redirect_to=" + Self.codificar(destino), metodo: "POST",
                                      cuerpo: ["email": email, "password": contrasena, "gotrue_meta_security": ["captcha_token": cap]])
        if let s = try? JSONDecoder().decode(Sesion.self, from: data) {
            sesion = conCaducidad(s)
            await sincronizar()
            return true
        }
        return false
    }

    func recuperar(email: String, captcha cap: String) async throws {
        let destino = Self.web + "?cuenta=nueva"
        _ = try await peticion("auth/v1/recover?redirect_to=" + Self.codificar(destino), metodo: "POST",
                               cuerpo: ["email": email, "gotrue_meta_security": ["captcha_token": cap]])
    }

    func cambiarContrasena(_ nueva: String) async throws {
        _ = try await peticion("auth/v1/user", metodo: "PUT", cuerpo: ["password": nueva], conSesion: true)
    }

    /// Como «Cerrar sesión» en la web: sube lo último, cierra y borra lo local.
    func salir() async {
        subidaPendiente?.cancel()
        await subir()
        await AvisosStore.compartido.olvidarDispositivo(self)
        _ = try? await peticion("auth/v1/logout", metodo: "POST", cuerpo: [:], conSesion: true)
        sesion = nil
        estado = .sinSincronizar
        perfil?.borrarTodo()
    }

    /// Borra la cuenta y todos sus datos (RPC `borrar_mi_cuenta`, y las fotos de Social de Storage).
    func borrarCuenta() async throws {
        guard let u = usuario else { return }
        subidaPendiente?.cancel()
        if let d = try? await peticion("storage/v1/object/list/avatares", metodo: "POST", cuerpo: ["prefix": u.id, "limit": 50], conSesion: true),
           let lista = try? JSONSerialization.jsonObject(with: d) as? [[String: Any]], !lista.isEmpty {
            let nombres = lista.compactMap { $0["name"] as? String }.map { u.id + "/" + $0 }
            _ = try? await peticion("storage/v1/object/avatares", metodo: "DELETE", cuerpo: ["prefixes": nombres], conSesion: true)
        }
        _ = try await peticion("rest/v1/rpc/borrar_mi_cuenta", metodo: "POST", cuerpo: [:], conSesion: true)
        sesion = nil
        estado = .sinSincronizar
        perfil?.borrarTodo()
    }

    /// Portabilidad (RGPD art. 20): el mismo archivo que «Descargar mis datos» de la web.
    func misDatos() async throws -> URL {
        guard let u = usuario else { throw Fallo("Entra en tu cuenta primero.") }
        let d = try await peticion("rest/v1/perfiles?select=datos,actualizado&user_id=eq.\(u.id)", metodo: "GET", conSesion: true)
        let fila = (try? JSONSerialization.jsonObject(with: d) as? [[String: Any]])?.first
        let out: [String: Any] = [
            "generado": ISO8601DateFormatter().string(from: Date()),
            "cuenta": ["id": u.id, "correo": u.email ?? "", "creada": u.created_at ?? "", "ultimo_acceso": u.last_sign_in_at ?? ""],
            "perfil_y_guardados": fila?["datos"] ?? NSNull(),
            "actualizado": fila?["actualizado"] ?? NSNull(),
        ]
        let archivo = FileManager.default.temporaryDirectory.appendingPathComponent("banderin-mis-datos.json")
        try JSONSerialization.data(withJSONObject: out, options: [.prettyPrinted, .sortedKeys]).write(to: archivo)
        return archivo
    }

    // MARK: Sincronización (cuPull / cuPush)

    func sincronizar() async {
        guard let u = usuario, let perfil else { return }
        estado = .sincronizando
        do {
            let d = try await peticion("rest/v1/perfiles?select=datos&user_id=eq.\(u.id)", metodo: "GET", conSesion: true)
            let filas = try JSONDecoder().decode([[String: JSON]].self, from: d)
            let local = perfil.documento
            let fusion = filas.first?["datos"].map { PerfilStore.fusionar(local: local, cuenta: $0) } ?? local
            aplicando = true
            perfil.aplicar(fusion)
            aplicando = false
            try await escribir(fusion)
            estado = .alDia(Date())
        } catch {
            aplicando = false
            estado = .error(Self.mensaje(error))
        }
    }

    private func programarSubida() {
        guard usuario != nil, !aplicando else { return }
        subidaPendiente?.cancel()
        subidaPendiente = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            await self?.subir()
        }
    }

    private func subir() async {
        guard usuario != nil, let perfil else { return }
        do { try await escribir(perfil.documento); estado = .alDia(Date()) }
        catch { estado = .error(Self.mensaje(error)) }
    }

    private func escribir(_ datos: JSON) async throws {
        guard let u = usuario else { return }
        let fila: [String: Any] = ["user_id": u.id, "datos": try JSONSerialization.jsonObject(with: JSONEncoder().encode(datos)),
                                   "actualizado": ISO8601DateFormatter().string(from: Date())]
        _ = try await peticion("rest/v1/perfiles?on_conflict=user_id", metodo: "POST", cuerpo: fila, conSesion: true,
                               extra: ["Prefer": "resolution=merge-duplicates,return=minimal"])
    }

    // MARK: Red

    /// Sube un archivo tal cual a Storage (las fotos de perfil).
    func subirArchivo(_ ruta: String, datos: Data, tipo: String) async throws {
        try await refrescarSiHaceFalta()
        guard let s = sesion else { throw Fallo("Tu sesión ha caducado. Vuelve a entrar.") }
        var req = URLRequest(url: URL(string: Self.url.absoluteString + "/" + ruta)!)
        req.httpMethod = "POST"
        req.timeoutInterval = 40
        req.setValue(Self.clave, forHTTPHeaderField: "apikey")
        req.setValue("Bearer " + s.access_token, forHTTPHeaderField: "Authorization")
        req.setValue(tipo, forHTTPHeaderField: "Content-Type")
        req.setValue("86400", forHTTPHeaderField: "cache-control")
        req.setValue("false", forHTTPHeaderField: "x-upsert")
        let (d, r) = try await URLSession.shared.upload(for: req, from: datos)
        guard (200..<300).contains((r as? HTTPURLResponse)?.statusCode ?? 0) else {
            let j = (try? JSONSerialization.jsonObject(with: d)) as? [String: Any]
            throw Fallo("foto: " + ((j?["message"] ?? j?["error"]) as? String ?? "no se ha podido subir"))
        }
    }

    /// Llamada pública (sin sesión), p. ej. el escaparate de partidas de Social.
    func publico(_ ruta: String, metodo: String = "GET", cuerpo: Any? = nil) async throws -> Data {
        try await peticion(ruta, metodo: metodo, cuerpo: cuerpo)
    }

    /// Llamada autenticada a la API de Supabase (la usa Social). `ruta` sin barra inicial, p. ej. "rest/v1/social_partidas?...".
    func api(_ ruta: String, metodo: String = "GET", cuerpo: Any? = nil, prefer: String? = nil) async throws -> Data {
        try await peticion(ruta, metodo: metodo, cuerpo: cuerpo, conSesion: true, extra: prefer.map { ["Prefer": $0] } ?? [:])
    }

    private func auth<T: Decodable>(_ ruta: String, _ cuerpo: [String: Any]) async throws -> T {
        let d = try await peticion("auth/v1/" + ruta, metodo: "POST", cuerpo: cuerpo)
        return try JSONDecoder().decode(T.self, from: d)
    }

    private func peticion(_ ruta: String, metodo: String, cuerpo: Any? = nil, conSesion: Bool = false,
                          extra: [String: String] = [:], reintento: Bool = true) async throws -> Data {
        var req = URLRequest(url: URL(string: Self.url.absoluteString + "/" + ruta)!)
        req.httpMethod = metodo
        req.timeoutInterval = 25
        req.setValue(Self.clave, forHTTPHeaderField: "apikey")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        extra.forEach { req.setValue($1, forHTTPHeaderField: $0) }
        if conSesion {
            try await refrescarSiHaceFalta()
            guard let s = sesion else { throw Fallo("Tu sesión ha caducado. Vuelve a entrar.") }
            req.setValue("Bearer " + s.access_token, forHTTPHeaderField: "Authorization")
        }
        if let cuerpo, metodo != "GET" { req.httpBody = try JSONSerialization.data(withJSONObject: cuerpo) }
        let (data, resp) = try await URLSession.shared.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        if code == 401 && conSesion && reintento {
            try await refrescar()
            return try await peticion(ruta, metodo: metodo, cuerpo: cuerpo, conSesion: true, extra: extra, reintento: false)
        }
        guard (200..<300).contains(code) else {
            let j = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            let m = (j?["msg"] ?? j?["error_description"] ?? j?["message"] ?? j?["error"]) as? String
            throw Fallo(m ?? "HTTP \(code)", codigo: j?["error_code"] as? String)
        }
        return data
    }

    private func refrescarSiHaceFalta() async throws {
        guard let s = sesion, let exp = s.expires_at else { return }
        if exp - Date().timeIntervalSince1970 < 60 { try await refrescar() }
    }

    /// Una sola renovación a la vez: Supabase invalida el token de refresco al usarlo, así que dos
    /// renovaciones simultáneas (cuenta y Social al abrir la app) harían fallar una de ellas.
    private var renovando: Task<Void, Error>?

    private func refrescar() async throws {
        if let r = renovando { return try await r.value }
        let t = Task { @MainActor in
            defer { renovando = nil }
            guard let s = sesion else { return }
            do {
                let n: Sesion = try await auth("token?grant_type=refresh_token", ["refresh_token": s.refresh_token])
                sesion = conCaducidad(n)
            } catch let f as Fallo where f.codigo != nil || f.mensaje.contains("Refresh Token") {
                // Si otra renovación ya dejó una sesión nueva, no es un error.
                if sesion?.refresh_token != s.refresh_token { return }
                sesion = nil
                throw f
            }
        }
        renovando = t
        try await t.value
    }

    private func conCaducidad(_ s: Sesion) -> Sesion {
        var s = s
        if s.expires_at == nil { s.expires_at = Date().timeIntervalSince1970 + (s.expires_in ?? 3600) }
        return s
    }

    private static func codificar(_ s: String) -> String { s.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? s }

    // MARK: Mensajes (los mismos que CU_ERR en site/cuenta.js)

    struct Fallo: LocalizedError {
        let mensaje: String
        var codigo: String?
        init(_ m: String, codigo: String? = nil) { mensaje = m; self.codigo = codigo }
        var errorDescription: String? { mensaje }
    }

    static func mensaje(_ e: Error) -> String {
        let m = (e as? Fallo)?.mensaje ?? e.localizedDescription
        let tabla: [(String, String)] = [
            ("Invalid login credentials", "Correo o contraseña incorrectos."),
            ("Email not confirmed", "Antes de entrar, confirma tu correo con el enlace que te enviamos."),
            ("User already registered", "Ya hay una cuenta con ese correo. Entra o recupera la contraseña."),
            ("Password should be at least", "La contraseña es demasiado corta."),
            ("For security purposes", "Por seguridad, espera un minuto antes de volver a intentarlo."),
            ("rate limit", "Demasiados intentos. Espera unos minutos."),
            ("New password should be different", "La nueva contraseña tiene que ser distinta de la anterior."),
            ("weak", "Esa contraseña es demasiado fácil de adivinar. Prueba con otra más larga."),
            ("captcha", "No se ha podido completar la comprobación anti-robots. Inténtalo otra vez."),
            ("sesión ha caducado", "Tu sesión ha caducado. Vuelve a entrar."),
            ("Entra en tu cuenta", "Entra en tu cuenta primero."),
        ]
        for (k, v) in tabla where m.contains(k) { return v }
        if (e as? URLError) != nil { return "Sin conexión. Comprueba tu red e inténtalo de nuevo." }
        return "No ha funcionado. Inténtalo de nuevo en unos minutos."
    }
}

/// La sesión se guarda en el llavero del iPhone (cifrada, solo este dispositivo).
private enum Llavero {
    static let cuenta = "es.banderin.sesion"
    static func guardar(_ s: CuentaStore.Sesion?) {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: cuenta]
        SecItemDelete(q as CFDictionary)
        guard let s, let d = try? JSONEncoder().encode(s) else { return }
        var a = q
        a[kSecValueData as String] = d
        a[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let r = SecItemAdd(a as CFDictionary, nil)
        if r != errSecSuccess { NSLog("LLAVERO no se pudo guardar la sesión: \(r)") }
    }
    static func leer() -> CuentaStore.Sesion? {
        let q: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: cuenta,
                                kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var r: CFTypeRef?
        let st = SecItemCopyMatching(q as CFDictionary, &r)
        guard st == errSecSuccess, let d = r as? Data else { if st != errSecItemNotFound { NSLog("LLAVERO leer=\(st)") }; return nil }
        do { return try JSONDecoder().decode(CuentaStore.Sesion.self, from: d) }
        catch { NSLog("LLAVERO no se entiende la sesión guardada: \(error)"); return nil }
    }
}
