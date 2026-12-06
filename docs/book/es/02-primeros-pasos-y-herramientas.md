# Capítulo 02: Tus dos mejores amigos: `ridgunc` y `stable` (Cero archivos YAML, prometido)

Hay lenguajes cuyo compilador es maravilloso, pero cuyo sistema de proyectos parece diseñado por tu peor enemigo: que si un `Makefile` de 400 líneas con tabuladores invisibles, que si un `pom.xml` infinito, que si un `webpack.config.js` que deja de funcionar si lo miras fijo...

En Ridgun nos hicimos una promesa muy simple desde el primer día:

> *"Sólo habrá dos ejecutables en todo el ecosistema (`ridgunc` y `stable`), ambos estarán escritos en el propio Ridgun, y el archivo de configuración del proyecto (`build.ridgun`) será código Ridgun normal y corriente. Ni JSON, ni YAML, ni TOML, ni inventos raros."*

Vamos a ver cómo se usan.

---

## 2.1. `ridgunc`: El francotirador para archivos sueltos

Cuando tienes un único archivo `.ridgun` entre manos y quieres probar una idea rápida, analizar sus tipos o compilar un ejecutable, hablas directamente con **`ridgunc`**.

Sólo tiene 4 comandos que de verdad necesitas recordar:

```bash
# 1. "¿Compila esto o he metido la pata con algún tipo?"
ridgunc check experimento.ridgun

# 2. "¡Ejecútalo ya!" (Compila y corre de un tirón)
ridgunc run experimento.ridgun

# 3. "Hazme un binario nativo ELF64 listo para llevar"
ridgunc build experimento.ridgun -o mi-programa

# 4. "Compílame una librería reutilizable (.ridgunlib y .so ELF64 sin necesitar main)"
ridgunc build --lib utilidades.ridgun -o target/utilidades.ridgunlib
ridgunc build --so  utilidades.ridgun -o target/libutilidades.so
```

### El superpoder oculto de `ridgunc check`
Cuando lanzas `ridgunc check`, no solo te dice *"0 errores"*. También te chiva qué estrategia ha elegido el analizador estático para cada una de tus funciones:
- **`InlineSequential`**: *"Esta función es pequeñita y directa; la voy a ejecutar en línea sin meter sobrecoste de planificación"*.
- **`LazyStealableTask`**: *"Aquí hay recursión o un grafo paralelo `||`; la preparo para que otros núcleos de CPU puedan robar trabajo si hace falta"*.

### El bisturí de `ridgunc build` (Por qué tus binarios no pesan 20 MB)
Cuando ejecutas `ridgunc build`, el compilador no se limita a escupir todo el código de las librerías que hayas importado:
1. Empieza en tu función `main` y recorre el grafo de llamadas para ver **qué funciones usas de verdad**. Si importaste una librería enorme de 80 funciones pero solo llamas a 2, las otras 78 se descartan antes siquiera de tocar el ensamblador (*Tree-Shaking*).
2. Busca todas las funciones recursivas de cola y las convierte en bucles `loop` nativos que consumen **0 bytes de pila**.
3. Pasa el enlace final con optimización global (*fat LTO*) y limpia la basura de depuración DWARF para dejarte un binario compacto y afilado (~350 KB).

---

## 2.2. `stable`: Cuando tu proyecto crece y quieres orden

Un archivo suelto está genial para un script, pero en cuanto tienes varios módulos, librerías compartidas y tests, necesitas un director de orquesta. Ese es **`stable`**.

La estructura de carpetas de un proyecto Ridgun no tiene misterio:

```text
mi-super-herramienta/
├── build.ridgun              # El manifiesto del proyecto (¡es código Ridgun!)
├── src/
│   ├── main/
│   │   └── ridgun/
│   │       ├── lib/          # Tus módulos reutilizables (`import utilidades`)
│   │       └── app/
│   │           └── main.ridgun # Punto de entrada (`main => ()`)
│   └── test/
│       └── ridgun/           # Tus baterías de tests (`test *.ridgun`)
│           └── test todo.ridgun
└── target/                   # Donde aparecen los binarios compilados
```

---

## 2.3. `build.ridgun`: Un archivo de configuración que nunca te mentirá

¿Por qué nos negamos a usar YAML o TOML para configurar un proyecto Ridgun?
Porque en YAML te equivocas en dos espacios de indentación y no te enteras hasta que falla el despliegue. En cambio, como **`build.ridgun` es un archivo Ridgun**, tiene tipos estáticos, pasa por `stable check` y se alinea solo con `stable format`:

