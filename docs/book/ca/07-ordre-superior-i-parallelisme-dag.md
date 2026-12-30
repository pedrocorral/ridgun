# Capítol 07: Funcions d'Ordre Superior i Paral·lelisme sense Suor (Ni `Mutex`, ni `Deadlocks`)

En gairebé tots els llenguatges de programació hi ha un moment dramàtic en la vida d'un projecte: el dia en què algú diu en una reunió:

> *"Això va lent. Cal paral·lelitzar-ho amb fils."*

Es fa el silenci a la sala. Tothom sap què ve després: setmanes caçant *race conditions* fantasma que només passen els dimarts amb lluna plena, bloquejos mutus (*deadlocks*) i errors irreproduïbles.

En Ridgun, quan algú diu *"cal paral·lelitzar-ho"*, n'hi ha prou d'anteposar `||` a les teves operacions de llista (**`||map`** i **`||filter`**) o posar els teus càlculs en un bloc paral·lel `||` amb fletxes `->` i te'n vas a fer un cafè.

Per què? Perquè **quan les teves funcions són pures i les teves dades són immutables per defecte, dos nuclis de CPU treballant alhora mai no es poden trepitjar la mànega**.

Vegem-ho pas a pas.

---

## 7.1. Funcions que reben funcions: `map`, `||map`, `filter`, `||filter` i `fold`

En Ridgun una funció és un valor més. Pots passar-la per paràmetre igual que passes el número `7`.

El llenguatge porta de sèrie els combinadors de col·leccions per transformar llistes sense escriure ni una sola recursió manual, tant en mode seqüencial (`map`, `filter`, `fold`) com en mode paral·lel multicore amb el prefix `||` (**`||map`**, **`||filter`**):

### 1. `map` (seqüencial) i `||map` (paral·lel multicore)
Suposa que tens una funció `costos Int => Int` i una llista amb números:

```ridgun
costos Int => Int
costos x   =  (x * x) + (x * 3)

main => ()
main =
  dades = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Seqüencial estricte d'esquerra a dreta:
  r1 = dades map costos
  -- Paral·lel multicore amb el prefix `||`:
  r2 = dades ||map costos
  echo r1
  echo r2
```

- Amb **`map`**, Ridgun aplica la funció element a element d'esquerra a dreta en el fil actual (ideal per a llistes petites o funcions amb efectes d'entrada/sortida ordenats).
- Amb **`||map`**, el runtime de Ridgun reparteix els elements de `dades` entre els fils treballadors del teu processador i reconstrueix la llista final **exactament en el mateix ordre**, garantint que `xs ||map f == xs map f`.

### 2. `filter` (seqüencial) i `||filter` (paral·lel): Quedar-te només amb els que compleixin una condició
Li passes una funció que retorni `Bool` (un *predicat*) i una llista:

```ridgun
es positiu Int => Bool
es positiu n   =  n > 0

main => ()
main =
  nets = [-5, 10, 0, -2, 42] filter es positiu
  nets_par = [-5, 10, 0, -2, 42] ||filter es positiu
  echo nets      -- Imprimeix [10, 42]
  echo nets_par  -- Imprimeix [10, 42]
```

### 3. `fold`: Reduir tota una llista a un sol resultat
Li passes una funció combinadora de dos arguments `(Acumulat Element => Acumulat)`, el valor inicial i la llista:

```ridgun
acumular producte Int Int => Int
acumular producte acc x   =  acc * x

main => ()
main =
  echo ([2, 3, 4, 5] fold (acumular producte) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### Com escric jo la meva pròpia funció que rebi una altra funció?
Molt fàcil: a la signatura de tipus poses la signatura de la funció convidada entre parèntesis `(Entrada => Sortida)`:

```ridgun
executar dues vegades (A => A) A => A
executar dues vegades f        x =  f (f x)
```

### 4. Canonades fluides d'esquerra a dreta (`->`) — L'estil 100% Ridguner!
Quan encadenes diverses transformacions (`map`, `filter`, `fold` o les teves pròpies funcions i operadors `op ::`), niar parèntesis de dreta a esquerra (`compact l (filter (map xs f) g)`) t'obliga a llegir de dins cap a fora.

En Ridgun, l'**estil idiomàtic recomanat (`2b`)** es llegeix d'esquerra a dreta amb l'operador de canonada **`->`**, on **el que ve de l'esquerra entra sempre com a primer argument** de la funció o `op ::` següent:

```ridgun
-- Estil idiomàtic recomanat en Ridgun (2b):
xs map (x => x * 2) -> filter (x => x > 10) -> fold (acc x => acc + x) 0 -> resultat

