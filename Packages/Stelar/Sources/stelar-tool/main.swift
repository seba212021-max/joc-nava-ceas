import Foundation
import StelarCore
import StelarRegie

let a = Array(CommandLine.arguments.dropFirst())
func citit(_ p: String) -> Data { try! Data(contentsOf: URL(fileURLWithPath: p)) }
func pagina(_ p: String, _ f: String) -> PaginaSef { try! PaginaSef(f, citit(p.replacingOccurrences(of: "atlas.json", with: "sef_\(f).json"))) }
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
    // stelar-tool arme: fiecare armă pe aceleași niveluri, cu echipamentul de atunci; se compară timpii
    let N = [18, 24, 30, 36, 47, 55, 64, 75, 88, 95], E = Niveluri.echipamente(); print("armă         " + N.map { String(format: "%10d", $0) }.joined())
    for w in Arma.allCases { print(w.rawValue.padding(toLength: 12, withPad: " ", startingAt: 0), N.map { n in var v = 0, T: [Double] = []; for s in 1...12 { var e = E[0][n - 1]; e.arma = w.rawValue; let r = Robot.joaca(nivel: n, .bun, seed: UInt64(s), echipare: e); if r.victorie { v += 1; T.append(r.timp) } }; T.sort(); return String(format: "%4d%% %3.0fs", v * 100 / 12, T.isEmpty ? 0 : T[T.count / 2]) }.joined()) }
case "ultimate":
    // stelar-tool ultimate: fiecare ultimată pe aceleași niveluri, cu echipamentul de atunci
    let N = [18, 24, 30, 36, 47, 55, 64, 75, 88, 95], E = Niveluri.echipamente(); print("ultimată       " + N.map { String(format: "%10d", $0) }.joined())
    for w in Ult.allCases { print(w.rawValue.padding(toLength: 14, withPad: " ", startingAt: 0), N.map { n in var v = 0, T: [Double] = []; for s in 1...12 { var e = E[0][n - 1]; e.ultimata = w.rawValue; let r = Robot.joaca(nivel: n, .bun, seed: UInt64(s), echipare: e); if r.victorie { v += 1; T.append(r.timp) } }; T.sort(); return String(format: "%4d%% %3.0fs", v * 100 / 12, T.isEmpty ? 0 : T[T.count / 2]) }.joined()) }
case "cadre":
    // stelar-tool cadre <atlas.json> <iesire.bin> <scena> [start] [secunde]: lista de desenare a fiecărui cadru, pentru previzualizare
    let t = tabelul(a[1], a.count > 3 ? Scenariu.nava(a[3]) : "scanteia"), sc = Scenariu(a[3], t), start = a.count > 4 ? Double(a[4])! : 0, sec = a.count > 5 ? Double(a[5])! : 5; var out = Data(), k = 0, maxim = 0, sefi: [String] = []
    while Double(k) / 60 < start + sec {
        sc.cadru(k); k += 1; if sc.r.sef?.nume != sc.r.sefCerut, let f = sc.r.sefCerut { sc.r.sef = pagina(a[1], f); sefi.append(f) }; guard Double(k) / 60 > start else { continue }
        let r = sc.r, f = r.fundal; maxim = max(maxim, r.desene.count); var v: [Float] = [Float(r.desene.count)]; for q in [f.vedere, f.nori, f.soare, f.unda1, f.unda2, f.gaura, f.ambient, f.culoare, f.aer, f.ton] { for i in 0..<4 { v.append(q[i]) } }
        for d in r.desene { v += [Float(d.mat.rawValue), Float(d.cadru), Float(d.x), Float(d.y), Float(d.sx), Float(d.sy), Float(d.rot)]; for q in [d.c, d.p, d.q, d.l1, d.c1, d.l2, d.c2] { for i in 0..<4 { v.append(q[i]) } } }
        v.withUnsafeBytes { out.append(contentsOf: $0) }
    }
    try! out.write(to: URL(fileURLWithPath: a[2])); try! Data(Scenariu.nava(a[3]).utf8).write(to: URL(fileURLWithPath: a[2] + ".nava")); try? FileManager.default.removeItem(atPath: a[2] + ".sef"); if let f = sefi.last { try! Data(f.utf8).write(to: URL(fileURLWithPath: a[2] + ".sef")) }; let l = sc.r.lupta; print("cadre \(k), cel mult \(maxim) desene, timp \(Int(l.timp)) s, viata \(l.nava.viata), \(l.faza)")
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
case "trofee":
    // stelar-tool trofee [partide] [navă:armă:ultimată:trepte ...]: câte din o sută de runde ajung la fiecare trofeu, după timp / după distrugeri
    let n = Int(a.count > 1 ? a[1] : "40")!, T = Catalog.comun.trofee; print("".padding(toLength: 25, withPad: " ", startingAt: 0), T.map { $0.id.prefix(8).padding(toLength: 9, withPad: " ", startingAt: 0) }.joined(separator: " "))
    func trusa(_ n: String, _ w: String, _ u: String, _ t: Int, _ x: Int) -> Echipare { var e = Echipare(nava: n, arma: w, ultimata: u, damage: t, atac: t, viata: t); e.armaTreapta = min(10, x); e.ultimataTreapta = x / 2; return e }
    let cerute = a.dropFirst(2).map { q -> (String, Echipare, Int) in let p = q.split(separator: ":").map(String.init); return (p[0] + " " + p[1], trusa(p[0], p[1], p[2], Int(p[3])!, Int(p[3])! / 2), 500) }
    for (nume, e, nv) in !cerute.isEmpty ? cerute : [("Spark 0", Echipare(), 6), ("Spark 10", Echipare(damage: 10, atac: 10, viata: 10), 40), ("Prism 10", trusa("prisma", "laser", "nova", 10, 3), 100), ("Swarm 12", trusa("roiul", "plasma", "singularitate", 12, 4), 200), ("Eclipse 15", trusa("eclipsa", "plasma", "fenix", 15, 6), 400), ("Phantom 18", trusa("fantoma", "coasa", "fenix", 18, 10), 480), ("Crown 20", trusa("coroana", "coasa", "supernova", 20, 10), 500)] { for f in Robot.Fel.allCases {
        let L = (0..<n).map { Robot.endless(f, seed: UInt64($0 + 1), echipare: e, nivel: nv) }
        print("\(nume.padding(toLength: 16, withPad: " ", startingAt: 0)) \(f.rawValue.padding(toLength: 7, withPad: " ", startingAt: 0))", T.map { t in String(format: "%3d /%3d ", L.filter { Int($0.timpRunda) >= t.timp }.count * 100 / n, L.filter { $0.distruse >= t.distruse }.count * 100 / n) }.joined(separator: " "), "mijloc", Int(L.map(\.timpRunda).sorted()[n / 2]), L.map(\.distruse).sorted()[n / 2], "max", Int(L.map(\.timpRunda).max()!), L.map(\.distruse).max()!)
    } }
