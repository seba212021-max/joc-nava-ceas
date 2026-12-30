# MISIUNE: joc cu navă spațială pentru Apple Watch, controlat din Digital Crown

Salvează acest text în repo ca `SPEC.md` înainte de orice altceva și recitește-l la începutul fiecărei etape.

## 1. Goalul final

Vreau un shooter spațial în care **rotesc Digital Crown și nava alunecă perfect sub degetul meu**, trage singură, iar o atingere pe ecran declanșează o ultimată spectaculoasă. Structura de joc este clasică: nava jos, inamicii vin de sus. **Aspectul nu este retro.** Trebuie să arate ca un joc modern, premium: metal care reflectă, lumini care cad pe navă, plasmă, explozii cu volum, planete cu atmosferă.

Priorități, în această ordine:

1. **Controlul din coroană** este imediat, precis și plăcut. Dacă nu este, nimic altceva nu contează.
2. **Nava este vedeta.** Mișcarea, tragerea, transformarea și ultimatele ei sunt cele mai satisfăcătoare animații din joc.
3. **Grafică foarte avansată la rezoluția nativă, 416 × 496 px, cu 60 FPS constant.**
4. **Două moduri:** Cariera, cu 5 lumi × 100 de niveluri și boss la fiecare 5 niveluri, și Endless, cu trofee și recompense exclusive. O economie completă le leagă.
5. Se instalează cu Apple ID gratuit, se reînnoiește la 7 zile fără pierderea progresului și poate fi unit ulterior cu celelalte jocuri ale mele.

Este un proiect personal, într-un repo public. Nave, inamici, nume, sunete și muzică originale; nimic copiat din alte jocuri. Titlu de lucru: „Coroana Stelară”. ~~Interfața este în română, cu diacritice.~~ **Interfața este în engleză** (cerut pe 30 decembrie 2026); titlul afișat: „Stellar Crown”.

## 2. Cum lucrezi

- Ia singur deciziile tehnice și notează-le în `DECISIONS.md`. Întreabă-mă doar ce numai eu pot ști sau testa.
- Lucrează pe etapele din secțiunea 13. La fiecare: teste, commit, push, CI verde, `PROGRESS.md` la zi.
- **Sunt plecat și nu pot testa pe ceas acum.** Nu te bloca: continuă, marchează „netestat pe ceas” și adună testele mele în `TESTE-ACASA.md`.
- Fără butoane care nu fac nimic, `TODO`-uri sau grafică provizorie într-o etapă declarată gata.
- Verifică API-urile watchOS în documentația Apple și prin compilare, nu din memorie.
- Dacă ceva nu se poate, arată-mi dovada și cea mai apropiată alternativă.

## 3. Dispozitivul și tehnologia

- Apple Watch Series 10, 46 mm: 416 × 496 px, adică 208 × 248 pt la @2x, OLED, colțuri rotunjite, cip S10.
- **SpriteKit în SwiftUI, prin `SpriteView`**, cu 60 setat explicit. Metal direct și RealityKit nu sunt disponibile pe watchOS, iar SceneKit este depreciat.
- `SKShader` este disponibil pe watchOS. Folosește shadere mici, compilate în ecranul de încărcare, niciodată în timpul luptei.
- Obiectele sunt modelate în 3D în Blender (`bpy`, headless) și exportate ca sprite-uri cu hărți de lumină. Imaginile finale stau în repo; build-ul nu are nevoie de Blender.
- `StelarCore`: pachet Swift pur, determinist, fără UI, testabil cu `swift test` și pe Linux. Conține reguli, valuri, arme, economie, salvare. Simulare cu pas fix de 60 Hz și interpolare la randare.
- Datele (nave, arme, inamici, boși, niveluri) stau în JSON validat de teste.

## 4. Controlul

### Digital Crown

- Rotirea mută nava stânga–dreapta. Folosește `digitalCrownRotation` cu `isContinuous: true` și lucrează cu **diferența** dintre citiri, corectată la trecerea capetelor. Poziția navei se limitează la marginile ecranului. Așa, când schimbi sensul la margine, nava răspunde imediat, fără cursă moartă.
- Mișcare 1:1 la rotire lentă, pentru precizie; accelerare progresivă la rotire rapidă. Pornire: toată lățimea ecranului în aproximativ o jumătate de rotație. Valorile stau în configurare.
- Răspunsul apare în cel mult 2 cadre de la primirea evenimentului. **Poziția reală urmează coroana direct; doar aspectul are inerție**: înclinare, flăcări, coadă de lumină. Nu amortiza poziția ca să pară lină.
- Dezactivează haptic-ul implicit al coroanei în luptă și ascunde indicatorul ei de derulare.
- Focusul coroanei rămâne pe joc și se recapătă după pauză, meniu sau ridicarea mâinii.
- Setări: sensibilitate în 5 trepte, sens inversat, mâna stângă sau dreaptă. La prima pornire, un mic exercițiu de 10 secunde alege sensul natural pentru mine.
- În meniuri, coroana derulează și alege.

