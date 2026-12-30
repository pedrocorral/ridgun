# Capítulo 07: Funcións de Orde Superior e Paralelismo sen Suor (Nin `Mutex`, nin `Deadlocks`)

En case todas as linguaxes de programación hai un momento dramático na vida dun proxecto: o día en que alguén di nunha xuntanza:

> *"Isto vai lento. Hai que paralelizalo con fíos."*

Faise o silencio na sala. Todo o mundo sabe o que vén despois: semanas cazando *race conditions* pantasma que só ocorren os martes con lúa chea, bloqueos mutuos (*deadlocks*) e erros irreproducibles.

En Ridgun, cando alguén di *"hai que paralelizalo"*, abonda con antepoñer `||` ás túas operacións de lista (**`||map`** e **`||filter`**) ou poñer os teus cálculos nun bloque paralelo `||` con frechas `->` e vas tomar un café.

Por que? Porque **cando as túas funcións son puras e os teus datos son inmutables por defecto, dous núcleos de CPU traballando á vez xamais poden pisarse a mangueira**.

Imos velo paso a paso.

---

## 7.1. Funcións que reciben funcións: `map`, `||map`, `filter`, `||filter` e `fold`

En Ridgun unha función é un valor máis. Podes pasala por parámetro igual que pasas o número `7`.

A linguaxe trae de serie os combinadores de coleccións para transformar listas sen escribir nin unha soa recursión manual, tanto en modo secuencial (`map`, `filter`, `fold`) como en modo paralelo multicore co prefixo `||` (**`||map`**, **`||filter`**):

### 1. `map` (secuencial) e `||map` (paralelo multicore)
Supón que tes unha función `custoso Int => Int` e unha lista con números:

```ridgun
custoso Int => Int
custoso x   =  (x * x) + (x * 3)

main => ()
main =
  datos = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Secuencial estrito de esquerda a dereita:
  r1 = datos map custoso
  -- Paralelo multicore co prefixo `||`:
  r2 = datos ||map custoso
  echo r1
  echo r2
```

- Con **`map`**, Ridgun aplica a función elemento a elemento de esquerda a dereita no fío actual (ideal para listas pequenas ou funcións con efectos de entrada/saída ordenados).
- Con **`||map`**, o runtime de Ridgun reparte os elementos de `datos` entre os fíos traballadores do teu procesador e reconstrúe a lista final **exactamente na mesma orde**, garantindo que `xs ||map f == xs map f`.

### 2. `filter` (secuencial) e `||filter` (paralelo): Quedar só cos que cumpran unha condición
Pásaslle unha función que devolva `Bool` (un *predicado*) e unha lista:

```ridgun
e positivo Int => Bool
e positivo n   =  n > 0

main => ()
main =
  limpos = [-5, 10, 0, -2, 42] filter e positivo
  limpos_par = [-5, 10, 0, -2, 42] ||filter e positivo
  echo limpos      -- Imprime [10, 42]
  echo limpos_par  -- Imprime [10, 42]
```

### 3. `fold`: Reducir toda unha lista a un só resultado
Pásaslle unha función combinadora de dous argumentos `(Acumulado Elemento => Acumulado)`, o valor inicial e a lista:

```ridgun
acumular produto Int Int => Int
acumular produto acc x   =  acc * x

main => ()
main =
  echo ([2, 3, 4, 5] fold (acumular produto) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### Como escribo eu a miña propia función que reciba outra función?
Moi doado: na sinatura de tipos pos a sinatura da función convidada entre parénteses `(Entrada => Saida)`:

```ridgun
executar duas veces (A => A) A => A
executar duas veces f        x =  f (f x)
```

### 4. Tubaxes fluídas de esquerda a dereita (`->`) — O estilo 100% Ridgun!
Cando encadeas varias transformacións (`map`, `filter`, `fold` ou as túas propias funcións e operadores `op ::`), aniñar parénteses de dereita a esquerda (`compact l (filter (map xs f) g)`) obrígache a ler de dentro cara a fóra.

En Ridgun, o **estilo idiomático recomendado (`2b`)** lese de esquerda a dereita co operador de tubaxe **`->`**, onde **o que vén da esquerda entra sempre como primeiro argumento** da función ou `op ::` seguinte:

```ridgun
-- Estilo idiomático recomendado en Ridgun (2b):
xs map (x => x * 2) -> filter (x => x > 10) -> fold (acc x => acc + x) 0 -> resultado

