import Foundation

/// Ce are jucătorul dintr-o navă: treptele fiecărei ramuri și câte dintre ele au venit gratuit, moștenite.
public struct Detinuta: Codable, Equatable, Sendable {
    public var trepte = [0, 0, 0, 0], gratis = [0, 0, 0, 0]
    public init(trepte: [Int] = [0, 0, 0, 0], gratis: [Int] = [0, 0, 0, 0]) { self.trepte = trepte; self.gratis = gratis }
    public subscript(_ r: Economie.Ramura) -> Int { trepte[Economie.Ramura.allCases.firstIndex(of: r)!] }
    /// O salvare stricată nu poate da trepte în plus.
    var curata: Detinuta { func c(_ v: [Int]) -> [Int] { (0..<4).map { $0 < v.count ? min(Economie.trepte, max(0, v[$0])) : 0 } }; let t = c(trepte); return Detinuta(trepte: t, gratis: zip(c(gratis), t).map { min($0, $1) }) }
}
/// Un obiect din Hangar.
public enum Obiect: Hashable, Sendable {
    case nava(String), arma(String), ultimata(String), vopsea(String), coada(String), extra(String)
    public var id: String { switch self { case .nava(let s), .arma(let s), .ultimata(let s), .vopsea(let s), .coada(let s), .extra(let s): s } }
}
/// De ce nu se poate cumpăra acum.
public enum Piedica: Equatable, Sendable { case detinut, lipsesc(Int), cristale(Int), nivel(Int), trofeu(String), maxim, blocat }

/// Magazinul: fiecare operație se face întreagă sau deloc, pe o copie a progresului. Aplicația salvează rezultatul dintr-o singură scriere.
extension Progres {
    public func are(_ o: Obiect) -> Bool { switch o { case .nava(let s): nave[s] != nil; case .arma(let s): arme[s] != nil; case .ultimata(let s): ultimate[s] != nil; case .vopsea(let s): s == "originala" || vopsele.contains(s); case .coada(let s): s == "originala" || cozi.contains(s); case .extra(let s): extra.contains(s) } }
    /// Preț, nivelul care îl deschide sau trofeul care îl aduce.
    public static func pret(_ o: Obiect, _ c: Catalog = .comun) -> (monede: Int, cristale: Int, nivel: Int?, trofeu: String?) {
        switch o {
        case .nava(let s): let q = c.nava(s); return (q.pret, 0, q.nivel, q.trofeu)
        case .arma(let s): let q = c.arma(s); return (q.pret, 0, nil, q.trofeu)
        case .ultimata(let s): let q = c.ultimata(s); return (q.pret, 0, q.nivel, q.trofeu)
        case .vopsea(let s): let q = c.stil(s, coada: false); return (0, q.cristale, nil, q.trofeu)
        case .coada(let s): let q = c.stil(s, coada: true); return (0, q.cristale, nil, q.trofeu)
        case .extra(let s): let q = c.extra.first { $0.id == s }; return (0, q?.cristale ?? 0, nil, q?.trofeu)
        }
    }
    /// `nil`: se poate cumpăra.
    public func piedica(_ o: Obiect, _ c: Catalog = .comun) -> Piedica? {
        if are(o) { return .detinut }; let p = Self.pret(o, c); if let t = p.trofeu { return .trofeu(t) }; if let n = p.nivel { return .nivel(n) }
        if p.cristale > cristale { return .cristale(p.cristale - cristale) }; return p.monede > monede ? .lipsesc(p.monede - monede) : nil
    }
    @discardableResult public mutating func cumpara(_ o: Obiect, _ c: Catalog = .comun) -> Bool {
        guard piedica(o, c) == nil else { return false }; let p = Self.pret(o, c); monede -= p.monede; cristale -= p.cristale; primeste(o); return true
    }
    /// Pune obiectul în posesie, fără plată: după cumpărare, un nivel sau un trofeu.
    public mutating func primeste(_ o: Obiect) {
        guard !are(o) else { return }
        switch o {
        case .nava(let s): let g = (0..<4).map { r in Economie.mostenire(nave.values.map { $0.trepte[r] }.max() ?? 0) }; nave[s] = Detinuta(trepte: g, gratis: g)
        case .arma(let s): arme[s] = 0
        case .ultimata(let s): ultimate[s] = 0
        case .vopsea(let s): vopsele.append(s)
        case .coada(let s): cozi.append(s)
        case .extra(let s): extra.append(s); porneste(s)   // o răsplată se vede imediat; din Hangar se poate opri
        }
    }
    @discardableResult public mutating func echipeaza(_ o: Obiect) -> Bool {
        guard are(o) else { return false }
        switch o { case .nava(let s): echipare.nava = s; case .arma(let s): echipare.arma = s; case .ultimata(let s): echipare.ultimata = s; case .vopsea(let s): echipare.vopsea = s; case .coada(let s): echipare.coada = s; case .extra(let s): if let i = echipare.extra.firstIndex(of: s) { echipare.extra.remove(at: i) } else { porneste(s) } }; return true
    }
    /// Pornește o răsplată. Felurile de a sparge inamicii se exclud: cel nou îl înlocuiește pe cel vechi.
    private mutating func porneste(_ s: String, _ c: Catalog = .comun) { let sparg = c.extra.filter { $0.fel == 0 }.map(\.id); if sparg.contains(s) { echipare.extra.removeAll(where: sparg.contains) }; echipare.extra.append(s) }

