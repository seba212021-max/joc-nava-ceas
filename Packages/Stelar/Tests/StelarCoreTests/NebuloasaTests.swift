import Foundation
import Testing
@testable import StelarCore

/// Lumea 4: ceața ascunde inamicii, dar niciodată proiectilele; se risipește când tragi prin ea și crește la loc.
@Suite struct NebuloasaTests {
    static let c = Catalog.comun
    private func lupta(_ tip: String, _ nr: Int = 1, nori: Int? = nil, viata: Double = 1, intrare: String = "sus") -> Lupta {
        var q = Self.c.nivel(1); q.nori = nori; q.viata = viata; q.foc = 1; q.valuri = [Val(tip: tip, nr: nr, forma: "linie", intrare: intrare, ritm: 0.09, y: 190, plonjeu: 0, pana: 0), Val(tip: "roi", nr: 1, forma: "linie", intrare: "sus", ritm: 0.09, y: 190, plonjeu: 0, pana: 0)]
        return Lupta(nivel: 1, cat: Self.c.cu(niveluri: [q]), seed: 4)
    }
    /// Lupta merge, dar nava nu trage și nu poate fi lovită.
    private func ruleaza(_ l: inout Lupta, _ s: Double, _ f: (inout Lupta) -> Void = { _ in }) { for _ in 0..<Int(s * 60) { l.nava.invulnerabil = 1; for i in l.trageri.indices { l.trageri[i].viu = false }; l.pas(); f(&l); l.evenimente.removeAll(keepingCapacity: true) } }

