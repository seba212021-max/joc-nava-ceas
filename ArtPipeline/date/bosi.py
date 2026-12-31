"""Scrie bosi.json: piesele, fazele și numele boșilor. Se rulează din rădăcina repo-ului."""
import json,sys
U=26.24
def P(cadru,x,y,w,h,v,atac=None,orbita=None,dy=None,dyRupt=None):
    d=dict(cadru=cadru,x=x,y=y,w=w,h=h,viata=v)
    if atac: d["atac"]=atac
    if orbita: d["orbita"]=orbita
    if dy is not None: d["dy"]=dy; d["dyRupt"]=dyRupt
    return d
def doi(n,x,y,w,h,v,a,**k): return [P(n+"_st",-x,y,w,h,v,a,**k),P(n+"_dr",x,y,w,h,v,a,**k)]
def B(id,nume,fam,raza,leagan,intrare,piese,faze,pauze,viata=310,major=False,intuneric=None):
    d=dict(id=id,nume=nume,familie=fam,major=major,viata=viata,raza=raza,leagan=leagan,intrare=intrare,piese=piese,faze=faze,pauze=pauze)
    if fam=="straja": d["dy"]=2
    if intuneric: d["intuneric"]=True
    return d
L=[]
def familie(ids,numele,fam,raza,leagan,intr,trepte,faze):
    ps=[]
    for k in range(4):
        ps=ps+trepte[k]; L.append(B(ids+(str(k+1) if k else ""),numele[k],fam,raza,leagan[k],intr[k],ps,faze[k],[1.5-.1*k,1.05-.05*k],viata=310+25*k))
brate=doi("brat",47,-8,13,20,62,"lance",dy=5,dyRupt=9.4)
familie("straja",["Warden","Iron Warden","Siege Warden","High Warden"],"straja",30,[44,42,36,28],["sus","stanga","dreapta","arc"],
 [brate,[P("bot",0,-34,11,11,55,"rachete")],[P("lama",0,2,9,10,40,"inel",[64,0,1.1]),P("lama",0,2,9,10,40,"inel",[64,3.1416,1.1])],doi("umar",72,3,11,17,60,"matura")],
 [[["evantai","perdea","lance"],["lance","spirala","evantai","perdea"]],
  [["rachete","evantai","lance"],["lance","rachete","spirala","perdea"]],
  [["inel","lance","rachete"],["inel","evantai","lance","spirala","rachete"]],
  [["matura","evantai","inel","lance"],["rachete","matura","spirala","lance","inel"]]])
familie("matca",["Brood Hive","Stinging Hive","Mine Hive","Hive Mother"],"matca",28,[40,38,28,28],["sus","arc","stanga","dreapta"],
 [doi("sac",47,-4,12,15,60,"roiuri"),[P("ac",0,-35,7,14,55,"culoar")],doi("mina",73,7,11,11,48,"mine"),doi("falca",22,-34,7,13,45,"poarta")],
 [[["evantai","roiuri","perdea"],["roiuri","spirala","evantai"]],
  [["culoar","roiuri","evantai"],["roiuri","culoar","inel"]],
  [["mine","culoar","roiuri"],["evantai","mine","culoar","roiuri"]],
  [["poarta","roiuri","culoar"],["mine","poarta","spirala","roiuri","culoar"]]])
familie("secera",["Reaper","Watching Reaper","Twin Reaper","Harvest Lord"],"secera",24,[36,36,34,26],["dreapta","stanga","arc","sus"],
 [doi("lama",50,2,16,20,64,"matura"),[P("ochi",0,-44,9,9,55,"inel")],doi("mica",24,-34,7,14,45,"poarta"),[P("disc",0,4,12,12,42,"rachete",[76,0,1.3]),P("disc",0,4,12,12,42,"rachete",[76,3.1416,1.3])]],
 [[["matura","evantai","perdea"],["evantai","matura","spirala"]],
  [["inel","matura","evantai"],["matura","inel","perdea"]],
  [["poarta","inel","matura"],["inel","poarta","evantai","matura"]],
  [["rachete","poarta","matura"],["inel","rachete","matura","poarta"]]])
