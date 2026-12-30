# 07. kapitulua: Goi-Mailako Funtzioak eta Izerdirik Gabeko Paralelismoa (Ez `Mutex`-ik, ez `Deadlock`-ik)

Ia programazio-lengoaia guztietan une dramatiko bat egoten da proiektu baten bizitzan: bilera batean norbaitek honako hau esaten duen eguna:

> *"Hau motel doa. Hariekin paralelizatu behar da."*

Isiltasuna nagusitzen da aretoan. Mundu guztiak daki zer datorren ondoren: asteak ilargi beteko astearteetan bakarrik gertatzen diren *race condition* mamuak, elkar-blokeatzeak (*deadlock*-ak) eta erreproduzitu ezinezko erroreak ehizatzen.

Ridgunen, norbaitek *"paralelizatu egin behar da"* esaten duenean, nahikoa da zerrenda-eragiketen aurrean `||` jartzea (**`||map`** eta **`||filter`**) edo zure kalkuluak `->` geziak dituen `||` bloke paralelo batean jartzea eta kafe bat hartzera joatea.

Zergatik? **Zure funtzioak puruak direnean eta zure datuak aldaezinak direnean lehenespenez, aldi berean lanean ari diren bi PUZ nukleok ezin diotelako inoiz elkarri mahuka zapaldu**.

Ikus dezagun urratsez urrats.

---

## 7.1. Funtzioak jasotzen dituzten funtzioak: `map`, `||map`, `filter`, `||filter` eta `fold`

Ridgunen funtzio bat beste balio bat gehiago da. Parametro bidez pasa dezakezu `7` zenbakia pasatzen duzun bezalaxe.

Lengoaiak bilduma-konbinatzaileak dakartza seriean, zerrendak eskuzko errekurtsio bakar bat ere idatzi gabe eraldatzeko, bai modu sekuentzialean (`map`, `filter`, `fold`) bai nukleo anitzeko modu paraleloan `||` aurrizkiarekin (**`||map`**, **`||filter`**):

### 1. `map` (sekuentziala) eta `||map` (nukleo anitzeko paraleloa)
Demagun `garestia Int => Int` funtzio bat eta zenbakiak dituen zerrenda bat dituzula:

```ridgun
garestia Int => Int
garestia x   =  (x * x) + (x * 3)

main => ()
main =
  datuak = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Sekuentzial zorrotza ezkerretik eskuinera:
  r1 = datuak map garestia
  -- Nukleo anitzeko paraleloa `||` aurrizkiarekin:
  r2 = datuak ||map garestia
  echo r1
  echo r2
```

- **`map`**-ekin, Ridgunek funtzioa elementuz elementu aplikatzen du ezkerretik eskuinera uneko harian (zerrenda txikietarako edo ordenatutako sarrera/irteera efektuak dituzten funtzioetarako bikaina).
- **`||map`**-ekin, Ridgunen runtime-ak `datuak` zerrendako elementuak zure prozesadoreko hari langileen artean banatzen ditu eta azken zerrenda **zehazki ordena berean** berreraikitzen du, `xs ||map f == xs map f` bermatuz.

### 2. `filter` (sekuentziala) eta `||filter` (paraleloa): Baldintza bat betetzen dutenekin bakarrik geratzea
`Bool` itzultzen duen funtzio bat (*predikatu* bat) eta zerrenda bat pasatzen dizkiozu:

```ridgun
positiboa da Int => Bool
positiboa da n   =  n > 0

main => ()
main =
  garbiak = [-5, 10, 0, -2, 42] filter positiboa da
  garbiak_par = [-5, 10, 0, -2, 42] ||filter positiboa da
  echo garbiak      -- [10, 42] inprimatzen du
  echo garbiak_par  -- [10, 42] inprimatzen du
```

### 3. `fold`: Zerrenda oso bat emaitza bakar batera murriztea
Bi argumentuko funtzio konbinatzaile bat `(Metatua Elementua => Metatua)`, hasierako balioa eta zerrenda pasatzen dizkiozu:

