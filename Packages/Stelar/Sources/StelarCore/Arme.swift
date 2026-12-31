import Foundation

/// Cele 8 arme principale și Coasa, din trofeul de rubin. Fiecare este cea mai bună undeva: impulsul pe o țintă, evantaiul pe un val lat, plasma pe coloane, arcul pe grămezi.
public enum Arma: String, CaseIterable, Sendable {
    case impuls, evantai, laser, rachete, plasma, arc, bumerang, gravitatie, coasa
    /// Pauza dintre salve față de impuls și damage-ul unui proiectil.
    var ritm: Double { switch self { case .impuls: 1; case .evantai: 1.5; case .laser: 0; case .rachete: 3.8; case .plasma: 5.6; case .arc: 2.6; case .bumerang: 5; case .gravitatie: 9.5; case .coasa: 7.2 } }
    var dmg: Double { switch self { case .impuls: 1; case .evantai: 0.8; case .laser: 0.42; case .rachete: 1.75; case .plasma: 3.5; case .arc: 1.35; case .bumerang: 2.5; case .gravitatie: 2.9; case .coasa: 2.1 } }
    var viteza: Double { switch self { case .evantai: 400; case .rachete: 150; case .plasma: 215; case .bumerang: 330; case .gravitatie: 190; default: 430 } }
    /// Cât este de lat proiectilul, peste raza inamicului.
    var raza: Double { switch self { case .plasma: 7; case .bumerang: 8; case .gravitatie: 5; case .coasa: 13; case .rachete: 2.5; default: 1.5 } }
}
/// Raza laserului: până unde ajunge și cât s-a încălzit pe aceeași țintă, 0…1.
public struct Laser: Sendable { public var activ = false, y = Ecran.h, caldura = 0.0, tinta = -1, sclipire = 9.0
    /// Capătul razei și, dacă un cristal o îndoaie, locul cotului.
    public var capat = V2.zero, cot: V2?
}
/// Vârtejul lăsat de tunul gravitațional: adună inamicii apropiați.
public struct Vartej: Sendable { public var viu = false, p = V2.zero, t = 0.0; public static let durata = 0.85, raza = 46.0 }

extension Lupta {
    /// Vârful tunului `k`: -1 stânga, 1 dreapta.
    func gura(_ k: Double) -> V2 { V2(nava.x + k * 14.7 * Ecran.scaraNava, Ecran.navaY + 23 * Ecran.scaraNava) }
    mutating func pune(_ g: Glont) { if fel == .ecou, !g.mic, !ultimata.activa { tineMinte(g) }; for i in trageri.indices where !trageri[i].viu { trageri[i] = g; return } }

