import Foundation
import StelarCore

/// Regizorul: din starea luptei hotărăște ce se vede, se aude și se simte în fiecare cadru.
/// Toate mișcările au inerție proprie (`Arc`), deci orice animație poate fi întreruptă și continuă din poziția în care este.
public final class Regie {
    let viraje: Int, trepte: Int
    static let albastru = SIMD3<Float>(0.35, 0.85, 1.0), foc = SIMD3<Float>(1.0, 0.58, 0.22), violet = SIMD3<Float>(0.52, 0.50, 1.0), roz = SIMD3<Float>(1.0, 0.25, 0.42)
    let t: Tabel; public private(set) var lupta: Lupta
    public var desene = ContiguousArray<Desen>(), fundal = Fundal(), semnale = ContiguousArray<Semnal>()
    /// Fără tremur și fără lumini puternice pe tot ecranul.
    public var efecteReduse = false
    /// Ce află aplicația din Endless: valuri, puteri. Le citește și le golește în fiecare cadru.
    public var stiri: [Ev] = []
    /// Endless: valoarea (secunde sau distrugeri) de la care pornește și cea la care ajunge linia spre următorul trofeu; `nil` = fără linie.
    public var tintaScor: (dela: Int, la: Int)?
    /// 0 = tot; 1 = mai puține particule; 2 = fără distorsiuni; 3 = fără decor; 4 = o singură lumină dinamică.
    public var calitate = 0
    /// `vitrina`: ecranul de pornire, cu nava în mijloc. `exercitiu`: doar nava și coroana. `demonstratie`: luptă adevărată, fără cifre pe ecran. `hangar`: nava pe platou. `trofeu`: premiul din camera trofeelor.
    public enum Fel: Sendable { case lupta, vitrina, exercitiu, demonstratie, hangar, trofeu }
    public let fel: Fel; var vitrina: Bool { fel == .vitrina || fel == .hangar }; var oprita: Bool { fel != .lupta && fel != .demonstratie }
    /// Hangar: nava este a jucătorului, deci luminată. Trofeu: cât a fost rotit din coroană, în ture, și dacă este câștigat.
    public var aprins = true, rotire = 0.0
    var luminat = Arc(0, hz: 3), cumparat = 99.0, rotit = Arc(0, hz: 4)
    /// Nava cumpărată coboară pe platou, luminile se aprind pe rând, apoi se trezește ea.
    public func cumparata() { aprins = true; luminat = Arc(0, hz: 3); cumparat = 0; suna("cumpara", 1, .ultimata) }
    /// Pauză și numărătoarea de revenire: lupta stă pe loc, dar nava ascultă de coroană și focul reactoarelor respiră.
    public var stai = false
    /// Fundalul din scena de dinainte: planeta alunecă de acolo în locul nou, fără tăietură.
    public var dela: Fundal?
    /// Înălțimea la care stă nava în vitrină; în luptă intră de aici, fără tăietură.
    public static let sus = 122.0
    let sosireDe: Double, marimeDe: Double
    /// Nava este mare în vitrină și se micșorează cât coboară în luptă.
    var marime: Double { vitrina ? 1 : mix(marimeDe, Ecran.scaraNava, Curba.lin(sosire)) }
    /// Cât de aprinsă este lupta, 0…1: după ea cresc straturile muzicii.
    public private(set) var intensitate = 0.0
    public private(set) var ceas = 0.0
    var acc = Lupta.dt, alfa = 1.0, dtCadru = 1.0 / 60
    var fx = ContiguousArray(repeating: Efect(), count: 90), urmFx = 0
    var aprinse = ContiguousArray(repeating: Lumina(), count: 10)
    var lumini = Lumini()
    // nava
    var viraj = Arc(hz: 3.6, z: 0.62), deschis = Arc(hz: 5.2, z: 0.9), viteza = 0.0, xVechi = Ecran.w / 2, urma = ContiguousArray(repeating: Ecran.w / 2, count: 32), jos = Arc(hz: 5, z: 0.7), acceleratie = Arc(1, hz: 3)
    var scutArata = Arc(hz: 4), scutLovit = 9.0, scutDir = V2(0, 1), albire = 0.0, vazuta = 1.0, inelArata = Arc(hz: 5), inelClipa = 9.0, inelNu = 9.0, razantLa = 9.0, plecare = 0.0, sosire = 0.0, grosime = Arc(hz: 7, z: 0.9)
    // camera și lumina generală
    var cx = Arc(hz: 7, z: 0.42), cy = Arc(hz: 7, z: 0.42), lum = Arc(1, hz: 5), flash = 0.0, flashuri = 0.0, gauraArata = Arc(hz: 5), mareaArata = Arc(hz: 1.6), mareaDuce = 0.0
    var undeT = [9.0, 9.0], undeP = [V2.zero, V2.zero], undeK = [0.0, 0.0]
    // inamici
    struct Chip { var bank = Arc(hz: 4, z: 0.8), rot = Arc(hz: 4.5, z: 0.85), foc = Arc(hz: 7), val = -1, varsta = -1.0 }
    var chip = ContiguousArray(repeating: Chip(), count: Lupta.maxInamici), bossFoc = Arc(hz: 4), barAr = Arc(hz: 5), barV = Arc(1, hz: 5), moartea = 0.0, moarteTic = 0
    var sfarsitDe = 0.0, fumDe = 0.0, implozieLa = -9.0, implozieP = V2.zero, serieAr = Arc(hz: 7, z: 0.7), baniAr = Arc(0, hz: 6), baniPuls = 9.0, zar = Zar(99), tonMoneda = 0, monedaLa = 9.0
    var praf: [(V2, Double)] = []
    // cadre din atlas
    let corp: [Int], ranit: [Int], tun: [[Int]], plus: [[Int]], drona: [Int], cete: [[Int]], roi, ciob, moneda, bonus: [Int], focA, focB, focMare, plasma: [Int], fum, gura, flacara: [Int]
    let halo, haloMic, scanteie, prafC, tir, glont, glontG, glontH, unda, undaMica, dara, linie, viata, viataGol, bara, baraPlin, ban, pauza, statie, satelit, platou, cX, cV: Int, cifre: [Int], alb: Int
    /// Lumina navei, reculul țevilor și treapta 0…4 a pieselor adăugate de îmbunătățiri.
    let culoare: SIMD3<Float>, recul: Double, treapta: Int
    /// Inamicii care se întorc cu tot corpul pe direcția în care înoată.
    let serpi: [Bool]
    let luna, santier, epava: Int, asteroid: [Int], cristal: [Int], cuPiatra: [Int], cuOglinda: [Int], cuUsi: [Int], stins: Int
    let coasa, soareNegru, cununa: Int, holoT, inghetat, aschieC, pipC: [Int]; var pipV = PipVaz()
    /// Răsplata privită în Hangar.
    public var aratat: String?
    let aschie, racheta, bumerang, meteorC, holo: Int, plasmaG: [Int], gravit: [Int], fulger: [Int]
    /// Gerul lui Timp Rece, copia de lumină a Dublurii, umbrele ultimatelor.
    var ger = Arc(hz: 4), copie = Arc(hz: 6), copieP = 104.0, ploaie = 9.0
    /// Glasul navei: un al doilea sunet, scurt, peste cel al armei.
    static let voci = Dictionary(uniqueKeysWithValues: Corp.allCases.map { ($0, "voce_" + $0.rawValue) }); var vocea = -99
    /// Vopseaua navei, împachetată pentru shader, și coada ei de lumină.
    let vopsea: (mod: Float, culoare: Float), coada: Stil?, serbareDur = 1.0; var serbare = 9.0
    var arcuri = ContiguousArray(repeating: Descarcare(), count: 10), raceala = 0.0

