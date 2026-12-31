import Foundation

/// Cele 10 ultimate și cele două din trofee: Ecoul (aur) și Eclipsa Totală (obsidian). Toate răspund în cadrul atingerii: 0,15 s adună energie, 0,06 s stau în vârf, apoi descarcă.
public enum Ult: String, CaseIterable, Sendable {
    case nova, salva, puls, timp, dublura, singularitate, meteori, lancea, fenix, supernova, ecou, totala
    /// Cât ține descărcarea, în secunde.
    public var tine: Double { switch self { case .nova: 2; case .salva: 1; case .puls: 0.45; case .timp: 3; case .dublura: 6; case .singularitate: 1.75; case .meteori: 1.7; case .lancea: 0.55; case .fenix: 0.7; case .supernova: 0.95; case .ecou: 1.5; case .totala: 4 } }
    /// Nava încetează să tragă cu arma ei cât ține descărcarea.
    var opresteTirul: Bool { self == .nova || self == .lancea }
    /// Cele lungi lasă lumea la culoarea ei: lupta continuă normal în jurul lor.
    public var intuneca: Bool { self != .dublura && self != .timp && self != .salva && self != .ecou }
    static let trepte = 5
}
/// Un meteor chemat de jucător: cade spre `p` și lovește la `t` = 0.
public struct Meteor: Sendable { public var viu = false, p = V2.zero, t = 0.0, tot = 0.42; /// De unde vine.
    public var start: V2 { V2(p.x + 70, p.y + 190) } }

public struct Urma: Sendable { var tick: Int, dx: Double, g: Glont }

extension Lupta {
    /// Unde stă soarele negru al Eclipsei Totale.
    public static let soareNegru = V2(104, 168)
    public var ultimataGata: Bool { !ultimata.activa && ultimata.incarcare >= 1 && (folosiriMax == nil || ultimata.folosiri > 0) }
    /// O treaptă scurtează reîncărcarea cu 8% (cel mult 40%).
    public var reincarcare: Double? { ult.reincarcare.map { $0 * (1 - 0.08 * Double(min(Ult.trepte, echipare.ultimataTreapta))) } }
    /// La treapta 5 mai vine o folosire, dar niciodată peste 3. Eclipsa Totală rămâne la una singură.
    public var folosiriMax: Int? { ult.folosiri.map { min(3, $0 + (echipare.ultimataTreapta >= Ult.trepte && echipare.ultimata != "totala" ? 1 : 0)) } }
    var putereUlt: Double { nava.damage * (1 + 0.08 * Double(min(Ult.trepte, echipare.ultimataTreapta))) * (1 + 0.4 * Double(are(.amplificare))) }
    /// Trofeul de aur: ține minte tot ce a tras nava în ultimele 3 secunde.
    mutating func tineMinte(_ g: Glont) { ecou.append(Urma(tick: tick, dx: g.p.x - nava.x, g: g)); if ecou.count > 72 { ecou.removeFirst(24) } }
    /// Unde stă copia de lumină: în oglindă, pe cealaltă parte a ecranului.
    public var copieX: Double { let d = Ecran.w - nava.x; return abs(d - nava.x) < 34 ? clamp(nava.x + (nava.x < Ecran.w / 2 ? 34 : -34), 14, Ecran.w - 14) : d }
    public var copieActiva: Bool { fel == .dublura && ultimata.pas == .descarca }
    /// Cât de repede trece timpul pentru inamici.
    public var ritmInamici: Double { fel == .timp && ultimata.pas == .descarca ? mix(1, 0.24, min(Curba.lin(ultimata.t / 0.18), Curba.lin((Ult.timp.tine - ultimata.t) / 0.35))) : 1 }

