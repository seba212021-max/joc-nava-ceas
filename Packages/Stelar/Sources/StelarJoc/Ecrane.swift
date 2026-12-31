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
    var body: some View { HStack(spacing: m * 0.16) { ForEach(0..<3, id: \.self) { i in Image(systemName: "star.fill").font(.system(size: m)).foregroundStyle(i < n ? AnyShapeStyle(LinearGradient(colors: [Color(red: 1, green: 0.95, blue: 0.7), Stil.aur], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(.white.opacity(0.18))) } }.accessibilityElement().accessibilityLabel("\(n) stars") }
}
private struct Monede: View { let n: Int; var body: some View { HStack(spacing: 4) { Circle().fill(LinearGradient(colors: [Color(red: 1, green: 0.93, blue: 0.66), Stil.aur, Color(red: 0.75, green: 0.45, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 11, height: 11); Text("\(n)").font(Stil.litera(12)).monospacedDigit().contentTransition(.numericText()) }.accessibilityElement().accessibilityLabel("\(n) coins") } }
private struct Inapoi: View { let f: () -> Void; var body: some View { Button(action: f) { Image(systemName: "chevron.left").font(.system(size: 15, weight: .bold)).frame(width: 34, height: 34).sticla(17, false).frame(width: 46, height: 46) }.buttonStyle(Apasat()).accessibilityLabel("Back") } }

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
            case .hangar: hangar.transition(.opacity)
            case .obiect: obiect.transition(.opacity)
            case .trepte: trepte.transition(.opacity)
            case .trofee: trofee.transition(.opacity)
            case .clasament: clasament.transition(.opacity)
            case .alegere: alegere.transition(.opacity)
            case .incheiere: incheiere.transition(.opacity)
            case .setari: setari.transition(.opacity)
            case .realizari: realizari.transition(.opacity)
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
            if let s = j.anunt, j.ecran == .lupta { Text(s).font(Stil.litera(14, .bold)).foregroundStyle(.white).shadow(color: .black, radius: 3).shadow(color: Stil.aur.opacity(0.8), radius: 9).id(s).position(x: lat / 2, y: 74).transition(.opacity.combined(with: .offset(y: 5))).allowsHitTesting(false).accessibilityIdentifier("anunt") }
            if let m = j.medalie { Medalie(r: m).padding(.horizontal, 12).frame(height: 34).background(.black.opacity(0.72), in: .capsule).overlay(Capsule().strokeBorder(Stil.aur.opacity(0.7), lineWidth: 1)).position(x: lat / 2, y: 128).id(m.id).transition(.opacity.combined(with: .offset(y: 5))).allowsHitTesting(false) }
            if let s = j.sfat { Text(s.rawValue).font(Stil.litera(13.5, .bold)).foregroundStyle(.white).shadow(color: .black, radius: 3).shadow(color: Stil.cian.opacity(0.9), radius: 9).position(x: lat / 2, y: 132).transition(.opacity.combined(with: .offset(y: 6))).allowsHitTesting(false).accessibilityIdentifier("sfat") }
        }.frame(width: lat, height: inalt).foregroundStyle(.white)
    }

    // MARK: acasă
    private var acasa: some View {
        ZStack {
            Umbra(sus: 0.62, jos: 0.72)
            VStack(spacing: 1) { Text("STELLAR").font(Stil.litera(17, .bold)).tracking(3); Text("CROWN").font(Stil.litera(10, .medium)).tracking(5.5).foregroundStyle(Stil.cian) }.position(x: lat / 2, y: 53).accessibilityElement(children: .combine)
            HStack(spacing: 9) { Monede(n: j.progres.monede); HStack(spacing: 3) { Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(Stil.aur); Text("\(j.progres.steleTotal)").font(Stil.litera(12)).monospacedDigit() } }.position(x: lat / 2, y: 79)
            let n = min(j.progres.urmator, j.niveluri), tot = j.progres.urmator > j.niveluri, liber = j.endlessDeschis, rec = j.progres.record(j.progres.scop)
            carusel([("play.fill", "Career", tot ? "Complete" : "Level \(n)"), (liber ? "infinity" : "lock.fill", "Endless", !liber ? "Clear level \(min(10, j.niveluri))" : j.progres.runda != nil ? "Continue your run" : rec > 0 ? "Best \(scrie(rec, j.progres.scop))" : "How long can you last?"), ("airplane.circle.fill", "Hangar", j.nou != nil ? "Something new" : "ships, weapons"), ("map.fill", "Levels", "\(j.progres.stele.filter { $0 > 0 }.count) of \(j.niveluri)"), ("medal.fill", "Awards", "\(j.progres.realizari.count) of \(Catalog.comun.realizari.count)"), ("gearshape.fill", "Settings", "controls, sound")], semn: j.nou != nil ? 2 : nil) { [{ if tot { j.apasa(); j.mergi(.niveluri) } else { j.joaca(n) } }, { j.apasa(); if liber { j.mergi(.trofee) } }, { j.apasa(); j.mergi(.hangar) }, { j.apasa(); j.mergi(.niveluri) }, { j.apasa(); j.mergi(.realizari) }, { j.apasa(); j.mergi(.setari) }][$0]() }
            if let onExit { Button(action: onExit) { Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).frame(width: 30, height: 30).sticla(15, false).frame(width: 44, height: 44) }.buttonStyle(Apasat()).position(x: 32, y: 30).accessibilityLabel("Leave the game") }
        }
    }
    private func carusel(_ c: [(String, String, String)], semn: Int? = nil, _ f: @escaping (Int) -> Void) -> some View {
        ZStack {
            ForEach(c.indices, id: \.self) { i in let d = CGFloat(i - j.ales)
                Button { if i == j.ales { f(i) } else { j.alege(i, din: c.count) } } label: {
                    HStack(spacing: 11) { Image(systemName: c[i].0).font(.system(size: 19, weight: .semibold)).foregroundStyle(i == 0 ? AnyShapeStyle(Stil.aur) : AnyShapeStyle(Stil.cian)).frame(width: 25)
                        VStack(alignment: .leading, spacing: 1) { Text(c[i].1).font(Stil.litera(15, .bold)); Text(c[i].2).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins).lineLimit(1) }; Spacer(minLength: 0) }.padding(.horizontal, 14).frame(width: 150, height: 52).sticla(20, d == 0, i == 0 ? Stil.aur : Stil.cian)
                }.buttonStyle(Apasat()).scaleEffect(d == 0 ? 1 : 0.86).opacity(abs(d) > 1 ? 0 : d == 0 ? 1 : 0.55).offset(x: d * 146).accessibilityLabel(c[i].1)
            }
        }.frame(width: lat, height: 60).position(x: lat / 2, y: 198).overlay { Puncte(n: c.count, k: j.ales, semn: semn).position(x: lat / 2, y: 234) }.simultaneousGesture(gest(c.count))
    }
    private func gest(_ n: Int, vertical: Bool = false) -> some Gesture { DragGesture(minimumDistance: 14).onEnded { v in let d = vertical ? v.translation.height : v.translation.width; if abs(d) > 18 { j.alege(j.ales + (d < 0 ? 1 : -1) * max(1, Int(abs(d) / (vertical ? 44 : 150))), din: n) } } }

    // MARK: niveluri
    private var niveluri: some View {
        let n = min(j.ales + 1, j.niveluri), v = Catalog.comun.nivel(n), liber = j.progres.deschis(n)
        return ZStack {
            Umbra(sus: 0.6, jos: 0.75); Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32)
            Text(Zone.nume(n)).font(Stil.litera(11.5, .bold)).foregroundStyle(Stil.cian).position(x: 104, y: 45)
            Path { p in p.move(to: loc(-2.6)); for k in -25...26 { p.addLine(to: loc(Double(k) / 10)) } }.stroke(LinearGradient(colors: [Stil.cian.opacity(0.15), Stil.cian.opacity(0.7), Stil.cian.opacity(0.15)], startPoint: .leading, endPoint: .trailing), lineWidth: 1.2)
            ForEach(Array(max(0, j.ales - 3)...min(j.niveluri - 1, j.ales + 3)), id: \.self) { i in let ales = i == j.ales, d = j.progres.deschis(i + 1), sef = Catalog.comun.nivel(i + 1).boss != nil
                Button { if ales, d { j.joaca(i + 1) } else { j.alege(i, din: j.niveluri) } } label: {
                    ZStack { Circle().fill(RadialGradient(colors: d ? [.white, (sef ? Stil.rosu : Stil.cian).opacity(0.9), Color(red: 0.03, green: 0.14, blue: 0.3)] : [Color(white: 0.3), Color(white: 0.12)], center: .init(x: 0.35, y: 0.3), startRadius: 0, endRadius: 15)); Circle().strokeBorder(.white.opacity(ales ? 0.95 : 0.3), lineWidth: ales ? 1.6 : 0.8); if d { Text("\(i + 1)").font(Stil.litera(11, .bold)).foregroundStyle(.white).shadow(color: .black, radius: 2) } else { Image(systemName: "lock.fill").font(.system(size: 9)).foregroundStyle(.white.opacity(0.6)) } }.frame(width: 24, height: 24).frame(width: 34, height: 44)
                }.buttonStyle(Apasat()).scaleEffect(ales ? 1.25 : 0.95).shadow(color: ales && d ? (sef ? Stil.rosu : Stil.cian).opacity(0.9) : .clear, radius: 8).position(loc(Double(i - j.ales))).opacity(abs(i - j.ales) > 2 ? 0 : 1).allowsHitTesting(abs(i - j.ales) <= 2).transition(.opacity).accessibilityLabel("Level \(i + 1)")
            }
            Button { j.joaca(n) } label: {
                VStack(spacing: 3) { Text(v.nume).font(Stil.litera(13.5, .bold)).lineLimit(1).minimumScaleFactor(0.8); HStack(spacing: 8) { Stele(n: j.progres.stele(la: n), m: 12); if j.progres.scor(la: n) > 0 { Text("\(j.progres.scor(la: n))").font(Stil.litera(11, .medium)).monospacedDigit().foregroundStyle(Stil.stins) } }
                    Text(liber ? "Play" : "Clear level \(n - 1)").font(Stil.litera(liber ? 13 : 10, .bold)).foregroundStyle(liber ? Stil.aur : Stil.stins) }.padding(.horizontal, 10).frame(width: 164, height: 66).sticla(22, liber, v.boss != nil ? Stil.rosu : Stil.aur)
            }.buttonStyle(Apasat()).disabled(!liber).position(x: lat / 2, y: 200).id(n).transition(.opacity).accessibilityIdentifier("joaca")
        }.contentShape(Rectangle()).simultaneousGesture(gest(j.niveluri))
    }
    private func loc(_ i: Double) -> CGPoint { let u = i / 4; return CGPoint(x: 104 + u * 158, y: 76 + u * u * 74) }

    // MARK: Hangarul
    private func numeObiect(_ o: Obiect) -> (String, String) {
        let c = Catalog.comun; switch o {
        case .nava(let s): let q = c.nava(s); return (q.nume, q.particularitate)
        case .arma(let s): let q = c.arma(s); return (q.nume, q.descriere)
        case .ultimata(let s): let q = c.ultimata(s); return (q.nume, q.descriere)
        case .vopsea(let s): return (c.stil(s, coada: false).nume, "paint")
        case .coada(let s): return (c.stil(s, coada: true).nume, "light trail")
        case .extra(let s): let q = c.extra.first { $0.id == s }; return (q?.nume ?? "", ["explosion", "companion drone", "hangar theme"][q?.fel ?? 0])
        }
    }
    /// Ce lipsește, spus pe nume: câți bani, ce nivel, ce trofeu.
    private func lipsa(_ p: Piedica) -> String {
        switch p { case .lipsesc(let n): "\(n.formatted()) coins more"; case .cristale(let n): "\(n) crystals more"; case .nivel(let n): "Clear level \(n)"; case .trofeu(let t): "\(Catalog.comun.trofee.first { $0.id == t }?.nume ?? "") trophy"; case .detinut: "Owned"; case .maxim: "Max"; case .blocat: "Locked" }
    }
    @ViewBuilder private func pret(_ o: Obiect) -> some View { let p = Progres.pret(o); if p.cristale > 0 { Cristale(n: p.cristale) } else { Monede(n: p.monede) } }
    private var hangar: some View {
        let L = j.obiecte(j.sectiune), o = L[min(j.ales, L.count - 1)], (nume, ce) = numeObiect(o), are = j.progres.are(o), pus = j.esteEchipat(o), p = j.progres.piedica(o), tras = j.tras
        return ZStack {
            Umbra(sus: 0.8, jos: 0.6); Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32)
            HStack(spacing: 8) { Monede(n: j.progres.monede); if j.sectiune == 3 { Cristale(n: j.progres.cristale) } }.position(x: 104, y: 32)
            HStack(spacing: 5) { ForEach(0..<4, id: \.self) { i in Button { j.sectiunea(i) } label: { Image(systemName: ["airplane", "scope", "sparkles", "paintpalette.fill"][i]).font(.system(size: 14, weight: .semibold)).rotationEffect(.degrees(i == 0 ? -90 : 0)).foregroundStyle(i == j.sectiune ? Stil.cian : .white.opacity(0.7)).frame(width: 36, height: 28).sticla(14, i == j.sectiune).frame(width: 40, height: 40) }.buttonStyle(Apasat()).accessibilityLabel(["Ships", "Weapons", "Ultimates", "Looks"][i]) } }.position(x: lat / 2, y: 66)
            if j.proaspat { Text("Yours!").font(Stil.litera(17, .bold)).foregroundStyle(Stil.aur).shadow(color: .black, radius: 4).position(x: lat / 2, y: 98).transition(.scale.combined(with: .opacity)) }
            Button { j.deschideObiectul() } label: {
                HStack(spacing: 6) {
                    VStack(alignment: .leading, spacing: 2) { Text(nume).font(Stil.litera(14, .bold)).lineLimit(1).minimumScaleFactor(0.7); Text(ce).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins).lineLimit(2).multilineTextAlignment(.leading).minimumScaleFactor(0.9).fixedSize(horizontal: false, vertical: true) }; Spacer(minLength: 0)
                    if pus { Image(systemName: "checkmark.circle.fill").font(.system(size: 17)).foregroundStyle(Stil.cian) } else if are { Text("Equip").font(Stil.litera(12, .bold)).foregroundStyle(Stil.aur) } else if j.confirma { Text("Buy?").font(Stil.litera(13, .bold)).foregroundStyle(Stil.aur) } else if case .trofeu = p { Image(systemName: "trophy.fill").font(.system(size: 15)).foregroundStyle(Stil.aur) } else if case .nivel(let n) = p { Text("Lv \(n)").font(Stil.litera(12, .bold)).foregroundStyle(Stil.stins) } else { pret(o).opacity(p == nil ? 1 : 0.6) }
                }.padding(.horizontal, 13).frame(width: 186, height: 58).sticla(20, are, pus ? Stil.cian : Stil.aur)
            }.buttonStyle(Apasat()).position(x: lat / 2, y: tras ? 168 : 197).id(o).transition(.opacity).accessibilityLabel(nume).accessibilityIdentifier("obiect")
            Puncte(n: L.count, k: j.ales, mic: true).position(x: lat / 2, y: tras ? 204 : 234)
        }.contentShape(Rectangle()).simultaneousGesture(gest(L.count))
    }
    private var obiect: some View {
        let o = j.obiectul ?? .nava("scanteia"), (nume, ce) = numeObiect(o), are = j.progres.are(o), pus = j.esteEchipat(o), p = j.progres.piedica(o)
        return ZStack {
            Umbra(sus: 0.92, jos: 0.15); Inapoi { j.apasa(); j.mergi(.hangar) }.position(x: 34, y: 32)
            VStack(alignment: .leading, spacing: 1) { Text(nume).font(Stil.litera(15, .bold)).lineLimit(1).minimumScaleFactor(0.7); Text(ce).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.cian).lineLimit(2).minimumScaleFactor(0.85) }.frame(width: 136, alignment: .leading).position(x: 130, y: 48)
            bare(o).padding(.horizontal, 9).padding(.vertical, 7).background(.black.opacity(0.5), in: .rect(cornerRadius: 12)).position(x: lat / 2, y: 95)
            Group {
                if are {
                    HStack(spacing: 7) {
                        buton(pus ? "Equipped" : "Equip", pus ? Stil.cian : Stil.aur, 88) { j.echipeaza() }
                        if case .nava = o { buton("Upgrade", Stil.cian, 88) { j.apasa(); j.mergi(.trepte) } }
                        else if let c = j.progres.costTreapta(o) { Button { j.treapta(nil) } label: { VStack(spacing: 1) { Text("Upgrade").font(Stil.litera(11.5, .bold)); Monede(n: c).opacity(c <= j.progres.monede ? 1 : 0.5) }.frame(width: 88, height: 42).sticla(18, c <= j.progres.monede) }.buttonStyle(Apasat()).accessibilityLabel("Upgrade") }
                        else { Text("Max level").font(Stil.litera(11.5, .bold)).foregroundStyle(Stil.aur).frame(width: 88) }
                    }
                } else if j.confirma { HStack(spacing: 7) { buton("Buy", Stil.aur, 88) { j.cumpara() }; buton("Cancel", Stil.cian, 88) { j.apasa(); j.anuleaza() } } }
                else if let p { VStack(spacing: 2) { if case .lipsesc = p { pret(o) }; Text(lipsa(p)).font(Stil.litera(12, .bold)).foregroundStyle(Stil.stins) }.frame(width: 160, height: 42).sticla(18, false) }
                else { Button { j.cumpara() } label: { HStack(spacing: 8) { Text("Buy").font(Stil.litera(14, .bold)); pret(o) }.foregroundStyle(Stil.aur).frame(width: 150, height: 42).sticla(19, true, Stil.aur) }.buttonStyle(Apasat()).accessibilityLabel("Buy") }
            }.position(x: lat / 2, y: 178)
        }
    }
    private func buton(_ t: String, _ c: Color, _ w: CGFloat, _ f: @escaping () -> Void) -> some View { Button(action: f) { Text(t).font(Stil.litera(12.5, .bold)).foregroundStyle(c).lineLimit(1).minimumScaleFactor(0.8).frame(width: w, height: 42).sticla(18, true, c) }.buttonStyle(Apasat()).accessibilityLabel(t) }
    /// Forța, ritmul și viața unei nave, cu treptele ei (sau cu cele pe care le-ar primi la cumpărare).
    private func valori(_ s: String) -> [Double] {
        let P = j.progres, q = Catalog.comun.nava(s), d = P.nave[s] ?? Detinuta(trepte: (0..<4).map { r in Economie.mostenire(P.nave.values.map { $0.trepte[r] }.max() ?? 0) })
        return [q.damage * Economie.efect(d[.damage], .damage), q.atac * Economie.efect(d[.atac], .atac), Double(q.viata + Economie.vieti(d[.viata]))]
    }
    /// Barele obiectului, cu semnul alb la valoarea celui echipat.
    @ViewBuilder private func bare(_ o: Obiect) -> some View {
        let c = Catalog.comun, P = j.progres
        switch o {
        case .nava(let s):
            let e = P.gataDeLupta.nava, a = valori(s), b = valori(e)
            VStack(spacing: 4) { ForEach(0..<3, id: \.self) { i in Bara(nume: ["Damage", "Speed", "Hull"][i], v: a[i] / [6.5, 2.9, 10][i], ref: b[i] / [6.5, 2.9, 10][i], text: i == 2 ? "\(Int(a[i]))" : String(format: "%.1f", a[i])) } }
        case .arma(let s): VStack(spacing: 4) { Bara(nume: "Level", v: Double(P.arme[s] ?? 0) / Double(Economie.trepteArma), ref: nil, text: "\(P.arme[s] ?? 0)/\(Economie.trepteArma)"); Text("+3.5% damage per level").font(.system(size: 11, weight: .medium)).foregroundStyle(Stil.stins) }
        case .ultimata(let s): let q = c.ultimata(s), t = P.ultimate[s] ?? 0, l = Lupta(nivel: 1, echipare: Echipare(ultimata: s, treaptaUltimatei: t)); VStack(spacing: 4) { Bara(nume: "Level", v: Double(t) / Double(Economie.trepteUltimata), ref: nil, text: "\(t)/\(Economie.trepteUltimata)"); Text(q.folosiri != nil ? "\(l.folosiriMax ?? 1) \(l.folosiriMax == 1 ? "use" : "uses") per battle" : String(format: "every %.0f seconds", l.reincarcare ?? 0)).font(.system(size: 11, weight: .medium)).foregroundStyle(Stil.stins) }
        default: EmptyView()
        }
    }
    private var trepte: some View {
        let s = j.idNava, d = j.progres.nave[s] ?? Detinuta(), v = j.progres.valoareTrepte(s)
        return ZStack {
            Color.black.opacity(0.68)
            VStack(spacing: 5) {
                ForEach(0..<4, id: \.self) { i in let r = Economie.Ramura.allCases[i], c = j.progres.costTreapta(s, r)
                    Button { if j.ales != i { j.alege(i, din: 5) }; j.treapta(r) } label: {
                        VStack(spacing: 5) { HStack { Text(["Damage", "Fire rate", "Hull", "Magnet"][i]).font(.system(size: 14, weight: .semibold)); Spacer(minLength: 4); if let c { Monede(n: c).opacity(c <= j.progres.monede ? 1 : 0.45) } else { Text("Max").font(Stil.litera(12, .bold)).foregroundStyle(Stil.aur) } }
                            // la fiecare a cincea treaptă nava se schimbă la vedere
                            HStack(spacing: 3) { ForEach(0..<4, id: \.self) { q in Capsule().fill(.white.opacity(0.18)).frame(height: 5).overlay(alignment: .leading) { GeometryReader { g in Capsule().fill(Stil.cian).frame(width: g.size.width * CGFloat(max(0, min(5, d.trepte[i] - q * 5))) / 5) } } } } }.padding(.horizontal, 12).frame(height: 46).sticla(15, j.ales == i)
                    }.buttonStyle(Apasat()).scaleEffect(j.ales == i ? 1 : 0.95).opacity(j.ales == i ? 1 : 0.72).accessibilityLabel(["Damage", "Fire rate", "Hull", "Magnet"][i]).accessibilityValue("\(d.trepte[i])")
                }
                Button { if j.ales != 4 { j.alege(4, din: 5) }; j.vinde() } label: { HStack { Text(j.confirma ? "Tap to confirm" : "Sell upgrades").font(.system(size: 13, weight: .semibold)); Spacer(minLength: 4); Monede(n: v) }.foregroundStyle(j.confirma ? Stil.rosu : .white).padding(.horizontal, 12).frame(height: 40).sticla(15, j.ales == 4, j.confirma ? Stil.rosu : Stil.cian) }.buttonStyle(Apasat()).disabled(v == 0).opacity(v == 0 ? 0.35 : j.ales == 4 ? 1 : 0.72)
            }.frame(width: 184).offset(y: 18 + CGFloat(2 - j.ales) * 38).frame(height: inalt).contentShape(Rectangle()).simultaneousGesture(gest(5, vertical: true))
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.9), location: 0.18), .init(color: .clear, location: 0.28)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false)
            Inapoi { j.apasa(); j.mergi(.obiect) }.position(x: 34, y: 32); Monede(n: j.progres.monede).position(x: 104, y: 34)
        }
    }

    // MARK: Endless
    private func scrie(_ v: Int, _ s: Scop) -> String { s == .timp ? String(format: "%d:%02d", v / 60, v % 60) : v.formatted() }
    private var trofee: some View {
        let L = j.trofee, t = L[j.trofeu], p = j.progres, luat = j.trofeu < p.trofee, s = p.scop, prag = s.prag(t), rec = p.record(s)
        return ZStack {
            Umbra(sus: 0.55, jos: 0.85).contentShape(Rectangle())
            // o atingere oriunde pornește jocul
            Button { j.pornesteRunda() } label: { Color.clear.contentShape(Rectangle()) }.buttonStyle(.plain).frame(width: lat, height: 104).position(x: lat / 2, y: 122).accessibilityLabel("Start Endless")
            Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32)
            HStack(spacing: 4) { ForEach([Scop.timp, .distruse], id: \.self) { q in Button { j.numara(q) } label: { HStack(spacing: 3) { Image(systemName: q == .timp ? "timer" : "burst.fill").font(.system(size: 11, weight: .bold)); Text(q == .timp ? "Time" : "Kills").font(Stil.litera(11, .bold)) }.foregroundStyle(q == s ? Stil.aur : .white.opacity(0.7)).frame(width: 62, height: 28).sticla(14, q == s, Stil.aur).frame(height: 40) }.buttonStyle(Apasat()).accessibilityLabel(q == .timp ? "Time" : "Kills") } }.position(x: 128, y: 50)
            Text(t.recompensa).font(.system(size: 10.5, weight: .semibold)).foregroundStyle(Stil.cian).multilineTextAlignment(.center).frame(width: 62).shadow(color: .black, radius: 3).position(x: 172, y: 126).allowsHitTesting(false)
            let prim = max(0, min(L.count - 3, j.trofeu - 1))   // trei trofee deodată: cel privit și vecinii lui
            VStack(spacing: 0) { ForEach(Array(prim..<min(L.count, prim + 3)), id: \.self) { i in Button { j.priveste(i) } label: { Image(systemName: i < p.trofee ? "trophy.fill" : "trophy").font(.system(size: 12, weight: .semibold)).foregroundStyle(i < p.trofee ? Stil.aur : .white.opacity(i == j.trofeu ? 0.9 : 0.4)).shadow(color: i < p.trofee ? Stil.aur : .clear, radius: 5).scaleEffect(i == j.trofeu ? 1.25 : 0.9).frame(width: 34, height: 34).contentShape(Rectangle()) }.buttonStyle(Apasat()).accessibilityLabel(L[i].nume).transition(.opacity) } }.position(x: 27, y: 114)
            Text("\(j.trofeu + 1)/\(L.count)").font(Stil.litera(10.5)).monospacedDigit().foregroundStyle(Stil.stins).position(x: 70, y: 25).allowsHitTesting(false)
            ZStack { Circle().stroke(.white.opacity(0.16), lineWidth: 3.5); Circle().trim(from: 0, to: luat ? 1 : min(1, Double(rec) / Double(prag))).stroke(luat ? Stil.aur : Stil.cian, style: .init(lineWidth: 3.5, lineCap: .round)).rotationEffect(.degrees(-90)); Image(systemName: luat ? "checkmark" : "trophy.fill").font(.system(size: 13, weight: .bold)).foregroundStyle(luat ? Stil.aur : .white) }.frame(width: 34, height: 34).position(x: 30, y: 184).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) { HStack(spacing: 5) { Text(t.nume).font(Stil.litera(13, .bold)); Text(scrie(prag, s)).font(Stil.litera(13, .bold)).foregroundStyle(Stil.aur) }; Text(rec > 0 ? "best \(scrie(rec, s))" : s == .timp ? "survive this long" : "destroy this many").font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins) }.frame(width: 140, alignment: .leading).lineLimit(1).minimumScaleFactor(0.75).position(x: 126, y: 184).accessibilityElement(children: .combine)
            HStack(spacing: 6) {
                Button { j.pornesteRunda() } label: { Text(p.runda != nil ? "Continue" : "Start").font(Stil.litera(13.5, .bold)).foregroundStyle(Stil.aur).lineLimit(1).minimumScaleFactor(0.8).frame(width: p.runda != nil ? 78 : 96, height: 40).sticla(19, true, Stil.aur) }.buttonStyle(Apasat()).accessibilityIdentifier("porneste runda")
                if p.runda != nil { mic("arrow.counterclockwise", "New run") { j.pornesteRunda(noua: true) } }
                mic("calendar", "Daily challenge") { j.pornesteRunda(zilnica: true) }
                mic("list.number", "Best runs") { j.apasa(); j.mergi(.clasament) }
            }.position(x: lat / 2, y: 221)
        }.simultaneousGesture(DragGesture(minimumDistance: 18).onEnded { v in if abs(v.translation.width) > 24 { j.priveste(j.trofeu + (v.translation.width < 0 ? 1 : -1)) } })
    }
    private func mic(_ s: String, _ t: String, _ f: @escaping () -> Void) -> some View { Button(action: f) { Image(systemName: s).font(.system(size: 14, weight: .semibold)).frame(width: 36, height: 40).sticla(17, false) }.buttonStyle(Apasat()).accessibilityLabel(t) }
    private var clasament: some View {
        let p = j.progres, s = p.scop, L = s == .timp ? p.rundeTimp : p.rundeDistruse, azi = Endless.azi(), z = Endless.zilnica(azi)
        return ZStack {
            Color.black.opacity(0.74)
            ScrollView { VStack(spacing: 4) {
                HStack { Image(systemName: "calendar").foregroundStyle(Stil.cian); Text("Today").font(.system(size: 13, weight: .semibold)); Spacer(); Text(p.zi == azi ? scrie(p.scorZi, z.scop) : "–").font(Stil.litera(12.5, .bold)).foregroundStyle(Stil.aur) }.padding(.horizontal, 12).frame(height: 34).sticla(13)
                if L.isEmpty { Text("No runs yet").font(.system(size: 13)).foregroundStyle(Stil.stins).padding(.top, 14) }
                ForEach(L.indices, id: \.self) { i in HStack(spacing: 8) { Text("\(i + 1)").font(Stil.litera(12, .bold)).foregroundStyle(i == 0 ? Stil.aur : Stil.stins).frame(width: 18, alignment: .leading); Text(scrie(L[i].valoare, s)).font(Stil.litera(13, .bold)).monospacedDigit(); Spacer(); Text("wave \(L[i].val)").font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins) }.padding(.horizontal, 12).frame(height: 30).sticla(12, false) }
            }.frame(width: 184).padding(.top, 60).padding(.bottom, 26) }.scrollIndicators(.hidden)
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.9), location: 0.17), .init(color: .clear, location: 0.26)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false)
            Inapoi { j.apasa(); j.mergi(.trofee) }.position(x: 34, y: 32); Text(s == .timp ? "Best times" : "Most kills").font(Stil.litera(13.5, .bold)).position(x: 108, y: 34)
        }
    }
    private var alegere: some View {
        let L = j.oferta
        return ZStack {
            Color.black.opacity(0.5); Umbra(sus: 0.7, jos: 0.3); Text("Choose a power").font(Stil.litera(13.5, .bold)).foregroundStyle(Stil.aur).position(x: 112, y: 42)
            VStack(spacing: 6) { ForEach(L.indices, id: \.self) { i in let p = L[i], a = i == j.ales
                Button { j.alegePuterea(i) } label: { HStack(spacing: 10) { Image(systemName: p.simbol).font(.system(size: 18, weight: .semibold)).foregroundStyle(a ? Stil.aur : Stil.cian).frame(width: 26); VStack(alignment: .leading, spacing: 1) { Text(p.nume).font(Stil.litera(13, .bold)).lineLimit(1).minimumScaleFactor(0.8); Text(p.descriere).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins).lineLimit(1).minimumScaleFactor(0.8) }; Spacer(minLength: 0) }.padding(.horizontal, 12).frame(width: 188, height: 52).sticla(18, a, a ? Stil.aur : Stil.cian) }.buttonStyle(Apasat()).scaleEffect(a ? 1 : 0.95).opacity(a ? 1 : 0.8).accessibilityLabel(p.nume).accessibilityIdentifier("putere \(i)")
            } }.position(x: lat / 2, y: 145)
        }
    }
    private var incheiere: some View {
        let f = j.sfarsit, urm = j.progres.trofeulUrmator()
        return ZStack {
            Color.black.opacity(0.62)
            VStack(spacing: 5) {
                Text(j.record ? "New record" : f.zilnica ? "Daily run over" : "Run over").font(Stil.litera(14, .bold)).foregroundStyle(j.record ? Stil.aur : .white)
                Text(scrie(f.valoare, f.scop)).font(Stil.litera(34, .bold)).monospacedDigit().foregroundStyle(LinearGradient(colors: [.white, j.record ? Stil.aur : Stil.cian], startPoint: .top, endPoint: .bottom))
                HStack(spacing: 11) { HStack(spacing: 2) { Text("+").font(Stil.litera(12)); Monede(n: f.monede) }; Text("wave \(f.val)").font(Stil.litera(12)).foregroundStyle(Stil.stins) }
                if let t = f.trofee.last { Label(t.nume + " trophy!", systemImage: "trophy.fill").font(Stil.litera(12.5, .bold)).foregroundStyle(Stil.aur) }
                else if !f.zilnica, let t = urm { Text(f.scop == .timp ? "\(scrie(max(1, f.scop.prag(t) - f.valoare), .timp)) short of \(t.nume)" : "\(max(1, f.scop.prag(t) - f.valoare)) short of \(t.nume)").font(.system(size: 12, weight: .medium)).foregroundStyle(Stil.cian) }
                HStack(spacing: 8) {
                    Button { j.pornesteRunda(zilnica: f.zilnica, noua: true) } label: { Text("Again").font(Stil.litera(14, .bold)).foregroundStyle(Stil.aur).frame(width: 122, height: 46).sticla(20, j.ales == 0, Stil.aur) }.buttonStyle(Apasat())
                    Button { j.apasa(); j.mergi(.acasa) } label: { Image(systemName: "house.fill").font(.system(size: 16, weight: .semibold)).frame(width: 46, height: 46).sticla(20, j.ales == 1) }.buttonStyle(Apasat()).accessibilityLabel("Home")
                }.padding(.top, 6)
                if let m = j.medalii.last { Medalie(r: m) } else if j.nou != nil { SemnHangar(j: j) }
            }.offset(y: 8)
        }
    }

    // MARK: realizări
    private var realizari: some View {
        let L = Catalog.comun.realizari, p = j.progres
        return ZStack {
            Color.black.opacity(0.66)
            VStack(spacing: 6) {
                ForEach(L.indices, id: \.self) { i in let r = L[i], are = p.realizari.contains(r.id), a = min(r.tinta, p.masurat(r.masura)), ales = j.ales == i
                    Button { j.alege(i, din: L.count) } label: {
                        HStack(spacing: 9) { Image(systemName: r.simbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(are ? Stil.aur : .white.opacity(0.55)).frame(width: 25)
                            VStack(alignment: .leading, spacing: 2) { Text(r.nume).font(Stil.litera(12.5, .bold)).foregroundStyle(are ? Stil.aur : .white).lineLimit(1).minimumScaleFactor(0.75); Text(r.descriere).font(.system(size: 11.5, weight: .medium)).foregroundStyle(Stil.stins).lineLimit(2).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                                if !are { Capsule().fill(.white.opacity(0.18)).frame(height: 3).overlay(alignment: .leading) { GeometryReader { g in Capsule().fill(Stil.cian).frame(width: g.size.width * CGFloat(a) / CGFloat(max(1, r.tinta))) } } } }
                            Spacer(minLength: 0); if are { Image(systemName: "checkmark.circle.fill").font(.system(size: 15)).foregroundStyle(Stil.aur) } else { Cristale(n: r.cristale) } }.padding(.horizontal, 11).frame(height: 62).sticla(16, ales, are ? Stil.aur : Stil.cian)
                    }.buttonStyle(Apasat()).scaleEffect(ales ? 1 : 0.95).opacity(abs(i - j.ales) > 3 ? 0 : ales ? 1 : 0.72).accessibilityLabel(r.nume).accessibilityValue(are ? "earned" : "\(a) of \(r.tinta)")
                }
            }.frame(width: 190).offset(y: 14 + (CGFloat(L.count - 1) / 2 - CGFloat(j.ales)) * 68).frame(height: inalt).contentShape(Rectangle()).simultaneousGesture(gest(L.count, vertical: true))
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.96), location: 0.20), .init(color: .clear, location: 0.30)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false)
            Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32); Text("Awards").font(Stil.litera(14, .bold)).position(x: 92, y: 34); Cristale(n: p.cristale).position(x: 92, y: 49)
        }
    }

    // MARK: setări
    @State private var apasari = 0
    private var setari: some View {
        let p = j.progres
        return ZStack {
            Color.black.opacity(0.66)
            VStack(spacing: 5) {
                rand(0, "Sensitivity", { HStack(spacing: 3) { ForEach(1...5, id: \.self) { k in Capsule().fill(k <= p.comenzi.sensibilitate ? Stil.cian : .white.opacity(0.2)).frame(width: 5, height: 6 + CGFloat(k) * 2.2) } } }) { j.schimba { $0.comenzi.sensibilitate = $0.comenzi.sensibilitate % 5 + 1 } }.accessibilityValue("\(p.comenzi.sensibilitate)")
                rand(1, "Invert direction", { comutator(p.comenzi.inversat) }) { j.schimba { $0.comenzi.inversat.toggle() } }
                rand(2, "Crown side", { valoare(p.comenzi.mainStanga ? "left" : "right") }) { j.schimba { $0.comenzi.mainStanga.toggle() } }
                rand(3, "Crown practice", { sageata }) { j.apasa(); j.exercitiu() }
                rand(4, "Sounds", { comutator(p.sunet) }) { j.schimba { $0.sunet.toggle() } }
                rand(5, "Music", { comutator(p.muzica) }) { j.schimba { $0.muzica.toggle() } }
                rand(6, "Haptics", { comutator(p.vibratii) }) { j.schimba { $0.vibratii.toggle() } }
                rand(7, "Reduced effects", { comutator(p.efecteReduse) }) { j.schimba { $0.efecteReduse.toggle() } }
                rand(8, "Version", { valoare(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–") }) { apasari += 1; if apasari >= 5 { apasari = 0; j.apasa(); j.mergi(.diagnostic) } }
            }.frame(width: 184).offset(y: CGFloat(4 - j.ales) * 45).frame(height: inalt).contentShape(Rectangle()).simultaneousGesture(gest(Setari.randuri, vertical: true))
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.85), location: 0.16), .init(color: .clear, location: 0.27)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false)
            Inapoi { j.apasa(); j.mergi(.acasa) }.position(x: 34, y: 32); Text("Settings").font(Stil.litera(14, .bold)).position(x: 96, y: 34)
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
            Color.black.opacity(0.55); Umbra(sus: j.eRunda ? 0.95 : 0.5, jos: 0); VStack(spacing: 7) { Text("Paused").font(Stil.litera(17, .bold)).padding(.bottom, 2); actiune(0, "play.fill", "Resume", Stil.aur) { j.continua() }; actiune(1, j.eRunda ? "flag.checkered" : "arrow.counterclockwise", j.eRunda ? "End run" : "Restart", Stil.cian) { j.deLaCapat() }; actiune(2, "house.fill", j.eRunda ? "Save & quit" : "Quit", Stil.cian) { j.iesi() } }.offset(y: 6)
        }
    }
    private func actiune(_ i: Int, _ s: String, _ t: String, _ c: Color, _ f: @escaping () -> Void) -> some View {
        Button(action: f) { HStack(spacing: 9) { Image(systemName: s).font(.system(size: 14, weight: .bold)).foregroundStyle(c).frame(width: 20); Text(t).font(Stil.litera(14, .bold)); Spacer(minLength: 0) }.padding(.horizontal, 15).frame(width: 160, height: 44).sticla(18, j.ales == i, c) }.buttonStyle(Apasat()).scaleEffect(j.ales == i ? 1 : 0.95).accessibilityLabel(t)
    }
    private var exercitiu: some View {
        ZStack {
            Umbra(sus: 0.7, jos: 0.2); VStack(spacing: 5) { Text("Reach the light").font(Stil.litera(14.5, .bold)); Text("turn the crown").font(.system(size: 12.5, weight: .medium)).foregroundStyle(Stil.cian) }.position(x: lat / 2, y: 66)
            HStack(spacing: 7) { ForEach(0..<3, id: \.self) { k in Circle().fill(k < j.atinse ? Stil.aur : .white.opacity(0.25)).frame(width: 7, height: 7) } }.position(x: lat / 2, y: 96)
            Far().position(x: j.tintaX, y: inalt - 24)
            Image(systemName: "chevron.compact.right").font(.system(size: 26, weight: .bold)).foregroundStyle(Stil.aur).scaleEffect(x: CGFloat(j.tinta), y: 1).position(x: lat / 2 + CGFloat(j.tinta) * 34, y: 150)
        }.allowsHitTesting(false).accessibilityIdentifier("exercitiu")
    }

    // MARK: ecranele ascunse
    private var diagnostic: some View {
        ZStack { Color.black.opacity(0.78); Inapoi { j.apasa(); j.mergi(.setari) }.position(x: 34, y: 32); Text("Tests").font(Stil.litera(14, .bold)).position(x: 100, y: 34)
            VStack(spacing: 7) { lat("3 minute test") { j.apasa(); j.incepeProba(180) }; lat("10 minute test") { j.apasa(); j.incepeProba(600) }; lat("Crown response") { j.masoaraCoroana() } }.offset(y: 24) }
    }
    private func lat(_ t: String, _ f: @escaping () -> Void) -> some View { Button(action: f) { Text(t).font(.system(size: 14, weight: .semibold)).frame(width: 172, height: 42).sticla(16) }.buttonStyle(Apasat()) }
    private var proba: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in HStack(spacing: 8) { Text("\(max(0, j.ramase)) s").font(Stil.litera(12, .bold)).monospacedDigit(); Button { j.gataProba() } label: { Text("Stop").font(.system(size: 12, weight: .bold)).foregroundStyle(Stil.rosu).frame(width: 74, height: 30).sticla(15, true, Stil.rosu) }.buttonStyle(Apasat()) }.position(x: 70, y: 30) }
    }
    private var raport: some View {
        ZStack { Color.black.opacity(0.85); Text(j.raport).font(.system(size: 12.5, weight: .medium)).multilineTextAlignment(.center).foregroundStyle(j.raport.hasPrefix("PASS") ? Color.green : .orange).position(x: lat / 2, y: 112).accessibilityIdentifier("raport"); Button { j.apasa(); j.mergi(.diagnostic) } label: { Text("Close").font(Stil.litera(13, .bold)).frame(width: 120, height: 34).sticla(17) }.buttonStyle(Apasat()).position(x: lat / 2, y: 216) }
    }
    private var coroana: some View {
        ZStack { Umbra(sus: 0.8, jos: 0); Inapoi { j.inchideMasuratoarea() }.position(x: 34, y: 32); Text("From crown to frame").font(.system(size: 11.5, weight: .semibold)).foregroundStyle(Stil.cian).position(x: lat / 2, y: 60)
            Text(j.intarziere).font(.system(size: 14, weight: .semibold)).monospacedDigit().multilineTextAlignment(.center).position(x: lat / 2, y: 98); Text(String(format: "%.2f", j.legat)).font(.system(size: 10)).foregroundStyle(Stil.stins).position(x: lat / 2, y: 134).accessibilityIdentifier("unitati") }
    }
    private var primit: some View {
        let p = j.primit ?? Progres()
        return ZStack { Color.black.opacity(0.8); VStack(spacing: 7) { Text("Progress from iPhone").font(Stil.litera(12.5, .bold)); HStack(spacing: 10) { Monede(n: p.monede); HStack(spacing: 3) { Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(Stil.aur); Text("\(p.steleTotal)").font(Stil.litera(12)) } }; Text("Replace the progress on this watch?").font(.system(size: 12)).foregroundStyle(Stil.stins).multilineTextAlignment(.center); lat("Replace") { j.accepta() }; lat("Keep mine") { j.refuza() } }.padding(.horizontal, 14) }
    }
}

