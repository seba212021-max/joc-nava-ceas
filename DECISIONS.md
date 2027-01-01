# Decizii

| Decizie | De ce |
|---|---|
| Trei straturi: `StelarCore` (reguli) → `StelarRegie` (ce se vede în fiecare cadru) → `StelarJoc` (SpriteKit doar afișează lista) | Animațiile se pot verifica pe Linux, cadru cu cadru, cu aceleași shadere, fără ceas |
| Nava, inamicii și bossul sunt modelați în Blender și exportați cu hărți de normale, metal și emisie; un singur shader îi luminează | Lumina exploziilor cade pe navă, iar reflexiile alunecă la viraj, fără Metal direct |
| 21 de unghiuri de viraj × 7 trepte de deschidere pentru ultimată, plus o versiune avariată a carenei | Rotirea și transformarea sunt randate în 3D, nu imagini turtite |
| Fiecare țeavă este un sprite separat | Reculul se vede pe tunul care trage |
| Planeta, atmosfera, norii, umbra lor și orașele se calculează într-un singur shader de fundal | O singură suprafață pe tot ecranul, în loc de patru straturi transparente |
| Stratul aditiv scrie mereu alfa 1 | Rezultatul nu depinde de felul în care SpriteKit înmulțește alfa |
| Număr fix de noduri pe material (254), toate desenate o dată la încărcare | Zero noduri și texturi create în luptă; evită o cădere cunoscută din SpriteKit, găsită în `joc-dungeon` |
| Ordinea se face din `zPosition` pe grupuri de același material | `ignoresSiblingOrder` nu se poate schimba prin `SpriteView` pe watchOS |
| Coroana scrie direct în model, printr-un `Binding` cu setter propriu, nu prin starea SwiftUI | Răspuns în primul cadru desenat |
| Un singur element cu focus, același în luptă și în meniuri | Focusul coroanei nu se poate pierde între ecrane |
| Atingerea răspunde când degetul ajunge pe ecran, nu când se ridică | Ultimata începe vizual imediat |
| Primul exercițiu: cum rotești tu ca să ajungi la lumina din dreapta, aceea devine „dreapta” | Sensul natural este ales de mână, nu de o întrebare |
| După exercițiu începe direct nivelul 1 | Mai puține ecrane până la joc |
| Monedele luptei neterminate se scriu separat la pauză și se adună la pornirea următoare | Nu se pierd și nu se numără de două ori |
| Muzica: 4 straturi sincrone de 29 s, amestecate după intensitatea luptei; al patrulea intră la boss | Crește fără tăieturi |
| Identificatori: `ro.coroanastelara.joc` și `ro.coroanastelara.joc.watchkitapp` | Definitivi. Schimbarea lor ar însemna alt joc, fără progres |
| La implozie, inamicii prinși nu mai au explozie proprie | Focul portocaliu acoperea plasma și părea o piatră |
| Stilul este acceptat (SPEC.md, secțiunea 17), cu nava mică jos și asalt de sus | Nava are 60% din mărimea randată: ~32 pt din 248, adică o optime; în ecranul de pornire rămâne mare și se micșorează când coboară în luptă |
| Până la 36 de inamici deodată (văzuți la joc: 20–30), 5–8 valuri suprapuse, fiecare mai mare | „Asaltată progresiv de mulți inamici”; fiecare inamic primește un loc liber, deci nu se suprapun |
| O rotație lentă a coroanei = 3,2 unități SwiftUI, iar accelerarea o face doar sistemul | Măsurat în simulator cu testul `testCoroana` (30 decembrie 2026): 3,2 la 0,5 rotații/s, 6,7 la 3 rotații/s. Presupunerea de dinainte (100) făcea nava aproape nemișcată. Se confirmă pe ceas |
| Viețile și monedele stau sus, sub pauză și sub ceas | Jos rămâne doar nava |
| Singularitatea trage doar inamicii apropiați, nu tot ecranul | Altfel golea fiecare val dintr-o atingere |
| Tot ce se vede în joc, pe ceas și pe iPhone, este în engleză; titlul afișat este „Stellar Crown” | Cerut de proprietar. Documentele, codul și scriptul de instalare rămân în română; identificatorii aplicației nu se schimbă, deci progresul rămâne |
| Endless: jucătorul alege înainte de start ce numără, **Time** sau **Kills**; același trofeu se câștigă pe oricare drum, cu recorduri și clasament separate | Cerut de proprietar (SPEC.md, secțiunea 18). Scorul rămâne doar pentru serii și Carieră |
| Greutatea din Endless crește cu sectorul **și** cu timpul, fără plafon la viața inamicilor, ritmul și viteza focului | Cine stă pe loc în fața unui boss nu câștigă timp ușor. Rămân limita de 30 de proiectile și locul de scăpare |
| Pragurile trofeelor (2 min / 200, 4 min / 420, 6,5 min / 680…) vin din robot | Bronz: un începător, în primele încercări. Aur: un jucător bun cu nava de început |
| Provocarea zilei numără timpul într-o zi și distrugerile în următoarea; are record separat și nu dă trofee | Echipamentul ei este ales de zi, deci nu ar fi drept față de rundele normale |
| O rundă întreruptă se reia de la începutul valului | O singură stare mică de salvat, scrisă la fiecare val |
| O navă nouă primește gratuit jumătate din treptele celei mai bune nave; la vânzare nu se plătesc | Fără ele, nava nouă ar fi mai slabă decât cea veche și cumpărarea ar dezamăgi. Echilibrul este verificat pe 500 de niveluri |
| Vopselele și cozile de lumină se cumpără cu cristale, într-o a patra secțiune a Hangarului, „Looks” | Cristalele au nevoie de un loc unde se cheltuiesc |
| Fiecare navă are pagina ei de imagini, încărcată când o privești; în memorie rămân cel mult trei | 12 nave deodată ar ocupa prea mult pe ceas |
| Nivelurile 6–100 vin din șabloane de valuri scrise de mână (`stelar-tool niveluri`), reglate de robot și scrise în `lumea1.json`; jocul doar le citește | Identice la fiecare încercare. Durata se reglează întâi din numărul de inamici, apoi din viața lor |
| Reglajul folosește echipamentul pe care îl are de obicei un jucător ajuns acolo, din simularea economiei | Un nivel verificat cu nava de început ar fi trivial la nivelul 80 |
| Un boss din Carieră pierde cel mult un sfert din viață dintr-o lovitură, iar loviturile dese imediat după ea scad | Fără limită, „Salvo” și „Supernova” terminau lupta în 10 secunde. În Endless limita este mult mai largă |
| Atacul unei piese rupte este înlocuit cu cel mai simplu | Ruperea pieselor schimbă lupta, nu doar aspectul |
| În Endless punctele cresc de 1,5 ori la fiecare sector; boșii și inamicii noi apar doar după ce au fost întâlniți în Carieră | Un jucător bun face de peste 4 ori scorul unui începător cu orice navă (măsurat: 4,2–5,2). Trofeele nu depind de scor |
| Boșii majori dau un cristal pentru fiecare stea nouă | De la 1 la 3, fără să poată fi adunate la nesfârșit |
| Nivelul de după boss plătește cu 40% mai mult | Respiro „cu multă pradă” |
| Fiecare familie de boși are pagina ei de imagini, citită în timpul valurilor; în memorie rămân două | Bossul nu așteaptă și nu ocupă memoria degeaba |

