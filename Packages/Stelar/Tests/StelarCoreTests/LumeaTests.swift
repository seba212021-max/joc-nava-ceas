import Foundation
import Testing
@testable import StelarCore

/// Lumile gata: datele sunt întregi, nivelurile pot fi terminate, iar fiecare tipar de foc lasă un drum pentru navă.
@Suite struct LumeaTests {
    static let c = Catalog.comun, sefi = c.niveluri.filter { $0.boss != nil }.map(\.nr)

    @Test func nivelurileSuntIntregi() {
        let L = Self.c.niveluri; #expect(L.map(\.nr) == Array(1...500)); #expect(Set(L.map(\.nume)).count == 500)
        for n in L {
            #expect((n.boss != nil) == (n.nr % 5 == 0)); #expect(n.boss != nil ? n.valuri.count >= 3 : n.valuri.count >= 5, "nivelul \(n.nr)"); #expect(n.viata > 0 && n.foc >= 0.7 && n.foc <= 3.2 && n.timp > 20)
            for v in n.valuri { let t = Self.c.inamici.first { $0.id == v.tip }; #expect(t != nil && t!.dela <= n.nr, "\(v.tip) apare prea devreme, la nivelul \(n.nr)"); #expect(["arc", "v", "unda", "cerc", "doua", "linie"].contains(v.forma) && ["sus", "stanga", "dreapta", "nor"].contains(v.intrare) && v.nr >= 2 && v.nr <= 28) }
        }
    }
    @Test func douazeciDeBosiDiferiti() {
        // câte 20 pe lume, niciunul de două ori
        let id = Self.c.niveluri.compactMap(\.boss), B = Self.c.bosi; #expect(id.count == 100 && Set(id) == Set(B.map(\.id)) && Set(B.map(\.nume)).count == 100)
        #expect((1...20).allSatisfy { n in B.first { $0.id == Self.c.nivel(n * 25).boss }!.major }); #expect(Set(B.map(\.familie)).count == 40)
        for b in B {
            #expect(b.faze.count == (b.major ? 3 : 2) && b.pauze.count == b.faze.count && !b.piese.isEmpty, "\(b.id)")
            // orice piesă are un atac folosit în luptă: ruperea ei se simte
            for p in b.piese { if let a = p.atac { #expect(b.faze.contains { $0.contains(a) }, "\(b.id): \(p.cadru) nu face nimic") } }
        }
        // fiecare evoluție aduce o piesă nouă și un atac nou, nu doar viață
        for f in ["straja", "matca", "secera", "furtuna", "fateta", "carabus", "tesatoare", "manta", "topitor", "balaur", "turbina", "pasare", "clopot", "undita", "polip", "molie", "salvator", "bocitor", "astrolab", "obelisc"] { let L = B.filter { $0.familie == f }; #expect(L.count == 4); for (a, b) in zip(L, L.dropFirst()) { #expect(b.piese.count > a.piese.count && !Set(b.faze.joined()).subtracting(a.faze.joined()).isEmpty, "\(b.id)") } }
    }
    @Test func cevaNouLaCelMultCinciNiveluri() {
        var vazute = Set<String>(), ultim = 0
        for n in Self.c.niveluri { let q = Set(n.valuri.map(\.tip) + (n.boss.map { [$0] } ?? [])); if !q.isSubset(of: vazute) { ultim = n.nr }; vazute.formUnion(q); #expect(n.nr - ultim < 5, "nimic nou până la \(n.nr)") }
    }
    @Test func dupaBossUrmeazaUnRespiro() { for n in Self.c.niveluri where n.nr > 5 { #expect((n.prada ?? 1 > 1) == (n.nr % 5 == 1), "nivelul \(n.nr)") } }

    /// Fiecare nivel, jucat cu echipamentul pe care îl are de obicei cineva ajuns acolo.
    @Test(arguments: 1...500) func robotulTermina(_ n: Int) {
        var v = 0, T: [Double] = []; for s in 1...8 { let e = Self.E[s % Self.E.count][n - 1], r = Robot.joaca(nivel: n, .bun, seed: UInt64(s + 40), echipare: e); if r.victorie { v += 1; T.append(r.timp) } }
        #expect(v >= 4, "nivelul \(n): \(v) din 8"); guard !T.isEmpty else { return }; let t = T.sorted()[T.count / 2], sef = n % 5 == 0; #expect(t > (sef ? 45 : 24) && t < (sef ? 135 : 70), "nivelul \(n): \(T) s")
    }
    static let E = (1...3).map { Simulare.echipamente(seed: UInt64($0), la: 500) }

    /// Drumul navei prin foc: din toate locurile în care ar putea fi, cu o mână obișnuită, rămâne mereu măcar unul neatins.
    struct Drum {
        static let pas = 1.0, n = Int((Ecran.w - 2 * Ecran.margine) / pas) + 1; var loc = [Bool](repeating: true, count: n), blocat = 0, minim = n
        mutating func pas(_ l: Lupta, viteza: Double = 170) {
            let raza = viteza * Lupta.dt * 3 / Self.pas, r = Int(raza.rounded()); var nou = [Bool](repeating: false, count: Self.n), u = -1000
            for i in 0..<Self.n { if loc[i] { u = i }; if i - u <= r { nou[i] = true } }; u = 1000; for i in stride(from: Self.n - 1, through: 0, by: -1) { if loc[i] { u = i }; if u - i <= r { nou[i] = true } }
            func sterge(_ x: Double, _ w: Double) { let a = max(0, Int(((x - w - Ecran.margine) / Self.pas).rounded(.up))), b = min(Self.n - 1, Int((x + w - Ecran.margine) / Self.pas)); if a <= b { for i in a...b { nou[i] = false } } }
            for g in l.gloante where g.viu { let y = abs(g.p.y - Ecran.navaY), R = Nava.raza + (g.greu ? 5.5 : 4) + 1; if y < R { sterge(g.p.x, (R * R - y * y).squareRoot()) } }
            for c in l.coloane where c.viu && c.activa { sterge(c.x, c.latime / 2 + Nava.raza - 1) }
            if l.caldura.peste, l.caldura.front > Ecran.navaY { for i in 0..<Self.n where !l.caldura.sigur(Ecran.margine + Double(i) * Self.pas, 2) { nou[i] = false } }
            loc = nou; let k = nou.reduce(0) { $0 + ($1 ? 1 : 0) }; minim = min(minim, k); if k == 0 { blocat += 1; loc = [Bool](repeating: true, count: Self.n) }
        }
    }
    /// Toți boșii, fiecare fază, un minut întreg, cu toate piesele întregi.
    @Test(arguments: sefi) func atacurileLasaMereuUnDrum(_ n: Int) {
        var q = Self.c.nivel(n); q.valuri = [Val(tip: "roi", nr: 2, forma: "linie", intrare: "sus", y: 190, plonjeu: 0, pana: 0)]
        for f in 0..<Self.c.bosi.first(where: { $0.id == q.boss })!.faze.count { for s in 1...2 {
            var l = Lupta(nivel: n, cat: Self.c.cu(niveluri: [q]), seed: UInt64(s)), r = Robot(.mediu, seed: UInt64(s)), d = Drum(), t = 0
            while l.boss == nil || l.boss!.pas != .lupta { l.nava.invulnerabil = 1; l.muta(r.pas(l).dx); l.pas(); l.evenimente.removeAll(); t += 1; if t > 4000 { Issue.record("bossul nu vine"); return } }
            for k in 0..<3600 { l.boss!.viata = l.boss!.viataMax * (1 - (Double(f) + 0.3) / Double(l.boss!.tip.faze.count)); l.boss!.faza = f; l.boss!.piese = l.boss!.pieseMax; l.nava.invulnerabil = 1; l.muta(r.pas(l).dx); l.pas(); l.evenimente.removeAll(); if k % 3 == 0 { d.pas(l) } }
            #expect(d.blocat == 0, "\(l.boss!.tip.id), faza \(f), de \(d.blocat) ori")
        } }
    }
    /// Și în nivelurile obișnuite, cu tot ce trag inamicii deodată.
    @Test(arguments: [6, 9, 13, 19, 23, 24, 29, 39, 44, 49, 59, 64, 69, 79, 84, 89, 93, 94, 99, 104, 109, 113, 119, 124, 129, 134, 139, 144, 149, 154, 159, 164, 169, 174, 179, 184, 189, 194, 198, 199, 204, 209, 214, 219, 224, 229, 234, 239, 244, 249, 254, 259, 264, 269, 274, 279, 284, 289, 294, 298, 299, 304, 309, 314, 319, 324, 329, 334, 339, 344, 349, 354, 359, 364, 369, 374, 379, 384, 389, 394, 398, 399]) func valurileLasaMereuUnDrum(_ n: Int) {
        var d = Drum(), k = 0; _ = Robot.joaca(nivel: n, .bun, seed: 5, echipare: Self.E[0][n - 1]) { l in k += 1; if k % 3 == 0 { d.pas(l) } }; #expect(d.blocat == 0, "de \(d.blocat) ori")
    }
    /// Atacurile pe care le aduc boșii unei lumi și care nu existau înainte.
    static func atacuriNoi(_ lume: Int) -> Set<String> { func pana(_ n: Int) -> Set<String> { Set(c.bosi.filter { b in c.niveluri.first { $0.boss == b.id }!.nr <= n }.flatMap { $0.faze.joined() }) }; return pana(lume * 100).subtracting(pana(lume * 100 - 100)) }
    /// Lumea 2: cristalele plutesc doar aici, iar fiecare dintre cei patru inamici ai ei apare des.
    @Test func lumeaADouaAreRegulileEi() {
        let L = Self.c.niveluri.filter { $0.nr > 100 && $0.nr <= 200 }; #expect(L.filter { $0.cristale != nil }.count >= 85 && L.allSatisfy { (1...Lupta.maxCristale).contains($0.cristale ?? 1) })
        for t in ["oglinda", "geoda", "prisma", "legat"] { #expect(L.filter { $0.valuri.contains { $0.tip == t } }.count >= 25, "\(t)") }
        #expect(Self.atacuriNoi(2) == ["cioburi", "zigzag", "caleidoscop", "cleste", "pui", "cristale"])
    }
    /// Inima Centurii schimbă regula: în ultima ei fază luptei îi cresc cristale care rămân până la sfârșit.
    @Test func ultimulBossCresteCristale() {
        var l = Lupta(nivel: 200, seed: 3), r = Robot(.bun, seed: 3), vazute = 0
        for _ in 0..<(60 * 170) { l.nava.invulnerabil = 1; let a = r.pas(l); l.muta(a.dx); l.pas(); l.evenimente.removeAll(); if var b = l.boss, b.pas == .lupta { b.faza = 2; b.viata = max(b.viata, b.viataMax * 0.2); l.boss = b; if l.cristale.contains(where: { $0.viu && $0.alBossului }) { vazute += 1 } }; if vazute > 900 { break } }
        #expect(vazute > 900); l.boss!.pas = .mort; l.boss!.t = 0; for _ in 0..<90 { l.pas() }; #expect(l.cristale.allSatisfy { !$0.viu })
    }
    /// Proiectilele care sar din perete o fac o singură dată și ajung în joc, nu în afara lui.
    @Test func proiectilulSareODataDinPerete() {
        var l = Lupta(nivel: 1); for _ in 0..<120 { l.pas() }; for i in l.gloante.indices { l.gloante[i].viu = false }; l.trageInamic(V2(40, 150), V2(-90, -40), sare: 1); var pereti = 0, x = 40.0
        for _ in 0..<150 { l.nava.invulnerabil = 1; l.evenimente.removeAll(); l.pas(); for e in l.evenimente { if case .perete = e { pereti += 1 } }; x = l.gloante[0].p.x }; #expect(pereti == 1 && x > 100)
    }
    /// Bossul major dă de la 1 la 3 cristale, câte unul pentru fiecare stea nouă, o singură dată.
    @Test func bosiiMajoriDauCristale() {
        var p = Progres(); func lupta(_ s: Int, _ n: Int) { p.adauga(Rezultat(victorie: true, stele: s), nivel: n) }
        lupta(1, 25); #expect(p.cristale == 1); lupta(3, 25); #expect(p.cristale == 3); lupta(3, 25); lupta(3, 30); lupta(3, 24); #expect(p.cristale == 3); lupta(2, 100); #expect(p.cristale == 5)
    }
    @Test func endlessAduceBosiiIntalniti() {
        for nv in [11, 40, 100, 160, 200, 240, 300, 340, 400, 450, 500] { for s in 1...4 { var ult = ""; for k in 0..<12 { let b = Endless.sector(k, samanta: UInt64(s), putere: 1, nivel: nv).0.boss!; #expect(b != ult || nv < 25); ult = b; #expect(Self.c.niveluri.first { $0.boss == b }!.nr <= max(10, nv)) } } }
        #expect(Set((0..<12).map { Endless.sector($0, samanta: 3, putere: 1, nivel: 100).0.boss! }).count >= 7)
    }
}
