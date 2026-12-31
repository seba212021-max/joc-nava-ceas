import CoreGraphics
import ImageIO
import SpriteKit
import StelarCore
import StelarRegie

/// Imaginile și shaderele jocului. Se încarcă o singură dată, în ecranul de pornire; în luptă nu se creează nimic.
@MainActor public final class Arta {
    /// Pagina unei nave: 20 MB în memorie, deci stau încărcate cel mult trei.
    fileprivate final class Carena { let tabel: Tabel, cadre: [SKTexture], harta: SKTexture, marime: SIMD2<Float>; init(_ t: Tabel, _ c: [SKTexture], _ h: SKTexture, _ m: SIMD2<Float>) { tabel = t; cadre = c; harta = h; marime = m } }
    private var carene: [String: Carena] = [:], ordine: [String] = []
    fileprivate private(set) var activa: Carena
    /// Pagina bossului: cel de acum și cel care urmează.
    fileprivate final class Sef { let pagina: PaginaSef, cadre: [SKTexture], harta: SKTexture; init(_ p: PaginaSef, _ c: [SKTexture], _ h: SKTexture) { pagina = p; cadre = c; harta = h } }
    private var sefi: [String: Sef] = [:], ordineSefi: [String] = []
    fileprivate private(set) var sefActiv: Sef?
    private let uHartaSef: SKUniform, uPaginaSef: SKUniform
    /// Tabelul cu nava de la pornire.
    public let tabel: Tabel
    fileprivate let cadre: [SKTexture], zgomot: SKTexture, planeta: SKTexture
    private let uHarta: SKUniform, uPagina: SKUniform
    fileprivate let soare = Arta.u4("u_soare"), culoare = Arta.u4("u_culoare"), ambient = Arta.u4("u_ambient"), aer = Arta.u4("u_aer"), ton = Arta.u4("u_ton")
    fileprivate let vedere = Arta.u4("u_vedere"), nori = Arta.u4("u_nori"), unda1 = Arta.u4("u_unda1"), unda2 = Arta.u4("u_unda2"), gaura = Arta.u4("u_gaura")
    fileprivate let shadere: [Mat: SKShader], shFundal: SKShader, shLumi: [SKShader]
    /// Foaia de decor a lumii curente (2–5). Prima lume rămâne mereu, pentru ecranul de pornire; din celelalte stă în memorie cel mult una.
    private static let numeLumi = ["", "centura", "forja", "nebula", "orizont"]
    private let uFoaie: SKUniform, uCerLume: SKUniform
    /// Ce se oglindește în metal: fiecare lume are harta ei mică.
    private let uMediu: SKUniform, mediuAcasa: SKTexture; private var mediuLume: SKTexture?
    fileprivate func oglindeste(_ k: Int) { let t = k == 0 ? mediuAcasa : mediuLume ?? mediuAcasa; if uMediu.textureValue !== t { uMediu.textureValue = t } }
    fileprivate private(set) var foaie: SKTexture?, lume = 0
    public var lumiAduse: Set<Int> { lume == 0 ? [0] : [0, lume] }
    private var lumeCeruta = 0
    public func incarcaLume(_ k: Int) async throws {
        guard k > 0, k != lume, k != lumeCeruta, Self.numeLumi.indices.contains(k) else { return }; lumeCeruta = k; defer { lumeCeruta = 0 }; let n = Self.numeLumi[k]
        let i = try await Task.detached(priority: .userInitiated) { try ["", "_n", "_cer", "_mediu"].map { ImagineSef(img: try Arta.imagine(n + $0)) } }.value, t = i.map { let x = SKTexture(cgImage: $0.img); x.filteringMode = .linear; return x }
        await SKTexture.preload(t); foaie = t[0]; uFoaie.textureValue = t[1]; uCerLume.textureValue = t[2]; mediuLume = t[3]; lume = k
    }
    private let toate: [SKTexture]

