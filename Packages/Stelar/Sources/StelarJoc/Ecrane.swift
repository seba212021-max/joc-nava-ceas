#if os(watchOS)
import StelarCore
import SwiftUI

/// Culorile, literele și mișcarea interfeței, într-un singur loc.
enum Stil {
    static let cian = Color(red: 0.45, green: 0.88, blue: 1), aur = Color(red: 1, green: 0.80, blue: 0.40), rosu = Color(red: 1, green: 0.36, blue: 0.42), stins = Color(white: 0.74)
    /// Trecerea dintre ecrane: 0,2 s, pornire rapidă, oprire lină.
    static let trecere = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.2)
    /// Alegerea din coroană; poate fi întreruptă oricând și continuă din locul în care este.
    static let alegere = Animation.spring(response: 0.22, dampingFraction: 0.88)
    static func litera(_ m: CGFloat, _ g: Font.Weight = .semibold) -> Font { .system(size: m, weight: g).width(.expanded) }
}
private struct Sticla: ViewModifier {
    var raza: CGFloat = 18, aprins = true, culoare = Stil.cian
    func body(content: Content) -> some View {
        let f = RoundedRectangle(cornerRadius: raza, style: .continuous)
        content.background {
            f.fill(Color(red: 0.03, green: 0.06, blue: 0.11).opacity(0.72))
            f.fill(LinearGradient(colors: [.white.opacity(aprins ? 0.24 : 0.12), .white.opacity(0.02), culoare.opacity(aprins ? 0.20 : 0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
        }.overlay { f.strokeBorder(LinearGradient(colors: [.white.opacity(aprins ? 0.75 : 0.3), culoare.opacity(aprins ? 0.45 : 0.12), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: 1) }
    }
}
private extension View { func sticla(_ r: CGFloat = 18, _ a: Bool = true, _ c: Color = Stil.cian) -> some View { modifier(Sticla(raza: r, aprins: a, culoare: c)) } }
/// Se vede apăsat din primul cadru, înainte ca degetul să se ridice.
private struct Apasat: ButtonStyle { func makeBody(configuration c: Configuration) -> some View { c.label.contentShape(Rectangle()).scaleEffect(c.isPressed ? 0.94 : 1).brightness(c.isPressed ? 0.12 : 0).animation(Stil.alegere, value: c.isPressed) } }
private struct Stele: View {
    let n: Int, m: CGFloat
    var body: some View { HStack(spacing: m * 0.16) { ForEach(0..<3, id: \.self) { i in Image(systemName: "star.fill").font(.system(size: m)).foregroundStyle(i < n ? AnyShapeStyle(LinearGradient(colors: [Color(red: 1, green: 0.95, blue: 0.7), Stil.aur], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(.white.opacity(0.18))) } }.accessibilityElement().accessibilityLabel("\(n) stele") }
}
private struct Monede: View { let n: Int; var body: some View { HStack(spacing: 4) { Circle().fill(LinearGradient(colors: [Color(red: 1, green: 0.93, blue: 0.66), Stil.aur, Color(red: 0.75, green: 0.45, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 11, height: 11); Text("\(n)").font(Stil.litera(12)).monospacedDigit().contentTransition(.numericText()) }.accessibilityElement().accessibilityLabel("\(n) monede") } }
private struct Inapoi: View { let f: () -> Void; var body: some View { Button(action: f) { Image(systemName: "chevron.left").font(.system(size: 15, weight: .bold)).frame(width: 34, height: 34).sticla(17, false).frame(width: 46, height: 46) }.buttonStyle(Apasat()).accessibilityLabel("Înapoi") } }

struct Setari { static let randuri = 9 }

/// Tot ce stă peste scenă. În luptă nu rămâne nimic aici, în afara unui îndemn scurt.
struct Straturi: View {
    let j: Joc, onExit: (() -> Void)?
    private let lat = CGFloat(208), inalt = CGFloat(248)
    var body: some View {
        ZStack {
            switch j.ecran {
            case .incarca: Incarcare().transition(.opacity)
            case .eroare(let t): Text(t).font(.system(size: 13)).multilineTextAlignment(.center).padding(24)
            case .exercitiu: exercitiu.transition(.opacity)
            case .acasa: acasa.transition(.opacity)
            case .niveluri: niveluri.transition(.opacity)
            case .ultimate: ultimate.transition(.opacity)
            case .setari: setari.transition(.opacity)
            case .lupta: Color.clear.allowsHitTesting(false)
            case .pauza: pauza.transition(.opacity)
            case .revenire: Text("\(j.secunde)").font(Stil.litera(64, .bold)).foregroundStyle(.white).shadow(color: Stil.cian.opacity(0.9), radius: 12).id(j.secunde).transition(.asymmetric(insertion: .scale(scale: 1.35).combined(with: .opacity), removal: .opacity)).allowsHitTesting(false)
            case .rezultat: Rezultatul(j: j).transition(.opacity)
            case .diagnostic: diagnostic.transition(.opacity)
            case .proba: proba
            case .raport: raport.transition(.opacity)
            case .coroana: coroana.transition(.opacity)
            case .primit: primit.transition(.opacity)
            }
            if let s = j.sfat { Text(s.rawValue).font(Stil.litera(13.5, .bold)).foregroundStyle(.white).shadow(color: .black, radius: 3).shadow(color: Stil.cian.opacity(0.9), radius: 9).position(x: lat / 2, y: 132).transition(.opacity.combined(with: .offset(y: 6))).allowsHitTesting(false).accessibilityIdentifier("sfat") }
        }.frame(width: lat, height: inalt).foregroundStyle(.white)
    }

    // MARK: acasă
    private var acasa: some View {
        ZStack {
            Umbra(sus: 0.62, jos: 0.72)
            VStack(spacing: 1) { Text("COROANA").font(Stil.litera(17, .bold)).tracking(3); Text("STELARĂ").font(Stil.litera(10, .medium)).tracking(5.5).foregroundStyle(Stil.cian) }.position(x: lat / 2, y: 53).accessibilityElement(children: .combine)
            HStack(spacing: 9) { Monede(n: j.progres.monede); HStack(spacing: 3) { Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(Stil.aur); Text("\(j.progres.steleTotal)").font(Stil.litera(12)).monospacedDigit() } }.position(x: lat / 2, y: 79)
            let n = min(j.progres.urmator, j.niveluri)
            carusel([("play.fill", "Joacă", "Nivelul \(n)"), ("map.fill", "Niveluri", "\(j.progres.stele.filter { $0 > 0 }.count) din \(j.niveluri)"), ("sparkles", "Ultimata", nume(j.progres.ultimaUltimata)), ("gearshape.fill", "Setări", "control, sunet")]) { [{ j.joaca(n) }, { j.apasa(); j.mergi(.niveluri) }, { j.apasa(); j.mergi(.ultimate) }, { j.apasa(); j.mergi(.setari) }][$0]() }
            if let onExit { Button(action: onExit) { Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).frame(width: 30, height: 30).sticla(15, false).frame(width: 44, height: 44) }.buttonStyle(Apasat()).position(x: 32, y: 30).accessibilityLabel("Ieși din joc") }
        }
    }
    private func nume(_ u: String) -> String { Catalog.comun.ultimata(u).nume }
    private func carusel(_ c: [(String, String, String)], _ f: @escaping (Int) -> Void) -> some View {
        ZStack {
            ForEach(c.indices, id: \.self) { i in let d = CGFloat(i - j.ales)
                Button { if i == j.ales { f(i) } else { j.alege(i, din: c.count) } } label: {
                    HStack(spacing: 11) { Image(systemName: c[i].0).font(.system(size: 19, weight: .semibold)).foregroundStyle(i == 0 ? AnyShapeStyle(Stil.aur) : AnyShapeStyle(Stil.cian)).frame(width: 25)
                        VStack(alignment: .leading, spacing: 1) { Text(c[i].1).font(Stil.litera(15, .bold)); Text(c[i].2).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins).lineLimit(1) }; Spacer(minLength: 0) }.padding(.horizontal, 14).frame(width: 150, height: 52).sticla(20, d == 0, i == 0 ? Stil.aur : Stil.cian)
                }.buttonStyle(Apasat()).scaleEffect(d == 0 ? 1 : 0.86).opacity(abs(d) > 1 ? 0 : d == 0 ? 1 : 0.55).offset(x: d * 146).accessibilityLabel(c[i].1)
            }
        }.frame(width: lat, height: 60).position(x: lat / 2, y: 198).overlay { Puncte(n: c.count, k: j.ales).position(x: lat / 2, y: 234) }.simultaneousGesture(gest(c.count))
    }
    private func gest(_ n: Int, vertical: Bool = false) -> some Gesture { DragGesture(minimumDistance: 14).onEnded { v in let d = vertical ? v.translation.height : v.translation.width; if abs(d) > 18 { j.alege(j.ales + (d < 0 ? 1 : -1) * max(1, Int(abs(d) / (vertical ? 44 : 150))), din: n) } } }

    // MARK: niveluri
    private var niveluri: some View {
        let n = min(j.ales + 1, j.niveluri), v = Catalog.comun.nivel(n), liber = j.progres.deschis(n)
        return ZStack {
            Umbra(sus: 0.6, jos: 0.75); Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32)
            Text("Orbita Albastră").font(Stil.litera(10.5, .medium)).foregroundStyle(Stil.cian).position(x: 112, y: 48)
            Path { p in p.move(to: loc(0)); for k in 1...40 { p.addLine(to: loc(Double(k) / 10)) } }.stroke(LinearGradient(colors: [Stil.cian.opacity(0.15), Stil.cian.opacity(0.7), Stil.cian.opacity(0.15)], startPoint: .leading, endPoint: .trailing), lineWidth: 1.2)
            ForEach(0..<j.niveluri, id: \.self) { i in let ales = i == j.ales, d = j.progres.deschis(i + 1), sef = Catalog.comun.nivel(i + 1).boss != nil
                Button { if ales, d { j.joaca(i + 1) } else { j.alege(i, din: j.niveluri) } } label: {
                    ZStack { Circle().fill(RadialGradient(colors: d ? [.white, (sef ? Stil.rosu : Stil.cian).opacity(0.9), Color(red: 0.03, green: 0.14, blue: 0.3)] : [Color(white: 0.3), Color(white: 0.12)], center: .init(x: 0.35, y: 0.3), startRadius: 0, endRadius: 15)); Circle().strokeBorder(.white.opacity(ales ? 0.95 : 0.3), lineWidth: ales ? 1.6 : 0.8); if d { Text("\(i + 1)").font(Stil.litera(11, .bold)).foregroundStyle(.white).shadow(color: .black, radius: 2) } else { Image(systemName: "lock.fill").font(.system(size: 9)).foregroundStyle(.white.opacity(0.6)) } }.frame(width: 24, height: 24).frame(width: 34, height: 44)
                }.buttonStyle(Apasat()).scaleEffect(ales ? 1.25 : 0.95).shadow(color: ales && d ? (sef ? Stil.rosu : Stil.cian).opacity(0.9) : .clear, radius: 8).position(loc(Double(i))).accessibilityLabel("Nivelul \(i + 1)")
            }
            Button { j.joaca(n) } label: {
                VStack(spacing: 3) { Text(v.nume).font(Stil.litera(13.5, .bold)).lineLimit(1).minimumScaleFactor(0.8); HStack(spacing: 8) { Stele(n: j.progres.stele(la: n), m: 12); if j.progres.scor(la: n) > 0 { Text("\(j.progres.scor(la: n))").font(Stil.litera(11, .medium)).monospacedDigit().foregroundStyle(Stil.stins) } }
                    Text(liber ? "Joacă" : "Termină nivelul \(n - 1)").font(Stil.litera(liber ? 13 : 10, .bold)).foregroundStyle(liber ? Stil.aur : Stil.stins) }.padding(.horizontal, 10).frame(width: 164, height: 66).sticla(22, liber, v.boss != nil ? Stil.rosu : Stil.aur)
            }.buttonStyle(Apasat()).disabled(!liber).position(x: lat / 2, y: 200).id(n).transition(.opacity).accessibilityIdentifier("joaca")
        }.contentShape(Rectangle()).simultaneousGesture(gest(j.niveluri))
    }
    private func loc(_ i: Double) -> CGPoint { let u = i / 4 - 0.5; return CGPoint(x: 104 + u * 158, y: 72 + u * u * 74) }

    // MARK: ultimate
    private var ultimate: some View {
        let u = j.ultimate[min(j.ales, j.ultimate.count - 1)], are = u.id == j.progres.ultimaUltimata
        return ZStack {
            Umbra(sus: 0.85, jos: 0.2); Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32)
            VStack(alignment: .leading, spacing: 2) { Text(u.nume).font(Stil.litera(15, .bold)).lineLimit(1).minimumScaleFactor(0.7); Text(u.folosiri.map { "\($0) folosiri pe luptă" } ?? "la \(Int(u.reincarcare ?? 0)) secunde").font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.cian) }.frame(width: 134, alignment: .leading).shadow(color: .black, radius: 3).shadow(color: .black.opacity(0.8), radius: 8).position(x: 128, y: 52).id(u.id).transition(.opacity)
            Button { j.echipeaza() } label: { HStack(spacing: 6) { if are { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }; Text(are ? "Echipată" : "Echipează").font(Stil.litera(13, .bold)) }.foregroundStyle(are ? Stil.cian : Stil.aur).frame(width: 128, height: 36).sticla(18, true, are ? Stil.cian : Stil.aur) }.buttonStyle(Apasat()).position(x: lat / 2, y: 180)
            Puncte(n: j.ultimate.count, k: j.ales).position(x: lat / 2, y: 154)
        }.contentShape(Rectangle()).simultaneousGesture(gest(j.ultimate.count))
    }

    // MARK: setări
    @State private var apasari = 0
    private var setari: some View {
        let p = j.progres
        return ZStack {
            Color.black.opacity(0.66)
            VStack(spacing: 5) {
                rand(0, "Sensibilitate", { HStack(spacing: 3) { ForEach(1...5, id: \.self) { k in Capsule().fill(k <= p.comenzi.sensibilitate ? Stil.cian : .white.opacity(0.2)).frame(width: 5, height: 6 + CGFloat(k) * 2.2) } } }) { j.schimba { $0.comenzi.sensibilitate = $0.comenzi.sensibilitate % 5 + 1 } }.accessibilityValue("\(p.comenzi.sensibilitate)")
                rand(1, "Sens inversat", { comutator(p.comenzi.inversat) }) { j.schimba { $0.comenzi.inversat.toggle() } }
                rand(2, "Coroana", { valoare(p.comenzi.mainStanga ? "stânga" : "dreapta") }) { j.schimba { $0.comenzi.mainStanga.toggle() } }
                rand(3, "Refă exercițiul", { sageata }) { j.apasa(); j.exercitiu() }
                rand(4, "Sunete", { comutator(p.sunet) }) { j.schimba { $0.sunet.toggle() } }
                rand(5, "Muzică", { comutator(p.muzica) }) { j.schimba { $0.muzica.toggle() } }
                rand(6, "Vibrații", { comutator(p.vibratii) }) { j.schimba { $0.vibratii.toggle() } }
                rand(7, "Efecte reduse", { comutator(p.efecteReduse) }) { j.schimba { $0.efecteReduse.toggle() } }
                rand(8, "Versiunea", { valoare(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–") }) { apasari += 1; if apasari >= 5 { apasari = 0; j.apasa(); j.mergi(.diagnostic) } }
            }.frame(width: 184).offset(y: CGFloat(4 - j.ales) * 45).frame(height: inalt).contentShape(Rectangle()).simultaneousGesture(gest(Setari.randuri, vertical: true))
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.85), location: 0.16), .init(color: .clear, location: 0.27)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false)
            Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32); Text("Setări").font(Stil.litera(14, .bold)).position(x: 96, y: 34)
        }
    }
    private func rand<V: View>(_ i: Int, _ t: String, @ViewBuilder _ v: () -> V, _ f: @escaping () -> Void) -> some View {
        Button { if j.ales != i { j.alege(i, din: Setari.randuri) }; f() } label: { HStack { Text(t).font(.system(size: 14, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8); Spacer(minLength: 4); v() }.padding(.horizontal, 13).frame(height: 40).sticla(14, j.ales == i) }.buttonStyle(Apasat()).scaleEffect(j.ales == i ? 1 : 0.95).opacity(j.ales == i ? 1 : 0.72).accessibilityLabel(t)
    }
    private func comutator(_ b: Bool) -> some View { Capsule().fill(b ? Stil.cian.opacity(0.85) : .white.opacity(0.18)).frame(width: 34, height: 20).overlay(alignment: b ? .trailing : .leading) { Circle().fill(.white).padding(2.5) }.animation(Stil.alegere, value: b).accessibilityHidden(true) }
    private func valoare(_ t: String) -> some View { Text(t).font(.system(size: 13, weight: .medium)).foregroundStyle(Stil.cian) }
    private var sageata: some View { Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundStyle(Stil.cian) }

    // MARK: pauză și exercițiu
    private var pauza: some View {
        ZStack {
            Color.black.opacity(0.55); VStack(spacing: 7) { Text("Pauză").font(Stil.litera(17, .bold)).padding(.bottom, 2); actiune(0, "play.fill", "Continuă", Stil.aur) { j.continua() }; actiune(1, "arrow.counterclockwise", "De la capăt", Stil.cian) { j.deLaCapat() }; actiune(2, "house.fill", "Ieși", Stil.cian) { j.iesi() } }.offset(y: 6)
        }
    }
    private func actiune(_ i: Int, _ s: String, _ t: String, _ c: Color, _ f: @escaping () -> Void) -> some View {
        Button(action: f) { HStack(spacing: 9) { Image(systemName: s).font(.system(size: 14, weight: .bold)).foregroundStyle(c).frame(width: 20); Text(t).font(Stil.litera(14, .bold)); Spacer(minLength: 0) }.padding(.horizontal, 15).frame(width: 160, height: 44).sticla(18, j.ales == i, c) }.buttonStyle(Apasat()).scaleEffect(j.ales == i ? 1 : 0.95).accessibilityLabel(t)
    }
    private var exercitiu: some View {
        ZStack {
            Umbra(sus: 0.7, jos: 0.2); VStack(spacing: 5) { Text("Mergi spre lumină").font(Stil.litera(14.5, .bold)); Text("rotește coroana").font(.system(size: 12.5, weight: .medium)).foregroundStyle(Stil.cian) }.position(x: lat / 2, y: 66)
            HStack(spacing: 7) { ForEach(0..<3, id: \.self) { k in Circle().fill(k < j.atinse ? Stil.aur : .white.opacity(0.25)).frame(width: 7, height: 7) } }.position(x: lat / 2, y: 96)
            Far().position(x: j.tintaX, y: inalt - 24)
            Image(systemName: "chevron.compact.right").font(.system(size: 26, weight: .bold)).foregroundStyle(Stil.aur).scaleEffect(x: CGFloat(j.tinta), y: 1).position(x: lat / 2 + CGFloat(j.tinta) * 34, y: 150)
        }.allowsHitTesting(false).accessibilityIdentifier("exercitiu")
    }

    // MARK: ecranele ascunse
    private var diagnostic: some View {
        ZStack { Color.black.opacity(0.78); Inapoi { j.apasa(); j.mergi(.setari) }.position(x: 34, y: 32); Text("Teste").font(Stil.litera(14, .bold)).position(x: 100, y: 34)
            VStack(spacing: 7) { lat("Test de 3 minute") { j.apasa(); j.incepeProba(180) }; lat("Test de 10 minute") { j.apasa(); j.incepeProba(600) }; lat("Răspunsul coroanei") { j.masoaraCoroana() } }.offset(y: 24) }
    }
    private func lat(_ t: String, _ f: @escaping () -> Void) -> some View { Button(action: f) { Text(t).font(.system(size: 14, weight: .semibold)).frame(width: 172, height: 42).sticla(16) }.buttonStyle(Apasat()) }
    private var proba: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in HStack(spacing: 8) { Text("\(max(0, j.ramase)) s").font(Stil.litera(12, .bold)).monospacedDigit(); Button { j.gataProba() } label: { Text("Oprește").font(.system(size: 12, weight: .bold)).foregroundStyle(Stil.rosu).frame(width: 74, height: 30).sticla(15, true, Stil.rosu) }.buttonStyle(Apasat()) }.position(x: 70, y: 30) }
    }
    private var raport: some View {
        ZStack { Color.black.opacity(0.85); Text(j.raport).font(.system(size: 12.5, weight: .medium)).multilineTextAlignment(.center).foregroundStyle(j.raport.hasPrefix("PASS") ? Color.green : .orange).position(x: lat / 2, y: 112).accessibilityIdentifier("raport"); Button { j.apasa(); j.mergi(.diagnostic) } label: { Text("Închide").font(Stil.litera(13, .bold)).frame(width: 120, height: 34).sticla(17) }.buttonStyle(Apasat()).position(x: lat / 2, y: 216) }
    }
    private var coroana: some View {
        ZStack { Umbra(sus: 0.8, jos: 0); Inapoi { j.inchideMasuratoarea() }.position(x: 34, y: 32); Text("De la coroană la cadru").font(.system(size: 11.5, weight: .semibold)).foregroundStyle(Stil.cian).position(x: lat / 2, y: 60)
            Text(j.intarziere).font(.system(size: 14, weight: .semibold)).monospacedDigit().multilineTextAlignment(.center).position(x: lat / 2, y: 98); Text(String(format: "%.2f", j.legat)).font(.system(size: 10)).foregroundStyle(Stil.stins).position(x: lat / 2, y: 134).accessibilityIdentifier("unitati") }
    }
    private var primit: some View {
        let p = j.primit ?? Progres()
        return ZStack { Color.black.opacity(0.8); VStack(spacing: 7) { Text("Progres de pe iPhone").font(Stil.litera(12.5, .bold)); HStack(spacing: 10) { Monede(n: p.monede); HStack(spacing: 3) { Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(Stil.aur); Text("\(p.steleTotal)").font(Stil.litera(12)) } }; Text("Înlocuiește progresul de pe ceas?").font(.system(size: 12)).foregroundStyle(Stil.stins).multilineTextAlignment(.center); lat("Înlocuiește") { j.accepta() }; lat("Păstrează-l pe al meu") { j.refuza() } }.padding(.horizontal, 14) }
    }
}

/// Întuneric sus și jos, ca textul să se citească peste planetă.
private struct Umbra: View { let sus, jos: Double; var body: some View { LinearGradient(stops: [.init(color: .black.opacity(sus), location: 0), .init(color: .black.opacity(sus * 0.75), location: 0.24), .init(color: .clear, location: 0.42), .init(color: .clear, location: 0.60), .init(color: .black.opacity(jos), location: 1)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false) } }
private struct Puncte: View { let n, k: Int; var body: some View { HStack(spacing: 5) { ForEach(0..<n, id: \.self) { i in Capsule().fill(.white.opacity(i == k ? 0.95 : 0.3)).frame(width: i == k ? 13 : 5, height: 5) } }.accessibilityHidden(true) } }
private struct Far: View {
    @State private var mare = false
    var body: some View { ZStack { Circle().fill(RadialGradient(colors: [Stil.aur.opacity(0.75), Stil.aur.opacity(0.16), .clear], center: .center, startRadius: 1, endRadius: 34)).frame(width: 68, height: 68); Circle().strokeBorder(Stil.aur, lineWidth: 1.6).frame(width: 40, height: 40).scaleEffect(mare ? 1.08 : 0.94) }.onAppear { withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { mare = true } } }
}
private struct Incarcare: View {
    @State private var plin = false
    var body: some View { ZStack { Color.black; VStack(spacing: 2) { Text("COROANA").font(Stil.litera(17, .bold)).tracking(3); Text("STELARĂ").font(Stil.litera(10, .medium)).tracking(5.5).foregroundStyle(Stil.cian) }; Capsule().fill(.white.opacity(0.14)).frame(width: 96, height: 2.5).overlay(alignment: .leading) { Capsule().fill(Stil.cian).frame(width: plin ? 90 : 6, height: 2.5) }.offset(y: 40) }.onAppear { withAnimation(.easeOut(duration: 1.6)) { plin = true } }.accessibilityLabel("Se încarcă") }
}

/// Rezultatul: stelele se aprind pe rând, monedele se numără; butoanele merg din prima clipă.
private struct Rezultatul: View {
    let j: Joc
    @State private var pornite = 0
    @State private var monede = 0
    init(j: Joc) { self.j = j }
    var body: some View {
        let r = j.rezultat, v = r.victorie, ultim = j.nivel >= j.niveluri
        ZStack {
            Color.black.opacity(0.6)
            VStack(spacing: 5) {
                Text(v ? "Victorie" : "Navă distrusă").font(Stil.litera(v ? 18 : 15, .bold)).foregroundStyle(v ? .white : Stil.rosu)
                if v { HStack(spacing: 7) { ForEach(0..<3, id: \.self) { i in let da = i < pornite && i < r.stele; Image(systemName: "star.fill").font(.system(size: i == 1 ? 33 : 27)).foregroundStyle(da ? AnyShapeStyle(LinearGradient(colors: [Color(red: 1, green: 0.96, blue: 0.75), Stil.aur, Color(red: 0.95, green: 0.55, blue: 0.2)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(.white.opacity(0.16))).shadow(color: da ? Stil.aur.opacity(0.7) : .clear, radius: 7).scaleEffect(da ? 1 : 0.8).offset(y: i == 1 ? -3 : 0) } }.frame(height: 40).accessibilityElement().accessibilityLabel("\(r.stele) stele") }
                HStack(spacing: 12) { HStack(spacing: 2) { Text("+").font(Stil.litera(12)); Monede(n: monede) }; Text("\(r.scor)").font(Stil.litera(12)).monospacedDigit().foregroundStyle(j.record ? Stil.aur : Stil.stins) }
                Text(j.record ? "Record nou" : v ? String(format: "%.0f secunde", r.timp) : "\(r.distruse) nave doborâte").font(.system(size: 11.5, weight: .medium)).foregroundStyle(j.record ? Stil.aur : Stil.stins)
                HStack(spacing: 8) {
                    Button { v && !ultim ? j.joaca(j.nivel + 1) : j.joaca(j.nivel) } label: { Text(v && !ultim ? "Următorul" : "Din nou").font(Stil.litera(14, .bold)).foregroundStyle(Stil.aur).frame(width: 122, height: 46).sticla(20, j.ales == 0, Stil.aur) }.buttonStyle(Apasat()).accessibilityIdentifier("mai departe")
                    Button { j.apasa(); j.mergi(.acasa) } label: { Image(systemName: "house.fill").font(.system(size: 16, weight: .semibold)).frame(width: 46, height: 46).sticla(20, j.ales == 1) }.buttonStyle(Apasat()).accessibilityLabel("Acasă")
                }.padding(.top, 5)
            }.offset(y: 8)
        }.task { withAnimation(.easeOut(duration: 0.5)) { monede = r.monede }; for k in 1...3 { try? await Task.sleep(for: .milliseconds(k == 1 ? 90 : 170)); if Task.isCancelled { return }; if k <= r.stele { withAnimation(Stil.alegere) { pornite = k }; j.steaua(k) } } }
    }
}
#endif
