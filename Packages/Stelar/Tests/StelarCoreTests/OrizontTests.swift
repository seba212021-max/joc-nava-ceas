import Foundation
import Testing
@testable import StelarCore

/// Lumea 5: mareea se anunță, trage încet și nu învinge niciodată coroana; fiecare inamic nou își ține promisiunea.
@Suite struct OrizontTests {
    static let c = Catalog.comun
    private func lupta(_ tip: String, _ nr: Int = 1, maree: Double? = nil, viata: Double = 1) -> Lupta {
        var q = Self.c.nivel(1); q.maree = maree; q.viata = viata; q.foc = 1; q.valuri = [Val(tip: tip, nr: nr, forma: "linie", intrare: "sus", ritm: 0.09, y: 190, plonjeu: 0, pana: 0), Val(tip: "roi", nr: 1, forma: "linie", intrare: "sus", ritm: 0.09, y: 190, plonjeu: 0, pana: 0)]
        return Lupta(nivel: 1, cat: Self.c.cu(niveluri: [q]), seed: 4)
    }
    private func ruleaza(_ l: inout Lupta, _ s: Double, _ f: (inout Lupta) -> Void = { _ in }) { for _ in 0..<Int(s * 60) { l.nava.invulnerabil = 1; for i in l.trageri.indices { l.trageri[i].viu = false }; l.pas(); f(&l); l.evenimente.removeAll(keepingCapacity: true) } }

