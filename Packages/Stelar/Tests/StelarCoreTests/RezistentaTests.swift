import Foundation
import Testing
@testable import StelarCore

/// Magazinul și salvarea, cu apăsări la întâmplare: banii nu apar din nimic, nimic nu se plătește de două ori și tot ce s-a făcut se regăsește după închidere.
@Suite struct RezistentaTests {
    @Test(arguments: 1...12) func magazinLaIntamplare(_ s: Int) {
        let c = Catalog.comun; var z = Zar(UInt64(s)), p = Progres(); let u = FileManager.default.temporaryDirectory.appendingPathComponent("rezistenta-\(s)-\(UUID().uuidString)"), d = Depozit(u); defer { try? FileManager.default.removeItem(at: u) }
        let O: [Obiect] = c.nave.map { .nava($0.id) } + c.arme.map { .arma($0.id) } + c.ultimate.map { .ultimata($0.id) } + c.vopsele.map { .vopsea($0.id) } + c.cozi.map { .coada($0.id) } + c.extra.map { .extra($0.id) }
        for k in 0..<1500 {
            let o = O[z.below(O.count)], bani = p.monede, cristale = p.cristale, avea = p.are(o), ce = z.below(9), nava = c.nave[z.below(c.nave.count)].id
            switch ce {
            case 0, 1:
                let r = p.cumpara(o), pret = Progres.pret(o, c); #expect(r ? !avea && p.are(o) && p.monede == bani - pret.monede && p.cristale == cristale - pret.cristale : p.monede == bani && p.cristale == cristale)
                let inca = p.monede; #expect(!p.cumpara(o) || !r, "cumpărat de două ori: \(o.id)"); if r { #expect(p.monede == inca) }
            case 2: #expect(p.echipeaza(o) == avea)
            case 3, 4: let r = p.imbunatateste(nava, Economie.Ramura.allCases[z.below(4)]); #expect(r ? p.monede < bani : p.monede == bani)
            case 5: let r = p.imbunatateste(o); #expect(r ? p.monede < bani && avea : p.monede == bani)
            case 6: let v = p.vindeTrepte(nava); #expect(p.monede == bani + v && p.vindeTrepte(nava) == 0)
            case 7: let n = 1 + z.below(500); p.adauga(Rezultat(victorie: z.below(3) > 0, stele: z.below(4), monede: z.below(3000)), nivel: n)
            default: p.trofee(la: z.below(4000), z.below(2) == 0 ? .timp : .distruse); p.realizeaza()
            }
            #expect(p.monede >= 0 && p.cristale >= 0 && Set(p.extra).count == p.extra.count && Set(p.vopsele).count == p.vopsele.count && Set(p.realizari).count == p.realizari.count)
            let e = p.gataDeLupta; #expect(p.nave[e.nava] != nil && p.arme[e.arma] != nil && p.ultimate[e.ultimata] != nil && (0...20).contains(e.damage))
            if k % 100 == 99 { #expect(d.salveaza(p)); #expect(Depozit(u).incarca() == p, "salvarea nu este identică") }
        }
        // închis în mijlocul scrierii: ultima copie este ruptă, cea dinainte rămâne bună
        let vechi = p; p.monede += 7; #expect(d.salveaza(p)); let F = (0..<3).map { d.fisier($0) }, ultim = F.first { f in (try? Data(contentsOf: f)).flatMap(Depozit.citesteDate) == p }!
        let b = try! Data(contentsOf: ultim); try! b.prefix(z.below(b.count)).write(to: ultim); let r = Depozit(u); #expect(r.incarca() == vechi && r.recuperat)
    }
}
