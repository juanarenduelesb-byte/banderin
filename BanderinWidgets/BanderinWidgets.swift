import WidgetKit
import SwiftUI

// Colores de la marca (los mismos que la app y la web).
enum CW {
    static let fondo = Color(red: 0x16 / 255, green: 0x3D / 255, blue: 0x2B / 255)
    static let crema = Color(red: 0xFA / 255, green: 0xF7 / 255, blue: 0xEE / 255)
    static let tinta = Color(red: 0x13 / 255, green: 0x20 / 255, blue: 0x1A / 255)
    static let apagado = Color(red: 0x5C / 255, green: 0x66 / 255, blue: 0x60 / 255)
    static let acento = Color(red: 0x1F / 255, green: 0x6B / 255, blue: 0x45 / 255)
    static let oro = Color(red: 0xC9 / 255, green: 0xA9 / 255, blue: 0x6B / 255)
    static let green = Color(red: 0xA9 / 255, green: 0xD5 / 255, blue: 0xB4 / 255)
}

// MARK: - Datos

struct Entrada: TimelineEntry {
    let date: Date
    let datos: Instantanea?

    /// Partidas que aún no han empezado (o empezaron hace menos de 5 horas).
    var proximas: [Instantanea.Partida] {
        (datos?.partidas ?? []).filter { p in
            guard let d = FechaWidget.fecha(p.fecha) else { return false }
            let inicio = Calendar.current.date(byAdding: .minute, value: Self.minutos(p.hora), to: d) ?? d
            return inicio.addingTimeInterval(5 * 3600) > date
        }
    }
    var favoritos: [Instantanea.Torneo] {
        (datos?.favoritos ?? []).filter { (FechaWidget.dias(hasta: $0.fecha, desde: date) ?? -1) >= 0 }
    }
    static func minutos(_ h: String?) -> Int {
        let p = (h ?? "09:00").split(separator: ":").compactMap { Int($0) }
        return (p.first ?? 9) * 60 + (p.count > 1 ? p[1] : 0)
    }

    static let ejemplo = Entrada(date: Date(), datos: Instantanea(
        partidas: [.init(id: "x", titulo: "Real Club de Golf El Prat", campo: "Real Club de Golf El Prat",
                         fecha: ISO8601DateFormatter().string(from: Date().addingTimeInterval(2 * 86400)).prefix(10).description,
                         hora: "09:30", plazas: 3, dentro: 2, mia: true)],
        favoritos: [.init(id: "t1", nombre: "Copa de Navidad", club: "Golf Santander", fecha: ISO8601DateFormatter().string(from: Date().addingTimeInterval(5 * 86400)).prefix(10).description, cierra: ISO8601DateFormatter().string(from: Date().addingTimeInterval(86400)).prefix(10).description, url: nil),
                    .init(id: "t2", nombre: "Torneo Social de Invierno", club: "Club de Campo Villa de Madrid", fecha: ISO8601DateFormatter().string(from: Date().addingTimeInterval(9 * 86400)).prefix(10).description, cierra: nil, url: nil)],
        actualizado: Date()))
}

struct Proveedor: TimelineProvider {
    func placeholder(in context: Context) -> Entrada { .ejemplo }
    func getSnapshot(in context: Context, completion: @escaping (Entrada) -> Void) {
        completion(context.isPreview ? .ejemplo : Entrada(date: Date(), datos: Instantanea.leer()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entrada>) -> Void) {
        let datos = Instantanea.leer(), ahora = Date()
        // Una entrada ahora y otra cada medianoche de la próxima semana (cambian «hoy», «mañana» y la cuenta atrás).
        var fechas = [ahora]
        let cal = Calendar.current
        for d in 1...7 { if let f = cal.date(byAdding: .day, value: d, to: cal.startOfDay(for: ahora)) { fechas.append(f) } }
        completion(Timeline(entries: fechas.map { Entrada(date: $0, datos: datos) }, policy: .after(cal.date(byAdding: .hour, value: 6, to: ahora)!)))
    }
}

// MARK: - Piezas

private struct WAntetitulo: View {
    let texto: String
    var color: Color = CW.oro
    var body: some View { Text(texto.uppercased()).font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundStyle(color) }
}

private struct WSello: View {
    let fecha: String
    var body: some View {
        VStack(spacing: 0) {
            Text(FechaWidget.diaSemana(fecha)).font(.system(size: 10, weight: .bold)).foregroundStyle(CW.apagado)
            Text(FechaWidget.numero(fecha)).font(.system(size: 24, weight: .regular, design: .serif)).foregroundStyle(CW.tinta)
            Text(FechaWidget.mes(fecha)).font(.system(size: 10, weight: .semibold)).foregroundStyle(CW.apagado)
        }
        .frame(width: 48, height: 58)
        .background(CW.crema, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct WPlazas: View {
    let dentro: Int, total: Int
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<max(total + 1, 1), id: \.self) { i in
                Circle().fill(i < dentro + 1 ? CW.green : CW.crema.opacity(0.25)).frame(width: 7, height: 7)
            }
            Text(dentro >= total ? "Completa" : "\(total - dentro) libre\(total - dentro == 1 ? "" : "s")")
                .font(.system(size: 11, weight: .semibold)).foregroundStyle(CW.crema.opacity(0.8))
        }
    }
}

private struct WBandera: View {
    var body: some View {
        Image(systemName: "flag.fill").font(.system(size: 11, weight: .bold)).foregroundStyle(CW.green)
    }
}

// MARK: - Widget «Tu próxima partida»

struct VistaProxima: View {
    @Environment(\.widgetFamily) private var familiaReal
    let e: Entrada
    /// Solo para las capturas de prueba desde la app (allí no hay familia de widget).
    var forzada: WidgetFamily? = nil
    private var familia: WidgetFamily { forzada ?? familiaReal }

