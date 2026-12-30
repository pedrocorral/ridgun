# Capítulo 07: Funciones de Orden Superior y Paralelismo sin Sudor (Ni `Mutex`, ni `Deadlocks`)

En casi todos los lenguajes de programación hay un momento dramático en la vida de un proyecto: el día en que alguien dice en una reunión:

> *"Esto va lento. Hay que paralelizarlo con hilos."*

Se hace el silencio en la sala. Todo el mundo sabe lo que viene después: semanas cazando *race conditions* fantasma que solo ocurren los martes con luna llena, bloqueos mutuos (*deadlocks*) y errores irreproducibles.

En Ridgun, cuando alguien dice *"hay que paralelizarlo"*, basta con anteponer `||` a tus operaciones de lista (**`||map`** y **`||filter`**) o poner tus cálculos en un bloque paralelo **`||`** con flechas `->` y te vas a tomar un café.

¿Por qué? Porque **cuando tus funciones son puras y tus datos son inmutables por defecto, dos núcleos de CPU trabajando a la vez jamás pueden pisarse la manguera**.

Vamos a verlo paso a paso.

---

## 7.1. Funciones que reciben funciones: `map`, `||map`, `filter`, `||filter` y `fold`

En Ridgun una función es un valor más. Puedes pasarla por parámetro igual que pasas el número `7`.

El lenguaje trae de serie los combinadores de colecciones para transformar listas sin escribir ni una sola recursión manual, tanto en modo secuencial (`map`, `filter`, `fold`) como en modo paralelo multicore con el prefijo `||` (**`||map`**, **`||filter`**):

### 1. `map` (secuencial) y `||map` (paralelo multicore)
Supón que tienes una función `costoso Int => Int` y una lista con números:

```ridgun
costoso Int => Int
costoso x   =  (x * x) + (x * 3)

main => ()
main =
  datos = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Secuencial estricto de izquierda a derecha:
  r1 = datos map costoso
  -- Paralelo multicore con el prefijo `||`:
  r2 = datos ||map costoso
  echo r1
  echo r2
```

- Con **`map`**, Ridgun aplica la función elemento a elemento de izquierda a derecha en el hilo actual (ideal para listas pequeñas o funciones con efectos de entrada/salida ordenados).
- Con **`||map`**, el runtime de Ridgun reparte los elementos de `datos` entre los hilos trabajadores de tu procesador y reconstruye la lista final **exactamente en el mismo orden**, garantizando que `xs ||map f == xs map f`.

### 2. `filter` (secuencial) y `||filter` (paralelo): Quedarte solo con los que cumplan una condición
Le pasas una función que devuelva `Bool` (un *predicado*) y una lista:

```ridgun
fn :: es positivo Int => Bool
      es positivo n   =  n > 0

fn :: main => ()
      main =
        limpios = [-5, 10, 0, -2, 42] filter es positivo
        limpios_par = [-5, 10, 0, -2, 42] ||filter es positivo
        echo limpios      -- Imprime [10, 42]
        echo limpios_par  -- Imprime [10, 42]
```

### 3. `fold`: Reducir toda una lista a un solo resultado
Le pasas una función combinadora de dos argumentos `(Acumulado Elemento => Acumulado)`, el valor inicial y la lista:

```ridgun
fn :: acumular producto Int Int => Int
      acumular producto acc x   =  acc * x

fn :: main => ()
      main =
        echo ([2, 3, 4, 5] fold (acumular producto) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### ¿Cómo escribo yo mi propia función que reciba otra función?
Muy fácil: en la firma de tipos pones la firma de la función invitada entre paréntesis `(Entrada => Salida)`:

```ridgun
fn :: ejecutar dos veces (A => A) A => A
      ejecutar dos veces f        x =  f (f x)