### Ecranul

- **O atingere oriunde = ultimata.** Fără drag, fără joystick, fără al doilea deget.
- O atingere făcută cu cel mult 0,3 s înainte de încărcare se memorează și se execută la timp. Una făcută prea devreme dă un semn vizual și haptic scurt.
- Pauza: zonă mică în colțul din stânga sus, separată clar de ultimată. Coborârea mâinii pune pauză automat; revenirea are numărătoare de 2 secunde.
- **Nava trage singură**, continuu.

## 5. Lupta

- Nava stă jos, la aproximativ 20% din înălțime. Inamicii apar de sus, în formații care se mișcă, plonjează și se regrupează.
- Nivel normal: 35–60 s, 3–5 valuri. Boss: 60–120 s. Un nivel încape într-o pauză scurtă.
- Pe ecran: cel mult 14 inamici mici și 30 de proiectile inamice. Ecranul este îngust; fiecare pericol are un spațiu real de scăpare.
- **Lizibilitate înaintea efectelor.** Proiectilele inamice au mereu un nucleu alb și un contur cald, rezervat lor. Nicio explozie nu le acoperă. Zona de lovire a navei este mai mică decât desenul ei.
- Orice atac puternic este anunțat minimum 0,6 s, prin formă și lumină.
- Viață: 3 puncte la început, plus un scut care se reface. După o lovitură, 1,2 s de invulnerabilitate.
- Trecerea razantă pe lângă un proiectil încarcă ultimata și dă o scânteie, un sunet și un haptic fin.
- Serie de distrugeri fără lovitură primită: multiplicator de monede până la ×3.
- Bonusuri care cad în luptă: tragere rapidă, dublă, scut, magnet. Cel mult unul nou la 12 secunde.

**Inamici:** minimum 24 de tipuri, câte 4 principale pe lume plus câțiva comuni: roi, tunar, scutier, kamikaze, mină, reparator, teleportat, divizor. Fiecare se recunoaște după siluetă și mișcare, nu doar după culoare.

## 6. Modurile de joc

Ecranul principal arată nava mea și două intrări mari, alese cu Digital Crown: **Cariera** și **Endless**, plus Hangarul. Monedele, navele și upgrade-urile sunt comune ambelor moduri.

### 6.1 Cariera: 5 lumi, câte 100 de niveluri

| Lume | Peisaj | Lumină și reflexii | Mecanică specifică |
|---|---|---|---|
| 1. Orbita Albastră | planetă cu oceane, atmosferă, stații orbitale | soare rece, reflexii albastre pe carenă | introducere, formații clare |
| 2. Centura de Cristal | asteroizi și cristale uriașe | refracții, sclipiri colorate | cristale care reflectă proiectilele |
| 3. Forja Solară | suprafața unei stele, rafinării, lavă | lumină portocalie de jos, erupții | valuri de căldură anunțate, zone sigure |
| 4. Nebuloasa Vie | nori de gaz, creaturi bioluminiscente | violet și turcoaz, lumină pulsatorie | ceață, inamici care apar din nori |
| 5. Orizontul Negru | gaură neagră, epave, inel de materie | lumină curbată, contrast maxim | gravitație ușoară care trage nava lateral |

- Peisajul se schimbă la fiecare 25 de niveluri: 4 zone pe lume, 20 în total, cu decor și lumină vizibil diferite.
- Fundalul are minimum 4 straturi cu paralaxă și evoluează în timpul nivelului.
- **Boss la nivelurile 5, 10, 15 … 100.** Sunt 20 pe lume, 100 în total.
  - La 25, 50, 75 și 100: **boși majori unici**, 20 în total, cu 3 faze, piese care se rup și intrare proprie. Cel de la 100 schimbă regulile lumii și deschide lumea următoare.
  - La celelalte: 4 familii de boși pe lume, fiecare cu 4 evoluții. O evoluție adaugă un atac și o piesă nouă, nu doar viață.
