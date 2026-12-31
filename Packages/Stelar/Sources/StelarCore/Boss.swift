import Foundation

/// Un boss: un corp și piesele lui. O piesă ruptă nu mai trage, iar atacul ei dispare din luptă.
public struct Boss: Sendable {
    public enum Pas: Sendable { case intra, lupta, mort }
    public let tip: TipBoss
    public var p = V2(Ecran.w / 2, 300), pp = V2(Ecran.w / 2, 300), pas = Pas.intra, t = 0.0, viata: Double, viataMax: Double, faza = 0
    public var arde = 0.0
    /// Viața pieselor, în ordinea din date; 0 = ruptă.
    public var piese: [Double], pieseMax: [Double], lovit = 99.0, pieseLovit: [Double]
    public var atac = "", tAtac = 0.0, indice = 0, pauza = 1.2, gol = 104.0, salva = 0
    /// Deschiderea miezului, 0…1: crește când pregătește un atac.
    public var incarca = 0.0
    /// Locurile din care va porni focul și cât s-a încărcat anunțul, 0…1.
    public var semne: [V2] = [], semn = 0.0
    var amestec: [Int] = [], sens = 1.0
    /// Tiranul solar a desprins steaua: de acum, între atacuri vine mereu câte un val de căldură, cu o zonă sigură care alunecă.
    public var soare = false; var valDat = false
    /// Coroana Goală a deschis orizontul: mareea nu mai încetează, doar își schimbă direcția între atacuri.
    public var orizont = false
    /// Umbra de pe locul din care a tras mai devreme și cât s-a stins, 0…1.
    public var umbra = V2.zero, umbraT = 1.0
    /// Cât din viață a pierdut de curând. O ultimată îl rănește serios, dar nu poate încheia singură lupta.
    var soc = 0.0
    init(_ t: TipBoss, viata k: Double) { tip = t; viata = t.viata * k; viataMax = viata; pieseMax = t.piese.map { $0.viata * k }; piese = pieseMax; pieseLovit = t.piese.map { _ in 99 } }
    /// Ultima fază a unui boss major stinge lumina.
    public var intuneric: Bool { pas == .lupta && tip.intuneric == true && faza == tip.faze.count - 1 }
    /// Locul piesei față de corp; cele de pe orbită se rotesc.
    public func loc(_ i: Int) -> V2 { let q = tip.piese[i]; guard let o = q.orbita else { return V2(q.x, q.y) }; let a = o[1] + o[2] * ceas; return V2(cos(a) * o[0], sin(a) * o[0] * 0.5 + q.y) }
    /// Piesa este în spatele corpului.
    public func inSpate(_ i: Int) -> Bool { tip.piese[i].orbita.map { sin($0[1] + $0[2] * ceas) > 0 } ?? false }
    public func poz(_ i: Int) -> V2 { p + loc(i) }
    public var ceas = 0.0
    var intregi: Int { piese.reduce(0) { $0 + ($1 > 0 ? 1 : 0) } }
    func piesa(_ q: V2, _ w: Double = 0) -> Int? { for i in piese.indices where piese[i] > 0 && !inSpate(i) { let b = poz(i), d = tip.piese[i]; if abs(q.x - b.x) < d.w + w, abs(q.y - b.y) < d.h { return i } }; return nil }
    func atins(_ q: V2) -> Bool { pas == .lupta && (piesa(q) != nil || (q - p).length < tip.raza) }
    /// Unde taie bossul o rază verticală de la x, dacă îl atinge: în cea mai de jos parte întâlnită.
    func raza(_ x: Double, _ w: Double) -> V2? {
        guard pas == .lupta else { return nil }; var r: V2?
        for i in piese.indices where piese[i] > 0 && !inSpate(i) { let b = poz(i), d = tip.piese[i]; if abs(x - b.x) < d.w + w * 0.6 { let q = V2(b.x, b.y - d.h * 0.6); if r == nil || q.y < r!.y { r = q } } }
        return r ?? (abs(x - p.x) < tip.raza + w * 0.5 ? V2(clamp(x, p.x - tip.raza * 0.73, p.x + tip.raza * 0.73), p.y - tip.raza * 0.73) : nil)
    }
    var gura: V2 { V2(p.x, p.y - tip.raza * 0.8) }
}