    public init(_ t: Tabel, _ l: Lupta, _ f: Fel = .lupta, dinVitrina: Bool = false) {
        self.t = t; lupta = l; fel = f; sosireDe = dinVitrina ? Self.sus - Ecran.navaY : -95; marimeDe = dinVitrina ? 1 : Ecran.scaraNava; if f == .demonstratie { sosire = 1 }; if f == .trofeu { lum = Arc(0.30, hz: 5) }; if f == .hangar { sosire = 1; lum = Arc(0.42, hz: 5) }
        viraje = t.viraje; trepte = t.trepte; let sp = l.cat.nava(l.echipare.nava); culoare = SIMD3(sp.culoare[0], sp.culoare[1], sp.culoare[2]); recul = sp.recul; treapta = l.echipare.treaptaNavei; let vp = l.cat.stil(l.echipare.vopsea, coada: false), im = vp.culoare.map { min(63, ($0 * 42).rounded()) }; vopsea = (Float(vp.fel), im[0] + 64 * im[1] + 4096 * im[2]); coada = l.echipare.coada == "originala" ? nil : l.cat.stil(l.echipare.coada, coada: true)
        let trofeu = t.nava.hasPrefix("trofeu"); var c: [Int] = [], rn: [Int] = [], g: [[Int]] = [[], []]; if trofeu { c = (0..<t.viraje).map { t.unul("corp_\($0)_0") } } else { for o in 0..<t.trepte { for b in 0..<t.viraje { c.append(t.unul("corp_\(b)_\(o)")); if o == 0 { rn.append(t.unul("ranit_\(b)_0")) }; g[0].append(t.unul("tunst_\(b)_\(o)")); g[1].append(t.unul("tundr_\(b)_\(o)")) } } }; corp = c; ranit = rn; tun = g; plus = (1...4).map { k in var r: [Int] = []; while let i = t.nume["plus_\(k)_\(r.count)"] { r.append(i) }; return r }; drona = t.sir("drona"); platou = t.unul("platou")
        cete = l.cat.inamici.map { t.sir($0.id) }; serpi = l.cat.inamici.map { $0.fel == "tipar" }; roi = t.sir("roi"); luna = t.unul("luna"); santier = t.unul("santier"); epava = t.unul("epava"); asteroid = t.sir("asteroid"); cristal = t.sir("cristal"); cuPiatra = t.sir("geoda_p"); cuUsi = t.sir("cuptor_o"); stins = t.unul("jaratic_j.0"); cuOglinda = t.sir("oglinda_o")
        ciob = t.sir("ciob"); moneda = t.sir("moneda"); bonus = ["rapid", "dubla", "scut", "magnet"].map { t.unul("bonus_" + $0) }; focA = t.sir("foc_a"); focB = t.sir("foc_b"); focMare = t.sir("foc_mare"); plasma = t.sir("plasma"); gura = t.sir("gura"); fum = t.sir("fum"); flacara = t.sir(l.corp == .scanteia ? "flacara" : "flacara_n")
        halo = t.unul("halo"); haloMic = t.unul("halo_mic"); scanteie = t.unul("scanteie"); prafC = t.unul("praf"); tir = t.unul("tir"); glont = t.unul("glont"); glontG = t.unul("glont_greu"); glontH = t.unul("glont_halo"); unda = t.unul("unda"); undaMica = t.unul("unda_mica"); dara = t.unul("dara"); linie = t.unul("linie")
        viata = t.unul("viata"); viataGol = t.unul("viata_gol"); bara = t.unul("bara"); baraPlin = t.unul("bara_plin"); ban = t.unul("ban"); pauza = t.unul("pauza"); statie = t.unul("statie"); satelit = t.unul("satelit"); cX = t.unul("c_x"); cV = t.unul("c_v"); cifre = (0...9).map { t.unul("c\($0)") }; alb = t.unul("alb"); aschie = t.unul("aschie"); racheta = t.unul("racheta"); bumerang = t.unul("bumerang"); meteorC = t.unul("meteor"); holoT = t.sir("holo"); holo = holoT[Corp.allCases.firstIndex(of: l.corp)!]; coasa = t.unul("coasa"); soareNegru = t.unul("soare_negru"); cununa = t.unul("cununa"); inghetat = t.sir("inghetat"); aschieC = t.sir("aschie_c"); pipC = t.sir("pip"); plasmaG = t.sir("plasma_g"); gravit = t.sir("gravit"); fulger = t.sir("fulger")
        desene.reserveCapacity(360); semnale.reserveCapacity(24)
        var z = Zar(5); for _ in 0..<9 { let k = z.unit(); praf.append((V2(z.range(4, 204), z.range(0, 248)), k)) }
        urma = ContiguousArray(repeating: lupta.nava.x, count: 32); xVechi = lupta.nava.x
    }

