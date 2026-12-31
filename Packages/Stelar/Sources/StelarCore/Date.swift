import Foundation

public struct TipInamic: Codable, Sendable {
    public let id, nume: String, viata, raza, scor, greutate: Double
    /// Tiparul de foc: `nimic`, `tinta`, `trei`, `prisma` (se desface în trei), `arunca`, `unduit`, `spor`. `pauza` = secunde între salve, `viteza` = puncte pe secundă.
    public let foc: String, pauza, viteza: Double
    /// Comportament: `formatie`, `plonjor`, `kamikaze`, `scut`, `mina`, `reparator`, `teleportat`, `divizor`; lumea 2: `oglinda`, `geoda`, `prisma`, `legat`; lumea 3: `cenusa`, `jaratic`, `cazan`, `cuptor`; lumea 4: `meduza`, `balon`, `pandar`, `tipar`; lumea 5: `pereche`, `rasunet`, `palnie`, `secera`. `dela` = nivelul de la care apare.
    public let fel: String
    public let scut: Double, dela: Int
}
public struct Val: Codable, Equatable, Sendable {
    public let tip: String, nr: Int, forma, intrare: String
    /// Secunde după valul dinainte (0 = când acela s-a terminat) și ritmul de intrare.
    public let dupa, ritm: Double
    public let y: Double
    public let plonjeu: Double
    /// Câți inamici mai pot fi pe ecran când pornește valul; fără valoare = niciunul.
    public let pana: Int?
    public init(tip: String, nr: Int, forma: String, intrare: String, dupa: Double = 0, ritm: Double = 0.09, y: Double, plonjeu: Double, pana: Int?) { self.tip = tip; self.nr = nr; self.forma = forma; self.intrare = intrare; self.dupa = dupa; self.ritm = ritm; self.y = y; self.plonjeu = plonjeu; self.pana = pana }
}
/// `viata` și `foc` = de câte ori sunt mai rezistenți și mai iuți la tragere inamicii față de nivelul 1; `prada` = monede în plus (nivelul de respiro de după boss).
public struct Nivel: Codable, Sendable { public let nr: Int, nume: String; public var valuri: [Val]; public let boss: String?; public var viata: Double, foc: Double, timp: Double, prada: Double?
    /// Lumea 2: câte cristale plutesc în luptă, cel mult 3.
    public var cristale: Int?
    /// Lumea 3: la câte secunde vine un val de căldură.
    public var caldura: Double?
    /// Lumea 4: câte bancuri de ceață plutesc în partea de sus, cel mult 3.
    public var nori: Int?
    /// Lumea 5: la câte secunde vine o maree.
    public var maree: Double?
    /// De câte ori mai iuți sunt proiectilele inamice, din lumea 3 încolo; fără valoare = 1.
    public var iute: Double?
    public init(nr: Int, nume: String, valuri: [Val], boss: String?, viata: Double, foc: Double, timp: Double, prada: Double? = nil, cristale: Int? = nil, caldura: Double? = nil, nori: Int? = nil, maree: Double? = nil) { self.maree = maree; self.nori = nori; self.cristale = cristale; self.caldura = caldura; self.nr = nr; self.nume = nume; self.valuri = valuri; self.boss = boss; self.viata = viata; self.foc = foc; self.timp = timp; self.prada = prada }
}
/// O piesă de boss: locul față de corp, jumătățile zonei de lovire, viața și atacul pe care îl duce. `orbita` = raza, unghiul de pornire, viteza.
public struct TipPiesa: Codable, Sendable { public let cadru: String, x, y, w, h, viata: Double, atac: String?, orbita: [Double]?, dy, dyRupt: Double? }
/// `familie` = pagina cu imagini, comună evoluțiilor; `faze` = atacurile fiecărei faze, `leagan` = cât se plimbă în lateral.
public struct TipBoss: Codable, Sendable { public let id, nume, familie: String, major: Bool, viata, raza, leagan: Double, intrare: String, piese: [TipPiesa], faze: [[String]], pauze: [Double], intuneric: Bool?, dy: Double? }
public struct TipNava: Codable, Sendable { public let id, nume, particularitate: String, damage, atac: Double, viata, pret: Int, nivel: Int?, gata: Bool
    /// Culoarea luminilor și cât se retrag țevile la o salvă.
    public let culoare: [Float], recul: Double, trofeu: String?
}
public struct TipArma: Codable, Sendable { public let id, nume, descriere: String, pret: Int, gata: Bool, trofeu: String? }
public struct TipUltimata: Codable, Sendable { public let id, nume, descriere: String, reincarcare: Double?, folosiri: Int?, pret: Int, nivel: Int?, gata: Bool, trofeu: String? }
/// Vopsea sau coadă de lumină: se cumpără cu cristale ori vine cu un trofeu. Nu schimbă puterea.
public struct Stil: Codable, Sendable { public let id, nume: String, cristale: Int, trofeu: String?, culoare: [Float], fel: Int }
/// O realizare: ce se măsoară, cât trebuie și câte cristale aduce. `simbol` = semnul din SF Symbols.
public struct Realizare: Codable, Sendable { public let id, nume, descriere, simbol: String, cristale: Int, masura: Masura, tinta: Int
    /// `perfecte` = niveluri cu 3 stele, `neatinse` = victorii fără lovitură, `trepte` = cele mai multe trepte puse pe o singură navă, `zile` = zile cu provocarea zilei jucată.
    public enum Masura: String, Codable, Sendable, CaseIterable { case niveluri, majori, perfecte, neatinse, serie, distruse, nave, arme, ultimate, trepte, zile }
}
public struct Trofeu: Codable, Sendable { public let id, nume: String, timp, distruse: Int, recompensa: String, cristale: Int, gata: Bool }