- Nivelurile normale se compun din șabloane de valuri făcute de tine, cu semințe fixe. Același nivel este identic la fiecare încercare.
- Niciun nivel nu este generat și livrat fără să fie jucat de robotul de test (secțiunea 12).
- Un lucru nou la cel mult 5 niveluri. Curba are respirații: după boss, un nivel mai ușor, cu multă pradă.
- 3 stele pe nivel: terminat, fără lovitură, sub timp sau cu serie mare. Nivelurile se pot rejuca.

### 6.2 Endless: până unde reziști

Se deschide după nivelul 10 din Carieră. O singură viață de navă, valuri fără sfârșit, scor. Boss la fiecare 5 valuri. Peisajul trece prin lumile deja deschise.

**Înainte de start apare camera trofeului.** Este un moment important, nu un text:

- În centru, pe un piedestal reflectorizant, stă **următorul trofeu**, modelat 3D și luminat dramatic. Îl rotesc din Digital Crown.
- Sub el: scorul de atins, recordul meu și un inel de progres. Lângă el, **recompensa exclusivă**, vizibilă ca hologramă animată.
- Trofeele câștigate strălucesc, următorul este semi-transparent. O atingere pornește jocul.

**În timpul rundei:** o linie subțire arată cât mai am până la trofeu. La 90% muzica și lumina cresc. Când ating scorul, trofeul se aprinde pe ecran cu o animație de cel mult 1 secundă, fără să oprească lupta, iar runda continuă spre următorul. **Recompensa este salvată imediat**, chiar dacă pierd sau se închide aplicația.

**După rundă:** recordul nou, scorul, monedele și cât a lipsit până la următorul trofeu. O atingere pornește din nou.

| Trofeu | Scor inițial de calibrat | Recompensă exclusivă, imposibil de cumpărat |
|---|---|---|
| Bronz | 10.000 | coadă de lumină „Jar” |
| Argint | 25.000 | vopsea „Mercur”, cu metal lichid |
| Aur | 60.000 | **ultimata „Ecou”**: repetă ultimele 3 secunde de tragere |
| Safir | 120.000 | animație de distrugere „Cristalizare” |
| Rubin | 220.000 | **arma „Coasa”**: lamă de energie care se întoarce |
| Smarald | 400.000 | dronă de companie, cu personalitate |
| Ametist | 700.000 | **nava „Fantoma”**, cu corp semi-transparent |
| Obsidian | 1.200.000 | **ultimata „Eclipsă Totală”**, 1 folosire |
| Diamant | 2.000.000 | vopsea animată „Auroră”, pentru orice navă |
| Coroana Infinită | 3.500.000 | **nava „Infinitul”** și o temă nouă pentru hangar |

- Obiectele exclusive sunt puternice și diferite, dar nu fac inutile navele cumpărate. Sunt în plus față de cele din secțiunea 7.
- Scorul: distrugeri × serie, treceri razante, boși, valuri fără lovitură. Îndemânarea contează mai mult decât upgrade-urile: la aceeași navă, un jucător bun face de cel puțin 4 ori scorul unui începător.
- După fiecare 5 valuri aleg 1 din 3 puteri valabile doar în runda aceea: rotesc coroana, ating. Minimum 24 de puteri, cu combinații care merită descoperite.
- Dificultatea crește continuu și corect: mai multe tipare și combinații, nu inamici cu viață infinită. Rundă tipică: 3–8 minute.
- Tabel local cu cele mai bune 10 runde și o provocare zilnică generată din dată, fără internet.
- Runda întreruptă se păstrează și poate fi continuată.

## 7. Nave, arme și ultimate

### Nave: 12, toate obținute doar jucând

Valorile sunt puncte de plecare, relative la prima navă. Le ajustezi cu simulatorul de economie.

| Navă | Damage | Viteză atac | Viață | Particularitate |
|---|---|---|---|---|
| Scânteia | 1,0 | 1,0 | 3 | echilibrată, de început |
| Viespea | 0,8 | 1,6 | 2 | foarte rapidă |
| Berbecul | 1,8 | 0,65 | 5 | lovituri grele |
| Prisma | 1,1 | 1,1 | 3 | proiectile care se despart |
| Umbra | 1,3 | 1,2 | 2 | trecerea razantă încarcă dublu |
| Roiul | 0,9 | 1,3 | 3 | 2 drone însoțitoare |
| Forja | 2,2 | 0,8 | 4 | lasă foc pe țintă |
| Bastionul | 1,5 | 1,0 | 6 | scut care reflectă |
| Fulgerul | 1,4 | 1,8 | 3 | descărcări în lanț |
| Cometa | 2,4 | 1,2 | 3 | damage mai mare în mișcare |
| Eclipsa | 2,8 | 1,3 | 4 | atrage monedele și proiectilele slabe |
| Coroana | 3,2 | 1,7 | 5 | finală; se transformă la ultimată |

