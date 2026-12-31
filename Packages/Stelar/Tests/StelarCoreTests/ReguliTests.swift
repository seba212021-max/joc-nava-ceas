import Foundation
import Testing
@testable import StelarCore

private func pana(_ l: inout Lupta, _ s: Double, _ f: (inout Lupta) -> Void = { _ in }) { let t = l.timp + s; while l.timp < t { f(&l); l.pas() } }
private func gol(_ l: Lupta) -> Lupta { var l = l; for i in l.inamici.indices { l.inamici[i].stare = .liber }; for i in l.gloante.indices { l.gloante[i].viu = false }; return l }

@Suite struct CoroanaTests {
    let c = Comenzi(), u = Coroana.unitatiPeTura
    @Test func jumatateDeRotatieAcoperaEcranul() {
        var k = Coroana(); _ = k.citire(0, c); var x = 0.0
        for i in 1...120 { x += k.citire(u * 0.5 * Double(i) / 120, c) }
        #expect(abs(x - (Ecran.w - 2 * Ecran.margine)) < 6)
    }
    @Test func faraCursaMoartaLaMargine() {
        var k = Coroana(), l = Lupta(nivel: 1); _ = k.citire(0, c); var v = 0.0, t = 0.0
        for _ in 0..<200 { v += 2; t += 1 / 60.0; l.muta(k.citire(v, c)) }; #expect(l.nava.x == Ecran.w - Ecran.margine)
        v -= 0.5; t += 1 / 60.0; l.muta(k.citire(v, c)); #expect(l.nava.x < Ecran.w - Ecran.margine - 1)
    }
    @Test func schimbareaDeSensEsteImediata() {
        var k = Coroana(); _ = k.citire(0, c); let a = k.citire(3, c), b = k.citire(2, c); #expect(a > 0 && b < 0)
    }
    @Test func treceaPesteCapete() {
        var k = Coroana(); _ = k.citire(999.9, c); let d = k.citire(-999.9, c); #expect(d > 0 && d < 40)
        let e = k.citire(999.9, c); #expect(e < 0 && e > -40)
    }
    @Test func dupaPierdereaFocusuluiNuSare() { var k = Coroana(); _ = k.citire(0, c); _ = k.citire(5, c); k.uita(); let d = k.citire(400, c); #expect(d == 0) }
    @Test func sensibilitateSiInversare() {
        var x: [Double] = []; for s in 1...5 { var q = Comenzi(); q.sensibilitate = s; var k = Coroana(); _ = k.citire(0, q); x.append(k.citire(1, q)) }; #expect(x == x.sorted() && Set(x).count == 5)
        var q = Comenzi(); q.inversat = true; var k = Coroana(); _ = k.citire(0, q); let d = k.citire(1, q); #expect(d < 0)
    }
}

@Suite struct ArmeTests {
    @Test func tunurileAlterneaza() {
        var l = Lupta(nivel: 1); var t: [Int] = []; while t.count < 8 { l.pas(); for case .foc(let k) in l.evenimente { t.append(k) }; l.evenimente.removeAll() }; #expect(t == [0, 1, 0, 1, 0, 1, 0, 1])
    }
    @Test func bonusulRapidTrageMaiDes() {
        func n(_ b: Bool) -> Int { var l = Lupta(nivel: 1), k = 0; pana(&l, 1); l.evenimente.removeAll(); pana(&l, 2) { if b { $0.bonusuri[0] = 1 }; for case .foc in $0.evenimente { k += 1 }; $0.evenimente.removeAll() }; return k }
        #expect(Double(n(true)) > Double(n(false)) * 1.5)
    }
    @Test func glonteleInamicLoveste() {
        var l = gol(Lupta(nivel: 1)); pana(&l, 1); l = gol(l); l.trageInamic(V2(l.nava.x, 90), V2(0, -80)); pana(&l, 0.8); #expect(!l.nava.scut && l.nava.viata == 3 && l.lovituri == 1)
        l.nava.invulnerabil = 0; l = gol(l); l.trageInamic(V2(l.nava.x, 90), V2(0, -80)); pana(&l, 0.8); #expect(l.nava.viata == 2)
    }
    @Test func treceaRazantDaPuncteFaraRana() {
        var l = Lupta(nivel: 1); pana(&l, 1); l = gol(l); l.evenimente.removeAll(); let s = l.scor; l.trageInamic(V2(l.nava.x + 9.5, 90), V2(0, -90)); var n = 0; pana(&l, 0.8) { for case .razant in $0.evenimente { n += 1 }; $0.evenimente.removeAll() }; #expect(n == 1 && l.lovituri == 0 && l.scor > s)
    }
    @Test func hitboxulEsteMaiMicDecatNava() { #expect(Nava.raza * 2 < 40 * 0.35) }
    @Test func dupaLovituraEsteScurtInvulnerabila() { var l = Lupta(nivel: 1); pana(&l, 1); l.loveste(V2(100, 60)); let v = l.nava.viata; l.loveste(V2(100, 60)); #expect(l.nava.viata == v && l.lovituri == 1) }
}

@Suite struct UltimateTests {
    private func gata(_ u: String) -> Lupta { var l = Lupta(nivel: 1, echipare: Echipare(ultimata: u)); pana(&l, 1); l.ultimata.incarcare = 1; l.evenimente.removeAll(); return l }
    @Test func pornestePeLoc() { var l = gata("nova"); l.atinge(); #expect(l.ultimata.activa && l.evenimente.contains(.ultimata)) }
    @Test func cooldownulSeRespecta() {
        var l = gata("nova"); l.atinge(); while l.ultimata.activa { l.pas() }; #expect(l.ultimata.incarcare < 0.1); l.evenimente.removeAll(); l.atinge(); #expect(!l.ultimata.activa && l.evenimente.contains(.preaDevreme))
        var t = 0.0; while !l.ultimataGata { l.pas(); t += Lupta.dt; l.nava.invulnerabil = 1 }; #expect(t > 12 && t < 18.2)
    }
    @Test func atingereaPreaDevremeSeTineMinte() { var l = gata("nova"); l.ultimata.incarcare = 1 - 0.2 / 18; l.atinge(); #expect(!l.ultimata.activa && !l.evenimente.contains(.preaDevreme)); pana(&l, 0.3); #expect(l.ultimata.activa) }
    @Test func limitaDeTreiFolosiri() {
        var l = gata("singularitate"), n = 0; for _ in 0..<12 { l.nava.invulnerabil = 9; if l.ultimataGata { l.atinge(); n += 1 }; pana(&l, 4) { $0.nava.invulnerabil = 9 }; if l.faza != .lupta { break } }; #expect(n == 3 && l.ultimata.folosiri == 0)
    }
    @Test func razaStergeProiectilele() { var l = gata("nova"); l.atinge(); pana(&l, 0.6); l.trageInamic(V2(l.nava.x + 4, 150), V2(0, -120)); let v = l.lovituri; pana(&l, 0.8); #expect(l.lovituri == v) }
    @Test func atingereaInTimpulUltimateiNuFaceNimic() { var l = gata("nova"); l.atinge(); l.evenimente.removeAll(); l.atinge(); #expect(l.evenimente.isEmpty) }
}

@Suite struct ProgresTests {
    @Test func banulNuSePierde() {
        // toate monedele platite ajung în rezultat, oricât de multe ar fi pe ecran
        for n in 1...4 { let r = Robot.joaca(nivel: n, .bun), rec = Economie.recompensa(nivel: n); #expect(r.victorie && Double(r.monede) > rec * 0.6 && Double(r.monede) < rec * 3) }
    }
    @Test func stelele() {
        var p = Progres(); #expect(p.urmator == 1 && p.deschis(1) && !p.deschis(2)); let r = Rezultat(victorie: true, stele: 2, monede: 90, scor: 500); let a = p.adauga(r, nivel: 1); #expect(a); #expect(p.urmator == 2 && p.stele(la: 1) == 2 && p.monede == 90)
        let b = p.adauga(Rezultat(victorie: true, stele: 1, monede: 10, scor: 100), nivel: 1); #expect(!b); #expect(p.stele(la: 1) == 2 && p.monede == 100); p.adauga(Rezultat(monede: 5), nivel: 2); #expect(p.urmator == 2 && p.monede == 105)
    }
    @Test func infrangereaPlatesteMinimZeceLaSuta() { var l = Lupta(nivel: 1); pana(&l, 1); l.nava.scut = false; for _ in 0..<3 { l.nava.invulnerabil = 0; l.loveste(V2(100, 60)) }; #expect(l.faza == .infrangere && l.rezultat.monede >= Int(l.recompensa * 0.1)) }
    /// Rejucarea plătește 40%, iar o stea nouă se plătește întreg.
    @Test func rejucarea() {
        #expect(abs(Lupta(nivel: 3, reluat: true).recompensa - Economie.recompensa(nivel: 3) * 0.4) < 1e-9)
        var p = Progres(); p.adauga(Rezultat(victorie: true, stele: 1, monede: 100), nivel: 1); p.adauga(Rezultat(victorie: true, stele: 3, monede: 40), nivel: 1); #expect(p.monede == 140 + Int((0.24 * Economie.recompensa(nivel: 1)).rounded())); p.adauga(Rezultat(victorie: true, stele: 3, monede: 40), nivel: 1); #expect(p.monede == 180 + Int((0.24 * Economie.recompensa(nivel: 1)).rounded()))
    }
    @Test func costuri() { #expect(Economie.costNava(0, treapta: 1) == 30 && Economie.costUltimata(1) == 400 && Economie.costArma(1) == 150); #expect(Economie.recompensa(nivel: 5) == 80 * (1 + 5.0 / 12) * 3); #expect(abs(Economie.efect(20, .damage) - 2) < 1e-9) }
}

@Suite struct SalvareTests {
    private func dosar() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent("stelar-\(UUID().uuidString)") }
    @Test func seIntoarceIdentic() { let u = dosar(); var p = Progres(); p.monede = 321; p.stele = [3, 1]; p.comenzi.sensibilitate = 5; let d = Depozit(u); #expect(d.salveaza(p)); #expect(Depozit(u).incarca() == p) }
    @Test func copiaStricataSeRecupereaza() throws {
        let u = dosar(), d = Depozit(u); var p = Progres(); for k in 1...5 { p.monede = k; d.salveaza(p) }
        try Data("stelar 5 aa\n{".utf8).write(to: d.fisier(5 % 3)); let e = Depozit(u); #expect(e.incarca().monede == 4 && e.recuperat); p.monede = 9; e.salveaza(p); #expect(Depozit(u).incarca().monede == 9)
    }
    @Test func toateStricatePornesteDeLaZero() throws { let u = dosar(), d = Depozit(u); for i in 0..<3 { try Data([1, 2, 3]).write(to: d.fisier(i)) }; #expect(d.incarca() == Progres()) }
    @Test func salvareVecheFaraCampuriNoi() throws { let p = try JSONDecoder().decode(Progres.self, from: Data(#"{"monede":77,"stele":[2,9],"ceva":true}"#.utf8)); #expect(p.monede == 77 && p.stele == [2, 3] && p.sunet && p.versiune == Progres.versiuneCurenta) }
}

@Suite struct MonedeInLuptaTests {
    @Test func inchisInMijloculLuptei() {
        let u = FileManager.default.temporaryDirectory.appendingPathComponent("stelar-\(UUID().uuidString)"); var p = Progres(); p.monede = 100; p.monedeLupta = 37; Depozit(u).salveaza(p)
        var q = Depozit(u).incarca(); q.recupereaza(); #expect(q.monede == 137 && q.monedeLupta == 0); q.recupereaza(); #expect(q.monede == 137)
    }
    @Test func terminareaNuLeNumaraDeDouaOri() { var p = Progres(); p.monedeLupta = 37; p.adauga(Rezultat(victorie: true, stele: 1, monede: 50), nivel: 1); p.recupereaza(); #expect(p.monede == 50) }
    @Test func copiaDePeIphone() { var p = Progres(); p.monede = 9; var d = Depozit.date(p); #expect(Depozit.citesteDate(d) == p); d[d.count - 3] ^= 1; #expect(Depozit.citesteDate(d) == nil && Depozit.citesteDate(Data()) == nil) }
    @Test func manaStangaOglindeste() { var c = Comenzi(); #expect(c.semn == 1); c.mainStanga = true; #expect(c.semn == -1); c.inversat = true; #expect(c.semn == 1) }
}

/// Economia pe toate cele 500 de niveluri, simulată pentru trei stiluri de joc.
@Suite struct EconomieTests {
    @Test(arguments: Simulare.Stil.allCases) func nuObligaLaRepetare(_ s: Simulare.Stil) { let R = (1...20).map { Simulare.ruleaza(s, seed: UInt64($0)) }; #expect(R.map(\.repetare).reduce(0, +) / 20 < 0.15); #expect(R.allSatisfy { $0.incercari < 1000 }) }
    /// Formula de mai sus nu ajunge: aici robotul joacă pe bune, cu ce are fiecare stil, până câștigă. Fiecare al 7-lea nivel, plus ultimul.
    @Test(arguments: Simulare.Stil.allCases) func fiecareStilTerminaCariera(_ s: Simulare.Stil) {
        let N = Array(stride(from: 4, through: 500, by: 7)) + [500], E = (1...2).map { Simulare.echipamente(s, seed: UInt64($0), la: 500) }; var incercari = 0, jucate = 0
        for n in N { for k in 0..<2 { let r = Robot.panaCastiga(nivel: n, .mediu, seed: UInt64(k + 1), echipare: E[k][n - 1]); #expect(r.gata && r.timp < 240, "nivelul \(n)"); incercari += r.incercari; jucate += 1 } }
        #expect(1 - Double(jucate) / Double(incercari) < 0.15)
    }
    /// O navă rămasă în urmă este ajutată, dar una mai bună rămâne mai bună; navele cumpărate la timp și Endless nu primesc nimic.
    @Test func navaVecheTinePasul() {
        let c = Catalog.comun, v = c.nava("scanteia"), b = c.nava("eclipsa"); #expect(Economie.tinePasul(v, nivel: 60) == 1 && Economie.tinePasul(b, nivel: 500) == 1)
        for n in [100, 250, 400, 500] { let a = Economie.tinePasul(v, nivel: n); #expect(a > 1 && a * v.damage * v.atac * 1.25 < b.damage * b.atac * Economie.tinePasul(b, nivel: n)) }
        var e = Echipare(); e.damage = 20; e.viata = 20; let t = Lupta(nivel: 500, echipare: e).nava.viataMax; #expect(t == 10 && Lupta(nivel: 1, echipare: e).nava.viataMax == 7)
        #expect(Lupta(runda: Runda(samanta: 1, echipare: e, nivel: 500)).nava.viataMax == 7)
    }
    @Test func primeleLucruriVinRepede() { let R = (1...20).map { Simulare.ruleaza(.cumparaTot, seed: UInt64($0)) }; func m(_ k: String) -> Int { R.map { $0.primul[k] ?? 999 }.reduce(0, +) / 20 }; #expect((5...11).contains(m("ultimata")) && (9...18).contains(m("arma")) && (13...24).contains(m("nava"))) }
    @Test func endlessNuEsteMinaDeBani() { func b(_ s: Simulare.Stil) -> Double { (1...20).map { let r = Simulare.ruleaza(s, seed: UInt64($0)); return Double(r.castigat) / r.minute }.reduce(0, +) / 20 }; #expect(b(.multEndless) < b(.cumparaTot) * 1.5) }
}

@Suite struct NiveluriTests {
    /// Fiecare salvă lasă loc de trecut: se încearcă toate locurile de pe ecran, cu viteza unei mâini obișnuite.
    @Test(arguments: 1...5) func existaMereuUnLocLiber(_ n: Int) {
        var rau = 0; _ = Robot.joaca(nivel: n, .bun, seed: 3) { l in
            guard l.tick % 6 == 0 else { return }; var liber = false
            var x = Ecran.margine; while x <= Ecran.w - Ecran.margine, !liber { var ok = true; for g in l.gloante where g.viu && g.v.y < 0 { let t = (g.p.y - Ecran.navaY) / -g.v.y; if t > -0.1, t < 0.6, abs(g.p.x + g.v.x * t - x) < Nava.raza + 5 { ok = false } }; for c in l.coloane where c.viu && c.t < c.anunt + c.tine { if abs(c.x - x) < c.latime / 2 + 6 { ok = false } }; liber = ok; x += 2 }
            if !liber { rau += 1 }
        }; #expect(rau == 0)
    }
    /// Mulți inamici deodată, dar fiecare cu locul lui, sus; jos rămâne doar nava.
    @Test(arguments: [1, 2, 3, 4, 5, 12, 23, 24, 44, 59, 77, 99]) func asaltulCresteFaraSuprapuneri(_ n: Int) {
        var l = Lupta(nivel: n, echipare: LumeaTests.E[0][n - 1]), rob = Robot(.mediu, seed: 5), maxim = 0, varf: [Int: Int] = [:]
        while l.timp < 150, l.faza != .victorie, l.boss == nil {
            l.nava.invulnerabil = 1; l.muta(rob.pas(l).dx); l.pas(); l.evenimente.removeAll(); let v = l.inamici.filter(\.viu); maxim = max(maxim, v.count); varf[l.valUrmator] = max(varf[l.valUrmator] ?? 0, v.count)
            if l.tick % 30 == 0 { for (i, a) in v.enumerated() { #expect(a.loc.y >= 105 && a.loc.y <= 200); for b in v[(i + 1)...] where l.cat.inamici[a.tip].fel != "kamikaze" && l.cat.inamici[b.tip].fel != "kamikaze" { #expect(abs(a.loc.x - b.loc.x) >= 12 || abs(a.loc.y - b.loc.y) >= 10, "\(a.loc) \(b.loc)") } } }
        }
        #expect(maxim >= 20); let k = l.nivel.valuri.count; #expect(varf.filter { $0.key > k / 2 }.values.max() ?? 0 >= varf[1]!)
    }
    @Test func navaStaInUltimaOptime() { #expect(57.0 * Ecran.scaraNava / 2 + Ecran.navaY < Ecran.h / 8 * 1.4 && 104.0 / 2 * Ecran.scaraNava <= Ecran.h / 8 + 1) }
    @Test func pericoleleSuntAnuntate() { let c = Coloana(); #expect(c.anunt >= 0.6) }
    @Test func acelasiSeedAcelasiRezultat() { #expect(Robot.joaca(nivel: 4, .mediu, seed: 8) == Robot.joaca(nivel: 4, .mediu, seed: 8)) }
    @Test(arguments: 1...5) func niveluriJucabile(_ n: Int) {
        var v = 0, t = 0.0; for s in 1...12 { let r = Robot.joaca(nivel: n, .mediu, seed: UInt64(s)); if r.victorie { v += 1; t += r.timp } }
        #expect(v >= 8 && t / Double(v) > 25 && t / Double(v) < 100)
    }
}
