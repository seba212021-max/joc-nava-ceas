import Foundation

/// Straja: un inel de pază cu două brațe-tun. Brațele se pot rupe; fiecare braț rupt scoate o rază din luptă.
public struct Boss: Sendable {
    public enum Pas: Sendable { case intra, lupta, mort }
    public let tip: TipBoss
    public var p = V2(Ecran.w / 2, 300), pp = V2(Ecran.w / 2, 300), pas = Pas.intra, t = 0.0, viata: Double, viataMax: Double, faza = 0
    public var arde = 0.0
    public var brate = [0.0, 0.0], bratMax = 1.0, lovit = 99.0, bratLovit = [99.0, 99.0]
    public var atac = "", tAtac = 0.0, indice = 0, pauza = 1.2, gol = 104.0, salva = 0
    /// Deschiderea miezului, 0…1: crește când pregătește un atac.
    public var incarca = 0.0
    public static let raza = 30.0, brat = V2(47, -8), razaBrat = 13.0
    init(_ t: TipBoss, viata k: Double) { tip = t; viata = t.viata * k; viataMax = viata; bratMax = t.brat * k; brate = [bratMax, bratMax] }
    public func pozBrat(_ i: Int) -> V2 { V2(p.x + (i == 0 ? -1 : 1) * Self.brat.x, p.y + Self.brat.y) }
    func atins(_ q: V2) -> Bool {
        guard pas == .lupta else { return false }
        for i in 0..<2 where brate[i] > 0 { let b = pozBrat(i); if abs(q.x - b.x) < Self.razaBrat, abs(q.y - b.y) < 20 { return true } }
        return (q - p).length < Self.raza
    }
    /// Unde taie bossul o rază verticală de la x, dacă îl atinge.
    func raza(_ x: Double, _ w: Double) -> V2? {
        guard pas == .lupta else { return nil }
        for i in 0..<2 where brate[i] > 0 { let b = pozBrat(i); if abs(x - b.x) < Self.razaBrat + w * 0.6 { return V2(b.x, b.y - 12) } }
        return abs(x - p.x) < Self.raza + w * 0.5 ? V2(clamp(x, p.x - 22, p.x + 22), p.y - 22) : nil
    }
}