Fiecare navă are siluetă, flăcări, sunet și animație de tragere proprii. Se îmbunătățește în 20 de trepte la damage, viteză de atac, viață și magnet. **La treptele 5, 10, 15 și 20 nava se schimbă vizibil**: tunuri noi, aripi, lumini.

### Arme principale: 8, se pot schimba pe orice navă

Impuls, evantai, laser continuu, rachete ghidate, plasmă grea, arc electric, bumerang, tun gravitațional. Fiecare este clar mai bună într-o situație; niciuna nu este cea mai bună peste tot.

### Ultimate: 10, de două feluri

- **Cu reîncărcare:** se pot folosi mereu, dar au cooldown.
- **Cu încărcături:** mult mai puternice, cel mult 3 folosiri pe nivel.

| Ultimată | Tip | Bază | Efect |
|---|---|---|---|
| Rază Nova | cooldown | 18 s | fascicul gros timp de 2 s |
| Salvă | cooldown | 12 s | 24 de rachete ghidate |
| Puls | cooldown | 10 s | șterge proiectilele din jur |
| Timp Rece | cooldown | 22 s | inamicii încetinesc 3 s |
| Dublura | cooldown | 25 s | o copie de lumină trage 6 s |
| Singularitate | 3 folosiri | – | trage inamicii la centru și explodează |
| Ploaie de Meteori | 3 folosiri | – | lovituri pe tot ecranul |
| Lancea Solară | 2 folosiri | – | damage uriaș pe o coloană |
| Fenix | 1 folosire | – | te readuce la viață cu explozie |
| Supernova | 1 folosire | – | curăță ecranul, rănește greu bossul |

Upgrade-urile scad reîncărcarea cu cel mult 40% sau adaugă o încărcătură, **fără să depășească 3**. Echipez o navă, o armă și o ultimată înainte de nivel, cu previzualizare animată.

### Economia completă

Prețurile de mai jos au fost verificate cu un model simplu: cine joacă toată Cariera, cu ceva Endless, câștigă aproximativ **2,47 milioane de monede**. Toate deblocările costă 1,19 milioane, adică în jur de jumătate; restul merge în upgrade-uri. Nu pot maximiza totul, deci alegerile contează. Păstrează proporțiile; valorile finale le reglează robotul și simulatorul.

**Monedele: de unde vin**

- `n` = nivelul global, de la 1 la 500. Recompensa de bază = `80 × (1 + n/12)`.
- Boss: ×3. Boss major (25, 50, 75, 100): ×8.
- Stelele și seriile dau în medie ×1,4 peste bază. Modelul presupune +25% din rejucări și Endless.
- Rejucare: 40% din bază, iar stelele noi se plătesc integral. Endless plătește pe val, la nivelul meu de carieră, și scade după 10 minute de rundă, ca să nu devină o metodă de adunat bani.
- Înfrângere: păstrez monedele adunate, minimum 50%.
- Realizări și provocarea zilnică: bonusuri mici.

**Cristalele** vin doar din boșii majori (1–3), realizări și trofee. Cumpără vopsele, cozi de lumină și efecte. Nu cumpără putere.

**Deblocări** (monede), în ordinea navelor și armelor din tabele

| Nr. | Navă | Armă | Ultimată |
|---|---|---|---|
| 1 | gratuit | gratuit | gratuit |
| 2 | 1.500 | 1.200 | 1.000 |
| 3 | 4.500 | 4.000 | 3.000 |
| 4 | 10.000 | 11.000 | 7.500 |
| 5 | 19.000 | 25.000 | 16.000 |
| 6 | 32.000 | 47.000 | 30.000 |
| 7 | 50.000 | 80.000 | 50.000 |
| 8 | 75.000 | 120.000 | 75.000 |
| 9 | 105.000 | – | 105.000 |
| 10 | 140.000 | – | la nivelul 400 |
| 11 | 180.000 | – | – |
| 12 | la nivelul 500 | – | – |

Prima ultimată apare cam la nivelul 8, prima armă la 14, prima navă la 20, adică după aproximativ 25 de minute. Apoi vine ceva nou la 10–35 de niveluri.

**Upgrade-uri**