## Presupuneri de confirmat
- 100 de unități pe rotație pentru coroană. Se măsoară în simulator (testul `testCoroana`); valoarea de pe ceas se confirmă acasă.

## Lumea 2: cristalele

- Un cristal este un romb înalt care plutește între navă și formații. Reflexia este cea reală, după normala feței: o salvă dreaptă pleacă la vreo 41° spre margine, iar gloanțele inamice sunt aruncate în lături. De aceea sub cristal e adăpost, dar tragi pieziș: o alegere, nu doar un obstacol.
- Rachetele ocolesc cristalele; bumerangul și sfera gravitațională trec prin ele; raza laserului se îndoaie și lovește mai departe.
- Cel mult 3 cristale odată, așezate din sămânța nivelului, cu coloane libere între ele. La boss pleacă.
- Peisajul este o singură foaie modelată în Blender (2048 × 2048 px, se repetă fără cusătură), cu patru ferestre de 256 de puncte: câte un decor pentru fiecare zonă. Shaderul `centura` o citește de două ori, la scări diferite, plus cerul și praful: patru straturi care alunecă diferit. Cristalele din decor refractă ce este în spatele lor, pe culori.
- Pe ceas, foaia lumii se citește când este nevoie de ea; până vine, rămâne peisajul primei lumi. În memorie stau prima lume (ecranul de pornire) și cel mult încă una.
- Inamicii lumii 2 țin de cristal: Mirrorback ridică periodic o oglindă care trimite salvele în lături (rachetele, laserul slăbit și ce străpunge trec), Rockling plonjează după ce i se sparge piatra, proiectilul lui Prism se desface în trei mereu la aceeași înălțime, iar raza dintre doi Linker oprește gloanțele, dar le duce forța la amândoi. Rămân roșii-roz: culorile reci sunt ale navei și ale cristalelor neutre.
- Atacurile noi ale boșilor: Shards se desfac în aer mereu la aceeași înălțime; Zigzag sare o singură dată din perete și lasă lipsă a patra pereche, ca să poți trece; Kaleidoscope se rotește; Pincer închide două raze și lasă mijlocul liber; Burrower naște pietre; Heart of the Belt își crește propriile cristale în ultima fază. Aceasta este regula pe care o schimbă bossul de la 200.
- La nivelurile 101–200 reglajul poate ridica viața inamicilor de cel mult 3,2 ori față de bază (în lumea 1: 1,6), fiindcă armele de atunci sunt mult mai puternice. Un începător trece cam 60–100% dintre nivelurile obișnuite și 12–75% dintre boși la prima încercare.
- Muzica fiecărei lumi are aceleași patru straturi, dar alt tempo, altă tonalitate și alte instrumente (lumea 1: la minor, 132; lumea 2: re minor, 124, cu clopote de sticlă). Se citește în fundal când se schimbă lumea; în memorie rămâne una singură.
- Harta mică de reflexii este schimbată odată cu lumea, într-o singură uniformă folosită de toate metalele, fără să se compileze ceva din nou.

