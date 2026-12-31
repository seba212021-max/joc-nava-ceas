import Foundation

/// Cele 27 de puteri din Endless, valabile doar în runda în care au fost alese. Se pot aduna.
public enum Putere: Int, CaseIterable, Codable, Sendable {
    case forta, ritm, aripi, strapunge, cioburi, explozii, critic, energie, amplificare, inima, scutRapid, oglinda, undaScut
    case razant, tezaur, magnet, banet, vascozitate, reflexe, drona, lant, jar, deschidere, vanator, serie, renastere, orbital
    public var nume: String {
        switch self {
        case .forta: "Heavy Rounds"; case .ritm: "Overdrive"; case .aripi: "Wing Guns"; case .strapunge: "Piercer"; case .cioburi: "Shrapnel"; case .explozii: "Chain Blast"; case .critic: "Weak Spot"; case .energie: "Reactor"; case .amplificare: "Amplifier"
        case .inima: "Spare Hull"; case .scutRapid: "Quick Shield"; case .oglinda: "Mirror Shield"; case .undaScut: "Shield Burst"; case .razant: "Daredevil"; case .tezaur: "Thrill Seeker"; case .magnet: "Tractor Beam"; case .banet: "Bounty"
        case .vascozitate: "Thick Space"; case .reflexe: "Last Stand"; case .drona: "Wingman"; case .lant: "Arc Rounds"; case .jar: "Burning Rounds"; case .deschidere: "First Strike"; case .vanator: "Boss Hunter"; case .serie: "Momentum"; case .renastere: "Second Life"; case .orbital: "Orbital Strike"
        }
    }
    /// Cel mult 5 cuvinte: se citesc dintr-o privire.
    public var descriere: String {
        switch self {
        case .forta: "+25% damage"; case .ritm: "+15% fire rate"; case .aripi: "extra shots to the sides"; case .strapunge: "shots hit one more enemy"; case .cioburi: "kills throw 2 shards"; case .explozii: "kills explode"; case .critic: "15% chance: triple damage"; case .energie: "ultimate charges 30% faster"; case .amplificare: "+40% ultimate damage"
        case .inima: "+1 life, full repair"; case .scutRapid: "shield returns 40% sooner"; case .oglinda: "shield fires back"; case .undaScut: "lost shield clears shots"; case .razant: "wider near-miss zone"; case .tezaur: "near misses pay triple"; case .magnet: "coins fly to you"; case .banet: "+30% coins"
        case .vascozitate: "enemy shots 12% slower"; case .reflexe: "last life: time slows"; case .drona: "a drone fights with you"; case .lant: "every 6th hit jumps"; case .jar: "shots set enemies alight"; case .deschidere: "+60% on undamaged enemies"; case .vanator: "+35% damage to bosses"; case .serie: "streak grows faster, to ×4"; case .renastere: "survive one fatal hit"; case .orbital: "a meteor every 7 s"
        }
    }
    /// De câte ori se poate alege.
    public var maxim: Int { switch self { case .forta, .ritm: 6; case .explozii, .critic, .energie, .amplificare, .inima, .banet, .cioburi, .orbital, .vanator: 3; case .scutRapid, .vascozitate, .strapunge, .drona, .aripi: 2; default: 1 } }
    /// Simbolul din SF Symbols.
    public var simbol: String {
        switch self {
        case .forta: "burst.fill"; case .ritm: "forward.fill"; case .aripi: "arrow.up.left.and.arrow.down.right"; case .strapunge: "arrow.up.to.line"; case .cioburi: "sparkle"; case .explozii: "flame.fill"; case .critic: "scope"; case .energie: "bolt.fill"; case .amplificare: "waveform.path"
        case .inima: "heart.fill"; case .scutRapid: "shield.fill"; case .oglinda: "shield.lefthalf.filled"; case .undaScut: "circle.dashed"; case .razant: "wind"; case .tezaur: "star.fill"; case .magnet: "dot.radiowaves.left.and.right"; case .banet: "dollarsign.circle.fill"
        case .vascozitate: "tortoise.fill"; case .reflexe: "hourglass"; case .drona: "airplane"; case .lant: "bolt.horizontal.fill"; case .jar: "flame"; case .deschidere: "1.circle.fill"; case .vanator: "crown.fill"; case .serie: "chart.line.uptrend.xyaxis"; case .renastere: "arrow.counterclockwise"; case .orbital: "sparkles"
        }
    }
}

