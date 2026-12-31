import Foundation
import StelarCore

/// Scene scrise dinainte, pentru verificarea animațiilor cadru cu cadru. „joc:5:nova:bun:1:laser” = robotul joacă nivelul 5, cu sămânța 1 și laserul.
public final class Scenariu {
    public private(set) var r: Regie; let nume: String, tabel: Tabel; var robot: Robot?
    public init(_ n: String, _ t: Tabel) {
        nume = n; tabel = t; let p = n.split(separator: "/")[0].split(separator: ":").map(String.init)
        if p[0] == "joc" { let s = p.count > 4 ? UInt64(p[4])! : 1; robot = Robot(Robot.Fel(rawValue: p.count > 3 ? p[3] : "mediu")!, seed: s); r = Regie(t, Lupta(nivel: Int(p[1])!, echipare: Self.echipare(n, arma: p.count > 5 ? p[5] : "impuls", ultimata: p.count > 2 ? p[2] : "nova"), seed: s)) }
        // „zona:<zona>:<nivel, 0 = cei patru inamici noi ai lumii zonei>:<robot>:<sămânță>”: un nivel cunoscut, jucat în peisajul altei zone, cu cristale sau valuri de căldură
        else if p[0] == "zona" { var v = Catalog.comun.nivel(Int(p[2])!); let lume = Int(p[1])! / 4; if lume == 1 { v.cristale = 3 } else if lume == 2 { v.caldura = 7 } else if lume == 3 { v.nori = 1 + Int(p[1])! % 3 } else if lume == 4 { v.maree = 5 }
            if p[2] == "0" { let L: [(String, Int, String, Double)] = lume == 4 ? [("pereche", 6, "linie", 190), ("rasunet", 4, "arc", 176), ("palnie", 3, "linie", 190), ("secera", 4, "linie", 168)] : lume == 3 ? [("tipar", 6, "linie", 192), ("meduza", 4, "arc", 176), ("balon", 5, "v", 190), ("pandar", 3, "linie", 186)] : lume == 2 ? [("cuptor", 4, "linie", 192), ("cenusa", 4, "arc", 176), ("jaratic", 5, "v", 190), ("cazan", 3, "linie", 186)] : [("legat", 4, "linie", 192), ("oglinda", 4, "arc", 176), ("geoda", 5, "v", 190), ("prisma", 3, "linie", 186)]
                if lume == 1 { v.cristale = 1 }; v.viata = 1.6; v.valuri = L.map { Val(tip: $0.0, nr: $0.1, forma: $0.2, intrare: lume == 3 && $0.0 != "tipar" ? "nor" : "sus", ritm: 0.12, y: $0.3, plonjeu: 0, pana: 3) } }
            robot = Robot(Robot.Fel(rawValue: p[3])!, seed: UInt64(p[4])!); r = Regie(t, Lupta(nivel: v.nr, echipare: Self.echipare(n, arma: p.count > 5 ? p[5] : "impuls"), cat: Catalog.comun.cu(niveluri: [v]))); r.zonaFixa = Int(p[1])! }
        else if p[0] == "hangar" || p[0] == "trofeu" { r = Regie(t, Lupta(nivel: 1, echipare: p[0] == "hangar" ? Self.echipare(n) : Echipare()), p[0] == "hangar" ? .hangar : .trofeu); r.aprins = p.count < 2 || p[1] != "stins"; if p[0] == "hangar", r.lupta.echipare.extra == ["cristalizare"] { r.aratat = "cristalizare" } }
        // „sef:<nivel>:<ultimată>:<robot>:<sămânță>”: direct la bossul nivelului, după un singur val scurt; „:faza3” la sfârșit = în ultima fază
        else if p[0] == "sef" { let n = Int(p[1])!; var v = Catalog.comun.nivel(n); v.valuri = [Val(tip: "roi", nr: 2, forma: "linie", intrare: "sus", y: 190, plonjeu: 0, pana: 0)]; robot = Robot(Robot.Fel(rawValue: p.count > 3 ? p[3] : "bun")!, seed: p.count > 4 ? UInt64(p[4])! : 1); r = Regie(t, Lupta(nivel: n, echipare: Self.echipare(n > 0 ? nume : "", ultimata: p.count > 2 ? p[2] : "nova"), cat: Catalog.comun.cu(niveluri: [v])), .lupta) }
        else if p[0] == "endless" { var q = Runda(samanta: p.count > 4 ? UInt64(p[4])! : 1, echipare: Self.echipare(n, ultimata: p.count > 2 ? p[2] : "nova"), nivel: 6, scop: p.count > 5 ? .distruse : .timp); q.sector = Int(p[1])!; robot = Robot(Robot.Fel(rawValue: p.count > 3 ? p[3] : "mediu")!, seed: 3); r = Regie(t, Lupta(runda: q)); r.tintaScor = (0, 120) }
        else { var l = Lupta(nivel: p.count > 1 ? Int(p[1])! : 1, echipare: Self.echipare(n, ultimata: p.count > 2 ? p[2] : "nova")); if p[0] != "intrare" { l.ultimata.incarcare = 1 }; r = p[0] == "intrare" ? Regie(t, l, .vitrina) : Regie(t, l) }
    }
    /// „…/prisma/3” la sfârșit alege nava și treapta ei: „joc:5:nova:bun:1/roiul/4”.
    public static func nava(_ n: String) -> String { let p = n.split(separator: "/"); return p.count > 1 ? String(p[1]) : "scanteia" }
    static func echipare(_ n: String, arma: String = "impuls", ultimata: String = "nova") -> Echipare { var e = Echipare(nava: nava(n), arma: arma, ultimata: ultimata); let p = n.split(separator: "/"); if p.count > 2 { e.damage = Int(p[2])! * 5 }
        // „…/prisma/3/cpta”: răsplățile purtate: c = cristalizare, p = Pip, t = tema Hangarului, a = vopseaua Aurora, m = Mercury
        if p.count > 3 { for (k, x) in [("c", "cristalizare"), ("p", "companie"), ("t", "tema")] where p[3].contains(k) { e.extra.append(x) }; if p[3].contains("a") { e.vopsea = "aurora" }; if p[3].contains("m") { e.vopsea = "mercur" } }; return e }
    public func cadru(_ k: Int) {
        let t = Double(k) / 60
        if nume.contains(":faza3"), var b = r.lupta.boss, b.pas == .lupta, b.faza < b.tip.faze.count - 1 { b.viata = b.viataMax * 0.3; b.faza = b.tip.faze.count - 1; b.atac = ""; r.proba { $0.boss = b } }
        if robot != nil { let a = robot!.pas(r.lupta); r.muta(a.dx); if a.atinge { r.atinge() }; if r.lupta.faza == .alegere { r.alege(0) } }
        else {
            switch nume.split(separator: "/")[0].split(separator: ":")[0] {
            case "viraj": r.muta(t < 1.2 ? 0 : t < 1.55 ? 3.6 : t < 2.0 ? 0 : t < 2.3 ? -5.5 : 0)               // pornire, oprire, întoarcere bruscă
            case "ultimata": if k == 90 { r.atinge() }
            case "ultimata_viraj": if k == 90 { r.atinge() }; r.muta(t < 1.55 ? 0 : t < 1.8 ? 5.5 : t < 2.2 ? -5.5 : t < 2.9 ? 2.4 : 0)
            case "lovitura": if k == 90 || k == 190 { r.proba { $0.probaLovitura(V2($0.nava.x - 6, Ecran.navaY + 7)) } }; r.muta(t < 1.35 ? 0 : t < 1.7 ? 4.2 : t < 3.0 ? 0 : t < 3.3 ? -4.2 : 0)
            case "distrugere": if k == 150 { r.proba { $0.probaDistruge(2) } }; if k == 200 { r.proba { $0.probaDistruge(4) } }
            case "infrangere": if k == 150 { r.proba { $0.nava.viata = 1; $0.nava.scut = false; $0.nava.invulnerabil = 0; $0.probaLovitura(V2($0.nava.x - 6, Ecran.navaY + 7)) } }    // ultima viață se pierde
            case "ranita": if k >= 60 { r.proba { $0.nava.viata = 1; $0.nava.scut = false; $0.nava.scutReface = 0; $0.nava.invulnerabil = 1 } }; r.muta(t < 1.8 ? 0 : t < 2.1 ? 4 : t < 2.6 ? 0 : t < 2.9 ? -5 : 0)
            case "hangar": if k == 90 { r.cumparata() }
            case "trofeu": r.rotire = t < 1 ? 0 : (t - 1) * 0.35
            case "intrare": if k == 150 { let v = r; r = Regie(tabel, Lupta(nivel: 1, echipare: Self.echipare(nume)), .lupta, dinVitrina: true); r.dela = v.fundal }    // din ecranul de pornire în luptă
            default: break
            }
        }
        r.cadru(1.0 / 60)
    }
}
