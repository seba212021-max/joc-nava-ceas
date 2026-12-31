import Foundation
import StelarCore

/// Ce simte Pip: încotro se uită, când clipește, când se bucură, când îi este frică.
struct PipVaz { var x = 104.0, viraj = Arc(hz: 6), ochi = V2.zero, clipire = 2.0, bucurie = 9.0, frica = Arc(hz: 4), sare = Arc(hz: 5) }

/// Răsplățile din trofeele Endless, așa cum se văd: sfărâmarea în cristal, Pip, soarele negru, tema Hangarului și hologramele din camera trofeelor.
extension Regie {
    func areExtra(_ s: String) -> Bool { lupta.echipare.extra.contains(s) }

    // MARK: Cristalizare
    /// Inamicul îngheață într-un cristal, care se sparge imediat: fără foc și fum, doar lumină rece și cioburi.
    func cristalizeaza(_ p: V2, _ v: V2, _ s: Double) {
        let rece = SIMD3<Float>(0.55, 0.85, 1), r = zar.range(0, 6)
        pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.30, s0: 0.55 * s, s1: 0.95 * s, c: F4(0.20, 0.50, 1, 1), alfa: 0.9)); pune(Efect(strat: .mijloc, mat: .inamici, cadru: inghetat[zar.below(inghetat.count)], p: p, v: v * 0.12, rot: r, vr: zar.range(-1.5, 1.5), dur: 0.26, s0: 0.42 * s, s1: 1.05 * s)); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.30, s0: 0.25, s1: 1.35 * s, c: F4(0.45, 0.80, 1, 1), alfa: 0.6))
        let multe = fx.reduce(0) { $0 + ($1.viu && $1.mat == .inamici ? 1 : 0) }, n = multe > 14 ? 2 : calitate > 0 ? 3 : 6; for k in 0..<n { let a = r + Double(k) / Double(n) * 2 * .pi + zar.range(-0.3, 0.3); pune(Efect(strat: .mijloc, mat: .inamici, cadru: aschieC[(k + zar.below(6)) % aschieC.count], p: p + V2(cos(a), sin(a)) * 5, v: V2(cos(a), sin(a)) * zar.range(70, 150) * s + v * 0.3, frana: 2.6, rot: a - .pi / 2, vr: zar.range(-7, 7), dur: zar.range(0.45, 0.75), s0: s, s1: 0.5 * s)) }
        scantei(p, 4, rece, 190 * s, spre: v * 0.2, 0.42, 0.9 * s); aprinde(p, rece, 45, 0.9, 0.28); suna("cristalizare", Float(0.5 * s), ton: Float(zar.range(-3, 3)))
    }

    /// Felul în care se sparg inamicii, ales în Hangar. `false`: explozia obișnuită.
    func sparge(_ p: V2, _ v: V2, _ s: Double) -> Bool {
        if areExtra("cristalizare") { cristalizeaza(p, v, s) } else if areExtra("stele") { stele(p, v, s) } else if areExtra("floare") { floare(p, v, s) } else if areExtra("undire") { undire(p, v, s) } else { return false }; return true
    }
    /// „Stardust”: inamicul se risipește în câteva stele care plutesc în sus și se sting pe rând.
    private func stele(_ p: V2, _ v: V2, _ s: Double) {
        let c = F4(0.80, 0.88, 1, 1), n = calitate > 0 ? 3 : 5, r = zar.range(0, 6)
        pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.30, s0: 0.45 * s, s1: 0.85 * s, c: F4(0.42, 0.50, 1, 1), alfa: 0.75)); pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.16, s0: 1.5 * s, s1: 0.4, c: gri(1)))
        for k in 0..<n { let a = r + Double(k) / Double(n) * 2 * .pi, q = V2(cos(a), sin(a)) * zar.range(95, 185) * s + V2(0, 30) + v * 0.2, d = zar.range(0.42, 0.78), m = (k % 2 == 0 ? 0.80 : 0.48) * s, w = zar.range(-1.6, 1.6), fi = zar.range(0, 3)
            for g in [0, Double.pi / 2] { pune(Efect(strat: .sus, cadru: scanteie, p: p + q * 0.04, v: q, frana: 4.6, rot: g + fi, vr: w, dur: d, s0: m, s1: 0.14, c: c)) }; pune(Efect(strat: .sus, cadru: haloMic, p: p + q * 0.04, v: q, frana: 4.6, dur: d, s0: 0.95 * m, s1: 0.1, c: F4(0.55, 0.65, 1, 1))) }
        aprinde(p, SIMD3(0.75, 0.82, 1), 45, 0.9, 0.28); suna("stelute", Float(0.5 * s), ton: Float(zar.range(-3, 3)))
    }
    /// „Bloom”: șase petale de lumină violet se desfac rotindu-se și se închid.
    private func floare(_ p: V2, _ v: V2, _ s: Double) {
        let r = zar.range(0, 6), w = zar.below(2) == 0 ? 2.6 : -2.6, n = calitate > 0 ? 5 : 6
        pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.36, s0: 0.40 * s, s1: 0.95 * s, c: F4(0.36, 0.22, 1, 1), alfa: 0.8)); pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.30, s0: 1.1 * s, s1: 0.3, c: F4(0.85, 0.95, 1, 1)))
        for k in 0..<n { let a = r + Double(k) / Double(n) * 2 * .pi, d = V2(cos(a), sin(a)); pune(Efect(strat: .sus, cadru: haloMic, p: p + d * 5, v: d * 78 * s + v * 0.15, frana: 4.4, rot: a - .pi / 2, vr: w * 0.4, dur: 0.46, s0: 0.5 * s, s1: 1.35 * s, sx: 0.42, sy: 1.25, c: k % 2 == 0 ? F4(0.58, 0.40, 1, 1) : F4(0.30, 0.62, 1, 1), alfa: 0.95)) }
        aprinde(p, SIMD3(0.62, 0.5, 1), 45, 0.9, 0.3); suna("floare", Float(0.5 * s), ton: Float(zar.range(-3, 3)))
    }
    /// „Ripple”: inamicul cade într-un punct, din care pleacă trei cercuri, ca pe apă.
    private func undire(_ p: V2, _ v: V2, _ s: Double) {
        pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.40, s0: 0.75 * s, s1: 0.35 * s, c: F4(0.10, 0.72, 0.62, 1), alfa: 0.85)); pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.22, s0: 1.7 * s, s1: 0.15, c: gri(1)))
        for (k, m) in [1.0, 0.68, 0.38].enumerated() where k < 2 || calitate == 0 { pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.34 + 0.13 * Double(k), s0: 0.08, s1: 1.65 * m * s, c: k == 0 ? F4(0.35, 1, 0.88, 1) : F4(0.30, 0.80, 1, 1), alfa: 0.95 - 0.2 * Double(k))) }
        pune(Efect(strat: .sus, cadru: scanteie, p: p, v: V2(0, 150 * s), frana: 5, dur: 0.38, s0: 1.3 * s, s1: 0.2, c: F4(0.6, 1, 0.95, 1)))
        aprinde(p, SIMD3(0.4, 1, 0.88), 45, 0.9, 0.3); suna("undire", Float(0.5 * s), ton: Float(zar.range(-3, 3)))
    }

    // MARK: sfârșitul Carierei
    /// Ultimul nivel al jocului: la plecarea navei, coroana se desenează din lumină, iar pietrele ei se aprind pe rând.
    var eUltimul: Bool { fel == .lupta && lupta.runda == nil && lupta.nivel.nr == Catalog.comun.niveluri.count }
    func incoronare(_ kx: Double, _ ky: Double) {
        guard eUltimul, lupta.faza == .victorie, plecare > 0.3 else { return }
        // pe ecranul de rezultat rămâne în urmă, stinsă, ca să se poată citi
        let u = plecare - 0.3, stins = 1 - 0.76 * Curba.lin((plecare - 1.5) / 0.6), a = Float(stins), c = V2(104 + kx * 0.6, 100 + ky * 0.6 + 2.5 * sin(ceas * 1.4)), tura = ceas * 0.55, creste = Curba.iesire((u - 0.15) / 0.75), varfuri = 7, pe = 8, n = varfuri * pe
        // un punct de pe coroană: `h` = înălțimea (0 jos, 1 pe marginea de sus), văzut puțin de sus
        func loc(_ i: Int, _ h: Double) -> (V2, Double) {
            let g = Double(i) / Double(n) * 2 * .pi, t = abs((Double(i) / Double(pe)).truncatingRemainder(dividingBy: 1) * 2 - 1), sus = 20 + 40 * pow(t, 1.7), r = 37 + 0.20 * sus * h, w = g + tura; return (V2(c.x + r * sin(w), c.y - 26 + sus * h * creste - 0.30 * r * cos(w)), cos(w))
        }
        pun(.lumina, halo, c.x, c.y, 2.5 * Curba.iesire(u / 0.6), 1.9 * Curba.iesire(u / 0.6), F4(0.58, 0.36, 0.10, 1) * (0.8 * a))
        let arata = Curba.lin(u / 0.7) * Double(n)
        for i in 0..<n where Double(i) < arata {
            let (j0, f) = loc(i, 0), (j1, _) = loc(i + 1, 0), (s0, _) = loc(i, 1), (s1, _) = loc(i + 1, 1), fata = 0.5 + 0.5 * f, lum = Float(0.22 + 0.78 * fata * fata) * a, luc = Float(pow(0.5 + 0.5 * sin(Double(i) * 0.9 - ceas * 3.1), 6)) * lum
            segment(j0, j1, 1.5 + 0.9 * fata, F4(1, 0.72, 0.30, 1) * lum); segment(s0, s1, 0.8 + 0.7 * fata, F4(1, 0.86, 0.55, 1) * lum + F4(0.5, 0.5, 0.5, 0) * luc)
            if i % 2 == 0 { segment(j0, s0, 3.6, F4(1, 0.58, 0.18, 1) * (0.26 * lum)) }   // pereții: lumină aurie, prin care se vede spatele
        }
        // o piatră în fiecare vârf
        for k in 0..<varfuri { let i = k * pe, g = Curba.iesire((arata - Double(i)) / 7); guard g > 0.01 else { continue }; let (p, f) = loc(i, 1.02), fata = 0.5 + 0.5 * f, z = (0.45 + 0.55 * fata) * (1.7 - 0.7 * g) * (1 + 0.10 * sin(ceas * 3 + Double(k) * 1.7)), q = Float(g * (0.35 + 0.65 * fata)) * a
            pun(.lumina, haloMic, p.x, p.y, z * 0.95, (k % 2 == 0 ? F4(0.35, 0.78, 1, 1) : F4(0.62, 0.42, 1, 1)) * q); pun(.lumina, haloMic, p.x, p.y, z * 0.36, F4(q, q, q, 1)) }
    }
    private func segment(_ p: V2, _ q: V2, _ gros: Double, _ c: F4) { let d = q - p, m = (p + q) * 0.5; pun(.lumina, linie, m.x, m.y, gros, d.length / 31.8, rot: atan2(-d.x, d.y), c) }

    // MARK: Pip
    func animaPip(_ d: Double) {
        guard areExtra("companie") else { return }; let l = lupta, joaca = l.pip != nil && (fel == .lupta || fel == .demonstratie), p = joaca ? l.pip!.p : V2(150, Self.sus - 12)
        pipV.viraj.step(clamp((joaca ? l.pip!.v.x : 0) / 170, -1, 1), d); pipV.clipire -= d; if pipV.clipire < -0.14 { pipV.clipire = zar.range(1.4, 4.2) }; pipV.bucurie += d
        pipV.frica.step(joaca && (l.nava.viata <= 1 && l.faza == .lupta || l.boss?.pas == .intra) ? 1 : 0, d)
        // se uită la moneda lui, apoi la cel mai apropiat pericol, altfel la navă
        var t = V2(l.nava.x, Ecran.navaY + 10); if joaca { if l.pip!.tinta >= 0 { t = l.prada[l.pip!.tinta].p } else if let b = l.boss, b.pas != .mort { t = b.p } else { var best = 130.0; for e in l.inamici where e.expus { let q = (e.p - p).length; if q < best { best = q; t = e.p } } } } else { t = p + V2(cos(ceas * 0.7) * 40, 30 + 30 * sin(ceas * 0.43)) }
        let u = (t - p).unit; pipV.ochi = pipV.ochi + (u - pipV.ochi) * min(1, d * 9); pipV.x = p.x
    }
    /// Pip ca răsplată, în camera trofeelor: mai mare, privește în jur.
    func pipLaTrofeu(_ h: V2, _ a: Double) { let k = Int((2 + 1.6 * sin(ceas * 0.9)).rounded()), y = h.y + 2 * sin(ceas * 2.2), clip = (ceas / 2.7).truncatingRemainder(dividingBy: 1) < 0.04 ? 0.12 : 1; metal(.inamici, pipC[k], V2(h.x, y), 1.15, emisie: 1, lum: 1.15, alfa: min(1, a * 1.4)); let x = h.x + 6 * sin((-28 + 14 * Double(k)) * .pi / 180) + 2 * sin(ceas * 0.9); pun(.lumina, haloMic, x, y + 3.6, 0.32, 0.32 * clip, F4(0.55, 1, 0.8, 1)); pun(.lumina, haloMic, x, y + 3.6, 0.17, 0.17 * clip, gri(1)) }
    func deseneazaPip(_ kx: Double, _ ky: Double, _ s: Double = 1) {
        guard areExtra("companie"), vazuta > 0 || fel != .lupta else { return }; let l = lupta, joaca = l.pip != nil && (fel == .lupta || fel == .demonstratie), b = pipV.bucurie, sar = b < 0.9 ? sin(b / 0.9 * .pi) : 0
        var p = joaca ? l.pip!.p - l.pip!.v * (Lupta.dt * (1 - alfa)) : V2(150, Self.sus - 12 + 2.5 * sin(ceas * 1.7)); p.x += kx + pipV.frica.x * sin(ceas * 61) * 0.6; p.y += ky + sar * 7 - pipV.frica.x * 5
        if joaca { p.y += sosire < 1 ? -60 * (1 - Curba.lin(sosire)) : 330 * Curba.intrare(max(0, plecare - 0.2) / 0.75) }
        let rot = b < 0.9 ? Curba.lin(b / 0.9) * 2 * .pi : 0, z = 0.62 * s, w = clamp(pipV.viraj.x, -1, 1), k = Int(((w + 1) * 2).rounded()), c = cos(rot), si = sin(rot), jet = 0.24 + 0.05 * sin(ceas * 41)
        pun(.lumina, haloMic, p.x + 10 * si * z, p.y - 10 * c * z, jet * 1.1 * s, jet * 1.9 * s, F4(0.25, 1, 0.65, 1)); metal(.inamici, pipC[k], p, z, rot: rot, emisie: 1, lum: 1.12)
        // ochiul: o lumină care se mișcă sub sticlă; clipește, se mărește de bucurie, se strânge de frică
        let e = V2(sin((-28 + 14 * Double(k)) * .pi / 180) * 5.6, 2.8) + pipV.ochi * 1.5, o = V2(e.x * c - e.y * si, e.x * si + e.y * c) * z, inchis = pipV.clipire < 0 ? abs(pipV.clipire + 0.07) / 0.07 : 1, m = (0.20 + (b < 1.4 ? 0.06 : 0) - 0.07 * pipV.frica.x) * s
        pun(.lumina, haloMic, p.x + o.x, p.y + o.y, m, m * (0.15 + 0.85 * min(1, inchis)), rot: rot, F4(0.55, 1, 0.80, 1)); pun(.lumina, haloMic, p.x + o.x, p.y + o.y, m * 0.55, m * 0.55 * min(1, inchis), rot: rot, gri(1))
    }

    // MARK: Eclipsa Totală
    /// 0…1: cât este soarele negru pe cer.
    var intunecare: Double { let u = lupta.ultimata; guard lupta.fel == .totala else { return 0 }; return u.pas == .descarca ? Curba.iesire(u.t / 0.45) : u.pas == .stinge ? 1 - Curba.lin(u.t / UltimataActiva.stinge) : 0 }
    func soareleNegru(_ kx: Double, _ ky: Double) {
        let k = intunecare; guard k > 0.01 else { return }; let t = lupta.ultimata.t, c = Ult.soareNegruLa, p = V2(c.x + kx * 0.4, c.y + 34 * (1 - k) + ky * 0.4), puls = 1 + 0.035 * sin(ceas * 5.2), fin = lupta.ultimata.pas == .descarca ? Curba.intrare((t - 3.3) / 0.7) : 1
        pun(.lumina, halo, p.x, p.y, 1.5 * k, F4(0.32, 0.18, 0.75, 1) * Float(0.75 * k)); let z = 1.18 * (0.55 + 0.45 * k)
        pun(.lumina, cununa, p.x, p.y, z * puls, z * puls, rot: ceas * 0.16, gri(k)); pun(.lumina, cununa, p.x, p.y, z * 1.12 / puls, z * 1.12 / puls, rot: -ceas * 0.11 + 1, F4(0.75, 0.6, 1, 1) * Float(0.65 * k)); pun(.fx, soareNegru, p.x, p.y, z, gri(k))
        // „inelul cu diamant”: soarele iese din umbră chiar înainte de lovitura finală
        if fin > 0.01 { let q = p + V2(27, 27) * z * 0.86, a = lupta.ultimata.pas == .descarca ? fin : k; pun(.lumina, halo, q.x, q.y, 0.2 + 0.55 * a, gri(a)); pun(.lumina, linie, q.x, q.y, 0.7, 3.4 * a, rot: .pi / 4, gri(a)); pun(.lumina, linie, q.x, q.y, 0.7, 3.4 * a, rot: -.pi / 4, gri(a)) }
        // raze subțiri coboară peste cine este pe ecran
        var n = 0; for (i, e) in lupta.inamici.enumerated() where e.expus && n < 8 { n += 1; let d = e.p - c, L = d.length, a = Float(k * (0.30 + 0.20 * sin(ceas * 19 + Double(i) * 2.1))); if L > 40 { let u = d.unit, m = c + u * ((38 + L) / 2); pun(.lumina, linie, m.x + kx, m.y + ky, 0.55, (L - 38) / 32, rot: atan2(-u.x, u.y), F4(0.80, 0.62, 1, 1) * a) } }
    }

    // MARK: Fantoma și Infinitul
    /// Cât se vede corpul navei: Fantoma este mereu puțin transparentă, iar în clipa trecerii aproape dispare.
    var corpVazut: Double { guard lupta.corp == .fantoma else { return 1 }; if lupta.strabatuta { return 0.30 + 0.14 * sin(ceas * 24) }; return lupta.fantomaGata ? 0.74 + 0.07 * sin(ceas * 2.3) : 0.92 }
    /// Urmele lăsate de Fantomă și lumina din buclele Infinitului.
    func semneNava(_ p: V2, _ mn: Double) {
        let n = lupta.nava
        if lupta.strabatuta { let u = n.umbrita / 1.4; for k in 1...3 { let q = Double(k); pun(.lumina, holo, p.x - viteza * 0.03 * q + (k % 2 == 0 ? 9 : -9) * q * 0.5 * (1 - u), p.y - 3 * q, mn * (1 + 0.06 * q), F4(0.62, 0.42, 1, 1) * Float((1 - u) * 0.75 / q)) } }
        if lupta.corp == .infinitul { let f = n.flux, a = Float(0.16 + 0.84 * f) * (f >= 1 ? Float(0.85 + 0.15 * sin(ceas * 9)) : 1); for s in [-1.0, 1.0] { let w = ceas * (1.6 + 3 * f) * s; pun(.lumina, haloMic, p.x + s * 14 * mn, p.y - 4 * mn, (0.75 + 0.35 * f) * mn, F4(0.25, 0.80, 1, 1) * a); if f > 0.25 { pun(.lumina, haloMic, p.x + s * (14 + 8 * cos(w)) * mn, p.y + (-4 + 8 * sin(w)) * mn, 0.34 * mn, F4(1, 0.95, 0.8, 1) * a) } } }
    }
    /// Vopseaua Aurora: valurile de culoare curg de-a lungul navei. Faza merge cu felul vopselei, locul cadrului în pagină într-un singur număr.
    func aurora(_ i: Int) { let k = t.cadre[desene[i].cadru], h = t.pagini[k.pagina].h; desene[i].c1.w = 3 + Float((ceas / 7).truncatingRemainder(dividingBy: 1)); desene[i].c2.w = Float(min(255, Int((k.x + k.ax) / 8)) + 256 * min(255, Int((h - k.y - k.ay) / 8))) }

    // MARK: tema Hangarului
    /// Peisajul temei: gaura neagră din a treia zonă a Orizontului Negru.
    static let zonaTemei = 18
    /// „Event Horizon”: gaura neagră în depărtare, un infinit de lumină în spatele navei, praf de aur care urcă din podea.
    func temaHangarului(_ kx: Double, _ ky: Double) {
        guard areExtra("tema") else { return }; let c = V2(104 + kx * 0.6, Self.sus + 6 + ky * 0.6), n = 64, pas = 2 * Double.pi / Double(n)
        func loc(_ a: Double) -> V2 { let q = 1 + sin(a) * sin(a); return c + V2(88 * cos(a) / q, 104 * sin(a) * cos(a) / q) }
        pun(.lumina, halo, c.x, c.y, 1.7, 0.8, F4(0.55, 0.36, 0.12, 1) * 0.45)
        // panglica: segmente de lumină legate cap la cap; o undă albă aleargă pe ea fără oprire
        for i in 0..<n { let a = Double(i) * pas, p = loc(a - pas / 2), q = loc(a + pas / 2), d = q - p, m = (p + q) * 0.5, u = 0.5 + 0.5 * cos(a - ceas * 1.25), w = pow(u, 7), g = 0.5 + 0.5 * sin(a); let baza = F4(1, 0.74, 0.34, 1) * Float(g) + F4(0.34, 0.66, 1, 1) * Float(1 - g)
            pun(.lumina, linie, m.x, m.y, 0.8 + 0.5 * w, d.length / 31, rot: atan2(-d.x, d.y), baza * Float(0.42 + 0.58 * w)); if w > 0.3 { pun(.lumina, haloMic, m.x, m.y, 0.42 * w, F4(1, 0.95, 0.85, 1) * Float(w * 0.7)) } }
        for i in 0..<10 { let u = (ceas * 0.16 + Double(i) * 0.137).truncatingRemainder(dividingBy: 1), x = Double((i * 53) % 150) - 75 + 5 * sin(ceas + Double(i)); pun(.lumina, scanteie, c.x + x, 62 + 130 * u, 0.42, 0.30, F4(1, 0.82, 0.42, 1) * Float(Curba.varf(u, 0.3) * 0.8)) }
    }

    // MARK: camera trofeelor
    static let luminaTrofeu: [String: (SIMD3<Float>, Double)] = ["bronz": (SIMD3(1, 0.82, 0.55), 12), "argint": (SIMD3(0.75, 0.9, 1), 12), "aur": (SIMD3(1, 0.82, 0.55), 21), "safir": (SIMD3(0.50, 0.74, 1), 6), "rubin": (SIMD3(1, 0.56, 0.60), 8), "smarald": (SIMD3(0.55, 1, 0.78), 20), "ametist": (SIMD3(0.80, 0.60, 1), 16), "obsidian": (SIMD3(1, 0.78, 0.48), 16), "diamant": (SIMD3(0.42, 0.55, 0.62), 24), "coroana": (SIMD3(1, 0.88, 0.60), 21)]
    /// Răsplata, arătată ca hologramă lângă trofeu. `false`: hologramele vechi, pe nava jucătorului.
    func hologramaRasplatii(_ id: String, _ h: V2, _ pal: Float) -> Bool {
        let z = 0.62, a = Double(pal)
        switch id {
        case "safir":
            let u = (ceas / 1.9).truncatingRemainder(dividingBy: 1); if u < 0.55 { let k = Curba.iesire(u / 0.3); metal(.inamici, inghetat[0], h, 0.35 + 0.55 * k, rot: ceas * 0.4, emisie: 0.8, lum: 1.2, alfa: a) } else { let q = (u - 0.55) / 0.45; for k in 0..<6 { let g = Double(k) * 1.047 + ceas * 0.1; metal(.inamici, aschieC[k], h + V2(cos(g), sin(g)) * (5 + 26 * Curba.iesire(q)), 1, rot: g + q * 4, emisie: 0.8, lum: 1.2, alfa: a * (1 - q)) }; pun(.lumina, undaMica, h.x, h.y, 0.3 + 1.1 * Curba.iesire(q), F4(0.6, 0.88, 1, 1) * (pal * Float(1 - q))) }
        case "rubin":
            pun(.lumina, holo, h.x, h.y - 16, z, Self.f4(Self.albastru) * pal); let u = (ceas / 1.5).truncatingRemainder(dividingBy: 1), w = 2 * Double.pi * u, p = h + V2(19 * sin(w), -6 + 40 * sin(.pi * u)); pun(.lumina, haloMic, p.x, p.y, 1, F4(0.3, 0.45, 1, 1) * (pal * 0.8)); pun(.fx, coasa, p.x, p.y, 0.42, 0.42, rot: -w * 2, F4(pal, pal, pal, pal))
        case "smarald": pun(.lumina, haloMic, h.x, h.y, 1.6, F4(0.2, 0.9, 0.6, 1) * (pal * 0.4))
        case "ametist": let f = 0.65 + 0.35 * sin(ceas * 1.9); for k in 0..<3 { let q = Double(k); pun(.lumina, holoT[12], h.x + (q - 1) * 5 * (1 - f), h.y, z * 1.12, F4(0.72, 0.48, 1, 1) * (pal * Float(k == 1 ? 0.95 : 0.45 * (1 - f)))) }
        case "obsidian": pun(.lumina, cununa, h.x, h.y, 0.44, 0.44, rot: ceas * 0.2, F4(pal, pal, pal, 1)); pun(.lumina, cununa, h.x, h.y, 0.48, 0.48, rot: -ceas * 0.15, F4(0.7, 0.55, 1, 1) * (pal * 0.6)); pun(.fx, soareNegru, h.x, h.y, 0.44, F4(pal, pal, pal, pal))
        case "diamant": for k in 0..<3 { let u = Float(0.5 + 0.5 * sin(ceas * 1.3 + Double(k) * 1.9)); pun(.lumina, holo, h.x, h.y, z * (1 + 0.02 * Double(k)), (F4(0.12, 1, 0.55, 1) * u + F4(0.65, 0.35, 1, 1) * (1 - u)) * (pal * 0.6)) }
        case "coroana": pun(.lumina, holoT[13], h.x, h.y, z * 1.15, F4(1, 0.88, 0.58, 1) * pal); pun(.lumina, holoT[13], h.x, h.y, z * 1.19, F4(0.4, 0.8, 1, 1) * (pal * 0.4))
        default: return false
        }
        return true
    }
}
extension Ult { static let soareNegruLa = Lupta.soareNegru }
