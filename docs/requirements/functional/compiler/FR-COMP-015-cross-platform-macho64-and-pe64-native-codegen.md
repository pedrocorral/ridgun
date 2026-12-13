---
id: FR-COMP-015
title: Cross-Platform Native Code Generation for macOS Mach-O 64 and Windows PE32+ (.exe) with Self-Contained Toolchain Support
type: functional
domain: compiler
status: approved
priority: must
created: 2026-11-06
updated: 2026-12-13
depends_on:
  - FR-COMP-004
  - FR-COMP-006
  - FR-COMP-007
related: [ADR-0007, ADR-0008, ADR-0011]
verified_by: [TS-COMP-015]
---
# FR-COMP-015 — Native files for macOS (`Mach-O 64`) and Windows (`PE32+`), with no outside tool

Until 2026-12-13 this text named the source files of the compiler that write each format. It now
says what is built, for which target, and what the file holds (ADR-0048).

## Statement
The compiler `ridgunc` and the build tool `stable` build standalone native files for **macOS
(`Mach-O 64`)** and **Windows (`PE32+` / `PE64` `.exe`)** as well as for Linux `ELF64`, from any
of these systems, and all of it in pure Ridgun. So `ridgunc`, `stable`, `omni` and the
applications and libraries of a user are built and given out as native files that depend on
nothing else, on Linux, macOS and Windows.

1. **`--target` for several systems in `ridgunc build` and `stable built`.**
   - `ridgunc build [--target <target>] <entry.ridgun> -o <out>` and
     `ridgunc build --so [--target <target>] <lib.ridgun> -o <out>` take these targets:
     - `x86_64-linux` (the default on Linux `x86_64`): `ELF64`, `EM_X86_64 = 62`, an executable.
       No shared library: `--so` for a Linux target stops with a message (ADR-0016,
       FR-COMP-006 point 1).
     - `arm64-linux` / `aarch64-linux`: `ELF64`, `EM_AARCH64 = 183`, an executable. No shared
       library, as above.
     - `x86_64-macos` / `macos-x86_64`: **macOS 64-bit `Mach-O`**, `MH_MAGIC_64 = 0xFEEDFACF`,
       `CPU_TYPE_X86_64 = 0x01000007`, an executable and a `.dylib` dynamic library.
     - `arm64-macos` / `macos-arm64` / `aarch64-macos`: **macOS Apple Silicon 64-bit `Mach-O`**,
       `MH_MAGIC_64 = 0xFEEDFACF`, `CPU_TYPE_ARM64 = 0x0100000C`, an executable and a `.dylib`
       dynamic library. The file holds an ad-hoc signature inside it (`LC_CODE_SIGNATURE`, a
       `CS_CodeDirectory` superblob with SHA-256).
     - `x86_64-windows` / `windows-x86_64` / `win64`: **Windows 64-bit `PE32+`**, `MZ` +
       `PE\0\0`, `IMAGE_FILE_MACHINE_AMD64 = 0x8664`, Optional Header `0x020B`, an `.exe`
       executable and a `.dll` dynamic library.
     - `arm64-windows` / `windows-arm64`: **Windows ARM64 `PE32+`**,
       `IMAGE_FILE_MACHINE_ARM64 = 0xAA64`, an `.exe` executable and a `.dll` dynamic library.
     - **Limit of the installed compiler** (checked on 1.1.68): a build for a macOS target stops
       with a message, for the reason given in "Known gaps" below.
   - `stable built [--target <target>]` and `stable built all-targets` build the executables of
     a project for the target or targets asked. They need no outside C or Rust compiler.
   - Without `--target`, `ridgunc build` and `ridgunc run` build for the host the compiler runs
     on: `ridgunc.exe` on Windows builds an `x86_64-windows` `.exe`, and `ridgunc run` on Windows
     names its program `.exe`. The host is the system that `sys os` gives.
   - `ridgunc build --quiet` (also with `--lib` and `--so`, and `check --quiet`) prints nothing
     when it succeeds; errors are still printed. `stable` uses it, so it never sends the output
     of the compiler through a shell.