```ridgun
metatu biderkadura Int Int => Int
metatu biderkadura acc x   =  acc * x

main => ()
main =
  echo ([2, 3, 4, 5] fold (metatu biderkadura) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### Nola idazten dut nik beste funtzio bat jasotzen duen nire funtzio propioa?
Oso erraz: mota-sinaduran funtzio gonbidatuaren sinadura parentesi artean jartzen duzu `(Sarrera => Irteera)`:

```ridgun
exekutatu bi aldiz (A => A) A => A
exekutatu bi aldiz f        x =  f (f x)
```

### 4. Ezkerretik eskuinerako hodi arinak (`->`) — % 100 Ridgun estiloa!
Hainbat eraldaketa kateatzen dituzunean (`map`, `filter`, `fold` edo zure funtzio eta `op ::` eragile propioak), parentesiak eskuinetik ezkerrera habiaratzeak (`compact l (filter (map xs f) g)`) barrutik kanpora irakurtzera behartzen zaitu.

Ridgunen, **gomendatutako estilo idiomatikoa (`2b`)** ezkerretik eskuinera irakurtzen da **`->`** hodi-eragilearekin, non **ezkerretik datorrena beti hurrengo funtzioaren edo `op ::`-aren lehen argumentu gisa sartzen den**:

```ridgun
-- Ridgunen gomendatutako estilo idiomatikoa (2b):
xs map (x => x * 2) -> filter (x => x > 10) -> fold (acc x => acc + x) 0 -> emaitza

-- Eta funtzio batek tupla bat itzultzen badu, maskara batekin iragazi eta berez desegituratzen da:
parseatu paketea "v0.9.9" -> (+ _ _ +) -> konbinatu kodea -> laburpena
```

Gainera, albo-ondorioak dituen edozein adierazpen (sistemari deitu) bere lerroan bakarrik jar daiteke `echo` edo `_ =` aldagai muturik gabe, edo `-> ()`-n amaitu bere itzulera esplizituki baztertu nahi baduzu.

Baina ezerk erabiltzen ez duen balioa duen lerro batek zerbait *egin* behar du. `report 3` bakarrik lerro batean, `report`-ek testu bat eraiki besterik egiten ez duenean, testua kalkulatu eta bota egingo luke: lerro hori ez da eraikitzen, ezta `-> ()`-rekin ere, eta mezuak balioa erabiltzeko (`echo (report 3)`, izen bat) edo lerroa ezabatzeko esaten dizu. Ez duzu inoiz ezer markatzen: konpiladoreak berak daki zein funtziok egiten duten zerbait (inprimatu, programatik kanpo irakurri edo idatzi, `mut` eremu bat edo tentsore bat bere lekuan idatzi, eman zaien funtzio bati deitu, edo horrelakoren bat erabili), `mut` eremua duten motak zein diren dakien bezala.

### 5. Itxitura lexikoak eta funtzio anonimoak (`(x => expr)`, `(acc x => expr)`)
Unean bertan funtzio labur bat pasa nahi duzunean edo uneko esparruko aldagai lokalak (desplazamendu bat, aurrizki bat edo saio aktibo bat) atzeman nahi dituzunean funtzio global laguntzaile bat deklaratu gabe, **itxitura lexiko** bat erabiltzen duzu parentesi artean **`=>`**-rekin:

```ridgun
fn :: prozesatu saioarekin => [Int]
      prozesatu saioarekin =
        oinarria    = 10
        hobaria     = 3
        batuak      = [1, 2, 3] map (x => x + oinarria)
        iragaziak   = [1, 2, 3, 4] filter (x => x >= hobaria)
        guztira     = [1, 2, 3] fold (acc x => acc + x + hobaria) 0
        bikoteak    = [(1, 2), (3, 4)] map ((a b) => a + b + oinarria)
        batuak :: iragaziak :: [guztira] :: bikoteak
```

Bost arauk mantentzen dituzte lambdak garbi eta anbiguotasunik gabe:
- **Parentesiak derrigorrezkoak**: lambda oro beti doa parentesi artean `(... => ...)`.
- **Parametrorik gabeko lambda (`(=> expr)`)**: `fn :: main => ()`-k `=>` aurretik `()` ez daraman bezala, parametrorik gabeko lambda `(=> expr)` idazten da (eta bere mota `(=> Mota)` da), inoiz ez `(() => expr)`.
- **Parametro anitz vs. tupla (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)`-k bi parametro bereiz jasotzen ditu; `((a b) => ...)`-k tupla bakar bat jasotzen du eta desegituratu egiten du.
- **Lerro anitzeko gorputza**: `=>` ondoren lerro-jauzi bat jartzen baduzu, koskatutako urrats anitzeko bloke bat idatz dezakezu ixteko `)` aurretik:
  ```ridgun
  bikoitzak = [1, 2, 3] map (x =>
    urratsa = x * 2
    urratsa + oinarria
  )
  ```
- **Maiuskulak vs. minuskulak**: `(Conn => Conn)` funtzio-mota bat da (hasiera maiuskulaz) eta `(conn => conn)` lambda balio bat da (hasiera minuskulaz).

