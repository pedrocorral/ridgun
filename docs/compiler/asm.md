# asm.ridgun: function reference

What every encoder shares: the items of a function (bytes and labels), one walk that places every label and writes every jump to a label, and the references to names it leaves to the link with their place and the number to add. Linear in the items.

## `lib/back/gen/asm.ridgun` (81 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `CodeItem` | 19 | An item of code: an instruction of the target, or a label placed. |
| type `CodeRef` | 22 | What a reference reaches: a label of the function, or a name the link gives an address. |
| type `EncRef` | 26 | A reference in the bytes of one instruction: where its four bytes start, what it reaches, the number added. |
| type `Encoded` | 29 | One instruction encoded: its bytes and its references. |
| type `NameRef` | 32 | A name a function refers to: where the four bytes start, the name, the number added. |
| type `Assembled` | 35 | A function assembled: its bytes, the names it refers to, and what could not be written. |
| type `AsmWalk` | 38 | The state of the walk: the bytes so far (chunks), their length, the labels placed, the references. |
| `assembled` | 40 | The items of a function to its bytes: every label placed in one walk, every jump to a label written after it, every reference to a name left to the link. Linear in the items. |
| `byte left` | 51 | A byte of the code as it ends: the one written over it, or itself. |
| `item placed` | 56 | One item added to the walk: its bytes, or the place of its label. |
| `is given here` | 65 | Whether what a reference names is in the function itself, where the assembler looks for it. |
| `label written` | 73 | The four bytes of a reference to a label: the label's place, plus the number added, less the place of the bytes; a reference by name is left to the link. |
| `ref lost` | 83 | What is said of a reference inside the function that nothing gives: a label never placed, a slot with no home. |
| `name ref of` | 90 | A reference to a name as the link takes it: its place, the name, the number to add. |

When you change a function, change its row.
