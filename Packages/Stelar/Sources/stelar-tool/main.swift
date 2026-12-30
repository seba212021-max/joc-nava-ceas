import Foundation
import StelarCore
import StelarRegie

let a = Array(CommandLine.arguments.dropFirst())
func citit(_ p: String) -> Data { try! Data(contentsOf: URL(fileURLWithPath: p)) }
func tabelul(_ p: String, _ n: String) -> Tabel { try! Tabel(citit(p), nava: n, citit(p.replacingOccurrences(of: "atlas.json", with: "nava_\(n).json"))) }
switch a.first ?? "" {
case "robot":
    // stelar-tool robot [partide]: rata de reușită, durata și monedele pe fiecare nivel
    let n = UInt64(a.count > 1 ? Int(a[1]) ?? 20 : 20)
    print("nivel  jucător    ultimată        reușită  durată  lovituri 0  stele  monede  scor")
    for v in Catalog.comun.niveluri { for f in Robot.Fel.allCases { for u in ["nova", "singularitate"] {
        var ok = 0, t = 0.0, m = 0, s = 0, st = 0, fl = 0; for k in 0..<n { let r = Robot.joaca(nivel: v.nr, f, seed: k + 1, echipare: Echipare(ultimata: u)); ok += r.victorie ? 1 : 0; t += r.timp; m += r.monede; s += r.scor; st += r.stele; fl += r.victorie && r.faraLovitura ? 1 : 0 }
        let d = Double(n); print(String(format: "%3d    %@ %@ %5.0f%%  %5.0f s  %5.0f%%  %6.1f  %6.0f  %6.0f", v.nr, f.rawValue.padding(toLength: 10, withPad: " ", startingAt: 0), u.padding(toLength: 14, withPad: " ", startingAt: 0), 100 * Double(ok) / d, t / d, 100 * Double(fl) / d, Double(st) / d, Double(m) / d, Double(s) / d))
    } } }
case "arme":
    // stelar-tool arme [partide]: aceeași navă, fiecare armă; robotul mediu
    let n = UInt64(a.count > 1 ? Int(a[1]) ?? 20 : 20); print("armă         " + Catalog.comun.niveluri.map { "nivel \($0.nr)      " }.joined())
    for w in Arma.allCases { var s = w.rawValue.padding(toLength: 11, withPad: " ", startingAt: 0); for v in Catalog.comun.niveluri { var ok = 0, t = 0.0; for k in 0..<n { let r = Robot.joaca(nivel: v.nr, .mediu, seed: k + 1, echipare: Echipare(arma: w.rawValue)); ok += r.victorie ? 1 : 0; t += r.timp }; s += String(format: "%4.0f%% %4.0f s ", 100 * Double(ok) / Double(n), t / Double(n)) }; print(s) }
case "ultimate":
    // stelar-tool ultimate [partide]: aceeași navă și armă, fiecare ultimată; robotul începător și cel mediu
    let n = UInt64(a.count > 1 ? Int(a[1]) ?? 20 : 20); print("ultimată        nivel 3 înc.   nivel 3 med.   nivel 5 înc.   nivel 5 med.")
    for w in Ult.allCases { var s = w.rawValue.padding(toLength: 14, withPad: " ", startingAt: 0); for v in [3, 5] { for f in [Robot.Fel.incepator, .mediu] { var ok = 0, t = 0.0; for k in 0..<n { let r = Robot.joaca(nivel: v, f, seed: k + 1, echipare: Echipare(ultimata: w.rawValue)); ok += r.victorie ? 1 : 0; t += r.timp }; s += String(format: "  %4.0f%%  %4.0f s", 100 * Double(ok) / Double(n), t / Double(n)) } }; print(s) }
case "cadre":
    // stelar-tool cadre <atlas.json> <iesire.bin> <scena> [start] [secunde]: lista de desenare a fiecărui cadru, pentru previzualizare
    let t = tabelul(a[1], a.count > 3 ? Scenariu.nava(a[3]) : "scanteia"), sc = Scenariu(a[3], t), start = a.count > 4 ? Double(a[4])! : 0, sec = a.count > 5 ? Double(a[5])! : 5; var out = Data(), k = 0, maxim = 0
    while Double(k) / 60 < start + sec {
        sc.cadru(k); k += 1; guard Double(k) / 60 > start else { continue }
        let r = sc.r, f = r.fundal; maxim = max(maxim, r.desene.count); var v: [Float] = [Float(r.desene.count)]; for q in [f.vedere, f.nori, f.soare, f.unda1, f.unda2, f.gaura, f.ambient, f.culoare] { for i in 0..<4 { v.append(q[i]) } }
        for d in r.desene { v += [Float(d.mat.rawValue), Float(d.cadru), Float(d.x), Float(d.y), Float(d.sx), Float(d.sy), Float(d.rot)]; for q in [d.c, d.p, d.q, d.l1, d.c1, d.l2, d.c2] { for i in 0..<4 { v.append(q[i]) } } }
        v.withUnsafeBytes { out.append(contentsOf: $0) }
    }
    try! out.write(to: URL(fileURLWithPath: a[2])); try! Data(Scenariu.nava(a[3]).utf8).write(to: URL(fileURLWithPath: a[2] + ".nava")); let l = sc.r.lupta; print("cadre \(k), cel mult \(maxim) desene, timp \(Int(l.timp)) s, viata \(l.nava.viata), \(l.faza)")
case "economie":
    // cele trei stiluri de joc, pe toate cele 500 de niveluri, mediate pe 40 de jucători
    for s in Simulare.Stil.allCases { let R = (1...40).map { Simulare.ruleaza(s, seed: UInt64($0)) }; func m(_ f: (Simulare.Raport) -> Double) -> Double { R.map(f).reduce(0, +) / Double(R.count) }
        print(String(format: "%@: repetă %.1f%%, câștigă %.2f mil, cheltuie %.2f mil, rămân %.0f mii, %.1f nave, %.1f arme, %.1f ultimate, %.0f ore, %.0f monede/min", s.rawValue, m { $0.repetare } * 100, m { Double($0.castigat) } / 1e6, m { Double($0.cheltuit) } / 1e6, m { Double($0.ramas) } / 1e3, m { Double($0.nave) }, m { Double($0.arme) }, m { Double($0.ultimate) }, m { $0.minute } / 60, m { Double($0.castigat) / $0.minute }), "prima ultimată/armă/navă la nivelul", ["ultimata", "arma", "nava"].map { k in Int(m { Double($0.primul[k] ?? 0) }) }, "cel mai lung timp fără cumpărare", Int(m { Double($0.golMaxim) })) }
case "endless":
    // stelar-tool endless [partide]: scorul, valul, durata și banii, pe jucători și pe nave
    let n = Int(a.count > 1 ? a[1] : "20")!; print("echipament          jucător      secunde (sfert / mijloc / trei sferturi)   distruse (la fel)   val  monede  monede/min  scor")
    for (nume, e, nv) in [("Spark 0", Echipare(), 6), ("Spark 10", Echipare(damage: 10, atac: 10, viata: 10), 40), ("Prism 10", Echipare(nava: "prisma", damage: 10, atac: 10, viata: 10), 100), ("Eclipse 15", Echipare(nava: "eclipsa", damage: 15, atac: 15, viata: 15), 400)] { for f in Robot.Fel.allCases {
        let L = (0..<n).map { Robot.endless(f, seed: UInt64($0 + 1), echipare: e, nivel: nv) }, s = L.map { Int($0.timpRunda) }.sorted(), u = L.map(\.distruse).sorted(), sc = L.map(\.scor).sorted(), t = L.map(\.timpRunda).reduce(0, +) / Double(n), m = Double(L.map(\.monede).reduce(0, +)) / Double(n)
        print("\(nume.padding(toLength: 18, withPad: " ", startingAt: 0))  \(f.rawValue.padding(toLength: 10, withPad: " ", startingAt: 0))", String(format: "%5d %5d %5d   %5d %5d %5d   %5.1f  %6.0f  %5.0f  %7d", s[n / 4], s[n / 2], s[n * 3 / 4], u[n / 4], u[n / 2], u[n * 3 / 4], Double(L.map(\.valNumar).reduce(0, +)) / Double(n), m, m / t * 60, sc[n / 2]))
    } }
case "noduri":
    // cele mai multe noduri folosite deodată, pe fiecare material, și câte se schimbă între grupuri: de aici vin mărimile din Pictor
    let t = tabelul(a[1], a.count > 3 ? Scenariu.nava(a[3]) : "scanteia"); var m = [Int](repeating: 0, count: Mat.allCases.count), g = 0, tot = 0
    for (q, w) in Arma.allCases.enumerated() { for (z, u) in Ult.allCases.enumerated() where (q + z) % 2 == 0 || w == .rachete { for n in [3 + (q + z) % 3] { let sc = Scenariu("joc:\(n):\(u.rawValue):bun:\(n * 7 + z):\(w.rawValue)", t); for k in 0..<(60 * 75) { sc.cadru(k); var c = [Int](repeating: 0, count: m.count), r = 0, v = -1; for d in sc.r.desene { let q = Int(d.mat.rawValue); c[q] += 1; if q != v { r += 1; v = q } }; g = max(g, r); tot = max(tot, sc.r.desene.count); for i in m.indices { m[i] = max(m[i], c[i]) } } } } }
    print(zip(Mat.allCases, m).map { "\($0) \($1)" }.joined(separator: ", "), "| grupuri \(g), total \(tot)")
default: print("comenzi: robot [partide]")
}
