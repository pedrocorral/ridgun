# Kapitel 07: Högre ordningens funktioner och svettfri parallellism (Utan `Mutex`, utan `Deadlocks`)

I nästan alla programmeringsspråk finns det ett dramatiskt ögonblick i ett projekts liv: dagen då någon på ett möte säger:

> *"Det här går långsamt. Vi måste parallellisera det med trådar."*

Det blir knäpptyst i rummet. Alla vet vad som väntar härnäst: veckor av jakt på spöklika *race conditions* som bara inträffar på tisdagar vid fullmåne, ömsesidiga låsningar (*deadlocks*) och fel som inte går att återskapa.

När någon i Ridgun säger *"vi måste parallellisera det"*, räcker det med att sätta `||` framför dina listoperationer (**`||map`** och **`||filter`**) eller lägga dina beräkningar i ett parallellt `||`-block med pilar `->` och gå och ta en kaffe.

Varför? Därför att **när dina funktioner är rena och dina data är oföränderliga (*immutable*) som standard, kan två processorkärnor som arbetar samtidigt aldrig trampa på varandras slangar**.

Låt oss gå igenom det steg för steg.

---

## 7.1. Funktioner som tar emot funktioner: `map`, `||map`, `filter`, `||filter` och `fold`

I Ridgun är en funktion ett värde som alla andra. Du kan skicka in den som parameter precis som du skickar in talet `7`.

Språket har inbyggda samlingskombinatorer för att omvandla listor utan att skriva en enda manuell rekursion, både i sekventiellt läge (`map`, `filter`, `fold`) och i flerkärnigt parallellt läge med prefixet `||` (**`||map`**, **`||filter`**):

### 1. `map` (sekventiell) och `||map` (parallell över flera kärnor)
Anta att du har en funktion `tung Int => Int` och en lista med tal:

```ridgun
tung Int => Int
tung x   =  (x * x) + (x * 3)

main => ()
main =
  data = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Strikt sekventiell från vänster till höger:
  r1 = data map tung
  -- Parallell över flera kärnor med prefixet `||`:
  r2 = data ||map tung
  echo r1
  echo r2
```

- Med **`map`** tillämpar Ridgun funktionen element för element från vänster till höger i den aktuella tråden (perfekt för små listor eller funktioner med ordnade in-/utmatningseffekter).
- Med **`||map`** fördelar Ridguns körtidsmiljö elementen i `data` mellan arbetstrådarna i din processor och bygger upp slutlistan **i exakt samma ordning**, vilket garanterar att `xs ||map f == xs map f`.

### 2. `filter` (sekventiell) och `||filter` (parallell): Behåll bara dem som uppfyller ett villkor
Du skickar in en funktion som returnerar `Bool` (ett *predikat*) och en lista:

```ridgun
ar positiv Int => Bool
ar positiv n   =  n > 0

main => ()
main =
  rena = [-5, 10, 0, -2, 42] filter ar positiv
  rena_par = [-5, 10, 0, -2, 42] ||filter ar positiv
  echo rena      -- Skriver ut [10, 42]
  echo rena_par  -- Skriver ut [10, 42]
```

### 3. `fold`: Reducera en hel lista till ett enda resultat
Du skickar in en kombinerande funktion med två argument `(Ackumulerat Element => Ackumulerat)`, startvärdet och listan:

```ridgun
ackumulera produkt Int Int => Int
ackumulera produkt acc x   =  acc * x

main => ()
main =
  echo ([2, 3, 4, 5] fold (ackumulera produkt) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### Hur skriver jag en egen funktion som tar emot en annan funktion?
Hur enkelt som helst: i typsignaturen sätter du den inbjudna funktionens signatur inom parentes `(Indata => Utdata)`:

```ridgun
kor tva ganger (A => A) A => A
kor tva ganger f        x =  f (f x)
```

### 4. Idiomatiska pipelines från vänster till höger (`->`) — 100 % Ridgun-stil!
När du kedjar ihop flera transformationer (`map`, `filter`, `fold` eller dina egna funktioner och `op ::`-operatorer) tvingar nästlade parenteser från höger till vänster (`compact l (filter (map xs f) g)`) dig att läsa inifrån och ut.

I Ridgun läses den **rekommenderade idiomatiska stilen (`2b`)** från vänster till höger med pipeline-operatorn **`->`**, där **det som kommer från vänster alltid går in som första argument** till nästa funktion eller `op ::`:

```ridgun
-- Rekommenderad idiomatisk stil i Ridgun (2b):
xs map (x => x * 2) -> filter (x => x > 10) -> fold (acc x => acc + x) 0 -> resultat