extension Lupta {
    mutating func ranesteBoss(_ d: Double, _ at: V2) {
        guard boss != nil, boss!.pas == .lupta else { return }; var d = d
        // ceața înghite o parte din lovitură, dar fiecare lovitură înghițită o roade
        for i in nori.indices where nori[i].viu && nori[i].alBossului { let a = nori[i].acopera(at); if a > 0.02 { let roade = 0.07 * clamp(d / (nava.damage * nava.putereArma), 0.3, 4); d *= 1 - (1 - Self.prinCeata) * a; subtiaza(i, roade) } }
        if let i = boss!.piesa(at, 1) {
            let b = boss!.poz(i); boss!.piese[i] -= d; boss!.pieseLovit[i] = 0; evenimente.append(.lovit(at))
            if boss!.piese[i] <= 0 { boss!.piese[i] = 0; inghet = max(inghet, 4); adaugaScor(600 * multiplicator); plateste(2.5, la: b, bucati: 4); evenimente.append(.piesaRupta(b, i)); for k in coloane.indices where coloane[k].brat == i && !coloane[k].activa { coloane[k].viu = false } }
            return
        }
        let prag = runda == nil ? 0.15 : 0.4, parte = min(d / boss!.viataMax, runda == nil ? 0.25 : 1) / (1 + (boss!.soc / prag) * (boss!.soc / prag)); boss!.soc += parte
        boss!.viata -= parte * boss!.viataMax; boss!.lovit = 0; evenimente.append(.lovit(at)); let n = boss!.tip.faze.count
        if boss!.viata <= 0 {
            boss!.viata = 0; boss!.pas = .mort; boss!.t = 0; boss!.semne = []; inghet = max(inghet, 4); distruse += 1; adaugaScor(3000 * multiplicator); plateste(9, la: boss!.p, bucati: 12); curataGloante(); caldura.stinge(); maree.stinge(); for i in coloane.indices { coloane[i].viu = false }
            for i in inamici.indices where inamici[i].viu { inamici[i].stare = .pleaca; inamici[i].t = 0; inamici[i].drum.0 = inamici[i].p }
            evenimente.append(.bossDistrus(boss!.p))
        } else if boss!.faza < n - 1, boss!.viata < boss!.viataMax * (1 - Double(boss!.faza + 1) / Double(n)) {
            boss!.faza += 1; boss!.indice = 0; boss!.atac = ""; boss!.semne = []; boss!.incarca = 0; boss!.pauza = 1.5; curataGloante(); caldura.stinge(); maree.stinge(); for i in coloane.indices { coloane[i].viu = false }; evenimente.append(.bossFaza(boss!.faza))
        }
    }
    /// Ajutoare chemate de boss: intră din părți și își găsesc un loc liber.
    private mutating func cheama(_ tip: String, _ n: Int, _ de: V2) {
        let t = cat.tip(tip), d = cat.inamici[t]; var k = 0, vii = 0; for e in inamici where e.viu { vii += 1 }; guard vii < 14 else { return }
        for i in inamici.indices where !inamici[i].viu {
            guard k < n else { break }; var e = Inamic(); let s = k % 2 == 0 ? 1.0 : -1.0; e.stare = .intra; e.tip = t; e.viata = d.viata * nivel.viata; e.viataMax = e.viata; e.scut = d.scut * nivel.viata; e.scutMax = e.scut; e.faza = Double(k) * 0.7; e.asteapta = Double(k) * 0.12; e.durata = 1.3; e.val = 90
            e.loc = liber(V2(clamp(Ecran.w / 2 + s * (34 + Double(k / 2) * 22), 20, 188), 128)); e.drum = (de, V2(de.x + s * 60, de.y + 10), V2(e.loc.x + s * 14, e.loc.y + 34), e.loc); e.p = de; e.pp = de; e.foc = d.pauza * (0.5 + 0.7 * zar.unit()) / ritmFoc(); inamici[i] = e; k += 1
        }
    }
    /// O coloană nouă; `brat` = piesa care o trimite, -1 = cade de sus.
    private mutating func coloana(_ x: Double, brat: Int, latime: Double = 26, anunt: Double = 0.95, tine: Double = 0.55, vx: Double = 0, jos: Bool = false) { for q in coloane.indices where !coloane[q].viu { coloane[q] = Coloana(viu: true, x: x, latime: latime, anunt: anunt, tine: tine, brat: brat, vx: vx, jos: jos); return } }

    mutating func pasBoss(_ dt: Double) {
        guard var b = boss else { return }; b.pp = b.p; b.t += dt; b.ceas += dt; b.lovit += dt; b.umbraT = min(1, b.umbraT + dt / 0.9); b.soc *= exp(-dt / 2); for i in b.pieseLovit.indices { b.pieseLovit[i] += dt }; let sus = 174.0
        switch b.pas {
        case .intra:
            let u = Curba.iesire(b.t / 1.5)
            switch b.tip.intrare {
            case "stanga": b.p = V2(mix(-90, Ecran.w / 2, u), mix(226, sus, Curba.lin(b.t / 1.5)))
            case "dreapta": b.p = V2(mix(300, Ecran.w / 2, u), mix(214, sus, Curba.lin(b.t / 1.5)))
            case "arc": let a = (1 - u) * 2.6; b.p = V2(Ecran.w / 2 + sin(a) * 120, sus + (1 - cos(a)) * 74)
            default: b.p.y = mix(306, sus, u)
            }
            if b.t < 0.03 { b.pp = b.p }; if b.t > 1.6 { b.pas = .lupta; b.t = 0 }
        case .mort: b.p.y -= 5 * dt
        case .lupta:
            let w = b.t * (0.62 + 0.16 * Double(b.faza)), want = V2(Ecran.w / 2 + sin(w) * b.tip.leagan * min(1, b.t / 2), sus + sin(w * 2) * 5)
            b.p = b.p + (want - b.p) * min(1, dt * 5)
            if faza == .lupta { boss = b; ataca(dt); return }
        }
        boss = b
    }