    mutating func foc(_ dt: Double) {
        let oprit = ultimata.pas == .aduna || ultimata.pas == .pauza || (fel.opresteTirul && ultimata.pas == .descarca)
        if arma == .laser { pasLaser(dt, !oprit); return }
        nava.racire -= dt; guard nava.racire <= 0, !oprit else { return }
        nava.racire += nava.pauzaFoc * arma.ritm * (bonusuri[Bonus.rapid.rawValue] > 0 ? 0.62 : 1); if nava.racire < -0.05 { nava.racire = 0 }
        let s = nava.tun == 0 ? -1.0 : 1.0, dubla = bonusuri[Bonus.dubla.rawValue] > 0 || transformata, d = nava.damage * arma.dmg * nava.putereArma * fortaNavei, c = V2(nava.x, Ecran.navaY + 30 * Ecran.scaraNava)
        var amandoua = dubla
        switch arma {
        case .impuls: for k in dubla ? [s, -s] : [s] { pune(Glont(viu: true, p: gura(k), v: V2(0, arma.viteza), fel: arma, dmg: d)) }
        case .evantai: amandoua = true; for k in dubla ? [-2.0, -1, 0, 1, 2] : [-1.0, 0, 1] { let a = k * (dubla ? 0.17 : 0.24); pune(Glont(viu: true, p: V2(nava.x + k * 4, c.y - abs(k) * 2), v: V2(sin(a), cos(a)) * arma.viteza, fel: arma, dmg: d)) }
        case .rachete: amandoua = true; for k in dubla ? [-1.0, 1, -1.6, 1.6] : [-1.0, 1] { let t = tintaLibera(gura(k)); pune(Glont(viu: true, p: gura(k), v: V2(k * 70, 70), fel: arma, dmg: d, tinta: t)) }
        case .plasma, .gravitatie: amandoua = true; pune(Glont(viu: true, p: c, v: V2(0, arma.viteza), fel: arma, dmg: dubla ? d * 1.7 : d))
        case .bumerang: for k in dubla ? [s, -s] : [s] { pune(Glont(viu: true, p: gura(k), v: V2(k * 22, arma.viteza), fel: arma, dmg: d)) }
        case .coasa: for k in dubla ? [s, -s] : [s] { pune(Glont(viu: true, p: V2(nava.x + k * 4, c.y), v: V2(k * 150, 430), fel: arma, dmg: d, unda: k)) }
        case .arc: descarcare(dubla ? d * 1.7 : d, din: gura(s))
        case .laser: break
        }
        if nava.tun == 0 || amandoua { nava.recul.0 = 0 }; if nava.tun == 1 || amandoua { nava.recul.1 = 0 }
        if are(.aripi) > 0 { for q in 1...are(.aripi) { for k in [-1.0, 1] { let a = k * (0.22 + 0.16 * Double(q)); pune(Glont(viu: true, p: gura(k), v: V2(sin(a), cos(a)) * 400, fel: .evantai, dmg: d * 0.4 / max(1, arma.ritm * 0.5), mic: true)) } } }
        evenimente.append(.foc(tun: nava.tun)); nava.tun ^= 1
    }

    /// Cea mai apropiată țintă; rachetele aceleiași salve își împart țintele. 100 = boss, -1 = nimic.
    func tintaLibera(_ p: V2) -> Int {
        var best = 1e9, k = -1
        for i in inamici.indices where inamici[i].expus && inamici[i].p.y > Ecran.navaY + 12 { var d = (inamici[i].p - p).length + (inamici[i].ascuns ? 200 : 0); for g in trageri where g.viu && g.tinta == i { d += 45 }; if d < best { best = d; k = i } }
        return k < 0 && boss?.pas == .lupta ? 100 : k
    }
    func pozTinta(_ k: Int) -> V2? { k == 100 ? (boss?.pas == .lupta ? boss!.p : nil) : k >= 0 && inamici[k].expus ? inamici[k].p : nil }

    /// Arcul electric: lovește pe loc cel mai apropiat inamic din fața navei, apoi sare la vecini.
    private mutating func descarcare(_ d: Double, din p0: V2) {
        var p = p0, forta = d, folosit: UInt64 = 0, raza = 0.0
        for pas in 0..<4 {
            var best = 1e9, k = -1
            for i in inamici.indices where inamici[i].expus && folosit & (1 << UInt64(i)) == 0 { let q = inamici[i].p - p; if pas == 0 ? (abs(q.x) < 34 + q.y * 0.12 && q.y > 0) : q.length < raza, q.length + abs(q.x) < best { best = q.length + abs(q.x); k = i } }
            if k < 0 {
                if pas == 0, let b = boss, let at = b.raza(nava.x, 24) { evenimente.append(.arc(p, at)); ranesteBoss(d * 1.7, at) } else if pas == 0 { evenimente.append(.arc(p, V2(p.x, p.y + 46))) }
                return
            }
            folosit |= 1 << UInt64(k); let q = inamici[k].p; evenimente.append(.arc(p, q)); rareste(q, 0.05); if pas == 0, fel == .ecou { tineMinte(Glont(viu: true, p: p0, v: (q - p0).unit * 430, fel: .impuls, dmg: forta * 1.6)) }; raneste(k, forta, q); if pas == 0 { dupaLovitura(Glont(p: q, fel: .arc, dmg: forta), k, q) }; p = q; forta *= 0.8; raza = 52
        }
    }