## Lumea 3: căldura

- Un val de căldură se anunță 1,8 s: jos se încinge totul, iar coloanele răcoroase, albastre, arată unde scapi. Cât ține anunțul inamicii nu trag, deci ai de rezolvat o singură problemă. Valul arde și proiectilele lor. O zonă sigură nu apare niciodată peste navă: mereu trebuie să te miști, dar la o distanță la care ajunge o mână obișnuită.
- Valurile vin la 9–15 s, mai rar după boss, iar în unele niveluri lipsesc, ca să se vadă inamicii.
- Cinder aruncă jar în arc, cu locul căderii marcat. Emberling, doborât prima dată, rămâne jar 3,2 s; dacă nu îl lovești iar, se aprinde din nou, o singură dată. Boiler strânge presiune: după 11 s o varsă în inel, dar doborât târziu îi rănește pe cei din jur. Kiln se rănește cu adevărat doar cu ușile deschise.
- Boșii rămân roșii-roz, cu plasmă ca lava. Portocaliul este al peisajului și al proiectilelor, albastrul al navei și al locurilor sigure.
- Atacurile noi: Eruption (coloane de foc de jos, anunțate la sol), Flow (bossul cheamă un val de căldură), Bombs (jari în arc, câte doi), Satellites (scântei agățate sus, care pornesc pe rând), Emberlings (cheamă ajutoare) și Sun: Solar Tyrant își desprinde steaua, iar de atunci între oricare două atacuri vine un val cu adăpostul în mișcare. Aceasta este regula pe care o schimbă bossul de la 300.
- Ritmul de foc poate urca până la 3,2 (în lumile 1 și 2: 2,3), fiindcă altfel echipamentul de la 200 în sus le făcea prea ușoare.
- Muzica: mi frigian, 138 bpm, cu nicovale, tobe de topitorie și o temă de alămuri.

## Lumea 4: ceața