case "noduri":
    // cele mai multe noduri folosite deodată, pe fiecare material, și câte se schimbă între grupuri: de aici vin mărimile din Pictor
    let t = tabelul(a[1], a.count > 3 ? Scenariu.nava(a[3]) : "scanteia"); var m = [Int](repeating: 0, count: Mat.allCases.count), g = 0, tot = 0
    for (q, w) in Arma.allCases.enumerated() { for (z, u) in Ult.allCases.enumerated() where (q + z) % 2 == 0 || w == .rachete { for n in [3 + (q + z) % 3, 6 + (q * 11 + z) * 7 % 95, 5 * (1 + (q * 11 + z) % 20)] { let sc = Scenariu("joc:\(n):\(u.rawValue):bun:\(n * 7 + z):\(w.rawValue)", t); for k in 0..<(60 * 75) { sc.cadru(k); if sc.r.sef?.nume != sc.r.sefCerut, let f = sc.r.sefCerut { sc.r.sef = pagina(a[1], f) }; var c = [Int](repeating: 0, count: m.count), r = 0, v = -1; for d in sc.r.desene { let q = Int(d.mat.rawValue); c[q] += 1; if q != v { r += 1; v = q } }; g = max(g, r); tot = max(tot, sc.r.desene.count); for i in m.indices { m[i] = max(m[i], c[i]) } } } } }
    print(zip(Mat.allCases, m).map { "\($0) \($1)" }.joined(separator: ", "), "| grupuri \(g), total \(tot)")
case "varf":
    // stelar-tool varf <atlas.json> <nivel> [partide]: în ce clipă se folosesc cele mai multe noduri din fiecare material, cu nava de început
    let t = tabelul(a[1], "scanteia"), nr = Int(a[2])!; var m = [Int](repeating: 0, count: Mat.allCases.count), unde = [String](repeating: "", count: m.count)
    for s in 1...(a.count > 3 ? Int(a[3])! : 12) { for u in ["singularitate", "nova"] {
        let sc = Scenariu("joc:\(nr):\(u):bun:\(s)", t)
        for k in 0..<(60 * 150) { sc.cadru(k); if sc.r.sef?.nume != sc.r.sefCerut, let f = sc.r.sefCerut { sc.r.sef = pagina(a[1], f) }; var c = [Int](repeating: 0, count: m.count); for d in sc.r.desene { c[Int(d.mat.rawValue)] += 1 }
            for i in m.indices where c[i] > m[i] { m[i] = c[i]; let l = sc.r.lupta; unde[i] = "\(u) s\(s) t\(k / 60) inamici \(l.inamici.count)" } }
    } }
    for (i, q) in Mat.allCases.enumerated() { print(q, m[i], unde[i]) }