| Ce | Trepte | Cost pentru treapta `k` | Exemplu |
|---|---|---|---|
| Navă: damage, viteză atac, viață, magnet | 20 fiecare | `(30 + 12·t) × k^1,35`, `t` = 0 pentru prima navă, 11 pentru ultima | prima navă: 30 → 1.710; complet: 61.720 |
| Armă | 10 | `150 × k^1,5` | 150 → 4.740; complet: 21.390 |
| Ultimată: reîncărcare, încărcătură, putere | 5 | `400 × k^1,7` | 400 → 6.170; complet: 14.680 |

- Efectul pe treaptă scade puțin spre final, ca primele trepte să se simtă imediat. Viteza de atac are limită, ca să rămână lizibilă.
- Pot vinde upgrade-urile unei nave pentru 80% din cost, ca să nu fiu pedepsit pentru o alegere greșită.
- O navă nouă, fără upgrade-uri, este cel puțin la fel de bună ca precedenta la jumătate din trepte.
- Damage-ul navelor și viața inamicilor cresc împreună. Un nivel nu devine imposibil fără upgrade-uri maxime și nici trivial cu ele.

**Magazinul, în Hangar**

- Trei secțiuni: nave, arme, ultimate. Coroana derulează, atingerea deschide.
- Fiecare obiect se vede în acțiune, în 3 secunde de tragere reală, cu bare comparate cu cel echipat și cu preț clar.
- Lângă un obiect prea scump scrie cât mai am, nu doar „insuficient”.
- Cumpărarea cere o confirmare și are animație: nava coboară pe platou, luminile se aprind pe rând.
- După un nivel, dacă îmi permit ceva nou, apare un singur semn discret spre Hangar.
- Tranzacțiile sunt atomice: nu pot pierde monede și nici cumpăra de două ori.

Fără cumpărături reale, reclame, energie sau timp de așteptare. După 3 înfrângeri la rând, jocul oferă un ajutor discret, pe care îl pot refuza.

## 8. Animațiile navei: inima jocului

Tratează nava ca pe un personaj. Toate stările se amestecă lin, fără salturi.

- **În repaus:** plutește ușor, reactoarele respiră, luminile pulsează.
- **La mișcare:** se înclină în viraj, cu minimum 17 cadre de rotație reală randate în 3D. Aripile și flapsurile reacționează, flăcările se apleacă în sens opus, coada de lumină se curbează. La oprire, o mică revenire elastică.
- **La tragere:** recul pe fiecare tun, flash care luminează carena, încălzirea țevilor, tuburi sau scântei. Ritmul se simte în animație, chiar și la viteză mare de atac.
- **La trecere razantă:** scânteie pe marginea aripii și o clipă de încetinire foarte fină.
- **La lovitură:** scutul se vede ca o suprafață care ondulează din punctul de impact. La viață mică: panouri crăpate, fum, scântei, lumini care pâlpâie.
- **La ultimată,** în 4 timpi: adunare de energie (0,15 s), pauză de impact (0,06 s), descărcare, stingere. Nava se deschide mecanic, piesele se rearanjează, lumina ei schimbă toată scena. Fiecare ultimată are coregrafie proprie.
- **La upgrade:** piesele noi zboară din afara ecranului și se fixează pe carenă, cu clic și haptic.
- **Intrarea în nivel, victoria și distrugerea** au fiecare animație proprie, de cel mult 1,5 s, care se poate sări.
- **Hangar:** nava se rotește din Digital Crown pe un platou reflectorizant, cu minimum 48 de cadre pe tură.

Impactul se construiește din mai multe lucruri simultane: flash scurt, oprire de 2–4 cadre la distrugeri mari, tremur mic al camerei, resturi, undă, sunet, haptic. Oprirea nu blochează niciodată controlul din coroană. Distrugerile mici primesc puțin, cele mari mult; altfel totul devine zgomot.

### 8.1 Completare: animații foarte clean și responsive

**Responsive**

- Orice acțiune are un răspuns vizibil în cel mult 2 cadre: coroană, ultimată, butoane, meniuri.
- Ultimata începe vizual imediat ce ating ecranul. Adunarea de energie face parte din răspuns, nu este o așteptare.
- Orice animație poate fi întreruptă de următoarea acțiune și continuă din poziția curentă, fără salt sau resetare.
- Nicio animație nu blochează controlul navei. În meniuri pot apăsa înainte să se termine tranziția.
- Tranzițiile din meniuri durează 0,15–0,25 s.

**Clean**