-- E se unha función devolve unha tupla, fíltrala cunha máscara e desempaquétase soa:
parsear paquete "v0.9.9" -> (+ _ _ +) -> combinar codigo -> resumo
```

Ademais, calquera expresión con efectos secundarios (invocar o sistema) pódese poñer soa na súa liña sen `echo` nin variables mudas `_ =`, ou rematar en `-> ()` se queres descartar explicitamente o seu retorno.

Pero unha liña cuxo valor non usa nada ten que *facer* algo. `report 3` soa nunha liña, onde `report` só constrúe un texto, calcularíao e tiraríao: esa liña non compila, nin sequera con `-> ()`, e a mensaxe dite que uses o valor (`echo (report 3)`, un nome) ou que borres a liña. Nunca marcas nada: o propio compilador sabe que funcións actúan (imprimir, ler ou escribir fóra do programa, escribir un campo `mut` ou un tensor no sitio, chamar a unha función que recibiron, ou usar unha que o fai), igual que sabe que tipos gardan un campo `mut`.

### 5. Clausuras léxicas e funcións anónimas (`(x => expr)`, `(acc x => expr)`)
Cando queres pasar unha función curta ao voo ou capturar variables locais do teu ámbito actual (como un desprazamento, un prefixo ou unha sesión activa) sen declarar unha función global auxiliar, usas unha **clausura léxica** entre parénteses con **`=>`**:

```ridgun
fn :: procesar con sesion => [Int]
      procesar con sesion =
        base      = 10
        bono      = 3
        sumados   = [1, 2, 3] map (x => x + base)
        filtrados = [1, 2, 3, 4] filter (x => x >= bono)
        total     = [1, 2, 3] fold (acc x => acc + x + bono) 0
        pares     = [(1, 2), (3, 4)] map ((a b) => a + b + base)
        sumados :: filtrados :: [total] :: pares
```

Cinco regras manteñen as lambdas limpas e sen ambigüidade:
- **Parénteses obrigatorias**: toda lambda vai sempre entre parénteses `(... => ...)`.
- **Lambda sen parámetros (`(=> expr)`)**: igual que `fn :: main => ()` non leva `()` antes de `=>`, unha lambda sen parámetros escríbese `(=> expr)` (e o seu tipo é `(=> Tipo)`), nunca `(() => expr)`.
- **Varios parámetros fronte a tupla (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)` recibe dous parámetros separados; `((a b) => ...)` recibe unha soa tupla e desestrutúraa.
- **Corpo de varias liñas**: se pos un salto de liña tras `=>`, podes escribir un bloque sangrado de varios pasos antes do `)` de peche:
  ```ridgun
  dobres = [1, 2, 3] map (x =>
    paso = x * 2
    paso + base
  )
  ```
- **Maiúsculas fronte a minúsculas**: `(Conn => Conn)` é un tipo de función (inicial maiúscula) e `(conn => conn)` é un valor lambda (inicial minúscula).

As variables capturadas (`base`, `bono`) empaquétanse automaticamente con xestión determinista de memoria (`RMM1`/`RMM2`), sen fugas e sen pausas de colector de lixo.

---

## 7.2. A xoia da coroa: Bloques `||` con `->` como Grafos Paralelos (DAGs)

Aquí é onde Ridgun muda a túa forma de pensar.

Nunha linguaxe imperativa normal, cando escribes tres liñas seguidas:
1. Primeiro execútase a liña 1.
2. Logo a liña 2 (aínda que non teña nada que ver coa liña 1).
3. Logo a liña 3.

Iso é obrigar o ordenador a traballar con anteolleiras. En Ridgun, cando usas barras paralelas **`||`** con frechas **`->`** (sen necesidade de escribir ningunha palabra chave como `where`), non estás dando ordes secuenciais: estás debuxando un **Grafo Acíclico Dirixido (DAG)** que di que cálculo alimenta a que variable:

```ridgun
fib Int => Int
fib 0   =  0
fib 1   =  1
fib n   =  (fib (n - 1)) + (fib (n - 2))

fact Int => Int
fact 0   =  1
fact n   =  n * (fact (n - 1))

super calculo => Int
super calculo =  rama_esquerda + rama_dereita
  || fib 10 -> rama_esquerda
  || fact 6 -> rama_dereita
```

Leo en voz alta:
- *"Quero calcular `rama_esquerda + rama_dereita`, mentres en paralelo (`||`) `fib 10` vai a `rama_esquerda` (`->`) e `fact 6` vai a `rama_dereita` (`->`)."*

### O que fai `ridgunc` entre bastidores coas túas liñas `||`:
1. Mira as frechas `->` e arma a árbore de dependencias (DAG).
2. **Caza ciclos estaticamente**: se por erro escribes `|| a + 1 -> b` e `|| b + 1 -> a`, o compilador diche no acto *"Quietos! Hai unha dependencia circular"* e non che deixa compilar un colgue infinito.
3. Ve que `fib 10` e `fact 6` non dependen o un do outro, así que teñen luz verde para correr en paralelo antes de sumarse en `rama_esquerda + rama_dereita`.

