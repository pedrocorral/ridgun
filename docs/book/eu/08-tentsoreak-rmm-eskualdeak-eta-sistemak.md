# 08. kapitulua: Tentsoreak, RMM Memoria Konpilatua (`RMM1`/`RMM2`), Eskualdeak eta Sistemak

Honaino Ridgunen alderdirik atseginena, dotoreena eta matematikoena ikusi dugu: funtzio puruak, datu-mota aljebraikoak, *pattern matching*-a, `|` / `|.` bidezko erabaki-zuhaitzak eta zure prozesadorearen nukleo guztiak `Mutex` triste bat ere eskatu gabe aprobetxatzen dituzten `->` gezidun `||` grafo paraleloak.

Puntu honetara iritsita, sistemetako programatzaile beteranoak eskua altxatu ohi du ikasgelaren atzealdean irribarre erdiarekin eta honako hau galdetu:

> *"Hau guztia ederra da fakturak kalkulatzeko edo ASTak konpilatzeko, baina zer gertatzen da milioika koma higikorreko matrizeak abiadura bizian biderkatu behar ditudanean? Zer gertatzen da memoriarekin? Ba al dago alfonbra azpian ezkutatutako zabor-biltzaile (Garbage Collector) bat unerik txarrenaren zain nire programa 200 milisegundoz izozteko? Eta nola hitz egiten dut benetako Unix sistema eragilearekin?"*

Galdera bikainak. Altxa dezagun Ridgunen kapota sistemen, zenbakizko kalkuluaren eta memoria deterministaren lokatzetara jaistea tokatzen denean nola moldatzen den ikusteko.

---

## 8.1. Memoriaren dilema: ez Garbage Collector-ik, ez Borrow Checker-arekiko borrokarik (`RMM1` eta `RMM2`)

Lengoaia modernoen munduan bi alde adiskidetu ezinak egon ohi dira:

1. **Garbage Collector-aren aldea (Java, Go, Python, JS, Haskell, OCaml):** zuk memoria alai eskatzen duzu eta, noizean behin, zabor-kamioi ikusezin batek zure programaren trafikoa gelditzen du zein objektuk jarraitzen duten bizirik eta zeintzuek ez arakatzeko. Oso erosoa da... sistemako tresna ultra-azkar bat edo latentzia zorrotzeko zerbitzari bat egiten ari zaren arte eta kamioiak bigarren ilaran aparkatzea erabakitzen duen arte.
2. **Eskuzko kontrolaren / Borrow Checker-aren aldea (C, C++, Rust):** ez dago zabor-biltzailerik, baina trukean erakusleak eskuz kudeatu behar dituzu (`Segmentation fault` bat edo *use-after-free* bat jokatuz) edo arratsalde erdia *borrow checker*-arekin negoziatzen eman behar duzu zergatik `'a` ez den `'b` bezainbeste bizi azaltzeko.

Ridgunek dilema hori errotik ebazten du **Ridgun Memory Management (`RMM`)** bidez, bi politika osagarriz (**`RMM1`** eta **`RMM2`**) osatutako sistema determinista bat, **eskualde lexikoekin (`with region`)** konbinatua:

### `RMM1` politika — Memoria Kudeaketa Konpilatua (CMM Lineala eta Baldintzazkoa)
Konpiladoreak funtzio baten barruko aldagai lokalen fluxua estatikoki ezagutzen duenean:
- **CMM Lineala**: `ridgunc`-ek konpilazio-garaian kalkulatzen du zein den aldagai lokal bakoitza (`a`, `b`, ...) irakurtzen den **azken lerroa** eta berehala bere askapen determinista (`rg_cmm_drop`) txertatzen du, edo bere jabetza kopiarik gabe transferitzen du (`rg_cmm_move`) aldagaia emaitza gisa itzultzen denean.
- **CMM Baldintzazkoa (`ptr(a) != ptr(c)`)**: eta `aukeratu cond a b` bezalako funtzio batek exekuzio-garaiko baldintza baten arabera `a` edo `b` itzultzen badu? `ridgunc`-ek arbasoen taula eraikitzen du eta **PUZ ziklo 1eko** erakusle-identitatearen zain bat igortzen du: `b` erabiltzeari uzten bazaio `c` bizirik dagoen bitartean, `if ptr(b) != ptr(c) { free(b) }` egiaztatzen du. Aukeratu ez den adarra berehala askatzen da eta aukeratutakoak osorik irauten du.