Atzemandako aldagaiak (`oinarria`, `hobaria`) automatikoki paketatzen dira memoria-kudeaketa deterministarekin (`RMM1`/`RMM2`), ihesik gabe eta zabor-biltzailearen etenik gabe.

---

## 7.2. Koroaren bitxia: `||` blokeak `->` geziekin Grafo Paralelo (DAG) gisa

Hemen aldatzen du Ridgunek zure pentsamoldea.

Lengoaia inperatibo arrunt batean, hiru lerro jarraian idazten dituzunean:
1. Lehenengo 1. lerroa exekutatzen da.
2. Gero 2. lerroa (nahiz eta 1. lerroarekin inolako zerikusirik ez izan).
3. Gero 3. lerroa.

Hori ordenagailua betaurreko ilunekin lan egitera behartzea da. Ridgunen, **`||`** barra paraleloak **`->`** geziekin erabiltzen dituzunean (`where` bezalako inongo hitz gakorik idatzi beharrik gabe), ez zara agindu sekuentzialak ematen ari: zein kalkuluk zein aldagai elikatzen duen dioen **Grafo Azikliko Zuzendu (DAG)** bat marrazten ari zara:

```ridgun
fib Int => Int
fib 0   =  0
fib 1   =  1
fib n   =  (fib (n - 1)) + (fib (n - 2))

fact Int => Int
fact 0   =  1
fact n   =  n * (fact (n - 1))

super kalkulua => Int
super kalkulua =  ezker_adarra + eskuin_adarra
  || fib 10 -> ezker_adarra
  || fact 6 -> eskuin_adarra
```

Irakurri ozenki:
- *"`ezker_adarra + eskuin_adarra` kalkulatu nahi dut, bitartean paraleloan (`||`) `fib 10` `ezker_adarra`-ra doalarik (`->`) eta `fact 6` `eskuin_adarra`-ra doalarik (`->`)."*

### Zer egiten duen `ridgunc`-ek oihalaren atzean zure `||` lerroekin:
1. `->` geziei begiratzen die eta mendekotasun-zuhaitza (DAG) osatzen du.
2. **Zikloak estatikoki ehizatzen ditu**: hutsez `|| a + 1 -> b` eta `|| b + 1 -> a` idazten badituzu, konpiladoreak berehala esaten dizu *"Geldi hor! Mendekotasun zirkular bat dago"* eta ez dizu blokeo infinito bat konpilatzen uzten.
3. Ikusten du `fib 10` eta `fact 6` ez daudela elkarren menpe, beraz argi berdea dute paraleloan exekutatzeko `ezker_adarra + eskuin_adarra`-n batu aurretik.

Are gehiago, hainbat solairuko hodi bat munta dezakezu `||` bloke berean —adierazpenaren oinean zein `=` ondoren bertan— eta konpiladoreak bere kabuz ondorioztatuko du zein solairu joan daitezkeen batera eta zeintzuek itxaron behar duten:

```ridgun
hiruhileko balantzea Int => Int
hiruhileko balantzea oinarria =
  || oinarria * 100                   -> salmenta_gordinak
  || oinarria * 40                    -> kostu_finkoak
  || salmenta_gordinak - kostu_finkoak -> irabazi_gordina
  irabazi_gordina * 80 / 100
```

Erreparatu azken `||` lerroaren ondoko lerroari: `||` lerroen zutabean hasten da, beraz bloke paraleloa ixten du eta haren ondoren exekutatzen da. Hemen `salmenta_gordinak` eta `kostu_finkoak` paraleloan abiarazten dira; biak prest daudenean `irabazi_gordina` kalkulatzen da, eta azkenik `irabazi_gordina * 80 / 100` itzultzen da. Dena `async`, `Future`, `Promise` edo `Mutex` bakar bat ere gabe.

### `||` lerro batek irakurri ezin duena (eta zergatik dagoen arau hau)