```ridgun
fn :: project name => String
      project name =  "mi-super-herramienta"

fn :: project version => String
      project version =  "0.1.0"

-- "exe" (ejecutable), "lib" (librería .ridgunlib + .so) o "both" (ambos)
fn :: project kind => String
      project kind =  "both"

-- Opcional: modo estricto (prohíbe '_' en nombres fn/op y exige retornos '=> Int Int')
fn :: strict mode => Bool
      strict mode =  True

fn :: main entry => String
      main entry =  "src/main/ridgun/app/main.ridgun"

fn :: source dir => String
      source dir =  "src/main/ridgun"

fn :: test dir => String
      test dir =  "src/test/ridgun"

fn :: target dir => String
      target dir =  "target"

fn :: dependencies => [String]
      dependencies =  []

fn :: plugins => [String]
      plugins =  []

fn :: task verificar todo => String
      task verificar todo =  "./bin/stable check && ./bin/stable test"
```

Si te equivocas al escribir un campo o un tipo, el propio compilador te avisa. Y fíjate en que todas las funciones de configuración usan **espacios naturales** (`project name`, `project kind`, `source dir`, `task verificar todo`) en lugar de guiones bajos.

---

## 2.4. Tu rutina diaria con `stable` (Los 4 fantásticos)

Cuando estás trabajando dentro de tu proyecto, tu día a día se reduce a cuatro comandos:

### 1. `stable format` — El fin de las discusiones de estilo en el equipo
```bash
stable format
```
¿Que tu compañero pone tres espacios antes del `=>` y tú pones uno? Da igual. Ejecutas `stable format` y en menos de un segundo deja **todos** los archivos `.ridgun` del repositorio alineados como una tabla suiza.

### 2. `stable check` — El radar instantáneo
```bash
stable check
```
Recorre todos los módulos de `src/main/ridgun/`, verifica tipos, constructores, aridades y dimensiones de tensores, y te da el veredicto módulo por módulo.

### 3. `stable test` — Dormir tranquilo por las noches
```bash
stable test
```
Busca todas las suites `src/test/ridgun/test *.ridgun`, las ejecuta y comprueba cada `assert equals` y `assert true`.

```ridgun
-- Ejemplo de src/test/ridgun/test mates.ridgun
import test

doble Int => Int
doble x   =  x * 2

main => ()
main =
  assert equals (doble 21) 42
  assert true ((doble 5) > 0)
```

### 4. `stable built` (y `stable clean`) — A producción
```bash
stable built
```
Compila todos los objetivos nativos en `target/`. Y si algún día quieres borrar `target/` y empezar limpio: `stable clean`.

---

## 2.5. Crear y usar Librerías Reutilizables (`.ridgunlib` y `.so` ELF64) y Plugins de `stable`

Una librería no tiene función `main => ()`: ofrece tipos (`type`, `expand type`), funciones (`fn ::`) y operadores (`op ::`) para que otros proyectos los importen.

### 1. Crear un proyecto de librería con `stable`
```bash
stable new --lib geometria
cd geometria
stable built lib
```
Al compilar en modo librería (`project kind = "lib"` o `stable built lib`), el compilador desactiva la poda desde `main` para conservar **todas** las funciones y tipos exportados, y genera dos artefactos en `target/`:
- **`target/geometria.ridgunlib`**: paquete autocontenido de librería Ridgun (con todas sus fuentes y dependencias internas resueltas), listo para importar desde cualquier otro proyecto con `import geometria` o `import "target/geometria.ridgunlib"`.
- **`target/libgeometria.so`**: biblioteca dinámica nativa ELF64 (`ET_DYN`, para `x86_64` o `arm64-linux`).

```ridgun
-- src/main/ridgun/lib/geometria.ridgun (¡Sin función main!)
type Punto = x: Int, y: Int

fn :: desplazar punto Punto Int Int => Punto
      desplazar punto p     dx  dy  =  Punto ((x p) + dx) ((y p) + dy)

fn :: coordenadas punto Punto => Int Int
      coordenadas punto p     =  (x p, y p)
```

### 2. ¿Cómo importo un módulo o librería desde otro archivo? (`import`)

Sin rutas relativas infernales tipo `../../../lib/cosas.ridgun`. Si tienes un módulo `src/main/ridgun/lib/geometria.ridgun` o un paquete `geometria.ridgunlib` (en `target/`, `lib/` o `.stable/deps/` tras ejecutar `stable deps`), en cualquier otro archivo escribes arriba del todo:

```ridgun
import geometria
```

Y listo: todas las funciones, operadores y tipos de `geometria` están disponibles como si estuvieran en tu propio archivo. Si varios módulos hacen `import geometria`, el cargador de Ridgun recuerda qué archivos canónicos ha leído ya y **solo lo incluye una vez**. Una librería ofrece sus propios nombres; lo que importa para su uso se queda dentro salvo que lo diga con `export` (ver Capítulo 06).

