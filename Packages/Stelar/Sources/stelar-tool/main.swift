import Foundation
import StelarCore
import StelarRegie

let a = Array(CommandLine.arguments.dropFirst())
switch a.first ?? "" {
case "robot":
    // stelar-tool robot [partide]: rata de reușită, durata și monedele pe fiecare nivel
    let n = UInt64(a.count > 1 ? Int(a[1]) ?? 20 : 20)
    print("nivel  jucător    ultimată        reușită  durată  lovituri 0  stele  monede  scor")
    for v in Catalog.comun.niveluri { for f in Robot.Fel.allCases { for u in ["nova", "singularitate"] {
        var ok = 0, t = 0.0, m = 0, s = 0, st = 0, fl = 0; for k in 0..<n { let r = Robot.joaca(nivel: v.nr, f, seed: k + 1, echipare: Echipare(ultimata: u)); ok += r.victorie ? 1 : 0; t += r.timp; m += r.monede; s += r.scor; st += r.stele; fl += r.victorie && r.faraLovitura ? 1 : 0 }
        let d = Double(n); print(String(format: "%3d    %@ %@ %5.0f%%  %5.0f s  %5.0f%%  %6.1f  %6.0f  %6.0f", v.nr, f.rawValue.padding(toLength: 10, withPad: " ", startingAt: 0), u.padding(toLength: 14, withPad: " ", startingAt: 0), 100 * Double(ok) / d, t / d, 100 * Double(fl) / d, Double(st) / d, Double(m) / d, Double(s) / d))
    } } }
case "cadre":
    // stelar-tool cadre <atlas.json> <iesire.bin> <scena> [start] [secunde]: lista de desenare a fiecărui cadru, pentru previzualizare
    let t = try! Tabel(try! Data(contentsOf: URL(fileURLWithPath: a[1]))), sc = Scenariu(a[3], t), start = a.count > 4 ? Double(a[4])! : 0, sec = a.count > 5 ? Double(a[5])! : 5; var out = Data(), k = 0, maxim = 0
    while Double(k) / 60 < start + sec {
        sc.cadru(k); k += 1; guard Double(k) / 60 > start else { continue }
        let r = sc.r, f = r.fundal; maxim = max(maxim, r.desene.count); var v: [Float] = [Float(r.desene.count)]; for q in [f.vedere, f.nori, f.soare, f.unda1, f.unda2, f.gaura, f.ambient, f.culoare] { for i in 0..<4 { v.append(q[i]) } }
        for d in r.desene { v += [Float(d.mat.rawValue), Float(d.cadru), Float(d.x), Float(d.y), Float(d.sx), Float(d.sy), Float(d.rot)]; for q in [d.c, d.p, d.q, d.l1, d.c1, d.l2, d.c2] { for i in 0..<4 { v.append(q[i]) } } }
        v.withUnsafeBytes { out.append(contentsOf: $0) }
    }
    try! out.write(to: URL(fileURLWithPath: a[2])); let l = sc.r.lupta; print("cadre \(k), cel mult \(maxim) desene, timp \(Int(l.timp)) s, viata \(l.nava.viata), \(l.faza)")
default: print("comenzi: robot [partide]")
}
