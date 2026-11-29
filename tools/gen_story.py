"""Story, boss lore and ending script for MOTRAT E HUMBURA."""
from __future__ import annotations

import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")

WORLDS = {
    1: dict(
        intro="Pylli i shtëpisë nuk është më i njëjti. Diçka mungon — dhe ajo diçka është Melissa.",
        outro="Porta e dritës të çon drejt livadheve. Aty fillon kërkimi i vërtetë.",
    ),
    2: dict(
        intro="Livadhet e Dritës janë plot ngjyra, por hijet kanë filluar të zgjasin.",
        outro="Fitorja mbi Gardianin hap rrugën drejt hënës. Fjalët e tij mbeten varur në ajër.",
    ),
    3: dict(
        intro="Fshati i Hënës nuk fle kurrë. Nën dritën e saj, edhe kujtimet bëhen hije.",
        outro="Zonja e Hijeve u shpërnda. E vërteta për vulën është më e rëndë se çdo betejë.",
    ),
    4: dict(
        intro="Kënetat e Mjegullës mbajnë erë të vjetër dhe të vërteta të varrosura.",
        outro="Përbindëshi ra. Mjegulla u hap dhe kristalet filluan të këndojnë.",
    ),
    5: dict(
        intro="Shpellat e Kristalta kujtojnë gjithçka që prekin. Edhe atë që ti do të harroje.",
        outro="Golemi u thye. Brenda kristalit, e vërteta për Melissa-n më pret.",
    ),
    6: dict(
        intro="Bora mbulon gjurmët, por jo peshën në gjoksin tënd.",
        outro="Dragoi u shndërrua në dritë. Rruga drejt pyjeve të lashta është e hapur.",
    ),
    7: dict(
        intro="Pemët këtu janë më të vjetra se mbretëritë. Rrënjët e tyre mbajnë sekretin e vulës.",
        outro="Kujdestari u përkul. Dy fuqitë u bashkuan në shkopin tënd.",
    ),
    8: dict(
        intro="Shkretëtira e Hirit mbulon qytete të tëra. Nën rërë, historia pret të dëgjohet.",
        outro="Mbreti u shpërnda në rërë. Sekreti i Kuçedrës është i plotë — dhe i tmerrshëm.",
    ),
    9: dict(
        intro="Ishujt e Stuhisë lëvizin mes rrufeve. Çdo hap është një betejë me erën.",
        outro="Gjiganti u përkul. Porta e errësirës është e hapur. Nuk ka më kthim.",
    ),
    10: dict(
        intro="Kështjella e Kuçedrës është zemra e errësirës. Këtu mbaron udhëtimi — ose fillon e vërteta.",
        outro="Kuçedra u shpërnda. Motrat më në fund janë bashkë.",
    ),
}

