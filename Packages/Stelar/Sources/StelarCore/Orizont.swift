import Foundation

/// Lumea 5: mareea gravitațională. Întâi se vede încotro va trage, apoi nava alunecă încet într-o parte; coroana o ține oricând pe loc.
public struct Maree: Sendable {
    public static let anunt = 1.3, urca = 0.6, scade = 0.7
    /// Cel mai mult cât alunecă nava, proiectilele inamice și monedele, în puncte pe secundă.
    public static let nava = 21.0, gloante = 7.0, monede = 60.0
    public var viu = false, t = 0.0, sens = 1.0, tine = 5.0
    /// Cu cât trage acum, −1…1; semnul spune direcția.
    public var trage: Double { guard viu else { return 0 }; let u = t - Self.anunt; return sens * min(Curba.lin(u / Self.urca), 1 - Curba.lin((u - Self.urca - tine) / Self.scade)) }
    /// Cât din anunț a trecut, 0…1; 0 când nu e nimic de anunțat.
    public var semn: Double { viu && t < Self.anunt ? t / Self.anunt : 0 }
    var gata: Bool { t > Self.anunt + Self.urca + tine + Self.scade }
    mutating func stinge() { if viu { tine = min(tine, max(0, t - Self.anunt - Self.urca)) } }
}

extension Inamic {
    /// Reaver: legănatul unui pendul agățat deasupra lui.
    static let brat = 48.0, deschidere = 0.92, bataie = 2.05
    var unghi: Double { Self.deschidere * sin(varsta * Self.bataie + faza) }
    /// Jos, în mijlocul legănatului, lama e întoarsă și miezul se vede.
    public var dezgolit: Bool { (stare == .tine || stare == .tinteste) && abs(unghi) < 0.26 }
    /// Cât se înclină lama: brațul rămâne îndreptat spre locul de care atârnă.
    public var inclinare: Double { stare == .tine || stare == .tinteste ? unghi : stare == .intra ? unghi * Curba.lin((t / durata - 0.6) / 0.4) : 0 }
    /// Pendulul trece prin punctul cel mai de jos exact acum.
    func trece(_ dt: Double) -> Bool { let a = varsta * Self.bataie + faza; return ((a - dt * Self.bataie) / .pi).rounded(.down) != (a / .pi).rounded(.down) }
    /// Cât trage un Sinkhole de salve.
    public static let palnie = 46.0
}

extension Lupta {
    /// Un Reaver lovit jos simte mult mai tare.
    static let dezgolitJos = 1.7
    public static let ecouDupa = 0.95

    mutating func pornesteMaree(_ sens: Double, tine: Double) { guard !maree.viu else { return }; maree = Maree(viu: true, t: 0, sens: sens, tine: tine); mareeSens = -sens; evenimente.append(.maree(sens, false)) }
    mutating func pasMaree(_ dt: Double) {
        if !maree.viu {
            // după ce Coroana Goală a deschis orizontul, o maree începe de cum se termină cealaltă, anunțată la fel
            if let b = boss, b.orizont, b.pas == .lupta { pornesteMaree(mareeSens, tine: 7); return }
            guard faza == .lupta, boss == nil, let p = nivel.maree, valUrmator > 0, valUrmator < nivel.valuri.count || viiInVal > 3 else { return }
            mareeDe += dt; if mareeDe > p { mareeDe = 0; pornesteMaree(mareeSens, tine: nivel.nr % 25 < 13 ? 4.2 : 5.4) }; return
        }
        let inainte = maree.t; maree.t += dt; if inainte < Maree.anunt, maree.t >= Maree.anunt { evenimente.append(.maree(maree.sens, true)) }
        if faza == .victorie || faza == .infrangere || (boss != nil && boss!.pas != .lupta) { maree.stinge() }
        if maree.gata { maree.viu = false; maree.t = 0; return }
        let k = maree.trage; guard k != 0, faza == .lupta else { return }
        let x = nava.x; nava.x = clamp(x + k * Maree.nava * dt, Ecran.margine, Ecran.w - Ecran.margine); nava.xInainte += nava.x - x
        for i in gloante.indices where gloante[i].viu && gloante[i].sta <= 0 { gloante[i].p.x += k * Maree.gloante * dt }
        for i in prada.indices where prada[i].viu { prada[i].v.x += k * Maree.monede * 2.4 * dt }
    }

    /// Binary: doi inamici care se rotesc unul în jurul celuilalt.
    func dansPereche(_ i: Int) -> V2 {
        let e = inamici[i]; guard e.legat >= 0 else { return e.loc }; let o = inamici[e.legat].loc, c = (e.loc + o) * 0.5, prim = i < e.legat, a = timp * 2.3 + Double(min(i, e.legat)) * 1.9 + (prim ? 0 : .pi)
        return c + V2(cos(a) * 15, sin(a) * 11)
    }
    public func perechi(_ f: (Inamic, Inamic) -> Void) { let t = cat.tip("pereche"); for i in inamici.indices where inamici[i].viu && inamici[i].tip == t && inamici[i].legat > i && inamici[i].asteapta <= 0 { let b = inamici[inamici[i].legat]; if b.viu, b.asteapta <= 0, (b.p - inamici[i].p).length < 70 { f(inamici[i], b) } } }
    /// Perechea s-a rupt: cel rămas scapă din orbită. Clipește, apoi plonjează o singură dată.
    mutating func rupePereche(_ i: Int) {
        let j = inamici[i].legat; guard j >= 0, inamici[j].viu, inamici[j].legat == i else { return }
        let q = dansPereche(j); inamici[j].legat = -1; inamici[j].loc = q; inamici[j].scapat = true; if inamici[j].stare == .tine || inamici[j].stare == .tinteste { inamici[j].stare = .tinteste; inamici[j].t = 0 }; evenimente.append(.scapa(inamici[j].p))
    }
    /// Echo: unde a tras rămâne o umbră, iar umbra trage la fel, puțin mai târziu.
    mutating func pasEcou(_ e: inout Inamic, _ d: TipInamic, _ dt: Double) {
        guard e.umbraT >= 0 else { return }; e.umbraT += dt
        if e.umbraT >= Self.ecouDupa { e.umbraT = -1; if faza == .lupta { trageInamic(e.umbra + V2(0, -d.raza), e.umbraV); evenimente.append(.ecou(e.umbra)) } }
    }
    /// Sinkhole: salvele care trec pe lângă el se curbează spre el. Rachetele și ce este prea greu își văd de drum.
    mutating func curbeaza(_ g: inout Glont, _ dt: Double) {
        for k in palnii { let e = inamici[k]; guard e.expus else { continue }; let q = e.p - g.p, l = q.length; if l < Inamic.palnie, l > 3 { let v = g.v.length; g.v = (g.v + q * (1 / l) * (1500 * (1 - l / Inamic.palnie) + 500) * dt).unit * v } }
    }
    /// Doborât, se prăbușește în el însuși: îi trage pe vecini înăuntru și îi strivește.
    mutating func prabuseste(_ e: Inamic) { guard adancime < 3 else { return }; adancime += 1; vartej(e.p, 4.2 * nivel.viata); adancime -= 1 }

    /// O roată de foc: proiectilele înconjoară bossul și se desprind pe tangentă, măturând ecranul.
    mutating func trageOrbita(_ c: V2, _ r: Double, iese a: Double, sens s: Double, _ v: Double) {
        let w = v / r, a0 = a - s * .pi / 2 - s * w * 1.3, u = a0 + s * .pi / 2; trageInamic(c + V2(cos(a0), sin(a0)) * r, V2(cos(u), sin(u)) * v, coti: s * w)
    }
}