- Norii ascund doar inamicii, niciodată proiectilele: tot ce te poate lovi se desenează deasupra ceții. Cine se pregătește să tragă sau să plonjeze iese la vedere înainte. Un test verifică asta pentru fiecare fel de inamic.
- Ceața este unealta ta: fiecare salvă o rărește, orice ultimată o împrăștie, iar lăsată în pace crește la loc. Armele care își caută singure ținta îi lasă la urmă pe cei ascunși.
- Aer curat după fiecare boss, un nor sau doi pe parcurs, trei înaintea bossului următor. În timpul luptei cu bossul norii nivelului pleacă.
- Jelly trage doi stropi care coboară unduind în oglindă. Puffer se umflă și lasă în urmă un nor, cu atât mai mare cu cât îl dobori mai târziu. Lurker se ascunde în cel mai apropiat nor, unde simte puțin; rămas fără nor, simte mai mult decât oricine. Eel înoată în șir, în formă de opt, și trage doar capul șirului.
- Atacurile noi: Tentacles, Lure, Scales, Pulse, Petals, Spawn (cheamă Jelly) și Fog: în ultima fază, The Living Nebula se învelește în trei nori care înghit cea mai mare parte din lovituri până îi împrăștii. Fiecare lovitură înghițită îi roade. Aceasta este regula pe care o schimbă bossul de la 400.
- Boșii sunt din carne roz și roșie, os și chitină, ca să se desprindă de decorul violet-turcoaz. Luminile vii ale decorului sunt ținute mai jos decât orice contează în luptă.
- Muzica: fa diez minor, 126 bpm, pe triolete, cu tobe ca o inimă și o temă fredonată de un cor.

## Lumea 5: mareea

- Gaura neagră trage din când în când nava, proiectilele și monedele într-o parte. Mareea se anunță cu 1,3 s înainte și trage mai slab decât poate mâna.
- Binary se rotește în pereche, Echo își repetă salva, Sinkhole curbează proiectilele tale, Reaver simte mai tare când coboară secera.
- Coroana Goală schimbă regula: în ultima fază mareea nu se mai oprește, doar își schimbă direcția, iar fiecare schimbare este anunțată la fel.
- De la nivelul 201 în sus viteza proiectilelor inamice crește de la nivel la nivel (cel mult de 1,7 ori). Mai multe proiectile ar fi umplut ecranul; mai rapide cer atenție și lasă loc.

## Trofeele 4–10

- **Răsplățile nu se cumpără.** În Hangar se văd cu semnul trofeului lor. Cristalizarea, Pip și tema Hangarului se pornesc singure când le primești și se pot opri din „Looks”.
- **Phantom** lasă o lovitură să treacă prin ea la 14 s, nu la 10: la 10 s ținea rundele Endless aproape fără sfârșit.
- **Scythe** lovește la dus și la întors și taie cel mult un proiectil ușor la 2 s. Varianta care tăia tot ce atingea făcea nava aproape de neatins (robotul nu mai pierdea nici după 25 de minute).
- **Total Eclipse** are o singură folosire, la orice treaptă, cum cere planul. Celelalte ultimate cu folosiri primesc una în plus la treapta 5.
- **Infinity** crește cu fiecare inamic distrus, până la de 1,5 ori, și pierde jumătate la o lovitură.
- **Pip** nu trage: aduce monedele care ar cădea pe lângă navă. Se uită la ce e important, clipește, se bucură când prinde ceva și se ascunde în spatele tău la ultima viață.
- Tema Hangarului folosește peisajul din Orizontul Negru, deci nu cere imagini în plus.
- După vreo 17 minute de Endless greutatea urcă mult mai repede, ca runda să ajungă aproape imposibilă și cu cel mai bun echipament.
- Pragurile de distrugeri sunt alese ca să ceară cam aceeași îndemânare ca pragurile de timp.
- Provocarea zilei nu împrumută obiecte din trofee.

## Testele de interfață

- Butonul Înapoi primește o a doua încercare dacă simulatorul pierde atingerea. Se întâmplă cel mult o dată pe test și se notează în raport; a doua pierdere oprește testul.

## Realizări, efecte și sfârșitul Carierei