    public struct Imagini: @unchecked Sendable { let tabel: Tabel; let img: [String: CGImage] }
    public struct ImaginiNava: @unchecked Sendable { let tabel: Tabel, culori, harta: CGImage }
    nonisolated static let nume = ["inamici", "inamici_h", "fx", "planeta", "planeta_n", "cer", "mediu", "zgomot"]
    /// Partea grea, în afara firului principal: citirea și decodarea imaginilor.
    public nonisolated static func citeste(nava id: String = "scanteia") throws -> Imagini {
        var r: [String: CGImage] = [:]; for n in nume { r[n] = try imagine(n) }; r["nava"] = try imagine("nava_\(id)"); r["nava_h"] = try imagine("nava_\(id)_h")
        return Imagini(tabel: try Tabel(Data(contentsOf: url("atlas", "json")), nava: id, Data(contentsOf: url("nava_\(id)", "json"))), img: r)
    }
    nonisolated static func citesteNava(_ id: String, _ t: Tabel) throws -> ImaginiNava { ImaginiNava(tabel: try t.cu(nava: id, Data(contentsOf: url("nava_\(id)", "json"))), culori: try imagine("nava_\(id)"), harta: try imagine("nava_\(id)_h")) }
    private nonisolated static func url(_ n: String, _ e: String) throws -> URL { guard let u = Bundle.module.url(forResource: n, withExtension: e, subdirectory: "Arta") else { throw CocoaError(.fileNoSuchFile) }; return u }
    private nonisolated static func imagine(_ n: String) throws -> CGImage {
        guard let s = CGImageSourceCreateWithURL(try url(n, "png") as CFURL, nil), let i = CGImageSourceCreateImageAtIndex(s, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary) else { throw CocoaError(.fileReadCorruptFile) }
        return i.copy(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!) ?? i
    }
    // Funcție separată, cu numele ca parametru: altfel compilatorul poate uni uniformele create la fel.
    @inline(never) private static func u4(_ n: String) -> SKUniform { SKUniform(name: n, vectorFloat4: .zero) }

