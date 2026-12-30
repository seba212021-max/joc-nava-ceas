import Foundation
import Testing
@testable import StelarCore

/// Lumea 3: valurile de căldură sunt anunțate și au mereu un adăpost la îndemână; cei patru inamici ai ei își țin regulile.
@Suite struct ForjaTests {
    static let c = Catalog.comun
    /// Un singur val dintr-un singur fel de inamic, care nu plonjează.
    private func lupta(_ tip: String, _ nr: Int = 1, caldura: Double? = nil, viata: Double = 1) -> Lupta {
        var q = Self.c.nivel(1); q.caldura = caldura; q.viata = viata; q.foc = 1; q.valuri = [Val(tip: tip, nr: nr, forma: "linie", intrare: "sus", ritm: 0.09, y: 190, plonjeu: 0, pana: 0), Val(tip: "roi", nr: 1, forma: "linie", intrare: "sus", ritm: 0.09, y: 190, plonjeu: 0, pana: 0)]
        return Lupta(nivel: 1, cat: Self.c.cu(niveluri: [q]), seed: 4)
    }
    /// Lupta merge, dar nava nu trage și nu poate fi lovită.
    private func ruleaza(_ l: inout Lupta, _ s: Double, _ f: (inout Lupta) -> Void = { _ in }) { for _ in 0..<Int(s * 60) { l.nava.invulnerabil = 1; for i in l.trageri.indices { l.trageri[i].viu = false }; l.pas(); f(&l); l.evenimente.removeAll(keepingCapacity: true) } }