LEVELS = {
    1: ("Shtëpia ka mbetur pa zë. Derën e gjej të hapur, çajin e ftohtë dhe karrigen e Melissa-s të shtyrë mënjanë.",
        "Mbi tavolinë gjeta shkopin e saj të vogël. Drita brenda tij pulson drejt dritares — drejt pyllit."),
    2: ("Bari i mëngjesit është i rënduar nga vesa. Mes gjetheve dalloj gjurmë të vogla, si të dikujt që vraponte.",
        "Gjurmët ndalen te ura e vjetër. Në dërrasa ka një copë fjongo të kuqe — fjongoja e Melissa-s."),
    3: ("Ura kërcet nën hapat e mi. Poshtë, përroi mban mend çdo fjalë që i kemi thënë.",
        "Në mes të urës gjeta një gur të gdhendur me një gjarpër të përdredhur. Melissa nuk do ta linte vetë."),
    4: ("Përtej përroit, pylli ndryshon. Dritat vijnë nga brenda tokës.",
        "Një zë i butë më thirri me emrin tim. Ishte zëri i Melissa-s, por vinte nga larg — shumë larg."),
    5: ("Shtegu nuk është në asnjë hartë. Megjithatë, diçka në gji më shtyn ta ndjek.",
        "Në fund të shtegut gjeta një portë drite. Kur e preka, pylli u hap para meje si një libër."),
    6: ("Livadhet shtrihen përpara si një det i artë. Era mban erë mjalti dhe shiu.",
        "Bletët fluturojnë në një rreth të çuditshëm. Në qendër, një gjurmë e vogël djeg barin."),
    7: ("Fshati duket i braktisur, por perdet lëvizin. Dikush po më vëzhgon.",
        "Nona Mira më dha një kapelë prej gjetheve dhe më tha se Melissa kaloi këtej para se të binte nata."),
    8: ("Pas shtëpisë së Nona Mirës, një derë e vogël çon në një kopsht që nuk duhet të ekzistojë.",
        "Në qendër të kopshtit gjeta fragmentin e parë të kujtimit. Kur e preka, pashë Melissa-n duke qarë."),
    9: ("Dhelpra e artë ruhet nga hijet. Shpella mban erë tokë të lashtë.",
        "Dhelpra më çoi te një mur me simbole. Njëri prej tyre njihte emrin tim."),
    10: ("Kulla qëndron mbi fusha si një gisht i ngritur. Gardiani i Fushave nuk fle.",
         "Gardiani ra, dhe me të u hap rruga drejt hënës. Por fjalët e tij më ndjekin: 'Ajo nuk u rrëmbye. Ajo zgjodhi.'"),
    11: ("Hëna është gjithmonë në të njëjtin vend. Rruga e saj ndriçon vetëm hapat e mi.",
         "Në pyllin e argjendtë, gjethet kujtojnë zëra. Një prej tyre më flet me zërin e nënës."),
    12: ("Pemët janë të bardha si kocka. Mes tyre, letra të vjetra fluturojnë pa erë.",
         "Mësuesja Arta më tha se Melissa kërkonte një pasqyrë që tregon të vërtetën."),
    13: ("Këmbanat bien pa ndonjë dorë. Çdo tingull hap një kujtim që nuk ishte i imi.",
         "Kur këmbanat heshtën, pashë një vajzë me flokë të gjatë duke ecur në ajër. Ishte Melissa — ose hije e saj."),
    14: ("Tempulli nuk ka dyer. Hyrja shfaqet vetëm kur mbyll sytë.",
         "Pasqyra e tempullit tregoi një të vërtetë: Melissa nuk u rrëmbye. Ajo u lidh me Kuçedrën për ta mbajtur të fjetur."),
    15: ("Në majë të tempullit, Zonja e Hijeve mban çelësin e vulës.",
         "Zonja e Hijeve u shpërnda si tym. Para se të zhdukej, pëshpëriti: 'Mos e zgjo. Vetëm ajo e mban të mbyllur.'"),
    16: ("Uji është i zi dhe i qetë. Nën sipërfaqe, diçka merr frymë.",
         "Në fund të ujit gjeta ditarin e një priftëreshe. Faqja e fundit thotë: 'Kuçedra ushqehet me kujtime.'"),
    17: ("Çdo bimë në këtë shteg ka gjemba. Edhe ajri duket i hidhur.",
         "Bretkosat e vogla më çuan te një burim i pastër. Aty, uji tregonte fytyrën e Melissa-s."),
    18: ("Rrënjët lëvizin kur nuk i shikon. Ato më thirrën me zëra njerëzish.",
         "Plaku Dran e gjeti nipin e tij të fjetur mes rrënjëve. Fëmija mbante një fragment kujtimi."),
    19: ("Këneta fshin çdo gjurmë. Vetëm zemra e mban drejtimin.",
         "Fragmenti i dytë i kujtimit më tregoi natën kur Melissa u largua: ajo qante, por nuk u kthye."),
    20: ("Në zemër të kënetës, Përbindëshi i Kënetës ruan një portë tjetër.",
         "Përbindëshi ra dhe mjegulla u hap. Përtej saj, kristalet ndriçuan si yje nën tokë."),
    21: ("Kristalet këndojnë kur i prek. Zëri i tyre ngjan me atë të Melissa-s.",
         "Një tunel drite më çoi te minierat. Aty kishte gjurmë të freskëta — dikush kishte kaluar para meje."),
    22: ("Makinat e vjetra ende lëvizin. Ato nuk pyesin pse.",
         "Në një ditar minatori gjeta emrin e nënës. Ajo kishte zbritur këtu shumë kohë më parë."),
    23: ("Lumi rrjedh përmes gurit si një damar i gjallë.",
         "Kopshtari Bel më dha tri fara drite. Ai tha se Melissa i kishte mbjellë para se të ikte."),
    24: ("Pasqyrat nuk tregojnë fytyrën time. Ato tregojnë atë që kam harruar.",
         "Në pasqyrën e fundit pashë veten duke u larguar nga Melissa. Nuk e mbaja mend. Tani e mbaj."),
    25: ("Kristali i Lashtë ruan kujtimet e të gjithëve që kanë hyrë këtu. Golemi Kristalor nuk lejon askënd të dalë.",
         "Golemi u thye në mijëra drita. Brenda kristalit gjeta të vërtetën: Melissa u flijua për të më shpëtuar mua."),
    26: ("Bora mbulon gjurmët, por jo peshën në gjoksin tim.",
         "Në një strehë të vogël gjeta një fustan dimri qepur me dorë. Brenda tij, një shënim: 'Për motrën time, kur të kthehem.'"),
    27: ("Ura është e ngrirë në një formë që nuk e mban peshën e kujtimeve.",
         "Nën akull pashë fytyrën e Melissa-s. Ajo buzëqeshi, pastaj u zhduk."),
    28: ("Pemët e bardha nuk kanë hije. Ky është pylli i gjërave që nuk u thanë.",
         "Gjuetari Aron më tregoi një dhelpër të plagosur. Kur e shërova, ajo më çoi te tempulli."),
    29: ("Tempulli i Akullit ruan kujtimet e atyre që nuk mund të vdesin.",
         "Brenda tempullit gjeta fragmentin e tretë. Ai tregonte Melissa-n duke u lidhur me Kuçedrën, duke qeshur për të mos qarë."),
    30: ("Dragoi i Akullit fle mbi një mal kujtimesh. Zgjimi i tij është çmimi i së vërtetës.",
         "Dragoi u shndërrua në dritë. Para se të shuhej, më tha: 'Ajo është ende atje. Dhe të pret.'"),
    31: ("Rrënjët janë më të mëdha se shtëpitë. Ato mbajnë peshën e një pylli të tërë.",
         "Në majë të rrënjëve gjeta një fshat të ndërtuar mbi pemë. Fëmijët këndonin një këngë për dy motra."),
    32: ("Fshati më pret me drita dhe sy të heshtur. Ata e dinë pse jam këtu.",
         "Fanorja Lira më tha se dritat e fshatit u shuan kur Kuçedra u zgjua. Por Melissa i mbajti ndezur brenda vetes."),
    33: ("Rrënojat nuk janë të vdekura. Ato rriten mbi vetvete.",
         "Në rrënoja gjeta një mburojë me stemën e familjes sime. Nëna kishte qenë kujdestare e pyllit."),
    34: ("Kujdestarët më shikojnë nga hijet. Ata nuk më sulmojnë — më provojnë.",
         "Prova e fundit ishte e thjeshtë: të pranoja të vërtetën pa u thyer. E pranova."),
    35: ("Kujdestari i Lashtë ruan zemrën e pyllit. Ai nuk do të më lërë ta marr pa çmim.",
         "Kujdestari u përkul dhe më dha bekimin e pyllit. Dy fuqitë u bashkuan në shkopin tim."),
    36: ("Rëra digjet edhe në hije. Dielli nuk lëviz, si të kishte harruar kohën.",
         "Në horizont pashë një varrezë të madhe. Mbi të, një simbol i njëjti me atë në urë."),
    37: ("Varri i Mbretit është i hapur. Brenda, era flet me zërin e të vdekurve.",
         "Në dhomën e thesarit gjeta varësen e Melissa-s. Ajo ende mban erën e shtëpisë."),
    38: ("Nën rërë, një qytet i tërë pret të dëgjojë historinë e tij.",
         "Muret tregojnë historinë e Kuçedrës: nuk ishte një përbindësh, por një zemër e thyer që u mbyll në errësirë."),
    39: ("Zjarri i tempullit nuk djeg lëkurën. Djeg gënjeshtrat.",
         "Në flakë pashë të vërtetën e plotë: Melissa u lidh me Kuçedrën për të më shpëtuar, jo për të më lënë."),
    40: ("Mbreti i Hirit ruan sekretin e fundit. Ai nuk do të më lërë ta marr gjallë.",
         "Mbreti u shpërnda në rërë. Para se të zhdukej, më tha: 'Kuçedra nuk ka nevojë për një shpëtimtar. Ka nevojë për një motër.'"),
    41: ("Qielli është i thyer në copa. Rrufetë bien pa ndalur mbi ishuj.",
         "Në një ishull të vogël gjeta një fener që ende digjej. Drita e tij tregonte rrugën drejt lartësisë."),
    42: ("Ishujt lëvizin si re të rënda. Çdo hap mund të jetë i fundit.",
         "Në majë të ishullit më të lartë, një zog i stuhisë më dha një pendë. Ajo pulsonte me rrufe."),
    43: ("Ura është ndërtuar nga rrufe të ngrira. Ajo pret një zemër të qetë.",
         "Kalova urën pa u djegur. Në anën tjetër, kalaja e shkatërruar më priste me dyer të hapura."),
    44: ("Kalaja ka mbetur pa mbret, por jo pa hije.",
         "Në sallën e madhe gjeta një portret të Kuçedrës si vajzë. Nën të, emri i nënës sime."),
    45: ("Gjiganti i Stuhisë ruan portën e fundit. Ai nuk është armiku im — është prova e fundit.",
         "Gjiganti u përkul para meje. Porta u hap, dhe era e errësirës më përqafoi si një kujtim i vjetër."),
    46: ("Porta e Ferrit nuk është e nxehtë. Është e ftohtë si një zemër që ka harruar të rrahë.",
         "Brenda portës gjeta korridore pa fund. Në mure, emrat e të gjithë atyre që Kuçedra i ka mbajtur brenda."),
    47: ("Korridoret më njohin. Ato më thërrasin me zërin e Melissa-s.",
         "Në fund të korridorit pashë një dritë të vogël. Ishte dhoma e Melissa-s — e ruajtur si një kujtim."),
    48: ("Kulla e Magjisë është e gjallë. Ajo ushqehet me magji dhe kujtime.",
         "Në majë të kullës thyeva vulën e parë. Kuçedra ulëriu, dhe kalaja u drodh."),
    49: ("Dhoma e Fronit është e heshtur. Kuçedra më pret, e mbështjellë me dritën e Melissa-s.",
         "Pashë Melissa-n brenda Kuçedrës. Ajo më shikoi dhe buzëqeshi. 'E dija që do të vije,' pëshpëriti."),
    50: ("Nuk ka më rrugë prapa. Vetëm unë, motra ime dhe zemra e errët që na ndan.",
         "Kuçedra u shpërnda. Melissa ra në krahët e mi. Për herë të parë pas shumë vitesh, pylli ishte i qetë."),
}