familie("furtuna",["Tempest","Rolling Tempest","Rain Tempest","Storm Crown"],"furtuna",30,[42,42,34,34],["arc","dreapta","sus","stanga"],
 [doi("bob",50,-2,8,16,60,"fulgere"),[P("bob_st",-26,-38,7,13,45,"spirala"),P("bob_dr",26,-38,7,13,45,"spirala")],[P("glob",0,2,10,10,42,"ploaie",[70,0,1.2]),P("glob",0,2,10,10,42,"ploaie",[70,3.1416,1.2])],[P("varf",0,-42,10,13,58,"matura")]],
 [[["fulgere","evantai","inel"],["evantai","fulgere","perdea"]],
  [["spirala","fulgere","evantai"],["fulgere","spirala","inel"]],
  [["ploaie","fulgere","spirala"],["fulgere","ploaie","spirala","evantai"]],
  [["matura","ploaie","fulgere"],["ploaie","spirala","matura","fulgere"]]])
def major(id,nume,fam,raza,lg,intr,ps,fz,viata,i=None): L.append(B(id,nume,fam,raza,lg,intr,ps,fz,[1.4,1.1,.85],viata,True,i))
major("titan","Colossus","titan",33,22,"sus",[P("turn",-31,-27,11,17,75,"lance"),P("turn",31,-27,11,17,75,"lance")]+doi("casa",66,1,13,14,80,"rachete")+[P("poarta",0,-28,17,9,85,"perdea")],
 [["perdea","lance","evantai"],["rachete","lance","culoar"],["lance","spirala","rachete","perdea"]],430)
major("leviatan","Leviathan","leviatan",33,20,"stanga",doi("inot",58,0,17,14,80,"culoar")+doi("colt",17,-38,7,17,60,"poarta")+[P("cuib_st",-34,-24,8,10,60,"roiuri"),P("cuib_dr",34,-24,8,10,60,"roiuri")],
 [["inel","culoar","poarta"],["roiuri","poarta","evantai","culoar"],["fulgere","ploaie","roiuri","poarta","spirala"]],460)
major("gemenii","Twin Suns","gemenii",21,34,"arc",[P("soare",0,0,17,16,110,"poarta",[56,0,.8]),P("soare",0,0,17,16,110,"poarta",[56,3.1416,.8])]+doi("pilon",22,-30,6,14,60,"spirala"),
 [["poarta","evantai","spirala"],["fulgere","poarta","inel"],["matura","inel","fulgere","spirala"]],470)
major("neagra","Black Crown","neagra",30,24,"sus",[P("gem_mare",0,-32,10,17,90,"lance"),P("gem",-32,-22,8,13,65,"inel"),P("gem",32,-22,8,13,65,"inel")]+doi("aripa",64,-2,17,16,85,"matura")+[P("spin",0,10,7,12,50,"rachete",[84,0,1]),P("spin",0,10,7,12,50,"rachete",[84,3.1416,1])],
 [["lance","evantai","inel"],["matura","rachete","fulgere"],["poarta","ploaie","matura","spirala","fulgere"]],520,True)

# ---------- lumea 2 ----------
familie("fateta",["Facet","Gilded Facet","Barbed Facet","Perfect Facet"],"fateta",30,[42,40,34,26],["sus","dreapta","arc","stanga"],
 [doi("prisma",49,-6,10,22,62,"cioburi"),[P("lentila",0,-39,10,12,55,"rachete")],[P("ciob",0,2,7,15,42,"inel",[66,0,1.15]),P("ciob",0,2,7,15,42,"inel",[66,3.1416,1.15])],doi("foarfeca",74,2,11,17,60,"cleste")],
 [[["cioburi","evantai","perdea"],["evantai","cioburi","spirala"]],
  [["rachete","cioburi","evantai"],["cioburi","rachete","perdea"]],
  [["inel","cioburi","rachete"],["cioburi","inel","spirala","rachete"]],
  [["cleste","inel","cioburi"],["cioburi","cleste","rachete","inel"]]])