```

### 4. Clausuras léxicas y funciones anónimas (`(x => expr)`, `(acc x => expr)`)
Cuando quieres pasar una función corta al vuelo o capturar variables locales de tu ámbito actual (como un desplazamiento, un prefijo o una sesión activa) sin declarar una función global auxiliar, usas una **clausura léxica** entre paréntesis con **`=>`**:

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

Cinco reglas mantienen las lambdas limpias y sin ambigüedad:
- **Paréntesis obligatorios**: toda lambda va siempre entre paréntesis `(... => ...)`.
- **Lambda sin parámetros (`(=> expr)`)**: igual que `fn :: main => ()` no lleva `()` antes de `=>`, una lambda sin parámetros se escribe `(=> expr)` (y su tipo es `(=> Tipo)`), nunca `(() => expr)`.
- **Varios parámetros frente a tupla (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)` recibe dos parámetros separados; `((a b) => ...)` recibe una sola tupla y la desestructura.
- **Cuerpo de varias líneas**: si pones un salto de línea tras `=>`, puedes escribir un bloque sangrado de varios pasos antes del `)` de cierre:
  ```ridgun
  dobles = [1, 2, 3] map (x =>
    paso = x * 2
    paso + base
  )
  ```
- **Mayúsculas frente a minúsculas**: `(Conn => Conn)` es un tipo de función (inicial mayúscula) y `(conn => conn)` es un valor lambda (inicial minúscula).

Las variables capturadas (`base`, `bono`) se empaquetan automáticamente con gestión determinista de memoria (`RMM1`/`RMM2`), sin fugas y sin pausas de recolector de basura.

### 5. El estilo más Ridgunero (recomendado): Tuberías fluidas con `->`, invocación por la izquierda y bloques sin `_ =` (`FR-COMP-014`)
Escribir `map xs f` o asignar cada paso intermedio a una variable (`r1 = ...`, `r2 = ...`) está muy bien, pero donde Ridgun se disfruta al 100% es encadenando transformaciones de izquierda a derecha con **`->`** y ligando el resultado final directamente con **`-> variable`**:

```ridgun
op :: [Int] compact limit Int => [Int]
      []     compact limit _   =  []
      (x:xs) compact limit lim =
        | x <= lim  => [x] :: (xs compact limit lim)
        | otherwise => xs compact limit lim

fn :: main => ()
      main =
        xs = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

        -- Estilo recomendado (2b): arranque infijo natural + `->` entre etapas + `-> results`
        xs map (x => x * 2) -> filter (x => x > 6) -> compact limit 14 -> results
        echo results  -- Imprime [8, 10, 12, 14]
```

Ridgun unifica las cuatro formas de escribir la cadena en el mismo árbol sintáctico (AST), para que elijas la que mejor se lea en cada caso:
1. **Estilo `2b` (recomendado)**: `xs map f -> filter g -> compact limit 14 -> results` (arranque infijo natural con el sujeto a la izquierda, `->` separando cada etapa y `-> results` al final).
2. **Estilo `2` (`->` desde el valor inicial)**: `xs -> map f -> filter g -> compact limit 14 -> results`.
3. **Estilo `1` (infijo continuo sin `->` intermedios)**: `xs map f filter g compact limit 14 -> results`.
4. **Estilo `3` (arranque prefijo clásico + `->`)**: `map xs f -> filter g -> compact limit 14 -> results`.

Y si la tubería es larga, puedes partirla en varias líneas sangradas que empiezan por `->`:

```ridgun
        xs map (x => x * 3)
          -> filter (x => x >= 12)
          -> fold (acc x => acc + x) 0
          -> total
```

La regla universal de `->` es sencilla y consistente en todo el lenguaje:
- **El valor que viene por la izquierda entra como PRIMER argumento** de la función u operador de la derecha (`x -> f a b` $\equiv$ `x f a b` $\equiv$ `f x a b`), salvo en `map`/`filter`/`fold` (donde entra como la colección sobre la que iterar) o si colocas un comodín explícito **`_`** (`payload -> write file ruta_salida _`).
- **Envío directo a agentes**: `[5, 10, 15] -> sumar lista -> send to ag` y `[1, 2, 3] -> sumar lista -> ask to ag -> total`.
- **Máscaras de secuencia en tránsito (`-> (+ _ _ +) ->`)**: `parsear paquete "v0.9.9" -> (+ _ _ +) -> combinar codigo -> resumen`.
- **Bloques secuenciales limpios sin `_ =` y descarte explícito `-> ()`**: las llamadas con efectos laterales (`echo`, `shell exec`, `log`, etc.) se escriben directamente sin `_ =`. Un `Result` es distinto: `write file` da uno, y una línea no lo deja sin decirlo; se lee con alternativas en `Ok` y `Err`, o se deja con `-> ()`. Si la última línea de una función `=> ()` llama a una función que devuelve un valor (como `Int`), basta con terminar esa línea con **`-> ()`** para descartar el resultado explícitamente y devolver `()`.

