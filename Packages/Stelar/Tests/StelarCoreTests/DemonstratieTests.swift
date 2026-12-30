import StelarCore
import StelarRegie
import Testing

/// Demonstrația din meniul „Ultimate”, exact cum o conduce jocul: fiecare ultimată, pornită din orice clipă a celeilalte.
@Suite struct DemonstratieTests {
    @Test(arguments: ["nova", "singularitate"]) func ruleazaUnMinut(_ u: String) {
        for s in 1...6 {
            let r = Regie(tabel, Lupta(nivel: 2, echipare: Echipare(ultimata: u)), .demonstratie); var robot = Robot(.bun, seed: UInt64(s)), folosite = 0, activa = false
            for _ in 0..<150 { r.muta(robot.pas(r.lupta).dx); r.cadru(Lupta.dt) }
            r.proba { $0.ultimata.incarcare = 0.9; $0.ultimata.folosiri = max(1, $0.ultimata.folosiri) }
            for _ in 0..<3600 {
                r.muta(robot.pas(r.lupta).dx)
                r.proba { $0.nava.invulnerabil = 1; $0.nava.viata = $0.nava.viataMax; if $0.ultimata.folosiri == 0, $0.ult.folosiri != nil, !$0.ultimata.activa { $0.ultimata.folosiri = 1; $0.ultimata.incarcare = 0 } else if !$0.ultimata.activa { $0.ultimata.incarcare = min(1, $0.ultimata.incarcare + Lupta.dt / 3) } }
                if r.lupta.ultimataGata, r.lupta.inamici.contains(where: { $0.expus && $0.p.y > 120 }) { r.atinge() }
                if r.lupta.ultimata.activa != activa { activa.toggle(); if activa { folosite += 1 } }
                r.cadru(Lupta.dt); r.semnale.removeAll(keepingCapacity: true); if r.lupta.faza == .victorie { break }
            }
            #expect(folosite >= 3, "\(u) \(s): \(folosite)")
        }
    }
}
