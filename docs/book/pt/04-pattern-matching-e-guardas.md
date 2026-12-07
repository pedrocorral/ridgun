# Capítulo 04: Adeus ao `if/else`, adeus ao `while` (Pattern Matching, Guardas e TCO)

Quando conta a alguém que em Ridgun **não existe a palavra-chave `if`, nem `else`, nem `switch`, nem `for`, nem `while`**, a pessoa costuma olhar para si como se lhe tivesse dito que vai construir uma casa sem martelo nem pregos:

> *"Como assim não há `if` nem `while`? E como raio tomo uma decisão ou percorro um milhão de dados?"*

Pois acontece que `if/else` e `while` são ferramentas bastante toscas herdadas de como funcionavam os saltos (`GOTO`) nos anos 50. Em Ridgun substituímo-los por três peças que encaixam como uma luva:
1. ***Pattern Matching*** (quando decide segundo a **forma ou valor exato** do dado).
2. **Guardas booleanas `|`** (quando decide segundo uma **condição ou intervalo**).
3. **Recursão de cauda com TCO** (que o compilador converte por baixo num ciclo `loop` nativo ultrarrápido).

Vamos vê-las em ação.

---

## 4.1. *Pattern Matching*: Quando o argumento já lhe dá a resposta

No capítulo anterior já vimos uma amostra. Em vez de receber uma variável genérica `x` e abrir dentro da função cinco `if (x == ...)`, em Ridgun coloca os casos diretamente à porta de entrada da função:

```ridgun
codigo http Int => String
codigo http 200 =  "OK: Tudo correu sobre rodas"
codigo http 301 =  "Movido permanentemente"
codigo http 404 =  "Não encontrado (já procuraste debaixo do sofá?)"
codigo http 500 =  "Fogo no servidor"
codigo http n   =  "Código desconhecido: {n}"
```

O Ridgun testa as linhas **de cima para baixo**:
- Se entrar `404`, salta direto para a terceira linha.
- Se entrar `418`, nenhuma das quatro primeiras linhas coincide, pelo que cai na última (`n`), que apanha qualquer inteiro e lhe dá o nome `n` para que o possa imprimir.
- E se no último caso nem sequer lhe importar que número era? Põe um sublinhado `_` (*wildcard*) e esquece: `codigo http _ = "Outro código"`.

---

## 4.2. Guardas booleanas (`|`): O seu bisturi para intervalos, variáveis condicionais e árvores de decisão

*"Certo, o pattern matching é ótimo quando procuro o `200` ou o `404`. Mas o que faço se quiser verificar se `nota >= 5` ou se `idade > 18 and idade < 65`? Não vou escrever 47 linhas com todos os números de 18 a 65!"*

Claro que não! Para isso existem as **guardas (`|`)**.

Quando o resultado depende de uma desigualdade ou de uma combinação lógica, depois do `=` da função (ou de qualquer variável local) abre uma escada de barras verticais `|`:

```ridgun
classificar Int  => String
classificar nota =
  | nota < 0   => "Nota impossível (pontos negativos?)"
  | nota < 5   => "Reprovado"
  | nota < 7   => "Suficiente"
  | nota < 9   => "Bom"
  | nota <= 10 => "Excelente"
  | otherwise  => "Ultrapassaste a escala"
```

Repare bem:
- O sinal `=` do cabeçalho (`classificar nota =`) alinha-se debaixo de `=>` tal como em qualquer outra função.
- Por baixo lê-se de cima para baixo tal como uma tabela de preços: cada linha `| condicao => resultado` é verificada por ordem. Assim que uma dá `True`, devolve esse resultado e acabou.
- No final põe **`| otherwise => ...`**, que significa literalmente *"em qualquer outro caso"*. Todo o bloco de guardas termina com ele: um bloco sem `otherwise` não compila, e a mensagem diz o nome da função. Assim nenhum caminho fica sem valor.
- `otherwise` é a única linha que apanha tudo: `| _ =>` não compila. E com `--strict`, um bloco cuja única linha é `| otherwise => e` também não compila: dá sempre `e`, por isso escreva `e`.

### Lógica booleana em minúsculas claras (`and`, `or`, `xor`, `not`)
Já reparou que muitas linguagens usam `|` para bits, `||` para booleanos, `!` para negar... e quando lê uma condição complexa parece que um gato caminhou sobre o teclado (`if (!a && (b || c))`)?

Em Ridgun, como `|` já é o símbolo sagrado das guardas e dos tipos algébricos, e `||` é o operador de paralelismo, **os operadores booleanos escrevem-se com palavras claras em minúsculas**:

- **`and`**: cumprem-se as duas coisas com avaliação em curto-circuito (`idade >= 18 and tem_carta`).
- **`or`**: cumpre-se pelo menos uma com avaliação em curto-circuito (`dia == "sabado" or dia == "domingo"`).
- **`xor`**: cumpre-se uma ou outra, mas não as duas ao mesmo tempo.
- **`not`**: inverte o booleano (`not (esta vazio texto)`).
- **`<`, `>`, `<=`, `>=`**: comparam tanto números (`Int`, `Float`) como cadeias **`String` em ordem lexicográfica UTF-8** (`"alfa" < "beta"`).

