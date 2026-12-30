import Foundation
import Testing
@testable import StelarCore

/// Lumea 1: datele sunt întregi, nivelurile pot fi terminate, iar fiecare tipar de foc lasă un drum pentru navă.
@Suite struct LumeaTests {
    static let c = Catalog.comun, sefi = c.niveluri.filter { $0.boss != nil }.map(\.nr)

    @Test func osutaDeNiveluriIntregi() {
        let L = Self.c.niveluri; #expect(L.map(\.nr) == Array(1...100)); #expect(Set(L.map(\.nume)).count == 100)
        for n in L {
            #expect((n.boss != nil) == (n.nr % 5 == 0)); #expect(n.boss != nil ? n.valuri.count >= 3 : n.valuri.count >= 5, "nivelul \(n.nr)"); #expect(n.viata > 0 && n.foc >= 0.7 && n.foc <= 2.3 && n.timp > 20)
            for v in n.valuri { let t = Self.c.inamici.first { $0.id == v.tip }; #expect(t != nil && t!.dela <= n.nr, "\(v.tip) apare prea devreme, la nivelul \(n.nr)"); #expect(["arc", "v", "unda", "cerc", "doua", "linie"].contains(v.forma) && ["sus", "stanga", "dreapta"].contains(v.intrare) && v.nr >= 2 && v.nr <= 28) }
        }
    }
    @Test func douazeciDeBosiDiferiti() {
        let id = Self.c.niveluri.compactMap(\.boss), B = Self.c.bosi; #expect(id.count == 20 && Set(id) == Set(B.map(\.id)))
        #expect([25, 50, 75, 100].allSatisfy { n in B.first { $0.id == Self.c.nivel(n).boss }!.major }); #expect(Set(B.map(\.familie)).count == 8)
        for b in B {
            #expect(b.faze.count == (b.major ? 3 : 2) && b.pauze.count == b.faze.count && !b.piese.isEmpty, "\(b.id)")
            // orice piesă are un atac folosit în luptă: ruperea ei se simte
            for p in b.piese { if let a = p.atac { #expect(b.faze.contains { $0.contains(a) }, "\(b.id): \(p.cadru) nu face nimic") } }
        }
        // fiecare evoluție aduce o piesă nouă și un atac nou, nu doar viață
        for f in ["straja", "matca", "secera", "furtuna"] { let L = B.filter { $0.familie == f }; #expect(L.count == 4); for (a, b) in zip(L, L.dropFirst()) { #expect(b.piese.count > a.piese.count && !Set(b.faze.joined()).subtracting(a.faze.joined()).isEmpty, "\(b.id)") } }
    }
    @Test func cevaNouLaCelMultCinciNiveluri() {
        var vazute = Set<String>(), ultim = 0
        for n in Self.c.niveluri { let q = Set(n.valuri.map(\.tip) + (n.boss.map { [$0] } ?? [])); if !q.isSubset(of: vazute) { ultim = n.nr }; vazute.formUnion(q); #expect(n.nr - ultim < 5, "nimic nou până la \(n.nr)") }
    }
    @Test func dupaBossUrmeazaUnRespiro() { for n in Self.c.niveluri where n.nr > 5 { #expect((n.prada ?? 1 > 1) == (n.nr % 5 == 1), "nivelul \(n.nr)") } }

    /// Fiecare nivel, jucat cu echipamentul pe care îl are de obicei cineva ajuns acolo.
    @Test(arguments: 1...100) func robotulTermina(_ n: Int) {
        var v = 0, T: [Double] = []; for s in 1...8 { let e = Self.E[s % Self.E.count][n - 1], r = Robot.joaca(nivel: n, .bun, seed: UInt64(s + 40), echipare: e); if r.victorie { v += 1; T.append(r.timp) } }
        #expect(v >= 4, "nivelul \(n): \(v) din 8"); guard !T.isEmpty else { return }; let t = T.sorted()[T.count / 2], sef = n % 5 == 0; #expect(t > (sef ? 45 : 24) && t < (sef ? 135 : 70), "nivelul \(n): \(T) s")
    }
    static let E = (1...3).map { Simulare.echipamente(seed: UInt64($0), la: 100) }

    /// Drumul navei prin foc: din toate locurile în care ar putea fi, cu o mână obișnuită, rămâne mereu măcar unul neatins.
    struct Drum {
        static let pas = 1.0, n = Int((Ecran.w - 2 * Ecran.margine) / pas) + 1; var loc = [Bool](repeating: true, count: n), blocat = 0, minim = n
        mutating func pas(_ l: Lupta, viteza: Double = 170) {
            let raza = viteza * Lupta.dt * 3 / Self.pas, r = Int(raza.rounded()); var nou = [Bool](repeating: false, count: Self.n), u = -1000
            for i in 0..<Self.n { if loc[i] { u = i }; if i - u <= r { nou[i] = true } }; u = 1000; for i in stride(from: Self.n - 1, through: 0, by: -1) { if loc[i] { u = i }; if u - i <= r { nou[i] = true } }
            func sterge(_ x: Double, _ w: Double) { let a = max(0, Int(((x - w - Ecran.margine) / Self.pas).rounded(.up))), b = min(Self.n - 1, Int((x + w - Ecran.margine) / Self.pas)); if a <= b { for i in a...b { nou[i] = false } } }
            for g in l.gloante where g.viu { let y = abs(g.p.y - Ecran.navaY), R = Nava.raza + (g.greu ? 5.5 : 4) + 1; if y < R { sterge(g.p.x, (R * R - y * y).squareRoot()) } }
            for c in l.coloane where c.viu && c.activa { sterge(c.x, c.latime / 2 + Nava.raza - 1) }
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
    @Test(arguments: [6, 9, 13, 19, 23, 24, 29, 39, 44, 49, 59, 64, 69, 79, 84, 89, 93, 94, 99]) func valurileLasaMereuUnDrum(_ n: Int) {
        var d = Drum(), k = 0; _ = Robot.joaca(nivel: n, .bun, seed: 5, echipare: Self.E[0][n - 1]) { l in k += 1; if k % 3 == 0 { d.pas(l) } }; #expect(d.blocat == 0, "de \(d.blocat) ori")
    }
    /// Bossul major dă de la 1 la 3 cristale, câte unul pentru fiecare stea nouă, o singură dată.
    @Test func bosiiMajoriDauCristale() {
        var p = Progres(); func lupta(_ s: Int, _ n: Int) { p.adauga(Rezultat(victorie: true, stele: s), nivel: n) }
        lupta(1, 25); #expect(p.cristale == 1); lupta(3, 25); #expect(p.cristale == 3); lupta(3, 25); lupta(3, 30); lupta(3, 24); #expect(p.cristale == 3); lupta(2, 100); #expect(p.cristale == 5)
    }
    @Test func endlessAduceBosiiIntalniti() {
        for nv in [11, 40, 100] { for s in 1...4 { var ult = ""; for k in 0..<12 { let b = Endless.sector(k, samanta: UInt64(s), putere: 1, nivel: nv).0.boss!; #expect(b != ult || nv < 25); ult = b; #expect(Self.c.niveluri.first { $0.boss == b }!.nr <= max(10, nv)) } } }
        #expect(Set((0..<12).map { Endless.sector($0, samanta: 3, putere: 1, nivel: 100).0.boss! }).count >= 7)
    }
}
