import Foundation

/// Lumea 3: un val de căldură urcă din stea. Este anunțat 1,8 s, timp în care se văd coloanele răcoroase; cine stă în ele scapă.
/// Valul arde și proiectilele inamice din calea lui, iar cât ține anunțul nimeni nu mai trage: ai de rezolvat o singură problemă.
public struct Caldura: Sendable {
    public static let anunt = 1.8, urca = 0.35, arde = 0.9, stingere = 0.4
    public var viu = false, t = 0.0, loc = [Double](), lat = Caldura.latime
    /// Jumătatea lățimii unei zone sigure.
    public static let latime = 25.0
    public var peste: Bool { viu && t >= Self.anunt && t < Self.anunt + Self.arde }
    /// Cât de sus a ajuns valul.
    public var front: Double { max(0, min(1, (t - Self.anunt) / Self.urca)) * (Ecran.h + 10) }
    /// Zona sigură alunecă încet, doar în lupta cu Tiranul solar.
    var vx = 0.0
    /// Valul se stinge pe loc, de pildă când bossul cade.
    mutating func stinge() { if viu { t = max(t, Self.anunt + Self.arde) } }
    public func sigur(_ x: Double, _ marja: Double = 0) -> Bool { loc.contains { abs($0 - x) < lat - marja } }
}

extension Inamic {
    /// Kiln: ușile stau închise 2,4 s, apoi se deschid 1,9 s; fiecare inamic are ritmul lui.
    var vreaUsi: Bool { (stare == .tine || stare == .tinteste) && (varsta + faza).truncatingRemainder(dividingBy: 4.3) > 2.4 }
    /// Presiunea unui Boiler, 0…1: după 11 s fluieră și varsă totul deodată.
    public static let fierbere = 11.0
}

extension Lupta {
    /// Clipa în care steaua se desprinde: aceeași izbucnire ca la schimbarea fazei.
    mutating func undaSoare(_ p: V2) { evenimente.append(.bossFaza(boss?.faza ?? 2)) }
    /// Cât trece printr-un Kiln închis.
    static let prinUsi = 0.18
    /// Cât stă jarul unui Emberling înainte să se aprindă din nou.
    public static let reaprindere = 3.2
    static let gravitate = 118.0

    /// Pornește un val de căldură cu una sau două zone sigure. Cea mai apropiată se poate atinge fără grabă.
    mutating func pornesteCaldura(_ zone: Int, aluneca: Double = 0) {
        guard !caldura.viu else { return }; let a = clamp(nava.x + (zar.unit() < 0.5 ? -1 : 1) * zar.range(30, 74), 42, Ecran.w - 42); var L = [abs(a - nava.x) < 24 ? clamp(a + (nava.x < Ecran.w / 2 ? 56 : -56), 42, Ecran.w - 42) : a]
        if zone > 1 {
            let d = zar.range(74, 96) * (L[0] < Ecran.w / 2 ? 1 : -1); var b = clamp(L[0] + d, 34, Ecran.w - 34)
            // a doua zonă nu cade peste navă: valul cere mereu o mișcare
            if abs(b - nava.x) < Caldura.latime + 2 { b = clamp(L[0] - d, 34, Ecran.w - 34) }; L.append(b)
        }
        caldura = Caldura(viu: true, t: 0, loc: L); caldura.vx = L[0] < Ecran.w / 2 ? aluneca : -aluneca; evenimente.append(.caldura(false))
    }
    mutating func pasCaldura(_ dt: Double) {
        if !caldura.viu {
            guard faza == .lupta, boss == nil, let p = nivel.caldura, valUrmator > 0, valUrmator < nivel.valuri.count || viiInVal > 3 else { return }
            caldura.t -= dt; if caldura.t < -p { pornesteCaldura(nivel.nr % 25 < 13 && runda == nil ? 2 : 1) }; return
        }
        let inainte = caldura.t; caldura.t += dt; if caldura.vx != 0, caldura.t > 0.5 { let x = caldura.loc[0] + caldura.vx * dt; caldura.loc[0] = clamp(x, 34, Ecran.w - 34) }
        if inainte < Caldura.anunt, caldura.t >= Caldura.anunt { evenimente.append(.caldura(true)) }
        if caldura.peste {
            let f = caldura.front; for i in gloante.indices where gloante[i].viu && gloante[i].p.y < f && !caldura.sigur(gloante[i].p.x) { gloante[i].viu = false; if gloante[i].p.y > 30 { evenimente.append(.ars(gloante[i].p)) } }
            if f > Ecran.navaY, caldura.t < Caldura.anunt + Caldura.arde - 0.1, !caldura.sigur(nava.x, 2) { loveste(V2(nava.x, Ecran.navaY - 4)) }
        }
        if caldura.t >= Caldura.anunt + Caldura.arde + Caldura.stingere || faza == .victorie || faza == .infrangere { caldura.viu = false; caldura.t = 0 }
    }
    /// Cât ține anunțul și valul, inamicii își țin focul.
    var focOprit: Bool { caldura.viu && caldura.t > 0.35 && caldura.t < Caldura.anunt + Caldura.arde - 0.2 }

    /// Un jar aruncat în arc: urcă puțin și cade la `x`, după `t` secunde.
    mutating func arunca(_ p: V2, la x: Double, dupa t: Double) { let g = Self.gravitate; trageInamic(p, V2((x - p.x) / t, (Ecran.navaY - p.y + 0.5 * g * t * t) / t), greu: true, cade: g) }
    /// Cinder: doi jari, unul spre navă și unul alături.
    mutating func trageCenusa(_ e: Inamic) {
        let s = zar.unit() < 0.5 ? -1.0 : 1.0; for (k, d) in [0.0, s * zar.range(40, 62)].enumerated() { arunca(e.p, la: clamp(nava.x + d, 16, Ecran.w - 16), dupa: 2.1 + 0.25 * Double(k)) }; evenimente.append(.focInamic(e.p))
    }
    /// Emberling: prima moarte îl lasă jar. Dacă nu este lovit din nou, se aprinde la loc, o singură dată.
    mutating func devineJar(_ i: Int) -> Bool {
        guard cat.inamici[inamici[i].tip].fel == "jaratic", !inamici[i].renascut else { return false }
        inamici[i].renascut = true; inamici[i].jar = Self.reaprindere; inamici[i].viataMax *= 0.55; inamici[i].viata = inamici[i].viataMax; inamici[i].lovit = 99; if inamici[i].stare == .tinteste { inamici[i].stare = .tine; inamici[i].t = 0 }; evenimente.append(.jar(inamici[i].p, false)); return true
    }
    /// Boilerul varsă presiunea: un inel de proiectile care coboară, cu goluri late între ele.
    mutating func varsa(_ i: Int) {
        let p = inamici[i].p; inamici[i].presiune = 0; evenimente.append(.pocnet(p)); evenimente.append(.focInamic(p)); for k in 0..<7 { let a = -.pi * (0.10 + 0.8 * Double(k) / 6); trageInamic(p, V2(cos(a), sin(a)) * 66) }
    }
    /// Doborât sub presiune, explodează între ai lui: cu cât ai așteptat mai mult, cu atât mai tare.
    mutating func explodeaza(_ e: Inamic) {
        guard e.presiune > 0.35, adancime < 4 else { return }; adancime += 1; evenimente.append(.pocnet(e.p))
        for k in inamici.indices where inamici[k].expus && (inamici[k].p - e.p).length < 30 + 26 * e.presiune { raneste(k, 7 * e.presiune * nivel.viata, inamici[k].p) }; adancime -= 1
    }
}
