import Foundation
import Testing
@testable import StelarCore

/// Răsplățile exclusive ale trofeelor Endless: ce dau, cum lucrează, că se salvează și că nu ajung la cine nu le-a câștigat.
@Suite struct RasplatiTests {
    @Test func fiecareTrofeuAreRasplataLui() {
        let c = Catalog.comun; #expect(c.trofee.map(\.id) == ["bronz", "argint", "aur", "safir", "rubin", "smarald", "ametist", "obsidian", "diamant", "coroana"]); #expect(c.trofee.allSatisfy { $0.gata })
        for i in 1..<c.trofee.count { #expect(c.trofee[i].timp > c.trofee[i - 1].timp && c.trofee[i].distruse > c.trofee[i - 1].distruse) }
        let ce: [Obiect] = [.coada("jar"), .vopsea("mercur"), .ultimata("ecou"), .extra("cristalizare"), .arma("coasa"), .extra("companie"), .nava("fantoma"), .ultimata("totala"), .vopsea("aurora"), .nava("infinitul")]
        var p = Progres(); p.monede = 99_999_999; p.cristale = 999
        for (t, o) in zip(c.trofee, ce) {
            // nici cu toți banii nu se cumpără; vine numai cu trofeul lui
            #expect(p.piedica(o) == .trofeu(t.id), "\(o)"); p.cumpara(o); #expect(!p.are(o)); let noi = p.trofee(la: t.timp, .timp).map(\.id); #expect(noi == [t.id]); #expect(p.are(o), "\(t.id) nu dă \(o)")
        }
        #expect(p.are(.extra("tema"))); #expect(p.trofeulUrmator() == nil)
        // totul rămâne după ce aplicația se închide
        #expect(Depozit.citesteDate(Depozit.date(p)) == p)
    }
    @Test func rasplatileSePornescSiSeOpresc() {
        var p = Progres(); let pus = p.echipeaza(.extra("companie")); #expect(!pus); #expect(p.gataDeLupta.extra.isEmpty); p.trofee(la: 9_000_000, .timp); #expect(Set(p.gataDeLupta.extra) == ["cristalizare", "companie", "tema"])
        p.echipeaza(.extra("companie")); #expect(!p.gataDeLupta.extra.contains("companie") && p.are(.extra("companie"))); p.echipeaza(.extra("companie")); #expect(p.gataDeLupta.extra.contains("companie"))
        // o salvare schimbată de mână nu poate porni ce nu a fost câștigat
        let q = try! JSONDecoder().decode(Progres.self, from: Data(#"{"extra":["nimic"],"echipare":{"nava":"infinitul","arma":"coasa","ultimata":"totala","extra":["companie"]}}"#.utf8)); #expect(q.extra.isEmpty && q.gataDeLupta.extra.isEmpty && q.gataDeLupta.nava == "scanteia" && q.gataDeLupta.arma == "impuls" && q.gataDeLupta.ultimata == "nova")
    }
    @Test func provocareaZileiNuAratăRasplatile() { let c = Catalog.comun; for k in 0..<400 { let e = Endless.zilnica(20270000 + k).echipare; #expect(c.nava(e.nava).trofeu == nil && c.arma(e.arma).trofeu == nil && c.ultimata(e.ultimata).trofeu == nil && e.extra.isEmpty) } }

    static func cu(_ n: String) -> Lupta { var l = Lupta(nivel: 1, echipare: Echipare(nava: n)); while l.faza != .lupta { l.pas() }; l.nava.scut = false; l.nava.scutReface = 99; l.nava.invulnerabil = 0; return l }
    @Test func fantomaLasaOLovituraSaTreaca() {
        var l = Self.cu("fantoma"); let v = l.nava.viata; #expect(l.fantomaGata); l.probaLovitura(V2(104, 30)); #expect(l.nava.viata == v && l.strabatuta && !l.fantomaGata && l.evenimente.contains { if case .strabate = $0 { true } else { false } })
        // a doua, imediat după, lovește; după 10 s este din nou pregătită
        for _ in 0..<Int(1.5 * 60) { l.valDe = 0; l.asteptare = 9; l.pas() }; l.nava.scut = false; l.nava.invulnerabil = 0; l.probaLovitura(V2(104, 30)); #expect(l.nava.viata == v - 1)
        l.nava.umbrita = Lupta.refacereFantoma; l.nava.invulnerabil = 0; l.probaLovitura(V2(104, 30)); #expect(l.nava.viata == v - 1)
    }
    @Test func infinitulCreste() {
        var l = Self.cu("infinitul"); let a = l.fortaNavei; for i in 0..<l.inamici.count { l.probaDistruge(i) }; l.nava.flux = min(1, l.nava.flux + 0.5); #expect(l.fortaNavei > a * 1.2); l.nava.flux = 5; l.nava.flux = min(1, l.nava.flux); #expect(l.fortaNavei <= a * 1.5 + 1e-9)
        let f = l.nava.flux; l.nava.invulnerabil = 0; l.nava.scut = false; l.probaLovitura(V2(104, 30)); #expect(l.nava.flux == f * 0.5)
    }
    @Test func coasaSeIntoarceSiTaie() {
        // lovește o dată la dus și o dată la întors, apoi se închide la navă
        var l = ToateArmele.tinta(.coasa, la: [V2(104, 120)]); l.nava.racire = 0; l.pas(); l.nava.racire = 99; let unu = l.trageri.first { $0.viu }!.dmg, d = ToateArmele.dauna(&l, 2)[0]; #expect(d > unu * 1.9 && d < unu * 2.1); #expect(!l.trageri.contains { $0.viu })
        // din când în când taie un proiectil ușor, dar nu ține loc de scut
        var q = ToateArmele.tinta(.coasa, la: [V2(20, 210)]), taiate = 0; for _ in 0..<720 { if q.tick % 20 == 0 { q.trageInamic(V2(q.nava.x, 175), V2(0, -40)) }; q.valDe = 0; q.asteptare = 9; q.pas(); taiate += q.evenimente.filter { if case .sters = $0 { true } else { false } }.count; q.evenimente.removeAll() }; #expect((3...6).contains(taiate), "\(taiate)")
    }
    @Test func eclipsaTotalaOpresteFocul() {
        var l = ToateArmele.tinta(.impuls, .totala, la: [V2(60, 160), V2(150, 160)]); #expect(l.ultimata.folosiri == 1); for i in 0..<2 { l.inamici[i].foc = 0 }; l.trageInamic(V2(104, 100), V2(0, -20)); l.ultimata.incarcare = 1; l.atinge()
        for _ in 0..<Int(3.9 * 60) { l.valDe = 0; l.asteptare = 9; l.pas(); if l.ultimata.pas == .descarca { #expect(!l.gloante.contains { $0.viu }) } }
        #expect(l.inamici[0].viata < l.inamici[0].viataMax && l.inamici[1].viata < l.inamici[1].viataMax); _ = ToateArmele.dauna(&l, 1); l.ultimata.incarcare = 1; #expect(!l.ultimataGata)
        var e = Echipare(ultimata: "totala"); e.ultimataTreapta = 5; #expect(Lupta(nivel: 1, echipare: e).ultimata.folosiri == 1)
    }
    @Test func pipAduceMonedele() {
        // nava stă într-un colț; monedele cad în celălalt
        func monede(_ cuPip: Bool) -> Int { var e = Echipare(); e.extra = cuPip ? ["companie"] : []; var l = Lupta(nivel: 1, echipare: e); while l.faza != .lupta { l.pas() }; l.nava.x = 30; for _ in 0..<600 { if l.tick % 60 == 0 { l.prada[l.prada.firstIndex { !$0.viu }!] = Prada(viu: true, p: V2(150, 120), v: V2(0, -20), valoare: 5) }; l.nava.invulnerabil = 9; l.nava.x = 30; l.valDe = 0; l.asteptare = 9; l.pas(); l.evenimente.removeAll(); if let q = l.pip { #expect(q.p.x > -20 && q.p.x < 228 && q.p.y > -20 && q.p.y < 260) } }; return l.monede }
        let cu = monede(true), fara = monede(false); #expect(cu > fara + 10, "cu Pip \(cu), fără \(fara)")
    }
    /// Orice combinație de răsplăți joacă un nivel și o rundă Endless fără să strice nimic.
    @Test(arguments: ["fantoma", "infinitul"]) func seJoaca(_ n: String) {
        var e = Echipare(nava: n, arma: "coasa", ultimata: "totala", damage: 10, atac: 10, viata: 10); e.extra = ["cristalizare", "companie", "tema"]; let r = Robot.joaca(nivel: 200, .mediu, seed: 4, echipare: e); #expect(r.victorie); #expect(Robot.endless(.mediu, seed: 4, echipare: e, nivel: 200).timp > 60)
    }
}
