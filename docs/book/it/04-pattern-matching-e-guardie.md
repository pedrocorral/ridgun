# Capitolo 04: Addio a `if/else`, addio a `while` (Pattern Matching, Guardie e TCO)

Quando racconti a qualcuno che in Ridgun **non esiste la parola chiave `if`, né `else`, né `switch`, né `for`, né `while`**, di solito ti guarda come se gli avessi detto che costruirai una casa senza martello né chiodi:

> *"Come sarebbe che non c'è `if` né `while`? E come diavolo prendo una decisione o percorro un milione di dati?"*

Beh, risulta che `if/else` e `while` sono attrezzi piuttosto grezzi ereditati da come funzionavano i salti (`GOTO`) negli anni '50. In Ridgun li sostituiamo con tre pezzi che calzano a pennello:
1. ***Pattern Matching*** (quando decidi in base alla **forma o al valore esatto** del dato).
2. **Guardie booleane `|`** (quando decidi in base a una **condizione o a un intervallo**).
3. **Ricorsione di coda con TCO** (che il compilatore trasforma sotto il cofano in un ciclo `loop` nativo ultraveloce).

Vediamoli in azione.

---

## 4.1. *Pattern Matching*: Quando l'argomento ti dà già la risposta

Nel capitolo precedente ne abbiamo già visto un assaggio. Invece di ricevere una variabile generica `x` e aprire dentro la funzione cinque `if (x == ...)`, in Ridgun metti i casi direttamente sulla porta d'ingresso della funzione:

```ridgun
fn :: codice http Int => String
      codice http 200 =  "OK: Tutto è andato liscio"
      codice http 301 =  "Spostato permanentemente"
      codice http 404 =  "Non trovato (hai guardato sotto il divano?)"
      codice http 500 =  "Fuoco nel server"
      codice http n   =  "Codice sconosciuto: {n}"
```

Ridgun prova le righe **dall'alto verso il basso**:
- Se entra `404`, salta dritto alla terza riga.
- Se entra `418`, nessuna delle prime quattro righe corrisponde, quindi cade nell'ultima (`n`), che cattura qualsiasi intero e lo chiama `n` affinché tu possa stamparlo.
- E se nell'ultimo caso non ti importa nemmeno quale numero fosse? Metti un trattino basso `_` (*jolly*) e te ne dimentichi: `codice http _ = "Altro codice"`.

---

## 4.2. Guardie booleane (`|`): Il tuo bisturi per intervalli, variabili condizionali e alberi decisionali

*"Ok, il pattern matching è forte quando cerco il `200` o il `404`. Ma cosa faccio se voglio controllare se `voto >= 6` o se `eta > 18 and eta < 65`? Non scriverò mica 47 righe con tutti i numeri dal 18 al 65!"*

Certo che no! Per questo ci sono le **guardie (`|`)**.

Quando il risultato dipende da una disuguaglianza o da una combinazione logica, dopo l'`=` della funzione (o di qualsiasi variabile locale) apri una scala di barre verticali `|`:

```ridgun
valuta Int  => String
valuta voto =
  | voto < 0   => "Voto impossibile (punti negativi?)"
  | voto < 6   => "Insufficiente"
  | voto < 7   => "Sufficiente"
  | voto < 9   => "Buono"
  | voto <= 10 => "Ottimo"
  | otherwise  => "Sei uscito dalla scala"
```

Guardalo bene:
- Il segno `=` dell'intestazione (`valuta voto =`) si allinea sotto `=>` proprio come in qualsiasi altra funzione.
- Sotto si legge dall'alto verso il basso proprio come un tariffario: ogni riga `| condizione => risultato` viene controllata in ordine. Non appena una dà `True`, restituisce quel risultato ed è finita.
- Alla fine metti **`| otherwise => ...`**, che significa letteralmente *"in qualsiasi altro caso"*. Ogni blocco di guardie finisce con questa riga: un blocco senza `otherwise` non compila, e il messaggio nomina la funzione. Così nessun percorso rimane mai senza valore.
- `otherwise` è l'unica riga che prende tutto: `| _ =>` non compila. E con `--strict` non compila nemmeno un blocco la cui unica riga è `| otherwise => e`: restituisce sempre `e`, quindi scrivi `e`.

