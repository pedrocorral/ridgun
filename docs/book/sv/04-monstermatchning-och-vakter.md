# Kapitel 04: Adjö till `if/else`, adjö till `while` (Mönstermatchning, vakter och TCO)

När du berättar för någon att det i Ridgun **varken finns nyckelorden `if`, `else`, `switch`, `for` eller `while`**, brukar de titta på dig som om du just sagt att du tänker bygga ett hus utan hammare och spik:

> *"Finns det inget `if` och inget `while`? Hur i hela friden fattar jag då ett beslut eller går igenom en miljon datapunkter?"*

Det visar sig att `if/else` och `while` är ganska grovhuggna verktyg som vi har ärvt från hur hoppinstruktioner (`GOTO`) fungerade på 50-talet. I Ridgun ersätter vi dem med tre pusselbitar som passar som handen i handsken:
1. **Mönstermatchning (*Pattern Matching*)** (när du väljer väg utifrån datans **form eller exakta värde**).
2. **Booleska vakter `|`** (när du väljer väg utifrån ett **villkor eller intervall**).
3. **Svansrekursion med TCO** (som kompilatorn under huven omvandlar till en blixtsnabb inbyggd `loop`-snurra).

Låt oss se dem i aktion.

---

## 4.1. Mönstermatchning: När argumentet redan ger dig svaret

I föregående kapitel fick vi redan en förhandstitt. I stället för att ta emot en generisk variabel `x` och öppna fem `if (x == ...)` inuti funktionen lägger du i Ridgun fallen direkt vid funktionens ingång:

```ridgun
http kod Int => String
http kod 200 =  "OK: Allt gick som på räls"
http kod 301 =  "Permanent flyttad"
http kod 404 =  "Hittades inte (har du tittat under soffan?)"
http kod 500 =  "Det brinner i servern"
http kod n   =  "Okänd kod: {n}"
```

Ridgun provar raderna **uppifrån och ner**:
- Om `404` kommer in hoppar den direkt till tredje raden.
- Om `418` kommer in stämmer ingen av de fyra första raderna, så den faller ner till den sista (`n`), som fångar upp vilket heltal som helst och ger det namnet `n` så att du kan skriva ut det.
- Och om du i det sista fallet inte ens bryr dig om vilket tal det var? Då sätter du ett understreck `_` (*jokertecken*) och glömmer det: `http kod _ = "Annan kod"`.

---

## 4.2. Booleska vakter (`|`): Din skalpell för intervall, villkorsstyrda variabler och beslutsträd

*"Okej, mönstermatchning är häftigt när jag letar efter `200` eller `404`. Men vad gör jag om jag vill kontrollera om `betyg >= 5` eller om `alder > 18 and alder < 65`? Jag tänker ju inte skriva 47 rader med alla tal från 18 till 65!"*

Naturligtvis inte! Det är precis vad **vakter (`|`)** är till för.

När resultatet beror på en olikhet eller en logisk kombination öppnar du efter funktionens `=` (eller efter vilken lokal variabel som helst) en trappa av lodräta streck `|`:

```ridgun
bedom Int   => String
bedom betyg =
  | betyg < 0   => "Omöjligt betyg (minuspoäng?)"
  | betyg < 5   => "Underkänt"
  | betyg < 7   => "Godkänt"
  | betyg < 9   => "Väl godkänt"
  | betyg <= 10 => "Mycket väl godkänt"
  | otherwise   => "Du har sprängt skalan"
```

Titta noga:
- Likhetstecknet `=` i rubrikraden (`bedom betyg =`) justeras rakt under `=>` precis som i vilken annan funktion som helst.
- Därunder läses det uppifrån och ner precis som en pristabell: varje rad `| villkor => resultat` kontrolleras i tur och ordning. Så fort en ger `True` returneras det resultatet och allt är klart.
- På slutet sätter du **`| otherwise => ...`**, som bokstavligen betyder *"i alla andra fall"*. Varje vaktblock slutar med den: ett block utan `otherwise` byggs inte, och meddelandet nämner funktionen. Så ingen väg blir någonsin utan värde.
- `otherwise` är den enda raden som fångar allt: `| _ =>` byggs inte. Och med `--strict` byggs inte heller ett block vars enda rad är `| otherwise => e`: det ger alltid `e`, så skriv `e`.

