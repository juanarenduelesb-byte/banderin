import Foundation
import SwiftUI

// Juego en directo dentro de una partida de Social. Es una traducción fiel de site/social/juego.js:
// mismas modalidades, mismos porcentajes de hándicap, mismo reparto de golpes y mismas tablas en Supabase
// (social_juegos y social_golpes), así que web y app juegan la misma partida a la vez.

// MARK: - Modalidades

struct Modalidad: Identifiable, Hashable {
    let id: String
    let nombre: String
    let grupo: String
    let jugadores: [Int]
    let parejas: Bool
    let hcp: Double      // porcentaje de hándicap (Reglas de Hándicap)
    let relativo: Bool   // se juega con la diferencia respecto al de menos hándicap
    let texto: String

    static let todas: [Modalidad] = [
        .init(id: "solo", nombre: "Solo", grupo: "Tú solo", jugadores: [1], parejas: false, hcp: 1, relativo: false,
              texto: "Tu tarjeta de siempre: cuenta a la vez tus puntos Stableford y tu Medal (golpes netos y brutos)."),
        .init(id: "match", nombre: "Match play", grupo: "1 contra 1", jugadores: [2], parejas: false, hcp: 1, relativo: true,
              texto: "Hoyo a hoyo. El de más hándicap recibe la diferencia en los hoyos más difíciles."),
        .init(id: "nassau", nombre: "Nassau", grupo: "1 contra 1", jugadores: [2, 4], parejas: false, hcp: 1, relativo: true,
              texto: "Tres apuestas en una: la ida, la vuelta y el total, por hoyos. Con 4, por parejas a mejor bola."),
        .init(id: "sindicato", nombre: "Sindicato", grupo: "Entre 3", jugadores: [3], parejas: false, hcp: 1, relativo: true,
              texto: "Cada hoyo reparte 6 puntos: 4-2-0; empate arriba 3-3-0; ganador y empate detrás 4-1-1; los tres iguales, 2-2-2."),
        .init(id: "stableford", nombre: "Stableford", grupo: "Cada uno por su cuenta", jugadores: [2, 3, 4], parejas: false, hcp: 0.95, relativo: false,
              texto: "Puntos por hoyo según tu neto: par 2, birdie 3, bogey 1. Gana quien más sume."),
        .init(id: "medal", nombre: "Medal", grupo: "Cada uno por su cuenta", jugadores: [2, 3, 4], parejas: false, hcp: 0.95, relativo: false,
              texto: "Gana quien menos golpes netos haga en los 18 hoyos."),
        .init(id: "skins", nombre: "Skins", grupo: "Cada uno por su cuenta", jugadores: [2, 3, 4], parejas: false, hcp: 1, relativo: true,
              texto: "Cada hoyo vale un skin. Si hay empate se acumula al siguiente: el 18 puede valer una fortuna."),
        .init(id: "mejorbola", nombre: "Mejor bola", grupo: "2 contra 2", jugadores: [4], parejas: true, hcp: 0.9, relativo: true,
              texto: "Cuenta el mejor neto de cada pareja y se juega por hoyos."),
        .init(id: "fbstable", nombre: "Stableford por parejas", grupo: "2 contra 2", jugadores: [4], parejas: true, hcp: 0.85, relativo: false,
              texto: "En cada hoyo cuentan los puntos del mejor de la pareja."),
        .init(id: "mejorpeor", nombre: "Mejor y peor", grupo: "2 contra 2", jugadores: [4], parejas: true, hcp: 0.9, relativo: true,
              texto: "Dos puntos por hoyo: uno entre las mejores bolas y otro entre las peores."),
        .init(id: "sumamejor", nombre: "Suma y mejor", grupo: "2 contra 2", jugadores: [4], parejas: true, hcp: 0.9, relativo: true,
              texto: "Dos puntos por hoyo: la mejor bola y la suma de la pareja."),
        .init(id: "vegas", nombre: "Las Vegas", grupo: "2 contra 2", jugadores: [4], parejas: true, hcp: 0.9, relativo: true,
              texto: "Cada pareja junta sus golpes en un número (4 y 5 = 45). La diferencia son puntos. Con birdie, al rival se le da la vuelta: 54."),
        .init(id: "sixes", nombre: "Sixes", grupo: "2 contra 2", jugadores: [4], parejas: false, hcp: 0.9, relativo: true,
              texto: "Mejor bola cambiando de pareja cada 6 hoyos: todos juegan con todos. Cada tramo ganado es un punto."),
    ]
    static func de(_ id: String) -> Modalidad { todas.first { $0.id == id } ?? todas.first { $0.id == "stableford" }! }
    static let grupos = ["Tú solo", "1 contra 1", "Entre 3", "Cada uno por su cuenta", "2 contra 2"]
}

// MARK: - Estado de la partida

struct JugadorJuego: Hashable {
    var n: String
    var h: Int            // hándicap de juego (de campo)
    var p: Int            // pareja: 0 = A, 1 = B
    var u: String? = nil  // id de la cuenta, o nil si es invitado
    var i: Double? = nil  // índice de hándicap
    var b: String? = nil  // barras
}

/// Barras del campo: nombre, slope, valor de campo, par y metros.
struct BarraCampo: Hashable { var nombre: String; var slope: Double?; var vc: Double?; var par: Int?; var metros: Int? }

struct CampoJuego: Hashable {
    var id: String
    var nombre: String
    var src: String
    var h9: Bool
    var sinSI: Bool
    var barras: [BarraCampo]?
}

struct EstadoJuego {
    var modalidad: String
    var juegan: String
    var par: [Int]
    var si: [Int]
    var campo: CampoJuego?
    var jugadores: [JugadorJuego]
    var golpes: [[Int?]]
    var terminada = false
    var publico: String?
    var nuevo = false