/// Întuneric sus și jos, ca textul să se citească peste planetă.
private struct Umbra: View { let sus, jos: Double; var body: some View { LinearGradient(stops: [.init(color: .black.opacity(sus), location: 0), .init(color: .black.opacity(sus * 0.75), location: 0.24), .init(color: .clear, location: 0.42), .init(color: .clear, location: 0.60), .init(color: .black.opacity(jos), location: 1)], startPoint: .top, endPoint: .bottom).allowsHitTesting(false) } }
/// Statistică: bara obiectului și, cu alb, cât are cel echipat.
private struct Bara: View {
    let nume: String, v: Double, ref: Double?, text: String
    var body: some View {
        HStack(spacing: 6) { Text(nume).font(.system(size: 11, weight: .semibold)).foregroundStyle(Stil.stins).frame(width: 48, alignment: .leading)
            ZStack(alignment: .leading) { Capsule().fill(.white.opacity(0.16)); Capsule().fill(LinearGradient(colors: [Stil.cian.opacity(0.7), Stil.cian], startPoint: .leading, endPoint: .trailing)).frame(width: max(3, 92 * min(1, v))); if let ref { Capsule().fill(.white).frame(width: 2, height: 10).offset(x: 92 * min(1, ref) - 1) } }.frame(width: 92, height: 5)
            Text(text).font(Stil.litera(11, .bold)).monospacedDigit().foregroundStyle(ref.map { v > $0 + 0.001 ? Color(red: 0.45, green: 1, blue: 0.6) : v < $0 - 0.001 ? Stil.rosu : .white } ?? .white).frame(width: 30, alignment: .trailing) }.animation(Stil.alegere, value: v).accessibilityElement(children: .combine)
    }
}
private struct Cristale: View { let n: Int; var body: some View { HStack(spacing: 3) { Image(systemName: "diamond.fill").font(.system(size: 11)).foregroundStyle(LinearGradient(colors: [Color(red: 0.86, green: 0.72, blue: 1), Color(red: 0.55, green: 0.35, blue: 1)], startPoint: .top, endPoint: .bottom)); Text("\(n)").font(Stil.litera(12)).monospacedDigit() }.accessibilityElement().accessibilityLabel("\(n) crystals") } }
/// Un singur semn, când jucătorul își permite ceva nou.
/// O realizare primită: semnul ei, numele și cristalele aduse.
private struct Medalie: View { let r: Realizare; var body: some View { HStack(spacing: 6) { Image(systemName: r.simbol).font(.system(size: 12, weight: .bold)).foregroundStyle(Stil.aur); Text(r.nume).font(Stil.litera(12, .bold)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7); HStack(spacing: 2) { Text("+").font(Stil.litera(12)); Cristale(n: r.cristale) } }.frame(height: 28).accessibilityElement(children: .combine).accessibilityIdentifier("medalie") } }
private struct SemnHangar: View { let j: Joc; var body: some View { Button { j.apasa(); j.mergi(.hangar) } label: { HStack(spacing: 5) { Circle().fill(Stil.aur).frame(width: 6, height: 6); Text("New in the Hangar").font(.system(size: 11.5, weight: .semibold)); Image(systemName: "chevron.right").font(.system(size: 9, weight: .bold)) }.foregroundStyle(Stil.aur).frame(height: 28) }.buttonStyle(Apasat()) } }
/// `semn` = pagina unde este ceva nou: punctul ei este auriu.
private struct Puncte: View { let n, k: Int; var mic = false, semn: Int? = nil; var body: some View { HStack(spacing: mic ? 3.5 : 5) { ForEach(0..<n, id: \.self) { i in Capsule().fill(i == semn ? Stil.aur : .white.opacity(i == k ? 0.95 : 0.3)).frame(width: i == k ? (mic ? 10 : 13) : i == semn ? 7 : mic ? 4 : 5, height: i == semn ? 7 : mic ? 4 : 5) } }.accessibilityHidden(true) } }
private struct Far: View {
    @State private var mare = false
    var body: some View { ZStack { Circle().fill(RadialGradient(colors: [Stil.aur.opacity(0.75), Stil.aur.opacity(0.16), .clear], center: .center, startRadius: 1, endRadius: 34)).frame(width: 68, height: 68); Circle().strokeBorder(Stil.aur, lineWidth: 1.6).frame(width: 40, height: 40).scaleEffect(mare ? 1.08 : 0.94) }.onAppear { withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { mare = true } } }
}
private struct Incarcare: View {
    @State private var plin = false
    var body: some View { ZStack { Color.black; VStack(spacing: 2) { Text("STELLAR").font(Stil.litera(17, .bold)).tracking(3); Text("CROWN").font(Stil.litera(10, .medium)).tracking(5.5).foregroundStyle(Stil.cian) }; Capsule().fill(.white.opacity(0.14)).frame(width: 96, height: 2.5).overlay(alignment: .leading) { Capsule().fill(Stil.cian).frame(width: plin ? 90 : 6, height: 2.5) }.offset(y: 40) }.onAppear { withAnimation(.easeOut(duration: 1.6)) { plin = true } }.accessibilityLabel("Loading") }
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
                Text(v && ultim ? "The crown is yours" : v ? "Victory" : "Ship destroyed").font(Stil.litera(v && ultim ? 16 : v ? 18 : 15, .bold)).foregroundStyle(v && ultim ? Stil.aur : v ? .white : Stil.rosu)
                if v { HStack(spacing: 7) { ForEach(0..<3, id: \.self) { i in let da = i < pornite && i < r.stele; Image(systemName: "star.fill").font(.system(size: i == 1 ? 33 : 27)).foregroundStyle(da ? AnyShapeStyle(LinearGradient(colors: [Color(red: 1, green: 0.96, blue: 0.75), Stil.aur, Color(red: 0.95, green: 0.55, blue: 0.2)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(.white.opacity(0.16))).shadow(color: da ? Stil.aur.opacity(0.7) : .clear, radius: 7).scaleEffect(da ? 1 : 0.8).offset(y: i == 1 ? -3 : 0) } }.frame(height: 40).accessibilityElement().accessibilityLabel("\(r.stele) stars") }
                HStack(spacing: 12) { HStack(spacing: 2) { Text("+").font(Stil.litera(12)); Monede(n: monede) }; if j.cristaleNoi > 0 { HStack(spacing: 2) { Text("+").font(Stil.litera(12)); Cristale(n: j.cristaleNoi) } }; Text("\(r.scor)").font(Stil.litera(12)).monospacedDigit().foregroundStyle(j.record ? Stil.aur : Stil.stins) }
                Text(v && ultim ? "\(j.progres.steleTotal) of \(j.niveluri * 3) stars" : j.record ? "New record" : v ? String(format: "%.0f seconds", r.timp) : "\(r.distruse) enemies down").font(.system(size: 11.5, weight: .medium)).foregroundStyle(j.record && !ultim ? Stil.aur : Stil.stins)
                HStack(spacing: 8) {
                    Button { if v && ultim { j.apasa(); j.mergi(.trofee) } else { j.joaca(v ? j.nivel + 1 : j.nivel) } } label: { Text(v && ultim ? "Endless" : v ? "Next" : "Again").font(Stil.litera(14, .bold)).foregroundStyle(Stil.aur).frame(width: 122, height: 46).sticla(20, j.ales == 0, Stil.aur) }.buttonStyle(Apasat()).accessibilityIdentifier("mai departe")
                    Button { j.apasa(); j.mergi(.acasa) } label: { Image(systemName: "house.fill").font(.system(size: 16, weight: .semibold)).frame(width: 46, height: 46).sticla(20, j.ales == 1) }.buttonStyle(Apasat()).accessibilityLabel("Home")
                }.padding(.top, 5)
                if j.ajutor { Button { j.joaca(j.nivel, ajutor: true) } label: { Label("Try with +1 hull", systemImage: "cross.fill").font(.system(size: 12, weight: .semibold)).foregroundStyle(Stil.cian).frame(width: 176, height: 32).sticla(15, false) }.buttonStyle(Apasat()) } else if let m = j.medalii.last { Medalie(r: m) } else if j.nou != nil { SemnHangar(j: j) }
            }.offset(y: 8)
        }.task { withAnimation(.easeOut(duration: 0.5)) { monede = r.monede }; for k in 1...3 { try? await Task.sleep(for: .milliseconds(k == 1 ? 90 : 170)); if Task.isCancelled { return }; if k <= r.stele { withAnimation(Stil.alegere) { pornite = k }; j.steaua(k) } } }
    }
}
#endif
