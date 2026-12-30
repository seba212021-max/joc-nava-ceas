import Foundation
import StelarCore

/// Scene scrise dinainte, pentru verificarea animațiilor cadru cu cadru. „joc:5:nova:bun:1:laser” = robotul joacă nivelul 5, cu sămânța 1 și laserul.
public final class Scenariu {
    public private(set) var r: Regie; let nume: String, tabel: Tabel; var robot: Robot?
    public init(_ n: String, _ t: Tabel) {
        nume = n; tabel = t; let p = n.split(separator: ":").map(String.init)
        if p[0] == "joc" { let s = p.count > 4 ? UInt64(p[4])! : 1; robot = Robot(Robot.Fel(rawValue: p.count > 3 ? p[3] : "mediu")!, seed: s); r = Regie(t, Lupta(nivel: Int(p[1])!, echipare: Echipare(arma: p.count > 5 ? p[5] : "impuls", ultimata: p.count > 2 ? p[2] : "nova"), seed: s)) }
        else { var l = Lupta(nivel: p.count > 1 ? Int(p[1])! : 1, echipare: Echipare(ultimata: p.count > 2 ? p[2] : "nova")); if p[0] != "intrare" { l.ultimata.incarcare = 1 }; r = p[0] == "intrare" ? Regie(t, l, .vitrina) : Regie(t, l) }
    }
    public func cadru(_ k: Int) {
        let t = Double(k) / 60
        if robot != nil { let a = robot!.pas(r.lupta); r.muta(a.dx); if a.atinge { r.atinge() } }
        else {
            switch nume.split(separator: ":")[0] {
            case "viraj": r.muta(t < 1.2 ? 0 : t < 1.55 ? 3.6 : t < 2.0 ? 0 : t < 2.3 ? -5.5 : 0)               // pornire, oprire, întoarcere bruscă
            case "ultimata": if k == 90 { r.atinge() }
            case "ultimata_viraj": if k == 90 { r.atinge() }; r.muta(t < 1.55 ? 0 : t < 1.8 ? 5.5 : t < 2.2 ? -5.5 : t < 2.9 ? 2.4 : 0)
            case "lovitura": if k == 90 || k == 190 { r.proba { $0.probaLovitura(V2($0.nava.x - 6, Ecran.navaY + 7)) } }; r.muta(t < 1.35 ? 0 : t < 1.7 ? 4.2 : t < 3.0 ? 0 : t < 3.3 ? -4.2 : 0)
            case "distrugere": if k == 150 { r.proba { $0.probaDistruge(2) } }; if k == 200 { r.proba { $0.probaDistruge(4) } }
            case "infrangere": if k == 150 { r.proba { $0.nava.viata = 1; $0.nava.scut = false; $0.nava.invulnerabil = 0; $0.probaLovitura(V2($0.nava.x - 6, Ecran.navaY + 7)) } }    // ultima viață se pierde
            case "ranita": if k >= 60 { r.proba { $0.nava.viata = 1; $0.nava.scut = false; $0.nava.scutReface = 0; $0.nava.invulnerabil = 1 } }; r.muta(t < 1.8 ? 0 : t < 2.1 ? 4 : t < 2.6 ? 0 : t < 2.9 ? -5 : 0)
            case "intrare": if k == 150 { let v = r; r = Regie(tabel, Lupta(nivel: 1), .lupta, dinVitrina: true); r.dela = v.fundal }    // din ecranul de pornire în luptă
            default: break
            }
        }
        r.cadru(1.0 / 60)
    }
}
