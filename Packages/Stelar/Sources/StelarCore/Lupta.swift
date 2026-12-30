import Foundation

public enum Ecran {
    public static let w = 208.0, h = 248.0
    /// Nava este mică și stă în ultima optime a ecranului, jos; restul este al inamicilor.
    public static let navaY = 24.0, margine = 28.0
    /// Cât din mărimea desenată au nava și inamicii în luptă.
    public static let scaraNava = 0.6, scaraInamic = 0.72
}

public enum Faza: Equatable, Sendable { case intrare, lupta, victorie, infrangere }

public struct Nava: Sendable {
    public var x = Ecran.w / 2, viata = 3, viataMax = 3, scut = true, invulnerabil = 0.0, scutReface = 0.0
    public var damage = 1.0, pauzaFoc = 0.115, racire = 0.0, tun = 0
    /// Cadre de la ultima salvă a fiecărui tun, pentru recul.
    public var recul = (99.0, 99.0)
    public static let raza = 3.8, razaRazant = 12.5
}
public enum StareInamic: Sendable { case liber, intra, tine, plonjeaza, tinteste, atac, pleaca }
public struct Inamic: Sendable {
    public var stare = StareInamic.liber, tip = 0, p = V2.zero, pp = V2.zero, viata = 0.0, viataMax = 1.0, scut = 0.0, scutMax = 0.0
    public var t = 0.0, asteapta = 0.0, durata = 1.0, loc = V2.zero, val = 0, foc = 0.0
    /// Tras de Singularitate: abaterea de la drumul lui.
    public var tras = V2.zero
    public var lovit = 99.0, scutLovit = 99.0, varsta = 0.0, faza = 0.0
    public var drum: (V2, V2, V2, V2) = (.zero, .zero, .zero, .zero)
    public var viu: Bool { stare != .liber }
    /// Vizibil pe ecran și deci atacabil.
    public var expus: Bool { viu && p.y < Ecran.h + 4 && p.y > -10 && asteapta <= 0 }
}
public struct Glont: Sendable { public var viu = false, p = V2.zero, v = V2.zero, varsta = 0.0, razant = false, greu = false }
public struct Prada: Sendable { public var viu = false, p = V2.zero, v = V2.zero, varsta = 0.0, valoare = 0; public var bonus: Bonus? }
public enum Bonus: Int, CaseIterable, Codable, Sendable { case rapid, dubla, scut, magnet }
/// Coloană de lumină a unui boss: întâi anunț, apoi rază.
public struct Coloana: Sendable { public var viu = false, x = 0.0, latime = 26.0, t = 0.0, anunt = 0.95, tine = 0.55, brat = 0; public var activa: Bool { viu && t >= anunt && t < anunt + tine } }

public enum Ev: Sendable, Equatable {
    case foc(tun: Int), focInamic(V2), lovit(V2), scutLovit(V2, Int), distrus(tip: Int, V2, V2), razant(V2)
    case navaLovita(V2, scut: Bool), scutRefacut, navaDistrusa
    case ultimata, ultimataDescarcare, ultimataFinal, ultimataGata, preaDevreme
    case moneda(V2), bonus(Bonus), val(Int)
    case bossIntra, bossPregateste(String), bossRaza(Double), bossFaza(Int), piesaRupta(V2, Int), bossDistrus(V2)
    case implozie(V2), victorie, infrangere
}

public struct UltimataActiva: Sendable {
    public enum Pas: Sendable { case liber, aduna, pauza, descarca, stinge }
    public var pas = Pas.liber, t = 0.0, tinta = V2(Ecran.w / 2, 160), incarcare = 0.0, folosiri = 0
    public static let aduna = 0.15, pauza = 0.06, stinge = 0.35
    public var activa: Bool { pas != .liber }
}

public struct Rezultat: Codable, Equatable, Sendable { public var victorie = false, stele = 0, monede = 0, scor = 0, timp = 0.0, faraLovitura = false, distruse = 0, serie = 0
    public init(victorie: Bool = false, stele: Int = 0, monede: Int = 0, scor: Int = 0, timp: Double = 0, faraLovitura: Bool = false, distruse: Int = 0, serie: Int = 0) {
        self.victorie = victorie; self.stele = stele; self.monede = monede; self.scor = scor; self.timp = timp; self.faraLovitura = faraLovitura; self.distruse = distruse; self.serie = serie
    }
}

/// Ce aduce jucătorul în luptă.
public struct Echipare: Codable, Equatable, Sendable {
    public var nava = "scanteia", arma = "impuls", ultimata = "nova"
    public var damage = 0, atac = 0, viata = 0, magnet = 0
    public init(nava: String = "scanteia", ultimata: String = "nova") { self.nava = nava; self.ultimata = ultimata }
}

