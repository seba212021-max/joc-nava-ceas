import Foundation

/// Tot ce rămâne între sesiuni. Orice câmp lipsă primește valoarea implicită, deci salvările vechi se citesc mereu.
public struct Progres: Codable, Equatable, Sendable {
    public static let versiuneCurenta = 1
    public var versiune = Progres.versiuneCurenta
    public var monede = 0
    /// Câștigate în lupta neterminată; se adună la următoarea pornire dacă jocul a fost închis în mijlocul ei.
    public var monedeLupta = 0
    /// Cele mai multe stele și cel mai mare scor pe fiecare nivel.
    public var stele: [Int] = [], scoruri: [Int] = []
    public var echipare = Echipare(), comenzi = Comenzi()
    public var sunet = true, muzica = true, vibratii = true, efecteReduse = false
    /// Exercițiul de coroană și lecția de început au fost făcute.
    public var coroanaStiuta = false, lectieFacuta = false
    public var ultimaUltimata = "nova"
    public var partide = 0, victorii = 0, distruse = 0, timpJucat = 0.0
    public init() {}
    enum Chei: String, CodingKey, CaseIterable { case versiune, monede, monedeLupta, stele, scoruri, echipare, comenzi, sunet, muzica, vibratii, efecteReduse, coroanaStiuta, lectieFacuta, ultimaUltimata, partide, victorii, distruse, timpJucat }
    public init(from d: Decoder) throws {
        let c = try d.container(keyedBy: Chei.self), z = Progres()
        func ia<T: Decodable>(_ k: Chei, _ v: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? v }
        versiune = ia(.versiune, 0); monede = max(0, ia(.monede, z.monede)); monedeLupta = max(0, ia(.monedeLupta, 0)); stele = ia(.stele, z.stele).map { min(3, max(0, $0)) }; scoruri = ia(.scoruri, z.scoruri); echipare = ia(.echipare, z.echipare); comenzi = ia(.comenzi, z.comenzi)
        sunet = ia(.sunet, true); muzica = ia(.muzica, true); vibratii = ia(.vibratii, true); efecteReduse = ia(.efecteReduse, false); coroanaStiuta = ia(.coroanaStiuta, false); lectieFacuta = ia(.lectieFacuta, false); ultimaUltimata = ia(.ultimaUltimata, "nova")
        partide = ia(.partide, 0); victorii = ia(.victorii, 0); distruse = ia(.distruse, 0); timpJucat = ia(.timpJucat, 0); versiune = Self.versiuneCurenta
    }
    public func encode(to e: Encoder) throws {
        var c = e.container(keyedBy: Chei.self)
        try c.encode(versiune, forKey: .versiune); try c.encode(monede, forKey: .monede); try c.encode(monedeLupta, forKey: .monedeLupta); try c.encode(stele, forKey: .stele); try c.encode(scoruri, forKey: .scoruri); try c.encode(echipare, forKey: .echipare); try c.encode(comenzi, forKey: .comenzi); try c.encode(sunet, forKey: .sunet); try c.encode(muzica, forKey: .muzica); try c.encode(vibratii, forKey: .vibratii)
        try c.encode(efecteReduse, forKey: .efecteReduse); try c.encode(coroanaStiuta, forKey: .coroanaStiuta); try c.encode(lectieFacuta, forKey: .lectieFacuta); try c.encode(ultimaUltimata, forKey: .ultimaUltimata); try c.encode(partide, forKey: .partide); try c.encode(victorii, forKey: .victorii); try c.encode(distruse, forKey: .distruse); try c.encode(timpJucat, forKey: .timpJucat)
    }

