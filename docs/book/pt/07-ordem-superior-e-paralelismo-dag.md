# Capítulo 07: Funções de Ordem Superior e Paralelismo sem Suor (Nem `Mutex`, nem `Deadlocks`)

Em quase todas as linguagens de programação há um momento dramático na vida de um projeto: o dia em que alguém diz numa reunião:

> *"Isto está lento. É preciso paralelizar com threads."*

Faz-se silêncio na sala. Toda a gente sabe o que vem a seguir: semanas a caçar *race conditions* fantasma que só acontecem às terças-feiras de lua cheia, bloqueios mútuos (*deadlocks*) e erros irreprodutíveis.

Em Ridgun, quando alguém diz *"é preciso paralelizar"*, basta antepor `||` às suas operações de lista (**`||map`** e **`||filter`**) ou colocar os seus cálculos num bloco paralelo `||` com setas `->` e ir tomar um café.

Porquê? Porque **quando as suas funções são puras e os seus dados são imutáveis por omissão, dois núcleos de CPU a trabalhar ao mesmo tempo jamais podem pisar os calcanhares um do outro**.

Vamos ver isto passo a passo.

---

## 7.1. Funções que recebem funções: `map`, `||map`, `filter`, `||filter` e `fold`

Em Ridgun uma função é mais um valor. Pode passá-la por parâmetro tal como passa o número `7`.

A linguagem traz de série os combinadores de coleções para transformar listas sem escrever uma única recursão manual, tanto em modo sequencial (`map`, `filter`, `fold`) como em modo paralelo multicore com o prefixo `||` (**`||map`**, **`||filter`**):

### 1. `map` (sequencial) e `||map` (paralelo multicore)
Suponha que tem uma função `pesado Int => Int` e uma lista com números:

```ridgun
pesado Int => Int
pesado x   =  (x * x) + (x * 3)

main => ()
main =
  dados = [1, 2, 3, 4, 5, 6, 7, 8]
  -- Sequencial estrito da esquerda para a direita:
  r1 = dados map pesado
  -- Paralelo multicore com o prefixo `||`:
  r2 = dados ||map pesado
  echo r1
  echo r2
```

- Com **`map`**, o Ridgun aplica a função elemento a elemento da esquerda para a direita na thread atual (ideal para listas pequenas ou funções com efeitos de entrada/saída ordenados).
- Com **`||map`**, o runtime do Ridgun distribui os elementos de `dados` pelas threads trabalhadoras do seu processador e reconstrói a lista final **exatamente pela mesma ordem**, garantindo que `xs ||map f == xs map f`.

### 2. `filter` (sequencial) e `||filter` (paralelo): Ficar apenas com os que cumprem uma condição
Passa-lhe uma função que devolva `Bool` (um *predicado*) e uma lista:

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

### 3. `fold`: Reduzir toda uma lista a um único resultado
Passa-lhe uma função combinadora de dois argumentos `(Acumulado Elemento => Acumulado)`, o valor inicial e a lista:

```ridgun
acumular produto Int Int => Int
acumular produto acc x   =  acc * x

main => ()
main =
  echo ([2, 3, 4, 5] fold (acumular produto) 1)  -- 1 * 2 * 3 * 4 * 5 = 120
```

### Como escrevo eu a minha própria função que receba outra função?
Muito fácil: na assinatura de tipos coloca a assinatura da função convidada entre parênteses `(Entrada => Saida)`:

```ridgun
executar duas vezes (A => A) A => A
executar duas vezes f        x =  f (f x)
```

### 4. Tubagens fluidas da esquerda para a direita (`->`) — O estilo 100% Ridgun!
Quando encadeia várias transformações (`map`, `filter`, `fold` ou as suas próprias funções e operadores `op ::`), aninhar parênteses da direita para a esquerda (`compact l (filter (map xs f) g)`) obriga-o a ler de dentro para fora.

No Ridgun, o **estilo idiomático recomendado (`2b`)** lê-se da esquerda para a direita com o operador de tubagem **`->`**, onde **o que vem da esquerda entra sempre como primeiro argumento** da função ou `op ::` seguinte:

```ridgun
-- Estilo idiomático recomendado no Ridgun (2b):
xs map (x => x * 2) -> filter (x => x > 10) -> fold (acc x => acc + x) 0 -> resultado

-- E se uma função devolver uma tupla, filtra-a com uma máscara e desempacota-se sozinha:
analisar pacote "v0.9.9" -> (+ _ _ +) -> combinar codigo -> resumo
```

Além disso, qualquer expressão com efeitos secundários (invocar o sistema) pode ficar sozinha na sua linha sem `echo` nem variáveis mudas `_ =`, ou terminar em `-> ()` se quiser descartar explicitamente o seu retorno.

