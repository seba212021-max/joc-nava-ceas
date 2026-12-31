import Foundation

/// Tot ce rămâne între sesiuni. Orice câmp lipsă primește valoarea implicită, deci salvările vechi se citesc mereu.
public struct Progres: Codable, Equatable, Sendable {
    public static let versiuneCurenta = 2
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
    /// Hangarul: navele cu treptele lor, armele și ultimatele cu treapta fiecăreia, vopsele și cozi de lumină.
    public var nave = ["scanteia": Detinuta()], arme = ["impuls": 0], ultimate = ["nova": 0], vopsele: [String] = [], cozi: [String] = [], extra: [String] = [], cristale = 0
    /// Ce a fost deja anunțat ca nou în Hangar.
    public var vazute: [String] = []
    /// Înfrângeri la rând; după trei, jocul oferă ajutor.
    public var esecuri = 0
    /// Endless: câte trofee sunt luate, recordurile și cele mai bune zece runde la timp și la distrugeri, ce a ales jucătorul să numere, runda întreruptă, provocarea zilei.
    public var trofee = 0, recordTimp = 0, recordDistruse = 0, rundeTimp: [RundaGata] = [], rundeDistruse: [RundaGata] = [], scop = Scop.timp, runda: Runda?, zi = 0, scorZi = 0
    public var partide = 0, victorii = 0, distruse = 0, timpJucat = 0.0
    /// Realizările primite; victoriile fără lovitură, cea mai lungă serie și zilele cu provocarea zilei, din care se măsoară.
    public var realizari: [String] = [], neatinse = 0, serieMax = 0, zileJucate = 0
    public init() {}
    enum Chei: String, CodingKey, CaseIterable { case versiune, monede, monedeLupta, stele, scoruri, echipare, comenzi, sunet, muzica, vibratii, efecteReduse, coroanaStiuta, lectieFacuta, nave, arme, ultimate, vopsele, cozi, extra, cristale, vazute, esecuri, trofee, recordTimp, recordDistruse, rundeTimp, rundeDistruse, scop, runda, zi, scorZi, partide, victorii, distruse, timpJucat, realizari, neatinse, serieMax, zileJucate }
    public init(from d: Decoder) throws {
        let c = try d.container(keyedBy: Chei.self), z = Progres()
        func ia<T: Decodable>(_ k: Chei, _ v: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? v }
        versiune = ia(.versiune, 0); monede = max(0, ia(.monede, z.monede)); monedeLupta = max(0, ia(.monedeLupta, 0)); stele = ia(.stele, z.stele).map { min(3, max(0, $0)) }; scoruri = ia(.scoruri, z.scoruri); echipare = ia(.echipare, z.echipare); comenzi = ia(.comenzi, z.comenzi)
        sunet = ia(.sunet, true); muzica = ia(.muzica, true); vibratii = ia(.vibratii, true); efecteReduse = ia(.efecteReduse, false); coroanaStiuta = ia(.coroanaStiuta, false); lectieFacuta = ia(.lectieFacuta, false)
        nave = ia(.nave, z.nave).filter { k, _ in Catalog.comun.nave.contains { $0.id == k } }.mapValues(\.curata); if nave["scanteia"] == nil { nave["scanteia"] = Detinuta() }
        arme = ia(.arme, z.arme).filter { k, _ in Arma(rawValue: k) != nil }.mapValues { min(Economie.trepteArma, max(0, $0)) }; if arme["impuls"] == nil { arme["impuls"] = 0 }
        ultimate = ia(.ultimate, z.ultimate).filter { k, _ in Ult(rawValue: k) != nil }.mapValues { min(Economie.trepteUltimata, max(0, $0)) }; if ultimate["nova"] == nil { ultimate["nova"] = 0 }
        vopsele = ia(.vopsele, []); cozi = ia(.cozi, []); extra = ia(.extra, []).filter { k in Catalog.comun.extra.contains { $0.id == k } }; echipare.extra = echipare.extra.filter(extra.contains); cristale = max(0, ia(.cristale, 0)); vazute = ia(.vazute, []); esecuri = ia(.esecuri, 0); trofee = min(Catalog.comun.trofee.count, max(0, ia(.trofee, 0))); recordTimp = ia(.recordTimp, 0); recordDistruse = ia(.recordDistruse, 0); rundeTimp = ia(.rundeTimp, []); rundeDistruse = ia(.rundeDistruse, []); scop = ia(.scop, .timp); runda = ia(.runda, nil); zi = ia(.zi, 0); scorZi = ia(.scorZi, 0)
        partide = ia(.partide, 0); victorii = ia(.victorii, 0); distruse = ia(.distruse, 0); timpJucat = ia(.timpJucat, 0); realizari = ia(.realizari, []); neatinse = max(0, ia(.neatinse, 0)); serieMax = max(0, ia(.serieMax, 0)); zileJucate = max(0, ia(.zileJucate, 0)); versiune = Self.versiuneCurenta
    }
    public func encode(to e: Encoder) throws {
        var c = e.container(keyedBy: Chei.self)
        try c.encode(versiune, forKey: .versiune); try c.encode(monede, forKey: .monede); try c.encode(monedeLupta, forKey: .monedeLupta); try c.encode(stele, forKey: .stele); try c.encode(scoruri, forKey: .scoruri); try c.encode(echipare, forKey: .echipare); try c.encode(comenzi, forKey: .comenzi); try c.encode(sunet, forKey: .sunet); try c.encode(muzica, forKey: .muzica); try c.encode(vibratii, forKey: .vibratii)
        try c.encode(efecteReduse, forKey: .efecteReduse); try c.encode(coroanaStiuta, forKey: .coroanaStiuta); try c.encode(lectieFacuta, forKey: .lectieFacuta); try c.encode(nave, forKey: .nave); try c.encode(arme, forKey: .arme); try c.encode(ultimate, forKey: .ultimate); try c.encode(vopsele, forKey: .vopsele); try c.encode(cozi, forKey: .cozi); try c.encode(extra, forKey: .extra); try c.encode(cristale, forKey: .cristale); try c.encode(vazute, forKey: .vazute); try c.encode(esecuri, forKey: .esecuri); try c.encode(trofee, forKey: .trofee); try c.encode(recordTimp, forKey: .recordTimp); try c.encode(recordDistruse, forKey: .recordDistruse); try c.encode(rundeTimp, forKey: .rundeTimp); try c.encode(rundeDistruse, forKey: .rundeDistruse); try c.encode(scop, forKey: .scop); try c.encodeIfPresent(runda, forKey: .runda); try c.encode(zi, forKey: .zi); try c.encode(scorZi, forKey: .scorZi); try c.encode(partide, forKey: .partide); try c.encode(victorii, forKey: .victorii); try c.encode(distruse, forKey: .distruse); try c.encode(timpJucat, forKey: .timpJucat)
        try c.encode(realizari, forKey: .realizari); try c.encode(neatinse, forKey: .neatinse); try c.encode(serieMax, forKey: .serieMax); try c.encode(zileJucate, forKey: .zileJucate)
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
        monedeLupta = 0; monede += max(0, r.monede); partide += 1; distruse += r.distruse; timpJucat += r.timp; serieMax = max(serieMax, r.serie); guard r.victorie, n >= 1 else { esecuri += 1; return false }; esecuri = 0
        victorii += 1; if r.faraLovitura { neatinse += 1 }; while stele.count < n { stele.append(0) }; while scoruri.count < n { scoruri.append(0) }
        // boșii majori dau câte un cristal pentru fiecare stea nouă: de la 1 la 3
        if (n - 1) % 25 == 24 { cristale += max(0, r.stele - stele[n - 1]) }
        if stele[n - 1] > 0, r.stele > stele[n - 1] { monede += Int((Double(r.stele - stele[n - 1]) * Economie.stea * Economie.recompensa(nivel: n)).rounded()) }; stele[n - 1] = max(stele[n - 1], r.stele); let record = r.scor > scoruri[n - 1]; scoruri[n - 1] = max(scoruri[n - 1], r.scor); return record
    }
}