/// Ce numără pentru trofee, ales de jucător înainte de start.
public enum Scop: String, Codable, CaseIterable, Sendable { case timp, distruse
    public func prag(_ t: Trofeu) -> Int { self == .timp ? t.timp : t.distruse }
}

/// O rundă Endless: tot ce trebuie ca să continue exact de la începutul valului curent.
public struct Runda: Codable, Equatable, Sendable {
    public var samanta: UInt64, sector = 0, val = 0, scor = 0, monede = 0, timp = 0.0, viata = 0, distruse = 0, serie = 0, puteri: [Int: Int] = [:], echipare = Echipare(), nivel = 1, scop = Scop.timp, zi: Int?
    /// Alegerea era pe ecran când s-a închis jocul.
    public var alege = false
    public init(samanta: UInt64, echipare: Echipare, nivel: Int, scop: Scop = .timp, zi: Int? = nil) { self.scop = scop; self.samanta = samanta; self.echipare = echipare; self.nivel = max(1, nivel); self.zi = zi }
    public subscript(_ p: Putere) -> Int { puteri[p.rawValue] ?? 0 }
    /// Numărul valului, de la 1; la fiecare al cincilea vine bossul.
    public var numar: Int { sector * 5 + val + 1 }
}
public struct RundaGata: Codable, Equatable, Sendable { public var valoare = 0, val = 0, zi = 0, nava = "scanteia"
    public init(_ v: Int, val: Int, zi: Int, nava: String) { valoare = v; self.val = val; self.zi = zi; self.nava = nava } }

public enum Endless {
    /// Se deschide după nivelul 10 sau după ultimul nivel existent, dacă sunt mai puține.
    public static func deschis(_ p: Progres, _ c: Catalog = .comun) -> Bool { p.urmator > min(10, c.niveluri.count) }
    /// Cât plătește un val, față de nivelul din Carieră; după 10 minute de rundă scade mereu.
    public static func plata(nivel n: Int, timp: Double) -> Double { let l = (n - 1) % 5 == 4 ? n - 1 : n; return Economie.recompensa(nivel: max(1, l)) * 0.17 * (timp <= 600 ? 1 : exp(-(timp - 600) / 240)) }

