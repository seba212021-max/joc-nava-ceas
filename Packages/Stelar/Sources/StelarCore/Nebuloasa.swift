import Foundation

/// Lumea 4: un banc de ceață vie. Ascunde inamicii din el, se rărește când tragi prin el și crește la loc când îl lași în pace.
/// Proiectilele nu se ascund niciodată: se văd mereu deasupra ceții.
public struct Nor: Sendable {
    public var viu = false, p = V2.zero, loc = V2.zero, rx = Nor.lat, ry = Nor.inalt, t = 0.0, leagan = 0.0, faza = 0.0
    /// Cât de des este, 0…1; `lovit` = de când nu mai trage nimeni prin el; `viata` = câte secunde ține norul lăsat de un Puffer.
    public var des = 0.0, lovit = 99.0, pleaca = 0.0, viata = 1e9
    /// Ceața Nebuloasei Vii apără bossul: ce trece prin ea lovește mult mai slab.
    public var alBossului = false
    var plin = false
    public static let lat = 46.0, inalt = 27.0, sosire = 1.4
    /// Cât acoperă locul `q`, 0…1: plin în mijloc, moale la margine.
    @inline(__always) public func acopera(_ q: V2) -> Double { let x = (q.x - p.x) / rx, y = (q.y - p.y) / ry, d = x * x + y * y; return d >= 1 ? 0 : des * min(1, (1 - d) * 2.2) }
}

extension Inamic {
    /// Nu se vede decât ca o umbră cu ochi aprinși; armele care își caută singure ținta îl lasă la urmă.
    public var ascuns: Bool { ceata > 0.5 }
    /// În cât timp se umflă un Puffer până la capăt.
    static let umflare = 9.0
    /// Cine se pregătește să tragă, plonjează sau tocmai a fost lovit iese la vedere.
    var seArata: Bool { stare == .tinteste || stare == .plonjeaza || stare == .atac || lovit < 0.35 }
}

extension Lupta {
    /// Trei nori ai nivelului sau ai bossului și trei lăsați de Pufferi.
    public static let maxNori = 6
    /// Cât mai trece printr-un nor al bossului, și cât simte un Lurker scufundat ori unul rămas fără nor.
    static let prinCeata = 0.3, scufundat = 0.45, dezgolit = 1.5