    /// Alege și duce la capăt atacurile. Fiecare anunță cel puțin 0,7 s și lasă un loc de scăpare mai lat decât nava.
    private mutating func ataca(_ dt: Double) {
        var b = boss!; defer { boss = b }; let fz = b.faza, iute = 1 / max(0.7, min(2.9, ritmFoc() / 1.1))
        if b.atac.isEmpty {
            b.incarca = max(0, b.incarca - dt * 3); b.pauza -= dt; guard b.pauza <= 0 else { return }
            if b.soare, !b.valDat, !caldura.viu { b.valDat = true; b.pauza = Caldura.anunt + Caldura.arde + 0.5; pornesteCaldura(1, aluneca: 24); return }; b.valDat = false
            let l = b.tip.faze[fz]; b.atac = l[b.indice % l.count]; b.indice += 1; b.tAtac = 0; b.salva = 0; b.semne = []; b.semn = 0; b.sens = nava.x > Ecran.w / 2 ? 1 : -1
            if b.atac == "soare", b.soare { b.atac = "flux" }
            if b.orizont { if b.atac == "orizont" { b.atac = "inele" }; if !maree.viu { boss = b; pornesteMaree(mareeSens, tine: 7); b = boss! } }
            // atacul unei piese rupte este înlocuit cu cel mai simplu
            let ale = b.tip.piese.indices.filter { b.tip.piese[$0].atac == b.atac }; if !ale.isEmpty, !ale.contains(where: { b.piese[$0] > 0 }) { b.atac = "evantai" }
            if b.atac == "ceata", nori.contains(where: { $0.viu && $0.alBossului }) { b.atac = "evantai" }
            if b.atac == "cristale", cristale.contains(where: { $0.viu && $0.alBossului }) { b.atac = "evantai" }
            if b.atac == "perdea" { b.gol = clamp(nava.x + zar.range(-70, 70), 34, Ecran.w - 34) }
            if b.atac == "ploaie" { b.amestec = Array(0..<11); for i in stride(from: 10, to: 0, by: -1) { b.amestec.swapAt(i, zar.below(i + 1)) } }
            evenimente.append(.bossPregateste(b.atac)); return
        }
        b.tAtac += dt; let t = b.tAtac; b.incarca = min(1, b.incarca + dt / 0.7); let gura = b.gura; var foc = false
        func vie(_ de: Int) -> Int? { let v = b.tip.piese.indices.filter { b.piese[$0] > 0 && (b.tip.piese[$0].atac == b.atac) }; return v.isEmpty ? nil : v[de % v.count] }
        func gata() { b.atac = ""; b.semne = []; b.pauza = b.tip.pauze[fz] * iute }
        switch b.atac {
        case "perdea":
            // un rând de proiectile cu o poartă largă, arătată din timp
            let start = b.salva == 0 ? 0.0 : 1.35, u = (t - start) / 0.9; b.semn = clamp(u, 0, 1)
            if b.salva < 2, u > 0, b.semne.isEmpty { if b.salva == 1 { b.gol = clamp(b.gol + (b.gol > Ecran.w / 2 ? -1 : 1) * 58, 34, Ecran.w - 34) }; var x = 9.0; while x < Ecran.w { if abs(x - b.gol) > 27 { b.semne.append(V2(x, 158 + sin(x * 0.05) * 5)) }; x += 19 } }
            if b.salva < 2, u >= 1 { for q in b.semne { trageInamic(q, V2(0, -72)) }; b.semne = []; b.salva += 1; foc = true }
            if t > 2.9 { gata() }
        case "lance":
            let n = 2 + min(1, fz)
            if b.salva < n, t >= 0.25 + Double(b.salva) * 1.25 { if let k = vie(b.salva + b.indice) { coloana(clamp(nava.x, 24, Ecran.w - 24), brat: k) }; b.salva += 1 }
            if t > 0.4 + Double(n) * 1.25 + 0.7 { gata() }
        case "spirala":
            // spirală rară: două brațe care se rotesc încet
            if t > 0.75, b.salva < 15, t >= 0.75 + Double(b.salva) * 0.2 {
                let a = -.pi / 2 + sin(Double(b.salva) * 0.42) * 1.05; trageInamic(gura, V2(cos(a), sin(a)) * 76); if b.salva % 3 == 0 { trageInamic(gura, V2(-cos(a), sin(a)) * 62, greu: true) }
                b.salva += 1; foc = true
            }
            if t > 4.1 { gata() }
        case "inel":
            // inele care se lărgesc; între două proiectile rămân 55 de puncte la nivelul navei
            let n = 2 + min(1, fz); if b.salva < n, t >= 0.8 + Double(b.salva) * 1.05 { let o = Double(b.salva) * 0.24 + b.sens * 0.1; for k in 0..<13 { let a = o + Double(k) / 13 * 2 * .pi; if sin(a) < 0.15 { trageInamic(b.p + V2(cos(a), sin(a)) * (b.tip.raza * 0.7), V2(cos(a), sin(a)) * 62) } }; b.salva += 1; foc = true }
            if t > 0.8 + Double(n) * 1.05 { gata() }
        case "ploaie":
            // picături grele, câte una, pe coloane arătate cu 0,7 s înainte
            let n = min(11, 8 + fz * 2), pas = 0.27; b.semne.removeAll(keepingCapacity: true); for k in b.salva..<n where t >= Double(k) * pas { b.semne.append(V2(14 + Double(b.amestec[k]) * 18, 214)) }; b.semn = 0.75
            if b.salva < n, t >= 0.75 + Double(b.salva) * pas { trageInamic(V2(14 + Double(b.amestec[b.salva]) * 18, 214), V2(0, -92), greu: true); b.salva += 1; foc = true }
            if b.salva >= n, t > 0.9 + Double(n) * pas { gata() }
        case "culoar":
            // două șiruri care lasă între ele un drum șerpuit, lat de 60 de puncte
            func mijloc(_ k: Int) -> Double { let s = b.gol + sin(Double(k) * 0.5) * 34 * b.sens; return clamp(s, 40, Ecran.w - 40) }
            if b.salva == 0 { if b.semne.isEmpty { b.gol = clamp(nava.x, 62, Ecran.w - 62) }; let c = mijloc(0); b.semne = [V2(c - 30, 160), V2(c + 30, 160), V2(c - 52, 160), V2(c + 52, 160)]; b.semn = clamp(t / 0.85, 0, 1) }
            if b.salva < 9, t >= 0.85 + Double(b.salva) * 0.34 { let c = mijloc(b.salva); for q in [-30.0, 30] { trageInamic(V2(c + q, 160), V2(0, -84)) }; if b.salva % 3 == 0 { for q in [-52.0, 52] where c + q > 6 && c + q < Ecran.w - 6 { trageInamic(V2(c + q, 160), V2(0, -84)) } }; b.salva += 1; b.semne = []; foc = true }
            if t > 4.4 { gata() }
        case "rachete":
            // vin după navă o secundă și jumătate, apoi zboară drept
            let n = 2 + min(2, fz); if b.salva < n, t >= 0.8 + Double(b.salva) * 0.55 { let o = vie(b.salva).map { b.poz($0) } ?? gura, s = b.salva % 2 == 0 ? 1.0 : -1.0; trageInamic(o, V2(s * 40, -56), greu: true, ghid: 1.5); b.salva += 1; foc = true }
            if t > 0.9 + Double(n) * 0.55 + 0.9 { gata() }
        case "matura":
            // o rază care mătură ecranul dinspre partea navei și se oprește înainte de capăt
            if b.salva == 0 { b.salva = 1; let s = b.sens; coloana(s > 0 ? 196 : 12, brat: vie(0) ?? -1, latime: 22, anunt: 1.15, tine: 2.1, vx: -s * 62) }
            if t > 3.7 { gata() }
        case "poarta":
            // două raze de o parte și de alta, apoi una exact între ele
            let x = b.gol; if b.salva == 0 { b.salva = 1; b.gol = clamp(nava.x, 58, Ecran.w - 58); for s in [-1.0, 1] { coloana(b.gol + s * 36, brat: vie(s < 0 ? 0 : 1) ?? -1, latime: 24, anunt: 0.95, tine: 0.6) } }
            if b.salva == 1, t >= 1.35 { b.salva = 2; coloana(x, brat: vie(0) ?? -1, latime: 24, anunt: 0.95, tine: 0.5) }
            if t > 3.1 { gata() }
        case "fulgere":
            // trei coloane, apoi celelalte două: treci dintr-un gol în altul
            if b.salva == 0 { b.salva = 1; for x in [28.0, 104, 180] { coloana(x, brat: -1, latime: 24, anunt: 1.0, tine: 0.4) } }
            if b.salva == 1, t >= 1.5 { b.salva = 2; for x in [66.0, 142] { coloana(x, brat: -1, latime: 28, anunt: 1.0, tine: 0.4) } }
            if fz > 1, b.salva == 2, t >= 3.0 { b.salva = 3; for x in [28.0, 104, 180] { coloana(x, brat: -1, latime: 24, anunt: 1.0, tine: 0.4) } }
            if t > (fz > 1 ? 4.7 : 3.2) { gata() }
        case "cioburi":
            // cristale grele care se desfac fiecare în trei, mereu la aceeași înălțime
            let n = 3 + min(1, fz)
            if b.salva < n, t >= 0.8 + Double(b.salva) * 0.72 {
                let o = vie(b.salva).map { b.poz($0) } ?? gura, q = V2(o.x, max(o.y - 10, Lupta.rupere + 14)), to = (V2(clamp(nava.x + (b.salva % 2 == 0 ? 0 : b.sens * -44), 30, Ecran.w - 30), Ecran.navaY) - q).unit
                trageInamic(q, to * 74, greu: true, rupe: Lupta.rupere); b.salva += 1; foc = true
            }
            if t > 1.0 + Double(n) * 0.72 { gata() }
        case "zigzag":
            // două șiruri în oglindă care sar din marginile ecranului; locul în care ajung jos se plimbă încet
            let n = 11 + min(1, fz) * 3
            if b.salva < n, t >= 0.8 + Double(b.salva) * 0.24 {
                let u = Double(b.salva) / Double(n - 1), vx = b.sens > 0 ? mix(58, 104, u) : mix(104, 58, u)
                // a patra pereche lipsește: prin locul ei treci dintr-o parte în alta
                if b.salva % 4 != 3 { for s in [-1.0, 1] { let o = vie(s < 0 ? 0 : 1).map { b.poz($0) } ?? gura; trageInamic(V2(b.p.x + s * max(12, abs(o.x - b.p.x)), min(o.y - 8, 160)), V2(s * vx, -64), sare: 1) } }
                b.salva += 1; foc = true
            }
            if t > 1.0 + Double(n) * 0.24 { gata() }
        case "caleidoscop":
            // salve simetrice care se închid spre mijloc și se deschid la loc
            let n = 11 + min(1, fz) * 2
            if b.salva < n, t >= 0.8 + Double(b.salva) * 0.32 {
                let a = 0.62 * cos(Double(b.salva) * 0.52); for q in [a, a + 0.62] { for s in [-1.0, 1] { let u = -.pi / 2 + s * q; trageInamic(gura, V2(cos(u), sin(u)) * 70) } }
                b.salva += 1; foc = true
            }
            if t > 1.0 + Double(n) * 0.32 { gata() }
        case "cleste":
            // două raze vin din margini și se opresc de o parte și de alta a unui loc arătat din timp
            if b.salva == 0 { b.salva = 1; b.gol = clamp(nava.x + zar.range(-50, 50), 58, Ecran.w - 58); let tine = 1.7; for s in [-1.0, 1] { let x0 = s < 0 ? 10.0 : Ecran.w - 10, x1 = b.gol + s * 40; coloana(x0, brat: vie(s < 0 ? 0 : 1) ?? -1, latime: 24, anunt: 1.1, tine: tine, vx: (x1 - x0) / tine) } }
            if t > 3.3 { gata() }
        case "eruptie":
            // stâlpi de lavă țâșnesc de jos, unul după altul; două locuri alăturate rămân reci
            let n = 1 + min(1, fz), pas = Ecran.w / 7
            if b.salva < n, t >= 0.2 + Double(b.salva) * 2.5 {
                let gol = min(4, max(1, Int(((nava.x - pas) / pas + (zar.unit() < 0.5 ? -1.2 : 1.2)).rounded()))); var k = 0
                for c in 0..<7 { let q = b.sens > 0 ? c : 6 - c; if q == gol || q == gol + 1 { continue }; coloana(pas * (Double(q) + 0.5), brat: -1, latime: 25, anunt: 1.05 + Double(k) * 0.16, tine: 0.5, jos: true); k += 1 }; b.salva += 1; b.sens *= -1
            }
            if t > 0.4 + Double(n) * 2.5 { gata() }
        case "flux":
            // bossul cheamă un val de căldură; după prima fază, încă unul cu zona mutată
            let n = 1 + min(1, fz); if b.salva < n, t >= 0.5 + Double(b.salva) * 3.6, !caldura.viu { b.salva += 1; boss = b; pornesteCaldura(fz == 0 ? 2 : 1) }
            if t > 0.5 + Double(n) * 3.6 { gata() }
        case "soare": if b.salva == 0, t > 0.8 { b.salva = 1; b.soare = true; pornesteCaldura(1, aluneca: 24); undaSoare(b.p) }; if t > 0.9 + Caldura.anunt + Caldura.arde { gata(); b.valDat = true }
        case "bombe":
            // jari aruncați în arc, câte doi: unul spre navă, celălalt în oglindă
            let n = 5 + min(1, fz) * 2
            if b.salva < n, t >= 0.8 + Double(b.salva) * 0.44 {
                let o = vie(b.salva).map { b.poz($0) } ?? gura, x = clamp(nava.x + [0.0, -36, 36, -18, 18, 0, 40][b.salva % 7], 14, Ecran.w - 14); arunca(o, la: x, dupa: 2.0); if abs(Ecran.w - 2 * x) > 44 { arunca(o, la: Ecran.w - x, dupa: 2.15) }; b.salva += 1; foc = true
            }
            if t > 1.0 + Double(n) * 0.44 { gata() }
        case "sateliti":
            // scântei agățate într-un arc deasupra; luminează, apoi pornesc pe rând într-un evantai rar
            let n = 1 + min(1, fz)
            if b.salva < n, t >= 0.7 + Double(b.salva) * 2.3 {
                for k in 0..<9 { let u = Double(k) - 4, q = V2(Ecran.w / 2 + u * 22, 142 + u * u * 1.3), to = (V2(nava.x + u * 34, Ecran.navaY) - q).unit; trageInamic(gura, (q - gura) * 1.78, sta: 1.15 + 0.13 * Double(b.sens > 0 ? k : 8 - k), apoi: to * 98) }; b.salva += 1; b.sens *= -1; foc = true
            }
            if t > 0.9 + Double(n) * 2.3 { gata() }
        case "jeraci": if b.salva == 0, t > 0.75 { b.salva = 1; boss = b; cheama("jaratic", 2 + min(1, fz), b.p); evenimente.append(.focInamic(gura)) }; if t > 1.8 { gata() }
        case "tentacule":
            // patru șiruri lungi care se leagănă împreună; mergi cu ele, pe culoarul dintre două
            let n = 7, pas = 0.27; if b.salva == 0 { if b.semne.isEmpty { b.gol = zar.range(-9, 9) }; b.semne = (0..<4).map { V2(Ecran.w / 2 + b.gol + (Double($0) - 1.5) * 54, 158) }; b.semn = clamp(t / 0.85, 0, 1) }
            if b.salva < n, t >= 0.85 + Double(b.salva) * pas { for k in 0..<4 { trageInamic(V2(Ecran.w / 2 + b.gol + (Double(k) - 1.5) * 54, 158), V2(0, -80), unda: b.sens * 30, ritm: 2.6, inceput: Double(b.salva) * pas * 2.0) }; b.salva += 1; b.semne = []; foc = true }
            if t > 1.1 + Double(n) * pas { gata() }
        case "momeala":
            // o lumină coboară peste navă; stai lângă ea, nu în ea: gura se închide acolo, iar dinții cad de o parte și de alta
            let n = 2 + min(1, fz), pas = 2.1
            if b.salva < n, t >= 0.2 + Double(b.salva) * pas { b.gol = clamp(nava.x, 40, Ecran.w - 40); coloana(b.gol, brat: vie(b.salva) ?? -1, latime: 40, anunt: 1.3, tine: 0.45); b.semne = [-78.0, -50, 50, 78].map { V2(b.gol + $0, 160) }.filter { $0.x > 6 && $0.x < Ecran.w - 6 }; b.salva += 1 }
            let u = t - 0.2 - Double(b.salva - 1) * pas; if b.salva > 0, !b.semne.isEmpty { b.semn = clamp(u / 0.75, 0, 1); if u >= 0.75 { for q in b.semne { trageInamic(q, V2(0, -96)) }; b.semne = []; foc = true } }
            if t > 0.3 + Double(n) * pas { gata() }
        case "solzi":
            // praf de pe aripi: rânduri rare care se leagănă larg, când spre stânga, când spre dreapta
            let n = 4 + min(1, fz); if b.salva < n, t >= 0.8 + Double(b.salva) * 0.78 { let s = b.salva % 2 == 0 ? b.sens : -b.sens; for k in 0..<5 { trageInamic(V2(Ecran.w / 2 + (Double(k) - 2) * 43 + s * 10, 166 - abs(Double(k) - 2) * 4), V2(0, -66), unda: s * 52, ritm: 2.2) }; b.salva += 1; foc = true }
            if t > 1.0 + Double(n) * 0.78 { gata() }
        case "puls":
            // două bătăi de inimă: una rară și lentă, a doua prin golurile ei, mai iute
            let n = 2 + min(1, fz); if b.salva < n * 2, t >= 0.8 + Double(b.salva / 2) * 1.5 + Double(b.salva % 2) * 0.34 { let tare = b.salva % 2 == 1; for k in 0..<(tare ? 6 : 7) { let a = -.pi / 2 + (Double(k) - (tare ? 2.5 : 3)) * 0.36 + b.sens * 0.06 * Double(b.salva / 2); trageInamic(b.p + V2(cos(a), sin(a)) * (b.tip.raza * 0.7), V2(cos(a), sin(a)) * (tare ? 86 : 64), greu: !tare) }; b.salva += 1; foc = true }
            if t > 0.9 + Double(n) * 1.5 { gata() }
        case "petale":
            // flori care se deschid răsucindu-se, una într-un sens, următoarea în celălalt
            let n = 3 + min(1, fz); if b.salva < n, t >= 0.8 + Double(b.salva) * 0.85 { let s = b.salva % 2 == 0 ? b.sens : -b.sens; for k in 0..<8 { let a = -.pi / 2 - s * 0.95 + (Double(k) - 3.5) * 0.40; trageInamic(b.p + V2(cos(a), sin(a)) * (b.tip.raza * 0.6), V2(cos(a), sin(a)) * 68, coti: s * 0.80) }; b.salva += 1; foc = true }
            if t > 1.0 + Double(n) * 0.85 { gata() }
        case "ceata": if b.salva == 0, t > 0.8 { b.salva = 1; boss = b; cresteNori(); undaSoare(b.p) }; if t > 2.2 { gata() }
        case "icre": if b.salva == 0, t > 0.75 { b.salva = 1; boss = b; cheama("meduza", 2 + min(1, fz), b.p); evenimente.append(.focInamic(gura)) }; if t > 1.8 { gata() }
        case "cristale": if b.salva == 0, t > 0.8 { b.salva = 1; boss = b; cresteCristale() }; if t > 2.0 { gata() }
        case "pui": if b.salva == 0, t > 0.75 { b.salva = 1; boss = b; cheama("geoda", 2 + min(1, fz), b.p); evenimente.append(.focInamic(gura)) }; if t > 1.8 { gata() }
        case "roiuri": if b.salva == 0, t > 0.75 { b.salva = 1; boss = b; cheama("roi", 4 + fz * 2, b.p); evenimente.append(.focInamic(gura)) }; if t > 1.7 { gata() }
        case "mine": if b.salva == 0, t > 0.75 { b.salva = 1; boss = b; cheama("mina", 3 + min(1, fz), b.p); evenimente.append(.focInamic(gura)) }; if t > 1.6 { gata() }
        case "maree":
            // mareea trage într-o parte, iar rândurile au poarta tot mai mult în partea cealaltă: ține-te contra ei
            let n = 3 + min(1, fz), pas = 1.35
            if b.salva == 0, b.semne.isEmpty { b.gol = clamp(nava.x, 60, Ecran.w - 60); if !maree.viu { boss = b; pornesteMaree(b.gol < Ecran.w / 2 ? -1 : 1, tine: Double(n) * pas - 0.6); b = boss! } }
            let u = (t - 0.5 - Double(b.salva) * pas) / 0.9; b.semn = clamp(u, 0, 1)
            if b.salva < n, u > 0, b.semne.isEmpty { if b.salva > 0 { b.gol = clamp(b.gol - maree.sens * 34, 40, Ecran.w - 40) }; var x = 9.0; while x < Ecran.w { if abs(x - b.gol) > 28 { b.semne.append(V2(x, 158 + cos((x - b.gol) * 0.03) * 7)) }; x += 21 } }
            if b.salva < n, u >= 1 { for q in b.semne { trageInamic(q, V2(0, -78)) }; b.semne = []; b.salva += 1; foc = true }
            if t > 1.6 + Double(n) * pas { gata() }
        case "inele":
            // roata de materie: proiectilele înconjoară bossul și se desprind pe rând, măturând ecranul dintr-o parte în alta
            let n = 16 + min(1, fz) * 6, pas = 0.17
            if b.salva < n, t >= 0.7 + Double(b.salva) * pas { let u = Double(b.salva % 11) / 10, s = b.salva / 11 % 2 == 0 ? b.sens : -b.sens; if b.salva % 11 != 5 { trageOrbita(b.p, b.tip.raza + 17, iese: -.pi / 2 + s * mix(-0.80, 0.80, u), sens: s, 104) }; b.salva += 1; foc = b.salva % 3 == 1 }
            if t > 1.5 + Double(n) * pas { gata() }
        case "curbura":
            // lumina îndoită: cinci raze se strâng într-un punct și se desfac dincolo de el; punctul este arătat din timp
            let n = 4 + min(1, fz), pas = 0.95, u = (t - 0.1 - Double(b.salva) * pas) / 0.75
            if b.salva < n, u > 0, b.semne.isEmpty { b.gol = clamp(nava.x + [0.0, 26, -26, 0, 14][b.salva] * b.sens, 40, Ecran.w - 40); b.semne = (-2...2).map { V2(b.gol + Double($0) * 34, 164 - abs(Double($0)) * 3) } }
            b.semn = clamp(u, 0, 1)
            if b.salva < n, u >= 1 { let f = V2(b.gol, 82); for q in b.semne { trageInamic(q, (f - q).unit * ((f - q).length / 1.05)) }; b.semne = []; b.salva += 1; foc = true }
            if t > 1.3 + Double(n) * pas { gata() }
        case "ecouri":
            // trage, se mută, iar umbra rămasă repetă salva prin golurile celei dintâi
            let n = 3 + min(1, fz), pas = 1.45
            if b.salva < n * 2, t >= 0.8 + Double(b.salva / 2) * pas + Double(b.salva % 2) * 0.72 {
                let ecou = b.salva % 2 == 1, o = ecou ? b.umbra : gura, m = ecou ? 4 : 5; if !ecou { b.umbra = gura; b.umbraT = 0; b.gol = atan2(Ecran.navaY - o.y, clamp(nava.x, 40, Ecran.w - 40) - o.x) }
                for k in 0..<m { let a = b.gol + (Double(k) - Double(m - 1) / 2) * 0.31; trageInamic(o, V2(cos(a), sin(a)) * 82) }; if ecou { evenimente.append(.ecou(o)) }; b.salva += 1; foc = true
            }
            if t > 1.0 + Double(n) * pas { gata() }
        case "prabusire":
            // proiectilele se strâng într-un punct, stau o clipă, apoi izbucnesc rar în toate părțile
            let n = 2 + min(1, fz), pas = 1.75
            if b.salva < n, t >= 0.6 + Double(b.salva) * pas {
                let c = V2(clamp(nava.x + [0.0, 48, -48][b.salva % 3] * b.sens, 40, Ecran.w - 40), 132 - Double(b.salva % 2) * 10), o = Double(b.salva) * 0.16 + b.sens * 0.05; evenimente.append(.strange(c))
                for k in 0..<10 { let a = o + Double(k) / 10 * 2 * .pi, w = V2(cos(a), sin(a)); trageInamic(c + w * 48, w * (-42 * 1.78), sta: 1.3, apoi: w * 66) }; b.salva += 1; foc = true
            }
            if t > 1.6 + Double(n) * pas { gata() }
        case "epave":
            // bucăți de navă grele și lente; dintre cinci culoare, două alăturate rămân mereu libere
            let n = 4 + min(1, fz), pas = 0.98, lat = Ecran.w / 5, u = (t - 0.1 - Double(b.salva) * pas) / 0.8
            if b.salva < n, u > 0, b.semne.isEmpty { let q = Int(b.gol), liber = b.salva == 0 ? zar.below(4) : q <= 0 ? 1 : q >= 3 ? 2 : q + (zar.unit() < 0.5 ? -1 : 1); b.gol = Double(liber); let L = (0..<5).filter { $0 != liber && $0 != liber + 1 }, sar = b.salva % 3; for (k, c) in L.enumerated() where k != sar || b.salva % 2 == 1 { b.semne.append(V2(lat * (Double(c) + 0.5), 172)) } }
            b.semn = clamp(u, 0, 1)
            if b.salva < n, u >= 1 { for q in b.semne { for w in [V2(-7, 2), V2(7, -1), V2(0, 10)] { trageInamic(q + w, V2(0, -68), greu: true) } }; b.semne = []; b.salva += 1; foc = true }
            if t > 1.3 + Double(n) * pas { gata() }
        case "orizont": if b.salva == 0, t > 0.8 { b.salva = 1; b.orizont = true; boss = b; pornesteMaree(mareeSens, tine: 7); undaSoare(b.p); b = boss! }; if t > 2.2 { gata() }
        case "gemeni": if b.salva == 0, t > 0.75 { b.salva = 1; boss = b; cheama("pereche", 2 + min(1, fz) * 2, b.p); leagaPerechi(90, cat.tip("pereche")); evenimente.append(.focInamic(gura)) }; if t > 1.8 { gata() }
        default:
            let n = 3 + min(1, fz)
            if b.salva < n, t >= 0.75 + Double(b.salva) * 0.62 {
                let to = atan2(Ecran.navaY - gura.y, nava.x - gura.x), m = b.salva % 2 == 0 ? 5 : 4
                for i in 0..<m { let a = to + (Double(i) - Double(m - 1) / 2) * 0.29; trageInamic(gura, V2(cos(a), sin(a)) * 88) }
                b.salva += 1; foc = true
            }
            if t > 0.75 + Double(n) * 0.62 { gata() }
        }
        if foc { evenimente.append(.focInamic(gura)) }
    }
}
