import Foundation
import StelarCore

extension Regie {
    @inline(__always) func pun(_ m: Mat, _ c: Int, _ x: Double, _ y: Double, _ s: Double, _ sy: Double, rot: Double = 0, _ q: F4) { guard q.w > 0.004 else { return }; var d = Desen(); d.mat = m; d.cadru = c; d.x = x; d.y = y; d.sx = s; d.sy = sy; d.rot = rot; d.c = q; desene.append(d) }
    @inline(__always) func pun(_ m: Mat, _ c: Int, _ x: Double, _ y: Double, _ s: Double, _ q: F4) { pun(m, c, x, y, s, s, rot: 0, q) }
    func gri(_ a: Double) -> F4 { let f = Float(a); return F4(f, f, f, f) }
    /// Sprite de metal: primește cele mai puternice două lumini din jur.
    private func metal(_ m: Mat, _ c: Int, _ p: V2, _ s: Double = 1, rot: Double = 0, albire: Double = 0, emisie: Double = 1, luciu: V2 = .zero, lum: Double = 1, alfa: Double = 1, dy: Double = 0) {
        let k = t.cadre[c], pg = t.pagini[k.pagina], co = cos(rot), si = sin(rot); var d = Desen(); d.mat = m; d.cadru = c; d.x = p.x; d.y = p.y + dy; d.sx = s; d.sy = s; d.rot = rot
        d.p = F4(Float(co), Float(si), Float(albire), Float(emisie)); d.q = F4(Float(luciu.x), Float(luciu.y), Float(lum), Float(alfa))
        // locul luminii în coordonatele paginii, ca shaderul să nu aibă nevoie de poziția nodului
        func loc(_ l: Lumina) -> (F4, F4) { let r = l.p - V2(p.x, p.y + dy), x = (r.x * co + r.y * si) / s, y = (-r.x * si + r.y * co) / s; return (F4(Float((k.x + k.ax + x * 2) / pg.w), Float(1 - (k.y + k.ay - y * 2) / pg.h), 16, Float(5 * s * s / (l.raza * l.raza))), F4(l.c.x, l.c.y, l.c.z, 0) * Float(l.i)) }
        let (a, b) = lumini.alege(p); if a >= 0 { (d.l1, d.c1) = loc(lumini.l[a]) }; if b >= 0, calitate < 4 { (d.l2, d.c2) = loc(lumini.l[b]) }
        desene.append(d)
    }
    private func px(_ v: Double) -> Double { (v * 2).rounded() / 2 }
    private func numar(_ n: Int, _ x: Double, _ y: Double, _ s: Double, _ q: F4, dreapta: Bool = true) {
        var v = max(0, n), w = 0.0, k = 1; while v >= 10 { v /= 10; k *= 10 }; v = max(0, n); var kk = k, u = v; while kk > 0 { w += (t.cadre[cifre[(u / kk) % 10]].w / 2 - 0.4) * s; kk /= 10 }; u = v
        var q0 = dreapta ? x - w : x; while k > 0 { let c = cifre[(u / k) % 10], l = (t.cadre[c].w / 2 - 0.4) * s; pun(.fx, c, q0 + l / 2, y, s, q); q0 += l; k /= 10 }
    }