    /// Cinci valuri și un boss, mereu aceleași pentru aceeași sămânță și același sector. Greul vine din combinații, viața inamicilor crește puțin.
    /// Inamicii și boșii sunt cei pe care jucătorul i-a întâlnit deja în Carieră până la nivelul `nivel`.
    public static func sector(_ k: Int, samanta: UInt64, putere: Double, nivel: Int = 1, cat: Catalog = .comun) -> (Nivel, [Int]) {
        var z = Zar(samanta &* 6364136223846793005 &+ UInt64(k) &* 1442695040888963407 &+ 17), V: [Val] = [], grup: [Int] = []; let g = Double(k)
        let forme = ["arc", "v", "unda", "cerc", "doua", "linie"], intrari = ["sus", "stanga", "dreapta"], noi = cat.inamici.filter { $0.dela > 4 && $0.dela <= nivel }.map(\.id), tipuri = k == 0 ? ["roi", "tunar"] : k == 1 ? ["roi", "tunar", "kamikaze"] : ["roi", "tunar", "kamikaze", "scutier"] + noi.prefix(k - 1)
        var ultima = ""
        for v in 0..<5 {
            // fiecare val: un corp principal de roi și una până la trei grupuri care îl completează
            let n = min(4, 1 + (k + v) / 2 + (z.unit() < 0.4 ? 1 : 0)); var tip = "roi"
            for q in 0..<n {
                if q > 0 { repeat { tip = tipuri[z.below(tipuri.count)] } while tip == ultima && tipuri.count > 2 }; ultima = tip
                let baza = tip == "roi" ? 10 + min(12, k * 2 + v) : tip == "tunar" ? 3 + min(4, (k + v) / 2) : tip == "kamikaze" ? 3 + min(6, (k + v) / 2) : 2 + min(tip == "reparator" ? 1 : 4, k / 2), nr = max(2, baza + z.below(3) - 1)
                V.append(Val(tip: tip, nr: nr, forma: tip == "scutier" ? "linie" : forme[z.below(forme.count)], intrare: intrari[z.below(3)], dupa: 0, ritm: 0.09, y: [186.0, 190, 194, 202, 206][z.below(5)], plonjeu: max(0.9, 2.1 - 0.12 * g - 0.05 * Double(v)), pana: q == 0 ? min(10, k + v) : min(16, 7 + k))); grup.append(v)
            }
        }
        // o navă puternică întâlnește inamici ceva mai rezistenți, dar rămâne în avantaj
        let viata = (0.60 + 0.20 * g + 0.034 * g * g + 0.07 * pow(max(0, g - 4), 2)) * pow(max(1, putere), 0.90)
        return (Nivel(nr: 1000 + k, nume: "Endless", valuri: V, boss: sef(k, samanta: samanta, nivel: nivel, cat: cat), viata: viata, foc: 1.1, timp: 90, cristale: zona(k, nivel: nivel) / 4 == 1 ? 1 + (k + Int(samanta % 7)) % 3 : nil, caldura: zona(k, nivel: nivel) / 4 == 2 ? 17 - min(6, 0.6 * g) : nil, nori: zona(k, nivel: nivel) / 4 == 3 ? 1 + (k + Int(samanta % 5)) % 3 : nil, maree: zona(k, nivel: nivel) / 4 == 4 ? 12 - min(4, 0.4 * g) : nil), grup)
    }
    /// Bossul sectorului: întâi forme simple, apoi evoluțiile lor; la fiecare al cincilea sector unul mare, dacă a fost întâlnit. Niciodată același de două ori la rând.
    /// Zona prin care trece sectorul: două sectoare în fiecare dintre cele deschise în Carieră.
    public static func zona(_ k: Int, nivel: Int, din toate: Int = 20) -> Int { (k / 2) % max(1, min(toate, (nivel - 1) / 25 + 1)) }
    static func sef(_ k: Int, samanta: UInt64, nivel: Int, cat: Catalog) -> String {
        let L = cat.niveluri.filter { $0.nr <= max(10, nivel) }.compactMap(\.boss).compactMap { id in cat.bosi.first { $0.id == id } }, mari = L.filter(\.major), mici = L.filter { !$0.major }
        if k % 5 == 4, !mari.isEmpty { return mari[(k / 5 + Int(samanta % 97)) % mari.count].id }
        // familiile vin pe rând, pornind dintr-un loc ales de sămânță; evoluția crește cu sectorul
        let familii = mici.reduce(into: [String]()) { if !$0.contains($1.familie) { $0.append($1.familie) } }, f = familii[(k + Int(samanta % 89)) % familii.count], forme = mici.filter { $0.familie == f }
        return forme[familii.count > 1 ? min(forme.count - 1, k / 2) : k % forme.count].id
    }
    /// Trei puteri diferite, dintre cele care mai pot fi alese; aceleași la reluarea rundei.
    public static func oferta(_ r: Runda) -> [Putere] {
        var z = Zar(r.samanta &+ UInt64(r.sector) &* 977 &+ 5), L = Putere.allCases.filter { r[$0] < $0.maxim && !($0 == .drona && r.echipare.nava == "roiul") }, o: [Putere] = []; while o.count < 3, !L.isEmpty { o.append(L.remove(at: z.below(L.count))) }; return o
    }
    /// Provocarea zilei: aceeași pentru toți, cu echipament împrumutat.
    public static func zilnica(_ zi: Int, _ c: Catalog = .comun) -> Runda {
        var z = Zar(UInt64(zi) &* 2654435761 &+ 3); let u = c.ultimate.filter { $0.trofeu == nil }, n = c.nave.filter { $0.trofeu == nil }, w = c.arme.filter { $0.trofeu == nil }; var e = Echipare(nava: n[z.below(n.count)].id, arma: w[z.below(w.count)].id, ultimata: u[z.below(u.count)].id); e.damage = 5; e.atac = 5; e.viata = 5; var r = Runda(samanta: UInt64(zi), echipare: e, nivel: 1, scop: zi % 2 == 0 ? .timp : .distruse, zi: zi)
        r.puteri[Putere.allCases[z.below(Putere.allCases.count)].rawValue] = 1; return r
    }
    /// Ziua locală, ca număr: 20261230.
    public static func azi(_ d: Date = Date(), _ c: Calendar = .current) -> Int { let q = c.dateComponents([.year, .month, .day], from: d); return q.year! * 10000 + q.month! * 100 + q.day! }
}