Veja como fica limpo o clássico problema dos anos bissextos:

```ridgun
e bissexto Int => Bool
e bissexto a =
  | (a % 400) == 0                  => True
  | (a % 4) == 0 and (a % 100) != 0 => True
  | otherwise                       => False
```

Zero símbolos crípticos. Alguém que não conhece Ridgun lê isto e entende à primeira.

### Variáveis locais condicionais (`x =` + `|`)
Como em Ridgun todo o `=` segue a mesma regra, **também pode usar `|` para atribuir uma variável local** sem ter de criar uma função auxiliar à parte:

```ridgun
preco bilhete Int  Bool               => Int
preco bilhete base e_familia_numerosa =
  desconto =
    | e_familia_numerosa => 20
    | base > 100         => 10
    | otherwise          => 0
  base - (base * desconto / 100)
```

### Árvores de decisão aninhadas: a coluna fecha cada nível
*"E se dentro de um ramo `| cond =>` ou `| otherwise =>` eu quiser abrir outra subárvore de guardas `|` de 3 ou 4 níveis de profundidade e depois voltar a um nível superior?"*

Pode aninhar `|` dentro de `|` tantos níveis quantos quiser, e nunca escreve uma marca para fechar um nível. A *coluna* de uma linha é a posição do seu primeiro carácter que não é um espaço. A coluna diz a que pertence cada linha:
- Uma lista de opções (as linhas `|` de um nível) pertence à linha onde está o seu primeiro `|`.
- Uma linha mais à direita do que essa linha faz parte da opção atual: o seu resultado, uma linha do seu bloco ou uma lista aninhada.
- Uma linha `|` na coluna da lista é a opção seguinte dessa lista.
- Qualquer outra linha nessa coluna, ou mais à esquerda, fecha a lista. Uma linha mais à esquerda pode fechar vários níveis de uma vez.

```ridgun
encaminhar pedido Int    Int   Bool     Bool    Int        Int      => Int
encaminhar pedido metodo papel assinado e_admin tamanho_kb limitado =
  | metodo == 0 =>
    | tamanho_kb == 0 => 204
    | otherwise       => 200
  | metodo == 1 =>
    | not assinado => 401
    | otherwise =>
      -- Nível 2: pedido POST assinado
      | limitado > 0 =>
        -- Nível 3: controlo de rate-limit
        | e_admin =>
          -- Nível 4: exceção para administradores
          | tamanho_kb > 10000 => 413
          | otherwise          => 202
        | otherwise => 429
      | tamanho_kb > 1000 =>
        -- Outra vez Nível 3: a linha de cima está na coluna do Nível 2, por isso fechou os Níveis 3 e 4
        | papel >= 2 and e_admin => 201
        | otherwise              => 413
      | otherwise => 201
  | otherwise => 405
```

Repare como é limpo:
- A segunda opção do primeiro nível começa na coluna da primeira, por isso é a opção seguinte da lista exterior: a lista aninhada de cima terminou.
- A última linha, `| otherwise => 405`, começa mais à esquerda do que todas as listas aninhadas, por isso fecha-as e é a última opção da lista exterior.

A mesma regra serve para uma opção cujo resultado é um bloco de várias linhas, e para uma instrução depois da lista:

```ridgun
envio Int  Bool    => Int
envio peso urgente =
  custo =
    | urgente =>
        base = peso * 3
        base + 10
    | otherwise => peso * 2
  custo + 1
```

- `| otherwise =>` começa na coluna de `| urgente =>`, por isso é a opção seguinte: o bloco de cima terminou.
- `custo + 1` começa mais à esquerda do que as linhas `|`, por isso fecha a lista. É executada quando `custo` já tem o seu valor.
- Quando o resultado de uma opção está na linha seguinte, essa linha tem de começar mais à direita do que a linha do `=>`. Se não, o programa não compila, e a mensagem diz porquê.
- As guardas também podem vir depois das instruções de um bloco: uma linha `|` mais à direita do que a linha que abre o bloco começa uma lista dentro desse bloco.

### Blocos de várias linhas dentro de uma guarda (`| cond =>` + bloco indentado)
Tal como depois do `=` de uma função normal pode abrir um bloco indentado de várias linhas, **depois do `=` de qualquer guarda `| cond =>` ou `| otherwise =>` também pode fazer uma quebra de linha e abrir um bloco sequencial**:

```ridgun
ajustar janela Int Int    => Int
ajustar janela idx limite =
  | idx >= limite =>
      topo = limite - 1
      escalado = topo * 2
      escalado + 10
  | otherwise =>
      seguinte = idx + 1
      seguinte * 2
```

Cada ramo da guarda tem o seu próprio bloco local limpo e a sua última linha é o valor que esse ramo devolve.

---


