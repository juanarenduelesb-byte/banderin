import SwiftUI
import CoreText

/// Colores, letras y dibujos de banderin.es.
enum Tema {
    // Paleta de la web (variables CSS --surface, --ink, --accent…)
    static let fondo = Color(hex: 0x163D2B)        // verde del fondo de la web
    static let fondoOscuro = Color(hex: 0x10301F)
    static let crema = Color(hex: 0xFAF7EE)        // --solid: tarjetas y paneles
    static let superficie = Color(hex: 0xF4F1E8)   // --surface
    static let tinta = Color(hex: 0x13201A)        // --ink
    static let apagado = Color(hex: 0x5C6660)      // --muted
    static let acento = Color(hex: 0x1F6B45)       // --accent
    static let tinte = Color(hex: 0xECEFE4)        // --tint
    static let linea = Color(hex: 0xDDD7C8)        // --hair
    static let arena = Color(hex: 0xE3CFA2)        // --sand
    static let oro = Color(hex: 0x8A6D3B)          // antetítulos dorados
    static let oroClaro = Color(hex: 0xC9A96B)     // dorado sobre verde
    static let critico = Color(hex: 0xA8322D)      // --crit
    static let aviso = Color(hex: 0x8A5A12)
    static let green = Color(hex: 0xA9D5B4)        // el green de los dibujos

    // Letras de la web
    static func sans(_ size: CGFloat, _ peso: Font.Weight = .regular) -> Font {
        let nombre: String
        switch peso {
        case .bold, .heavy, .black: nombre = "PublicSansThin-Bold"
        case .semibold: nombre = "PublicSansThin-SemiBold"
        case .medium: nombre = "PublicSansThin-Medium"
        default: nombre = "PublicSansThin-Regular"
        }
        return .custom(nombre, size: size)
    }
    static func serif(_ size: CGFloat) -> Font { .custom("LibreCaslonDisplay-Regular", size: size) }
    static func logo(_ size: CGFloat) -> Font { .custom("InstrumentSans-Bold", size: size) }

