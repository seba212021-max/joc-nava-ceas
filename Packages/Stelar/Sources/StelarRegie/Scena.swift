import Foundation
import StelarCore

extension Regie {
    @inline(__always) func pun(_ m: Mat, _ c: Int, _ x: Double, _ y: Double, _ s: Double, _ sy: Double, rot: Double = 0, _ q: F4) { guard q.w > 0.004 else { return }; var d = Desen(); d.mat = m; d.cadru = c; d.x = x; d.y = y; d.sx = s; d.sy = sy; d.rot = rot; d.c = q; desene.append(d) }
    @inline(__always) func pun(_ m: Mat, _ c: Int, _ x: Double, _ y: Double, _ s: Double, _ q: F4) { pun(m, c, x, y, s, s, rot: 0, q) }
    func gri(_ a: Double) -> F4 { let f = Float(a); return F4(f, f, f, f) }
    /// Sprite de metal: primește cele mai puternice două lumini din jur.
    func metal(_ m: Mat, _ c: Int, _ p: V2, _ s: Double = 1, rot: Double = 0, albire: Double = 0, emisie: Double = 1, luciu: V2 = .zero, lum: Double = 1, alfa: Double = 1, dy: Double = 0) {
        let k = m == .sef ? sef!.cadre[c] : t.cadre[c], pw = m == .sef ? sef!.w : t.pagini[k.pagina].w, ph = m == .sef ? sef!.h : t.pagini[k.pagina].h, co = cos(rot), si = sin(rot); var d = Desen(); d.mat = m; d.cadru = c; d.x = p.x; d.y = p.y + dy; d.sx = s; d.sy = s; d.rot = rot
        d.p = F4(Float(co), Float(si), Float(albire), Float(emisie)); d.q = F4(Float(luciu.x), Float(luciu.y), Float(lum), Float(alfa))
        // locul luminii în coordonatele paginii, ca shaderul să nu aibă nevoie de poziția nodului
        func loc(_ l: Lumina) -> (F4, F4) { let r = l.p - V2(p.x, p.y + dy), x = (r.x * co + r.y * si) / s, y = (-r.x * si + r.y * co) / s; return (F4(Float((k.x + k.ax + x * 2) / pw), Float(1 - (k.y + k.ay - y * 2) / ph), 16, Float(5 * s * s / (l.raza * l.raza))), F4(l.c.x, l.c.y, l.c.z, 0) * Float(l.i)) }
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
        let y0 = vitrina ? Self.sus - (Self.sus + 60) * (1 - Curba.lin(sosire)) : Ecran.navaY + sosireDe * (1 - Curba.lin(sosire)) + 330 * Curba.intrare(max(0, plecare - 0.12) / 0.75), plut = sin(ceas * 1.75) * 0.8 * (1 - deschis.x), mn = marime, nx = px(n.x) + kx, coboara = fel == .hangar ? 64 * (1 - Curba.iesire(cumparat / 0.6)) : 0, ny = px(y0 + coboara + plut + jos.x * mn) + ky
        let vj = Double(viraje - 1) / 2, b = Int(((clamp(viraj.x, -1, 1) + 1) * vj).rounded()), o = Int((clamp(deschis.x, 0, 1) * Double(trepte - 1)).rounded()), idx = o * viraje + b, an = t.ancore[idx], np = V2(nx, ny)
        // ---- luminile cadrului
        lumini.reset()
        if fel == .trofeu { trofeul(an); return }
        if fel == .hangar { platoul(kx, ky) }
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
        if calitate < 3, fel != .hangar {
            decor(kx, ky)
        }
        for (p, k) in praf { pun(.lumina, prafC, p.x + kx * 0.7, p.y, 1, 0.55 + 0.7 * k, gri((0.10 + 0.20 * k) * lum.x)) }
        efecte(.jos, kx, ky, nx, ny)
        soareleNegru(kx, ky); incoronare(kx, ky)
        // ---- pradă
        for (i, p) in l.prada.enumerated() where p.viu {
            let pop = Curba.iesire(p.varsta / 0.22), x = p.p.x + kx - p.v.x * Lupta.dt * (1 - alfa), y = p.p.y + ky - p.v.y * Lupta.dt * (1 - alfa)
            if let q = p.bonus { let r = 1 + 0.05 * sin(ceas * 5); pun(.lumina, haloMic, x, y, 1.5 * r, [F4(1, 0.86, 0.3, 1), F4(0.35, 1, 0.68, 1), F4(0.35, 0.7, 1, 1), F4(0.85, 0.55, 1, 1)][q.rawValue] * 0.55); metal(.inamici, bonus[q.rawValue], V2(x, y), 0.4 + 0.6 * pop, emisie: 1.1, lum: 1.15) }
            else { metal(.inamici, moneda[Int(p.varsta * 15 + Double(i) * 3) % moneda.count], V2(x, y), 0.4 + 0.6 * pop, luciu: V2(sin(p.varsta * 7) * 0.12, 0), lum: 1.35) }
        }
        cristalele(kx, ky); ceata(false, kx, ky); inamici(kx, ky); sef(kx, ky); ceata(true, kx, ky)
        efecte(.mijloc, kx, ky, nx, ny)
        // ---- tirul navei
        tirul(kx, ky, nx, ny)
        // ---- rază și singularitate
        if g > 0.01 { var d = Desen(); d.mat = .raza; let jos = ny + (an.bot[1] / 2 - 3) * mn, h = 262 - jos; d.x = nx; d.y = jos + h / 2; d.sx = 88; d.sy = h; d.p = F4(Float(g * (1 + 0.05 * sin(ceas * 26))), Float(ceas), Float(0.35 + 0.75 * g), 1); d.q = F4(0.16, 0.62, 1, Float(min(1, g * 2))); desene.append(d); pun(.lumina, halo, nx, jos + 4, 0.44 * g, F4(0.45, 0.85, 1, 1) * Float(0.9 * g)) }
        if gauraArata.x > 0.01 { var d = Desen(); d.mat = .gaura; let r = 78.0; let fin = clamp((ult.t - 1.5) / 0.25, 0, 1); d.x = ult.tinta.x + kx; d.y = ult.tinta.y + ky; d.sx = r * 2; d.sy = r * 2; d.p = F4(Float(gauraArata.x * (1 - 0.72 * Curba.intrare(ult.pas == .descarca ? fin : 1))), Float(ceas * 1.35), Float(1 + 0.8 * fin), 0); d.q = F4(0.42, 0.40, 1, 1); desene.append(d) }
        else if ult.pas == .descarca, l.ult.id == "singularitate" { let k = Curba.lin(ult.t / 0.24), p = V2(mix(n.x, ult.tinta.x, k), mix(ny + 34 * mn, ult.tinta.y, k)); pun(.lumina, haloMic, p.x, p.y, 0.9 + 0.5 * k, F4(0.75, 0.75, 1, 1)); pun(.lumina, halo, p.x, p.y, 0.4, Self.f4(Self.violet)) }
        if vazuta > 0 { nava(np, an, idx, foc) }
        if fel != .trofeu, fel != .exercitiu { deseneazaPip(kx, ky) }
        efecte(.sus, kx, ky, nx, ny)
        // ---- pericole: mereu deasupra exploziilor
        caldura(kx, ky); mareea(nx, ny); coloane(kx, ky)
        // unde va cădea un jar aruncat în arc; încotro va porni o scânteie agățată
        for q in l.gloante where q.viu {
            if q.cade > 0 { let t = (q.v.y + (q.v.y * q.v.y + 2 * q.cade * max(0, q.p.y - Ecran.navaY)).squareRoot()) / q.cade; if t > 0.05 { let u = clamp(1 - t / 2.2, 0, 1); pun(.lumina, haloMic, q.p.x + q.v.x * t + kx, Ecran.navaY, 0.85 - 0.35 * u, 0.24, F4(1, 0.34, 0.16, 1) * Float(0.25 + 0.6 * u)) } }
            if q.sta > 0, q.varsta > q.sta - 0.65 { let u = Curba.lin((q.varsta - q.sta + 0.65) / 0.65), d = q.apoi.unit, m = q.p + d * (16 * u); pun(.lumina, linie, m.x + kx, m.y + ky, 0.26, u, rot: atan2(-d.x, d.y), F4(1, 0.4, 0.3, 1) * Float(0.7 * u)) }
        }
        for q in l.gloante where q.viu { let p = q.p - q.v * (Lupta.dt * (1 - alfa) * (l.nivel.iute ?? 1)), s = Curba.iesire(q.varsta / 0.12), r = q.greu ? 1.35 : 1; pun(.lumina, glontH, p.x + kx, p.y + ky, 0.78 * r * s, gri(0.75 + 0.15 * sin(ceas * 16 + p.x))) }
        for q in l.gloante where q.viu { let p = q.p - q.v * (Lupta.dt * (1 - alfa) * (l.nivel.iute ?? 1)), s = 0.5 + 0.5 * Curba.iesire(q.varsta / 0.10); pun(.fx, q.greu ? glontG : glont, p.x + kx, p.y + ky, s, gri(1)) }
        if fel == .lupta { hud() }
    }