-- I si una funció retorna una tupla, la filtres amb una màscara i es desempaqueta sola:
parsejar paquet "v0.9.9" -> (+ _ _ +) -> combinar codi -> resum
```

A més, qualsevol expressió amb efectes secundaris (invocar el sistema) es pot posar sola a la seva línia sense `echo` ni variables mudes `_ =`, o acabar en `-> ()` si vols descartar explícitament el seu retorn.

Però una línia el valor de la qual no fa servir ningú ha de *fer* alguna cosa. `report 3` sol en una línia, on `report` només construeix un text, el calcularia i el llençaria: aquesta línia no compila, ni tan sols amb `-> ()`, i el missatge et diu que facis servir el valor (`echo (report 3)`, un nom) o que esborris la línia. No has de marcar res: el mateix compilador sap quines funcions actuen (imprimeixen, llegeixen o escriuen fora del programa, escriuen un camp `mut` o un tensor al seu lloc, criden una funció que han rebut, o en fan servir una que ho fa), igual que sap quins tipus tenen un camp `mut`.

### 5. Clausures lèxiques i funcions anònimes (`(x => expr)`, `(acc x => expr)`)
Quan vols passar una funció curta al vol o capturar variables locals del teu àmbit actual (com un desplaçament, un prefix o una sessió activa) sense declarar una funció global auxiliar, fas servir una **clausura lèxica** entre parèntesis amb **`=>`**:

```ridgun
fn :: processar amb sessio => [Int]
      processar amb sessio =
        base      = 10
        bo        = 3
        sumats    = [1, 2, 3] map (x => x + base)
        filtrats  = [1, 2, 3, 4] filter (x => x >= bo)
        total     = [1, 2, 3] fold (acc x => acc + x + bo) 0
        parells   = [(1, 2), (3, 4)] map ((a b) => a + b + base)
        sumats :: filtrats :: [total] :: parells
```

Cinc regles mantenen les lambdes netes i sense ambigüitat:
- **Parèntesis obligatoris**: tota lambda va sempre entre parèntesis `(... => ...)`.
- **Lambda sense paràmetres (`(=> expr)`)**: igual que `fn :: main => ()` no porta `()` abans de `=>`, una lambda sense paràmetres s'escriu `(=> expr)` (i el seu tipus és `(=> Tipus)`), mai `(() => expr)`.
- **Diversos paràmetres enfront de tupla (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)` rep dos paràmetres separats; `((a b) => ...)` rep una sola tupla i la desestructura.
- **Cos de diverses línies**: si poses un salt de línia després de `=>`, pots escriure un bloc sagnat de diversos passos abans del `)` de tancament:
  ```ridgun
  dobles = [1, 2, 3] map (x =>
    pas = x * 2
    pas + base
  )
  ```
- **Majúscules enfront de minúscules**: `(Conn => Conn)` és un tipus de funció (inicial majúscula) i `(conn => conn)` és un valor lambda (inicial minúscula).

Les variables capturades (`base`, `bo`) s'empaqueten automàticament amb gestió determinista de memòria (`RMM1`/`RMM2`), sense fuites i sense pauses de recol·lector de brossa.

---

## 7.2. La joia de la corona: Blocs `||` amb `->` com a Grafs Paral·lels (DAGs)

Aquí és on Ridgun canvia la teva manera de pensar.

En un llenguatge imperatiu normal, quan escrius tres línies seguides:
1. Primer s'executa la línia 1.
2. Després la línia 2 (encara que no tingui res a veure amb la línia 1).
3. Després la línia 3.

Això és obligar l'ordinador a treballar amb clucales. En Ridgun, quan fas servir barres paral·leles **`||`** amb fletxes **`->`** (sense necessitat d'escriure cap paraula clau com `where`), no estàs donant ordres seqüencials: estàs dibuixant un **Graf Acíclic Dirigit (DAG)** que diu quin càlcul alimenta quina variable:

```ridgun
fib Int => Int
fib 0   =  0
fib 1   =  1
fib n   =  (fib (n - 1)) + (fib (n - 2))

fact Int => Int
fact 0   =  1
fact n   =  n * (fact (n - 1))

super calcul => Int
super calcul =  branca_esquerra + branca_dreta
  || fib 10 -> branca_esquerra
  || fact 6 -> branca_dreta
```

Llegeix-ho en veu alta:
- *"Vull calcular `branca_esquerra + branca_dreta`, mentre en paral·lel (`||`) `fib 10` va a `branca_esquerra` (`->`) i `fact 6` va a `branca_dreta` (`->`)."*