-- Och om en funktion returnerar en tupel filtrerar du den med en mask och den packas upp automatiskt:
tolka paket "v0.9.9" -> (+ _ _ +) -> kombinera kod -> sammanfattning
```

Dessutom kan varje uttryck med sidoeffekter (anropa systemet) stå på en egen rad utan `echo` eller dummyvariabler `_ =`, eller avslutas med `-> ()` om du uttryckligen vill kasta returvärdet.

Men en rad vars värde ingenting använder måste *göra* något. `report 3` ensam på en rad, där `report` bara bygger en text, skulle beräkna den och kasta bort den: den raden byggs inte, inte ens med `-> ()`, och meddelandet säger att du ska använda värdet (`echo (report 3)`, ett namn) eller ta bort raden. Du markerar aldrig något: kompilatorn vet själv vilka funktioner som agerar (skriver ut, läser eller skriver utanför programmet, skriver ett `mut`-fält eller en tensor på plats, anropar en funktion de fått, eller använder en som gör det), precis som den vet vilka typer som har ett `mut`-fält.

### 5. Lexikala closures och anonyma funktioner (`(x => expr)`, `(acc x => expr)`)
När du vill skicka in en kort funktion i farten eller fånga lokala variabler från det omgivande scopet (som en offset, ett prefix eller en aktiv session) utan att deklarera en separat toppnivåfunktion använder du en **lexikal closure** inom parentes med **`=>`**:

```ridgun
fn :: bearbeta med session => [Int]
      bearbeta med session =
        offset     = 10
        bonus      = 3
        adderade   = [1, 2, 3] map (x => x + offset)
        filtrerade = [1, 2, 3, 4] filter (x => x >= bonus)
        total      = [1, 2, 3] fold (acc x => acc + x + bonus) 0
        par        = [(1, 2), (3, 4)] map ((a b) => a + b + offset)
        adderade :: filtrerade :: [total] :: par
```

Fem regler håller lambdauttryck rena och entydiga:
- **Obligatoriska parenteser**: varje lambda skrivs alltid inom parentes `(... => ...)`.
- **Lambda utan parametrar (`(=> expr)`)**: precis som `fn :: main => ()` inte har `()` före `=>`, skrivs en parameterlös lambda `(=> expr)` (och dess typ är `(=> Typ)`), aldrig `(() => expr)`.
- **Flera parametrar kontra tupel (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)` tar två separata parametrar, medan `((a b) => ...)` tar en enda tupel och destrukturerar den.
- **Flerradig kropp**: om du lägger en radbrytning efter `=>` kan du skriva ett indenterat flerstegsblock före det avslutande `)`:
  ```ridgun
  dubblade = [1, 2, 3] map (x =>
    steg = x * 2
    steg + offset
  )
  ```
- **Versaler kontra gemener**: `(Conn => Conn)` är en funktionstyp (stor begynnelsebokstav) och `(conn => conn)` är ett lambdavärde (liten begynnelsebokstav).

Fångade variabler (`offset`, `bonus`) hanteras deterministiskt med `RMM1`/`RMM2` — noll minnesläckor och noll skräpsamlingspauser.

---

## 7.2. Kronjuvelen: `||`-block med `->` som parallella grafer (DAG)

Det är här Ridgun förändrar ditt sätt att tänka.

När du i ett vanligt imperativt språk skriver tre rader efter varandra:
1. Först körs rad 1.
2. Sedan rad 2 (även om den inte har det minsta med rad 1 att göra).
3. Sedan rad 3.

Det är att tvinga datorn att arbeta med skygglappar. När du i Ridgun använder parallella streck **`||`** med pilar **`->`** (utan att behöva skriva något nyckelord som `where`), ger du inte sekventiella order: du ritar en **riktad acyklisk graf (DAG)** som anger vilken beräkning som matar vilken variabel:

```ridgun
fib Int => Int
fib 0   =  0
fib 1   =  1
fib n   =  (fib (n - 1)) + (fib (n - 2))

fact Int => Int
fact 0   =  1
fact n   =  n * (fact (n - 1))

super berakning => Int
super berakning =  vanster_gren + hoger_gren
  || fib 10 -> vanster_gren
  || fact 6 -> hoger_gren
```

Läs det högt:
- *"Jag vill beräkna `vanster_gren + hoger_gren`, medan `fib 10` parallellt (`||`) går in i `vanster_gren` (`->`) och `fact 6` går in i `hoger_gren` (`->`)."*

### Vad `ridgunc` gör bakom kulisserna med dina `||`-rader:
1. Den tittar på pilarna `->` och bygger upp beroendeträdet (DAG).
2. **Den fångar cykler statiskt**: om du av misstag skriver `|| a + 1 -> b` och `|| b + 1 -> a`, säger kompilatorn genast ifrån: *"Stopp där! Här finns ett cirkulärt beroende"* och vägrar kompilera en oändlig låsning.
3. Den ser att `fib 10` och `fact 6` inte är beroende av varandra, så de får grönt ljus att köras parallellt innan de summeras i `vanster_gren + hoger_gren`.

