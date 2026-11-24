import SwiftUI
import WebKit
import os

private let registro = Logger(subsystem: "es.banderin.app", category: "turnstile")

/// Comprobación anti-robots de Cloudflare Turnstile, la misma clave que usa la web (site/antibot.js).
/// Supabase la exige para entrar, crear cuenta y recuperar la contraseña.
///
/// Se muestra la casilla de Cloudflare dentro de la ventana de acceso (oculta no se ejecuta) y se
/// carga con origen https://banderin.es, el dominio autorizado para la clave. Casi siempre se
/// verifica sola mientras la persona escribe; si Cloudflare duda, pide un toque en la casilla.
@MainActor
final class Turnstile: NSObject, ObservableObject, WKNavigationDelegate {
    static let clave = "0x4AAAAAAGPocc-riUys0BAX"

    enum Estado: Equatable { case cargando, verificando, listo, fallo }
    @Published private(set) var estado: Estado = .cargando

    let web: WKWebView
    private var token: String?
    private var esperando: [CheckedContinuation<String, Never>] = []

    override init() {
        let conf = WKWebViewConfiguration()
        conf.websiteDataStore = .nonPersistent()
        web = WKWebView(frame: CGRect(x: 0, y: 0, width: 300, height: 65), configuration: conf)
        super.init()
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.isScrollEnabled = false
        web.scrollView.backgroundColor = .clear
        conf.userContentController.add(Mensajero(self), name: "banderin")
        web.navigationDelegate = self
        #if DEBUG
        web.isInspectable = true
        #endif
        registro.info("cargando")
        web.loadHTMLString(Self.html, baseURL: URL(string: "https://banderin.es/")!)
    }

    /// Devuelve un token de un solo uso (espera a que Cloudflare lo dé, hasta 40 s), o "" si no ha sido posible.
    func obtener() async -> String {
        if let t = token { usar(); return t }
        if estado == .fallo { reiniciar() }
        return await withCheckedContinuation { c in
            esperando.append(c)
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(40))
                self?.entregar(nil)
            }
        }
    }

    /// Los tokens solo valen una vez: tras usarlo se pide otro para el siguiente intento.
    private func usar() {
        token = nil
        reiniciar()
    }

    private func reiniciar() {
        estado = .verificando
        web.evaluateJavaScript("window.turnstile && wid!==null && turnstile.reset(wid)", completionHandler: nil)
    }

    private func entregar(_ t: String?) {
        guard !esperando.isEmpty else { if let t { token = t }; return }
        let cs = esperando; esperando = []
        cs.forEach { $0.resume(returning: t ?? "") }
        if t != nil { usar() }
    }

    /// Los enlaces de la casilla («Privacidad», «Ayuda») se abren en Safari, nunca dentro de la verificación.
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction) async -> WKNavigationActionPolicy {
        if a.navigationType == .linkActivated || a.targetFrame == nil {
            if let u = a.request.url, u.scheme == "https" { await UIApplication.shared.open(u) }
            return .cancel
        }
        return .allow
    }

    nonisolated func webView(_ w: WKWebView, didFinish n: WKNavigation!) { registro.info("pagina cargada") }
    nonisolated func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { registro.error("fallo \(e.localizedDescription, privacy: .public)") }
    nonisolated func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { registro.error("fallo inicial \(e.localizedDescription, privacy: .public)") }

    fileprivate func recibir(_ cuerpo: [String: String]) {
        let tipo = cuerpo["tipo"] ?? "", valor = cuerpo["valor"] ?? ""
        // Nunca se registra el token: solo el tipo de mensaje.
        registro.info("\(tipo, privacy: .public)")
        switch tipo {
        case "verificando": estado = .verificando
        case "token": estado = .listo; entregar(valor)
        case "caducado": token = nil; estado = .verificando
        case "error": token = nil; estado = .fallo; entregar(nil)
        default: break
        }
    }

    private static let html = """
    <!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1">
    <style>html,body{margin:0;background:transparent;display:flex;justify-content:center;overflow:hidden}</style>
    <script>
    let wid=null;
    const enviar=(tipo,valor)=>window.webkit.messageHandlers.banderin.postMessage({tipo,valor:String(valor||'')});
    window.onerror=(m,u,l)=>enviar('log','error '+m+' '+u+':'+l);
    function cargado(){
      enviar('verificando');
      wid=turnstile.render('#b',{sitekey:'\(clave)',theme:'light',language:'es',
        callback:t=>enviar('token',t),'error-callback':c=>{enviar('error',c);return true},
        'expired-callback':()=>enviar('caducado'),'timeout-callback':()=>enviar('caducado'),
        'refresh-expired':'auto','refresh-timeout':'auto'});
    }
    </script>
    <script>enviar('log','html listo')</script>
    <script src="https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit&onload=cargado" async defer onerror="enviar('error','no carga api.js')"></script>
    </head><body><div id="b"></div></body></html>
    """
}

/// Evita el ciclo de retención entre WKUserContentController y Turnstile.
private final class Mensajero: NSObject, WKScriptMessageHandler {
    weak var destino: Turnstile?
    init(_ d: Turnstile) { destino = d }
    func userContentController(_ u: WKUserContentController, didReceive m: WKScriptMessage) {
        let cuerpo = m.body as? [String: String] ?? [:]
        Task { @MainActor in self.destino?.recibir(cuerpo) }
    }
}

/// La casilla de Cloudflare, del mismo tamaño que en la web.
struct TurnstileVista: UIViewRepresentable {
    let turnstile: Turnstile
    func makeUIView(context: Context) -> WKWebView { turnstile.web }
    func updateUIView(_ v: WKWebView, context: Context) {}
}