    /// Masa Hangarului, sub navă; luminile de pe margine se aprind una după alta.
    private func platoul(_ kx: Double, _ ky: Double) {
        temaHangarului(kx, ky); let c = V2(104 + kx, Self.sus - 17 + ky), nu = Self.f4(areExtra("tema") ? SIMD3(1, 0.82, 0.45) : culoare); pun(.lumina, halo, c.x, c.y + 4, 0.75, 0.42, nu * Float(0.10 + 0.32 * luminat.x)); lumini.pune(V2(62, 190), SIMD3(0.8, 0.92, 1), 110, 1.0 + 0.1 * luminat.x); if luminat.x > 0.02 { lumini.pune(V2(150, 78), culoare, 80, 0.8 * luminat.x) }
        metal(.inamici, platou, c, 1.22, emisie: 0.4, lum: 0.62 + 0.16 * luminat.x)
        for k in 0..<12 { let a = -Double.pi / 2 + Double(k) * .pi / 6, da = aprins ? Curba.lin((cumparat - 0.5 - Double(k) * 0.055) / 0.1) : 0.12; pun(.lumina, haloMic, c.x + 39.5 * cos(a), c.y + 18.8 * sin(a) + 0.5, 0.26 + 0.06 * da, (da > 0.5 ? nu : F4(1, 0.45, 0.25, 1)) * Float((0.25 + 0.75 * da) * (0.9 + 0.1 * sin(ceas * 3 + Double(k))))) }
    }
    /// Trofeul pe masa lucioasă: lumină caldă din stânga, contur rece din dreapta, reflexie dedesubt și răsplata ca hologramă.
    private func trofeul(_ an: Tabel.Ancore) {
        let s = Curba.iesire(sosire * 1.6), N = Double(viraje), r = (rotit.x + ceas * 0.03) * N, k = ((Int(r.rounded()) % viraje) + viraje) % viraje, c = V2(104, 142 + 10 * (1 - s)), luat = aprins, id = t.nava
        let nume = String(id.dropFirst(7)), (cald, sus) = Self.luminaTrofeu[nume] ?? (SIMD3(1, 0.82, 0.55), 12), a = luat ? 1.0 : 0.62 + 0.05 * sin(ceas * 2.1)
        lumini.pune(V2(58 + 10 * sin(ceas * 0.7), 202), cald, 95, 2.6 * s); lumini.pune(V2(162, 132), Self.albastru, 70, 1.8 * s)
        // conul de lumină și praful din el
        pun(.lumina, halo, 104, 178, 0.55, 1.5, Self.f4(cald) * Float(0.20 * s)); for (p, k) in praf { pun(.lumina, prafC, 60 + p.x * 0.42, p.y * 0.7 + 60, 0.7, 0.3, gri((0.08 + 0.14 * k) * s)) }
        metal(.inamici, platou, V2(104, c.y - 47), 1.05, emisie: 0.4, lum: 0.75)
        metal(.nava, corp[(viraje - k) % viraje], V2(c.x, c.y - 92), rot: .pi, emisie: 0.3, lum: 0.4, alfa: 0.20 * s)
        metal(.nava, corp[k], c, emisie: luat ? 1 : 0.55, luciu: V2(rotit.x * 0.2, 0), lum: luat ? 1.12 : 0.85, alfa: a * s)
        if id.hasSuffix("bronz") { for i in 0..<5 { let u = (ceas * 1.1 + Double(i) * 0.2).truncatingRemainder(dividingBy: 1), f = flacara[(Int(ceas * 24) + i * 3) % flacara.count]; pun(.lumina, f, c.x + 5 * sin(ceas * 5 + Double(i) * 2.2), c.y + 22 + 13 * u, 0.75 * (1 - 0.5 * u), 0.75 * (1 - 0.4 * u), rot: .pi, F4(1, 0.5, 0.18, 1) * Float((1 - u) * a * s)) } }
        else { pun(.lumina, haloMic, c.x, c.y + sus, 1.2 + 0.1 * sin(ceas * 3), Self.f4(cald) * Float(0.35 * a * s)) }
        if luat { for i in 0..<6 { let u = (ceas * 0.35 + Double(i) * 0.37).truncatingRemainder(dividingBy: 1), w = Double((i * 47) % 70) - 35; pun(.lumina, scanteie, 104 + w, 88 + 90 * u, 0.55, 0.32, Self.f4(cald) * Float(Curba.varf(u, 0.3) * 0.9)) } }
        // holograma răsplății, pe nava jucătorului
        let h = V2(172, 158 + 2 * sin(ceas * 1.6)), pal = Float((0.62 + 0.10 * sin(ceas * 23) * sin(ceas * 7)) * s), z = 0.62; pun(.lumina, haloMic, h.x, h.y - 26, 1.5, 0.35, Self.f4(Self.albastru) * (0.5 * pal))
        if hologramaRasplatii(nume, h, pal) { if nume == "smarald" { pipLaTrofeu(h, Double(pal)) }; return }
        if id.hasSuffix("aur") { for i in 0..<4 { let u = (ceas * 0.9 + Double(i) * 0.25).truncatingRemainder(dividingBy: 1); pun(.lumina, holo, h.x + 9 * (u - 0.5), h.y, z, F4(1, 0.8, 0.4, 1) * (pal * Float(1 - u))) } }
        else { pun(.lumina, holo, h.x, h.y, z, (id.hasSuffix("argint") ? F4(0.86, 0.95, 1, 1) * Float(0.9 + 0.35 * sin(ceas * 2.4)) : Self.f4(Self.albastru)) * pal) }
        if id.hasSuffix("bronz") { for i in 0..<9 { let u = (ceas * 1.5 + Double(i) / 9).truncatingRemainder(dividingBy: 1); pun(.lumina, haloMic, h.x + 3 * sin(ceas * 6 + Double(i) * 3) * u, h.y - 14 - 26 * u, 0.42 * (1 - 0.6 * u), F4(1, 0.62, 0.24, 1) * (pal * 1.5 * Float(1 - u))) } }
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
        let l = lupta, n = l.nava, mn = marime, viu = fel == .hangar ? max(0, luminat.x) : 1, ac = acceleratie.x * mn * viu, slab = n.viata <= 1 && l.faza == .lupta
        func a(_ v: [Double]) -> V2 { V2(p.x + v[0] / 2 * mn, p.y + v[1] / 2 * mn) }
        let nu = Self.f4(culoare), alb = l.corp == .scanteia, cul = coada.map { SIMD3($0.culoare[0], $0.culoare[1], $0.culoare[2]) } ?? culoare, daraC = coada == nil && alb ? F4(0.10, 0.42, 1, 1) : F4(cul.x * cul.x, cul.y * cul.y, cul.z * cul.z, 1), flC = alb ? gri(1) : nu + (F4(1, 1, 1, 1) - nu) * 0.15
        // coada de lumină urmează drumul real al navei, deci se curbează singură
        for m in an.motor { let w = m[0] / 2 * mn
            for k in 1..<8 { let i = k * 2 - 1, i1 = min(urma.count - 1, i + 2), u = Double(k) / 8, y = p.y + (m[1] / 2 - 8) * mn - Double(k) * 7.5 * ac, x = urma[i] + (p.x - n.x) + w * (1 - 0.25 * u), dx = urma[i1] - urma[i]; if y > -20 { pun(.lumina, dara, x, y, (0.55 - 0.32 * u) * mn, 1.05 * mn, rot: clamp(atan2(dx, 15), -1.1, 1.1), (coada?.fel == 2 ? Self.spectru(ceas * 0.5 + u) : coada?.fel == 1 ? daraC * Float(1.15 + 0.35 * sin(ceas * 31 + Double(k) * 2.1)) : daraC) * Float(0.62 * (1 - u) * (1 - u) * min(1, ac / mn))) } }
        }
        let incl = clamp(-viteza / 900, -0.38, 0.38), palp = slab ? (sin(ceas * 37) * sin(ceas * 13) > 0.35 ? 0.45 : 1) : 1
        if ac > 0.03 { for (k, m) in an.motor.enumerated() { let q = a(m), c = flacara[(Int(ceas * 30) + k * 4) % flacara.count], h = t.cadre[c].h / 4, s = ac * (0.80 + 0.06 * sin(ceas * 9 + Double(k) * 2)) * palp; let r = -incl; pun(.lumina, c, q.x + sin(r) * h * s, q.y + 3 * mn - cos(r) * h * s, 0.82 * mn + 0.10 * ac, s, rot: r, flC); pun(.lumina, haloMic, q.x, q.y, 0.72 * palp * mn, nu * 0.62) } }
        let r0 = Curba.stingere(n.recul.0 / 0.12), r1 = Curba.stingere(n.recul.1 / 0.12), luciu = V2((n.x - 104) * 0.0011 + viraj.x * 0.05, sin(ceas * 0.6) * 0.02)
        let clip = (n.invulnerabil > 0 && l.faza == .lupta && !n.scut && !l.strabatuta ? 0.74 + 0.26 * sin(ceas * 26) : 1) * corpVazut, em = (0.86 + 0.16 * sin(ceas * 2.6) + deschis.x * 0.9) * palp * viu, lu = 0.26 + 0.74 * viu
        if l.numarDrone > 0 { for i in 0..<l.numarDrone { let d = l.drona(i), q = V2(d.x + p.x - n.x, d.y + p.y - Ecran.navaY), vx = clamp((d.x - n.x - (i == 0 ? -21 : 21)) / -9, -1, 1); pun(.lumina, haloMic, q.x, q.y - 6 * mn, 0.5 * mn, nu * 0.5); metal(.inamici, drona[2 + Int((vx * 2).rounded())], q, mn, albire: albire * 0.5, emisie: em, luciu: luciu) } }
        // țevile se retrag sub carenă: câte una, în ritmul tragerii
        metal(.nava, tun[0][idx], p, mn, luciu: luciu, lum: lu, alfa: clip, dy: -recul * r0 * mn); metal(.nava, tun[1][idx], p, mn, luciu: luciu, lum: lu, alfa: clip, dy: -recul * r1 * mn)
        metal(.nava, slab && idx < viraje ? ranit[idx] : corp[idx], p, mn, albire: albire * 0.8, emisie: em, luciu: luciu, lum: lu, alfa: clip)
        let primul = desene.count - 3
        // piesele câștigate prin îmbunătățiri; creasta se ascunde cât este deschis capacul de sub ea
        if treapta > 0 { let k = idx < viraje ? treapta : min(3, treapta), v = plus[k - 1], b = idx % viraje; metal(.nava, v[(b * (v.count - 1) + (viraje - 1) / 2) / (viraje - 1)], p, mn, albire: albire * 0.8, emisie: em, luciu: luciu, lum: lu, alfa: clip) }
        if vopsea.mod > 0 { for i in primul..<desene.count { desene[i].c1.w = vopsea.mod; desene[i].c2.w = vopsea.culoare; if vopsea.mod > 2.5 { aurora(i) } } }; semneNava(p, mn)
        if deschis.x > 0.04 { let m = a(an.miez); pun(.lumina, haloMic, m.x, m.y, (0.9 + 0.5 * deschis.x) * mn, (1.3 + 0.7 * deschis.x) * mn, nu * Float(0.75 * deschis.x)) }
        if foc > 0.02 { let k = n.recul.0 < n.recul.1 ? 0 : 1; let q = a(an.tun[k]), c = gura[(l.tick / 7 + k) % gura.count], h = t.cadre[c].h / 4 * mn; pun(.lumina, c, q.x, q.y + h * 0.82 - 1, (0.70 + 0.2 * foc) * mn, (0.62 + 0.38 * foc) * mn, gri(foc)); pun(.lumina, haloMic, q.x, q.y + 1, 0.55 * mn, F4(0.3, 0.75, 1, 1) * Float(foc * 0.75)); if l.bonusuri[1] > 0 { let q2 = a(an.tun[1 - k]); pun(.lumina, c, q2.x, q2.y + h * 0.82 - 1, 0.8 * mn, 0.8 * mn, gri(foc)) } }
        for (k, v) in an.varf.enumerated() { let q = a(v), f = razantLa < 0.2 ? Curba.stingere(razantLa / 0.2) : 0; _ = k; if f > 0.02 { pun(.lumina, haloMic, q.x, q.y, (0.35 + 0.3 * f) * mn, F4(0.8, 1, 1, 1) * Float(f * 0.4)) } }
        if slab { let q = a(an.miez); let f = max(0, sin(ceas * 7.3) * sin(ceas * 3.1)); pun(.lumina, haloMic, q.x + 6 * mn, q.y - 4 * mn, 0.45 * mn, F4(1, 0.5, 0.2, 1) * Float(0.7 * f)) }
        // scutul
        let vs = scutLovit / 0.55; if scutArata.x > 0.02 || vs < 1 { var d = Desen(); d.mat = .scut; d.x = p.x; d.y = p.y - 2 * mn; d.sx = 76 * mn; d.sy = 80 * mn; d.p = F4(Float(scutDir.x), Float(scutDir.y), Float(min(1, vs)), Float(scutArata.x * (0.62 + 0.10 * sin(ceas * 2.2)))); d.q = n.scut || vs >= 1 ? F4(0.28, 0.72, 1, 1) : F4(0.40, 0.75, 1, 1); d.q.w = Float(max(scutArata.x, vs < 1 ? 1 : 0)); desene.append(d) }
        // arcul ultimatei
        if inelArata.x > 0.02 { var d = Desen(); d.mat = .inel; d.x = p.x; d.y = p.y - 1; d.sx = 45; d.sy = 45; let gata = l.ultimataGata, nu = inelNu < 0.3 ? Curba.varf(inelNu / 0.3) : 0; let f = l.ult.folosiri, plin = f != nil ? (Double(l.ultimata.folosiri) / Double(f!)) : (l.ultimata.activa ? 0 : l.ultimata.incarcare)
            d.p = F4(Float(plin), Float((gata ? 0.72 + 0.28 * sin(ceas * 4.2) : 0.1) + Curba.stingere(inelClipa / 0.35)), Float(f ?? 0), Float(Curba.stingere(inelClipa / 0.25) * 0.7)); let w = Float(inelArata.x * (l.ultimata.activa ? 0.55 : 1)); d.q = nu > 0 ? F4(1, 0.35 + 0.3 * Float(1 - nu), 0.3, w) : gata ? F4(0.45, 0.95, 1, w) : F4(0.30, 0.62, 0.95, w * 0.9); desene.append(d) }
    }

