#if DEBUG
import UIKit
import ObjectiveC

/// Solo para grabar vídeos: dibuja un círculo donde toca el dedo (como «Mostrar toques»).
/// Se activa con el ajuste «modoVideo»; en la versión de la App Store no existe.
enum Toques {
    static func activar() {
        guard UserDefaults.standard.bool(forKey: "modoVideo") else { return }
        let original = class_getInstanceMethod(UIWindow.self, #selector(UIWindow.sendEvent(_:)))
        let nuevo = class_getInstanceMethod(UIWindow.self, #selector(UIWindow.banderin_sendEvent(_:)))
        if let original, let nuevo { method_exchangeImplementations(original, nuevo) }
    }
}

private var circulos: [ObjectIdentifier: UIView] = [:]

extension UIWindow {
    @objc func banderin_sendEvent(_ event: UIEvent) {
        banderin_sendEvent(event) // implementación original
        guard event.type == .touches, let toques = event.allTouches else { return }
        for t in toques {
            let id = ObjectIdentifier(t), p = t.location(in: self)
            switch t.phase {
            case .began:
                let v = UIView(frame: CGRect(x: 0, y: 0, width: 54, height: 54))
                v.layer.cornerRadius = 27
                v.backgroundColor = UIColor.white.withAlphaComponent(0.38)
                v.layer.borderColor = UIColor.white.withAlphaComponent(0.9).cgColor
                v.layer.borderWidth = 2.5
                v.layer.shadowColor = UIColor.black.cgColor; v.layer.shadowOpacity = 0.25; v.layer.shadowRadius = 6
                v.isUserInteractionEnabled = false
                v.center = p
                v.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
                addSubview(v)
                UIView.animate(withDuration: 0.12) { v.transform = .identity }
                circulos[id] = v
            case .moved, .stationary:
                circulos[id]?.center = p
                if let v = circulos[id] { bringSubviewToFront(v) }
            case .ended, .cancelled:
                if let v = circulos.removeValue(forKey: id) {
                    UIView.animate(withDuration: 0.35, animations: { v.alpha = 0; v.transform = CGAffineTransform(scaleX: 1.5, y: 1.5) }) { _ in v.removeFromSuperview() }
                }
            default: break
            }
        }
    }
}
#endif
