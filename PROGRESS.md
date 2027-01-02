# Stadiu

**Etapele 0–4 (toate cele 5 lumi) au trecut verificarea pe Mac (simulator) și așteaptă instalarea pe ceas. Lumea 5, toate cele 10 trofee și realizările au trecut și ele toate verificările de pe Mac (31 decembrie 2026, `4f5b9df`).** 60 FPS: **nedovedit**. Totul este **netestat pe ceas**.

| Ce | Stare |
|---|---|
| Reguli, primele 5 niveluri, primele 2 ultimate, primul boss, robot | gata, testate |
| Nava, 4 inamici, bossul, planeta, efectele, sunetele | gata |
| Animațiile verificate cadru cu cadru (tragere, viraj, lovitură, ultimate, distrugere, combinații) | gata pe previzualizare; SpriteKit de pe Mac desenează 16 scene practic identic, inclusiv 5 boși (diferență medie de cel mult 0,21 din 255) |
| Stilul | **acceptat** pe 30 decembrie 2026, cu nava mică jos și asalt de sus (făcut) |
| Aplicația de ceas: meniuri, luptă, pauză, rezultat, setări, teste ascunse | compilează; meniurile văzute în simulator |
| IPA, REINNOIESTE.bat | trec verificările din CI; neîncercate pe un telefon și un PC real |
| Capturi din simulator | toate ecranele văzute; notele sunt în `DECISIONS.md`, la „Autocritica imaginilor” |
| Etapa 2, reguli: 12 nave, 8 arme, 11 ultimate, trepte, economie, Endless fără sfârșit cu 3 trofee, provocarea zilei | gata, testate pe Linux |
| Etapa 2, imagini: navele | toate 12 gata |
| Etapa 2, ecrane: Hangar, îmbunătățiri, camera trofeului, alegerea puterii, finalul rundei | se compilează; văzute în simulator |
| Testul de haos (apăsări la întâmplare) | a trecut și cu lumea 1 întreagă: 1700 de pași în simulator, fără cădere, 39–51 MB |
| Testele de interfață, inclusiv cumpărarea unei nave și a unei îmbunătățiri | trec în simulator; o rulare dinainte s-a blocat, cauza nu este aflată |
| Lupte cu comenzi la întâmplare (`stelar-tool rezistenta`): 3.000 de lupte, 40 de ore de joc, toate navele, armele și ultimatele | trecut după o reparație: în 13 lupte unele lumini nu încăpeau în rezervă și nu se desenau o clipă. Nicio cădere, niciun blocaj |
| Magazin și salvare, 18.000 de apăsări la întâmplare | trecut: banii ies mereu la socoteală, o scriere întreruptă se recuperează |
| Jocul automat de 30 de minute, în simulator (`4f5b9df`, 21 de niveluri din toate lumile) | trecut: 1796 s, memorie 42 → 43 MB, maxim 48 MB, fără cădere, niciun desen sărit |
| Versiunea v0.1.0 | creată, dar fără fișiere: scriptul probei de 30 de minute închidea jocul prea devreme pe o mașină lentă |
| Versiunea v0.1.1 | așteaptă să fie creată din pagina GitHub, după ce trec toate verificările pe codul final |
| Etapa 3, lumea 1: 100 de niveluri, 20 de boși (4 familii × 4 evoluții și 4 majori), 4 zone, 4 inamici noi | gata; robotul termină fiecare nivel cu echipamentul potrivit; 90 de teste trec pe Linux |
| Fiecare atac de boss lasă un drum prin care navei îi ajunge o viteză obișnuită a mâinii | dovedit de test, pe toate fazele; cel mai îngust: 23 de locuri vecine, la distanță de 1 punct |
| Harta nivelurilor pentru 100 de niveluri, paginile boșilor încărcate în timpul luptei | se compilează pe Mac; harta văzută în simulator |
| Etapa 4, lumea 2, peisajul: 4 zone (Drift Ice, Violet Canyon, Jade Geode, Shattered Heart), cu refracție și lumină proprie | gata; SpriteKit de pe Mac arată la fel ca previzualizarea |
| Etapa 4, lumea 2: cristalele care reflectă proiectilele și îndoaie raza laserului | gata; plutesc în aproape toate nivelurile 101–200 și în sectoarele Endless ale lumii 2 |
| Etapa 4, lumea 2: 4 inamici noi (Mirrorback, Rockling, Prism, Linker), fiecare cu regula lui | gata; apar în niveluri, câte unul nou la cel puțin 5 niveluri |
| Etapa 4, lumea 2: nivelurile 101–200 și 20 de boși (Facet, Burrower, Weaver, Ray, câte 4 evoluții; Icebreaker, Chandelier, Stone Idol, Heart of the Belt) cu 6 atacuri noi | gata; robotul termină fiecare nivel cu echipamentul potrivit, fiecare atac lasă un drum; 104 teste trec pe Linux |
| Etapa 4, lumea 2: muzica ei și reflexiile de cristal din metalul navelor | scrise; muzica este verificată doar pe cifre (volum, frecvențe, cusătura buclei), **neascultată** |
| Etapa 4, lumea 3, peisajul: 4 zone (Ember Coast, The Refinery, Lavafall Canyon, Star Crown), cu lumină portocalie de jos | gata; se vede și în SpriteKit de pe Mac |
| Etapa 4, lumea 3: valurile de căldură, anunțate cu 1,8 s, cu zone sigure la care se ajunge fără grabă | gata, testate |
| Etapa 4, lumea 3: 4 inamici noi (Cinder, Emberling, Boiler, Kiln), fiecare cu regula lui | gata, testați |
| Etapa 4, lumea 3: nivelurile 201–300 și 20 de boși (Crucible, Drake, Turbine, Cinderwing, câte 4 evoluții; Refinery Core, The Caldera, Forge Giant, Solar Tyrant) cu 6 atacuri noi | gata; robotul termină fiecare nivel, fiecare atac lasă un drum |
| Etapa 4, lumea 3: muzica ei | scrisă, **neascultată** |
| Etapa 4, lumea 4, peisajul: 4 zone (Spore Drift, Lantern Reef, The Veins, Heart Nebula), cu lumină care pulsează | gata în previzualizare |
| Etapa 4, lumea 4: norii de ceață care ascund inamicii, se risipesc când tragi prin ei și cresc la loc | gata, testați; proiectilele rămân mereu deasupra ceții |
| Etapa 4, lumea 4: 4 inamici noi (Jelly, Puffer, Lurker, Eel), fiecare cu regula lui | gata, testați |
| Etapa 4, lumea 4: nivelurile 301–400 și 20 de boși (Medusa, Angler, Polyp, Duskmoth, câte 4 evoluții; Reef Mother, The Kraken, Twin Hearts, The Living Nebula) cu 7 atacuri noi | gata; robotul termină fiecare nivel, fiecare atac lasă un drum. |
| Etapa 4, lumea 4: muzica ei | scrisă, **neascultată** |
| Etapa 4, lumea 5, peisajul: 4 zone în jurul unei găuri negre care se apropie | gata în previzualizare |
| Etapa 4, lumea 5: mareea care trage nava într-o parte, anunțată cu 1,3 s, și 4 inamici noi (Binary, Echo, Sinkhole, Reaver) | gata, testate |
| Etapa 4, lumea 5: nivelurile 401–500 și 20 de boși (Salvager, Mourner, Astrolabe, Obelisk, câte 4 evoluții; Dead Admiral, The Devourer, Time Keeper, The Hollow Crown) cu 8 atacuri noi | gata; robotul termină toate nivelurile 201–500 după ultima reglare, niciunul în afara țintelor |
| Etapa 4, lumea 5: muzica ei | scrisă, **neascultată** |
| Etapa 4, trofeele 4–10, cu imaginile lor și toate recompensele: Crystallize, Scythe, Pip, Phantom, Total Eclipse, Aurora, Infinity și tema Hangarului | gata în previzualizare; 149 de teste trec pe Linux |
| Etapa 4, pragurile celor 10 trofee, măsurate cu robotul pe 7 echipamente | gata: Bronze din primele încercări, Gold cu nava de la început și mult exercițiu, Infinite Crown în 5–60% din rundele robotului foarte bun, doar cu cel mai avansat echipament |
| Etapa 5: 24 de realizări cu cristale și ecranul „Awards” | gata; ecranul a fost văzut în simulator |
| Etapa 5: trei efecte de distrugere pe cristale (Stardust, Bloom, Ripple) și sfârșitul Carierei, cu coroana de lumină | gata în previzualizare |
| Robotul pe toate cele 500 de niveluri, după ultimele schimbări | trecut: 0 niveluri în afara țintelor |
| Cele 3 stiluri de joc, 500 de niveluri **jucate** de robotul mediu (`stelar-tool stiluri`) | trecut după o reparație: 4,2%, 9,3% și 0,8% repetări; niciun stil nu câștigă bani mai repede decât jocul normal |
| Etapa 5: testul de performanță pe cele mai grele patru lupte cu boss | scris; rezultatul de pe ceas lipsește: **60 FPS nedovedit** |