    func deseneaza() {
        desene.removeAll(keepingCapacity: true); let l = lupta, kx = px(cx.x), ky = px(cy.x), n = l.nava, ult = l.ultimata
        // ---- starea navei
        let y0 = vitrina ? Self.sus - (Self.sus + 60) * (1 - Curba.lin(sosire)) : Ecran.navaY + sosireDe * (1 - Curba.lin(sosire)) + 235 * Curba.intrare(max(0, plecare - 0.12) / 0.75), plut = sin(ceas * 1.75) * 0.8 * (1 - deschis.x), mn = marime, nx = px(n.x) + kx, ny = px(y0 + plut + jos.x * mn) + ky
        let b = Int((clamp(viraj.x, -1, 1) * 10).rounded()) + 10, o = Int((clamp(deschis.x, 0, 1) * 6).rounded()), idx = o * Self.viraje + b, an = t.ancore[idx], np = V2(nx, ny)
        // ---- luminile cadrului
        lumini.reset()
        for a in aprinse where a.viu { lumini.pune(a.p + V2(kx, ky), a.c, a.raza, a.i * Curba.stingere(a.t / a.dur)) }
        let rec = min(n.recul.0, n.recul.1), foc = Curba.stingere(rec / 0.09)
        if foc > 0.02, vazuta > 0 { let k = n.recul.0 < n.recul.1 ? 0 : 1; lumini.pune(V2(nx + an.tun[k][0] / 2 * mn, ny + (an.tun[k][1] / 2 + 7) * mn), Self.lumina(l.arma), 15 * mn, foc * 1.7) }
        let g = grosime.x; if g > 0.05 { lumini.pune(V2(nx, ny + 34 * mn), Self.albastru, 40 * mn, g * (2.3 + 0.35 * sin(ceas * 31))); lumini.pune(V2(nx, 185), Self.albastru, 70, g * 1.9) }
        if l.laser.activ, l.laser.tinta >= 0 { lumini.pune(V2(nx, l.laser.y - 5), SIMD3(0.3, 1, 0.8), 34, 1.2 + 1.6 * l.laser.caldura) }
        for s in l.trageri where s.viu && (l.arma == .plasma || l.arma == .gravitatie) { lumini.pune(s.p, Self.lumina(l.arma), 26, 1.6) }
        if gauraArata.x > 0.05 { lumini.pune(ult.tinta + V2(kx, ky), Self.violet, 95, gauraArata.x * 2.2) }
        for c in l.coloane where c.activa { lumini.pune(V2(c.x, clamp(ny + 14, 36, 180)), Self.roz, 45, 2.2) }
        if let q = l.boss, q.pas != .mort { lumini.pune(q.p + V2(0, -30), Self.roz, 50, bossFoc.x * 1.6) }

        // ---- decor îndepărtat
        if calitate < 3 {
            let nr = Double(l.nivel.nr), ys = 330 - l.timp * 11 - (nr.truncatingRemainder(dividingBy: 2) == 0 ? 60 : 0), yt = 420 - l.timp * 15 + nr * 12, um = lum.x * 0.62
            if ys > -90 { metal(.inamici, statie, V2(52 + nr * 6 + kx * 0.4, ys + ky * 0.4), rot: 0.42 - l.timp * 0.004, emisie: 0.9 * lum.x, lum: um) }
            if yt > -40, yt < 300 { metal(.inamici, satelit, V2(150 - nr * 5 + kx * 0.4, yt + ky * 0.4), rot: -0.5 + l.timp * 0.02, emisie: 0.6, lum: um) }
        }
        for (p, k) in praf { pun(.lumina, prafC, p.x + kx * 0.7, p.y, 1, 0.55 + 0.7 * k, gri((0.10 + 0.20 * k) * lum.x)) }
        efecte(.jos, kx, ky, nx, ny)
        // ---- pradă
        for (i, p) in l.prada.enumerated() where p.viu {
            let pop = Curba.iesire(p.varsta / 0.22), x = p.p.x + kx - p.v.x * Lupta.dt * (1 - alfa), y = p.p.y + ky - p.v.y * Lupta.dt * (1 - alfa)
            if let q = p.bonus { let r = 1 + 0.05 * sin(ceas * 5); pun(.lumina, haloMic, x, y, 1.5 * r, [F4(1, 0.86, 0.3, 1), F4(0.35, 1, 0.68, 1), F4(0.35, 0.7, 1, 1), F4(0.85, 0.55, 1, 1)][q.rawValue] * 0.55); metal(.inamici, bonus[q.rawValue], V2(x, y), 0.4 + 0.6 * pop, emisie: 1.1, lum: 1.15) }
            else { metal(.inamici, moneda[Int(p.varsta * 15 + Double(i) * 3) % moneda.count], V2(x, y), 0.4 + 0.6 * pop, luciu: V2(sin(p.varsta * 7) * 0.12, 0), lum: 1.35) }
        }
        inamici(kx, ky); sef(kx, ky)
        efecte(.mijloc, kx, ky, nx, ny)
        // ---- tirul navei
        tirul(kx, ky, nx, ny)
        // ---- rază și singularitate
        if g > 0.01 { var d = Desen(); d.mat = .raza; let jos = ny + (an.bot[1] / 2 - 3) * mn, h = 262 - jos; d.x = nx; d.y = jos + h / 2; d.sx = 88; d.sy = h; d.p = F4(Float(g * (1 + 0.05 * sin(ceas * 26))), Float(ceas), Float(0.35 + 0.75 * g), 1); d.q = F4(0.16, 0.62, 1, Float(min(1, g * 2))); desene.append(d); pun(.lumina, halo, nx, jos + 4, 0.44 * g, F4(0.45, 0.85, 1, 1) * Float(0.9 * g)) }
        if gauraArata.x > 0.01 { var d = Desen(); d.mat = .gaura; let r = 78.0; let fin = clamp((ult.t - 1.5) / 0.25, 0, 1); d.x = ult.tinta.x + kx; d.y = ult.tinta.y + ky; d.sx = r * 2; d.sy = r * 2; d.p = F4(Float(gauraArata.x * (1 - 0.72 * Curba.intrare(ult.pas == .descarca ? fin : 1))), Float(ceas * 1.35), Float(1 + 0.8 * fin), 0); d.q = F4(0.42, 0.40, 1, 1); desene.append(d) }
        else if ult.pas == .descarca, l.ult.id == "singularitate" { let k = Curba.lin(ult.t / 0.24), p = V2(mix(n.x, ult.tinta.x, k), mix(ny + 34 * mn, ult.tinta.y, k)); pun(.lumina, haloMic, p.x, p.y, 0.9 + 0.5 * k, F4(0.75, 0.75, 1, 1)); pun(.lumina, halo, p.x, p.y, 0.4, Self.f4(Self.violet)) }
        if vazuta > 0 { nava(np, an, idx, foc) }
        efecte(.sus, kx, ky, nx, ny)
        // ---- pericole: mereu deasupra exploziilor
        coloane(kx, ky)
        for q in l.gloante where q.viu { let p = q.p - q.v * (Lupta.dt * (1 - alfa)), s = Curba.iesire(q.varsta / 0.12), r = q.greu ? 1.35 : 1; pun(.lumina, glontH, p.x + kx, p.y + ky, 0.78 * r * s, gri(0.75 + 0.15 * sin(ceas * 16 + p.x))) }
        for q in l.gloante where q.viu { let p = q.p - q.v * (Lupta.dt * (1 - alfa)), s = 0.5 + 0.5 * Curba.iesire(q.varsta / 0.10); pun(.fx, q.greu ? glontG : glont, p.x + kx, p.y + ky, s, gri(1)) }
        if fel == .lupta { hud() }
    }