    static func registrarFuentes() {
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

// MARK: - Dibujos

/// Generador pseudoaleatorio estable (misma semilla → mismo dibujo), como `rng()` en la web.
struct Semilla {
    private var s: UInt64
    init(_ texto: String) { s = UInt64(truncatingIfNeeded: texto.unicodeScalars.reduce(7) { ($0 &* 31 &+ Int($1.value)) % 2147483647 }) | 1 }
    init(_ n: Int) { s = UInt64(n) | 1 }
    mutating func next() -> Double {
        s = s &* 6364136223846793005 &+ 1442695040888963407
        return Double(s >> 33) / Double(1 << 31)
    }
}

/// Mancha orgánica cerrada (como `blob()` en la web).
func mancha(centro c: CGPoint, radio r: CGFloat, fase: Double, rugosidad: Double, achatado: CGFloat = 1.4) -> Path {
    var p = Path()
    let n = 48
    for i in 0...n {
        let a = Double(i) / Double(n) * 2 * .pi
        let k = 1 + rugosidad * sin(3 * a + fase) + rugosidad * 0.6 * cos(5 * a + fase * 1.7)
        let pt = CGPoint(x: c.x + CGFloat(cos(a) * k) * r * achatado, y: c.y + CGFloat(sin(a) * k) * r)
        if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
    }
    p.closeSubpath()
    return p
}

/// Curvas de nivel finas, como el fondo de la web.
struct Topografia: View {
    var color: Color = .white.opacity(0.07)
    var semilla = 7
    var body: some View {
        Canvas { ctx, size in
            var r = Semilla(semilla)
            let focos = [CGPoint(x: size.width * 0.95, y: size.height * 0.12),
                         CGPoint(x: size.width * 0.1, y: size.height * 0.7)]
            for f in focos {
                let fase = r.next() * 6
                for i in 1...22 {
                    let p = mancha(centro: f, radio: CGFloat(i) * 26, fase: fase + Double(i) * 0.08, rugosidad: 0.07)
                    ctx.stroke(p, with: .color(color), lineWidth: 1)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// El green con su bandera, curvas de nivel y bunker (como `greenSvg()` de la web).
struct GreenDibujo: View {
    let semilla: String
    var oscuro = false
    var body: some View {
        Canvas { ctx, size in
            var r = Semilla(semilla)
            let c = CGPoint(x: size.width * (0.55 + r.next() * 0.3), y: size.height * (0.48 + r.next() * 0.12))
            let fase = r.next() * 6
            let linea = oscuro ? Color.white.opacity(0.18) : Tema.tinta.opacity(0.22)
            for i in 1...11 {
                ctx.stroke(mancha(centro: c, radio: CGFloat(i) * 13 + 30, fase: fase + Double(i) * 0.1, rugosidad: 0.08),
                           with: .color(linea), lineWidth: 0.8)
            }
            ctx.fill(mancha(centro: c, radio: 38, fase: fase, rugosidad: 0.06), with: .color(oscuro ? Color(hex: 0x2E6B4B) : Tema.green.opacity(0.75)))
            for i in 1...3 {
                ctx.stroke(mancha(centro: c, radio: CGFloat(i) * 9, fase: fase, rugosidad: 0.06),
                           with: .color(oscuro ? .white.opacity(0.15) : Tema.acento.opacity(0.25)), lineWidth: 0.8)
            }
            let b = CGPoint(x: c.x - 80, y: c.y + 34)
            ctx.fill(mancha(centro: b, radio: 11, fase: fase * 2, rugosidad: 0.12, achatado: 1.6),
                     with: .color(Tema.arena.opacity(oscuro ? 0.75 : 0.9)))
            let hoyo = CGPoint(x: c.x + 10, y: c.y + 4)
            ctx.fill(Path(ellipseIn: CGRect(x: hoyo.x - 4, y: hoyo.y - 2, width: 8, height: 4)), with: .color(Tema.tinta))
            var mastil = Path(); mastil.move(to: hoyo); mastil.addLine(to: CGPoint(x: hoyo.x, y: hoyo.y - 38))
            ctx.stroke(mastil, with: .color(oscuro ? Tema.crema : Tema.tinta), lineWidth: 1.6)
            var tela = Path()
            tela.move(to: CGPoint(x: hoyo.x + 1, y: hoyo.y - 37))
            tela.addLine(to: CGPoint(x: hoyo.x + 18, y: hoyo.y - 31))
            tela.addLine(to: CGPoint(x: hoyo.x + 1, y: hoyo.y - 25))
            tela.closeSubpath()
            ctx.fill(tela, with: .color(oscuro ? Tema.arena : Tema.acento))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// El banderín de cada fila de la lista, coloreado según el estado.
struct Banderin: View {
    var color: Color
    var body: some View {
        Canvas { ctx, size in
            let s = size.width / 16
            var m = Path(); m.move(to: CGPoint(x: 4 * s, y: 1.5 * s)); m.addLine(to: CGPoint(x: 4 * s, y: 14.5 * s))
            ctx.stroke(m, with: .color(color), style: StrokeStyle(lineWidth: 1.6 * s, lineCap: .round))
            var t = Path(); t.move(to: CGPoint(x: 5 * s, y: 2 * s)); t.addLine(to: CGPoint(x: 13 * s, y: 5 * s)); t.addLine(to: CGPoint(x: 5 * s, y: 8 * s)); t.closeSubpath()
            ctx.fill(t, with: .color(color))
        }
        .frame(width: 16, height: 16)
        .accessibilityHidden(true)
    }
}

/// Antetítulo dorado en mayúsculas («TORNEOS DE GOLF EN ESPAÑA»).
struct Antetitulo: View {
    let texto: String
    var sobreVerde = true
    var body: some View {
        Text(texto.uppercased()).font(Tema.sans(12, .semibold)).tracking(1.4)
            .foregroundStyle(sobreVerde ? Tema.oroClaro : Tema.oro)
    }
}

/// Fondo verde con curvas de nivel, para todas las pantallas.
struct FondoWeb: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background { ZStack { Tema.fondo; Topografia() }.ignoresSafeArea() }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

extension View {
    func fondoWeb() -> some View { modifier(FondoWeb()) }

    /// Tarjeta crema redondeada, como los paneles de la web.
    func tarjetaCrema(radio: CGFloat = 26) -> some View {
        environment(\.colorScheme, .light)   // textos de ejemplo y controles legibles sobre crema
            .background(Tema.crema, in: RoundedRectangle(cornerRadius: radio, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radio, style: .continuous).strokeBorder(Tema.linea.opacity(0.6), lineWidth: 0.5))
    }
}

/// Pastilla de filtro: crema cuando está activa, verde translúcida si no (como en la web).
struct Pastilla: View {
    let titulo: String
    let activa: Bool
    var conteo: Int?
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            HStack(spacing: 6) {
                Text(titulo)
                if let conteo { Text("\(conteo)").foregroundStyle(activa ? Tema.apagado : Tema.crema.opacity(0.6)) }
            }
            .font(Tema.sans(15, .medium))
            .padding(.horizontal, 16).padding(.vertical, 9)
            .foregroundStyle(activa ? Tema.tinta : Tema.crema)
            .background(activa ? Tema.crema : Color.white.opacity(0.08), in: Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(activa ? 0 : 0.18)))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(activa ? .isSelected : [])
    }
}

/// Filas de listas y formularios en crema, con la letra de la web.
struct FilaCrema: ViewModifier {
    func body(content: Content) -> some View {
        content.listRowBackground(Tema.crema).font(Tema.sans(16)).foregroundStyle(Tema.tinta)
    }
}
extension View { func filaCrema() -> some View { modifier(FilaCrema()) } }

// MARK: - Formularios con el diseño de Banderín (no la hoja blanca de iOS)

/// Título de sección en dorado, como los antetítulos de la web.
struct CabeceraForm: View {
    let texto: String
    init(_ t: String) { texto = t }
    var body: some View {
        Text(texto.uppercased()).font(Tema.sans(12, .bold)).tracking(1.2).foregroundStyle(Tema.oroClaro).textCase(nil)
    }
}
/// Nota bajo una sección, en crema suave sobre el verde.
struct PieForm: View {
    let texto: String
    init(_ t: String) { texto = t }
    var body: some View { Text(texto).font(Tema.sans(13)).foregroundStyle(Tema.superficie.opacity(0.7)) }
}

extension View {
    /// Fondo verde con las curvas de nivel, filas crema, letra de la web y barra superior verde.
    func formularioBanderin() -> some View {
        self.scrollContentBackground(.hidden)
            .environment(\.colorScheme, .light)
            .fondoWeb()
            .tint(Tema.acento)
            .toolbarBackground(Tema.fondo, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

/// Botón grande de acción al final de un formulario (verde, ancho completo).
struct BotonFormulario: View {
    let titulo: String
    var ocupado = false
    var activo = true
    let accion: () -> Void
    var body: some View {
        Button(action: accion) {
            HStack { Spacer(); if ocupado { ProgressView().tint(Tema.crema) } else { Text(titulo).font(Tema.sans(17, .semibold)) }; Spacer() }
                .foregroundStyle(Tema.crema).padding(.vertical, 15)
                .background(activo ? Tema.acento : Tema.apagado.opacity(0.5), in: Capsule())
        }
        .buttonStyle(.plain).disabled(!activo || ocupado)
        .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
    }
}


/// Insignia de cuenta verificada: roseta verde con la bandera de Banderín. Va a la derecha del nombre de usuario.
struct Verificado: View {
    var tam: CGFloat = 15
    /// Sobre fondos verdes oscuros, un borde blanco fino para que se distinga.
    var sobreOscuro = false
    var body: some View {
        ZStack {
            Roseta().fill(LinearGradient(colors: [Color(hex: 0x0B7236), Color(hex: 0x04522A)], startPoint: .topLeading, endPoint: .bottomTrailing))
            if sobreOscuro { Roseta().stroke(Color.white.opacity(0.9), lineWidth: max(1, tam * 0.07)) }
            BanderaVerificado().fill(.white).padding(tam * 0.26)
        }
        .frame(width: tam, height: tam)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cuenta verificada")
    }
}

/// Círculo ondulado de 10 picos (como un sello).
struct Roseta: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY), R = min(r.width, r.height) / 2, n = 10.0, pasos = 200
        for k in 0...pasos {
            let t = Double(k) / Double(pasos) * 2 * .pi
            let radio = R * (0.9 + 0.1 * cos(n * t))
            let pt = CGPoint(x: c.x + radio * cos(t - .pi / 2), y: c.y + radio * sin(t - .pi / 2))
            if k == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

/// Mástil y banderín ondeando, en blanco.
struct BanderaVerificado: Shape {
    func path(in r: CGRect) -> Path {
        let w = r.width, h = r.height, x0 = r.minX, y0 = r.minY
        var p = Path()
        p.addRoundedRect(in: CGRect(x: x0 + w * 0.2, y: y0, width: w * 0.12, height: h), cornerSize: CGSize(width: w * 0.06, height: w * 0.06))
        p.move(to: CGPoint(x: x0 + w * 0.28, y: y0 + h * 0.02))
        p.addCurve(to: CGPoint(x: x0 + w * 0.92, y: y0 + h * 0.2), control1: CGPoint(x: x0 + w * 0.5, y: y0 - h * 0.02), control2: CGPoint(x: x0 + w * 0.68, y: y0 + h * 0.2))
        p.addCurve(to: CGPoint(x: x0 + w * 0.28, y: y0 + h * 0.48), control1: CGPoint(x: x0 + w * 0.78, y: y0 + h * 0.42), control2: CGPoint(x: x0 + w * 0.5, y: y0 + h * 0.38))
        p.closeSubpath()
        return p
    }
}