    static let par72 = [4, 5, 3, 4, 4, 3, 5, 4, 4, 4, 3, 5, 4, 4, 3, 4, 5, 4]
    static let si72 = [7, 3, 15, 1, 11, 17, 5, 9, 13, 8, 16, 4, 2, 12, 18, 6, 10, 14]
    static let colores: [Color] = [Color(hex: 0x1F6B45), Color(hex: 0xB8862B), Color(hex: 0x2F5E8C), Color(hex: 0xB3412E)]
    static let apuestas = ["Las cañas", "La comida", "Un café", "Honor y gloria", "1 € por punto"]

    var fmt: Modalidad { Modalidad.de(modalidad) }
    var n: Int { jugadores.count }

    // Hándicap de campo: índice × slope / 113 + (VC − par) (Reglas de Hándicap)
    func hcpCampo(_ j: JugadorJuego) -> Int? {
        guard let B = campo?.barras, !B.isEmpty, let i = j.i, let b = j.b,
              let x = B.first(where: { $0.nombre == b }), let sl = x.slope, let vc = x.vc else { return nil }
        let parTotal = Double(x.par ?? par.reduce(0, +))
        return jsRound(i * sl / 113 + (vc - parTotal))
    }

    // MARK: Motor (igual que calc() en la web)

    func ph(_ i: Int) -> Int { jsRound(Double(jugadores[i].h) * fmt.hcp) }
    func golpesRecibe(_ i: Int) -> Int {
        guard fmt.relativo else { return ph(i) }
        let m = (0..<n).map(ph).min() ?? 0
        return ph(i) - m
    }
    func recibe(_ T: Int, _ h: Int) -> Int { T <= 0 ? 0 : T / 18 + (si[h] <= T % 18 ? 1 : 0) }
    func g(_ i: Int, _ h: Int) -> Int? { i < golpes.count ? golpes[i][h] : nil }
    func neto(_ i: Int, _ h: Int) -> Int? { g(i, h).map { $0 - recibe(golpesRecibe(i), h) } }
    func puntos(_ i: Int, _ h: Int) -> Int? { neto(i, h).map { max(0, 2 + par[h] - $0) } }
    func hecho(_ h: Int) -> Bool { (0..<n).allSatisfy { g($0, h) != nil } }
    var hoyosJugados: Int { (0..<18).filter(hecho).count }
    var primerHoyoLibre: Int { (0..<18).first { !hecho($0) } ?? 17 }
    var parejas: ([Int], [Int]) { ((0..<n).filter { jugadores[$0].p == 0 }, (0..<n).filter { jugadores[$0].p != 0 }) }
    func nombres(_ a: [Int]) -> String { a.map { jugadores[$0].n }.joined(separator: " y ") }

    struct Fila: Hashable { var nombre: String; var color: Color; var v: Double; var texto: String; var sub: String; var pareja = false }
    struct Tramo: Hashable { var titulo: String; var quien: String; var estado: String }
    struct Marcador { var filas: [Fila]; var linea: String; var notas: [String]; var tramos: [Tramo]?; var fin: Bool }

    private static func gana(_ n: String) -> String { n.contains(" y ") ? "ganan" : "gana" }
    private static func sgn(_ a: Int, _ b: Int) -> Int { a < b ? 1 : a > b ? -1 : 0 }
    private static func medio(_ x: Double) -> String {
        let s = x == x.rounded() ? String(Int(x)) : String(x)
        return s.replacingOccurrences(of: ".5", with: "½")
    }

    private struct Estado { var t: String; var d: Int; var fin: Bool; var jugados: Int }
    private func mstat(_ r: [Int?], _ nA: String, _ nB: String, _ largo: Int) -> Estado {
        var d = 0, pl = 0
        r.forEach { if let x = $0 { d += x; pl += 1 } }
        let rem = largo - pl, a = abs(d), L = d > 0 ? nA : nB
        if pl == 0 { return Estado(t: "Sin empezar", d: d, fin: false, jugados: pl) }
        if d == 0 { return Estado(t: rem > 0 ? "Empatados" : "Empate", d: d, fin: rem == 0, jugados: pl) }
        if a > rem { return Estado(t: "\(L) \(Self.gana(L)) " + (rem > 0 ? "\(a)&\(rem)" : "\(a) arriba"), d: d, fin: true, jugados: pl) }
        return Estado(t: "\(L) \(a) arriba" + (a == rem ? " · dormie" : ""), d: d, fin: false, jugados: pl)
    }

