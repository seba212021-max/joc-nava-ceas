import Foundation

/// Joacă toată Cariera pe hârtie, ca să se vadă dacă banii ajung: cât se repetă, când vine fiecare lucru nou, ce strategie câștigă prea ușor.
public struct Simulare: Sendable {
    public enum Stil: String, CaseIterable, Sendable { case cumparaTot, oNava, multEndless }
    public struct Raport: Sendable {
        public var stil = Stil.cumparaTot, incercari = 0, repetate = 0, castigat = 0, cheltuit = 0, ramas = 0, nave = 1, arme = 1, ultimate = 1, primul: [String: Int] = [:], minute = 0.0, golMaxim = 0, treptelePline = 0.0
        /// Partea din încercări făcută doar ca să adune bani sau după o înfrângere.
        public var repetare: Double { Double(repetate) / Double(max(1, incercari)) }
    }
    /// Viața inamicilor față de nivelul 1. De aici se compun nivelurile; urmărește puterea unui jucător care își cumpără lucrurile la timp.
    public static func duritate(_ n: Int) -> Double {
        let p: [(Double, Double)] = [(1, 1), (20, 1.18), (50, 1.65), (100, 2.4), (200, 3.9), (300, 5.4), (400, 7.0), (500, 8.6)]; let x = Double(n)
        for k in 1..<p.count where x <= p[k].0 { let u = (x - p[k - 1].0) / (p[k].0 - p[k - 1].0); return p[k - 1].1 * pow(p[k].1 / p[k - 1].1, u) }; return p.last!.1
    }
    /// Cât lovește echipamentul față de nava de început.
    static func putere(_ s: TipNava, _ d: Int, _ a: Int, arma: Int, treaptaArma: Int, ultimata: Int) -> Double { s.damage * s.atac * Economie.efect(d, .damage) * Economie.efect(a, .atac) * (1 + 0.06 * Double(arma)) * (1 + 0.035 * Double(treaptaArma)) * (1 + 0.02 * Double(ultimata)) }

