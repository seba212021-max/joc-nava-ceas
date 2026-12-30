# Stadiu

**Etapele 0 și 1 așteaptă instalarea pe ceas; etapele 2 și 3 sunt scrise și testate pe Linux, urmează verificarea completă pe Mac.** 60 FPS: **nedovedit**. Totul este **netestat pe ceas**.

| Ce | Stare |
|---|---|
| Reguli, primele 5 niveluri, primele 2 ultimate, primul boss, robot | gata, testate |
| Nava, 4 inamici, bossul, planeta, efectele, sunetele | gata |
| Animațiile verificate cadru cu cadru (tragere, viraj, lovitură, ultimate, distrugere, combinații) | gata pe previzualizare; SpriteKit de pe Mac desenează 16 scene practic identic, inclusiv 5 boși (diferență medie de cel mult 0,21 din 255) |
| Stilul | **acceptat** pe 30 decembrie 2026, cu nava mică jos și asalt de sus (făcut) |
| Aplicația de ceas: meniuri, luptă, pauză, rezultat, setări, teste ascunse | compilează; meniurile nu au fost încă văzute în simulator |
| IPA, REINNOIESTE.bat | trec verificările din CI; neîncercate pe un telefon și un PC real |
| Capturi din simulator și autocritica | urmează |
| Etapa 2, reguli: 12 nave, 8 arme, 11 ultimate, trepte, economie, Endless fără sfârșit cu 3 trofee, provocarea zilei | gata, testate pe Linux |
| Etapa 2, imagini: navele | toate 12 gata |
| Etapa 2, ecrane: Hangar, îmbunătățiri, camera trofeului, alegerea puterii, finalul rundei | scrise; prima compilare pe Mac urmează |
| Testul de haos (apăsări la întâmplare) | a trecut pe versiunea aac3871: 1600 de pași, fără cădere, 40–59 MB; de reluat pe versiunea cu lumea 1 întreagă |
| Etapa 3, lumea 1: 100 de niveluri, 20 de boși (4 familii × 4 evoluții și 4 majori), 4 zone, 4 inamici noi | gata; robotul termină fiecare nivel cu echipamentul potrivit; 90 de teste trec pe Linux |
| Fiecare atac de boss lasă un drum prin care navei îi ajunge o viteză obișnuită a mâinii | dovedit de test, pe toate fazele; cel mai îngust: 23 de locuri vecine, la distanță de 1 punct |
| Harta nivelurilor pentru 100 de niveluri, paginile boșilor încărcate în timpul luptei | se compilează pe Mac; harta nu a fost încă văzută în simulator |
