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
        default: break
        }
    }
    static func sunetTir(_ a: Arma) -> (String, Float) { switch a { case .impuls: ("tir", 0.32); case .evantai: ("evantai", 0.34); case .laser: ("laser", 0.26); case .rachete: ("racheta", 0.4); case .plasma: ("plasma_tir", 0.5); case .arc: ("arc", 0.38); case .bumerang: ("bumerang", 0.42); case .gravitatie: ("gravit", 0.5) } }
    static func lumina(_ a: Arma) -> SIMD3<Float> { switch a { case .evantai, .plasma: SIMD3(0.25, 1, 0.65); case .gravitatie: violet; default: albastru } }

    func tirul(_ kx: Double, _ ky: Double, _ nx: Double, _ ny: Double) {
        let l = lupta, inapoi = Lupta.dt * (1 - alfa)
        for (i, s) in l.trageri.enumerated() where s.viu {
            let p = s.p - s.v * inapoi, x = p.x + kx, y = p.y + ky, a = Curba.iesire(s.varsta / 0.05), r = atan2(-s.v.x, s.v.y)
            switch l.arma {
            case .impuls, .arc, .laser: pun(.lumina, tir, x, y, 0.74, gri(a))
            case .evantai: pun(.lumina, aschie, x, y, 0.78, 0.78, rot: r, gri(a))
            case .rachete:
                let f = s.v.unit, q = p - f * 9; pun(.lumina, dara, q.x - f.x * 6 + kx, q.y - f.y * 6 + ky, 0.34, 1.1, rot: r, F4(0.15, 0.5, 1, 1) * 0.8); pun(.lumina, haloMic, q.x + kx, q.y + ky, 0.30 + 0.05 * sin(ceas * 50 + Double(i)), F4(0.55, 0.85, 1, 1)); pun(.fx, racheta, x, y, 0.72 * (0.5 + 0.5 * a), 0.72 * (0.5 + 0.5 * a), rot: r, gri(1))
            case .plasma: let k = plasmaG[(Int(ceas * 24) + i) % plasmaG.count], z = 0.55 + 0.35 * Curba.iesire(s.varsta / 0.12); pun(.lumina, dara, x, y - 11, 0.95, 1.5, F4(0.08, 0.75, 0.45, 1) * 0.6); pun(.lumina, k, x, y, z, gri(1))
            case .bumerang: pun(.lumina, haloMic, x, y, 0.8, F4(0.2, 0.55, 1, 1) * 0.55); pun(.fx, bumerang, x, y, 0.72 * (0.5 + 0.5 * a), 0.72 * (0.5 + 0.5 * a), rot: -s.varsta * 17, gri(1))
            case .gravitatie: pun(.lumina, haloMic, x, y, 1.1, Self.f4(Self.violet) * 0.6); pun(.fx, gravit[(Int(ceas * 20) + i) % gravit.count], x, y, 0.5 + 0.35 * Curba.iesire(s.varsta / 0.12), gri(1))
            }
        }
        for v in l.vartejuri where v.viu { let u = v.t / Vartej.durata, z = Curba.varf(u, 0.25); pun(.fx, gravit[Int(ceas * 34) % gravit.count], v.p.x + kx, v.p.y + ky, 0.4 + 0.9 * z, gri(min(1, 3 * (1 - u)))) }
        for a in arcuri where a.t < Descarcare.dur {
            // fulgerul își schimbă forma la fiecare două cadre
            let d = a.b - a.a, u = a.t / Descarcare.dur, k = fulger[(a.f + Int(a.t * 30)) % fulger.count], s = clamp(d.length / 46, 0.35, 0.8); pun(.lumina, k, (a.a.x + a.b.x) / 2 + kx, (a.a.y + a.b.y) / 2 + ky, (Int(a.t * 30) + a.f) % 2 == 0 ? s : -s, d.length / 64, rot: atan2(-d.x, d.y), gri(1 - u * u))
        }
        if l.laser.activ, l.faza == .lupta || l.faza == .intrare, vazuta > 0, raceala > 0.02 {
            // raza pornește din botul navei și se oprește exact în țintă; cu căldura se îngroașă și se albește
            let q = l.laser, y0 = ny + 14 * marime, h = max(4, q.y + ky - y0), c = Float(q.caldura), g = (0.36 + 0.30 * q.caldura) * raceala * (1 + 0.05 * sin(ceas * 40)); var d = Desen(); d.mat = .raza; d.x = nx; d.y = y0 + h / 2; d.sx = 34; d.sy = h
            d.p = F4(Float(g), Float(ceas * 1.4), 0.75 + 0.35 * c, 0.6); d.q = F4(0.10 + 0.35 * c, 0.85, 0.80 - 0.2 * c, 1); desene.append(d); pun(.lumina, haloMic, nx, y0 + 1, 0.42, F4(0.4, 1, 0.9, 1))
            if q.tinta >= 0 { pun(.lumina, haloMic, nx, q.y + ky, 0.55 + 0.5 * q.caldura + 0.08 * sin(ceas * 47), F4(0.7, 1, 0.9, 1)); pun(.lumina, halo, nx, q.y + ky, 0.12 + 0.16 * q.caldura, F4(0.2, 0.9, 0.7, 1)) }
        }
    }
}