### Boolesk logik med tydliga gemener (`and`, `or`, `xor`, `not`)
Har du lagt märke till att många språk använder `|` för bitar, `||` för booleska värden, `!` för negation... och när du läser ett komplext villkor ser det ut som om en katt har promenerat över tangentbordet (`if (!a && (b || c))`)?

I Ridgun, där `|` redan är den heliga symbolen för vakter och algebraiska datatyper och `||` är parallellitetsoperatorn, **skrivs de booleska operatorerna med tydliga ord i gemener**:

- **`and`**: båda sakerna är uppfyllda med kortslutningsutvärdering (`alder >= 18 and har_korkort`).
- **`or`**: minst en är uppfylld med kortslutningsutvärdering (`dag == "lordag" or dag == "sondag"`).
- **`xor`**: antingen det ena eller det andra är uppfyllt, men inte båda samtidigt.
- **`not`**: vänder på det booleska värdet (`not (ar tom text)`).
- **`<`, `>`, `<=`, `>=`**: jämför både tal (`Int`, `Float`) och **`String`-strängar i lexikografisk UTF-8-ordning** (`"alfa" < "beta"`).

Titta så rent det klassiska problemet med skottår blir:

```ridgun
ar skottar Int => Bool
ar skottar a   =
  | (a % 400) == 0                  => True
  | (a % 4) == 0 and (a % 100) != 0 => True
  | otherwise                       => False
```

Noll kryptiska symboler. Någon som inte kan Ridgun kan läsa det och förstå det vid första anblicken.

### Villkorsstyrda lokala variabler (`x =` + `|`)
Eftersom varje `=` i Ridgun följer samma regel **kan du också använda `|` för att tilldela en lokal variabel** utan att behöva skapa en separat hjälpfunktion:

```ridgun
biljettpris Int Bool           => Int
biljettpris bas ar_storfamilj =
  rabatt =
    | ar_storfamilj => 20
    | bas > 100     => 10
    | otherwise     => 0
  bas - (bas * rabatt / 100)
```

### Nästlade beslutsträd: kolumnen avslutar varje nivå
*"Men tänk om jag inuti en gren `| villkor =>` eller `| otherwise =>` vill öppna ett nytt underträd av vakter `|` på 3 eller 4 nivåers djup och sedan återvända till en högre nivå?"*

Du kan nästla `|` inuti `|` hur många nivåer du vill, och du skriver aldrig en markering för att avsluta en nivå. *Kolumnen* för en rad är positionen för dess första tecken som inte är ett mellanslag. Kolumnen avgör var varje rad hör hemma:
- En lista med grenar (`|`-raderna på en nivå) hör till raden där dess första `|` står.
- En rad längre till höger än den raden är en del av den aktuella grenen: dess resultat, en rad i dess block eller en nästlad lista.
- En `|`-rad i listans kolumn är nästa gren i den listan.
- Varje annan rad i den kolumnen, eller längre till vänster, avslutar listan. En rad längre till vänster kan avsluta flera nivåer på en gång.

```ridgun
dirigera anrop Int   Int  Bool     Bool     Int        Int        => Int
dirigera anrop metod roll signerad ar_admin storlek_kb begransad =
  | metod == 0 =>
    | storlek_kb == 0 => 204
    | otherwise       => 200
  | metod == 1 =>
    | not signerad => 401
    | otherwise =>
      -- Nivå 2: signerat POST-anrop
      | begransad > 0 =>
        -- Nivå 3: kontroll av rate-limit
        | ar_admin =>
          -- Nivå 4: undantag för administratörer
          | storlek_kb > 10000 => 413
          | otherwise          => 202
        | otherwise => 429
      | storlek_kb > 1000 =>
        -- Nivå 3 igen: raden ovanför står i kolumnen för Nivå 2, så den avslutade Nivå 3 och 4
        | roll >= 2 and ar_admin => 201
        | otherwise              => 413
      | otherwise => 201
  | otherwise => 405
```

