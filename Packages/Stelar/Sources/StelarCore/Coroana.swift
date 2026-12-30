import Foundation

/// Setările de control. Toate valorile care se pot regla stau aici.
public struct Comenzi: Codable, Equatable, Sendable {
    /// 1…5; 3 = toată lățimea într-o jumătate de rotație.
    public var sensibilitate = 3
    public var inversat = false
    public var mainStanga = false
    public init() {}
    /// Câte puncte de ecran acoperă o rotație completă și lentă.
    public var punctePeTura: Double { [0.64, 0.81, 1, 1.25, 1.58][clamp(sensibilitate)] * 2 * (Ecran.w - 2 * Ecran.margine) }
    /// Ceasul purtat cu coroana în stânga oglindește mișcarea degetului.
    public var semn: Double { inversat != mainStanga ? -1 : 1 }
    private func clamp(_ s: Int) -> Int { min(4, max(0, s - 1)) }
}

/// Transformă citirile coroanei în mișcarea navei. Lucrează doar cu diferențe, deci la margine nu există cursă moartă.
public struct Coroana: Sendable {
    /// Intervalul legat la `digitalCrownRotation`, cu `isContinuous: true`.
    public static let capat = 1000.0
    /// Câte unități dă SwiftUI la o rotație completă și lentă, cu sensibilitatea `.low`. Măsurat în simulator (testul „coroana”):
    /// 3,2 la 0,5 rotații/s, 4,4 la 1 rotație/s, 6,7 la 3 rotații/s. Sistemul amplifică deja rotirea rapidă, deci jocul nu o mai face încă o dată.
    public static let unitatiPeTura = 3.2
    private var ultima: Double?
    public init() {}
    /// După pauză sau pierderea focusului, prima citire nu mișcă nava.
    public mutating func uita() { ultima = nil }
    /// Întoarce deplasarea navei, în puncte.
    public mutating func citire(_ v: Double, _ c: Comenzi) -> Double {
        guard let u = ultima else { ultima = v; return 0 }
        var d = v - u; let plin = Self.capat * 2
        if d > Self.capat { d -= plin } else if d < -Self.capat { d += plin }        // trecerea peste capete
        ultima = v; return d / Self.unitatiPeTura * c.punctePeTura * c.semn
    }
}