    /// Toate culorile, pe rând: coada „Prism”.
    static func spectru(_ t: Double) -> F4 { func k(_ o: Double) -> Float { Float(0.5 + 0.5 * cos((t + o) * 2 * .pi)) }; return F4(k(0), k(0.33), k(0.67), 1) }

    /// Ce plutește între navă și planetă, după zonă; fiecare la viteza depărtării lui.
    private func decor(_ kx: Double, _ ky: Double) {
        let l = lupta, m = l.runda == nil ? (l.nivel.nr - 1) % 25 : 2, tz = l.runda == nil ? l.timp : l.timpRunda.truncatingRemainder(dividingBy: 95), um = lum.x * 0.62, c = ceas
        func pe(_ k: Int, _ x: Double, _ y: Double, _ marja: Double, _ s: Double = 1, rot: Double, emisie: Double = 0.8, dep: Double = 0.4, _ u: Double = 1) { if y > -marja, y < 248 + marja { metal(.inamici, k, V2(x + kx * dep, y + ky * dep), s, rot: rot, emisie: emisie * lum.x, lum: um * u) } }
        func x(_ q: Int, _ a: Double, _ b: Double) -> Double { a + Double((m * 37 + q * 53) % 101) / 101 * (b - a) }
        guard numarZona < 4 else { return }   // celelalte lumi au decorul în fundal
        switch numarZona {
        case 0: pe(statie, x(0, 40, 160), 330 - tz * 11 - (m % 2 == 1 ? 60 : 0), 90, rot: 0.42 + Double(m % 5) * 0.5 - tz * 0.004, emisie: 0.9); pe(satelit, x(1, 40, 170), 420 - tz * 15, 40, rot: -0.5 + tz * 0.02, emisie: 0.6)
        case 1: pe(luna, x(2, 120, 176), 214 - tz * 1.5, 60, 0.94, rot: 0.3 + Double(m), dep: 0.2, 1.5); pe(santier, x(0, 36, 150), 372 - tz * 11, 90, rot: 0.25 + Double(m % 4) * 0.4 + tz * 0.003, emisie: 1.1)
        case 2: pe(epava, x(0, 40, 160), 300 - tz * 10, 60, rot: Double(m) + tz * 0.03, emisie: 0.8); pe(epava, x(3, 30, 176), 520 - tz * 14, 60, 0.75, rot: 2.4 + Double(m) - tz * 0.05); pe(satelit, x(1, 40, 170), 400 - tz * 12, 40, 0.8, rot: 0.9 - tz * 0.08, emisie: 0.4)
        default: for i in 0..<7 { let v = 7.0 + Double(i) * 2.6, y = 300 - (tz * v + Double(i * 83 + m * 29)).truncatingRemainder(dividingBy: 370); pe(asteroid[(i + m) % 4], x(i, 8, 200), y, 34, 0.34 + 0.10 * Double(i), rot: Double(i * 2) + c * (0.05 + 0.03 * Double(i % 3)) * (i % 2 == 0 ? 1 : -1), dep: 0.2 + 0.08 * Double(i), 0.75 + 0.07 * Double(i)) }; pe(epava, x(3, 40, 160), 360 - tz * 13, 60, 0.9, rot: Double(m) * 1.7 - tz * 0.04)
        }
    }

