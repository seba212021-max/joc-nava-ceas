import Foundation

public struct V2: Equatable, Sendable {
    public var x, y: Double
    @inlinable public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    @inlinable public static func + (a: V2, b: V2) -> V2 { V2(a.x + b.x, a.y + b.y) }
    @inlinable public static func - (a: V2, b: V2) -> V2 { V2(a.x - b.x, a.y - b.y) }
    @inlinable public static func * (a: V2, k: Double) -> V2 { V2(a.x * k, a.y * k) }
    @inlinable public var length: Double { (x * x + y * y).squareRoot() }
    @inlinable public var unit: V2 { let l = length; return l > 1e-9 ? V2(x / l, y / l) : V2(0, -1) }
    public static let zero = V2(0, 0)
}
@inlinable public func clamp(_ x: Double, _ a: Double, _ b: Double) -> Double { x < a ? a : (x > b ? b : x) }
@inlinable public func mix(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }

/// Generator determinist (SplitMix64): aceeași sămânță dă același nivel pe orice dispozitiv.
public struct Zar: Sendable {
    var s: UInt64
    public init(_ seed: UInt64) { s = seed &* 0x9E3779B97F4A7C15 ^ 0xD1B54A32D192ED03 }
    public mutating func next() -> UInt64 { s &+= 0x9E3779B97F4A7C15; var z = s; z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9; z = (z ^ (z >> 27)) &* 0x94D049BB133111EB; return z ^ (z >> 31) }
    public mutating func unit() -> Double { Double(next() >> 11) * 0x1p-53 }
    public mutating func range(_ a: Double, _ b: Double) -> Double { a + (b - a) * unit() }
    public mutating func below(_ n: Int) -> Int { n > 0 ? Int(next() % UInt64(n)) : 0 }
}

/// Toate curbele de mișcare ale jocului stau aici. Nicio altă parte nu își face propria curbă și nimic nu se mișcă liniar.
public enum Curba {
    /// Pornește repede, se așază lin: răspunsuri la atingere, apariții.
    @inlinable public static func iesire(_ t: Double) -> Double { let u = 1 - clamp(t, 0, 1); return 1 - u * u * u }
    /// Pornește lent, pleacă repede: dispariții, adunare de energie.
    @inlinable public static func intrare(_ t: Double) -> Double { let u = clamp(t, 0, 1); return u * u * u }
    /// Lin la ambele capete: treceri între stări.
    @inlinable public static func lin(_ t: Double) -> Double { let u = clamp(t, 0, 1); return u * u * (3 - 2 * u) }
    /// Vârf imediat, stingere curată: lumini de impact.
    @inlinable public static func stingere(_ t: Double) -> Double { let u = 1 - clamp(t, 0, 1); return u * u }
    /// Început, vârf la `p`, final la 1.
    @inlinable public static func varf(_ t: Double, _ p: Double = 0.2) -> Double { t <= 0 || t >= 1 ? 0 : (t < p ? iesire(t / p) : 1 - lin((t - p) / (1 - p))) }
}

/// Valoare cu inerție. Poate primi altă țintă oricând: continuă din poziția și viteza curente, fără salt.
public struct Arc: Sendable {
    public var x: Double, v = 0.0
    public let k, z: Double
    /// `hz`: cât de repede răspunde; `z`: 1 = fără depășire, 0,7 = o singură revenire mică.
    public init(_ x: Double = 0, hz: Double, z: Double = 1) { self.x = x; let w = hz * 2 * .pi; k = w * w; self.z = 2 * z * w }
    public mutating func step(_ target: Double, _ dt: Double) {
        let n = max(1, Int((dt * 240).rounded(.up))), h = dt / Double(n)
        for _ in 0..<n { v += (k * (target - x) - z * v) * h; x += v * h }
    }
}

/// Curbă netedă prin puncte, pentru intrările și plonjările inamicilor.
public func traseu(_ p: [V2], _ t: Double) -> V2 {
    let n = p.count - 1; guard n > 0 else { return p.first ?? .zero }
    let u = clamp(t, 0, 1) * Double(n), i = min(n - 1, Int(u)), f = u - Double(i)
    let a = p[max(0, i - 1)], b = p[i], c = p[i + 1], d = p[min(n, i + 2)], f2 = f * f, f3 = f2 * f
    func h(_ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Double { 0.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f2 + (3 * b - a - 3 * c + d) * f3) }
    return V2(h(a.x, b.x, c.x, d.x), h(a.y, b.y, c.y, d.y))
}