### `RMM2` politika — Esleipen bidezko Kontaketa eta Kaskada Estrukturala
Eta zer gertatzen da egiturak beste egitura batzuen barruan sartzen dituzunean (`xs = [a, b]`), aldagai aldakorrak berresleitzen dituzunean (`mut x = ...`) edo dei konplexuak kateatzen dituzunean? Hor sartzen da **`RMM2`**, bizi-ziklo osoa pitzadurarik gabeko lau arau matematikorekin gobernatzen duena:

1. **Funtzio baten sarrerako argumentuak ez dira ukitzen (`+0` sartzean, `-0` irtetean)**: zerrenda edo erregistro bat funtzio bati pasatzeak ez ditu inoiz kontagailuak alferrik handitzen ez txikitzen.
2. **Barneko aldagai lokal batera edo edukiontzi-gelaxka batera egindako esleipen orok `+1` batzen du**:
   - `a = [10, 20]` $\rightarrow$ `M1` blokea `1` kontagailuarekin jaiotzen da.
   - `xs = [a, b]` $\rightarrow$ `xs` zerrenda `1`-ekin jaiotzen da, eta `a` zein `b`-rako erreferentziak gordetzen dituenez, biak `2`-ra igotzen dira.
   - Aldagai aldakor bat berresleitzen baduzu (`mut x = ...` eta gero `x = berria`), `RMM2`-k lehenengo **`+1`** aplikatzen dio balio berriari zaharrari **`-1`** aplikatu aurretik.
3. **Funtziotik irtetean, itzultzen EZ diren aldagai lokalek `-1` jasotzen dute**: egitura baten kontagailua `0`-ra iristen bada, bere memoria berehala askatzen da eta **`-1` kaskadan hedatzen dio, banan-banan, bere seme-alaba zuzen bakoitzari**.
4. **Funtzioak itzulitako balioa iraganean salbuesten da**: aldagai lokaleko bere `-1` jasotzen du baina ez da suntsitzen `return`-a gurutzatzean; horrela, deitu duenak `c = nire funtzioa ()` egiten duenean, esleipenaren `+1` horrek zehazki `1`-ean uzten du.

```ridgun
aukeratu Bool [Int] [Int] => [Int]
aukeratu cond a     b     =
  | cond      = a
  | otherwise = b

adibidea rmm2 Bool => Int
adibidea rmm2 cond =
  a = [10, 20, 30]           -- M1 (rc = 1)
  b = [40, 50, 60]           -- M2 (rc = 1)
  c = aukeratu cond a b      -- `c`-k +1 jasotzen du; aukeratu ez dena hemen bertan hiltzen da (rc -> 0)
  (zenbatu a) + (zenbatu c)  -- Amaitzean, `a`-k eta `c`-k -1 jasotzen dute eta dena 0 bloke bizitan geratzen da
```

---

## 8.2. Kuotadun Eskualde Lexikoak (`with region`): Memoriako suhesiak $O(1)$-ean

`RMM1` eta `RMM2`-z gain, kanpoko sare-pakete bat, fitxategi erraldoi bat edo fidagarriak ez diren datu-sorta bat prozesatzen ari zarenean eta **RAM memoriaren sabai zorrotz bat** jarri nahi duzunean, kalkulua **`with region`** bloke batean biltzen duzu:

```ridgun
prozesatu bilbea String => Result
prozesatu bilbea gordina =
  with region 64_KB do
    garbiak = map garbitu lerroa (banatu lerroak gordina)
    zenbatu baliozkoak garbiak
```

