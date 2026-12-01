import SwiftUI
import MapKit
import EventKit
import EventKitUI

struct DetalleTorneoView: View {
    /// Mismo texto que la web: en Golf Directo siempre se nombra golfdirecto.com.
    private func textoBoton(_ e: EstadoInscripcion) -> String {
        let pasado: Bool = { if case .finalizado = e { return true }; return e.esCerrada }()
        if torneo.esGolfDirecto { return pasado ? "Ver en golfdirecto.com" : "Inscribirme en golfdirecto.com" }
        if pasado { return "Ver torneo" }
        return torneo.direct == false ? "Web del organizador" : "Inscribirme en \(torneo.src ?? "la web")"
    }

    /// Como eur() en la web: «Gratis» si es 0 y decimales solo cuando los hay.
    static func euros(_ p: Double) -> String {
        p == 0 ? "Gratis" : p.formatted(.number.precision(.fractionLength(p.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2)).locale(Locale(identifier: "es_ES"))) + " €"
    }

    @EnvironmentObject var perfil: PerfilStore
    @EnvironmentObject var nav: Navegacion
    @EnvironmentObject var avisos: AvisosStore
    @Environment(\.openURL) private var abrir
    let torneo: Torneo
    @State private var calendario = false

    var body: some View {
        let est = torneo.estado()
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Tarjeta principal, como las de «Este fin de semana» en la web
                VStack(alignment: .leading, spacing: 0) {
                    ZStack(alignment: .topLeading) {
                        GreenDibujo(semilla: torneo.id).frame(height: 150).clipped()
                        SelloFecha(fecha: torneo.s).padding(16)
                    }
                    Rectangle().fill(Tema.linea).frame(height: 0.5)
                    VStack(alignment: .leading, spacing: 10) {
                        Text(est.largo).font(Tema.sans(16, .semibold)).foregroundStyle(est.estaAbierta ? Tema.acento : (est.esCerrada ? Tema.critico : Tema.apagado))
                        Text(torneo.n).font(Tema.serif(28)).foregroundStyle(Tema.tinta).fixedSize(horizontal: false, vertical: true)
                        Text(fechas).font(Tema.sans(15)).foregroundStyle(Tema.apagado)
                        if torneo.esGolfDirecto {
                            HStack(spacing: 4) {
                                Text("Fuente:").font(Tema.sans(14, .semibold)).foregroundStyle(Tema.tinta)
                                Link("golfdirecto.com", destination: URL(string: "https://www.golfdirecto.com/")!)
                                    .font(Tema.sans(14, .semibold)).underline().foregroundStyle(Tema.tinta)
                            }
                        }
                        if let aviso = torneo.aviso { Etiqueta(texto: aviso, color: Tema.critico) }
                        HStack {
                            Text(torneo.provincia).font(Tema.sans(15)).foregroundStyle(Tema.tinta)
                            Spacer()
                            if let p = torneo.precioVisible { Text(Self.euros(p)).font(Tema.sans(17, .bold)).foregroundStyle(Tema.tinta) }
                        }
                        .padding(.top, 6)
                    }
                    .padding(20)
                }
                .tarjetaCrema()

                if let link = torneo.link {
                    Button { abrir(link) } label: {
                        HStack {
                            Text(textoBoton(est))
                            Image(systemName: "arrow.up.right")
                        }
                        .font(Tema.sans(16, .semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .foregroundStyle(Tema.tinta)
                        .background(Tema.arena, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }

                HStack(spacing: 10) {
                    BotonContorno(titulo: perfil.estaGuardado(torneo) ? "Guardado" : "Guardar",
                                  icono: perfil.estaGuardado(torneo) ? "star.fill" : "star") {
                        perfil.alternarGuardado(torneo)
                        // El mejor momento para pedir permiso: cuando hay algo de lo que avisar.
                        if perfil.estaGuardado(torneo) && avisos.permiso == .notDetermined { Task { await avisos.pedirPermiso() } }
                    }
                    BotonContorno(titulo: "Calendario", icono: "calendar.badge.plus") { calendario = true }
                }
                if torneo.fin >= Fecha.hoy {
                    BotonContorno(titulo: "Buscar compañeros para este torneo", icono: "person.2") { nav.crearPartida(torneo: torneo) }
                }

                Bloque(titulo: "Dónde") {
                    Dato("Club", torneo.nombreClub)
                    if let c = torneo.city { Dato("Localidad", c) }
                    Dato("Provincia", torneo.provincia)
                    if let coord = torneo.coordenada {
                        Map(initialPosition: .region(MKCoordinateRegion(center: coord, latitudinalMeters: 6000, longitudinalMeters: 6000))) {
                            Marker(torneo.nombreClub, systemImage: "flag.fill", coordinate: coord).tint(Tema.acento)
                        }
                        .frame(height: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .allowsHitTesting(false)
                        .padding(.vertical, 8)
                        Button("Cómo llegar") {
                            let item = MKMapItem(placemark: MKPlacemark(coordinate: coord))
                            item.name = torneo.nombreClub
                            item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
                        }
                        .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.acento)
                    }
                }

                Bloque(titulo: "El torneo") {
                    if let v = torneo.cat { Dato("Categoría", v) }
                    if let v = torneo.mod { Dato("Modalidad", v) }
                    if let v = torneo.form { Dato("Formato", v) }
                    if let v = torneo.sex { Dato("Participación", v) }
                    if let v = torneo.campo { Dato("Campo", v) }
                    if let v = torneo.org { Dato("Organiza", v) }
                    if let v = torneo.plazas { Dato("Plazas", "\(v)") }
                    if torneo.cond?.priv == true { Dato("Condición", "Solo socios") }
                    if let h = torneo.cond?.hcp { Dato("Hándicap máximo", PerfilStore.formatoHcp(h)) }
                    if let e = torneo.cond?.edadMax { Dato("Edad máxima", "\(e) años") }
                    if let e = torneo.cond?.edadMin { Dato("Edad mínima", "\(e) años") }
                    if let f = torneo.cond?.fed { Dato("Solo federados de", f) }
                    if let f = perfil.encaja(torneo) {
                        Dato("Tu perfil", f.ok ? "Encaja con lo publicado" : "No encaja: " + f.motivos.joined(separator: ", "))
                    }
                    if !torneo.esGolfDirecto, let v = torneo.priceNote { Nota(v) }
                    if let v = torneo.insNote { Nota(v) }
                }

                if let club = torneo.club {
                    Button {
                        perfil.alternarClub(club)
                    } label: {
                        Label(perfil.sigueClub(club) ? "Sigues este club" : "Seguir este club",
                              systemImage: perfil.sigueClub(club) ? "checkmark" : "plus")
                            .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .overlay(Capsule().strokeBorder(Tema.crema.opacity(0.35)))
                    }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.selection, trigger: perfil.sigueClub(club))
                }

                Text("Fuente: \(torneo.via ?? torneo.src ?? "—")" + (torneo.ok.map { " · comprobado el \(Fecha.corta($0))" } ?? "") +
                     ". Confirma siempre los datos en la web del organizador.")
                    .font(Tema.sans(12)).foregroundStyle(Tema.crema.opacity(0.6))
                    .padding(.horizontal, 4)
            }
            .padding(16)
        }
        .fondoWeb()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let link = torneo.link {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: link, subject: Text(torneo.n)) { Image(systemName: "square.and.arrow.up").foregroundStyle(Tema.crema) }
                }
            }
        }
        .sheet(isPresented: $calendario) { EventoCalendario(torneo: torneo).ignoresSafeArea() }
    }

    private var fechas: String {
        guard let d = Fecha.fecha(torneo.s) else { return torneo.s }
        let f = d.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "es_ES")))
        let base = f.prefix(1).uppercased() + f.dropFirst()
        if torneo.fin != torneo.s { return "\(base) – \(Fecha.corta(torneo.fin))" }
        return base
    }
}