    private func efecte(_ s: Efect.Strat, _ kx: Double, _ ky: Double, _ nx: Double, _ ny: Double) {
        // pe rând: resturi, foc, lumini; altfel fiecare schimb de material ar fi încă o desenare
        for grup in 0..<3 { for e in fx where e.viu && e.strat == s && (e.mat == .inamici ? 0 : e.mat == .fx || e.stins ? 1 : 2) == grup {
            let u = e.t / e.dur, k = Curba.iesire(u), sc = mix(e.s0, e.s1, k) * (e.laTras ? marime : 1); var p = e.p
            if e.laTras { if e.cadru == scanteie { p = e.p + (e.tras - e.p) * Curba.intrare(u) * 0.95 }; p = p * marime + V2(nx, ny) } else { p = p + V2(kx, ky) }
            if e.stins { pun(.fx, e.cadru, p.x, p.y, sc, sc, rot: e.rot, e.c * Float(e.alfa * Curba.varf(u, 0.25))) }
            else if e.mat == .fx { pun(.fx, e.cadru + min(e.cate - 1, Int(u * Double(e.cate))), p.x, p.y, sc, sc, rot: e.rot, e.c) }
            else if e.mat == .inamici { metal(.inamici, e.cadru, p, sc, rot: e.rot, emisie: 1, lum: 1, alfa: 1 - Curba.lin((u - 0.6) / 0.4)) }
            else { let a = e.varf > 0 ? Curba.varf(u, e.varf) : Curba.stingere(u); pun(.lumina, e.cadru, p.x, p.y, sc * e.sx, sc * e.sy, rot: e.rot, e.c * Float(a * e.alfa)) }
        } }
    }