familie("carabus",["Burrower","Horned Burrower","Brood Burrower","Elder Burrower"],"carabus",28,[40,38,28,26],["stanga","sus","dreapta","arc"],
 [doi("cleste",48,-8,13,19,62,"zigzag"),[P("corn",0,-38,8,17,55,"culoar")],doi("ou",74,5,12,13,48,"pui"),doi("tep",24,-36,7,15,45,"ploaie")],
 [[["zigzag","evantai","inel"],["evantai","zigzag","perdea"]],
  [["culoar","zigzag","evantai"],["zigzag","culoar","inel"]],
  [["pui","culoar","zigzag"],["zigzag","pui","evantai","culoar"]],
  [["ploaie","pui","zigzag"],["culoar","ploaie","pui","zigzag"]]])
familie("tesatoare",["Weaver","Spindle Weaver","Moon Weaver","Grand Weaver"],"tesatoare",29,[38,38,32,26],["arc","dreapta","stanga","sus"],
 [doi("ac",50,-8,8,22,60,"fulgere"),[P("fus",0,-38,8,15,55,"spirala")],[P("mosor",0,2,11,11,42,"caleidoscop",[69,0,1.1]),P("mosor",0,2,11,11,42,"caleidoscop",[69,3.1416,1.1])],doi("brat",75,1,12,18,60,"matura")],
 [[["fulgere","evantai","culoar"],["evantai","fulgere","inel"]],
  [["spirala","fulgere","evantai"],["fulgere","spirala","culoar"]],
  [["caleidoscop","fulgere","spirala"],["spirala","caleidoscop","fulgere","evantai"]],
  [["matura","caleidoscop","fulgere"],["caleidoscop","matura","spirala","fulgere"]]])
familie("manta",["Mirror Ray","Staring Ray","Finned Ray","Sovereign Ray"],"manta",25,[36,36,32,26],["dreapta","arc","sus","stanga"],
 [doi("aripa",50,-4,14,20,64,"poarta"),[P("ochi",0,-42,9,10,55,"caleidoscop")],doi("inot",25,-34,7,14,45,"zigzag"),[P("disc",0,4,12,12,42,"cioburi",[76,0,1.25]),P("disc",0,4,12,12,42,"cioburi",[76,3.1416,1.25])]],
 [[["poarta","evantai","ploaie"],["evantai","poarta","inel"]],
  [["caleidoscop","poarta","evantai"],["poarta","caleidoscop","ploaie"]],
  [["zigzag","caleidoscop","poarta"],["caleidoscop","zigzag","evantai","poarta"]],
  [["cioburi","zigzag","poarta"],["caleidoscop","cioburi","poarta","zigzag"]]])
major("spargator","Icebreaker","spargator",32,22,"sus",[P("burghiu",0,-34,11,20,90,"perdea")]+doi("turn",30,-28,9,17,70,"lance")+doi("rezervor",67,1,13,15,80,"cioburi"),
 [["perdea","lance","evantai"],["cioburi","lance","zigzag"],["cleste","perdea","cioburi","lance"]],440)
major("candelabru","Chandelier","candelabru",31,22,"arc",doi("brat",54,-6,11,20,75,"ploaie")+[P("pandantiv",0,-38,10,19,85,"cioburi"),P("lumina",0,2,12,12,60,"caleidoscop",[80,0,.9]),P("lumina",0,2,12,12,60,"caleidoscop",[80,3.1416,.9])],
 [["ploaie","evantai","cioburi"],["caleidoscop","ploaie","spirala"],["cleste","caleidoscop","cioburi","ploaie","inel"]],470)
major("idol","Stone Idol","idol",32,18,"sus",doi("mana",68,-2,16,16,85,"cleste")+[P("falca",0,-38,16,10,85,"zigzag")]+doi("cercel",29,-34,7,14,60,"inel"),
 [["cleste","evantai","zigzag"],["pui","inel","cleste"],["ploaie","zigzag","cleste","inel","caleidoscop"]],490)
