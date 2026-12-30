import Foundation
import StelarCore

/// Face nivelurile din șabloane de valuri scrise de mână și le reglează jucându-le cu robotul. Rezultatul este `lumea1.json` și `lumea2.json`; jocul doar le citește.
enum Niveluri {
    /// Un șablon: grupuri care intră unul după altul. Mărimea crește cu nivelul (`g` = 0…1).
    static func sablon(_ id: String, _ g: Double) -> [(String, Int, String, String)] {
        func n(_ a: Double, _ b: Double, _ k: Double = 1) -> Int { max(2, Int(((a + (b - a) * g) * k).rounded())) }
        func R(_ k: Double = 1) -> Int { n(14, 24, k) }; func T(_ k: Double = 1) -> Int { n(3, 6, k) }; func K(_ k: Double = 1) -> Int { n(4, 8, k) }; func S(_ k: Double = 1) -> Int { n(3, 6, k) }; func M(_ k: Double = 1) -> Int { n(4, 8, k) }; func D(_ k: Double = 1) -> Int { n(4, 7, k) }; func B(_ k: Double = 1) -> Int { n(3, 6, k) }
        func O(_ k: Double = 1) -> Int { n(3, 6, k) }; func P(_ k: Double = 1) -> Int { n(4, 8, k) }; func X(_ k: Double = 1) -> Int { n(2, 5, k) }; func L(_ k: Double = 1) -> Int { n(4, 8, k) / 2 * 2 }
        switch id {
        case "roi": return [("roi", R(), "arc", "sus")]
        case "val": return [("roi", R(), "unda", "stanga")]
        case "cleste": return [("roi", R(0.6), "v", "stanga"), ("roi", R(0.6), "v", "dreapta")]
        case "roata": return [("roi", R(), "cerc", "sus")]
        case "coloane": return [("roi", R(), "doua", "dreapta")]
        case "baterie": return [("tunar", T(), "linie", "sus"), ("roi", R(0.7), "v", "stanga")]
        case "front": return [("tunar", T(1.3), "arc", "dreapta")]
        case "lanci": return [("kamikaze", K(), "linie", "sus")]
        case "sageata": return [("kamikaze", K(), "v", "sus"), ("roi", R(0.7), "unda", "dreapta")]
        case "zid": return [("scutier", S(), "linie", "sus"), ("tunar", T(0.7), "linie", "sus")]
        case "testudo": return [("scutier", S(1.3), "arc", "stanga"), ("kamikaze", K(0.6), "v", "sus")]
        case "mine": return [("mina", M(), "arc", "sus"), ("roi", R(0.6), "unda", "stanga")]
        case "capcana": return [("mina", M(1.2), "linie", "sus"), ("kamikaze", K(0.6), "linie", "sus")]
        case "celule": return [("divizor", D(), "arc", "dreapta")]
        case "roire": return [("divizor", D(), "v", "sus"), ("roi", R(0.6), "cerc", "stanga")]
        case "atelier": return [("tunar", T(), "linie", "sus"), ("reparator", n(2, 3), "linie", "sus")]
        case "spital": return [("scutier", S(), "linie", "dreapta"), ("reparator", n(2, 4), "arc", "sus"), ("roi", R(0.5), "v", "stanga")]
        case "fantome": return [("teleportat", B(), "arc", "sus")]
        case "ambuscada": return [("teleportat", B(0.7), "linie", "sus"), ("tunar", T(0.7), "arc", "stanga")]
        case "haos": return [("teleportat", B(0.6), "v", "dreapta"), ("divizor", D(0.6), "arc", "sus"), ("mina", M(0.5), "linie", "sus")]
        case "escorta": return [("scutier", S(0.7), "v", "sus"), ("reparator", 2, "linie", "sus"), ("kamikaze", K(0.7), "unda", "sus")]
        case "asalt": return [("roi", R(), "doua", "stanga"), ("kamikaze", K(0.6), "v", "sus"), ("tunar", T(0.5), "linie", "sus")]
        // lumea 2
        case "oglinzi": return [("oglinda", O(), "linie", "sus")]
        case "reflex": return [("oglinda", O(0.8), "arc", "stanga"), ("roi", R(0.7), "unda", "dreapta")]
        case "galerie": return [("oglinda", O(0.8), "linie", "sus"), ("tunar", T(0.8), "arc", "sus")]
        case "bolovani": return [("geoda", P(), "v", "sus")]
        case "avalansa": return [("geoda", P(0.8), "arc", "dreapta"), ("kamikaze", K(0.7), "linie", "sus")]
        case "cariera": return [("geoda", P(0.8), "linie", "sus"), ("mina", M(0.7), "arc", "sus")]
        case "prisme": return [("prisma", X(), "linie", "sus")]
        case "spectru": return [("prisma", X(0.8), "arc", "sus"), ("roi", R(0.8), "doua", "stanga")]
        case "vitraliu": return [("prisma", X(0.7), "linie", "sus"), ("oglinda", O(0.7), "arc", "dreapta")]
        case "lant": return [("legat", L(), "linie", "sus")]
        case "gard": return [("legat", L(), "unda", "stanga"), ("tunar", T(0.7), "linie", "sus")]
        case "plasa": return [("legat", L(0.8), "arc", "sus"), ("roi", R(0.6), "cerc", "stanga"), ("kamikaze", K(0.5), "v", "sus")]
        case "cusatura": return [("legat", L(0.8), "linie", "dreapta"), ("reparator", 2, "linie", "sus"), ("geoda", P(0.6), "v", "sus")]
        case "bijuterii": return [("oglinda", O(0.6), "v", "sus"), ("geoda", P(0.6), "arc", "stanga"), ("prisma", X(0.6), "linie", "sus")]
        case "vartejul": return [("teleportat", B(0.6), "arc", "sus"), ("legat", L(0.6), "linie", "sus"), ("geoda", P(0.5), "v", "dreapta")]
        default: fatalError("Lipsește șablonul \(id)")
        }
    }
    /// Numele nivelurilor și șabloanele lor, în ordine. „!” = boss.
    static let lista: [Int: (String, String)] = {
        let t = """
        6 Drifting Mines|roi mine roata mine
        7 Pincer|cleste baterie mine cleste
        8 Long Lances|val lanci cleste sageata
        9 Powder Room|capcana roi mine asalt
        10 !Iron Warden|cleste mine baterie
        11 Split Decision|celule roi celule val
        12 Carousel|roata roire coloane roata
        13 Broken Shields|testudo celule zid roi
        14 Seven Cells|roire capcana celule asalt
        15 !Siege Warden|roire lanci cleste
        16 Field Repairs|atelier roi atelier cleste
        17 Clean Sweep|val coloane mine roata
        18 The Menders|spital celule atelier roi
        19 Last Light|escorta roire capcana asalt
        20 !High Warden|zid atelier cleste
        21 Now You See|fantome roi fantome val
        22 Shell Game|celule ambuscada roire cleste
        23 Holding Line|zid spital front coloane
        24 Heavy Weather|asalt ambuscada mine escorta
        25 !Colossus|atelier roire fantome
        26 Night Shift|val roata coloane roi
        27 City Lights|ambuscada cleste celule baterie
        28 Black Ice|mine fantome capcana roire
        29 Low Orbit|sageata spital haos asalt
        30 !Brood Hive|cleste celule mine
        31 Scaffolding|roi atelier val lanci
        32 Crane Row|front coloane testudo cleste
        33 Welders|spital mine atelier roire
        34 Red Eye|ambuscada sageata haos roata
        35 !Stinging Hive|roire lanci fantome
        36 Moonrise|roata val cleste mine
        37 Cold Side|fantome zid celule coloane
        38 Dead Channel|escorta capcana ambuscada roi
        39 Curfew|testudo haos front asalt
        40 !Mine Hive|baterie roire capcana
        41 Lamplighters|coloane roi celule val
        42 Rolling Blackout|mine spital sageata cleste
        43 Backup Power|atelier fantome roire front
        44 Terminator|haos zid lanci asalt
        45 !Hive Mother|spital cleste ambuscada
        46 First Dawn|val cleste roata coloane
        47 Sparks|sageata celule capcana roi
        48 Overtime|escorta ambuscada mine asalt
        49 Before the Storm|testudo roire haos baterie
        50 !Leviathan|fantome spital roire
        51 Amber Drift|roi val celule cleste
        52 Skimmers|coloane lanci mine roata
        53 Burning Edge|baterie fantome sageata roire
        54 Thin Air|haos cleste zid asalt
        55 !Reaper|sageata mine cleste
        56 Afterglow|roata coloane roi lanci
        57 Heat Shield|testudo atelier val capcana
        58 Falling Station|ambuscada roire escorta cleste
        59 Salvage Rights|spital haos front asalt
        60 !Watching Reaper|roire zid lanci
        61 Slow Burn|celule roi mine val
        62 Copper Sky|front cleste fantome coloane
        63 Free Fall|capcana sageata roire ambuscada
        64 Reentry|escorta haos baterie asalt
        65 !Twin Reaper|atelier fantome cleste
        66 Tailwind|val roi roata cleste
        67 Loose Rivets|mine testudo celule coloane
        68 Smoke Signals|ambuscada spital lanci roire
        69 Point of No Return|haos zid capcana asalt
        70 !Harvest Lord|escorta roire fantome
        71 Quiet Descent|coloane val mine roi
        72 Glass Horizon|fantome baterie cleste celule
        73 Undertow|sageata atelier haos roata
        74 Second Sun|testudo ambuscada roire asalt
        75 !Twin Suns|spital capcana cleste
        76 High Road|roi coloane val cleste
        77 Rubble|mine roata celule lanci
        78 Stone Rain|capcana baterie fantome roire
        79 Crossfire|front cleste haos asalt
        80 !Tempest|ambuscada roire zid
        81 Orphaned Moons|val celule roi roata
        82 Sleepers|mine escorta coloane ambuscada
        83 Hollow Ring|roire spital sageata front
        84 Static|haos testudo fantome asalt
        85 !Rolling Tempest|atelier capcana cleste
        86 Clear Lane|roata cleste coloane val
        87 Dust Devils|sageata mine roire baterie
        88 Magnetic North|zid ambuscada celule roi
        89 Eye Wall|escorta haos lanci asalt
        90 !Rain Tempest|spital fantome roire
        91 Shelter|val roi mine cleste
        92 Broken Crown|testudo coloane ambuscada roire
        93 No Signal|haos atelier sageata roata
        94 Blue Shift|fantome capcana front asalt
        95 !Storm Crown|escorta roire haos
        96 Deep Breath|coloane roata val roi
        97 Honor Guard|zid spital celule sageata
        98 The Long Climb|ambuscada mine testudo roire
        99 Gatekeepers|haos escorta baterie asalt
        100 !Black Crown|spital haos cleste
        101 Welcome to the Belt|roi oglinzi val oglinzi
        102 Hall of Mirrors|reflex cleste oglinzi coloane
        103 Skipping Stones|val reflex mine galerie
        104 Glare|galerie sageata reflex asalt
        105 !Facet|oglinzi cleste baterie
        106 Hatching Rocks|bolovani roi bolovani val
        107 Loose Gravel|bolovani reflex coloane avalansa
        108 Quarry Shift|cariera roata avalansa galerie
        109 Rockslide|avalansa testudo cariera asalt
        110 !Gilded Facet|bolovani oglinzi cleste
        111 First Light|prisme roi val prisme
        112 Color Theory|spectru bolovani coloane prisme
        113 Split Beams|prisme avalansa spectru celule
        114 Stained Glass|vitraliu cleste cariera asalt
        115 !Barbed Facet|spectru lanci bolovani
        116 Holding Hands|lant roi lant cleste
        117 Tripwire|lant spectru gard mine
        118 Clothesline|gard reflex plasa bolovani
        119 Tangled|plasa vitraliu cusatura asalt
        120 !Perfect Facet|lant prisme avalansa
        121 Slow Drift|val coloane oglinzi roi
        122 Cold Harbor|spectru gard bolovani cleste
        123 Frozen Lanes|lanci vitraliu cariera reflex
        124 Whiteout|bijuterii plasa spital asalt
        125 !Icebreaker|gard bolovani spectru
        126 Into the Violet|roi reflex val coloane
        127 Echo Canyon|galerie fantome lant roire
        128 Narrow Pass|cariera zid spectru avalansa
        129 Falling Shadows|vartejul sageata cusatura asalt
        130 !Burrower|bolovani plasa cleste
        131 Purple Rain|spectru roata val prisme
        132 Undergrowth|celule bolovani gard roi
        133 Hall Monitors|zid galerie lanci lant
        134 Rope Bridge|plasa capcana vitraliu asalt
        135 !Horned Burrower|avalansa ambuscada spectru
        136 Quiet Echo|coloane oglinzi roi cleste
        137 Hidden Veins|fantome cariera lant reflex
        138 Ledge|testudo spectru bolovani haos
        139 Vertigo|bijuterii gard vartejul asalt
        140 !Brood Burrower|cusatura roire prisme
        141 Amethyst Dawn|val roata spectru roi
        142 Switchbacks|sageata galerie avalansa coloane
        143 Dead Drop|capcana plasa fantome bolovani
        144 Knife Edge|vitraliu testudo cusatura asalt
        145 !Elder Burrower|cariera lant ambuscada
        146 Open Sky|roi cleste oglinzi val
        147 Crosswinds|lanci gard spectru roire
        148 Choke Point|zid bijuterii mine avalansa
        149 Last Handhold|vartejul haos plasa asalt
        150 !Chandelier|galerie cusatura spectru
        151 Into the Geode|bolovani roi val coloane
        152 Green Glow|reflex celule prisme cleste
        153 Heartbeat|lant avalansa spital roata
        154 Jade Garden|bijuterii fantome gard asalt
        155 !Weaver|plasa bolovani sageata
        156 Soft Moss|val reflex roi spectru
        157 Silk Road|gard cusatura coloane lanci
        158 Hollow Core|cariera vitraliu roire ambuscada
        159 Growth Rings|haos plasa avalansa asalt
        160 !Spindle Weaver|galerie zid lant
        161 Emerald Rest|coloane roi prisme cleste
        162 Threadbare|lant celule reflex mine
        163 Pressure Crack|capcana spectru bolovani testudo
        164 Overgrown|vartejul bijuterii spital asalt
        165 !Moon Weaver|vitraliu plasa sageata
        166 Still Water|oglinzi roata val roi
        167 Crawlspace|cariera gard fantome cleste
        168 Loose Threads|cusatura avalansa galerie roire
        169 Pulse|haos lant bijuterii asalt
        170 !Grand Weaver|spectru zid plasa
        171 Glasshouse|prisme coloane reflex roi
        172 Root System|gard bolovani ambuscada val
        173 Refraction|vitraliu lanci cusatura spectru
        174 Old Growth|vartejul testudo plasa asalt
        175 !Stone Idol|bijuterii cariera lant
        176 Broken Light|roi spectru val oglinzi
        177 Shrapnel|avalansa mine reflex celule
        178 Red Shift|galerie plasa bolovani lanci
        179 Fault Line|haos bijuterii gard asalt
        180 !Mirror Ray|vitraliu sageata cusatura
        181 Between Shards|coloane cleste prisme roi
        182 Splinters|spectru capcana lant roire
        183 Second Reflection|galerie fantome avalansa vitraliu
        184 Fever Glass|vartejul plasa testudo asalt
        185 !Staring Ray|bijuterii mine gard
        186 Calm Center|val oglinzi roata cleste
        187 Hairline|cusatura spectru zid bolovani
        188 Tension|plasa cariera ambuscada reflex
        189 Breaking Strain|haos vitraliu avalansa asalt
        190 !Finned Ray|spital galerie lant
        191 Warm Glow|roi prisme coloane bolovani
        192 Sharp Edges|lanci bijuterii gard celule
        193 No Clean Break|capcana plasa spectru testudo
        194 Kaleidoscope|vitraliu vartejul cusatura asalt
        195 !Sovereign Ray|haos avalansa galerie
        196 One Deep Breath|coloane val reflex roi
        197 The Way In|zid lant spectru bolovani
        198 Arrhythmia|plasa ambuscada cariera bijuterii
        199 Outer Chamber|vartejul haos vitraliu asalt
        200 !Heart of the Belt|bijuterii plasa spital
        """
        var r: [Int: (String, String)] = [:]; for l in t.split(separator: "\n") { let q = l.split(separator: "|"), s = q[0].firstIndex(of: " ")!; r[Int(q[0][..<s])!] = (String(q[0][q[0].index(after: s)...]), String(q[1])) }; return r
    }()
    static let bosi = ["straja", "titan", "matca", "leviatan", "secera", "gemenii", "furtuna", "neagra"], bosi2 = ["fateta", "spargator", "carabus", "candelabru", "tesatoare", "idol", "manta", "inima"]
    /// Lumea 2: câte cristale plutesc. După boss unul singur, apoi din ce în ce mai multe până la următorul; uneori niciunul.
    static func cristale(_ n: Int) -> Int? { guard n > 100 else { return nil }; let l = n - 100, k = n % 5 == 0 ? 1 + l / 10 % 2 : [1, 2, l % 25 < 12 ? 0 : 2, 3][(l - 1) % 5]; return k > 0 ? k : nil }