    mutating func porneste() {
        tapVechi = -1; ultimata.pas = .aduna; ultimata.t = 0; ultimata.numar = 0; evenimente.append(.ultimata)
        if folosiriMax != nil { ultimata.folosiri -= 1 } else { ultimata.incarcare = 0 }
        if fel == .singularitate {
            // se deschide unde sunt cei mai mulți
            var c = V2.zero, n = 0.0; for e in inamici where e.expus && e.p.y > 100 { c = c + e.p; n += 1 }
            if let b = boss, n == 0 { c = b.p; n = 1 }
            ultimata.tinta = n > 0 ? V2(clamp(c.x / n, 55, Ecran.w - 55), clamp(c.y / n, 135, 190)) : V2(Ecran.w / 2, 165)
        }
    }
    /// Fenixul nefolosit salvează nava în clipa în care ar fi pierdută.
    mutating func renaste() -> Bool {
        guard fel == .fenix, ultimata.folosiri > 0, !ultimata.activa else { return false }
        ultimata.folosiri -= 1; ultimata.incarcare = 0; nava.viata = 0; nava.invulnerabil = 2.4; ultimata.pas = .descarca; ultimata.t = 0; evenimente.append(.ultimata); evenimente.append(.ultimataDescarcare); imprastieNorii(); arde(); return true
    }
    /// Explozia fenixului: umple viața și mătură jumătatea de jos.
    private mutating func arde() {
        nava.viata = min(nava.viataMax, nava.viata + 2); nava.scut = true; nava.invulnerabil = max(nava.invulnerabil, 2); curataGloante(); inghet = max(inghet, 4)
        for i in inamici.indices where inamici[i].expus { raneste(i, putereUlt * (inamici[i].p.y < 150 ? 40 : 14), inamici[i].p) }
        if let b = boss { ranesteBoss(putereUlt * 40, b.p) }
    }
    private mutating func rachetaUlt(_ k: Int) {
        let s = k % 2 == 0 ? -1.0 : 1.0, a = Double(k / 2 % 4) * 0.22 + 0.35; pune(Glont(viu: true, p: V2(nava.x + s * 7, Ecran.navaY + 4), v: V2(s * sin(a), cos(a)) * 150, fel: .rachete, dmg: putereUlt * 5, tinta: tintaLibera(V2(clamp(nava.x + s * Double(k) * 7, 10, 198), 170)))); evenimente.append(.rachetaUlt)
    }
    private mutating func meteor() {
        // pe rând peste fiecare inamic vizibil; când nu mai sunt, cad la întâmplare
        var n = 0; for e in inamici where e.expus && e.p.y > 60 { n += 1 }; var p = V2(zar.range(24, Ecran.w - 24), zar.range(120, 200))
        if let b = boss, b.pas == .lupta, ultimata.numar % 2 == 0 { p = b.p + V2(zar.range(-26, 26), zar.range(-12, 10)) } else if n > 0 { var k = (ultimata.numar * 7) % n; for e in inamici where e.expus && e.p.y > 60 { if k == 0 { p = e.p + (e.p - e.pp) * 18; break }; k -= 1 } }
        for i in meteori.indices where !meteori[i].viu { meteori[i] = Meteor(viu: true, p: p, t: 0); return }
    }