BOSSES = {
    "gardiani_fushave": dict(
        name="Gardiani i Fushave", title="Rojtari i Barit të Artë",
        intro=["Ndalo, vajzë e pyllit. Asnjë hap më tutje nuk është i yti.",
               "Melissa kaloi këtej. Ajo më kërkoi ta mbaja portën të mbyllur.",
               "Nëse do ta hapësh, duhet ta fitosh."],
        defeat="Ajo nuk u rrëmbye. Ajo zgjodhi. Mos e harro këtë kur ta gjesh.",
    ),
    "zonja_hijeve": dict(
        name="Zonja e Hijeve", title="Mbretëresha e Asaj që Nuk Shihet",
        intro=["Ti mbart dritën e saj. E ndiej edhe këtu, në errësirë.",
               "Melissa bëri një marrëveshje me mua. Ajo e dha emrin e saj për të të ruajtur ty.",
               "Tani më thuaj: kush duhet ta paguajë çmimin?"],
        defeat="Mos e zgjo. Vetëm ajo e mban të mbyllur. Nëse e thyen, errësira do të ketë dy zemra.",
    ),
    "perbindeshi_kenetes": dict(
        name="Përbindëshi i Kënetës", title="Ai që Ha Kujtime",
        intro=["Erdhe të kërkosh atë që humbi. Por këtu, gjithçka humbet.",
               "Unë e ndjeva kur ajo u lidh me Kuçedrën. Qante. Unë e pashë.",
               "Nuk do të dalësh prej këtu me atë kujtim."],
        defeat="Kujtimi yt është i hidhur... por i vërtetë. Merre. Unë nuk dua më.",
    ),
    "golemi_kristalor": dict(
        name="Golemi Kristalor", title="Zemra e Shpellës",
        intro=["Kristali kujton çdo gjë. Edhe atë që ti do të harroje.",
               "Pashë Melissa-n duke u thyer. Pashë ty duke ikur. Pashë të vërtetën.",
               "Nëse do ta shohësh, duhet të më thyesh mua."],
        defeat="Tani e di. Ajo u flijua për ty. Mos e lër flijimin të shkojë dëm.",
    ),
    "dragoi_akullit": dict(
        name="Dragoi i Akullit", title="Ai që Fle mbi Kujtime",
        intro=["Bora mbulon gjithçka. Pse nuk e lë të mbulojë edhe ty?",
               "Ajo erdhi këtu duke qarë. Unë i dhashë strehë. Ti i dhe dhimbje.",
               "Nëse do ta çlirosh, duhet ta kalosh akullin tim."],
        defeat="Ajo është ende atje. Dhe të pret. Shko, vajzë e zjarrit.",
    ),
    "kujdestari_lashtë": dict(
        name="Kujdestari i Lashtë", title="Rrënja e Parë",
        intro=["Unë isha këtu para emrit tënd. Para emrit të saj. Para fjalës 'motër'.",
               "Melissa mbolli një farë në zemrën e Kuçedrës. Ajo farë është ti.",
               "Prova e fundit nuk është të më mundësh. Është të pranosh."],
        defeat="Dy fuqitë u bashkuan. Tani shkopi yt mban dritën e pyllit. Përdore me kujdes.",
    ),
    "mbreti_hirit": dict(
        name="Mbreti i Hirit", title="Ai që Ruani Sekretin e Fundit",
        intro=["Ti kërkon të vërtetën. A e mban dot peshën e saj?",
               "Kuçedra nuk ishte gjithmonë përbindësh. Ishte vajza e një mbretëreshe që harroi ta donte.",
               "Melissa e kuptoi. Ti ende jo."],
        defeat="Kuçedra nuk ka nevojë për një shpëtimtar. Ka nevojë për një motër. Shko.",
    ),
    "gjiganti_stuhise": dict(
        name="Gjiganti i Stuhisë", title="Porta e Fundit",
        intro=["Stuhia nuk të ndaloi. As unë nuk do të të ndaloj.",
               "Por dua ta dijë: pse vjen? Për ta shpëtuar, apo për ta marrë mbrapsht?",
               "Përgjigju me zemër, jo me shkop."],
        defeat="Përgjigjja jote është e saktë. Porta është e hapur. Mos e humb veten brenda.",
    ),
    "kucedra": dict(
        name="Kuçedra", title="Zemra e Errët",
        intro=["Elara... ti u rrite.",
               "Ajo më dha gjithçka. Emrin, kujtimet, dritën. Vetëm ty nuk munda ta marr.",
               "Nëse do ta shpëtosh, duhet ta pranosh të vërtetën: ajo nuk është vetëm brenda meje. Edhe ti je."],
        defeat="Faleminderit... që më le të kujtoj si është të jesh e dashur.",
    ),
}

