import Foundation
import Testing
@testable import StelarCore

/// Lumea 2: cristalele reflectă proiectilele după fețele lor, la fel la fiecare încercare.
@Suite struct CristaleTests {
    /// Un nivel cu cristale și fără inamici care să încurce măsurătoarea.
    private func lupta(_ n: Int, _ e: Echipare = Echipare(), val: Bool = false) -> Lupta {
        var q = Catalog.comun.nivel(1); q.cristale = n; if !val { q.valuri = [Val(tip: "roi", nr: 1, forma: "linie", intrare: "sus", ritm: 0.09, y: 190, plonjeu: 0, pana: 0)] }
        return Lupta(nivel: 1, echipare: e, cat: Catalog.comun.cu(niveluri: [q]))
    }
    private func ruleaza(_ l: inout Lupta, _ s: Double, _ f: (inout Lupta) -> Void = { _ in }) { for _ in 0..<Int(s * 60) { f(&l); l.pas(); l.evenimente.removeAll(keepingCapacity: true) } }

    @Test func salvaPleacaSpreMargineSiNuSeIntoarce() {
        for (dx, semn) in [(-4.0, -1.0), (4.0, 1.0)] {
            let c = Cristal(viu: true, p: V2(100, 90)), v = c.reflecta(V2(100 + dx, 80), V2(0, 430)); #expect(v != nil); guard let v else { continue }
            #expect(abs(v.length - 430) < 1e-6); #expect(v.x * semn > 200 && v.y > 250, "salva trebuie să urce mai departe: \(v)")
            #expect(c.reflecta(V2(100 + dx, 80), v) == nil, "după reflexie se îndepărtează, nu rămâne prinsă")
        }
    }
    @Test func subCristalEsteAdapost() {
        var l = lupta(1); ruleaza(&l, 4); let c = l.cristale[0]; #expect(c.viu && c.p.y > 80 && c.p.y < 110)
        // o ploaie de gloanțe drepte peste cristal: niciunul nu ajunge sub el
        for k in -3...3 { l.trageInamic(V2(c.p.x + Double(k) * 2, 150), V2(0, -80)) }
        var jos: [Double] = []; ruleaza(&l, 3) { q in q.nava.x = 30; for i in q.gloante.indices where q.gloante[i].viu && q.gloante[i].reflectat && q.gloante[i].p.y < 45 { jos.append(abs(q.gloante[i].p.x - c.p.x)); q.gloante[i].viu = false } }
        #expect(!jos.isEmpty && jos.allSatisfy { $0 > 18 }, "\(jos)")
    }
    @Test func totulEsteLaFelLaFiecareIncercare() {
        var a = lupta(3, val: true), b = lupta(3, val: true); ruleaza(&a, 20); ruleaza(&b, 20)
        #expect(a.cristale.map(\.p) == b.cristale.map(\.p) && a.gloante.map(\.p) == b.gloante.map(\.p) && a.scor == b.scor)
    }
    @Test func fiecareArmaTreceCuBineDeCristale() {
        for a in Arma.allCases {
            var l = lupta(3, Echipare(arma: a.rawValue), val: true), reflexii = 0, r = Robot(.bun, seed: 4)
            for _ in 0..<(25 * 60) { let p = r.pas(l); l.muta(p.dx); l.pas(); for e in l.evenimente { if case .reflexie = e { reflexii += 1 } }; l.evenimente.removeAll(keepingCapacity: true)
                #expect(l.trageri.allSatisfy { !$0.viu || $0.p.y > -21 }) }
            #expect(l.distruse > 10, "\(a) doboară doar \(l.distruse)")
            if a == .impuls || a == .evantai { #expect(reflexii > 0) }
        }
    }
    @Test func laserulSeIndoaie() {
        var l = lupta(1, Echipare(arma: "laser")); ruleaza(&l, 4); var vazut = false
        ruleaza(&l, 3) { q in q.nava.x = clamp(q.cristale[0].p.x + 4, Ecran.margine, Ecran.w - Ecran.margine); if let k = q.laser.cot { vazut = true; #expect(q.laser.capat.x > k.x + 20 && q.laser.capat.y > k.y) } }; #expect(vazut)
    }
    @Test func pleacaLaBossSiNuExistaInLumea1() {
        var l = lupta(3); ruleaza(&l, 3); l.boss = Boss(Catalog.comun.bosi[0], viata: 1); ruleaza(&l, 1.6); #expect(l.cristale.allSatisfy { !$0.viu })
        #expect(Catalog.comun.niveluri.allSatisfy { (101...200).contains($0.nr) || $0.cristale == nil }); #expect(Lupta(nivel: 7).cristale.allSatisfy { !$0.viu })
    }
}