2. **`Mach-O 64` and `PE32+` files, written in pure Ridgun.**
   - A Mach-O file holds:
     - valid 64-bit Mach-O headers (`MH_EXECUTE = 2` and `MH_DYLIB = 6`);
     - the load commands: `LC_SEGMENT_64` for `__PAGEZERO`, `__TEXT` with `__text`/`__rodata`,
       `__DATA`, `LC_MAIN` / `LC_UNIXTHREAD`, `LC_LOAD_DYLINKER`, `LC_LOAD_DYLIB` for
       `/usr/lib/libSystem.B.dylib`, `LC_SYMTAB`, `LC_DYSYMTAB`;
     - the constants of the target, known at build time: `sys os => MacOS` /
       `sys arch => X86_64 | Arm64`;
     - the system calls in the BSD/Darwin form (`0x2000000 | nr` on `x86_64`, and `x16` +
       `svc #0x80` on `arm64`);
     - an ad-hoc signature that is the same for the same file: `LC_CODE_SIGNATURE` superblobs
       (`CSMAGIC_EMBEDDED_SIGNATURE = 0xFADE0CC0`, `CSMAGIC_CODEDIRECTORY = 0xFADE0C02`) with
       the SHA-256 hash of each page of 4096 bytes.
   - A PE file is a valid 64-bit PE32+ image. It holds:
     - a DOS `MZ` header at `0x00`, whose `e_lfanew` points to `PE\0\0`;
     - a COFF header of 20 bytes;
     - a PE32+ Optional Header of 240 bytes, `0x020B`, with `ImageBase = 0x400000` and
       `Subsystem = IMAGE_SUBSYSTEM_WINDOWS_CUI = 3`;
     - an Import Directory and an Import Address Table;
     - the constants of the target, known at build time: `sys os => Windows` /
       `sys arch => X86_64 | Arm64`.
   - **x86_64 Windows system layer (`ADR-0007`, `docs/etc/runtime_windows.md`):** an
     `x86_64-windows` image contains no `syscall` instruction. Each one in the runtime and in the
     generated code becomes `ud2`, and a layer in the section `.rgsys` does the Linux call it
     stands for with `KERNEL32.dll` (plus `WaitOnAddress` / `WakeByAddress*` from
     `api-ms-win-core-synch-l1-2-0.dll`, `SystemFunction036` from `ADVAPI32.dll` and Winsock from
     `WS2_32.dll`). The image carries the Windows build of the runtime extension, whose calls go
     straight to the layer without a trap, except `clone`, `fork`, `vfork`, `execve` and `exit`
     (ADR-0008). The layer covers at least what `ridgunc`, `stable` and `omni` use:
     - the command line (`cli args`, UTF-8) and the environment;
     - files and folders: open, read, write, seek, stat, list, create, rename, remove, the
       working folder;
     - processes: start a program or a shell command (`/bin/sh -c` runs `sh.exe` from `PATH` or
       Git for Windows, else `cmd.exe /c`), wait for its exit code, pipes;
     - memory, clocks, sleep, threads (`clone`, `futex`) and random bytes.
   - The page-0 variables of the runtime (`0x158..0x178`, `0xF00..0x1000`) stay outside the PE
     headers, which start at `0x400`.

3. **A build with no outside tool; libraries installed for every project (`~/.omni/lib` and
   `~/.local/lib/ridgun`).**
   - When `/usr/bin/opt`, `/usr/bin/llc` or `/usr/bin/ld` is not on the host machine (or when the
     target is not the host), `ridgunc` writes the native file itself, with its own encoders of
     machine code in pure Ridgun (x86-64, ARM64, Mach-O, PE). It then depends on no outside tool.
   - Outside a project, `ridgunc` looks for an imported library in `.stable/deps/`, `target/`,
     `src/main/ridgun/lib/`, `~/.omni/lib/` and `~/.local/lib/ridgun/`. So a `ridgunc` or a
     `stable` downloaded alone finds the standard libraries that `omni setup` installed, for a
     file that stands alone. Inside a project (a folder with a `build.ridgun`) only the packages
     the project declares are seen, and the two home folders are not looked into (FR-COMP-029).

## Rationale
A developer on Linux, macOS (Intel and Apple Silicon) or Windows downloads `omni`, `ridgunc` and
`stable`, and builds and runs Ridgun programs at once, without installing Xcode, LLVM, Visual
Studio, MinGW or Rust. For that, `ridgunc` must write standalone `Mach-O 64` and `PE32+` files
itself, in pure Ridgun, and must find the `.ridgunlib` libraries that `omni` installed for every
project.

## Acceptance Criteria
1. **AC-1 (macOS `Mach-O 64` files for `x86_64-macos` and `arm64-macos`)**: given a Ridgun
   program or library, `ridgunc build --target x86_64-macos` or
   `ridgunc build --target arm64-macos` (with `--so` for a `.dylib`) writes a valid 64-bit
   `Mach-O` file. It starts with `0xCF, 0xFA, 0xED, 0xFE` (`MH_MAGIC_64`); its `cputype` is that
   of the target (`CPU_TYPE_X86_64` or `CPU_TYPE_ARM64`); in it `sys os == MacOS`; and it holds
   an `LC_CODE_SIGNATURE` code directory with SHA-256.