/// O luptă întreagă, cu pas fix de 60 Hz. Nu știe nimic despre ecran, sunet sau ceas.
public struct Lupta: Sendable {
    public static let dt = 1.0 / 60
    public static let maxInamici = 36, maxGloante = 30, maxTrageri = 40, maxPrada = 26, maxColoane = 2
    public let nivel: Nivel, echipare: Echipare, cat: Catalog, ult: TipUltimata
    public private(set) var faza = Faza.intrare
    public var nava = Nava()
    public var inamici = ContiguousArray(repeating: Inamic(), count: maxInamici)
    public var gloante = ContiguousArray(repeating: Glont(), count: maxGloante)
    public var trageri = ContiguousArray(repeating: Glont(), count: maxTrageri)
    public var prada = ContiguousArray(repeating: Prada(), count: maxPrada)
    public var coloane = ContiguousArray(repeating: Coloana(), count: maxColoane)
    public var boss: Boss?
    public var ultimata = UltimataActiva()
    public var evenimente = ContiguousArray<Ev>()
    public var timp = 0.0, tick = 0, scor = 0, monede = 0, serie = 0, serieMax = 0, distruse = 0, lovituri = 0
    /// Oprirea scurtă la impacturi mari. Nava se mișcă și în timpul ei.
    public var inghet = 0
    public var bonusuri = [0.0, 0.0, 0.0, 0.0]
    public var zar: Zar
    var valUrmator = 0, asteptare = 0.9, valDe = 0.0, plonjeuDe = 0.0, viiInVal = 0, deLaBonus = 6.0, tapVechi = -1.0, sfarsit = 0.0, potPlatit = 0.0
    var greutateTotala = 1.0
    public let recompensa: Double
    /// Monedele mici se strâng până fac una mai mare: puține pe ecran, aceeași sumă.
    var monedaMinima: Int { max(1, Int((recompensa * 0.65 / 18).rounded())) }

    public init(nivel n: Int, echipare: Echipare = Echipare(), cat: Catalog = .comun, seed: UInt64? = nil, reluat: Bool = false) {
        nivel = cat.nivel(n); self.echipare = echipare; self.cat = cat; ult = cat.ultimata(echipare.ultimata); zar = Zar(seed ?? UInt64(n) &* 7919 &+ 11)
        let s = cat.nava(echipare.nava), e = Economie.self
        nava.damage = s.damage * e.efect(echipare.damage, .damage); nava.pauzaFoc = max(0.05, 0.115 / (s.atac * e.efect(echipare.atac, .atac)))
        nava.viataMax = s.viata + e.vieti(echipare.viata); nava.viata = nava.viataMax
        ultimata.folosiri = ult.folosiri ?? 0; ultimata.incarcare = ult.reincarcare == nil ? 1 : 0.55
        recompensa = e.recompensa(nivel: n) * (reluat ? e.reluare : 1)
        greutateTotala = max(1, nivel.valuri.reduce(0) { $0 + Double($1.nr) * cat.inamici[cat.tip($1.tip)].greutate } + (nivel.boss != nil ? 14 : 0))
        evenimente.reserveCapacity(64)
    }

    // MARK: comenzi
    /// Coroana mută nava direct, în afara pasului fix, ca răspunsul să apară în primul cadru desenat.
    public mutating func muta(_ dx: Double) { guard faza != .infrangere else { return }; nava.x = clamp(nava.x + dx, Ecran.margine, Ecran.w - Ecran.margine) }
    /// Atingerea. Dacă ultimata este gata pornește pe loc; una făcută cu cel mult 0,3 s prea devreme se ține minte.
    public mutating func atinge() {
        guard faza == .lupta || faza == .intrare, !ultimata.activa else { return }
        if faza == .lupta, ultimataGata { porneste(); return }
        tapVechi = timp
        if faza == .lupta, (ult.reincarcare.map { (1 - ultimata.incarcare) * $0 } ?? 9) > 0.3 { tapVechi = -1; evenimente.append(.preaDevreme) }
    }
    public var ultimataGata: Bool { !ultimata.activa && ultimata.incarcare >= 1 && (ult.folosiri == nil || ultimata.folosiri > 0) }
    private mutating func porneste() {
        tapVechi = -1; ultimata.pas = .aduna; ultimata.t = 0; evenimente.append(.ultimata)
        if ult.folosiri != nil { ultimata.folosiri -= 1 } else { ultimata.incarcare = 0 }
        if ult.id == "singularitate" {
            // se deschide unde sunt cei mai mulți
            var c = V2.zero, n = 0.0; for e in inamici where e.expus && e.p.y > 100 { c = c + e.p; n += 1 }
            if let b = boss, n == 0 { c = b.p; n = 1 }
            ultimata.tinta = n > 0 ? V2(clamp(c.x / n, 55, Ecran.w - 55), clamp(c.y / n, 135, 190)) : V2(Ecran.w / 2, 165)
        }
    }
    public var multiplicator: Double { min(3, 1 + Double(serie) * 0.03) }
    public var fractieBoss: Double { boss.map { max(0, $0.viata / $0.viataMax) } ?? 0 }
    public var bossPrezent: Bool { boss.map { $0.pas != .mort } ?? false }