`||` lerro batek ez du une finkorik: konpiladoreak nahi duenean kalkulatzen du, bere kodearen hasieraren eta bere lehen erabileraren artean. Horregatik ezin du irakurri bere kodeak aldatzen duen ezer, erabili aurretik edo ondoren: idazten duzun tentsore bat, `mut` aldagai bat. Hala egiten badu, konpiladoreak baztertu egiten du eta lerro arrunt gisa idazteko eskatzen dizu, bere ordenan:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> orain        -- lerro arrunta: bere kodeak aldatzen du irakurtzen duena
```

Arau hau ez da beharrezkoa programak zentzua izan dezan: konpiladoreak lerroari eman liezaioke irakurtzen duenaren balioa bere lehen erabileran. Zure tranpa propioetatik babesteko bakarrik dago. Hura gabe, lerro batek zein balio ikusten duen jakiteko, programaren fluxua jarraitu beharko zenuke eta begiratu bere lehen erabilera idazketa bakoitzaren aurretik edo ondoren dagoen. Hori da Haskellen ebaluazio alferraren arazoa, eta Ridgunek nahiago du zure kodea goitik behera irakurtzea, ezustekorik gabe.

Kanpoko mundua beste kontu bat da: erlojua, fitxategi bat edo sarea aldatzen dira zure programak ezer egin gabe. Hura irakurtzen duen edo haren gainean jarduten duen `||` lerro batek programak bere balioa behar duen unean egiten du, bere lehen erabileran, eta horrela mundua ikusten du une horretan dagoen bezala. Kode bereko beste zati batek ere kanpoko mundua ukitzen badu eta bietako batek aldatzen badu, lerroa lerro arrunt gisa idazten da.

Programak puntu berean hainbat `||` lerro behar dituenean, aldi berean hasten dira. `a + b` adierazpenean bi eragigaiak behar dira: haien ordenak zein den zein esaten du, ez zein doan lehenengo. Horrela, 200 ms-ko bi eskaerak 200 ms behar dituzte bien artean, ez 400. Beste baten balioa behar duen lerroak bakarrik itxaroten du. Ordena axola bazaizu, idatzi lerro normalak, bata bestearen azpian.

---

## 7.3. Izenik gabeko `||` lasterbidea: Tupla bat itzultzen duten hodi paraleloak

Eta bi edo hiru kalkulu paraleloan abiarazi eta tupla batean elkarrekin jaso nahi badituzu `->` bidez aldagai-izenak asmatu ere egin gabe?

`||` zuzenean erabiltzen duzu:

```ridgun
bikote paraleloa Int => (Int, Int)
bikote paraleloa n   =
  || fib n
  || fact n
```

Zuzena, bisuala eta `(fib n, fact n)` tupla itzultzen du.

---

## 7.4. Eskuzko bolantea nahi duzunean: Agenteen Eredu Natiboa (`agent`, `send ... to`, `receive from`)

`||` eta `||map`-en paralelismo automatikoak kasuen % 90a estaltzen du. Baina zerbitzari iraunkor bat, egoera isolatuko erabiltzaile-saioak, lan-ilara bat edo ekoizle-kontsumitzaile hodi bat programatzen ari zarenean, **memoria isolatuko agente konkurrenteak eta motadun mezu-igarotzea** nahi dituzu.

Ridgunen ez dago `actor ::` bezalako sintaxi arrotz bat asmatu beharrik: **edozein funtzio arrunt (`fn ::` edo `op ::`) agente konkurrente bihurtzen da lerro bakar batean `agent` erabiliz**:

### 1. Egoerarik gabeko eta egoera isolatuko agenteak (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (nire funtzioa)`: `M => R` funtzio bat `Agent M R` motako egoerarik gabeko agente bihurtzen du.
- `ag = agent (egoeradun funtzioa) hasierako_egoera`: `S M => S` (edo `S M => S R`) funtzio bat egoera isolatuko agente bihurtzen du, mezuz mezu bere egoera gogoratuz `Mutex` bakar bat ere gabe.
- `r = send msg to ag` (edo argumentu askorekin: `r = send a b to ag`): motadun mezu bat bidaltzen du agentearen postontzira. `send`-ek balio bat ematen du: mezu horren erantzuna, eta ez beste inorena, egongo den lekua (`r`, `Reply R` motakoa). Inork balio hori erabiltzen ez badu, erantzuna askatzen da urratsa amaitzean.
- `em = receive from r` (edo `try receive from r` blokeatu gabe): leku horretan dagoen erantzuna ematen du. Erantzuna bertan geratzen da: bi aldiz hartzeak balio bera ematen du bi aldiz.
- `em = ask msg to ag`: bidali eta erantzunaren zain geratzen da, `receive from (send msg to ag)` bezala.
- `stop ag`: agentea gelditzen du eta bere egoera automatikoki askatzen du `RMM1`/`RMM2` bidez.

```ridgun
fn :: gehitu bisita Int Int => Int
      gehitu bisita met n   =  met + n

fn :: prozesatu sorta Int Int => Int
      prozesatu sorta id  t   =  (id * 100) + t

fn :: main => ()
      main =
        kontagailua = agent (gehitu bisita) 10
        r1 = send 5 to kontagailua
        r2 = send 7 to kontagailua
        b1 = receive from r1
        b2 = receive from r2
        stop kontagailua

        langilea = agent (prozesatu sorta)
        r3 = send 3 25 to langilea
        sorta = receive from r3
        stop langilea
        echo "Bisitak:" b1 "->" b2 "| Sorta:" sorta
```