    @Test func norulSeRisipesteSiCresteLaLoc() {
        var l = lupta("tunar", 3, nori: 1); ruleaza(&l, 4); #expect(l.nori.filter { $0.viu }.count == 1 && l.nori[0].des > 0.98)
        var r = 0; for _ in 0..<8 { l.rareste(l.nori[0].p, 0.15); for e in l.evenimente { if case .risipit = e { r += 1 } }; l.evenimente.removeAll() }; #expect(l.nori[0].des == 0 && r == 1, "se anunță o singură dată")
        ruleaza(&l, 1.2); #expect(l.nori[0].des == 0, "nu crește imediat"); ruleaza(&l, 7); #expect(l.nori[0].des > 0.8)
    }
    /// Cine se pregătește să tragă iese la vedere înainte de foc.
    @Test func dinCeataNuSeTrageNevazut() {
        for tip in ["tunar", "meduza", "balon", "pandar"] {
            var l = lupta(tip, 5, nori: 3, intrare: "nor"), rau = 0, trase = 0
            ruleaza(&l, 25) { q in for e in q.evenimente { if case .focInamic(let p) = e { trase += 1; if let k = q.inamici.filter({ $0.viu }).min(by: { ($0.p - p).length < ($1.p - p).length }), k.ascuns { rau += 1 } } } }
            #expect(trase > 0 && rau == 0, "\(tip): \(rau) din \(trase)")
        }
    }
    @Test func ultimataImprastieCeata() { var l = lupta("tunar", 3, nori: 3); ruleaza(&l, 4); l.imprastieNorii(); #expect(l.nori.allSatisfy { !$0.viu || $0.des == 0 }) }
    @Test func puferulLasaUnNor() {
        var l = lupta("balon"); ruleaza(&l, 5); let i = l.inamici.firstIndex { $0.viu }!, p = l.inamici[i].p; l.raneste(i, 999, p); #expect(!l.inamici[i].viu); let n = l.nori.first { $0.viu }; #expect(n != nil && (n!.p - p).length < 12); ruleaza(&l, 11); #expect(l.nori.allSatisfy { !$0.viu }, "norul lui trece")
    }
    /// Un Lurker scufundat simte puțin; rămas fără nor, mai mult decât oricine.
    @Test func panditorulSeAscunde() {
        var l = lupta("pandar", 1, nori: 1, viata: 50); ruleaza(&l, 6); let i = l.inamici.firstIndex { $0.viu }!; var jos: Double?, sus: Double?
        ruleaza(&l, 10) { q in let e = q.inamici[i]; if e.viu, e.ascuns, jos == nil { q.raneste(i, 1, e.p); jos = e.viata - q.inamici[i].viata } }; l.imprastieNorii(); for k in l.nori.indices { l.nori[k].viu = false }
        ruleaza(&l, 2) { q in let e = q.inamici[i]; if e.viu, e.ceata <= 0, sus == nil { q.raneste(i, 1, e.p); sus = e.viata - q.inamici[i].viata } }
        #expect(jos != nil && sus != nil && sus! > jos! * 2, "\(String(describing: jos)), \(String(describing: sus))")
    }
    /// Tiparii merg unul după altul, iar foc deschide doar primul.
    @Test func tipariiMergInSir() {
        var l = lupta("tipar", 8); ruleaza(&l, 6); let V = l.inamici.indices.filter { l.inamici[$0].viu && l.inamici[$0].tip == l.inamici[0].tip }; #expect(V.filter { l.capDeSir($0) }.count == 1)
        var maxim = 0.0, L = Ecran.w, H = 0.0; ruleaza(&l, 8) { q in for (a, b) in zip(V, V.dropFirst()) where q.inamici[a].viu && q.inamici[b].viu { maxim = max(maxim, (q.inamici[a].p - q.inamici[b].p).length) }; for k in V { L = min(L, q.inamici[k].p.x); H = max(H, q.inamici[k].p.x) } }
        #expect(maxim < 60 && L > 8 && H < Ecran.w - 8 && H - L > 130, "\(maxim) \(L) \(H)")
    }
    @Test(arguments: ["meduza", "balon", "pandar", "tipar"]) func inamiciiLasaMereuUnDrum(_ tip: String) {
        for s in [1, 2, 3] { var l = lupta(tip, 8, nori: s), d = LumeaTests.Drum(), t = 0; ruleaza(&l, 40) { q in t += 1; if t % 3 == 0 { d.pas(q) } }; #expect(d.blocat == 0, "\(tip): de \(d.blocat) ori") }
    }
    @Test func lumeaAPatraAreRegulileEi() {
        let L = Self.c.niveluri.filter { $0.nr > 300 && $0.nr <= 400 }; #expect(L.filter { $0.nori != nil }.count >= 85 && L.allSatisfy { (1...3).contains($0.nori ?? 1) }); #expect(Self.c.niveluri.allSatisfy { (301...400).contains($0.nr) || $0.nori == nil })
        for t in ["meduza", "balon", "pandar", "tipar"] { #expect(L.filter { $0.valuri.contains { $0.tip == t } }.count >= 25, "\(t)") }
        #expect(LumeaTests.atacuriNoi(4) == ["tentacule", "momeala", "solzi", "puls", "petale", "ceata", "icre"])
    }
    /// Nebuloasa Vie schimbă regula: se învelește în ceață, iar ce trece prin ea lovește mai slab până când o risipești.
    @Test func ultimulBossSeInvelesteInCeata() {
        var l = Lupta(nivel: 400, seed: 3), r = Robot(.bun, seed: 3), vazute = 0, risipite = 0
        for _ in 0..<(60 * 170) { l.nava.invulnerabil = 1; let a = r.pas(l); l.muta(a.dx); l.pas(); if var b = l.boss, b.pas == .lupta { b.faza = 2; b.viata = max(b.viata, b.viataMax * 0.2); l.boss = b; if l.nori.contains(where: { $0.viu && $0.alBossului && $0.des > 0.5 }) { vazute += 1 }; for e in l.evenimente { if case .risipit = e { risipite += 1 } } }; l.evenimente.removeAll(); if vazute > 900 { break } }
        #expect(vazute > 900 && risipite > 0, "\(vazute) \(risipite)"); l.boss!.pas = .mort; l.boss!.t = 0; for _ in 0..<100 { l.pas() }; #expect(l.nori.allSatisfy { !$0.viu })
    }
    @Test func endlessTrecePrinNebuloasa() {
        #expect((0..<60).allSatisfy { Endless.zona($0, nivel: 300) < 12 }); #expect(Set((0..<60).map { Endless.zona($0, nivel: 400) }) == Set(0..<16))
        for k in 0..<30 { let n = Endless.sector(k, samanta: 5, putere: 2, nivel: 400).0, z = Endless.zona(k, nivel: 400) / 4; #expect((n.nori != nil) == (z == 3)) }
    }
}
