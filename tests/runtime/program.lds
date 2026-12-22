/* An executable of the runtime alone, cut as the compiler cuts one (FR-COMP-049): code, what is only read,
   what a run writes, each from a page of its own, and a stack that is not run. */
ENTRY(_start)
PHDRS {
  code PT_LOAD FILEHDR PHDRS FLAGS(5);
  constants PT_LOAD FLAGS(4);
  data PT_LOAD FLAGS(6);
  stack PT_GNU_STACK FLAGS(6);
}
SECTIONS {
  . = 0x400000 + SIZEOF_HEADERS;
  .text : ALIGN(16) { *(.text .text.*) } :code
  .rodata : ALIGN(4096) { *(.rodata .rodata.*) } :constants
  .data : ALIGN(4096) { *(.data .data.*) } :data
  .bss : ALIGN(16) { *(.bss .bss.* COMMON) } :data
  /DISCARD/ : { *(.note*) *(.eh_frame*) *(.comment*) }
}