### Què fa `ridgunc` entre bastidors amb les teves línies `||`:
1. Mira les fletxes `->` i munta l'arbre de dependències (DAG).
2. **Caça cicles estàticament**: si per error escrius `|| a + 1 -> b` i `|| b + 1 -> a`, el compilador et diu a l'instant *"Quiets! Hi ha una dependència circular"* i no et deixa compilar un bloqueig infinit.
3. Veu que `fib 10` i `fact 6` no depenen l'un de l'altre, així que tenen llum verda per córrer en paral·lel abans de sumar-se a `branca_esquerra + branca_dreta`.

Fins i tot pots muntar una canonada de diverses plantes dins del mateix bloc `||` —ja sigui al peu de l'expressió o just després de l'`=`— i el compilador deduirà tot sol quines plantes poden anar alhora i quines s'han d'esperar:

```ridgun
balanc trimestral Int  => Int
balanc trimestral base =
  || base * 100                  -> vendes_brutes
  || base * 40                   -> costos_fixos
  || vendes_brutes - costos_fixos -> benefici_brut
  benefici_brut * 80 / 100
```

Fixa't en la línia que segueix l'última línia `||`: comença a la columna de les línies `||`, per tant tanca el bloc paral·lel i s'executa després d'ell. Aquí `vendes_brutes` i `costos_fixos` arrenquen en paral·lel; quan tots dos estan a punt es calcula `benefici_brut`, i finalment es retorna `benefici_brut * 80 / 100`. Tot sense un sol `async`, `Future`, `Promise` ni `Mutex`.

### El que una línia `||` no pot llegir (i per què existeix aquesta regla)

Una línia `||` no té un moment fix: el compilador la calcula quan vol, entre el principi del seu codi i el seu primer ús. Per això no pot llegir res que el seu propi codi canviï, abans o després de fer-la servir: un tensor que escrius, una variable `mut`. Si ho fa, el compilador la rebutja i et demana que l'escriguis com una línia normal, en el seu ordre:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> ara          -- línia normal: el seu codi canvia el que llegeix
```

Aquesta regla no cal perquè el programa tingui sentit: el compilador podria donar a la línia el valor del que llegeix en el seu primer ús. Existeix només per protegir-te de les teves pròpies trampes. Sense ella, per saber quin valor veu una línia hauries de seguir el flux del programa i mirar si el seu primer ús cau abans o després de cada escriptura. És el problema de l'avaluació mandrosa de Haskell, i Ridgun prefereix que llegeixis el teu codi de dalt a baix sense sorpreses.

El món de fora és una altra cosa: el rellotge, un fitxer o la xarxa canvien sense que el teu programa faci res. Una línia `||` que el llegeix, o que hi actua, ho fa en el moment en què el programa necessita el seu valor, el seu primer ús, i així veu el món tal com és llavors. Si una altra part del mateix codi també toca el món de fora i una de les dues el canvia, la línia s'escriu com una línia normal.

Quan el programa necessita diverses línies `||` en el mateix punt, comencen alhora. A `a + b` calen els dos operands: el seu ordre diu quin és quin, no quin va primer. Així, dues peticions de 200 ms tarden 200 ms entre totes dues, no 400. Només espera la línia que necessita el valor d'una altra. Si t'importa l'ordre, escriu línies normals, una sota l'altra.

---

## 7.3. La drecera `||` sense noms: Canonades paral·leles que retornen una tupla

I si només vols llançar dos o tres càlculs en paral·lel i recollir-los junts en una tupla sense ni tan sols inventar noms de variables amb `->`?

Fas servir `||` directament:

```ridgun
parell parallel Int => (Int, Int)
parell parallel n   =
  || fib n
  || fact n
```

Directe, visual i retorna la tupla `(fib n, fact n)`.

---

## 7.4. Quan vols el volant manual: el Model Natiu d'Agents (`agent`, `send ... to`, `receive from`)

El paral·lelisme automàtic de `||` i `||map` cobreix el 90% dels casos. Però quan programes un servidor persistent, sessions d'usuari amb estat aïllat, cues de treballs o una canonada productor-consumidor, vols **agents concurrents amb memòria aïllada i pas de missatges tipat**.

En Ridgun no cal inventar cap sintaxi estranya com `actor ::`: **qualsevol funció normal (`fn ::` o `op ::`) es converteix en un agent concurrent en una sola línia amb `agent`**:

### 1. Agents sense estat i amb estat aïllat (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (la meva funcio)`: converteix una funció `M => R` en un agent sense estat de tipus `Agent M R`.
- `ag = agent (funcio amb estat) estat_inicial`: converteix una funció `S M => S` (o `S M => S R`) en un agent amb estat aïllat que recorda el seu estat missatge rere missatge sense cap `Mutex`.
- `r = send msg to ag` (o amb diversos arguments: `r = send a b to ag`): envia un missatge tipat a la bústia de l'agent. El `send` dona un valor: el lloc (`r`, de tipus `Reply R`) on serà la resposta a aquest missatge i a cap altre. Si ningú no fa servir aquest valor, la resposta s'allibera quan acaba el pas.
- `res = receive from r` (o `try receive from r` sense bloquejar): dona la resposta que hi ha en aquest lloc. La resposta s'hi queda: prendre-la dues vegades dona dues vegades el mateix valor.
- `res = ask msg to ag`: envia i espera la resposta, el mateix que `receive from (send msg to ag)`.
- `stop ag`: atura l'agent i allibera el seu estat automàticament mitjançant `RMM1`/`RMM2`.