    @Test func valulEsteAnuntatSiAdapostulEAproape() {
        for s in 1...40 {
            var l = Lupta(nivel: 1, seed: UInt64(s)); for _ in 0..<150 { l.pas() }; for i in l.inamici.indices { l.inamici[i].stare = .liber }; l.nava.x = 20 + Double(s) * 4; l.nava.invulnerabil = 0; let viata = l.nava.viata, x = l.nava.x; l.pornesteCaldura(1 + s % 2)
            #expect(l.caldura.loc.allSatisfy { $0 > 30 && $0 < Ecran.w - 30 }); let tinta = l.caldura.loc.min { abs($0 - x) < abs($1 - x) }!; #expect(abs(tinta - x) < 130 && !l.caldura.sigur(x), "nava trebuie să se miște: \(x) → \(tinta)")
            // o mână obișnuită, care pornește după o jumătate de secundă
            var arde = 0.0; for k in 0..<240 { l.nava.scut = false; if k > 30 { l.muta(clamp(tinta - l.nava.x, -2, 2)) }; let t = l.caldura.t; l.pas(); if l.caldura.peste, arde == 0 { arde = t }; l.evenimente.removeAll() }
            #expect(l.nava.viata == viata && arde >= 1.7 && !l.caldura.viu)
        }
    }
    @Test func cineRamaneAfaraEsteLovitOSinguraData() {
        var l = Lupta(nivel: 1, seed: 2); for _ in 0..<150 { l.pas() }; for i in l.inamici.indices { l.inamici[i].stare = .liber }; l.nava.scut = false; l.nava.invulnerabil = 0; let v = l.nava.viata; l.pornesteCaldura(1)
        for _ in 0..<107 { l.pas() }; #expect(l.nava.viata == v, "anunțul nu doare"); for _ in 0..<130 { l.nava.scut = false; l.pas() }; #expect(l.nava.viata == v - 1)
    }
    @Test func valulArdeGloanteleDinCaleaLui() {
        var l = Lupta(nivel: 1, seed: 2); for _ in 0..<60 { l.pas() }; for i in l.inamici.indices { l.inamici[i].stare = .liber }; l.pornesteCaldura(1); let z = l.caldura.loc[0]; ruleaza(&l, Caldura.anunt - 0.1)
        for x in stride(from: 10.0, to: 200, by: 10) { l.trageInamic(V2(x, 100), V2(0, -4)) }; ruleaza(&l, 0.6); let L = l.gloante.filter { $0.viu }; #expect(!L.isEmpty && L.allSatisfy { abs($0.p.x - z) < Caldura.latime })
    }
    /// Cât ține anunțul nimeni nu mai trage și nu mai plonjează.
    @Test func laAnuntInamiciiTac() {
        var l = lupta("tunar", 6); ruleaza(&l, 6); l.pornesteCaldura(2); var trase = 0; ruleaza(&l, 2.4) { q in if q.caldura.t > 1.1, q.caldura.viu { for e in q.evenimente { if case .focInamic = e { trase += 1 } } } }; #expect(trase == 0)
    }
    @Test func cenusaArdeUndeArata() {
        for x in [20.0, 104, 188] { var l = Lupta(nivel: 1, seed: 1); for _ in 0..<30 { l.pas() }; for i in l.inamici.indices { l.inamici[i].stare = .liber }; l.arunca(V2(104, 180), la: x, dupa: 2); var y0 = 0.0, jos: Double?; let k = l.gloante.firstIndex { $0.viu && $0.cade > 0 }!
            ruleaza(&l, 2.6) { q in y0 = max(y0, q.gloante[k].p.y); if q.gloante[k].viu, q.gloante[k].p.y <= Ecran.navaY, jos == nil { jos = q.gloante[k].p.x } }; #expect(y0 > 182, "jarul urcă întâi"); #expect(jos != nil && abs(jos! - x) < 4, "\(String(describing: jos)) în loc de \(x)") }
    }
    @Test func jaraticulSeReaprindeOSinguraData() {
        var l = lupta("jaratic"); ruleaza(&l, 4); let i = l.inamici.firstIndex { $0.viu }!, m = l.inamici[i].viataMax; l.raneste(i, 999, l.inamici[i].p); #expect(l.inamici[i].viu && l.inamici[i].jar > 3 && l.distruse == 0)
        var foc = 0; ruleaza(&l, 3) { q in for e in q.evenimente { if case .focInamic = e { foc += 1 } } }; #expect(l.inamici[i].jar > 0 && foc == 0, "jarul nu trage"); ruleaza(&l, 0.4); #expect(l.inamici[i].jar == 0 && abs(l.inamici[i].viataMax - m) < 1e-9)
        l.raneste(i, 999, l.inamici[i].p); #expect(!l.inamici[i].viu && l.distruse == 1)
        // cine lovește jarul la timp scapă de el
        var q = lupta("jaratic"); ruleaza(&q, 4); let j = q.inamici.firstIndex { $0.viu }!; q.raneste(j, 999, q.inamici[j].p); q.raneste(j, 999, q.inamici[j].p); #expect(!q.inamici[j].viu)
    }
    @Test func cazanulVarsaPresiunea() {
        var l = lupta("cazan"); var inel = 0, maxim = 0.0; ruleaza(&l, 18) { q in maxim = max(maxim, q.inamici.map(\.presiune).max()!); for e in q.evenimente { if case .pocnet = e { inel += 1 } } }; #expect(maxim >= 1 && inel == 1)
        // doborât sub presiune, îi rănește pe cei de lângă el; doborât devreme, nu
        for (astept, ranit) in [(3.0, false), (11.0, true)] { var q = lupta("cazan", 5, viata: 3); ruleaza(&q, astept); let v = q.inamici.filter { $0.viu }.count, i = q.inamici.firstIndex { $0.expus }!; q.raneste(i, 999, q.inamici[i].p); let L = q.inamici.filter { $0.viu }; #expect((L.count < v - 1 || L.contains { $0.viata < $0.viataMax }) == ranit, "după \(astept) s") }
    }
    @Test func cuptorulSeRanesteDoarDeschis() {
        var l = lupta("cuptor"); ruleaza(&l, 3); let i = l.inamici.firstIndex { $0.viu }!; var inchis: Double?, deschis: Double?
        ruleaza(&l, 6) { q in let u = q.inamici[i].usi, v = q.inamici[i].viata; q.inamici[i].viata = q.inamici[i].viataMax; if u == 0, inchis == nil { let a = q.inamici[i].viata; q.raneste(i, 1, q.inamici[i].p); inchis = a - q.inamici[i].viata } else if u == 1, deschis == nil { let a = q.inamici[i].viata; q.raneste(i, 1, q.inamici[i].p); deschis = a - q.inamici[i].viata } else { q.inamici[i].viata = v } }
        #expect(inchis != nil && deschis != nil && deschis! == 1 && inchis! < 0.2)
    }
    @Test func lumeaATreiaAreRegulileEi() {
        let L = Self.c.niveluri.filter { $0.nr > 200 && $0.nr <= 300 }; #expect(L.filter { $0.caldura != nil }.count >= 70 && L.allSatisfy { $0.caldura ?? 10 >= 9 }); #expect(Self.c.niveluri.allSatisfy { (201...300).contains($0.nr) || $0.caldura == nil })
        for t in ["cenusa", "jaratic", "cazan", "cuptor"] { #expect(L.filter { $0.valuri.contains { $0.tip == t } }.count >= 25, "\(t)") }
        #expect(LumeaTests.atacuriNoi(3) == ["eruptie", "flux", "bombe", "sateliti", "jeraci", "soare"])
        for n in [204, 249, 298] { var v = 0; _ = Robot.joaca(nivel: n, .bun, seed: 2, echipare: LumeaTests.E[0][n - 1]) { l in for e in l.evenimente { if case .caldura(false) = e { v += 1 } } }; #expect(v >= (Self.c.nivel(n).caldura == nil ? 0 : 2), "nivelul \(n): \(v) valuri") }
    }
    /// Tiranul solar schimbă regula: după ce desprinde steaua, între atacuri vine mereu un val, cu adăpostul în mișcare.
    @Test func ultimulBossAprindeSteaua() {
        var l = Lupta(nivel: 300, seed: 3), r = Robot(.bun, seed: 3), valuri = 0, k = 0, mers = 0.0, x = 0.0
        while valuri < 4, k < 60 * 200 { k += 1; l.nava.invulnerabil = 1; let a = r.pas(l); l.muta(a.dx); l.pas(); if var b = l.boss, b.pas == .lupta { b.faza = 2; b.viata = b.viataMax * 0.25; l.boss = b }
            if l.boss?.soare == true { for e in l.evenimente { if case .caldura(false) = e { valuri += 1; x = l.caldura.loc[0] } }; if l.caldura.viu { mers = max(mers, abs(l.caldura.loc[0] - x)) } }; l.evenimente.removeAll() }
        #expect(valuri == 4 && mers > 25)
    }
    @Test func endlessTrecePrinForja() {
        #expect((0..<60).allSatisfy { Endless.zona($0, nivel: 200) < 8 }); #expect(Set((0..<60).map { Endless.zona($0, nivel: 300) }) == Set(0..<12))
        for k in 0..<30 { let n = Endless.sector(k, samanta: 5, putere: 2, nivel: 300).0, z = Endless.zona(k, nivel: 300) / 4; #expect((n.caldura != nil) == (z == 2) && (n.cristale != nil) == (z == 1 && n.cristale != nil)) }
    }
}