Pero una línea cuyo valor nada usa tiene que *hacer* algo. `report 3` sola en una línea, donde `report` solo construye un texto, lo calcularía y lo tiraría: esa línea no compila, ni siquiera con `-> ()`, y el mensaje te dice que uses el valor (`echo (report 3)`, un nombre) o borres la línea. Tú nunca marcas nada: el compilador sabe por sí mismo qué funciones actúan (imprimen, leen o escriben fuera del programa, escriben un campo `mut` o un tensor en su sitio, llaman a una función que recibieron, o usan una que lo hace), igual que sabe qué tipos tienen un campo `mut`.

---

## 7.2. La joya de la corona: Bloques `||` con `->` como Grafos Paralelos (DAGs)

Aquí es donde Ridgun cambia tu forma de pensar.

En un lenguaje imperativo normal, cuando escribes tres líneas seguidas:
1. Primero se ejecuta la línea 1.
2. Luego la línea 2 (aunque no tenga nada que ver con la línea 1).
3. Luego la línea 3.

Eso es obligar al ordenador a trabajar con orejeras. En Ridgun, cuando usas barras paralelas **`||`** con flechas **`->`** (sin necesidad de escribir ninguna palabra clave como `where`), no estás dando órdenes secuenciales: estás dibujando un **Grafo Acíclico Dirigido (DAG)** que dice qué cálculo alimenta a qué variable:

```ridgun
fn :: fib Int => Int
      fib 0   =  0
      fib 1   =  1
      fib n   =  (fib (n - 1)) + (fib (n - 2))

fn :: fact Int => Int
      fact 0   =  1
      fact n   =  n * (fact (n - 1))

fn :: super calculo => Int
      super calculo =  rama_izquierda + rama_derecha
        || fib 10 -> rama_izquierda
        || fact 6 -> rama_derecha
```

Léelo en voz alta:
- *"Quiero calcular `rama_izquierda + rama_derecha`, mientras en paralelo (`||`) `fib 10` va a `rama_izquierda` (`->`) y `fact 6` va a `rama_derecha` (`->`)."*

### Lo que hace `ridgunc` entre bambalinas con tus líneas `||`:
1. Mira las flechas `->` y arma el árbol de dependencias (DAG).
2. **Caza ciclos estáticamente**: si por error escribes `|| a + 1 -> b` y `|| b + 1 -> a`, el compilador te dice en el acto *"¡Quietos! Hay una dependencia circular"* y no te deja compilar un cuelgue infinito.
3. Ve que `fib 10` y `fact 6` no dependen el uno del otro, así que tienen luz verde para correr en paralelo antes de sumarse en `rama_izquierda + rama_derecha`.

Incluso puedes montar un pipeline de varias plantas dentro del mismo bloque `||` —ya sea al pie de la expresión o justo después del `=`— y el compilador deducirá solito qué plantas pueden ir a la vez y cuáles tienen que esperar:

```ridgun
fn :: balance trimestral Int  => Int
      balance trimestral base =
        || base * 100                  -> ventas_brutas
        || base * 40                   -> costes_fijos
        || ventas_brutas - costes_fijos -> beneficio_bruto
        beneficio_bruto * 80 / 100
```

Fíjate en la línea que sigue a la última línea `||`: empieza en la columna de las líneas `||`, así que cierra el bloque paralelo y se ejecuta después de él. Aquí `ventas_brutas` y `costes_fijos` arrancan en paralelo; cuando ambos están listos se calcula `beneficio_bruto`, y finalmente se devuelve `beneficio_bruto * 80 / 100`. Todo sin un solo `async`, `Future`, `Promise` ni `Mutex`.

### Lo que una línea `||` no puede leer (y por qué existe esta regla)