    /// Au rămas mai puțin de 10% până la trofeu: muzica și lumina cresc.
    var aproape: Bool { tintaScor.map { lupta.masurat < $0.la && Double(lupta.masurat) >= Double($0.la) * 0.9 } ?? false }
    /// Pagina bossului care urmează. Cadrele pieselor se caută o singură dată, la schimbarea bossului.
    public var sef: PaginaSef? { didSet { sefPentru = "" } }
    var sefPentru = "", piese: [(Int, Int?)] = []
    private var cerutLa = -1, cerut: String?
    /// Familia de boși de care are nevoie nivelul de acum.
    public var sefCerut: String? { if cerutLa != lupta.nivel.nr { cerutLa = lupta.nivel.nr; cerut = lupta.nivel.boss.flatMap { b in lupta.cat.bosi.first { $0.id == b }?.familie } }; return cerut }
    func pregatesteSef(_ b: Boss, _ s: PaginaSef) { guard sefPentru != b.tip.id else { return }; sefPentru = b.tip.id; piese = b.tip.piese.map { (s.locul[$0.cadru] ?? s.corp[0], s.locul[$0.cadru + "_x"]) } }
    /// Legăturile reparatorilor, cât timp se văd.
    var reparatii = ContiguousArray(repeating: (V2.zero, V2.zero, 9.0), count: 4)
    /// Peisajul de acum, urmărit lin când Endless trece în altă zonă.
    var zona: Zona? = nil
    /// Zona: în Carieră la fiecare 25 de niveluri; în Endless trece pe rând prin cele deja deschise.
    public var zonaFixa: Int?
    /// Lumea zonei cerute și lumile ale căror imagini sunt în memorie (nimic = toate). Până vine foaia ei, rămâne peisajul primei lumi.
    public var lumeCeruta: Int { Zona.toate[zonaCeruta].lume }
    public var lumiAduse: Set<Int>?
    var numarZona: Int { let z = zonaCeruta; return lumiAduse?.contains(Zona.toate[z].lume) ?? true ? z : z % 4 }
    /// Secunde de când s-a schimbat lumea: noul peisaj se luminează din întuneric.
    var lumeDe = 9.0
    private var zonaCeruta: Int { if let z = zonaFixa { return z }; if fel == .hangar, areExtra("tema") { return Self.zonaTemei }; if let r = lupta.runda { return Endless.zona(r.sector, nivel: r.nivel, din: Zona.toate.count) }; return min(Zona.toate.count - 1, max(0, lupta.nivel.nr - 1) / 25) }
    /// Nava a cărei imagine trebuie să fie încărcată.
    public var pagina: String { t.nava }
    // MARK: comenzi
    /// În vitrină coroana doar înclină nava, ca răspuns la alegere.
    public func inclina(_ k: Double) { viraj.v += clamp(k, -1, 1) * 9 }
    /// Sare peste plecarea de la finalul nivelului.
    public var plecat: Bool { lupta.faza == .victorie ? plecare > 0.95 : lupta.faza == .infrangere ? sfarsitDe > 1.5 : false }
    public func muta(_ dx: Double) { lupta.muta(dx) }
    /// Ultimata se vede din primul cadru: pornirea se tratează pe loc, nu la pasul următor.
    public func atinge() { lupta.atinge(); trateaza() }

    public func alege(_ i: Int) { lupta.alege(i); trateaza() }
    /// Un trofeu câștigat în timpul rundei: se aprinde peste luptă, fără să o oprească.
    public func sarbatoreste(_ i: Int) { arata(.trofeu(i)) }
    /// Schimbă lupta din afară; folosit de verificările cadru cu cadru.
    public func proba(_ f: (inout Lupta) -> Void) { f(&lupta); trateaza() }

    // MARK: cadrul
    public func cadru(_ real: Double) {
        semnale.removeAll(keepingCapacity: true)
        // ecranul merge la 60 Hz: micile abateri ale ceasului nu trebuie să dea cadre duble sau sărite
        var d = min(real, 0.1); if abs(d - Lupta.dt) < 0.0034 { d = Lupta.dt }
        // trecerea razantă: o clipă de încetinire, foarte fină; coroana nu este atinsă
        let ritm = stai ? 0 : razantLa < 0.09 && !oprita ? 0.62 : 1.0
        if oprita { acc = Lupta.dt; lupta.odihna(d) } else { acc += d * ritm }; var n = 0; while !oprita, acc > Lupta.dt * 1.0001, n < 6 { lupta.pas(); trateaza(); acc -= Lupta.dt; n += 1 }; if n == 6 { acc = Lupta.dt }
        alfa = acc / Lupta.dt; dtCadru = d; ceas += d; anima(d); deseneaza()
    }

    // MARK: evenimente
    func suna(_ s: String?, _ v: Float = 1, ton: Float = 0, _ h: Vibratie? = nil) { semnale.append(Semnal(sunet: s, volum: v, ton: ton, vibratie: h)) }
    private func trateaza() {
        // cine este zdrobit de implozie nu mai are foc propriu: o singură explozie, cea violetă
        for e in lupta.evenimente { if case .implozie(let p) = e { implozieP = p; implozieLa = ceas } }
        for e in lupta.evenimente { arata(e) }; lupta.evenimente.removeAll(keepingCapacity: true)
    }
    func loveste(_ x: Double, _ y: Double) { guard !efecteReduse else { return }; cx.v += x * 40; cy.v += y * 40 }
    /// Cel mult 3 lumini mari pe secundă.
    func lumineaza(_ k: Double) { guard !efecteReduse, flashuri < 2 else { return }; flashuri += 1; flash = max(flash, k) }
    func undaFundal(_ p: V2, _ k: Double) { guard calitate < 2 else { return }; let i = undeT[0] > undeT[1] ? 0 : 1; undeT[i] = 0; undeP[i] = p; undeK[i] = k }
    func aprinde(_ p: V2, _ c: SIMD3<Float>, _ raza: Double, _ i: Double, _ dur: Double) { var k = 0, best = 9.0; for j in aprinse.indices { let r = aprinse[j].viu ? 1 - aprinse[j].t / aprinse[j].dur : -1; if r < best { best = r; k = j } }; aprinse[k] = Lumina(p: p, c: c, raza: raza, i: i, t: 0, dur: dur, viu: true) }
    func pune(_ e: Efect) { var e = e; e.viu = true; for _ in fx.indices { urmFx = (urmFx + 1) % fx.count; if !fx[urmFx].viu { fx[urmFx] = e; return } } }
    static func f4(_ c: SIMD3<Float>, _ a: Float = 1) -> F4 { F4(c.x, c.y, c.z, a) }

