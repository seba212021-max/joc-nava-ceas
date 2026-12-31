import Foundation

public enum Ecran {
    public static let w = 208.0, h = 248.0
    /// Nava este mică și stă în ultima optime a ecranului, jos; restul este al inamicilor.
    public static let navaY = 24.0, margine = 28.0
    /// Cât din mărimea desenată au nava și inamicii în luptă.
    public static let scaraNava = 0.6, scaraInamic = 0.72
}

public enum Faza: Equatable, Sendable { case intrare, lupta, alegere, victorie, infrangere }

public struct Nava: Sendable {
    public var x = Ecran.w / 2, viata = 3, viataMax = 3, scut = true, invulnerabil = 0.0, scutReface = 0.0
    public var damage = 1.0, putereArma = 1.0, pauzaFoc = 0.115, racire = 0.0, tun = 0
    /// Cadre de la ultima salvă a fiecărui tun, pentru recul.
    public var recul = (99.0, 99.0)
    /// Pentru particularități: elanul Cometei, dronele Roiului, transformarea Coroanei, lanțul Fulgerului, gura Eclipsei.
    public var elan = 0.0, xInainte = Ecran.w / 2, xDrone = Ecran.w / 2, racireDrone = 0.0, dronaLa = 0, transformare = 0.0, lovituri = 0, lant = 0, absoarbe = 0.0
    /// Fantoma: secunde de când o lovitură a trecut prin ea. Infinitul: cât a crescut, 0…1.
    public var umbrita = 20.0, flux = 0.0
    /// Coasa: cât mai este până poate tăia iar un proiectil.
    public var taieDe = 0.0
    public static let raza = 3.8, razaRazant = 12.5
}
public enum StareInamic: Sendable { case liber, intra, tine, plonjeaza, tinteste, atac, pleaca, dispare, apare, muta }
public struct Inamic: Sendable {
    public var stare = StareInamic.liber, tip = 0, p = V2.zero, pp = V2.zero, viata = 0.0, viataMax = 1.0, scut = 0.0, scutMax = 0.0
    public var t = 0.0, asteapta = 0.0, durata = 1.0, loc = V2.zero, val = 0, foc = 0.0
    /// Tras de Singularitate: abaterea de la drumul lui.
    public var tras = V2.zero
    /// Arde după lovitura Forjei.
    public var arde = 0.0
    public var lovit = 99.0, scutLovit = 99.0, varsta = 0.0, faza = 0.0
    public var drum: (V2, V2, V2, V2) = (.zero, .zero, .zero, .zero)
    /// Oglinda ridicată (0…1) și perechea legată prin rază; -1 = singur.
    public var oglinda = 0.0, legat = -1
    /// Lumea 3: ușile deschise (0…1), secunde de jar rămase, presiunea, și dacă a murit deja o dată.
    public var usi = 0.0, jar = 0.0, presiune = 0.0, renascut = false
    /// Lumea 4: cât îl ascunde ceața și cât a ieșit din ea un Lurker, amândouă 0…1.
    public var ceata = 0.0, iese = 0.0
    /// Lumea 5: umbra unui Echo (locul, ce va trage, de când; −1 = niciuna) și dacă și-a pierdut perechea și încă nu a plonjat.
    public var umbra = V2.zero, umbraT = -1.0, scapat = false; var umbraV = V2.zero
    public var viu: Bool { stare != .liber }
    /// Vizibil pe ecran și deci atacabil.
    public var expus: Bool { viu && p.y < Ecran.h + 4 && p.y > -10 && asteapta <= 0 }
}
public struct Glont: Sendable { public var viu = false, p = V2.zero, v = V2.zero, varsta = 0.0, razant = false, greu = false, ghid = 0.0, reflectat = false
    /// Doar la proiectilele navei: forța, ținta rachetei, cine a fost deja lovit (bitul 63 = bossul), întoarcerea bumerangului.
    public var lovite: UInt64 = 0, fel = Arma.impuls, dmg = 1.0, tinta = -1, intors = false
    /// Ciob, proiectil de dronă sau reflectat: nu mai pornește alte efecte.
    public var mic = false
    /// Proiectilul Prismei: sub înălțimea asta se desface în trei.
    public var rupe = 0.0
    /// De câte ori mai sare din marginea ecranului.
    public var sare = 0
    /// Accelerația în jos a unui jar aruncat; clipa în care o scânteie agățată pornește și viteza de atunci.
    public var cade = 0.0, sta = 0.0, apoi = V2.zero
    /// Unduirea în lateral (viteza cea mai mare, ritmul, faza) și cât își curbează drumul, în radiani pe secundă, în primele 1,3 s.
    public var unda = 0.0, ritm = 3.0, inceput = 0.0, coti = 0.0
}
public struct Prada: Sendable { public var viu = false, p = V2.zero, v = V2.zero, varsta = 0.0, valoare = 0; public var bonus: Bonus? }
public enum Bonus: Int, CaseIterable, Codable, Sendable { case rapid, dubla, scut, magnet }
/// Coloană de lumină a unui boss: întâi anunț, apoi rază.
public struct Coloana: Sendable { public var viu = false, x = 0.0, latime = 26.0, t = 0.0, anunt = 0.95, tine = 0.55, brat = 0, vx = 0.0; public var jos = false; public var activa: Bool { viu && t >= anunt && t < anunt + tine } }