    /// Timpul trece doar pentru decor: ecranul de pornire și exercițiul de coroană.
    public mutating func odihna(_ d: Double) { timp += d }

    // MARK: pasul fix
    public mutating func pas() {
        tick += 1; let dt = Self.dt
        nava.recul.0 += dt; nava.recul.1 += dt
        if inghet > 0 { inghet -= 1; if ultimata.pas == .aduna || ultimata.pas == .pauza { pasUltimata(dt) }; return }
        timp += dt; nava.invulnerabil = max(0, nava.invulnerabil - dt)
        for i in 0..<4 { bonusuri[i] = max(0, bonusuri[i] - dt) }
        switch faza {
        case .intrare: if timp > 0.85 { faza = .lupta }
        case .lupta:
            if !nava.scut { nava.scutReface += dt; if nava.scutReface > 9 { nava.scut = true; evenimente.append(.scutRefacut) } }
            if let r = ult.reincarcare, !ultimata.activa, ultimata.incarcare < 1 { incarca(dt / r) } else if ult.reincarcare == nil, !ultimata.activa, ultimata.incarcare < 1 { incarca(dt / 1.5) }
            if tapVechi >= 0 { if ultimataGata { porneste() } else if timp - tapVechi > 0.32 { tapVechi = -1 } }
            foc(dt); valuri(dt); deLaBonus += dt
        case .victorie: sfarsit += dt
        case .infrangere: sfarsit += dt
        }
        pasUltimata(dt); pasInamici(dt); if boss != nil { pasBoss(dt) }; pasGloante(dt); pasPrada(dt)
    }
    mutating func incarca(_ d: Double) { let v = ultimata.incarcare; ultimata.incarcare = min(1, v + d); if v < 1, ultimata.incarcare >= 1, ult.folosiri == nil || ultimata.folosiri > 0 { evenimente.append(.ultimataGata) } }

    private mutating func foc(_ dt: Double) {
        nava.racire -= dt; guard nava.racire <= 0, ultimata.pas != .aduna, ultimata.pas != .pauza, !(ult.id == "nova" && ultimata.pas == .descarca) else { return }
        nava.racire += nava.pauzaFoc * (bonusuri[Bonus.rapid.rawValue] > 0 ? 0.62 : 1); if nava.racire < -0.05 { nava.racire = 0 }
        let s = nava.tun == 0 ? -1.0 : 1.0, dubla = bonusuri[Bonus.dubla.rawValue] > 0
        for k in 0..<(dubla ? 2 : 1) { trage(V2(nava.x + s * 14.7 * Ecran.scaraNava * (k == 0 ? 1 : -1), Ecran.navaY + 23 * Ecran.scaraNava)) }
        if nava.tun == 0 || dubla { nava.recul.0 = 0 }; if nava.tun == 1 || dubla { nava.recul.1 = 0 }
        evenimente.append(.foc(tun: nava.tun)); nava.tun ^= 1
    }
    private mutating func trage(_ p: V2) { for i in trageri.indices where !trageri[i].viu { trageri[i] = Glont(viu: true, p: p, v: V2(0, 430)); return } }
    mutating func trageInamic(_ p: V2, _ v: V2, greu: Bool = false) { for i in gloante.indices where !gloante[i].viu { gloante[i] = Glont(viu: true, p: p, v: v, greu: greu); return } }