### Logica booleana in minuscolo chiaro (`and`, `or`, `xor`, `not`)
Hai notato che molti linguaggi usano `|` per i bit, `||` per i booleani, `!` per negare... e quando leggi una condizione complessa sembra che un gatto abbia camminato sulla tastiera (`if (!a && (b || c))`)?

In Ridgun, poiché `|` è già il simbolo sacro delle guardie e dei tipi algebrici, e `||` è l'operatore di parallelismo, **gli operatori booleani si scrivono con parole chiare in minuscolo**:

- **`and`**: si verificano entrambe le cose con valutazione a cortocircuito (`eta >= 18 and ha_patente`: se il lato sinistro è `False`, il destro non viene nemmeno valutato).
- **`or`**: se ne verifica almeno una con valutazione a cortocircuito (`giorno == "sabato" or giorno == "domenica"`: se il lato sinistro è `True`, il destro non viene valutato).
- **`xor`**: si verifica l'una o l'altra, ma non entrambe contemporaneamente.
- **`not`**: inverte il booleano (`not (e vuoto testo)`).
- **`<`, `>`, `<=`, `>=`**: confrontano sia numeri (`Int`, `Float`) sia stringhe di testo **`String` in ordine lessicografico UTF-8** (`"alfa" < "beta"`).

Guarda come viene pulito il classico problema degli anni bisestili:

```ridgun
fn :: e bisestile Int => Bool
      e bisestile a   =
        | (a % 400) == 0                  => True
        | (a % 4) == 0 and (a % 100) != 0 => True
        | otherwise                       => False
```

Zero simboli criptici. Lo legge qualcuno che non conosce Ridgun e lo capisce al primo colpo.

### Variabili locali condizionali (`x =` + `|`)
Poiché in Ridgun ogni `=` segue la stessa regola, **puoi usare `|` anche per assegnare una variabile locale** senza dover creare una funzione ausiliaria a parte:

```ridgun
fn :: prezzo biglietto Int  Bool => Int
      prezzo biglietto base vip  =
        sconto =
          | vip        => 20
          | base > 100 => 10
          | otherwise  => 0
        base - (base * sconto / 100)
```

### Alberi decisionali annidati: la colonna chiude ogni livello
*"E se dentro un ramo `| cond =>` o `| otherwise =>` voglio aprire un altro sotto-albero di guardie `|` profondo 3 o 4 livelli e poi tornare a un livello superiore?"*

Puoi annidare `|` dentro `|` per tutti i livelli che vuoi, e non scrivi mai un segno per chiudere un livello. La *colonna* di una riga è la posizione del suo primo carattere che non è uno spazio. La colonna dice a cosa appartiene ogni riga:
- Una lista di opzioni (le righe `|` di un livello) appartiene alla riga dove si trova il suo primo `|`.
- Una riga più a destra di quella riga fa parte dell'opzione corrente: il suo risultato, una riga del suo blocco o una lista annidata.
- Una riga `|` alla colonna della lista è l'opzione successiva di quella lista.
- Qualsiasi altra riga a quella colonna, o più a sinistra, chiude la lista. Una riga più a sinistra può chiudere più livelli in una volta.

```ridgun
fn :: instrada richiesta Int    Int   Bool    Bool  Int  Int => Int
      instrada richiesta metodo ruolo firmata admin kb   lim =
        | metodo == 0 =>
          | kb == 0   => 204
          | otherwise => 200
        | metodo == 1 =>
          | not firmata => 401
          | otherwise =>
            -- Livello 2: richiesta POST firmata
            | lim > 0 =>
              -- Livello 3: controllo di rate-limit
              | admin =>
                -- Livello 4: eccezione per gli amministratori
                | kb > 10000 => 413
                | otherwise  => 202
              | otherwise => 429
            | kb > 1000 =>
              -- Di nuovo Livello 3: la riga sopra è alla colonna del Livello 2, quindi ha chiuso i Livelli 3 e 4
              | ruolo >= 2 and admin => 201
              | otherwise            => 413
            | otherwise => 201
        | otherwise => 405
```