public enum Ev: Sendable, Equatable {
    case foc(tun: Int), focInamic(V2), lovit(V2), scutLovit(V2, Int), distrus(tip: Int, V2, V2), razant(V2)
    case navaLovita(V2, scut: Bool), scutRefacut, navaDistrusa
    case ultimata, ultimataDescarcare, ultimataFinal, ultimataGata, preaDevreme
    case moneda(V2), bonus(Bonus), val(Int)
    case bossIntra, bossPregateste(String), bossRaza(Double), bossFaza(Int), piesaRupta(V2, Int), bossDistrus(V2)
    case repara(V2, V2), mina(V2), salt(V2)
    case arc(V2, V2), pocnet(V2), vartej(V2), rachetaUlt, meteor(V2), sters(V2), arde(V2), absorbit(V2)
    /// Un proiectil s-a reflectat într-un cristal: locul și cristalul.
    case reflexie(V2, Int)
    /// Lumea 2: salvă întoarsă de o oglindă, piatra spartă a unui Rockling, proiectil desfăcut, rază de legătură lovită.
    case oglinda(V2, Int), piatra(V2), prisma(V2), legatura(V2)
    /// Un proiectil a sărit din marginea ecranului; bossul a crescut un cristal.
    case perete(V2), cristalNou(V2)
    /// Lumea 3: valul de căldură (anunț, apoi pornire), proiectil ars de el, inamic devenit jar sau reaprins, uși închise lovite, scânteie pornită.
    case caldura(Bool), ars(V2), jar(V2, Bool), usi(V2), porneste(V2)
    /// Lumea 4: un nor nou și unul risipit.
    case nor(V2), risipit(V2, Int)
    /// Lumea 5: mareea (direcția; întâi anunț, apoi trage), un Binary rămas singur, umbra unui Echo a tras, bossul strânge proiectile într-un punct.
    case maree(Double, Bool), scapa(V2), ecou(V2), strange(V2)
    case implozie(V2), victorie, infrangere
    /// Răsplăți din trofee: o lovitură a trecut prin Fantoma; Pip a prins o monedă.
    case strabate(V2), prinde(V2)
    case valEndless(Int), valCurat, alegere, putere(Putere), critic(V2), trofeu(Int)
}

public struct UltimataActiva: Sendable {
    public enum Pas: Sendable { case liber, aduna, pauza, descarca, stinge }
    public var pas = Pas.liber, t = 0.0, tinta = V2(Ecran.w / 2, 160), incarcare = 0.0, folosiri = 0, numar = 0, racire = 0.0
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
    public var damage = 0, atac = 0, viata = 0, magnet = 0, armaTreapta = 0, ultimataTreapta = 0
    public var vopsea = "originala", coada = "originala"
    /// Răsplățile pornite: „cristalizare”, „companie”, „tema”.
    public var extra: [String] = []
    /// Inamicii se sparg altfel decât prin foc.
    public var sparge: Bool { extra.contains { x in Catalog.comun.extra.contains { $0.id == x && $0.fel == 0 } } }
    /// Ajutorul oferit după trei înfrângeri la rând: o viață în plus și inamici care trag mai rar.
    public var ajutor = false
    public init(nava: String = "scanteia", arma: String = "impuls", ultimata: String = "nova", damage: Int = 0, atac: Int = 0, viata: Int = 0, treaptaUltimatei: Int = 0) { ultimataTreapta = treaptaUltimatei; self.nava = nava; self.arma = arma; self.ultimata = ultimata; self.damage = damage; self.atac = atac; self.viata = viata }
    public init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self); func ia<T: Decodable>(_ k: CodingKeys, _ v: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? v }
        nava = ia(.nava, nava); arma = ia(.arma, arma); ultimata = ia(.ultimata, ultimata); damage = ia(.damage, 0); atac = ia(.atac, 0); viata = ia(.viata, 0); magnet = ia(.magnet, 0); armaTreapta = ia(.armaTreapta, 0); ultimataTreapta = ia(.ultimataTreapta, 0); vopsea = ia(.vopsea, vopsea); coada = ia(.coada, coada); extra = ia(.extra, []); ajutor = ia(.ajutor, false)
    }
    /// Cât de schimbată arată nava, 0…4: după cea mai mare îmbunătățire, câte una la treptele 5, 10, 15 și 20.
    public var treaptaNavei: Int { min(4, max(damage, atac, viata, magnet) / 5) }
}

/// O luptă întreagă, cu pas fix de 60 Hz. Nu știe nimic despre ecran, sunet sau ceas.
public struct Lupta: Sendable {
    public static let dt = 1.0 / 60
    public static let maxInamici = 36, maxGloante = 30, maxTrageri = 60, maxPrada = 26, maxColoane = 7
    public internal(set) var nivel: Nivel; public let echipare: Echipare, cat: Catalog, ult: TipUltimata, arma: Arma, fel: Ult, corp: Corp
    public private(set) var faza = Faza.intrare
    public var nava = Nava()
    public var inamici = ContiguousArray(repeating: Inamic(), count: maxInamici)
    public var gloante = ContiguousArray(repeating: Glont(), count: maxGloante)
    public var trageri = ContiguousArray(repeating: Glont(), count: maxTrageri)
    public var prada = ContiguousArray(repeating: Prada(), count: maxPrada)
    public var coloane = ContiguousArray(repeating: Coloana(), count: maxColoane)
    public var cristale = ContiguousArray(repeating: Cristal(), count: maxCristale)
    public var caldura = Caldura()
    public var maree = Maree(); var mareeDe = 0.0, mareeSens = 1.0, palnii: [Int] = []
    public var nori = ContiguousArray(repeating: Nor(), count: maxNori)
    public var laser = Laser(), vartejuri = [Vartej(), Vartej()], meteori = ContiguousArray(repeating: Meteor(), count: 6)
    public var boss: Boss?, pip: Pip?
    public var ultimata = UltimataActiva()
    public var evenimente = ContiguousArray<Ev>()
    public var timp = 0.0, tick = 0, scor = 0, monede = 0, serie = 0, serieMax = 0, distruse = 0, lovituri = 0
    /// Oprirea scurtă la impacturi mari. Nava se mișcă și în timpul ei.
    public var inghet = 0
    public var bonusuri = [0.0, 0.0, 0.0, 0.0]
    public var zar: Zar
    var valUrmator = 0, asteptare = 0.9, valDe = 0.0, plonjeuDe = 0.0, viiInVal = 0, deLaBonus = 6.0, tapVechi = -1.0, sfarsit = 0.0, potPlatit = 0.0
    var greutateTotala = 1.0
    public private(set) var recompensa: Double
    /// Endless: runda, ce puteri sunt de ales, valul fiecărui grup.
    public internal(set) var runda: Runda?, oferta: [Putere] = []
    var ecou: [Urma] = [], grupuri: [Int] = [], valDeAcum = 0, curat = true, curate = 0, putereInitiala = 1.0, timpDinainte = 0.0, adancime = 0, orbitalDe = 0.0, renascut = false
    /// Monedele mici se strâng până fac una mai mare: puține pe ecran, aceeași sumă.
    var monedaMinima: Int { max(1, Int((recompensa * 0.65 / 18).rounded())) }