    func calcular() -> Marcador {
        let f = fmt, H = Array(0..<18)
        var notas = Array(repeating: "", count: 18)
        var filas: [Fila] = [], linea = "", tramos: [Tramo]? = nil
        var fin = H.allSatisfy(hecho)
        let col = Self.colores

        func indiv(_ vals: [Double], alto: Bool, _ fv: (Double) -> String) -> [Fila] {
            jugadores.indices.map { i in Fila(nombre: jugadores[i].n, color: col[i], v: vals[i], texto: fv(vals[i]), sub: "Juega con \(golpesRecibe(i)) golpes") }
                .sorted { alto ? $0.v > $1.v : $0.v < $1.v }
        }
        func empateArriba() -> Bool { filas.count > 1 && filas[1].v == filas[0].v }
        func mejor(_ a: [Int], _ h: Int, _ fn: (Int, Int) -> Int?) -> Int { a.map { fn($0, h) ?? 99 }.min() ?? 99 }
        func peor(_ a: [Int], _ h: Int, _ fn: (Int, Int) -> Int?) -> Int { a.map { fn($0, h) ?? 99 }.max() ?? 99 }

        switch f.id {
        case "solo":
            // Un jugador: Stableford (puntos) y Medal (neto respecto al par y golpes brutos), hoyo a hoyo.
            let jug = H.filter { g(0, $0) != nil }
            let pts = jug.reduce(0) { $0 + (puntos(0, $1) ?? 0) }
            let netoPar = jug.reduce(0) { acc, h in acc + ((neto(0, h) ?? par[h]) - par[h]) }
            let bruto = jug.reduce(0) { $0 + (g(0, $1) ?? 0) }
            let medal = netoPar > 0 ? "+\(netoPar)" : netoPar == 0 ? "Par" : "−\(abs(netoPar))"
            filas = [Fila(nombre: jugadores[0].n, color: col[0], v: Double(pts), texto: "\(pts) pts",
                          sub: "Medal \(medal) neto · \(bruto) golpes · juega con \(golpesRecibe(0))")]
            linea = jug.isEmpty ? "Sin empezar" : "\(pts) \(pts == 1 ? "punto" : "puntos") · Medal \(medal) neto (\(bruto) golpes)" + (jug.count < 18 ? " en \(jug.count) hoyos" : "")
            H.forEach { h in if hecho(h) { notas[h] = "Neto \(neto(0, h) ?? 0) · \(puntos(0, h) ?? 0) pts" } }

        case "stableford", "medal":
            let sf = f.id == "stableford"
            let v = jugadores.indices.map { i in Double(H.reduce(0) { s, h in s + (sf ? (puntos(i, h) ?? 0) : (neto(i, h).map { $0 - par[h] } ?? 0)) }) }
            filas = indiv(v, alto: sf) { x in sf ? "\(Int(x)) pts" : (x > 0 ? "+\(Int(x))" : x == 0 ? "Par" : "−\(Int(abs(x)))") }
            linea = empateArriba() ? "\(filas[0].nombre) y \(filas[1].nombre) empatan con \(filas[0].texto)" : "\(filas[0].nombre) manda con \(filas[0].texto)"
            if sf { H.forEach { h in if hecho(h) { notas[h] = jugadores.indices.map { "\(jugadores[$0].n) \(puntos($0, h) ?? 0)" }.joined(separator: " · ") } } }

        case "skins":
            var w = Array(repeating: 0.0, count: n); var arrastre = 0
            for h in H where hecho(h) {
                let v = jugadores.indices.map { neto($0, h) ?? 99 }, m = v.min() ?? 0
                let quien = v.indices.filter { v[$0] == m }
                if quien.count == 1 {
                    w[quien[0]] += Double(1 + arrastre)
                    notas[h] = "\(jugadores[quien[0]].n) se lleva \(1 + arrastre)" + (arrastre > 0 ? " skins" : " skin"); arrastre = 0
                } else { arrastre += 1; notas[h] = "Empate: el skin se acumula (\(arrastre + 1) en juego)" }
            }
            filas = indiv(w, alto: true) { x in "\(Int(x)) " + (x == 1 ? "skin" : "skins") }
            linea = arrastre > 0 ? "\(arrastre + 1) skins en juego en el próximo hoyo" : empateArriba() ? "Empate a \(Int(filas[0].v)) skins" : "\(filas[0].nombre) lleva más skins"

        case "sindicato":
            var w = [0.0, 0.0, 0.0]
            for h in H where hecho(h) {
                let v = (0..<3).map { neto($0, h) ?? 99 }, o = (0..<3).sorted { v[$0] < v[$1] }
                var p = [0, 0, 0]; let (a, b, c) = (o[0], o[1], o[2])
                if v[a] == v[c] { p[a] = 2; p[b] = 2; p[c] = 2 } else if v[a] == v[b] { p[a] = 3; p[b] = 3 }
                else if v[b] == v[c] { p[a] = 4; p[b] = 1; p[c] = 1 } else { p[a] = 4; p[b] = 2 }
                for i in 0..<3 { w[i] += Double(p[i]) }
                notas[h] = (0..<3).map { "\(jugadores[$0].n) \(p[$0])" }.joined(separator: " · ")
            }
            filas = indiv(w, alto: true) { "\(Int($0)) pts" }
            linea = empateArriba() ? "\(filas[0].nombre) y \(filas[1].nombre) empatan a \(Int(filas[0].v))" : "\(filas[0].nombre) manda con \(Int(filas[0].v)) puntos"

        case "match":
            let r: [Int?] = H.map { h in hecho(h) ? Self.sgn(neto(0, h)!, neto(1, h)!) : nil }
            let st = mstat(r, jugadores[0].n, jugadores[1].n, 18)
            H.forEach { h in if let x = r[h] { notas[h] = x != 0 ? "\(jugadores[x > 0 ? 0 : 1].n) gana el hoyo" : "Hoyo empatado" } }
            linea = st.t; fin = fin || st.fin
            filas = [0, 1].map { i in
                let v = (i == 1 ? -1 : 1) * st.d
                return Fila(nombre: jugadores[i].n, color: col[i], v: Double(v), texto: st.d == 0 ? "AS" : (v > 0 ? "+" : "−") + "\(abs(st.d))", sub: "Recibe \(golpesRecibe(i)) golpes")
            }.sorted { $0.v > $1.v }

        case "nassau", "mejorbola", "sixes":
            func lado(_ A: [Int], _ B: [Int], _ h: Int) -> Int? { hecho(h) ? Self.sgn(mejor(A, h, neto), mejor(B, h, neto)) : nil }
            if f.id == "sixes" {
                let pr: [([Int], [Int])] = [([0, 1], [2, 3]), ([0, 2], [1, 3]), ([0, 3], [1, 2])]
                var w = [0.0, 0.0, 0.0, 0.0]
                tramos = pr.enumerated().map { k, ab in
                    let (A, B) = ab, hs = Array(H[(k * 6)..<(k * 6 + 6)]), r = hs.map { lado(A, B, $0) }
                    let st = mstat(r, nombres(A), nombres(B), 6)
                    for (j, h) in hs.enumerated() { if let x = r[j] { notas[h] = x != 0 ? "\(nombres(x > 0 ? A : B)) ganan el hoyo" : "Hoyo empatado" } }
                    if st.jugados == 6 || st.fin {
                        if st.d > 0 { A.forEach { w[$0] += 1 } } else if st.d < 0 { B.forEach { w[$0] += 1 } } else { (A + B).forEach { w[$0] += 0.5 } }
                    }
                    return Tramo(titulo: "Hoyos \(k * 6 + 1)–\(k * 6 + 6)", quien: "\(nombres(A)) contra \(nombres(B))", estado: st.t)
                }
                filas = indiv(w, alto: true) { "\(Self.medio($0)) pts" }
                linea = empateArriba() ? "Empate arriba a \(Self.medio(filas[0].v))" + (filas[0].v == 1 ? " punto" : " puntos") : "\(filas[0].nombre) manda en Sixes"
            } else {
                let dos = n == 2, A = dos ? [0] : parejas.0, B = dos ? [1] : parejas.1, nA = nombres(A), nB = nombres(B)
                let r = H.map { lado(A, B, $0) }
                H.forEach { h in if let x = r[h] { notas[h] = x != 0 ? "\(x > 0 ? nA : nB) \(dos ? "gana" : "ganan") el hoyo" : "Hoyo empatado" } }
                if f.id == "mejorbola" {
                    let st = mstat(r, nA, nB, 18); linea = st.t; fin = fin || st.fin
                    filas = [(A, nA, 0), (B, nB, 1)].map { T, nm, k in
                        let v = (k == 1 ? -1 : 1) * st.d
                        return Fila(nombre: nm, color: col[k], v: Double(v), texto: st.d == 0 ? "AS" : (v > 0 ? "+" : "−") + "\(abs(st.d))",
                                    sub: T.map { "\(jugadores[$0].n) \(golpesRecibe($0))" }.joined(separator: " · ") + " golpes", pareja: true)
                    }.sorted { $0.v > $1.v }
                } else {
                    let m = [(0, 9, "Ida"), (9, 18, "Vuelta"), (0, 18, "Total")].map { a, b, k -> (String, Estado, Bool) in
                        let st = mstat(Array(r[a..<b]), nA, nB, b - a); return (k, st, st.fin || st.jugados == b - a)
                    }
                    var s = [0.0, 0.0]
                    m.forEach { _, st, ok in guard ok else { return }; if st.d > 0 { s[0] += 1 } else if st.d < 0 { s[1] += 1 } else { s[0] += 0.5; s[1] += 0.5 } }
                    tramos = m.map { Tramo(titulo: $0.0, quien: "", estado: $0.1.t) }
                    linea = "Ida: \(m[0].1.t) · Vuelta: \(m[1].1.t)"
                    filas = [(nA, 0), (nB, 1)].map { nm, k in Fila(nombre: nm, color: col[k], v: s[k], texto: "\(Self.medio(s[k])) de 3", sub: "Apuestas ganadas") }.sorted { $0.v > $1.v }
                }
            }

        default: // fbstable, vegas, mejorpeor, sumamejor
            let (A, B) = parejas, nA = nombres(A), nB = nombres(B)
            var s = [0, 0]
            for h in H where hecho(h) {
                if f.id == "fbstable" {
                    let a = A.map { puntos($0, h) ?? 0 }.max() ?? 0, b = B.map { puntos($0, h) ?? 0 }.max() ?? 0
                    s[0] += a; s[1] += b; notas[h] = "\(nA) \(a) · \(nB) \(b)"; continue
                }
                if f.id == "vegas" {
                    func num(_ T: [Int], _ girar: Bool) -> Int {
                        let v = T.map { neto($0, h) ?? 9 }.sorted(), lo = v[0], hi = v[1]
                        return girar || hi >= 10 ? Int("\(hi)\(lo)")! : Int("\(lo)\(hi)")!
                    }
                    let bA = A.contains { (neto($0, h) ?? 99) < par[h] }, bB = B.contains { (neto($0, h) ?? 99) < par[h] }
                    let x = num(A, bB && !bA), y = num(B, bA && !bB), d = abs(x - y)
                    if x < y { s[0] += d } else if y < x { s[1] += d }
                    notas[h] = "\(nA) \(x) · \(nB) \(y)" + (d > 0 ? " → \(d) pts para \(x < y ? nA : nB)" : " → empate"); continue
                }
                let r1 = Self.sgn(mejor(A, h, neto), mejor(B, h, neto))
                let r2 = f.id == "mejorpeor" ? Self.sgn(peor(A, h, neto), peor(B, h, neto))
                    : Self.sgn(A.reduce(0) { $0 + (neto($1, h) ?? 0) }, B.reduce(0) { $0 + (neto($1, h) ?? 0) })
                [r1, r2].forEach { if $0 > 0 { s[0] += 1 } else if $0 < 0 { s[1] += 1 } }
                notas[h] = "Mejor: " + (r1 != 0 ? (r1 > 0 ? nA : nB) : "empate") + " · " + (f.id == "mejorpeor" ? "Peor: " : "Suma: ") + (r2 != 0 ? (r2 > 0 ? nA : nB) : "empate")
            }
            filas = [(A, nA, 0), (B, nB, 1)].map { T, nm, k in
                Fila(nombre: nm, color: col[k], v: Double(s[k]), texto: "\(s[k]) pts",
                     sub: T.map { "\(jugadores[$0].n) \(golpesRecibe($0))" }.joined(separator: " · ") + " golpes", pareja: true)
            }.sorted { $0.v > $1.v }
            linea = filas[0].v == filas[1].v ? "Empatados a \(Int(filas[0].v))" : "\(filas[0].nombre) \(Self.gana(filas[0].nombre)) por \(Int(filas[0].v - filas[1].v))"
        }
        return Marcador(filas: filas, linea: linea, notas: notas, tramos: tramos, fin: fin)
    }