    private func nava(_ p: V2, _ an: Tabel.Ancore, _ idx: Int, _ foc: Double) {
        let l = lupta, n = l.nava, mn = marime, ac = acceleratie.x * mn, slab = n.viata <= 1 && l.faza == .lupta
        func a(_ v: [Double]) -> V2 { V2(p.x + v[0] / 2 * mn, p.y + v[1] / 2 * mn) }
        // coada de lumină urmează drumul real al navei, deci se curbează singură
        for m in an.motor { let w = m[0] / 2 * mn
            for k in 1..<8 { let i = k * 2 - 1, i1 = min(urma.count - 1, i + 2), u = Double(k) / 8, y = p.y + (m[1] / 2 - 8) * mn - Double(k) * 7.5 * ac, x = urma[i] + (p.x - n.x) + w * (1 - 0.25 * u), dx = urma[i1] - urma[i]; if y > -20 { pun(.lumina, dara, x, y, (0.55 - 0.32 * u) * mn, 1.05 * mn, rot: clamp(atan2(dx, 15), -1.1, 1.1), F4(0.10, 0.42, 1, 1) * Float(0.62 * (1 - u) * (1 - u) * min(1, ac / mn))) } }
        }
        let incl = clamp(-viteza / 900, -0.38, 0.38), palp = slab ? (sin(ceas * 37) * sin(ceas * 13) > 0.35 ? 0.45 : 1) : 1
        for (k, m) in an.motor.enumerated() { let q = a(m), c = flacara[(Int(ceas * 30) + k * 4) % flacara.count], h = t.cadre[c].h / 4, s = ac * (0.80 + 0.06 * sin(ceas * 9 + Double(k) * 2)) * palp; let r = -incl; pun(.lumina, c, q.x + sin(r) * h * s, q.y + 3 * mn - cos(r) * h * s, 0.82 * mn + 0.10 * ac, s, rot: r, gri(1)); pun(.lumina, haloMic, q.x, q.y, 0.72 * palp * mn, F4(0.35, 0.75, 1, 1) * 0.62) }
        let r0 = Curba.stingere(n.recul.0 / 0.12), r1 = Curba.stingere(n.recul.1 / 0.12), luciu = V2((n.x - 104) * 0.0011 + viraj.x * 0.05, sin(ceas * 0.6) * 0.02)
        let clip = n.invulnerabil > 0 && l.faza == .lupta && !n.scut ? 0.74 + 0.26 * sin(ceas * 26) : 1, em = (0.86 + 0.16 * sin(ceas * 2.6) + deschis.x * 0.9) * palp
        // țevile se retrag sub carenă: câte una, în ritmul tragerii
        metal(.nava, tun[0][idx], p, mn, luciu: luciu, alfa: clip, dy: -3.4 * r0 * mn); metal(.nava, tun[1][idx], p, mn, luciu: luciu, alfa: clip, dy: -3.4 * r1 * mn)
        metal(.nava, slab ? ranit[idx] : corp[idx], p, mn, albire: albire * 0.8, emisie: em, luciu: luciu, lum: 1, alfa: clip)
        if deschis.x > 0.04 { let m = a(an.miez); pun(.lumina, haloMic, m.x, m.y, (0.9 + 0.5 * deschis.x) * mn, (1.3 + 0.7 * deschis.x) * mn, F4(0.4, 0.85, 1, 1) * Float(0.75 * deschis.x)) }
        if foc > 0.02 { let k = n.recul.0 < n.recul.1 ? 0 : 1; let q = a(an.tun[k]), c = gura[(l.tick / 7 + k) % gura.count], h = t.cadre[c].h / 4 * mn; pun(.lumina, c, q.x, q.y + h * 0.82 - 1, (0.70 + 0.2 * foc) * mn, (0.62 + 0.38 * foc) * mn, gri(foc)); pun(.lumina, haloMic, q.x, q.y + 1, 0.55 * mn, F4(0.3, 0.75, 1, 1) * Float(foc * 0.75)); if l.bonusuri[1] > 0 { let q2 = a(an.tun[1 - k]); pun(.lumina, c, q2.x, q2.y + h * 0.82 - 1, 0.8 * mn, 0.8 * mn, gri(foc)) } }
        for (k, v) in an.varf.enumerated() { let q = a(v), f = razantLa < 0.2 ? Curba.stingere(razantLa / 0.2) : 0; _ = k; if f > 0.02 { pun(.lumina, haloMic, q.x, q.y, (0.35 + 0.3 * f) * mn, F4(0.8, 1, 1, 1) * Float(f * 0.4)) } }
        if slab { let q = a(an.miez); let f = max(0, sin(ceas * 7.3) * sin(ceas * 3.1)); pun(.lumina, haloMic, q.x + 6 * mn, q.y - 4 * mn, 0.45 * mn, F4(1, 0.5, 0.2, 1) * Float(0.7 * f)) }
        // scutul
        let vs = scutLovit / 0.55; if scutArata.x > 0.02 || vs < 1 { var d = Desen(); d.mat = .scut; d.x = p.x; d.y = p.y - 2 * mn; d.sx = 76 * mn; d.sy = 80 * mn; d.p = F4(Float(scutDir.x), Float(scutDir.y), Float(min(1, vs)), Float(scutArata.x * (0.62 + 0.10 * sin(ceas * 2.2)))); d.q = n.scut || vs >= 1 ? F4(0.28, 0.72, 1, 1) : F4(0.40, 0.75, 1, 1); d.q.w = Float(max(scutArata.x, vs < 1 ? 1 : 0)); desene.append(d) }
        // arcul ultimatei
        if inelArata.x > 0.02 { var d = Desen(); d.mat = .inel; d.x = p.x; d.y = p.y - 1; d.sx = 45; d.sy = 45; let gata = l.ultimataGata, nu = inelNu < 0.3 ? Curba.varf(inelNu / 0.3) : 0; let f = l.ult.folosiri, plin = f != nil ? (Double(l.ultimata.folosiri) / Double(f!)) : (l.ultimata.activa ? 0 : l.ultimata.incarcare)
            d.p = F4(Float(plin), Float((gata ? 0.72 + 0.28 * sin(ceas * 4.2) : 0.1) + Curba.stingere(inelClipa / 0.35)), Float(f ?? 0), Float(Curba.stingere(inelClipa / 0.25) * 0.7)); let w = Float(inelArata.x * (l.ultimata.activa ? 0.55 : 1)); d.q = nu > 0 ? F4(1, 0.35 + 0.3 * Float(1 - nu), 0.3, w) : gata ? F4(0.45, 0.95, 1, w) : F4(0.30, 0.62, 0.95, w * 0.9); desene.append(d) }
    }