Nota quanto è pulito:
- La seconda opzione del primo livello comincia alla colonna della prima, quindi è l'opzione successiva della lista esterna: la lista annidata sopra è finita.
- L'ultima riga, `| otherwise => 405`, comincia più a sinistra di tutte le liste annidate, quindi le chiude ed è l'ultima opzione della lista esterna.

La stessa regola vale per un'opzione il cui risultato è un blocco di più righe, e per un'istruzione dopo la lista:

```ridgun
spedizione Int  Bool    => Int
spedizione peso urgente =
  costo =
    | urgente =>
        base = peso * 3
        base + 10
    | otherwise => peso * 2
  costo + 1
```

- `| otherwise =>` comincia alla colonna di `| urgente =>`, quindi è l'opzione successiva: il blocco sopra è finito.
- `costo + 1` comincia più a sinistra delle righe `|`, quindi chiude la lista. Viene eseguita quando `costo` ha già il suo valore.
- Quando il risultato di un'opzione è nella riga successiva, quella riga deve cominciare più a destra della riga con `=>`. Altrimenti il programma non compila, e il messaggio dice perché.
- Le guardie possono anche venire dopo le istruzioni di un blocco: una riga `|` più a destra della riga che apre il blocco comincia una lista dentro quel blocco.

### Blocchi su più righe dentro una guardia (`| cond =>` + blocco indentato)
Proprio come dopo l'`=` di una funzione normale puoi aprire un blocco indentato su più righe, **anche dopo l'`=` di qualsiasi guardia `| cond =>` o `| otherwise =>` puoi andare a capo e aprire un blocco sequenziale**:

```ridgun
fn :: regola finestra Int Int    => Int
      regola finestra idx limite =
        | idx >= limite =>
            tetto = limite - 1
            scalato = tetto * 2
            scalato + 10
        | otherwise =>
            successivo = idx + 1
            successivo * 2
```

Ogni ramo della guardia ha il proprio blocco locale pulito e la sua ultima riga è il valore restituito da quel ramo.

---


### Scegliere per pattern dove sei: `valore ->` e alternative
Le clausole di una funzione scelgono per pattern. Se vuoi scegliere proprio dove si trova il valore, anche dentro `main`, lascia che il valore scorra con `->` verso delle *alternative*: una `| pattern => risultato` per riga. Lo stesso `=>` che chiude una guardia chiude un'alternativa.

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

- Dopo `e ->`, ogni riga `|` è un pattern, non una condizione. `Some n` non ha bisogno di parentesi, e `n` è legato nel suo risultato.
- La prima alternativa che combacia dà il valore. `| otherwise =>` combacia con tutto, quindi è l'ultima alternativa. Se nessuna combacia, il programma si ferma con l'errore che nessuna clausola combacia.
- Un'alternativa il cui pattern è un nome, `| v => v`, o una tupla di nomi e `_`, senza condizione, combacia anch'essa con tutto, e tiene il valore nel suo nome, cosa che `otherwise` non può fare.
- Un risultato può essere un blocco nelle righe sotto. Le alternative finiscono alla prima riga che non comincia più a destra delle loro righe `|`: sopra, `echo ([Some 1, Nothing] …` chiude le alternative di `t_(1)`.
- Le alternative tra parentesi, `(| … )`, sono una funzione: un passo di una pipeline, o la funzione che dai a `map` o a `filter`. Possono usare i nomi che le circondano.

---

## 4.3. "Senza `while`? E non esploderà lo stack se percorro un file grande?"

Parliamo dell'elefante nella stanza.