1. **Hardwarean/runtimean bermatutako kuota**: blokearen barruan `64_KB`-tik (`65.536` byte) gora byte bakar bat ere erreserbatzen saiatzen bada, runtime-ak blokea garbi abortatzen du, aldi baterako arena osoa $O(1)$ denbora konstantean askatzen du eta `Err OutOfMemory` itzultzen du prozesua bota gabe.
2. **Berehalako askapena irtetean**: `with region` blokea amaitzen den bezain laster, arenako aldi baterako memoria guztia kolpe batez desagertzen da zatikatzarik utzi gabe.

---

## 8.3. Tentsore Natiboak, Einsteinen Uzkurdura (`@`) eta Dimentsio Sinbolikoak

Inoiz Pythonen NumPy edo PyTorch-ekin programatu baduzu, ziur exekuzioko 41. minutuko errore klasikoa pairatu duzula:

```text
RuntimeError: mat1 and mat2 shapes cannot be multiplied (128x64 and 32x128)
```

Ridgunen, **`Tensor`**-ak lehen mailako herritar natiboak dira eta haien dimentsioak mota-sinaduraren parte dira:

```ridgun
-- (N × K) eta (K × M) sartzen badira, nahitaez (N × M) ateratzen da!
biderkatu matrizeak Tensor[N, K] Tensor[K, M] => Tensor[N, M]
biderkatu matrizeak a            b            =  a_ik @ b_kj
```

Erreparatu bi xehetasun ikusgarri hauei:
1. **Dimentsioen egiaztapen estatikoa (`Tensor[N, K]`)**: lehen matrizearen barneko `K` ardatzak bigarrenaren lehenengo `K` ardatzarekin bat etorri behar du. Bateraezinak diren dimentsioak pasatzen saiatzen bazara, `ridgunc check`-ek ezer exekutatu aurretik gelditzen zaitu.
2. **Einsteinen azpiindizeen notazioa (`a_ik @ b_kj`) eta Hadamard (`a_ij * b_j`)**:
   - **`@`**-rekin, eragile guztietan errepikatzen diren azpiindizeak (`k`) uzkurtu egiten dira (batu egiten dira) eta bakarrak direnak (`i`, `j`) emaitza-tentsorean bizirik ateratzen dira.
   - **`+`, `-`, `*`, `/`**-rekin, azpiindizeek dimentsioak lerrokatzen dituzte eta *broadcasting* automatikoa egiten dute (`a_ij * b_j`-k `a`-ren `i` errenkada bakoitza `b_j` bektorearekin biderkatzen du `unsqueeze` edo `reshape` idatzi beharrik gabe).
3. **Errendimendu handiko tentsore tipatuak (`Tensor[U64 * N]`) eta *in-place* mutazioa `t_(i, j)`-rekin**:
   Sistema kriptografikoetan, simulazio fisikoetan edo aljebra linealean zeinurik gabeko 64 biteko osokoen bloke jarraitu baten gaineko tentsore lauak deklara ditzakezu (`Tensor[U64 * 4]`, `Tensor[U64 * 8 * 16]`), paraleloan eragin `^`-rekin (blokeko XOR natiboa) eta elementuak $O(1)$ denboran irakurri edo idatzi `t_(i)` edo `t_(i, j)` azpiindize esplizituaren sintaxiarekin:
   ```ridgun
   sortu egoera blokea => Tensor[U64 * 2 * 2]
   sortu egoera blokea =
     mut m = tensor fill [2, 2] (u64 0)
     m_(0, 1) = u64 0x6a09e667f3bcc908
     m
   ```