    private func inamici(_ kx: Double, _ ky: Double) {
        let l = lupta; func poz(_ e: Inamic) -> V2 { let sare = abs(e.p.y - e.pp.y) > 30, a = sare ? 1 : alfa; return V2(px(mix(e.pp.x, e.p.x, a)) + kx, px(mix(e.pp.y, e.p.y, a)) + ky) }
        for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 {
            let p = poz(e), f = l.cat.inamici[e.tip].fel, r = chip[i].rot.x, si = sin(r), co = cos(r), sc = Ecran.scaraInamic, up = (f == "kamikaze" ? 13.0 : 9.0) * sc, far = (e.stare == .atac ? 2.2 : 1.0) * sc; let q = V2(p.x - si * up, p.y + co * up)
            pun(.lumina, dara, q.x - si * 5 * far, q.y + co * 5 * far, 0.42 * sc, 0.9 * far, rot: r, F4(1, 0.22, 0.42, 1) * Float(0.6 + 0.2 * sin(ceas * 14 + Double(i))))
        }
        for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 {
            let p = poz(e), d = l.cat.inamici[e.tip], c = chip[i], sir = d.id == "roi" ? roi : d.id == "tunar" ? tunar : d.id == "kamikaze" ? kami : scutier, m = sir.count - 1, k = Int(((clamp(c.bank.x, -1, 1) * 0.5 + 0.5) * Double(m)).rounded())
            metal(.inamici, sir[k], p, Ecran.scaraInamic, rot: c.rot.x, albire: 0.62 * Curba.stingere(e.lovit / 0.11), emisie: 0.9 + 0.12 * sin(ceas * 3 + e.faza) + 0.9 * c.foc.x, luciu: V2((p.x - 104) * 0.0012, 0))
        }
        // gerul lui Timp Rece se așază pe fiecare inamic
        if ger.x > 0.02 { for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 { let p = poz(e); pun(.lumina, haloMic, p.x, p.y, 0.92 + 0.06 * sin(ceas * 5 + Double(i)), F4(0.35, 0.75, 1, 1) * Float(0.62 * ger.x)) } }
        for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 {
            let p = poz(e), c = chip[i], f = l.cat.inamici[e.tip].fel
            if e.scut > 0 { var d = Desen(); d.mat = .scut; d.x = p.x; d.y = p.y - 1; d.sx = 48 * Ecran.scaraInamic; d.sy = 44 * Ecran.scaraInamic; d.p = F4(0, -0.6, Float(min(1, e.scutLovit / 0.4)), 0.72); d.q = F4(1, 0.22, 0.42, Float(0.55 + 0.45 * e.scut / e.scutMax)); desene.append(d) }
            if e.stare == .tinteste, f != "kamikaze" { let u = Curba.lin(e.t / 0.65), g = V2(p.x, p.y - (f == "scut" ? 9 : 11) * Ecran.scaraInamic); pun(.lumina, glontH, g.x, g.y, 0.25 + 0.6 * u, gri(0.4 + 0.6 * u)); pun(.lumina, haloMic, g.x, g.y, 0.10 + 0.24 * u, gri(u)) }
            if f == "kamikaze", e.stare == .tinteste { let u = e.t / 0.7; pun(.lumina, linie, p.x, (p.y - 16) / 2, 0.30 + 0.35 * u, (p.y - 16) / 32, F4(1, 0.30, 0.22, 1) * Float((0.18 + 0.5 * Curba.lin(u)) * (u > 0.72 ? 0.75 + 0.25 * sin(e.t * 60) : 1))) }
            _ = c
        }
    }