### Escolher por padrão onde estás: `valor ->` e alternativas
As cláusulas de uma função escolhem por padrão. Se quiseres escolher mesmo onde está o valor, até dentro de `main`, deixa o valor fluir com `->` para umas *alternativas*: uma `| padrão => resultado` por linha. O mesmo `=>` que fecha uma guarda fecha uma alternativa.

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

- Depois de `e ->`, cada linha `|` é um padrão, não uma condição. `Some n` não precisa de parênteses, e `n` fica ligado no seu resultado.
- A primeira alternativa que encaixa dá o valor. `| otherwise =>` encaixa com tudo, por isso é a última alternativa. Se nenhuma encaixar, o programa pára com o erro de que nenhuma cláusula encaixa.
- Uma alternativa cujo padrão é um nome, `| v => v`, ou um tuplo de nomes e `_`, sem condição, também encaixa com tudo, e guarda o valor no seu nome, coisa que `otherwise` não pode.
- Um resultado pode ser um bloco nas linhas de baixo. As alternativas terminam na primeira linha que não começa mais à direita do que as suas linhas `|`: acima, `echo ([Some 1, Nothing] …` fecha as alternativas de `t_(1)`.
- As alternativas entre parênteses, `(| … )`, são uma função: um passo de um pipeline, ou a função que dás a `map` ou a `filter`. Podem usar os nomes à sua volta.

---

## 4.3. "Sem `while`? E não vai rebentar a pilha se eu percorrer um ficheiro grande?"

Falemos do elefante na sala.

Se vem de Python, Java ou JavaScript, ensinaram-lhe desde pequenino que *"a recursão é elegante no quadro da universidade, mas no mundo real transborda a pilha (`StackOverflowError`) às 1.000 voltas; use um ciclo `while`"*.

Isso é verdade em linguagens que **não** otimizam as chamadas de cauda. Mas numa linguagem funcional de sistemas como o Ridgun, **uma recursão de cauda É um ciclo `while` disfarçado de função pura**.

### Que diferença há entre uma recursão normal e uma recursão de cauda?
Repare nestas duas funções que contam para trás desde `n` até `0` somando os números:

```ridgun
-- Versão A: Recursão NORMAL (deixa trabalho pendente para o regresso)
somar lento Int => Int
somar lento 0   =  0
somar lento n   =  n + (somar lento (n - 1))

-- Versão B: Recursão DE CAUDA (leva a conta em dia em `acumulado`)
somar rapido loop Int Int       => Int
somar rapido loop 0   acumulado =  acumulado
somar rapido loop n   acumulado =  somar rapido loop (n - 1) (acumulado + n)
```

- Na **Versão A**, antes de poder somar `n + ...`, a função tem de esperar que termine `somar lento (n - 1)`. Isso obriga o computador a guardar `n` na pilha em cada passo.
- Na **Versão B**, a chamada a `somar rapido loop` **é a última coisa que acontece na linha**. Não fica nada pendente atrás dela. Já lhe passa a soma atualizada em `acumulado + n`.

### O truque de magia do `ridgunc` (TCO: *Tail-Call Optimization*)
Quando o `ridgunc` compila `somar rapido loop`, vê que a função se chama a si mesma no final da cláusula e diz:

> *"Para que vou criar um novo registo de pilha se o atual já não serve para nada? Vou sobrescrever `n` com `n - 1`, sobrescrever `acumulado` com `acumulado + n` e saltar para o princípio com um `loop { ... continue; }` nativo."*

Resultado:
1. Pode chamar `somar rapido loop 100_000_000 0` (cem milhões de voltas) e **gastará exatamente 0 bytes extra de pilha**.
2. É tão rápido quanto um ciclo `while` escrito à mão em Rust ou C, mas sem ter tido de declarar uma única variável mutável no seu código Ridgun.

---

## 4.4. O padrão mestre que usará em todo o programa Ridgun

Sempre que noutra linguagem pensaria *"vou fazer um ciclo `while` com um índice `i` e um acumulador"*, em Ridgun escreve um par de funções como este (a função principal limpa e a sua ajudante `_loop` de cauda):

```ridgun
procurar caracter loop String Int Int Int       => Int
procurar caracter loop texto  pos fim procurado =
  | pos >= fim                           => -1
  | (str char at texto pos) == procurado => pos
  | otherwise                            => procurar caracter loop texto (pos + 1) fim procurado

procurar caracter String Int       => Int
procurar caracter texto  procurado =  procurar caracter loop texto 0 (str len texto) procurado
```

Repare nas três guardas de `procurar caracter loop`:
1. Cheguei ao fim (`pos >= fim`)? Devolvo `-1` (fim do ciclo).
2. Encontrei o carácter em `pos`? Devolvo `pos` (fim do ciclo).
3. Não é este? Passo ao seguinte (`pos + 1`) com uma chamada de cauda (que o compilador converte em `continue;`).

Limpo, impossível de ter *bugs* de variáveis globais atropeladas e rápido como um raio.

No **Capítulo 05** vamos pôr as mãos na massa com as coleções de dados: **listas, tuplas, funções que aceitam infinitos argumentos (`...`) e as máscaras de sequências ao estilo J/APL**.