ENDING = [
    dict(bg="castle", speaker="", text="Kështjella u shemb pa zë. Nga gërmadhat u ngrit një dritë e butë, si agimi pas një nate shumë të gjatë."),
    dict(bg="castle", portrait="melissa_sad", speaker="Melissa", text="Elara... ti erdhe. Unë të thashë të mos vije."),
    dict(bg="castle", portrait="elara_worried", speaker="Elara", text="Dhe unë të thashë se nuk do të të lija kurrë vetëm. As atëherë. As tani."),
    dict(bg="forest", portrait="melissa_happy", speaker="Melissa", text="E mban mend ditën kur u grindëm për shkopin e nënës? Ti fituat. Unë qava. Ti më dhe gjysmën tënde."),
    dict(bg="forest", portrait="elara_happy", speaker="Elara", text="Sepse gjysma e një shkopi është më e fortë kur e mban dikush tjetër me ty."),
    dict(bg="meadow", portrait="melissa_neutral", speaker="Melissa", text="Kuçedra nuk ishte e keqe. Ishte e vetmuar. Ashtu si unë, brenda saj."),
    dict(bg="meadow", portrait="elara_neutral", speaker="Elara", text="Nuk do të të lë të jesh e vetmuar më. As ti nuk do të më lësh mua."),
    dict(bg="forest", portrait="melissa_happy", speaker="Melissa", text="Atëherë le të shkojmë në shtëpi. Çaji yt është ftohur prej vitesh."),
    dict(bg="forest", portrait="elara_happy", speaker="Elara", text="Do ta ngroh përsëri. Këtë herë, për të dyja."),
    dict(bg="forest", speaker="", text="Në pyllin e shtëpisë, dy motra ecin krah për krah. Për herë të parë pas shumë vitesh, gjurmët nuk çojnë askund tjetër veç shtëpisë."),
]

