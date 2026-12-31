# asm.ridgun: function reference

What every encoder shares: the items of a function (bytes and labels), one walk that places every label and writes every jump to a label, and the references to names it leaves to the link with their place and the number to add. Linear in the items.

## `lib/back/gen/asm.ridgun` (81 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `CodeItem` | 22 | An item of code: an instruction of the target, a label placed, or that what comes next is at the start of a line of code. |
| type `CodeRef` | 25 | What a reference reaches: a label of the function, or a name the link gives an address. |
| type `EncRef` | 28 | A reference in the bytes of one instruction: where its field starts, what it reaches, how it is written, the number added. |
| type `Encoded` | 31 | One instruction encoded: its bytes and its references. |
| type `NameRef` | 34 | A name a function refers to: where the field starts, the name, how it is written, the number added. |
| type `Assembled` | 37 | A function assembled: its bytes, the names it refers to, and what could not be written. |
| type `AsmWalk` | 40 | The state of the walk: the bytes so far (chunks), their length, the labels placed, the references. |
| `assembled` | 45 | The items of a function to its bytes: every label placed in one walk, every jump to a label written after it, every reference to a name left to the link. Linear in the items. |
| `code bytes` | 54 | The bytes of a walk: its chunks one after another, then each reference to a label in its field. Each byte is written once and each reference once; nothing is made for a byte. |
| `chunks put` | 62 | The chunks of a walk, each written after the one before it into bytes that hold them all. |
| `labels put` | 69 | Each reference to a label of a function written in its place. |
| `item placed` | 75 | One item added to the walk: its bytes, or the place of its label. |
| `is given here` | 87 | Whether what a reference names is in the function itself, where the assembler looks for it. |
| `label put` | 94 | The field of a reference to a label given how far the label, with the number added, is from the place of the field. One the field cannot hold is said (`ref lost`), and the function is refused. |
| `label away` | 100 | What a reference to a label that is placed writes of it. |
| `ref lost` | 109 | What is said of a reference inside the function that nothing gives, or that its field cannot hold: a label never placed or too far, a slot with no home. |
| `name ref of` | 117 | A reference to a name as the link takes it: its place, the name, the number to add. |

When you change a function, change its row.