4. **Elementuz elementuko adierazpenak begizta bakarra dira (`((a_i + b_i) xor d_i) rotl 16`)**:
   Azpiindizeekin idatzitako tentsoreen gaineko adierazpen bat elementuz elementu kalkulatzen da, makina-hitzen gaineko begizta bakar batean. Konpiladoreak begizta hori hiru aldiz sortzen du (x86-64 arrunta, AVX2 eta AVX-512) eta programak prozesadoreak duen zabalena exekutatzen du. Ez da eragile bakoitzeko aldi baterako tentsorerik sortzen.
   ```ridgun
   fn :: quarter Tensor[U32 * n] Tensor[U32 * n] Tensor[U32 * n] => Tensor[U32 * n]
         quarter a b d =  ((a_i + b_i) xor d_i) rotl 16

   fn :: low nibble Tensor[U8 * n] => Tensor[U8 * n]
         low nibble a =  (a_i shr 4) and 0x0F

   fn :: sbox Tensor[U8 * n] Tensor[U8 * m] => Tensor[U8 * m]
         sbox table x =  table_(x_i)

   fn :: seal Tensor[U8 * n] Tensor[U32 * n] => Tensor[U8 * n]
         seal msg key =  msg_i xor (key_i as U8)

   fn :: dot Tensor[Real * n] Tensor[Real * n] => Real
         dot a b =  tensor sum (a_i * b_i)
   ```
   - **Eragileak**: `+ - * / %`, `and or xor`, `shl shr rotl rotr`, eta `mulhi`, `clmul`, `clmulhi` biderkadura baten goiko erdirako eta bururakorik gabeko biderkaduretarako. Zenbaki bat eragigai izan daiteke (`a_i + 1`, `a_i and 0xFF`).
   - **Zabalerak**: `Tensor[U8]`, `Tensor[U16]`, `Tensor[U32]` eta `Tensor[U64]` paketatuta gordetzen dira eta beren zabaleran itzulia ematen dute: `0xFFFFFFFF + 2` `Tensor[U32]` batean `1` da.
   - **Indizez**: `table_(x_i)` adierazpenak `x_i` bakoitzak izendatzen duen elementua irakurtzen du (kontsulta-taula bat, permutazio bat), eta `q_(p_i) = v_i` adierazpenak posizio horietan idazten du.
   - **Zabalera aldatzea**: `e as U8` (baita `U16`, `U32`, `U64` ere) adierazpenaren barruan.
   - **Guztizkoak**: adierazpen baten `tensor sum`, `tensor min` eta `tensor max` begizta berean exekutatzen dira.
   - **Sententziak**: forma bereko tentsoreen gaineko segidako sententziak begizta bakar batean elkartzen dira.

---

### Prozesadorearen instrukzioak Ridgunetik irten gabe (`arch ::`)
Algoritmo batzuek instrukzio propioak dituzte prozesadorean (AES, SHA-256). `arch ::` funtzio batek *taldeekin* lan egiten du (`U8`, `U16` edo `U32` motako tentsore txikiak) eta definizio eramangarri bat du, Ridgunen idatzia, baita arkitektura baten instrukzioak izendatzen dituzten aldaerak ere:

```ridgun
arch :: aes last round Tensor[U8 * 16] Tensor[U8 * 16] Tensor[U8 * 256] => Tensor[U8 * 16]
        aes last round s k box =
          t = box_(s_i)
          r = group pick t [0, 5, 10, 15, 4, 9, 14, 3, 8, 13, 2, 7, 12, 1, 6, 11]
          r_i xor k_i
        aes last round s k box on x64 =
          group as u8 (cpu aesenclast (group as u64 s) (group as u64 k))
```

Lehen klausulak leku guztietan funtzionatzen du, baita WebAssemblyn ere. `on x64` klausula programa abiaraztean aukeratzen da, prozesadoreak `aesenclast` baldin badu; ez da idazten zein gaitasun behar den, konpilatzaileak instrukziotik daki. Biek bit berdinak eman behar dituzte: `stable test` komandoak suite bakoitza bigarren aldiz exekutatzen du `RIDGUN_CPU=2` balioarekin, eta horrek definizio eramangarriak behartzen ditu. `on x64 by 4` aldaerak lau talde hartzen ditu aldi berean.

## 8.4. Sistemen POSIX Primitibak

`ridgunc` konpiladorea bera, `stable` kudeatzailea eta Unix sistemetako tresnak Ridgunen idatzita daude. Horretarako, lengoaiak POSIX primitibo zuzenak ditu:

| Primitiba | Sinadura | Zer egiten duen |
|---|---|---|
| `cli args` | `=> [String]` | Komando-lerroko argumentuak (`argv`). |
| `read file` / `write file` | `String => String` / `String String => ()` | Diskoko fitxategien irakurketa eta idazketa osoa. |
| `read bytes` / `write bytes` | `String => Tensor[U8]` / `String Tensor[U8] => ()` | Bytez byteko (`0..255`) irakurketa eta idazketa bitar zehatza. |
| `list dir` / `file lstat` | `String => [String]` / `String => ...` | Direktorioen zerrendatzea eta POSIX metadatuen ikuskapena (`lstat`). |
| `sha256 file` / `sha256 str` / `sha256 raw` | `String => String` | SHA-256 hash kriptografiko natiboa (64 karaktereko hamaseitarrean edo 32 byteko laburpen bitar gordinean `sha256 raw` / `sha256 bytes`-ekin). |
| `sys exec` / `shell exec` | `... => Int` | Sistema eragileko prozesuen exekuzioa. |
| `sys getcwd` / `sys chdir` | `=> String` / `String => Int` | Laneko direktorioa kontsultatu edo aldatu. |
| `sys getenv` / `sys setenv` | `String => String` / `String String => Int` | Prozesuaren ingurune-aldagaiak. |
| `sys getuid` / `sys getgid` | `=> Int` | Prozesuaren benetako UID eta GIDa (`doas`, segurtasun-tresnak). |
| `sys exit` | `Int => ()` | Prozesua irteera-kodearekin amaitu. |

---

## 8.5. Liburutegi Estandarren Ekosistema (`ridgun-libs`)

Konpiladorearen primitibez gain, Ridgunen ekosistema ofizialak Ridgunen bertan osorik idatzitako **38 liburutegi puru (`.ridgunlib`)** biltzen ditu, edozein proiektutan `import <izena>` bidez inporta ditzakezunak:

| Familia | Liburutegiak (`import ...`) |
|---|---|
| **1. Testua, formatuak eta txantiloiak** | `str`, `fmt`, `regex`, `diff`, `template`, `json`, `csv`, `ini`, `codec`, `locale` |
| **2. Bildumak, matematika eta tentsore-aljebra** | `list`, `btree`, `hashmap`, `math`, `tensor`, `linalg` |
| **3. Sistema eragilea, fitxategiak eta CLI** | `posix`, `io`, `path`, `glob`, `cli`, `time`, `log`, `uuid`, `test` |
| **4. Kriptografia eta segurtasuna** | `crypto`, `argon2id`, `jwt`, `hash`, `tls` |
| **5. Sareak, protokoloak eta agenteak** | `socket`, `http`, `ws`, `mail`, `agent`, `pool`, `net_agent`, `ai` |

---

## 8.6. Benetako Kasu-Azterketa: `rg-wc` eraikitzen, Unix tresna paralelo bat

Lotu dezagun 01. kapitulutik honaino ikasitako guztia sistemetako benetako programa batean: Unixeko `wc` tresnaren bertsio paralelo bat (fitxategi anitzetarako lerro- eta byte-kontagailua) Ridgun puruan idatzia:

```ridgun
-- 1. Fitxategi baten metrikak ADT erregistro batekin modelatzen ditugu (06. kapitulua)
type Metrikak = fitxategia: String, lerroak: Int, byteak: Int

-- 2. Lerro-jauziak (ASCII 10 kodea) TCO isats-errekurtsioarekin zenbatzen ditugu (04. kapitulua)
fn :: zenbatu jauziak String Int Int Int => Int
      zenbatu jauziak testua pos ama met =
        | pos >= ama                    = met
        | (str char at testua pos) == 10 = zenbatu jauziak testua (pos + 1) ama (met + 1)
        | otherwise                     = zenbatu jauziak testua (pos + 1) ama met

fn :: lerro kopurua String => Int
      lerro kopurua testua =  zenbatu jauziak testua 0 (str len testua) 0

-- 3. Fitxategi bat aztertzen dugu eta bere Metrikak egitura itzultzen dugu
fn :: aztertu fitxategia String => Metrikak
      aztertu fitxategia bidea  =
        edukia = read file bidea
        || lerro kopurua edukia -> n_lerro
        || str len edukia       -> n_byte ||.
        Metrikak bidea n_lerro n_byte

-- 4. Errenkada bakoitza formateatzen dugu eta guztizkoak `fold` eta `||`-rekin batzen ditugu (07. kapitulua)
fn :: formateatu metrika Metrikak => String
      formateatu metrika m        =  "{lerroak m}\t{byteak m}\t{fitxategia m}"

fn :: batu lerroak Int Metrikak => Int
      batu lerroak acc m        =  acc + (lerroak m)

fn :: batu byteak Int Metrikak => Int
      batu byteak acc m        =  acc + (byteak m)

fn :: sortu txostena [String] => String
      sortu txostena bideak   =
        metrikak = ||map aztertu fitxategia bideak
        || map formateatu metrika metrikak -> errenkadak
        || fold batu lerroak 0 metrikak    -> guztira_l
        || fold batu byteak 0 metrikak     -> guztira_b ||.
        "{errenkadak}\nGuztira: {guztira_l} lerro, {guztira_b} byte"

fn :: main => ()
      main =
        echo (sortu txostena ["README.md", "AGENTS.md"])
```