    private mutating func pasLaser(_ dt: Double, _ da: Bool) {
        laser.sclipire += dt; guard da else { laser.activ = false; laser.caldura = 0; laser.tinta = -1; return }
        laser.activ = true; let dubla = bonusuri[Bonus.dubla.rawValue] > 0, lat = dubla ? 5.0 : 2.5; var y = Ecran.h + 6, k = -1
        for i in inamici.indices where inamici[i].expus { let r = cat.inamici[inamici[i].tip].raza + (inamici[i].scut > 0 ? 4 : 1); if abs(inamici[i].p.x - nava.x) < r + lat, inamici[i].p.y > Ecran.navaY + 14, inamici[i].p.y - r * 0.5 < y { y = inamici[i].p.y - r * 0.5; k = i } }
        if let b = boss, let at = b.raza(nava.x, 4), at.y < y { y = at.y; k = 100 }
        if let (i, yr) = raza(peste: nava.x), yr < y { y = yr; k = 200 + i }
        laser.cot = nil; laser.capat = V2(nava.x, y); if let (c, yc) = cristalInRaza(nava.x, y) { k = indoaie(c, V2(nava.x, yc), lat); y = yc }
        // se încălzește cât lovește ceva; se răcește puțin când schimbă ținta
        if k >= 0 { if k != laser.tinta { laser.caldura *= 0.55 }; laser.caldura = min(1, laser.caldura + dt / 1.3) } else { laser.caldura = max(0, laser.caldura - dt / 0.6) }
        for n in nori.indices where nori[n].viu && abs(nori[n].p.x - nava.x) < nori[n].rx * 0.8 && nori[n].p.y - 12 < y { subtiaza(n, dt * 0.5) }
        laser.tinta = k; laser.y = y; nava.racire -= dt; guard nava.racire <= 0 else { return }
        nava.racire += nava.pauzaFoc * 0.62 * (bonusuri[Bonus.rapid.rawValue] > 0 ? 0.62 : 1); if nava.racire < -0.05 { nava.racire = 0 }
        nava.recul = (min(nava.recul.0, 0.03), min(nava.recul.1, 0.03)); if tick % 10 < 5 { evenimente.append(.foc(tun: nava.tun)); nava.tun ^= 1 }
        guard k >= 0 else { return }; let d = nava.damage * arma.dmg * nava.putereArma * fortaNavei * (dubla ? 1.7 : 1) * (1 + 1.6 * laser.caldura), at = laser.capat; laser.sclipire = 0; if fel == .ecou { tineMinte(Glont(viu: true, p: V2(nava.x, Ecran.navaY + 14), v: V2(0, 430), fel: .impuls, dmg: d)) }
        let g = Glont(p: at, fel: .laser, dmg: d); if k == 100 { ranesteBoss(d, at); if tick % 3 == 0 { dupaBoss(g, at) } } else if k >= 200 { ranesteRaza(k - 200, d, at, tick % 4 == 0) } else { raneste(k, inamici[k].reflecta ? d * 0.3 : d, at); if tick % 3 == 0 { dupaLovitura(g, k, at) } }
    }

    /// Raza îndoită de un cristal merge mai departe pe direcția feței, până la primul inamic. Întoarce ținta, -1 dacă nu e niciuna.
    private mutating func indoaie(_ c: Int, _ p: V2, _ lat: Double) -> Int {
        let u = cristale[c].reflecta(p, V2(0, 1)) ?? V2(0, 1); cristale[c].lovit = 0; cristale[c].parte = p.x < cristale[c].p.x ? -1 : 1
        var s = 260.0, k = -1
        for i in inamici.indices where inamici[i].expus { let q = inamici[i].p - p, d = q.x * u.x + q.y * u.y, r = cat.inamici[inamici[i].tip].raza + (inamici[i].scut > 0 ? 4 : 1); if d > 0, abs(q.x * u.y - q.y * u.x) < r + lat, d - r * 0.5 < s { s = d - r * 0.5; k = i } }
        laser.cot = p; laser.capat = p + u * s; return k
    }