    /// Cristalele lumii 2: se rotesc încet, prind lumina exploziilor, iar fața lovită se aprinde și aruncă un curcubeu.
    private func cristalele(_ kx: Double, _ ky: Double) {
        for (i, c) in lupta.cristale.enumerated() where c.viu && c.t > 0 {
            let x = px(c.p.x) + kx, y = px(c.p.y) + ky, u = Curba.stingere(c.lovit / 0.28), n = Int(ceas * 7 + Double(i) * 5) % cristal.count
            pun(.lumina, haloMic, x, y, 1.5, 2.6, F4(0.10, 0.34, 0.62, 1) * Float(0.55 + 0.12 * sin(ceas * 1.7 + Double(i) * 2) + 0.5 * u))
            metal(.inamici, cristal[n], V2(x, y), albire: 0.25 * u, luciu: V2((x - 104) * 0.002, 0.02 * sin(ceas * 0.8 + Double(i))), lum: 1.15 + 0.5 * u)
            guard u > 0.02 else { continue }; let s = c.parte, a = atan2(Cristal.h, Cristal.w) - .pi / 2
            for k in 0..<3 { let o = Double(k), q = Self.spectru(0.42 + 0.13 * o); pun(.lumina, linie, x + s * (5.5 + 2.2 * o), y - 8, 0.45, 1.05, rot: s * a, q * Float(u * (0.95 - 0.2 * o))) }
        }
    }

    /// Norii lumii 4: cei ai nivelului stau sub inamici, care se sting când intră în ei; cei ai bossului îl acoperă.
    private func ceata(_ alBossului: Bool, _ kx: Double, _ ky: Double) {
        for n in lupta.nori where n.viu && n.alBossului == alBossului && n.des > 0.02 {
            var d = Desen(); d.mat = .ceata; d.x = n.p.x + kx * 0.8; d.y = n.p.y + ky * 0.8; d.sx = n.rx * 2.75; d.sy = n.ry * 2.9; let rar = Curba.stingere(clamp(n.lovit / 0.22, 0, 1))
            d.p = F4(Float(n.des), Float(ceas), Float(n.faza * 0.171), Float(n.lovit >= 0 ? rar * n.des : 0)); let q = (zona?.aer ?? F4(0.46, 0.22, 0.95, 1)), v = F4(0.30, 0.20, 0.62, 0) + q * 0.28; d.q = alBossului ? F4(0.46, 0.15, 0.68, 0.80) : F4(v.x, v.y, v.z, 0.90); desene.append(d)
        }
        guard alBossului else { return }
        // semnele bossului rămân mereu la vedere, deasupra ceții lui
        if let b = lupta.boss, lupta.nori.contains(where: { $0.viu && $0.alBossului }) { for q in b.semne { pun(.lumina, glontH, q.x + kx, q.y + ky, 0.15 + 0.45 * Curba.lin(b.semn), gri(0.35 + 0.6 * b.semn)) } }
    }
    /// Cât se mai vede dintr-un inamic aflat în ceață.
    @inline(__always) private func vazut(_ e: Inamic) -> Double { 1 - 0.86 * Curba.lin(e.ceata) }