    func scantei(_ p: V2, _ n: Int, _ c: SIMD3<Float>, _ v: Double, spre: V2 = .zero, _ dur: Double = 0.34, _ s: Double = 1) {
        let n = calitate > 0 ? (n + 1) / 2 : n
        for _ in 0..<n { let a = zar.range(0, 2 * .pi), q = v * zar.range(0.45, 1.1), d = V2(cos(a), sin(a)) * q + spre; pune(Efect(strat: .sus, cadru: scanteie, p: p, v: d, frana: 4.2, rot: atan2(-d.x, d.y), dur: dur * zar.range(0.7, 1.15), s0: 0.85 * s, s1: 0.25 * s, c: Self.f4(c))) }
    }
    func explozie(_ p: V2, _ v: V2, mare: Bool, _ s: Double = 1) {
        let r = zar.range(0, 2 * .pi)
        if mare {
            pune(Efect(strat: .mijloc, mat: .fx, cadru: focMare[0], cate: focMare.count, p: p, v: v * 0.15, rot: r, dur: 0.72, s0: 1, s1: 1.12)); pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.42, s0: 1.35, s1: 1.7, c: Self.f4(Self.foc), alfa: 0.95)); pune(Efect(strat: .sus, cadru: unda, p: p, dur: 0.46, s0: 0.12, s1: 1.05, c: F4(1, 0.86, 0.7, 1), alfa: 0.75))
            scantei(p, 12, SIMD3(1, 0.8, 0.5), 230, spre: v * 0.2, 0.5); aprinde(p, Self.foc, 85, 3.2, 0.5); resturi(p, v, 6)
        } else {
            let a = zar.below(2) == 0 ? focA : focB
            pune(Efect(strat: .mijloc, mat: .fx, cadru: a[0], cate: a.count, p: p, v: v * 0.2, rot: r, dur: 0.46 * (0.4 + 0.6 * s), s0: 0.9 * s, s1: 1.04 * s)); pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.26, s0: 0.75 * s, s1: 0.95 * s, c: Self.f4(Self.foc), alfa: 0.9)); scantei(p, s < 1 ? 4 : 6, SIMD3(1, 0.8, 0.5), 170 * s, spre: v * 0.25, 0.36, s)
            aprinde(p, Self.foc, 55, 2.3, 0.34); resturi(p, v, s < 1 ? 2 : 3)
        }
    }
    func resturi(_ p: V2, _ v: V2, _ n: Int) {
        guard calitate < 1 || n > 3 else { return }
        for k in 0..<n { let a = zar.range(0, 2 * .pi); pune(Efect(strat: .mijloc, mat: .inamici, cadru: ciob[(k + zar.below(8)) % ciob.count], p: p, v: V2(cos(a), sin(a)) * zar.range(45, 125) + v * 0.35 + V2(0, -20), frana: 1.6, rot: a, vr: zar.range(-9, 9), dur: zar.range(0.5, 0.8), s0: 1, s1: 0.55)) }
    }

    private func arata(_ e: Ev) {
        let n = V2(lupta.nava.x, Ecran.navaY)
        switch e {
        case .foc: let s = Self.sunetTir(lupta.arma); suna(s.0, s.1, ton: Float(zar.range(-0.6, 0.6))); if lupta.tick - vocea > 8 { vocea = lupta.tick; suna(Self.voci[lupta.corp]!, 0.30, ton: Float(zar.range(-0.5, 0.5))) }; jos.v -= lupta.arma == .laser ? 3 : lupta.arma == .plasma || lupta.arma == .gravitatie ? 42 : 16
        case .arc, .pocnet, .vartej: evArma(e)
        case .reflexie(let p, _):   // lumina se rupe în culori: când rece, când caldă spre violet, niciodată culoarea pericolelor
            let c = zar.unit() < 0.5 ? SIMD3<Float>(0.45, 0.95, 1) : SIMD3<Float>(0.72, 0.62, 1); scantei(p, 3, c, 120); aprinde(p, c, 34, 1.1, 0.16)
        case .oglinda(let p, _): scantei(p, 2, SIMD3(0.9, 0.95, 1), 130); aprinde(p, SIMD3(0.8, 0.9, 1), 26, 0.9, 0.12); suna("scut_inamic", 0.3, ton: Float(zar.range(5, 7)))
        case .perete(let p): pune(Efect(strat: .jos, cadru: haloMic, p: V2(p.x < 104 ? 2 : 206, p.y), dur: 0.26, s0: 1.3, s1: 0.5, c: F4(1, 0.55, 0.6, 1))); scantei(p, 2, SIMD3(1, 0.7, 0.75), 90); suna("lovit", 0.2, ton: Float(zar.range(6, 9)))
        case .cristalNou(let p): pune(Efect(strat: .sus, cadru: unda, p: p, dur: 0.5, s0: 0.15, s1: 0.9, c: F4(0.6, 0.85, 1, 1))); scantei(p, 9, SIMD3(0.6, 0.9, 1), 160); lumineaza(0.2); suna("scut_gata", 0.7, ton: -5, .boss)
        case .piatra(let p): resturi(p, V2(0, 10), 5); scantei(p, 7, SIMD3(1, 0.5, 0.6), 150); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.28, s0: 0.4, s1: 1.3, c: Self.f4(Self.roz))); undaFundal(p, 4); suna("pocnet", 0.7, ton: -3)
        case .prisma(let p): pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.2, s0: 1.1, s1: 0.4, c: F4(1, 0.7, 0.5, 1))); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.24, s0: 0.2, s1: 0.8, c: F4(1, 0.6, 0.4, 1))); suna("foc_inamic", 0.45, ton: 5)
        case .caldura(let arde):
            if arde { suna("val_foc", 1, .boss); loveste(0, 2.2); lumineaza(0.22); undaFundal(V2(104, 0), 12) } else { suna("dogoare", 0.8, .boss) }
        case .ars(let p): scantei(p, 2, SIMD3(1, 0.7, 0.35), 70, spre: V2(0, 70), 0.3); pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.18, s0: 0.7, s1: 0.2, c: F4(1, 0.65, 0.3, 1)))
        case .jar(let p, let aprins):
            if aprins { pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.3, s0: 0.2, s1: 1.2, c: Self.f4(Self.roz))); scantei(p, 7, SIMD3(1, 0.55, 0.6), 130, spre: V2(0, 40)); aprinde(p, Self.roz, 45, 2, 0.3); suna("aprins", 0.55) }
            else { explozie(p, V2(0, -8), mare: false, 0.6); suna("explozie_mica", 0.4, ton: 3); serieAr.v += 2 }
        case .usi(let p): scantei(p, 2, SIMD3(0.9, 0.9, 1), 140); pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.10, s0: 0.5, s1: 0.25, c: F4(0.8, 0.85, 1, 1))); suna("scut_inamic", 0.28, ton: Float(zar.range(-4, -2)))
        case .nor(let p): for k in 0..<5 { let a = Double(k) * 1.257 + 0.4; pune(Efect(strat: .jos, cadru: haloMic, p: p, v: V2(cos(a) * 60, sin(a) * 38), dur: 0.6, s0: 0.8, s1: 2.0, c: F4(0.40, 0.42, 0.9, 1), alfa: 0.5)) }; undaFundal(p, 4); suna("nor", 0.55, ton: Float(zar.range(-1, 1)))
        case .risipit(let p, let i): let n = lupta.nori[i]; for k in 0..<7 { let a = Double(k) * 0.9; pune(Efect(strat: .jos, cadru: haloMic, p: p + V2(cos(a) * n.rx * 0.5, sin(a) * n.ry * 0.5), v: V2(cos(a) * 70, sin(a) * 40), dur: 0.5, s0: 1.3, s1: 0.5, c: F4(0.35, 0.8, 0.95, 1), alfa: 0.45)) }; scantei(p, 5, SIMD3(0.5, 0.95, 1), 110); suna("risipit", 0.5, ton: Float(zar.range(-1, 1)))
        case .porneste(let p): pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.16, s0: 1.0, s1: 0.3, c: F4(1, 0.6, 0.35, 1))); suna("foc_inamic", 0.25, ton: 4)
        case .maree(let s, let trage):
            if trage { suna("maree_trage", 0.75, .boss); loveste(s * 1.4, 0) } else { suna("maree", 0.8, ton: s > 0 ? 1 : 0) }
        case .scapa(let p): pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.28, s0: 1.2, s1: 0.4, c: Self.f4(Self.roz))); scantei(p, 4, SIMD3(1, 0.6, 0.7), 150); suna("arc", 0.4, ton: -4)
        case .ecou(let p): pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.32, s0: 0.3, s1: 1.4, c: F4(1, 0.45, 0.62, 1), alfa: 0.8)); pune(Efect(strat: .sus, cadru: glontH, p: p, dur: 0.16, s0: 1.1, s1: 0.5)); suna("ecou_inamic", 0.4, ton: Float(zar.range(-1, 1)))
        case .strange(let p): pune(Efect(strat: .sus, cadru: unda, p: p, dur: 0.75, s0: 0.75, s1: 0.06, c: F4(1, 0.45, 0.5, 1), alfa: 0.7)); undaFundal(p, -8); suna("vartej", 0.5, ton: -5)
        case .legatura(let p): scantei(p, 2, SIMD3(1, 0.6, 0.75), 120); pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.12, s0: 0.8, s1: 0.4, c: Self.f4(Self.roz))); suna("arc", 0.22, ton: Float(zar.range(2, 5)))
        case .focInamic(let p): pune(Efect(strat: .sus, cadru: glontH, p: p, dur: 0.16, s0: 1.1, s1: 0.5)); suna("foc_inamic", 0.4, ton: Float(zar.range(-1, 1)))
        case .lovit(let p):
            pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.10, s0: 0.62, s1: 0.30, c: F4(0.65, 0.93, 1, 1))); if zar.below(2) == 0 { scantei(p, 1, SIMD3(0.7, 0.95, 1), 120, spre: V2(0, -50), 0.2, 0.7) }; suna("lovit", 0.22, ton: Float(zar.range(-2, 2)))
        case .scutLovit(let p, let i):
            pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.12, s0: 0.7, s1: 0.4, c: Self.f4(Self.roz))); suna("scut_inamic", 0.35, ton: Float(zar.range(-1, 1)))
            if lupta.inamici[i].scut <= 0 { scantei(p, 8, SIMD3(1, 0.5, 0.65), 150); pune(Efect(strat: .sus, cadru: undaMica, p: lupta.inamici[i].p, dur: 0.24, s0: 0.5, s1: 1.15, c: Self.f4(Self.roz))) }
        case .distrus(let tip, let p, let v):
            let greu = lupta.cat.inamici[tip].greutate > 2; if ceas - implozieLa < 0.15, (p - implozieP).length < 60 { resturi(p, (p - implozieP) * 3, 4); scantei(p, 4, SIMD3(0.7, 0.75, 1), 190) } else if areExtra("cristalizare") { cristalizeaza(p, v, greu ? 1.25 : 0.9) } else { explozie(p, v, mare: false, greu ? 0.88 : 0.72) }; if greu { pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.3, s0: 0.3, s1: 1.4, c: F4(1, 0.8, 0.6, 1), alfa: 0.8)); undaFundal(p, 5); loveste(0, 1.0) }
            suna(greu ? "explozie_medie" : "explozie_mica", (greu ? 0.8 : 0.6) * (areExtra("cristalizare") ? 0.35 : 1), ton: Float(zar.range(-1.5, 1.5)), greu ? .lovit : nil); serieAr.v += 5
        case .razant(let p):
            let s = p.x < n.x ? -1.0 : 1.0; pune(Efect(strat: .sus, cadru: haloMic, p: V2(n.x + s * 14, n.y - 6), dur: 0.16, s0: 0.75, s1: 0.3, c: F4(0.8, 1, 1, 1))); scantei(V2(n.x + s * 14, n.y - 6), 4, SIMD3(0.75, 1, 1), 110, spre: V2(s * 50, -70), 0.3); razantLa = 0; inelClipa = 0; suna("razant", 0.55, ton: Float(zar.range(-0.5, 0.5)), .razant)
        case .navaLovita(let p, let scut):
            let d = (p - n).unit; scutDir = V2(clamp(d.x, -0.8, 0.8), clamp(d.y, -0.8, 0.8)); scutLovit = 0; loveste(-d.x * 3.2, -d.y * 3.2)
            if scut { scantei(p, 8, SIMD3(0.5, 0.85, 1), 160); aprinde(p, Self.albastru, 45, 2.8, 0.35); suna("scut", 0.9, .lovitura) }
            else { albire = 0.75; pune(Efect(strat: .sus, mat: .fx, cadru: focA[0], cate: focA.count, p: p, rot: zar.range(0, 6), dur: 0.36, s0: 0.55, s1: 0.62)); scantei(p, 9, SIMD3(1, 0.75, 0.45), 170); aprinde(p, Self.foc, 50, 3, 0.4); lumineaza(0.25); suna("lovitura", 1, .lovitura) }
        case .scutRefacut: suna("scut_gata", 0.5); scutLovit = 9
        case .navaDistrusa: explozie(n, V2(0, 30), mare: true); undaFundal(n, 13); lumineaza(0.6); loveste(0, -5); suna("explozie_mare", 1, .ultimata); vazuta = 0
        case .ultimata:
            // răspunsul la atingere: energia se adună în chiar cadrul acesta
            inelClipa = 0; pune(Efect(strat: .sus, cadru: haloMic, p: V2(0, -6), dur: 0.24, s0: 0.5, s1: 1.7, c: F4(0.7, 0.95, 1, 1), varf: 0.8, laTras: true)); aprinde(n + V2(0, 6), Self.albastru, 40, 2.6, 0.3); suna("ult_aduna", 0.9, .ultimata)
            for k in 0..<(calitate > 0 ? 6 : 10) { let a = Double(k) / 10 * 2 * .pi + 0.3; let q = V2(cos(a), sin(a)) * 50; pune(Efect(strat: .sus, cadru: scanteie, p: q, rot: atan2(q.x, -q.y), dur: 0.19, s0: 1.15, s1: 0.5, c: F4(0.6, 0.92, 1, 1), varf: 0.35, tras: V2(0, -6), laTras: true)) }
        case .ultimataDescarcare:
            if evUlt() {} else if lupta.ult.id == "nova" { lumineaza(0.55); jos.v -= 95; loveste(0, -3); undaFundal(n + V2(0, 18), 9); pune(Efect(strat: .sus, cadru: unda, p: n + V2(0, 17), dur: 0.36, s0: 0.10, s1: 0.6, c: Self.f4(Self.albastru))); suna("nova", 1, .ultimata) }
            else { jos.v -= 60; lumineaza(0.25); suna("gaura", 1, .ultimata) }
        case .strabate(let p): inelClipa = 0; pune(Efect(strat: .sus, cadru: unda, p: n, dur: 0.5, s0: 0.15, s1: 0.95, c: F4(0.65, 0.45, 1, 1))); scantei(p, 8, SIMD3(0.78, 0.6, 1), 130); aprinde(n, Self.violet, 60, 2.6, 0.5); undaFundal(n, 7); suna("strabate", 0.9, .razant)
        case .prinde(let p): arata(.moneda(p)); pipV.bucurie = min(pipV.bucurie, 1.0) > 0.9 ? 0 : pipV.bucurie; suna("pip", 0.32, ton: Float(zar.range(-1, 4)))
        case .ultimataFinal: if lupta.fel == .totala { let c = Lupta.soareNegru; lumineaza(0.9); loveste(0, 5); undaFundal(c, 20); pune(Efect(strat: .sus, cadru: unda, p: c, dur: 0.7, s0: 0.4, s1: 3.4, c: F4(1, 0.9, 0.75, 1))); aprinde(c, SIMD3(1, 0.9, 0.75), 220, 5, 0.8); suna("supernova", 0.8, .ultimata) }; if lupta.fel == .nova || lupta.fel == .dublura || lupta.fel == .timp { suna("nova_stop", 0.7) }
        case .rachetaUlt, .meteor, .sters, .arde, .absorbit, .critic: evArma(e)
        case .repara(let a, let b): var k = 0; for i in reparatii.indices where reparatii[i].2 > reparatii[k].2 { k = i }; reparatii[k] = (a, b, 0); pune(Efect(strat: .sus, cadru: undaMica, p: b, dur: 0.34, s0: 0.9, s1: 0.3, c: F4(1, 0.72, 0.86, 1))); suna("scut_gata", 0.28, ton: 5)
        case .mina(let p): explozie(p, .zero, mare: false, 1.1); pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.34, s0: 0.3, s1: 1.9, c: F4(1, 0.55, 0.45, 1))); undaFundal(p, 7); loveste(0, 1.4); suna("explozie_medie", 0.7, ton: 2)
        case .salt(let p): pune(Efect(strat: .sus, cadru: undaMica, p: p, dur: 0.3, s0: 1.3, s1: 0.2, c: Self.f4(Self.roz))); suna("vartej", 0.3, ton: 7)
        case .valEndless: suna("val", 0.35); stiri.append(e)
        case .valCurat: suna("scut_gata", 0.4, ton: 4); stiri.append(e)
        case .alegere: suna("ult_gata", 0.7, .ultimata); lumineaza(0.25); stiri.append(e)
        case .putere: stiri.append(e); inelClipa = 0; pune(Efect(strat: .sus, cadru: undaMica, p: V2(0, 0), dur: 0.4, s0: 0.3, s1: 1.7, c: Self.f4(culoare), laTras: true)); aprinde(n, culoare, 70, 3, 0.5); suna("bonus", 0.9, .moneda)
        case .trofeu: pipV.bucurie = 0; serbare = 0; lumineaza(0.6); undaFundal(V2(104, 150), 14); for k in 0..<3 { pune(Efect(strat: .sus, cadru: unda, p: V2(104, 150), dur: 0.6 + 0.16 * Double(k), s0: 0.1, s1: 0.8 + 0.4 * Double(k), c: F4(1, 0.82, 0.42, 1), alfa: 0.8)) }; scantei(V2(104, 150), 18, SIMD3(1, 0.85, 0.5), 240, 0.7); aprinde(V2(104, 150), SIMD3(1, 0.8, 0.45), 150, 4, 0.8); suna("trofeu", 1, .ultimata)
        case .implozie(let p):
            gauraArata = Arc(hz: 5)   // gaura dispare în cadrul exploziei, fără rest
            pune(Efect(strat: .mijloc, mat: .fx, cadru: plasma[0], cate: plasma.count, p: p, rot: zar.range(0, 6), dur: 0.62, s0: 1.05, s1: 1.3)); pune(Efect(strat: .jos, cadru: halo, p: p, dur: 0.5, s0: 1.9, s1: 2.3, c: Self.f4(Self.violet))); pune(Efect(strat: .sus, cadru: unda, p: p, dur: 0.5, s0: 0.1, s1: 1.55, c: F4(0.8, 0.85, 1, 1)))
            scantei(p, 14, SIMD3(0.7, 0.75, 1), 280, 0.55); aprinde(p, Self.violet, 120, 4, 0.6); undaFundal(p, 16); lumineaza(0.7); loveste(0, 4); suna("implozie", 1, .ultimata)
        case .ultimataGata: inelClipa = 0; suna("ult_gata", 0.6, .moneda)
        case .preaDevreme: inelNu = 0; suna("nu", 0.5, .moneda)
        case .moneda(let p): tonMoneda = monedaLa < 0.5 ? min(12, tonMoneda + 1) : 0; monedaLa = 0; baniPuls = 0; pune(Efect(strat: .sus, cadru: haloMic, p: p, dur: 0.14, s0: 0.5, s1: 0.25, c: F4(1, 0.8, 0.35, 1))); suna("moneda", 0.4, ton: [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28][tonMoneda])
        case .bonus: pune(Efect(strat: .sus, cadru: undaMica, p: V2(0, 0), dur: 0.32, s0: 0.35, s1: 1.25, c: F4(0.7, 1, 0.85, 1), laTras: true)); aprinde(n, SIMD3(0.6, 1, 0.8), 45, 2, 0.35); suna("bonus", 0.8, .moneda)
        case .val: suna("val", 0.35)
        case .bossIntra: suna("boss_intra", 1, .boss)
        case .bossPregateste(let a): suna(["lance", "matura", "poarta", "fulgere", "cleste"].contains(a) ? "boss_lance" : "boss_incarca", 0.6)
        case .bossRaza(let x): suna("boss_raza", 0.9, .boss); loveste(0, -1.4); aprinde(V2(x, 70), Self.roz, 60, 2.6, 0.5)
        case .bossFaza: if let b = lupta.boss { explozie(b.p + V2(-16, 8), .zero, mare: false); explozie(b.p + V2(18, -6), .zero, mare: false); pune(Efect(strat: .sus, cadru: unda, p: b.p, dur: 0.5, s0: 0.25, s1: 1.4, c: Self.f4(Self.roz))); undaFundal(b.p, 10); lumineaza(0.4); loveste(0, 3) }; suna("boss_faza", 1, .boss)
        case .piesaRupta(let p, _): explozie(p, V2(0, -10), mare: true); undaFundal(p, 9); loveste(p.x < 104 ? -2.4 : 2.4, 1.5); suna("explozie_mare", 0.85, .boss)
        case .bossDistrus: pipV.bucurie = 0; moartea = 0.0001; moarteTic = 0; suna("boss_mort", 1, .boss)
        case .victorie: pipV.bucurie = 0; suna("victorie", 0.9, .moneda)
        case .infrangere: suna("infrangere", 0.8)
        }
    }

    // MARK: animația stărilor
    private func anima(_ d: Double) {
        let l = lupta, x = l.nava.x, ult = l.ultimata
        // viraj: din viteza reală a navei; poziția nu se amortizează niciodată
        let v = d > 0 ? (x - xVechi) / d : 0; viteza += (v - viteza) * min(1, d / 0.035); xVechi = x
        viraj.step(fel == .hangar ? 0.75 * sin(ceas * 0.95) : clamp(viteza / 235, -1, 1), d); cumparat += d; rotit.step(rotire, d); let gataSosit = cumparat > 1.25; if gataSosit, cumparat - d <= 1.25, fel == .hangar { albire = 0.9; inelClipa = 0; pune(Efect(strat: .jos, cadru: unda, p: V2(104, Self.sus - 14), dur: 0.55, s0: 0.2, s1: 1.2, c: Self.f4(culoare))); aprinde(V2(104, Self.sus), culoare, 90, 3.5, 0.6); scantei(V2(104, Self.sus - 10), 12, culoare, 150, 0.5); loveste(0, 1.5) }; luminat.step(aprins && gataSosit ? 1 : 0, d); deschis.step(ult.activa && ult.pas != .stinge && !(l.fel != .nova && ult.pas == .descarca && ult.t > 0.5) || l.transformata ? 1 : 0, d)
        for i in stride(from: urma.count - 1, to: 0, by: -1) { urma[i] = urma[i - 1] }; urma[0] = x
        animaPip(d); jos.step(0, d); acceleratie.step(l.faza == .victorie && plecare > 0 ? 2.1 : ult.activa ? 1.35 : 1 + 0.12 * min(1, abs(viteza) / 200), d)
        sosire = min(1, sosire + d / 0.95); if l.faza == .victorie { var gol = true; for p in l.prada where p.viu { gol = false }; if gol || plecare > 0 { plecare += d } }
        scutArata.step(l.nava.scut && vazuta > 0 && !oprita ? 1 : 0, d); scutLovit += d; albire = max(0, albire - d * 6); inelClipa += d; inelNu += d; razantLa += d; serbare += d; baniPuls += d; monedaLa += d
        if l.faza == .infrangere { sfarsitDe += d }; inelArata.step(l.faza == .lupta && !oprita ? 1 : 0, d); grosime.step(ult.pas == .descarca && l.ult.id == "nova" ? 1 : 0, d)
        cx.step(0, d); cy.step(0, d); flash = max(0, flash - d * 4.2); flashuri = max(0, flashuri - d * 2)
        if l.meteori.contains(where: { $0.viu }) { ploaie = 0 } else { ploaie += d }; ger.step(l.fel == .timp && ult.pas == .descarca && ult.t < Ult.timp.tine - 0.3 ? 1 : 0, d); copie.step(l.copieActiva ? 1 : 0, d); if l.copieActiva { copieP += (l.copieX - copieP) * min(1, d * (copie.x < 0.05 ? 99 : 16)) }
        lum.step(ult.activa && ult.pas != .stinge && (l.fel.intuneca || ult.pas != .descarca) ? (l.fel == .nova ? 0.50 : l.fel == .totala ? 0.24 : 0.42) : fel == .trofeu ? 0.30 : fel == .hangar ? 0.42 : l.boss?.intuneric == true ? 0.46 : l.bossPrezent ? 0.80 : aproape ? 1.12 + 0.05 * sin(ceas * 5) : 1, d)
        mareaArata.step(l.maree.trage, d)
        gauraArata.step(ult.pas == .descarca && l.ult.id == "singularitate" && ult.t > 0.22 ? 1 : 0, d); undeT[0] += d; undeT[1] += d
        for i in fx.indices where fx[i].viu {
            fx[i].t += d; if fx[i].t >= fx[i].dur { fx[i].viu = false; continue }
            fx[i].v = fx[i].v * max(0, 1 - fx[i].frana * d); fx[i].p = fx[i].p + fx[i].v * d; fx[i].rot += fx[i].vr * d
        }
        for i in reparatii.indices { reparatii[i].2 += d }; for i in arcuri.indices { arcuri[i].t += d }; raceala += ((l.laser.activ ? 1 : 0) - raceala) * min(1, d * 22)
        for i in aprinse.indices where aprinse[i].viu { aprinse[i].t += d; if aprinse[i].t >= aprinse[i].dur { aprinse[i].viu = false } }
        for i in chip.indices {
            let e = l.inamici[i]; guard e.viu else { chip[i].varsta = -1; continue }
            if e.varsta < chip[i].varsta || chip[i].varsta < 0 { chip[i] = Chip() }; chip[i].varsta = e.varsta
            let vx = (e.p.x - e.pp.x) * 60, vy = (e.p.y - e.pp.y) * 60, sare = abs(e.p.y - e.pp.y) > 30
            if l.inghet == 0, !sare { chip[i].bank.step(clamp(vx / 130, -1, 1), d); let cap = (e.stare == .plonjeaza || e.stare == .intra) && vy < 12 && hypot(vx, vy) > 40 ? clamp(atan2(vx, -vy), -1.0, 1.0) : 0; chip[i].rot.step(cap * 0.8, d) ; if serpi[e.tip], hypot(vx, vy) > 8 { let w = atan2(vx, -vy); chip[i].rot.x += atan2(sin(w - chip[i].rot.x), cos(w - chip[i].rot.x)) * min(1, d * 9); chip[i].rot.v = 0; chip[i].bank.x *= 0.5 } }
            chip[i].foc.step(e.stare == .tinteste ? 1 : e.stare == .atac ? 0.8 : 0, d)
        }
        if let b = l.boss { bossFoc.step(b.incarca, d); barAr.step(b.pas == .lupta ? 1 : 0, d); barV.step(l.fractieBoss, d) }
        if moartea > 0, let b = l.boss {
            moartea += d; let k = Int(moartea / 0.13); if k > moarteTic, k < 8 { moarteTic = k; explozie(b.p + V2(zar.range(-30, 30), zar.range(-24, 24)), .zero, mare: false); suna("explozie_medie", 0.7, ton: Float(zar.range(-3, 1))) }
            if k >= 8, moarteTic < 99 { moarteTic = 99; explozie(b.p, .zero, mare: true); explozie(b.p + V2(10, -8), .zero, mare: true); pune(Efect(strat: .jos, cadru: halo, p: b.p, dur: 0.7, s0: 2.6, s1: 3.2, c: Self.f4(Self.foc))); aprinde(b.p, Self.foc, 150, 4.5, 0.8); undaFundal(b.p, 18); lumineaza(0.9); loveste(0, 6); suna("explozie_boss", 1, .boss) }
        }
        // la ultima viață iese fum din carenă; subțire, ca să nu acopere nimic
        if l.nava.viata <= 1, l.faza == .lupta, vazuta > 0, calitate < 2 { fumDe -= d; if fumDe <= 0 { fumDe = 0.05; let q = zar.unit(); pune(Efect(strat: .sus, mat: .fx, cadru: fum[zar.below(fum.count)], p: V2(x + 6 + zar.range(-1, 1), Ecran.navaY - 5), v: V2(zar.range(-2, 6), -62 - 14 * q), rot: zar.range(0, 6), vr: zar.range(-2, 2), dur: 0.44, s0: 0.14, s1: 0.5, c: F4(0.62, 0.64, 0.68, 1), alfa: 0.6, stins: true)) } }
        var viu = 0.0; for e in l.inamici where e.viu { viu += 1 }; for g in l.gloante where g.viu { viu += 0.6 }
        let vrea = l.bossPrezent || aproape ? 1 : clamp(viu / 16 + (l.multiplicator - 1) * 0.18, 0, 1); intensitate += (vrea - intensitate) * min(1, d * 0.8)
        serieAr.step(l.multiplicator >= 1.3 ? 1 : 0, d); baniAr.step(Double(l.monede), d)
        for i in praf.indices { praf[i].0.y -= (150 + 240 * praf[i].1) * (l.faza == .victorie && plecare > 0 ? 1.8 : 1) * d; if praf[i].0.y < -30 { praf[i].0.y = 278; praf[i].0.x = zar.range(4, 204) } }
        // fundalul evoluează: planeta se rotește, soarele coboară până la sfârșitul nivelului; fiecare zonă are locul, lumina și aerul ei
        let vrut = Zona.toate[numarZona]; lumeDe += d; if let z = zona, z.lume != vrut.lume { lumeDe = 0 }; if zona == nil { zona = vrut } else { zona!.spre(vrut, min(1, d * 0.7)) }; let zn = zona!
        let p0 = clamp(l.timp / max(30, l.nivel.timp), 0, 1.15), e = l.runda, nr = e == nil ? Double((l.nivel.nr - 1) % 25) : 2, p = e == nil ? p0 : 0.5 - 0.5 * cos(l.timpRunda * 2 * .pi / 260), a = Double(zn.soare.x) + 0.55 * p + 0.7 * sin(nr * 0.29)
        fundal.vedere = F4(zn.vedere.x + Float(12 * sin(nr * 0.5) - 16 * p), zn.vedere.y + Float(10 * p), zn.vedere.z, Float((l.timp * 0.0082 * Double(172 / zn.vedere.z) + nr * 0.23).truncatingRemainder(dividingBy: 1))); let z = Double(zn.soare.y) + Double(zn.soare.z - zn.soare.y) * p, h = max(0, 1 - z * z).squareRoot()
        fundal.soare = F4(Float(cos(a) * h), Float(sin(a) * h), Float(z), 0); fundal.nori = F4(Float((l.timp * 0.0106 * Double(172 / zn.vedere.z) + nr * 0.31).truncatingRemainder(dividingBy: 1)), Float(lum.x * 0.80 + flash * 0.7) * zn.vedere.w, Float(l.timp * 0.0016), 1); fundal.aer = zn.aer; fundal.ton = zn.ton
        if zn.lume > 0 {
            // foaia de decor: curge în jos, iar straturile se mută puțin odată cu nava, fiecare după depărtare
            let s = nr * 0.37, x = (l.nava.x - 104) * -0.07, tz = e == nil ? l.timp : l.timpRunda, v = Double(zn.vedere.y), sc = Double(zn.vedere.z)
            func rest(_ q: Double, _ m: Double) -> Float { Float(q - (q / m).rounded(.down) * m) }
            fundal.vedere = F4(Float(Double(zn.vedere.x) - x / sc + 10 * sin(nr * 0.8)), rest(tz * v / sc + s * 1024, 1024), zn.vedere.z, Float(Double(zn.vedere.x) - 104 * 1.9 + 14 * sin(nr * 1.3) - x * 0.9)); fundal.nori = F4(rest(tz * v * 0.95 + s * 700, 1024), Float(lum.x * 0.80 + flash * 0.7) * zn.vedere.w, rest(tz * 0.0022, 1), 1); fundal.soare.w = Float(zn.lume)
        }
        if lumeDe < 0.5 { fundal.nori.y *= Float(Curba.lin(lumeDe / 0.5)) }
        for (i, u) in [0, 1].enumerated() { let q = undeT[u] / 0.55, f = q < 1 ? F4(Float(undeP[u].x), Float(undeP[u].y), Float(8 + 150 * Curba.iesire(q)), Float(undeK[u] * Curba.stingere(q))) : F4(0, 0, 1, 0); if i == 0 { fundal.unda1 = f } else { fundal.unda2 = f } }
        let g = ult.tinta; fundal.gaura = calitate < 2 && gauraArata.x > 0.01 ? F4(Float(g.x), Float(g.y), 17, Float(gauraArata.x)) : F4(0, 0, 1, 0)
        let am = Float(0.86 + 0.14 * lum.x) - Float(p) * 0.10; fundal.ambient = zn.ambient * am; fundal.ambient.w = 1; fundal.culoare = zn.culoare - F4(0, 0.08, 0.22, 0) * Float(p)
        if zn.lume == 3 { let q = 1 + Float(0.10 * sin((e == nil ? l.timp : l.timpRunda) * 1.576)); fundal.ambient *= F4(q, q, q, 1); fundal.culoare *= 0.5 + 0.5 * q }   // aceeași bătaie ca în fundal
        if zn.lume == 4 {   // gaura crește încet pe parcurs și se mută puțin invers față de navă; mareea duce praful
            fundal.ton.z *= Float(1 + 0.14 * p); fundal.ton.x += Float((l.nava.x - 104) * -0.05 + 5 * sin(nr * 1.1)); fundal.ton.y -= Float(6 * p)
            mareaDuce += Double(mareaArata.x) * d * 0.42; mareaDuce -= mareaDuce.rounded(.down); fundal.aer.w = Float(mareaDuce); fundal.nori.w = Float(mareaArata.x)
        }
        if ger.x > 0.01 { let k = Float(ger.x); fundal.culoare += (F4(0.42, 0.80, 1.15, 0) - fundal.culoare) * (k * 0.7); fundal.ambient += (F4(0.42, 0.72, 1.0, 1) - fundal.ambient) * (k * 0.6) }
        if let v = dela, v.soare.w != fundal.soare.w { dela = nil; lumeDe = 0 }   // altă lume: nu alunecă, se luminează din întuneric
        if let v = dela {
            let k = Float(Curba.lin(sosire)); if k >= 1 { dela = nil; return }
            func tur(_ a: Float, _ b: Float) -> Float { var q = (b - a).truncatingRemainder(dividingBy: 1); if q < -0.5 { q += 1 } else if q > 0.5 { q -= 1 }; return a + q * k }
            let w = tur(v.vedere.w, fundal.vedere.w), n = F4(tur(v.nori.x, fundal.nori.x), v.nori.y + (fundal.nori.y - v.nori.y) * k, tur(v.nori.z, fundal.nori.z), 1)
            fundal.vedere = v.vedere + (fundal.vedere - v.vedere) * k; fundal.vedere.w = w; fundal.nori = n; fundal.soare = v.soare + (fundal.soare - v.soare) * k; fundal.ambient = v.ambient + (fundal.ambient - v.ambient) * k; fundal.culoare = v.culoare + (fundal.culoare - v.culoare) * k
        }
    }
}