major("inima","Heart of the Belt","inima",30,18,"arc",doi("artera",68,0,15,18,85,"cleste")+doi("valva",27,-33,9,14,70,"cioburi")+[P("varf",0,-42,10,18,90,"lance"),P("aschie",0,8,7,14,50,"caleidoscop",[86,0,1]),P("aschie",0,8,7,14,50,"caleidoscop",[86,3.1416,1])],
 [["lance","cioburi","evantai"],["cleste","caleidoscop","cioburi"],["cristale","zigzag","caleidoscop","cioburi","cleste"]],540)
# ---------- lumea 3 ----------
familie("topitor",["Crucible","Spouted Crucible","Slag Crucible","Grand Crucible"],"topitor",31,[42,40,34,26],["sus","arc","stanga","dreapta"],
 [doi("oala",50,-6,12,17,62,"bombe"),[P("jgheab",0,-39,10,14,55,"eruptie")],[P("zgura",0,2,12,12,42,"sateliti",[70,0,1.1]),P("zgura",0,2,12,12,42,"sateliti",[70,3.1416,1.1])],doi("brat",75,1,12,18,60,"cleste")],
 [[["bombe","evantai","perdea"],["evantai","bombe","spirala"]],
  [["eruptie","evantai","bombe"],["bombe","eruptie","inel"]],
  [["sateliti","bombe","eruptie"],["eruptie","sateliti","spirala","bombe"]],
  [["cleste","sateliti","bombe"],["eruptie","cleste","bombe","sateliti"]]])
familie("balaur",["Drake","Flame Drake","Winged Drake","Elder Drake"],"balaur",30,[38,36,28,26],["dreapta","sus","arc","stanga"],
 [doi("corn",50,-6,12,20,62,"fulgere"),[P("limba",0,-40,9,14,55,"culoar")],doi("aripa",76,2,14,19,54,"jeraci"),doi("gheara",24,-37,7,14,45,"eruptie")],
 [[["fulgere","evantai","inel"],["evantai","fulgere","perdea"]],
  [["culoar","fulgere","evantai"],["fulgere","culoar","spirala"]],
  [["jeraci","culoar","fulgere"],["fulgere","jeraci","evantai","culoar"]],
  [["eruptie","jeraci","fulgere"],["culoar","eruptie","jeraci","fulgere"]]])
familie("turbina",["Turbine","Coned Turbine","Rotor Turbine","Master Turbine"],"turbina",31,[40,40,34,26],["stanga","dreapta","sus","arc"],
 [doi("priza",51,-4,12,16,62,"spirala"),[P("con",0,-40,9,14,55,"sateliti")],[P("rotor",0,2,13,13,42,"inel",[72,0,1.3]),P("rotor",0,2,13,13,42,"inel",[72,3.1416,1.3])],doi("evacuare",76,0,12,16,60,"matura")],
 [[["spirala","evantai","culoar"],["evantai","spirala","ploaie"]],
  [["sateliti","evantai","spirala"],["spirala","sateliti","culoar"]],
  [["inel","sateliti","spirala"],["sateliti","inel","evantai","spirala"]],
  [["matura","inel","sateliti"],["spirala","matura","sateliti","inel"]]])
familie("pasare",["Cinderwing","Beaked Cinderwing","Tailed Cinderwing","Firebird"],"pasare",26,[40,38,32,26],["arc","stanga","dreapta","sus"],
 [doi("pana",53,-6,15,19,62,"ploaie"),[P("cioc",0,-42,9,15,55,"lance")],doi("coada",26,-35,8,14,45,"bombe"),[P("ou",0,4,12,13,42,"jeraci",[78,0,1.2]),P("ou",0,4,12,13,42,"jeraci",[78,3.1416,1.2])]],
 [[["ploaie","evantai","poarta"],["evantai","ploaie","inel"]],
  [["lance","ploaie","evantai"],["ploaie","lance","poarta"]],
  [["bombe","lance","ploaie"],["lance","bombe","evantai","ploaie"]],
  [["jeraci","bombe","ploaie"],["lance","jeraci","bombe","ploaie"]]])
major("rafinarie","Refinery Core","rafinarie",33,20,"sus",[P("arzator",0,-36,13,14,90,"eruptie")]+doi("cos",31,-30,8,15,65,"fulgere")+doi("siloz",70,1,12,17,80,"bombe"),
 [["eruptie","evantai","bombe"],["fulgere","bombe","culoar"],["flux","eruptie","bombe","fulgere"]],450)