    private func coloane(_ kx: Double, _ ky: Double) {
        for c in lupta.coloane where c.viu {
            let u = c.t / c.anunt, sus = 152.0, bp = lupta.boss.map { $0.pozBrat(c.brat) + V2(0, -15) } ?? V2(c.x, 240)
            if u < 1 {
                // anunț: nod de energie, legătura cu brațul și culoarul care se umple
                let k = Curba.lin(u), d = V2(c.x, sus) - bp; pun(.lumina, linie, (bp.x + c.x) / 2 + kx, (bp.y + sus) / 2 + ky, 0.28, d.length / 32, rot: atan2(-d.x, d.y), F4(1, 0.35, 0.5, 1) * Float(0.5 * k))
                for s in [-1.0, 1.0] { pun(.lumina, linie, c.x + s * c.latime / 2 * (1.5 - 0.5 * k) + kx, sus / 2, 0.22, sus / 32, F4(1, 0.30, 0.36, 1) * Float(0.25 + 0.45 * k)) }
                pun(.lumina, linie, c.x + kx, sus / 2, 1.5 * k, sus / 32, F4(1, 0.16, 0.26, 1) * Float(0.30 * k)); pun(.lumina, halo, c.x + kx, sus + ky, 0.16 + 0.26 * k, F4(1, 0.35, 0.5, 1)); pun(.lumina, haloMic, c.x + kx, sus + ky, 0.2 + 0.35 * k, gri(k))
            } else {
                let v = c.t - c.anunt, g = Curba.iesire(v / 0.07) * (1 - Curba.lin((v - c.tine) / 0.22)); guard g > 0.01 else { continue }
                var d = Desen(); d.mat = .raza; d.x = c.x + kx; d.y = sus / 2 - 4; d.sx = 78; d.sy = -(sus + 8); d.p = F4(Float(g * 0.92), Float(ceas), Float(0.4 + 0.7 * g), 1); d.q = F4(1, 0.16, 0.30, 1); desene.append(d); pun(.lumina, halo, c.x + kx, sus + ky, 0.6 * g, F4(1, 0.4, 0.5, 1)); pun(.lumina, halo, c.x + kx, 4, 0.5 * g, F4(1, 0.35, 0.4, 1) * 0.6)
            }
        }
    }