case "niveluri":
    // stelar-tool niveluri <lumea1.json> [de la] [până la]: reface și reglează nivelurile unei lumi; pentru lumea 2: lumea2.json 101 200
    Niveluri.ruleaza(a[1], a.count > 2 ? Int(a[2])! : 6, a.count > 3 ? Int(a[3])! : 100)
case "echipamente":
    for n in [6, 10, 20, 30, 36, 40, 50, 60, 75, 90, 100] { print(n, Niveluri.echipamente().map { let e = $0[n - 1]; return "\(e.nava) d\(e.damage) a\(e.atac) v\(e.viata) \(e.arma)\(e.armaTreapta) \(e.ultimata)" }.joined(separator: " | ")) }
case "verifica":
    // stelar-tool verifica [de la] [până la] [partide]: toate nivelurile, jucate de robot cu echipamentul potrivit
    if !Niveluri.raport(a.count > 1 ? Int(a[1])! : 1, a.count > 2 ? Int(a[2])! : 200, a.count > 3 ? Int(a[3])! : 24) { exit(1) }
case "stiluri":
    // stelar-tool stiluri: toată Cariera jucată de robotul mediu, cu ce are de fapt fiecare stil de joc; `economie` socotește doar pe hârtie
    var bine = true
    for st in Simulare.Stil.allCases {
        let E = (1...4).map { Simulare.echipamente(st, seed: UInt64($0), la: 500) }, lock = NSLock(); nonisolated(unsafe) var T = [[(incercari: Int, timp: Double, gata: Bool)]](repeating: [], count: 500)
        DispatchQueue.concurrentPerform(iterations: 500) { i in let r = (0..<4).map { Robot.panaCastiga(nivel: i + 1, .mediu, seed: UInt64($0 + 1), echipare: E[$0][i]) }; lock.lock(); T[i] = r; lock.unlock() }
        func repetat(_ q: [(incercari: Int, timp: Double, gata: Bool)]) -> Double { 100 * (1 - Double(q.count) / Double(q.reduce(0) { $0 + $1.incercari })) }
        let tot = T.flatMap { $0 }, sefi = stride(from: 4, to: 500, by: 5).flatMap { T[$0] }, lung = sefi.map(\.timp).max()!, blocate = T.indices.filter { T[$0].contains { !$0.gata } }.map { $0 + 1 }
        print(st.rawValue, String(format: "repetate %.1f%%, boși în medie %.0f s, cel mai lung %.0f s", repetat(tot), sefi.map(\.timp).reduce(0, +) / Double(sefi.count), lung), "netrecute", blocate)
        print("   pe lumi:", (0..<5).map { l in String(format: "%.1f%%", repetat(T[(l * 100)..<(l * 100 + 100)].flatMap { $0 })) }.joined(separator: " ")); if repetat(tot) > 15 || !blocate.isEmpty { bine = false }
    }
    print(bine ? "TRECUT" : "PICAT"); if !bine { exit(1) }