    /// Ciorna: șabloanele pe rând, iar dacă e nevoie de mai multe grupuri, încă o dată, dinspre cealaltă parte și ceva mai pline.
    static func ciorna(_ n: Int, grupuri G: Int) -> Nivel {
        let (nume, s) = lista[n]!, g = n <= 100 ? pow(Double(n - 6) / 94, 0.7) : 0.55 + 0.45 * pow(Double(n - 101) / 99, 0.8), sef = n % 5 == 0, k = (n - 1) % 100 / 25, B = n <= 100 ? bosi : bosi2, treapta = (n - 1) % 25 / 5; var V: [Val] = [], z = Zar(UInt64(n) &* 104729 &+ 7)
        let ids = s.split(separator: " ").map(String.init)
        for i in 0..<30 { if i >= (sef ? 3 : 4) && V.count >= G { break }; let id = ids[(i + i / ids.count) % ids.count]; for (j, q) in sablon(id, g).enumerated() {
            let c = V.count, inv = z.below(2) == 0; let intrare = !inv ? q.3 : q.3 == "stanga" ? "dreapta" : q.3 == "dreapta" ? "stanga" : "sus"
            V.append(Val(tip: q.0, nr: min(26, Int((Double(q.1) * (i >= ids.count ? 1.12 : 1)).rounded())), forma: q.2, intrare: intrare, y: ["tunar", "scutier", "reparator", "prisma"].contains(q.0) ? 204 : q.0 == "mina" ? 178 : [186.0, 192, 198][z.below(3)], plonjeu: ((2.3 - 0.9 * g - 0.08 * Double(min(i, 7))) * 100).rounded() / 100, pana: c == 0 ? 0 : j > 0 ? 10 + Int(8 * g) : 4 + min(i, 5) + Int(6 * g)))
        } }
        let id = !sef ? nil : treapta == 4 ? B[k * 2 + 1] : B[k * 2] + (treapta == 0 ? "" : "\(treapta + 1)")
        return Nivel(nr: n, nume: nume.replacingOccurrences(of: "!", with: ""), valuri: V, boss: id, viata: 1, foc: 1, timp: 60, prada: n % 5 == 1 ? 1.4 : nil, cristale: cristale(n))
    }
    struct Masurat { var reusit = 0.0, timp = 0.0, stele = 0.0, curat = 0.0 }
    /// Joacă nivelul de `m` ori, cu echipamentul pe care îl are de obicei un jucător ajuns acolo.
    static func proba(_ v: Nivel, _ f: Robot.Fel, _ m: Int, _ E: [[Echipare]], _ s0: Int = 0, slab: Bool = false) -> Masurat {
        let c = Catalog.comun.cu(niveluri: [v]); var r = Masurat(), T: [Double] = []
        for k in 0..<m { var e = E[k % E.count][min(v.nr, 200) - 1]; if slab { e.damage /= 2; e.atac /= 2; e.viata /= 2; e.armaTreapta /= 2 }; let q = Robot.joaca(nivel: v.nr, f, seed: UInt64(k + 1 + s0), echipare: e, cat: c); if q.victorie { r.reusit += 1; T.append(q.timp); if q.faraLovitura { r.curat += 1 } }; r.stele += Double(q.stele) }
        r.timp = T.isEmpty ? 200 : T.sorted()[T.count / 2]; r.reusit /= Double(m); r.stele /= Double(m); r.curat /= Double(m); return r
    }
    static func tinta(_ n: Int) -> (timp: Double, reusit: Double) {
        let major = n % 25 == 0, sef = n % 5 == 0; return major ? (98, 0.70) : sef ? (74 + Double((n - 1) % 25 / 5) * 3, 0.80) : n % 5 == 1 ? (42, 0.97) : (43 + Double(n % 5) * 2, 0.92 - 0.025 * Double(n % 5))
    }
    static func regleaza(_ n: Int, _ E: [[Echipare]]) -> Nivel {
        let t = tinta(n), sef = n % 5 == 0, P = E.map { Simulare.putere($0[n - 1]) }.sorted()[E.count / 2], nominal = 0.85 * pow(P, 0.95)
        // întâi numărul de inamici, cu viața potrivită puterii de atunci: un nivel lung înseamnă mulți inamici, nu inamici de piatră
        var G = sef ? 5 : 8, v = ciorna(n, grupuri: G); v.viata = nominal; v.foc = 1.1
        if !sef { for _ in 0..<7 { let m = proba(v, .mediu, 10, E), q = t.timp / m.timp, nou = max(5, min(16, G + Int(((q - 1) * Double(G)).rounded()))); if nou == G { break }; G = nou; v = ciorna(n, grupuri: G); v.viata = nominal; v.foc = 1.1 } }
        var bun = v, cost = 1e9; let jos = nominal * (sef ? 0.5 : 0.7), sus = nominal * (sef ? 2.4 : n > 100 ? 3.2 : 1.6)
        for k in 0..<16 {
            let m = proba(v, .mediu, 20, E, k * 7), c = abs(log(m.timp / t.timp)) * 2 + abs(m.reusit - t.reusit) * 1.5
            if c < cost { cost = c; bun = v }; if c < 0.16 { break }
            // întâi durata, din viață; apoi greutatea, din ritmul focului. Un nivel prea greu nu are voie să fie și lung.
            v.viata = min(sus, max(jos, v.viata * pow(max(0.6, min(1.7, t.timp / m.timp)), m.reusit < 0.4 ? 1.4 : 1.1) * (m.reusit < t.reusit - 0.2 ? 0.92 : 1))); v.foc = min(2.3, max(0.7, v.foc * (1 + (m.reusit - t.reusit) * (n > 100 ? 1.1 : 0.45))))
        }
        // proba finală este cea din raport, cu alte semințe; cât timp nu o trece, nivelul se mai înmoaie
        for _ in 0..<8 { let (ok, m) = proba2(bun, E); if ok { break }; if m.timp < (sef ? 58 : 34) { bun.viata *= 1.06 } else { bun.viata *= 0.94 }; bun.foc = max(0.7, bun.foc * 0.93) }
        bun.viata = (bun.viata * 100).rounded() / 100; bun.foc = (bun.foc * 100).rounded() / 100; bun.timp = (proba(bun, .bun, 15, E).timp * 1.25).rounded(); return bun
    }
    /// Un nivel este bun dacă poate fi terminat de oricine cu răbdare, nu este nici imposibil, nici gratuit.
    static func verifica(_ v: Nivel, _ E: [[Echipare]], _ m: Int = 24) -> (String, Bool) {
        let a = proba(v, .incepator, m, E, 100), b = proba(v, .mediu, m, E, 200), c = proba(v, .bun, m, E, 300), s = proba(v, .bun, m, E, 400, slab: true), sef = v.boss != nil, major = v.nr % 25 == 0
        let ok = b.reusit >= (major ? 0.45 : sef ? 0.55 : 0.70) && c.reusit >= (major ? 0.6 : 0.75) && a.reusit >= (major ? 0.04 : sef ? 0.12 : 0.35) && s.reusit > 0.04 && (v.nr <= 5 || b.timp >= (sef ? 55 : 32) && b.timp <= (sef ? 125 : 62)) && (v.nr <= 5 || c.curat < 0.95)
        return (String(format: "%3d %@ grupuri %2d viață %5.2f foc %4.2f  începător %3.0f%%  mediu %3.0f%% %3.0f s  bun %3.0f%% %3.0f s  jumătate din trepte %3.0f%%  stele %.1f %@", v.nr, v.nume.padding(toLength: 18, withPad: " ", startingAt: 0), v.valuri.count, v.viata, v.foc, a.reusit * 100, b.reusit * 100, b.timp, c.reusit * 100, c.timp, s.reusit * 100, b.stele, ok ? "" : "  <<<"), ok)
    }
    private static func proba2(_ v: Nivel, _ E: [[Echipare]]) -> (Bool, Masurat) { var q = v; q.viata = (v.viata * 100).rounded() / 100; q.foc = (v.foc * 100).rounded() / 100; return (verifica(q, E).1, proba(q, .mediu, 24, E, 200)) }
    static func echipamente() -> [[Echipare]] { (1...5).map { Simulare.echipamente(seed: UInt64($0), la: 200) } }