    public init(nivel n: Int, echipare: Echipare = Echipare(), cat: Catalog = .comun, seed: UInt64? = nil, reluat: Bool = false) {
        nivel = cat.nivel(n); self.echipare = echipare; self.cat = cat; ult = cat.ultimata(echipare.ultimata); arma = Arma(rawValue: echipare.arma) ?? .impuls; fel = Ult(rawValue: cat.ultimata(echipare.ultimata).id) ?? .nova; corp = Corp(rawValue: cat.nava(echipare.nava).id) ?? .scanteia; zar = Zar(seed ?? UInt64(n) &* 7919 &+ 11)
        let s = cat.nava(echipare.nava), e = Economie.self
        nava.damage = s.damage * e.efect(echipare.damage, .damage) * e.tinePasul(s, nivel: n); nava.pauzaFoc = max(0.05, 0.115 / (s.atac * e.efect(echipare.atac, .atac)))
        nava.putereArma = e.putereArma(echipare.armaTreapta); let inimi = s.viata + e.vieti(echipare.viata); nava.viataMax = max(inimi, min(10, inimi + e.inimiInUrma(s, nivel: n))) + (echipare.ajutor ? 1 : 0); nava.viata = nava.viataMax
        recompensa = e.recompensa(nivel: n) * (reluat ? e.reluare : 1) * (nivel.prada ?? 1)
        greutateTotala = max(1, nivel.valuri.reduce(0) { $0 + Double($1.nr) * cat.inamici[cat.tip($1.tip)].greutate } + (nivel.boss != nil ? 14 : 0))
        ultimata.folosiri = folosiriMax ?? 0; ultimata.incarcare = ult.reincarcare == nil ? 1 : 0.55; evenimente.reserveCapacity(64); if echipare.extra.contains("companie") { pip = Pip() }; punCristale(); punNori(); mareeSens = n % 2 == 0 ? 1 : -1; mareeDe = 6
    }

    func ritmFoc() -> Double { (runda == nil ? nivel.foc : 1.1 + 0.19 * greu) * (echipare.ajutor ? 0.72 : 1) }
    mutating func treci(_ f: Faza) { faza = f }
    /// Endless: suma unui sector se împarte după greutatea inamicilor lui.
    mutating func nivelSchimbat() {
        recompensa = runda.map { Endless.plata(nivel: $0.nivel, timp: timpRunda) * 5 * (1 + 0.3 * Double(are(.banet))) } ?? recompensa
        greutateTotala = max(1, nivel.valuri.reduce(0) { $0 + Double($1.nr) * cat.inamici[cat.tip($1.tip)].greutate } + (nivel.boss != nil ? 14 : 0))
    }