extension Lupta {
    func are(_ p: Putere) -> Int { runda?[p] ?? 0 }
    var puterePeCorp: Double { nava.damage * nava.putereArma * 0.115 / nava.pauzaFoc }
    /// Începe sau continuă o rundă.
    public init(runda r: Runda, cat: Catalog = .comun) {
        self.init(nivel: 1, echipare: r.echipare, cat: cat, seed: r.samanta &+ UInt64(r.numar) &* 31); runda = r; pregatesteRunda(); putereInitiala = puterePeCorp; aplicaPuteri(); if r.viata > 0 { nava.viata = min(nava.viataMax, r.viata) }
        scor = r.scor; monede = r.monede; distruse = r.distruse; timpDinainte = r.timp; serie = r.serie; pornesteSector(); valUrmator = grupuri.firstIndex(of: r.val) ?? (r.alege ? nivel.valuri.count : 0); valDeAcum = r.val
        if r.alege { runda!.alege = false; treci(.alegere); oferta = Endless.oferta(r) }
    }
    private mutating func pregatesteRunda() { nava.scutReface = 0 }
    mutating func pornesteSector() {
        guard let r = runda else { return }; let (n, g) = Endless.sector(r.sector, samanta: r.samanta, putere: putereInitiala, nivel: r.nivel, cat: cat); nivel = n; grupuri = g; valUrmator = 0; valDeAcum = 0; curat = true; boss = nil; punCristale(); punNori(); nivelSchimbat()
    }
    /// Timpul întreg al rundei, cu tot cu sesiunile dinainte.
    public var timpRunda: Double { timpDinainte + timp }
    /// Ce numără runda: secunde rezistate sau inamici distruși.
    public var masurat: Int { runda?.scop == .distruse ? distruse : Int(timpRunda) }
    /// Cât de grea a devenit runda. Crește fără oprire, cu sectoarele și cu timpul: nici cine stă pe loc în fața unui boss nu scapă de ea.
    /// După vreo 17 minute urcă mult mai repede: runda nu are sfârșit, dar devine aproape imposibilă.
    public var greu: Double { guard let r = runda else { return 0 }; let u = max(Double(r.sector), timpRunda / 72); return u + 0.035 * u * u + 0.35 * pow(max(0, u - 14), 2) }
    /// Valul în curs, de la 1.
    public var valNumar: Int { (runda?.sector ?? 0) * 5 + min(4, valDeAcum) + 1 }

    /// Pornește un val nou al rundei: plătește valul trecut și ține minte de unde se poate continua.
    mutating func valNou(_ v: Int) {
        guard runda != nil else { return }; if v > 0 { incheieVal() }; valDeAcum = v; curat = true; noteaza(v, alege: false); evenimente.append(.valEndless(valNumar))
    }
    mutating func incheieVal() {
        guard let r = runda else { return }; let k = Double(r.sector), p = Endless.plata(nivel: r.nivel, timp: timpRunda) * (1 + 0.3 * Double(are(.banet))); potPlatit += p * 0.35; monede += Int(potPlatit); potPlatit -= Double(Int(potPlatit))
        if curat { curate = min(9, curate + 1); adaugaScor((500 + 150 * k) * (1 + 1.1 * Double(curate - 1))); evenimente.append(.valCurat) } else { curate = 0 }
    }
    mutating func noteaza(_ v: Int, alege: Bool) { runda!.val = v; runda!.scor = scor; runda!.monede = monede; runda!.timp = timpRunda; runda!.viata = nava.viata; runda!.distruse = distruse; runda!.serie = serie; runda!.alege = alege }
    /// După boss: trei puteri, din care se alege una.
    mutating func sectorTerminat() {
        incheieVal(); adaugaScor(1500 * (1 + 0.5 * Double(runda!.sector))); noteaza(4, alege: true); oferta = Endless.oferta(runda!); treci(.alegere); curataGloante(); for i in coloane.indices { coloane[i].viu = false }; evenimente.append(.alegere)
    }
    public mutating func alege(_ i: Int) {
        guard faza == .alegere, oferta.indices.contains(i) else { return }; let p = oferta[i]; runda!.puteri[p.rawValue, default: 0] += 1; runda!.sector += 1; runda!.val = 0; oferta = []; aplicaPuteri(); if p == .inima { nava.viata = nava.viataMax }
        pornesteSector(); valNou(0); asteptare = 0.7; treci(.lupta); evenimente.append(.putere(p))
    }
    /// Punctele cresc cu sectorul: a rezista valorează mai mult decât a strânge.
    /// În Endless punctele cresc cu fiecare sector: cine rezistă mai mult câștigă mult mai mult, oricare ar fi nava.
    mutating func adaugaScor(_ s: Double) { scor += Int(s * (runda.map { 0.11 * pow(1.5, Double(min(30, $0.sector))) } ?? 1)) }