    /// Texto que se guarda en social_juegos.resultado al terminar (igual que resultadoTxt()).
    func resultadoTexto() -> String {
        let c = calcular(), w = c.filas[0], empate = c.filas.count > 1 && c.filas[1].v == w.v
        if fmt.id == "solo" { return "Solo · \(w.nombre) · \(c.linea)" }
        return "\(fmt.nombre) · " + (empate ? "Empate" : "\(w.nombre) \(Self.gana(w.nombre))") + " · \(c.linea)"
    }

    struct Destacados { var birdies: String; var golpe: String; var menos: String }
    func destacados() -> Destacados {
        var bir: [String] = [], mejorGolpe: (d: Int, i: Int, h: Int)? = nil
        for i in jugadores.indices {
            let b = (0..<18).filter { h in g(i, h).map { $0 < par[h] } ?? false }
            if !b.isEmpty { bir.append("\(jugadores[i].n) \(b.count)") }
            for h in 0..<18 { if let v = g(i, h) { let d = v - par[h]; if mejorGolpe == nil || d < mejorGolpe!.d { mejorGolpe = (d, i, h) } } }
        }
        let tot = jugadores.indices.map { i in (jugadores[i].n, (0..<18).reduce(0) { $0 + (g(i, $1) ?? 0) }) }.sorted { $0.1 < $1.1 }
        let golpe = mejorGolpe.flatMap { $0.d < 0 ? "\(jugadores[$0.i].n): \($0.d <= -2 ? "eagle" : "birdie") en el \($0.h + 1)" : nil } ?? ""
        return Destacados(birdies: bir.isEmpty ? "Ninguno" : bir.joined(separator: " · "), golpe: golpe, menos: tot.first.map { "\($0.0) · \($0.1)" } ?? "")
    }

