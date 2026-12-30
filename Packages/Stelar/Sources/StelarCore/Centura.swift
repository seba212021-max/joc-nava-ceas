import Foundation

/// Inamicii lumii 2. Fiecare se citește din mișcare: oglinda se ridică vizibil, piatra crapă, proiectilul Prismei se desface mereu
/// la aceeași înălțime, iar raza dintre doi Linker se vede tot timpul.
extension Inamic {
    /// Oglinda stă jos 2,6 s, apoi se ridică pentru 1,5 s; fiecare inamic are ritmul lui.
    var vreaOglinda: Bool { (stare == .tine || stare == .tinteste) && (varsta + faza).truncatingRemainder(dividingBy: 4.1) > 2.6 }
    public var reflecta: Bool { oglinda > 0.5 }
}

extension Lupta {
    /// Înălțimea la care se desface proiectilul Prismei: destul de sus ca navei să-i rămână timp.
    public static let rupere = 138.0
    /// Cât din forță trece prin rază la fiecare capăt al perechii.
    static let prinRaza = 0.4

    mutating func desface(_ i: Int) {
        let g = gloante[i], l = g.v.length, a = atan2(g.v.y, g.v.x); gloante[i].rupe = 0; evenimente.append(.prisma(g.p))
        for q in [-0.42, 0.42] { trageInamic(g.p, V2(cos(a + q), sin(a + q)) * l) }
    }
    /// Piatra Rocklingului s-a spart: nu se mai reface, iar el plonjează imediat.
    mutating func sparge(_ i: Int) { inamici[i].scutMax = 0; inamici[i].foc = 0.4; evenimente.append(.piatra(inamici[i].p)) }

    /// Leagă noii veniți doi câte doi, fiecare cu cel mai apropiat vecin liber.
    mutating func leagaPerechi(_ val: Int, _ t: Int) {
        for i in inamici.indices where inamici[i].viu && inamici[i].tip == t && inamici[i].val == val && inamici[i].legat < 0 {
            var j = -1, d = 90.0; for k in inamici.indices where k > i && inamici[k].viu && inamici[k].tip == t && inamici[k].val == val && inamici[k].legat < 0 { let l = (inamici[k].loc - inamici[i].loc).length; if l < d { d = l; j = k } }
            if j >= 0 { inamici[i].legat = j; inamici[j].legat = i }
        }
    }
    /// Perechile legate acum: raza ține cât timp amândoi sunt la locul lor.
    public func legaturi(_ f: (Inamic, Inamic) -> Void) { for i in inamici.indices where inamici[i].legat > i && leaga(i) { f(inamici[i], inamici[inamici[i].legat]) } }
    private func leaga(_ i: Int) -> Bool {
        let a = inamici[i]; guard a.legat >= 0, a.expus, a.stare == .tine || a.stare == .tinteste else { return false }; let b = inamici[a.legat]
        return b.legat == i && b.expus && (b.stare == .tine || b.stare == .tinteste) && (a.p - b.p).length < 96
    }
    /// Raza de deasupra lui `x`: capătul ei și înălțimea.
    func raza(peste x: Double) -> (Int, Double)? {
        var bun: (Int, Double)?
        for i in inamici.indices where inamici[i].legat > i && leaga(i) {
            let a = inamici[i].p, b = inamici[inamici[i].legat].p; guard x > min(a.x, b.x), x < max(a.x, b.x) else { continue }
            let y = mix(a.y, b.y, (x - a.x) / (b.x - a.x)); if y < bun?.1 ?? 1e9 { bun = (i, y) }
        }
        return bun
    }
    /// O lovitură în rază curge spre amândouă capetele.
    mutating func ranesteRaza(_ i: Int, _ d: Double, _ at: V2, _ semn: Bool = true) { let j = inamici[i].legat; if semn { evenimente.append(.legatura(at)) }; raneste(i, d * Self.prinRaza, inamici[i].p); if j >= 0 { raneste(j, d * Self.prinRaza, inamici[j].p) } }
}
