# asm.ridgun: function reference

What every encoder shares: the items of a function (bytes and labels), one walk that places every label and writes every jump to a label, and the references to names it leaves to the link with their place and the number to add. Linear in the items.

## `lib/back/gen/asm.ridgun` (81 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `CodeItem` | 20 | An item of code: an instruction of the target, or a label placed. |
| type `CodeRef` | 23 | What a reference reaches: a label of the function, or a name the link gives an address. |
| type `EncRef` | 27 | A reference in the bytes of one instruction: where its four bytes start, what it reaches, the number added. |
| type `Encoded` | 30 | One instruction encoded: its bytes and its references. |
| type `NameRef` | 33 | A name a function refers to: where the four bytes start, the name, the number added. |
| type `Assembled` | 36 | A function assembled: its bytes, the names it refers to, and what could not be written. |
| type `AsmWalk` | 39 | The state of the walk: the bytes so far (chunks), their length, the labels placed, the references. |
| `assembled` | 43 | The items of a function to its bytes: every label placed in one walk, every jump to a label written after it, every reference to a name left to the link. Linear in the items. |
| `code bytes` | 52 | The bytes of a walk: its chunks one after another, then each reference to a label over the four bytes kept for it. Each byte is written once and each reference once; nothing is made for a byte. |
| `chunks put` | 60 | The chunks of a walk, each written after the one before it into bytes that hold them all. |
| `labels put` | 67 | Each reference to a label of a function written in its place. |
| `item placed` | 73 | One item added to the walk: its bytes, or the place of its label. |
| `is given here` | 82 | Whether what a reference names is in the function itself, where the assembler looks for it. |
| `label put` | 90 | The four bytes of a reference to a label: the label's place, plus the number added, less the place of the bytes. |
| `ref lost` | 100 | What is said of a reference inside the function that nothing gives: a label never placed, a slot with no home. |
| `name ref of` | 107 | A reference to a name as the link takes it: its place, the name, the number to add. |

When you change a function, change its row.