POSTGAME = {
    "1": dict(name="Era e Kujtimeve", theme="storm", desc="Kujtimet e humbura fluturojnë në stuhi. Mblidh ato që mbeten."),
    "2": dict(name="Zemra e Akullt", theme="snow", desc="Një dimër që nuk mbaron. Vetëm drita jote mund ta thyejë."),
    "3": dict(name="Pa Hije", theme="castle", desc="Pa Kuçedrën, kalaja është bosh. Por hijet e saj ende kujtojnë."),
}

NPCS = {
    "nona": dict(name="Nona Mira", portrait="elder", lines=[
        "Elara, e dashur! Tri karota të arta më kanë ikur nga shporta. Fëmijët presin supën.",
        "Ato shkëlqejnë pak, si të ishin prej ari. Kërkoji pranë gurëve dhe nën pemët e vjetra.",
    ]),
    "bariu": dict(name="Bariu Ilir", portrait="villager_b", lines=[
        "Macja ime, Shkëndija, nuk zbret nga pema prej mëngjesit.",
        "Kërce mbi degët e trasha dhe afroju ngadalë. Ajo ka frikë nga zërat e lartë.",
    ]),
    "mesuesja": dict(name="Mësuesja Arta", portrait="elder", lines=[
        "Kam shkruar një letër për motrën time larg. Era ma mori nga dora.",
        "Letra ka vulë të kuqe. Duhet të jetë diku mes pemëve të argjendta.",
    ]),
    "plaku": dict(name="Plaku Dran", portrait="elder", lines=[
        "Nipi im shkoi të mbledhë kallama dhe nuk u kthye. Këneta është e rrezikshme...",
        "Nëpër rrënjë ka gjurmë të vogla. Vazhdo t'i ndjekësh, por mos u beso dritave.",
    ]),
    "kopshtari": dict(name="Kopshtari Bel", portrait="hermit", lines=[
        "Kopshti im u tha kur kristalet u errësuan. Tri fara drite do ta kthejnë.",
        "Ato rriten pranë ujit të kristaltë. Kërko aty ku drita thyhet në shumë ngjyra.",
    ]),
    "gjuetari": dict(name="Gjuetari Aron", portrait="villager_c", lines=[
        "Një dhelpër e vogël ka mbetur në kurth. Më duhet bari i bardhë që rritet në shpat.",
        "Bari ndriçon mes borës. Kërko pranë shkëmbinjve, aty ku era nuk fryn.",
    ]),
    "fanorja": dict(name="Fanorja Lira", portrait="villager_a", lines=[
        "Pa dritat, fshati humbet në errësirë. Ndriço tri fenerët, të lutem.",
        "Fenerët janë të shpërndarë nëpër degët e fshatit. Drita do të të tregojë rrugën.",
    ]),
    "shpirti": dict(name="Shpirti i Rërës", portrait="ghost", lines=[
        "Një grua me flokë të gjatë kaloi këtej. Ajo la diçka poshtë rërës, pranë varrit.",
        "Rëra fsheh shumë gjëra. Gërmo aty ku era nuk fryn.",
    ]),
    "tregtari": dict(name="Tregtari i Rrugës", portrait="merchant", lines=[
        "Udhëtime të gjata, çmime të vogla. Shiko, por mos prek pa paguar.",
        "Monedhat e tua janë të mirëseardhura këtu.",
    ]),
}