Lägg märke till hur rent det är:
- Den andra grenen på första nivån börjar i samma kolumn som den första, så den är nästa gren i den yttre listan: den nästlade listan ovanför har slutat.
- Den sista raden, `| otherwise => 405`, börjar längre till vänster än alla nästlade listor, så den avslutar dem och är den sista grenen i den yttre listan.

Samma regel gäller för en gren vars resultat är ett block på flera rader, och för en sats efter listan:

```ridgun
frakt Int  Bool    => Int
frakt vikt express =
  kostnad =
    | express =>
        bas = vikt * 3
        bas + 10
    | otherwise => vikt * 2
  kostnad + 1
```

- `| otherwise =>` börjar i kolumnen för `| express =>`, så den är nästa gren: blocket ovanför har slutat.
- `kostnad + 1` börjar längre till vänster än `|`-raderna, så den avslutar listan. Den körs när `kostnad` har fått sitt värde.
- När resultatet av en gren står på nästa rad måste den raden börja längre till höger än raden med `=>`. Annars byggs inte programmet, och meddelandet säger varför.
- Vakter kan också komma efter satserna i ett block: en `|`-rad längre till höger än raden som öppnar blocket börjar en lista inuti det blocket.

### Flerradiga block inuti en vakt (`| villkor =>` + indraget block)
Precis som du efter `=` i en vanlig funktion kan öppna ett indraget block på flera rader, **kan du efter `=` i vilken vakt som helst (`| villkor =>` eller `| otherwise =>`) också göra en radbrytning och öppna ett sekventiellt block**:

```ridgun
justera fonster Int Int   => Int
justera fonster idx grans =
  | idx >= grans =>
      tak = grans - 1
      skalad = tak * 2
      skalad + 10
  | otherwise =>
      nasta = idx + 1
      nasta * 2
```

Varje gren i vakten har sitt eget rena lokala block, och dess sista rad är värdet som den grenen returnerar.

---


### Välj efter mönster där du är: `värde ->` och alternativ
En funktions klausuler väljer efter mönster. Vill du välja precis där värdet finns, även inne i `main`, låt värdet flöda med `->` in i *alternativ*: en `| mönster => resultat` per rad. Samma `=>` som avslutar en vakt avslutar ett alternativ.

```ridgun
describe (Maybe Int) => Int
describe m =  m ->
  | Nothing   => -1
  | Some 10   => 0
  | Some n    => n
  | otherwise => 1

main =
  t = Tensor[(Maybe Int) * 2] with Nothing
  t_(1) = Some 7
  t_(1) ->
    | Nothing =>
        echo "slot 1 is empty"
    | Some n  =>
        echo "slot 1 holds" n
  echo ([Some 1, Nothing] map (| Nothing => 0 | Some n => n * 10))
```

- Efter `e ->` är varje `|`-rad ett mönster, inte ett villkor. `Some n` behöver inga parenteser, och `n` är bundet i sitt resultat.
- Det första alternativet som matchar ger värdet. `| otherwise =>` matchar allt, så det är det sista alternativet. Om inget matchar stannar programmet med felet att ingen klausul matchar.
- Ett alternativ vars mönster är ett namn, `| v => v`, eller en tupel av namn och `_`, utan villkor, matchar också allt, och det behåller värdet i sitt namn, vilket `otherwise` inte kan.
- Ett resultat kan vara ett block på raderna nedanför. Alternativen slutar vid den första raden som inte börjar längre till höger än deras `|`-rader: ovan avslutar `echo ([Some 1, Nothing] …` alternativen för `t_(1)`.
- Alternativ inom parentes, `(| … )`, är en funktion: ett steg i en pipeline, eller funktionen du ger till `map` eller `filter`. De kan använda namnen runt omkring.

---

