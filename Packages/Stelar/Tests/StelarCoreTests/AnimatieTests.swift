import Foundation
import Testing
import StelarCore
@testable import StelarRegie

/// Aceleași liste de desenare pe care le afișează ceasul, verificate cadru cu cadru.
private let arta = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/StelarJoc/Resources/Arta")
func paginaNavei(_ id: String) -> Data { try! Data(contentsOf: arta.appendingPathComponent("nava_\(id).json")) }
let tabel = try! Tabel(try! Data(contentsOf: arta.appendingPathComponent("atlas.json")), nava: "scanteia", paginaNavei("scanteia"))
func paginaSefului(_ id: String) -> PaginaSef { try! PaginaSef(id, Data(contentsOf: arta.appendingPathComponent("sef_\(id).json"))) }
private func ruleaza(_ s: String, _ n: Int, _ f: (Int, Regie) -> Void) { let q = Scenariu(s, tabel); for k in 0..<n { q.cadru(k); if let c = q.r.sefCerut, q.r.sef?.nume != c { q.r.sef = paginaSefului(c) }; f(k, q.r) } }
private let scene = ["viraj", "ultimata:1:nova", "ultimata:1:singularitate", "ultimata_viraj:1:nova", "ultimata_viraj:1:singularitate", "lovitura", "distrugere"]