    // MARK: valuri
    private mutating func valuri(_ dt: Double) {
        asteptare -= dt; valDe += dt
        viiInVal = 0; for e in inamici where e.viu { viiInVal += 1 }
        if boss != nil { if boss!.pas == .mort, viiInVal == 0, boss!.t > 1.3 { incheie(true) }; return }
        if valUrmator < nivel.valuri.count {
            // asalt: valul următor pornește cât mai sunt câțiva din cel dinainte, tot mai mulți cu fiecare val
            let v = nivel.valuri[valUrmator], putini = viiInVal <= (v.pana ?? 0), gata = asteptare <= 0 && (putini || (v.dupa > 0 && valDe > v.dupa))
            if gata, viiInVal + v.nr <= Self.maxInamici { lanseaza(v); valUrmator += 1; valDe = 0; asteptare = 0.45 }
            else if !putini { asteptare = max(asteptare, 0.35) }
            // cine nu a fost doborât pleacă, ca nivelul să nu se lungească
            if viiInVal > 0, valDe > 15 { for i in inamici.indices where inamici[i].stare == .tine { inamici[i].stare = .pleaca; inamici[i].t = 0; inamici[i].drum.0 = inamici[i].p } }
        } else if viiInVal == 0 {
            if let b = nivel.boss, let t = cat.bosi.first(where: { $0.id == b }) { boss = Boss(t, viata: nivel.viata); evenimente.append(.bossIntra); curataGloante() }
            else if asteptare <= 0 { incheie(true) }
        } else {
            asteptare = 0.5
            if valDe > 15 { for i in inamici.indices where inamici[i].stare == .tine { inamici[i].stare = .pleaca; inamici[i].t = 0; inamici[i].drum.0 = inamici[i].p } }
        }
    }
    mutating func curataGloante() { for i in gloante.indices { gloante[i].viu = false } }
    private mutating func incheie(_ v: Bool) {
        guard faza == .lupta else { return }; faza = v ? .victorie : .infrangere; sfarsit = 0; curataGloante(); for i in coloane.indices { coloane[i].viu = false }
        if v { monede += Int((recompensa * 0.35 + potPlatit).rounded()); potPlatit = 0; if lovituri == 0 { monede += Int((recompensa * 0.12).rounded()) } }
        evenimente.append(v ? .victorie : .infrangere)
    }
    public var rezultat: Rezultat {
        let v = faza == .victorie, bun = v ? 1 + (lovituri == 0 ? 1 : 0) + (timp <= nivel.timp || serieMax >= 40 ? 1 : 0) : 0
        return Rezultat(victorie: v, stele: bun, monede: monede, scor: scor, timp: timp, faraLovitura: lovituri == 0, distruse: distruse, serie: serieMax)
    }

    /// Locurile unei formații, față de centrul ecranului.
    static func loc(_ forma: String, _ i: Int, _ n: Int, _ y: Double) -> V2 {
        // peste 8 inamici: mai multe rânduri, unul sub altul, decalate
        if n > 8, forma != "cerc" {
            let r = (n + 7) / 8, m = (n + r - 1) / r, q = i / m, k = min(m, n - q * m), l = loc(forma == "doua" ? "linie" : forma, i % m, k, y); return V2(clamp(l.x + (q % 2 == 0 ? -4 : 4), -84, 84), l.y - Double(q) * 19)
        }
        let c = Double(n - 1) / 2, k = Double(i) - c, w = min(22.0, 158 / Double(max(1, n - 1)))
        switch forma {
        case "arc": return V2(k * w, y + 13 * cos(k / max(1, c) * 1.35) - 6)
        case "v": return V2(k * w, y - 14 + abs(k) / max(1, c) * 24)
        case "unda": return V2(k * w, y + sin(Double(i) * 1.35) * 8)
        case "cerc":
            let mic = n > 12 ? n * 2 / 5 : 0, a = i < mic ? Double(i) / Double(mic) * 2 * .pi : Double(i - mic) / Double(n - mic) * 2 * .pi; return i < mic ? V2(cos(a) * 38, y - 14 + sin(a) * 15) : V2(cos(a) * 76, y - 14 + sin(a) * 33)
        case "doua": let r = i % 2, q = Double(i / 2) - Double(n / 2 - 1) / 2; return V2(q * 40 + (r == 0 ? -8 : 8), y + (r == 0 ? 13 : -14))
        default: return V2(k * min(n > 5 ? 22 : 44, 154 / Double(max(1, n - 1))), y)
        }
    }
    /// Cel mai apropiat loc neocupat: valurile se suprapun, dar inamicii nu stau unul peste altul și nu urcă peste cifrele de sus.
    private func liber(_ p: V2) -> V2 {
        func gol(_ q: V2) -> Bool { for e in inamici where e.viu { let d = e.loc - q; if abs(d.x) < 17, abs(d.y) < 14 { return false } }; return true }
        if gol(p) { return p }; var bun = p, cost = 1e9
        var y = 197.0; while y >= 112 { var x = 20.0; while x <= Ecran.w - 20 { let q = V2(x, y), c = abs(x - p.x) + abs(y - p.y) * 1.3; if c < cost, gol(q) { cost = c; bun = q }; x += 6 }; y -= 7 }
        return bun
    }
    private mutating func lanseaza(_ v: Val) {
        let t = cat.tip(v.tip), d = cat.inamici[t]; evenimente.append(.val(valUrmator)); plonjeuDe = v.plonjeu * 1.3
        var k = 0
        for i in inamici.indices where !inamici[i].viu {
            guard k < v.nr else { break }
            var e = Inamic(); e.stare = .intra; e.tip = t; e.viata = d.viata * nivel.viata; e.viataMax = e.viata; e.scut = d.scut * nivel.viata; e.scutMax = e.scut; e.val = valUrmator
            let l = Self.loc(v.forma, k, v.nr, v.y); e.loc = liber(V2(l.x + Ecran.w / 2, min(l.y, 197))); e.asteapta = Double(k) * v.ritm; e.durata = 1.45; e.faza = Double(k) * 0.7
            let s = v.intrare == "stanga" ? -1.0 : 1.0
            switch v.intrare {
            case "stanga", "dreapta": e.drum = (V2(Ecran.w / 2 + s * 128, 236), V2(Ecran.w / 2 + s * 40, 138), V2(Ecran.w / 2 - s * 58, 158), e.loc)
            default: let q = k % 2 == 0 ? 1.0 : -1.0; e.drum = (V2(Ecran.w / 2 + q * 24, 272), V2(Ecran.w / 2 + q * 74, 212), V2(Ecran.w / 2 + q * 20, 146), e.loc)
            }
            e.p = e.drum.0; e.pp = e.p; e.foc = d.pauza * (0.45 + 0.75 * zar.unit()) / nivel.foc
            inamici[i] = e; k += 1
        }
    }