Una línea `||` no tiene un momento fijo: el compilador la calcula cuando quiere, entre el principio de su código y su primer uso. Por eso no puede leer nada que su propio código cambie, antes o después de usarla: un tensor que escribes, una variable `mut`. Si lo hace, el compilador la rechaza y te pide que la escribas como una línea normal, en su orden:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> ahora        -- línea normal: su código cambia lo que lee
```

Esta regla no hace falta para que el programa tenga sentido: el compilador podría darle a la línea el valor de lo que lee en su primer uso. Existe solo para protegerte de tus propias trampas. Sin ella, para saber qué valor ve una línea tendrías que seguir el flujo del programa y mirar si su primer uso cae antes o después de cada escritura. Es el problema de la evaluación perezosa de Haskell, y Ridgun prefiere que leas tu código de arriba abajo sin sorpresas.

El mundo de fuera es otra cosa: el reloj, un fichero o la red cambian sin que tu programa haga nada. Una línea `||` que lo lee, o que actúa sobre él, lo hace en el momento en que el programa necesita su valor, su primer uso, y así ve el mundo tal como está entonces. Si otra parte del mismo código también toca el mundo de fuera y una de las dos lo cambia, la línea se escribe como una línea normal.

Cuando el programa necesita varias líneas `||` en el mismo punto, empiezan a la vez. En `a + b` hacen falta los dos operandos: su orden dice cuál es cuál, no cuál va primero. Así, dos peticiones de 200 ms tardan 200 ms entre las dos, no 400. Solo espera la línea que necesita el valor de otra. Si te importa el orden, escribe líneas normales, una debajo de otra.

---

## 7.3. El atajo `||` sin nombres: Tuberías paralelas que devuelven una tupla

¿Y si solo quieres lanzar dos o tres cálculos en paralelo y recogerlos juntos en una tupla sin siquiera inventar nombres de variables con `->`?

Usas `||` directamente:

```ridgun
fn :: par paralelo Int => Int Int
      par paralelo n   =
        || fib n
        || fact n
```

Directo, visual y devuelve la tupla `(fib n, fact n)`.

---

## 7.4. Cuando quieres el volante manual: el Modelo Nativo de Agentes (`agent`, `send ... to`, `receive from`)

El paralelismo automático de `||` y `||map` cubre el 90% de los casos. Pero cuando programas un servidor persistente, sesiones de usuario con estado aislado, colas de trabajo o un pipeline productor-consumidor, quieres **agentes concurrentes con memoria aislada y paso de mensajes tipado**.

En Ridgun no hace falta inventar una sintaxis extraña como `actor ::`: **cualquier función normal (`fn ::` u `op ::`) se convierte en un agente concurrente en una línea con `agent`**:

### 1. Agentes sin estado y con estado aislado (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (mi funcion)`: convierte una función `M => R` en un agente sin estado de tipo `Agent M R`.
- `ag = agent (mi funcion con estado) estado_inicial`: convierte una función `S M => S` (o `S M => S R`) en un agente con estado aislado que recuerda su estado mensaje tras mensaje sin un solo `Mutex`.
- `r = send msg to ag` (o con varios argumentos: `r = send a b to ag`): envía un mensaje tipado al buzón del agente. El `send` da un valor: el sitio (`r`, de tipo `Reply R`) donde estará la respuesta a ese mensaje y a ningún otro. Si nadie usa ese valor, la respuesta se libera al terminar el paso.
- `res = receive from r` (o `try receive from r` sin bloquear): da la respuesta que hay en ese sitio. La respuesta se queda en él: tomarla dos veces da dos veces el mismo valor.
- `res = ask msg to ag`: envía y espera la respuesta, lo mismo que `receive from (send msg to ag)`.
- `stop ag`: detiene el agente y libera su estado automáticamente mediante `RMM1`/`RMM2`.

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

        trabajador = agent (procesar lote)
        r3 = send 3 25 to trabajador
        lote = receive from r3
        stop trabajador
        echo "Visitas:" v1 "->" v2 "| Lote:" lote
