import Foundation

/// Formulele de bani din SPEC.md, secțiunea 7.
public enum Economie {
    public enum Ramura: String, CaseIterable, Codable, Sendable { case damage, atac, viata, magnet }
    public static let trepte = 20, trepteArma = 10, trepteUltimata = 5, vanzare = 0.8
    /// Un nivel deja terminat plătește 40%; stelele noi se plătesc întreg.
    public static let reluare = 0.4, stea = 0.12
    public static func recompensa(nivel n: Int) -> Double { let b = 80 * (1 + Double(n) / 12), l = (n - 1) % 100 + 1; return b * (l % 25 == 0 ? 8 : l % 5 == 0 ? 3 : 1) }
    /// `t`: a câta navă, de la 0.
    public static func costNava(_ t: Int, treapta k: Int) -> Int { Int(((30 + 12 * Double(t)) * pow(Double(k), 1.35)).rounded()) }
    public static func costArma(_ k: Int) -> Int { Int((150 * pow(Double(k), 1.5)).rounded()) }
    public static func costUltimata(_ k: Int) -> Int { Int((400 * pow(Double(k), 1.7)).rounded()) }
    /// Efectul după `k` trepte: fiecare treaptă adaugă puțin mai puțin decât cea dinainte.
    public static func efect(_ k: Int, _ r: Ramura) -> Double {
        let plin = [Ramura.damage: 1.0, .atac: 0.55, .viata: 0, .magnet: 1.6][r]!; guard k > 0 else { return 1 }
        let q = 0.93, s = (1 - pow(q, Double(k))) / (1 - pow(q, Double(trepte))); return 1 + plin * s
    }
    /// Fiecare treaptă a armei: +3,5%.
    public static func putereArma(_ k: Int) -> Double { 1 + 0.035 * Double(min(trepteArma, k)) }
    /// O navă nouă pornește cu jumătate din treptele celei mai îmbunătățite, gratuit: nu este niciodată mai slabă decât cea veche la jumătate din drum.
    public static func mostenire(_ t: Int) -> Int { min(trepte, max(0, t)) / 2 }
    /// Puterea navei (damage × atac) cu care ajunge de obicei cineva la nivelul `n`, din simularea economiei. Puțin sub ea, ca o navă cumpărată la timp să nu primească nimic.
    static func navaObisnuita(_ n: Int) -> Double {
        let p: [(Double, Double)] = [(60, 1), (100, 1.36), (200, 1.76), (317, 2.2), (390, 2.75), (420, 3), (500, 4)], x = Double(n); guard x > p[0].0 else { return 1 }
        for k in 1..<p.count where x <= p[k].0 { return p[k - 1].1 + (p[k].1 - p[k - 1].1) * (x - p[k - 1].0) / (p[k].0 - p[k - 1].0) }; return p.last!.1
    }
    /// O navă rămasă în urmă lovește mai tare în Carieră: recuperează o parte din distanță, niciodată toată, deci o navă mai bună rămâne mai bună.
    public static func tinePasul(_ s: TipNava, nivel n: Int) -> Double { pow(max(1, navaObisnuita(n) / (s.damage * s.atac)), 0.75) }
    /// Și câteva inimi, după aceeași distanță: cel mult 3 și niciodată peste 10 în total, cât are și Bastionul.
    static func inimiInUrma(_ s: TipNava, nivel n: Int) -> Int { Int(1.5 * log2(max(1, navaObisnuita(n) / (s.damage * s.atac)))) }
    /// Inimi în plus: la treptele 5, 10, 15 și 20.
    public static func vieti(_ k: Int) -> Int { k / 5 }
}
