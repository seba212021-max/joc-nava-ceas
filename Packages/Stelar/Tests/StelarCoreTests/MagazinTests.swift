import Foundation
import Testing
@testable import StelarCore

@Suite struct MagazinTests {
    static func bogat(_ m: Int) -> Progres { var p = Progres(); p.monede = m; return p }
    @Test func cumparareaEsteIntreagaSauDeloc() {
        var p = Self.bogat(1499); #expect(p.piedica(.nava("viespea")) == .lipsesc(1)); let inainte = p; p.cumpara(.nava("viespea")); #expect(p == inainte)
        p.monede = 1600; p.cumpara(.nava("viespea")); #expect(p.monede == 100 && p.are(.nava("viespea")))
        // a doua atingere nu mai ia nimic
        p.monede = 5000; let doi = p; p.cumpara(.nava("viespea")); #expect(p == doi)
    }
    @Test func ceVineDinNivelSauTrofeuNuSeCumpara() {
        var p = Self.bogat(99_999_999); #expect(p.piedica(.nava("coroana")) == .nivel(500)); #expect(p.piedica(.ultimata("supernova")) == .nivel(400)); #expect(p.piedica(.ultimata("ecou")) == .trofeu("aur")); #expect(p.piedica(.vopsea("mercur")) == .trofeu("argint"))
        for o in [Obiect.nava("coroana"), .ultimata("supernova"), .ultimata("ecou"), .coada("jar")] { let q = p; p.cumpara(o); #expect(p == q) }
    }
    @Test func monedeleNuScadNiciodataSubZero() {
        // mii de atingeri la întâmplare: nicio operație nu poate lăsa datorii, trepte peste maxim sau obiecte pierdute
        var z = Zar(7); let c = Catalog.comun
        for s in 0..<20 {
            var p = Self.bogat(z.below(900_000)); p.cristale = z.below(40); var avute = 2 + s * 0
            for _ in 0..<1500 {
                switch z.below(7) {
                case 0: _ = p.cumpara(.nava(c.nave[z.below(12)].id)); case 1: p.cumpara(.arma(c.arme[z.below(8)].id)); case 2: p.cumpara(.ultimata(c.ultimate[z.below(c.ultimate.count)].id)); case 3: p.imbunatateste(c.nave[z.below(12)].id, Economie.Ramura.allCases[z.below(4)])
                case 4: p.imbunatateste(z.unit() < 0.5 ? .arma(c.arme[z.below(8)].id) : .ultimata(c.ultimate[z.below(c.ultimate.count)].id)); case 5: p.cumpara(z.unit() < 0.5 ? .vopsea(c.vopsele[z.below(c.vopsele.count)].id) : .coada(c.cozi[z.below(c.cozi.count)].id))
                default: if z.unit() < 0.03 { p.vindeTrepte(c.nave[z.below(12)].id) } else { p.echipeaza(.nava(c.nave[z.below(12)].id)) }
                }
                #expect(p.monede >= 0 && p.cristale >= 0); let n = p.nave.count + p.arme.count + p.ultimate.count; #expect(n >= avute); avute = n; #expect(p.nave[p.echipare.nava] != nil); #expect(p.nave.values.allSatisfy { $0.trepte.allSatisfy { 0...20 ~= $0 } })
            }
            let q = Depozit.citesteDate(Depozit.date(p)); #expect(q == p)
        }
    }
    @Test func vanzareaDaOptzeciLaSuta() {
        var p = Self.bogat(100_000); for _ in 0..<6 { p.imbunatateste("scanteia", .damage) }; let platit = 100_000 - p.monede; let inapoi = p.vindeTrepte("scanteia"); #expect(inapoi == Int(Double(platit) * 0.8)); #expect(p.nave["scanteia"]!.trepte == [0, 0, 0, 0]); let m = p.monede; p.vindeTrepte("scanteia"); #expect(p.monede == m)
    }
    @Test func treptelMosteniteNuSeVand() {
        var p = Self.bogat(900_000); for _ in 0..<10 { p.imbunatateste("scanteia", .damage) }; p.cumpara(.nava("viespea")); #expect(p.nave["viespea"]!.trepte[0] == 5 && p.valoareTrepte("viespea") == 0)
        // cumpărat, vândut și iar: banii nu pot crește
        p.imbunatateste("viespea", .damage); let m = p.monede; p.vindeTrepte("viespea"); p.imbunatateste("viespea", .damage); #expect(p.monede < m)
    }
    @Test func oNavaNouaNuEsteMaiSlaba() {
        // fiecare navă, fără îmbunătățiri plătite, este cel puțin cât cea dinainte la jumătate din trepte
        let n = Catalog.comun.nave.filter { $0.trofeu == nil }; for i in 1..<n.count { let v = n[i - 1].damage * n[i - 1].atac * Economie.efect(10, .damage) * Economie.efect(10, .atac), a = n[i].damage * n[i].atac * Economie.efect(Economie.mostenire(20), .damage) * Economie.efect(Economie.mostenire(20), .atac); #expect(a >= v * 0.98, "\(n[i].id) \(a) < \(v)") }
    }
    @Test func semnulNouApareOSinguraData() { var p = Self.bogat(1300); #expect(p.noutate() != nil); p.aVazut(); #expect(p.noutate() == nil); p.monede = 1600; #expect(p.noutate() == .nava("viespea")) }
    @Test func salvareaVecheSeCiteste() {
        let v = #"{"versiune":1,"monede":420,"stele":[3,2],"ultimaUltimata":"singularitate","echipare":{"nava":"scanteia","arma":"impuls","ultimata":"singularitate","damage":0}}"#; let p = try! JSONDecoder().decode(Progres.self, from: Data(v.utf8))
        #expect(p.monede == 420 && p.stele == [3, 2] && p.nave["scanteia"] != nil && p.gataDeLupta.ultimata == "nova")
        // valori stricate: nu dau nimic în plus și nu opresc jocul
        let r = #"{"monede":-5,"nave":{"nimic":{"trepte":[1],"gratis":[]},"viespea":{"trepte":[99,-3],"gratis":[50,50,50,50]}},"arme":{"laser":77},"trofee":99}"#, q = try! JSONDecoder().decode(Progres.self, from: Data(r.utf8))
        #expect(q.monede == 0 && q.nave.count == 2 && q.nave["viespea"]!.trepte == [20, 0, 0, 0] && q.arme["laser"] == 10 && q.valoareTrepte("viespea") == 0)
    }
}

@Suite struct EndlessTests {
    @Test func aceeasiSamantaAceeasiRunda() { let a = Robot.endless(.mediu, seed: 5), b = Robot.endless(.mediu, seed: 5); #expect(a.scor == b.scor && a.timp == b.timp && a.scor > 0) }
    @Test func bossulVineLaFiecareCinciValuri() {
        for k in 0..<12 { let (n, g) = Endless.sector(k, samanta: 9, putere: 1); #expect(n.boss != nil && Set(g) == [0, 1, 2, 3, 4] && g == g.sorted() && g.count == n.valuri.count) }
        // mai multe combinații, nu inamici cu viață fără sfârșit
        #expect(Set(Endless.sector(8, samanta: 9, putere: 1).0.valuri.map(\.tip)).count >= 3)
    }
    @Test func celPutin24DePuteri() {
        #expect(Putere.allCases.count >= 24); #expect(Set(Putere.allCases.map(\.nume)).count == Putere.allCases.count)
        var r = Runda(samanta: 3, echipare: Echipare(), nivel: 5); for s in 0..<200 { r.sector = s; let o = Endless.oferta(r); #expect(o.count == Set(o).count); guard let p = o.first else { break }; #expect(r[p] < p.maxim); r.puteri[p.rawValue, default: 0] += 1 }
        #expect(Putere.allCases.allSatisfy { r[$0] <= $0.maxim })
    }
    @Test(arguments: Putere.allCases) func fiecarePuterePorneste(_ p: Putere) {
        // jucată câteva zeci de secunde, singură și la maximum: nu strică nimic și lupta merge mai departe
        var r = Runda(samanta: 11, echipare: Echipare(), nivel: 5); r.sector = 2; r.puteri[p.rawValue] = p.maxim; var l = Lupta(runda: r), b = Robot(.bun, seed: 3), z = 0
        for _ in 0..<(60 * 40) where l.faza != .infrangere { let a = b.pas(l); l.muta(a.dx); if a.atinge { l.atinge() }; if l.faza == .alegere { l.alege(0) }; l.pas(); z += l.evenimente.count; l.evenimente.removeAll() }
        #expect(z > 0 && l.scor > 0 && l.nava.pauzaFoc >= 0.042)
    }
    @Test func rundaSeContinua() {
        var l = Lupta(runda: Runda(samanta: 21, echipare: Echipare(), nivel: 5)), b = Robot(.bun, seed: 2); while l.valNumar < 4 { l.muta(b.pas(l).dx); l.pas(); l.evenimente.removeAll(); #expect(l.faza != .infrangere) }
        var p = Progres(); p.runda = l.runda; let q = Depozit.citesteDate(Depozit.date(p))!.runda!; let m = Lupta(runda: q); #expect(m.valNumar == 4 && m.scor == q.scor && m.nava.viata == q.viata && m.monede == q.monede && m.timpRunda >= q.timp)
        // închis în timpul alegerii: alegerea este aceeași la întoarcere
        var a = q; a.val = 4; a.alege = true; let x = Lupta(runda: a); #expect(x.faza == .alegere && x.oferta == Endless.oferta(a)); var y = x; y.alege(1); #expect(y.faza == .lupta && y.valNumar == 6 && y.runda!.puteri[x.oferta[1].rawValue] == 1)
    }
    @Test func trofeulSeSalveazaOSinguraData() {
        var p = Progres(); let c = Catalog.comun; let a = p.trofee(la: 119, .timp), b = p.trofee(la: 430, .distruse); #expect(a.isEmpty && b.map(\.id) == ["bronz", "argint"]); #expect(p.are(.coada("jar")) && p.are(.vopsea("mercur"))); let k = p.cristale; let d = p.trofee(la: 250, .timp); #expect(d.isEmpty && p.cristale == k)
        p.trofee(la: 9_000_000, .timp); #expect(p.are(.ultimata("ecou"))); #expect(p.trofee == c.trofee.filter(\.gata).count)
    }
    @Test func plataScadeDupaZeceMinute() { #expect(Endless.plata(nivel: 40, timp: 900) < Endless.plata(nivel: 40, timp: 500) * 0.35); #expect(Endless.plata(nivel: 40, timp: 3600) < 0.01 * Endless.plata(nivel: 40, timp: 0)) }
    @Test func indemanareaConteaza() {
        // la aceeași navă, jucătorul bun face de cel puțin patru ori scorul începătorului
        func m(_ f: Robot.Fel, _ e: Echipare, _ n: Int) -> Int { (1...41).map { Robot.endless(f, seed: UInt64($0), echipare: e, nivel: n).scor }.sorted()[20] }
        for (e, n) in [(Echipare(), 6), (Echipare(nava: "prisma", damage: 10, atac: 10, viata: 10), 100)] { let a = m(.incepator, e, n), b = m(.bun, e, n); #expect(b >= a * 4, "\(e.nava): începător \(a), bun \(b)") }
    }
    @Test func provocareaZileiEsteAceeasi() { #expect(Endless.zilnica(20261230) == Endless.zilnica(20261230)); #expect(Set((1...28).map { Endless.zilnica(20270200 + $0).echipare.nava }).count > 5); var p = Progres(); var r = Endless.zilnica(20270101); p.incheie(r, monede: 10, val: 3, distruse: 9000, timp: 9000, zi: 20270101); #expect(p.trofee == 0 && p.scorZi == 9000 && p.rundeTimp.isEmpty && p.rundeDistruse.isEmpty) }
    @Test func celeMaiBuneZece() { var p = Progres(); for k in 0..<25 { p.incheie(Runda(samanta: 1, echipare: Echipare(), nivel: 1), monede: 1, val: 2, distruse: 0, timp: Double((k * 37) % 25 * 100), zi: 1) }; #expect(p.rundeTimp.count == 10 && p.rundeTimp[0].valoare == 2400 && p.recordTimp == 2400 && p.recordDistruse == 0 && p.monede == 25) }
}