    mutating func pasUltimata(_ dt: Double) {
        for i in meteori.indices where meteori[i].viu { meteori[i].t += dt; if meteori[i].t >= meteori[i].tot { let p = meteori[i].p; meteori[i].viu = false; evenimente.append(.meteor(p)); for j in inamici.indices where inamici[j].expus && (inamici[j].p - p).length < 27 { raneste(j, putereUlt * 13, inamici[j].p) }; if let b = boss, (b.p - p).length < 52 { ranesteBoss(putereUlt * 9, p) }; for g in gloante.indices where gloante[g].viu && (gloante[g].p - p).length < 32 { gloante[g].viu = false } } }
        guard ultimata.activa else { return }; ultimata.t += dt; let t = ultimata.t
        switch ultimata.pas {
        case .aduna: if t >= UltimataActiva.aduna { ultimata.pas = .pauza; ultimata.t = 0; inghet = max(inghet, 4) }
        case .pauza: if t >= UltimataActiva.pauza { ultimata.pas = .descarca; ultimata.t = 0; evenimente.append(.ultimataDescarcare); imprastieNorii(); descarca() }
        case .descarca: tineUltimata(t, dt); if t >= fel.tine { ultimata.pas = .stinge; ultimata.t = 0; if fel == .singularitate { implozie() }; evenimente.append(.ultimataFinal) }
        case .stinge: if fel == .ecou { ecou.removeAll(keepingCapacity: true) }; if t >= UltimataActiva.stinge { ultimata.pas = .liber; if ult.reincarcare == nil { ultimata.incarcare = 0 } }
        case .liber: break
        }
    }
    /// Clipa descărcării.
    private mutating func descarca() {
        switch fel {
        case .nova: for i in gloante.indices where gloante[i].viu && (gloante[i].p - V2(nava.x, Ecran.navaY)).length < 58 { gloante[i].viu = false }
        case .ecou: let v = tick - 180; ecou.removeAll { $0.tick < v }
        case .puls: nava.scut = true; nava.scutReface = 0
        case .lancea:
            for i in inamici.indices where inamici[i].expus && abs(inamici[i].p.x - nava.x) < 25 + cat.inamici[inamici[i].tip].raza { inamici[i].scut = 0; raneste(i, putereUlt * 70, inamici[i].p) }
            for i in gloante.indices where gloante[i].viu && abs(gloante[i].p.x - nava.x) < 34 { gloante[i].viu = false }
            if let b = boss, let at = b.raza(nava.x, 30) { ranesteBoss(putereUlt * 180, at) }; inghet = max(inghet, 4); ultimata.tinta = V2(nava.x, Ecran.navaY)
        case .fenix: arde()
        case .totala: curataGloante(); for i in coloane.indices { coloane[i].viu = false }; inghet = max(inghet, 4); ultimata.tinta = Self.soareNegru
        case .supernova: curataGloante(); for i in coloane.indices { coloane[i].viu = false }; inghet = max(inghet, 4); ultimata.tinta = V2(nava.x, Ecran.navaY + 10)
        default: break
        }
    }
    /// Cât ține efectul.
    private mutating func tineUltimata(_ t: Double, _ dt: Double) {
        switch fel {
        case .nova:
            guard tick % 4 == 0 else { return }; let dmg = putereUlt * 2.9
            for i in inamici.indices where inamici[i].expus && abs(inamici[i].p.x - nava.x) < 17 + cat.inamici[inamici[i].tip].raza && inamici[i].p.y > Ecran.navaY { raneste(i, dmg, inamici[i].p) }
            if let b = boss, let at = b.raza(nava.x, 17) { ranesteBoss(dmg * 0.8, at) }
        case .salva: while ultimata.numar < 24, t >= Double(ultimata.numar) * 0.04 { rachetaUlt(ultimata.numar); ultimata.numar += 1 }
        case .ecou:
            // aceeași tragere, încă o dată, de două ori mai repede: pleacă de unde este nava acum
            let n = ecou.count; while ultimata.numar < n, t >= Double(ecou[ultimata.numar].tick - ecou[0].tick) / 120 { var g = ecou[ultimata.numar].g; ultimata.numar += 1; g.p = V2(clamp(nava.x + ecou[ultimata.numar - 1].dx, 4, Ecran.w - 4), Ecran.navaY + 14); g.dmg *= 1.5 * putereUlt / nava.damage; g.varsta = 0; g.tinta = g.fel == .rachete ? tintaLibera(g.p) : -1; pune(g) }
        case .meteori: while ultimata.numar < 18, t >= Double(ultimata.numar) * 0.085 { meteor(); ultimata.numar += 1 }
        case .puls, .supernova:
            // unda se lărgește: atinge fiecare inamic o singură dată, când ajunge la el
            let R = fel == .puls ? 132.0 : 280, r1 = Curba.iesire(t / fel.tine) * R, r0 = Curba.iesire((t - dt) / fel.tine) * R, c = V2(fel == .puls ? nava.x : ultimata.tinta.x, Ecran.navaY)
            for i in gloante.indices where gloante[i].viu && (gloante[i].p - c).length < r1 { gloante[i].viu = false; evenimente.append(.sters(gloante[i].p)) }
            for i in inamici.indices where inamici[i].expus { let l = (inamici[i].p - c).length; if l < r1, l >= r0 { if fel == .supernova { inamici[i].scut = 0 }; raneste(i, putereUlt * (fel == .puls ? 11 : 80), inamici[i].p) } }
            if let b = boss { let l = (b.p - c).length; if l < r1, l >= r0, fel == .supernova { ranesteBoss(putereUlt * 260, b.p) } }
        case .totala:
            // cât ține întunericul nu mai trage nimeni; cununa soarelui negru arde pe rând tot ce este pe ecran
            for i in gloante.indices where gloante[i].viu { gloante[i].viu = false; evenimente.append(.sters(gloante[i].p)) }; for i in coloane.indices { coloane[i].viu = false }
            guard tick % 6 == 0 else { return }; let ultim = t > fel.tine - 0.12
            for i in inamici.indices where inamici[i].expus { inamici[i].scut = 0; raneste(i, putereUlt * (ultim ? 60 : 4.5), inamici[i].p) }
            if let b = boss { ranesteBoss(putereUlt * (ultim ? 80 : 7), b.p + V2(zar.range(-20, 20), zar.range(-10, 10))) }
        case .dublura:
            ultimata.racire -= dt; if ultimata.racire <= 0 { ultimata.racire = nava.pauzaFoc * (bonusuri[Bonus.rapid.rawValue] > 0 ? 0.62 : 1); let k = ultimata.numar % 2 == 0 ? -1.0 : 1.0; ultimata.numar += 1
                // copia ochește singură, puțin în lateral
                let o = V2(copieX + k * 14.7 * Ecran.scaraNava, Ecran.navaY + 14), q = pozTinta(tintaLibera(o)).map { ($0 - o).unit } ?? V2(0, 1), a = clamp(atan2(q.x, q.y), -0.5, 0.5); pune(Glont(viu: true, p: o, v: V2(sin(a), cos(a)) * 430, fel: .impuls, dmg: putereUlt * 1.25)) }
        default: break
        }
    }
    private mutating func implozie() {
        inghet = max(inghet, 4); evenimente.append(.implozie(ultimata.tinta))
        for i in inamici.indices where inamici[i].expus && (inamici[i].p - ultimata.tinta).length < 80 { inamici[i].scut = 0; raneste(i, putereUlt * 26, inamici[i].p) }
        if let b = boss, (b.p - ultimata.tinta).length < 120 { ranesteBoss(putereUlt * 52, b.p) }
        for i in gloante.indices where (gloante[i].p - ultimata.tinta).length < 100 { gloante[i].viu = false }
    }
}