Mas uma linha cujo valor ninguém usa tem de *fazer* alguma coisa. `report 3` sozinho numa linha, onde `report` só constrói um texto, calcularia o texto e deitá-lo-ia fora: essa linha não compila, nem com `-> ()`, e a mensagem diz-lhe para usar o valor (`echo (report 3)`, um nome) ou apagar a linha. Nunca marca nada: o próprio compilador sabe que funções agem (imprimem, leem ou escrevem fora do programa, escrevem um campo `mut` ou um tensor no lugar, chamam uma função que receberam, ou usam uma que o faz), tal como sabe que tipos têm um campo `mut`.

### 5. Fechos léxicos e funções anónimas (`(x => expr)`, `(acc x => expr)`)
Quando quiser passar uma função curta em linha ou capturar variáveis locais do âmbito atual (como um deslocamento, um prefixo ou uma sessão ativa) sem declarar uma função global auxiliar, usa um **fecho léxico** entre parênteses com **`=>`**:

```ridgun
fn :: processar com sessao => [Int]
      processar com sessao =
        base      = 10
        bonus     = 3
        somados   = [1, 2, 3] map (x => x + base)
        filtrados = [1, 2, 3, 4] filter (x => x >= bonus)
        total     = [1, 2, 3] fold (acc x => acc + x + bonus) 0
        pares     = [(1, 2), (3, 4)] map ((a b) => a + b + base)
        somados :: filtrados :: [total] :: pares
```

Cinco regras mantêm as lambdas limpas e sem ambiguidade:
- **Parênteses obrigatórios**: toda a lambda vai sempre entre parênteses `(... => ...)`.
- **Lambda sem parâmetros (`(=> expr)`)**: tal como `fn :: main => ()` não leva `()` antes de `=>`, uma lambda sem parâmetros escreve-se `(=> expr)` (e o seu tipo é `(=> Tipo)`), nunca `(() => expr)`.
- **Vários parâmetros face a tupla (`(a b => ...)` vs. `((a b) => ...)`)**: `(acc x => ...)` recebe dois parâmetros separados; `((a b) => ...)` recebe uma única tupla e desestrutura-a.
- **Corpo de várias linhas**: se colocar uma quebra de linha após `=>`, pode escrever um bloco indentado de vários passos antes do `)` de fecho:
  ```ridgun
  dobros = [1, 2, 3] map (x =>
    passo = x * 2
    passo + base
  )
  ```
- **Maiúsculas face a minúsculas**: `(Conn => Conn)` é um tipo de função (inicial maiúscula) e `(conn => conn)` é um valor lambda (inicial minúscula).

As variáveis capturadas (`base`, `bonus`) são empacotadas automaticamente com gestão determinística de memória (`RMM1`/`RMM2`), sem fugas e sem pausas de coletor de lixo.

---

## 7.2. A joia da coroa: Blocos `||` com `->` como Grafos Paralelos (DAGs)

É aqui que o Ridgun muda a sua forma de pensar.

Numa linguagem imperativa normal, quando escreve três linhas seguidas:
1. Primeiro executa-se a linha 1.
2. Depois a linha 2 (mesmo que não tenha nada a ver com a linha 1).
3. Depois a linha 3.

Isso é obrigar o computador a trabalhar com antolhos. Em Ridgun, quando usa barras paralelas **`||`** com setas **`->`** (sem necessidade de escrever nenhuma palavra-chave como `where`), não está a dar ordens sequenciais: está a desenhar um **Grafo Acíclico Dirigido (DAG)** que diz que cálculo alimenta que variável:

```ridgun
fib Int => Int
fib 0   =  0
fib 1   =  1
fib n   =  (fib (n - 1)) + (fib (n - 2))

fact Int => Int
fact 0   =  1
fact n   =  n * (fact (n - 1))

super calculo => Int
super calculo =  ramo_esquerdo + ramo_direito
  || fib 10 -> ramo_esquerdo
  || fact 6 -> ramo_direito
```

Leia em voz alta:
- *"Quero calcular `ramo_esquerdo + ramo_direito`, enquanto em paralelo (`||`) `fib 10` vai para `ramo_esquerdo` (`->`) e `fact 6` vai para `ramo_direito` (`->`)."*

### O que faz o `ridgunc` nos bastidores com as suas linhas `||`:
1. Olha para as setas `->` e monta a árvore de dependências (DAG).
2. **Caça ciclos estaticamente**: se por engano escrever `|| a + 1 -> b` e `|| b + 1 -> a`, o compilador diz-lhe na hora *"Alto lá! Há uma dependência circular"* e não o deixa compilar um bloqueio infinito.
3. Vê que `fib 10` e `fact 6` não dependem um do outro, pelo que têm luz verde para correr em paralelo antes de se somarem em `ramo_esquerdo + ramo_direito`.