### 3. Extender `stable` con tareas (`fn :: task`) y plugins (`plugins/*.ridgun`)
¿Quieres añadir comandos propios para tu framework web, tus migraciones de base de datos o tu flujo de despliegue?
- **En `build.ridgun`**: declara cualquier función `fn :: task <palabras...> => String` (por ejemplo, `fn :: task levantar servidor => String`) y ejecútala con `stable levantar servidor`.
- **En `plugins/*.ridgun` o `.stable/plugins/*.ridgun`**: coloca módulos `.ridgun` que definan tareas `fn :: task ...` o su propio `fn :: main => ()`, o extiende el tipo abierto `expand type StableCommand` de `stable`. Ejecuta `stable tasks` y `stable plugins` para inspeccionarlos en cualquier momento.

### 4. El modo estricto opcional (`--strict` y `strict mode = True`)
Por defecto, ni `ridgunc` ni los proyectos nuevos creados con `stable new` o `stable init` activan el modo estricto. Sin embargo, cuando quieras garantizar en tu propio proyecto que todo el equipo siga al 100% la convención canónica de espacios naturales de Ridgun, puedes pasar `--strict` a `ridgunc` (`ridgunc check --strict`, `ridgunc build --strict`) o declarar `strict mode = True` en tu `build.ridgun`. El modo estricto convierte en **error de compilación**:
1. Cualquier guion bajo `_` dentro del nombre de una declaración `fn ::` u `op ::` (debiendo escribirse `fn :: calcular total`, nunca `fn :: calcular_total`; las variables locales y campos de registros sí pueden usar `_`).
2. Cualquier tipo de salida múltiple escrito con paréntesis o comas tras `=>` (debiendo escribirse `=> Int Int` o `=> RToken [RToken]`, nunca `=> (Int, Int)`).
3. Una línea que llama a una función, descarta el valor que da (uno que no es `()`) y no lo dice: escribe `save row 3 -> ()` cuando solo quieres lo que hace `save row` (Capítulo 07).
4. Un bloque de guardas o de alternativas cuya única línea es `| otherwise => e`: siempre da `e`, así que escribe `e` (Capítulo 04).

---

## 2.6. El Ecosistema de Librerías Estándar y Criptográficas (`ridgun-libs`)

Ridgun cuenta con una suite oficial de **38 librerías puras** (`ridgun-libs`), compiladas como paquetes `.ridgunlib` y bibliotecas dinámicas `.so` ELF64 listas para importar con `import <nombre>`:

| Familia | Librerías (`import ...`) | Qué aportan a tus proyectos |
|---|---|---|
| **1. Texto, Formatos y Plantillas** | `str`, `fmt`, `regex`, `diff`, `template`, `json`, `csv`, `ini`, `codec`, `locale` | Manipulación avanzada de cadenas, formateo tabular, expresiones regulares Thompson NFA, diferencias Myers (`diff`), plantillas sin lógica, parsers/serializadores `json`/`csv`/`ini` y codificación hexadecimal/Base64 (`codec`). |
| **2. Colecciones, Matemáticas y Álgebra Tensorial** | `list`, `btree`, `math`, `tensor`, `linalg`, `hashmap` | Operaciones funcionales sobre listas, árboles B ordenados en memoria (`btree`), aritmética avanzada (`math`), vistas y constructores de tensores tipados (`tensor`) y descomposición/álgebra lineal (`linalg`). |
| **3. Sistema Operativo, Archivos y CLI** | `posix`, `io`, `path`, `glob`, `cli`, `time`, `log`, `uuid`, `test` | Descriptores y señales POSIX (`posix`), E/S con `with timeout` (`io`), rutas y patrones (`path`, `glob`), argumentos CLI tipados (`cli`), relojes monotónicos (`time`), logging estructurado (`log`), RFC 4122 `uuid` y aserciones (`test`). |
| **4. Criptografía y Seguridad** | `crypto`, `argon2id`, `jwt`, `hash`, `tls` | SHA-256 binario directo (`sha256 raw` / `sha256 bytes` en 32 bytes crudos), HMAC-SHA-256, PBKDF2-HMAC-SHA-256, HKDF, ChaCha20-Poly1305 AEAD (`crypto`), hashing de contraseñas RFC 9106 `argon2id` sobre `Tensor[U64 * 8 * 16]` con permutación BlaMka sin alojar tuplas en el heap (`argon2id`), y tokens firmados (`jwt`). |
| **5. Redes, Protocolos y Agentes** | `socket`, `http`, `ws`, `agent`, `pool`, `net_agent`, `mail`, `ai` | Sockets TCP/UDP POSIX (`socket`), cliente/servidor HTTP/1.1 (`http`), WebSockets RFC 6455 (`ws`), supervisores de agentes (`agent`), pools de trabajadores (`pool`) y servidores reactivos orientados a agentes (`net_agent`). |

Ahora que tienes la caja de herramientas y las librerías controladas, pasemos al **Capítulo 03** para dominar las funciones con espacios naturales, las firmas de tipos y los bloques.