case "rezistenta":
    // stelar-tool rezistenta <atlas.json> [partide]: lupte cu comenzi la întâmplare, toate navele, armele și ultimatele, cadre lungi și scurte. Nimic nu are voie să iasă din limite, să se blocheze sau să depășească nodurile pregătite (`Mat.rezerva`)
    let c = Catalog.comun, cale = a[1], cate = a.count > 2 ? Int(a[2])! : 1500, limite = Mat.allCases.map(\.rezerva)
    nonisolated(unsafe) var tabele: [String: Tabel] = [:], pagini: [String: PaginaSef] = [:]; for n in c.nave { tabele[n.id] = tabelul(cale, n.id) }; let dosar = URL(fileURLWithPath: cale).deletingLastPathComponent().path; for g in try! FileManager.default.contentsOfDirectory(atPath: dosar) where g.hasPrefix("sef_") && g.hasSuffix(".json") { let n = String(g.dropFirst(4).dropLast(5)); pagini[n] = pagina(cale, n) }
    let lock = NSLock(); nonisolated(unsafe) var rau: [String: (Int, String)] = [:], stat = [String: Int](), varf = [Int](repeating: 0, count: 10), durata = 0.0
    DispatchQueue.concurrentPerform(iterations: cate) { i in
        var z = Zar(UInt64(i) &* 7919 &+ 5), e = Echipare(nava: c.nave[z.below(c.nave.count)].id, arma: Arma.allCases[z.below(Arma.allCases.count)].rawValue, ultimata: Ult.allCases[z.below(Ult.allCases.count)].rawValue, damage: z.below(21), atac: z.below(21), viata: z.below(21), treaptaUltimatei: z.below(6))
        e.armaTreapta = z.below(11); e.magnet = z.below(21); e.ajutor = z.below(4) == 0; e.extra = c.extra.map(\.id).filter { _ in z.below(3) == 0 }; let endless = i % 5 == 4, nivel = endless ? 1 + z.below(500) : i % 500 + 1, fel = z.below(4), nume = "\(endless ? "endless" : "nivel") \(nivel) \(e.nava) \(e.arma) \(e.ultimata) comenzi \(fel)"
        var l = endless ? Lupta(runda: { var r = Runda(samanta: UInt64(i), echipare: e, nivel: nivel); r.sector = z.below(12); return r }()) : Lupta(nivel: nivel, echipare: e, seed: UInt64(i)); if fel == 3 { l.nava.viata = 1 }
        let r = Regie(tabele[e.nava]!, l); r.efecteReduse = z.below(5) == 0; r.calitate = z.below(3); var robot = Robot(.bun, seed: UInt64(i)), V = [Int](repeating: 0, count: 10), probleme: Set<String> = [], k = 0, dir = 0.0
        while !r.plecat, k < 60 * 700 {
            k += 1; let l = r.lupta; if fel == 1 || fel == 3 && k % 600 < 400 { let q = robot.pas(l); r.muta(q.dx); if q.atinge { r.atinge() } } else if fel == 0 { if z.below(20) == 0 { dir = z.range(-12, 12) }; r.muta(dir); if z.below(40) == 0 { r.atinge() } } else if fel == 2 { r.muta(z.below(50) == 0 ? z.range(-1e4, 1e4) : 0); r.atinge() }
            if l.faza == .alegere, z.below(30) == 0 { r.alege(z.below(4) - (z.below(20) == 0 ? 1 : 0)) }; if z.below(900) == 0 { r.stai.toggle() } else if r.stai, z.below(60) == 0 { r.stai = false }
            r.cadru(z.below(200) == 0 ? z.range(0, 3) : z.below(300) == 0 ? 0 : 1.0 / 60); if let g = r.sefCerut, r.sef?.nume != g { r.sef = pagini[g] }
            let n = r.lupta; if !(n.nava.x >= 0 && n.nava.x <= 208) { probleme.insert("nava in afara ecranului") }; if n.nava.viata < 0 || n.nava.viata > n.nava.viataMax { probleme.insert("viata \(n.nava.viata) din \(n.nava.viataMax)") }; if n.monede < 0 || n.scor < 0 { probleme.insert("monede sau scor negativ") }; if !n.timp.isFinite || !n.ultimata.incarcare.isFinite { probleme.insert("timp NaN") }
            for q in n.inamici where !q.p.x.isFinite || !q.p.y.isFinite || !q.viata.isFinite { probleme.insert("inamic NaN") }; for q in n.gloante where q.viu && (!q.p.x.isFinite || !q.p.y.isFinite) { probleme.insert("glont NaN") }; if let b = n.boss, !b.viata.isFinite || !b.p.x.isFinite { probleme.insert("boss NaN") }
            var C = [Int](repeating: 0, count: 10); for d in r.desene { C[Int(d.mat.rawValue)] += 1; if !(d.x.isFinite && d.y.isFinite && d.sx.isFinite && d.sy.isFinite && d.rot.isFinite && d.c.x.isFinite && d.c.w.isFinite && d.p.x.isFinite && d.q.x.isFinite) { probleme.insert("desen NaN in \(d.mat)") } }
            for m in 0..<10 { V[m] = max(V[m], C[m]); if C[m] > limite[m] { probleme.insert("prea multe noduri: \(Mat(rawValue: UInt8(m))!)") } }
        }
        if k >= 60 * 700, !endless { probleme.insert(fel == 1 ? "nu se termina (robot)" : "nu se termina (comenzi la intamplare)") }
        lock.lock(); for m in 0..<10 { varf[m] = max(varf[m], V[m]) }; durata += r.lupta.timp; stat["\(r.lupta.faza)", default: 0] += 1; for p in probleme { rau[p] = ((rau[p]?.0 ?? 0) + 1, rau[p]?.1 ?? nume) }; lock.unlock()
    }
    print("\(cate) lupte, \(Int(durata / 3600)) ore de joc", stat, "varf", zip(Mat.allCases, varf).map { "\($0) \($1)" }.joined(separator: " ")); for (p, q) in rau.sorted(by: { $0.key < $1.key }) { print("PROBLEMA", p, "de \(q.0) ori; prima:", q.1) }
    print(rau.isEmpty ? "TRECUT" : "PICAT"); if !rau.isEmpty { exit(1) }
default: print("comenzi: robot [partide]")
}
