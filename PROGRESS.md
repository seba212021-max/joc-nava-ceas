# Stadiu

**Etapele 0–3 au trecut verificarea completă pe Mac (simulator) și așteaptă instalarea pe ceas. Se lucrează la etapa 4, lumea 2.** 60 FPS: **nedovedit**. Totul este **netestat pe ceas**.

| Ce | Stare |
|---|---|
| Reguli, primele 5 niveluri, primele 2 ultimate, primul boss, robot | gata, testate |
| Nava, 4 inamici, bossul, planeta, efectele, sunetele | gata |
| Animațiile verificate cadru cu cadru (tragere, viraj, lovitură, ultimate, distrugere, combinații) | gata pe previzualizare; SpriteKit de pe Mac desenează 16 scene practic identic, inclusiv 5 boși (diferență medie de cel mult 0,21 din 255) |
| Stilul | **acceptat** pe 30 decembrie 2026, cu nava mică jos și asalt de sus (făcut) |
| Aplicația de ceas: meniuri, luptă, pauză, rezultat, setări, teste ascunse | compilează; meniurile văzute în simulator |
| IPA, REINNOIESTE.bat | trec verificările din CI; neîncercate pe un telefon și un PC real |
| Capturi din simulator | toate ecranele văzute; autocritica cu note urmează |
| Etapa 2, reguli: 12 nave, 8 arme, 11 ultimate, trepte, economie, Endless fără sfârșit cu 3 trofee, provocarea zilei | gata, testate pe Linux |
| Etapa 2, imagini: navele | toate 12 gata |
| Etapa 2, ecrane: Hangar, îmbunătățiri, camera trofeului, alegerea puterii, finalul rundei | se compilează; văzute în simulator |
| Testul de haos (apăsări la întâmplare) | a trecut și cu lumea 1 întreagă: 1700 de pași în simulator, fără cădere, 39–51 MB |
| Testele de interfață, inclusiv cumpărarea unei nave și a unei îmbunătățiri | trec în simulator; o rulare dinainte s-a blocat, cauza nu este aflată |
| Jocul automat de 30 de minute, în simulator (`b17a525`) | 1790 s, memorie 35 → 36 MB, maxim 39 MB, fără cădere. A sărit 75 de desene la nivelul 97 (prea puține noduri pentru scuturi): rezerva mărită, iar testul pică de acum la orice desen sărit. De rulat din nou |
| Etapa 3, lumea 1: 100 de niveluri, 20 de boși (4 familii × 4 evoluții și 4 majori), 4 zone, 4 inamici noi | gata; robotul termină fiecare nivel cu echipamentul potrivit; 90 de teste trec pe Linux |
| Fiecare atac de boss lasă un drum prin care navei îi ajunge o viteză obișnuită a mâinii | dovedit de test, pe toate fazele; cel mai îngust: 23 de locuri vecine, la distanță de 1 punct |
| Harta nivelurilor pentru 100 de niveluri, paginile boșilor încărcate în timpul luptei | se compilează pe Mac; harta văzută în simulator |
| Etapa 4, lumea 2, peisajul: 4 zone (Drift Ice, Violet Canyon, Jade Geode, Shattered Heart), cu refracție și lumină proprie | gata pe previzualizare; încă necompilat pe Mac |
| Etapa 4, lumea 2: cristalele care reflectă proiectilele și îndoaie raza laserului | reguli testate, desenate; se văd deocamdată doar în scenele de verificare |
| Etapa 4, lumea 2: 4 inamici noi (Mirrorback, Rockling, Prism, Linker), fiecare cu regula lui | gata, testați pe Linux; apar doar în scena de verificare până există nivelurile |
| Etapa 4, lumea 2: 100 de niveluri, 20 de boși, muzică | urmează |