    private func inamici(_ kx: Double, _ ky: Double) {
        let l = lupta; func poz(_ e: Inamic) -> V2 { let sare = abs(e.p.y - e.pp.y) > 30, a = sare ? 1 : alfa; return V2(px(mix(e.pp.x, e.p.x, a)) + kx, px(mix(e.pp.y, e.p.y, a)) + ky) }
        for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 {
            let p = poz(e), f = l.cat.inamici[e.tip].fel; if f == "mina" || f == "reparator" || e.jar > 0 || e.stare == .dispare || e.stare == .apare || f == "tipar" || f == "meduza" || e.ceata > 0.95 { continue }; let r = chip[i].rot.x, si = sin(r), co = cos(r), sc = Ecran.scaraInamic, up = (f == "kamikaze" ? 13.0 : 9.0) * sc, far = (e.stare == .atac ? 2.2 : 1.0) * sc; let q = V2(p.x - si * up, p.y + co * up)
            pun(.lumina, dara, q.x - si * 5 * far, q.y + co * 5 * far, 0.42 * sc, 0.9 * far, rot: r, F4(1, 0.22, 0.42, 1) * Float((0.6 + 0.2 * sin(ceas * 14 + Double(i))) * vazut(e)))
        }
        for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 {
            let f = l.cat.inamici[e.tip].fel, c = chip[i], sir = cete[e.tip], n = sir.count; var p = poz(e), k = Int(((clamp(c.bank.x, -1, 1) * 0.5 + 0.5) * Double(n - 1)).rounded()), s = Ecran.scaraInamic, em = 0.9 + 0.12 * sin(ceas * 3 + e.faza) + 0.9 * c.foc.x, al = vazut(e), sx = 1.0, sy = 1.0
            if f == "mina" { k = Int(e.varsta * 14 + e.faza * 3) % n; let v = e.stare == .tinteste ? 34.0 : 7.0; em = sin(e.varsta * v) > 0.2 ? 1.7 : 0.35; if e.stare == .tinteste { s *= 1 + 0.22 * Curba.lin(e.t / 0.7) } }
            if e.stare == .dispare || e.stare == .apare { let u = Curba.lin(e.t / 0.4), v = e.stare == .dispare ? 1 - u : u; al = v; em += 2 * (1 - v); s *= 0.45 + 0.55 * v; pun(.lumina, haloMic, p.x, p.y, 0.5 + 0.7 * (1 - v), F4(1, 0.35, 0.55, 1) * Float(0.9 * sin(u * .pi) + 0.15)); pun(.lumina, linie, p.x, p.y, 0.5 * v + 0.1, 1.5 * (1 - v) + 0.2, F4(1, 0.5, 0.7, 1) * Float(1 - v)) }
            var cadru = sir[k]; if f == "geoda", e.scut > 0 { cadru = cuPiatra[k]; p.x += e.scutLovit < 0.12 ? sin(ceas * 90) * 0.8 : 0 }
            if e.jar > 0 { let u = 1 - e.jar / Lupta.reaprindere; cadru = stins; em = 0.35 + 1.5 * u * u + (u > 0.6 ? 0.5 * sin(e.varsta * 26) : 0); s *= 0.86 + 0.10 * u; if u > 0.72 { p.x += sin(ceas * 70) * 0.7 * (u - 0.72) / 0.28 } }
            if f == "cuptor" { let u = Curba.lin(e.usi); if e.usi > 0.5 { cadru = cuUsi[k] }; em += 0.8 * sin(u * .pi) + 0.35 * u; s *= 1 - 0.09 * sin(u * .pi) }
            if f == "balon" { let u = e.presiune, b = sin(e.varsta * (2 + 5 * u)) * (0.02 + 0.03 * u); s *= 0.86 + 0.26 * u; sx = 1 + b; sy = 1 - b; em += 0.5 * u }
            if f == "meduza" { let u = (e.varsta * 0.62 + e.faza * 0.4).truncatingRemainder(dividingBy: 1), b = u < 0.25 ? sin(u / 0.25 * .pi) : -0.45 * sin((u - 0.25) / 0.75 * .pi); sx = 1 - 0.13 * b; sy = 1 + 0.12 * b }
            if f == "secera" { let a = e.inclinare; chip[i].rot.x = a; chip[i].rot.v = 0; if e.dezgolit { em += 1.1 } }
            if f == "palnie" { em += 0.35 * sin(e.varsta * 5); let w = (e.varsta * 0.8 + e.faza).truncatingRemainder(dividingBy: 1); pun(.lumina, undaMica, p.x, p.y, 1.30 * (1 - 0.72 * w), F4(1, 0.36, 0.48, 1) * Float(0.42 * sin(w * .pi))) }
            if e.scapat { p.x += sin(ceas * 75) * 0.9 }
            if e.umbraT >= 0 {   // umbra: aceeași mască, tot mai aprinsă până trage
                let u = e.umbraT / Lupta.ecouDupa; pun(.lumina, haloMic, e.umbra.x + kx, e.umbra.y + ky, 0.7 + 0.5 * u, F4(1, 0.25, 0.42, 1) * Float(0.25 + 0.5 * u)); metal(.inamici, sir[n / 2], e.umbra + V2(kx, ky), s * (1 + 0.05 * sin(e.umbraT * 24)), emisie: 1.2 + 1.2 * u, lum: 0.5, alfa: 0.30 + 0.30 * u)
            }
            if f == "cazan" { let u = e.presiune; em += u * (0.6 + 0.6 * sin(e.varsta * (6 + 20 * u))); s *= 1 + 0.10 * u; if u > 0.7 { p.x += sin(ceas * 80) * 1.1 * (u - 0.7) / 0.3 } }
            if f == "oglinda" { let u = Curba.lin(e.oglinda); if e.reflecta { cadru = cuOglinda[k] }; em += 0.9 * sin(u * .pi); s *= 1 - 0.10 * sin(u * .pi) }   // plăcile se închid printr-o strângere scurtă
            metal(.inamici, cadru, p, s, rot: c.rot.x, albire: 0.62 * Curba.stingere(e.lovit / 0.11), emisie: em, luciu: V2((p.x - 104) * 0.0012, 0), alfa: al); if sx != 1 || sy != 1 { desene[desene.count - 1].sx *= sx; desene[desene.count - 1].sy *= sy }
        }
        // ochii din ceață: clipesc rar, fiecare în ritmul lui
        for e in l.inamici where e.viu && e.asteapta <= 0 && e.ceata > 0.3 {
            let p = poz(e), w = (e.varsta * 0.45 + e.faza).truncatingRemainder(dividingBy: 1), a = Curba.lin((e.ceata - 0.3) / 0.5) * (w > 0.93 ? 0.15 : 1) * (0.85 + 0.15 * sin(ceas * 4 + e.faza)); for s in [-1.0, 1] { pun(.lumina, haloMic, p.x + s * 3.3, p.y - 2.5, 0.24, 0.24 * (w > 0.93 ? 0.3 : 1), F4(1, 0.42, 0.58, 1) * Float(a)) }
        }
        // doi Binary: firul prin care se țin unul de altul, ca o undă între două stele
        l.perechi { a, b in
            let p = poz(a), q = poz(b), d = q - p, m = p + d * 0.5; pun(.lumina, linie, m.x, m.y, 0.30, d.length / 36, rot: atan2(-d.x, d.y), F4(1, 0.36, 0.50, 1) * Float(0.34 + 0.12 * sin(ceas * 17 + a.faza))); pun(.lumina, haloMic, m.x, m.y, 0.30, F4(1, 0.75, 0.8, 1) * 0.5)
        }
        // raza dintre doi Linker: un fir gros, cu noduri de lumină care aleargă între capete
        l.legaturi { a, b in
            let p = poz(a), q = poz(b), d = q - p, m = p + d * 0.5, puls = 0.8 + 0.2 * sin(ceas * 21 + a.faza), rot = atan2(-d.x, d.y)
            pun(.lumina, linie, m.x, m.y, 1.5, d.length / 32, rot: rot, F4(1, 0.16, 0.36, 1) * Float(0.55 * puls)); pun(.lumina, linie, m.x, m.y, 0.42, d.length / 32, rot: rot, F4(1, 0.78, 0.86, 1) * Float(puls))
            for k in 0..<2 { let u = (ceas * 1.3 + Double(k) * 0.5).truncatingRemainder(dividingBy: 1), w = p + d * u; pun(.lumina, haloMic, w.x, w.y + sin(ceas * 30 + Double(k)) * 1.2, 0.5, F4(1, 0.6, 0.75, 1) * Float(sin(u * .pi))) }
        }
        for q in reparatii where q.2 < 0.5 { let d = q.1 - q.0, a = Curba.varf(q.2 / 0.5); pun(.lumina, linie, (q.0.x + q.1.x) / 2 + kx, (q.0.y + q.1.y) / 2 + ky, 0.5, d.length / 32, rot: atan2(-d.x, d.y), F4(1, 0.72, 0.86, 1) * Float(a)); pun(.lumina, haloMic, q.1.x + kx, q.1.y + ky, 0.9, F4(1, 0.7, 0.85, 1) * Float(a)) }
        // gerul lui Timp Rece se așază pe fiecare inamic
        if ger.x > 0.02 { for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 { let p = poz(e); pun(.lumina, haloMic, p.x, p.y, 0.92 + 0.06 * sin(ceas * 5 + Double(i)), F4(0.35, 0.75, 1, 1) * Float(0.62 * ger.x)) } }
        for (i, e) in l.inamici.enumerated() where e.viu && e.asteapta <= 0 {
            let p = poz(e), c = chip[i], f = l.cat.inamici[e.tip].fel
            if e.scut > 0, f != "geoda" { var d = Desen(); d.mat = .scut; d.x = p.x; d.y = p.y - 1; d.sx = 48 * Ecran.scaraInamic; d.sy = 44 * Ecran.scaraInamic; d.p = F4(0, -0.6, Float(min(1, e.scutLovit / 0.4)), 0.72); d.q = F4(1, 0.22, 0.42, Float((0.55 + 0.45 * e.scut / e.scutMax) * vazut(e))); desene.append(d) }
            if e.oglinda > 0.02 { let u = Curba.lin(e.oglinda), sc = Ecran.scaraInamic, t = (e.varsta * 0.9).truncatingRemainder(dividingBy: 1); pun(.lumina, haloMic, p.x, p.y - 11 * sc, 1.5 * u, 0.5 * u, F4(0.55, 0.62, 0.8, 1) * Float(u)); pun(.lumina, haloMic, p.x + (t * 2 - 1) * 20 * sc, p.y - (14 - abs(t * 2 - 1) * 10) * sc, 0.34, gri(u * sin(t * .pi))) }
            if e.stare == .tinteste, f == "mina" { let u = e.t / 0.7; pun(.lumina, haloMic, p.x, p.y, 0.8 + 0.9 * u, F4(1, 0.25, 0.25, 1) * Float(0.35 + 0.65 * u)) }
            else if e.stare == .tinteste, f != "kamikaze" { let u = Curba.lin(e.t / 0.65), g = V2(p.x, p.y - (f == "scut" ? 9 : 11) * Ecran.scaraInamic); pun(.lumina, glontH, g.x, g.y, 0.25 + 0.6 * u, gri(0.4 + 0.6 * u)); pun(.lumina, haloMic, g.x, g.y, 0.10 + 0.24 * u, gri(u)) }
            if f == "kamikaze", e.stare == .tinteste { let u = e.t / 0.7; pun(.lumina, linie, p.x, (p.y - 16) / 2, 0.30 + 0.35 * u, (p.y - 16) / 32, F4(1, 0.30, 0.22, 1) * Float((0.18 + 0.5 * Curba.lin(u)) * (u > 0.72 ? 0.75 + 0.25 * sin(e.t * 60) : 1))) }
            // jarul care se reaprinde își arată timpul; cazanul își arată presiunea prin aburul care iese pe hornuri
            if e.jar > 0 { let u = 1 - e.jar / Lupta.reaprindere; pun(.lumina, haloMic, p.x, p.y, 0.5 + 0.5 * u, F4(1, 0.24, 0.42, 1) * Float(0.25 + 0.65 * u * u)) }
            if f == "cazan", e.presiune > 0.25 { let u = (e.presiune - 0.25) / 0.75, sc = Ecran.scaraInamic; for s in [-1.0, 1.0] { let w = (ceas * 2.3 + (s > 0 ? 0.5 : 0) + e.faza).truncatingRemainder(dividingBy: 1); pun(.lumina, haloMic, p.x + s * (8 + 3 * w) * sc, p.y + (10 + 13 * w) * sc, 0.16 + 0.30 * w, F4(1, 0.62, 0.68, 1) * Float((1 - w) * 0.75 * u)) }; pun(.lumina, haloMic, p.x, p.y, 0.6 + 0.5 * u, F4(1, 0.25, 0.4, 1) * Float(0.45 * u)) }
            _ = c
        }
    }