/// Toate datele jocului, citite o singură dată din JSON.
public struct Catalog: Sendable {
    public let inamici: [TipInamic], niveluri: [Nivel], bosi: [TipBoss], nave: [TipNava], arme: [TipArma], ultimate: [TipUltimata], trofee: [Trofeu], vopsele: [Stil], cozi: [Stil]
    /// Răsplăți care se pornesc și se opresc: felul în care se sparg inamicii, drona de companie, tema Hangarului.
    public let extra: [Stil]
    public let realizari: [Realizare]
    public static let comun = Catalog()
    /// Același catalog, cu alte niveluri; pentru calibrare.
    public func cu(niveluri n: [Nivel]) -> Catalog { Catalog(self, n) }
    private init(_ c: Catalog, _ n: [Nivel]) { inamici = c.inamici; niveluri = n; bosi = c.bosi; nave = c.nave; arme = c.arme; ultimate = c.ultimate; trofee = c.trofee; vopsele = c.vopsele; cozi = c.cozi; extra = c.extra; realizari = c.realizari }
    init() {
        func load<T: Decodable>(_ n: String) -> T {
            guard let u = Bundle.module.url(forResource: n, withExtension: "json", subdirectory: "date"), let d = try? Data(contentsOf: u) else { fatalError("Lipsește \(n).json") }
            do { return try JSONDecoder().decode(T.self, from: d) } catch { fatalError("\(n).json: \(error)") }
        }
        inamici = load("inamici"); niveluri = load("lumea1") + (load("lumea2") as [Nivel]) + (load("lumea3") as [Nivel]) + (load("lumea4") as [Nivel]) + (load("lumea5") as [Nivel]); bosi = load("bosi"); nave = load("nave"); arme = load("arme"); ultimate = load("ultimate"); trofee = load("trofee"); vopsele = load("vopsele"); cozi = load("cozi"); extra = load("extra"); realizari = load("realizari")
    }
    public func tip(_ id: String) -> Int { inamici.firstIndex { $0.id == id } ?? 0 }
    public func nivel(_ n: Int) -> Nivel { niveluri.first { $0.nr == n } ?? niveluri[0] }
    public func ultimata(_ id: String) -> TipUltimata { ultimate.first { $0.id == id } ?? ultimate[0] }
    public func arma(_ id: String) -> TipArma { arme.first { $0.id == id } ?? arme[0] }
    public func stil(_ id: String, coada: Bool) -> Stil { let L = coada ? cozi : vopsele; return L.first { $0.id == id } ?? L[0] }
    public func nava(_ id: String) -> TipNava { nave.first { $0.id == id } ?? nave[0] }
}