    // MARK: comenzi
    /// Coroana mută nava direct, în afara pasului fix, ca răspunsul să apară în primul cadru desenat.
    public mutating func muta(_ dx: Double) { guard faza != .infrangere, faza != .alegere else { return }; nava.x = clamp(nava.x + dx, Ecran.margine, Ecran.w - Ecran.margine) }
    /// Atingerea. Dacă ultimata este gata pornește pe loc; una făcută cu cel mult 0,3 s prea devreme se ține minte.
    public mutating func atinge() {
        guard faza == .lupta || faza == .intrare, !ultimata.activa else { return }
        if faza == .lupta, ultimataGata { porneste(); return }
        tapVechi = timp
        if faza == .lupta, (reincarcare.map { (1 - ultimata.incarcare) * $0 } ?? 9) > 0.3 { tapVechi = -1; evenimente.append(.preaDevreme) }
    }
    public var multiplicator: Double { are(.serie) > 0 ? min(4, 1 + Double(serie) * 0.05) : min(3, 1 + Double(serie) * 0.03) }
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
            if !nava.scut { nava.scutReface += dt; if nava.scutReface > refacereScut { nava.scut = true; evenimente.append(.scutRefacut) } }
            if let r = reincarcare, !ultimata.activa, ultimata.incarcare < 1 { incarca(dt / r * (1 + 0.3 * Double(are(.energie)))) } else if ult.reincarcare == nil, !ultimata.activa, ultimata.incarcare < 1 { incarca(dt / 1.5) }
            if tapVechi >= 0 { if ultimataGata { porneste() } else if timp - tapVechi > 0.32 { tapVechi = -1 } }
            pasCorp(dt); pasPuteri(dt); foc(dt); valuri(dt * ritmInamici); deLaBonus += dt
        case .alegere: nava.elan = 0
        case .victorie: sfarsit += dt
        case .infrangere: sfarsit += dt
        }
        pasUltimata(dt); let di = dt * ritmInamici; pasInamici(di); if boss != nil { pasBoss(di) }; pasCristale(dt); pasCaldura(di); pasMaree(dt); pasNori(dt); pasTrageri(dt); pasGloante(di * ritmGloante); pasPrada(dt); pasPip(dt)
    }
    mutating func incarca(_ d: Double) { let v = ultimata.incarcare; ultimata.incarcare = min(1, v + d); if v < 1, ultimata.incarcare >= 1, ult.folosiri == nil || ultimata.folosiri > 0 { evenimente.append(.ultimataGata) } }

    mutating func trageInamic(_ p: V2, _ v: V2, greu: Bool = false, ghid: Double = 0, rupe: Double = 0, sare: Int = 0, cade: Double = 0, sta: Double = 0, apoi: V2 = .zero, unda: Double = 0, ritm: Double = 3, inceput: Double = 0, coti: Double = 0) { if ultimata.pas == .descarca, ult.id == "totala" { return }; for i in gloante.indices where !gloante[i].viu { gloante[i] = Glont(viu: true, p: p, v: v, greu: greu, ghid: ghid, rupe: rupe, sare: sare, cade: cade, sta: sta, apoi: apoi, unda: unda, ritm: ritm, inceput: inceput, coti: coti); return } }

    // MARK: valuri
    private mutating func valuri(_ dt: Double) {
        asteptare -= dt; valDe += dt
        viiInVal = 0; for e in inamici where e.viu { viiInVal += 1 }
        if boss != nil { if boss!.pas == .mort, viiInVal == 0, boss!.t > 1.3 { if runda != nil { sectorTerminat() } else { incheie(true) } }; return }
        if valUrmator < nivel.valuri.count {
            // asalt: valul următor pornește cât mai sunt câțiva din cel dinainte, tot mai mulți cu fiecare val
            let v = nivel.valuri[valUrmator], putini = viiInVal <= (v.pana ?? 0), gata = asteptare <= 0 && (putini || (v.dupa > 0 && valDe > v.dupa))
            if gata, viiInVal + v.nr <= Self.maxInamici { if !grupuri.isEmpty, grupuri[valUrmator] != valDeAcum || valUrmator == 0 { valNou(grupuri[valUrmator]) }; lanseaza(v); valUrmator += 1; valDe = 0; asteptare = 0.45 }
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
    func liber(_ p: V2) -> V2 {
        func gol(_ q: V2) -> Bool { for e in inamici where e.viu { let d = e.loc - q; if abs(d.x) < 17, abs(d.y) < 14 { return false } }; return true }
        if gol(p) { return p }; var bun = p, cost = 1e9
        var y = 191.0; while y >= 105 { var x = 20.0; while x <= Ecran.w - 20 { let q = V2(x, y), c = abs(x - p.x) + abs(y - p.y) * 1.3; if c < cost, gol(q) { cost = c; bun = q }; x += 6 }; y -= 7 }
        return bun
    }
    private mutating func lanseaza(_ v: Val) {
        let t = cat.tip(v.tip), d = cat.inamici[t]; evenimente.append(.val(valUrmator)); plonjeuDe = v.plonjeu * 1.3
        var k = 0
        for i in inamici.indices where !inamici[i].viu {
            guard k < v.nr else { break }
            var e = Inamic(); e.stare = .intra; e.tip = t; e.viata = d.viata * nivel.viata; e.viataMax = e.viata; e.scut = d.scut * nivel.viata; e.scutMax = e.scut; e.val = valUrmator
            let l = Self.loc(v.forma, k, v.nr, v.y); e.loc = liber(V2(l.x + Ecran.w / 2, min(l.y, 191))); e.asteapta = Double(k) * v.ritm; e.durata = 1.45; e.faza = Double(k) * 0.7
            let s = v.intrare == "stanga" ? -1.0 : 1.0
            switch v.intrare {
            case "stanga", "dreapta": e.drum = (V2(Ecran.w / 2 + s * 128, 236), V2(Ecran.w / 2 + s * 40, 138), V2(Ecran.w / 2 - s * 58, 158), e.loc)
            case "nor" where ascunzis(valUrmator) != nil:
                // ies din ceață: pornesc nevăzuți din mijlocul norului și se desfac spre locurile lor
                let n = ascunzis(valUrmator)!, q = k % 2 == 0 ? 1.0 : -1.0; e.drum = (n, n + V2(q * 16, -10), V2(mix(n.x, e.loc.x, 0.7) + q * 8, e.loc.y - 10), e.loc); e.ceata = 1; e.durata = 1.25; e.asteapta += 0.2
            default: let q = k % 2 == 0 ? 1.0 : -1.0; e.drum = (V2(Ecran.w / 2 + q * 24, 272), V2(Ecran.w / 2 + q * 74, 212), V2(Ecran.w / 2 + q * 20, 146), e.loc)
            }
            e.p = e.drum.0; e.pp = e.p; e.foc = d.pauza * (0.45 + 0.75 * zar.unit()) / ritmFoc()
            inamici[i] = e; k += 1
        }
        if d.fel == "legat" || d.fel == "pereche" { leagaPerechi(valUrmator, t) }
    }

    // MARK: inamici
    private func leagan(_ e: Inamic) -> V2 { V2(sin(timp * 1.15 + e.loc.y * 0.02) * 9, sin(timp * 1.9 + e.faza) * 2.6) }
    /// Legănatul fiecăruia: Jelly împinge apa în sus cu bătăi scurte, Lurkerul iese din nor cât țintește, tiparul nu se abate din drum.
    private func leganat(_ e: Inamic, _ d: TipInamic) -> V2 {
        switch d.fel {
        case "meduza": let u = (e.varsta * 0.62 + e.faza * 0.4).truncatingRemainder(dividingBy: 1); return leagan(e) + V2(0, 9 * (u < 0.25 ? Curba.iesire(u / 0.25) : 1 - Curba.lin((u - 0.25) / 0.75)) - 4)
        case "pandar": return leagan(e) * 0.5 + V2(0, -26 * Curba.lin(e.iese))
        case "tipar", "secera", "pereche": return .zero
        default: return leagan(e)
        }
    }
    private func pendul(_ e: Inamic) -> V2 { let a = e.unghi; return V2(sin(a) * Inamic.brat, Inamic.brat * (1 - cos(a))) }
    private func locOrizont(_ e: Inamic, _ i: Int, _ d: TipInamic) -> V2 { d.fel == "pereche" ? dansPereche(i) : d.fel == "secera" ? e.loc + pendul(e) : e.loc }
    /// Norul din care iese valul `k`, dacă nivelul are măcar unul des.
    private func ascunzis(_ k: Int) -> V2? { let L = (0..<3).filter { nori[$0].viu && nori[$0].pleaca <= 0 && nori[$0].t > 0 }; return L.isEmpty || boss != nil ? nil : nori[L[k % L.count]].p }
    private mutating func pasInamici(_ dt: Double) {
        let hold = ultimata.pas == .descarca && ult.id == "singularitate" && ultimata.t > 0.25
        // plonjări: pe rând, niciodată mai mult de trei deodată
        if faza == .lupta, valUrmator > 0, valUrmator <= nivel.valuri.count {
            let v = nivel.valuri[valUrmator - 1]
            if v.plonjeu > 0 {
                plonjeuDe -= dt
                if plonjeuDe <= 0, !focOprit {
                    plonjeuDe = v.plonjeu * zar.range(0.8, 1.2) / max(0.6, nivel.foc)
                    var n = 0, inAer = 0; for e in inamici where e.viu { if e.stare == .tine, cat.inamici[e.tip].fel == "plonjor" { n += 1 } else if e.stare == .plonjeaza { inAer += 1 } }
                    if n > 0, inAer < 3 { var pick = zar.below(n); for i in inamici.indices where inamici[i].stare == .tine && cat.inamici[inamici[i].tip].fel == "plonjor" { if pick == 0 { plonjeaza(i); break }; pick -= 1 } }
                }
            }
        }
        palnii.removeAll(keepingCapacity: true)
        for i in inamici.indices where inamici[i].viu {
            var e = inamici[i]; let d = cat.inamici[e.tip]; e.pp = e.p; e.lovit += dt; e.scutLovit += dt
            if e.asteapta > 0 { e.asteapta -= dt; inamici[i] = e; continue }
            e.t += dt; e.varsta += dt; var p = e.p - e.tras
            if d.fel == "cuptor" { e.usi = clamp(e.usi + (e.vreaUsi || caldura.peste ? dt : -dt) / 0.25, 0, 1) }
            if e.jar > 0 { e.jar -= dt; if e.jar <= 0 { e.jar = 0; e.viataMax /= 0.55; e.viata = e.viataMax * 0.8; e.foc = max(e.foc, 1.2); evenimente.append(.jar(e.p, true)) } }
            if d.fel == "pandar" { e.iese = clamp(e.iese + (e.stare == .tinteste ? dt : -dt) / 0.4, 0, 1); if e.stare == .tine { cautaNor(&e, i, dt) } }
            if d.fel == "tipar", e.stare != .pleaca { e.loc = drumTipar(e); e.drum.3 = e.loc }
            if d.fel == "palnie" { palnii.append(i) } else if d.fel == "rasunet" { pasEcou(&e, d, dt) }
            if d.fel == "balon", faza == .lupta, e.stare != .intra { e.presiune = min(1, e.presiune + dt / Inamic.umflare) }
            if d.fel == "oglinda" { e.oglinda = clamp(e.oglinda + (e.vreaOglinda ? dt : -dt) / 0.22, 0, 1) }
            switch e.stare {
            case .intra:
                let u = Curba.lin(e.t / e.durata) * 0.35 + clamp(e.t / e.durata, 0, 1) * 0.65, s = leganat(e, d), k = Curba.lin((e.t / e.durata - 0.6) / 0.4)
                p = traseu([e.drum.0, e.drum.1, e.drum.2, e.drum.3], u) + s * k
                if d.fel == "pereche" { p = p + (dansPereche(i) - e.loc) * k } else if d.fel == "secera" { p = p + pendul(e) * k }
                if e.t >= e.durata { e.stare = .tine; e.t = 0 }
            case .tine:
                p = locOrizont(e, i, d) + leganat(e, d); if d.fel == "tipar", !capDeSir(i) { e.foc = max(e.foc, 0.9) }
                if faza == .lupta, !hold, !focOprit, e.jar <= 0 { e.foc -= dt }
                if d.fel == "cazan", faza == .lupta, !hold { e.presiune = min(1, e.presiune + dt / Inamic.fierbere); if e.presiune >= 1, !focOprit { e.stare = .tinteste; e.t = 0; e.foc = d.pauza } }
                if d.fel == "cuptor", e.foc <= 0, e.usi < 0.9 { e.foc = 0.01 }
                if d.fel == "mina" { e.stare = .atac; e.t = 0; e.drum.0 = p }
                else if d.fel == "geoda" { if e.scut <= 0, e.foc <= 0, faza == .lupta, !hold { e.foc = d.pauza; inamici[i] = e; plonjeaza(i); e = inamici[i] } }
                else if d.fel == "reparator", e.foc <= 0 { e.foc = d.pauza; repara(i) }
                else if d.fel == "teleportat", e.t > 2.6, !hold { e.stare = .dispare; e.t = 0 }
                if e.foc <= 0, e.stare == .tine, e.jar <= 0 {
                    if d.fel == "kamikaze" { e.stare = .tinteste; e.t = 0; e.foc = d.pauza }
                    else if d.fel == "secera", !e.trece(dt) { }      // se încarcă doar pornind de jos, ca să tragă tot de jos
                    else if d.foc != "nimic" { e.stare = .tinteste; e.t = 0; e.foc = d.pauza * zar.range(0.85, 1.25) / ritmFoc() * (1 - 0.5 * e.presiune) }
                }
            case .tinteste where d.fel == "mina":
                p = e.drum.0 + V2(0, -10 * e.t); if e.t >= 0.7 { e.stare = .liber; evenimente.append(.mina(e.p)); if faza == .lupta { for k in [-0.36, -0.12, 0.12, 0.36] { let a = Double.pi * (k - 0.5); trageInamic(e.p, V2(cos(a), sin(a)) * 74) } } }
            case .dispare:
                p = e.loc + leagan(e); if e.t >= 0.4 { let q = V2(clamp(nava.x + zar.range(-46, 46), 20, 188), zar.range(128, 190)); inamici[i].stare = .liber; e.loc = liber(q); p = e.loc + leagan(e); e.pp = p; e.stare = .apare; e.t = 0; evenimente.append(.salt(p)) }
            case .apare:
                p = e.loc + leagan(e); if e.t >= 0.4 { e.stare = .tinteste; e.t = 0 }
            case .tinteste:
                // anunț de 0,65 s: se încarcă vizibil înainte să tragă sau să plonjeze
                p = locOrizont(e, i, d) + leganat(e, d)
                if e.scapat { if e.t >= 0.65 { e.scapat = false; e.foc = d.pauza; inamici[i] = e; plonjeaza(i); e = inamici[i] } }
                else if d.fel == "kamikaze" {
                    // se aliniază după navă, apoi rămâne pe direcția aleasă
                    let u = e.t / 0.7; e.loc.x += clamp(nava.x - e.loc.x, -95 * dt, 95 * dt) * (u < 0.72 ? 1 : 0); p = e.loc + leagan(e) * (1 - Curba.lin(u)); p.y += 7 * Curba.lin(u)
                    if u >= 1 { e.stare = .atac; e.t = 0; e.drum.0 = p }
                } else if e.t >= 0.65, d.fel != "secera" || e.trece(dt) {
                    e.stare = .tine; e.t = 0; let o = V2(e.p.x, e.p.y - d.raza), to = (V2(nava.x, Ecran.navaY) - o).unit
                    if d.fel == "cazan", e.presiune >= 1 { inamici[i] = e; varsa(i); e.presiune = 0 }
                    else if d.foc == "arunca" { trageCenusa(e) }
                    else if d.fel == "rasunet", o.y > 95 {
                        // trage, lasă umbra pe loc și alunecă mai departe
                        trageInamic(o, to * d.viteza); evenimente.append(.focInamic(o)); e.umbra = e.p; e.umbraV = to * d.viteza; e.umbraT = 0; e.drum.0 = e.loc; e.loc = liber(V2(clamp(e.loc.x + (e.loc.x < 60 ? 1 : e.loc.x > 148 ? -1 : zar.unit() < 0.5 ? -1 : 1) * 40, 22, 186), e.loc.y)); e.stare = .muta
                    }
                    else if d.foc == "unduit" { if o.y > 95 { trageUnduit(o, d.viteza); evenimente.append(.focInamic(o)) } }
                    else if d.foc == "spor" { trageSpor(o, d.viteza); evenimente.append(.focInamic(o)) }
                    else if o.y > 95 {
                        if d.foc == "trei" { for q in [-0.30, 0, 0.30] { trageInamic(o, V2(to.x * cos(q) - to.y * sin(q), to.x * sin(q) + to.y * cos(q)) * d.viteza) } } else { trageInamic(o, to * d.viteza, greu: d.fel == "cuptor", rupe: d.foc == "prisma" && o.y > Lupta.rupere + 14 ? Lupta.rupere : 0) }
                        evenimente.append(.focInamic(o))
                    }
                }
            case .muta:
                p = V2(mix(e.drum.0.x, e.loc.x, Curba.lin(e.t / 0.7)), mix(e.drum.0.y, e.loc.y, Curba.lin(e.t / 0.7))) + leagan(e); if e.t >= 0.7 { e.stare = .tine; e.t = 0 }
            case .atac where d.fel == "mina":
                // coboară legănat; jos clipește 0,7 s, apoi aruncă patru schije în jos; drept sub ea rămâne loc de trecut
                p = V2(e.drum.0.x + sin(e.varsta * 1.6 + e.faza) * 7, e.drum.0.y - d.viteza * e.t)
                if p.y < 76 { e.stare = .tinteste; e.t = 0; e.drum.0 = p }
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
            else if arma == .gravitatie || vartejuri[0].viu || vartejuri[1].viu, case let a = atractie(p), a != .zero { e.tras = e.tras + (a - e.tras) * min(1, dt * 11) }
            else if e.tras != .zero { e.tras = e.tras * max(0, 1 - dt * 4); if e.tras.length < 0.2 { e.tras = .zero } }
            e.p = p + e.tras; inamici[i] = e
            if e.viu, faza == .lupta, nava.invulnerabil <= 0, abs(e.p.x - nava.x) < d.raza + 4, abs(e.p.y - Ecran.navaY) < d.raza + 6 { loveste(V2((e.p.x + nava.x) / 2, Ecran.navaY + 5)); raneste(i, 6, e.p) }
        }
    }
    /// Reparatorul întoarce o treime din viață celui mai rănit vecin și îi reface scutul.
    private mutating func repara(_ i: Int) {
        var cel = -1, f = 0.999; for k in inamici.indices where k != i && inamici[k].expus && (inamici[k].p - inamici[i].p).length < 82 { let e = inamici[k], q = (e.viata + e.scut) / (e.viataMax + e.scutMax); if q < f { f = q; cel = k } }
        guard cel >= 0 else { return }; inamici[cel].viata = min(inamici[cel].viataMax, inamici[cel].viata + inamici[cel].viataMax * 0.34); inamici[cel].scut = min(inamici[cel].scutMax, inamici[cel].scut + inamici[cel].scutMax * 0.5); evenimente.append(.repara(inamici[i].p, inamici[cel].p))
    }
    /// Ce lasă în urmă: mina explodează între ai ei, divizorul se rupe în două.
    private mutating func dupaDistrugere(_ e: Inamic, _ d: TipInamic) {
        if d.fel == "mina" { adancime += 1; evenimente.append(.mina(e.p)); if adancime < 5 { for k in inamici.indices where inamici[k].expus && (inamici[k].p - e.p).length < 36 { raneste(k, 3.5 * nivel.viata, inamici[k].p) } }; adancime -= 1 }
        if d.fel == "cazan" { explodeaza(e) }
        if d.fel == "palnie" { prabuseste(e) }
        if d.fel == "balon" { lasaNor(e.p, e.presiune) }
        guard d.fel == "divizor" else { return }; let t = cat.tip("roi"); var k = 0
        for i in inamici.indices where !inamici[i].viu && k < 2 {
            var q = Inamic(); let s = k == 0 ? -1.0 : 1.0; q.stare = .intra; q.tip = t; q.viata = cat.inamici[t].viata * nivel.viata; q.viataMax = q.viata; q.val = e.val; q.durata = 0.7; q.faza = e.faza + s; q.loc = liber(V2(clamp(e.loc.x + s * 17, 20, 188), e.loc.y)); q.drum = (e.p, e.p + V2(s * 20, 14), q.loc + V2(s * 8, 8), q.loc); q.p = e.p; q.pp = e.p; q.foc = 4 + 5 * zar.unit(); inamici[i] = q; k += 1
        }
    }
    private mutating func plonjeaza(_ i: Int) {
        var e = inamici[i]; e.stare = .plonjeaza; e.t = 0; e.durata = 3.4; let s = e.p.x < nava.x ? 1.0 : -1.0
        e.drum = (e.p, V2(clamp(e.p.x - s * 34, 14, 194), e.p.y + 10), V2(clamp(nava.x - s * 30, 10, 198), 92), V2(clamp(nava.x + s * 46, 4, 204), -36)); inamici[i] = e
    }
    /// Lovește inamicul `i`. Scutul se consumă primul.
    mutating func raneste(_ i: Int, _ dmg: Double, _ at: V2) {
        guard inamici[i].viu else { return }
        if inamici[i].scut > 0 { inamici[i].scut -= dmg; inamici[i].scutLovit = 0; evenimente.append(.scutLovit(at, i)); if inamici[i].scut > 0 { return }; inamici[i].scut = 0; if cat.inamici[inamici[i].tip].fel == "geoda" { sparge(i) }; return }
        var dmg = dmg; if cat.inamici[inamici[i].tip].fel == "cuptor", inamici[i].usi < 0.5 { dmg *= Self.prinUsi; if inamici[i].viata > dmg { inamici[i].viata -= dmg; inamici[i].scutLovit = 0; evenimente.append(.usi(at)); return } }
        if cat.inamici[inamici[i].tip].fel == "pandar" { if inamici[i].ascuns { dmg *= Self.scufundat } else if acoperire(inamici[i].p + V2(0, 20 * inamici[i].iese)) < 0.25 { dmg *= Self.dezgolit } }
        if cat.inamici[inamici[i].tip].fel == "secera", inamici[i].dezgolit { dmg *= Self.dezgolitJos }
        inamici[i].viata -= dmg; inamici[i].lovit = 0
        if inamici[i].viata <= 0 { if !devineJar(i) { distruge(i) } } else { evenimente.append(.lovit(at)) }
    }
    private mutating func distruge(_ i: Int) {
        let e = inamici[i], d = cat.inamici[e.tip]; if d.fel == "pereche" { rupePereche(i) }; inamici[i].stare = .liber; laDistrugere(i); dupaDistrugere(e, d); distruse += 1; serie += 1; serieMax = max(serie, serieMax); if corp == .infinitul { nava.flux = min(1, nava.flux + 0.025) }
        adaugaScor(d.scor * multiplicator); evenimente.append(.distrus(tip: e.tip, e.p, (e.p - e.pp) * 60)); inghet = max(inghet, d.greutate > 2 ? 2 : 0)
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
        if corp == .fantoma, nava.umbrita >= Self.refacereFantoma { nava.umbrita = 0; nava.invulnerabil = 1.4; evenimente.append(.strabate(at)); return }; nava.flux *= 0.5
        let scut = nava.scut; nava.scutReface = 0; nava.invulnerabil = 1.2; serie = 0; lovituri += 1; curat = false; inghet = max(inghet, 3)
        if scut { nava.scut = false; reflecta(); scutPierdut() } else { nava.viata -= 1 }
        evenimente.append(.navaLovita(at, scut: scut))
        if nava.viata <= 0 { if renaste() { return }; if are(.renastere) > 0, !renascut { renascut = true; nava.viata = 1; nava.scut = true; nava.invulnerabil = 2.4; curataGloante(); evenimente.append(.scutRefacut); return }; evenimente.append(.navaDistrusa); let bani = monede; incheie(false); monede = runda != nil ? bani : max(bani, Int(recompensa * 0.1)) }
    }

    private mutating func pasGloante(_ dt: Double) {
        let c = V2(nava.x, Ecran.navaY + 1), raza = ultimata.pas == .descarca && ult.id == "nova", sec = dt, dt = dt * (nivel.iute ?? 1)   // mai iute, dar pe același drum: tiparele nu se schimbă
        for i in gloante.indices where gloante[i].viu {
            if gloante[i].ghid > 0 {   // racheta se întoarce încet spre navă, cât timp mai are până la ea
                gloante[i].ghid -= dt; let v = gloante[i].v, to = c - gloante[i].p; if to.y < -40 { let a = atan2(v.y, v.x); var d = atan2(to.y, to.x) - a; d = atan2(sin(d), cos(d)); let n = a + clamp(d, -1.5 * dt, 1.5 * dt), l = min(86, v.length + 14 * dt); gloante[i].v = V2(cos(n), sin(n)) * l }
            }
            if gloante[i].sta > 0 {   // scânteia se agață pe loc, luminează, apoi pornește
                let a = gloante[i].varsta, s = gloante[i].sta; if a >= s { gloante[i].v = gloante[i].apoi; gloante[i].sta = 0; evenimente.append(.porneste(gloante[i].p)) } else if a > 0.45 { gloante[i].v = gloante[i].v * max(0, 1 - dt * 9) }
            }
            if gloante[i].cade > 0 { gloante[i].v.y -= gloante[i].cade * dt }
            if gloante[i].coti != 0, gloante[i].varsta < 1.3 { let a = gloante[i].coti * dt, v = gloante[i].v; gloante[i].v = V2(v.x * cos(a) - v.y * sin(a), v.x * sin(a) + v.y * cos(a)) }
            gloante[i].varsta += dt; gloante[i].p = gloante[i].p + gloante[i].v * dt; if gloante[i].unda != 0 { gloante[i].p.x += gloante[i].unda * cos(gloante[i].varsta * gloante[i].ritm + gloante[i].inceput) * dt }; let p = gloante[i].p
            if gloante[i].rupe > 0, p.y < gloante[i].rupe { desface(i) }
            if let v = reflexie(p, gloante[i].v, 2) { gloante[i].v = v; gloante[i].reflectat = true }
            if gloante[i].sare > 0, p.x < 5 && gloante[i].v.x < 0 || p.x > Ecran.w - 5 && gloante[i].v.x > 0 { gloante[i].v.x *= -1; gloante[i].sare -= 1; evenimente.append(.perete(p)) }
            if p.y < -10 || p.y > Ecran.h + (gloante[i].cade > 0 ? 90 : 14) || p.x < -10 || p.x > Ecran.w + 10 { gloante[i].viu = false; continue }
            if raza, p.y > Ecran.navaY, abs(p.x - nava.x) < 21 { gloante[i].viu = false; continue }
            if ultimata.pas == .descarca, ult.id == "singularitate", ultimata.t > 0.25 {
                let d = ultimata.tinta - p, l = d.length; if l < 8 { gloante[i].viu = false; continue }; if l < 95 { gloante[i].p = p + d.unit * (150 * sec * (1.25 - l / 95)) }
            }
            guard faza == .lupta else { continue }; if inghite(i) { continue }; let l = (gloante[i].p - c).length, r = gloante[i].greu ? 4.5 : 3.0
            if l < Nava.raza + r { if nava.invulnerabil <= 0 { gloante[i].viu = false; loveste(p) } }
            else if l < Nava.razaRazant * (are(.razant) > 0 ? 1.45 : 1), !gloante[i].razant, nava.invulnerabil <= 0, p.y < c.y + 5 { gloante[i].razant = true; adaugaScor(25 * multiplicator * (are(.tezaur) > 0 ? 3 : 1)); if ult.reincarcare != nil, !ultimata.activa { incarca(corp == .umbra ? 0.07 : 0.035) }; evenimente.append(.razant(p)) }
        }
        for i in coloane.indices where coloane[i].viu {
            coloane[i].t += sec; if coloane[i].activa { coloane[i].x += coloane[i].vx * sec }; let q = coloane[i]; if q.t >= q.anunt, q.t - sec < q.anunt { evenimente.append(.bossRaza(q.x)) }
            if q.activa, abs(q.x - nava.x) < q.latime / 2 + Nava.raza - 1 { loveste(V2(nava.x + (q.x - nava.x) * 0.4, Ecran.navaY + 9)) }
            if q.t > q.anunt + q.tine + 0.3 { coloane[i].viu = false }
        }
    }
    private mutating func pasPrada(_ dt: Double) {
        let raza = bonusuri[Bonus.magnet.rawValue] > 0 ? 400.0 : (corp == .eclipsa ? 125 : 58) * Economie.efect(echipare.magnet, .magnet) * (are(.magnet) > 0 ? 3 : 1), tot = faza == .victorie || faza == .alegere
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
}

// Folosite doar de verificările cadru cu cadru.
extension Lupta {
    public mutating func probaLovitura(_ p: V2) { nava.invulnerabil = 0; if faza == .lupta { loveste(p) } }
    public mutating func probaDistruge(_ n: Int) { var k = n; for i in inamici.indices where inamici[i].expus && k > 0 { inamici[i].scut = 0; raneste(i, 999, inamici[i].p); k -= 1 } }
}