    // MARK: îmbunătățiri
    /// Costul treptei următoare; `nil` la maximum.
    public func costTreapta(_ nava: String, _ r: Economie.Ramura, _ c: Catalog = .comun) -> Int? { guard let d = nave[nava], d[r] < Economie.trepte else { return nil }; return Economie.costNava(c.nave.firstIndex { $0.id == nava } ?? 0, treapta: d[r] + 1) }
    @discardableResult public mutating func imbunatateste(_ nava: String, _ r: Economie.Ramura, _ c: Catalog = .comun) -> Bool {
        guard let p = costTreapta(nava, r, c), p <= monede else { return false }; monede -= p; nave[nava]!.trepte[Economie.Ramura.allCases.firstIndex(of: r)!] += 1; return true
    }
    /// Arma și ultimata au câte o singură ramură.
    public func costTreapta(_ o: Obiect) -> Int? {
        switch o { case .arma(let s): arme[s].flatMap { $0 < Economie.trepteArma ? Economie.costArma($0 + 1) : nil }; case .ultimata(let s): ultimate[s].flatMap { $0 < Economie.trepteUltimata ? Economie.costUltimata($0 + 1) : nil }; default: nil }
    }
    @discardableResult public mutating func imbunatateste(_ o: Obiect) -> Bool {
        guard let p = costTreapta(o), p <= monede else { return false }; monede -= p; switch o { case .arma(let s): arme[s]! += 1; case .ultimata(let s): ultimate[s]! += 1; default: break }; return true
    }
    /// Cât se primește înapoi pe treptele plătite ale unei nave: 80%.
    public func valoareTrepte(_ nava: String, _ c: Catalog = .comun) -> Int {
        guard let d = nave[nava] else { return 0 }; let t = c.nave.firstIndex { $0.id == nava } ?? 0; var s = 0; for r in 0..<4 where d.trepte[r] > d.gratis[r] { for k in d.gratis[r]..<d.trepte[r] { s += Economie.costNava(t, treapta: k + 1) } }; return Int(Double(s) * Economie.vanzare)
    }
    @discardableResult public mutating func vindeTrepte(_ nava: String, _ c: Catalog = .comun) -> Int { let v = valoareTrepte(nava, c); guard v > 0 else { return 0 }; monede += v; nave[nava]!.trepte = nave[nava]!.gratis; return v }

    /// Echipamentul întreg, cu treptele lui, gata de luptă.
    public var gataDeLupta: Echipare {
        var e = echipare; if nave[e.nava] == nil { e.nava = "scanteia" }; if arme[e.arma] == nil { e.arma = "impuls" }; if ultimate[e.ultimata] == nil { e.ultimata = "nova" }
        let d = nave[e.nava] ?? Detinuta(); e.damage = d[.damage]; e.atac = d[.atac]; e.viata = d[.viata]; e.magnet = d[.magnet]; e.armaTreapta = arme[e.arma] ?? 0; e.ultimataTreapta = ultimate[e.ultimata] ?? 0; return e
    }
    /// Primul obiect nou pe care și-l permite și pentru care nu a fost încă anunțat: semnul discret de după luptă.
    public func noutate(_ c: Catalog = .comun) -> Obiect? {
        let toate = c.nave.map { Obiect.nava($0.id) } + c.arme.map { Obiect.arma($0.id) } + c.ultimate.map { Obiect.ultimata($0.id) }; return toate.first { piedica($0, c) == nil && !vazute.contains($0.id) }
    }
    /// Ce a fost arătat în Hangar nu se mai anunță.
    public mutating func aVazut(_ c: Catalog = .comun) { while let o = noutate(c) { vazute.append(o.id) } }
}
