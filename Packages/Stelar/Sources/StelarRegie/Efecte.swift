import Foundation
import StelarCore

/// O bucată de efect: are început, vârf și final. Toate stau într-un vector fix; în luptă nu se alocă nimic.
struct Efect {
    enum Strat: UInt8 { case jos, mijloc, sus }
    var viu = false, strat = Strat.mijloc, mat = Mat.lumina
    var cadru = 0, cate = 1                       // primul cadru și lungimea secvenței
    var p = V2.zero, v = V2.zero, frana = 0.0, rot = 0.0, vr = 0.0
    var t = 0.0, dur = 1.0
    var s0 = 1.0, s1 = 1.0, sx = 1.0, sy = 1.0     // scara de la–până la, alungirea
    var c = F4(1, 1, 1, 1), alfa = 1.0, varf = 0.0
    var tras = V2.zero, laTras = false, stins = false   // `stins`: imaginea se stinge treptat
    // atras spre un punct (adunarea de energie)
}
struct Lumina { var p = V2.zero, c = SIMD3<Float>(1, 1, 1), raza = 60.0, i = 0.0, t = 0.0, dur = 0.0, viu = false }

/// Un punct de referință pentru fiecare sprite luminat: pe care două lumini îl ating cel mai tare.
struct Lumini {
    var l = ContiguousArray(repeating: Lumina(), count: 14); var n = 0
    mutating func reset() { n = 0 }
    mutating func pune(_ p: V2, _ c: SIMD3<Float>, _ raza: Double, _ i: Double) { guard i > 0.01, n < l.count else { return }; l[n].p = p; l[n].c = c; l[n].raza = raza; l[n].i = i; n += 1 }
    /// Primele două lumini după efectul lor în `p`; -1 dacă nu există. `fara`: lumina proprie, care nu se pune pe sine.
    func alege(_ p: V2) -> (Int, Int) {
        var a = -1, b = -1, va = 0.035, vb = 0.035
        for k in 0..<n { let d = (l[k].p - p).length / l[k].raza, v = l[k].i / (1 + d * d * 4) ; if v > va { b = a; vb = va; a = k; va = v } else if v > vb { b = k; vb = v } }
        return (a, b)
    }
}