    private func sef(_ kx: Double, _ ky: Double) {
        guard let b = lupta.boss, !(b.pas == .mort && moarteTic == 99) else { return }
        let p = V2(px(mix(b.pp.x, b.p.x, alfa)) + kx, px(mix(b.pp.y, b.p.y, alfa)) + ky), trage = b.pas == .mort ? moartea / 1.04 : 0, vx = (b.p.x - b.pp.x) * 60, rot = clamp(-vx * 0.0022, -0.1, 0.1) + (b.pas == .mort ? 0.16 * Curba.intrare(trage) : 0)
        let intra = b.pas == .intra ? Curba.lin((b.t - 0.7) / 0.7) : 1.0, furie = b.faza == 1 ? 0.35 : 0
        for i in 0..<2 {
            let q = V2((i == 0 ? -1 : 1) * Boss.brat.x, Boss.brat.y), r = V2(q.x * cos(rot) - q.y * sin(rot), q.x * sin(rot) + q.y * cos(rot)) + p
            if b.brate[i] > 0 { let inc = lupta.coloane.contains { $0.viu && $0.brat == i && $0.t < $0.anunt } ? 0.9 : 0; metal(.inamici, brat[i], V2(r.x, r.y + 5), rot: rot, albire: 0.22 * Curba.stingere(b.bratLovit[i] / 0.10), emisie: (0.85 + inc) * intra, luciu: V2(p.x * 0.001 - 0.1, 0)); if inc > 0 { pun(.lumina, haloMic, r.x, r.y - 15, 0.8, Self.f4(Self.roz)) } }
            else { metal(.inamici, ciot[i], V2(r.x, r.y + 9.4), rot: rot, emisie: 0.6 + 0.4 * sin(ceas * 11 + Double(i) * 2)) }
        }
        let foc = max(bossFoc.x, trage), k = Int((clamp(foc, 0, 1) * Double(straja.count - 1)).rounded())
        pun(.lumina, halo, p.x, p.y, 0.72 + 0.35 * foc, F4(1, 0.16, 0.34, 1) * Float((0.34 + 0.5 * foc + furie * 0.4) * intra))
        metal(.inamici, straja[k], V2(p.x, p.y + 2), rot: rot, albire: 0.13 * Curba.stingere(b.lovit / 0.09) + 0.5 * Curba.intrare(trage), emisie: (0.85 + furie + 0.5 * foc + 0.08 * sin(ceas * 4)) * intra, luciu: V2(p.x * 0.001 - 0.1, 0))
        if foc > 0.05 { pun(.lumina, haloMic, p.x, p.y + 1, 0.5 + 0.55 * foc, F4(1, 0.45, 0.5, 1) * Float(0.55 * foc)) }
        // perdeaua: punctele se aprind unde vor cădea proiectilele; golul rămâne întunecat
        if b.atac == "perdea", b.salva < 2 { let start = b.salva == 0 ? 0.0 : 1.35, u = (b.tAtac - start) / 0.9; if u > 0, u < 1, b.salva == 0 || b.tAtac > 1.35 { var x = 9.0; let gol = b.salva == 0 ? b.gol : clamp(b.gol + (b.gol > Ecran.w / 2 ? -1 : 1) * 58, 34, Ecran.w - 34); while x < Ecran.w { if abs(x - gol) > 27 { pun(.lumina, glontH, x + kx, 158 + sin(x * 0.05) * 5 + ky, 0.15 + 0.45 * Curba.lin(u), gri(0.35 + 0.6 * u)) }; x += 19 } } }
    }