extension EstadoInscripcion {
    var esCerrada: Bool { if case .cerrada = self { return true }; return false }
}

/// Sello «DOM 15» de las tarjetas de la web.
struct SelloFecha: View {
    let fecha: String
    var body: some View {
        let d = Fecha.fecha(fecha) ?? Date()
        VStack(spacing: 0) {
            Text(fecha == Fecha.hoy ? "HOY" : d.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "es_ES"))).uppercased().replacingOccurrences(of: ".", with: ""))
                .font(Tema.sans(11, .semibold)).tracking(1).foregroundStyle(fecha == Fecha.hoy ? Tema.acento : Tema.oro)
            Text(d.formatted(.dateTime.day())).font(Tema.serif(24)).foregroundStyle(Tema.tinta)
        }
        .frame(width: 52, height: 56)
        .background(Tema.crema, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }
}

struct BotonContorno: View {
    let titulo: String, icono: String, accion: () -> Void
    var body: some View {
        Button(action: accion) {
            Label(titulo, systemImage: icono)
                .font(Tema.sans(15, .semibold)).foregroundStyle(Tema.crema)
                .frame(maxWidth: .infinity).padding(.vertical, 14)
                .background(Color.white.opacity(0.08), in: Capsule())
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.2)))
        }
        .buttonStyle(.plain)
    }
}

struct Bloque<C: View>: View {
    let titulo: String
    @ViewBuilder let contenido: C
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Antetitulo(texto: titulo, sobreVerde: false).padding(.bottom, 8)
            contenido
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarjetaCrema()
    }
}

struct Dato: View {
    let a: String, b: String
    init(_ a: String, _ b: String) { self.a = a; self.b = b }
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(a).font(Tema.sans(15)).foregroundStyle(Tema.apagado)
            Spacer(minLength: 16)
            Text(b).font(Tema.sans(15, .medium)).foregroundStyle(Tema.tinta).multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Rectangle().fill(Tema.linea).frame(height: 0.5) }
    }
}

struct Nota: View {
    let t: String
    init(_ t: String) { self.t = t }
    var body: some View { Text(t).font(Tema.sans(13)).foregroundStyle(Tema.apagado).padding(.top, 10) }
}

/// Hoja de "nuevo evento" de iOS. No necesita permiso de acceso completo al calendario.
struct EventoCalendario: UIViewControllerRepresentable {
    let torneo: Torneo
    private static let store = EKEventStore()

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let vc = EKEventEditViewController()
        vc.eventStore = Self.store
        let ev = EKEvent(eventStore: Self.store)
        ev.title = torneo.n
        ev.isAllDay = true
        ev.startDate = Fecha.fecha(torneo.s) ?? Date()
        ev.endDate = Fecha.fecha(torneo.fin) ?? ev.startDate
        ev.location = [torneo.nombreClub, torneo.city].compactMap { $0 }.joined(separator: ", ")
        ev.url = torneo.link
        vc.event = ev
        vc.editViewDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: EKEventEditViewController, context: Context) {}
    func makeCoordinator() -> Coord { Coord() }

    final class Coord: NSObject, EKEventEditViewDelegate {
        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            controller.dismiss(animated: true)
        }
    }
}