    /// Mareea: la anunț trec săgeți palide în direcția în care va trage; cât ține, praful curge pe lângă navă.
    private func mareea(_ nx: Double, _ ny: Double) {
        let m = lupta.maree; guard m.viu else { return }; let s = m.sens, rece = F4(0.62, 0.76, 1, 1)
        if m.semn > 0 {
            let u = m.semn, a = Curba.lin(u / 0.2) * (1 - Curba.lin((u - 0.85) / 0.15))
            for k in 0..<5 { let w = (m.t * 0.95 + Double(k) * 0.2).truncatingRemainder(dividingBy: 1), x = 104 + s * (w - 0.5) * 168, q = Float(a * sin(w * .pi) * 0.95); for v in [-1.0, 1] { pun(.lumina, linie, x - s * 2.4, 62 + v * 3.2, 0.62, 0.30, rot: s * v * 0.72, rece * q) } }
        }
        let k = abs(m.trage); guard k > 0.03 else { return }
        for i in 0..<9 { let o = Double(i), v = 0.9 + 0.45 * Double((i * 7) % 5) / 4, w = (ceas * v + o * 0.387).truncatingRemainder(dividingBy: 1), y = 8 + Double((i * 31) % 86), x = (s > 0 ? w : 1 - w) * 240 - 16; if abs(x - nx) > 12 || abs(y - ny) > 12 { pun(.lumina, linie, x, y, 0.30, 0.42 + 0.3 * v, rot: .pi / 2, rece * Float(0.42 * k * sin(w * .pi))) } }
    }