Mesmo podes montar unha tubaxe de varias plantas dentro do mesmo bloque `||` —xa sexa ao pé da expresión ou xusto despois do `=`— e o compilador deducirá el só que plantas poden ir á vez e cales teñen que agardar:

```ridgun
balance trimestral Int  => Int
balance trimestral base =
  || base * 100                   -> vendas_brutas
  || base * 40                    -> custos_fixos
  || vendas_brutas - custos_fixos -> beneficio_bruto
  beneficio_bruto * 80 / 100
```

Fíxate na liña que segue á última liña `||`: empeza na columna das liñas `||`, así que pecha o bloque paralelo e execútase despois del. Aquí `vendas_brutas` e `custos_fixos` arrincan en paralelo; cando ambos están listos calcúlase `beneficio_bruto`, e finalmente devólvese `beneficio_bruto * 80 / 100`. Todo sen un só `async`, `Future`, `Promise` nin `Mutex`.

### O que unha liña `||` non pode ler (e por que existe esta regra)

Unha liña `||` non ten un momento fixo: o compilador calcúlaa cando quere, entre o comezo do seu código e o seu primeiro uso. Por iso non pode ler nada que o seu propio código cambie, antes ou despois de usala: un tensor que escribes, unha variable `mut`. Se o fai, o compilador rexéitaa e pídeche que a escribas como unha liña normal, na súa orde:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> agora        -- liña normal: o seu código cambia o que le
```

Esta regra non fai falta para que o programa teña sentido: o compilador podería darlle á liña o valor do que le no seu primeiro uso. Existe só para protexerte das túas propias trampas. Sen ela, para saber que valor ve unha liña terías que seguir o fluxo do programa e mirar se o seu primeiro uso cae antes ou despois de cada escritura. É o problema da avaliación preguiceira de Haskell, e Ridgun prefire que leas o teu código de arriba abaixo sen sorpresas.

O mundo de fóra é outra cousa: o reloxo, un ficheiro ou a rede cambian sen que o teu programa faga nada. Unha liña `||` que o le, ou que actúa sobre el, faino no momento en que o programa precisa o seu valor, o seu primeiro uso, e así ve o mundo tal como está entón. Se outra parte do mesmo código tamén toca o mundo de fóra e unha das dúas o cambia, a liña escríbese como unha liña normal.

Cando o programa precisa varias liñas `||` no mesmo punto, comezan á vez. En `a + b` fan falta os dous operandos: a súa orde di cal é cal, non cal vai primeiro. Así, dúas peticións de 200 ms tardan 200 ms entre as dúas, non 400. Só agarda a liña que precisa o valor doutra. Se che importa a orde, escribe liñas normais, unha debaixo da outra.

---

## 7.3. O atallo `||` sen nomes: Tubaxes paralelas que devolven unha tupla

E se só queres lanzar dous ou tres cálculos en paralelo e recollelos xuntos nunha tupla sen sequera inventar nomes de variables con `->`?

Usas `||` directamente:

```ridgun
par paralelo Int => (Int, Int)
par paralelo n   =
  || fib n
  || fact n
```

Directo, visual e devolve a tupla `(fib n, fact n)`.

---

## 7.4. Cando queres o volante manual: o Modelo Nativo de Axentes (`agent`, `send ... to`, `receive from`)

O paralelismo automático de `||` e `||map` cobre o 90% dos casos. Pero cando programas un servidor persistente, sesións de usuario con estado illado, filas de traballos ou unha tubaxe produtor-consumidor, queres **axentes concorrentes con memoria illada e paso de mensaxes tipado**.

En Ridgun non fai falta inventar unha sintaxe estraña como `actor ::`: **calquera función normal (`fn ::` ou `op ::`) convértese nun axente concorrente nunha liña con `agent`**:

### 1. Axentes sen estado e con estado illado (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (miña funcion)`: converte unha función `M => R` nun axente sen estado de tipo `Agent M R`.
- `ag = agent (funcion con estado) estado_inicial`: converte unha función `S M => S` (ou `S M => S R`) nun axente con estado illado que lembra o seu estado mensaxe tras mensaxe sen un só `Mutex`.
- `r = send msg to ag` (ou con varios argumentos: `r = send a b to ag`): envía unha mensaxe tipada á caixa de correo do axente. O `send` dá un valor: o sitio (`r`, de tipo `Reply R`) onde estará a resposta a esa mensaxe e a ningunha outra. Se ninguén usa ese valor, a resposta libérase ao rematar o paso.
- `res = receive from r` (ou `try receive from r` sen bloquear): dá a resposta que hai nese sitio. A resposta queda nel: tomala dúas veces dá dúas veces o mesmo valor.
- `res = ask msg to ag`: envía e agarda a resposta, o mesmo que `receive from (send msg to ag)`.
- `stop ag`: detén o axente e libera o seu estado automaticamente mediante `RMM1`/`RMM2`.