    public func stele(la n: Int) -> Int { n >= 1 && n <= stele.count ? stele[n - 1] : 0 }
    public func scor(la n: Int) -> Int { n >= 1 && n <= scoruri.count ? scoruri[n - 1] : 0 }
    public var steleTotal: Int { stele.reduce(0, +) }
    /// Primul nivel neterminat.
    public var urmator: Int { (stele.firstIndex(of: 0) ?? stele.count) + 1 }
    public func deschis(_ n: Int) -> Bool { n >= 1 && n <= urmator }
    /// Adună rezultatul unei lupte. Întoarce `true` dacă scorul este un record.
    public mutating func recupereaza() { monede += monedeLupta; monedeLupta = 0 }
    @discardableResult public mutating func adauga(_ r: Rezultat, nivel n: Int) -> Bool {
        monedeLupta = 0; monede += max(0, r.monede); partide += 1; distruse += r.distruse; timpJucat += r.timp; guard r.victorie, n >= 1 else { return false }
        victorii += 1; while stele.count < n { stele.append(0) }; while scoruri.count < n { scoruri.append(0) }
        if stele[n - 1] > 0, r.stele > stele[n - 1] { monede += Int((Double(r.stele - stele[n - 1]) * Economie.stea * Economie.recompensa(nivel: n)).rounded()) }; stele[n - 1] = max(stele[n - 1], r.stele); let record = r.scor > scoruri[n - 1]; scoruri[n - 1] = max(scoruri[n - 1], r.scor); return record
    }
}

/// Trei copii scrise pe rând, fiecare cu număr de ordine și sumă de control: o scriere întreruptă nu poate strica decât copia cea mai veche.
/// `@unchecked`: după citirea de la pornire, aplicația îl folosește doar de pe coada ei de salvare, una după alta.
public final class Depozit: @unchecked Sendable {
    public let dosar: URL; private var numar = 0
    public private(set) var recuperat = false
    public init(_ dosar: URL) { self.dosar = dosar; try? FileManager.default.createDirectory(at: dosar, withIntermediateDirectories: true) }
    public func fisier(_ i: Int) -> URL { dosar.appendingPathComponent("stelar-\(i).sav") }
    static func suma(_ d: Data) -> UInt64 { var h: UInt64 = 0xcbf29ce484222325; for b in d { h = (h ^ UInt64(b)) &* 0x100000001b3 }; return h }
    private func citeste(_ i: Int) -> (Int, Progres)? { (try? Data(contentsOf: fisier(i))).flatMap(Self.desface) }
    private static func desface(_ d: Data) -> (Int, Progres)? {
        guard let nl = d.firstIndex(of: 10), let cap = String(data: d[d.startIndex..<nl], encoding: .utf8)?.split(separator: " "), cap.count == 3, cap[0] == "stelar", let n = Int(cap[1]), let s = UInt64(cap[2], radix: 16) else { return nil }
        let corp = Data(d[(nl + 1)...]); guard suma(corp) == s, let p = try? JSONDecoder().decode(Progres.self, from: corp) else { return nil }; return (n, p)
    }
    public func incarca() -> Progres {
        var bun: (Int, Progres)?, stricate = 0
        for i in 0..<3 { if let c = citeste(i) { if c.0 > (bun?.0 ?? -1) { bun = c } } else if FileManager.default.fileExists(atPath: fisier(i).path) { stricate += 1 } }
        recuperat = stricate > 0 && bun != nil; numar = bun?.0 ?? 0; return bun?.1 ?? Progres()
    }
    /// Datele unei salvări, pentru copia de pe iPhone; `citesteDate` refuză orice nu este întreg.
    public static func date(_ p: Progres) -> Data { let corp = (try? JSONEncoder().encode(p)) ?? Data(); var d = Data("stelar 0 \(String(suma(corp), radix: 16))\n".utf8); d.append(corp); return d }
    public static func citesteDate(_ d: Data) -> Progres? { desface(d)?.1 }
    @discardableResult public func salveaza(_ p: Progres) -> Bool {
        numar += 1; guard let corp = try? JSONEncoder().encode(p) else { return false }; var d = Data("stelar \(numar) \(String(Self.suma(corp), radix: 16))\n".utf8); d.append(corp)
        return (try? d.write(to: fisier(numar % 3), options: .atomic)) != nil
    }
}