Pode inclusive montar um pipeline de vários andares dentro do mesmo bloco `||` — seja no rodapé da expressão ou logo depois do `=` — e o compilador deduzirá sozinho que andares podem avançar ao mesmo tempo e quais têm de esperar:

```ridgun
balanco trimestral Int  => Int
balanco trimestral base =
  || base * 100                   -> vendas_brutas
  || base * 40                    -> custos_fixos
  || vendas_brutas - custos_fixos -> lucro_bruto
  lucro_bruto * 80 / 100
```

Repare na linha que se segue à última linha `||`: começa na coluna das linhas `||`, por isso fecha o bloco paralelo e é executada depois dele. Aqui `vendas_brutas` e `custos_fixos` arrancam em paralelo; quando ambos estão prontos calcula-se `lucro_bruto`, e finalmente devolve-se `lucro_bruto * 80 / 100`. Tudo sem um único `async`, `Future`, `Promise` nem `Mutex`.

### O que uma linha `||` não pode ler (e por que existe esta regra)

Uma linha `||` não tem um momento fixo: o compilador a calcula quando quer, entre o início do seu código e o seu primeiro uso. Por isso ela não pode ler nada que o seu próprio código altere, antes ou depois de usá-la: um tensor que você escreve, uma variável `mut`. Se ler, o compilador a recusa e pede que você a escreva como uma linha normal, na sua ordem:

```ridgun
st_(rax) = st_(rax) + 1
st_(rax) -> agora        -- linha normal: o código dela altera o que ela lê
```

Esta regra não é necessária para que o programa faça sentido: o compilador poderia dar à linha o valor do que ela lê no seu primeiro uso. Ela existe só para proteger você das suas próprias armadilhas. Sem ela, para saber que valor uma linha vê, você teria que seguir o fluxo do programa e ver se o primeiro uso dela vem antes ou depois de cada escrita. É o problema da avaliação preguiçosa do Haskell, e o Ridgun prefere que você leia o seu código de cima para baixo, sem surpresas.

O mundo de fora é outra coisa: o relógio, um arquivo ou a rede mudam sem que o seu programa faça nada. Uma linha `||` que o lê, ou que age sobre ele, faz isso no momento em que o programa precisa do valor dela, o seu primeiro uso, e assim vê o mundo como ele está nesse momento. Se outra parte do mesmo código também toca o mundo de fora e uma das duas o altera, a linha é escrita como uma linha normal.

Quando o programa precisa de várias linhas `||` no mesmo ponto, elas começam ao mesmo tempo. Em `a + b` os dois operandos são necessários: a ordem deles diz qual é qual, não qual vai primeiro. Assim, dois pedidos de 200 ms levam 200 ms juntos, não 400. Só espera a linha que precisa do valor de outra. Se a ordem importa para você, escreva linhas normais, uma embaixo da outra.

---

## 7.3. O atalho `||` sem nomes: Condutas paralelas que devolvem uma tupla

E se só quiser lançar dois ou três cálculos em paralelo e recolhê-los juntos numa tupla sem sequer inventar nomes de variáveis com `->`?

Usa `||` diretamente:

```ridgun
par paralelo Int => (Int, Int)
par paralelo n   =
  || fib n
  || fact n
```

Direto, visual e devolve a tupla `(fib n, fact n)`.

---

## 7.4. Quando quer o volante manual: o Modelo Nativo de Agentes (`agent`, `send ... to`, `receive from`)

O paralelismo automático de blocos `||` e `||map` cobre 90% dos casos. Mas quando está a programar um servidor persistente, sessões de utilizador com estado isolado, uma fila de trabalhos ou um pipeline produtor-consumidor, quer **agentes concorrentes com memória isolada e passagem de mensagens tipada**.

No Ridgun não é preciso inventar uma sintaxe estranha como `actor ::`: **qualquer função normal (`fn ::` ou `op ::`) transforma-se num agente concorrente numa única linha com `agent`**:

### 1. Agentes sem estado e com estado isolado (`agent`, `send ... to`, `receive from`, `ask ... to`, `stop`)
- `ag = agent (minha funcao)`: transforma uma função `M => R` num agente sem estado do tipo `Agent M R`.
- `ag = agent (funcao com estado) estado_inicial`: transforma uma função `S M => S` (ou `S M => S R`) num agente com estado isolado que recorda o seu estado mensagem após mensagem sem um único `Mutex`.
- `r = send msg to ag` (ou com vários argumentos: `r = send a b to ag`): envia uma mensagem tipada para a caixa de entrada do agente. O `send` dá um valor: o lugar (`r`, de tipo `Reply R`) onde estará a resposta a essa mensagem e a nenhuma outra. Se ninguém usar esse valor, a resposta é libertada quando o passo termina.
- `res = receive from r` (ou `try receive from r` sem bloquear): dá a resposta que está nesse lugar. A resposta fica lá: tomá-la duas vezes dá duas vezes o mesmo valor.
- `res = ask msg to ag`: envia e espera a resposta, o mesmo que `receive from (send msg to ag)`.
- `stop ag`: termina o agente e liberta o seu estado automaticamente através de `RMM1`/`RMM2`.