2. **AC-2 (Windows `PE32+` `.exe` / `.dll` files for `x86_64-windows` and `arm64-windows`)**:
   given a Ridgun program or library, `ridgunc build --target x86_64-windows` or
   `ridgunc build --target arm64-windows` (with `--so` for a `.dll`) writes a valid 64-bit
   `PE32+` file. It starts with `MZ` (`0x4D, 0x5A`); it has `PE\0\0` at `e_lfanew`, the Optional
   Header magic `0x020B` and an import table for `KERNEL32.dll`; in it `sys os == Windows`. For
   `x86_64-windows` no `syscall` instruction is left (the two `0F 05` byte pairs inside
   `mov edi, 0x50F00` are not instructions).
3. **AC-3 (a build with no outside tool; libraries found in `.omni/lib`)**: given a machine
   without `/usr/bin/llc`, or a file with no `build.ridgun` outside the repository of the
   compiler, when `ridgunc build` or `ridgunc check` runs, it finds the imports in
   `~/.omni/lib/` / `~/.local/lib/ridgun/` and writes native executables with no outside
   compiler tool.
4. **AC-4 (`ridgunc` and `stable` given out for every system)**: `ridgunc` builds both
   `src/main/ridgun/ridgunc/main.ridgun` and `src/main/ridgun/stable/main.ridgun` into standalone
   files for Linux (`ELF64`), macOS (`Mach-O 64`) and Windows (`PE32+` `.exe`).
5. **AC-5 (Windows x86_64 programs run):** the program below, built with
   `--target x86_64-windows` and run on Windows 10 or 11 as `repro a b`, prints its arguments,
   the user folder from `USERPROFILE`, `file:  written`, `child` and `child exit:  0`, as the
   Linux build does.
   ```ridgun
   fn :: main => ()
         main =
           echo "args: " (cli_args)
           echo "home: " (sys_getenv "HOME") (sys_getenv "USERPROFILE")
           _ = sys_mkdir "repro-dir" 493
           write_file "repro-dir/f.txt" "written"
           echo "file: " (read_file "repro-dir/f.txt")
           echo "child exit: " (shell_exec "echo child")
   ```

## Known gaps (status `approved`, not `implemented`)
- **macOS:** Mach-O images still carry the Linux system call numbers; the `0x2000000` class and
  the Darwin ABI are not emitted yet. AC-1 checks only the headers.
  **Limit of the installed compiler** (checked on 1.1.68): a build for a macOS target, executable
  or `.dylib`, stops with a message. The image needs a code signature with the SHA-256 of each
  page, and the compiler has no SHA-256 (FR-COMP-034 AC-5). AC-1 and the macOS part of AC-4 wait
  for a way to write the page hashes; the part of the compiler that writes Mach-O files stays.
- **arm64 Windows:** the image carries the Linux arm64 runtime; the system layer is x86_64 only.
- **Windows `.dll`:** the image starts the runtime from its entry point, as an `.exe` does.
- **Windows x86_64:** file mappings, signals and Linux socket calls through `sys call` are not in
  the layer (the PAL socket operations of FR-VM-003 are). AC-5 passes under Wine 10.0 (Debian
  trixie, 64-bit console), not yet on a Windows machine. Under Wine, `ridgunc.exe` builds and
  runs a Windows program.

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Point 1, ARM64: a program with texts or `echo` does not build for `arm64-linux` or
  `arm64-windows` (the ARM64 runtime does not have them yet, TASK-0096). A program of numbers
  builds.
- AC-5, the program: it writes built-ins with `_` (`cli_args`, `write_file`, `shell_exec`, …),
  which do not build; they are written with spaces (FR-COMP-005 point 5).
- AC-2, "the two `0F 05` byte pairs": the image has three, none of them an instruction.
- Point 3: `~/.omni/lib` may hold bundles named `.rglib`; `import io` reads `io.rglib` there.

## History
- 1.1.31 (2026-12-09): a build for a macOS target stops with a message. Up to 1.1.30 the
  signature held one digest of a fixed text in every page slot (ADR-0032 rule 7,
  backend-inventory row 27).
- 2026-12-13 (ADR-0048): restated as behaviour. The names of the source files that write the
  Mach-O and PE formats and that look for libraries left the text.
- 2026-12-13: compared with FR-COMP-006 and FR-COMP-029. Point 1 gave Linux a `.so`; ADR-0016
  removed it on 2026-11-17 and the compiler stops with its message, so the point now says so.
  Point 5 and AC-3 said the home folders are searched from any working folder; FR-COMP-029 hides
  them from a project, so they now say "outside a project".