    /// Valul de căldură. La anunț se văd întâi coloanele răcoroase, în culoarea rece a siguranței; restul ecranului mocnește tot mai tare, apoi urcă focul.
    private func caldura(_ kx: Double, _ ky: Double) {
        let c = lupta.caldura; guard c.viu else { return }; let halfHalo = V2(t.cadre[halo].w / 4, t.cadre[halo].h / 4); let k = Curba.lin(c.t / 0.35), u = min(1, c.t / Caldura.anunt), v = c.t - Caldura.anunt, stins = Curba.lin((v - Caldura.arde) / Caldura.stingere), a = k * (1 - stins)
        // marginile zonelor fierbinți, de la stânga la dreapta
        var M = [(0.0, 0.0)]; M.removeAll(keepingCapacity: true); var x = -6.0; for q in c.loc.sorted() { if q - c.lat > x + 4 { M.append((x, q - c.lat)) }; x = max(x, q + c.lat) }; if x < Ecran.w + 2 { M.append((x, Ecran.w + 6)) }
        for q in c.loc {
            let w = 0.75 + 0.25 * sin(ceas * 7); pun(.lumina, halo, q + kx, 84, c.lat / halfHalo.x * 1.5, 190 / halfHalo.y, F4(0.08, 0.36, 0.80, 1) * Float(0.62 * a))
            for s in [-1.0, 1.0] { pun(.lumina, linie, q + s * (c.lat + 12 * (1 - k)) + kx, 104, 0.34, 7.6, F4(0.40, 0.86, 1, 1) * Float(0.95 * a)) }
            if v < 0 { for j in 0..<2 { let r = (ceas * 1.5 + Double(j) * 0.5).truncatingRemainder(dividingBy: 1); pun(.lumina, haloMic, q + kx, 78 - 46 * r, 0.62 - 0.2 * r, 0.24, F4(0.45, 0.88, 1, 1) * Float(sin(r * .pi) * 0.8 * a * w)) } }
        }
        for (a0, b0) in M {
            let l = b0 - a0, n = max(1, Int((l / 40).rounded(.up))), pas = l / Double(n)
            if v < 0 {
                let p = 0.5 + 0.5 * sin(c.t * (5 + 9 * u)); pun(.lumina, halo, (a0 + b0) / 2 + kx, 0, l / 2 / halfHalo.x * 1.35, (90 + 150 * u) / halfHalo.y, F4(1, 0.17, 0.03, 1) * Float((0.45 + 0.65 * u * u) * (0.75 + 0.25 * p) * k)); pun(.lumina, halo, (a0 + b0) / 2 + kx, -6, l / 2 / halfHalo.x * 1.2, (20 + 26 * u) / halfHalo.y, F4(1, 0.42, 0.10, 1) * Float((0.4 + 0.6 * u) * k))
            } else {
                let g = Curba.iesire(v / 0.16) * (1 - stins), h = max(40, c.front * 1.55 + 40)
                for j in 0..<n { let xx = a0 + (Double(j) + 0.5) * pas; var d = Desen(); d.mat = .raza; d.x = xx + kx; d.y = h / 2 - 14; d.sx = pas * 1.9; d.sy = h; d.p = F4(Float(0.98 * g), Float(ceas * 0.8 + Double(j) * 0.37 + xx * 0.01), Float(0.70 * g), 1); d.q = F4(1, 0.34, 0.06, 2); desene.append(d) }
                pun(.lumina, halo, (a0 + b0) / 2 + kx, c.front - 6, l / 80, 0.5, F4(1, 0.55, 0.18, 1) * Float(0.8 * g * (c.front < Ecran.h ? 1 : 0)))
            }
        }
    }

    private func coloane(_ kx: Double, _ ky: Double) {
        for c in lupta.coloane where c.viu {
            let u = c.t / c.anunt, sus = 152.0, jos = c.jos, bp = jos ? V2(c.x, 0) : c.brat >= 0 && lupta.boss != nil ? lupta.boss!.poz(c.brat) + V2(0, -15) : V2(c.x, 252)
            if u < 1 {
                // anunț: nod de energie, legătura cu brațul și culoarul care se umple
                let k = Curba.lin(u), d = V2(c.x, jos ? 8 : sus) - bp; pun(.lumina, linie, (bp.x + c.x) / 2 + kx, (bp.y + (jos ? 8 : sus)) / 2 + ky, 0.28, d.length / 32, rot: atan2(-d.x, d.y), F4(1, 0.35, 0.5, 1) * Float(0.5 * k))
                for s in [-1.0, 1.0] { pun(.lumina, linie, c.x + s * c.latime / 2 * (1.5 - 0.5 * k) + kx, sus / 2, 0.22, sus / 32, F4(1, 0.30, 0.36, 1) * Float(0.25 + 0.45 * k)) }
                pun(.lumina, linie, c.x + kx, sus / 2, 1.5 * k, sus / 32, F4(1, 0.16, 0.26, 1) * Float(0.30 * k)); pun(.lumina, halo, c.x + kx, (jos ? 3 : sus) + ky, 0.16 + 0.26 * k, jos ? F4(1, 0.42, 0.12, 1) : F4(1, 0.35, 0.5, 1)); pun(.lumina, haloMic, c.x + kx, (jos ? 4 : sus) + ky, 0.2 + 0.35 * k, gri(k))
                // raza care va mătura: săgeți de lumină arată încotro și până unde
                if c.vx != 0 { for j in 1...5 { let q = (Double(j) / 5 - (1 - k) * 0.2) * c.vx * c.tine; pun(.lumina, haloMic, c.x + q + kx, 30, 0.42, F4(1, 0.3, 0.36, 1) * Float((0.2 + 0.6 * max(0, sin(ceas * 9 - Double(j) * 0.9))) * k)); pun(.lumina, haloMic, c.x + q + kx, 100, 0.34, F4(1, 0.3, 0.36, 1) * Float((0.15 + 0.4 * max(0, sin(ceas * 9 - Double(j) * 0.9))) * k)) } }
            } else {
                let v = c.t - c.anunt, g = Curba.iesire(v / 0.07) * (1 - Curba.lin((v - c.tine) / 0.22)); guard g > 0.01 else { continue }
                if jos { let h = 80 + 150 * Curba.iesire(v / 0.12); var d = Desen(); d.mat = .raza; d.x = c.x + kx; d.y = h / 2 - 10; d.sx = 62; d.sy = h; d.p = F4(Float(g * 0.92), Float(ceas + c.x), Float(0.4 + 0.6 * g), 1); d.q = F4(1, 0.36, 0.07, 2); desene.append(d); pun(.lumina, halo, c.x + kx, 0, 0.6 * g, F4(1, 0.5, 0.2, 1)); continue }
                var d = Desen(); d.mat = .raza; d.x = c.x + kx; d.y = sus / 2 - 4; d.sx = 78; d.sy = -(sus + 8); d.p = F4(Float(g * 0.92), Float(ceas), Float(0.4 + 0.7 * g), 1); d.q = F4(1, 0.16, 0.30, 1); desene.append(d); pun(.lumina, halo, c.x + kx, sus + ky, 0.6 * g, F4(1, 0.4, 0.5, 1)); pun(.lumina, halo, c.x + kx, 4, 0.5 * g, F4(1, 0.35, 0.4, 1) * 0.6)
            }
        }
    }