SHOP_GREETINGS = {
    "tregetari": "Tregtari i Rrugës",
    "hënori": "Hënori i Qetë",
    "pylltari": "Pylltari i Lashtë",
    "rëra": "Tregtari i Rërës",
    "hija": "Tregtari i Hijes",
}


def main():
    os.makedirs(DATA, exist_ok=True)
    story = {
        "worlds": {str(k): v for k, v in WORLDS.items()},
        "levels": {str(k): {"intro": v[0], "end": v[1]} for k, v in LEVELS.items()},
        "bosses": BOSSES,
        "ending": ENDING,
        "postgame": POSTGAME,
        "npcs": NPCS,
        "shops": SHOP_GREETINGS,
        "tutorial": [
            "Lëviz me shigjetat ose A/D. Kërce me Z ose Hapësirë.",
            "Sulmo me X. Magjia me C — kushton magji, por është më e fortë.",
            "Ndërvepro me E. Harta, dyqanet dhe njerëzit presin.",
            "Kërcimi i dytë të shpëton nga greminat. Provoje!",
        ],
    }
    with open(os.path.join(DATA, "story.json"), "w", encoding="utf-8") as f:
        json.dump(story, f, ensure_ascii=False, indent=1)
    print("story written:", len(LEVELS), "levels,", len(BOSSES), "bosses,", len(ENDING), "ending beats")


if __name__ == "__main__":
    main()
