import StelarCore

/// Peisajul unei zone: unde stă planeta, de unde vine lumina și ce culoare are aerul. O zonă ține 25 de niveluri.
struct Zona {
    /// Planeta: centrul x, y, raza și luminozitatea fundalului. Soarele: unghiul, înălțimea la început și la sfârșit.
    var vedere, soare, aer, ton, ambient, culoare: F4
    static let toate = [
        // ziua, deasupra oceanului
        Zona(vedere: F4(188, 70, 172, 1), soare: F4(2.15, 0.62, 0.22, 0), aer: F4(0.20, 0.50, 1.0, 1), ton: F4(1, 1, 1, 1), ambient: F4(0.50, 0.60, 0.76, 1), culoare: F4(0.86, 0.88, 0.95, 0)),
        // partea de noapte: orașe aprinse și un răsărit subțire
        Zona(vedere: F4(28, 58, 196, 1.12), soare: F4(0.62, -0.34, -0.06, 0), aer: F4(0.24, 0.46, 1.15, 2.1), ton: F4(0.9, 1.0, 1.25, 1.5), ambient: F4(0.42, 0.52, 0.86, 1), culoare: F4(0.66, 0.80, 1.18, 0)),
        // amurg jos, aproape de atmosferă: orizontul ocupă tot ecranul
        Zona(vedere: F4(116, -178, 306, 0.86), soare: F4(1.95, 0.22, 0.02, 0), aer: F4(0.98, 0.46, 0.34, 1.6), ton: F4(1.10, 0.86, 0.74, 1.1), ambient: F4(0.68, 0.55, 0.60, 1), culoare: F4(1.16, 0.90, 0.82, 0)),
        // orbita înaltă, între resturi: planeta e mică, cerul e viu
        Zona(vedere: F4(150, 176, 66, 1.05), soare: F4(2.5, 0.45, 0.20, 0), aer: F4(0.36, 0.72, 1.0, 1), ton: F4(0.92, 0.98, 1.08, 2.5), ambient: F4(0.52, 0.49, 0.74, 1), culoare: F4(1.0, 0.95, 1.14, 0)),
    ]
    mutating func spre(_ v: Zona, _ k: Double) { let k = Float(k); vedere += (v.vedere - vedere) * k; soare += (v.soare - soare) * k; aer += (v.aer - aer) * k; ton += (v.ton - ton) * k; ambient += (v.ambient - ambient) * k; culoare += (v.culoare - culoare) * k }
}