    public init(_ i: Imagini) {
        tabel = i.tabel; var t: [String: SKTexture] = [:]
        for (n, c) in i.img { let x = SKTexture(cgImage: c); x.filteringMode = .linear; t[n] = x }
        func tex(_ n: String) -> SKTexture { t[n]! }
        cadre = i.tabel.cadre[..<i.tabel.comune].map { Self.taie($0, i.tabel, tex(i.tabel.pagini[$0.pagina].nume)) }
        let c = Self.carena(i.tabel, tex("nava"), tex("nava_h")); activa = c; carene[i.tabel.nava] = c; ordine = [i.tabel.nava]; uHarta = SKUniform(name: "u_harta", texture: c.harta); uPagina = SKUniform(name: "u_pagina", vectorFloat2: c.marime)
        uHartaSef = SKUniform(name: "u_harta", texture: tex("zgomot")); uPaginaSef = SKUniform(name: "u_pagina", vectorFloat2: SIMD2(1024, 512)); let hS = uHartaSef, pS = uPaginaSef; zgomot = tex("zgomot"); planeta = tex("planeta"); toate = Array(t.values); let hN = uHarta, pN = uPagina
        mediuAcasa = tex("mediu"); uMediu = SKUniform(name: "u_mediu", texture: tex("mediu")); let hM = uMediu
        let pq = [SKAttribute(name: "a_p", type: .vectorFloat4), SKAttribute(name: "a_q", type: .vectorFloat4)], lum = ["a_l1", "a_c1", "a_l2", "a_c2"].map { SKAttribute(name: $0, type: .vectorFloat4) }
        let lumini = [soare, culoare, ambient]
        func corp(_ n: String) -> SKShader {
            let p = i.tabel.pagini.first { $0.nume == (n == "sef" ? "nava" : n) }!, proprii = n == "nava" ? [hN, pN] : n == "sef" ? [hS, pS] : [SKUniform(name: "u_harta", texture: tex(n + "_h")), SKUniform(name: "u_pagina", vectorFloat2: SIMD2(Float(p.w / 2), Float(p.h / 2)))]
            let s = SKShader(source: Shadere.text("corp"), uniforms: proprii + [hM] + lumini); s.attributes = pq + lum; return s
        }
        func forma(_ n: String) -> SKShader { let s = SKShader(source: Shadere.text(n)); s.attributes = pq; return s }
        shadere = [.nava: corp("nava"), .inamici: corp("inamici"), .sef: corp("sef"), .lumina: SKShader(source: Shadere.text("lumina")), .inel: forma("inel"), .scut: forma("scut"), .raza: forma("raza"), .gaura: forma("gaura"), .ceata: forma("ceata")]
        shFundal = SKShader(source: Shadere.text("fundal"), uniforms: [SKUniform(name: "u_straturi", texture: tex("planeta_n")), SKUniform(name: "u_cer", texture: tex("cer")), SKUniform(name: "u_ecran", vectorFloat2: SIMD2(Float(Ecran.w), Float(Ecran.h))), vedere, nori, soare, unda1, unda2, gaura, aer, ton])
        uFoaie = SKUniform(name: "u_straturi", texture: tex("zgomot")); uCerLume = SKUniform(name: "u_cer", texture: tex("zgomot"))
        let lm: [SKUniform] = [uFoaie, uCerLume, SKUniform(name: "u_ecran", vectorFloat2: SIMD2(Float(Ecran.w), Float(Ecran.h))), vedere, nori, soare, unda1, unda2, gaura, aer, ton]
        shLumi = [shFundal] + Self.numeLumi.dropFirst().map { SKShader(source: Shadere.text($0), uniforms: lm) }
    }
    private static func taie(_ k: Tabel.Cadru, _ t: Tabel, _ x: SKTexture) -> SKTexture { let p = t.pagini[k.pagina], y = SKTexture(rect: CGRect(x: k.x / p.w, y: 1 - (k.y + k.h) / p.h, width: k.w / p.w, height: k.h / p.h), in: x); y.filteringMode = .linear; return y }
    private static func carena(_ t: Tabel, _ x: SKTexture, _ h: SKTexture) -> Carena { let p = t.pagini.last!; return Carena(t, t.cadre[t.comune...].map { taie($0, t, x) }, h, SIMD2(Float(p.w / 2), Float(p.h / 2))) }
    /// Tabelul unei nave deja încărcate.
    public func tabel(_ id: String) -> Tabel? { guard let c = carene[id] else { return nil }; ordine.removeAll { $0 == id }; ordine.append(id); return c.tabel }
    /// Nava jucătorului: rămâne mereu în memorie, ca întoarcerea din Hangar să fie instantanee.
    public var pastrata = ""
    /// Citește pagina unei nave în fundal, fără să oprească imaginea de pe ecran.
    public func incarca(_ id: String) async throws {
        if carene[id] != nil { ordine.removeAll { $0 == id }; ordine.append(id); return }
        let t = tabel, i = try await Task.detached(priority: .userInitiated) { try Arta.citesteNava(id, t) }.value, x = SKTexture(cgImage: i.culori), h = SKTexture(cgImage: i.harta); x.filteringMode = .linear; h.filteringMode = .linear
        await SKTexture.preload([x, h]); guard carene[id] == nil else { return }; carene[id] = Self.carena(i.tabel, x, h); ordine.append(id)
        while ordine.count > 3, let k = ordine.firstIndex(where: { carene[$0] !== activa && $0 != id && $0 != pastrata }) { carene[ordine.remove(at: k)] = nil }
    }
    /// Citește pagina unei familii de boși în fundal, înainte să fie nevoie de ea.
    public func incarcaSef(_ id: String) async throws {
        if sefi[id] != nil { ordineSefi.removeAll { $0 == id }; ordineSefi.append(id); return }
        let (p, c, m) = try await Task.detached(priority: .userInitiated) { () -> (PaginaSef, ImagineSef, ImagineSef) in (try PaginaSef(id, Data(contentsOf: Arta.url("sef_\(id)", "json"))), ImagineSef(img: try Arta.imagine("sef_\(id)")), ImagineSef(img: try Arta.imagine("sef_\(id)_h"))) }.value
        let x = SKTexture(cgImage: c.img), h = SKTexture(cgImage: m.img); x.filteringMode = .linear; h.filteringMode = .linear; await SKTexture.preload([x, h]); guard sefi[id] == nil else { return }
        sefi[id] = Sef(p, p.cadre.map { k in let y = SKTexture(rect: CGRect(x: k.x / p.w, y: 1 - (k.y + k.h) / p.h, width: k.w / p.w, height: k.h / p.h), in: x); y.filteringMode = .linear; return y }, h); ordineSefi.append(id)
        while ordineSefi.count > 2, let k = ordineSefi.firstIndex(where: { sefi[$0] !== sefActiv && $0 != id }) { sefi[ordineSefi.remove(at: k)] = nil }
    }
    private struct ImagineSef: @unchecked Sendable { let img: CGImage }
    public func sef(_ id: String) -> PaginaSef? { sefi[id]?.pagina }
    fileprivate func activeazaSef(_ id: String) -> Bool { guard sefActiv?.pagina.nume != id, let s = sefi[id] else { return false }; sefActiv = s; uHartaSef.textureValue = s.harta; uPaginaSef.vectorFloat2Value = SIMD2(Float(s.pagina.w / 2), Float(s.pagina.h / 2)); return true }
    /// Nava desenată de acum: se schimbă doar imaginea din shader, nimic nu se compilează din nou.
    fileprivate func activeaza(_ id: String) -> Bool { guard activa.tabel.nava != id, let c = carene[id] else { return false }; activa = c; uHarta.textureValue = c.harta; uPagina.vectorFloat2Value = c.marime; return true }
    fileprivate func textura(_ k: Int) -> SKTexture { k < cadre.count ? cadre[k] : activa.cadre[k - cadre.count] }
    public func pregateste() async { await SKTexture.preload(toate) }
    fileprivate func pune(_ f: Fundal) {
        vedere.vectorFloat4Value = f.vedere; nori.vectorFloat4Value = f.nori; soare.vectorFloat4Value = f.soare; unda1.vectorFloat4Value = f.unda1; unda2.vectorFloat4Value = f.unda2; gaura.vectorFloat4Value = f.gaura
        ambient.vectorFloat4Value = f.ambient; aer.vectorFloat4Value = f.aer; ton.vectorFloat4Value = f.ton; culoare.vectorFloat4Value = f.culoare
    }
}