- **24 de realizări**, în „Awards”, cu 111 cristale în total. Se dau o singură dată, în aceeași scriere pe disc cu ce le-a adus.
- Cristalele cumpără și trei feluri de a sparge inamicii: Stardust, Bloom, Ripple. Unul singur este pornit odată; a doua atingere îl oprește. În Hangar se văd într-o luptă adevărată, nu pe platou.
- Toate realizările pe care le poate lua oricine ajung ca să cumperi tot ce se vinde pe cristale.
- După nivelul 500 se aprinde o coroană de lumină, iar butonul duce în Endless, nu înapoi la același nivel.
- La sfârșitul nivelului nava pleacă de tot de pe ecran; înainte, flacăra ei rămânea agățată sus.
- Testul ascuns de performanță joacă luptele cu cele mai multe desene din tot jocul: boșii de la 290, 350, 460 și 90, câte una din fiecare fel de peisaj greu.

## Autocritica imaginilor (31 decembrie 2026)

Note date pe capturile SpriteKit de pe Mac, la mărimea reală (416 × 496) și mărite de 3 ori. Sub 8 se reface.

| Set | Material | Lumină | Siluetă | Mișcare | Lizibilitate | Ce am refăcut |
|---|---|---|---|---|---|---|
| Lumea 1, Orbita Albastră | 9 | 9 | 8 | 9 | 9 | – |
| Lumea 2, Centura de Cristal | 9 | 9 | 9 | 9 | 9 | – |
| Lumea 3, Forja Solară | 9 | 9 | 8 | 9 | 8 | proiectilele au inel negru și miez alb, deci se văd și peste lavă |
| Lumea 4, Nebuloasa Vie | 9 | 9 | 9 | 9 | 8 | – |
| Lumea 5, Orizontul Negru | 9 | 8 | 9 | 9 | 9 | – |
| Trofee și răsplăți | 9 | 9 | 9 | 9 | 9 | vopseaua Aurora părea de plastic (6): nuanțe mai fine și reflexie de metal |
| Efectele pe cristale | 8 | 9 | 8 | 9 | 8 | stelele din Stardust păreau o grilă (6): acum sunt răsucite și de mărimi diferite |
| Coroana de la final | 8 | 9 | 9 | 9 | 9 | prima variantă era un contur plat (5): acum este în spațiu și se rotește |

„Mișcare” este judecată pe cadre luate una câte una, nu pe ceas.

## O singură navă toată Cariera (31 decembrie 2026)

Proba de 30 de minute trecea, dar jurnalul ei arăta lupte cu boși de 4–5 minute. Cauza: nava de început, chiar cu toate treptele, nu mai ținea pasul. Simularea economiei nu vedea asta, fiindcă socotește șansa cu o formulă, nu joacă.

| Decizie | De ce |
|---|---|
| În Carieră, o navă mai slabă decât cea obișnuită la acel nivel lovește mai tare și primește cel mult 3 inimi | Înainte, robotul câștiga sub jumătate din nivelurile din lumea 4 cu o singură navă, iar unele deloc. SPEC.md cere cel mult 10–15% repetări și pentru acest stil |
| Se recuperează doar o parte din distanță | O navă nouă trebuie să rămână clar mai bună |
| Nimic pentru navele cumpărate la timp și nimic în Endless | Nivelurile și trofeele au fost reglate fără ajutor și rămân la fel |
| `stelar-tool stiluri` și un test joacă pe bune fiecare stil, până la victorie | Formula singură ne-a spus că totul e bine când nu era |
| Artefactele mari se verifică după descărcare și se iau din nou dacă sunt stricate | De două ori, arhiva cu aplicația a ajuns trunchiată pe mașina de test și ar fi putut opri publicarea |
| Versiunea se creează doar pe un commit fără „[skip ci]” în titlu | GitHub ar sări peste publicare, fără niciun mesaj |
| Scripturile așteaptă semnul „pornit” de la joc înainte să îl închidă | La publicarea v0.1.0, o mașină lentă a închis jocul în timp ce își pregătea efectele; sistemul l-a oprit forțat și proba de 30 de minute a picat fără să fi căzut ceva în joc |