extension Lupta {
    mutating func ranesteBoss(_ d: Double, _ at: V2) {
        guard boss != nil, boss!.pas == .lupta else { return }
        for i in 0..<2 where boss!.brate[i] > 0 {
            let b = boss!.pozBrat(i)
            if abs(at.x - b.x) < Boss.razaBrat + 1 {
                boss!.brate[i] -= d; boss!.bratLovit[i] = 0; evenimente.append(.lovit(at))
                if boss!.brate[i] <= 0 { boss!.brate[i] = 0; inghet = max(inghet, 4); adaugaScor(600 * multiplicator); plateste(2.5, la: b, bucati: 4); evenimente.append(.piesaRupta(b, i)); for k in coloane.indices where coloane[k].brat == i && !coloane[k].activa { coloane[k].viu = false } }
                return
            }
        }
        boss!.viata -= d; boss!.lovit = 0; evenimente.append(.lovit(at))
        if boss!.viata <= 0 {
            boss!.viata = 0; boss!.pas = .mort; boss!.t = 0; inghet = max(inghet, 4); distruse += 1; adaugaScor(3000 * multiplicator); plateste(9, la: boss!.p, bucati: 12); curataGloante(); for i in coloane.indices { coloane[i].viu = false }
            evenimente.append(.bossDistrus(boss!.p))
        } else if boss!.faza == 0, boss!.viata < boss!.viataMax * 0.5 {
            boss!.faza = 1; boss!.indice = 0; boss!.atac = ""; boss!.incarca = 0; boss!.pauza = 1.5; curataGloante(); evenimente.append(.bossFaza(1))
        }
    }
    mutating func pasBoss(_ dt: Double) {
        guard var b = boss else { return }; b.pp = b.p; b.t += dt; b.lovit += dt; b.bratLovit[0] += dt; b.bratLovit[1] += dt; defer { boss = b }
        switch b.pas {
        case .intra: b.p.y = mix(306, 174, Curba.iesire(b.t / 1.5)); if b.t > 1.6 { b.pas = .lupta; b.t = 0 }
        case .mort: b.p.y -= 5 * dt
        case .lupta:
            let w = b.t * (b.faza == 0 ? 0.62 : 0.8); let want = V2(Ecran.w / 2 + sin(w) * 36 * min(1, b.t / 2), 174 + sin(w * 2) * 5)
            b.p = b.p + (want - b.p) * min(1, dt * 5)
            guard faza == .lupta else { return }
            if b.atac.isEmpty {
                b.incarca = max(0, b.incarca - dt * 3); b.pauza -= dt
                if b.pauza <= 0 {
                    let l = b.tip.faze[b.faza]; b.atac = l[b.indice % l.count]; b.indice += 1; b.tAtac = 0; b.salva = 0
                    if b.atac == "lance", b.brate[0] <= 0, b.brate[1] <= 0 { b.atac = "evantai" }
                    if b.atac == "perdea" { b.gol = clamp(nava.x + zar.range(-70, 70), 34, Ecran.w - 34) }
                    evenimente.append(.bossPregateste(b.atac))
                }
                return
            }
            b.tAtac += dt; let t = b.tAtac; b.incarca = min(1, b.incarca + dt / 0.7); let gura = V2(b.p.x, b.p.y - 24)
            func gata() { b.atac = ""; b.pauza = b.tip.pauze[b.faza] }
            switch b.atac {
            case "evantai":
                let n = b.faza == 0 ? 3 : 4
                if b.salva < n, t >= 0.75 + Double(b.salva) * 0.62 {
                    let to = atan2(Ecran.navaY - gura.y, nava.x - gura.x), m = b.salva % 2 == 0 ? 5 : 4
                    for i in 0..<m { let a = to + (Double(i) - Double(m - 1) / 2) * 0.29; trageInamic(gura, V2(cos(a), sin(a)) * 88) }
                    b.salva += 1; evenimente.append(.focInamic(gura))
                }
                if t > 0.75 + Double(n) * 0.62 { gata() }
            case "perdea":
                // un rând de proiectile cu o poartă largă, arătată din timp
                if b.salva < 2, t >= 0.9 + Double(b.salva) * 1.35 {
                    if b.salva == 1 { b.gol = clamp(b.gol + (b.gol > Ecran.w / 2 ? -1 : 1) * 58, 34, Ecran.w - 34) }
                    var x = 9.0; while x < Ecran.w { if abs(x - b.gol) > 27 { trageInamic(V2(x, 158 + sin(x * 0.05) * 5), V2(0, -72)) }; x += 19 }
                    b.salva += 1; evenimente.append(.focInamic(gura))
                }
                if t > 2.9 { gata() }
            case "lance":
                let n = b.faza == 0 ? 2 : 3
                if b.salva < n, t >= 0.25 + Double(b.salva) * 1.25 {
                    let i = (b.salva + b.indice) % 2, k = b.brate[i] > 0 ? i : 1 - i
                    if b.brate[k] > 0 { for q in coloane.indices where !coloane[q].viu { coloane[q] = Coloana(viu: true, x: clamp(nava.x, 24, Ecran.w - 24), brat: k); break } }
                    b.salva += 1
                }
                if t > 0.4 + Double(n) * 1.25 + 0.7 { gata() }
            default:
                // spirală rară: două brațe care se rotesc încet
                if t > 0.75, b.salva < 15, t >= 0.75 + Double(b.salva) * 0.2 {
                    let a = -.pi / 2 + sin(Double(b.salva) * 0.42) * 1.05; trageInamic(gura, V2(cos(a), sin(a)) * 76); if b.salva % 3 == 0 { trageInamic(gura, V2(-cos(a), sin(a)) * 62, greu: true) }
                    b.salva += 1; evenimente.append(.focInamic(gura))
                }
                if t > 4.1 { gata() }
            }
        }
    }
}