    /// Cât ține zborul Coasei, dus și întors.
    static let buclaCoasei = 1.15
    /// Zborul și loviturile proiectilelor navei.
    mutating func pasTrageri(_ dt: Double) {
        for i in trageri.indices where trageri[i].viu {
            trageri[i].varsta += dt; var g = trageri[i]; let arma = g.fel, trece = arma == .plasma || arma == .bumerang || arma == .coasa, larg = arma.raza
            switch arma {
            case .rachete:
                if pozTinta(g.tinta) == nil { g.tinta = tintaLibera(g.p) }
                let v = min(330, arma.viteza + 420 * g.varsta), want = pozTinta(g.tinta).map { ($0 - g.p).unit } ?? V2(0, 1), acum = g.v.unit, k = min(1, dt * (4 + 14 * Curba.lin(g.varsta / 0.45)))
                g.v = (acum + (want - acum) * k).unit * v
            case .bumerang:
                // urcă, încetinește sus și se întoarce la navă; pe drumul de întoarcere lovește din nou
                if g.intors { let q = V2(nava.x, Ecran.navaY) - g.p; g.v = g.v + (q.unit * 360 - g.v) * min(1, dt * 7); if q.length < 14 { trageri[i].viu = false; continue } }
                else { g.v.y -= 420 * dt; if g.v.y < 20 || g.p.y > 214 { g.intors = true; g.lovite = 0 } }
            case .coasa:
                // buclă în formă de picătură: urcă pe o parte, coboară pe cealaltă și se închide la navă; la dus taie câte un proiectil ușor, cel mult unul la 2 s
                let u = g.varsta / Self.buclaCoasei; g.v = V2(g.unda * 19 * 2 * .pi / Self.buclaCoasei * cos(2 * .pi * u), 168 * .pi / Self.buclaCoasei * cos(.pi * min(1, u)))
                if u > 0.5 { if !g.intors { g.intors = true; g.lovite = 0 }; g.v.x += (nava.x - g.p.x) * 5 * (u - 0.5); if (g.p - V2(nava.x, Ecran.navaY)).length < 15 || g.p.y < Ecran.navaY - 14 { trageri[i].viu = false; continue } }
                if !g.intors, nava.taieDe <= 0 { for k in gloante.indices where nava.taieDe <= 0 && gloante[k].viu && !gloante[k].greu && (gloante[k].p - g.p).length < 11 { nava.taieDe = 2.0; gloante[k].viu = false; evenimente.append(.sters(gloante[k].p)) } }
            case .gravitatie: if g.p.y > 192 { trageri[i].viu = false; vartej(g.p, g.dmg); continue }
            default: break
            }
            g.p = g.p + g.v * dt; let p = g.p; if p.y > 110 { rareste(p, dt * 0.32 * clamp(g.dmg / (nava.damage * nava.putereArma), 0.4, 4)) }
            // rachetele ocolesc, bumerangul și sfera grea trec prin cristal; restul se reflectă
            if arma != .rachete, arma != .bumerang, arma != .coasa, arma != .gravitatie, let v = reflexie(p, g.v, 1) { g.v = v; g.reflectat = true }
            trageri[i] = g
            if p.y > Ecran.h + 8 || p.y < -20 || p.x < -14 || p.x > Ecran.w + 14 { trageri[i].viu = false; continue }
            if !palnii.isEmpty, arma != .rachete, arma != .bumerang, arma != .coasa { curbeaza(&g, dt); trageri[i].v = g.v }
            if g.lovite & (1 << 63) == 0, let b = boss, b.atins(p) {
                if trece { trageri[i].lovite |= 1 << 63; ranesteBoss(lovitura(g, nil) * 1.9, p) } else { trageri[i].viu = false; if arma == .gravitatie { vartej(p, g.dmg) }; ranesteBoss(lovitura(g, nil) * (arma == .gravitatie ? 3.6 : 1), p); if arma == .rachete { evenimente.append(.pocnet(p)) } }
                dupaBoss(g, p); if !trece { continue }
            }
            // raza dintre doi Linker oprește proiectilele care nu străpung; forța lor ajunge la capete
            if !trece, arma != .rachete, let (k, y) = raza(peste: p.x), p.y >= y, p.y - g.v.y * dt <= y + 1 { trageri[i].viu = false; ranesteRaza(k, lovitura(g, k), V2(p.x, y)); continue }
            for j in inamici.indices where inamici[j].expus && g.lovite & (1 << UInt64(j)) == 0 {
                let r = cat.inamici[inamici[j].tip].raza + (inamici[j].scut > 0 ? 4 : 1), q = inamici[j].p
                guard abs(q.x - p.x) < r + larg, abs(q.y - p.y) < r + max(5, larg) else { continue }
                let at = V2(clamp(p.x, q.x - r, q.x + r), min(p.y, q.y - r * 0.4))
                // oglinda ridicată aruncă salvele în lături; rachetele și ce străpunge trec de ea
                if inamici[j].reflecta, !trece, arma != .rachete, arma != .gravitatie {
                    let s = p.x < q.x ? -1.0 : 1.0; trageri[i].v = V2(s * 0.90, 0.44) * g.v.length; trageri[i].lovite |= 1 << UInt64(j); trageri[i].reflectat = true; evenimente.append(.oglinda(at, j)); break
                }
                if trece { trageri[i].lovite |= 1 << UInt64(j); g.lovite = trageri[i].lovite; raneste(j, lovitura(g, j), at); dupaLovitura(g, j, at); continue }
                // puterea Străpunge: mai trece prin câte un inamic
                if g.lovite.nonzeroBitCount < are(.strapunge), !g.mic, arma == .impuls || arma == .evantai { trageri[i].lovite |= 1 << UInt64(j); g.lovite = trageri[i].lovite; raneste(j, lovitura(g, j), at); dupaLovitura(g, j, at); continue }
                trageri[i].viu = false; raneste(j, lovitura(g, j), at); dupaLovitura(g, j, at)
                if arma == .rachete { evenimente.append(.pocnet(p)); for n in inamici.indices where n != j && inamici[n].expus && (inamici[n].p - p).length < 17 { raneste(n, g.dmg * 0.45, inamici[n].p) } }
                if arma == .gravitatie { vartej(p, g.dmg) }
                break
            }
        }
        for i in vartejuri.indices where vartejuri[i].viu { vartejuri[i].t += dt; if vartejuri[i].t > Vartej.durata { vartejuri[i].viu = false } }
    }
    mutating func vartej(_ p: V2, _ d: Double) {
        let k = vartejuri.firstIndex { !$0.viu } ?? 0; vartejuri[k] = Vartej(viu: true, p: V2(p.x, max(95, p.y)), t: 0); evenimente.append(.vartej(p))
        for i in inamici.indices where inamici[i].expus && (inamici[i].p - p).length < Vartej.raza { raneste(i, d * 1.15, inamici[i].p) }
    }
    /// Cât trage un vârtej inamicul aflat la `p`.
    func atractie(_ p: V2) -> V2 {
        var s = V2.zero; for v in vartejuri where v.viu { let q = v.p - p, l = q.length; if l < Vartej.raza { s = s + q * (0.72 * sin(.pi * clamp(v.t / Vartej.durata, 0, 1))) } }; return s
    }
}