    /// Si la modalidad no admite este número de jugadores, se elige la primera que sí (como fixF()).
    mutating func ajustarModalidad() {
        if !fmt.jugadores.contains(n) { modalidad = (Modalidad.todas.first { $0.jugadores.contains(n) } ?? Modalidad.de("stableford")).id }
        if fmt.parejas {
            let (A, B) = parejas
            if A.count != 2 || B.count != 2 { for i in jugadores.indices { jugadores[i].p = i % 2 } }
        }
    }

    // MARK: Lectura y escritura en Supabase

    init(fila j: JSON, golpes filas: [Golpe]) {
        modalidad = j["modalidad"]?.string ?? "stableford"
        juegan = j["juegan"]?.string ?? ""
        let c = j["campo"]
        par = c?["par"]?.array?.compactMap { $0.number.map(Int.init) } ?? Self.par72
        si = c?["si"]?.array?.compactMap { $0.number.map(Int.init) } ?? Self.si72
        if par.count != 18 { par = Self.par72 }
        if si.count != 18 { si = Self.si72 }
        if let id = c?["id"]?.string {
            let barras: [BarraCampo]? = c?["barras"]?.array?.compactMap { b in
                guard let a = b.array, let nom = a.first?.string else { return nil }
                func num(_ k: Int) -> Double? { k < a.count ? a[k].number : nil }
                return BarraCampo(nombre: String(nom.prefix(20)), slope: num(1), vc: num(2), par: num(3).map(Int.init), metros: num(4).map(Int.init))
            }
            campo = CampoJuego(id: String(id.prefix(80)), nombre: String((c?["n"]?.string ?? "").prefix(90)), src: c?["src"]?.string ?? "",
                               h9: (c?["h9"]?.number ?? 0) != 0, sinSI: false, barras: barras?.isEmpty == false ? barras : nil)
        }
        jugadores = (j["jugadores"]?.array ?? []).map { x in
            JugadorJuego(n: String((x["n"]?.string ?? "Jugador").prefix(30)), h: Int(x["h"]?.number ?? 0), p: (x["p"]?.number ?? 0) != 0 ? 1 : 0,
                         u: x["u"]?.string, i: x["i"]?.number, b: x["b"]?.string.map { String($0.prefix(20)) })
        }
        golpes = jugadores.map { _ in Array(repeating: nil, count: 18) }
        for r in filas where r.jugador < golpes.count && (1...18).contains(r.hoyo) { golpes[r.jugador][r.hoyo - 1] = r.golpes }
        terminada = j["terminada"].map { if case .bool(let b) = $0 { return b }; return false } ?? false
        publico = j["publico"]?.string
    }

    init(nuevoCon jugadores: [JugadorJuego]) {
        modalidad = ""; juegan = "Las cañas"; par = Self.par72; si = Self.si72; campo = nil
        self.jugadores = jugadores; golpes = jugadores.map { _ in Array(repeating: nil, count: 18) }; nuevo = true
        modalidad = (Modalidad.todas.first { $0.jugadores.contains(jugadores.count) } ?? Modalidad.de("stableford")).id
    }

    func fila(partida: String, extra: [String: Any] = [:]) -> [String: Any] {
        var campoObj: [String: Any] = ["par": par, "si": si]
        if let c = campo {
            campoObj["id"] = c.id; campoObj["n"] = c.nombre; campoObj["src"] = c.src; campoObj["h9"] = c.h9 ? 1 : 0
            if let B = c.barras {
                campoObj["barras"] = B.map { b -> [Any] in [b.nombre, b.slope ?? NSNull(), b.vc ?? NSNull(), b.par ?? NSNull(), b.metros ?? NSNull()] }
            }
        }
        // Límite de tamaño en Supabase (1.500): si no cabe, se guardan sin barras.
        if let d = try? JSONSerialization.data(withJSONObject: campoObj), d.count > 1450 { campoObj["barras"] = nil }
        var row: [String: Any] = [
            "partida": partida, "modalidad": modalidad,
            "juegan": juegan.isEmpty ? NSNull() : String(juegan.prefix(60)),
            "jugadores": jugadores.map { x -> [String: Any] in
                var o: [String: Any] = ["n": x.n, "h": x.h, "p": x.p, "u": x.u ?? NSNull()]
                if let i = x.i { o["i"] = i }
                if let b = x.b { o["b"] = b }
                return o
            },
            "campo": campoObj, "terminada": terminada,
        ]
        extra.forEach { row[$0] = $1 }
        return row
    }
}

