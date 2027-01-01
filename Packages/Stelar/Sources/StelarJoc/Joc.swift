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
    enum Ecran: Equatable { case incarca, exercitiu, acasa, niveluri, hangar, obiect, trepte, trofee, clasament, realizari, setari, lupta, alegere, pauza, revenire, rezultat, incheiere, diagnostic, proba, raport, coroana, primit, eroare(String) }
    enum Sfat: String { case roteste = "Turn the crown", evita = "Dodge the shots", ultimata = "Tap for your ultimate", bine = "Perfect!" }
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
    /// Cristalele câștigate în lupta abia terminată, de la un boss major.
    private(set) var cristaleNoi = 0
    /// Hangarul: 0 nave, 1 arme, 2 ultimate, 3 aspect. `confirma`: butonul de cumpărare așteaptă a doua atingere. `proaspat`: tocmai cumpărat.
    private(set) var sectiune = 0
    private(set) var confirma = false
    private(set) var proaspat = false
    /// Ce poate fi cumpărat și nu a fost încă văzut.
    private(set) var nou: Obiect?
    /// Realizările abia primite, arătate o singură dată; `medalie` = mesajul scurt din Hangar.
    private(set) var medalii: [Realizare] = []
    private(set) var medalie: Realizare?
    /// Endless: trofeul privit, mesajul scurt de peste luptă, felul în care s-a încheiat runda.
    private(set) var trofeu = 0
    private(set) var anunt: String?
    private(set) var sfarsit = Final()
    struct Final { var valoare = 0, val = 0, monede = 0, scop = Scop.timp, zilnica = false, trofee: [Trofeu] = [] }
    private(set) var raport = ""
    private(set) var primit: Progres?
    /// Exercițiul de coroană: ținta de atins (-1 stânga, 1 dreapta), câte au fost atinse, cât a parcurs.
    private(set) var tinta = 1
    private(set) var atinse = 0
    private(set) var intarziere = "Turn the crown"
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
    @ObservationIgnored private var cerere: Task<Void, Never>?
    @ObservationIgnored private var sefAdus: String?
    @ObservationIgnored private var lumeAdusa: Int?
    @ObservationIgnored private var anuntDe = 0.0
    @ObservationIgnored private var castigate: [Trofeu] = []
    @ObservationIgnored private var rotit = 0.0

    init(demo: String?, link: (any StelarLink)?) {
        self.demo = demo; self.link = link
        let baza = demo == nil ? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0] : FileManager.default.temporaryDirectory
        if demo == "premiu" { try? FileManager.default.removeItem(at: baza.appendingPathComponent("stelar-demo", isDirectory: true)) }   // proba pornește fără nicio salvare veche
        depozit = Depozit(baza.appendingPathComponent(demo == nil ? "stelar" : "stelar-demo", isDirectory: true))
        if demo == nil { progres = depozit.incarca(); progres.recupereaza() }
        if demo == nil, !progres.coroanaStiuta { progres.comenzi.mainStanga = WKInterfaceDevice.current().crownOrientation == .left }
        if let d = demo, d != "prima" { progres.coroanaStiuta = true; progres.lectieFacuta = true; progres.monede = 1240; progres.stele = [3, 2, 3]; progres.scoruri = [2310, 2895, 3120]; pregatesteDemo(d) }
        link?.onRequest = { [weak self] in guard let s = self else { return }; s.link?.send(save: Depozit.date(s.progres)) }
        link?.onSave = { [weak self] d in guard let s = self, let p = Depozit.citesteDate(d) else { return }; s.primit = p; if [.acasa, .niveluri, .hangar, .setari].contains(s.ecran) { s.mergi(.primit) } }
    }

    /// Ecranul și poziția navei, pentru testele automate.
    var stare: String { "\(ecran)" }

    // MARK: pornire și oprire
    func porneste() async {
        do {
            let nv = progres.gataDeLupta.nava, i = try await Task.detached(priority: .userInitiated) { do { return try Arta.citeste(nava: nv) } catch { return try Arta.citeste() } }.value; guard !inchis else { return }
            let a = Arta(i); await a.pregateste(); boxa.pregateste(); guard !inchis else { return }
            arta = a; a.pastrata = nv; let s = Pictor(a); s.inainte = { [weak self] in self?.inainte($0) }; s.dupa = { [weak self] in self?.dupa() }; s.regie = regie(.vitrina); scena = s
            while !s.pregatita { try await Task.sleep(for: .milliseconds(30)); if inchis { return } }
            // scripturile de test așteaptă semnul acesta înainte să închidă jocul: cât își pregătește efectele, nu poate răspunde
            if demo != nil { try? Data().write(to: FileManager.default.temporaryDirectory.appendingPathComponent("pornit")) }
        } catch { if !inchis { ecran = .eroare("The game could not load its images. Reinstall it over the current one; your progress stays.") }; return }
        reglaje(); boxa.porneste(); if let d = demo { incepeDemo(d) } else if progres.coroanaStiuta { mergi(primit == nil ? .acasa : .primit) } else { exercitiu() }
    }
    func opreste() { inchis = true; salveaza(); boxa.opreste(); cerere?.cancel(); scena?.inchide(); scena = nil; arta = nil; link?.onRequest = nil; link?.onSave = nil }
    /// Mâna coborâtă sau ecranul stins: lupta intră în pauză pe loc, iar monedele câștigate sunt scrise.
    func activ(_ da: Bool) {
        coroana.uita(); if da { boxa.porneste(); return }
        boxa.pauza(); guard demo == nil || demo == "prima" else { return }; if ecran == .lupta || ecran == .revenire { pauza() } else { salveaza() }
    }
    private func salveaza() { var p = progres; if [.lupta, .pauza, .revenire].contains(ecran), let r = scena?.regie, robot == nil, r.lupta.runda == nil { p.monedeLupta = r.lupta.monede }; let d = depozit; coada.async { d.salveaza(p) } }
    private func reglaje() { boxa.reglaje(efecte: progres.sunet, muzica: progres.muzica); vibrator.pornit = progres.vibratii }
    private func regie(_ f: Regie.Fel, nivel n: Int? = nil, din: Bool = false, ultimata u: String? = nil, cu q: Echipare? = nil) -> Regie {
        var e = q ?? progres.gataDeLupta; if let u { e.ultimata = u }; let k = n ?? min(progres.urmator, niveluri); return regie(Lupta(nivel: k, echipare: e, reluat: progres.stele(la: k) > 0), f, din)
    }
    private func regie(_ l: Lupta, _ f: Regie.Fel, _ din: Bool = false) -> Regie { let a = arta!, r = Regie(a.tabel(l.echipare.nava) ?? a.tabel(a.pastrata) ?? a.tabel, l, f, dinVitrina: din); r.efecteReduse = progres.efecteReduse; r.lumiAduse = a.lumiAduse; return r }
    /// Face `f` când imaginea `id` este încărcată; o cerere nouă o înlocuiește pe cea dinainte, deci derularea rapidă nu încarcă tot.
    private func cere(_ id: String, _ f: @escaping @MainActor () -> Void) {
        cerere?.cancel(); guard let a = arta else { return }; if a.tabel(id) != nil { f(); return }
        cerere = Task { [weak self] in try? await Task.sleep(for: .milliseconds(110)); if Task.isCancelled { return }; try? await a.incarca(id); if Task.isCancelled || self?.inchis != false { return }; f() }
    }
    var niveluri: Int { Catalog.comun.niveluri.count }

    // MARK: drumul prin meniuri
    /// Trecerea dintre ecrane; butoanele noului ecran răspund din prima clipă.
    func mergi(_ e: Ecran) {
        guard e != ecran else { return }; let era = ecran; sfat = nil; confirma = false; withAnimation(Stil.trecere) { ecran = e }   // întâi ecranul: o imagine deja încărcată se arată pe loc
        switch e {
        case .acasa: ales = [.trofee, .incheiere, .clasament].contains(era) ? 1 : era == .hangar ? 2 : era == .niveluri ? 3 : era == .realizari ? 4 : era == .setari ? 5 : 0; robot = nil; medalii = []; medalie = nil; cerere?.cancel(); nou = progres.noutate(); scena?.regie?.zonaFixa = nil; if scena?.regie?.fel != .vitrina || scena?.inTrecere == true || era == .rezultat { scena?.schimba(regie(.vitrina)) }
        case .niveluri: ales = min(progres.urmator, niveluri) - 1; scena?.regie?.zonaFixa = ales / 25
        case .hangar:
            if era == .acasa || era == .rezultat || era == .incheiere { if let o = nou, let s = (0..<3).first(where: { obiecte($0).contains(o) }) { sectiune = s; ales = obiecte(s).firstIndex(of: o)! } else { sectiune = 0; ales = echipat(0) }; progres.aVazut(); nou = nil; salveaza() } else { ales = obiectul.flatMap { obiecte(sectiune).firstIndex(of: $0) } ?? 0 }
            proaspat = false; arataObiectul()
        case .obiect: ales = 0; demonstratie()
        case .trepte: ales = 0
        case .trofee: trofeu = min(progres.trofee, trofee.count - 1); robot = nil; arataTrofeul()
        case .incheiere: ales = 0
        case .setari: ales = 0
        case .realizari: ales = celMaiAproape
        default: break
        }
    }
    func alege(_ i: Int, din n: Int) { let v = max(0, min(n - 1, i)); guard v != ales else { return }; vibrator.clic(); boxa.canta("clic", 0.25); scena?.regie?.inclina(v > ales ? 1 : -1); withAnimation(Stil.alegere) { ales = v }; if ecran == .niveluri { scena?.regie?.zonaFixa = v / 25 }; if ecran == .hangar { obiectul = obiecte(sectiune)[v]; proaspat = false; arataObiectul() } }
    func apasa() { vibrator.clic(); boxa.canta("clic", 0.5) }
    func steaua(_ k: Int) { boxa.canta("moneda", 0.6, ton: Float(k * 4)); vibrator.bate(.moneda) }
    private var cate: Int { switch ecran { case .acasa: 6; case .realizari: Catalog.comun.realizari.count; case .niveluri: niveluri; case .hangar: obiecte(sectiune).count; case .setari: Setari.randuri; case .pauza, .alegere: 3; case .trepte: 5; case .rezultat, .incheiere: 2; default: 0 } }
    private func demonstratie() {
        guard let o = obiectul else { return }; let r = regie(.demonstratie, nivel: 2, cu: proba(o)); robot = Robot(.bun, seed: 4); demoDe = 0
        // câteva secunde de luptă trecute dinainte, ca ecranul să se deschidă în plină acțiune
        for _ in 0..<150 { if let a = robot?.pas(r.lupta) { r.muta(a.dx) }; r.cadru(Lupta.dt) }; r.proba { $0.ultimata.incarcare = 0.9; $0.ultimata.folosiri = max(1, $0.ultimata.folosiri) }; scena?.schimba(r)
    }

    // MARK: Hangarul
    private(set) var obiectul: Obiect?
    func obiecte(_ s: Int) -> [Obiect] {
        let c = Catalog.comun; return switch s { case 0: c.nave.map { .nava($0.id) }; case 1: c.arme.map { .arma($0.id) }; case 2: c.ultimate.filter(\.gata).map { .ultimata($0.id) }; default: c.vopsele.map { .vopsea($0.id) } + c.cozi.map { .coada($0.id) } + c.extra.map { .extra($0.id) } }
    }
    func esteEchipat(_ o: Obiect) -> Bool { let e = progres.gataDeLupta; return switch o { case .nava(let s): e.nava == s; case .arma(let s): e.arma == s; case .ultimata(let s): e.ultimata == s; case .vopsea(let s): e.vopsea == s; case .coada(let s): e.coada == s; case .extra(let s): e.extra.contains(s) } }
    private func echipat(_ s: Int) -> Int { obiecte(s).firstIndex(where: esteEchipat) ?? 0 }
    /// Echipamentul jucătorului, cu obiectul privit pus în locul celui purtat.
    private func proba(_ o: Obiect) -> Echipare {
        var e = progres.gataDeLupta
        switch o {
        case .nava(let s): let d = progres.nave[s] ?? Detinuta(); e.nava = s; e.damage = d[.damage]; e.atac = d[.atac]; e.viata = d[.viata]; e.magnet = d[.magnet]
        case .arma(let s): e.arma = s; e.armaTreapta = progres.arme[s] ?? 0
        case .ultimata(let s): e.ultimata = s; e.ultimataTreapta = progres.ultimate[s] ?? 0
        case .vopsea(let s): e.vopsea = s
        case .coada(let s): e.coada = s
        case .extra(let s): if Self.sparge(o) { e.extra.removeAll { Self.sparge(.extra($0)) } }; if !e.extra.contains(s) { e.extra.append(s) }
        }
        return e
    }
    func sectiunea(_ s: Int) { guard ecran == .hangar, s != sectiune else { return }; apasa(); withAnimation(Stil.alegere) { sectiune = s; ales = echipat(s) }; proaspat = false; obiectul = obiecte(s)[ales]; arataObiectul() }
    /// Felurile de a sparge inamicii se văd numai într-o luptă.
    static func sparge(_ o: Obiect) -> Bool { if case .extra(let s) = o { Catalog.comun.extra.contains { $0.id == s && $0.fel == 0 } } else { false } }
    /// Obiectul privit se arată în luptă, nu pe platou.
    var tras: Bool { sectiune == 1 || sectiune == 2 || (sectiune == 3 && obiectul.map(Self.sparge) == true) }
    /// Navele și vopselele stau pe platou; armele, ultimatele și exploziile se văd în acțiune.
    private func arataObiectul() {
        obiectul = obiecte(sectiune)[ales]; guard let o = obiectul else { return }
        if tras { cerere?.cancel(); demonstratie(); return }
        robot = nil; let e = proba(o); cere(e.nava) { [weak self] in guard let s = self, s.ecran == .hangar, s.obiectul == o else { return }; let r = s.regie(.hangar, nivel: 1, cu: e); r.aprins = s.progres.are(o); s.scena?.schimba(r) }
    }
    func deschideObiectul() {
        guard ecran == .hangar, let o = obiectul else { return }; apasa()
        if sectiune == 3 { if progres.are(o) { echipeaza() } else { cumpara() }; return }; if proaspat { echipeaza(); return }
        cere(proba(o).nava) { [weak self] in guard let s = self, s.ecran == .hangar, s.obiectul == o else { return }; s.mergi(.obiect) }
    }
    func echipeaza() { guard let o = obiectul, progres.echipeaza(o) else { return }; arta?.pastrata = progres.gataDeLupta.nava; proaspat = false; salveaza(); vibrator.bate(.moneda); boxa.canta("bonus", 0.6) }
    /// Prima atingere întreabă, a doua cumpără. Plata și obiectul se scriu împreună.
    func cumpara() {
        guard let o = obiectul else { return }; guard progres.piedica(o) == nil else { boxa.canta("nu", 0.6); return }; guard confirma else { withAnimation(Stil.alegere) { confirma = true }; return }
        confirma = false; guard progres.cumpara(o) else { return }; premiaza(); salveaza(); robot = nil; let r: Regie
        if case .nava = o { r = regie(.hangar, nivel: 1, cu: proba(o)) } else { var e = progres.gataDeLupta; if sectiune == 3 { e = proba(o) }; r = regie(.hangar, nivel: 1, cu: e) }
        if let k = obiecte(sectiune).firstIndex(of: o) { ales = k }; r.cumparata(); semnale(r); scena?.schimba(r); withAnimation(Stil.trecere) { ecran = .hangar; proaspat = true }
    }
    func anuleaza() { withAnimation(Stil.alegere) { confirma = false } }
    var idNava: String { if case .nava(let s)? = obiectul { s } else { progres.gataDeLupta.nava } }
    /// O treaptă în plus pentru nava, arma sau ultimata privită.
    func treapta(_ r: Economie.Ramura?) {
        guard let o = obiectul else { return }; let da = r.map { progres.imbunatateste(idNava, $0) } ?? progres.imbunatateste(o)
        if da { premiaza(); salveaza(); vibrator.bate(.moneda); boxa.canta("cumpara", 0.55, ton: 5); if ecran == .obiect { demonstratie() } } else { boxa.canta("nu", 0.6) }
    }
    /// Dă realizările atinse chiar acum. Cristalele se scriu împreună cu ce le-a adus.
    private func premiaza() {
        let noi = progres.realizeaza(); guard let k = noi.last else { return }; medalii = noi; guard [.hangar, .obiect, .trepte].contains(ecran) else { return }
        withAnimation(Stil.trecere) { medalie = k }; Task { [weak self] in try? await Task.sleep(for: .seconds(2.4)); if let s = self, s.medalie?.id == k.id { withAnimation(Stil.trecere) { s.medalie = nil } } }
    }
    /// Realizarea neprimită la care lipsește cel mai puțin.
    private var celMaiAproape: Int {
        var bun = 0, cat = -1.0; for (i, r) in Catalog.comun.realizari.enumerated() where !progres.realizari.contains(r.id) { let f = Double(progres.masurat(r.masura)) / Double(r.tinta); if f > cat { cat = f; bun = i } }; return bun
    }
    func vinde() { guard confirma else { withAnimation(Stil.alegere) { confirma = true }; return }; confirma = false; if progres.vindeTrepte(idNava) > 0 { salveaza(); boxa.canta("moneda", 0.9); vibrator.bate(.moneda) } }

    // MARK: Endless
    var trofee: [Trofeu] { Catalog.comun.trofee.filter(\.gata) }
    var endlessDeschis: Bool { Endless.deschis(progres) }
    private func arataTrofeul() {
        let t = trofee[trofeu]; cere("trofeu_" + t.id) { [weak self] in guard let s = self, s.ecran == .trofee, let q = s.arta?.tabel("trofeu_" + t.id) else { return }; let r = Regie(q, Lupta(nivel: 1, echipare: s.progres.gataDeLupta), .trofeu); r.aprins = s.trofeu < s.progres.trofee; r.efecteReduse = s.progres.efecteReduse; s.scena?.schimba(r) }
    }
    func priveste(_ k: Int) { guard trofee.indices.contains(k), k != trofeu else { return }; vibrator.clic(); boxa.canta("clic", 0.3); withAnimation(Stil.alegere) { trofeu = k }; arataTrofeul() }
    func numara(_ s: Scop) { guard s != progres.scop else { return }; apasa(); withAnimation(Stil.alegere) { progres.scop = s }; salveaza() }
    /// Continuă runda întreruptă sau începe una nouă.
    func pornesteRunda(zilnica: Bool = false, noua: Bool = false) {
        apasa(); let azi = Endless.azi(); var r = Runda(samanta: UInt64.random(in: 1 ... .max), echipare: progres.gataDeLupta, nivel: progres.urmator, scop: progres.scop); r.echipare.ajutor = false
        if zilnica { r = Endless.zilnica(azi); r.nivel = max(1, progres.urmator) } else if !noua, let v = progres.runda { r = v }
        cere(r.echipare.nava) { [weak self] in
            guard let s = self, let sc = s.scena, [.trofee, .incheiere, .clasament].contains(s.ecran) else { return }
            let q = s.regie(Lupta(runda: r), .lupta); s.robot = s.demo == "endless" ? Robot(.bun, seed: 5) : nil; s.coroana.uita(); s.castigate = []; s.nivel = 0; s.anunt = nil; s.sfat = nil; s.potrivesteTinta(q); sc.schimba(q); s.progres.runda = q.lupta.runda; s.salveaza(); withAnimation(Stil.trecere) { s.ecran = .lupta }; if q.lupta.faza == .alegere { s.oferta = q.lupta.oferta; s.ales = 0; s.ecran = .alegere }
        }
    }
    private func potrivesteTinta(_ r: Regie) {
        guard let q = r.lupta.runda, q.zi == nil, let t = progres.trofeulUrmator() else { r.tintaScor = nil; return }; let v = q.scop.prag(t), i = progres.trofee; r.tintaScor = (i > 0 ? min(v - 1, q.scop.prag(Catalog.comun.trofee[i - 1])) : 0, v)
    }
    private func runda(_ r: Regie, _ d: Double) {
        guard let q = r.lupta.runda else { return }; if anunt != nil { anuntDe -= d; if anuntDe <= 0 { withAnimation(Stil.trecere) { anunt = nil } } }
        if q.zi == nil, let t = r.tintaScor, r.lupta.masurat >= t.la {
            // premiul este scris pe disc înainte de a fi arătat
            let noi = progres.trofee(la: r.lupta.masurat, q.scop); castigate += noi; salveaza(); potrivesteTinta(r); if let k = noi.last { r.sarbatoreste(progres.trofee - 1); semnale(r); spune(k.nume + " trophy!", demo == "premiu" ? 20 : 1.6) }
        }
        for e in r.stiri { switch e {
        case .valEndless(let n): progres.runda = r.lupta.runda; salveaza(); spune(n % 5 == 0 ? "Boss wave" : "Wave \(n)", 1.1)
        case .valCurat: if anunt == nil { spune("Clean wave", 0.8) }
        case .alegere: oferta = r.lupta.oferta; progres.runda = r.lupta.runda; salveaza(); ales = 0; anunt = nil; if robot != nil { r.alege(0) } else { withAnimation(Stil.trecere) { ecran = .alegere } }
        case .putere(let p): spune(p.nume, 1.1)
        default: break } }
        r.stiri.removeAll(keepingCapacity: true)
    }
    private func spune(_ s: String, _ t: Double) { anuntDe = t; withAnimation(Stil.trecere) { anunt = s } }
    private(set) var oferta: [Putere] = []
    func alegePuterea(_ i: Int) { guard ecran == .alegere, let r = scena?.regie, r.lupta.oferta.indices.contains(i) else { return }; apasa(); coroana.uita(); r.alege(i); semnale(r); withAnimation(Stil.trecere) { ecran = .lupta } }
    private func gataRunda() {
        guard let l = scena?.regie?.lupta, let q = l.runda, ecran == .lupta || ecran == .pauza else { return }; let d = l.distruse, t = l.timpRunda; sfarsit = Final(valoare: l.masurat, val: l.valNumar, monede: l.monede, scop: q.scop, zilnica: q.zi != nil, trofee: castigate)
        record = progres.incheie(q, monede: l.monede, val: l.valNumar, distruse: d, timp: t, zi: Endless.azi()); robot = nil; anunt = nil; medalii = []; premiaza(); nou = progres.noutate(); salveaza(); mergi(.incheiere)
    }

    // MARK: lupta
    func joaca(_ n: Int, ajutor: Bool = false) {
        guard progres.deschis(n), let s = scena else { return }; apasa(); nivel = n; robot = nil; let dinVitrina = s.regie?.fel == .vitrina && !s.inTrecere, r: Regie; if ajutor { var e = progres.gataDeLupta; e.ajutor = true; r = regie(.lupta, nivel: n, din: dinVitrina, cu: e) } else { r = regie(.lupta, nivel: n, din: dinVitrina) }; coroana.uita(); mutat = 0; sfatDe = 0
        if dinVitrina || (s.regie?.lupta.faza == .victorie && !s.inTrecere) { r.dela = s.regie?.fundal; s.regie = r } else { s.schimba(r) }
        sfat = nil; anunt = nil; withAnimation(Stil.trecere) { ecran = .lupta }
    }
    func pauza() { guard ecran == .lupta || ecran == .revenire, let r = scena?.regie, r.lupta.faza == .lupta || r.lupta.faza == .intrare else { return }; r.stai = true; ales = 0; salveaza(); withAnimation(Stil.trecere) { ecran = .pauza } }
    func continua() { apasa(); coroana.uita(); secunde = 2; cronometru = 2; withAnimation(Stil.trecere) { ecran = .revenire } }
    /// Ieșirea din luptă păstrează monedele adunate.
    /// O rundă Endless părăsită rămâne la începutul valului și poate fi continuată.
    func renunta(_ dupa: () -> Void) { if let r = scena?.regie, r.lupta.runda != nil { ecran = .trofee; dupa(); return }; if let r = scena?.regie { progres.monede += r.lupta.monede; progres.monedeLupta = 0 }; let n = nivel; ecran = .acasa; salveaza(); nivel = n; dupa() }
    func deLaCapat() { if eRunda { apasa(); gataRunda() } else { renunta { joaca(nivel) } } }
    var eRunda: Bool { scena?.regie?.lupta.runda != nil }
    /// După trei înfrângeri la rând, jocul oferă ajutor; poate fi ignorat.
    var ajutor: Bool { !rezultat.victorie && progres.esecuri >= 3 }
    func iesi() { apasa(); renunta { ecran = .pauza; mergi(.acasa) } }

    /// Atingerea ecranului, din prima clipă în care degetul îl apasă.
    func atinge(_ p: CGPoint) {
        guard let r = scena?.regie else { return }
        switch ecran {
        case .lupta:
            if r.lupta.faza == .victorie || r.lupta.faza == .infrangere { if r.lupta.faza == .infrangere || !r.lupta.prada.contains(where: \.viu) { if r.lupta.runda != nil { gataRunda() } else { gata() } }; return }
            if p.x < 50, p.y < 48 { vibrator.clic(); pauza() } else if robot == nil { r.atinge(); semnale(r); if sfat == .ultimata, r.lupta.ultimata.activa { arata(.bine) } }
        case .revenire: secunde = 0; cronometru = 0
        default: break
        }
    }
    private func gata() {
        guard let r = scena?.regie, ecran == .lupta else { return }; monedeInainte = progres.monede; rezultat = r.lupta.rezultat; let cristale = progres.cristale; record = progres.adauga(rezultat, nivel: nivel); cristaleNoi = progres.cristale - cristale; rezultat.monede = progres.monede - monedeInainte; if rezultat.victorie { progres.lectieFacuta = true }
        ales = 0; sfat = nil; medalii = []; premiaza(); nou = progres.noutate(); salveaza(); if rezultat.victorie { vibrator.bate(.ultimata) }; withAnimation(Stil.trecere) { ecran = .rezultat }
    }

    // MARK: coroana
    /// Chemată direct din legătura coroanei: nava se mută înainte de cadrul următor, fără să treacă prin starea SwiftUI.
    func coroana(_ v: Double) {
        let t = ProcessInfo.processInfo.systemUptime, vechi = valoare; valoare = v; if ecran == .coroana { legat = v }
        switch ecran {
        case .lupta where robot == nil, .revenire: let d = coroana.citire(v, progres.comenzi); scena?.regie?.muta(d); mutat += abs(d); if evenimentLa == 0, d != 0 { evenimentLa = t }
        case .exercitiu: exerseaza(v, t)
        case .coroana: let d = coroana.citire(v, progres.comenzi); scena?.regie?.muta(d); if evenimentLa == 0, d != 0 { evenimentLa = t }
        case .trofee:
            var d = v - vechi; if abs(d) > Coroana.capat { d = 0 }; rotit += d / Coroana.unitatiPeTura * progres.comenzi.semn; scena?.regie?.rotire = rotit
            // un clic fin la fiecare sfert de rotire, ca o masă adevărată
            if abs(rotit * 8 - treapta) >= 1 { treapta = (rotit * 8).rounded(); vibrator.clic() }
        case .clasament, .proba, .lupta, .incarca, .primit, .diagnostic, .raport, .eroare: break
        default:
            var d = v - vechi; if d > Coroana.capat { d -= 2 * Coroana.capat } else if d < -Coroana.capat { d += 2 * Coroana.capat }
            if t - citit > 0.4 { treapta = 0 }; citit = t; treapta += d / Coroana.unitatiPeTura * ([.acasa, .niveluri, .hangar].contains(ecran) ? progres.comenzi.semn : 1)
            let pas = [.setari, .trepte, .realizari].contains(ecran) ? 0.09 : ecran == .niveluri ? max(0.03, 0.10 - abs(d) * 0.05) : 0.13; if abs(treapta) >= pas { let k = Int(treapta / pas); treapta -= Double(k) * pas; alege(ales + k, din: cate) }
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
    /// Pagina bossului se citește în timpul valurilor, cu mult înainte să intre.
    private func aduLumea(_ r: Regie) {
        guard let a = arta else { return }; let k = r.lumeCeruta; r.lumiAduse = a.lumiAduse; if [.vitrina, .lupta].contains(r.fel) { boxa.lume(r.lumeCeruta) }; guard !a.lumiAduse.contains(k), lumeAdusa != k else { return }
        lumeAdusa = k; Task { [weak self] in try? await a.incarcaLume(k); self?.lumeAdusa = nil }
    }
    private func aduSeful(_ r: Regie) {
        guard let f = r.sefCerut, r.sef?.nume != f, let a = arta else { return }; if let p = a.sef(f) { r.sef = p; return }
        guard sefAdus != f else { return }; sefAdus = f; Task { [weak self] in try? await a.incarcaSef(f); self?.sefAdus = nil }
    }
    private func inainte(_ d: Double) {
        ceas += d; guard let s = scena, let r = s.regie else { return }; aduLumea(r); aduSeful(r)
        if scenariu != nil { return }
        switch ecran {
        case .revenire: cronometru -= d; let k = max(0, Int(cronometru.rounded(.up))); if k != secunde, k > 0 { withAnimation(Stil.alegere) { secunde = k }; vibrator.clic() }; if cronometru <= 0 { r.stai = false; withAnimation(Stil.trecere) { ecran = .lupta } }
        case .hangar, .obiect:
            let ult = if case .ultimata? = obiectul { true } else { false }; demoDe += d; if let a = robot?.pas(r.lupta), r.fel == .demonstratie { r.muta(a.dx) }; if r.fel == .demonstratie {
                r.proba { $0.nava.invulnerabil = 1; $0.nava.viata = $0.nava.viataMax; if $0.ultimata.folosiri == 0, $0.ult.folosiri != nil, !$0.ultimata.activa { $0.ultimata.folosiri = 1; $0.ultimata.incarcare = 0 } else if !$0.ultimata.activa { $0.ultimata.incarcare = min(1, $0.ultimata.incarcare + d / 3) }; if !ult { $0.ultimata.incarcare = 0 } }
                if ult, r.lupta.ultimataGata, r.lupta.inamici.contains(where: { $0.expus && $0.p.y > 120 }) { r.atinge() }; if r.lupta.faza == .victorie, !s.inTrecere { demonstratie() }
            }
        case .lupta, .proba: if robot != nil { if let a = robot?.pas(r.lupta) { r.muta(a.dx); if a.atinge || (ecran == .proba && r.lupta.ultimataGata) { r.atinge() } }
            if ecran == .proba { r.proba { $0.nava.invulnerabil = 1; $0.nava.viata = $0.nava.viataMax; if let b = $0.boss { $0.boss?.viata = max(b.viata, b.viataMax * 0.3) }; if $0.ultimata.folosiri == 0 { $0.ultimata.folosiri = 3 } } } }
        default: break
        }
    }
    private func dupa() {
        guard let s = scena, let r = s.regie else { return }; let d = 1.0 / 60; if r.fel == .demonstratie { r.semnale.removeAll(keepingCapacity: true) } else { semnale(r) }
        boxa.amesteca(d, intensitate: r.intensitate, lupta: r.fel == .lupta && ecran != .rezultat && ecran != .incheiere, sef: r.lupta.bossPrezent, stins: ecran == .pauza || ecran == .revenire)
        if evenimentLa > 0 { let t = (ProcessInfo.processInfo.systemUptime - evenimentLa) * 1000; evenimentLa = 0; if ecran == .coroana { masurate.append(t); if masurate.count % 6 == 0 { let u = masurate.suffix(300); intarziere = String(format: "average %.1f ms\nmax %.1f ms\n%d readings", u.reduce(0, +) / Double(u.count), u.max()!, masurate.count) } } }
        guard scenariu == nil else { return }
        if ecran == .lupta { if r.plecat { if demo == "auto" { if !s.inTrecere { automat() } } else if r.lupta.runda != nil { gataRunda() } else { gata() } } else if r.lupta.runda != nil { runda(r, d) } else { lectie(r, d) } }
        if ecran == .proba { teste -= d; if r.lupta.timp > 44 || r.plecat { nouProba() }; if teste <= 0 { gataProba() } }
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
    /// Cele mai grele lupte cu boss, câte una din fiecare fel de peisaj, după numărul de desene măsurat cu `stelar-tool varf`.
    private static let celeMaiGrele = [290, 350, 460, 90]
    /// Luptele acelea, jucate singure pe rând: ultimele valuri și bossul, cu nava care nu poate fi distrusă și ultimata folosită mereu.
    func incepeProba(_ s: Double) { teste = s; aCata = 0; robot = Robot(.mediu, seed: 9); scena?.masurare(fixa: true); nouProba(); withAnimation(Stil.trecere) { ecran = .proba } }
    private func nouProba() {
        nivel = Self.celeMaiGrele[aCata % Self.celeMaiGrele.count]; var e = progres.gataDeLupta, v = Catalog.comun.nivel(nivel); e.ultimata = aCata / Self.celeMaiGrele.count % 2 == aCata % 2 ? "nova" : "singularitate"; aCata += 1
        v.valuri = Array(v.valuri.suffix(3)); scena?.schimba(regie(Lupta(nivel: nivel, echipare: e, cat: Catalog.comun.cu(niveluri: [v])), .lupta))
    }
    @ObservationIgnored private var aCata = 0
    var ramase: Int { Int(teste) }
    func gataProba() {
        guard let p = scena?.masura.proba else { return }; let t = ProcessInfo.processInfo, c = ["nominal", "fair", "serious", "critical"][min(3, t.thermalState.rawValue)]
        raport = String(format: "%@\n%.1f FPS average\n%.2f%% frames over 20 ms\np95 %d ms · p99 %d ms\nlongest %.0f ms\nCPU %.1f / %.1f ms\n%d sprites · %d groups\nmemory %.0f MB\nthermal %@%@", p.trecut ? "PASS" : "FAIL", p.fps, p.lente, p.la(0.95), p.la(0.99), p.lung * 1000, p.cadre > 0 ? p.cpu / Double(p.cadre) * 1000 : 0, p.cpuMax * 1000, p.desene, p.grupuri, memorie(), c, t.isLowPowerModeEnabled ? "\nLow Power Mode on" : "")
        scena?.masurare(fixa: false); robot = nil; scena?.schimba(regie(.vitrina)); withAnimation(Stil.trecere) { ecran = .raport }
    }
    func masoaraCoroana() { apasa(); masurate = []; coroana.uita(); intarziere = "Turn the crown"; scena?.schimba(regie(.exercitiu, nivel: 1)); withAnimation(Stil.trecere) { ecran = .coroana } }
    func inchideMasuratoarea() { apasa(); scena?.schimba(regie(.vitrina)); mergi(.diagnostic) }

    // MARK: scene pentru capturi și teste automate
    private func incepeDemo(_ d: String) {
        switch d {
        case "prima": exercitiu()
        case "niveluri": mergi(.acasa); mergi(.niveluri)
        case "hangar": mergi(.acasa); nou = nil; mergi(.hangar)
        case "hangar2": mergi(.acasa); nou = nil; mergi(.hangar); alege(2, din: 12)
        case "arme": mergi(.acasa); nou = nil; mergi(.hangar); sectiunea(1)
        case "aspect": mergi(.acasa); nou = nil; mergi(.hangar); sectiunea(3); alege(1, din: 14)
        case "obiect": mergi(.acasa); nou = nil; mergi(.hangar); alege(1, din: 12); Task { try? await Task.sleep(for: .seconds(2)); deschideObiectul() }
        case "cumpara": mergi(.acasa); nou = nil; mergi(.hangar); alege(1, din: 12); Task { try? await Task.sleep(for: .seconds(2)); deschideObiectul(); try? await Task.sleep(for: .seconds(1)); cumpara(); cumpara() }
        case "trepte": mergi(.acasa); nou = nil; mergi(.hangar); deschideObiectul(); mergi(.trepte)
        case "trofee": mergi(.acasa); mergi(.trofee)
        case "clasament": mergi(.acasa); mergi(.trofee); mergi(.clasament)
        case "endless": mergi(.acasa); mergi(.trofee); pornesteRunda(noua: true)
        case "alegere": mergi(.acasa); mergi(.trofee); var q = Runda(samanta: 8, echipare: progres.gataDeLupta, nivel: 6); q.val = 4; q.alege = true; q.timp = 96; q.distruse = 140; progres.runda = q; pornesteRunda()
        // „premiu”: trofeul de bronz vine după câteva secunde; „recitit”: pornește cu ce a rămas scris pe disc de scena dinainte
        case "premiu": mergi(.acasa); mergi(.trofee); var q = Runda(samanta: 8, echipare: progres.gataDeLupta, nivel: 6); q.timp = Double(trofee[0].timp) - 3; progres.runda = q; pornesteRunda()
        case "recitit": progres = depozit.incarca(); mergi(.acasa); mergi(.trofee)
        case "sfarsit": mergi(.acasa); mergi(.trofee); sfarsit = Final(valoare: 214, val: 12, monede: 380, scop: .timp, trofee: [trofee[0]]); record = true; mergi(.incheiere)
        case "ajutor": nivel = 4; progres.esecuri = 3; rezultat = Rezultat(monede: 38, scor: 1620, timp: 31, distruse: 22); mergi(.rezultat)
        case "setari": mergi(.acasa); mergi(.setari)
        case "realizari": progres.distruse = 640; progres.neatinse = 1; progres.serieMax = 71; progres.zileJucate = 3; progres.realizeaza(); mergi(.acasa); mergi(.realizari)
        case "medalie": mergi(.acasa); nivel = 3; rezultat = Rezultat(victorie: true, stele: 3, monede: 164, scor: 2980, timp: 39, faraLovitura: true, distruse: 28, serie: 28); progres.adauga(rezultat, nivel: 3); premiaza(); mergi(.rezultat)
        case "final": let a = arta!; Task { try? await a.incarcaLume(4); mergi(.acasa); nivel = niveluri; let q = Scenariu("sef:\(niveluri):nova:bun:1:faza3/scanteia/4", arta!.tabel)
            for k in 0..<7200 where !q.r.plecat { q.r.proba { $0.nava.invulnerabil = 1; if let b = $0.boss, b.pas == .lupta { $0.boss?.viata = min(b.viata, b.viataMax * 0.02) } }; q.cadru(k) }; q.r.semnale.removeAll(keepingCapacity: true); scena?.regie = q.r
            progres.stele = (0..<niveluri).map { $0 % 4 == 0 ? 2 : 3 }; rezultat = Rezultat(victorie: true, stele: 3, monede: 8240, scor: 91_350, timp: 74, faraLovitura: true, distruse: 12, serie: 12); progres.realizeaza(); mergi(.rezultat) }
        case "diagnostic": mergi(.acasa); mergi(.diagnostic)
        case "coroana": masoaraCoroana()
        case "proba": incepeProba(20)
        case "auto": nivel = 0; automat()
        case "haos": mergi(.acasa); Task { await haos() }
        case "victorie", "infrangere": nivel = 3; monedeInainte = 1240; // finalul adevărat al unei lupte: nava a plecat, respectiv a fost distrusă
            let q = Scenariu(d == "victorie" ? "joc:3:nova:bun:3" : "infrangere:2", arta!.tabel); for k in 0..<5400 where !q.r.plecat { q.cadru(k) }; q.r.semnale.removeAll(keepingCapacity: true); scena?.regie = q.r
            rezultat = Rezultat(victorie: d == "victorie", stele: d == "victorie" ? 3 : 0, monede: d == "victorie" ? 186 : 41, scor: 3420, timp: 41.2, faraLovitura: d == "victorie", distruse: 31, serie: 31); record = d == "victorie"; progres.adauga(rezultat, nivel: 3); mergi(.rezultat)
        case "pauza": mergi(.acasa); joaca(1); Task { try? await Task.sleep(for: .seconds(1.5)); pauza() }
        case "lupta": mergi(.acasa); joaca(2)
        default:
            // „cadru:joc:5:nova:bun:3@41,5”: scena se joacă repede până la secunda cerută și rămâne pe acel cadru
            guard d.hasPrefix("cadru:") else { mergi(.acasa); return }; let p = d.dropFirst(6).split(separator: "@"), q = Scenariu(String(p[0]), arta!.tabel), n = Int((Double(p.count > 1 ? String(p[1]) : "3") ?? 3) * 60); for k in 0..<n { q.cadru(k) }; scenariu = q; ecran = .lupta; scena?.arata(q.r)
        }
    }
    /// Un jucător de probă, cu destul progres ca fiecare ecran să aibă ce arăta.
    private func pregatesteDemo(_ d: String) {
        guard !["acasa", "niveluri", "lupta", "pauza", "victorie", "infrangere", "auto", "coroana", "proba", "final", "medalie", "recitit"].contains(d), !d.hasPrefix("cadru:") else { return }
        progres.stele = [3, 2, 3, 3, 2]; progres.monede = 5200; progres.cristale = 12; progres.trofee = d == "trofee" ? 1 : 0; progres.recordTimp = 168; progres.recordDistruse = 214; progres.nave["scanteia"] = Detinuta(trepte: [6, 4, 2, 1]); if d == "trofee" { progres.cozi = ["jar"] }
        for (v, w) in [(168, 9), (131, 7), (96, 6), (74, 5)] { progres.rundeTimp.append(RundaGata(v, val: w, zi: 20261230 - w, nava: "scanteia")) }
    }
    /// Sare câte 37 de niveluri, ca în 30 de minute să treacă prin toate lumile și prin mulți boși, cu trepte potrivite nivelului.
    private func automat() {
        nivel = (nivel + 36) % niveluri + 1; robot = Robot(.bun, seed: UInt64(ceas) + 3); var e = progres.gataDeLupta; let k = min(20, nivel / 16); e.damage = k; e.atac = k; e.viata = k; e.ultimata = nivel % 2 == 0 ? "nova" : "singularitate"; let r = regie(.lupta, nivel: nivel, cu: e); scena?.schimba(r); ecran = .lupta; sfat = nil
    }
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
            case .acasa: switch f { case 5: joaca(1 + z.below(4)); case 6: mergi(.trofee); case 7: mergi(.niveluri); case 8: mergi(.hangar); default: let u = z.unit(); if u < 0.5 { mergi(.setari) } else if u < 0.8 { mergi(.realizari) } else { exercitiu() } }
            case .niveluri: if f < 7 { alege(z.below(niveluri), din: niveluri) } else if f == 7 { joaca(ales + 1) } else { mergi(.acasa) }
            case .hangar: if f < 6 { let n = obiecte(sectiune).count; alege(z.below(n), din: n) } else if f == 6 { sectiunea(z.below(4)) } else if f == 7 { deschideObiectul() } else { mergi(.acasa); if f == 9 { mergi(.hangar) } }
            case .obiect: switch f { case 5: progres.monede += 40_000; cumpara(); cumpara(); case 6: echipeaza(); case 7: if case .nava(let s)? = obiectul, progres.nave[s] != nil { mergi(.trepte) } else { treapta(nil) }; default: mergi(.hangar) }
            case .trepte: if f < 8 { treapta(Economie.Ramura.allCases[z.below(4)]) } else if f == 8 { vinde(); vinde() } else { mergi(.obiect) }
            case .trofee: switch f { case 5: priveste(z.below(trofee.count)); case 6: numara(z.unit() < 0.5 ? .timp : .distruse); case 7: pornesteRunda(zilnica: z.unit() < 0.3, noua: z.unit() < 0.5); case 8: mergi(.clasament); default: mergi(.acasa) }
            case .alegere: alegePuterea(z.below(3))
            case .incheiere: if f < 8 { pornesteRunda(noua: true) } else { mergi(.acasa) }
            case .realizari: if f < 9 { alege(z.below(24), din: 24) } else { mergi(.acasa) }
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