- O singură mișcare principală odată; restul o susțin discret.
- Curbe de mișcare consecvente în tot jocul, definite într-un singur loc. Fără mișcare liniară, tremur sau reveniri elastice exagerate.
- Efectele au început, vârf și final clar. Dispar repede și nu lasă fum sau particule care încarcă ecranul.
- Puține particule, dar frumoase și bine sincronizate. Nava și proiectilele rămân mereu clare.
- Sunetul, haptic-ul și lumina pornesc în același cadru cu impactul.

**Verificare**

- Pentru tragere, viraj, lovitură, ultimată și distrugere, exportă cadrele una câte una și caută salturi, cadre duble, margini tăiate și poziții greșite.
- Testează combinațiile: viraj brusc în timpul ultimatei, lovitură în timpul virajului, două explozii simultan.
- Repară tot ce găsești înainte să-mi arăți rezultatul.

## 9. Grafica: foarte avansată, nu retro

**Interzis:** pixel art, sprite-uri plate, contururi groase de desen animat, forme geometrice simple cu glow, fundal negru cu puncte albe.

**Direcție:** ilustrație SF modernă, cu metal vopsit, sticlă, plasmă și lumină volumetrică.

### Lumina și reflexiile

watchOS nu ne dă ray tracing și nici Metal direct. Obținem același efect vizual astfel:

1. **Hărți reale din Blender.** Pentru navă, boși și inamicii mari exporți culoare, normale, emisie și o mască de metal/rugozitate, la dimensiunea exactă în pixeli, din render la 4×.
2. **Un shader de lumină comun:** lumina lumii, plus cel mult 2 lumini dinamice apropiate (tunuri, explozii, ultimată). Când o explozie este în stânga, partea stângă a navei se luminează.
3. **Reflexii pe metal:** hartă de mediu mică pentru fiecare lume, citită după normală și înclinarea navei. Reflexia alunecă pe carenă când virezi. Fresnel pe margini și pe cabină.
4. **Reflexii în decor:** inele, cristale, stații și platoul din hangar reflectă nava și exploziile prin copii oglindite, estompate dinainte.
5. **Bloom fără post-procesare pe tot ecranul:** halouri pregătite dinainte, în strat aditiv, sincronizate cu emisia.
6. **Distorsiuni:** undele de șoc, căldura și gaura neagră se fac cu shader doar pe zona de fundal afectată. Dacă nu încap în buget, folosești cadre randate dinainte.
7. **Volum:** nori, fum și explozii simulate sau modelate în Blender, exportate ca secvențe de 24–40 de cadre, cu iluminare din interior.

### Calitate

- OLED: negru adevărat, culori intense și detalii în zonele închise, nu gri peste tot.
- Fiecare lume are paletă și direcție de lumină proprii. Nava pare că aparține locului.
- Totul la rezoluție nativă: fără sprite-uri mărite, margini neclare sau tremur la mișcare lentă. Fără benzi în gradienți; adaugă granulație fină.
- Interfața este din sticlă și lumină, minimală: viață, ultimată, bara bossului. Inelul ultimatei este lângă navă, ca să nu-mi mut privirea.

**Autocritică obligatorie:** pentru fiecare set te uiți la capturi la mărimea reală și mărite de 3×. Întreabă-te: pare retro sau ieftin? reflexia se mișcă? lumina exploziei cade pe navă? văd proiectilele în cel mai aglomerat moment? Note de la 1 la 10 la material, lumină, siluetă, mișcare și lizibilitate; refaci tot ce este sub 8.

## 10. Sunet și haptic

- Muzică originală pe straturi, care crește cu intensitatea și se schimbă la boss. Câte o temă pe lume.
- Sunete stratificate, cu variații mici de ton, ca să nu obosească. Totul se poate opri; respectă modul silențios.
- Haptic printr-un singur modul cu priorități: ultimată, boss, lovitură, trecere razantă. Nu la fiecare proiectil; watchOS cere pauze între vibrații, iar excesul consumă bateria.

## 11. Performanța: 60 FPS

