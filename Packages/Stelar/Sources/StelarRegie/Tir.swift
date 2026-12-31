import Foundation
import StelarCore

/// O descărcare electrică vizibilă câteva cadre, între două puncte.
struct Descarcare { var a = V2.zero, b = V2.zero, t = 9.0, f = 0; static let dur = 0.13 }

/// Cum arată fiecare armă în zbor.
extension Regie {
    func evArma(_ e: Ev) {
        switch e {
        case .arc(let a, let b):
            var k = 0; for i in arcuri.indices where arcuri[i].t > arcuri[k].t { k = i }; arcuri[k] = Descarcare(a: a, b: b, t: 0, f: zar.below(6))
            pune(Efect(strat: .sus, cadru: haloMic, p: b, dur: 0.13, s0: 0.95, s1: 0.4, c: F4(0.5, 0.75, 1, 1))); scantei(b, 1, SIMD3(0.6, 0.8, 1), 130, 0.2, 0.7); aprinde(b, SIMD3(0.4, 0.6, 1), 30, 1.8, 0.14)
        case .pocnet(let p):
            pune(Efect(strat: .sus, mat: .fx, cadru: focA[0], cate: focA.count, p: p, rot: zar.range(0, 6), dur: 0.26, s0: 0.36, s1: 0.42)); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.2, s0: 0.2, s1: 0.8, c: F4(0.6, 0.85, 1, 1), alfa: 0.7)); aprinde(p, Self.foc, 34, 1.8, 0.2); suna("pocnet", 0.42, ton: Float(zar.range(-2, 2)))
        case .vartej(let p):
            pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.34, s0: 1.9, s1: 0.2, c: Self.f4(Self.violet), alfa: 0.9)); pune(Efect(strat: .jos, cadru: halo, p: p, dur: Vartej.durata, s0: 0.95, s1: 0.5, c: Self.f4(Self.violet), alfa: 0.8)); aprinde(p, Self.violet, 60, 2.6, Vartej.durata); undaFundal(p, 6); suna("vartej", 0.6)
            for k in 0..<(calitate > 0 ? 4 : 8) { let a = Double(k) / 8 * 2 * .pi, d = V2(cos(a), sin(a)); pune(Efect(strat: .sus, cadru: scanteie, p: p + d * 34, v: d * -90 + V2(-d.y, d.x) * 60, rot: atan2(d.x, -d.y), dur: 0.3, s0: 0.9, s1: 0.3, c: F4(0.75, 0.65, 1, 1))) }
        case .rachetaUlt: suna("racheta", 0.30, ton: Float(zar.range(-2, 2)))
        case .meteor(let p):
            explozie(p, V2(-40, -110), mare: false, 1.15); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.28, s0: 0.3, s1: 1.7, c: F4(0.7, 0.9, 1, 1), alfa: 0.9)); undaFundal(p, 8); loveste(0, -1.6); suna("explozie_medie", 0.7, ton: Float(zar.range(-3, 1)))
        case .sters(let p): pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.22, s0: 0.8, s1: 0.15, c: F4(0.5, 0.95, 1, 1)))
        case .arde(let p): pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.24, s0: 0.7, s1: 0.3, c: Self.f4(Self.foc), alfa: 0.8)); scantei(p, 1, SIMD3(1, 0.65, 0.3), 70, spre: V2(0, 40), 0.3, 0.8)
        case .absorbit(let p): let n = V2(lupta.nava.x, Ecran.navaY); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.26, s0: 0.7, s1: 0.1, c: Self.f4(Self.violet))); scantei(p, 4, SIMD3(0.75, 0.6, 1), 60, spre: (n - p) * 4, 0.3); suna("razant", 0.4, ton: -5)
        case .critic(let p): pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.16, s0: 1.1, s1: 0.4, c: F4(1, 1, 0.85, 1))); scantei(p, 2, SIMD3(1, 1, 0.8), 190, 0.22, 1.2)
        default: break
        }
    }
    /// Clipa descărcării pentru ultimatele noi. `false`: Nova și Singularitatea au momentul lor propriu.
    func evUlt() -> Bool {
        let n = V2(lupta.nava.x, Ecran.navaY), l = lupta
        switch l.fel {
        case .nova, .singularitate: return false
        case .ecou: inelUnda(n, 60, 0.35, SIMD3(1, 0.85, 0.5)); suna("dublura", 1, ton: 3, .ultimata); aprinde(n, SIMD3(1, 0.85, 0.5), 60, 3, 0.4)
        case .salva: jos.v -= 70; loveste(0, -2); suna("salva", 0.9, .ultimata); pune(Efect(strat: .sus, cadru: undaMica, p: n, dur: 0.3, s0: 0.3, s1: 1.5, c: Self.f4(Self.albastru)))
        case .puls: inelUnda(n, 132, 0.45, SIMD3(0.4, 0.95, 1)); undaFundal(n, 14); lumineaza(0.3); loveste(0, 3); suna("puls", 1, .ultimata)
        case .timp: inelUnda(n, 250, 0.7, SIMD3(0.65, 0.9, 1)); undaFundal(n, 10); lumineaza(0.35); suna("timp", 1, .ultimata)
        case .dublura: copieP = l.copieX; let q = V2(copieP, n.y); pune(Efect(strat: .sus, cadru: undaMica, p: q, dur: 0.35, s0: 1.4, s1: 0.2, c: Self.f4(Self.albastru))); scantei(q, 10, SIMD3(0.5, 0.9, 1), 150, 0.4); aprinde(q, Self.albastru, 50, 3, 0.4); suna("dublura", 0.9, .ultimata)
        case .meteori: loveste(0, 2); suna("meteori", 0.9, .ultimata)
        case .lancea:
            lumineaza(0.8); jos.v -= 130; loveste(0, -6); undaFundal(V2(n.x, 150), 16); suna("lancea", 1, .ultimata); aprinde(V2(n.x, 150), SIMD3(1, 0.85, 0.5), 130, 4, 0.5)
            for k in 0..<(calitate > 0 ? 7 : 14) { let y = 40 + Double(k) * 15; pune(Efect(strat: .sus, cadru: scanteie, p: V2(n.x + zar.range(-10, 10), y), v: V2(zar.range(-1, 1) < 0 ? -190 : 190, zar.range(-40, 60)), frana: 4, rot: zar.range(1.2, 1.9), dur: 0.4, s0: 1.1, s1: 0.3, c: F4(1, 0.9, 0.6, 1))) }
        case .fenix:
            albire = 0.6; inelUnda(n, 170, 0.6, SIMD3(1, 0.75, 0.35)); explozie(n + V2(-14, 10), V2(-60, 40), mare: false); explozie(n + V2(14, 10), V2(60, 40), mare: false); undaFundal(n, 16); lumineaza(0.7); loveste(0, 5); aprinde(n, Self.foc, 120, 4, 0.7); suna("fenix", 1, .ultimata)
            for s in [-1.0, 1.0] { for k in 0..<7 { let a = 0.25 + Double(k) * 0.19; pune(Efect(strat: .sus, cadru: scanteie, p: n + V2(s * 6, 2), v: V2(s * sin(a), cos(a)) * (260 - Double(k) * 14), frana: 3.4, rot: -s * a, dur: 0.6, s0: 1.7, s1: 0.4, c: F4(1, 0.72, 0.3, 1))) } }
        case .totala: let c = Lupta.soareNegru; undaFundal(c, 18); loveste(0, -4); inelUnda(c, 150, 0.7, SIMD3(0.7, 0.5, 1)); aprinde(c, SIMD3(0.75, 0.6, 1), 200, 3, 1.2); suna("eclipsa", 1, .ultimata)
        case .supernova: inelUnda(n, 280, 0.95, SIMD3(0.85, 0.95, 1)); inelUnda(n, 230, 1.05, SIMD3(1, 0.7, 0.4)); undaFundal(n + V2(0, 20), 20); lumineaza(1); loveste(0, -7); aprinde(n + V2(0, 40), SIMD3(1, 0.95, 0.85), 220, 5, 0.9); scantei(n, 22, SIMD3(1, 0.9, 0.7), 360, 0.8, 1.4); suna("supernova", 1, .ultimata)
        }
        return true
    }
    /// O undă care ajunge la `R` puncte de centru, în ritmul în care lovește.
    private func inelUnda(_ p: V2, _ R: Double, _ dur: Double, _ c: SIMD3<Float>) { pune(Efect(strat: .sus, cadru: unda, p: p, dur: dur, s0: 0.05, s1: R / 50.4, c: Self.f4(c))); pune(Efect(strat: .jos, cadru: halo, p: p, dur: dur * 0.8, s0: 0.3, s1: R / 48, c: Self.f4(c), alfa: 0.55)) }
    static func sunetTir(_ a: Arma) -> (String, Float) { switch a { case .impuls: ("tir", 0.32); case .evantai: ("evantai", 0.34); case .laser: ("laser", 0.26); case .rachete: ("racheta", 0.4); case .plasma: ("plasma_tir", 0.5); case .arc: ("arc", 0.38); case .bumerang: ("bumerang", 0.42); case .gravitatie: ("gravit", 0.5); case .coasa: ("coasa", 0.42) } }
    static func lumina(_ a: Arma) -> SIMD3<Float> { switch a { case .evantai, .plasma: SIMD3(0.25, 1, 0.65); case .gravitatie, .coasa: violet; default: albastru } }

    private func meteorulLa(_ m: Meteor) -> V2 { let u = m.t / m.tot; return m.start + (m.p - m.start) * (u * u * 0.4 + u * 0.6) }

    func tirul(_ kx: Double, _ ky: Double, _ nx: Double, _ ny: Double) {
        let l = lupta, inapoi = Lupta.dt * (1 - alfa)
        // întâi toate luminile, apoi toate corpurile: materialul se schimbă o singură dată
        for (i, s) in l.trageri.enumerated() where s.viu {
            let p = s.p - s.v * inapoi, x = p.x + kx, y = p.y + ky, a = Curba.iesire(s.varsta / 0.05)
            switch s.fel {
            case .impuls, .arc, .laser: pun(.lumina, tir, x, y, 0.74, 0.74, rot: atan2(-s.v.x, s.v.y), gri(a))
            case .evantai: pun(.lumina, aschie, x, y, 0.78, 0.78, rot: atan2(-s.v.x, s.v.y), gri(a))
            case .rachete: let f = s.v.unit, q = p - f * 9; pun(.lumina, dara, q.x - f.x * 6 + kx, q.y - f.y * 6 + ky, 0.34, 1.1, rot: atan2(-f.x, f.y), F4(0.15, 0.5, 1, 1) * 0.8); pun(.lumina, haloMic, q.x + kx, q.y + ky, 0.30 + 0.05 * sin(ceas * 50 + Double(i)), F4(0.55, 0.85, 1, 1))
            case .plasma: let k = plasmaG[(Int(ceas * 24) + i) % plasmaG.count], z = 0.55 + 0.35 * Curba.iesire(s.varsta / 0.12); pun(.lumina, dara, x, y - 11, 0.95, 1.5, F4(0.08, 0.75, 0.45, 1) * 0.6); pun(.lumina, k, x, y, z, gri(1))
            case .bumerang: pun(.lumina, haloMic, x, y, 0.8, F4(0.2, 0.55, 1, 1) * 0.55)
            case .gravitatie: pun(.lumina, haloMic, x, y, 1.1, Self.f4(Self.violet) * 0.6)
            case .coasa:
                pun(.lumina, haloMic, x, y, 1.0, F4(0.28, 0.42, 1, 1) * 0.55); let z = a * 0.72
                for k in 1...4 { let q = Double(k) * 0.016, f = 1 - Double(k) / 5, c = F4(0.32, 0.45, 1, 1) * Float(f * f); pun(.lumina, coasa, x - s.v.x * q, y - s.v.y * q, z, z, rot: -s.unda * (s.varsta - q) * 20, c) }
            }
        }
        for m in l.meteori where m.viu {
            // coada incandescentă; cercul de lumină arată unde cade
            let u = m.t / m.tot, p = meteorulLa(m), d = (m.p - m.start).unit, r = atan2(-d.x, d.y); pun(.lumina, dara, p.x - d.x * 26, p.y - d.y * 26, 1.5, 4.6, rot: r, F4(0.25, 0.5, 1, 1)); pun(.lumina, dara, p.x - d.x * 13, p.y - d.y * 13, 0.9, 2.4, rot: r, F4(0.8, 0.9, 1, 1)); pun(.lumina, haloMic, p.x, p.y, 1.25, F4(0.7, 0.9, 1, 1)); pun(.lumina, undaMica, m.p.x, m.p.y, 0.95 - 0.55 * u, F4(0.5, 0.8, 1, 1) * Float(0.5 * u))
        }
        for (i, s) in l.trageri.enumerated() where s.viu {
            let p = s.p - s.v * inapoi, x = p.x + kx, y = p.y + ky, a = 0.72 * (0.5 + 0.5 * Curba.iesire(s.varsta / 0.05))
            switch s.fel {
            case .rachete: pun(.fx, racheta, x, y, a, a, rot: atan2(-s.v.x, s.v.y), gri(1))
            case .coasa: pun(.fx, coasa, x, y, a * 0.72, a * 0.72, rot: -s.unda * s.varsta * 20, gri(1))
            case .bumerang: pun(.fx, bumerang, x, y, a, a, rot: -s.varsta * 17, gri(1))
            case .gravitatie: pun(.fx, gravit[(Int(ceas * 20) + i) % gravit.count], x, y, 0.5 + 0.35 * Curba.iesire(s.varsta / 0.12), gri(1))
            default: break
            }
        }
        for m in l.meteori where m.viu { let p = meteorulLa(m); pun(.fx, meteorC, p.x, p.y, 0.8, 0.8, rot: ceas * 7, gri(1)) }
        for v in l.vartejuri where v.viu { let u = v.t / Vartej.durata, z = Curba.varf(u, 0.25); pun(.fx, gravit[Int(ceas * 34) % gravit.count], v.p.x + kx, v.p.y + ky, 0.4 + 0.9 * z, gri(min(1, 3 * (1 - u)))) }
        for a in arcuri where a.t < Descarcare.dur {
            // fulgerul își schimbă forma la fiecare două cadre
            let d = a.b - a.a, u = a.t / Descarcare.dur, k = fulger[(a.f + Int(a.t * 30)) % fulger.count], s = clamp(d.length / 46, 0.35, 0.8); pun(.lumina, k, (a.a.x + a.b.x) / 2 + kx, (a.a.y + a.b.y) / 2 + ky, (Int(a.t * 30) + a.f) % 2 == 0 ? s : -s, d.length / 64, rot: atan2(-d.x, d.y), gri(1 - u * u))
        }
        if l.fel == .lancea, l.ultimata.pas == .descarca || l.ultimata.pas == .stinge {
            let t = l.ultimata.pas == .descarca ? l.ultimata.t : Ult.lancea.tine + l.ultimata.t, g = Curba.iesire(t / 0.05) * (1 - Curba.lin((t - 0.18) / 0.5)), x = l.ultimata.tinta.x + kx, y0 = ny + 14 * marime, h = 262 - y0
            if g > 0.01 { var d = Desen(); d.mat = .raza; d.x = x; d.y = y0 + h / 2; d.sx = 104; d.sy = h; d.p = F4(Float(g * 1.25), Float(ceas * 1.8), Float(0.5 + 0.9 * g), 1); d.q = F4(1, 0.72, 0.30, Float(min(1, g * 2))); desene.append(d); pun(.lumina, halo, x, y0, 0.6 * g, F4(1, 0.8, 0.45, 1)); pun(.lumina, linie, x, y0 + h / 2, 1.2 * g, h / 32, gri(g)) }
        }
        if l.fel == .ecou, l.ultimata.pas == .descarca { let f = 0.55 + 0.35 * sin(ceas * 38); for k in [-1.0, 1] { pun(.lumina, holo, nx + k * (3 + 2 * sin(ceas * 21)), ny, marime * 1.04, F4(1, 0.8, 0.4, 1) * Float(f)) } }
        if copie.x > 0.02 {
            // copia de lumină: aceeași navă, numai din energie
            let x = copieP + kx, y = ny, a = copie.x * (0.72 + 0.12 * sin(ceas * 23)); pun(.lumina, holo, x, y, marime, F4(0.35, 0.8, 1, 1) * Float(a)); pun(.lumina, dara, x, y - 17 * marime, 0.9 * marime, 1.4 * marime, F4(0.2, 0.6, 1, 1) * Float(a)); pun(.lumina, haloMic, x, y, 1.5 * marime, F4(0.15, 0.45, 0.8, 1) * Float(a * 0.6))
        }
        if l.laser.activ, l.faza == .lupta || l.faza == .intrare, vazuta > 0, raceala > 0.02 {
            // raza pornește din botul navei și se oprește exact în țintă; cu căldura se îngroașă și se albește
            let q = l.laser, y0 = ny + 14 * marime, h = max(4, q.y + ky - y0), c = Float(q.caldura), g = (0.36 + 0.30 * q.caldura) * raceala * (1 + 0.05 * sin(ceas * 40)); var d = Desen(); d.mat = .raza; d.x = nx; d.y = y0 + h / 2; d.sx = 34; d.sy = h
            d.p = F4(Float(g), Float(ceas * 1.4), 0.75 + 0.35 * c, 0.6); d.q = F4(0.10 + 0.35 * c, 0.85, 0.80 - 0.2 * c, 1); desene.append(d); pun(.lumina, haloMic, nx, y0 + 1, 0.42, F4(0.4, 1, 0.9, 1))
            if let k = q.cot {   // cristalul îndoaie raza: al doilea segment pornește din fața lui
                let v = q.capat - k, L = v.length, m = V2((k.x + q.capat.x) / 2 + kx, (k.y + q.capat.y) / 2 + ky); var e = d; e.x = m.x; e.y = m.y; e.sy = L; e.rot = atan2(-v.x, v.y); desene.append(e); pun(.lumina, haloMic, k.x + kx, k.y + ky, 0.7 + 0.3 * q.caldura, F4(0.6, 1, 1, 1))
                if q.tinta >= 0 { pun(.lumina, haloMic, q.capat.x + kx, q.capat.y + ky, 0.55 + 0.5 * q.caldura, F4(0.7, 1, 0.9, 1)); pun(.lumina, halo, q.capat.x + kx, q.capat.y + ky, 0.12 + 0.16 * q.caldura, F4(0.2, 0.9, 0.7, 1)) }
            } else if q.tinta >= 0 { pun(.lumina, haloMic, nx, q.y + ky, 0.55 + 0.5 * q.caldura + 0.08 * sin(ceas * 47), F4(0.7, 1, 0.9, 1)); pun(.lumina, halo, nx, q.y + ky, 0.12 + 0.16 * q.caldura, F4(0.2, 0.9, 0.7, 1)) }
        }
    }
}
