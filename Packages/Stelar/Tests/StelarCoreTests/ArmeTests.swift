import Testing
@testable import StelarCore

@Suite struct ToateArmele {
    /// O luptă fără valuri, cu un singur inamic care stă pe loc la `p`.
    static func tinta(_ a: Arma, _ u: Ult = .fenix, la p: [V2] = [V2(104, 150)], viata: Double = 1e6) -> Lupta {
        var l = Lupta(nivel: 1, echipare: Echipare(arma: a.rawValue, ultimata: u.rawValue)); while l.faza != .lupta { l.pas() }; l.valUrmator = l.nivel.valuri.count
        for i in l.inamici.indices { l.inamici[i].stare = .liber }; for (i, q) in p.enumerated() { var e = Inamic(); e.tip = l.cat.tip("tunar"); e.stare = .tine; e.loc = q; e.p = q; e.pp = q; e.viata = viata; e.viataMax = viata; e.foc = 1e9; l.inamici[i] = e }; return l
    }
    static func dauna(_ l: inout Lupta, _ sec: Double, _ n: Int = 1) -> [Double] { for _ in 0..<Int(sec * 60) { l.valDe = 0; l.asteptare = 9; l.pas(); l.evenimente.removeAll() }; return (0..<n).map { l.inamici[$0].viataMax - l.inamici[$0].viata } }

    @Test(arguments: Arma.allCases) func loveste(_ a: Arma) { var l = Self.tinta(a); #expect(Self.dauna(&l, 4)[0] > 8, "\(a) nu lovește o țintă din față") }

    /// Fiecare armă este prima undeva și niciuna nu este prima peste tot.
    @Test func fiecareAreRostul() {
        let L: [[V2]] = [[V2(104, 150)], [V2(40, 160), V2(72, 160), V2(104, 160), V2(136, 160), V2(168, 160)], [V2(104, 185), V2(104, 165), V2(104, 145), V2(104, 125)], [V2(170, 160), V2(40, 160)], [V2(98, 160), V2(112, 170), V2(88, 176), V2(120, 154), V2(104, 186)]]
        var prime: [Arma: Int] = [:]; for p in L { let r = Arma.allCases.map { a -> (Arma, Double) in var l = Self.tinta(a, la: p); return (a, Self.dauna(&l, 8, p.count).reduce(0, +)) }; prime[r.max { $0.1 < $1.1 }!.0, default: 0] += 1; print(r.map { "\($0.0) \(Int($0.1))" }.joined(separator: "  ")) }
        #expect(prime.count >= 3); #expect(prime.values.max()! <= 3)
    }
    @Test func rachetaGasesteDinLateral() { var l = Self.tinta(.rachete, la: [V2(185, 170)]); l.nava.x = 30; #expect(Self.dauna(&l, 3)[0] > 5); var i = Self.tinta(.impuls, la: [V2(185, 170)]); i.nava.x = 30; i.ultimata.folosiri = 0; let fara = Self.dauna(&i, 3)[0]; #expect(fara == 0) }
    @Test func plasmaTrece() { var l = Self.tinta(.plasma, la: [V2(104, 110), V2(104, 170)]); let d = Self.dauna(&l, 4, 2); #expect(d[0] > 0 && d[1] > 0) }
    @Test func bumerangulLovesteDeDouaOri() {
        var l = Self.tinta(.bumerang, la: [V2(104, 120)]); l.nava.racire = 0; l.pas(); l.nava.racire = 99; let unu = l.trageri.first { $0.viu }!.dmg; #expect(Self.dauna(&l, 3)[0] > unu * 1.9)
    }
    @Test func laserulSeIncalzeste() { var l = Self.tinta(.laser); let a = Self.dauna(&l, 1)[0]; _ = Self.dauna(&l, 1); let b0 = Self.dauna(&l, 0.02)[0], b = Self.dauna(&l, 1)[0] - b0; #expect(b > a * 1.4) }
    @Test func vartejulAduna() { var l = Self.tinta(.gravitatie, la: [V2(104, 150), V2(134, 150)]); var m = 200.0; for _ in 0..<240 { l.valDe = 0; l.asteptare = 9; l.pas(); m = min(m, abs(l.inamici[1].p.x - l.inamici[0].p.x)) }; #expect(m < 20) }
}

@Suite struct ToateUltimatele {
    @Test(arguments: Ult.allCases) func porneste(_ u: Ult) {
        // răspuns în același cadru, durată cunoscută, revenire curată
        var l = ToateArmele.tinta(.impuls, u, la: [V2(104, 140)]); if u == .ecou { _ = ToateArmele.dauna(&l, 3) }; l.ultimata.incarcare = 1; l.nava.viata = 1; #expect(l.ultimataGata); l.atinge(); #expect(l.ultimata.activa)
        var g = ToateArmele.tinta(.impuls, .timp, la: [V2(104, 140)]); let fara = ToateArmele.dauna(&g, u.tine + 1.2)[0], d = ToateArmele.dauna(&l, u.tine + 1.2)[0]; #expect(!l.ultimata.activa)
        if u != .timp, u != .fenix { #expect(d > fara, "\(u) nu adaugă nimic") }
    }
    @Test func celMultTreiFolosiri() {
        for u in Catalog.comun.ultimate where u.folosiri != nil { for k in [0, 5, 99] { var e = Echipare(ultimata: u.id); e.ultimataTreapta = k; let l = Lupta(nivel: 1, echipare: e); #expect(l.ultimata.folosiri <= 3 && l.ultimata.folosiri >= u.folosiri!) } }
        for u in Catalog.comun.ultimate { if let r = u.reincarcare { var e = Echipare(ultimata: u.id); e.ultimataTreapta = 5; #expect(abs(Lupta(nivel: 1, echipare: e).reincarcare! - r * 0.6) < 1e-9) } }
    }
    @Test func fenixulSalveazaOSinguraData() {
        var l = ToateArmele.tinta(.impuls, .fenix); l.nava.viata = 1; l.nava.scut = false; l.probaLovitura(V2(104, 30)); #expect(l.faza == .lupta && l.nava.viata == 2); _ = ToateArmele.dauna(&l, 4)
        l.nava.viata = 1; l.nava.scut = false; l.probaLovitura(V2(104, 30)); #expect(l.faza == .infrangere)
    }
    @Test func timpulReceIncetineste() { var l = ToateArmele.tinta(.impuls, .timp); l.ultimata.incarcare = 1; l.atinge(); _ = ToateArmele.dauna(&l, 1); #expect(l.ritmInamici < 0.3); _ = ToateArmele.dauna(&l, 3); #expect(l.ritmInamici == 1) }
    @Test func pulsulSterge() { var l = ToateArmele.tinta(.impuls, .puls); for k in 0..<6 { l.trageInamic(V2(60 + Double(k) * 16, 90), V2(0, -1)) }; l.ultimata.incarcare = 1; l.atinge(); _ = ToateArmele.dauna(&l, 1); #expect(!l.gloante.contains { $0.viu }) }
}