struct Golpe: Codable, Hashable { var jugador: Int; var hoyo: Int; var golpes: Int }

/// Math.round de JavaScript (redondea .5 hacia arriba, también en negativos).
func jsRound(_ x: Double) -> Int { Int((x + 0.5).rounded(.down)) }

// MARK: - Juego en vivo (sincronizado con Supabase)

@MainActor
final class JuegoStore: ObservableObject {
    @Published var e: EstadoJuego?
    @Published var cargando = true
    @Published var aviso: String?
    @Published var error: String?
    /// Corregir una vuelta ya jugada: los cambios no se envían hasta pulsar «Guardar».
    var edicion = false
    @Published private(set) var cambiosSinGuardar = false
    private var originales: [[Int?]] = []

    let partida: Partida
    /// Partida de ejemplo para probar sin cuenta: no se guarda nada en Banderín (como #juego/demo en la web).
    let demo: Bool
    private let social: SocialStore
    private var pendientes: [String: Task<Void, Never>] = [:]
    private var ultimoJuego = Date.distantPast

    init(partida: Partida, social: SocialStore, demo: Bool = false) { self.partida = partida; self.social = social; self.demo = demo }

    static let partidaDemo = Partida(id: "demo", autor: "", campo: "Partida de ejemplo", provincia: nil, fecha: Fecha.hoy, hora: nil, tipo: "partida",
                                     torneo: nil, torneo_url: nil, plazas: 3, hcp_min: nil, hcp_max: nil, nota: nil, solo_amigos: false, cerrada: false, creado: nil, precio: nil)

    private static func juegoDemo() -> EstadoJuego {
        var e = EstadoJuego(nuevoCon: [JugadorJuego(n: "Juan", h: 12, p: 0), JugadorJuego(n: "Carlos", h: 5, p: 1),
                                       JugadorJuego(n: "Marta", h: 18, p: 0), JugadorJuego(n: "Luis", h: 24, p: 1)])
        e.modalidad = "mejorbola"; e.nuevo = false
        let g: [[Int]] = [[4, 6, 3, 5, 4, 4, 5, 4, 5, 4], [4, 5, 3, 4, 5, 3, 5, 4, 4, 4], [5, 6, 4, 5, 4, 3, 6, 5, 4, 5], [6, 7, 3, 5, 6, 4, 6, 6, 5, 5]]
        e.golpes = g.map { $0.map(Optional.some) + Array(repeating: nil, count: 8) }
        return e
    }

    func cargar() async {
        if demo { if e == nil { e = Self.juegoDemo() }; cargando = false; return }
        cargando = true; defer { cargando = false }
        do {
            let d = try await social.cuenta.api("rest/v1/social_juegos?select=*&partida=eq.\(partida.id)&limit=1")
            let j = (try JSONDecoder().decode([JSON].self, from: d)).first
            if let j {
                let gd = try await social.cuenta.api("rest/v1/social_golpes?select=jugador,hoyo,golpes&partida=eq.\(partida.id)")
                e = EstadoJuego(fila: j, golpes: (try? JSONDecoder().decode([Golpe].self, from: gd)) ?? [])
                originales = e?.golpes ?? []; cambiosSinGuardar = false
            } else {
                e = EstadoJuego(nuevoCon: await miembros())
            }
            error = nil
        } catch { self.error = "No se ha podido cargar el marcador. Inténtalo de nuevo en un momento." }
    }

    /// Quien organiza y los aceptados, con su hándicap de Social (como miembros() en la web).
    private func miembros() async -> [JugadorJuego] {
        var ids = [partida.autor]
        if let s = try? await social.solicitudes(de: partida) { ids += s.filter { $0.estado == "aceptada" }.map(\.jugador) }
        await social.cargarJugadores(Set(ids))
        return ids.prefix(4).enumerated().map { k, id in
            let j = id == social.miId ? (social.yo ?? social.jugadores[id]) : social.jugadores[id]
            let nombre = (j?.nombre ?? (k == 0 ? "Organiza" : "Jugador")).split(separator: " ").first.map(String.init) ?? "Jugador"
            return JugadorJuego(n: String(nombre.prefix(30)), h: j?.hcp.map { jsRound($0) } ?? 18, p: k % 2, u: id, i: j?.hcp, b: nil)
        }
    }

