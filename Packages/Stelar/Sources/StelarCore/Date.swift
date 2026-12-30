import Foundation

public struct TipInamic: Codable, Sendable {
    public let id, nume: String, viata, raza, scor, greutate: Double
    /// Tiparul de foc: `nimic`, `tinta`, `trei`. `pauza` = secunde între salve, `viteza` = puncte pe secundă.
    public let foc: String, pauza, viteza: Double
    /// Comportament: `formatie`, `plonjor`, `kamikaze`, `scut`.
    public let fel: String
    public let scut: Double
}
public struct Val: Codable, Sendable {
    public let tip: String, nr: Int, forma, intrare: String
    /// Secunde după valul dinainte (0 = când acela s-a terminat) și ritmul de intrare.
    public let dupa, ritm: Double
    public let y: Double
    public let plonjeu: Double
    /// Câți inamici mai pot fi pe ecran când pornește valul; fără valoare = niciunul.
    public let pana: Int?
}
public struct Nivel: Codable, Sendable { public let nr: Int, nume: String, valuri: [Val], boss: String?, viata: Double, foc: Double, timp: Double }
public struct TipBoss: Codable, Sendable { public let id, nume: String, viata, brat: Double, faze: [[String]], pauze: [Double] }
public struct TipNava: Codable, Sendable { public let id, nume, particularitate: String, damage, atac: Double, viata, pret: Int, nivel: Int?, gata: Bool
    /// Culoarea luminilor și cât se retrag țevile la o salvă.
    public let culoare: [Float], recul: Double
}
public struct TipArma: Codable, Sendable { public let id, nume, descriere: String, pret: Int, gata: Bool }
public struct TipUltimata: Codable, Sendable { public let id, nume, descriere: String, reincarcare: Double?, folosiri: Int?, pret: Int, nivel: Int?, gata: Bool, trofeu: String? }
/// Vopsea sau coadă de lumină: se cumpără cu cristale ori vine cu un trofeu. Nu schimbă puterea.
public struct Stil: Codable, Sendable { public let id, nume: String, cristale: Int, trofeu: String?, culoare: [Float], fel: Int }
public struct Trofeu: Codable, Sendable { public let id, nume: String, timp, distruse: Int, recompensa: String, cristale: Int, gata: Bool }

/// Toate datele jocului, citite o singură dată din JSON.
public struct Catalog: Sendable {
    public let inamici: [TipInamic], niveluri: [Nivel], bosi: [TipBoss], nave: [TipNava], arme: [TipArma], ultimate: [TipUltimata], trofee: [Trofeu], vopsele: [Stil], cozi: [Stil]
    public static let comun = Catalog()
    init() {
        func load<T: Decodable>(_ n: String) -> T {
            guard let u = Bundle.module.url(forResource: n, withExtension: "json", subdirectory: "date"), let d = try? Data(contentsOf: u) else { fatalError("Lipsește \(n).json") }
            do { return try JSONDecoder().decode(T.self, from: d) } catch { fatalError("\(n).json: \(error)") }
        }
        inamici = load("inamici"); niveluri = load("lumea1"); bosi = load("bosi"); nave = load("nave"); arme = load("arme"); ultimate = load("ultimate"); trofee = load("trofee"); vopsele = load("vopsele"); cozi = load("cozi")
    }
    public func tip(_ id: String) -> Int { inamici.firstIndex { $0.id == id } ?? 0 }
    public func nivel(_ n: Int) -> Nivel { niveluri.first { $0.nr == n } ?? niveluri[0] }
    public func ultimata(_ id: String) -> TipUltimata { ultimate.first { $0.id == id } ?? ultimate[0] }
    public func arma(_ id: String) -> TipArma { arme.first { $0.id == id } ?? arme[0] }
    public func stil(_ id: String, coada: Bool) -> Stil { let L = coada ? cozi : vopsele; return L.first { $0.id == id } ?? L[0] }
    public func nava(_ id: String) -> TipNava { nave.first { $0.id == id } ?? nave[0] }
}
