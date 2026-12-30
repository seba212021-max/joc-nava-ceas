import Foundation
import Testing
@testable import StelarCore

/// Inamicii lumii 2: ce face fiecare și că rămâne corect față de jucător.
@Suite struct CenturaTests {
    private func lupta(_ tip: String, _ nr: Int, _ arma: String = "impuls", forma: String = "linie") -> Lupta {
        var q = Catalog.comun.nivel(1); q.viata = 1; q.foc = 1; q.valuri = [Val(tip: tip, nr: nr, forma: forma, intrare: "sus", ritm: 0.05, y: 186, plonjeu: 0, pana: 0)]
        return Lupta(nivel: 1, echipare: Echipare(arma: arma), cat: Catalog.comun.cu(niveluri: [q]))
    }
    private func ruleaza(_ l: inout Lupta, _ s: Double, _ f: (inout Lupta) -> Void) { for _ in 0..<Int(s * 60) { l.nava.invulnerabil = 1; l.pas(); f(&l); l.evenimente.removeAll(keepingCapacity: true) } }
    /// Ține nava sub primul inamic viu.
    private func subPrimul(_ l: inout Lupta) { if let e = l.inamici.first(where: { $0.expus }) { l.nava.x = e.p.x } }

    @Test func oglindaIntoarceSalveleInLaturiDoarCatEsteRidicata() {
        var l = lupta("oglinda", 2), intoarse = 0, ranit = 0, sus = 0, jos = 0
        ruleaza(&l, 12) { q in
            for i in q.inamici.indices where q.inamici[i].viu { if q.inamici[i].stare == .tine { if q.inamici[i].reflecta { sus += 1 } else { jos += 1 } }
                if q.inamici[i].lovit < 0.001 { ranit += 1; #expect(!q.inamici[i].reflecta || q.inamici[i].oglinda < 0.6) }; q.inamici[i].viata = 50; q.inamici[i].viataMax = 50 }
            for e in q.evenimente { if case .oglinda = e { intoarse += 1 } }
            for t in q.trageri where t.viu && t.reflectat { #expect(t.v.y > 0 && abs(t.v.x) > 200) }; self.subPrimul(&q)
        }
        #expect(intoarse > 5 && ranit > 20, "\(intoarse) întoarse, \(ranit) lovituri"); #expect(sus > 0 && jos > sus, "mai mult timp vulnerabilă decât cu oglinda sus")
    }
    @Test func piatraSeSpargeSiPlonjeaza() {
        var l = lupta("geoda", 1), spart = -1.0, plonjeaza = -1.0
        ruleaza(&l, 14) { q in for e in q.evenimente { if case .piatra = e { spart = q.timp } }; q.inamici[0].viata = 9; if q.inamici[0].stare == .plonjeaza { if plonjeaza < 0 { plonjeaza = q.timp } } else if spart < 0 { self.subPrimul(&q) } }
        #expect(spart > 0 && plonjeaza > spart && plonjeaza - spart < 1.2, "\(spart), \(plonjeaza)"); #expect(l.inamici[0].scut == 0 && l.inamici[0].scutMax == 0, "piatra nu se reface")
    }
    @Test func proiectilulPrismeiSeDesfaceSusInTrei() {
        var l = lupta("prisma", 1), n = 0
        ruleaza(&l, 16) { q in q.nava.racire = 1; for e in q.evenimente { if case .prisma(let p) = e { n += 1; #expect(p.y > Lupta.rupere - 4 && p.y < Lupta.rupere); #expect(q.gloante.filter { $0.viu && abs($0.p.y - p.y) < 3 }.count == 3) } } }
        #expect(n >= 1)
    }
    @Test(arguments: ["impuls", "laser"]) func razaDintreLinkeriOpresteSalvaSiIiRaneste(_ arma: String) {
        // întâi, cu viață cât să se vadă raza: fiecare lovitură în ea îi atinge pe amândoi, la fel
        var l = lupta("legat", 2, arma), raze = 0, r = 0; let V = 400.0
        ruleaza(&l, 8) { q in
            if q.timp < 3 { q.nava.racire = 1; for i in q.inamici.indices where q.inamici[i].viu { q.inamici[i].viata = V; q.inamici[i].viataMax = V } }
            var m = -1.0; q.legaturi { a, b in m = (a.p.x + b.p.x) / 2 }; if m > 0 { raze += 1; q.nava.x = m }; for e in q.evenimente { if case .legatura = e { r += 1 } }
        }
        // cel mult un glonț plecat înainte ca nava să ajungă sub rază îl poate lovi direct pe unul dintre ei
        let L = l.inamici.filter(\.viu); #expect(L.count == 2 && raze > 240 && r > 8, "\(raze) cadre legate, \(r) lovituri"); #expect(L.allSatisfy { $0.viata < V - 3 && abs($0.viata - L[0].viata) < 1.01 }, "\(L.map(\.viata))")
        // apoi cu viața adevărată: tragi doar în rază și cad amândoi
        l = lupta("legat", 2, arma); ruleaza(&l, 12) { q in if q.timp < 3 { q.nava.racire = 1 }; var m = -1.0; q.legaturi { a, b in m = (a.p.x + b.p.x) / 2 }; if m > 0 { q.nava.x = m } }
        #expect(l.distruse >= 2, "\(l.distruse) distruși")
    }
    /// Focul fiecărui tip nou lasă mereu un drum.
    @Test(arguments: ["oglinda", "geoda", "prisma", "legat"]) func ramaneUnDrum(_ tip: String) {
        for s in 1...3 { var l = lupta(tip, 8, forma: ["arc", "v", "doua"][s - 1]), d = LumeaTests.Drum(), t = 0; ruleaza(&l, 40) { q in q.nava.racire = 1; t += 1; if t % 3 == 0 { d.pas(q) } }; #expect(d.blocat == 0, "\(tip): de \(d.blocat) ori") }
    }
}