    /// Echipamentul cu care ajunge un jucător la fiecare nivel, de la 1 la `la`: ce și-a cumpărat până atunci din banii câștigați.
    public static func echipamente(_ stil: Stil = .cumparaTot, seed: UInt64, la: Int, cat: Catalog = .comun) -> [Echipare] { var L: [Echipare] = []; _ = ruleaza(stil, seed: seed, cat: cat, la: la) { L.append($0) }; return L }
    /// Puterea unui echipament față de nava de la început.
    public static func putere(_ e: Echipare, _ c: Catalog = .comun) -> Double { putere(c.nava(e.nava), e.damage, e.atac, arma: c.arme.firstIndex { $0.id == e.arma } ?? 0, treaptaArma: e.armaTreapta, ultimata: 0) }
    public static func ruleaza(_ stil: Stil, seed: UInt64 = 1, cat: Catalog = .comun, la: Int = 500, nou: ((Echipare) -> Void)? = nil) -> Raport {
        var z = Zar(seed), r = Raport(), bani = 0.0, nava = 0, arma = 0, ult = 0, tr = [Int](repeating: 0, count: 4), gr = [Int](repeating: 0, count: 4), ta = 0, tu = 0, n = 1, gol = 0, esecuri = 0; r.stil = stil
        let nave = cat.nave.filter { $0.nivel == nil && $0.trofeu == nil }
        func acum() -> Double { putere(nave[nava], tr[0], tr[1], arma: arma, treaptaArma: ta, ultimata: ult) }
        let ultimate = cat.ultimate.filter { $0.nivel == nil && $0.trofeu == nil }; var spus = 0
        while n <= la, r.incercari < 6000 {
            if n > spus, let nou { spus = n; var e = Echipare(nava: nave[nava].id, arma: cat.arme[arma].id, ultimata: ultimate[ult].id); e.damage = tr[0]; e.atac = tr[1]; e.viata = tr[2]; e.magnet = tr[3]; e.armaTreapta = ta; nou(e) }
            // șansa: egală cu 86% când puterea este cât cere nivelul; bossul este mai greu
            let boss = (n - 1) % 5 == 4, k = log2(acum() / duritate(n)) * 2.4 + 1.95 - (boss ? 0.5 : 0) + Double(min(3, esecuri)) * 0.35 + Double(tr[2]) * 0.03, reusit = z.unit() < 1 / (1 + exp(-k)), rec = Economie.recompensa(nivel: n)
            r.incercari += 1; r.minute += boss ? 1.6 : 0.95; let plus = reusit ? rec * z.range(1.2, 1.6) : rec * z.range(0.25, 0.6); bani += plus; r.castigat += Int(plus)
            if reusit { n += 1; esecuri = 0 } else { r.repetate += 1; esecuri += 1 }
            // Endless: o rundă plătește puțin mai bine pe minut decât Cariera, dar nu te duce înainte
            if z.unit() < (stil == .multEndless ? 0.45 : 0.12) { let e = Economie.recompensa(nivel: max(1, n / 5 * 5 + 1)) * z.range(2.2, 3.6); bani += e; r.castigat += Int(e); r.minute += 3 }
            let inainte = r.cheltuit; cumpara(&r, &bani, stil, nave, cat, &nava, &arma, &ult, &tr, &gr, &ta, &tu, n); gol = r.cheltuit == inainte ? gol + 1 : 0; r.golMaxim = max(r.golMaxim, gol)
        }
        r.ramas = Int(bani); r.nave = nava + 1; r.arme = arma + 1; r.ultimate = ult + 1; r.treptelePline = Double(tr.reduce(0, +)) / 80; return r
    }
    private static func cumpara(_ r: inout Raport, _ bani: inout Double, _ stil: Stil, _ nave: [TipNava], _ cat: Catalog, _ nava: inout Int, _ arma: inout Int, _ ult: inout Int, _ tr: inout [Int], _ gr: inout [Int], _ ta: inout Int, _ tu: inout Int, _ n: Int) {
        let ultimate = cat.ultimate.filter { $0.nivel == nil && $0.trofeu == nil }
        func plata(_ c: Int, _ ce: String?) { bani -= Double(c); r.cheltuit += c; if let ce, r.primul[ce] == nil { r.primul[ce] = n } }
        for _ in 0..<12 {
            // o navă nouă primește înapoi 80% din ce s-a pus în cea veche
            if stil != .oNava, nava + 1 < nave.count, bani >= Double(nave[nava + 1].pret) {
                var inapoi = 0.0; for b in 0..<4 { for k in gr[b]..<max(gr[b], tr[b]) { inapoi += Double(Economie.costNava(nava, treapta: k + 1)) * Economie.vanzare } }; plata(nave[nava + 1].pret, "nava"); bani += inapoi; r.cheltuit -= Int(inapoi); nava += 1; tr = tr.map(Economie.mostenire); gr = tr; continue
            }
            if ult + 1 < ultimate.count, bani >= Double(ultimate[ult + 1].pret) * (stil == .oNava ? 1.5 : 1) { plata(ultimate[ult + 1].pret, "ultimata"); ult += 1; tu = 0; continue }
            if arma + 1 < 8, bani >= Double(cat.arme[arma + 1].pret) * (stil == .oNava ? 1.5 : 1) { plata(cat.arme[arma + 1].pret, "arma"); arma += 1; ta = 0; continue }
            // apoi cea mai ieftină treaptă, păstrând o parte din bani pentru următoarea deblocare
            let b = (0..<4).min { tr[$0] * [3, 3, 5, 6][$0] < tr[$1] * [3, 3, 5, 6][$1] }!, c = tr[b] < 20 ? Economie.costNava(nava, treapta: tr[b] + 1) : .max, w = ta < 10 ? Economie.costArma(ta + 1) : .max, tine = stil == .oNava ? 1.0 : 0.22
            if c <= w, c != .max, Double(c) <= bani * tine { plata(c, "treapta"); tr[b] += 1; continue }; if w != .max, Double(w) <= bani * tine { plata(w, "treapta"); ta += 1; continue }; if c != .max, Double(c) <= bani * tine { plata(c, "treapta"); tr[b] += 1; continue }
            return
        }
    }
}