/// Scena: pune pe ecran lista făcută de `Regie`, cu un număr fix de noduri. Nu hotărăște nimic.
@MainActor public final class Pictor: SKScene {
    /// Câte noduri are fiecare material; mai mult decât cer cele mai grele lupte jucate de robot („stelar-tool noduri”).
    static let marimi: [(Mat, Int)] = [(.nava, 8), (.inamici, 96), (.sef, 12), (.fx, 72), (.lumina, 184), (.inel, 1), (.scut, 24), (.raza, 8), (.gaura, 1), (.ceata, 6)]
    private final class Grup {
        var noduri: [SKSpriteNode] = [], cadru: [Int] = [], c: [F4] = [], a: [[F4]] = [], n = 0, vechi = 0; let metal, atribute: Bool
        init(_ m: Mat) { metal = m.metal; atribute = m.metal || !m.dinPagina }
    }
    private static let chei = ["a_p", "a_q", "a_l1", "a_c1", "a_l2", "a_c2"]
    private let arta: Arta, fundal: SKSpriteNode, voal = SKSpriteNode(color: .black, size: CGSize(width: Ecran.w, height: Ecran.h)); private var grupuri: [Grup] = [], cald = 5
    /// Ce se desenează. Se schimbă direct sau, prin `schimba`, cu o clipă de întuneric.
    public var regie: Regie?
    /// Chemate în fiecare cadru, înainte și după `Regie.cadru`.
    public var inainte: ((Double) -> Void)?, dupa: (() -> Void)?
    public private(set) var masura = Masura(), pregatita = false, sarite = 0
    /// Compilează din primele cadre shaderul celorlalte lumi, ca schimbarea lumii să nu oprească imaginea.
    private let incalzire: [SKSpriteNode], foaieDe = Lume()
    private final class Lume { var k = 0; var t: SKTexture? }
    private var acum = 0.0, urmatoarea: Regie?, intuneric = 0.0