## 4.3. "Utan `while`? Kommer inte stacken att sprängas om jag går igenom en stor fil?"

Låt oss prata om elefanten i rummet.

Om du kommer från Python, Java eller JavaScript har du fått lära dig sedan barnsben att *"rekursion är elegant på svarta tavlan på universitetet, men i verkligheten svämmar stacken över (`StackOverflowError`) efter 1 000 varv; använd en `while`-loop"*.

Det stämmer i språk som **inte** optimerar svansanrop. Men i ett funktionellt systemspråk som Ridgun **ÄR svansrekursion en `while`-loop förklädd till en ren funktion**.

### Vad är skillnaden mellan vanlig rekursion och svansrekursion?
Titta på dessa två funktioner som räknar baklänges från `n` till `0` och summerar talen:

```ridgun
-- Version A: VANLIG rekursion (lämnar kvar väntande arbete till tillbakavägen)
summera langsamt Int => Int
summera langsamt 0   =  0
summera langsamt n   =  n + (summera langsamt (n - 1))

-- Version B: SVANSREKURSION (håller räkningen uppdaterad i `ackumulerat`)
summera snabbt loop Int Int         => Int
summera snabbt loop 0   ackumulerat =  ackumulerat
summera snabbt loop n   ackumulerat =  summera snabbt loop (n - 1) (ackumulerat + n)
```

- I **Version A** måste funktionen vänta på att `summera langsamt (n - 1)` blir klar innan den kan beräkna `n + ...`. Det tvingar datorn att spara `n` på stacken i varje steg.
- I **Version B** är anropet till `summera snabbt loop` **det absolut sista som händer på raden**. Inget väntande arbete finns kvar efter det. Du skickar redan med den uppdaterade summan i `ackumulerat + n`.

### Trolltricket i `ridgunc` (TCO: *Tail-Call Optimization*)
När `ridgunc` kompilerar `summera snabbt loop` ser den att funktionen anropar sig själv i slutet av klausulen och tänker:

> *"Varför skulle jag skapa en ny stackram när den nuvarande inte längre behövs till någonting? Jag skriver över `n` med `n - 1`, skriver över `ackumulerat` med `ackumulerat + n` och hoppar tillbaka till början med en inbyggd `loop { ... continue; }`."*

Resultat:
1. Du kan anropa `summera snabbt loop 100_000_000 0` (hundra miljoner varv) och **det kommer att förbruka exakt 0 extra byte på stacken**.
2. Det går lika snabbt som en handskriven `while`-loop i Rust eller C, men utan att du har behövt deklarera en enda muterbar variabel i din Ridgun-kod.

---

## 4.4. Mästarmönstret som du kommer att använda i varje Ridgun-program

Varje gång du i ett annat språk skulle tänka *"jag gör en `while`-loop med ett index `i` och en ackumulator"*, skriver du i Ridgun ett funktionspar som detta (den rena huvudfunktionen och dess svansrekursiva `_loop`-hjälpare):

```ridgun
sok tecken loop String Int Int  Int  => Int
sok tecken loop text   pos slut sokt =
  | pos >= slut                    => -1
  | (str char at text pos) == sokt => pos
  | otherwise                      => sok tecken loop text (pos + 1) slut sokt

sok tecken String Int  => Int
sok tecken text   sokt =  sok tecken loop text 0 (str len text) sokt
```

Titta på de tre vakterna i `sok tecken loop`:
1. Har jag nått slutet (`pos >= slut`)? Returnera `-1` (slut på loopen).
2. Hittade jag tecknet på `pos`? Returnera `pos` (slut på loopen).
3. Är det inte det här tecknet? Gå vidare till nästa (`pos + 1`) med ett svansanrop (som kompilatorn omvandlar till `continue;`).

Rent, omöjligt att få buggar från överskrivna globala variabler och snabbt som blixten.

I **Kapitel 05** ska vi ta oss an datasamlingar: **listor, tupler, funktioner som tar emot oändligt många argument (`...`) och sekvensmasker i J/APL-stil**.