    /// Norii nivelului, așezați la fel la fiecare încercare; între ei rămâne loc liber.
    mutating func punNori() {
        for i in nori.indices { nori[i].viu = false }
        let n = min(3, nivel.nori ?? 0); guard n > 0 else { return }; var z = Zar(UInt64(nivel.nr) &* 4801 &+ 7)
        for i in 0..<n {
            let x = Ecran.w / 2 + (Double(i) - Double(n - 1) / 2) * (n == 2 ? 92 : 66), y = 164 + (i % 2 == 0 ? 8 : -12) + z.range(-4, 4)
            nori[i] = Nor(viu: true, p: V2(x, y), loc: V2(x, y), rx: n == 1 ? 56 : n == 2 ? Nor.lat : 38, ry: n == 1 ? 30 : n == 2 ? Nor.inalt : 25, t: -0.3 * Double(i), leagan: n == 1 ? 40 : n == 2 ? 20 : 11, faza: z.range(0, 2 * .pi))
        }
    }
    /// Un nor mic rămas în urma unui Puffer: cu cât era mai umflat, cu atât mai mare.
    mutating func lasaNor(_ p: V2, _ u: Double) {
        let k = nori.indices.dropFirst(3).first { !nori[$0].viu } ?? 3
        nori[k] = Nor(viu: true, p: p, loc: p, rx: 22 + 14 * u, ry: 17 + 8 * u, t: Nor.sosire - 0.35, leagan: 3, faza: p.x, viata: 5 + 3 * u); evenimente.append(.nor(p))
    }
    /// Nebuloasa Vie se învelește: de acum tragi întâi prin ceață, apoi în ea.
    mutating func cresteNori() {
        for i in 0..<3 { let x = Ecran.w / 2 + Double(i - 1) * 62, y = i == 1 ? 146.0 : 166; nori[i] = Nor(viu: true, p: V2(x, y), loc: V2(x, y), rx: 42, ry: 26, t: -0.2 * Double(i), leagan: 24, faza: Double(i) * 2.1, alBossului: true); evenimente.append(.nor(V2(x, y))) }
    }
    mutating func pasNori(_ dt: Double) {
        var este = false; for n in nori where n.viu { este = true; break }
        if este {
            for i in nori.indices where nori[i].viu {
                var n = nori[i]; n.t += dt; n.lovit += dt
                if n.t > n.viata || faza == .victorie || (boss != nil && !(n.alBossului && boss!.pas != .mort)) { n.pleaca += dt }
                n.p = V2(n.loc.x + sin(n.t * 0.35 + n.faza) * n.leagan, n.loc.y + sin(n.t * 0.62 + n.faza * 1.7) * 4)
                if n.pleaca > 0 { n.des = max(0, n.des - dt / 1.1); if n.des <= 0 { n.viu = false } }
                else if n.t > 0, n.lovit > (n.alBossului ? 2.4 : 1.3) || !n.plin { n.des = min(1, n.des + dt * (n.plin ? 0.16 : 1 / Nor.sosire)); if n.des >= 1 { n.plin = true } }
                nori[i] = n
            }
        }
        for i in inamici.indices where inamici[i].viu {
            if !este, inamici[i].ceata <= 0 { continue }
            let vrea = inamici[i].seArata ? 0 : acoperire(inamici[i].p); inamici[i].ceata += clamp(vrea - inamici[i].ceata, -dt / 0.18, dt / 0.3)
        }
    }
    /// Cât de acoperit este locul `p` de cel mai des nor de deasupra lui.
    public func acoperire(_ p: V2) -> Double { var a = 0.0; for n in nori where n.viu { a = max(a, n.acopera(p)) }; return a }
    /// Tot ce trece prin nor îl rărește; `cat` = cât dintr-un nor întreg.
    mutating func rareste(_ p: V2, _ cat: Double) { for i in nori.indices where nori[i].viu && nori[i].des > 0.02 && nori[i].acopera(p) > 0.02 { subtiaza(i, cat) } }
    mutating func subtiaza(_ i: Int, _ cat: Double) {
        let inainte = nori[i].des; nori[i].des = max(0, inainte - cat); nori[i].lovit = 0; nori[i].plin = true; if inainte >= 0.2, nori[i].des < 0.2 { evenimente.append(.risipit(nori[i].p, i)) }
    }
    /// Unda unei ultimate împrăștie toată ceața.
    mutating func imprastieNorii() { for i in nori.indices where nori[i].viu && nori[i].des > 0 { subtiaza(i, 1); nori[i].lovit = -2 } }

    /// Locul unui Lurker: în cel mai apropiat nor. Fără niciun nor, rămâne unde este.
    mutating func cautaNor(_ e: inout Inamic, _ i: Int, _ dt: Double) {
        var best = 1e9, k = -1; for n in 0..<3 where nori[n].viu && nori[n].pleaca <= 0 { let d = (nori[n].p - e.loc).length; if d < best { best = d; k = n } }
        guard k >= 0 else { return }; let n = nori[k], u = V2(n.p.x + Double(i % 3 - 1) * n.rx * 0.5, n.p.y + (i % 2 == 0 ? 5 : -5)) - e.loc; e.loc = e.loc + u.unit * min(u.length, 46 * dt)
    }
    /// Drumul tiparilor: un opt culcat peste toată partea de sus, fiecare pe urma celui din față.
    func drumTipar(_ e: Inamic) -> V2 { let w = timp * 0.78 - e.faza * 0.33 + Double(e.val) * 1.3; return V2(Ecran.w / 2 + sin(w) * 82, 169 + sin(w * 2) * 20) }
    /// Doar capul șirului trage; dacă îl dobori, următorul îi ia locul.
    func capDeSir(_ i: Int) -> Bool { let e = inamici[i]; for k in inamici.indices where k != i && inamici[k].viu && inamici[k].tip == e.tip && inamici[k].val == e.val && inamici[k].faza < e.faza { return false }; return true }

    /// Jelly: doi stropi care coboară unduind, în oglindă.
    mutating func trageUnduit(_ o: V2, _ v: Double) { for s in [-1.0, 1] { trageInamic(V2(o.x + s * 4, o.y), V2(s * 7, -v), unda: s * 44, ritm: 3.0) } }
    /// Puffer: un spor care se leagănă pe loc, luminează, apoi pornește.
    mutating func trageSpor(_ o: V2, _ v: Double) { let s = o.x < Ecran.w / 2 ? 1.0 : -1.0, q = V2(clamp(o.x + s * 20, 12, Ecran.w - 12), max(112, o.y - 24)); trageInamic(o, (q - o) * 1.78, greu: true, sta: 1.25, apoi: (V2(nava.x, Ecran.navaY) - q).unit * v) }
}