```ridgun
fn :: sumar visita Int Int => Int
      sumar visita acum n  =  acum + n

fn :: processar lot Int Int => Int
      processar lot id  t   =  (id * 100) + t

fn :: main => ()
      main =
        comptador = agent (sumar visita) 10
        r1 = send 5 to comptador
        r2 = send 7 to comptador
        v1 = receive from r1
        v2 = receive from r2
        stop comptador

        treballador = agent (processar lot)
        r3 = send 3 25 to treballador
        lot = receive from r3
        stop treballador
        echo "Visites:" v1 "->" v2 "| Lot:" lot
```

### 2. Elecció intel·ligent en temps de compilació (*Green Threads* vs. Fils Reals del Nucli)
Una pregunta habitual és: *"Els blocs `||`, `||map` i els agents `agent` creen sempre fils del sistema operatiu o corren com a tasques lleugeres?"*

En Ridgun, **el compilador pren aquesta decisió per tu analitzant estàticament cada funció**:
- **Funcions lleugeres (`TierTrivial` / `StratInlineSequential`)**: Si la funció que passes a `||`, `||map`, `||filter` o `agent` té poca profunditat (aritmètica, formatat de cadenes, transició d'estat ràpida d'una sessió HTTP), escalfar fils del sistema operatiu costaria més que el propi càlcul. El compilador l'executa com un pas *green-thread* ultralleuger sense sobrecàrrega de `SYS_clone`.
- **Càlculs pesats o recursius profunds (`TierDynamicRecursive` / `TierHeavyCPU`)**: Si la funció té recursió profunda (com `fib` o `fact`) o àlgebra de tensors (`einsum`, `hadamard`, `@`), el compilador genera automàticament el despatx multinucli sobre **fils reals del nucli (`SYS_clone`)**, processant les branques `||` o la cua de missatges de l'`agent` en paral·lel real sobre tots els teus nuclis de CPU.

### 3. Esperar una resposta amb límit de temps (`receive from timeout`)
`receive from timeout r n` espera la resposta del lloc `r` durant `n` mil·lisegons com a màxim. Retorna un `Result T ReplyErr`: `Ok valor`, a l'instant si la resposta ja hi és; `Err Stopped`, tan bon punt s'atura l'agent abans de començar aquest missatge, perquè la resposta ja no vindrà; o `Err Timeout` si el temps passa abans. (`receive from` i `ask` no poden donar cap error: en aquest cas el programa s'atura i diu la línia.) El fil que espera dorm, i el lloc conserva el seu missatge: pots recollir la resposta més tard. `ReplyErr` és una unió de tipus declarats (`type ReplyErr = Timeout | Stopped`), de manera que un `Result T ReplyErr` també val on s'espera un `Result T AppErr`, amb `type AppErr = ReplyErr | FileErr`.

```ridgun
fn :: doble lent Int => Int
      doble lent n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (doble lent)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

Ridgun no té canals: un valor es passa amb `send v to ag`, on `ag` és un agent embornal o un agent el pas del qual fa la feina. Qui envia i ha d'esperar fa servir `ask`, o un embornal amb `mailbox N block`.

### 4. Agents embornal (*fire-and-forget* `agent sink`), i l'agent únic d'un programa (`idem ::`)
Quan necessites auditoria asíncrona, mètriques o traçabilitat transversal sense embrutar totes les signatures ni acumular respostes sense llegir en una cua de sortida, Ridgun ofereix **agents embornal (`agent sink`)** i **funcions `idem ::`** (`agent dropped`, `agent flush`, `agent state`), a més de descriptors `Agent` compartibles entre múltiples treballadors. Una funció `idem ::` executa el seu cos una vegada per cada arguments diferents: sense arguments (`idem :: audit log => SinkAgent Int [Int]`) dona el mateix agent a tothom qui la crida, i els seus missatges s'atenen quan `main` acaba; amb arguments (`idem :: binomial Int Int => Int`) desa el resultat de cada crida.

I ara, corda't el cinturó per al **Capítol 08**, el gran final: **tensors amb dimensions verificades en compilació, regions de memòria deterministes i programació de sistemes UNIX/POSIX**.