    // MARK: puterile
    /// Pornește mereu de la navă, deci aceeași listă dă mereu aceleași cifre.
    mutating func aplicaPuteri() {
        let s = cat.nava(echipare.nava), e = Economie.self
        nava.damage = s.damage * e.efect(echipare.damage, .damage) * (1 + 0.25 * Double(are(.forta))); nava.pauzaFoc = max(0.042, 0.115 / (s.atac * e.efect(echipare.atac, .atac) * (1 + 0.15 * Double(are(.ritm)))))
        let v = s.viata + e.vieti(echipare.viata) + are(.inima) + (echipare.ajutor ? 1 : 0); nava.viata += max(0, v - nava.viataMax); nava.viataMax = v
    }
    /// Forța unui proiectil chiar când lovește: critic, inamic neatins, boss.
    mutating func lovitura(_ g: Glont, _ j: Int?) -> Double {
        guard runda != nil else { return g.dmg }; var d = g.dmg
        if are(.critic) > 0, zar.unit() < 0.15 * Double(are(.critic)) { d *= 3; evenimente.append(.critic(g.p)) }
        if let j { if are(.deschidere) > 0, inamici[j].viata >= inamici[j].viataMax { d *= 1.6 } } else { d *= 1 + 0.35 * Double(are(.vanator)) }; return d
    }
    /// Un inamic a fost distrus: cioburi și explozii.
    mutating func laDistrugere(_ i: Int) {
        guard runda != nil else { return }; let p = inamici[i].p
        for k in 0..<are(.cioburi) * 2 { let a = Double(k) * 2.4 + 0.6 + zar.range(-0.3, 0.3); pune(Glont(viu: true, p: p, v: V2(sin(a), cos(a)) * 280, fel: .evantai, dmg: nava.damage * 0.9, mic: true)) }
        // un inamic aprins explodează de două ori mai tare: combinația jar + explozii
        if are(.explozii) > 0, adancime < 3 {
            adancime += 1; let tare = inamici[i].arde > 0 ? 2.0 : 1, R = (20 + 6 * Double(are(.explozii))) * (tare > 1 ? 1.4 : 1); evenimente.append(.pocnet(p)); for n in inamici.indices where n != i && inamici[n].expus && (inamici[n].p - p).length < R { raneste(n, nava.damage * 1.6 * Double(are(.explozii)) * tare, inamici[n].p) }; adancime -= 1
        }
    }
    mutating func pasPuteri(_ dt: Double) {
        guard runda != nil, faza == .lupta else { return }
        if are(.drona) > 0, corp != .roiul { drone(dt, Double(are(.drona)) * 0.5) }
        if are(.orbital) > 0 { orbitalDe += dt; if orbitalDe > 7.0 / Double(are(.orbital)) { orbitalDe = 0; var n = 0; for e in inamici where e.expus && e.p.y > 90 { n += 1 }; var t: V2?; if n > 0 { var k = zar.below(n); for e in inamici where e.expus && e.p.y > 90 { if k == 0 { t = e.p; break }; k -= 1 } } else if let b = boss, b.pas == .lupta { t = b.p }; if let t { for i in meteori.indices where !meteori[i].viu { meteori[i] = Meteor(viu: true, p: t, t: 0); break } } } }
    }
    /// Cât de repede merg proiectilele inamice.
    var ritmGloante: Double { runda == nil ? 1 : (1 + 0.07 * greu) * (1 - 0.12 * Double(are(.vascozitate))) * (are(.reflexe) > 0 && nava.viata <= 1 ? 0.75 : 1) }
    /// Scutul pierdut mătură proiectilele din jur; împreună cu oglinda, de două ori mai departe.
    mutating func scutPierdut() {
        if are(.oglinda) > 0 { reflecta(true) }
        if are(.undaScut) > 0 { let R = are(.oglinda) > 0 ? 110.0 : 60, c = V2(nava.x, Ecran.navaY); for i in gloante.indices where gloante[i].viu && (gloante[i].p - c).length < R { gloante[i].viu = false; evenimente.append(.sters(gloante[i].p)) } }
    }
}
