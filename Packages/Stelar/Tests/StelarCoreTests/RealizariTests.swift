import Foundation
import Testing
@testable import StelarCore

@Suite struct RealizariTests {
    @Test func suntBineScrise() {
        let L = Catalog.comun.realizari; #expect(L.count == 24); #expect(Set(L.map(\.id)).count == 24); #expect(Set(L.map(\.nume)).count == 24)
        #expect(L.allSatisfy { $0.cristale > 0 && $0.tinta > 0 && $0.nume.count <= 20 && $0.descriere.count <= 32 })
        // fiecare măsură este folosită, iar treptele aceleiași măsuri cresc, cu tot mai multe cristale
        for m in Realizare.Masura.allCases { let q = L.filter { $0.masura == m }; #expect(!q.isEmpty, "\(m)"); for i in q.indices.dropFirst() { #expect(q[i].tinta > q[i - 1].tinta && q[i].cristale > q[i - 1].cristale) } }
    }
    @Test func seDauOSinguraData() {
        var p = Progres(); p.realizari = []; let nimic = p.realizeaza(); #expect(nimic.isEmpty)
        for n in 1...10 { p.adauga(Rezultat(victorie: true, stele: 3, monede: 0, scor: 10, timp: 30, faraLovitura: n == 4, distruse: 5, serie: 5), nivel: n) }
        let noi = Set(p.realizeaza().map(\.id)), c = p.cristale; #expect(noi == ["decolare", "precis", "neatins"]); #expect(c == 3); let iar = p.realizeaza(); #expect(iar.isEmpty && p.cristale == c)
        // rămân după închiderea aplicației, iar cristalele nu se dau din nou
        var q = Depozit.citesteDate(Depozit.date(p))!; #expect(q == p); let dupa = q.realizeaza(); #expect(dupa.isEmpty)
    }
    /// Toate se pot obține: un progres terminat le are pe toate, iar cristalele ajung pentru tot ce se cumpără cu ele.
    @Test func toateSePotObtine() {
        let c = Catalog.comun; var p = Progres(); for n in 1...c.niveluri.count { p.adauga(Rezultat(victorie: true, stele: 3, monede: 1, scor: 10, timp: 50, faraLovitura: true, distruse: 110, serie: 130), nivel: n) }
        for q in c.nave { p.primeste(.nava(q.id)) }; for q in c.arme { p.primeste(.arma(q.id)) }; for q in c.ultimate { p.primeste(.ultimata(q.id)) }; p.nave["scanteia"] = Detinuta(trepte: [20, 20, 20, 20])
        for z in 1...7 { var r = Endless.zilnica(20270100 + z); r.nivel = 500; for _ in 0..<3 { p.incheie(r, monede: 1, val: 3, distruse: 9, timp: 50, zi: 20270100 + z) } }
        #expect(p.zileJucate == 7); let noi = p.realizeaza(); #expect(noi.count == c.realizari.count, "lipsesc \(c.realizari.filter { r in !p.realizari.contains(r.id) }.map(\.id))")
        let pret = c.vopsele.reduce(0) { $0 + $1.cristale } + c.cozi.reduce(0) { $0 + $1.cristale } + c.extra.reduce(0) { $0 + $1.cristale }; #expect(p.cristale >= pret, "\(p.cristale) din \(pret)")
    }
    @Test func efecteleDeDistrugereSeCumparaSiSeInlocuiesc() {
        var p = Progres(); #expect(p.piedica(.extra("floare")) == .cristale(16)); p.cristale = 60; for s in ["stele", "floare", "undire"] { let da = p.cumpara(.extra(s)); #expect(da); #expect(p.gataDeLupta.extra == [s]) }; #expect(p.cristale == 11)
        let iar = p.cumpara(.extra("stele")); #expect(!iar && p.cristale == 11)
        p.trofee(la: 1_000_000, .timp); #expect(!p.gataDeLupta.extra.contains("undire") && p.gataDeLupta.extra.contains("cristalizare") && p.gataDeLupta.extra.contains("companie")); p.echipeaza(.extra("stele")); #expect(p.gataDeLupta.extra.filter { ["cristalizare", "stele", "floare", "undire"].contains($0) } == ["stele"] && p.gataDeLupta.extra.contains("tema"))
        p.echipeaza(.extra("stele")); #expect(!p.gataDeLupta.sparge)   // a doua atingere îl oprește: rămâne explozia obișnuită
    }
}