```

### 2. Elección inteligente en tiempo de compilación (*Green Threads* vs. Hilos Reales del Kernel)
Una pregunta habitual es: *"¿Los bloques `||`, `||map` y los agentes `agent` crean siempre hilos del sistema operativo o corren como tareas ligeras?"*

En Ridgun, **el compilador toma esa decisión por ti analizando estáticamente cada función**:
- **Funciones ligeras (`TierTrivial` / `StratInlineSequential`)**: Si la función que pasas a `||`, `||map`, `||filter` o `agent` tiene poca profundidad (aritmética, formateo de cadenas, transición de estado rápida de una sesión HTTP), calentar hilos del sistema operativo costaría más que el propio cálculo. El compilador la ejecuta como un paso *green-thread* ultraligero sin sobrecarga de `SYS_clone`.
- **Cálculos pesados o recursivos profundos (`TierDynamicRecursive` / `TierHeavyCPU`)**: Si la función tiene recursión profunda (como `fib` o `fact`) o álgebra de tensores (`einsum`, `hadamard`, `@`), el compilador genera automáticamente el despacho multinúcleo sobre **hilos reales del kernel (`SYS_clone`)**, procesando las ramas `||` o la cola de mensajes del `agent` en paralelo real sobre todos tus núcleos de CPU.

### 3. Esperar una respuesta con límite de tiempo (`receive from timeout`)
`receive from timeout r n` espera la respuesta del lugar `r` durante `n` milisegundos como mucho. Devuelve un `Result T ReplyErr`: `Ok valor`, al momento si la respuesta ya está; `Err Stopped`, en cuanto se detiene el agente antes de empezar ese mensaje, porque la respuesta ya no vendrá; o `Err Timeout` si el tiempo pasa antes. (`receive from` y `ask` no pueden dar ningún error: en ese caso el programa se detiene y dice la línea.) El hilo que espera duerme, y el lugar conserva su mensaje: puedes recoger la respuesta más tarde. `ReplyErr` es una unión de tipos declarados (`type ReplyErr = Timeout | Stopped`), así que un `Result T ReplyErr` también vale donde se espera un `Result T AppErr`, con `type AppErr = ReplyErr | FileErr`.

```ridgun
fn :: doble lento Int => Int
      doble lento n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (doble lento)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

Ridgun no tiene canales: un valor se pasa con `send v to ag`, donde `ag` es un agente sumidero o un agente cuyo paso hace el trabajo. Quien envía y debe esperar usa `ask`, o un sumidero con `mailbox N block`.

### 4. Agentes sumidero (*fire-and-forget* `agent sink`), y el agente único de un programa (`idem ::`)
Cuando necesitas auditoría asíncrona, métricas, trazas o *rate limiting* transversal sin ensuciar todas las firmas con un parámetro extra ni acumular respuestas sin leer en una cola de salida, Ridgun ofrece **agentes sumidero (`agent sink`)** y **funciones `idem ::`**, cuyo cuerpo se ejecuta una sola vez:
- `rec = agent sink (paso) [estado_inicial], mailbox N drop|block, drain 2_s`: procesa cada mensaje en orden FIFO (`S M => S` o `M => ()`), libera el estado anterior con `RMM1`/`RMM2` y **no acumula cola de salida** (`receive from`, `try receive from` y `ask` sobre un `SinkAgent` son errores de compilación).
- `idem :: audit log => SinkAgent Int [Int]` con el cuerpo `agent sink (paso) [], mailbox 10_000 drop`: una función `idem ::` ejecuta su cuerpo una vez por cada argumentos distintos, así que una sin argumentos da el mismo agente a todo el que la llama. El agente se crea en la primera llamada y sus mensajes se atienden cuando `main` termina. Con argumentos, `idem ::` guarda el resultado de cada llamada: `idem :: binomial Int Int => Int` calcula cada par una sola vez.
- `agent dropped ag`, `agent flush ag`, y `agent state ag`: permiten observar mensajes descartados por contrapresión (`drop`), drenar el buzón e inspeccionar el estado. Un test que quiere un agente espía se lo pasa a la función que prueba.
- Un `Agent`, un `SinkAgent` y el lugar de una respuesta son valores: varios trabajadores pueden tener el mismo.

Y ahora, abróchate el cinturón para el **Capítulo 08**, el gran final: **tensores con dimensiones verificadas en compilación, regiones de memoria deterministas y programación de sistemas UNIX/POSIX**.
