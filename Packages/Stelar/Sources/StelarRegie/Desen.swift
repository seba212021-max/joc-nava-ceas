import Foundation
import StelarCore

public typealias F4 = SIMD4<Float>

/// Cum se desenează un sprite. Ordinea din listă este ordinea de pe ecran.
public enum Mat: UInt8, CaseIterable, Sendable {
    case nava, inamici            // metal luminat (corp.fsh)
    case fx, lumina               // efecte: amestec normal și strat aditiv
    case inel, scut, raza, gaura  // forme calculate în shader
}
public struct Desen: Sendable {
    public var mat = Mat.fx, cadru = 0
    public var x = 0.0, y = 0.0, sx = 1.0, sy = 1.0, rot = 0.0
    public var c = F4(1, 1, 1, 1)
    /// Valorile shaderului; la `fx` și `lumina` nu se folosesc.
    public var p = F4(1, 0, 0, 1), q = F4(0, 0, 1, 1), l1 = F4.zero, c1 = F4.zero, l2 = F4.zero, c2 = F4.zero
}
/// Valorile fundalului, trimise o singură dată pe cadru.
public struct Fundal: Sendable {
    public var vedere = F4(196, 78, 176, 0), nori = F4(0, 1, 0, 1), soare = F4(-0.5, 0.55, 0.67, 0), unda1 = F4(0, 0, 1, 0), unda2 = F4(0, 0, 1, 0), gaura = F4(0, 0, 1, 0)
    public var ambient = F4(0.52, 0.60, 0.74, 0.95), culoare = F4(0.85, 0.90, 1.0, 0)
    public init() {}
}
public enum Vibratie: Int, Sendable { case razant = 1, moneda, lovit, boss, lovitura, ultimata }
public struct Semnal: Sendable { public var sunet: String?, volum: Float = 1, ton: Float = 0, vibratie: Vibratie? }

/// Tabelul atlasului.
public struct Tabel: Sendable {
    public struct Cadru: Sendable { public let pagina: Int, x, y, w, h, ax, ay: Double }
    public struct Ancore: Codable, Sendable { public let tun, motor, varf: [[Double]], bot, miez: [Double] }
    public let pagini: [(nume: String, w: Double, h: Double)], cadre: [Cadru], nume: [String: Int], ancore: [Ancore]
    private struct F: Decodable { let pagini: [P], cadre: [String: [Double]], ancore: [String: Ancore]; struct P: Decodable { let n: String, w, h: Double; init(from d: Decoder) throws { var u = try d.unkeyedContainer(); n = try u.decode(String.self); w = try u.decode(Double.self); h = try u.decode(Double.self) } } }
    public init(_ d: Data) throws {
        let f = try JSONDecoder().decode(F.self, from: d); pagini = f.pagini.map { ($0.n, $0.w, $0.h) }
        var c: [Cadru] = [], n: [String: Int] = [:]; // ordine firească: „foc_a.2” înaintea lui „foc_a.10”, altfel secvențele sar cadre
        func cheie(_ k: String) -> (String, Int) { let p = k.split(separator: "."); return (String(p[0]), p.count > 1 ? Int(p[1])! : -1) }
        for (k, v) in f.cadre.sorted(by: { cheie($0.key) < cheie($1.key) }) { n[k] = c.count; c.append(Cadru(pagina: Int(v[0]), x: v[1], y: v[2], w: v[3], h: v[4], ax: v[5], ay: v[6])) }
        cadre = c; nume = n; var a: [Ancore] = []; for o in 0..<Regie.trepte { for b in 0..<Regie.viraje { a.append(f.ancore["\(b),\(o)"]!) } }; ancore = a
    }
    public func unul(_ n: String) -> Int { guard let i = nume[n] else { fatalError("Lipsește cadrul \(n)") }; return i }
    public func sir(_ n: String) -> [Int] { var r: [Int] = []; while let i = nume["\(n).\(r.count)"] { r.append(i) }; precondition(!r.isEmpty && r.last! - r[0] == r.count - 1, "Cadrele \(n) lipsesc sau nu sunt la rând"); return r }
}
/// Textul shaderelor, același pe ceas și în previzualizarea de pe Linux.
public enum Shadere { public static func text(_ n: String) -> String { Bundle.module.url(forResource: n, withExtension: "fsh", subdirectory: "shadere").flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "" } }