Du kan till och med bygga en pipeline i flera våningar inuti samma `||`-block — antingen under uttrycket eller direkt efter `=` — och kompilatorn räknar själv ut vilka våningar som kan köras samtidigt och vilka som måste vänta:

```ridgun
kvartalsbalans Int => Int
kvartalsbalans bas =
  || bas * 100                        -> bruttoforsaljning
  || bas * 40                         -> fasta_kostnader
  || bruttoforsaljning - fasta_kostnader -> bruttovinst
  bruttovinst * 80 / 100
```

Lägg märke till raden efter den sista `||`-raden: den börjar i samma kolumn som `||`-raderna, så den avslutar det parallella blocket och körs efter det. Här startar `bruttoforsaljning` och `fasta_kostnader` parallellt; när båda är klara beräknas `bruttovinst`, och slutligen returneras `bruttovinst * 80 / 100`. Allt utan ett enda `async`, `Future`, `Promise` eller `Mutex`.

### Vad en `||`-rad inte får läsa (och varför regeln finns)

En `||`-rad har inget fast ögonblick: kompilatorn beräknar den när den vill, mellan början av dess kod och dess första användning. Därför får den inte läsa något som dess egen kod ändrar, före eller efter att den används: en tensor som du skriver till, en `mut`-variabel. Gör den det avvisar kompilatorn den och ber dig skriva den som en vanlig rad, i sin ordning:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> nu           -- vanlig rad: dess kod ändrar det den läser
```

Regeln behövs inte för att programmet ska ha en mening: kompilatorn skulle kunna ge raden värdet av det den läser vid dess första användning. Den finns bara för att skydda dig mot dina egna fällor. Utan den skulle du, för att veta vilket värde en rad ser, behöva följa programmets flöde och se om dess första användning kommer före eller efter varje skrivning. Det är problemet med lat evaluering i Haskell, och Ridgun vill hellre att du läser din kod uppifrån och ned utan överraskningar.

Omvärlden är en annan sak: klockan, en fil eller nätverket ändras utan att ditt program gör något. En `||`-rad som läser den, eller påverkar den, gör det i det ögonblick programmet behöver dess värde, dess första användning, och ser alltså världen som den är då. Om en annan del av samma kod också rör omvärlden och någon av dem ändrar den, skrivs raden som en vanlig rad.

När programmet behöver flera `||`-rader på samma ställe börjar de samtidigt. I `a + b` behövs båda operanderna: deras ordning säger vilken som är vilken, inte vilken som går först. Två förfrågningar på 200 ms tar alltså 200 ms tillsammans, inte 400. Bara en rad som behöver värdet från en annan väntar på den. Om ordningen är viktig för dig, skriv vanliga rader, den ena under den andra.

---

## 7.3. Genvägen `||` utan namn: Parallella rör som returnerar en tupel

Men tänk om du bara vill starta två eller tre beräkningar parallellt och samla ihop dem i en tupel utan att ens behöva hitta på variabelnamn med `->`?

Då använder du `||` direkt:

```ridgun
parallellt par Int => (Int, Int)
parallellt par n   =
  || fib n
  || fact n
```

Rakt, visuellt och returnerar tupeln `(fib n, fact n)`.

---

## 7.4. När du vill hålla i ratten själv: den inbyggda agentmodellen (`agent`, `send ... to`, `receive from`)

Den automatiska parallellismen i `||`-block och `||map` täcker 90 % av fallen. Men när du bygger en beständig server, isolerade användarsessioner, en jobbkö eller en producent–konsument-pipeline vill du ha **samtidiga agenter med isolerat minne och statiskt typad meddelandehantering**.

I Ridgun behövs inget särskilt nyckelord som `actor ::`: **vilken vanlig funktion som helst (`fn ::` eller `op ::`) förvandlas till en samtidig agent på en enda rad med `agent`**:

### 1. Tillståndslösa och tillståndsbärande agenter (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (min funktion)`: gör om en funktion `M => R` till en tillståndslös agent av typen `Agent M R`.
- `ag = agent (funktion med tillstand) starttillstand`: gör om en funktion `S M => S` (eller `S M => S R`) till en agent med isolerat tillstånd som minns sitt tillstånd från meddelande till meddelande utan en enda `Mutex`.
- `r = send msg to ag` (eller med flera argument: `r = send a b to ag`): skickar ett typat meddelande till agentens inkorg. `send` ger ett värde: platsen (`r`, av typen `Reply R`) där svaret på just det meddelandet, och inget annat, kommer att finnas. Om ingen använder värdet frigörs svaret när steget är klart.
- `res = receive from r` (eller icke-blockerande `try receive from r`): ger svaret på den platsen. Svaret ligger kvar: att hämta det två gånger ger samma värde två gånger.
- `res = ask msg to ag`: skickar och väntar på svaret, samma sak som `receive from (send msg to ag)`.
- `stop ag`: stoppar agenten och frigör dess tillstånd deterministiskt via `RMM1`/`RMM2`.