    private func sef(_ kx: Double, _ ky: Double) {
        guard let b = lupta.boss, let pg = sef, !(b.pas == .mort && moarteTic == 99) else { return }; pregatesteSef(b, pg)
        let p = V2(px(mix(b.pp.x, b.p.x, alfa)) + kx, px(mix(b.pp.y, b.p.y, alfa)) + ky), trage = b.pas == .mort ? moartea / 1.04 : 0, vx = (b.p.x - b.pp.x) * 60, rot = clamp(-vx * 0.0022, -0.1, 0.1) + (b.pas == .mort ? 0.16 * Curba.intrare(trage) : 0), co = cos(rot), si = sin(rot)
        let intra = b.pas == .intra ? Curba.lin((b.t - 0.7) / 0.7) : 1.0, furie = Double(b.faza) * 0.35, foc = max(bossFoc.x, trage), luc = V2(p.x * 0.001 - 0.1, 0), dy = b.tip.dy ?? 0
        pun(.lumina, halo, p.x, p.y, (0.72 + 0.35 * foc) * b.tip.raza / 30, F4(1, 0.16, 0.34, 1) * Float((0.34 + 0.5 * foc + furie * 0.4) * intra))
        if b.umbraT < 1 { let u = b.umbraT, q = b.umbra + V2(kx, ky + b.tip.raza * 0.8); metal(.sef, pg.corp[0], q, emisie: 1.6 + 1.2 * u, lum: 0.45, alfa: 0.34 * Curba.varf(u, 0.6), dy: dy); pun(.lumina, haloMic, b.umbra.x + kx, b.umbra.y + ky, 0.6 + 0.8 * u, F4(1, 0.4, 0.5, 1) * Float(u)) }
        func loc(_ i: Int) -> V2 { let q = b.loc(i); return V2(q.x * co - q.y * si, q.x * si + q.y * co) + p }
        // piesele din margine sunt ținute de corp printr-un fir de energie, ca să nu pară că plutesc când s-a rupt ce era între ele
        for i in b.piese.indices where b.piese[i] > 0 && b.tip.piese[i].orbita == nil && abs(b.tip.piese[i].x) > 70 { let r = loc(i), d = r - p; pun(.lumina, linie, p.x + d.x * 0.62, p.y + d.y * 0.62, 0.34 + 0.05 * sin(ceas * 7), d.length * 0.62 / 32, rot: atan2(-d.x, d.y), F4(1, 0.35, 0.5, 1) * Float(0.55 * intra)) }
        func piesa(_ i: Int) {
            let q = b.tip.piese[i], r = loc(i), (c, x) = piese[i], orb = q.orbita != nil
            if b.piese[i] > 0 { let inc = pregateste(b, i) ? 0.9 : 0; metal(.sef, c, V2(r.x, r.y + (q.dy ?? 0)), rot: orb && q.w == q.h ? ceas * 2.4 : rot, albire: 0.22 * Curba.stingere(b.pieseLovit[i] / 0.10), emisie: (0.85 + inc) * intra, luciu: luc, lum: b.inSpate(i) ? 0.55 : 1) }
            else if let x { metal(.sef, x, V2(r.x, r.y + (q.dyRupt ?? 0)), rot: rot, emisie: 0.6 + 0.4 * sin(ceas * 11 + Double(i) * 2)) }
        }
        for i in b.piese.indices where b.tip.piese[i].orbita == nil || b.inSpate(i) { piesa(i) }
        metal(.sef, pg.corp[Int((clamp(foc, 0, 1) * Double(pg.corp.count - 1)).rounded())], V2(p.x, p.y + dy), rot: rot, albire: 0.13 * Curba.stingere(b.lovit / 0.09) + 0.5 * Curba.intrare(trage), emisie: (0.85 + furie + 0.5 * foc + 0.08 * sin(ceas * 4)) * intra, luciu: luc)
        for i in b.piese.indices where b.tip.piese[i].orbita != nil && !b.inSpate(i) { piesa(i) }
        for i in b.piese.indices where b.piese[i] > 0 && pregateste(b, i) { let r = loc(i); pun(.lumina, haloMic, r.x, r.y - 6, 0.8, Self.f4(Self.roz)) }
        if foc > 0.05 { pun(.lumina, haloMic, p.x, p.y + 1, 0.5 + 0.55 * foc, F4(1, 0.45, 0.5, 1) * Float(0.55 * foc)) }
        // locurile din care va porni focul se aprind din timp; golurile rămân întunecate
        for q in b.semne { pun(.lumina, glontH, q.x + kx, q.y + ky, 0.15 + 0.45 * Curba.lin(b.semn), gri(0.35 + 0.6 * b.semn)) }
    }
    /// Piesa care își anunță atacul se luminează.
    private func pregateste(_ b: Boss, _ i: Int) -> Bool { lupta.coloane.contains { $0.viu && $0.brat == i && $0.t < $0.anunt } || (b.tip.piese[i].atac == b.atac && b.tAtac < 1.0 && b.atac != "lance") }

    private func hud() {
        let l = lupta, a = Curba.lin(sosire * 1.4 - 0.4) * (1 - Curba.lin(plecare / 0.4)); guard a > 0.01 else { return }
        // tot ce este de citit stă sus, sub pauză și sub ceas; jos rămâne doar nava
        if l.nava.viataMax > 6 { pun(.fx, viata, 15, 206, 0.84, gri(0.95 * a)); numar(l.nava.viata, 22.5, 205, 0.84, gri(0.95 * a), dreapta: false) }
        else { for i in 0..<l.nava.viataMax { let plin = i < l.nava.viata; pun(.fx, plin ? viata : viataGol, 15 + Double(i) * 10.5, 206, 0.84, gri((plin ? 0.95 : 0.6) * a)) } }
        if l.runda != nil {
            let c = (aproape ? F4(1, 0.86, 0.45, 1) : gri(1)) * Float(0.95 * a), v = l.masurat, s = 0.92; func lat(_ n: Int) -> Double { var w = 0.0, v = n; repeat { w += (t.cadre[cifre[v % 10]].w / 2 - 0.4) * s; v /= 10 } while v > 0; return w }
            if l.runda!.scop == .distruse { let w = lat(v); metal(.inamici, roi[roi.count / 2], V2(104 - w / 2 - 4, 205.5), 0.42, alfa: a); numar(v, 104 + w / 2 + 6, 205, s, c) }
            else { let q = (t.cadre[cifre[0]].w / 2 - 0.4) * s, x = 104 - q / 2; numar(v / 60, x - 3, 205, s, c); for y in [202.6, 207.0] { pun(.fx, alb, x, y, 1.7 / (t.cadre[alb].w / 2), c) }; numar(v % 60 / 10, x + 3 + q, 205, s, c); numar(v % 10, x + 3 + 2 * q, 205, s, c) }
            if let z = tintaScor { let f = clamp(Double(l.masurat - z.dela) / Double(max(1, z.la - z.dela)), 0, 1), q = F4(1, 0.80, 0.38, 1) * Float(a * (aproape ? 0.85 + 0.15 * sin(ceas * 9) : 0.75)); pun(.fx, alb, 104, 193.5, 120 / (t.cadre[alb].w / 2), 1.5 / (t.cadre[alb].h / 2), gri(0.22 * a)); if f > 0.005 { pun(.fx, alb, 44 + 60 * f, 193.5, 120 * f / (t.cadre[alb].w / 2), 1.5 / (t.cadre[alb].h / 2), q); pun(.lumina, haloMic, 44 + 120 * f, 193.5, 0.22, q) } }
        }
        let p = 1 + 0.16 * Curba.stingere(baniPuls / 0.18); pun(.fx, ban, 193, 205, p * 0.86, gri(a)); numar(Int(baniAr.x.rounded()), 186.5, 205, 0.84, gri(0.95 * a))
        if serieAr.x > 0.02, l.boss == nil { let m = Int(l.multiplicator * 10), s = 0.86 + 0.10 * clamp(serieAr.x, 0, 1.3), q = F4(1, 0.86, 0.45, 1) * Float(a * min(1, serieAr.x)); let w = (t.cadre[cifre[0]].w / 2 - 0.4) * s; numar(m % 10, 109 + w, 228, s, q); pun(.fx, cV, 107.2, 228, s, q); numar(m / 10, 105.4, 228, s, q); pun(.fx, cX, 101 - w, 228, s * 0.9, q) }
        pun(.fx, pauza, 23, 228, 0.9, gri(0.75 * a))
        if barAr.x > 0.02 { let w = 110.0 * barV.x, y = 231 + 14 * (1 - barAr.x); pun(.fx, bara, 96, y, 1, gri(barAr.x)); if w > 0.5 { pun(.fx, baraPlin, 96 - 55 + w / 2, y, w / 4, 1.12, gri(barAr.x)) } }
        for i in 0..<4 where l.bonusuri[i] > 0 { let u = min(1, l.bonusuri[i] / 0.4), k = l.bonusuri[..<i].filter { $0 > 0 }.count; metal(.inamici, bonus[i], V2(16, 62 + Double(k) * 17), 0.52 * Curba.iesire(u), emisie: l.bonusuri[i] < 1.5 ? 0.6 + 0.5 * sin(ceas * 14) : 1.1, lum: 1.2, alfa: a) }
    }
}
