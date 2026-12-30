import Foundation

/// Setările de control. Toate valorile care se pot regla stau aici.
public struct Comenzi: Codable, Equatable, Sendable {
    /// 1…5; 3 = toată lățimea într-o jumătate de rotație.
    public var sensibilitate = 3
    public var inversat = false
    public var mainStanga = false
    public init() {}
    /// Câte puncte de ecran acoperă o rotație completă, la mișcare lentă.
    public var punctePeTura: Double { [0.64, 0.81, 1, 1.25, 1.58][clamp(sensibilitate)] * 2 * (Ecran.w - 2 * Ecran.margine) }
    /// Ceasul purtat cu coroana în stânga oglindește mișcarea degetului.
    public var semn: Double { inversat != mainStanga ? -1 : 1 }
    private func clamp(_ s: Int) -> Int { min(4, max(0, s - 1)) }
}

/// Transformă citirile coroanei în mișcarea navei. Lucrează doar cu diferențe, deci la margine nu există cursă moartă.
public struct Coroana: Sendable {
    /// Intervalul legat la `digitalCrownRotation`, cu `isContinuous: true`.
    public static let capat = 1000.0
    /// Câte unități dă SwiftUI la o rotație completă cu sensibilitatea folosită. Măsurat în simulator (testul „coroana”).
    public static var unitatiPeTura = 100.0
    /// Peste viteza `lent` (rotații/s) mișcarea se amplifică treptat, până la `maxim` la viteza `rapid`.
    static let lent = 0.55, rapid = 2.6, maxim = 1.75
    private var ultima: Double?, viteza = 0.0, cand = 0.0
    public init() {}
    /// După pauză sau pierderea focusului, prima citire nu mișcă nava.
    public mutating func uita() { ultima = nil; viteza = 0 }
    /// Întoarce deplasarea navei, în puncte. `t` este în secunde.
    public mutating func citire(_ v: Double, la t: Double, _ c: Comenzi) -> Double {
        guard let u = ultima else { ultima = v; cand = t; return 0 }
        var d = v - u; let plin = Self.capat * 2
        if d > Self.capat { d -= plin } else if d < -Self.capat { d += plin }        // trecerea peste capete
        ultima = v; let ture = d / Self.unitatiPeTura, dt = max(1.0 / 240, t - cand); cand = t
        // Viteza se măsoară pe ultimele câteva citiri; după o pauză sau o schimbare de sens pornește de la zero.
        let acum = abs(ture) / dt
        if dt > 0.15 { viteza = min(acum, Self.lent) } else { viteza += (acum - viteza) * min(1, dt / 0.03) }
        let p = Curba.lin((viteza - Self.lent) / (Self.rapid - Self.lent)), castig = 1 + (Self.maxim - 1) * p
        return ture * c.punctePeTura * castig * c.semn
    }
}