@Suite struct AnimatieTests {
    @Test(arguments: scene + ["joc:5:nova:mediu", "joc:3:singularitate:bun", "joc:24:nova:bun", "joc:44:puls:mediu", "joc:93:timp:bun", "sef:25:nova:bun", "sef:50:nova:bun", "sef:75:nova:bun", "sef:100:nova:bun"]) func faraSalturiSiFaraValoriGresite(_ s: String) {
        var xv: Double?, yv = 0.0, bv = 0, ov = 0, primul = true, maxim = 0
        ruleaza(s, s.hasPrefix("joc") || s.hasPrefix("sef") ? 3000 : 330) { k, r in
            maxim = max(maxim, r.desene.count); for d in r.desene { let ok = d.x.isFinite && d.y.isFinite && d.sx.isFinite && d.sy.isFinite && d.rot.isFinite && d.c.w <= 4 && d.c.w >= 0 && abs(d.x) < 900 && abs(d.y) < 900; #expect(ok, "\(s) cadrul \(k): \(d)") ; if !ok { return } }
            guard r.lupta.faza != .victorie, r.lupta.faza != .infrangere, let n = r.desene.last(where: { $0.mat == .nava }) else { return }
            guard let i = r.corp.firstIndex(of: n.cadru) else { #expect(r.lupta.nava.viata <= 1, "\(s) cadrul \(k): alt cadru decât nava"); primul = true; return }; let b = i % r.viraje, o = i / r.viraje
            // (la ultima viață nava are cadrele ei, cu blindajul crăpat)
            // nava stă exact unde spune coroana (rotunjit la pixel), plus tremurul camerei
            #expect(abs(n.x - r.lupta.nava.x) < 5.5)
            if let x = xv, !primul { #expect(abs(n.x - x) < 14 && abs(n.y - yv) < 9, "\(s) cadrul \(k): salt \(n.x - x), \(n.y - yv)"); #expect(abs(b - bv) <= 4 && abs(o - ov) <= 2, "\(s) cadrul \(k): înclinare \(bv)→\(b), aripi \(ov)→\(o)") }
            primul = false; xv = n.x; yv = n.y; bv = b; ov = o
        }
        #expect(maxim < 200)
    }
    @Test func explozieFaraCadreSarite() {
        var v: [Int: Int] = [:]; let a = Set(tabel.sir("foc_a") + tabel.sir("foc_b")); var vazute = 0
        ruleaza("distrugere", 260) { k, r in
            var acum: [Int: Int] = [:]; for d in r.desene where d.mat == .fx && a.contains(d.cadru) { let cheie = Int(d.rot * 1e6); acum[cheie] = d.cadru; if let u = v[cheie] { #expect(d.cadru - u >= 0 && d.cadru - u <= 2, "cadrul \(k): \(u) → \(d.cadru)") } else { vazute += 1 } }; v = acum
        }; #expect(vazute >= 5)
    }
    @Test func raspunsInPrimulCadru() {
        // tragere, înclinare, ultimată și lovitură: ceva se schimbă pe ecran în cel mult două cadre
        let u = Scenariu("ultimata:1:nova", tabel); for k in 0..<90 { u.cadru(k) }; let e = u.r.desene.count; u.r.semnale.removeAll(); u.cadru(90); #expect(u.r.desene.count >= e + 8)
        let v = Scenariu("viraj", tabel); for k in 0..<73 { v.cadru(k) }; let x = v.r.lupta.nava.x; v.r.muta(6); v.r.cadru(1 / 60.0); #expect(v.r.desene.last { $0.mat == .nava }!.x > x + 4); let b = { v.r.corp.firstIndex(of: v.r.desene.last { $0.mat == .nava }!.cadru)! % v.r.viraje }; v.r.muta(6); v.r.cadru(1 / 60.0); #expect(b() > 10)
    }
    @Test func sunetulSiVibratiaVinInCadrulImpactului() {
        let q = Scenariu("lovitura", tabel); for k in 0..<90 { q.cadru(k) }; q.r.semnale.removeAll(); q.r.proba { $0.probaLovitura(V2($0.nava.x - 6, Ecran.navaY + 7)) }; #expect(q.r.semnale.contains { $0.sunet == "scut" && $0.vibratie == .lovitura })
    }
    @Test func cadreDubleLaMiscareContinua() {
        // ceasul ecranului tremură puțin; poziția proiectilelor avansează totuși la fiecare cadru
        let q = Scenariu("viraj", tabel); for k in 0..<70 { q.cadru(k) }; var z = Zar(4), y: Double?
        for _ in 0..<14 { q.r.cadru(1 / 60.0 + z.range(-0.003, 0.003)); let t = q.r.desene.filter { $0.mat == .lumina && $0.cadru == q.r.tir }.map(\.y).max(); if let a = t, let b = y, a > b { #expect(a - b > 5 && a - b < 10) }; y = t }
    }
    @Test func toateSuneteleExista() {
        let d = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources"), t = try! String(contentsOf: d.appendingPathComponent("StelarRegie/Regie.swift"), encoding: .utf8)
        var n = 0; for l in t.components(separatedBy: "suna(").dropFirst() { let a = l.prefix { $0 != "," }; for q in a.components(separatedBy: "\"").enumerated() where q.offset % 2 == 1 && q.element != "lance" { n += 1; #expect(FileManager.default.fileExists(atPath: d.appendingPathComponent("StelarJoc/Resources/Sunete/\(q.element).wav").path), "\(q.element)") } }; #expect(n > 25)
    }
    /// Câte noduri pregătește Pictor.swift (`Mat.rezerva`): dacă o luptă ar cere mai multe, ceva n-ar mai fi desenat.
    @Test(arguments: [1, 2, 3, 4, 5, 13, 19, 24, 40, 50, 69, 80, 88, 90, 95, 97, 99, 100, 112, 132, 134, 154, 170, 195, 197, 200, 204, 219, 224, 245, 250, 264, 275, 294, 299, 300, 304, 319, 324, 340, 345, 350, 360, 375, 390, 394, 399, 400, 409, 419, 420, 424, 425, 434, 445, 450, 460, 469, 470, 475, 484, 490, 495, 499, 500]) func nodurileAjung(_ n: Int) throws {
        let u = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/StelarJoc/Pictor.swift"), t = try String(contentsOf: u, encoding: .utf8), m = Dictionary(uniqueKeysWithValues: Mat.allCases.map { ($0, $0.rezerva) })
        #expect(t.contains("Mat.allCases.map { ($0, $0.rezerva) }"), "Pictor.swift nu mai pregătește cât spune Mat.rezerva")
        for u in ["nova", "singularitate"] { for (f, z) in [("incepator", 3), ("bun", 8), ("bun", 1)] { ruleaza("joc:\(n):\(u):\(f):\(z)", 4200) { k, r in var c: [Mat: Int] = [:]; for d in r.desene { c[d.mat, default: 0] += 1 }; for (q, v) in c where v > m[q]! { Issue.record("\(q): \(v) din \(m[q]!) la cadrul \(k)") } } } }
    }
    /// Aceeași verificare cu toate răsplățile purtate deodată: Coasa, Eclipsa Totală, Pip, cristalizarea și cele două nave, în Carieră, în Endless și în Hangar.
    @Test(arguments: ["joc:95:totala:bun:1:coasa/infinitul/4/cpta", "joc:300:totala:bun:2:coasa/fantoma/4/cpta", "joc:470:totala:mediu:1:coasa/infinitul/4/cpta", "joc:499:totala:bun:3:coasa/infinitul/4/cpta", "endless:9:totala:bun:3/infinitul/4/cpta", "endless:14:totala:mediu:5/fantoma/4/cpta", "hangar/infinitul/3/cpta", "hangar/fantoma/3/c", "trofeu/trofeu_coroana", "trofeu/trofeu_safir"]) func nodurileAjungCuRasplati(_ n: String) throws {
        let u = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/StelarJoc/Pictor.swift"), t = try String(contentsOf: u, encoding: .utf8), m = Dictionary(uniqueKeysWithValues: Mat.allCases.map { ($0, $0.rezerva) })
        #expect(t.contains("Mat.allCases.map { ($0, $0.rezerva) }"), "Pictor.swift nu mai pregătește cât spune Mat.rezerva")
        ruleaza(n, 4200) { k, r in var c: [Mat: Int] = [:]; for d in r.desene { c[d.mat, default: 0] += 1 }; for (q, v) in c where v > m[q]! { Issue.record("\(q): \(v) din \(m[q]!) la cadrul \(k)") } }
    }
    /// În pauză lupta stă, dar nava ascultă de coroană; la reluare nimic nu sare.
    @Test func pauzaTineLuptaPeLoc() {
        let r = Regie(tabel, Lupta(nivel: 2)); for _ in 0..<240 { r.cadru(1.0 / 60) }; let t = r.lupta.timp, x = r.lupta.nava.x, e = r.lupta.inamici.map(\.p.y); r.stai = true
        for _ in 0..<120 { r.muta(0.2); r.cadru(1.0 / 60) }; #expect(r.lupta.timp == t && r.lupta.inamici.map(\.p.y) == e); #expect(abs(r.lupta.nava.x - x - 24) < 1e-6); r.stai = false; r.cadru(1.0 / 60); #expect(r.lupta.timp > t && r.lupta.timp < t + 0.05)
    }
    /// Trecerea din ecranul de pornire în luptă este continuă: nava coboară, planeta alunecă.
    /// Scenele de final din capturi ajung chiar la final: nava pleacă, respectiv este distrusă.
    @Test(arguments: [("joc:3:nova:bun:3", Faza.victorie), ("infrangere:2", .infrangere)]) func finalurile(_ n: String, _ f: Faza) {
        let q = Scenariu(n, tabel); for k in 0..<5400 where !q.r.plecat { q.cadru(k) }; #expect(q.r.plecat && q.r.lupta.faza == f)
    }
    @Test func dinVitrinaInLupta() {
        let v = Regie(tabel, Lupta(nivel: 1), .vitrina); for _ in 0..<200 { v.cadru(1.0 / 60) }; let r = Regie(tabel, Lupta(nivel: 1), .lupta, dinVitrina: true); r.dela = v.fundal; var y = v.desene.last { $0.mat == .nava }!.y, w = v.fundal.vedere
        for k in 0..<80 { r.cadru(1.0 / 60); let n = r.desene.last { $0.mat == .nava }!; #expect(abs(n.y - y) < 4, "cadrul \(k): \(n.y - y)"); y = n.y; let q = r.fundal.vedere; #expect(abs(q.x - w.x) < 3 && abs(q.w - w.w) < 0.02, "fundal \(k)"); w = q }; #expect(abs(y - Ecran.navaY) < 3)
    }
}