major("caldera","The Caldera","caldera",32,20,"arc",doi("vulcan",68,0,15,15,80,"bombe")+[P("dop",0,-39,11,15,85,"eruptie"),P("bomba",0,2,12,12,55,"sateliti",[84,0,.9]),P("bomba",0,2,12,12,55,"sateliti",[84,3.1416,.9])],
 [["bombe","evantai","eruptie"],["sateliti","bombe","flux"],["eruptie","jeraci","bombe","flux","inel"]],480)
major("urias","Forge Giant","urias",34,18,"sus",[P("clesti",-76,-6,14,19,85,"cleste"),P("ciocan",76,-6,15,19,85,"matura"),P("nicovala",0,-41,14,10,85,"flux")]+doi("umar",34,-33,8,16,65,"lance"),
 [["lance","evantai","cleste"],["matura","flux","bombe"],["eruptie","cleste","flux","sateliti","lance"]],500)
major("tiran","Solar Tyrant","tiran",32,18,"arc",doi("raza",70,0,15,18,85,"cleste")+doi("scanteie",29,-35,9,14,70,"sateliti")+[P("sceptru",0,-43,10,17,90,"lance"),P("planeta",0,8,12,12,50,"bombe",[88,0,1]),P("planeta",0,8,12,12,50,"bombe",[88,3.1416,1])],
 [["lance","sateliti","evantai"],["flux","bombe","cleste","eruptie"],["soare","sateliti","bombe","evantai","cleste"]],560)
# ---------- lumea 4 ----------
familie("clopot",["Medusa","Crowned Medusa","Brood Medusa","Elder Medusa"],"clopot",29,[42,40,32,26],["sus","dreapta","stanga","arc"],
 [doi("brat",51,-4,13,21,62,"tentacule"),[P("coroana",0,-39,11,13,55,"puls")],[P("icra",0,2,12,12,42,"icre",[71,0,1.05]),P("icra",0,2,12,12,42,"icre",[71,3.1416,1.05])],doi("cirus",25,-36,7,15,45,"petale")],
 [[["tentacule","evantai","inel"],["evantai","tentacule","perdea"]],
  [["puls","tentacule","evantai"],["tentacule","puls","spirala"]],
  [["icre","puls","tentacule"],["tentacule","icre","evantai","puls"]],
  [["petale","icre","tentacule"],["puls","petale","icre","tentacule"]]])
familie("undita",["Angler","Fanged Angler","Finned Angler","Abyss Angler"],"undita",30,[40,38,30,26],["stanga","arc","dreapta","sus"],
 [doi("lampa",50,-8,12,20,62,"momeala"),[P("dinti",0,-40,12,11,55,"lance")],doi("inot",76,2,13,18,54,"solzi"),[P("peste",0,2,12,12,42,"sateliti",[78,0,1.25]),P("peste",0,2,12,12,42,"sateliti",[78,3.1416,1.25])]],
 [[["momeala","evantai","ploaie"],["evantai","momeala","inel"]],
  [["lance","momeala","evantai"],["momeala","lance","ploaie"]],
  [["solzi","lance","momeala"],["momeala","solzi","evantai","lance"]],
  [["sateliti","solzi","momeala"],["lance","sateliti","solzi","momeala"]]])
familie("polip",["Polyp","Budding Polyp","Branching Polyp","Great Polyp"],"polip",30,[40,34,30,26],["arc","sus","dreapta","stanga"],
 [doi("cap",51,-7,13,19,62,"petale"),[P("mugur",0,2,12,12,42,"icre",[70,0,1.1]),P("mugur",0,2,12,12,42,"icre",[70,3.1416,1.1])],[P("trompa",0,-40,9,14,55,"spirala")],doi("coral",76,1,13,18,58,"cleste")],
 [[["petale","evantai","culoar"],["evantai","petale","inel"]],
  [["icre","petale","evantai"],["petale","icre","culoar"]],
  [["spirala","icre","petale"],["petale","spirala","evantai","icre"]],
  [["cleste","spirala","petale"],["icre","cleste","petale","spirala"]]])