Gelditu segundo batez ~40 kode-lerro horiei begiratzeko:
- Ez dago `null` bakar bat ere, ez kontrolik gabeko salbuespenik, ez `Mutex`-ik.
- `zenbatu jauziak` 0 pila-byteko `loop` natibo batera konpilatzen da TCO automatikoari esker.
- `||map aztertu fitxategia bideak` deiak fitxategiak paraleloan prozesatzen ditu zure PUZaren nukleo guztietan, eta `||` blokeak aldi berean kalkulatzen ditu formateatutako errenkadak, lerroen guztizkoa eta byteen guztizkoa.
- Aldi baterako memoria modu deterministan askatzen da **`RMM1`/`RMM2`** bidez.
- Eta `ridgunc build rg_wc.ridgun -o rg-wc` exekutatzen duzunean, `/usr/local/bin`-era kopiatzeko prest dagoen ~350 KB-ko bitar natibo autonomo bat lortzen duzu.

---

## 8.7. Azken Ibilbide-Orria: Ridgun Programatzailearen Urrezko 10 Arauak

1. **Idatzi beti lehenengo kontratua (`=>`) eta ondoren ekuazioak (`=`):** motetan lehenengo pentsatzeak konpiladorea zure alde lan egitera bultzatzen du.
2. **Utzi `stable format`-i zure taulak maketatzen:** idatzi zuriune batekin eta utzi tresnari zutabeak, `=>`, `=` eta `->` lerrokatzen.
3. **Gogoratu `=`-ren arau unibertsala:** edozein `=`-ren atzean bloke sekuentzial bat, `|` zain-zuhaitz bat edo `||` grafo paralelo bat ireki dezakezu.
4. **Erabili `|.` eta `||.` habiaratutako bloke bat goiko maila batera itzultzeko ixten duzunean soilik:** mantendu erabaki-zuhaitz sakonak trinko eta anbiguotasunik gabe.
5. **Aldaezina lehenespenez (`x = ...`), aldakor esplizitua (`mut x = ...`):** erabili `mut` metatzaile lokal batek benetan eskatzen duenean soilik.
6. **Erabili eragile boolear argiak letra xehez (`and`, `or`, `xor`, `not`) eta itxi beti zure zainak `| otherwise =`-rekin.**
7. **Modelatu zure domeinua ADTekin (`type`):** erabili erregistroak `with eremua = balioa`-rekin eta batuketa-motak (`Option`, `Result`) `null`-en ordez.
8. **Paralelizatu mendekotasunak `|| adier -> ald` eta `||map` / `||filter`-ekin deklaratuz:** utzi konpiladoreari ziklorik ez dagoela egiaztatzen eta lana nukleoen artean banatzen.
9. **Jarri dimentsio sinbolikoak zure Tentsoreei (`Tensor[N, K]`) eta azpiindizeak zure uzkurdurei (`a_ik @ b_kj`).**
10. **Fido izan `RMM`-z (`RMM1`/`RMM2`), mugatu kanpoko sarrerak `with region`-ekin eta egiaztatu beti `stable check` eta `stable test`-ekin.**

Bidaia zoriontsua Ridgunen programatzen!