### 2. Aukeraketa adimenduna konpilazio-garaian (*Green Threads* vs. Kerneleko Benetako Hariak)
Ohiko galdera bat hau da: *"`||` blokeek, `||map`-ek eta `agent` agenteek beti sortzen al dituzte sistema eragilearen hariak, ala ataza arin gisa exekutatzen dira?"*

Ridgunen, **konpiladoreak zure ordez hartzen du erabaki hori funtzio bakoitza estatikoki aztertuz**:
- **Funtzio arinak (`TierTrivial` / `StratInlineSequential`)**: `||`, `||map`, `||filter` edo `agent`-era pasatzen duzun funtzioak sakonera txikia badu (aritmetika, kateen formateatzea, HTTP saio baten egoera-trantsizio azkarra), sistema eragilearen hariak berotzeak kalkuluak berak baino gehiago balioko luke. Konpiladoreak *green-thread* urrats ultraarin gisa exekutatzen du, `SYS_clone` gainkargarik gabe.
- **Kalkulu astunak edo errekurtsibo sakonak (`TierDynamicRecursive` / `TierHeavyCPU`)**: Funtzioak errekurtsio sakona (`fib` edo `fact` bezala) edo tentsore-aljebra (`einsum`, `hadamard`, `@`) badu, konpiladoreak automatikoki sortzen du nukleo anitzeko bidalketa **kerneleko benetako harien gainean (`SYS_clone`)**, `||` adarrak edo `agent`-aren mezu-ilara zure PUZ nukleo guztietan benetako paraleloan prozesatuz.

### 3. Erantzun bati denbora-mugarekin itxarotea (`receive from timeout`)
`receive from timeout r n` formak `r` lekuko erantzunari itxaroten dio, gehienez `n` milisegundoz. `Result T ReplyErr` bat itzultzen du: `Ok balioa`, berehala erantzuna jada bertan badago; `Err Stopped`, agentea mezu hori hasi aurretik gelditu bezain laster, erantzuna ez baita inoiz iritsiko; edo `Err Timeout` denbora lehenago igarotzen bada. (`receive from` eta `ask` formek ezin dute errorerik eman: kasu horretan programa gelditu egiten da eta lerroa esaten du.) Itxaroten duen haria lo dago, eta lekuak bere mezua gordetzen du: erantzuna geroago har dezakezu. `ReplyErr` mota deklaratuen bildura bat da (`type ReplyErr = Timeout | Stopped`); beraz, `Result T ReplyErr` batek balio du `Result T AppErr` bat espero den lekuan ere, `type AppErr = ReplyErr | FileErr` izanik.

```ridgun
fn :: bikoitz motela Int => Int
      bikoitz motela n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (bikoitz motela)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

Ridgunek ez du kanalik: balio bat `send v to ag` bidez ematen da, `ag` hustubide-agente bat edo lana bere urratsean egiten duen agente bat izanik. Itxaron behar duen bidaltzaileak `ask` erabiltzen du, edo `mailbox N block` duen hustubide bat.

### 4. Hustubide-agenteak (*fire-and-forget* `agent sink`), eta programa baten agente bakarra (`idem ::`)
Ikuskaritza asinkronoa, metrikak edo trazabilitate zeharkakoa behar dituzunean sinadura guztiak zikindu gabe eta irakurri gabeko erantzunak irteera-ilaran pilatu gabe, Ridgunek **hustubide-agenteak (`agent sink`)** eta **`idem ::` funtzioak** eskaintzen ditu (`agent dropped`, `agent flush`, `agent state`), baita langile anitzen artean parteka daitezkeen `Agent` deskribatzaileak ere. `idem ::` funtzio batek bere gorputza behin exekutatzen du argumentu desberdin bakoitzeko: argumenturik gabe (`idem :: audit log => SinkAgent Int [Int]`) agente bera ematen dio deitzen dion orori, eta haren mezuak `main` amaitzean prozesatzen dira; argumentuekin (`idem :: binomial Int Int => Int`) dei bakoitzaren emaitza gordetzen du.

Eta orain, lotu gerrikoa **08. kapitulurako**, amaiera handirako: **konpilazio-garaian egiaztatutako dimentsioak dituzten tentsoreak, memoria-eskualde deterministak eta UNIX/POSIX sistemen programazioa**.
