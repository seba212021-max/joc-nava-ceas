#if os(watchOS)
import SpriteKit
import StelarCore
import StelarRegie
import SwiftUI
import WatchKit

/// Puntea spre iPhone, dată de aplicația gazdă. Jocul nu atinge `WCSession`.
@MainActor public protocol StelarLink: AnyObject {
    /// iPhone-ul cere o copie a progresului.
    var onRequest: (() -> Void)? { get set }
    /// A sosit un progres de pe iPhone.
    var onSave: ((Data) -> Void)? { get set }
    func send(save: Data)
}

/// Starea jocului: ce ecran se vede, progresul, lupta în curs. Tot aici ajung coroana, atingerile și semnalele regizorului.
@MainActor @Observable final class Joc {
    enum Ecran: Equatable { case incarca, exercitiu, acasa, niveluri, ultimate, setari, lupta, pauza, revenire, rezultat, diagnostic, proba, raport, coroana, primit, eroare(String) }
    enum Sfat: String { case roteste = "Rotește coroana", evita = "Evită proiectilele", ultimata = "Atinge pentru ultimată", bine = "Perfect!" }
    private(set) var ecran = Ecran.incarca
    private(set) var progres = Progres()
    private(set) var scena: Pictor?
    /// Ce este ales din coroană pe ecranul curent.
    var ales = 0
    private(set) var nivel = 1
    private(set) var secunde = 2
    private(set) var sfat: Sfat?
    private(set) var rezultat = Rezultat()
    private(set) var record = false
    private(set) var monedeInainte = 0
    private(set) var raport = ""
    private(set) var primit: Progres?
    /// Exercițiul de coroană: ținta de atins (-1 stânga, 1 dreapta), câte au fost atinse, cât a parcurs.
    private(set) var tinta = 1
    private(set) var atinse = 0
    private(set) var intarziere = "Rotește coroana"
    private(set) var legat = 0.0
    @ObservationIgnored let demo: String?
    @ObservationIgnored private let depozit: Depozit
    @ObservationIgnored private let coada = DispatchQueue(label: "stelar.salvare")
    @ObservationIgnored private let boxa = Boxa()
    @ObservationIgnored private let vibrator = Vibrator()
    @ObservationIgnored private weak var link: (any StelarLink)?
    @ObservationIgnored private var arta: Arta?
    @ObservationIgnored private var coroana = Coroana()
    @ObservationIgnored private var citit = 0.0
    @ObservationIgnored private var treapta = 0.0
    @ObservationIgnored private var robot: Robot?
    @ObservationIgnored private var cronometru = 0.0
    @ObservationIgnored private var sfatDe = 0.0
    @ObservationIgnored private var mutat = 0.0
    @ObservationIgnored private var demoDe = 0.0
    @ObservationIgnored private var sensulStiut = false
    @ObservationIgnored private var vestigiu = 0.0
    @ObservationIgnored private var teste = 0.0
    @ObservationIgnored private var ceas = 0.0
    @ObservationIgnored private var inchis = false
    @ObservationIgnored private(set) var valoare = 0.0
    @ObservationIgnored private var evenimentLa = 0.0
    @ObservationIgnored private var masurate: [Double] = []
    @ObservationIgnored private var jurnalLa = 20.0
    @ObservationIgnored private var scenariu: Scenariu?

