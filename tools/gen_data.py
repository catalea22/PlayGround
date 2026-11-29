"""Design data: worlds, 50 levels, items, quests, achievements, bosses."""
from __future__ import annotations

import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")

WORLDS = [
    dict(id=1, name="PYJET E SHTËPISË", theme="forest", music="forest",
         desc="Pylli i qetë ku Elara dhe Melissa u rritën. Çdo gjurmë të kujton se dikush të pret.",
         color="#7fa05a"),
    dict(id=2, name="LIVADHET E DRITËS", theme="meadow", music="meadow",
         desc="Fusha të arta dhe fshatra të vogla, ku shpresa ende mbin mes barit.",
         color="#ffd76a"),
    dict(id=3, name="FSHATI I HËNËS", theme="moon", music="moon",
         desc="Një fshat nën hënë të përhershme, ku hijet tregojnë atë që syri nuk sheh.",
         color="#bfe9ff"),
    dict(id=4, name="KËNETAT E MJEGULLËS", theme="swamp", music="swamp",
         desc="Ujëra të errët, rrënjë që marrin frymë dhe një e vërtetë e varrosur prej kohësh.",
         color="#c9d86a"),
    dict(id=5, name="SHPELLAT E KRISTALTA", theme="crystal", music="crystal",
         desc="Dritë e lashtë në thellësi. Kristalet kujtojnë gjithçka që prekin.",
         color="#7fe8ff"),
    dict(id=6, name="MAJAT E AKULLTA", theme="snow", music="snow",
         desc="Bora mbulon gjurmët, por jo kujtimet e dy motrave.",
         color="#eef8ff"),
    dict(id=7, name="PYJET E LASHTA", theme="ancient", music="ancient",
         desc="Pemë më të vjetra se mbretëritë. Rrënjët e tyre mbajnë sekretin e vulës.",
         color="#d8ff8a"),
    dict(id=8, name="SHKRETËTIRA E HIRIT", theme="desert", music="desert",
         desc="Rërë mbi qytete të harruara dhe thesare që presin dorën e guximshme.",
         color="#ffe08a"),
    dict(id=9, name="TOKAT E STUHISË", theme="storm", music="storm",
         desc="Ishuj që fluturojnë mes rrufeve. Çdo hap është një betejë me erën.",
         color="#9fd8ff"),
    dict(id=10, name="KËSHTJELLA E KUÇEDRËS", theme="castle", music="castle",
         desc="Zemra e errësirës. Këtu mbaron udhëtimi — ose fillon e vërteta.",
         color="#ff8a6a"),
]

LEVEL_NAMES = [
    "Shtëpia e Heshtur", "Gjurmët në Bar", "Ura e Vjetër", "Përtej Përroit", "Shtegu i Panjohur",
    "Fushat e Gjelbra", "Fshati i Humbur", "Kopshti i Fshehtë", "Shpella e Dhelprës", "Kulla e Vjetër",
    "Rruga e Hënës", "Pylli i Argjendtë", "Këmbanat e Natës", "Tempulli i Hijes", "Drita e Fundit",
    "Ujërat e Errëta", "Shtegu i Helmuar", "Rrënjët e Gjalla", "Kënetat e Humbura", "Zemra e Mjegullës",
    "Hyrja e Kristaltë", "Minierat e Braktisura", "Lumi Nëntokësor", "Dhoma e Pasqyrave", "Kristali i Lashtë",
    "Shtegu i Borës", "Ura e Ngrirë", "Pylli i Bardhë", "Tempulli i Akullit", "Kujtimet e Fshehura",
    "Rrënjët Gjigante", "Fshati mbi Pemë", "Rrënojat e Gjelbra", "Kujdestarët e Pyllit", "Zemra e Natyrës",
    "Rëra e Nxehtë", "Varri i Mbretit", "Qyteti i Varrosur", "Tempulli i Zjarrit", "Sekreti i Kuçedrës",
    "Stuhia e Parë", "Ishujt Fluturues", "Ura e Rrufesë", "Kalaja e Shkatërruar", "Porta e Errësirës",
    "Porta e Ferrit", "Korridoret e Errëta", "Kulla e Magjisë", "Dhoma e Fronit", "Përballja Përfundimtare",
]