familie("molie",["Duskmoth","Masked Duskmoth","Tailed Duskmoth","Moon Empress"],"molie",26,[40,38,34,26],["dreapta","stanga","sus","arc"],
 [doi("aripa",54,0,17,22,64,"solzi"),[P("masca",0,-41,10,12,55,"puls")],doi("trena",25,-34,7,15,45,"zigzag"),[P("cocon",0,3,11,11,42,"petale",[80,0,1.2]),P("cocon",0,3,11,11,42,"petale",[80,3.1416,1.2])]],
 [[["solzi","evantai","perdea"],["evantai","solzi","spirala"]],
  [["puls","solzi","evantai"],["solzi","puls","perdea"]],
  [["zigzag","puls","solzi"],["puls","zigzag","evantai","solzi"]],
  [["petale","zigzag","solzi"],["puls","petale","solzi","zigzag"]]])
major("recif","Reef Mother","recif",33,20,"sus",doi("coral",69,0,14,18,80,"tentacule")+doi("cleste",31,-31,9,15,65,"cleste")+[P("limba",0,-41,11,13,90,"momeala")],
 [["tentacule","evantai","momeala"],["cleste","tentacule","icre"],["momeala","tentacule","petale","cleste"]],460)
major("calmar","The Kraken","calmar",32,20,"arc",doi("brat",67,-3,14,20,82,"cleste")+[P("cioc",0,-41,11,14,90,"lance"),P("ventuza",0,2,12,12,55,"petale",[84,0,.95]),P("ventuza",0,2,12,12,55,"petale",[84,3.1416,.95])],
 [["cleste","evantai","lance"],["petale","cleste","ploaie"],["momeala","petale","lance","tentacule","cleste"]],490)
major("inimi","Twin Hearts","inimi",22,30,"sus",[P("inima",0,0,16,16,110,"puls",[58,0,.75]),P("inima",0,0,16,16,110,"puls",[58,3.1416,.75])]+doi("vena",23,-31,7,15,65,"fulgere"),
 [["puls","evantai","petale"],["fulgere","puls","icre"],["petale","puls","fulgere","solzi"]],500)
major("nebuloasa","The Living Nebula","nebuloasa",33,18,"arc",doi("voal",71,0,15,20,85,"solzi")+doi("nerv",30,-34,8,15,70,"tentacule")+[P("tepusa",0,-43,10,17,90,"lance"),P("celula",0,6,12,12,52,"petale",[88,0,1]),P("celula",0,6,12,12,52,"petale",[88,3.1416,1])],
 [["lance","solzi","evantai"],["tentacule","petale","puls","momeala"],["ceata","petale","solzi","puls","tentacule"]],570)
# ---------- lumea 5 ----------
familie("salvator",["Salvager","Magnetic Salvager","Hauling Salvager","Master Salvager"],"salvator",29,[42,38,32,26],["dreapta","sus","stanga","arc"],
 [doi("carlig",50,-7,13,20,62,"epave"),[P("magnet",0,-40,12,12,55,"prabusire")],[P("container",0,2,12,10,42,"mine",[72,0,1.05]),P("container",0,2,12,10,42,"mine",[72,3.1416,1.05])],doi("fierastrau",76,2,14,15,54,"matura")],
 [[["epave","evantai","perdea"],["evantai","epave","inel"]],
  [["prabusire","epave","evantai"],["epave","prabusire","ploaie"]],
  [["mine","epave","prabusire"],["epave","mine","evantai","prabusire"]],
  [["matura","prabusire","epave"],["mine","matura","epave","prabusire"]]])
familie("bocitor",["Mourner","Lantern Mourner","Veiled Mourner","Pale Mourner"],"bocitor",27,[46,42,38,30],["arc","dreapta","sus","stanga"],
 [doi("coasa",50,-4,12,21,62,"ecouri"),[P("felinar",0,-41,9,14,55,"curbura")],doi("mantie",76,2,14,19,54,"solzi"),[P("suflet",0,2,11,12,42,"sateliti",[70,0,1.2]),P("suflet",0,2,11,12,42,"sateliti",[70,3.1416,1.2])]],
 [[["ecouri","evantai","spirala"],["evantai","ecouri","perdea"]],
  [["curbura","ecouri","evantai"],["ecouri","curbura","spirala"]],
  [["solzi","curbura","ecouri"],["ecouri","solzi","evantai","curbura"]],
  [["sateliti","ecouri","curbura"],["solzi","sateliti","ecouri","curbura"]]])
