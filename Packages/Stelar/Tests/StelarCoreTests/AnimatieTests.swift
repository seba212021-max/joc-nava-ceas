import Foundation
import Testing
import StelarCore
@testable import StelarRegie

/// Aceleași liste de desenare pe care le afișează ceasul, verificate cadru cu cadru.
private let tabel: Tabel = { let u = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/StelarJoc/Resources/Arta/atlas.json"); return try! Tabel(try! Data(contentsOf: u)) }()
private func ruleaza(_ s: String, _ n: Int, _ f: (Int, Regie) -> Void) { let q = Scenariu(s, tabel); for k in 0..<n { q.cadru(k); f(k, q.r) } }
private let scene = ["viraj", "ultimata:1:nova", "ultimata:1:singularitate", "ultimata_viraj:1:nova", "ultimata_viraj:1:singularitate", "lovitura", "distrugere"]

@Suite struct AnimatieTests {
    @Test(arguments: scene + ["joc:5:nova:mediu", "joc:3:singularitate:bun"]) func faraSalturiSiFaraValoriGresite(_ s: String) {
        var xv: Double?, yv = 0.0, bv = 0, ov = 0, primul = true, maxim = 0
        ruleaza(s, s.hasPrefix("joc") ? 3000 : 330) { k, r in
            maxim = max(maxim, r.desene.count); for d in r.desene { let ok = d.x.isFinite && d.y.isFinite && d.sx.isFinite && d.sy.isFinite && d.rot.isFinite && d.c.w <= 4 && d.c.w >= 0 && abs(d.x) < 900 && abs(d.y) < 900; #expect(ok, "\(s) cadrul \(k): \(d)") ; if !ok { return } }
            guard r.lupta.faza != .victorie, let n = r.desene.last(where: { $0.mat == .nava }) else { return }
            let i = r.corp.firstIndex(of: n.cadru)!, b = i % Regie.viraje, o = i / Regie.viraje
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
        let v = Scenariu("viraj", tabel); for k in 0..<73 { v.cadru(k) }; let x = v.r.lupta.nava.x; v.r.muta(6); v.r.cadru(1 / 60.0); #expect(v.r.desene.last { $0.mat == .nava }!.x > x + 4); let b = { v.r.corp.firstIndex(of: v.r.desene.last { $0.mat == .nava }!.cadru)! % Regie.viraje }; v.r.muta(6); v.r.cadru(1 / 60.0); #expect(b() > 10)
    }
    @Test func sunetulSiVibratiaVinInCadrulImpactului() {
        let q = Scenariu("lovitura", tabel); for k in 0..<90 { q.cadru(k) }; q.r.semnale.removeAll(); q.r.proba { $0.probaLovitura(V2($0.nava.x - 9, 62)) }; #expect(q.r.semnale.contains { $0.sunet == "scut" && $0.vibratie == .lovitura })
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
}