    // MARK: inamici
    private func leagan(_ e: Inamic) -> V2 { V2(sin(timp * 1.15 + e.loc.y * 0.02) * 9, sin(timp * 1.9 + e.faza) * 2.6) }
    private mutating func pasInamici(_ dt: Double) {
        let hold = ultimata.pas == .descarca && ult.id == "singularitate" && ultimata.t > 0.25
        // plonjări: pe rând, niciodată mai mult de trei deodată
        if faza == .lupta, valUrmator > 0, valUrmator <= nivel.valuri.count {
            let v = nivel.valuri[valUrmator - 1]
            if v.plonjeu > 0 {
                plonjeuDe -= dt
                if plonjeuDe <= 0 {
                    plonjeuDe = v.plonjeu * zar.range(0.8, 1.2) / max(0.6, nivel.foc)
                    var n = 0, inAer = 0; for e in inamici where e.viu { if e.stare == .tine, cat.inamici[e.tip].fel == "plonjor" { n += 1 } else if e.stare == .plonjeaza { inAer += 1 } }
                    if n > 0, inAer < 3 { var pick = zar.below(n); for i in inamici.indices where inamici[i].stare == .tine && cat.inamici[inamici[i].tip].fel == "plonjor" { if pick == 0 { plonjeaza(i); break }; pick -= 1 } }
                }
            }
        }
        for i in inamici.indices where inamici[i].viu {
            var e = inamici[i]; let d = cat.inamici[e.tip]; e.pp = e.p; e.lovit += dt; e.scutLovit += dt
            if e.asteapta > 0 { e.asteapta -= dt; inamici[i] = e; continue }
            e.t += dt; e.varsta += dt; var p = e.p - e.tras
            switch e.stare {
            case .intra:
                let u = Curba.lin(e.t / e.durata) * 0.35 + clamp(e.t / e.durata, 0, 1) * 0.65, s = leagan(e), k = Curba.lin((e.t / e.durata - 0.6) / 0.4)
                p = traseu([e.drum.0, e.drum.1, e.drum.2, e.drum.3], u) + s * k
                if e.t >= e.durata { e.stare = .tine; e.t = 0 }
            case .tine:
                p = e.loc + leagan(e)
                if faza == .lupta, !hold { e.foc -= dt }
                if e.foc <= 0 {
                    if d.fel == "kamikaze" { e.stare = .tinteste; e.t = 0; e.foc = d.pauza }
                    else if d.foc != "nimic" { e.stare = .tinteste; e.t = 0; e.foc = d.pauza * zar.range(0.85, 1.25) / nivel.foc }
                }
            case .tinteste:
                // anunț de 0,65 s: se încarcă vizibil înainte să tragă sau să plonjeze
                p = e.loc + leagan(e)
                if d.fel == "kamikaze" {
                    // se aliniază după navă, apoi rămâne pe direcția aleasă
                    let u = e.t / 0.7; e.loc.x += clamp(nava.x - e.loc.x, -95 * dt, 95 * dt) * (u < 0.72 ? 1 : 0); p = e.loc + leagan(e) * (1 - Curba.lin(u)); p.y += 7 * Curba.lin(u)
                    if u >= 1 { e.stare = .atac; e.t = 0; e.drum.0 = p }
                } else if e.t >= 0.65 {
                    e.stare = .tine; e.t = 0; let o = V2(e.p.x, e.p.y - d.raza), to = (V2(nava.x, Ecran.navaY) - o).unit
                    if o.y > 95 {
                        if d.foc == "trei" { for q in [-0.30, 0, 0.30] { trageInamic(o, V2(to.x * cos(q) - to.y * sin(q), to.x * sin(q) + to.y * cos(q)) * d.viteza) } } else { trageInamic(o, to * d.viteza) }
                        evenimente.append(.focInamic(o))
                    }
                }
            case .atac:
                p = V2(e.drum.0.x, e.drum.0.y - d.viteza * (e.t < 0.25 ? e.t * e.t / 0.5 : e.t - 0.125))
                if p.y < -30 { e.stare = .plonjeaza; e.t = 0.72 * 2.6; e.durata = 2.6; e.drum = (V2(e.p.x, 60), V2(e.p.x, -60), V2(e.loc.x, Ecran.h + 46), e.loc) }
            case .plonjeaza:
                // coboară în arc pe lângă navă, iese jos și revine de sus la locul lui
                let u = e.t / e.durata
                if u < 0.62 { p = traseu([e.drum.0, e.drum.1, e.drum.2, e.drum.3], Curba.lin(u / 0.62) * 0.45 + u / 0.62 * 0.55) }
                else { let k = (u - 0.62) / 0.38; p = V2(e.loc.x, mix(Ecran.h + 42, e.loc.y, Curba.iesire(k))) + leagan(e) * Curba.lin(k); if e.pp.y < 100 { e.pp = p } }
                if u >= 1 { e.stare = .tine; e.t = 0; e.foc = max(e.foc, 1) }
            case .pleaca:
                p = V2(e.drum.0.x + leagan(e).x * 0.3, e.drum.0.y + 110 * Curba.intrare(e.t / 1.1)); if e.t > 1.1 { e.stare = .liber }
            case .liber: break
            }
            if hold, (ultimata.tinta - p).length < 86 { let c = ultimata.tinta - p, k = Curba.lin((ultimata.t - 0.25) / 1.1); let want = c * (0.86 * k) + V2(-c.y, c.x) * (0.35 * k * (1 - k)); e.tras = e.tras + (want - e.tras) * min(1, dt * 9) }
            else if e.tras != .zero { e.tras = e.tras * max(0, 1 - dt * 4); if e.tras.length < 0.2 { e.tras = .zero } }
            e.p = p + e.tras; inamici[i] = e
            if e.viu, faza == .lupta, nava.invulnerabil <= 0, abs(e.p.x - nava.x) < d.raza + 4, abs(e.p.y - Ecran.navaY) < d.raza + 6 { loveste(V2((e.p.x + nava.x) / 2, Ecran.navaY + 5)); raneste(i, 6, e.p) }
        }
    }
    private mutating func plonjeaza(_ i: Int) {
        var e = inamici[i]; e.stare = .plonjeaza; e.t = 0; e.durata = 3.4; let s = e.p.x < nava.x ? 1.0 : -1.0
        e.drum = (e.p, V2(clamp(e.p.x - s * 34, 14, 194), e.p.y + 10), V2(clamp(nava.x - s * 30, 10, 198), 92), V2(clamp(nava.x + s * 46, 4, 204), -36)); inamici[i] = e
    }
    /// Lovește inamicul `i`. Scutul se consumă primul.
    mutating func raneste(_ i: Int, _ dmg: Double, _ at: V2) {
        guard inamici[i].viu else { return }
        if inamici[i].scut > 0 { inamici[i].scut -= dmg; inamici[i].scutLovit = 0; evenimente.append(.scutLovit(at, i)); if inamici[i].scut > 0 { return }; inamici[i].scut = 0; return }
        inamici[i].viata -= dmg; inamici[i].lovit = 0
        if inamici[i].viata <= 0 { distruge(i) } else { evenimente.append(.lovit(at)) }
    }
    private mutating func distruge(_ i: Int) {
        let e = inamici[i], d = cat.inamici[e.tip]; inamici[i].stare = .liber; distruse += 1; serie += 1; serieMax = max(serie, serieMax)
        scor += Int(d.scor * multiplicator); evenimente.append(.distrus(tip: e.tip, e.p, (e.p - e.pp) * 60)); inghet = max(inghet, d.greutate > 2 ? 2 : 0)
        plateste(d.greutate, la: e.p)
        if deLaBonus >= 12, e.p.y > 90 { deLaBonus = 0; let b = Bonus.allCases[zar.below(nava.scut ? 4 : 3) % 4]; arunca(Prada(viu: true, p: e.p, v: V2(0, 26), bonus: b)) }
    }
    mutating func plateste(_ g: Double, la p: V2, bucati: Int = 1) {
        potPlatit += recompensa * 0.65 * g / greutateTotala * multiplicator; let n = Int(potPlatit); guard n >= (g > 5 ? 1 : monedaMinima) else { return }; potPlatit -= Double(n)
        let k = min(bucati, n); for q in 0..<k { let a = zar.range(-1, 1); arunca(Prada(viu: true, p: p, v: V2(a * 46, zar.range(18, 62)), valoare: n / k + (q < n % k ? 1 : 0))) }
    }
    private mutating func arunca(_ p: Prada) {
        for i in prada.indices where !prada[i].viu { prada[i] = p; return }
        monede += p.valoare      // fără loc pe ecran: moneda se adună direct, nu se pierde
    }