    public init(_ a: Arta) {
        arta = a; fundal = SKSpriteNode(texture: a.planeta); incalzire = a.shLumi.dropFirst().map { let n = SKSpriteNode(texture: a.zgomot); n.shader = $0; n.size = CGSize(width: 2, height: 2); n.position = CGPoint(x: 104, y: 124); n.zPosition = -5; return n }; super.init(size: CGSize(width: Ecran.w, height: Ecran.h)); scaleMode = .aspectFill; backgroundColor = .black; anchorPoint = .zero
        fundal.size = size; fundal.anchorPoint = .zero; fundal.shader = a.shFundal; fundal.blendMode = .replace; fundal.zPosition = -1; addChild(fundal)
        for n in incalzire { addChild(n) }
        for (m, k) in Self.marimi {
            let g = Grup(m); for _ in 0..<k {
                let n = SKSpriteNode(texture: m.dinPagina && m != .sef ? nil : a.zgomot); n.shader = a.shadere[m]; n.blendMode = m == .lumina || m == .raza ? .add : .alpha; n.zPosition = -5; n.size = CGSize(width: 2, height: 2); n.position = CGPoint(x: 104, y: 124)
                if m == .fx || m == .lumina { n.colorBlendFactor = 1 }; if g.atribute { for k in g.metal ? Self.chei : Array(Self.chei.prefix(2)) { n.setValue(SKAttributeValue(vectorFloat4: .zero), forAttribute: k) } }
                if m.dinPagina, m != .sef { n.texture = a.textura(Self.prim(m, a.tabel)) }; addChild(n); g.noduri.append(n); g.cadru.append(-1); g.c.append(F4(-1, 0, 0, 0)); g.a.append([F4](repeating: .zero, count: 6))
            }; grupuri.append(g)
        }
        voal.anchorPoint = .zero; voal.zPosition = 900; voal.isHidden = true; addChild(voal); a.pune(Fundal())
    }
    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }
    private static func prim(_ m: Mat, _ t: Tabel) -> Int { t.cadre.firstIndex { t.pagini[$0.pagina].nume == (m == .nava ? t.pagini.last!.nume : m == .inamici ? "inamici" : "fx") } ?? 0 }

    /// Trece la altă scenă printr-o stingere de 0,1 s; orice schimbare nouă o înlocuiește pe cea dinainte.
    public func schimba(_ r: Regie) { urmatoarea = r }
    /// Pune pe ecran exact cadrul calculat de scenă, fără să o mai miște; pentru capturi.
    public func arata(_ r: Regie) { regie = nil; arta.pune(r.fundal); imbraca(r); deseneaza(r.desene) }
    /// Trece la imaginea navei din scenă, dacă este alta.
    private func imbraca(_ r: Regie) {
        if let s = r.sef, arta.activeazaSef(s.nume) { let g = grupuri[Int(Mat.sef.rawValue)], x = arta.sefActiv!.cadre[0]; for i in g.noduri.indices { g.noduri[i].texture = x; g.cadru[i] = -1 } }
        let k = Int(r.fundal.soare.w), decor: SKTexture? = k == 0 ? arta.planeta : arta.foaie; if k != foaieDe.k || foaieDe.t !== decor, let decor { foaieDe.k = k; foaieDe.t = decor; fundal.texture = decor; fundal.shader = arta.shLumi[k]; fundal.size = size }; arta.oglindeste(foaieDe.k)
        guard arta.activeaza(r.pagina) else { return }; let g = grupuri[0], x = arta.activa.cadre[0]; for i in g.noduri.indices { g.noduri[i].texture = x; g.cadru[i] = -1 }
    }
    public var inTrecere: Bool { urmatoarea != nil }

    public override func update(_ t: TimeInterval) {
        let t0 = ProcessInfo.processInfo.systemUptime, d = acum == 0 ? 1.0 / 60 : t - acum; acum = t
        if cald > 0 {   // primele cadre: toate nodurile sunt desenate o dată, sub fundal, ca memoria și shaderele să fie gata înaintea luptei
            cald -= 1; if cald == 0 { for g in grupuri { for n in g.noduri { n.isHidden = true } }; for n in incalzire { n.removeFromParent() }; pregatita = true }; return
        }
        masura.cadru(d, t); inainte?(d)
        if urmatoarea != nil || intuneric > 0 {
            intuneric = min(1, max(0, intuneric + min(d, 1.0 / 30) / (urmatoarea != nil ? 0.10 : -0.17))); if intuneric >= 1, let u = urmatoarea { regie = u; urmatoarea = nil }
            voal.alpha = CGFloat(Curba.lin(intuneric)); voal.isHidden = intuneric <= 0
        }
        if let r = regie { r.calitate = masura.calitate; r.cadru(d); arta.pune(r.fundal); imbraca(r); deseneaza(r.desene) }
        dupa?(); masura.procesor = ProcessInfo.processInfo.systemUptime - t0
    }

    private func deseneaza(_ L: ContiguousArray<Desen>) {
        for g in grupuri { g.n = 0 }; var z = 0, vechi = -1
        for d in L {
            let m = Int(d.mat.rawValue), g = grupuri[m]; if m != vechi { z += 1; vechi = m }; guard g.n < g.noduri.count else { sarite += 1; continue }
            let i = g.n, n = g.noduri[i]; g.n += 1
            if d.mat.dinPagina {
                let sef = d.mat == .sef; if sef, arta.sefActiv == nil { g.n -= 1; continue }
                let k = sef ? arta.sefActiv!.pagina.cadre[d.cadru] : arta.activa.tabel.cadre[d.cadru]; if g.cadru[i] != d.cadru { g.cadru[i] = d.cadru; n.texture = sef ? arta.sefActiv!.cadre[d.cadru] : arta.textura(d.cadru); n.anchorPoint = CGPoint(x: k.ax / k.w, y: 1 - k.ay / k.h) }
                n.size = CGSize(width: k.w / 2 * d.sx, height: k.h / 2 * d.sy)
            } else { n.size = CGSize(width: d.sx, height: abs(d.sy)); n.yScale = d.sy < 0 ? -1 : 1 }
            n.position = CGPoint(x: d.x, y: d.y); if n.zRotation != d.rot { n.zRotation = d.rot }; let zz = CGFloat(z); if n.zPosition != zz { n.zPosition = zz }
            if g.atribute {
                @inline(__always) func pune(_ k: Int, _ v: F4) { if g.a[i][k] != v { g.a[i][k] = v; n.setValue(SKAttributeValue(vectorFloat4: v), forAttribute: Self.chei[k]) } }
                pune(0, d.p); pune(1, d.q); if g.metal { pune(2, d.l1); pune(3, d.c1); pune(4, d.l2); pune(5, d.c2) }
            } else if g.c[i] != d.c {
                g.c[i] = d.c; let c = simd_clamp(d.c, .zero, .one)
                if d.mat == .lumina { n.color = SKColor(red: CGFloat(c.x), green: CGFloat(c.y), blue: CGFloat(c.z), alpha: 1) }
                else { let a = max(c.w, 0.001); n.color = SKColor(red: CGFloat(min(1, c.x / a)), green: CGFloat(min(1, c.y / a)), blue: CGFloat(min(1, c.z / a)), alpha: 1); n.alpha = CGFloat(c.w) }
            }
            if n.isHidden { n.isHidden = false }
        }
        for g in grupuri { if g.n < g.vechi { for i in g.n..<g.vechi { g.noduri[i].isHidden = true } }; g.vechi = g.n }
        masura.desene = max(L.count, 1); masura.grupuri = z + 1
    }
    /// Testul întreg pornește curat și ține calitatea la maximum.
    public func masurare(fixa: Bool) { masura = Masura(); masura.fixa = fixa; if fixa { masura.proba = Masura.Proba() } }
    public func inchide() { inainte = nil; dupa = nil; regie = nil; urmatoarea = nil; isPaused = true; removeAllChildren(); grupuri = [] }
}