## Lista „Gata înseamnă” (SPEC.md, secțiunea 15)

| Cerința | Stare |
|---|---|
| Coroana controlează nava precis | testat în simulator; **pe ceas: de confirmat** |
| O atingere declanșează ultimata, de fiecare dată | testat în simulator; **pe ceas: de confirmat** |
| 500 de niveluri și 100 de boși, verificate de robot | da |
| 12 nave, 8 arme, 10 ultimate, plus cele exclusive | da: 14 nave, 9 arme, 12 ultimate; sunetele sunt **neascultate** |
| Endless: camera trofeului, 10 trofee, recompense păstrate | da în simulator; **după reînnoire: de confirmat pe ceas** |
| Economia trece simulările; nimic cumpărat de două ori | da |
| Lumina exploziilor cade pe navă, reflexiile se mișcă | da, văzut în SpriteKit |
| Nimic retro, plat sau provizoriu la 416 × 496 | da, după notele din `DECISIONS.md`; părerea ta contează mai mult |
| PASS la testul de performanță pe ceasul real | **lipsește: 60 FPS nedovedit** |
| Reînnoirea păstrează progresul | **de confirmat pe ceas** |
| „Efecte reduse”, cel mult 3 flash-uri mari pe secundă | da |
| Documentele la zi | da |