- Buget: 16,6 ms pe cadru; cel mult 8 ms CPU în cel mai greu moment al unei lupte cu boss.
- Ținte: sub 40 de draw calls, sub 350 de noduri, sub 200 MB memorie. Verifică pe ceas memoria disponibilă.
- Atlasuri de cel mult 2048 × 2048, grupate după ordinea de desenare. Se încarcă doar lumea curentă; următoarea se pregătește în meniu.
- Fără `SKEffectNode`, `SKLightNode`, `SKPhysics` sau `SKShapeNode` în luptă. Coliziunile sunt cercuri și capsule în `StelarCore`.
- Pooling pentru proiectile, particule, texte și monede. Zero alocări în bucla de luptă.
- Suprafețele transparente mari sunt cel mai mare risc. Limitează suprapunerea lor la aproximativ 3 ecrane întregi pe cadru.
- **Calitate adaptivă**, dacă FPS-ul scade sub 58 timp de 1 secundă: mai puține particule, apoi distorsiuni, apoi straturi de fundal, apoi a doua lumină dinamică. Rezoluția, controlul, proiectilele și animația navei nu se reduc.
- Test ascuns în joc: 3 minute de luptă automată în scena cea mai grea, cu FPS mediu, p95, p99, cadre pierdute, memorie, stare termică și PASS/FAIL. PASS = medie de cel puțin 59 FPS și sub 1% cadre peste 20 ms. Plus o variantă de 10 minute pentru încălzire.
- Test de control: afișează timpul dintre evenimentul coroanei și cadrul în care se mută nava.

Simulatorul nu dovedește performanța. Până la rezultatul de pe ceasul meu scrii „60 FPS nedovedit”.

## 12. Teste

- Unitare: arme, ultimate, cooldown, limita de 3 folosiri, coliziuni, monede, stele, salvare, migrare și recuperare.
- Coroana: rotire la margine, schimbare de sens, trecere peste capete, rotire foarte rapidă, pierdere și recăpătare de focus.
- **Robot de joc** cu 3 niveluri de îndemânare și timp de reacție uman (250 ms). Joacă toate cele 500 de niveluri și raportează rata de reușită, durata, damage-ul și monedele. Orice nivel imposibil, trivial sau prea lung se corectează.
- Verificare automată că fiecare tipar de proiectile lasă un spațiu prin care încape nava.
- Simulare de economie pe toate cele 500 de niveluri, pentru 3 stiluri: cumpără tot, îmbunătățește o singură navă, joacă mult Endless. Jucătorul mediu nu repetă obligatoriu niveluri mai mult de 10–15% din timp, iar nicio strategie de adunat bani nu este de peste 1,5 ori mai bună decât jocul normal.
- Endless: robotul calibrează trofeele. Bronz în primele încercări, Aur în câteva zile, Coroana Infinită doar pentru un jucător foarte bun, cu echipament avansat. Verifică și salvarea trofeului când aplicația se închide în aceeași secundă.
- 30 de minute de joc automat fără crash și fără creștere de memorie.
- Capturi automate în simulatorul Series 10 de 46 mm. Le deschizi și le analizezi înainte să spui că arată bine.

## 13. Etape

| Etapă | Livrezi | Poarta |
|---|---|---|
| 0. Instalare și control | navă finisată, coroană, tragere, IPA, script Windows | IPA-ul trece verificarea; testul meu intră în `TESTE-ACASA.md` |
| 1. **Felia de calitate** | lumea 1, nivelurile 1–5, o navă, 2 ultimate, un boss, grafică și animații finale | îmi trimiți capturi și un clip; **aștepți „da” pe stil** |
| 2. Sistemele | nave, arme, ultimate, upgrade-uri, hangar, economie, tutorial, Endless cu primele 3 trofee | robotul și economia sunt în ținte |
| 3. Lumea 1 completă | 100 de niveluri, 20 de boși | toate nivelurile trec de robot |
| 4. Lumile 2–5 și toate trofeele | câte o lume pe rând, fiecare finisată; apoi Endless complet | aceleași condiții pentru fiecare |
| 5. Finisare | sunet, realizări, optimizare, documentație | lista din secțiunea 15 |

Nu produce grafica în serie înainte de „da” la etapa 1. Până răspund, lucrează la `StelarCore`, teste, niveluri și robot.

**Tutorial:** sub 60 de secunde, prin acțiune: rotește, evită, atinge pentru ultimată. Cel mult 5 cuvinte pe pas.

## 14. Instalare, reînnoire și aplicația comună

**Refolosește ce există deja.** În repo-ul meu public `seba212021-max/joc-hay-day-ceas`, pe ramura cu cele mai noi commit-uri, găsești workflow-ul de IPA, `verifica-ipa.sh`, `REINNOIESTE.bat`, `reinnoieste.ps1`, varianta pentru Mac, `INSTALARE.md` și soluțiile deja găsite pentru SpriteKit pe ceas. Uită-te și la `joc-Run-ceas` și `joc-dungeon`. Adaptează metoda, nu o reinventa, și verifică în documentele lor ce este încă netestat pe ceas.