    init(demo: String?, link: (any StelarLink)?) {
        self.demo = demo; self.link = link
        let baza = demo == nil ? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0] : FileManager.default.temporaryDirectory
        depozit = Depozit(baza.appendingPathComponent(demo == nil ? "stelar" : "stelar-demo", isDirectory: true))
        if demo == nil { progres = depozit.incarca(); progres.recupereaza() }
        if demo == nil, !progres.coroanaStiuta { progres.comenzi.mainStanga = WKInterfaceDevice.current().crownOrientation == .left }
        if let d = demo, d != "prima" { progres.coroanaStiuta = true; progres.lectieFacuta = true; progres.monede = 1240; progres.stele = [3, 2, 3]; progres.scoruri = [2310, 2895, 3120] }
        link?.onRequest = { [weak self] in guard let s = self else { return }; s.link?.send(save: Depozit.date(s.progres)) }
        link?.onSave = { [weak self] d in guard let s = self, let p = Depozit.citesteDate(d) else { return }; s.primit = p; if [.acasa, .niveluri, .ultimate, .setari].contains(s.ecran) { s.mergi(.primit) } }
    }

    /// Ecranul și poziția navei, pentru testele automate.
    var stare: String { "\(ecran)" }

    // MARK: pornire și oprire
    func porneste() async {
        do {
            let i = try await Task.detached(priority: .userInitiated) { try Arta.citeste() }.value; guard !inchis else { return }
            let a = Arta(i); await a.pregateste(); boxa.pregateste(); guard !inchis else { return }
            arta = a; let s = Pictor(a); s.inainte = { [weak self] in self?.inainte($0) }; s.dupa = { [weak self] in self?.dupa() }; s.regie = regie(.vitrina); scena = s
            while !s.pregatita { try await Task.sleep(for: .milliseconds(30)); if inchis { return } }
        } catch { if !inchis { ecran = .eroare("Jocul nu a putut încărca imaginile. Reinstalează-l peste cel existent; progresul rămâne.") }; return }
        reglaje(); boxa.porneste(); if let d = demo { incepeDemo(d) } else if progres.coroanaStiuta { mergi(primit == nil ? .acasa : .primit) } else { exercitiu() }
    }
    func opreste() { inchis = true; salveaza(); boxa.opreste(); scena?.inchide(); scena = nil; arta = nil; link?.onRequest = nil; link?.onSave = nil }
    /// Mâna coborâtă sau ecranul stins: lupta intră în pauză pe loc, iar monedele câștigate sunt scrise.
    func activ(_ da: Bool) {
        coroana.uita(); if da { boxa.porneste(); return }
        boxa.pauza(); guard demo == nil || demo == "prima" else { return }; if ecran == .lupta || ecran == .revenire { pauza() } else { salveaza() }
    }
    private func salveaza() { var p = progres; if [.lupta, .pauza, .revenire].contains(ecran), let r = scena?.regie, robot == nil { p.monedeLupta = r.lupta.monede }; let d = depozit; coada.async { d.salveaza(p) } }
    private func reglaje() { boxa.reglaje(efecte: progres.sunet, muzica: progres.muzica); vibrator.pornit = progres.vibratii }
    private func regie(_ f: Regie.Fel, nivel n: Int? = nil, din: Bool = false, ultimata u: String? = nil) -> Regie {
        var e = progres.echipare; e.ultimata = u ?? progres.ultimaUltimata; let k = n ?? min(progres.urmator, niveluri), r = Regie(arta!.tabel, Lupta(nivel: k, echipare: e, reluat: progres.stele(la: k) > 0), f, dinVitrina: din); r.efecteReduse = progres.efecteReduse; return r
    }
    var niveluri: Int { Catalog.comun.niveluri.count }
    var ultimate: [TipUltimata] { Catalog.comun.ultimate.filter(\.gata) }

    // MARK: drumul prin meniuri
    /// Trecerea dintre ecrane; butoanele noului ecran răspund din prima clipă.
    func mergi(_ e: Ecran) {
        guard e != ecran else { return }; let era = ecran; sfat = nil
        switch e {
        case .acasa: ales = era == .niveluri ? 1 : era == .ultimate ? 2 : era == .setari ? 3 : 0; robot = nil; if scena?.regie?.fel != .vitrina || scena?.inTrecere == true || era == .rezultat { scena?.schimba(regie(.vitrina)) }
        case .niveluri: ales = min(progres.urmator, niveluri) - 1
        case .ultimate: ales = max(0, ultimate.firstIndex { $0.id == progres.ultimaUltimata } ?? 0); demonstratie()
        case .setari: ales = 0
        default: break
        }
        withAnimation(Stil.trecere) { ecran = e }
    }
    func alege(_ i: Int, din n: Int) { let v = max(0, min(n - 1, i)); guard v != ales else { return }; vibrator.clic(); boxa.canta("clic", 0.25); scena?.regie?.inclina(v > ales ? 1 : -1); withAnimation(Stil.alegere) { ales = v }; if ecran == .ultimate { demonstratie() } }
    func apasa() { vibrator.clic(); boxa.canta("clic", 0.5) }
    func steaua(_ k: Int) { boxa.canta("moneda", 0.6, ton: Float(k * 4)); vibrator.bate(.moneda) }
    private var cate: Int { switch ecran { case .acasa: 4; case .niveluri: niveluri; case .ultimate: ultimate.count; case .setari: Setari.randuri; case .pauza: 3; case .rezultat: 2; default: 0 } }
    private func demonstratie() {
        let r = regie(.demonstratie, nivel: 2, ultimata: ultimate[ales].id); robot = Robot(.bun, seed: 4); demoDe = 0
        // câteva secunde de luptă trecute dinainte, ca ecranul să se deschidă în plină acțiune
        for _ in 0..<150 { if let a = robot?.pas(r.lupta) { r.muta(a.dx) }; r.cadru(Lupta.dt) }; r.proba { $0.ultimata.incarcare = 0.9; $0.ultimata.folosiri = max(1, $0.ultimata.folosiri) }; scena?.schimba(r)
    }
    func echipeaza() { guard ecran == .ultimate, ultimate.indices.contains(ales) else { return }; progres.ultimaUltimata = ultimate[ales].id; progres.echipare.ultimata = ultimate[ales].id; salveaza(); apasa(); mergi(.acasa) }

    // MARK: lupta
    func joaca(_ n: Int) {
        guard progres.deschis(n), let s = scena else { return }; apasa(); nivel = n; robot = nil; let dinVitrina = s.regie?.fel == .vitrina && !s.inTrecere, r = regie(.lupta, nivel: n, din: dinVitrina); coroana.uita(); mutat = 0; sfatDe = 0
        if dinVitrina || (s.regie?.lupta.faza == .victorie && !s.inTrecere) { r.dela = s.regie?.fundal; s.regie = r } else { s.schimba(r) }
        sfat = nil; withAnimation(Stil.trecere) { ecran = .lupta }
    }
    func pauza() { guard ecran == .lupta || ecran == .revenire, let r = scena?.regie, r.lupta.faza == .lupta || r.lupta.faza == .intrare else { return }; r.stai = true; ales = 0; salveaza(); withAnimation(Stil.trecere) { ecran = .pauza } }
    func continua() { apasa(); coroana.uita(); secunde = 2; cronometru = 2; withAnimation(Stil.trecere) { ecran = .revenire } }
    /// Ieșirea din luptă păstrează monedele adunate.
    func renunta(_ dupa: () -> Void) { if let r = scena?.regie { progres.monede += r.lupta.monede; progres.monedeLupta = 0 }; let n = nivel; ecran = .acasa; salveaza(); nivel = n; dupa() }
    func deLaCapat() { renunta { joaca(nivel) } }
    func iesi() { apasa(); renunta { ecran = .pauza; mergi(.acasa) } }

    /// Atingerea ecranului, din prima clipă în care degetul îl apasă.
    func atinge(_ p: CGPoint) {
        guard let r = scena?.regie else { return }
        switch ecran {
        case .lupta:
            if r.lupta.faza == .victorie || r.lupta.faza == .infrangere { if r.lupta.faza == .infrangere || !r.lupta.prada.contains(where: \.viu) { gata() }; return }
            if p.x < 50, p.y < 48 { vibrator.clic(); pauza() } else if robot == nil { r.atinge(); semnale(r); if sfat == .ultimata, r.lupta.ultimata.activa { arata(.bine) } }
        case .revenire: secunde = 0; cronometru = 0
        default: break
        }
    }
    private func gata() {
        guard let r = scena?.regie, ecran == .lupta else { return }; monedeInainte = progres.monede; rezultat = r.lupta.rezultat; record = progres.adauga(rezultat, nivel: nivel); rezultat.monede = progres.monede - monedeInainte; if rezultat.victorie { progres.lectieFacuta = true }
        ales = 0; sfat = nil; salveaza(); if rezultat.victorie { vibrator.bate(.ultimata) }; withAnimation(Stil.trecere) { ecran = .rezultat }
    }

    // MARK: coroana
    /// Chemată direct din legătura coroanei: nava se mută înainte de cadrul următor, fără să treacă prin starea SwiftUI.
    func coroana(_ v: Double) {
        let t = ProcessInfo.processInfo.systemUptime, vechi = valoare; valoare = v; if ecran == .coroana { legat = v }
        switch ecran {
        case .lupta where robot == nil, .revenire: let d = coroana.citire(v, progres.comenzi); scena?.regie?.muta(d); mutat += abs(d); if evenimentLa == 0, d != 0 { evenimentLa = t }
        case .exercitiu: exerseaza(v, t)
        case .coroana: let d = coroana.citire(v, progres.comenzi); scena?.regie?.muta(d); if evenimentLa == 0, d != 0 { evenimentLa = t }
        case .proba, .lupta, .incarca, .primit, .diagnostic, .raport, .eroare: break
        default:
            var d = v - vechi; if d > Coroana.capat { d -= 2 * Coroana.capat } else if d < -Coroana.capat { d += 2 * Coroana.capat }
            if t - citit > 0.4 { treapta = 0 }; citit = t; treapta += d / Coroana.unitatiPeTura * (ecran == .acasa || ecran == .niveluri || ecran == .ultimate ? progres.comenzi.semn : 1)
            let pas = ecran == .setari ? 0.09 : 0.13; if abs(treapta) >= pas { let k = Int(treapta / pas); treapta -= Double(k) * pas; alege(ales + k, din: cate) }
        }
    }

    // MARK: primul exercițiu
    func exercitiu() { tinta = 1; atinse = 0; sensulStiut = false; vestigiu = 0; coroana.uita(); robot = nil; if let s = scena, let v = s.regie, v.fel == .vitrina, !s.inTrecere { let r = regie(.exercitiu, nivel: 1, din: true); r.dela = v.fundal; s.regie = r } else { scena?.schimba(regie(.exercitiu, nivel: 1)) }; withAnimation(Stil.trecere) { ecran = .exercitiu } }
    private func exerseaza(_ v: Double, _ t: Double) {
        let d = coroana.citire(v, progres.comenzi); guard let r = scena?.regie, r.fel == .exercitiu else { return }
        // prima rotire hotărăște: în ce parte a dus degetul coroana ca să meargă spre lumina din dreapta, aceea este dreapta
        if !sensulStiut { vestigiu += d; if abs(vestigiu) > 9 { sensulStiut = true; if vestigiu < 0 { progres.comenzi.inversat.toggle() }; r.muta(abs(vestigiu)) }; return }
        r.muta(d); let x = r.lupta.nava.x; guard abs(x - tintaX) < 16 else { return }
        atinse += 1; vibrator.bate(.moneda); boxa.canta(atinse == 3 ? "ult_gata" : "moneda", 0.7, ton: Float(atinse * 2)); if atinse < 3 { withAnimation(Stil.alegere) { tinta = -tinta } } else { gataExercitiu() }
    }
    var tintaX: Double { StelarCore.Ecran.w / 2 + Double(tinta) * 66 }
    private func gataExercitiu() { let prima = !progres.coroanaStiuta; progres.coroanaStiuta = true; salveaza(); if prima { joaca(1) } else { mergi(.setari); scena?.schimba(regie(.vitrina)) } }

    // MARK: cadrul
    private func inainte(_ d: Double) {
        ceas += d; guard let s = scena, let r = s.regie else { return }
        if scenariu != nil { return }
        switch ecran {
        case .revenire: cronometru -= d; let k = max(0, Int(cronometru.rounded(.up))); if k != secunde, k > 0 { withAnimation(Stil.alegere) { secunde = k }; vibrator.clic() }; if cronometru <= 0 { r.stai = false; withAnimation(Stil.trecere) { ecran = .lupta } }
        case .ultimate:
            demoDe += d; if let a = robot?.pas(r.lupta), r.fel == .demonstratie { r.muta(a.dx) }; if r.fel == .demonstratie {
                r.proba { $0.nava.invulnerabil = 1; $0.nava.viata = $0.nava.viataMax; if $0.ultimata.folosiri == 0, $0.ult.folosiri != nil, !$0.ultimata.activa { $0.ultimata.folosiri = 1; $0.ultimata.incarcare = 0 } else if !$0.ultimata.activa { $0.ultimata.incarcare = min(1, $0.ultimata.incarcare + d / 3) } }
                if r.lupta.ultimataGata, r.lupta.inamici.contains(where: { $0.expus && $0.p.y > 120 }) { r.atinge() }; if r.lupta.faza == .victorie, !s.inTrecere { demonstratie() }
            }
        case .lupta, .proba: if robot != nil { if let a = robot?.pas(r.lupta) { r.muta(a.dx); if a.atinge || (ecran == .proba && r.lupta.ultimataGata) { r.atinge() } }
            if ecran == .proba { r.proba { $0.nava.invulnerabil = 1; $0.nava.viata = $0.nava.viataMax; if let b = $0.boss { $0.boss?.viata = max(b.viata, b.viataMax * 0.3) }; if $0.ultimata.folosiri == 0 { $0.ultimata.folosiri = 3 } } } }
        default: break
        }
    }
    private func dupa() {
        guard let s = scena, let r = s.regie else { return }; let d = 1.0 / 60; if r.fel == .demonstratie { r.semnale.removeAll(keepingCapacity: true) } else { semnale(r) }
        boxa.amesteca(d, intensitate: r.intensitate, lupta: r.fel == .lupta && ecran != .rezultat, sef: r.lupta.bossPrezent, stins: ecran == .pauza || ecran == .revenire)
        if evenimentLa > 0 { let t = (ProcessInfo.processInfo.systemUptime - evenimentLa) * 1000; evenimentLa = 0; if ecran == .coroana { masurate.append(t); if masurate.count % 6 == 0 { let u = masurate.suffix(300); intarziere = String(format: "medie %.1f ms\nmaxim %.1f ms\n%d citiri", u.reduce(0, +) / Double(u.count), u.max()!, masurate.count) } } }
        guard scenariu == nil else { return }
        if ecran == .lupta { if r.plecat { if demo == "auto" { automat() } else { gata() } } else { lectie(r, d) } }
        if ecran == .proba { teste -= d; if r.lupta.timp > 62 || r.plecat { nouProba() }; if teste <= 0 { gataProba() } }
        if demo == "auto" { jurnalLa -= d; if jurnalLa <= 0 { jurnalLa = 20; scrie(String(format: "%.0f s  %.0f MB  %.0f FPS  nivel %d  desene %d  grupuri %d  sărite %d", ceas, memorie(), s.masura.fps, nivel, s.masura.desene, s.masura.grupuri, s.sarite)) } }
    }
    private func semnale(_ r: Regie) { for x in r.semnale { if let n = x.sunet { boxa.canta(n, x.volum, ton: x.ton) }; if let v = x.vibratie { vibrator.bate(v) } }; r.semnale.removeAll(keepingCapacity: true) }
    /// Lecția de început: trei îndemnuri scurte, fiecare la momentul lui, până la prima victorie.
    private func lectie(_ r: Regie, _ d: Double) {
        guard !progres.lectieFacuta, robot == nil, nivel == 1 else { return }; sfatDe += d; let l = r.lupta
        switch sfat {
        case nil:
            if l.faza == .lupta { if mutat < 40, l.timp > 1 { arata(.roteste) } else if l.gloante.contains(where: \.viu), l.timp < 14, !arateEvita { arateEvita = true; arata(.evita) } else if l.ultimataGata, !arateUltimata { arateUltimata = true; arata(.ultimata) } }
        case .roteste: if mutat > 60 { arata(nil) }
        case .evita: if sfatDe > 2.4 || l.ultimataGata { arata(nil) }
        case .ultimata: if l.faza != .lupta { arata(nil) }
        case .bine: if sfatDe > 0.9 { arata(nil) }
        }
    }
    @ObservationIgnored private var arateEvita = false
    @ObservationIgnored private var arateUltimata = false
    private func arata(_ s: Sfat?) { sfatDe = 0; withAnimation(Stil.trecere) { sfat = s } }

    // MARK: setări
    func schimba(_ f: (inout Progres) -> Void) { f(&progres); scena?.regie?.efecteReduse = progres.efecteReduse; reglaje(); salveaza(); apasa() }
    func accepta() { if let p = primit { progres = p; progres.coroanaStiuta = true; primit = nil; reglaje(); salveaza() }; mergi(.acasa) }
    func refuza() { primit = nil; mergi(.acasa) }

    // MARK: teste de performanță
    /// Cea mai grea scenă, jucată singură: bossul, cu nava care nu poate fi distrusă și ultimata folosită mereu.
    func incepeProba(_ s: Double) { teste = s; nivel = 5; robot = Robot(.mediu, seed: 9); scena?.masurare(fixa: true); nouProba(); withAnimation(Stil.trecere) { ecran = .proba } }
    private func nouProba() { let r = regie(.lupta, nivel: 5, ultimata: scena?.regie?.lupta.ult.id == "nova" ? "singularitate" : "nova"); scena?.schimba(r) }
    var ramase: Int { Int(teste) }
    func gataProba() {
        guard let p = scena?.masura.proba else { return }; let t = ProcessInfo.processInfo, c = ["normală", "ușor ridicată", "ridicată", "critică"][min(3, t.thermalState.rawValue)]
        raport = String(format: "%@\n%.1f FPS în medie\n%.2f%% cadre peste 20 ms\np95 %d ms · p99 %d ms\ncel mai lung %.0f ms\nprocesor %.1f / %.1f ms\n%d desene · %d grupuri\nmemorie %.0f MB\ntemperatură %@%@", p.trecut ? "PASS" : "FAIL", p.fps, p.lente, p.la(0.95), p.la(0.99), p.lung * 1000, p.cadre > 0 ? p.cpu / Double(p.cadre) * 1000 : 0, p.cpuMax * 1000, p.desene, p.grupuri, memorie(), c, t.isLowPowerModeEnabled ? "\nmod economic pornit" : "")
        scena?.masurare(fixa: false); robot = nil; scena?.schimba(regie(.vitrina)); withAnimation(Stil.trecere) { ecran = .raport }
    }
    func masoaraCoroana() { apasa(); masurate = []; coroana.uita(); intarziere = "Rotește coroana"; scena?.schimba(regie(.exercitiu, nivel: 1)); withAnimation(Stil.trecere) { ecran = .coroana } }
    func inchideMasuratoarea() { apasa(); scena?.schimba(regie(.vitrina)); mergi(.diagnostic) }

    // MARK: scene pentru capturi și teste automate
    private func incepeDemo(_ d: String) {
        switch d {
        case "prima": exercitiu()
        case "niveluri": mergi(.acasa); mergi(.niveluri)
        case "ultimate": mergi(.acasa); mergi(.ultimate)
        case "ultimate2": mergi(.acasa); mergi(.ultimate); Task { try? await Task.sleep(for: .seconds(2)); alege(1, din: ultimate.count) }
        case "setari": mergi(.acasa); mergi(.setari)
        case "diagnostic": mergi(.acasa); mergi(.diagnostic)
        case "coroana": masoaraCoroana()
        case "proba": incepeProba(20)
        case "auto": nivel = 0; automat()
        case "haos": mergi(.acasa); Task { await haos() }
        case "victorie", "infrangere": nivel = 3; monedeInainte = 1240; // finalul adevărat al unei lupte: nava a plecat, respectiv a fost distrusă
            let q = Scenariu(d == "victorie" ? "joc:3:nova:bun:3" : "infrangere:2", arta!.tabel); for k in 0..<5400 where !q.r.plecat { q.cadru(k) }; q.r.semnale.removeAll(keepingCapacity: true); scena?.regie = q.r
            rezultat = Rezultat(victorie: d == "victorie", stele: d == "victorie" ? 3 : 0, monede: d == "victorie" ? 186 : 41, scor: 3420, timp: 41.2, faraLovitura: d == "victorie", distruse: 31, serie: 31); record = d == "victorie"; progres.adauga(rezultat, nivel: 3); mergi(.rezultat)
        case "pauza": mergi(.acasa); joaca(1); Task { try? await Task.sleep(for: .seconds(3)); pauza() }
        case "lupta": mergi(.acasa); joaca(2)
        default:
            // „cadru:joc:5:nova:bun:3@41,5”: scena se joacă repede până la secunda cerută și rămâne pe acel cadru
            guard d.hasPrefix("cadru:") else { mergi(.acasa); return }; let p = d.dropFirst(6).split(separator: "@"), q = Scenariu(String(p[0]), arta!.tabel), n = Int((Double(p.count > 1 ? String(p[1]) : "3") ?? 3) * 60); for k in 0..<n { q.cadru(k) }; scenariu = q; ecran = .lupta; scena?.arata(q.r)
        }
    }
    private func automat() { nivel = nivel % niveluri + 1; robot = Robot(.bun, seed: UInt64(ceas) + 3); let r = regie(.lupta, nivel: nivel, ultimata: nivel % 2 == 0 ? "nova" : "singularitate"); scena?.schimba(r); ecran = .lupta; sfat = nil }
    /// Apasă, rotește și schimbă ecrane la întâmplare, foarte repede, până este oprit. Aplicația nu are voie să cadă orice ar face degetele.
    private func haos() async {
        var z = Zar(UInt64(Date().timeIntervalSince1970)), k = 0, urma: [String] = []
        while !inchis {
            try? await Task.sleep(for: .milliseconds(z.unit() < 0.5 ? 30 : 420)); k += 1; let e = ecran, f = z.below(10); urma.append("\(e)/\(f)")
            // ultimii pași ajung pe disc înainte de a fi făcuți, ca după o cădere să se vadă ce a provocat-o
            try? urma.suffix(12).joined(separator: " ").write(to: FileManager.default.temporaryDirectory.appendingPathComponent("haos-ultimii.txt"), atomically: true, encoding: .utf8)
            if urma.count > 40 { urma.removeFirst(28) }; if k % 100 == 0 { scrie(String(format: "haos %d pași  %.0f MB  %.0f FPS", k, memorie(), scena?.masura.fps ?? 0)) }
            if f < 4 { for _ in 0...z.below(6) { coroana(valoare + z.range(-1.2, 1.2)) }; continue }
            if f == 4 { activ(false); if z.unit() < 0.5 { try? await Task.sleep(for: .milliseconds(200)) }; activ(true); continue }
            switch e {
            case .acasa: switch f { case 5, 6: joaca(1 + z.below(4)); case 7: mergi(.niveluri); case 8: mergi(.ultimate); default: z.unit() < 0.8 ? mergi(.setari) : exercitiu() }
            case .niveluri: if f < 7 { alege(z.below(niveluri), din: niveluri) } else if f == 7 { joaca(ales + 1) } else { mergi(.acasa) }
            case .ultimate: if f < 7 { alege(z.below(ultimate.count), din: ultimate.count) } else if f == 7 { echipeaza(); echipeaza() } else { mergi(.acasa); if f == 9 { mergi(.ultimate) } }
            case .setari: switch f { case 5: schimba { $0.sunet.toggle() }; case 6: schimba { $0.muzica.toggle() }; case 7: schimba { $0.efecteReduse.toggle() }; default: mergi(.acasa) }
            case .lupta: if f < 8 { atinge(CGPoint(x: z.range(0, 208), y: z.range(0, 248))) } else { pauza() }
            case .pauza: if f < 7 { continua() } else if f == 7 { deLaCapat() } else { iesi() }
            case .revenire: if f < 7 { atinge(.zero) } else { pauza() }
            case .rezultat: if f < 8 { joaca(1 + z.below(4)) } else { mergi(.acasa) }
            default: if e != .exercitiu { mergi(.acasa) }
            }
        }
    }
    private func scrie(_ s: String) { let u = FileManager.default.temporaryDirectory.appendingPathComponent("auto.txt"); let v = (try? String(contentsOf: u, encoding: .utf8)) ?? ""; try? (v + s + "\n").write(to: u, atomically: true, encoding: .utf8) }
}

/// Memoria folosită de aplicație, în MB.
func memorie() -> Double {
    var i = task_vm_info_data_t(), n = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
    let r = withUnsafeMutablePointer(to: &i) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(n)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &n) } }; return r == KERN_SUCCESS ? Double(i.phys_footprint) / 1_048_576 : 0
}
#endif