```ridgun
fn :: somar visita Int Int => Int
      somar visita acc n   =  acc + n

fn :: processar lote Int Int => Int
      processar lote id  t   =  (id * 100) + t

fn :: main => ()
      main =
        contador = agent (somar visita) 10
        r1 = send 5 to contador
        r2 = send 7 to contador
        v1 = receive from r1
        v2 = receive from r2
        stop contador

        trabalhador = agent (processar lote)
        r3 = send 3 25 to trabalhador
        lote = receive from r3
        stop trabalhador
        echo "Visitas:" v1 "->" v2 "| Lote:" lote
```

### 2. Escolha inteligente em tempo de compilação (*Green Threads* vs. Threads Reais do Kernel)
Uma pergunta habitual é: *"Os blocos `||`, `||map` e os agentes `agent` criam sempre threads do sistema operativo ou correm como tarefas leves?"*

Em Ridgun, **o compilador toma essa decisão por si analisando estaticamente cada função**:
- **Funções leves (`TierTrivial` / `StratInlineSequential`)**: Se a função que passa a `||`, `||map`, `||filter` ou `agent` tiver pouca profundidade (aritmética, formatação de cadeias, transição rápida de estado de uma sessão HTTP), aquecer threads do sistema operativo custaria mais do que o próprio cálculo. O compilador executa-a como um passo *green-thread* ultraleve sem sobrecarga de `SYS_clone`.
- **Cálculos pesados ou recursivos profundos (`TierDynamicRecursive` / `TierHeavyCPU`)**: Se a função tiver recursão profunda (como `fib` ou `fact`) ou álgebra de tensores (`einsum`, `hadamard`, `@`), o compilador gera automaticamente o despacho multinúcleo sobre **threads reais do kernel (`SYS_clone`)**, processando os ramos `||` ou a fila de mensagens do `agent` em paralelo real sobre todos os núcleos do seu CPU.

### 3. Esperar uma resposta com limite de tempo (`receive from timeout`)
`receive from timeout r n` espera a resposta do lugar `r` durante `n` milissegundos no máximo. Devolve um `Result T ReplyErr`: `Ok valor`, de imediato se a resposta já lá está; `Err Stopped`, assim que o agente é terminado antes de começar essa mensagem, porque a resposta nunca virá; ou `Err Timeout` se o tempo passar antes. (`receive from` e `ask` não podem dar nenhum erro: nesse caso o programa para e diz a linha.) O fio que espera dorme, e o lugar conserva a sua mensagem: pode recolher a resposta mais tarde. `ReplyErr` é uma união de tipos declarados (`type ReplyErr = Timeout | Stopped`), pelo que um `Result T ReplyErr` também serve onde se espera um `Result T AppErr`, com `type AppErr = ReplyErr | FileErr`.

```ridgun
fn :: dobro lento Int => Int
      dobro lento n =
        sys sleep ms 50 -> ()
        n * 2

fn :: main => ()
      main =
        ag = agent (dobro lento)
        r = send 21 to ag
        echo (receive from timeout r 5)
        echo (receive from r)
```

O Ridgun não tem canais: um valor passa-se com `send v to ag`, em que `ag` é um agente sumidouro ou um agente cujo passo faz o trabalho. Quem envia e tem de esperar usa `ask`, ou um sumidouro com `mailbox N block`.

### 4. Agentes sumidouro (*fire-and-forget* `agent sink`), e o agente único de um programa (`idem ::`)
Quando precisa de auditoria assíncrona, métricas ou rastreabilidade transversal sem poluir todas as assinaturas nem acumular respostas por ler numa fila de saída, o Ridgun oferece **agentes sumidouro (`agent sink`)** e **funções `idem ::`** (`agent dropped`, `agent flush`, `agent state`), além de descritores `Agent` partilháveis entre múltiplos trabalhadores. Uma função `idem ::` executa o seu corpo uma vez por cada argumentos diferentes: sem argumentos (`idem :: audit log => SinkAgent Int [Int]`) dá o mesmo agente a quem a chama, e as suas mensagens são tratadas quando `main` termina; com argumentos (`idem :: binomial Int Int => Int`) guarda o resultado de cada chamada.

E agora, aperte o cinto de segurança para o **Capítulo 08**, o grande final: **tensores com dimensões verificadas na compilação, regiões de memória determinísticas e programação de sistemas UNIX/POSIX**.