    /// Trae los golpes de los demás cada pocos segundos mientras la pantalla está abierta.
    func seguir() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled, !demo, !edicion, let actual = e, !actual.nuevo else { continue }
            if let gd = try? await social.cuenta.api("rest/v1/social_golpes?select=jugador,hoyo,golpes&partida=eq.\(partida.id)"),
               let filas = try? JSONDecoder().decode([Golpe].self, from: gd), var nuevo = e {
                var cambio = false
                for r in filas where r.jugador < nuevo.golpes.count && (1...18).contains(r.hoyo) && pendientes["\(r.jugador)-\(r.hoyo - 1)"] == nil {
                    if nuevo.golpes[r.jugador][r.hoyo - 1] != r.golpes { nuevo.golpes[r.jugador][r.hoyo - 1] = r.golpes; cambio = true }
                }
                if cambio { e = nuevo }
            }
            if Date().timeIntervalSince(ultimoJuego) > 20, let d = try? await social.cuenta.api("rest/v1/social_juegos?select=*&partida=eq.\(partida.id)&limit=1"),
               let j = (try? JSONDecoder().decode([JSON].self, from: d))?.first, let viejo = e {
                ultimoJuego = Date()
                var n = EstadoJuego(fila: j, golpes: [])
                n.golpes = n.jugadores.indices.map { $0 < viejo.golpes.count ? viejo.golpes[$0] : Array(repeating: nil, count: 18) }
                if n.modalidad != viejo.modalidad || n.jugadores != viejo.jugadores || n.par != viejo.par || n.si != viejo.si || n.juegan != viejo.juegan || n.terminada != viejo.terminada {
                    e = n
                }
            }
        }
    }

    func apuntar(_ i: Int, _ h: Int, _ v: Int) {
        guard e != nil else { return }
        let v = min(15, max(1, v))
        e!.golpes[i][h] = v
        if demo { return }
        if edicion { cambiosSinGuardar = e!.golpes != originales; return }
        let k = "\(i)-\(h)"
        pendientes[k]?.cancel()
        pendientes[k] = Task { [partida, social] in
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            do {
                _ = try await social.cuenta.api("rest/v1/social_golpes", metodo: "POST",
                                                cuerpo: ["partida": partida.id, "jugador": i, "hoyo": h + 1, "golpes": v],
                                                prefer: "resolution=merge-duplicates,return=minimal")
                // Vuelta terminada que se reabre desde el juego: el resultado se mantiene al día.
                if let x = self.e, x.terminada { _ = await self.guardar(extra: ["resultado": String(x.resultadoTexto().prefix(140))]) }
            } catch { self.aviso = "No se ha guardado un golpe. Revisa la conexión." }
            self.pendientes[k] = nil
        }
    }

    @discardableResult
    func guardar(extra: [String: Any] = [:]) async -> Bool {
        guard let actual = e else { return false }
        if demo { e?.nuevo = false; return true }
        do {
            _ = try await social.cuenta.api("rest/v1/social_juegos", metodo: "POST", cuerpo: actual.fila(partida: partida.id, extra: extra),
                                            prefer: "resolution=merge-duplicates,return=minimal")
            e?.nuevo = false
            return true
        } catch { aviso = SocialStore.mensaje(error); return false }
    }

    /// Termina (o reabre) el juego. Al terminar, quien organiza elige publicarla en el feed o dejarla solo para él.
    func terminar(publicar: Bool? = nil) async {
        guard var x = e else { return }
        x.terminada.toggle(); e = x
        if await guardar(extra: ["resultado": x.terminada ? String(x.resultadoTexto().prefix(140)) : NSNull()]) {
            if x.terminada, let publicar, !demo, partida.autor == social.miId {
                try? await social.cambiarVisibilidad(partida.id, publicar: publicar)
                aviso = publicar ? "Publicada: ya sale en el feed" : "Guardada solo para ti, en tu perfil"
            } else {
                aviso = x.terminada ? "Guardada en vuestros perfiles" : "Partida reabierta"
            }
        } else { e?.terminada.toggle() }
    }

    /// Guarda de una vez los golpes corregidos y el resultado recalculado.
    func guardarEdicion() async -> Bool {
        guard let x = e else { return false }
        var filas: [[String: Any]] = []
        for i in x.golpes.indices { for h in 0..<18 {
            let antes = i < originales.count ? originales[i][h] : nil
            if let v = x.golpes[i][h], v != antes { filas.append(["partida": partida.id, "jugador": i, "hoyo": h + 1, "golpes": v]) }
        } }
        do {
            if !filas.isEmpty {
                _ = try await social.cuenta.api("rest/v1/social_golpes", metodo: "POST", cuerpo: filas, prefer: "resolution=merge-duplicates,return=minimal")
            }
            if x.terminada { guard await guardar(extra: ["resultado": String(x.resultadoTexto().prefix(140))]) else { return false } }
            originales = x.golpes; cambiosSinGuardar = false
            return true
        } catch { aviso = "No se ha podido guardar. Revisa la conexión."; return false }
    }

    /// Enlace para seguir la partida sin cuenta (banderin.es/social/#directo/<código>).
    func enlaceDirecto() async -> URL? {
        if demo { aviso = "En una partida real podéis compartir un enlace para seguirla en directo."; return nil }
        if e?.publico == nil {
            let t = UUID().uuidString.lowercased()
            e?.publico = t
            if !(await guardar(extra: ["publico": t])) { e?.publico = nil; return nil }
        }
        return e?.publico.flatMap { URL(string: "https://banderin.es/social/#directo/\($0)") }
    }
}

// MARK: - Tarjetas de los campos

struct TarjetaCampo: Identifiable, Hashable {
    var id: String
    var club: String?
    var prov: String?
    var n: String
    var rec: String?
    var par: [Int]
    var si: [Int]?
    var src: String
    var barras: [BarraCampo]
    var clave = ""

    var titulo: String { n + (rec.map { " · \($0)" } ?? "") }
    var resumen: String {
        [prov, "\(par.count) hoyos", "par \(par.reduce(0, +))", si == nil ? "sin hándicap por hoyo" : nil].compactMap { $0 }.joined(separator: " · ")
    }
}

@MainActor
final class TarjetasStore: ObservableObject {
    static let compartido = TarjetasStore()
    @Published private(set) var campos: [TarjetaCampo] = []
    /// Tarjeta elegida antes de empezar (en «Jugar ahora»), por id de partida: el juego la carga sola.
    var elegida: [String: TarjetaCampo] = [:]
    private var cargada = false