```ridgun
fn :: sumar visita Int Int => Int
      sumar visita acum n  =  acum + n

fn :: procesar lote Int Int => Int
      procesar lote id  t   =  (id * 100) + t

fn :: main => ()
      main =
        contador = agent (sumar visita) 10
        r1 = send 5 to contador
        r2 = send 7 to contador
        v1 = receive from r1
        v2 = receive from r2
        stop contador

        traballador = agent (procesar lote)
        r3 = send 3 25 to traballador
        lote = receive from r3
        stop traballador
        echo "Visitas:" v1 "->" v2 "| Lote:" lote
```

### 2. Elección intelixente en tempo de compilación (*Green Threads* vs. Fíos Reais do Kernel)
Unha pregunta habitual é: *"Os bloques `||`, `||map` e os axentes `agent` crean sempre fíos do sistema operativo ou corren como tarefas lixeiras?"*

En Ridgun, **o compilador toma esa decisión por ti analizando estaticamente cada función**:
- **Funcións lixeiras (`TierTrivial` / `StratInlineSequential`)**: Se a función que pasas a `||`, `||map`, `||filter` ou `agent` ten pouca profundidade (aritmética, formatado de cadeas, transición de estado rápida dunha sesión HTTP), quentar fíos do sistema operativo custaría máis có propio cálculo. O compilador execútaa como un paso *green-thread* ultralixeiro sen sobrecarga de `SYS_clone`.
- **Cálculos pesados ou recursivos profundos (`TierDynamicRecursive` / `TierHeavyCPU`)**: Se a función ten recursión profunda (como `fib` ou `fact`) ou álxebra de tensores (`einsum`, `hadamard`, `@`), o compilador xera automaticamente o despacho multinúcleo sobre **fíos reais do kernel (`SYS_clone`)**, procesando as ramas `||` ou a cola de mensaxes do `agent` en paralelo real sobre todos os teus núcleos de CPU.

### 3. Agardar unha resposta con límite de tempo (`receive from timeout`)
`receive from timeout r n` agarda a resposta do lugar `r` durante `n` milisegundos como moito. Devolve un `Result T ReplyErr`: `Ok valor`, de contado se a resposta xa está; `Err Stopped`, en canto se detén o axente antes de comezar esa mensaxe, porque a resposta xa non virá; ou `Err Timeout` se o tempo pasa antes. (`receive from` e `ask` non poden dar ningún erro: nese caso o programa detense e di a liña.) O fío que agarda dorme, e o lugar conserva a súa mensaxe: podes recoller a resposta máis tarde. `ReplyErr` é unha unión de tipos declarados (`type ReplyErr = Timeout | Stopped`), así que un `Result T ReplyErr` tamén vale onde se agarda un `Result T AppErr`, con `type AppErr = ReplyErr | FileErr`.

```ridgun
fn :: dobre lento Int => Int
      dobre lento n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (dobre lento)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

Ridgun non ten canles: un valor pásase con `send v to ag`, onde `ag` é un axente sumidoiro ou un axente cuxo paso fai o traballo. Quen envía e debe agardar usa `ask`, ou un sumidoiro con `mailbox N block`.

### 4. Axentes sumidoiro (*fire-and-forget* `agent sink`), e o axente único dun programa (`idem ::`)
Cando precisas auditoría asíncrona, métricas ou trazabilidade transversal sen ensuciar todas as sinaturas nin acumular respostas sen ler nunha cola de saída, Ridgun ofrece **axentes sumidoiro (`agent sink`)** e **funcións `idem ::`** (`agent dropped`, `agent flush`, `agent state`), ademais de descritores `Agent` compartibles entre múltiples traballadores. Unha función `idem ::` executa o seu corpo unha vez por cada argumentos distintos: sen argumentos (`idem :: audit log => SinkAgent Int [Int]`) dá o mesmo axente a todo o que a chama, e as súas mensaxes aténdense cando `main` remata; con argumentos (`idem :: binomial Int Int => Int`) garda o resultado de cada chamada.

E agora, abrocha o cinto para o **Capítulo 08**, o gran final: **tensores con dimensións verificadas en compilación, rexións de memoria deterministas e programación de sistemas UNIX/POSIX**.
