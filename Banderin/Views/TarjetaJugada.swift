import SwiftUI

/// Datos de una partida jugada tal como los da la base de datos (social_tarjeta o el «marcador» del feed).
struct DatosTarjeta: Decodable, Hashable {
    var juego: JSON
    var golpes: [Golpe]
    var resultado: String?

    var estado: EstadoJuego { EstadoJuego(fila: juego, golpes: golpes) }
}

/// La publicación de una partida jugada: cabecera con el resultado, y la tarjeta de los 18 hoyos
/// como las de papel (birdie en círculo, bogey en cuadrado), con ida, vuelta y total.
struct TarjetaJugada: View {
    let datos: DatosTarjeta
    let campo: String
    let fecha: String

    var body: some View {
        let e = datos.estado, c = e.calcular()
        VStack(alignment: .leading, spacing: 14) {
            cabecera(e, c)
            hoja(e, desde: 0)
            hoja(e, desde: 9)
            if e.n > 1 { clasificacion(c) }
        }
    }

    // MARK: Cabecera

    @ViewBuilder private func cabecera(_ e: EstadoJuego, _ c: EstadoJuego.Marcador) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Antetitulo(texto: e.fmt.nombre)
                Spacer()
                Text(Fecha.corta(fecha)).font(Tema.sans(12)).foregroundStyle(Tema.apagado)
            }
            Text(e.campo?.nombre.ifEmpty(campo) ?? campo).font(Tema.sans(15, .semibold)).foregroundStyle(Tema.tinta).lineLimit(2)
            if e.fmt.id == "solo" {
                let jug = (0..<18).filter { e.g(0, $0) != nil }
                let pts = jug.reduce(0) { $0 + (e.puntos(0, $1) ?? 0) }
                let bruto = jug.reduce(0) { $0 + (e.g(0, $1) ?? 0) }
                let netoPar = jug.reduce(0) { acc, h in acc + ((e.neto(0, h) ?? e.par[h]) - e.par[h]) }
                HStack(alignment: .firstTextBaseline, spacing: 18) {
                    cifra("\(pts)", "puntos Stableford", grande: true)
                    cifra(netoPar > 0 ? "+\(netoPar)" : netoPar == 0 ? "Par" : "−\(abs(netoPar))", "Medal neto")
                    cifra("\(bruto)", "golpes")
                }
                .padding(.top, 4)
            } else {
                Text(c.linea).font(Tema.serif(24)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func cifra(_ v: String, _ t: String, grande: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(v).font(Tema.serif(grande ? 40 : 28)).foregroundStyle(grande ? Tema.acento : Tema.tinta)
            Text(t).font(Tema.sans(11, .semibold)).foregroundStyle(Tema.apagado)
        }
    }

    // MARK: Hoja de 9 hoyos

    private func hoja(_ e: EstadoJuego, desde: Int) -> some View {
        let H = Array(desde..<(desde + 9))
        let solo = e.fmt.id == "solo" || e.fmt.id == "stableford"
        return Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            GridRow {
                celdaTitulo("Hoyo")
                ForEach(H, id: \.self) { h in Text("\(h + 1)").font(.system(size: 11, weight: .bold)).foregroundStyle(Tema.crema).frame(maxWidth: .infinity, minHeight: 22) }
                Text(desde == 0 ? "Ida" : "Vta").font(.system(size: 10, weight: .bold)).foregroundStyle(Tema.crema).frame(width: 34, height: 22)
            }
            .background(Tema.fondo)
            GridRow {
                celdaTitulo("Par", color: Tema.apagado)
                ForEach(H, id: \.self) { h in Text("\(e.par[h])").font(.system(size: 12, weight: .semibold)).foregroundStyle(Tema.apagado).frame(maxWidth: .infinity, minHeight: 22) }
                Text("\(H.reduce(0) { $0 + e.par[$1] })").font(.system(size: 12, weight: .bold)).foregroundStyle(Tema.apagado).frame(width: 34)
            }
            .background(Tema.tinte)
            ForEach(0..<e.n, id: \.self) { i in
                GridRow {
                    celdaTitulo(e.n == 1 ? "Golpes" : String(e.jugadores[i].n.prefix(6)), color: e.n == 1 ? Tema.tinta : EstadoJuego.colores[i % 4])
                    ForEach(H, id: \.self) { h in golpe(e.g(i, h), par: e.par[h]) }
                    Text(total(e, i, H)).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundStyle(Tema.tinta).frame(width: 34)
                }
                .frame(minHeight: 30)
                if solo && e.n == 1 {
                    GridRow {
                        celdaTitulo("Puntos", color: Tema.acento)
                        ForEach(H, id: \.self) { h in
                            Text(e.puntos(i, h).map(String.init) ?? "").font(.system(size: 12, weight: .semibold)).foregroundStyle(Tema.acento).frame(maxWidth: .infinity, minHeight: 22)
                        }
                        Text("\(H.reduce(0) { $0 + (e.puntos(i, $1) ?? 0) })").font(.system(size: 12, weight: .bold)).foregroundStyle(Tema.acento).frame(width: 34)
                    }
                    .background(Tema.acento.opacity(0.06))
                }
            }
        }
        .background(Tema.crema)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Tema.linea))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((desde == 0 ? "Ida: " : "Vuelta: ") + (0..<e.n).map { i in "\(e.jugadores[i].n) \(total(e, i, H)) golpes" }.joined(separator: ", "))
    }

    private func celdaTitulo(_ t: String, color: Color = Tema.crema) -> some View {
        Text(t).font(.system(size: 10, weight: .bold)).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: 46, alignment: .leading).padding(.leading, 6)
    }

    private func total(_ e: EstadoJuego, _ i: Int, _ H: [Int]) -> String {
        let v = H.compactMap { e.g(i, $0) }
        return v.isEmpty ? "–" : "\(v.reduce(0, +))"
    }

    /// Golpes de un hoyo con el código de las tarjetas: eagle doble círculo, birdie círculo, bogey cuadrado, doble bogey doble cuadrado.
    @ViewBuilder private func golpe(_ g: Int?, par: Int) -> some View {
        if let g {
            let d = g - par
            Text("\(g)").font(.system(size: 14, weight: d < 0 ? .bold : .regular, design: .rounded))
                .foregroundStyle(d < 0 ? Tema.acento : d >= 2 ? Tema.critico : Tema.tinta)
                .frame(width: 22, height: 22)
                .background {
                    if d <= -2 { Circle().strokeBorder(Tema.acento, lineWidth: 1.2).padding(-3); Circle().strokeBorder(Tema.acento, lineWidth: 1.2) }
                    else if d == -1 { Circle().strokeBorder(Tema.acento, lineWidth: 1.4) }
                    else if d == 1 { RoundedRectangle(cornerRadius: 3).strokeBorder(Tema.apagado.opacity(0.7), lineWidth: 1.2) }
                    else if d >= 2 { RoundedRectangle(cornerRadius: 3).strokeBorder(Tema.critico.opacity(0.7), lineWidth: 1.2).padding(-3); RoundedRectangle(cornerRadius: 3).strokeBorder(Tema.critico.opacity(0.7), lineWidth: 1.2) }
                }
                .frame(maxWidth: .infinity, minHeight: 30)
        } else {
            Text("·").foregroundStyle(Tema.linea).frame(maxWidth: .infinity, minHeight: 30)
        }
    }

    // MARK: Clasificación (2 o más jugadores)

    private func clasificacion(_ c: EstadoJuego.Marcador) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(c.filas.enumerated()), id: \.offset) { i, f in
                HStack(spacing: 10) {
                    Circle().fill(f.color).frame(width: 10, height: 10)
                    Text(f.nombre).font(Tema.sans(15, i == 0 ? .semibold : .regular)).foregroundStyle(Tema.tinta)
                    Spacer()
                    Text(f.texto).font(Tema.serif(20)).foregroundStyle(i == 0 ? Tema.acento : Tema.tinta)
                }
                .padding(.vertical, 8)
                if i < c.filas.count - 1 { Rectangle().fill(Tema.linea).frame(height: 0.5) }
            }
        }
        .padding(.horizontal, 12)
        .background(Tema.tinte.opacity(0.6), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Leyenda pequeña de los símbolos de la tarjeta.
struct LeyendaTarjeta: View {
    var body: some View {
        HStack(spacing: 12) {
            simbolo(Circle().strokeBorder(Tema.acento, lineWidth: 1.4), "Birdie")
            simbolo(RoundedRectangle(cornerRadius: 3).strokeBorder(Tema.apagado.opacity(0.7), lineWidth: 1.2), "Bogey")
            simbolo(RoundedRectangle(cornerRadius: 3).strokeBorder(Tema.critico.opacity(0.7), lineWidth: 1.2), "Doble o más")
        }
        .font(Tema.sans(11)).foregroundStyle(Tema.apagado)
        .accessibilityHidden(true)
    }
    private func simbolo<S: View>(_ s: S, _ t: String) -> some View {
        HStack(spacing: 4) { s.frame(width: 12, height: 12); Text(t) }
    }
}