    /// Mismo normalizador que nrm() en la web: sin tildes ni palabras de relleno.
    nonisolated static func normaliza(_ s: String) -> String {
        let vacias: Set<String> = ["real", "club", "de", "del", "la", "las", "el", "los", "golf", "campo", "y"]
        let base = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "es_ES")).lowercased()
        let limpio = String(base.map { $0.isLetter || $0.isNumber ? $0 : " " })
        return limpio.split(separator: " ").map(String.init).filter { !vacias.contains($0) }.joined(separator: " ")
    }

    func cargar(cuenta: CuentaStore) async {
        guard !cargada else { return }
        var L: [TarjetaCampo] = []
        if let (d, _) = try? await URLSession.shared.data(from: URL(string: "https://banderin.es/data/tarjetas.json")!),
           let j = try? JSONDecoder().decode(JSON.self, from: d) {
            L = (j["campos"]?.array ?? []).compactMap { x in
                guard let id = x["id"]?.string, let par = x["par"]?.array?.compactMap({ $0.number.map(Int.init) }), !par.isEmpty else { return nil }
                let barras: [BarraCampo] = (x["barras"]?.array ?? []).compactMap { b in
                    guard let nom = b["b"]?.string else { return nil }
                    return BarraCampo(nombre: nom, slope: b["sl"]?.number, vc: b["vc"]?.number, par: b["par"]?.number.map(Int.init), metros: b["m"]?.number.map(Int.init))
                }
                return TarjetaCampo(id: id, club: x["club"]?.string, prov: x["prov"]?.string, n: x["n"]?.string ?? id, rec: x["rec"]?.string,
                                    par: par, si: x["si"]?.array?.compactMap { $0.number.map(Int.init) }, src: x["src"]?.string ?? "osm", barras: barras)
            }
        }
        // Tarjetas confirmadas por jugadores (dos iguales o aprobada por Banderín)
        if let d = try? await cuenta.publico("rest/v1/rpc/social_tarjetas_validadas", metodo: "POST", cuerpo: [String: String]()),
           let v = try? JSONDecoder().decode([JSON].self, from: d) {
            for x in v {
                guard let id = x["campo"]?.string, let par = x["par"]?.array?.compactMap({ $0.number.map(Int.init) }) else { continue }
                let si = x["si"]?.array?.compactMap { $0.number.map(Int.init) }
                let src = (x["aprobada"].map { if case .bool(let b) = $0 { return b }; return false } ?? false) ? "banderin" : "jugadores"
                if let k = L.firstIndex(where: { $0.id == id }) { L[k].par = par; L[k].si = si; L[k].src = src }
                else { L.append(TarjetaCampo(id: id, club: x["club"]?.string, prov: nil, n: x["club"]?.string ?? id, rec: x["rec"]?.string, par: par, si: si, src: src, barras: [])) }
            }
        }
        for k in L.indices { L[k].clave = Self.normaliza([L[k].n, L[k].club ?? "", L[k].rec ?? "", L[k].prov ?? ""].joined(separator: " ")) }
        campos = L
        cargada = !L.isEmpty
    }

    func buscar(_ q: String, limite: Int = 6) -> [TarjetaCampo] {
        let w = Self.normaliza(q).split(separator: " ").map(String.init)
        guard !w.isEmpty else { return [] }
        return Array(campos.filter { c in w.allSatisfy { c.clave.contains($0) } }
            .sorted { ($0.si != nil ? 0 : 1, $0.n) < ($1.si != nil ? 0 : 1, $1.n) }.prefix(limite))
    }

    /// Para una partida nueva: la tarjeta del campo si el nombre coincide con un solo club (autoT() en la web).
    func automatica(para campo: String) -> [TarjetaCampo] {
        let k = Self.normaliza(campo); guard !k.isEmpty else { return [] }
        var c = campos.filter { Self.normaliza($0.club ?? "") == k || Self.normaliza($0.n) == k }
        if c.isEmpty { c = buscar(campo, limite: 3) }
        return Set(c.map { $0.club ?? $0.n }).count == 1 ? c : []
    }

    static let fuentes = ["cdg": "Tarjeta de CamposDeGolf.es", "club": "Tarjeta de fuentes públicas, revisada por Banderín", "osm": "Tarjeta de OpenStreetMap",
                          "jugadores": "Tarjeta comprobada por jugadores de Banderín", "banderin": "Tarjeta revisada por Banderín", "ajustada": "Tarjeta ajustada a mano"]
}

extension EstadoJuego {
    /// Carga una tarjeta en la partida (aplicaT() en la web). Con 9 hoyos se juegan dos vueltas.
    mutating func aplicar(_ x: TarjetaCampo) {
        if x.par.count == 18 { par = x.par; if let s = x.si, s.count == 18 { si = s } }
        else if x.par.count == 9 {
            par = x.par + x.par
            if let s = x.si, s.count == 9 {
                si = s.allSatisfy { $0 <= 9 } ? s.map { $0 * 2 - 1 } + s.map { $0 * 2 } : s + s.map { $0 % 2 == 1 ? $0 + 1 : $0 - 1 }
            }
        }
        let barras = x.barras.isEmpty ? nil : Array(x.barras.prefix(8))
        campo = CampoJuego(id: x.id, nombre: String(x.titulo.prefix(90)), src: x.src, h9: x.par.count == 9, sinSI: x.si == nil, barras: barras)
        for k in jugadores.indices {
            if let B = barras, let b = jugadores[k].b, !B.contains(where: { $0.nombre == b }) { jugadores[k].b = nil }
            if let c = hcpCampo(jugadores[k]) { jugadores[k].h = c }
        }
    }

    /// Fila para proponer la tarjeta (social_tarjetas).
    func propuesta(club: String) -> [String: Any]? {
        guard Set(si).count == 18, si.allSatisfy({ (1...18).contains($0) }) else { return nil }
        let c = campo, id = c?.id ?? "club:" + TarjetasStore.normaliza(club)
        var p = par, s = si
        if c?.h9 == true {
            let s9 = Array(si.prefix(9)).map { Int((Double($0) / 2).rounded(.up)) }
            if Set(s9).count == 9 { p = Array(par.prefix(9)); s = s9 }
        }
        return ["campo": String(id.prefix(80)), "club": String(club.prefix(120)), "rec": NSNull(), "par": p, "si": s]
    }
}

extension BarraCampo {
    /// Color de las barras (como bCol() en la web).
    var color: Color {
        let mapa: [(String, UInt32)] = [("negras", 0x1d1d1b), ("blancas", 0xf4f1e8), ("amarillas", 0xe6c229), ("azules", 0x2f5e8c), ("rojas", 0xb3412e), ("naranjas", 0xe07b39), ("verdes", 0x1f6b45)]
        let n = nombre.lowercased()
        return Color(hex: mapa.first { n.hasPrefix($0.0) }?.1 ?? 0x8a958e)
    }
}