Se vieni da Python, Java o JavaScript, ti hanno insegnato fin da piccolo che *"la ricorsione è elegante sulla lavagna dell'università, ma nel mondo reale fa traboccare lo stack (`StackOverflowError`) dopo 1.000 giri; usa un ciclo `while`"*.

Questo è vero nei linguaggi che **non** ottimizzano le chiamate di coda. Ma in un linguaggio funzionale di sistema come Ridgun, **una ricorsione di coda È un ciclo `while` travestito da funzione pura**.

### Che differenza c'è tra una ricorsione normale e una ricorsione di coda?
Guarda queste due funzioni che contano alla rovescia da `n` fino a `0` sommando i numeri:

```ridgun
-- Versione A: Ricorsione NORMALE (lascia lavoro in sospeso per il ritorno)
fn :: somma lento Int => Int
      somma lento 0   =  0
      somma lento n   =  n + (somma lento (n - 1))

-- Versione B: Ricorsione DI CODA (tiene il conto aggiornato in `accumulato`)
fn :: somma veloce ciclo Int Int        => Int
      somma veloce ciclo 0   accumulato =  accumulato
      somma veloce ciclo n   accumulato =  somma veloce ciclo (n - 1) (accumulato + n)
```

- Nella **Versione A**, prima di poter sommare `n + ...`, la funzione deve aspettare che finisca `somma lento (n - 1)`. Ciò obbliga il computer a salvare `n` nello stack a ogni passo.
- Nella **Versione B**, la chiamata a `somma veloce ciclo` **è l'ultima cosa che accade nella riga**. Non rimane nulla in sospeso dietro di essa. Le passi già la somma aggiornata in `accumulato + n`.

### Il trucco di magia di `ridgunc` (TCO: *Tail-Call Optimization*)
Quando `ridgunc` compila `somma veloce ciclo`, vede che la funzione chiama se stessa alla fine della clausola e dice:

> *"Perché mai dovrei creare un nuovo stack frame se quello attuale non serve più a nulla? Sovrascriverò `n` con `n - 1`, sovrascriverò `accumulato` con `accumulato + n` e salterò all'inizio con un `loop { ... continue; }` nativo."*

Risultato:
1. Puoi chiamare `somma veloce ciclo 100_000_000 0` (cento milioni di giri) e **consumerà esattamente 0 byte extra di stack**.
2. Va veloce quanto un ciclo `while` scritto a mano in Rust o C, ma senza aver dovuto dichiarare nemmeno una singola variabile mutabile nel tuo codice Ridgun.

---

## 4.4. Il pattern maestro che userai in ogni programma Ridgun

Ogni volta che in un altro linguaggio penseresti *"farò un ciclo `while` con un indice `i` e un accumulatore"*, in Ridgun scrivi una coppia di funzioni come questa (la funzione principale pulita e il suo aiutante di coda):

```ridgun
fn :: cerca carattere ciclo String Int Int  Int     => Int
      cerca carattere ciclo testo  pos fine cercato =
        | pos >= fine                        => -1
        | (str char at testo pos) == cercato => pos
        | otherwise                          => cerca carattere ciclo testo (pos + 1) fine cercato

fn :: cerca carattere String Int     => Int
      cerca carattere testo  cercato =  cerca carattere ciclo testo 0 (str len testo) cercato
```

Guarda le tre guardie di `cerca carattere ciclo`:
1. Sono arrivato alla fine (`pos >= fine`)? Restituisco `-1` (fine del ciclo).
2. Ho trovato il carattere in `pos`? Restituisco `pos` (fine del ciclo).
3. Non è questo? Passo al successivo (`pos + 1`) con una chiamata di coda (che il compilatore converte in `continue;`).

Pulito, impossibile avere *bug* di variabili globali sovrascritte e veloce come un fulmine.

Nel **Capitolo 05** metteremo le mani sulle collezioni di dati: **liste, tuple, funzioni che accettano infiniti argomenti (`...`) e le maschere di sequenze in stile J/APL**.
