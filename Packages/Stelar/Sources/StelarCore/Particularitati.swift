import Foundation

/// Ce știe fiecare navă, în plus față de cifre.
public enum Corp: String, CaseIterable, Sendable { case scanteia, viespea, berbecul, prisma, umbra, roiul, forja, bastionul, fulgerul, cometa, eclipsa, coroana, fantoma, infinitul }

extension Lupta {
    /// Secunde până se reface scutul.
    var refacereScut: Double { (corp == .bastionul ? 5.5 : corp == .viespea ? 7 : 9) * pow(0.6, Double(are(.scutRapid))) }
    /// Forța unei salve, după ce știe nava: Cometa lovește mai tare în mișcare, Coroana cât este transformată.
    var fortaNavei: Double { (corp == .cometa ? 1 + 0.55 * nava.elan : 1) * (transformata ? 1.45 : 1) * (corp == .fantoma && strabatuta ? 1.35 : 1) * (1 + 0.5 * nava.flux) }
    /// Fantoma: la câte secunde poate lăsa o lovitură să treacă prin ea; cât e umbră, lovește mai tare.
    static let refacereFantoma = 14.0
    public var strabatuta: Bool { corp == .fantoma && nava.umbrita < 1.4 }
    /// Fantoma este pregătită: corpul ei se vede mai puțin.
    public var fantomaGata: Bool { corp == .fantoma && nava.umbrita >= Self.refacereFantoma }
    /// Coroana rămâne deschisă în timpul ultimatei și încă 3 secunde.
    public var transformata: Bool { corp == .coroana && nava.transformare > 0 }
    /// Locul dronelor Roiului: rămân puțin în urmă, deci se leagănă după navă.
    public func drona(_ i: Int) -> V2 { V2(nava.xDrone + (i == 0 ? -21 : 21), Ecran.navaY - 3 + sin(timp * 2.3 + Double(i) * 1.7) * 1.6) }

    mutating func pasCorp(_ dt: Double) {
        let v = abs(nava.x - nava.xInainte) / dt; nava.xInainte = nava.x; nava.elan += (clamp(v / 120, 0, 1) - nava.elan) * min(1, dt * (v / 120 > nava.elan ? 14 : 2.2)); nava.xDrone += (nava.x - nava.xDrone) * min(1, dt * 9)
        if corp == .coroana { if ultimata.activa { nava.transformare = 3 } else { nava.transformare = max(0, nava.transformare - dt) } }
        nava.absoarbe = max(0, nava.absoarbe - dt); nava.umbrita += dt; nava.taieDe -= dt; if corp == .infinitul, boss?.pas == .lupta { nava.flux = min(1, nava.flux + dt * 0.018) }
        if corp == .roiul, faza == .lupta { drone(dt, 1) }
        if corp == .forja || are(.jar) > 0 {
            for i in inamici.indices where inamici[i].arde > 0 { inamici[i].arde -= dt; if tick % 12 == 0, inamici[i].expus { evenimente.append(.arde(inamici[i].p)); raneste(i, nava.damage * 0.22, inamici[i].p) } }
            if let b = boss, b.arde > 0 { boss!.arde -= dt; if tick % 12 == 0 { evenimente.append(.arde(b.p + V2(zar.range(-18, 18), zar.range(-12, 12)))); ranesteBoss(nava.damage * 0.22, V2(b.p.x, b.p.y)) } }
        }
    }
    /// Câte drone zboară lângă navă: Roiul are două, puterea din Endless aduce una sau două.
    public var numarDrone: Int { corp == .roiul ? 2 : min(2, are(.drona)) }
    mutating func drone(_ dt: Double, _ k: Double) {
        nava.racireDrone -= dt; guard nava.racireDrone <= 0 else { return }
        nava.racireDrone += 0.19 / k; let p = drona(nava.dronaLa) + V2(0, 8); if numarDrone > 1 { nava.dronaLa ^= 1 }
        let q = pozTinta(tintaLibera(p)).map { ($0 - p).unit } ?? V2(0, 1), a = clamp(atan2(q.x, q.y), -0.35, 0.35); pune(Glont(viu: true, p: p, v: V2(sin(a), cos(a)) * 400, fel: .evantai, dmg: nava.damage * 0.42, mic: true))
    }
    /// Un proiectil al navei tocmai a lovit inamicul `j`.
    mutating func dupaLovitura(_ g: Glont, _ j: Int, _ p: V2) {
        guard !g.mic else { return }; if are(.jar) > 0, inamici[j].viu { inamici[j].arde = 1.6 }
        if are(.lant) > 0 { nava.lant += 1; if nava.lant % 6 == 0 { sare(g, j, p) } }
        switch corp {
        case .berbecul: if inamici[j].viu { inamici[j].tras.y += 5 }
        case .prisma:
            // proiectilul se sparge în două cioburi care pleacă în lateral
            for k in [-1.0, 1.0] { let a = k * 0.85; pune(Glont(viu: true, p: p + V2(k * 3, 2), v: V2(sin(a), cos(a)) * 330, lovite: 1 << UInt64(j), fel: .evantai, dmg: g.dmg * 0.4, mic: true)) }
        case .forja: if inamici[j].viu { inamici[j].arde = 1.6 }
        case .fulgerul:
            nava.lovituri += 1; if nava.lovituri % 4 == 0 { sare(g, j, p) }
        default: break
        }
    }
    /// Descărcarea care pleacă din inamicul lovit spre cel mai apropiat vecin.
    private mutating func sare(_ g: Glont, _ j: Int, _ p: V2) {
            let de = inamici[j].viu ? inamici[j].p : p; var best = 54.0, k = -1
            for i in inamici.indices where i != j && inamici[i].expus { let l = (inamici[i].p - de).length; if l < best { best = l; k = i } }
            if k >= 0 { let q = inamici[k].p; evenimente.append(.arc(de, q)); raneste(k, g.dmg * 1.6, q) }
    }
    /// Un proiectil al navei a lovit bossul.
    mutating func dupaBoss(_ g: Glont, _ p: V2) {
        guard !g.mic, boss?.pas == .lupta else { return }; if are(.jar) > 0 { boss!.arde = 1.6 }
        switch corp {
        case .prisma: ranesteBoss(g.dmg * 0.25, p)
        case .forja: boss!.arde = 1.6
        case .fulgerul: nava.lovituri += 1; if nava.lovituri % 4 == 0 { evenimente.append(.arc(p, p + V2(zar.range(-22, 22), 26))); ranesteBoss(g.dmg * 0.8, p) }
        default: break
        }
    }
    /// Bastionul întoarce lovitura: șase proiectile pleacă din scut.
    mutating func reflecta(_ sigur: Bool = false) {
        guard sigur != (corp == .bastionul) else { return }
        for k in 0..<6 { let a = (Double(k) - 2.5) * 0.30; pune(Glont(viu: true, p: V2(nava.x + sin(a) * 16, Ecran.navaY + cos(a) * 16), v: V2(sin(a), cos(a)) * 380, fel: .evantai, dmg: nava.damage * 4, mic: true)) }
    }
    /// Eclipsa înghite din când în când un proiectil slab și îl transformă în energie.
    mutating func inghite(_ i: Int) -> Bool {
        guard corp == .eclipsa, nava.absoarbe <= 0, !gloante[i].greu, (gloante[i].p - V2(nava.x, Ecran.navaY)).length < 30 else { return false }
        nava.absoarbe = 0.9; evenimente.append(.absorbit(gloante[i].p)); gloante[i].viu = false; if ult.reincarcare != nil, !ultimata.activa { incarca(0.05) }; return true
    }
}