    var body: some View {
        switch familia {
        case .accessoryInline: inline
        case .accessoryCircular: circular
        case .accessoryRectangular: rectangular
        case .systemMedium: mediano
        default: pequeno
        }
    }

    @ViewBuilder private var pequeno: some View {
        if let p = e.proximas.first {
            VStack(alignment: .leading, spacing: 6) {
                HStack { WAntetitulo(texto: p.mia ? "Tu partida" : "Juegas"); Spacer(); WBandera() }
                Text(FechaWidget.corta(p.fecha, hoy: e.date) + (p.hora.map { " · \($0)" } ?? ""))
                    .font(.system(size: 22, weight: .regular, design: .serif)).foregroundStyle(CW.crema).minimumScaleFactor(0.7).lineLimit(1)
                Text(p.titulo).font(.system(size: 13, weight: .semibold)).foregroundStyle(CW.crema.opacity(0.9)).lineLimit(2)
                Spacer(minLength: 0)
                WPlazas(dentro: p.dentro, total: p.plazas)
            }
            .widgetURL(Instantanea.enlace(partida: p.id))
        } else if let t = e.favoritos.first {
            VStack(alignment: .leading, spacing: 6) {
                HStack { WAntetitulo(texto: "Favorito"); Spacer(); WBandera() }
                Text(FechaWidget.corta(t.fecha, hoy: e.date)).font(.system(size: 22, design: .serif)).foregroundStyle(CW.crema)
                Text(t.nombre).font(.system(size: 13, weight: .semibold)).foregroundStyle(CW.crema.opacity(0.9)).lineLimit(3)
                Spacer(minLength: 0)
                Text(t.club).font(.system(size: 11)).foregroundStyle(CW.crema.opacity(0.7)).lineLimit(1)
            }
            .widgetURL(Instantanea.enlace(torneo: t.url))
        } else { vacio }
    }

