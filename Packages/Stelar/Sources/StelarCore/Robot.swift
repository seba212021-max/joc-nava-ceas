import Foundation

/// Jucător simulat: vede pericolele abia după 250 ms, are viteză de mână limitată și greșește după îndemânare.
public struct Robot: Sendable {
    public enum Fel: String, CaseIterable, Sendable { case incepator, mediu, bun }
    static let reactie = 0.25
    public let fel: Fel
    let vitezaMax: Double, tremur: Double, atentie: Double, orizont: Double
    var zar: Zar, tinta = Ecran.w / 2, pana = 0.0, v = 0.0
    public init(_ f: Fel, seed: UInt64 = 1) {
        fel = f; zar = Zar(seed &+ 77)
        switch f {
        case .incepator: vitezaMax = 150; tremur = 9; atentie = 0.68; orizont = 0.7
        case .mediu: vitezaMax = 230; tremur = 5; atentie = 0.86; orizont = 1.0
        case .bun: vitezaMax = 330; tremur = 2; atentie = 0.985; orizont = 1.3
        }
    }
    /// Cât de rău este să fii la `x`, plecând din `x0`, după ce se vede acum.
    private func pericol(_ l: Lupta, _ x: Double, _ x0: Double) -> Double {
        var d = 0.0; let y = Ecran.navaY, iute = l.nivel.iute ?? 1
        func loc(_ t: Double) -> Double { let m = vitezaMax * t * 0.85; return abs(x - x0) <= m ? x : x0 + (x > x0 ? m : -m) }
        for (k, g) in l.gloante.enumerated() where g.viu && g.varsta > Self.reactie && (g.v.y < 0 && g.sta <= 0 || g.cade > 0) {
            if Double((k &* 37 &+ l.tick / 40 &* 11) % 100) / 100 > atentie { continue }
            let t = (g.cade > 0 ? (g.v.y + (g.v.y * g.v.y + 2 * g.cade * max(0, g.p.y - y)).squareRoot()) / g.cade : (g.p.y - y) / -g.v.y) / iute; guard t > -0.12, t < orizont + 0.6 else { continue }
            let q = abs(g.p.x + (g.v.x * iute + l.maree.trage * Maree.gloante) * t - loc(max(0, t))); if q < 12 { d += (q < 8 ? 60 : 9) / (0.35 + max(0, t)) }
        }
        for c in l.coloane where c.viu && c.t > Self.reactie && c.t < c.anunt + c.tine { let q = abs(c.x - loc(max(0, c.anunt - c.t))); if q < c.latime / 2 + 8 { d += 150 }
            // raza care se mișcă: tot drumul pe care îl mai are de făcut este periculos
            if c.vx != 0 { let capat = c.x + c.vx * (c.anunt + c.tine - max(c.t, c.anunt)); if x > min(c.x, capat) - 24, x < max(c.x, capat) + 24 { d += 40 + abs(x - capat) * 0.4 } } }
        // valul de căldură: doar coloanele răcoroase sunt bune, cea mai apropiată întâi
        if l.caldura.viu, l.caldura.t > Self.reactie + (1 - atentie) * 1.2, l.caldura.t < Caldura.anunt + Caldura.arde { let q = l.caldura.loc.map { abs($0 - x) }.min()!; if q > 17 { d += 130 + q } }
        for e in l.inamici where e.viu {
            guard e.stare == .plonjeaza || e.stare == .atac || (e.stare == .tinteste && l.cat.inamici[e.tip].fel == "kamikaze" && e.t > Self.reactie) else { continue }
            if e.stare == .plonjeaza, e.t / e.durata > 0.6 { continue }
            let vx = (e.p.x - e.pp.x) * 60, vy = min(-30, (e.p.y - e.pp.y) * 60), t = clamp((e.p.y - y) / -vy, 0, 1.2); guard e.p.y > 10 else { continue }
            let q = abs(e.p.x + vx * t * 0.7 - loc(t)); if q < 19 { d += (q < 13 ? 70 : 12) / (0.4 + t) }
        }
        return d
    }
    /// Deplasarea pentru acest pas și dacă atinge ecranul.
    public mutating func pas(_ l: Lupta) -> (dx: Double, atinge: Bool) {
        let dt = Lupta.dt, x0 = l.nava.x; pana -= dt; var tap = false
        if pana <= 0 {
            pana = fel == .bun ? 0.05 : fel == .mediu ? 0.08 : 0.13
            var best = 1e18, bx = x0, x = Ecran.margine
            while x <= Ecran.w - Ecran.margine {
                var c = pericol(l, x, x0) + abs(x - x0) * 0.012
                var tinteste = 40.0; for e in l.inamici where e.expus && e.p.y > 80 { tinteste = min(tinteste, abs(e.p.x + (e.p.x - e.pp.x) * 18 - x) + (Ecran.h - e.p.y) * 0.03 + (e.ascuns ? 14 : 0)) }
                if let b = l.boss, b.pas == .lupta { tinteste = min(tinteste, max(0, abs(b.p.x - x) - 20)); for i in b.piese.indices where b.piese[i] > 0 && !b.inSpate(i) { tinteste = min(tinteste, max(0, abs(b.poz(i).x - x) - 8)) } }
                for q in l.prada where q.viu && q.p.y < 150 { tinteste = min(tinteste, abs(q.p.x - x) * 0.8 + (q.bonus == nil ? 4 : 0)) }
                for k in l.cristale where k.viu && abs(k.p.x - x) < Cristal.w - 1 { tinteste += 22 }      // salvele trase drept în cristal pleacă în lături
                c += tinteste * 0.12; if c < best { best = c; bx = x }; x += 4
            }
            tinta = bx + zar.range(-tremur, tremur)
            if l.ultimataGata, l.faza == .lupta {
                let col = l.fel == .nova || l.fel == .lancea; var n = 0, g = 0; for e in l.inamici where e.expus && e.p.y > 90 { if !col || abs(e.p.x - x0) < 34 { n += 1 } }; for q in l.gloante where q.viu && (q.p - V2(x0, Ecran.navaY)).length < 80 { g += 1 }
                let b = l.boss.map { $0.pas == .lupta && (!col || abs($0.p.x - x0) < 40) } ?? false
                let vrea = switch l.fel { case .puls: g >= 2; case .fenix: false; case .lancea, .supernova: l.nivel.boss == nil ? n >= (col ? 2 : 7) : b; case .timp: g >= 2 || n >= 7; default: n >= (col ? 2 : 5) || b }
                tap = vrea && zar.unit() < (fel == .incepator ? 0.05 : 0.2)
            }
        }
        // mâna accelerează și frânează; nu sare
        let vrea = clamp((tinta - x0) * 14, -vitezaMax, vitezaMax); v += clamp(vrea - v, -vitezaMax * 9 * dt, vitezaMax * 9 * dt)
        return (v * dt, tap)
    }
    /// O rundă Endless întreagă, cel mult 40 de minute. Puterile sunt alese la întâmplare: un jucător nu știe din prima care este bună.
    public static func endless(_ f: Fel, seed s: UInt64, echipare e: Echipare = Echipare(), nivel n: Int = 6) -> Lupta {
        var l = Lupta(runda: Runda(samanta: s, echipare: e, nivel: n)), r = Robot(f, seed: s), z = Zar(s &+ 9)
        while l.faza != .infrangere, l.timp < 2400 { let a = r.pas(l); l.muta(a.dx); if a.atinge { l.atinge() }; if l.faza == .alegere { l.alege(z.below(3)) }; l.pas(); l.evenimente.removeAll(keepingCapacity: true) }; return l
    }
    /// Un nivel jucat până este câștigat, cu inima în plus pe care jocul o oferă după trei înfrângeri la rând: câte încercări și cât a durat victoria. După 12 încercări renunță.
    public static func panaCastiga(nivel n: Int, _ f: Fel, seed: UInt64, echipare e: Echipare) -> (incercari: Int, timp: Double, gata: Bool) {
        var e = e; for k in 1...12 { e.ajutor = k > 3; let r = joaca(nivel: n, f, seed: seed &* 50 &+ UInt64(k), echipare: e, limita: 600); if r.victorie { return (k, r.timp, true) } }; return (12, 600, false)
    }
    public static func joaca(nivel: Int, _ f: Fel, seed: UInt64 = 1, echipare: Echipare = Echipare(), limita: Double = 200, cat: Catalog = .comun, fiecare: ((Lupta) -> Void)? = nil) -> Rezultat {
        var l = Lupta(nivel: nivel, echipare: echipare, cat: cat, seed: seed &* 131 &+ UInt64(nivel)), r = Robot(f, seed: seed)
        while l.timp < limita {
            let a = r.pas(l); l.muta(a.dx); if a.atinge { l.atinge() }; l.pas(); fiecare?(l); l.evenimente.removeAll(keepingCapacity: true)
            if l.faza == .victorie || l.faza == .infrangere { break }
        }
        for _ in 0..<120 where l.faza == .victorie { l.pas(); l.evenimente.removeAll(keepingCapacity: true) }
        return l.rezultat
    }
}