/// Pip, drona primită odată cu trofeul de smarald. Zboară lângă orice navă și aduce monedele care ar cădea pe lângă ea; nu trage.
public struct Pip: Sendable {
    public var p = V2(Ecran.w / 2 - 26, Ecran.navaY - 40), v = V2.zero, parte = -1.0, prinse = 0
    /// Moneda după care aleargă, -1 = niciuna.
    public var tinta = -1
}
extension Lupta {
    mutating func pasPip(_ dt: Double) {
        guard var q = pip else { return }
        if nava.x < 36 { q.parte = 1 } else if nava.x > Ecran.w - 36 { q.parte = -1 }
        // își alege o monedă aflată departe de navă și nu o lasă până nu o prinde
        if q.tinta >= 0, !prada[q.tinta].viu || prada[q.tinta].bonus != nil || prada[q.tinta].p.y < 6 { q.tinta = -1 }
        if q.tinta < 0, faza == .lupta { var best = 115.0; for i in prada.indices where prada[i].viu && prada[i].bonus == nil && prada[i].varsta > 0.5 && prada[i].p.y < 135 && prada[i].p.y > 14 { let l = (prada[i].p - q.p).length; if l < best, abs(prada[i].p.x - nava.x) > 40 { best = l; q.tinta = i } } }
        let loc = q.tinta >= 0 ? prada[q.tinta].p : V2(nava.x + q.parte * 25, Ecran.navaY - 3 + sin(timp * 1.9) * 2.5), d = loc - q.p, vrea = d.unit * min(q.tinta >= 0 ? 250 : 330, d.length * 7)
        q.v = q.v + (vrea - q.v) * min(1, dt * 11); q.p = q.p + q.v * dt
        if q.tinta >= 0, d.length < 10 { monede += prada[q.tinta].valoare; prada[q.tinta].viu = false; q.tinta = -1; q.prinse += 1; evenimente.append(.prinde(q.p)) }
        pip = q
    }
}
