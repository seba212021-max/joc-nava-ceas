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
| Endless și Hangarul **nu apar** în meniu până la etapa 2 | Fără butoane care nu fac nimic |
| Monedele luptei neterminate se scriu separat la pauză și se adună la pornirea următoare | Nu se pierd și nu se numără de două ori |
| Muzica: 4 straturi sincrone de 29 s, amestecate după intensitatea luptei; al patrulea intră la boss | Crește fără tăieturi |
| Identificatori: `ro.coroanastelara.joc` și `ro.coroanastelara.joc.watchkitapp` | Definitivi. Schimbarea lor ar însemna alt joc, fără progres |
| La implozie, inamicii prinși nu mai au explozie proprie | Focul portocaliu acoperea plasma și părea o piatră |
| Stilul este acceptat (SPEC.md, secțiunea 17), cu nava mică jos și asalt de sus | Nava are 60% din mărimea randată: ~32 pt din 248, adică o optime; în ecranul de pornire rămâne mare și se micșorează când coboară în luptă |
| Până la 36 de inamici deodată (văzuți la joc: 20–30), 5–8 valuri suprapuse, fiecare mai mare | „Asaltată progresiv de mulți inamici”; fiecare inamic primește un loc liber, deci nu se suprapun |
| O rotație lentă a coroanei = 3,2 unități SwiftUI, iar accelerarea o face doar sistemul | Măsurat în simulator cu testul `testCoroana` (30 decembrie 2026): 3,2 la 0,5 rotații/s, 6,7 la 3 rotații/s. Presupunerea de dinainte (100) făcea nava aproape nemișcată. Se confirmă pe ceas |
| Viețile și monedele stau sus, sub pauză și sub ceas | Jos rămâne doar nava |
| Singularitatea trage doar inamicii apropiați, nu tot ecranul | Altfel golea fiecare val dintr-o atingere |

## Presupuneri de confirmat
- 100 de unități pe rotație pentru coroană. Se măsoară în simulator (testul `testCoroana`); valoarea de pe ceas se confirmă acasă.