extension Progres {
    public func record(_ s: Scop) -> Int { s == .timp ? recordTimp : recordDistruse }
    /// Trofeele atinse se dau pe loc, în timpul rundei. Întoarce ce trofee sunt noi.
    @discardableResult public mutating func trofee(la v: Int, _ s: Scop, _ c: Catalog = .comun) -> [Trofeu] {
        var noi: [Trofeu] = []
        while trofee < c.trofee.count, c.trofee[trofee].gata, v >= s.prag(c.trofee[trofee]) {
            let t = c.trofee[trofee]; trofee += 1; cristale += t.cristale; noi.append(t)
            for q in c.nave where q.trofeu == t.id { primeste(.nava(q.id)) }; for q in c.arme where q.trofeu == t.id { primeste(.arma(q.id)) }; for q in c.extra where q.trofeu == t.id { primeste(.extra(q.id)) }
            for q in c.vopsele where q.trofeu == t.id { primeste(.vopsea(q.id)) }; for q in c.cozi where q.trofeu == t.id { primeste(.coada(q.id)) }; for q in c.ultimate where q.trofeu == t.id { primeste(.ultimata(q.id)) }
        }
        return noi
    }
    public func trofeulUrmator(_ c: Catalog = .comun) -> Trofeu? { trofee < c.trofee.count && c.trofee[trofee].gata ? c.trofee[trofee] : nil }
    /// Încheie o rundă Endless. Întoarce `true` la record. Provocarea zilei are recordul ei și nu dă trofee.
    @discardableResult public mutating func incheie(_ r: Runda, monede m: Int, val: Int, distruse d: Int, timp: Double, zi azi: Int) -> Bool {
        let v = r.scop == .timp ? Int(timp) : d; runda = nil; monedeLupta = 0; monede += max(0, m); partide += 1; distruse += d; timpJucat += timp
        if let z = r.zi { if zi != z { zileJucate += 1 }; let bun = zi != z || v > scorZi; if bun { zi = z; scorZi = v }; return bun }
        trofee(la: v, r.scop); var L = r.scop == .timp ? rundeTimp : rundeDistruse; L.append(RundaGata(v, val: val, zi: azi, nava: r.echipare.nava)); L.sort { $0.valoare > $1.valoare }; if L.count > 10 { L.removeLast(L.count - 10) }
        let bun = v > record(r.scop); if r.scop == .timp { rundeTimp = L; recordTimp = max(recordTimp, v) } else { rundeDistruse = L; recordDistruse = max(recordDistruse, v) }; return bun
    }
}

extension Progres {
    /// Cât s-a adunat până acum pentru o realizare.
    public func masurat(_ m: Realizare.Masura) -> Int {
        switch m {
        case .niveluri: stele.reduce(0) { $0 + ($1 > 0 ? 1 : 0) }
        case .majori: stele.indices.reduce(0) { $0 + ($1 % 25 == 24 && stele[$1] > 0 ? 1 : 0) }
        case .perfecte: stele.reduce(0) { $0 + ($1 == 3 ? 1 : 0) }
        case .neatinse: neatinse
        case .serie: serieMax
        case .distruse: distruse
        case .nave: nave.count
        case .arme: arme.count
        case .ultimate: ultimate.count
        case .trepte: nave.values.reduce(0) { max($0, $1.trepte.reduce(0, +)) }
        case .zile: zileJucate
        }
    }
    /// Dă realizările atinse, cu cristalele lor. Fiecare se dă o singură dată; întoarce ce este nou.
    @discardableResult public mutating func realizeaza(_ c: Catalog = .comun) -> [Realizare] {
        let noi = c.realizari.filter { !realizari.contains($0.id) && masurat($0.masura) >= $0.tinta }; for r in noi { realizari.append(r.id); cristale += r.cristale }; return noi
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
