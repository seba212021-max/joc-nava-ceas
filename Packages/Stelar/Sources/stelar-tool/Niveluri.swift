import Foundation
import StelarCore

/// Face nivelurile din șabloane de valuri scrise de mână și le reglează jucându-le cu robotul. Rezultatul sunt fișierele `lumea1.json`, `lumea2.json` și următoarele; jocul doar le citește.
enum Niveluri {
    /// Un șablon: grupuri care intră unul după altul. Mărimea crește cu nivelul (`g` = 0…1).
    static func sablon(_ id: String, _ g: Double) -> [(String, Int, String, String)] {
        func n(_ a: Double, _ b: Double, _ k: Double = 1) -> Int { max(2, Int(((a + (b - a) * g) * k).rounded())) }
        func R(_ k: Double = 1) -> Int { n(14, 24, k) }; func T(_ k: Double = 1) -> Int { n(3, 6, k) }; func K(_ k: Double = 1) -> Int { n(4, 8, k) }; func S(_ k: Double = 1) -> Int { n(3, 6, k) }; func M(_ k: Double = 1) -> Int { n(4, 8, k) }; func D(_ k: Double = 1) -> Int { n(4, 7, k) }; func B(_ k: Double = 1) -> Int { n(3, 6, k) }
        func O(_ k: Double = 1) -> Int { n(3, 6, k) }; func P(_ k: Double = 1) -> Int { n(4, 8, k) }; func X(_ k: Double = 1) -> Int { n(2, 5, k) }; func L(_ k: Double = 1) -> Int { n(4, 8, k) / 2 * 2 }
        func C(_ k: Double = 1) -> Int { n(3, 6, k) }; func J(_ k: Double = 1) -> Int { n(4, 8, k) }; func Z(_ k: Double = 1) -> Int { n(3, 6, k) }; func U(_ k: Double = 1) -> Int { n(3, 6, k) }
        func Y(_ k: Double = 1) -> Int { n(4, 8, k) }; func F(_ k: Double = 1) -> Int { n(3, 6, k) }; func Q(_ k: Double = 1) -> Int { n(3, 6, k) }; func W(_ k: Double = 1) -> Int { n(6, 12, k) }
        func H(_ k: Double = 1) -> Int { n(4, 8, k) }; func N(_ k: Double = 1) -> Int { n(2, 5, k) }; func A(_ k: Double = 1) -> Int { n(3, 6, k) }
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
        // lumea 3
        case "cenusari": return [("cenusa", C(), "linie", "sus")]
        case "ploaie": return [("cenusa", C(0.8), "arc", "sus"), ("roi", R(0.7), "v", "stanga")]
        case "mortiere": return [("scutier", S(0.7), "linie", "sus"), ("cenusa", C(0.8), "arc", "sus")]
        case "jar": return [("jaratic", J(), "v", "sus")]
        case "vatra": return [("jaratic", J(0.8), "arc", "dreapta"), ("kamikaze", K(0.6), "v", "sus")]
        case "taciuni": return [("jaratic", J(0.8), "cerc", "sus"), ("cenusa", C(0.7), "linie", "sus")]
        case "presiune": return [("cazan", Z(), "linie", "sus")]
        case "sirena": return [("cazan", Z(0.8), "arc", "sus"), ("roi", R(0.8), "doua", "dreapta")]
        case "supape": return [("cazan", Z(0.7), "linie", "sus"), ("jaratic", J(0.7), "unda", "stanga")]
        case "furnale": return [("cuptor", U(), "linie", "sus")]
        case "usi": return [("cuptor", U(0.8), "linie", "sus"), ("cenusa", C(0.6), "arc", "sus")]
        case "turnatorie": return [("cuptor", U(0.7), "linie", "sus"), ("cazan", Z(0.6), "arc", "sus"), ("roi", R(0.6), "v", "dreapta")]
        case "schimb": return [("cuptor", U(0.7), "linie", "sus"), ("reparator", 2, "linie", "sus"), ("jaratic", J(0.7), "v", "sus")]
        case "topitorie": return [("cenusa", C(0.6), "v", "sus"), ("jaratic", J(0.6), "arc", "stanga"), ("cazan", Z(0.6), "linie", "sus")]
        case "eruptie": return [("cuptor", U(0.6), "linie", "sus"), ("kamikaze", K(0.7), "v", "sus"), ("cenusa", C(0.6), "arc", "sus")]
        // lumea 4
        case "ceata": return [("roi", R(), "arc", "nor")]
        case "voal": return [("roi", R(0.7), "cerc", "nor"), ("kamikaze", K(0.6), "v", "nor")]
        case "pandele": return [("divizor", D(0.8), "arc", "nor"), ("roi", R(0.6), "unda", "stanga")]
        case "meduze": return [("meduza", Y(), "arc", "sus")]
        case "banc": return [("meduza", Y(0.8), "unda", "nor"), ("roi", R(0.7), "v", "dreapta")]
        case "curent": return [("meduza", Y(0.8), "linie", "sus"), ("tunar", T(0.6), "arc", "stanga")]
        case "baloane": return [("balon", F(), "linie", "sus")]
        case "spori": return [("balon", F(0.8), "arc", "sus"), ("roi", R(0.8), "doua", "stanga")]
        case "gradina": return [("balon", F(0.7), "v", "sus"), ("meduza", Y(0.7), "linie", "nor")]
        case "pandari": return [("pandar", Q(), "linie", "nor")]
        case "panda": return [("pandar", Q(0.8), "arc", "nor"), ("roi", R(0.8), "unda", "dreapta")]
        case "momeli": return [("pandar", Q(0.7), "linie", "nor"), ("kamikaze", K(0.6), "v", "sus")]
        case "tipari": return [("tipar", W(), "linie", "stanga")]
        case "noduri": return [("tipar", W(0.8), "linie", "dreapta"), ("roi", R(0.6), "cerc", "nor")]
        case "adanc": return [("tipar", W(0.7), "linie", "stanga"), ("pandar", Q(0.7), "arc", "nor")]
        case "recif": return [("scutier", S(0.7), "linie", "sus"), ("meduza", Y(0.7), "arc", "nor"), ("balon", F(0.5), "v", "sus")]
        case "simbioza": return [("balon", F(0.7), "linie", "sus"), ("reparator", 2, "linie", "sus"), ("tipar", W(0.6), "linie", "dreapta")]
        case "furisare": return [("pandar", Q(0.6), "linie", "nor"), ("teleportat", B(0.6), "v", "sus"), ("roi", R(0.6), "doua", "stanga")]
        case "migratie": return [("tipar", W(0.6), "linie", "stanga"), ("meduza", Y(0.7), "arc", "nor"), ("roi", R(0.6), "v", "dreapta")]
        case "infestare": return [("balon", F(0.6), "arc", "sus"), ("pandar", Q(0.6), "linie", "nor"), ("kamikaze", K(0.6), "v", "nor")]
        // lumea 5
        case "perechi": return [("pereche", L(), "linie", "sus")]
        case "dans": return [("pereche", L(0.8), "arc", "sus"), ("roi", R(0.7), "v", "stanga")]
        case "orbite": return [("pereche", L(0.8), "unda", "dreapta"), ("tunar", T(0.6), "linie", "sus")]
        case "ecouri": return [("rasunet", H(), "arc", "sus")]
        case "dublura": return [("rasunet", H(0.8), "linie", "sus"), ("roi", R(0.8), "doua", "dreapta")]
        case "deja": return [("rasunet", H(0.7), "v", "stanga"), ("pereche", L(0.7), "linie", "sus")]
        case "palnii": return [("palnie", N(), "linie", "sus")]
        case "scurgere": return [("palnie", N(0.8), "arc", "sus"), ("roi", R(0.8), "unda", "stanga")]
        case "lentile": return [("palnie", N(0.7), "linie", "sus"), ("rasunet", H(0.7), "arc", "dreapta")]
        case "seceri": return [("secera", A(), "linie", "sus")]
        case "cosasi": return [("secera", A(0.8), "arc", "sus"), ("roi", R(0.7), "cerc", "stanga")]
        case "recolta": return [("secera", A(0.7), "v", "sus"), ("pereche", L(0.6), "linie", "dreapta")]
        case "epave": return [("scutier", S(0.7), "linie", "sus"), ("mina", M(0.6), "arc", "sus"), ("pereche", L(0.6), "unda", "stanga")]
        case "paza": return [("secera", A(0.6), "linie", "sus"), ("tunar", T(0.7), "arc", "sus"), ("rasunet", H(0.5), "v", "dreapta")]
        case "ruina": return [("palnie", N(0.6), "linie", "sus"), ("scutier", S(0.6), "arc", "stanga"), ("kamikaze", K(0.7), "v", "sus")]
        case "bucla": return [("rasunet", H(0.6), "arc", "sus"), ("teleportat", B(0.6), "v", "sus"), ("roi", R(0.6), "doua", "stanga")]
        case "prabusire": return [("palnie", N(0.6), "linie", "sus"), ("pereche", L(0.6), "arc", "sus"), ("secera", A(0.5), "v", "dreapta")]
        case "zbor": return [("secera", A(0.6), "linie", "sus"), ("rasunet", H(0.6), "unda", "stanga"), ("kamikaze", K(0.6), "v", "sus")]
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
        201 Landfall|roi val cleste roata
        202 Heat Haze|coloane cleste lanci val
        203 Black Sand|celule mine roata sageata
        204 Shoreline Drill|asalt atelier roire baterie
        205 !Crucible|cleste lanci celule
        206 First Sparks|roi cenusari val cenusari
        207 Falling Ash|ploaie coloane cenusari lanci
        208 Mortar Line|mortiere roata ploaie celule
        209 Smokestacks|mortiere fantome ploaie asalt
        210 !Spouted Crucible|cenusari cleste zid
        211 Still Warm|jar roi jar val
        212 Second Life|jar ploaie vatra coloane
        213 Fire Walk|vatra taciuni mine jar
        214 Hot Coals|taciuni mortiere vatra asalt
        215 !Slag Crucible|jar lanci ploaie
        216 Under Pressure|presiune roi val presiune
        217 Red Needle|sirena jar presiune cleste
        218 Safety Valve|supape ploaie sirena lanci
        219 Overboil|supape taciuni sirena asalt
        220 !Grand Crucible|presiune vatra mortiere
        221 Open Doors|furnale roi furnale val
        222 Shift Change|usi jar furnale coloane
        223 Night Pour|usi sirena schimb roire
        224 Full Production|turnatorie eruptie topitorie asalt
        225 !Refinery Core|furnale supape ploaie
        226 Pipe Dream|val coloane cenusari roi
        227 Catwalk|gard jar sirena cleste
        228 Storage Tanks|supape reflex furnale lanci
        229 Crude Awakening|topitorie spital usi asalt
        230 !Drake|presiune jar cleste
        231 Loading Bay|roata val ploaie roi
        232 Leak Detection|celule sirena vatra coloane
        233 Hard Hats|zid mortiere jar furnale
        234 Flash Point|eruptie fantome turnatorie asalt
        235 !Flame Drake|usi lanci cenusari
        236 Coolant|coloane jar roi cleste
        237 Blind Corner|ambuscada presiune ploaie roire
        238 Double Shift|schimb sirena mortiere val
        239 Burn Rate|topitorie haos eruptie asalt
        240 !Winged Drake|supape testudo jar
        241 Bright Pipes|val cenusari roata sirena
        242 Rivet Rain|prisme vatra furnale lanci
        243 Black Gold|capcana usi taciuni cleste
        244 Refined Taste|turnatorie plasa schimb asalt
        245 !Elder Drake|mortiere supape fantome
        246 Quiet Valves|roi coloane jar val
        247 Tight Gauge|presiune galerie ploaie celule
        248 Steam and Steel|sirena zid eruptie vatra
        249 Last Tank Farm|topitorie turnatorie haos asalt
        250 !The Caldera|usi taciuni sirena
        251 Into the Canyon|val roi cenusari roata
        252 Hexagons|furnale coloane jar cleste
        253 Lavafall|ploaie supape lanci vatra
        254 Between Two Streams|eruptie gard taciuni asalt
        255 !Turbine|sirena cleste cenusari
        256 Updraft|roata jar val coloane
        257 Basalt Organ|mortiere presiune roire reflex
        258 Slipstream|sageata usi vatra ploaie
        259 Boiling Point|topitorie ambuscada supape asalt
        260 !Coned Turbine|furnale jar mine
        261 Red Dust|coloane cenusari cleste roi
        262 Narrow Banks|lanci sirena taciuni celule
        263 Undercurrent|schimb ploaie fantome jar
        264 Rockfall|eruptie testudo turnatorie asalt
        265 !Rotor Turbine|presiune mortiere vatra
        266 Glass Beach|val prisme roi jar
        267 Kiln Row|furnale usi coloane sirena
        268 Backdraft|supape haos ploaie lanci
        269 Deep Heat|topitorie gard eruptie asalt
        270 !Master Turbine|turnatorie jar zid
        271 Ribbon of Fire|roi cenusari roata cleste
        272 Old Flow|vatra celule presiune mortiere
        273 Crossing|usi plasa taciuni roire
        274 Canyon Mouth|eruptie turnatorie topitorie asalt
        275 !Forge Giant|schimb sirena ploaie
        276 Edge of the Star|val coloane jar roi
        277 Prominence|cenusari sirena lanci furnale
        278 Solar Wind|vatra ploaie fantome cleste
        279 Half a Sphere|turnatorie spital eruptie asalt
        280 !Cinderwing|presiune taciuni roata
        281 White Heat|roata val cenusari cleste
        282 Panel Seven|usi reflex jar coloane
        283 Magnetic Loops|supape mortiere vatra roire
        284 Overexposed|topitorie haos schimb asalt
        285 !Beaked Cinderwing|furnale ploaie lanci
        286 Corona|coloane jar val sirena
        287 Sunspot|ambuscada presiune usi celule
        288 Burning Feathers|vatra eruptie zid ploaie
        289 No Shade|turnatorie plasa topitorie asalt
        290 !Tailed Cinderwing|taciuni sirena mortiere
        291 Soft Light|roi cenusari val jar
        292 Flare Season|ploaie furnale fantome lanci
        293 Unfinished Shell|gard supape usi vatra
        294 Terminal Bloom|haos turnatorie eruptie asalt
        295 !Firebird|schimb taciuni presiune
        296 Last Cool Breath|val roata cenusari coloane
        297 Straight Into It|sirena usi mortiere jar
        298 Crown Fire|topitorie testudo vatra eruptie
        299 The Throne Road|turnatorie haos supape asalt
        300 !Solar Tyrant|eruptie taciuni furnale
        301 Soft Landing|roi val cleste roata
        302 First Mist|ceata coloane ceata lanci
        303 Something Moved|ceata celule voal roi
        304 Blind Drift|asalt voal pandele baterie
        305 !Medusa|ceata cleste lanci
        306 Jelly Drift|meduze roi meduze val
        307 Slow Dancers|meduze voal coloane banc
        308 Warm Current|curent ceata lanci banc
        309 Bloom|meduze fantome banc asalt
        310 !Crowned Medusa|curent voal cleste
        311 Soft Targets|baloane roi baloane val
        312 Hold Your Breath|baloane banc spori coloane
        313 Spore Garden|gradina ceata spori meduze
        314 Popcorn|spori voal gradina asalt
        315 !Brood Medusa|baloane curent ceata
        316 Eyes in the Fog|pandari roi pandari val
        317 Shy Company|panda meduze pandari cleste
        318 Bait|momeli baloane panda lanci
        319 Nobody Home|pandari spori momeli asalt
        320 !Elder Medusa|panda gradina voal
        321 Long Swimmers|tipari roi tipari val
        322 Figure Eight|noduri meduze tipari coloane
        323 Knotwork|noduri spori adanc ceata
        324 Everything Alive|migratie infestare recif asalt
        325 !Reef Mother|tipari panda baloane
        326 Lantern Light|val coloane meduze roi
        327 Low Tide|banc noduri ceata cleste
        328 Coral Teeth|recif lanci panda roata
        329 Slow Drag|simbioza infestare migratie asalt
        330 !Angler|momeli meduze ceata
        331 Clear Water|roata val baloane roi
        332 School Night|banc tipari voal coloane
        333 Tangled Nets|noduri pandele curent spori
        334 Feeding Hour|infestare furisare recif asalt
        335 !Fanged Angler|panda lanci tipari
        336 Drifting Home|coloane meduze roi cleste
        337 Lamp Post|pandari ambuscada spori val
        338 Soft Coral|gradina zid banc noduri
        339 Riptide|migratie haos simbioza asalt
        340 !Finned Angler|adanc baloane voal
        341 Shallows|val tipari ceata roata
        342 Glow in Hand|meduze momeli mine lanci
        343 Dark Water|furisare curent spori cleste
        344 Reef Break|recif infestare adanc asalt
        345 !Abyss Angler|noduri panda gradina
        346 Bubble Trail|roi baloane coloane val
        347 Two Lights|adanc fantome banc pandele
        348 Pressure Drop|simbioza ceata momeli celule
        349 Last Lantern|migratie furisare recif asalt
        350 !The Kraken|tipari infestare banc
        351 Inside the Body|val roi meduze roata
        352 Slow Pulse|tipari coloane voal cleste
        353 Red Corridor|zid banc noduri lanci
        354 White Cells|infestare simbioza furisare asalt
        355 !Polyp|gradina panda ceata
        356 Easy Flow|coloane val noduri roi
        357 Side Vein|curent pandele momeli meduze
        358 Clot|testudo baloane adanc cleste
        359 Fever|migratie recif haos asalt
        360 !Budding Polyp|spori tipari voal
        361 Resting Heart|roi meduze roata val
        362 Backflow|noduri pandari curent coloane
        363 Nerve Ending|furisare lanci banc celule
        364 Overgrowth|gradina infestare simbioza asalt
        365 !Branching Polyp|adanc voal baloane
        366 Thin Walls|val ceata tipari cleste
        367 Something Swallowed|momeli noduri spori roata
        368 Valve|zid panda migratie meduze
        369 Cold Sweat|furisare recif infestare asalt
        370 !Great Polyp|gradina tipari panda
        371 Breathing Room|roi coloane banc val
        372 Crossed Wires|noduri plasa ceata curent
        373 Deep Tissue|simbioza pandele adanc lanci
        374 Arrhythmic|migratie infestare furisare asalt
        375 !Twin Hearts|spori momeli tipari
        376 Quiet Blue|val meduze roi coloane
        377 Night Wings|voal noduri panda cleste
        378 Ribcage|zid gradina ceata tipari
        379 Moth Season|infestare lanci migratie asalt
        380 !Duskmoth|banc momeli spori
        381 Pale Light|roata roi baloane val
        382 Dust on Glass|pandele reflex noduri curent
        383 Under the Ribs|testudo adanc voal meduze
        384 No Exit Wound|recif furisare simbioza asalt
        385 !Masked Duskmoth|panda tipari gradina
        386 Moonlit|coloane val noduri cleste
        387 Soft Static|fantome spori banc ceata
        388 Swarm Memory|migratie roire infestare lanci
        389 Hollow Bones|simbioza haos adanc asalt
        390 !Tailed Duskmoth|momeli curent voal
        391 Last Calm Water|roi meduze val roata
        392 Bright Cells|gradina coloane tipari panda
        393 Second Heartbeat|noduri recif ceata cleste
        394 Immune Response|infestare zid furisare asalt
        395 !Moon Empress|adanc spori banc
        396 It Knows You|val voal meduze coloane
        397 Toward the Eye|migratie pandari pandele noduri
        398 Every Tentacle|simbioza adanc gradina lanci
        399 The Nebula Wakes|infestare furisare migratie asalt
        400 !The Living Nebula|recif noduri momeli
        401 Out of the Cloud|roi val roata coloane
        402 Something Pulls|cleste val lanci coloane
        403 Ship Graveyard|mine testudo val lanci
        404 Leaning Stars|asalt escorta celule baterie
        405 !Salvager|cleste roi lanci
        406 Two by Two|perechi roi perechi val
        407 Slow Waltz|dans perechi coloane cleste
        408 Counterweight|orbite dans lanci roata
        409 Ghost Fleet|epave ambuscada dans asalt
        410 !Magnetic Salvager|orbite val perechi
        411 Heard That Before|ecouri roi ecouri val
        412 Double Take|dublura perechi ecouri coloane
        413 Second Voice|deja dublura lanci ecouri
        414 Same Sky Twice|bucla deja epave asalt
        415 !Hauling Salvager|ecouri dans cleste
        416 Mind the Gap|palnii roi palnii val
        417 Drain|scurgere ecouri palnii cleste
        418 Bent Light|lentile scurgere perechi lanci
        419 Broken Hulls|ruina epave lentile asalt
        420 !Master Salvager|scurgere deja dans
        421 First Harvest|seceri roi seceri val
        422 Swinging Low|cosasi perechi seceri coloane
        423 Long Handle|recolta cosasi palnii ecouri
        424 No Survivors|prabusire paza zbor asalt
        425 !Dead Admiral|seceri lentile orbite
        426 Thin Bright Line|val coloane perechi roi
        427 Ring Road|dans cosasi ecouri cleste
        428 Grain of Dust|scurgere roire deja lanci
        429 Ten Thousand Miles|paza recolta bucla asalt
        430 !Mourner|dublura seceri roi
        431 Easy Orbit|roata val perechi roi
        432 Off Balance|orbite palnii cosasi coloane
        433 Whispers|deja fantome dublura ecouri
        434 Shear|prabusire ruina zbor asalt
        435 !Lantern Mourner|recolta scurgere cleste
        436 Quiet Lanterns|roi ecouri val coloane
        437 Falling Sideways|scurgere dans mine lentile
        438 Silver Dust|cosasi zid perechi cleste
        439 Old Debts|epave paza bucla asalt
        440 !Veiled Mourner|lentile recolta dublura
        441 Glide|val roata seceri roi
        442 Paired Knives|recolta dans lanci cosasi
        443 Hollow Bells|deja lentile spital palnii
        444 The Narrow Orbit|zbor prabusire ruina asalt
        445 !Pale Mourner|dublura orbite cosasi
        446 Ember Trail|coloane perechi val ecouri
        447 Tidal Lock|scurgere seceri deja celule
        448 All Hands Lost|epave dublura recolta palnii
        449 Inner Edge|paza zbor prabusire asalt
        450 !The Devourer|lentile cosasi dans
        451 First Gate|roi val seceri roata
        452 Arch and Echo|dublura perechi cleste ecouri
        453 Fallen Keystone|ruina cosasi dans lanci
        454 Nobody Built This|bucla prabusire paza asalt
        455 !Astrolabe|orbite palnii dublura
        456 Open Door|val coloane ecouri roi
        457 Wrong Turn|deja ambuscada scurgere cleste
        458 Stone and Shadow|testudo recolta lentile perechi
        459 Clockwork|zbor epave ruina asalt
        460 !Pointing Astrolabe|cosasi dans deja
        461 Still Hour|roata perechi roi val
        462 Second Hand|seceri orbite dublura coloane
        463 Measured Fall|scurgere zid recolta lanci
        464 Yesterday Again|bucla zbor prabusire asalt
        465 !Dialed Astrolabe|lentile cosasi orbite
        466 Long Corridor|coloane val palnii ecouri
        467 Pillars|testudo dans cosasi scurgere
        468 Bridge to Nowhere|recolta deja mine lentile
        469 The Toll|paza ruina haos asalt
        470 !Grand Astrolabe|prabusire dublura seceri
        471 Loose Stones|roi perechi val roata
        472 Borrowed Time|deja palnii seceri coloane
        473 Backwards|dublura recolta fantome scurgere
        474 The Last Arch|zbor bucla epave asalt
        475 !Time Keeper|lentile orbite cosasi
        476 Dark Shore|val roi ecouri coloane
        477 Slope|scurgere dans seceri cleste
        478 Everything Leans|recolta lentile lanci perechi
        479 Red Thread|prabusire paza bucla asalt
        480 !Obelisk|cosasi deja palnii
        481 Weightless|roi perechi roata val
        482 Light Runs Late|dublura scurgere orbite coloane
        483 Black Glass|recolta zid lentile ecouri
        484 Closer|zbor ruina prabusire asalt
        485 !Capped Obelisk|dans seceri deja
        486 Holding the Line|coloane ecouri val cleste
        487 Stretched Thin|orbite palnii cosasi lanci
        488 No Horizon|lentile recolta fantome dublura
        489 Hunger|paza epave zbor asalt
        490 !Runed Obelisk|scurgere dans bucla
        491 Last Starlight|val roi seceri perechi
        492 One Heartbeat|cosasi deja palnii coloane
        493 All the Lost Ships|epave recolta testudo ecouri
        494 Do Not Look Back|bucla prabusire paza asalt
        495 !Eternal Obelisk|lentile orbite zbor
        496 Silence|roi perechi val ecouri
        497 The Final Slope|scurgere cosasi deja cleste
        498 Every Wing|recolta zbor lentile dans
        499 Where Light Ends|prabusire bucla paza asalt
        500 !The Hollow Crown|deja seceri palnii
        """
        var r: [Int: (String, String)] = [:]; for l in t.split(separator: "\n") { let q = l.split(separator: "|"), s = q[0].firstIndex(of: " ")!; r[Int(q[0][..<s])!] = (String(q[0][q[0].index(after: s)...]), String(q[1])) }; return r
    }()
    static let bosi = ["straja", "titan", "matca", "leviatan", "secera", "gemenii", "furtuna", "neagra"], bosi2 = ["fateta", "spargator", "carabus", "candelabru", "tesatoare", "idol", "manta", "inima"]
    static let bosi3 = ["topitor", "rafinarie", "balaur", "caldera", "turbina", "urias", "pasare", "tiran"], bosi4 = ["clopot", "recif", "undita", "calmar", "polip", "inimi", "molie", "nebuloasa"], bosi5 = ["salvator", "amiral", "bocitor", "devorator", "astrolab", "ceasornic", "obelisc", "goala"], lumi = [bosi, bosi2, bosi3, bosi4, bosi5]
    /// Lumea 5: la câte secunde vine o maree. Primul nivel după boss este liniștit, apoi atracția se întețește spre următorul.
    static func maree(_ n: Int) -> Double? { guard n > 400, n <= 500 else { return nil }; let l = n - 400; if l % 5 == 0 { return l % 10 == 0 ? 13 : nil }; let k = l == 1 ? 0 : [14.0, 12, l % 25 < 12 && l > 5 ? 0 : 11, 9][(l - 1) % 5]; return k > 0 ? k : nil }
    /// Lumea 4: câți nori de gaz plutesc. Aer curat după boss și din când în când pe parcurs; ceață deasă înaintea lui.
    static func nori(_ n: Int) -> Int? { guard n > 300, n <= 400 else { return nil }; let l = n - 300, k = n % 5 == 0 ? l / 10 % 2 : l == 1 ? 0 : [1, 2, l % 25 < 12 && l > 5 ? 1 : 2, 3][(l - 1) % 5]; return k > 0 ? k : nil }
    /// Lumea 3: la câte secunde vine un val de căldură. După boss rar, apoi tot mai des; uneori deloc, ca să se vadă inamicii.
    static func caldura(_ n: Int) -> Double? { guard n > 200, n <= 300 else { return nil }; let l = n - 200; if l % 5 == 0 { return l % 10 == 0 ? 15 : nil }; let k = [15.0, 13, l % 25 < 12 && l > 5 ? 0 : 12, 10][(l - 1) % 5]; return k > 0 ? k : nil }
    /// Lumea 2: câte cristale plutesc. După boss unul singur, apoi din ce în ce mai multe până la următorul; uneori niciunul.
    static func cristale(_ n: Int) -> Int? { guard n > 100, n <= 200 else { return nil }; let l = n - 100, k = n % 5 == 0 ? 1 + l / 10 % 2 : [1, 2, l % 25 < 12 ? 0 : 2, 3][(l - 1) % 5]; return k > 0 ? k : nil }

    /// Ciorna: șabloanele pe rând, iar dacă e nevoie de mai multe grupuri, încă o dată, dinspre cealaltă parte și ceva mai pline.
    static func ciorna(_ n: Int, grupuri G: Int) -> Nivel {
        let (nume, s) = lista[n]!, g = n <= 100 ? pow(Double(n - 6) / 94, 0.7) : min(n > 400 ? 0.76 : 0.72, 0.45 + 0.1 * Double((n - 1) / 100)) + 0.45 * pow(Double((n - 1) % 100) / 99, 0.8) * (n > 200 ? 0.9 : 1), sef = n % 5 == 0, k = (n - 1) % 100 / 25, B = lumi[(n - 1) / 100], treapta = (n - 1) % 25 / 5; var V: [Val] = [], z = Zar(UInt64(n) &* 104729 &+ 7)
        let ids = s.split(separator: " ").map(String.init)
        for i in 0..<30 { if i >= (sef ? 3 : 4) && V.count >= G { break }; let id = ids[(i + i / ids.count) % ids.count]; for (j, q) in sablon(id, g).enumerated() {
            let c = V.count, inv = z.below(2) == 0; let intrare = !inv ? q.3 : q.3 == "stanga" ? "dreapta" : q.3 == "dreapta" ? "stanga" : q.3
            V.append(Val(tip: q.0, nr: min(26, Int((Double(q.1) * (i >= ids.count ? 1.12 : 1)).rounded())), forma: q.2, intrare: intrare, y: ["tunar", "scutier", "reparator", "prisma", "cuptor", "cazan", "palnie", "secera"].contains(q.0) ? 204 : q.0 == "mina" ? 178 : [186.0, 192, 198][z.below(3)], plonjeu: (((n > 200 ? 2.0 : 2.3) - 0.9 * g - 0.08 * Double(min(i, 7))) * 100).rounded() / 100, pana: c == 0 ? 0 :  j > 0 ? 10 + Int(8 * g) : 4 + min(i, 5) + Int(6 * g)))
        } }
        let id = !sef ? nil : treapta == 4 ? B[k * 2 + 1] : B[k * 2] + (treapta == 0 ? "" : "\(treapta + 1)")
        return Nivel(nr: n, nume: nume.replacingOccurrences(of: "!", with: ""), valuri: V, boss: id, viata: 1, foc: 1, timp: 60, prada: n % 5 == 1 ? 1.4 : nil, cristale: cristale(n), caldura: caldura(n), nori: nori(n), maree: maree(n))
    }
    struct Masurat { var reusit = 0.0, timp = 0.0, stele = 0.0, curat = 0.0 }
    /// Joacă nivelul de `m` ori, cu echipamentul pe care îl are de obicei un jucător ajuns acolo.
    static func proba(_ v: Nivel, _ f: Robot.Fel, _ m: Int, _ E: [[Echipare]], _ s0: Int = 0, slab: Bool = false) -> Masurat {
        let c = Catalog.comun.cu(niveluri: [v]); var r = Masurat(), T: [Double] = []
        for k in 0..<m { var e = E[k % E.count][min(v.nr, 500) - 1]; if slab { e.damage /= 2; e.atac /= 2; e.viata /= 2; e.armaTreapta /= 2 }; let q = Robot.joaca(nivel: v.nr, f, seed: UInt64(k + 1 + s0), echipare: e, cat: c); if q.victorie { r.reusit += 1; T.append(q.timp); if q.faraLovitura { r.curat += 1 } }; r.stele += Double(q.stele) }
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
        for k in 0..<(n > 200 ? 24 : 16) {
            let m = proba(v, .mediu, 20, E, k * 7), c = abs(log(m.timp / t.timp)) * 2 + abs(m.reusit - t.reusit) * 1.5
            if c < cost { cost = c; bun = v }; if c < 0.16 { break }
            // întâi durata, din viață; apoi greutatea, din ritmul focului. Un nivel prea greu nu are voie să fie și lung.
            v.viata = min(sus, max(jos, v.viata * pow(max(0.6, min(1.7, t.timp / m.timp)), m.reusit < 0.4 ? 1.4 : 1.1) * (m.reusit < t.reusit - 0.2 ? 0.92 : 1))); v.foc = min(n > 200 ? 3.2 : 2.3, max(0.7, v.foc * (1 + (m.reusit - t.reusit) * (n > 100 ? 1.1 : 0.45))))
            // de la un punct focul mai des nu mai înseamnă mai greu: proiectilele devin mai iuți, pe aceleași drumuri
            if n > 200, m.reusit > t.reusit + 0.05, v.foc > 2.2 { v.iute = min(1.7, (v.iute ?? 1) + 0.08) } else if m.reusit < t.reusit - 0.1, let q = v.iute { v.iute = q > 1.1 ? q - 0.06 : nil }
        }
        // proba finală este cea din raport, cu alte semințe; cât timp nu o trece, nivelul se mai înmoaie
        for _ in 0..<8 { let (ok, m) = proba2(bun, E); if ok { break }; if m.timp < (sef ? 58 : 34) { bun.viata *= 1.06 } else { bun.viata *= 0.94 }; bun.foc = max(0.7, bun.foc * 0.93); if let q = bun.iute { bun.iute = q > 1.1 ? q - 0.05 : nil } }
        if let q = bun.iute { bun.iute = (q * 100).rounded() / 100 }; bun.viata = (bun.viata * 100).rounded() / 100; bun.foc = (bun.foc * 100).rounded() / 100; bun.timp = (proba(bun, .bun, 15, E).timp * 1.25).rounded(); return bun
    }
    /// Un nivel este bun dacă poate fi terminat de oricine cu răbdare, nu este nici imposibil, nici gratuit.
    static func verifica(_ v: Nivel, _ E: [[Echipare]], _ m: Int = 24) -> (String, Bool) {
        let a = proba(v, .incepator, m, E, 100), b = proba(v, .mediu, m, E, 200), c = proba(v, .bun, m, E, 300), s = proba(v, .bun, m, E, 400, slab: true), sef = v.boss != nil, major = v.nr % 25 == 0
        let ok = b.reusit >= (major ? 0.45 : sef ? 0.55 : 0.70) && c.reusit >= (major ? 0.6 : 0.75) && a.reusit >= (major ? 0.04 : sef ? 0.12 : 0.35) && s.reusit > 0.04 && (v.nr <= 5 || b.timp >= (sef ? 55 : 32) && b.timp <= (sef ? 125 : 62)) && (v.nr <= 5 || c.curat < 0.95)
        return (String(format: "%3d %@ grupuri %2d viață %5.2f foc %4.2f iute %4.2f  începător %3.0f%%  mediu %3.0f%% %3.0f s  bun %3.0f%% %3.0f s  jumătate din trepte %3.0f%%  stele %.1f %@", v.nr, v.nume.padding(toLength: 18, withPad: " ", startingAt: 0), v.valuri.count, v.viata, v.foc, v.iute ?? 1, a.reusit * 100, b.reusit * 100, b.timp, c.reusit * 100, c.timp, s.reusit * 100, b.stele, ok ? "" : "  <<<"), ok)
    }
    private static func proba2(_ v: Nivel, _ E: [[Echipare]]) -> (Bool, Masurat) { var q = v; q.viata = (v.viata * 100).rounded() / 100; q.foc = (v.foc * 100).rounded() / 100; return (verifica(q, E).1, proba(q, .mediu, 24, E, 200)) }
    static func echipamente() -> [[Echipare]] { (1...5).map { Simulare.echipamente(seed: UInt64($0), la: 500) } }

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
