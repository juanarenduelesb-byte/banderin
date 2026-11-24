import SwiftUI

/// Tarjeta «Cuenta» de Mi perfil (como #pcuenta en la web).
struct CuentaPanel: View {
    @EnvironmentObject var cuenta: CuentaStore
    @EnvironmentObject var perfil: PerfilStore
    @State private var acceso: AccesoView.Modo?
    @State private var confirmarBorrar = false
    @State private var trabajando = false
    @State private var aviso: String?
    @State private var archivo: URL?

    var body: some View {
        Panel(titulo: "Cuenta") {
            if let u = cuenta.usuario {
                VStack(alignment: .leading, spacing: 6) {
                    Text(u.email ?? "").font(Tema.sans(17, .semibold)).foregroundStyle(Tema.tinta)
                    Text(u.conGoogle ? "Con Google" : "Con correo y contraseña").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                    estadoSync.padding(.top, 4)
                }
                .padding(.horizontal, 18).padding(.vertical, 12)
                Linea()
                if !u.conGoogle {
                    Fila(titulo: "Cambiar la contraseña", icono: "key") { acceso = .nueva }
                    Linea()
                }
                Fila(titulo: "Descargar mis datos", icono: "arrow.down.doc") {
                    Task { trabajando = true; defer { trabajando = false }
                        do { archivo = try await cuenta.misDatos() } catch { aviso = CuentaStore.mensaje(error) } }
                }
                Linea()
                Fila(titulo: "Cerrar sesión", icono: "rectangle.portrait.and.arrow.right") {
                    Task { trabajando = true; await cuenta.salir(); trabajando = false }
                }
                Linea()
                Fila(titulo: "Eliminar mi cuenta", icono: "trash", color: Tema.critico) { confirmarBorrar = true }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Con tu cuenta de banderín, lo que sigues, guardas y has jugado es lo mismo en la web y en el teléfono.")
                        .font(Tema.sans(15)).foregroundStyle(Tema.apagado)
                    HStack(spacing: 10) {
                        Button { acceso = .entrar } label: {
                            Text("Entrar").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.crema)
                                .frame(maxWidth: .infinity).padding(.vertical, 13).background(Tema.acento, in: Capsule())
                        }
                        Button { acceso = .crear } label: {
                            Text("Crear cuenta").font(Tema.sans(16, .semibold)).foregroundStyle(Tema.acento)
                                .frame(maxWidth: .infinity).padding(.vertical, 13)
                                .overlay(Capsule().strokeBorder(Tema.acento.opacity(0.4)))
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(18)
            }
        }
        .overlay { if trabajando { ProgressView().tint(Tema.acento) } }
        #if DEBUG
        .onAppear { if UserDefaults.standard.bool(forKey: "abrirAcceso") && cuenta.usuario == nil { acceso = .entrar } }
        #endif
        .sheet(item: $acceso) { m in AccesoView(modo: m).presentationDetents([.large]) }
        .sheet(item: $archivo) { f in ShareLink(item: f) { Label("Guardar banderin-mis-datos.json", systemImage: "square.and.arrow.up") }
            .font(Tema.sans(17, .semibold)).padding(30).presentationDetents([.height(160)]) }
        .confirmationDialog("Se borra tu cuenta y todos sus datos. No se puede deshacer.", isPresented: $confirmarBorrar, titleVisibility: .visible) {
            Button("Eliminar mi cuenta", role: .destructive) {
                Task { trabajando = true; defer { trabajando = false }
                    do { try await cuenta.borrarCuenta(); aviso = "Hemos borrado tu cuenta y todos sus datos." }
                    catch { aviso = "No se ha podido borrar. Inténtalo de nuevo." } }
            }
        }
        .alert(aviso ?? "", isPresented: Binding(get: { aviso != nil }, set: { if !$0 { aviso = nil } })) { Button("Vale") {} }
    }

    @ViewBuilder private var estadoSync: some View {
        switch cuenta.estado {
        case .sincronizando:
            Label("Sincronizando con banderin.es…", systemImage: "arrow.triangle.2.circlepath").foregroundStyle(Tema.apagado)
                .font(Tema.sans(13))
        case .alDia(let d):
            Label("Al día con la web · \(d.formatted(date: .omitted, time: .shortened))", systemImage: "checkmark.circle.fill")
                .foregroundStyle(Tema.acento).font(Tema.sans(13))
        case .error(let m):
            Label(m, systemImage: "exclamationmark.triangle.fill").foregroundStyle(Tema.aviso).font(Tema.sans(13))
        case .sinSincronizar: EmptyView()
        }
    }

    private struct Fila: View {
        let titulo: String, icono: String
        var color: Color = Tema.tinta
        let accion: () -> Void
        var body: some View {
            Button(action: accion) {
                HStack(spacing: 14) {
                    Image(systemName: icono).frame(width: 18).foregroundStyle(color == Tema.tinta ? Tema.acento : color)
                    Text(titulo).font(Tema.sans(16, .medium)).foregroundStyle(color)
                    Spacer()
                }
                .padding(.horizontal, 18).padding(.vertical, 15).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

extension URL: @retroactive Identifiable { public var id: String { absoluteString } }

/// Ventana de acceso: entrar, crear cuenta, recuperar y nueva contraseña (como #cuModal en la web).
struct AccesoView: View {
    enum Modo: String, Identifiable { case entrar, crear, olvido, nueva, hecho; var id: String { rawValue } }

    @EnvironmentObject var cuenta: CuentaStore
    @Environment(\.dismiss) private var cerrar
    @Environment(\.openURL) private var abrir
    @State var modo: Modo
    @State private var email = ""
    @State private var pw = ""
    @State private var pw2 = ""
    @State private var acepto = false
    @State private var error: String?
    @State private var ocupado = false
    @State private var hecho = ("", "")
    @StateObject private var turnstile = Turnstile()
    @FocusState private var foco: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if modo == .entrar || modo == .crear {
                        Picker("", selection: $modo) {
                            Text("Entrar").tag(Modo.entrar)
                            Text("Crear cuenta").tag(Modo.crear)
                        }
                        .pickerStyle(.segmented)
                    }
                    Text(titulo).font(Tema.serif(30)).foregroundStyle(Tema.tinta)
                    if modo == .hecho {
                        Text(hecho.1).font(Tema.sans(16)).foregroundStyle(Tema.apagado)
                        Boton(titulo: "Vale") { cerrar() }
                    } else {
                        if modo != .nueva {
                            Campo(titulo: "Correo") {
                                TextField("tu@correo.es", text: $email).keyboardType(.emailAddress).textContentType(.username)
                                    .textInputAutocapitalization(.never).autocorrectionDisabled().focused($foco)
                            }
                        }
                        if modo != .olvido {
                            Campo(titulo: modo == .entrar ? "Contraseña" : "Contraseña (10 caracteres o más)") {
                                SecureField("", text: $pw).textContentType(modo == .entrar ? .password : .newPassword)
                            }
                        }
                        if modo == .nueva {
                            Campo(titulo: "Repite la contraseña") { SecureField("", text: $pw2).textContentType(.newPassword) }
                        }
                        if modo == .crear {
                            Toggle(isOn: $acepto) {
                                Text("Tengo 14 años o más y acepto la política de privacidad.").font(Tema.sans(14)).foregroundStyle(Tema.tinta)
                            }
                            .tint(Tema.acento)
                            Button("Leer la política de privacidad") { abrir(URL(string: "https://banderin.es/#privacidad")!) }
                                .font(Tema.sans(14, .semibold)).foregroundStyle(Tema.acento)
                        }
                        if let error {
                            Text(error).font(Tema.sans(14, .medium)).foregroundStyle(Tema.critico)
                                .accessibilityAddTraits(.isStaticText)
                        }
                        if modo != .hecho && modo != .nueva {
                            // La casilla de Cloudflare: casi siempre se marca sola mientras escribes.
                            VStack(spacing: 6) {
                                TurnstileVista(turnstile: turnstile).frame(width: 300, height: 65)
                                if turnstile.estado == .fallo {
                                    Text("No se ha podido completar la comprobación. Toca la casilla para reintentar.")
                                        .font(Tema.sans(13)).foregroundStyle(Tema.critico).multilineTextAlignment(.center)
                                }
                            }
                            .frame(maxWidth: .infinity)
                    }
                        Boton(titulo: boton, ocupado: ocupado, accion: enviar)
                        if modo == .entrar {
                            Button("He olvidado la contraseña") { error = nil; modo = .olvido }
                                .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                        }
                        if modo == .olvido {
                            Button("Volver a entrar") { error = nil; modo = .entrar }
                                .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                        }
                    }
                    Text("Es la misma cuenta que en banderin.es.").font(Tema.sans(13)).foregroundStyle(Tema.apagado)
                }
                .padding(24)
            }
            .background(Tema.crema)
            .environment(\.colorScheme, .light)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cerrar") { cerrar() }.foregroundStyle(Tema.acento) } }
            .onChange(of: modo) { _, _ in error = nil }
            .onAppear {
                #if DEBUG
                // Solo para pruebas en el simulador: -correoPrueba x -clavePrueba y
                let d = UserDefaults.standard
                if let c = d.string(forKey: "correoPrueba") { email = c }
                if let c = d.string(forKey: "clavePrueba") { pw = c }
                if d.bool(forKey: "autoEnviar") { enviar() }
                #endif
            }
        }
    }

    private var titulo: String {
        switch modo {
        case .entrar: return "Entra en tu cuenta"
        case .crear: return "Crea tu cuenta"
        case .olvido: return "Recupera la contraseña"
        case .nueva: return "Elige una contraseña nueva"
        case .hecho: return hecho.0
        }
    }
    private var boton: String {
        switch modo {
        case .entrar: return "Entrar"
        case .crear: return "Crear cuenta"
        case .olvido: return "Enviarme el enlace"
        default: return "Guardar contraseña"
        }
    }

    private func valido(_ e: String) -> Bool { e.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil }

    private func enviar() {
        error = nil
        let em = email.trimmingCharacters(in: .whitespaces)
        switch modo {
        case .entrar: if em.isEmpty || pw.isEmpty { error = "Escribe tu correo y tu contraseña."; return }
        case .crear:
            if !valido(em) { error = "Revisa el correo: no parece válido."; return }
            if pw.count < 10 { error = "La contraseña necesita al menos 10 caracteres."; return }
            if !acepto { error = "Para crear la cuenta tienes que tener 14 años o más y aceptar la política de privacidad."; return }
        case .olvido: if !valido(em) { error = "Revisa el correo: no parece válido."; return }
        case .nueva:
            if pw.count < 10 { error = "La contraseña necesita al menos 10 caracteres."; return }
            if pw != pw2 { error = "Las dos contraseñas no coinciden."; return }
        case .hecho: return
        }
        ocupado = true
        Task {
            defer { ocupado = false }
            do {
                switch modo {
                case .entrar:
                    try await cuenta.entrar(email: em, contrasena: pw, captcha: await turnstile.obtener()); pw = ""; cerrar()
                case .crear:
                    let lista = try await cuenta.crear(email: em, contrasena: pw, captcha: await turnstile.obtener()); pw = ""
                    if lista { cerrar() }
                    else { hecho = ("Revisa tu correo", "Te hemos enviado un enlace a \(em) para verificar tu cuenta. Después podrás entrar con tu contraseña."); modo = .hecho }
                case .olvido:
                    try await cuenta.recuperar(email: em, captcha: await turnstile.obtener())
                    hecho = ("Revisa tu correo", "Si hay una cuenta con \(em), te llegará un enlace para elegir una contraseña nueva."); modo = .hecho
                case .nueva:
                    try await cuenta.cambiarContrasena(pw); pw = ""; pw2 = ""
                    hecho = ("Contraseña cambiada", "Ya puedes usar tu nueva contraseña."); modo = .hecho
                case .hecho: break
                }
            } catch { self.error = CuentaStore.mensaje(error) }
        }
    }

    private struct Campo<C: View>: View {
        let titulo: String
        @ViewBuilder let c: C
        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                Text(titulo).font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta)
                c.font(Tema.sans(17)).foregroundStyle(Tema.tinta)
                    .padding(14).background(Tema.tinte, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private struct Boton: View {
        let titulo: String
        var ocupado = false
        let accion: () -> Void
        var body: some View {
            Button(action: accion) {
                ZStack {
                    Text(titulo).opacity(ocupado ? 0 : 1)
                    if ocupado { ProgressView().tint(Tema.crema) }
                }
                .font(Tema.sans(17, .semibold)).foregroundStyle(Tema.crema)
                .frame(maxWidth: .infinity).padding(.vertical, 15).background(Tema.acento, in: Capsule())
            }
            .buttonStyle(.plain).disabled(ocupado)
        }
    }
}