/// Măsoară cadrele, coboară calitatea când ecranul rămâne în urmă și, la cerere, face un test întreg.
public struct Masura {
    private var inel = [Double](repeating: 1.0 / 60, count: 60), la = 0, suma = 1.0, slab = 0.0, bun = 0.0, coborari = 0
    public private(set) var fps = 60.0, calitate = 0
    public var procesor = 0.0, desene = 0, grupuri = 0
    /// În test calitatea nu scade: vrem să știm cum merge jocul întreg.
    public var fixa = false
    public struct Proba {
        public var cadre = 0, timp = 0.0, lung = 0.0, cpu = 0.0, cpuMax = 0.0, grupuri = 0, desene = 0; private var cos = [Int](repeating: 0, count: 101)
        mutating func adauga(_ d: Double, _ c: Double, _ g: Int, _ n: Int) { cadre += 1; timp += d; lung = max(lung, d); cpu += c; cpuMax = max(cpuMax, c); grupuri = max(grupuri, g); desene = max(desene, n); cos[min(100, Int(d * 1000))] += 1 }
        /// Timpul sub care stau `q` din cadre, în milisecunde.
        public func la(_ q: Double) -> Int { var n = 0; for (k, b) in cos.enumerated() { n += b; if Double(n) >= Double(cadre) * q { return k + 1 } }; return 101 }
        public var fps: Double { timp > 0 ? Double(cadre) / timp : 0 }
        public var lente: Double { cadre > 0 ? Double(cos[20...].reduce(0, +)) / Double(cadre) * 100 : 0 }
        public var trecut: Bool { cadre > 600 && fps >= 59 && lente < 1 }
    }
    public var proba: Proba?
    public init() {}
    /// O pauză mai lungă de o secundă înseamnă că jocul a fost ascuns, nu că a sacadat.
    mutating func cadru(_ d: Double, _ t: Double) {
        guard d > 0, d < 1 else { return }; suma += d - inel[la]; inel[la] = d; la = (la + 1) % inel.count; fps = min(60, Double(inel.count) / max(0.1, suma)); proba?.adauga(d, procesor, grupuri, desene); guard !fixa else { return }
        slab = fps < 58 ? slab + d : 0; bun = fps > 59.3 ? bun + d : 0
        if slab > 1, calitate < 4 { calitate += 1; coborari += 1; slab = 0 }; if bun > 30, calitate > 0, coborari < 6 { calitate -= 1; bun = 0 }
    }
}