familie("astrolab",["Astrolabe","Pointing Astrolabe","Dialed Astrolabe","Grand Astrolabe"],"astrolab",29,[40,36,30,26],["sus","stanga","arc","dreapta"],
 [[P("sfera",0,2,12,12,58,"inele",[64,0,1.1]),P("sfera",0,2,12,12,58,"inele",[64,3.1416,1.1])],[P("ac",0,-40,9,15,55,"lance")],doi("cadran",78,-2,14,15,56,"curbura"),doi("luna",27,-35,9,13,46,"gemeni")],
 [[["inele","evantai","culoar"],["evantai","inele","ploaie"]],
  [["lance","inele","evantai"],["inele","lance","caleidoscop"]],
  [["curbura","inele","lance"],["inele","curbura","evantai","lance"]],
  [["gemeni","curbura","inele"],["lance","gemeni","inele","curbura"]]])
familie("obelisc",["Obelisk","Capped Obelisk","Runed Obelisk","Eternal Obelisk"],"obelisc",26,[38,34,30,24],["stanga","arc","dreapta","sus"],
 [doi("stela",49,-4,11,21,62,"poarta"),[P("piramida",0,-41,11,13,55,"maree")],[P("runa",0,2,11,11,42,"prabusire",[72,0,1.0]),P("runa",0,2,11,11,42,"prabusire",[72,3.1416,1.0])],doi("aripa",78,1,14,19,56,"fulgere")],
 [[["poarta","evantai","curbura"],["evantai","poarta","inel"]],
  [["maree","poarta","evantai"],["poarta","maree","perdea"]],
  [["prabusire","maree","poarta"],["maree","prabusire","evantai","poarta"]],
  [["fulgere","maree","prabusire"],["poarta","fulgere","maree","prabusire"]]])
major("amiral","Dead Admiral","amiral",33,20,"sus",doi("turela",71,-3,14,17,80,"epave")+[P("prora",0,-42,11,15,90,"lance")]+doi("ancora",31,-32,9,16,65,"matura"),
 [["epave","evantai","lance"],["matura","epave","rachete"],["maree","lance","epave","rachete","matura"]],470)
major("devorator","The Devourer","devorator",33,20,"arc",doi("falca",68,-3,14,20,82,"cleste")+[P("colt",0,-42,10,14,90,"prabusire"),P("rest",0,2,12,12,55,"inele",[86,0,.95]),P("rest",0,2,12,12,55,"inele",[86,3.1416,.95])],
 [["prabusire","evantai","cleste"],["inele","prabusire","maree"],["cleste","maree","inele","prabusire","epave"]],500)
major("ceasornic","Time Keeper","ceasornic",32,20,"sus",doi("rotita",70,0,15,16,82,"inele")+doi("greutate",30,-34,8,15,65,"ecouri")+[P("aratator",0,-43,9,16,90,"lance")],
 [["ecouri","evantai","lance"],["inele","ecouri","curbura"],["lance","inele","maree","ecouri","gemeni"]],510)
major("goala","The Hollow Crown","goala",33,18,"arc",doi("varf",71,0,15,19,86,"curbura")+doi("raza",30,-35,8,15,72,"ecouri")+[P("nucleu",0,-44,11,16,92,"prabusire"),P("stea",0,6,12,12,54,"inele",[88,0,1]),P("stea",0,6,12,12,54,"inele",[88,3.1416,1])],
 [["curbura","ecouri","evantai"],["prabusire","inele","gemeni","maree"],["orizont","inele","curbura","prabusire","ecouri"]],590)
json.dump(L,open("Packages/Stelar/Sources/StelarCore/Resources/date/bosi.json","w"),indent=1,ensure_ascii=False); print(len(L))
