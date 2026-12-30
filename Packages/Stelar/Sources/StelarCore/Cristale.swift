import Foundation

/// Lumea 2: un cristal înalt care plutește între navă și formații. Fețele lui înclinate reflectă orice proiectil:
/// salvele navei pleacă în evantai spre margini, iar gloanțele inamice sunt aruncate în lături, așa că sub el e adăpost.
public struct Cristal: Sendable {
    public var viu = false, p = V2.zero, loc = V2.zero, leagan = 0.0, faza = 0.0, t = 0.0, pleaca = 0.0
    /// Secunde de la ultima reflexie și partea lovită: fața aceea se aprinde.
    public var lovit = 9.0, parte = 1.0
    /// Crescut de bossul final: rămâne până la capătul luptei cu el.
    public var alBossului = false
    /// Jumătățile formei: un romb înalt, deci o salvă dreaptă pleacă la vreo 41° față de verticală.
    public static let w = 9.0, h = 24.0, sosire = 1.6
    /// Cât se lărgește forma pentru raza proiectilului.
    @inline(__always) func atinge(_ q: V2, _ r: Double) -> Bool { abs(q.x - p.x) / (Self.w + r) + abs(q.y - p.y) / (Self.h + r * 1.6) < 1 }
    /// Normala feței din dreptul punctului `q`.
    @inline(__always) func fata(_ q: V2) -> V2 { V2((q.x < p.x ? -1 : 1) / Self.w, (q.y < p.y ? -1 : 1) / Self.h).unit }
    /// Viteza după reflexie, sau nimic dacă proiectilul deja se îndepărtează de față.
    @inline(__always) func reflecta(_ q: V2, _ v: V2) -> V2? { let n = fata(q), k = v.x * n.x + v.y * n.y; return k < 0 ? v - n * (2 * k) : nil }
}

extension Lupta {
    public static let maxCristale = 3
    /// Cristalele nivelului, așezate la fel la fiecare încercare. Între ele rămân mereu coloane libere pentru tras.
    mutating func punCristale() {
        let n = min(Self.maxCristale, nivel.cristale ?? 0); guard n > 0 else { return }; var z = Zar(UInt64(nivel.nr) &* 6151 &+ 3)
        for i in 0..<n {
            let x = Ecran.w / 2 + (Double(i) - Double(n - 1) / 2) * (n == 2 ? 84 : 58), y = 92 + (n == 3 && i == 1 ? 12 : 0) + z.range(-3, 3)
            cristale[i] = Cristal(viu: true, p: V2(x, Ecran.h + 40), loc: V2(x, y), leagan: n == 1 ? 58 : n == 2 ? 24 : 13, faza: z.range(0, 2 * .pi), t: -0.35 * Double(i))
        }
    }
    /// Inima Centurii își ridică propriile cristale: de atunci și ultima luptă se dă cu reflexii.
    mutating func cresteCristale() {
        for i in 0..<2 { let x = Ecran.w / 2 + (i == 0 ? -52.0 : 52); cristale[i] = Cristal(viu: true, p: V2(x, Ecran.h + 40), loc: V2(x, 92), leagan: 16, faza: Double(i) * .pi, t: -0.25 * Double(i), alBossului: true); evenimente.append(.cristalNou(V2(x, 150))) }
    }
    mutating func pasCristale(_ dt: Double) {
        guard cristale[0].viu || cristale[1].viu || cristale[2].viu else { return }
        for i in cristale.indices where cristale[i].viu {
            var c = cristale[i]; c.t += dt; c.lovit += dt; if (boss != nil && !(c.alBossului && boss!.pas == .lupta)) || faza == .victorie { c.pleaca += dt }
            let k = Curba.iesire(c.t / Cristal.sosire)
            c.p = V2(c.loc.x + sin(c.t * 0.42 + c.faza) * c.leagan, mix(Ecran.h + 40, c.loc.y, k) + sin(c.t * 0.9 + c.faza) * 2.5 + 215 * Curba.intrare(c.pleaca / 1.3))
            if c.pleaca >= 1.3 { c.viu = false }; cristale[i] = c
        }
    }
    /// Unde pleacă un proiectil aflat la `p`, dacă a atins un cristal.
    mutating func reflexie(_ p: V2, _ v: V2, _ r: Double) -> V2? {
        for i in cristale.indices where cristale[i].viu && cristale[i].atinge(p, r) {
            guard let q = cristale[i].reflecta(p, v) else { continue }
            if cristale[i].lovit > 0.05 { evenimente.append(.reflexie(p, i)) }; cristale[i].lovit = 0; cristale[i].parte = p.x < cristale[i].p.x ? -1 : 1; return q
        }
        return nil
    }
    /// Raza laserului: cristalul de deasupra navei și înălțimea la care îl atinge.
    func cristalInRaza(_ x: Double, _ sub: Double) -> (Int, Double)? {
        var bun: (Int, Double)?; for i in cristale.indices where cristale[i].viu { let c = cristale[i], u = abs(x - c.p.x) / Cristal.w; guard u < 1 else { continue }; let y = c.p.y - Cristal.h * (1 - u); if y < sub, y < bun?.1 ?? 1e9 { bun = (i, y) } }; return bun
    }
}