OBJECTIVES = [
    "Zbulo çfarë ndodhi në shtëpi dhe ndiq gjurmët e Melissa-s.",
    "Ndiq gjurmët në bar përpara se era t'i fshijë.",
    "Kalо urën e vjetër dhe zbulo nga të shkojë shtegu.",
    "Kalo përtej përroit dhe gjej shkopin e nënës.",
    "Ndiq shtegun e panjohur drejt livadheve.",
    "Kapërce fushat dhe arrij në fshatin e humbur.",
    "Fito besimin e fshatarëve dhe zbulo çfarë fshihet në pus.",
    "Gjej kopshtin e fshehtë dhe fragmentin e parë të kujtimit.",
    "Hyr në shpellën e dhelprës dhe mblidh kristalet.",
    "Përballë Gardianit të Fushave dhe hap rrugën.",
    "Ec nëpër rrugën e hënës deri në pyllin e argjendtë.",
    "Zbulo sekretin e pemëve të argjendta.",
    "Hesht këmbanat e natës dhe çliro shpirtrat.",
    "Kalo nëpër tempullin e hijes pa u mashtruar.",
    "Mposht Zonjën e Hijeve dhe zbulo të vërtetën e vulës.",
    "Kapërce ujërat e errëta dhe gjej ditarin e lashtë.",
    "Kalo shtegun e helmuar dhe shpëto bretkosat.",
    "Zgjidh enigmën e rrënjëve të gjalla.",
    "Gjej kënetat e humbura dhe fragmentin e dytë.",
    "Përballë Përbindëshit të Kënetës.",
    "Hyr në shpellat e kristalta dhe ndriço rrugën.",
    "Zbulo minierat e braktisura dhe mekanizmat e lashtë.",
    "Kalo lumin nëntokësor dhe gjej kalimin e fshehtë.",
    "Zgjidh enigmën e pasqyrave të kristalta.",
    "Mposht Golemin Kristalor dhe zbulo të vërtetën për Melissa-n.",
    "Ngjit shtegun e borës dhe gjej strehën e humbur.",
    "Kalo urën e ngrirë pa rënë në liqen.",
    "Kalo pyllin e bardhë dhe gjej tempullin e akullit.",
    "Zbulo kujtimet e fshehura brenda tempullit.",
    "Përballë Dragoit të Akullit dhe çliro shpirtin e tempullit.",
    "Ngjit rrënjët gjigante drejt fshatit mbi pemë.",
    "Ndihmo fshatin mbi pemë dhe zbulo vulën e lashtë.",
    "Hyr në rrënojat e gjelbra dhe gjej kujdestarët.",
    "Kalo provat e kujdestarëve të pyllit.",
    "Mposht Kujdestarin e Lashtë dhe bashko dy fuqitë.",
    "Kapërce rërën e nxehtë dhe gjej hyrjen e varrit.",
    "Zbulo varri i mbretit dhe thesarin e tij.",
    "Kalo qytetin e varrosur dhe zbulo historinë e Kuçedrës.",
    "Kalo tempullin e zjarrit dhe merr simbolin e fundit.",
    "Mposht Mbretin e Hirit dhe zbulo të vërtetën e plotë.",
    "Përballë stuhisë së parë dhe gjej ishujt fluturues.",
    "Kalo ishujt fluturues dhe arrij urën e rrufesë.",
    "Kapërce urën e rrufesë dhe hyr në kalanë e shkatërruar.",
    "Zbulo portën e errësirës dhe hyr në kështjellë.",
    "Përballë Gjigantit të Stuhisë dhe hap portën e fundit.",
    "Hyr në portën e ferrit dhe zbulo çfarë fshihet brenda.",
    "Kalo korridoret e errëta dhe gjej Melissa-n.",
    "Ngjit kullën e magjisë dhe thyej vulën e Kuçedrës.",
    "Hyr në dhomën e fronit dhe përgatitu për betejën finale.",
    "Përballja përfundimtare: çliro Kuçedrën dhe bashkohu me Melissa-n.",
]