- Build pe runner-ul macOS gratuit din GitHub Actions; repo public. PC-ul meu are Windows.
- IPA: `Payload/PhoneHost.app/Watch/WatchApp.app`, publicat în Releases cu sumă SHA-256.
- Exact 2 bundle ID-uri, noi, unice și niciodată schimbate. Fără App Groups, iCloud, push, widget sau alte extensii.
- Reînnoirea se face peste joc, cu același Apple ID. Progresul rămâne. Nu dezinstala niciodată.
- Fă procesul cât mai aproape de un singur buton și spune-mi exact ce clickuri rămân.
- Contul gratuit permite 3 aplicații pe dispozitiv; scrie asta în `INSTALARE.md`.
- Parola Apple ID, certificatele și UDID-ul nu ajung în repo, secrete, scripturi sau chat.

**Pregătit pentru aplicația comună**, în care voi alege dintre toate jocurile:

- Jocul este un modul Swift cu un singur punct de intrare, după modelul fermei: `StelarRootView(onExit:demo:link:)`. Aplicația de ceas doar îl afișează.
- Resursele stau în bundle-ul modulului. Salvarea, cheile, notificările și mesajele spre telefon au prefixul `stelar`.
- La ieșire se opresc scena, sunetul și timerele, se eliberează coroana și memoria.
- `WCSession` aparține aplicației gazdă, nu jocului. Export și import de salvare prin iPhone.

**Salvare:** scriere atomică după fiecare nivel și cumpărare, 3 copii, versiune și migrare. Dacă aplicația se închide în luptă, păstrez monedele câștigate până atunci.

## 15. Gata înseamnă

- [ ] Coroana controlează nava precis, fără întârziere vizibilă și fără cursă moartă la margini.
- [ ] O atingere declanșează ultimata, corect, de fiecare dată.
- [ ] Cele 500 de niveluri și 100 de lupte cu boși se pot termina și au fost verificate de robot.
- [ ] 12 nave, 8 arme și 10 ultimate, plus cele exclusive, fiecare cu animații și sunet proprii.
- [ ] Endless: camera trofeului, 10 trofee și recompensele lor exclusive merg și se păstrează după reînnoire.
- [ ] Economia trece simulările; nimic nu se poate cumpăra de două ori sau pierde.
- [ ] Lumina exploziilor cade pe navă, iar reflexiile se mișcă odată cu ea.
- [ ] Nimic nu arată retro, plat sau provizoriu la 416 × 496.
- [ ] PASS la testul de performanță pe ceasul real, în cea mai grea luptă cu boss.
- [ ] Reînnoirea păstrează progresul, verificat pe ceasul real.
- [ ] Opțiune „Efecte reduse”: fără tremur și flash-uri. În modul normal, niciodată mai mult de 3 flash-uri mari pe secundă.
- [ ] `INSTALARE.md`, `DECISIONS.md`, `PROGRESS.md` și `TESTE-ACASA.md` sunt la zi.

## 16. Începe acum

1. Salvează `SPEC.md`, citește metoda din repo-urile existente și verifică uneltele din mediu.
2. Scrie-mi în cel mult 10 rânduri planul și riscurile reale.
3. Pornește direct etapa 0, apoi continuă cu felia de calitate, fără să aștepți confirmare între ele.

## 17. Completare după etapa 1 (30 decembrie 2026)

> Stilul este bun numai ca vreau sa specifica ca nava mea trebuie sa fie micuță cam in a 8 a parte din josul ceasului și sa fie asaltată progresiv de mulți inamici în partea de sus înțelegi? In rest tot e bine. Accept

Are întâietate față de secțiunea 5 acolo unde se contrazic („cel mult 14 inamici mici”, „3–5 valuri”). Limita de 30 de proiectile, anunțul de 0,6 s și locul de scăpare rămân.

## 18. Endless, cerut pe 30 decembrie 2026

> La endless, runda poate să țină la infinit, dar devine din ce în ce mai greu până aproape de imposibil. Și depinde cât de mult reziști în timp sau cât de mult omori. Poți să alegi ori cât de mult timp, ori cât de mult omori. Așa îți primești reward-ul. Trebuie să fie la infinit până aproape de imposibil.

Are întâietate față de secțiunea 6.2: trofeele și recompensele se câștigă după **timpul rezistat** sau după **inamicii distruși**, la alegere înainte de start, nu după scor. Runda nu are sfârșit, iar dificultatea nu are plafon.