```ridgun
fn :: addera besok Int Int => Int
      addera besok ack n   =  ack + n

fn :: bearbeta parti Int Int => Int
      bearbeta parti id  t   =  (id * 100) + t

fn :: main => ()
      main =
        raknare = agent (addera besok) 10
        r1 = send 5 to raknare
        r2 = send 7 to raknare
        v1 = receive from r1
        v2 = receive from r2
        stop raknare

        arbetare = agent (bearbeta parti)
        r3 = send 3 25 to arbetare
        parti = receive from r3
        stop arbetare
        echo "Besök:" v1 "->" v2 "| Parti:" parti
```

### 2. Smart val vid kompilering (*Green Threads* vs. Riktiga Kärntrådar)
En vanlig fråga är: *"Skapar `||`-block, `||map` och `agent`-agenter alltid operativsystemtrådar, eller körs de som lätta uppgifter?"*

I Ridgun **fattar kompilatorn det beslutet åt dig genom att statiskt analysera varje funktion**:
- **Lätta funktioner (`TierTrivial` / `StratInlineSequential`)**: Om funktionen du skickar till `||`, `||map`, `||filter` eller `agent` har litet djup (aritmetik, strängformatering, snabba tillståndsövergångar i en HTTP-session) skulle det kosta mer att värma upp operativsystemtrådar än själva beräkningen. Kompilatorn kör den som ett ultralätt *green-thread*-steg utan `SYS_clone`-overhead.
- **Tunga eller djupt rekursiva beräkningar (`TierDynamicRecursive` / `TierHeavyCPU`)**: Om funktionen har djup rekursion (som `fib` eller `fact`) eller tensoralgebra (`einsum`, `hadamard`, `@`) genererar kompilatorn automatiskt flerkärnig utskickning över **riktiga kärntrådar (`SYS_clone`)**, och bearbetar `||`-grenar eller `agent`-meddelandekön i äkta hårdvaruparallellism över alla dina CPU-kärnor.

### 3. Vänta på ett svar med en tidsgräns (`receive from timeout`)
`receive from timeout r n` väntar på svaret på platsen `r` i högst `n` millisekunder. Den returnerar ett `Result T ReplyErr`: `Ok värde`, genast om svaret redan finns där; `Err Stopped`, så snart agenten stoppas innan den har börjat med meddelandet, eftersom svaret aldrig kommer; eller `Err Timeout` om tiden går ut först. (`receive from` och `ask` kan inte ge något fel: då stannar programmet och anger raden.) Tråden som väntar sover, och platsen behåller sitt meddelande: du kan hämta svaret senare. `ReplyErr` är en union av deklarerade typer (`type ReplyErr = Timeout | Stopped`), så ett `Result T ReplyErr` duger också där ett `Result T AppErr` väntas, med `type AppErr = ReplyErr | FileErr`.

```ridgun
fn :: dubbla sakta Int => Int
      dubbla sakta n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (dubbla sakta)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

Ridgun har inga kanaler: ett värde lämnas vidare med `send v to ag`, där `ag` är en sänkagent eller en agent vars steg gör arbetet. En avsändare som måste vänta använder `ask`, eller en sänka med `mailbox N block`.

### 4. Sänkagenter (*fire-and-forget* `agent sink`), och ett programs enda agent (`idem ::`)
När du behöver asynkron granskning, mätvärden eller spårning utan att skräpa ner alla funktionssignaturer eller samla olästa svar i en utkö erbjuder Ridgun **sänkagenter (`agent sink`)** och **`idem ::`-funktioner** (`agent dropped`, `agent flush`, `agent state`), samt `Agent`-deskriptorer som kan delas fritt mellan flera arbetare. En `idem ::`-funktion kör sin kropp en gång för varje olika argument: utan argument (`idem :: audit log => SinkAgent Int [Int]`) ger den samma agent till alla som anropar den, och agentens meddelanden behandlas när `main` slutar; med argument (`idem :: binomial Int Int => Int`) sparar den resultatet av varje anrop.

Och spänn nu fast säkerhetsbältet inför **Kapitel 08**, den stora finalen: **tensorer med kompileringstidsverifierade dimensioner, deterministiska minnesregioner och UNIX/POSIX-systemprogrammering**.