    // MARK: nava
    mutating func loveste(_ at: V2) {
        guard faza == .lupta, nava.invulnerabil <= 0 else { return }
        let scut = nava.scut; nava.scutReface = 0; nava.invulnerabil = 1.2; serie = 0; lovituri += 1; inghet = max(inghet, 3)
        if scut { nava.scut = false } else { nava.viata -= 1 }
        evenimente.append(.navaLovita(at, scut: scut))
        if nava.viata <= 0 { evenimente.append(.navaDistrusa); let bani = monede; incheie(false); monede = max(bani, Int(recompensa * 0.1)) }
    }

    private mutating func pasGloante(_ dt: Double) {
        let forta = nava.damage
        for i in trageri.indices where trageri[i].viu {
            trageri[i].varsta += dt; trageri[i].p.y += trageri[i].v.y * dt; let p = trageri[i].p
            if p.y > Ecran.h + 8 { trageri[i].viu = false; continue }
            if let b = boss, b.atins(p) { trageri[i].viu = false; ranesteBoss(forta, p); continue }
            for j in inamici.indices where inamici[j].expus {
                let r = cat.inamici[inamici[j].tip].raza + (inamici[j].scut > 0 ? 4 : 1), q = inamici[j].p
                if abs(q.x - p.x) < r + 1.5, abs(q.y - p.y) < r + 5 { trageri[i].viu = false; raneste(j, forta, V2(p.x, min(p.y, q.y - r * 0.4))); break }
            }
        }
        let c = V2(nava.x, Ecran.navaY + 1), raza = ultimata.pas == .descarca && ult.id == "nova"
        for i in gloante.indices where gloante[i].viu {
            gloante[i].varsta += dt; gloante[i].p = gloante[i].p + gloante[i].v * dt; let p = gloante[i].p
            if p.y < -10 || p.y > Ecran.h + 14 || p.x < -10 || p.x > Ecran.w + 10 { gloante[i].viu = false; continue }
            if raza, p.y > Ecran.navaY, abs(p.x - nava.x) < 21 { gloante[i].viu = false; continue }
            if ultimata.pas == .descarca, ult.id == "singularitate", ultimata.t > 0.25 {
                let d = ultimata.tinta - p, l = d.length; if l < 8 { gloante[i].viu = false; continue }; if l < 95 { gloante[i].p = p + d.unit * (150 * dt * (1.25 - l / 95)) }
            }
            guard faza == .lupta else { continue }; let l = (gloante[i].p - c).length, r = gloante[i].greu ? 4.5 : 3.0
            if l < Nava.raza + r { if nava.invulnerabil <= 0 { gloante[i].viu = false; loveste(p) } }
            else if l < Nava.razaRazant, !gloante[i].razant, nava.invulnerabil <= 0, p.y < c.y + 5 { gloante[i].razant = true; scor += Int(25 * multiplicator); if ult.reincarcare != nil, !ultimata.activa { incarca(0.035) }; evenimente.append(.razant(p)) }
        }
        for i in coloane.indices where coloane[i].viu {
            coloane[i].t += dt; let q = coloane[i]; if q.t >= q.anunt, q.t - dt < q.anunt { evenimente.append(.bossRaza(q.x)) }
            if q.activa, abs(q.x - nava.x) < q.latime / 2 + Nava.raza - 1 { loveste(V2(nava.x + (q.x - nava.x) * 0.4, Ecran.navaY + 9)) }
            if q.t > q.anunt + q.tine + 0.3 { coloane[i].viu = false }
        }
    }
    private mutating func pasPrada(_ dt: Double) {
        let raza = bonusuri[Bonus.magnet.rawValue] > 0 ? 400.0 : 58 * Economie.efect(echipare.magnet, .magnet), tot = faza == .victorie
        for i in prada.indices where prada[i].viu {
            var q = prada[i]; q.varsta += dt; let d = V2(nava.x, Ecran.navaY) - q.p, l = d.length
            if (tot || l < raza) && q.varsta > 0.35 { let v = 120 + 260 * Curba.lin((q.varsta - 0.35) / 0.6); q.v = q.v + (d.unit * v - q.v) * min(1, dt * 9) }
            else { q.v.y += (-(q.bonus == nil ? 62 : 38) - q.v.y) * min(1, dt * 2.2); q.v.x *= 1 - min(1, dt * 2.4) }
            q.p = q.p + q.v * dt; q.p.x = clamp(q.p.x, 8, Ecran.w - 8)
            if l < 13 { q.viu = false; if let b = q.bonus { ia(b) } else { monede += q.valoare; evenimente.append(.moneda(q.p)) } } else if q.p.y < -12 { q.viu = false; if q.bonus == nil { monede += q.valoare / 2 } }
            prada[i] = q
        }
    }
    private mutating func ia(_ b: Bonus) { if b == .scut { nava.scut = true; nava.scutReface = 0 } else { bonusuri[b.rawValue] = b == .magnet ? 10 : 6.5 }; evenimente.append(.bonus(b)) }

