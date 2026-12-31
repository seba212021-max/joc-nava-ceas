import StelarCore

/// Peisajul unei zone: unde stă planeta, de unde vine lumina și ce culoare are aerul. O zonă ține 25 de niveluri.
struct Zona {
    /// Planeta: centrul x, y, raza și luminozitatea fundalului. Soarele: unghiul, înălțimea la început și la sfârșit.
    /// În celelalte lumi: fereastra din foaia de decor (x), viteza cu care curge, scara și luminozitatea; `aer` = ceața, `ton` = piatra și strălucirea cristalelor.
    var vedere, soare, aer, ton, ambient, culoare: F4
    /// 0 = Orbita Albastră, 1 = Centura de Cristal, 2 = Forja Solară, 3 = Nebuloasa Vie, 4 = Orizontul Negru.
    /// În Orizontul Negru `ton` = centrul găurii negre x, y, raza ei și cât de înclinat este inelul de materie.
    var lume = 0
    static let toate = [
        // ziua, deasupra oceanului
        Zona(vedere: F4(188, 70, 172, 1), soare: F4(2.15, 0.62, 0.22, 0), aer: F4(0.20, 0.50, 1.0, 1), ton: F4(1, 1, 1, 1), ambient: F4(0.50, 0.60, 0.76, 1), culoare: F4(0.86, 0.88, 0.95, 0)),
        // partea de noapte: orașe aprinse și un răsărit subțire
        Zona(vedere: F4(28, 58, 196, 1.12), soare: F4(0.62, -0.34, -0.06, 0), aer: F4(0.24, 0.46, 1.15, 2.1), ton: F4(0.9, 1.0, 1.25, 1.5), ambient: F4(0.42, 0.52, 0.86, 1), culoare: F4(0.66, 0.80, 1.18, 0)),
        // amurg jos, aproape de atmosferă: orizontul ocupă tot ecranul
        Zona(vedere: F4(116, -178, 306, 0.86), soare: F4(1.95, 0.22, 0.02, 0), aer: F4(0.98, 0.46, 0.34, 1.6), ton: F4(1.10, 0.86, 0.74, 1.1), ambient: F4(0.68, 0.55, 0.60, 1), culoare: F4(1.16, 0.90, 0.82, 0)),
        // orbita înaltă, între resturi: planeta e mică, cerul e viu
        Zona(vedere: F4(150, 176, 66, 1.05), soare: F4(2.5, 0.45, 0.20, 0), aer: F4(0.36, 0.72, 1.0, 1), ton: F4(0.92, 0.98, 1.08, 2.5), ambient: F4(0.52, 0.49, 0.74, 1), culoare: F4(1.0, 0.95, 1.14, 0)),
        // Centura de Cristal: câmpul deschis, soare alb și rece, stânci pe margini
        Zona(vedere: F4(128, 17, 1, 1), soare: F4(2.35, 0.50, 0.30, 0), aer: F4(0.20, 0.55, 0.85, 0.9), ton: F4(1.0, 1.05, 1.15, 0.95), ambient: F4(0.50, 0.62, 0.78, 1), culoare: F4(0.95, 0.97, 1.0, 0), lume: 1),
        // canionul: pereți de cristal violet, foarte aproape
        Zona(vedere: F4(384, 21, 1, 1), soare: F4(1.25, 0.62, 0.45, 0), aer: F4(0.42, 0.34, 1.0, 1.2), ton: F4(0.95, 0.88, 1.20, 1.15), ambient: F4(0.56, 0.52, 0.86, 1), culoare: F4(0.92, 0.88, 1.12, 0), lume: 1),
        // geoda: lumină joasă verde-aurie care trece prin cristale uriașe
        Zona(vedere: F4(640, 13, 1, 1), soare: F4(0.35, 0.30, 0.16, 0), aer: F4(0.16, 0.85, 0.62, 1.5), ton: F4(0.90, 1.10, 0.92, 1.25), ambient: F4(0.46, 0.70, 0.62, 1), culoare: F4(1.02, 1.04, 0.80, 0), lume: 1),
        // inima spartă: aproape întuneric, cristalele luminează singure
        Zona(vedere: F4(896, 26, 1, 1), soare: F4(3.6, 0.26, 0.10, 0), aer: F4(0.34, 0.20, 0.95, 1.9), ton: F4(0.62, 0.66, 1.05, 2.2), ambient: F4(0.54, 0.52, 0.90, 1), culoare: F4(0.80, 0.84, 1.24, 0), lume: 1),
        // Forja Solară: țărmul de jar, plăci negre pe o mare topită; lumina vine de jos
        Zona(vedere: F4(128, 16, 1, 1), soare: F4(2.2, 0.45, 0.30, 0), aer: F4(1.00, 0.30, 0.09, 1.0), ton: F4(1.05, 0.92, 0.95, 1.0), ambient: F4(0.74, 0.54, 0.56, 1), culoare: F4(1.12, 0.90, 0.80, 0), lume: 2),
        // rafinăria: oțel, țevi și lămpi, steaua mocnește dedesubt
        Zona(vedere: F4(384, 20, 1, 1), soare: F4(1.1, 0.55, 0.40, 0), aer: F4(0.92, 0.34, 0.14, 0.72), ton: F4(1.15, 1.02, 1.05, 1.0), ambient: F4(0.66, 0.56, 0.62, 1), culoare: F4(1.05, 0.94, 0.86, 0), lume: 2),
        // cascadele de lavă: coloane de bazalt, aer roșu-violet
        Zona(vedere: F4(640, 14, 1, 1), soare: F4(3.0, 0.32, 0.18, 0), aer: F4(0.95, 0.16, 0.20, 0.80), ton: F4(0.92, 0.82, 1.12, 0.88), ambient: F4(0.70, 0.46, 0.62, 1), culoare: F4(1.16, 0.80, 0.84, 0), lume: 2),
        // coroana stelei: aproape de foc, bucle luminoase și panourile unei sfere neterminate
        Zona(vedere: F4(896, 24, 1, 1), soare: F4(0.5, 0.40, 0.55, 0), aer: F4(1.10, 0.50, 0.12, 0.98), ton: F4(1.10, 1.02, 0.90, 0.92), ambient: F4(0.80, 0.62, 0.46, 1), culoare: F4(1.20, 0.98, 0.74, 0), lume: 2),
        // Nebuloasa Vie: câmpul de spori, gaz violet moale și meduze care plutesc
        Zona(vedere: F4(128, 13, 1, 1), soare: F4(2.2, 0.50, 0.35, 0), aer: F4(0.46, 0.22, 0.95, 1.0), ton: F4(1.0, 1.0, 1.08, 1.0), ambient: F4(0.60, 0.54, 0.86, 1), culoare: F4(0.94, 0.92, 1.10, 0), lume: 3),
        // reciful de lanterne: turcoaz, corali cu vârfuri aprinse
        Zona(vedere: F4(384, 18, 1, 1), soare: F4(1.0, 0.45, 0.60, 0), aer: F4(0.10, 0.52, 0.74, 0.95), ton: F4(0.92, 1.10, 1.08, 1.15), ambient: F4(0.46, 0.68, 0.78, 1), culoare: F4(0.88, 1.02, 1.04, 0), lume: 3),
        // venele: tentacule uriașe, aer magenta închis
        Zona(vedere: F4(640, 11, 1, 1), soare: F4(3.2, 0.38, 0.20, 0), aer: F4(0.66, 0.12, 0.62, 0.72), ton: F4(1.02, 0.86, 1.10, 0.95), ambient: F4(0.66, 0.44, 0.76, 1), culoare: F4(1.06, 0.84, 1.06, 0), lume: 3),
        // inima: coaste și celule cu nucleu; pulsul se simte cel mai tare
        Zona(vedere: F4(896, 20, 1, 1), soare: F4(0.6, 0.30, 0.50, 0), aer: F4(0.34, 0.30, 1.05, 1.35), ton: F4(1.05, 1.0, 1.12, 1.30), ambient: F4(0.56, 0.60, 0.94, 1), culoare: F4(0.92, 0.94, 1.20, 0), lume: 3),
        // Orizontul Negru: cimitirul de nave, cu gaura încă departe
        Zona(vedere: F4(128, 12, 1, 1), soare: F4(0.95, 0.42, 0.34, 0), aer: F4(0.50, 0.66, 0.98, 0), ton: F4(148, 188, 15, 0.26), ambient: F4(0.46, 0.54, 0.74, 1), culoare: F4(0.98, 1.02, 1.12, 0), lume: 4),
        // inelul palid: zbori printre șuvoaiele de gheață și piatră care se rotesc
        Zona(vedere: F4(384, 24, 1, 1), soare: F4(2.2, 0.36, 0.44, 0), aer: F4(0.98, 0.84, 0.66, 0), ton: F4(52, 170, 23, 0.17), ambient: F4(0.62, 0.58, 0.58, 1), culoare: F4(1.12, 1.04, 0.92, 0), lume: 4),
        // porțile frânte: gaura stă sus, între arcurile unei civilizații dispărute
        Zona(vedere: F4(640, 15, 1, 1), soare: F4(1.57, 0.32, 0.24, 0), aer: F4(0.62, 0.56, 1.04, 0), ton: F4(104, 206, 33, 0.34), ambient: F4(0.52, 0.50, 0.80, 1), culoare: F4(1.0, 0.98, 1.16, 0), lume: 4),
        // orizontul: gaura ocupă tot cerul, iar materia se rupe în fire
        Zona(vedere: F4(896, 34, 1, 1), soare: F4(1.57, 0.20, 0.12, 0), aer: F4(0.90, 0.96, 1.04, 0), ton: F4(104, 268, 98, 0.13), ambient: F4(0.56, 0.60, 0.70, 1), culoare: F4(1.20, 1.20, 1.20, 0), lume: 4),
    ]
    mutating func spre(_ v: Zona, _ k: Double) { guard v.lume == lume else { self = v; return }; let k = Float(k); vedere += (v.vedere - vedere) * k; soare += (v.soare - soare) * k; aer += (v.aer - aer) * k; ton += (v.ton - ton) * k; ambient += (v.ambient - ambient) * k; culoare += (v.culoare - culoare) * k }
}