    /// Un anunț de peste o secundă, apoi o alunecare lină în direcția arătată; direcția se schimbă de la o maree la alta.
    @Test func mareeaSeAnuntaApoiTrage() {
        var l = lupta("tunar", 3, maree: 6), semne: [(Double, Double)] = [], trage: [(Double, Double)] = [], mutata = 0.0, x = l.nava.x, vmax = 0.0
        ruleaza(&l, 40) { q in for e in q.evenimente { if case .maree(let s, let t) = e { if t { trage.append((q.timp, s)) } else { semne.append((q.timp, s)) } } }; let d = q.nava.x - x; x = q.nava.x; vmax = max(vmax, abs(d) * 60); if q.maree.semn > 0 { #expect(abs(d) < 1e-9, "în timpul anunțului nava stă") }; if d != 0 { mutata += abs(d); #expect(d * q.maree.sens > 0) } }
        #expect(semne.count >= 2 && trage.count >= 2 && mutata > 60 && vmax <= Maree.nava + 0.01, "\(semne.count) \(mutata) \(vmax)"); for (a, b) in zip(semne, trage) { #expect(b.0 - a.0 > 1.2 && a.1 == b.1) }; for (a, b) in zip(semne, semne.dropFirst()) { #expect(a.1 == -b.1) }
    }
    /// O zecime de tură de coroană pe secundă ține nava pe loc împotriva mareei, iar mișcarea coroanei rămâne exact cea cerută.
    @Test func coroanaInvingeMareea() {
        #expect(Maree.nava / 3.2 < 60); var a = lupta("tunar", 2), b = lupta("tunar", 2, maree: 5); ruleaza(&a, 8); ruleaza(&b, 8); let xa = a.nava.x, xb = b.nava.x; let s = xb > 104 ? -20.0 : 20; a.muta(s); b.muta(s); #expect(abs((a.nava.x - xa) - (b.nava.x - xb)) < 1e-9)
    }
    @Test func perecheaRuptaScapa() {
        var l = lupta("pereche", 2, viata: 4); ruleaza(&l, 5); let V = l.inamici.indices.filter { l.inamici[$0].viu && l.inamici[$0].legat >= 0 }; #expect(V.count == 2); var p = 0; l.perechi { _, _ in p += 1 }; #expect(p == 1)
        var dmin = 999.0, dmax = 0.0; ruleaza(&l, 3) { q in let d = (q.inamici[V[0]].p - q.inamici[V[1]].p).length; dmin = min(dmin, d); dmax = max(dmax, d) }; #expect(dmin > 18 && dmax < 34, "\(dmin) \(dmax)")
        l.raneste(V[0], 9999, l.inamici[V[0]].p); #expect(!l.inamici[V[0]].viu && l.inamici[V[1]].scapat); var plonjat = false; ruleaza(&l, 5) { q in if q.inamici[V[1]].viu, q.inamici[V[1]].p.y < 90 { plonjat = true } }; #expect(plonjat, "cel rămas plonjează")
    }
    /// Umbra unui Echo trage din același loc, la aceeași întârziere de fiecare dată.
    @Test func umbraTrageLaFel() {
        var l = lupta("rasunet", 1, viata: 50), foc: [(Double, V2)] = [], ecou: [(Double, V2)] = []
        ruleaza(&l, 20) { q in for e in q.evenimente { if case .focInamic(let p) = e { foc.append((q.timp, p)) }; if case .ecou(let p) = e { ecou.append((q.timp, p)) } } }
        #expect(ecou.count >= 2); for e in ecou { #expect(foc.contains { abs(e.0 - $0.0 - Lupta.ecouDupa) < 0.06 && ($0.1 - e.1).length < 12 }, "\(e)") }
    }
    /// Un Sinkhole curbează salvele, iar când cade îi strivește pe cei din jur.
    @Test func palniaCurbeazaSiStrange() {
        var l = lupta("palnie", 1, viata: 80); ruleaza(&l, 6); let i = l.inamici.firstIndex { $0.viu }!, p = l.inamici[i].p; var g = Glont(viu: true, p: V2(p.x - 30, p.y - 25), v: V2(0, 300)); for _ in 0..<8 { l.pas(); l.nava.invulnerabil = 1; l.curbeaza(&g, 1.0 / 60) }; #expect(g.v.x > 8 && abs(g.v.length - 300) < 1, "\(g.v)")
        var h = Glont(viu: true, p: V2(p.x - 70, p.y), v: V2(0, 300)); l.curbeaza(&h, 1.0 / 60); #expect(h.v.x == 0, "de departe nu trage")
    }
    /// Un Reaver lovit în mijlocul legănatului simte mai tare.
    @Test func secerataJosSimteMaiTare() {
        var l = lupta("secera", 1, viata: 200), jos: Double?, sus: Double?; ruleaza(&l, 5); let i = l.inamici.firstIndex { $0.viu }!
        ruleaza(&l, 8) { q in let v = q.inamici[i].viata, d = q.inamici[i].dezgolit; if d && jos == nil || !d && sus == nil && q.inamici[i].stare == .tine { q.raneste(i, 1, q.inamici[i].p); if d { jos = v - q.inamici[i].viata } else { sus = v - q.inamici[i].viata } } }
        #expect(jos != nil && sus != nil && jos! > sus! * 1.5, "\(String(describing: jos)) \(String(describing: sus))")
    }
    @Test(arguments: ["pereche", "rasunet", "palnie", "secera"]) func inamiciiLasaMereuUnDrum(_ tip: String) {
        for m in [nil, 5.0] { var l = lupta(tip, 8, maree: m), d = LumeaTests.Drum(), t = 0; ruleaza(&l, 40) { q in t += 1; if t % 3 == 0 { d.pas(q) } }; #expect(d.blocat == 0, "\(tip): de \(d.blocat) ori") }
    }
    @Test func lumeaACinceaAreRegulileEi() {
        let L = Self.c.niveluri.filter { $0.nr > 400 }; #expect(L.count == 100 && L.filter { $0.maree != nil }.count >= 75 && L.allSatisfy { (8...16).contains($0.maree ?? 10) }); #expect(Self.c.niveluri.allSatisfy { $0.nr > 400 || $0.maree == nil })
        for t in ["pereche", "rasunet", "palnie", "secera"] { #expect(L.filter { $0.valuri.contains { $0.tip == t } }.count >= 25, "\(t)") }
        #expect(LumeaTests.atacuriNoi(5) == ["epave", "prabusire", "ecouri", "curbura", "inele", "gemeni", "maree", "orizont"])
    }
    /// Coroana Goală schimbă regula: în ultima fază mareea nu se mai oprește, doar își schimbă direcția.
    @Test func ultimulBossTineMareeaPornita() {
        var l = Lupta(nivel: 500, seed: 3), r = Robot(.bun, seed: 3), n = 0, cu = 0, st = 0, dr = 0
        for _ in 0..<(60 * 170) { l.nava.invulnerabil = 1; let a = r.pas(l); l.muta(a.dx); l.pas(); if var b = l.boss, b.pas == .lupta { b.faza = 2; b.viata = max(b.viata, b.viataMax * 0.2); l.boss = b; if l.boss!.orizont { n += 1; if l.maree.viu { cu += 1 }; if l.maree.trage > 0.5 { dr += 1 }; if l.maree.trage < -0.5 { st += 1 } } }; l.evenimente.removeAll(); if n > 1800 { break } }
        #expect(n > 1800 && Double(cu) > Double(n) * 0.85 && st > 200 && dr > 200, "\(n) \(cu) \(st) \(dr)"); l.boss!.pas = .mort; l.boss!.t = 0; for _ in 0..<150 { l.pas() }; #expect(l.maree.trage == 0)
    }
    @Test func endlessTrecePrinOrizont() {
        #expect((0..<60).allSatisfy { Endless.zona($0, nivel: 400) < 16 }); #expect(Set((0..<80).map { Endless.zona($0, nivel: 500) }) == Set(0..<20))
        for k in 0..<30 { let n = Endless.sector(k, samanta: 5, putere: 2, nivel: 500).0, z = Endless.zona(k, nivel: 500) / 4; #expect((n.maree != nil) == (z == 4)) }
    }
}