    private var vacio: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack { WAntetitulo(texto: "Banderín"); Spacer(); WBandera() }
            Spacer(minLength: 0)
            Text("¿Juegas este finde?").font(.system(size: 19, design: .serif)).foregroundStyle(CW.crema)
            Text(e.datos == nil ? "Abre Banderín para ver aquí tus partidas." : "Publica una partida o guarda un torneo.")
                .font(.system(size: 12)).foregroundStyle(CW.crema.opacity(0.75))
        }
        .widgetURL(URL(string: "banderin://crear"))
    }

    private var mediano: some View {
        HStack(alignment: .top, spacing: 14) {
            pequeno.frame(maxWidth: .infinity, alignment: .leading)
            Rectangle().fill(CW.crema.opacity(0.15)).frame(width: 1)
            VStack(alignment: .leading, spacing: 7) {
                WAntetitulo(texto: "Tus favoritos")
                let lista = e.favoritos.prefix(3)
                if lista.isEmpty {
                    Text("Guarda torneos con la ★ y saldrán aquí.").font(.system(size: 12)).foregroundStyle(CW.crema.opacity(0.75))
                }
                ForEach(Array(lista)) { t in
                    Link(destination: Instantanea.enlace(torneo: t.url)) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(t.nombre).font(.system(size: 12, weight: .semibold)).foregroundStyle(CW.crema).lineLimit(1)
                            Text(estado(t)).font(.system(size: 11)).foregroundStyle(cierraPronto(t) ? CW.oro : CW.crema.opacity(0.7)).lineLimit(1)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func cierraPronto(_ t: Instantanea.Torneo) -> Bool {
        guard let c = t.cierra, let d = FechaWidget.dias(hasta: c, desde: e.date) else { return false }
        return d >= 0 && d <= 3
    }
    private func estado(_ t: Instantanea.Torneo) -> String {
        if cierraPronto(t), let c = t.cierra { return "Cierra " + FechaWidget.corta(c, hoy: e.date).lowercased() }
        return FechaWidget.corta(t.fecha, hoy: e.date) + " · " + t.club
    }

    // Pantalla de bloqueo
    @ViewBuilder private var inline: some View {
        if let p = e.proximas.first {
            Label(FechaWidget.corta(p.fecha, hoy: e.date) + (p.hora.map { " \($0)" } ?? "") + " · " + p.campo, systemImage: "figure.golf")
        } else { Label("Sin partidas a la vista", systemImage: "flag") }
    }
    @ViewBuilder private var circular: some View {
        if let p = e.proximas.first, let d = FechaWidget.dias(hasta: p.fecha, desde: e.date) {
            VStack(spacing: -2) {
                Image(systemName: "figure.golf").font(.system(size: 12))
                Text(d == 0 ? "HOY" : "\(d)").font(.system(size: d == 0 ? 15 : 22, weight: .bold, design: .rounded))
                if d > 0 { Text(d == 1 ? "día" : "días").font(.system(size: 9)) }
            }
            .widgetURL(Instantanea.enlace(partida: p.id))
        } else {
            Image(systemName: "flag.fill").font(.system(size: 20))
        }
    }
    @ViewBuilder private var rectangular: some View {
        if let p = e.proximas.first {
            VStack(alignment: .leading, spacing: 1) {
                Label(FechaWidget.corta(p.fecha, hoy: e.date) + (p.hora.map { " · \($0)" } ?? ""), systemImage: "figure.golf")
                    .font(.system(size: 14, weight: .semibold))
                Text(p.titulo).font(.system(size: 13)).lineLimit(1)
                Text(p.dentro >= p.plazas ? "Completa" : "\(p.plazas - p.dentro) plaza\(p.plazas - p.dentro == 1 ? "" : "s") libre\(p.plazas - p.dentro == 1 ? "" : "s")")
                    .font(.system(size: 12)).foregroundStyle(.secondary)
            }
            .widgetURL(Instantanea.enlace(partida: p.id))
        } else if let t = e.favoritos.first {
            VStack(alignment: .leading, spacing: 1) {
                Label(FechaWidget.corta(t.fecha, hoy: e.date), systemImage: "star.fill").font(.system(size: 14, weight: .semibold))
                Text(t.nombre).font(.system(size: 13)).lineLimit(2)
            }
        } else {
            Label("Banderín", systemImage: "flag.fill").font(.system(size: 14, weight: .semibold))
        }
    }
}

struct ProximaPartida: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "proxima", provider: Proveedor()) { e in
            VistaProxima(e: e).containerBackground(for: .widget) { CW.fondo }
        }
        .configurationDisplayName("Tu próxima partida")
        .description("Cuándo y dónde juegas, cuántas plazas quedan y tus torneos favoritos.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

// MARK: - Widget «Agenda de torneos»

struct VistaAgenda: View {
    @Environment(\.widgetFamily) private var familiaReal
    let e: Entrada
    var forzada: WidgetFamily? = nil
    private var familia: WidgetFamily { forzada ?? familiaReal }
    var body: some View {
        let n = familia == .systemLarge ? 5 : 2
        let lista = Array(e.favoritos.prefix(n))
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                WAntetitulo(texto: "Tus torneos")
                Spacer()
                Text("banderín").font(.system(size: 13, weight: .bold)).foregroundStyle(CW.crema)
            }
            if lista.isEmpty {
                Spacer()
                Text("Guarda torneos con la ★ y tendrás aquí cuándo juegas y cuándo cierra la inscripción.")
                    .font(.system(size: 13)).foregroundStyle(CW.crema.opacity(0.8))
                Spacer()
            }
            ForEach(lista) { t in
                Link(destination: Instantanea.enlace(torneo: t.url)) {
                    HStack(spacing: 10) {
                        WSello(fecha: t.fecha)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.nombre).font(.system(size: 14, weight: .semibold)).foregroundStyle(CW.crema).lineLimit(2).multilineTextAlignment(.leading)
                            Text(t.club).font(.system(size: 12)).foregroundStyle(CW.crema.opacity(0.7)).lineLimit(1)
                            if let c = t.cierra, let d = FechaWidget.dias(hasta: c, desde: e.date), d >= 0, d <= 5 {
                                Text(d == 0 ? "Cierra hoy la inscripción" : d == 1 ? "Cierra mañana la inscripción" : "Cierra en \(d) días")
                                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(CW.oro)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
            if !lista.isEmpty { Spacer(minLength: 0) }
        }
    }
}

struct AgendaTorneos: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "agenda", provider: Proveedor()) { e in
            VistaAgenda(e: e).containerBackground(for: .widget) { CW.fondo }
        }
        .configurationDisplayName("Agenda de torneos")
        .description("Tus torneos favoritos y los que cierran pronto la inscripción.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

