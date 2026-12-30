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
    /// Inimi în plus: la treptele 5, 10, 15 și 20.
    public static func vieti(_ k: Int) -> Int { k / 5 }
}