    private func hud() {
        let l = lupta, a = Curba.lin(sosire * 1.4 - 0.4) * (1 - Curba.lin(plecare / 0.4)); guard a > 0.01 else { return }
        // tot ce este de citit stă sus, sub pauză și sub ceas; jos rămâne doar nava
        for i in 0..<l.nava.viataMax { let plin = i < l.nava.viata; pun(.fx, plin ? viata : viataGol, 15 + Double(i) * 10.5, 206, 0.84, gri((plin ? 0.95 : 0.6) * a)) }
        let p = 1 + 0.16 * Curba.stingere(baniPuls / 0.18); pun(.fx, ban, 193, 205, p * 0.86, gri(a)); numar(Int(baniAr.x.rounded()), 186.5, 205, 0.84, gri(0.95 * a))
        if serieAr.x > 0.02, l.boss == nil { let m = Int(l.multiplicator * 10), s = 0.86 + 0.10 * clamp(serieAr.x, 0, 1.3), q = F4(1, 0.86, 0.45, 1) * Float(a * min(1, serieAr.x)); let w = (t.cadre[cifre[0]].w / 2 - 0.4) * s; numar(m % 10, 109 + w, 228, s, q); pun(.fx, cV, 107.2, 228, s, q); numar(m / 10, 105.4, 228, s, q); pun(.fx, cX, 101 - w, 228, s * 0.9, q) }
        pun(.fx, pauza, 23, 228, 0.9, gri(0.75 * a))
        if barAr.x > 0.02 { let w = 110.0 * barV.x, y = 231 + 14 * (1 - barAr.x); pun(.fx, bara, 96, y, 1, gri(barAr.x)); if w > 0.5 { pun(.fx, baraPlin, 96 - 55 + w / 2, y, w / 4, 1.12, gri(barAr.x)) } }
        for i in 0..<4 where l.bonusuri[i] > 0 { let u = min(1, l.bonusuri[i] / 0.4), k = l.bonusuri[..<i].filter { $0 > 0 }.count; metal(.inamici, bonus[i], V2(16, 62 + Double(k) * 17), 0.52 * Curba.iesire(u), emisie: l.bonusuri[i] < 1.5 ? 0.6 + 0.5 * sin(ceas * 14) : 1.1, lum: 1.2, alfa: a) }
    }
}