    // MARK: ultimata
    private mutating func pasUltimata(_ dt: Double) {
        guard ultimata.activa else { return }; ultimata.t += dt; let t = ultimata.t
        switch ultimata.pas {
        case .aduna: if t >= UltimataActiva.aduna { ultimata.pas = .pauza; ultimata.t = 0; inghet = max(inghet, 4) }
        case .pauza: if t >= UltimataActiva.pauza { ultimata.pas = .descarca; ultimata.t = 0; evenimente.append(.ultimataDescarcare); if ult.id == "nova" { for i in gloante.indices where gloante[i].viu && (gloante[i].p - V2(nava.x, Ecran.navaY)).length < 58 { gloante[i].viu = false } } }
        case .descarca:
            if ult.id == "nova" {
                if tick % 4 == 0 {
                    let dmg = nava.damage * 2.9
                    for i in inamici.indices where inamici[i].expus && abs(inamici[i].p.x - nava.x) < 17 + cat.inamici[inamici[i].tip].raza && inamici[i].p.y > Ecran.navaY { raneste(i, dmg, inamici[i].p) }
                    if let b = boss, let at = b.raza(nava.x, 17) { ranesteBoss(dmg * 0.8, at) }
                }
                if t >= 2 { ultimata.pas = .stinge; ultimata.t = 0; evenimente.append(.ultimataFinal) }
            } else if t >= 1.75 {
                ultimata.pas = .stinge; ultimata.t = 0; inghet = max(inghet, 4); evenimente.append(.implozie(ultimata.tinta)); evenimente.append(.ultimataFinal)
                for i in inamici.indices where inamici[i].expus && (inamici[i].p - ultimata.tinta).length < 80 { inamici[i].scut = 0; raneste(i, nava.damage * 26, inamici[i].p) }
                if let b = boss, (b.p - ultimata.tinta).length < 120 { ranesteBoss(nava.damage * 52, b.p) }
                for i in gloante.indices where (gloante[i].p - ultimata.tinta).length < 100 { gloante[i].viu = false }
            }
        case .stinge: if t >= UltimataActiva.stinge { ultimata.pas = .liber; if ult.reincarcare == nil { ultimata.incarcare = 0 } }
        case .liber: break
        }
    }
}

// Folosite doar de verificările cadru cu cadru.
extension Lupta {
    public mutating func probaLovitura(_ p: V2) { nava.invulnerabil = 0; if faza == .lupta { loveste(p) } }
    public mutating func probaDistruge(_ n: Int) { var k = n; for i in inamici.indices where inamici[i].expus && k > 0 { inamici[i].scut = 0; raneste(i, 999, inamici[i].p); k -= 1 } }
}