BOSSES = {
    10: "gardiani_fushave", 15: "zonja_hijeve", 20: "perbindeshi_kenetes",
    25: "golemi_kristalor", 30: "dragoi_akullit", 35: "kujdestari_lashtë",
    40: "mbreti_hirit", 45: "gjiganti_stuhise", 50: "kucedra",
}

WORLD_ENEMIES = {
    1: ["kerpudha", "lakuriqi", "merimanga", "ujku", "goblini"],
    2: ["bleta", "brumbulli", "bima", "golemi_barit", "kerpudha"],
    3: ["fantazma", "hija", "korbi", "kukulla"],
    4: ["bretkosa", "gjarpri", "bima_kapese", "balta"],
    5: ["golem_kristal", "lakuriqi_kristal", "merimanga_minerale", "fantazma_shpelle"],
    6: ["ujku_akullit", "golemi_bore", "zogu_stuhise", "magjistari_ngrire"],
    7: ["rrenja", "shpirti", "gjarpri_gjelber", "gardiani_lashtë"],
    8: ["akrepi", "gjarpri_rere", "mumja", "golemi_rere"],
    9: ["elementali", "harpia", "golemi_eres", "hija_stuhise"],
    10: ["kaloresi", "magjistari", "gargojla", "gjuetari", "gardiani_fronit"],
}

# side quests: level -> quest id
QUEST_LEVELS = {2: "karotat", 7: "macja", 12: "letra", 18: "familja",
                23: "kopshti", 28: "dhelpra", 33: "dritat", 37: "kujtimi"}
SHOP_LEVELS = {7: "tregetari", 12: "hënori", 32: "pylltari", 37: "rëra", 46: "hija"}
SECRET_LEVELS = set([2, 3, 5, 6, 8, 9, 11, 13, 14, 16, 17, 19, 21, 22, 24, 26, 27, 29,
                     31, 32, 34, 36, 38, 39, 41, 42, 44, 46, 47, 48])