    static func ruleaza(_ out: String, _ de: Int, _ la: Int) {
        let E = echipamente(), vechi = Catalog.comun.niveluri.filter { ($0.nr - 1) / 100 == (la - 1) / 100 }; var L = vechi.filter { $0.nr < de || $0.nr > la }; let lock = NSLock()
        nonisolated(unsafe) var noi: [Nivel] = []
        DispatchQueue.concurrentPerform(iterations: la - de + 1) { i in let n = de + i, v = regleaza(n, E); lock.lock(); noi.append(v); lock.unlock() }
        L += noi; L.sort { $0.nr < $1.nr }; let j = JSONEncoder(); j.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let t = "[\n" + L.map { String(decoding: try! j.encode($0), as: UTF8.self) }.joined(separator: ",\n") + "\n]\n"; try! Data(t.utf8).write(to: URL(fileURLWithPath: out)); print("scrise", L.count)
    }
    static func raport(_ de: Int, _ la: Int, _ m: Int) -> Bool {
        let E = echipamente(), L = Catalog.comun.niveluri.filter { $0.nr >= de && $0.nr <= la }, lock = NSLock(); nonisolated(unsafe) var R: [Int: (String, Bool)] = [:]
        DispatchQueue.concurrentPerform(iterations: L.count) { i in let r = verifica(L[i], E, m); lock.lock(); R[L[i].nr] = r; lock.unlock() }
        for k in R.keys.sorted() { print(R[k]!.0) }; let rele = R.values.filter { !$0.1 }.count; print(R.count, "niveluri,", rele, "în afara țintelor"); return rele == 0
    }
}