def level_entry(i):
    world = (i - 1) // 5 + 1
    wl = (i - 1) % 5
    theme = WORLDS[world - 1]["theme"]
    boss = BOSSES.get(i)
    quest = QUEST_LEVELS.get(i)
    shop = SHOP_LEVELS.get(i)
    enemies = WORLD_ENEMIES[world]
    # each level draws a distinct subset / mix
    picks = []
    n = 2 + min(4, world // 2)
    for k in range(n):
        picks.append(enemies[(wl + k * 2 + world) % len(enemies)])
    return dict(
        id=i, world=world, world_name=WORLDS[world - 1]["name"],
        name=LEVEL_NAMES[i - 1], theme=theme,
        objective=OBJECTIVES[i - 1],
        length=136 + i * 3 + (i % 5) * 4,
        rows=17,
        difficulty=world,
        boss=boss,
        enemies=picks,
        enemy_count=5 + world + (i % 3),
        secret=(i in SECRET_LEVELS),
        secret_kind=["alcove", "underground", "high", "behind_wall"][i % 4],
        quest=quest,
        shop=shop,
        npc=("quest" if quest else ("shop" if shop else None)),
        checkpoint=True,
        mechanic=["basic", "bounce", "illusion", "water", "crystal",
                  "ice", "vertical", "sand", "storm", "castle"][world - 1],
        music=WORLDS[world - 1]["music"],
        story_intro=f"l{i}_intro",
        story_end=f"l{i}_end",
        coins=38 + world * 6,
        crystals=3,
    )


ITEMS = [
    # outfits
    dict(id="outfit_fillore", name="Fustani i Fillimit", cat="outfit", price=0,
         desc="Fustani i thjeshtë që Melissa qepi për ditëlindjen tënde.", color="#5b9e6a",
         icon="dress", unlocked=True),
    dict(id="outfit_pyllit", name="Fustani i Pyllit", cat="outfit", price=90,
         desc="Gjethe të qepura me dorë. Era të përshëndet kur e vesh.", color="#7a9a4a", icon="dress"),
    dict(id="outfit_fshatit", name="Fustani i Fshatit", cat="outfit", price=120,
         desc="Ngrohtësi e thjeshtë, si një mbrëmje pranë zjarrit.", color="#c88a5a", icon="dress"),
    dict(id="outfit_aventurier", name="Fustani i Aventurierës", cat="outfit", price=180,
         desc="I fortë, i lehtë dhe me xhepa të fshehtë për gjëra të vogla.", color="#5a7a9a", icon="dress"),
    dict(id="outfit_dimrit", name="Fustani i Dimrit", cat="outfit", price=220,
         desc="Lesh i butë dhe një kapuç që të mbron nga era e majave.", color="#8a6a8a", icon="dress"),
    dict(id="outfit_shkretetire", name="Fustani i Shkretëtirës", cat="outfit", price=240,
         desc="Pëlhurë e lehtë që lëviz me rërën dhe nuk të djeg.", color="#d8a45a", icon="dress"),
    dict(id="outfit_mbreteror", name="Fustani Mbretëror", cat="outfit", price=360,
         desc="Një kujtim i kohës kur pyjet kishin mbretëresha.", color="#8a5a9a", icon="dress"),
    dict(id="outfit_magjik", name="Fustani Magjik", cat="outfit", price=420,
         desc="Yjet qëndisin vetë në pëlhurë kur bie nata.", color="#4a6a9a", icon="dress"),
    dict(id="outfit_legjendar", name="Fustani Legjendar", cat="outfit", price=600,
         desc="Vetëm dikush që ka çliruar një zemër të errët mund ta mbajë.", color="#d8c88a", icon="dress"),
    # hats
    dict(id="hat_gjethe", name="Kapela e Gjetheve", cat="hat", price=70,
         desc="Një kapelë e thurur nga gjethet e pemës më të vjetër.", icon="hat", style="leafcap"),
    dict(id="hat_shtrige", name="Kapela e Shtrigës", cat="hat", price=140,
         desc="E gjetur në një shtëpi të braktisur. Ende mban erë shiu.", icon="hat", style="witch"),
    dict(id="hat_lule", name="Kurora e Luleve", cat="hat", price=110,
         desc="Lule që nuk vyshken. Fshatarët thonë se sjell fat.", icon="hat", style="flowercrown"),
    dict(id="hat_dimri", name="Kapuçi i Dimrit", cat="hat", price=160,
         desc="I butë, i ngrohtë dhe gjithmonë pak i lagur nga bora.", icon="hat", style="winterhood"),
    dict(id="hat_kurore", name="Kurora e Lashtë", cat="hat", price=500,
         desc="Kurora e kujdestarëve të pyllit. E rëndë me histori.", icon="hat", style="crown"),
    # staffs
    dict(id="staff_fillestar", name="Shkopi i Nënës", cat="staff", price=0,
         desc="Shkopi i vjetër i nënës. Druri i tij ende ngroh.", icon="staff", style="starter", color="#7fe6e6"),
    dict(id="staff_hene", name="Shkopi i Hënës", cat="staff", price=180,
         desc="Orb i argjendtë që ndriçon edhe mendimet më të errëta.", icon="staff", style="moon", color="#bfe9ff"),
    dict(id="staff_yll", name="Shkopi i Yllit", cat="staff", price=260,
         desc="Çdo yll që kalon natën lë një shkëndijë në këtë shkop.", icon="staff", style="star", color="#ffe08a"),
    dict(id="staff_stuhi", name="Shkopi i Stuhisë", cat="staff", price=380,
         desc="Rrufeja e parë e dimrit u mbyll brenda kristalit të tij.", icon="staff", style="storm", color="#9fd8ff"),
    # hair colours
    dict(id="hair_geshtenje", name="Flokë Gështenjë", cat="hair_color", price=0,
         desc="Ngjyra e flokëve me të cilën u rrite.", icon="star", color="#8a5433", unlocked=True),
    dict(id="hair_ar", name="Flokë Ari", cat="hair_color", price=60,
         desc="Si drita e mëngjesit mbi grurin.", icon="star", color="#d8b05a"),
    dict(id="hair_zeze", name="Flokë të Zinj", cat="hair_color", price=60,
         desc="E errët, por e butë si kadifeja.", icon="star", color="#3a2a30"),
    dict(id="hair_bakri", name="Flokë Bakri", cat="hair_color", price=80,
         desc="Ngjyra e gjetheve në vjeshtë.", icon="star", color="#b56a3a"),
    dict(id="hair_argjend", name="Flokë Argjend", cat="hair_color", price=120,
         desc="Drita e hënës në fije floku.", icon="star", color="#c8d0e0"),
    # hairstyles
    dict(id="hair_bob", name="Prerje Bob", cat="hair_style", price=0,
         desc="E shkurtër, praktike, gjithmonë gati për udhëtim.", icon="star", style="bob", unlocked=True),
    dict(id="hair_long", name="Flokë të Gjatë", cat="hair_style", price=90,
         desc="I gjatë si i Melissa-s. Të kujton atë.", icon="star", style="long"),
    dict(id="hair_ponytail", name="Bisht Kali", cat="hair_style", price=80,
         desc="Lidhur fort, që era të mos të pengojë.", icon="star", style="ponytail"),
    dict(id="hair_buns", name="Dy Topuza", cat="hair_style", price=100,
         desc="E lezetshme dhe e rregullt, edhe pas një beteje.", icon="star", style="buns"),
    dict(id="hair_braid", name="Gërshet", cat="hair_style", price=110,
         desc="I thurur natën nga Melissa, kur të dyja ishin të vogla.", icon="star", style="braid"),
    # consumables
    dict(id="potion_small", name="Ilaç i Vogël", cat="consumable", price=30,
         desc="Kthen dy zemra. Shija: mente e hidhur.", icon="potion_red", heal=2),
    dict(id="potion_big", name="Ilaç i Madh", cat="consumable", price=70,
         desc="Kthen të gjitha zemrat. Melissa e bënte me mjaltë.", icon="potion_red", heal=99),
    dict(id="potion_magic", name="Eliksir Magjie", cat="consumable", price=35,
         desc="Mbush magjinë menjëherë. Shija si yje të shkrirë.", icon="potion_blue", magic=99),
    # upgrades
    dict(id="up_heart", name="Zemër Shtesë", cat="upgrade", price=300,
         desc="Një zemër më shumë në maksimumin tënd. (Maksimumi: 8)", icon="heart", upgrade="heart"),
    dict(id="up_magic", name="Magji më e Fortë", cat="upgrade", price=260,
         desc="Magjia e yjeve dhe e rrufesë bëjnë më shumë dëm.", icon="star", upgrade="magic"),
    dict(id="up_focus", name="Fokus i Qartë", cat="upgrade", price=220,
         desc="Zvogëlon kohën e pritjes mes magjive.", icon="bolt", upgrade="focus"),
    dict(id="up_magnet", name="Hajmali e Monedhave", cat="upgrade", price=160,
         desc="Tërheq monedhat nga më larg.", icon="coin", upgrade="magnet"),
    dict(id="up_armor", name="Mantel i Qëndrueshëm", cat="upgrade", price=340,
         desc="Zvogëlon dëmin e parë në çdo goditje.", icon="dress", upgrade="armor"),
]

QUESTS = [
    dict(id="karotat", name="Karotat e Humbur", level=2, npc="Nona Mira",
         desc="Nona Mira ka humbur tri karota të arta para darkës.",
         need=3, item_name="karota", reward=45, reward_item="hat_gjethe",
         intro="Elara, e dashur! Tri karota të arta më kanë ikur nga shporta. Fëmijët presin supën. A mund t'i gjesh?",
         progress="Gjeta {n} nga {need} karota. Ato shkëlqejnë pak, si të ishin prej ari.",
         done="Të faleminderit! Merr këtë kapelë prej gjetheve. Fshati do të kujtojë gjithmonë emrin tënd."),
    dict(id="macja", name="Macja në Pemë", level=7, npc="Bariu Ilir",
         desc="Macja e Ilirit është ngecur lart në një pemë të vjetër.",
         need=1, item_name="macja", reward=55, reward_item="hair_ponytail",
         intro="Macja ime, Shkëndija, nuk zbret nga pema prej mëngjesit. A mund t'i afrohesh?",
         progress="Shkëndija është ende lart. Kërce mbi degët e trasha.",
         done="Shkëndija! Të faleminderit. Merr këtë fjongo për flokët — ti e meriton."),
    dict(id="letra", name="Letra e Humbur", level=12, npc="Mësuesja Arta",
         desc="Një letër e rëndësishme ka rënë diku në pyllin e argjendtë.",
         need=1, item_name="letra", reward=60, reward_item="hair_ar",
         intro="Kam shkruar një letër për motrën time larg. Era ma mori nga dora. Do ta gjesh?",
         progress="Letra ka vulë të kuqe. Duhet të jetë diku mes pemëve.",
         done="E gjete! Kjo letër do të mbërrijë në kohë. Merre këtë bojë ari për flokët."),
    dict(id="familja", name="Familja e Humbur", level=18, npc="Plaku Dran",
         desc="Nipi i Dranit nuk është kthyer nga këneta.",
         need=1, item_name="nipi", reward=75, reward_item="outfit_fshatit",
         intro="Nipi im shkoi të mbledhë kallama dhe nuk u kthye. Këneta është e rrezikshme...",
         progress="Nëpër rrënjë ka gjurmë të vogla. Vazhdo t'i ndjekësh.",
         done="E gjete gjallë! Zoti të bekoftë. Merr fustanin që qepte gruaja ime."),
    dict(id="kopshti", name="Kopshti i Shkatërruar", level=23, npc="Kopshtari Bel",
         desc="Beli ka nevojë për tri fara drite për të ringjallur kopshtin.",
         need=3, item_name="fara", reward=70, reward_item="hat_lule",
         intro="Kopshti im u tha kur kristalet u errësuan. Tri fara drite do ta kthejnë.",
         progress="Ke {n} nga {need} fara. Ato rriten pranë ujit të kristaltë.",
         done="Shiko! Kopshti po mbin përsëri. Kjo kurorë lulesh është për ty."),
    dict(id="dhelpra", name="Dhelpra e Plagosur", level=28, npc="Gjuetari Aron",
         desc="Një dhelpër e bardhë ka mbetur e plagosur në borë.",
         need=1, item_name="bar", reward=65, reward_item="outfit_dimrit",
         intro="Një dhelpër e vogël ka mbetur në kurth. Më duhet bari i bardhë që rritet në shpat.",
         progress="Bari i bardhë ndriçon mes borës. Kërko pranë shkëmbinjve.",
         done="Dhelpra po merr frymë përsëri. Merr këtë fustan dimri — bora nuk të prek më."),
    dict(id="dritat", name="Drita e Fshatit", level=33, npc="Fanorja Lira",
         desc="Tri fenerë magjikë janë shuar në fshatin mbi pemë.",
         need=3, item_name="fener", reward=80, reward_item="hat_kurore",
         intro="Pa dritat, fshati humbet në errësirë. Ndriço tri fenerët, të lutem.",
         progress="{n} nga {need} fenerë janë ndezur. Drita po kthehet.",
         done="Fshati shkëlqen përsëri! Kjo kurorë e lashtë ishte e gjyshes sime."),
    dict(id="kujtimi", name="Kujtimi i Melissa-s", level=37, npc="Shpirti i Rërës",
         desc="Një objekt i Melissa-s është varrosur në rërë.",
         need=1, item_name="varëse", reward=90, reward_item="staff_hene",
         intro="Një grua me flokë të gjatë kaloi këtej. Ajo la diçka poshtë rërës, pranë varrit.",
         progress="Rëra fsheh shumë gjëra. Gërmo aty ku era nuk fryn.",
         done="Kjo varëse mban aromën e shtëpisë. Merr shkopin e hënës — ajo do të donte ta kishe."),
]

ACHIEVEMENTS = [
    dict(id="hapi_pare", name="Hapi i Parë", desc="Përfundo nivelin e parë.", goal=1, icon="star"),
    dict(id="mbledhesja", name="Mbledhësja", desc="Mblidh 500 monedha gjithsej.", goal=500, icon="coin"),
    dict(id="gjurmuesja", name="Gjurmuesja", desc="Zbulo 10 dhoma sekrete.", goal=10, icon="quest"),
    dict(id="mikesha_kafsheve", name="Mikja e Kafshëve", desc="Ndërvepro me 20 kafshë.", goal=20, icon="star"),
    dict(id="zemergjere", name="Zemërgjerë", desc="Përfundo 5 misione anësore.", goal=5, icon="quest"),
    dict(id="magjistarja", name="Magjistarja", desc="Mposht 100 armiq me magji.", goal=100, icon="bolt"),
    dict(id="epandalshmja", name="E Pandalshmja", desc="Përfundo një nivel pa marrë dëm.", goal=1, icon="heart"),
    dict(id="koleksionistja", name="Koleksionistja", desc="Gjej 15 simbole të lashta.", goal=15, icon="symbol"),
    dict(id="motrat_bashke", name="Motrat Bashkë", desc="Përfundo historinë.", goal=1, icon="heart"),
    dict(id="shpetimtarja", name="Shpëtimtarja", desc="Mposht Kuçedrën.", goal=1, icon="trophy"),
    dict(id="dritedrites", name="Dritë në Errësirë", desc="Mblidh 30 kristale magjike.", goal=30, icon="crystal"),
    dict(id="lexuesja", name="Lexuesja", desc="Gjej 10 faqe të diturit.", goal=10, icon="page"),
    dict(id="kujtimtarja", name="Kujtimtarja", desc="Zbulo 8 fragmente kujtimesh.", goal=8, icon="memory"),
    dict(id="mjeshtrja", name="Mjeshtrja e Kërcimit", desc="Mposht 25 armiq duke kërcyer mbi ta.", goal=25, icon="star"),
    dict(id="perfektja", name="Perfektja", desc="Përfundo 10 nivele pa marrë dëm.", goal=10, icon="trophy"),
]


def main():
    os.makedirs(DATA, exist_ok=True)
    levels = [level_entry(i) for i in range(1, 51)]
    with open(os.path.join(DATA, "levels.json"), "w", encoding="utf-8") as f:
        json.dump(levels, f, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA, "worlds.json"), "w", encoding="utf-8") as f:
        json.dump(WORLDS, f, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA, "items.json"), "w", encoding="utf-8") as f:
        json.dump(ITEMS, f, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA, "quests.json"), "w", encoding="utf-8") as f:
        json.dump(QUESTS, f, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA, "achievements.json"), "w", encoding="utf-8") as f:
        json.dump(ACHIEVEMENTS, f, ensure_ascii=False, indent=1)
    print("data written:", len(levels), "levels,", len(ITEMS), "items,", len(QUESTS), "quests")


if __name__ == "__main__":
    main()
