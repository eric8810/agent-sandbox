# Track B1 Survey: Userspace Binary Translation + Linux/POSIX Syscall Emulation (Without a Guest Kernel)

- **Survey Date**: 2026-12-26
- **Track**: Track B1 (Userspace Binary Translation + Syscall Emulation)
- **Local Clone Root**: `repos/b1/`
- **Scope**: Open-source, unprivileged (no KVM requirement, no root, no Docker daemon, no `CAP_SYS_ADMIN`) projects that execute **unmodified native Linux/POSIX ELF binaries** in userspace across multiple host OSes or Web/WebAssembly by translating/interpreting guest CPU instructions and emulating syscalls directly **without booting a guest Linux kernel**.
- **Included Track B1 Count**: **16 distinct projects** spanning **19 locally cloned repositories** (3 engine + companion SDK/app pairs are documented together with full metadata for both repositories; 3 Linux-only comparison baselines appear separately in the Appendix and are **not** counted in the B1 total).

---

## Executive Summary & Master Comparison Matrix (Track B1 — 16 Projects / 19 Repos)

| # | Project (Repos) | Stars | Last Commit | License (Verified Local) | Lang | Guest ISA & Linking | Syscall Count (Verified) | Execution Engine | Hosts (Unprivileged) | Isolation / Security Model | Engine Size (Verified) |
|---|---|---:|---|---|---|---|---|---|---|---|---|
| 1 | **[jart/blink](#1-jartblink)** | 7,629 | 2026-12-19 | `ISC` | C | x86-64 (+ i8086/i386); static, APE, musl/glibc dyn | **180** (`blink/syscall.c`) | x86-64/ARM64 JIT + interpreter | Linux (11 archs), macOS, *BSD, Cygwin, Wasm (limited) | **Weak natively** (host libc passthrough; optional `-C`/VFS; **no** pledge/seccomp) | **113 KB–330 KB** (120 KB `--disable-all`) |
| 2 | **[govlog/blink-wfork](#2-govlogblink-wfork)** | 0 | 2026-10-06 | `ISC` | C patches + JS | x86-64; Alpine dynamic (`ld-musl`) & static | **~180** + threaded `fork`, pipes, job ctl, `/proc` | Wasm interpreter (NOJIT) + Emscripten pthreads | Browser (COOP/COEP + SAB) | Wasm linear memory + MEMFS; no external network | **313 KB** (`blink.threads.wasm`) + 11.2 MB rootfs |
| 3 | **[robalb/blink + x86-64-playground](#3-robalbblink--robalbx86-64-playground)** | 2 / 795 | 2026-11-15 / 2026-11-06 | `ISC` | C / TS | x86-64; static ELF / assembled binaries | **~180** (upstream Blink subset, single-proc) | Wasm interpreter (NOJIT) via C lib API | Browser (static page, offline) | Wasm linear memory sandbox; client-only | **240 KB** (`blinkenlib.wasm`) |
| 4 | **[AnEntrypoint/webix + portabox](#4-anentrypointwebix--anentrypointportabox)** | 0 / 1 | 2026-09-03 / 2026-09-23 | `MIT` / `Apache-2.0` (Blink `ISC`) | JS / TS | x86-64; static & Alpine dynamic (`ld-musl`, `apk`) | **~150–180** (Blink Wasm; **no `fork()`**) | Wasm interpreter (NOJIT), `-pthread` SAB | Browser (COOP/COEP + SAB), Node.js | Wasm linear memory + Emscripten MEMFS; opt-in NODEFS | **372 KB** (`blinkenlib.wasm`); 3.3 MB Alpine rootfs |
| 5 | **[aletheia-works/paludarium + formicarium](#5-aletheia-workspaludarium--aletheia-worksformicarium)** | 2 / 1 | 2026-12-26 / 2026-12-24 | `Apache-2.0` | Rust / TS | x86-64; static, static-PIE, musl & glibc dyn | **~368** (`docs/guide/features.md`) | Native Cranelift JIT (x86-64 Linux) + **Wasm JIT** + decode-cache interp | Linux, macOS, Windows, Node.js, Chrome/Firefox/Safari (COOP/COEP + SAB) | **Strong capability boundary** (`Host` trait, no host syscall passthrough, allowlist net, `#![forbid(unsafe_code)]` core) | **8.12 MB** unpacked npm (`paludarium-wasm`); 6.96 MB (`formicarium`) |
| 6 | **[KarpelesLab/nixvm](#6-karpeleslabnixvm)** | 6 | 2026-12-26 | `MIT` | Rust | x86-64, i386, AArch64, ARMv7/v6; static & musl/glibc dyn + OCI | **241** (`fn sys_*` in `src/kernel/`) | `rsemu` interp + opt-in `rsemu-jit` (3–13x A64, 1.5–7x x64) + Wasm (opt. KVM/HVF) | Linux, macOS, Windows (interp), Browser (`wasm32-unknown-unknown`) | **Strong capability boundary** (in-VM VFS/overlay/squashfs, loopback default, `--allow-host` DNS/SNI/Host filter, TOCTOU-safe passthrough) | **14.1–15.1 MB** static Linux tar.gz; 27.0 MB macOS universal |
| 7 | **[backkem/wasmshim](#7-backkemwasmshim)** | 0 | 2026-12-26 | `MIT OR Apache-2.0` | Rust | AArch64; static, PIE, musl & glibc dynamic | **240** (`docs/syscalls.md`) | Interp + **AArch64→Wasm AOT** (up to 25.5x) + **Runtime Wasm JIT** (4.5x in browser) | Any WASI 0.3 / Wasmtime host (Linux/macOS/Win) & Browser | **Sealed WASI 0.3 component**; deterministic virtual clock & seeded entropy; zero host leaks | **20.3 MB** plain `.wasm` (1.54 MB gzipped browser site); 34.8 MB AOT toybox |
| 8 | **[userland-run/nano (NanoVM)](#8-userland-runnano-nanovm)** | 96 | 2026-12-12 | `AGPL-3.0-only OR LicenseRef-UEL` | Rust (`no_std`) + JS | RV64GC (+Zba/Zbb/Zbs/Zicond); static & dynamic (`ld-musl`) | **139** (`wasm/nano-syscalls.json`) | Monolithic `br_table` Wasm superblock interpreter (250–590 MIPS) | Browser (COOP/COEP + SAB), Node.js 20+ | Wasm linear memory + MemFS + instruction/RAM caps (Note: `riscv` tier skips inner kernel caps; `node` tier is unsandboxed) | **2.52 MB** (`nano.min.wasm`); **3.32 MB** (`nano.busybox.wasm`) |
| 9 | **[yomaytk/elfconv](#9-yomaytkelfconv)** | 451 | 2026-07-06 | `Apache-2.0` | C++ (LLVM/Remill) | AArch64 (x86-64 WIP); **static ELF only** | **~78** Browser (`fork`/`execve`), ~33 WASI, ~54 Native | **AOT ELF→LLVM IR→Wasm** (56%–96% of source-compiled Wasm speed) | Browser (Emscripten + JS kernel), WASI (WasmEdge/Wasmtime) | Wasm linear memory + Emscripten/WASI FS (requires offline translation step) | **4.34–6.27 MB** translator tarball (v1.0.0) |
| 10 | **[libriscv/libriscv](#10-libriscvlibriscv)** | 1,145 | 2026-12-23 | `BSD-3-Clause` | C++17 | RV32/RV64 RVA23U64 (+RV128 exp); static & dyn (`dlopen`) | **~76** minimal Linux (`system_calls.cpp` + `mman`) | Fast interp + `libtcc` JIT + C99 AOT/DLL + **Wasm emitter** (`wasm_emit.cpp`) | Linux, macOS, Windows, BSD, Android, Consoles, Wasm (Emscripten) | **Strict sandbox only with FS/sockets OFF & binary-trans OFF** (per `SECURITY.md`) | Header/lib (~20–35k LOC); <40 KB guest RAM min |
| 11 | **[sysprog21/rv32emu (User-Mode)](#11-sysprog21rv32emu-user-mode-tier)** | 606 | 2026-12-21 | `MIT` | C99 | RV32IMAFDCV; static Newlib ELF (*system mode → Track A2*) | **10 Newlib** + 4 SBI (`src/syscall.c`) | Interp + **T1C native & Wasm JIT** (8.3–9.2x) + LLVM AOT (10.3–16.8x) | Linux, macOS, Windows, Browser (Wasm w/ TCO + T1C Wasm JIT) | Educational/standalone user-mode; host stdio/FS pass-through natively; Wasm-contained in browser | Compact C binary / Emscripten Wasm build |
| 12 | **[qilingframework/qiling](#12-qilingframeworkqiling)** | 6,220 | 2026-09-05 | `GPL-2.0-or-later` | Python (+Unicorn C) | x86, x86-64, ARM, ARM64, MIPS, RISC-V, PPC; static & dyn | **149** POSIX handlers (`qiling/os/posix/syscall/`) | Unicorn (QEMU TCG JIT) + Python syscall hooks | Linux, macOS, Windows (native Python) | Configurable virtual rootfs chroot; **analysis framework, not hardened security sandbox** | Python pkg + Unicorn (~20–50 MB runtime) |
| 13 | **[lunixbochs/usercorn](#13-lunixbochsusercorn-historical--unmaintained-reference)** | 908 | 2019-03-19 *(unmaintained)* | `MIT` | Go (+Unicorn C) | x86, x86-64, ARM, ARM64, MIPS, SPARC; static & basic dyn | **89** POSIX methods (~20% POSIX) | Unicorn (QEMU TCG JIT) + Go syscall hooks | Linux, macOS, BSD | Analysis/RE tool; host FS prefixing; **not a hardened sandbox** | Go + Unicorn/Capstone/Keystone native build |
| 14 | **[larkmjc/rv8 (`rv-sim`/`rv-jit`)](#14-larkmjcrv8-rv-sim--rv-jit-historical--unmaintained-reference)** | 727 | 2018-09-23 *(unmaintained)* | `MIT` | C++14 | RV32/RV64 IMAFDC; static ELF (*`rv-sys` → Track A2*) | **42** Linux proxy syscalls (`unknown-abi.h`) | Hybrid interp + x86-64 trace JIT (`rv-jit`) | x86-64 Linux, macOS, FreeBSD only | **Not isolated** (shared address space + direct host syscall proxy) | Small C++ binaries (`rv-sim`, `rv-jit`) |
| 15 | **[microsoft/litebox](#15-microsoftlitebox)** | 3,407 | 2026-12-22 | `MIT` | Rust | x86-64; static & dynamic ELF (pre-rewritten `syscall` → trampoline) | **106** (`litebox_shim_linux/src/lib.rs`) | Native x86-64 CPU + static/runtime `syscall` binary rewriter (`iced-x86`) | **Linux x86-64 & Windows x86-64** userland (unprivileged; no KVM/WSL/driver) | **Shared host address space** on userland platforms (explicitly warns host memory not isolated; Linux adds `seccomp` host-syscall filter; HW isolation requires SEV-SNP/LVBS) | Rust runner binaries + in-mem `.tar` rootfs |
| 16 | **[Yhozen/pisco (`base/linux-x64`)](#16-yhozenpisco-baselinux-x64)** | 5 | 2026-12-25 | `GPL-2.0-or-later` (`crates/shaders` `GPL-2.0-only`, not linked into `app.wasm`) | Rust (lifter) + C (rt) | x86-64 static ELF (also Win x86/x64, Xbox, PS5; A64/RV64 WIP) | **139** cases in `rt/linux-x64/syscall.c` (~100 active/stub + 14 `EROFS` + 15 no-net) | **AOT x86-64→C→clang→Wasm** (Stockfish **79% of Rosetta 2**) | Browser (COOP/COEP + SAB) & Node.js 24+ (offline build on Linux/macOS) | Strong Wasm linear-memory + Worker sandbox; read-only Linux FS; zero network | **5.8–6.6 MB** CLI; lifted `bash` **3.7 MB**, `busybox` **6.4 MB** |

---

## Detailed Evaluations — Track B1 Projects

### 1. `jart/blink`

- **Metadata**:
  - **Repository**: `https://github.com/jart/blink`
  - **Local Clone Path**: `repos/b1/jart__blink`
  - **Stars / Last Commit**: ★7,629 | `5d4016b` (2026-12-19) | Release `1.1.0` (2024-01-21)
  - **License**: `ISC` (verified in `LICENSE`)
  - **Language & Embeddability**: ANSI C11 (zero external dependencies beyond POSIX.1-2017 `libc`). Shipped as standalone CLI (`blink`) + TUI debugger (`blinkenlights`); embeddable as C static/Wasm library with minor wrapper patches (as done by `robalb/blink`, `govlog/blink-wfork`, and `AnEntrypoint/webix`).

- **Constraint 1 — Performance**:
  - **Startup Latency & Command Overhead**: Sub-millisecond to few milliseconds native process startup (tiny ~150–330 KB executable, minimal initialization). README explicitly notes Blink is much faster than `qemu-x86_64` for ephemeral programs like compilers.
  - **Execution Speed (JIT vs Interpreter)**: Custom printf-style copy-and-patch micro-op JIT on **x86-64 and AArch64 hosts** (handles macOS `MAP_JIT` and OpenBSD W^X). Disabling JIT (`blink -j`) slows execution by **~10x** (`README.md`). Disabling linear-memory identity mapping (`blink -m`, needed for strict memory safety or 16K/64K host page skew workarounds) slows execution by **~4x**. Outperforms `qemu-x86_64` on matrix multiplication and ephemeral compiler workloads (`README.md`).
  - **SMP / Threading**: Real POSIX host threads (`clone` → host `pthread_create`) for multi-threaded guests on native hosts; `fork()` maps to host `fork()`.
  - **FS I/O**: Direct passthrough to host POSIX filesystem (default) or lightweight overlay/VFS indirection (`--enable-vfs`), giving near-native I/O throughput.
  - **Snapshot / Fork**: No built-in VM serialization/checkpointing; relies on OS `fork()` natively.
  - **Concurrency Limits**: Bounded only by host OS process/thread/mmap limits; linear memory mode can hit `mmap()` contention on 32-bit or small-VA hosts.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (Userspace native ELF + syscall emulation, no guest kernel; advertises `Linux 4.5 blink-1.0` via `uname`).
  - **Guest Arch & ABI**: x86-64 Linux (System V `SYSCALL` ABI), plus 16-bit i8086 real-mode (`blinkenlights -r`). ISA coverage: i8086, i386, x87, SSE2/3/SSSE3/4.1/4.2, AVX, AVX2, FMA, BMI2, ADX, CLMUL, POPCNT, RDRND/RDSEED (missing AES-NI). Supports static ELF, Cosmopolitan APE, and dynamically linked **musl** (Alpine) and **glibc** binaries (note: 16 KB Apple Silicon / 64 KB Cygwin host page size can trigger `p_vaddr p_offset skew` on 4 KB-aligned ELFs unless `-m` is used or guest is linked with `-z max-page-size=65536`).
  - **Syscall Coverage**: **180** Linux x86-64 syscalls verified in `blink/syscall.c` (`SYSCALL(...)` dispatch table), including `fork`, `clone`, `execve`, signals, pipes, `epoll`/`poll`/`select`, `AF_INET`/`AF_INET6`/`AF_UNIX` sockets, `chroot`. Passes **350** Linux Test Project (LTP) suites, **194** Cosmopolitan Libc suites, and **108** musl `libc-test` suites (`README.md`). Missing Linux-only APIs such as `membarrier`, `io_uring`, SysV message queues, `AF_BLUETOOTH`.
  - **Real Workloads**: Verified running `sh`/`bash`, BusyBox, Buildroot/Alpine userlands, GCC 9.4.0 (screenshot in `README.md`), Python (APE/musl), QuickJS, SQLite, Emacs, QEMU.
  - **Supported Hosts**: Linux (x86-64, ARM64, ARM, i486, RISC-V, MIPS, PowerPC, s390x), macOS (Intel & Apple Silicon), FreeBSD, OpenBSD, NetBSD, Windows (Cygwin / Cosmopolitan). Compiles under Emscripten (`#if defined(__EMSCRIPTEN__)` in `blink/blink.c:397`), though upstream Wasm mode lacks `fork()` and JIT.

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: `v1.0.0` release assets: `blink-1.0-darwin-arm64.elf.gz` = **113 KB** (112,971 B), `darwin-x86_64.elf.gz` = **258 KB**, `cygwin-x86_64.exe.gz` = **232 KB**, `linux-x86_64.elf.gz` = **1.15 MB** (statically linked). `MODE=tiny` stripped binary is **~150–200 KB** (down to **~120 KB** with `./configure --disable-all --posix`, `README.md`).
  - **Minimal Rootfs Size**: Zero required for static/APE binaries; ~3–5 MB for Alpine minirootfs.
  - **Idle RSS & Virtual Memory**: Minimal (~1–3 MB RSS for engine + guest working set); linear-memory mode reserves large virtual address offsets (petabyte-scale sparse VA on 64-bit) without committing physical RAM.
  - **Thread Count**: 1 host thread per guest thread (1:1).
  - **Isolation / Security Boundary & Host-Leak Risks**: **CRITICAL FINDING (verified in `blink/` source)**: Despite community assumptions, `jart/blink` contains **zero** calls to `pledge`, `unveil`, `seccomp`, `landlock`, or macOS `sandbox_init`. By default (`BLINK_OVERLAYS=":o"`), Blink translates guest syscalls directly to host POSIX libc calls with full access to the host filesystem, host network, and host processes. Even with `--enable-vfs` + `-C <dir>`, `blink/vfs.c:143` mounts host `/` via `hostfs` and relies on userspace path translation (not kernel-enforced confinement), and linear-memory mode (`-m` off) trades memory safety for speed (`README.md`: `-m` makes Blink memory-safe at ~4x slowdown). **Verdict**: Excellent portable binary compatibility engine; **NOT** a standalone security sandbox on native hosts unless wrapped in an OS sandbox or compiled to WebAssembly.

---

### 2. `govlog/blink-wfork`

- **Metadata**:
  - **Repository**: `https://github.com/govlog/blink-wfork`
  - **Local Clone Path**: `repos/b1/govlog__blink-wfork`
  - **Stars / Last Commit**: ★0 | `3c6d315` (2026-10-06) | Release `v0.1.0` (2026-10-06)
  - **License**: `ISC` (patches/scripts/web; Alpine `rootfs.tar` includes GPL/LGPL packages with `rootfs-sources.tar` offered per release)
  - **Language & Embeddability**: 9 clean C patch commits on top of upstream `jart/blink` + browser JS/Wasm (`libghostty-vt` terminal). Directly reusable as an Emscripten Wasm build (`web/blink.threads.{js,wasm}`).

- **Constraint 1 — Performance**:
  - **Startup & Fork/Exec Overhead**: **`fork()` + `exec()` takes ~20 ms** in browser Wasm (`README.md` Limits section).
  - **Execution Speed**: Pure interpreted x86-64 inside WebAssembly (NOJIT, since browsers cannot map RWX native JIT pages); CPU-bound workloads are slow (~20–100x slower than native).
  - **SMP / Threading & Fork**: Key innovation (`CHANGES.md` patches 1–9): implements **`HAVE_THREADED_FORK`** (runs each forked child on an Emscripten pthread Web Worker with a copied guest address space and virtual FD table `HAVE_VIRTUAL_FDS`), in-process ring-buffer pipes (solving Emscripten pipe EOF bugs across threads), POSIX job control (`^C`, `^Z`, `fg`, `kill %1`), orphan reaping, and live `/proc` metrics.
  - **FS I/O**: In-memory Emscripten MEMFS extracted from `rootfs.tar`.
  - **Snapshot**: None built-in.
  - **Concurrency Limits**: Bounded by Emscripten pthread Web Worker pool and browser memory limits (~2–4 GB Wasm32 linear memory).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (Userspace x86-64 Linux ELF + syscall emulation in browser Wasm, no guest kernel).
  - **Guest Arch & ABI**: x86-64 Linux ELF; supports **dynamically linked Alpine Linux (musl)** userlands.
  - **Syscall Coverage**: Upstream Blink (~180 syscalls) **plus** working Wasm `fork()`, `wait4()`, in-process `pipe()`, `kill()`/process groups/foreground TTY job control, `sysinfo()`, and synthetic `/proc` (`ps`, `top`, `htop`, `btop` all work!).
  - **Real Workloads**: Verified in `README.md` & release `rootfs.packages`: **GNU `bash`**, BusyBox, multi-stage pipelines (`ls -la / | sort -k5 -n | tail -3`), background jobs (`sleep 30 &; jobs; kill %1`), `htop` (with mouse clicks), `btop`, and **`tcc -run hi.c`** (Tiny C Compiler compiling & executing C code in browser!). No external networking (so `apk add` cannot fetch online; packages are baked at `make rootfs` time).
  - **Supported Hosts**: Modern Web browsers with `SharedArrayBuffer` (requires `COOP: same-origin` + `COEP: require-corp` or bundled `coi-serviceworker.js`).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: `web/blink.threads.wasm` = **313 KB** (verified on disk!); terminal `web/ghostty-vt.wasm` = **603 KB**.
  - **Minimal Rootfs Size**: Release `v0.1.0` `rootfs.tar` = **11.2 MB** (11,213,312 B, Alpine 3.24.2 with bash, busybox, htop, btop, tcc).
  - **Idle RSS / Memory & Threads**: Browser tab memory + Emscripten pthread worker pool (1 Web Worker per active forked process/thread).
  - **Isolation / Security Boundary**: Strong browser + Wasm linear memory containment; fixes upstream non-linear memory host-page-table leaks/races (`CHANGES.md` patch 1); zero network egress.

---

### 3. `robalb/blink` + `robalb/x86-64-playground`

- **Metadata**:
  - **Repositories**: `https://github.com/robalb/blink` (engine fork) & `https://github.com/robalb/x86-64-playground` (web app/SDK frontend; also related `robalb/x86-64-blink-js`)
  - **Local Clone Paths**:
    - `repos/b1/robalb__blink`
    - `repos/b1/robalb__x86-64-playground`
  - **Stars / Last Commit**: `robalb/blink`: ★2 | `9b26c85` (2026-11-15); `robalb/x86-64-playground`: ★795 | `9aabe1b` (2026-11-06)
  - **License**: `ISC` (verified in `LICENSE` and `LICENSE.txt`)
  - **Language & Embeddability**: C (`blink/blinkenlib.c`, 513 LOC + `blink/blinkenlib.h`, 76 LOC) compiled via Emscripten to a reusable Wasm library (`blinkenlib.wasm`), wrapped in TypeScript/Svelte. Specifically refactored from `jart/blink` to expose a clean step/run/inspect C/Wasm API.

- **Constraint 1 — Performance**:
  - **Startup & Execution Speed**: Near-instant cold load in static browser page (tiny 240 KB Wasm module). Pure Wasm interpreter (NOJIT) with single-stepping, register/memory inspection (`SpyAddress`), and breakpoint/disassembly support.
  - **SMP / Threading / Fork**: Single-process execution (no `fork()` in Emscripten Wasm); aimed at running/debugging single x86-64 ELF programs and running GNU Binutils/NASM/FASM assemblers client-side.
  - **Snapshot**: Register & memory state inspection API (`blinkenlib.c`), no full multi-process checkpointing.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (Userspace x86-64 Linux ELF + syscall emulation in Wasm).
  - **Guest Arch & ABI**: x86-64 Linux ELF64 (static binaries & assembled snippets).
  - **Syscall Coverage**: Upstream Blink's POSIX syscall subset (~180 syscalls in C source, constrained by single-process Emscripten environment without `fork()` or host sockets).
  - **Real Workloads**: Executes uploaded arbitrary static x86-64 Linux ELF binaries and runs client-side assemblers (GNU `as`/`ld`, NASM, FASM) inside the browser; not designed for multi-process shells or servers.
  - **Supported Hosts**: Any modern Web browser (pure static GitHub Pages deployment, offline-first, no COOP/COEP required for single-threaded build).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: `webapp/src/assets/blinkenlib.wasm` = **240 KB** (verified on disk!).
  - **Minimal Rootfs Size**: None required (operates directly on ELF buffers + MEMFS).
  - **Idle RSS / Threads**: Minimal single-threaded browser Wasm instance (~few MB heap).
  - **Isolation / Security Boundary**: Confined to Wasm linear memory and browser tab sandbox; zero server or host filesystem exposure.

---

### 4. `AnEntrypoint/webix` + `AnEntrypoint/portabox`

- **Metadata**:
  - **Repositories**: `https://github.com/AnEntrypoint/webix` (Blink Wasm runtime host) & `https://github.com/AnEntrypoint/portabox` (`@vercel/sandbox`-compatible TypeScript SDK)
  - **Local Clone Paths**:
    - `repos/b1/AnEntrypoint__webix`
    - `repos/b1/AnEntrypoint__portabox`
  - **Stars / Last Commit**: `webix`: ★0 | `b2b56a6` (2026-09-03, v0.8.0); `portabox`: ★1 | `8021d2f` (2026-09-23, npm `portabox@0.1.7`)
  - **License**: `webix`: `MIT`; `portabox`: `Apache-2.0` (derived from `@vercel/sandbox`); bundled Blink `blinkenlib.wasm`: `ISC` (all verified locally in `LICENSE` & `package.json`).
  - **Language & Embeddability**: JavaScript / TypeScript (`npm install portabox`), works in both Web browsers and Node.js.

- **Constraint 1 — Performance**:
  - **Startup & Command Overhead**: Fast boot from cached Wasm + Alpine rootfs tarball (browser Cache API + native `DecompressionStream`).
  - **Execution Speed**: Interpreted x86-64 in Wasm (`NOJIT` permanent under wasm32; SSE2 supported, AVX/AVX-512 raise `SIGILL`).
  - **SMP / Threading**: Built with Emscripten **`-pthread`** (`SharedArrayBuffer`), supporting guest pthreads.
  - **FS I/O**: Emscripten MEMFS (in-memory) plus optional `NODEFS` host passthrough mount in Node.js (`webix/README.md`).
  - **Snapshot / Fork**: **`sandbox.snapshot()`** captures byte-exact Wasm linear memory (e.g., 16 MB live demo) + CPU register state for restore within the live host. **No `fork()`** (Emscripten limitation), so shell pipelines (`sh -c 'a | b'`) cannot spawn stages (`pipe()` itself works).
  - **Concurrency Limits**: Single VM per `Sandbox` instance; requires COOP/COEP headers for `SharedArrayBuffer` in browsers.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (Userspace x86-64 Linux ELF + syscall emulation in Wasm, no guest kernel).
  - **Guest Arch & ABI**: x86-64 Linux ELF64; supports static musl binaries **and dynamically linked Alpine binaries** (`/bin/busybox`, `/sbin/apk` via `ld-musl-x86_64.so.1`, verified in `webix/test.js` 22/22 integration suite).
  - **Syscall Coverage**: ~150–180 Linux x86-64 syscalls from Blink Wasm build, including `pipe()`, pthreads, `AF_INET`/`AF_UNIX`/`AF_INET6` internal sockets (no public internet tunnel), and a synthetic framebuffer/input syscall driving HTML `<canvas>` and an in-page persistent **Xvfb X11 server**! Missing `fork()` (breaks multi-stage shell pipelines).
  - **Real Workloads**: Alpine BusyBox applets (`sh`, `ls`, `cat`, `echo`, `uname`, `expr`), multi-line `sh` scripts (without pipes), offline `apk` package management (`apk add`/`info`/`list`/`remove`), X11 clients via Xvfb. Cannot run shell pipelines or arbitrary `fork`-heavy toolchains (`git`, `make`, compilers spawning `cc1`/`as`/`ld`).
  - **Supported Hosts**: Chrome 80+, Firefox 113+, Safari 16.4+ (requires COOP + COEP for `SharedArrayBuffer`), and Node.js.

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: `webix/containers/blinkenlib.wasm` = **372 KB** (verified on disk!); `portabox@0.1.7` npm package unpacked size = **1.75 MB** (98 files).
  - **Minimal Rootfs Size**: `webix/containers/alpine-minirootfs-x86_64.tar.gz` = **3.3 MB** (verified on disk!); optional `x-client-overlay.tar.gz` = 7.3 MB.
  - **Idle RSS & Virtual Memory**: ~16 MB+ Wasm linear memory + rootfs in MEMFS.
  - **Isolation / Security Boundary**: Browser Wasm linear memory + MEMFS; zero remote network egress (`NotSupportedError` for external ports); note `NODEFS` in Node mode explicitly opts into host directory passthrough.

---

### 5. `aletheia-works/paludarium` + `aletheia-works/formicarium`

- **Metadata**:
  - **Repositories**: `https://github.com/aletheia-works/paludarium` (clean-room Rust x86-64 Linux emulator) & `https://github.com/aletheia-works/formicarium` (Browser/Node.js sandbox SDK wrapping `paludarium-wasm`)
  - **Local Clone Paths**:
    - `repos/b1/aletheia-works__paludarium`
    - `repos/b1/aletheia-works__formicarium`
  - **Stars / Last Commit**: `paludarium`: ★2 | `0fe373d` (2026-12-26, v0.22.0); `formicarium`: ★1 | `61e8a0f` (2026-12-24, v0.15.0)
  - **License**: `Apache-2.0` (both repos, verified in `LICENSE`, `Cargo.toml`, `package.json`)
  - **Language & Embeddability**: Rust workspace (12 crates; `cargo add paludarium` / `cargo install paludarium`) + TypeScript/Wasm (`@aletheia-works/paludarium-wasm` and `@aletheia-works/formicarium` on npm & JSR; works in Node.js 26+, Deno 2.9.8+, and all major browsers).

- **Constraint 1 — Performance**:
  - **Startup & Command Overhead**: Millisecond-scale native startup; in `formicarium`, each `run()` spawns a fresh Worker + verified Wasm core (core startup serialized per browser page with 10 s guard; guests execute concurrently).
  - **Execution Engine (Dual JIT + Fast Decode-Cache Interpreter)**:
    - **Interpreter**: Uses `iced-x86` decoder + per-thread 2-way associative basic-block decode cache (up to 32 insns/block) lowering frequent instructions into cache-line-packed fast forms (`docs/design/architecture.md`).
    - **Native JIT (`paludarium-jit-native`)**: **Cranelift**-based JIT on x86-64 Linux hosts (compiles hot blocks after 300 entries on a background thread; strict W^X memory; up to 65,536 cached blocks shared across threads/processes; fast-path TLB slot bypass).
    - **WebAssembly JIT (`paludarium-jit`)**: In-process **WebAssembly JIT** sharing a 1,024-block cache across all guest threads/processes (~8 MiB max overhead outside `limits.memory`), skipping cold single-run code (`docs/design/architecture.md`). *(Note: `formicarium` README notes its current 0.x wrapper still runs mostly interpreted for heavy tools while the Wasm JIT matures.)*
  - **SMP / Threading**: True multi-threading & `fork`/`clone`/`clone3` across native host threads and WebAssembly Workers (`SharedArrayBuffer` + `Atomics.wait`). Tested with Rust `rayon`, `Mutex`/`Condvar`, `UnixStream::pair` on Node.js, Chromium, Firefox, and real Safari (macOS + iOS 26 Simulator).
  - **FS I/O**: Pure in-memory 4 KiB-paged tmpfs VFS (sparse files, holes, `SEEK_DATA`/`SEEK_HOLE`, xattrs, inode flags) + opt-in host directory mounts (`--mount HOST:GUEST`).
  - **Snapshot**: `Session` persists `cwd` and `home` across runs (`snapshot()` up to 272 MiB limit in JS API, `docs/guide/javascript.md`).
  - **Concurrency Limits**: 1 GB core memory cap in `formicarium`; max 128 MiB guest binary, 256 MiB total VFS content (`docs/guide/javascript.md`).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3 — Highest Linux-master behavioral fidelity in Track B1** (continuously differential-tested byte-for-byte against `torvalds/linux` master / Linux 7.0 CI runners, >80% line coverage gate + nightly 600 s ASan/LSan fuzzing!).
  - **Guest Arch & ABI**: x86-64 Linux ELF64 only (32-bit x86, AVX, AVX-512, MMX out of scope; SSE/SSE2 + AES/PCLMUL/SHA + software x87 implemented; note Bun currently fails because it requires SSE4.2). Supports **static, static-PIE, musl dynamic (`ld-musl`), and glibc dynamic (`ld.so`)** executables.
  - **Syscall Coverage**: **~368** implemented Linux x86-64 syscalls verified in `docs/guide/features.md` (lint-checked against `crates/paludarium-kernel/src/syscalls.rs`) — extraordinary breadth including `fork`/`vfork`/`clone`/`clone3`/`execve`/`execveat`, `pidfd_*`, `ptrace`, `rseq`, `membarrier`, `userfaultfd`, **`io_uring`** (`setup`/`enter`/`register`), **`seccomp`** (incl. `USER_NOTIF`), **`landlock`**, **`bpf`** (socket filter verifier + interpreter!), `epoll`/`eventfd`/`timerfd`/`signalfd`/`inotify`/`fanotify`, SysV IPC + POSIX `mqueue`, `memfd_create`/`memfd_secret`, `openat2` (`RESOLVE_*`), namespaces (`unshare`/`setns`/`mount`/`pivot_root`), `AF_UNIX` (`SCM_RIGHTS`/`SCM_CREDENTIALS`), `AF_NETLINK`, and `AF_INET`/`AF_INET6` loopback + opt-in TCP allowlist egress.
  - **Real Workloads**: Verified in CI/showcase running unmodified x86-64 **`git`**, **`jj`** (Jujutsu), **`ripgrep`**, **GNU `coreutils`**, **`Biome`**, **`nano`**, `aube`, `pitchfork`, Rust `rayon` multi-threaded programs, and loopback TCP/UDP servers.
  - **Supported Hosts**: Linux, macOS, Windows (native Rust); Node.js 26+, Deno, Chromium, Firefox, Safari/WebKit (Wasm, requires COOP/COEP + `SharedArrayBuffer` in browsers; TCP egress via WebSocket relay `@aletheia-works/paludarium-wasm/relay`).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: `@aletheia-works/paludarium-wasm@0.22.0` npm package = **8.12 MB** unpacked (15 files, stripped of DWARF debuginfo to stay well under JSR's 20 MiB limit); `@aletheia-works/formicarium@0.15.0` = **6.96 MB** unpacked (**2.26 MB** compressed release tarball `candidate.tgz`).
  - **Minimal Rootfs Size**: Zero for static ELFs; dynamic guests supply only needed `ld-musl`/`ld.so` + `.so` files via `systemEntries`.
  - **Idle RSS & Virtual Memory**: 4 KiB-paged software MMU (only touched pages consume memory); Wasm JIT cache capped at ~8 MiB; `formicarium` caps core memory at 1 GB.
  - **Isolation / Security Boundary**: **Best-in-class security engineering**: Every crate except host/JIT is `#![forbid(unsafe_code)]`; `unwrap`/`expect`/`panic` denied in product code; **zero guest syscalls forwarded to host** (unknown calls return `ENOSYS`); strict `Host` trait boundary; zero network by default (opt-in `network: { allow: ['host:port'] }` allowlist); SHA-256 asset verification before core boot in `formicarium`.

---

### 6. `KarpelesLab/nixvm`

- **Metadata**:
  - **Repository**: `https://github.com/KarpelesLab/nixvm` (software CPU dependency: `https://github.com/rsemu/rsemu`)
  - **Local Clone Path**: `repos/b1/KarpelesLab__nixvm`
  - **Stars / Last Commit**: ★6 | `6bd850a` (2026-12-26, Release `v0.1.1`)
  - **License**: `MIT` (verified in `LICENSE` & `Cargo.toml`)
  - **Language & Embeddability**: Pure Rust (Edition 2024; zero C/libc deps on Linux via `fullrust` static builds). Embeddable Rust crate (`crates.io/crates/nixvm`), standalone CLI (`nixvm`), and `wasm-bindgen` WebAssembly library (`src/wasm.rs`, live browser demo at `karpeleslab.github.io/nixvm`).

- **Constraint 1 — Performance**:
  - **Startup & Command Overhead** (verified in `README.md` & `docs/rsemu-parity.md`):
    - Cached OCI Alpine boot: **~15 ms** on KVM (65 ms uncached); **20 ms** to start an Alpine shell on software `rsemu` ARMv7 interpreter (**60–130 ms** for `true` across ARMv7/AArch64/x86-64 software cores); **~40 ms** for a 1.1 GiB Node.js OCI image on KVM.
    - Syscall round-trip latency on `rsemu`: **170–210 ns** (`docs/rsemu-parity.md`).
  - **Execution Speed (Pure-Software `rsemu` + Optional `rsemu-jit` + Optional KVM/HVF)**:
    - *Unprivileged Software Interpreter (`--interp` / `NIXVM_INTERP=1` / Wasm)*: ~15 ns/insn (ARM/Thumb, ~53 MIPS, ~540 host insns per guest insn), ~20 ns/insn (x86-64), ~25 ns/insn (AArch64). On CPU-bound workloads (9.25 MB `sha256sum`), `rsemu` takes 11–29 s vs 0.14–0.16 s on KVM (~70–180x slowdown).
    - *Unprivileged Opt-in Translating JIT (`--features rsemu-jit`, `NIXVM_JIT=1`)*: Compiles guest blocks to host x86-64/ARM64 code (W^X via `mprotect`/`MAP_JIT`): **3–13x faster on AArch64** (`sha256sum`: 17–19.8 s → 2.0–2.2 s; register loop: 9.6–10.1 s → 0.71–0.77 s), **1.5–7x faster on x86-64** (`sha256sum`: 26–29 s → 5.0–6.8 s), **3–4x faster on ARMv7 Thumb-2** (with `rsemu-cpu-arm 0.4.21`: `sha256sum` 8 MiB: 20.4–23.6 s → 5.8–6.7 s). Short-lived `fork+exec` loops run slower under JIT due to empty per-core cache.
    - *Hardware Acceleration (strictly optional)*: Automatically uses KVM (Linux x86-64) or Hypervisor.framework (entitled macOS arm64) when available and matching host arch; **silently falls back to `rsemu` software CPU with zero privileges or hypervisor required** (`README.md`, `docs/rsemu-parity.md`).
  - **SMP / Threading**: Multi-vCPU SMP scheduler (`--cpus N`, dynamic `set-cpus`/`set-memory` live scaling) backed by a pool of host threads; 1 CPU runs cooperative serial scheduling (used in Wasm).
  - **FS I/O**: Pure-Rust in-memory `tmpfs`, `overlay` (CoW upper/lower), content-verified `squashfs` (64 KiB SHA-256 block table), `ext4`/qcow2 (`fstool`), and TOCTOU/symlink-safe host `passthrough` (`/work`).
  - **Snapshot & Live Update**: Full engine-agnostic architectural snapshots (can save on KVM/HVF and restore on `rsemu` or vice versa, `docs/snapshot.md`) + live in-place worker replacement passing RAM & live TCP/UDP sockets by FD (median pause **61.9–67.1 ms** for 64 MiB touched working set on 1–4 GiB VMs, `docs/update-benchmark.md`).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (gVisor-style userspace syscall kernel in Rust + software/optional-HW CPU execution; **zero guest kernel**).
  - **Guest Arch & ABI**: **4 guest architectures**: x86-64 (x86-64-v3 + FSGSBASE), i386 compat, AArch64 (with FEAT_LSE + FEAT_PAuth QARMA5), and 32-bit ARMv7/ARMv6 (Thumb-2 + NEON + Crypto). Full static, static-PIE, and **dynamic linking (`ld-musl` and glibc `ld.so`)**; pulls & runs arbitrary **Docker/OCI images** directly without a daemon! (Experimental `darwin` guest feature also in tree.)
  - **Syscall Coverage**: **241** `fn sys_*` handler implementations across `src/kernel/` (**225** dispatched from `src/kernel/mod.rs`), covering `clone`/`clone3`/`fork`/`execve`/`execveat`/`wait4`/`waitid`, `futex`, `rseq`, `membarrier`, `ptrace`, signals (altstack + `SA_RESTART`), `epoll`/`poll`/`select`/`eventfd2`/`timerfd`/`inotify`, `seccomp`, `AF_UNIX`/`AF_INET`/`AF_INET6` sockets, namespaces, `/proc`/`/sys`/`/dev`, Wayland compositor (`--display`), and ALSA (`/dev/snd`). Alpine BusyBox + `apk` dispatch with **zero** unsupported syscalls on x86-64.
  - **Real Workloads**: Verified running stock **Alpine, Ubuntu, Debian 13, Python 3.13 (`pip install` compiling C extensions), Node.js 22 (`npm install`/`npm ci` + V8 JIT!), .NET 9 SDK, Bun, `apk add`, `apt-get install build-essential autoconf` (49 packages on ARMv7 software CPU!), GitHub Actions workflows (`nixvm actions`), Docker Engine in-guest (WIP), Chromium/GTK3 via built-in Wayland**. Browser Wasm demo boots stock Alpine x86-64 or arm64 to interactive `busybox sh` with dynamic `ld-musl` + `fork`/`exec`!
  - **Supported Hosts**: Linux (x86-64/ARM64, static libc-free), macOS (universal), Windows (software CPU), and **Web browsers (`wasm32-unknown-unknown`)**.

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: Release `v0.1.1` static tarballs: `linux-aarch64` = **14.1 MB**, `linux-x86_64` = **15.1 MB**, `macos-universal` = **27.0 MB** (includes OCI puller, pure-Rust TLS, squashfs/ext4, `rsemu` for all 4 ISAs).
  - **Minimal Rootfs Size**: Default Alpine 3.22 OCI image = **~3.5 MiB** (auto-cached as verified squashfs).
  - **Idle RSS & Virtual Memory**: Demand-paged guest RAM; `rsemu-jit` (when enabled) reserves 256 MiB VA per x64/A64 core (32 MiB AArch32), resident only as filled.
  - **Thread Count**: 1 thread in single-vCPU/Wasm mode; `N` worker threads for `--cpus N`.
  - **Isolation / Security Boundary**: **Strong defense-in-depth**: Isolated virtual VFS/overlay; host mounts use symlink/TOCTOU-safe component walking (`fs::Passthrough::protect` also shields `~/.nixvm` cache); loopback-only networking by default, with `--allow-host` inspecting DNS, TLS SNI, and HTTP `Host` headers and blocking private/LAN/metadata RFC1918/169.254 ranges (`ENETUNREACH`); opt-in `--nvidia` explicitly carries a security warning.

---

### 7. `backkem/wasmshim`

- **Metadata**:
  - **Repository**: `https://github.com/backkem/wasmshim`
  - **Local Clone Path**: `repos/b1/backkem__wasmshim`
  - **Stars / Last Commit**: ★0 | `c20e857` (2026-12-26)
  - **License**: **Dual-licensed `MIT OR Apache-2.0`** (verified in `LICENSE-MIT`, `LICENSE-APACHE`, `README.md`)
  - **Language & Embeddability**: Rust (pinned 1.98.1 + Wasmtime 50.0.1), packaged as a single **WASI 0.3 WebAssembly component** (`wasmshim_linux_node.wasm`), runnable via `wasmshim-run` CLI or embedded in any WASI 0.3 runtime or browser (`web/`).

- **Constraint 1 — Performance**:
  - **Startup & Command Overhead** (verified in `docs/benchmarks.md`):
    - Native Wasmtime (`wasmshim-run`, cached compile): `toybox true` (`start`) takes **1 ms run** (+ 14 ms cached load, **22 ms total process**); uncached first-run compilation takes 226 ms (plain) / ~1.0 s (AOT).
    - Headless Chromium browser (`web --bench`): cold page ready **63–70 ms** (warm **43–47 ms**); warm command `toybox uname -a` = **11 ms** run (+ ~63 ms Worker/instantiation overhead).
  - **Execution Speed (3-Tier: Interpreter + AArch64→Wasm AOT + Runtime Wasm JIT!)**:
    - *Wasmtime AOT vs Interpreter (`docs/benchmarks.md`)*:
      - Toybox `shell-loop`: 1.326 s → **0.257 s (5.16x speedup)**
      - Toybox `sort` (4-process pipeline): 1.197 s → **0.128 s (9.36x speedup)**
      - Toybox `sha256sum`: 1.929 s → **0.076 s (25.54x speedup)**
      - Toybox `fork-wait` (1000x `toybox true`): 2.007 s → **0.861 s (2.33x speedup)** (~0.86 ms per `fork+exec+wait`!)
      - Dynamic Debian glibc 2.41 + OpenSSL 3.5.1 (profile-guided AOT): `sha512` 8 MiB: 1.444 s → **0.082 s (17.6x)**; `sha256` 4 MiB: 0.584 s → **0.073 s (8.0x)**; `aes-gcm`: 1.897 s → **0.223 s (8.5x)**; TLS 1.3 loopback `s_server`/`s_client`: 1.677 s → **0.253 s (6.6x)**; `xz -T4` (4 threads): 1.478 s → **0.111 s (13.3x)**.
    - *Browser Runtime Wasm JIT (`profile+tier` / `tier`)*: On unprofiled `md5sum /bin/toybox`, runtime AArch64→Wasm compilation drops execution time from **486.5 ms → 107 ms (4.5x speedup)** with just 0.7 ms compile overhead!
  - **SMP / Threading**: Single virtual CPU with deterministic quantum-sliced cooperative multithreading (`clone`, `futex` incl. `FUTEX_LOCK_PI`, verified with 4-thread `xz -T4`). Guarantees **bit-for-bit determinism** down to retired instruction count across interpreter and translated tiers!
  - **FS I/O**: Indexed tar image mount + in-memory tmpfs (optional read-only `ext4`/`erofs` via loop devices); note `getdents64` is currently O(N²) (~0.3 s for 10,000 entries, `docs/known-issues.md`).
  - **Snapshot / Checkpoints**: Built-in machine checkpoints (save and restore running machine state, incl. `userfaultfd` ranges, `README.md`, `docs/known-issues.md`).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (Deterministic AArch64 Linux userspace personality inside a WASI 0.3 component, no guest kernel).
  - **Guest Arch & ABI**: **AArch64 (A64)** Linux ELF64 (`FP | ASIMD | ATOMICS | AES | PMULL | SHA1 | SHA2 | SHA512 | CRC32 | JSCVT`). Supports **static, PIE, and dynamically linked musl & glibc (tested on Debian 13 glibc 2.41)** binaries + `#!` scripts.
  - **Syscall Coverage**: **240** implemented AArch64 Linux syscalls verified across 133 rows in `docs/syscalls.md`, including `clone`/`fork`/`vfork`/`execve`/`execveat`, `wait4`/`waitid`, `pidfd_*`, `futex` (incl. PI locks), `epoll`/`ppoll`/`pselect6`/`eventfd2`/`timerfd`/`signalfd4`/`inotify`, `userfaultfd` (`SIGBUS` mode), `seccomp` (strict + BPF filter enforcement!), `memfd_create` with seals, `openat2`, mount namespaces (`unshare(CLONE_NEWNS)`/`setns`/`mount`/`umount2`), `cgroup2`, `AF_UNIX`/`AF_INET`/`AF_INET6`/`AF_NETLINK`, SysV IPC + POSIX `mqueue`, xattrs + POSIX ACLs, plus optional `drm`/`binder`/`selinux`/`bpf` features. (Caveat in `docs/known-issues.md`: most calls do not enforce Unix file permissions yet; `clone3`, `io_uring`, `ptrace`, `rseq` return `ENOSYS`.)
  - **Real Workloads**: Verified running **toybox, busybox, Debian 13 glibc + OpenSSL 3.5.1 (TLS 1.3 client/server), `xz -T4`, `dash`**, and README states it has run **`nginx`, `Node.js`, and `Chromium`**.
  - **Supported Hosts**: Any WASI 0.3 / Wasmtime 50+ host (Linux, macOS, Windows — benchmarks run on Windows 11 & Linux) and Web browsers (Chromium/WebKit/Firefox via `web/`).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: Plain `wasmshim_linux_node.wasm` = **20.3 MB** (20,346,376 B; gzipped browser site = **1.54 MB**); swept AOT toybox node = **34.8 MB** (+14.4 MB translations); shipped 24-page profiled browser site = **1.73 MB gzipped** (`docs/benchmarks.md`).
  - **Minimal Rootfs Size**: Static toybox tar image (~1–2 MB); Debian OpenSSL image = ~8 MB download.
  - **Idle RSS & Virtual Memory**: Bounded inside Wasm linear memory (`--memory`); clean shared file pages deduplicated across processes. (Caveat: remote Wasmtime JIT host retains compiled modules until engine drop, `docs/known-issues.md`.)
  - **Thread Count**: Single-threaded deterministic Wasm component (runs in 1 browser Web Worker per command).
  - **Isolation / Security Boundary**: **Sealed WASI 0.3 capability boundary** — zero direct host files, sockets, clocks, or entropy outside explicit WASI/embedder grants; deterministic virtual time and seeded entropy; configurable file write byte limits (`Config::limits`).

---

### 8. `userland-run/nano` (NanoVM)

- **Metadata**:
  - **Repository**: `https://github.com/userland-run/nano` (npm `@userland-run/nano`; ecosystem: `userland-run/{sdk,terminal,catalog}`)
  - **Local Clone Path**: `repos/b1/userland-run__nano`
  - **Stars / Last Commit**: ★96 | `a521242` (2026-12-12, Release `v1.0.0-rc.5`)
  - **License**: **Dual-licensed `AGPL-3.0-only OR LicenseRef-UEL`** (verified in `LICENSE`, `LICENSE.md`, `Cargo.toml`, `package.json` — note GitHub API displays only `AGPL-3.0`!)
  - **Language & Embeddability**: `#![no_std]` Rust (1 crate dep: `vte`) compiled to Wasm + ESM JavaScript/TypeScript host (`@userland-run/nano`). Embeddable in browsers and Node.js 20+.

- **Constraint 1 — Performance**:
  - **Startup & Syscall Latency** (verified in `bench/PERFORMANCE.md`, Apple M3 Max, Node 24.22, `nano.min.wasm`):
    - Syscalls: `getppid` **35 ns**, `clock_gettime` **66 ns**, `read 64 B /dev/zero` **40 ns**, `write 64 B /dev/null` **33 ns**, `pipe write+read 64 B` **1.10 µs**, `pread 4 KiB` **645 ns**, `pwrite 4 KiB` **748 ns**, `open+close` **1.52 µs**.
    - Process creation: **`fork + exit + wait` = 0.26 ms**; **`fork + exec busybox true` = 0.92 ms** (copies only written ranges via `vm_fork_ranges`: ~1.4 MiB instead of 11.6 MiB).
    - Idle shell CPU usage: **0.2–0.4% of one core** (deadline-aware `vm_wake_in_ms` sleep).
  - **Execution Speed**: Monolithic fat-LTO `br_table` Wasm superblock interpreter (no JIT yet; 16,384-slot block cache, ~100% block coverage). Runs at **250–590 MIPS** on Apple M3 Max (**120–330 MIPS** on CI x86-64 Linux). Measured slowdown running **unmodified RV64 Node.js v25** vs native Node (`bench/PERFORMANCE.md`):
    - I/O & V8-runtime-bound: `http-throughput` **48x**, `object-create` **63x**, `json-parse` **77x**, `string-ops` **99x**.
    - Mixed: `react-like` **160x**, `array-sort` **162x**, `regex` **234x**, `crypto-hash` **263x**.
    - Tight CPU loops: `fib` **523x**, `buffer-ops` **814x**, `math-compute` **1,248x**, `loop-compute` **1,278x**.
  - **SMP / Threading**: Cooperative multithreading (16 thread slots × 544 B inside 38,400-byte `Vm` struct) switching at syscall boundaries (`clone`/`futex`/`epoll_pwait`) over shared Wasm memory (`+atomics`+`bulk-memory`); multi-process `fork` runs parallel Wasm instances across Web Workers.
  - **FS I/O**: Shared-memory `FS_PENDING` request protocol to JS `MemFS` (645–748 ns per 4 KiB pread/pwrite); `/dev/null`, `/dev/zero`, `/dev/urandom` handled zero-exit inside Wasm.
  - **Snapshot**: Built-in MemFS + VM snapshot serialization (`runners/riscv/host/snapshot-format.mjs`).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (`riscv` runner: RV64GC Linux userland emulator in Wasm, no guest kernel). *(Repo also bundles peer runners for host-JS `node`, `wasm32-wasip1`, and `boa` JS — only the `riscv` runner is Track B1.)*
  - **Guest Arch & ABI**: **RV64GC + Zba/Zbb/Zbs/Zicond** (passes 152/152 `riscv-tests` + 204/204 `riscv-arch-test` 3.10.0 signatures matching Linux). Supports **static, PIE, and dynamic (`PT_INTERP` / `ld-musl`)** ELF64 binaries + `#!` scripts.
  - **Syscall Coverage**: **139** implemented RV64 Linux syscalls verified in authoritative generated `wasm/nano-syscalls.json` (README prose conservatively states 110; `riscv-runner.md` says ~80 — the live manifest has 139!), covering `fork`/`clone`/`execve`/`wait4`, pipes, POSIX signals with real signal frames, `epoll`/`ppoll`/`timerfd`, `futex`, `brk`/`mmap`, sockets + virtual HTTP server injection, and TTY line discipline (`vte`).
  - **Real Workloads**: Verified running **BusyBox**, **Alpine dynamic `ld-musl` + `apk`**, **real RV64 Node.js v25** (with `require()`, `fs`, `crypto`, `http`, streams, async/await), **TypeScript compiler (`tsc`), ESLint, Prettier**, and loopback HTTP preview servers (`virtual-server.mjs`).
  - **Supported Hosts**: Cross-origin isolated Web browsers (COOP/COEP + `SharedArrayBuffer`) and Node.js 20+.

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: Release `v1.0.0-rc.5` assets: `nano.min.wasm` = **2.52 MB** (2,518,470 B, bare slim emulator); `nano.busybox.wasm` = **3.32 MB** (3,318,672 B, with embedded BusyBox); full offline bundle (`make build-full` with BusyBox + Node.js + devenv) = **~68 MB**; npm tarball = **3.30 MB**.
  - **Minimal Rootfs Size**: ~0.8–1 MB BusyBox ELF; on-demand signed app catalog (`userland-run/catalog`).
  - **Idle RSS & Virtual Memory**: `Vm` struct = 38.4 KB; guest RAM configurable up to 2 GB Wasm32 max (demo reserves ~1.8 GB; forked child copies ~1.4 MiB active data).
  - **Isolation / Security Boundary** (verified in `docs/trust-model.md`):
    - `riscv` tier is **strictly isolated from the host** inside Wasm linear memory (bounds-mapped RAM, page 0 traps to `SIGSEGV`, range-checked syscall copies, CPU `maxSteps` & `ramMB` caps, optional `setNetwork({ disabled: true })`).
    - **Caveat documented in `docs/trust-model.md`**: Within NanoVM's internal `kernel/`, `riscv` runs as trusted `vm-init` and bypasses per-process kernel capability scopes (it sees the entire MemFS; isolate sensitive data in a separate kernel instance). Separately, NanoVM's optional `node` host-delegate tier is **explicitly NOT a sandbox** (runs on host V8 with `node:fs` / browser globals).

---

### 9. `yomaytk/elfconv`

- **Metadata**:
  - **Repository**: `https://github.com/yomaytk/elfconv` (successor to archived `AkihiroSuda/myaot`)
  - **Local Clone Path**: `repos/b1/yomaytk__elfconv`
  - **Stars / Last Commit**: ★451 | `8bfe808` (2026-07-06, Release `v1.0.0` 2026-03-30)
  - **License**: `Apache-2.0` (verified in `LICENSE`; includes Remill `Apache-2.0` and Emscripten-derived `js-kernel.js` `MIT`)
  - **Language & Embeddability**: C++ (LLVM + Remill lifter + Emscripten/WASI-SDK toolchain) + JS browser kernel (`browser/js-kernel.js`). Functions as an **offline AOT compiler** producing standalone `.wasm` + JS modules that can be embedded in any browser or WASI runtime.

- **Constraint 1 — Performance**:
  - **Startup & Translation Overhead**: Offline AOT compilation step (ELF → Remill LLVM IR → Wasm) takes seconds to minutes per binary ahead of time; **runtime startup** of the resulting `.wasm` is standard Wasm instantiation (milliseconds).
  - **Execution Speed (Near-Native Wasm!)**: Verified benchmarks in `README.md` comparing AArch64 ELF → `elfconv` Wasm vs compiling the same C source directly to Wasm:
    - *Browser (Emscripten)*: `eratosthenes_sieve`: 0.692 s vs 0.567 s (**82%** of direct-compiled Wasm); `LINPACK`: 1,256 vs 1,617 MFLOPS (**78%**); `mnist` neural net: 2.255 s vs 2.138 s (**96%**).
    - *WASI*: `eratosthenes_sieve`: 0.608 s vs 0.362 s (**60%**); `LINPACK`: 2,720 vs 4,821 MFLOPS (**56%**); `mnist`: 2.302 s vs 2.271 s (**96%**).
    - Dramatically faster than interpretive emulators (10x+ faster than v86/container2wasm).
  - **SMP / Threading & Fork**: Experimental **`fork()` and `execve()`** in Browser mode via `browser/js-kernel.js` + Web Workers + SharedArrayBuffer (running GNU Bash + BusyBox multi-process pipelines in browser demo).
  - **FS I/O**: Emscripten virtual FS in browser; WASI preopens in WASI runtimes.
  - **Snapshot**: None built-in (except internal memory copying during browser `fork()`).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3 (AOT-translated)** — executes unmodified static native ELF binaries converted AOT to Wasm without source code and without a guest kernel, linked with a userspace Linux syscall runtime. (Cannot dynamically execute arbitrary JIT/self-modifying guest code or newly downloaded native ELFs without re-running the offline AOT lifter.)
  - **Guest Arch & ABI**: **AArch64 static ELF64** (x86-64 support WIP via `ECV_X86=1`). **No dynamic linking** (`.so` / `ld.so` unsupported).
  - **Syscall Coverage** (verified directly in `runtime/syscalls/*.cpp` — critical correction over raw `case` counts!):
    - `SyscallBrowser.cpp`: 89 total cases, 11 `EMPTY_SYSCALL`/`ENOSYS` → **~78 implemented syscalls** (incl. experimental `fork`/`execve`, pipes, basic files/time/mmap).
    - `SyscallWasi.cpp`: 345 switch entries, **312 unimplemented** → only **~33 implemented syscalls** (no `fork`/`execve`).
    - `SyscallNative.cpp`: 364 switch entries, **310 unimplemented** → **~54 implemented syscalls**.
  - **Real Workloads**: Verified running **GNU Bash + BusyBox** (browser demo with `fork`/`execve`), C/C++/Rust CLI utilities, LINPACK, MNIST C inference. Cannot run dynamically linked userlands (`apk`/`apt`), V8/Node.js JIT, or arbitrary runtime-compiled ELF binaries.
  - **Supported Hosts**: Web browsers (COOP/COEP + SAB for `fork()`), WASI runtimes (WasmEdge, Wasmtime) across Linux/macOS/Windows. (Note: the *build/lifting container* uses LLVM/Remill on Linux x64/arm64, while the *output runtime* is pure portable Wasm.)

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine / Translator Size**: Release `v1.0.0` translator tarballs: `linux-aarch64` = **4.34 MB** (4,336,776 B), `linux-amd64` = **6.27 MB** (6,274,212 B). Output `.wasm` binary size scales with lifted ELF code size (typically larger than source-compiled Wasm due to lifted machine-state semantics).
  - **Minimal Rootfs Size**: Zero for single-binary Wasm apps; custom bundled VFS for Bash+BusyBox.
  - **Idle RSS & Threads**: Standard Wasm runtime footprint; 1 Worker per forked child in browser mode.
  - **Isolation / Security Boundary**: Strong Wasm + WASI/browser linear memory isolation; no direct host OS access beyond WASI preopens or Emscripten VFS.

---

### 10. `libriscv/libriscv`

- **Metadata**:
  - **Repository**: `https://github.com/libriscv/libriscv`
  - **Local Clone Path**: `repos/b1/libriscv__libriscv`
  - **Stars / Last Commit**: ★1,145 | `910a549` (2026-12-23, Release `v1.23` 2026-12-25)
  - **License**: `BSD-3-Clause` (verified in `LICENSE`)
  - **Language & Embeddability**: C++17 library with C API (`c/libriscv.h`), CMake/Debian packaging, and standalone CLI (`emulator/rvlinux`). Specifically engineered for embedding in game engines, web servers (`drogon-sandbox`), and plugin hosts.

- **Constraint 1 — Performance**:
  - **Startup & Call Latency**: **Industry-leading latency**: **~3 ns** VM function call round-trip (`README.md`, 5.25–7.25x faster than Wasmtime for short function calls); **~1 µs** ephemeral CoW VM fork/spawn (`drogon-sandbox`); **~2 ns** custom syscall dispatch (`docs/SYSCALLS.md`).
  - **Execution Speed**:
    - *Interpreter*: Fastest register-machine RISC-V interpreter (beats `wasm3` on STREAM and interpreters on CoreMark 1.0, `README.md`).
    - *`libtcc` JIT* (`RISCV_LIBTCC=ON`): **2–5x** speedup over interpreter across Linux, macOS, Windows, FreeBSD, Android.
    - *C99 Binary Translation / Embeddable AOT* (`RISCV_BINARY_TRANSLATION=ON`): **Up to 20x** over interpreter — achieves **CoreMark 38,223 vs 41,382 native (~92% of native speed!)**, and can emit freestanding C99 or `.dll`/`.so` or cross-compile to Wasm.
    - *Direct Wasm Binary Emitter*: Includes a 3,013-LOC RISC-V → Wasm emitter (`lib/libriscv/wasm/wasm_emit.cpp`, Emscripten-compatible).
  - **SMP / Threading**: Cooperative userspace threading (`lib/libriscv/linux/`), plus multi-instance CoW concurrency across host threads (execute segments automatically shared across all VM instances).
  - **Snapshot / Fork**: First-class **pause/resume on any instruction**, cross-host VM state serialization/deserialization, and sub-microsecond CoW VM forking (`Machine` copy constructor).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3- (Minimal Linux ABI Sandbox)** — `README.md` explicitly lists *"Wide support for Linux system calls"* as a **Non-goal**. Designed for sandboxed single-process ELF plugins/scripts rather than full multi-process Linux distros.
  - **Guest Arch & ABI**: **RVA23U64** (`RV32GCVB`, `RV64GCVB` incl. V vector extension, experimental `RV128G`). Supports static ELF, **dynamic linking & runtime `dlopen()`**, and even sandboxing guest JITs (V8/LuaJIT execute-segment detection).
  - **Syscall Coverage**: **~76** Linux syscall handlers verified across `lib/libriscv/linux/system_calls.cpp` (71 handlers) + `syscalls_mman.cpp` (5 handlers), plus basic `poll`/`select`/`epoll` helpers (`brk`, `mmap`, `exit`, `read`/`write`, basic file/socket/clock calls). No full multi-process `fork()`+`execve()` shell environment or `/proc` tree.
  - **Real Workloads**: Verified running **DOOM 1** (~2% CPU at 60 fps), CoreMark, C/C++/Rust/Nim/Nelua/Zig/Go plugins, LuaJIT/V8 embedded runtimes, and single-process CLI utilities. **Not** suitable for running `bash` pipelines, `apk`/`apt`, `git`, or full Linux container rootfs images.
  - **Supported Hosts**: Linux, macOS, Windows (MSVC/Clang-cl/MinGW), FreeBSD, Android, Consoles, and WebAssembly (Emscripten).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: Compact C++ library (~20k LOC base; ~35k LOC with RVA23 + binary translation).
  - **Minimal Rootfs Size**: Zero (single ELF binary loaded directly from memory buffer).
  - **Idle RSS & Virtual Memory**: **<40 KB** total memory for small guests (e.g., `fib.c`), with automatic read-only execute-segment sharing across thousands of CoW-forked VMs.
  - **Thread Count**: Zero background threads (runs synchronously on caller's thread).
  - **Isolation / Security Boundary** (verified in `SECURITY.md`): **CRITICAL CAVEAT**: Speculation-safe, bounds-checked sandbox with instruction limits and strict memory caps **ONLY WHEN** Linux filesystem syscalls, socket syscalls, AND binary translation are **disabled** (`SECURITY.md`: *"Do not use binary translation in production at this time. Do not use linux filesystem or socket system calls in production at this time."*). Enabling `setup_linux_syscalls(true, true)` forwards host FS/sockets without a hardened VFS.

---

### 11. `sysprog21/rv32emu` (User-Mode Tier)

- **Metadata**:
  - **Repository**: `https://github.com/sysprog21/rv32emu` *(Cross-track note: `rv32emu` also supports full-system RV32 Linux kernel boot, which belongs in Track A2; this B1 entry evaluates ONLY its unprivileged user-mode ELF + syscall emulation tier.)*
  - **Local Clone Path**: `repos/b1/sysprog21__rv32emu`
  - **Stars / Last Commit**: ★606 | `02e5042` (2026-12-21, Release `v1.3` 2026-11-11)
  - **License**: `MIT` (verified in `LICENSE`)
  - **Language & Embeddability**: C99 + C11 atomics; embeddable as a C/C++ library (`make library`, `include/rv32emu.h`) and Emscripten WebAssembly module (`make wasm_defconfig`).

- **Constraint 1 — Performance**:
  - **Execution Speed (Tiered JIT + AOT + Browser Wasm T1C JIT!)** (verified in `docs/benchmark.md`, Threadripper 2990WX):
    - *User-Mode Interpreter*: Dhrystone **2,496 DMIPS**, CoreMark **2,061 iter/s** (`sha512`: 204 s, `qsort`: 80 s).
    - *User-Mode T1C Tier-1 JIT*: Dhrystone **20,594 DMIPS (8.3x)**, CoreMark **18,875 iter/s (9.2x)** (`sha512`: 18 s, `qsort`: 14 s; 3.4x–13x across 12 programs).
    - *User-Mode Tier-2 LLVM AOT*: Dhrystone **41,861 DMIPS (16.8x)**, CoreMark **21,135 iter/s (10.3x)** (`sha512`: 11 s, `qsort`: 6.4 s).
    - *WebAssembly T1C JIT (`docs/wasm.md`)*: Dynamically compiles hot RV32 basic blocks (absorbing up to 15 successors, using Wasm tail-call optimization `TCO`) into small shared-memory Wasm modules at runtime inside Chrome 112+, Firefox 121+, Safari 18.2+!
  - **SMP / Threading**: Single-hart user-mode execution; browser pthread pool uses 4 workers for SDL audio.
  - **Snapshot**: No general user-mode checkpointing.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3- (Newlib User-Mode Only)** — user-mode does **not** emulate Linux multi-process POSIX (`fork`/`exec`/`mmap`/`sockets`/`epoll`); full Linux workloads require `rv32emu`'s system mode booting an RV32 Linux kernel (Track A2).
  - **Guest Arch & ABI**: **RV32IMAFDCV + Zba/Zbb/Zbc/Zbs** (32-bit RISC-V static Newlib ELF32 binaries only).
  - **Syscall Coverage**: Only **10 Newlib syscalls** (`write`, `exit`, `brk`, `gettimeofday`, `clock_gettime`, `close`, `lseek`, `read`, `fstat`, `open`) + 4 SBI helpers + custom SDL2 display/audio syscalls verified in `src/syscall.c`.
  - **Real Workloads (User-Mode)**: Standalone static RV32 C/Newlib binaries, benchmarks (Dhrystone, CoreMark, BYTEmark), **DOOM (1993)**, **Quake** (with SDL2 graphics/audio in native and Wasm). Cannot run Linux shells (`sh`/`bash`), `python3`, `node`, `git`, or dynamic musl/glibc ELFs in user-mode.
  - **Supported Hosts**: Linux, macOS, Windows (native C99 + SDL2), and Web browsers (Wasm with TCO; Emscripten 3.1.51+).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: Compact C binary (few hundred KB); T1C code buffer configurable (up to 64 MiB in system mode).
  - **Minimal Rootfs Size**: Zero (runs standalone ELF32 files).
  - **Idle RSS & Virtual Memory**: Demand-grown Wasm linear memory (untouched guest pages stay unallocated on first run; `docs/wasm.md`).
  - **Isolation / Security Boundary**: Educational/high-speed emulator; natively forwards `open`/`read`/`write` to host OS without a VFS jail (Wasm build inherits browser Wasm linear-memory containment; falls back to interpreter if browser CSP blocks runtime Wasm compilation).

---

### 12. `qilingframework/qiling`

- **Metadata**:
  - **Repository**: `https://github.com/qilingframework/qiling`
  - **Local Clone Path**: `repos/b1/qilingframework__qiling`
  - **Stars / Last Commit**: ★6,220 | `86c927c` (2026-09-05, Release `v1.4.11` 2026-09-06)
  - **License**: `GPL-2.0-or-later` (verified in `COPYING` & `pyproject.toml`)
  - **Language & Embeddability**: Python framework backed by **Unicorn Engine** (C / QEMU TCG). Embeddable in Python tools (`pip install qiling`) + CLI (`qltool`) + GDB/IDA Pro plugins.

- **Constraint 1 — Performance**:
  - **Startup & Command Overhead**: High (~100–500 ms Python + Unicorn initialization + ELF/shared-lib loading in Python).
  - **Execution Speed**: CPU instructions execute via Unicorn's QEMU TCG dynamic binary translator (~5–15x slower than native), **but every Linux syscall transitions into Python** (~10–100+ µs per syscall), making syscall-heavy workloads orders of magnitude slower than C/Rust B1 engines.
  - **SMP / Threading**: Cooperative software multi-threading implemented in Python (`qiling/os/linux/thread.py`); single-threaded host execution (Python GIL).
  - **FS I/O**: Python-mapped virtual rootfs (`rootfs` directory + virtual FS overrides `add_fs_mapper`).
  - **Snapshot / Fork**: Supports VM state save/restore (`ql.save()` / `ql.restore()`) and reverse debugging; no fast CoW multi-process fork scaling.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3** (Cross-OS, multi-architecture binary emulation & instrumentation framework — runs Linux ELFs on macOS/Windows without a Linux kernel).
  - **Guest Arch & ABI**: **8 architectures**: x86, x86-64, ARM, ARM64, MIPS, RISC-V, PowerPC, 8086; also emulates Windows PE, macOS Mach-O, BSD, Android, UEFI, DOS. Supports static and **dynamically linked Linux ELFs** (loads `ld.so`/`.so` from `rootfs`).
  - **Syscall Coverage**: **149** POSIX syscall handler functions verified in `qiling/os/posix/syscall/*.py` (covering files, `mmap`/`brk`, basic `clone`/`fork`/`execve`, sockets, signals, `futex`, `ioctl`, `prctl`). Coverage is breadth-first for reverse engineering / IoT firmware analysis rather than POSIX conformance.
  - **Real Workloads**: Verified running IoT ARM/MIPS `httpd` servers, BusyBox applets, dynamically linked Linux binaries, shellcode, and malware samples for instrumentation/fuzzing. Too fragile and slow for interactive developer toolchains (`git`, `node`, `gcc`, `apt`).
  - **Supported Hosts**: Linux, macOS, Windows (native Python + Unicorn C library). **No WebAssembly / browser support.**

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Size**: Python runtime + Unicorn shared libraries (~30–60 MB installed footprint).
  - **Minimal Rootfs Size**: Requires target-arch rootfs (`examples/rootfs/<arch>_linux`, few MB for minimal libs).
  - **Idle RSS**: ~40–100 MB+ RSS per Python process.
  - **Isolation / Security Boundary**: Provides configurable rootfs chroot and API hooks, **but designed as a security-analysis/RE framework, NOT a hardened multi-tenant sandbox** (host filesystem leakage via misconfigured mappers/symlinks and QEMU/Unicorn/Python memory-safety attack surface; runs in the host process without OS-level containment).

---

### 13. `lunixbochs/usercorn` *(Historical / Unmaintained Reference)*

- **Metadata**:
  - **Repository**: `https://github.com/lunixbochs/usercorn`
  - **Local Clone Path**: `repos/b1/lunixbochs__usercorn`
  - **Stars / Last Commit**: ★908 | `c26ba68` (2019-03-19 — **unmaintained for >7 years**)
  - **License**: `MIT` (verified in `LICENSE`)
  - **Language & Embeddability**: Go (cgo bindings to Unicorn, Capstone, Keystone) + embedded Lua scripting/debugger.

- **Constraint 1 — Performance**:
  - **Execution Speed**: Unicorn TCG JIT + cgo boundary overhead on every syscall/hook (significant cgo call tax); supports full instruction-level recording to `.uc` trace files for rewind/replay.
  - **SMP / Threading / Fork**: Single-process oriented; basic syscall stubs; `mmap` on files copies entire file into memory (`README.md`).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3-** (Cross-OS multi-arch binary analysis emulator).
  - **Guest Arch & ABI**: x86, x86-64, ARM, ARM64, MIPS, SPARC (Linux ELF, Darwin Mach-O, BSD, CGC DECREE). Best supported: x86-64 Linux & DECREE.
  - **Syscall Coverage**: **89** POSIX methods verified in `go/kernel/posix/*.go` (author states *"maybe 20% of the posix syscalls implemented"* in `README.md`).
  - **Real Workloads**: Basic static binaries and BusyBox (`README.md`); unable to run modern glibc/Node/Python/compiler toolchains.
  - **Supported Hosts**: Linux, macOS, BSD (requires outdated Unicorn/Capstone/Keystone unstable C deps). No Wasm support.

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Size**: Go binary + Unicorn/Capstone/Keystone native libraries (~20–40 MB).
  - **Isolation / Security Boundary**: Analysis/debugging tool with basic path prefixing; **not a security sandbox** and unmaintained since 2019.

---

### 14. `larkmjc/rv8` (`rv-sim` / `rv-jit`) *(Historical / Unmaintained Reference)*

- **Metadata**:
  - **Repository**: `https://github.com/larkmjc/rv8` *(Cross-track note: `rv-sys` full-system mode belongs in Track A2; this B1 entry covers only `rv-sim` and `rv-jit`.)*
  - **Local Clone Path**: `repos/b1/larkmjc__rv8`
  - **Stars / Last Commit**: ★727 | `8342590` (2018-09-23 — **unmaintained for >8 years**)
  - **License**: `MIT` (verified in `LICENSE`)
  - **Language & Embeddability**: C++14 standalone tools (`rv-sim`, `rv-jit`) + internal static libs (`libriscv_asm/elf/model/util`).

- **Constraint 1 — Performance**:
  - **Execution Speed**: `rv-jit` features a hybrid interpreter + hot-trace x86-64 JIT compiler (translating RV `IM` with dynamic trace linking, inline call caching, L1 jump target cache, macro-op fusion; `AFD` interpreted). Historically notable for beating QEMU-user on integer RISC-V benchmarks in 2017–2018.
  - **SMP / Snapshot**: Single-threaded user-mode; no snapshotting.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3-** (Minimal static ELF proxy simulator).
  - **Guest Arch & ABI**: RV32IMAFDC / RV64IMAFDC static ELF binaries only.
  - **Syscall Coverage**: **42** Linux syscalls verified in `src/abi/unknown-abi.h` (basic file I/O, `brk`, `mmap`, `fstat`, `clock_gettime`, `uname`, `exit`/`exit_group`; delegates directly to native host OS).
  - **Real Workloads**: Small static C/Newlib/musl benchmarks (`dhrystone`, `hello-world`, QEMU ISA tests); cannot run dynamic userlands, shells with pipelines, or modern runtimes.
  - **Supported Hosts**: **x86-64 hosts only**: Linux, macOS (Intel), FreeBSD (alpha). No ARM64, Windows, or WebAssembly support.

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Size**: Small C++ binaries (few MB).
  - **Isolation / Security Boundary**: **NOT isolated** — uses a shared host/guest virtual address space (`0x1000–0x7ffdffffffff` guest, `0x7ffe00000000+` host) and proxies syscalls straight to the host kernel (`README.md`).

---

### 15. `microsoft/litebox`

- **Metadata**:
  - **Repository**: `https://github.com/microsoft/litebox`
  - **Local Clone Path**: `repos/b1/microsoft__litebox`
  - **Stars / Last Commit**: ★3,407 | `ddd6de0` (2026-12-22, Release `v0.2.0`)
  - **License**: `MIT` (verified in `LICENSE` & `README.md`)
  - **Language & Embeddability**: Modular Rust workspace (21 crates separating "North" shims like `litebox_shim_linux` from "South" platforms like `litebox_platform_windows_userland` and `litebox_platform_linux_userland`, plus `litebox_syscall_rewriter` and `litebox_packager`). Embeddable as Rust libraries or run via `litebox_runner_linux_on_windows_userland` / `litebox_runner_linux_userland` CLIs.

- **Constraint 1 — Performance**:
  - **Startup & Command Overhead**: Millisecond-scale native Rust startup (loads `.tar` archive into in-memory `InMem` + `tar_ro` FS; Linux runner supports `mmap` CoW regions for pre-rewritten ELFs).
  - **Execution Speed (Native CPU + Zero-Kernel-Trap Syscall Trampolines)**: Unlike interpreters/JITs, LiteBox executes guest x86-64 instructions **natively on the host CPU** and uses `litebox_syscall_rewriter` (`iced-x86`) to patch ELF `syscall` (`0F 05`) instructions into direct userspace `JMP rel32` trampolines into `litebox_shim_linux` — avoiding `ptrace`/kernel trap transitions on every syscall.
    - Verified UnixBench results (`dev_bench/unixbench/README.md`): **`whetstone-double` = 4,619.8 vs 4,618.8 MWIPS native (1.0002x — effectively 0% CPU overhead!)**; **`execl` = 166.0 vs 4,368.0 lps (96.2% overhead)** due to userspace ELF reload/setup cost.
  - **SMP / Threading**: Multi-threaded guests map to native host OS threads (Win32 `CreateThread` + `WRFSBASE` per-thread `%fs` base in `litebox_platform_windows_userland/src/lib.rs:94`, or host threads on Linux).
  - **FS I/O**: Pure in-memory `InMem` writable overlay over read-only `.tar` layer (`tar_ro`), giving fast memory-speed file ops with zero host disk touches.
  - **Snapshot / Fork**: **No `fork()` yet** (`dev_bench/unixbench/README.md:57`: `context1`, `spawn`, `shell1`, `shell8` skipped until `fork` is added); `execve` works; no VM checkpoint/restore API.
  - **Concurrency Limits**: Bounded by host process virtual address space (single process hosts guest threads).

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3 (Binary-Rewriting Userspace Library OS)** — runs unmodified x86-64 Linux ELF binaries (after `litebox_syscall_rewriter` patches `syscall` sites) with a Rust userspace Linux syscall shim and **no guest kernel**.
  - **Guest Arch & ABI**: **x86-64 Linux ELF64 only** (`#![cfg(all(target_os = ..., target_arch = "x86_64"))]`). Supports static AND **dynamically linked ELFs** (`.so` shared libraries packaged and rewritten inside `--initial-files <rootfs.tar>` via `litebox_packager`, plus `#!` shebangs). Explicitly **cannot** intercept dynamically JIT-emitted `syscall` instructions or Bun-packaged binaries (`litebox_syscall_rewriter/src/lib.rs:10,127`).
  - **Syscall Coverage**: **106** unique `SyscallRequest` handlers implemented in `litebox_shim_linux/src/lib.rs` (zero inline `ENOSYS` stubs in the match; `litebox_common_linux` defines ~175 request variants), covering files/VFS, `mmap`/`mprotect`/`mremap`/`brk`, signals (`rt_sigaction`/`rt_sigprocmask`/`rt_sigreturn`), `pipe`, `epoll`, `eventfd`, `AF_UNIX` + TCP/UDP via userspace `smoltcp` netstack (over optional TUN device on Linux), and `execve` / threads. Missing `fork()`.
  - **Real Workloads**: Verified directly in CI integration suites (`litebox_runner_linux_on_windows_userland/tests/run.rs` & `litebox_runner_linux_userland/tests/run.rs`): **Python 3** (including interactive Python REPL over PTY on Linux), **Node.js** (passing on **both** Linux AND Windows userland!), `ls`, `curl`, `iperf3`, and UnixBench (`dhry2reg`, `whetstone-double`, `execl`, `fstime`, `pipe`, `syscall`).
  - **Supported Hosts**: **Unprivileged Linux x86-64** and **unprivileged Windows x86-64** (zero Windows kernel driver, zero Hyper-V, zero WSL, zero admin privileges — uses only standard Win32 user-mode APIs: `VirtualAlloc2`, `VirtualProtect`, `AddVectoredExceptionHandler`, `CreateThread`, `WRFSBASE`). **Does NOT support macOS, ARM64 hosts, or WebAssembly** (also has privileged/confidential South platforms for SEV-SNP and LVBS, outside B1 scope).

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine Binary Size**: Release Rust runner binary (`litebox_runner_linux_userland` / `litebox_runner_linux_on_windows_userland`, few MB; no prebuilt GitHub release assets attached to `v0.2.0`).
  - **Minimal Rootfs Size**: Self-contained `.tar` bundle created by `litebox_packager` containing only the target binary and its `ldd` shared libraries.
  - **Idle RSS & Virtual Memory**: Minimal Rust runtime + in-memory `.tar` data (`mmap`-backed on Linux, `std::fs::read` on Windows) + guest memory allocations.
  - **Thread Count**: 1 host thread per guest thread (+ 1 optional network worker thread when `--tun-device-name` is set on Linux).
  - **Isolation / Security Boundary & Host-Leak Risks**: **CRITICAL SOURCE-VERIFIED CAVEAT**:
    - Both `litebox_platform_windows_userland/src/lib.rs:6-7` and `litebox_platform_linux_userland/src/lib.rs:6-7` explicitly state: ***"The guest shares the host process's address space, so this platform does not isolate host memory from the guest: guest code or fixed-address mappings can read or overwrite it."***
    - `litebox_syscall_rewriter/src/lib.rs:8` further states: *"This approach is not 100% foolproof, and should not be considered a security boundary."* (Unpatchable syscalls are poisoned with `ICEBP; HLT` `F1 F4` so they trap.)
    - On **Linux userland**, `LinuxUserland::enable_seccomp_filter()` (`litebox_platform_linux_userland/src/lib.rs`) locks the entire host process to a minimal host-kernel syscall allowlist (drastically reducing host-kernel attack surface like gVisor, though in-process LiteBox memory remains shared). On **Windows userland**, no Win32 AppContainer or address-space boundary isolates guest code from the host process — strong memory isolation in LiteBox requires pairing the same North shim with its hardware/confidential South platforms (SEV-SNP / LVBS).

---

### 16. `Yhozen/pisco` (`base/linux-x64`)

- **Metadata**:
  - **Repository**: `https://github.com/Yhozen/pisco` *(Picked up via cross-track deduplication handoff from Track A1)*
  - **Local Clone Path**: `repos/b1/Yhozen__pisco`
  - **Stars / Last Commit**: ★5 | `4f218c5` (2026-12-25, Release `v0.4.0` 2026-12-09, >600 PRs)
  - **License**: **`GPL-2.0-or-later`** for PISCO's own code and the entire `base/linux-x64` runtime (`rt/core.c`, `rt/clock.c`, `rt/builtins.c`, `rt/linux-x64/`), REUSE-verified in `LICENSING.md` & `REUSE.toml` (note: separate CLI tool `crates/shaders` is `GPL-2.0-only` from XCL and is never linked into `app.wasm`).
  - **Language & Embeddability**: Rust AOT lifter (`crates/lifter`) + `pisco` image builder/runner (`crates/pisco`) + C userspace runtimes (`rt/`) + JS browser/Node host (`web/kernel.mjs`, `web/run-node.mjs`). Builds OCI-layout `.wasm` app images runnable in any static browser page (with COOP/COEP) or Node.js 24+.

- **Constraint 1 — Performance**:
  - **Startup & Fork/Exec Overhead** (verified in `docs/speed.md` & `docs/neofetch.md`):
    - 29-line lifted program start-to-end in Node.js 24 on Apple M1: **59 ms** (Node alone: 29 ms → **~30 ms** runtime startup); on Linux Xeon: **78 ms** (Node alone: 24 ms).
    - **`fork()` latency**: copies full process memory (~64–72 MiB for static `bash`) into a new Wasm instance & Web Worker in **~20 ms per fork** (`docs/neofetch.md`). Running full `neofetch` (83 processes: **82 forks + 10 execs** of `bash` & `busybox`) completes in **~7 seconds** in Node.js!
  - **Execution Speed (AOT Recompilation to C → Wasm — Near-Native!)** (verified in `docs/speed.md`):
    - Nothing is interpreted or JIT-translated at runtime: `crates/lifter` lifts x86/x86-64 functions ahead-of-time to C (using lazy flags, separate `rt_gm_base` guest memory object for alias-free register allocation, V8 TurboFan tier-up self-call loop counters) and compiles with `clang` (`wasi-sdk`) to `.wasm`.
    - **Stockfish 19 `bench`** on Apple M1 in Node.js: **492,782 nodes/s** = **79% of Apple Rosetta 2** (626,986), **40% of native arm64** (1,239,659), and **6.1x faster than DAISY's lifted arm64** (80,697)! On Linux Xeon: 335,380 nodes/s vs ~700,000 native SSE4.1 (**~48% of native x86-64**).
    - Offline build time: ~2 minutes to lift & compile `bash` + `busybox` (`neofetch` image); ~19 minutes (2 cores) for Stockfish 19.
  - **SMP / Threading**: Multi-process `fork`/`execve`/`wait4` runs each process in its own Web Worker over a shared `SharedArrayBuffer` process/pipe table (`web/kernel.mjs`, 64 KiB ring per pipe via Atomics); `clone(CLONE_VM)` guest threads are currently refused (`-ENOSYS`) in `rt/linux-x64/syscall.c:139`.
  - **FS I/O**: Read-only embedded image VFS in `base/linux-x64` (OPFS/writable FS used in other runtimes).
  - **Snapshot**: Deterministic replay via virtual clock (`SW_CLOCK`, deterministic `getrandom` fill `0x50` in `syscall.c:171`), no general live checkpoint API.

- **Constraint 2 — Simulatable System**:
  - **Fidelity Tier**: **L3 (AOT-Lifted Static ELF + Userspace Syscall Runtime)** — converts unmodified static x86-64 Linux ELF binaries offline to `.wasm` modules and runs them on a clean-room C Linux syscall runtime with **no guest kernel**. (Also has non-Linux runtimes for Windows x86/x64, Xbox Series, PS5, DOS, .NET — out of B1's Linux focus.)
  - **Guest Arch & ABI**: **x86-64 static Linux ELF64** (`-static -no-pie`, musl; AArch64 and RV64 lifters/runtimes `rt/linux-a64`, `rt/linux-rv64` are WIP). **No dynamic linking** (`ld.so` unsupported); cannot execute arbitrary runtime-generated ELF/JIT code without re-lifting.
  - **Syscall Coverage**: **139** syscall `case` entries verified in `rt/linux-x64/syscall.c` (~100 active/stubbed handlers for files/read-only `statx`/`getdents64`, `mmap`/`mremap`/`brk`, `fork`/`vfork`/`execve`/`wait4`/`pipe2`, `#!` scripts, `uname`/`sysinfo`/generated `/proc`, clocks, `arch_prctl`; 14 write/mutation calls explicitly return `-EROFS`; 15 socket calls return `-EAFNOSUPPORT`/`-ENOTSOCK`; `clone(CLONE_VM)`, `clone3`, `epoll_create1`, `eventfd2`, `memfd_create`, `rseq` return `-ENOSYS`; signals are not delivered).
  - **Real Workloads (`base/linux-x64`)**: Verified in `docs/` & CI (`tests/run.sh`) running **`fastfetch` 2.71.0**, **`neofetch` 7.1.0** (10,572-line bash script executing lifted **GNU `bash` 5.2.37 + `busybox` 1.36.1** with 400 applets, `$(...)` subshells, pipelines, and 82 forks in both Node.js and headless Chrome!), and **`cowsay` 3.8.4 on lifted `perl`**.
  - **Supported Hosts**: Web browsers (Chromium/Firefox/WebKit; requires COOP/COEP + `SharedArrayBuffer` for multi-process `fork`) and Node.js 24+. (Offline `pisco` builder ships for Linux x86-64/ARM64 and macOS x86-64/ARM64.)

- **Constraint 3 — Footprint & Resource Consumption**:
  - **Engine / Lifted Module Size**: Release `v0.4.0` `pisco` CLI tarballs = **5.83–6.59 MB** (`macos-arm64` 5.83 MB, `linux-arm64` 6.22 MB, `linux-x86_64` 6.59 MB; optional in-browser `clang-wasm` = 67.2 MB). Lifted Linux modules (`docs/neofetch.md`): **`bash` = 3.7 MB**, **`busybox` = 6.4 MB**; `Stockfish 19` = 33.2 MB.
  - **Minimal Rootfs Size**: Recipe-built static rootfs (only the lifted `.wasm` modules + read-only data files; site demos `site-neofetch.tar.gz` = 1.6 KB wrapper + lifted modules).
  - **Idle RSS & Virtual Memory**: Each forked Linux process allocates its own Wasm linear memory (e.g., 64–72 MiB for `bash`), recycled by the browser supervisor to stay under WebKit's ~13×4 GiB shared-memory cap (`docs/neofetch.md`: `neofetch` peaks at 5 active memories).
  - **Isolation / Security Boundary**: Strong Wasm linear memory + Worker sandbox; `base/linux-x64` enforces a read-only filesystem (`-EROFS`) and zero network egress (`-EAFNOSUPPORT`), with `SW_STRICT=1` failing fast on any unimplemented syscall.

---

## Appendix: Linux-Only Unprivileged Comparison Baselines *(NOT Counted in Track B1 Total)*

These 3 Linux-only tools provide essential quantitative baselines to contrast cross-OS/Wasm Track B1 & A1 engines against native Linux-bound unprivileged isolation. None run on macOS, Windows, or WebAssembly, and none perform cross-ISA instruction translation on their own.

| Baseline (Repo) | Stars | Last Commit | License (Local) | Mechanism | Unprivileged Pod Compatibility | Startup Latency | CPU & Syscall Overhead | Binary / Footprint | Security Boundary |
|---|---|---|---|---|---|---|---|---|---|
| **`containers/bubblewrap`** (`bwrap`) | 10,103 | 2026-11-25 (`v0.13.1`) | `LGPL-2.1-or-later` (`COPYING`, `LICENSE`) | Linux `CLONE_NEWUSER` + mount/PID/IPC/net/UTS namespaces + `PR_SET_NO_NEW_PRIVS` + optional seccomp | **Blocked** in locked-down K8s Pods where unprivileged `userns` (`CLONE_NEWUSER`) is disabled or seccomp blocks `unshare` | **~1–3 ms** (single `clone`+`pivot_root`+`exec`) | **~1.0x native CPU & syscalls** (zero interception overhead after setup) | **~50–80 KB** C binary (`129 KB` source tar.xz); <1 MB RSS; 0 extra threads (trivial PID 1 reaper if `--unshare-pid`) | **Shared host Linux kernel** (strong FS/namespace jail, but kernel syscall bugs remain reachable unless paired with strict seccomp; watch `TIOCSTI` → `--new-session`) |
| **`proot-me/proot`** | 2,688 | 2026-10-02 (`v5.5.0`) | `GPL-2.0-or-later` (`COPYING`) | Linux `ptrace` (`PTRACE_SYSCALL`) + optional `SECCOMP_RET_TRACE` (`src/syscall/seccomp.c`) path/syscall rewriting | Runs where `ptrace` is permitted (no `CLONE_NEWUSER` needed!); **blocked** in Pods whose default seccomp profile blocks `ptrace` | **~2–5 ms** | **~1.0x CPU**, but **2x–10x+ slowdown on syscall/metadata-heavy workloads** (every intercepted syscall context-switches to `proot` tracer) | **1.84 MB** static release binary (`proot` v5.5.0); ~2–5 MB RSS; 1 tracer process | **NOT a security boundary!** Designed for unprivileged `chroot`/`mount --bind`/`binfmt_misc` compatibility; vulnerable to ptrace/TOCTOU/shared-memory path races and exposes full host kernel & network |
| **`google/gvisor`** (`gvisor/gvisor`, `runsc`) | 20,425 | 2026-12-26 (`release-20261226.0`) | `Apache-2.0` (`LICENSE`) | Go userspace Application Kernel (**Sentry** + **Gofer** + Netstack) intercepting syscalls via **`systrap`** (`SECCOMP_RET_TRAP`→`SIGSYS`, default since mid-2023) or deprecated **`ptrace`** (`PTRACE_SYSEMU`) — also supports optional KVM platform | Works without `/dev/kvm` in `systrap` (and `--rootless` with userns); **Linux 5.9+ x86-64/ARM64 only** | **~50–150 ms** direct (`runsc do` / OCI; higher via Docker, `g3doc/architecture_guide/performance.md`) | **~1.0x raw CPU & memory bandwidth**; high syscall/small-I/O/Redis overhead (`ptrace` worst; `systrap` cuts syscall latency substantially via shared stub memory; `gofer` adds FS crossing cost) | **61.3–65.9 MB** compressed release tarball (`tar.zstd`); **~15–30 MB+ fixed RSS** overhead per idle sandbox (Go runtime Sentry + Gofer); multiple Go runtime threads | **Strongest Linux userspace kernel sandbox**: intercepts **337** supported + **119** partially supported x86-64 syscalls (`pkg/sentry/syscalls/linux/linux64.go`) in memory-safe Go, drastically shrinking host kernel surface (`~50–70` host syscalls) |

**Local Clone Paths (Appendix)**:
- `repos/b1/containers__bubblewrap`
- `repos/b1/proot-me__proot`
- `repos/b1/google__gvisor` *(Note: GitHub redirects `google/gvisor` → `gvisor/gvisor`)*

---

## Excluded / Out-of-Scope Candidates Checked (With Exact Source-Verified Proof)

Every hyped 2024–2026 lightweight/micro-sandbox and related emulator was verified directly in source code or repository manifests before exclusion. Local source-verification clones live under `repos/b1/_excluded/`.

| Candidate Repository | Stars (2026-12) | License | Exclusion Category | Exact Source-Verified Proof |
|---|---:|---|---|---|
| **`capsulerun/vpod`** | 85 | Apache-2.0 | **Wrong Track (→ Track A2)** | `_excluded/capsulerun__vpod/README.md:20`: *"runs a complete RISC-V system (RV64GC, single vCPU) compiled to WebAssembly. Inside it boots a real Linux kernel with a real userspace."* Hardware/CPU emulator booting a real Linux kernel, not kernel-less syscall emulation. |
| **`boxlite-ai/boxlite`** | 2,796 | Apache-2.0 | **Requires Hardware Hypervisor (KVM / HVF / libkrun)** | `_excluded/boxlite-ai__boxlite/Cargo.toml:14,32` (`libkrun-sys`, `boxlite-hypervisor`) and `README.md:177` (*"a hardware-virtualized VM per box (KVM / Hypervisor.framework)"*). Cannot run unprivileged in no-KVM Pods or Wasm. |
| **`superradcompany/microsandbox`** | 9,600 | Apache-2.0 | **Requires Hardware Hypervisor (`libkrun` / KVM / HVF / WHP)** | `_excluded/superradcompany__microsandbox/Cargo.toml:121` (`msb_krun_utils = "=0.1.48"`) and `crates/network/lib/engine/netstack/backend.rs:1,8` (libkrun `NetBackend`). Boots microVMs via `libkrun`. |
| **`opensandbox-group/OpenSandbox`** | 18,627 | Apache-2.0 | **Requires Docker / Kubernetes / Firecracker / Kata** | `_excluded/opensandbox-group__OpenSandbox/README.md:37-58`: *"Docker (required for local execution)"*; production backends are Kubernetes + Firecracker/Kata/PeerPods. Orchestration layer, not unprivileged userspace emulation. |
| **`e2b-dev/E2B`** | 15,379 | Apache-2.0 | **Requires Firecracker KVM MicroVMs** | Cloud/infra Firecracker microVM sandbox requiring `/dev/kvm`; no software/cross-OS userspace emulation. |
| **`daytonaio/daytona`** | 71,058 | *(archived)* | **Archived / Docker & Cloud Container Orchestration** | GitHub API `archived: true` (pushed 2026-07-24); transitioned core to closed-source; relies on Docker/cloud containers. |
| **`modal-labs/modal-client`** | 547 | Apache-2.0 | **Closed-Source Cloud Runtime Client** | Python client SDK only; server-side sandboxes run on Modal's proprietary cloud gVisor/Firecracker infrastructure. |
| **`libkrun/libkrun`** / **`firecracker-microvm/firecracker`** | 3,102 / 38,725 | Apache-2.0 | **Hardware Hypervisor VMMs** | Require `/dev/kvm` (Linux) or Apple `Hypervisor.framework` (macOS) and boot guest kernels. |
| **`anthropics/sandbox-runtime`** (`srt`) | 8,604 | Apache-2.0 | **OS-Native Host Process Confinement (Not ELF/Syscall Emulation)** | `_excluded/anthropics__sandbox-runtime/README.md:5,107-108,155-156`: wraps native macOS `sandbox-exec` (Seatbelt) and Linux `bubblewrap`; executes host-native binaries only (cannot run Linux ELFs on macOS/Windows/Wasm). |
| **`nolabs-ai/nono`** | 5,614 | Apache-2.0 | **OS-Native Host Process Confinement (Not ELF/Syscall Emulation)** | `_excluded/nolabs-ai__nono/Cargo.toml:52` (`landlock = "0.4.7"`) + macOS Seatbelt; confines host-native processes using OS kernel policies without binary translation or Linux syscall emulation. |
| **`multikernel/sandlock`** | 669 | Apache-2.0 | **Linux-Only Kernel Primitives (Linux 6.12+)** | `_excluded/multikernel__sandlock/README.md:3-5,48`: requires **Linux 6.12+** Landlock ABI v6 + `seccomp-bpf` + `seccomp` user notification; Linux-only, no cross-OS or ELF emulation. |
| **`butter-dot-dev/bVisor`** | 224 | Apache-2.0 | **Linux-Only `seccomp` User Notifier Sandbox (No Cross-OS / No Binary Translation)** | `_excluded/butter-dot-dev__bVisor/README.md:11,57,158` (*"currently ships for Linux hosts only"*, *"built on Seccomp user notifier, a Linux kernel feature"*) & `src/core/Supervisor.zig:3,6,23,132` (`std.os.linux`, `linux.SECCOMP.notif`). Passes `clone`/`mmap`/`futex` directly to host Linux kernel and exposes host FS read-only with CoW writes; early PoC (last commit 2026-02-23). |
| **`sysprog21/elfuse`** | 294 | Apache-2.0 | **macOS-Only + Requires Apple `Hypervisor.framework`** | `_excluded/sysprog21__elfuse/README.md:5,11,104`: *"each guest runs inside a lightweight Hypervisor.framework VM"* + Apple Rosetta + `com.apple.security.hypervisor` entitlement. Fails no-hypervisor & cross-OS constraints. |
| **`linux-noah/noah`** | 1,938 | MIT/GPL *(archived)* | **Archived + macOS-Only + Requires Apple `Hypervisor.framework`** | `_excluded/linux-noah__noah/src/debug.c:3-4` & `src/mm/mmap.c:21` (`#include <Hypervisor/hv.h>`), `src/proc/fork.c:55`; GitHub `archived: true` (2020). |
| **`sysprog21/kbox`** | 104 | MIT | **Linux-Only + Boots Real Linux Kernel (LKL)** | `_excluded/sysprog21__kbox/README.md:4,10,64-68`: links real Linux kernel as library (LKL) and routes syscalls via Linux `seccomp`/`ptrace`. Linux-only and boots a real guest kernel. |
| **`ptitSeb/box64`** & **`ptitSeb/box86`** | 5,757 / 3,830 | MIT | **Linux-Only Compat Emulator (Not Cross-OS, Not a Sandbox)** | `_excluded/ptitSeb__box64/README.md:15` (*"on non-x86_64 Linux systems"*); forwards syscalls & wraps host Linux libraries directly without cross-OS syscall emulation or sandboxing (optional WoA DLL targets Windows PE, not Linux ELF sandbox). |
| **`FEX-Emu/FEX`** | 8,570 | MIT | **ARM64 Linux-Only Compat Emulator (Not a Sandbox)** | `_excluded/FEX-Emu__FEX/README.md:3` (*"x86 applications on ARM64 Linux devices"*) & `CMakeLists.txt:85-95` (Linux/Win64 ARM64EC only); forwards syscalls to host Linux kernel with no sandbox isolation. |
| **`qemu/qemu` (`qemu-user`)** | 14,294 | GPL-2.0 | **Same-OS Only (`linux-user` is Linux-only; Not a Sandbox)** | `linux-user/` forwards Linux syscalls to host Linux kernel (`bsd-user` is BSD-only); cannot run Linux ELF on macOS/Windows/Wasm and provides zero security isolation. |
| **`Wasm-Thin-Kernel-Interfaces/WALI`** | 234 | MIT | **Recompiled Wasm Only (No Unmodified ELF) + Linux Host Only** | `_excluded/Wasm-Thin-Kernel-Interfaces__WALI/README.md:19-21,69,81`: requires recompiling C/Rust to `wasm32-wali-linux-musl` `.wasm` modules and passes WALI syscalls directly to a native Linux host kernel (non-Linux hosts require Docker). *(Cross-ref: Track B2)* |
| **`Lind-Project/lind-wasm`** | 25 | Apache-2.0 | **Wrong Track (→ Track B2: Recompiled Wasm + RustPOSIX)** | Compiles apps to WebAssembly targeting Lind's RustPOSIX/Wasm sandbox rather than executing unmodified native Linux ELF binaries. |
| **`WAVM/Wavix`** | 75 | BSD-3-Clause *(stale 2019)* | **Wrong Track (→ Track B2: Recompiled Wasm POSIX)** | POSIX system for WebAssembly modules (does not execute unmodified native Linux ELF); unmaintained since 2019. |
| **`unicorn-engine/unicorn`** | 9,700 | GPL-2.0 | **CPU-Only Library (No ELF Loader / No Syscall Layer)** | Emulates raw CPU instructions only; has no ELF loader, dynamic linker, or POSIX/Linux syscall emulation (used as CPU backend by Qiling & Usercorn). |
| **`xnacly/stinkarm`** | 3 | MIT | **x86 Linux Host Only + Early Toy Prototype** | `_excluded/xnacly__stinkarm/README.md:3,21,67-68` & `src/config.rs:5-8`: *"ARMv7 userspace binary emulator for x86 linux systems"* forwarding ARMv7 syscalls to host x86 Linux kernel. |
| **`facebookexperimental/reverie`** | 847 | BSD-2-Clause | **Linux-Only Syscall Interception Library** | Uses Linux `ptrace`/`seccomp` to intercept native Linux process syscalls; Linux-only, no binary translation. |
| **`darlinghq/darling`** | 14,108 | GPL-3.0 | **Reverse Direction (macOS Mach-O on Linux)** | Runs Darwin/macOS binaries on Linux (Linux-only host, not Linux ELF emulation). |
| **`danoon2/Boxedwine`** | 1,129 | GPL-2.0 | **Windows PE / Wine Emulator (Not Linux ELF Sandbox)** | Emulates 32-bit Windows PE programs via Wine rather than Linux/POSIX ELF userlands. |
| **`dima-xd/armbat`** | 229 | GPL-3.0 | **ARM64 Android-Only 32-bit Bionic Runner** | Runs 32-bit ARM Android apps on 64-bit ARM Android devices via Dynarmic; Android/ARM64-only, not a cross-OS Linux sandbox. |
| **`AkihiroSuda/myaot`** | 37 | Apache-2.0 | **Archived Predecessor to `yomaytk/elfconv`** | GitHub `archived: true` (2023-10-25); README explicitly states *"Succeeded by https://github.com/yomaytk/elfconv"*. |

---

## Key Architectural Takeaways & Cross-Track Deduplication Notes

1. **The 2026 Inflection Point in Track B1**: Until 2025, Track B1 was defined primarily by `jart/blink` (fast native JIT, but **no security sandbox** and single-process Wasm) and slow/fragile RE frameworks (`qiling`, `usercorn`). In 2026, six cleanly engineered Rust/Wasm/AOT projects transformed B1 into a viable cross-OS + browser sandbox tier:
   - **`aletheia-works/paludarium` (+ `formicarium`)**: ~368 Linux-master-tested x86-64 syscalls, `#![forbid(unsafe_code)]` core, strict capability `Host` trait, Cranelift native JIT + Wasm JIT.
   - **`KarpelesLab/nixvm`**: 241 syscalls across 4 ISAs (x86-64/i386/AArch64/ARMv7), OCI image puller + squashfs/overlay, pure-Rust `rsemu` + opt-in `rsemu-jit` (3–13x A64, 1.5–7x x64) + WebAssembly target + optional KVM/HVF acceleration.
   - **`backkem/wasmshim`**: 240 AArch64 syscalls inside a sealed deterministic **WASI 0.3 component** with **AArch64→Wasm AOT (up to 25.5x)** and **browser runtime Wasm JIT (4.5x)**, checkpoints, and 1–11 ms warm runs.
   - **`userland-run/nano` (NanoVM)**: 2.52 MB slim RV64GC Wasm interpreter (139 syscalls, 0.26 ms fork, 0.92 ms fork+exec) running unmodified RV64 Node.js v25, Alpine dynamic `ld-musl`, and BusyBox in browser.
   - **`microsoft/litebox`**: Same-ISA x86-64 binary-rewriting Library OS (106 Linux syscalls) running Python 3 and Node.js at **1.00x native CPU speed** unprivileged across **Linux x86-64 and Windows x86-64** userland (with explicit shared-address-space security caveat unless paired with SEV-SNP/LVBS or Linux `seccomp` syscall surface reduction).
   - **`Yhozen/pisco` (`base/linux-x64`)**: Offline AOT x86-64→C→clang→Wasm binary recompiler (like `elfconv`, but x86-64→C rather than AArch64→Remill/LLVM) achieving **79% of Rosetta 2** on Stockfish and running multi-process lifted `bash` + `busybox` (`neofetch`, 82 forks) and `perl` (`cowsay`) in Node.js and Chrome.
2. **Security Boundary Reality Check**: Never equate "userspace emulator" with "sandbox". Native `jart/blink`, `microsoft/litebox` userland platforms (shared host address space; Linux adds `seccomp` kernel-surface reduction), `libriscv` (with Linux FS/sockets on), `qiling`, `usercorn`, and `rv8` lack full in-process memory/host confinement unless paired with an external OS/HW boundary or compiled into WebAssembly. True built-in capability isolation exists in `paludarium`/`formicarium`, `nixvm`, `wasmshim`, `userland-run/nano` (`riscv` tier vs host), `govlog/blink-wfork`, `webix`/`portabox`, `elfconv`, `Yhozen/pisco`, and `libriscv` (strict no-FS/no-net/no-bintr mode).
3. **Cross-Track Deduplication Notes**:
   - **`capsulerun/vpod`** (★85, Apache-2.0): Excluded from B1 → **Canonical Track A2** (RV64GC Wasm emulator booting a real Linux kernel + snapshots + AOT).
   - **`sysprog21/rv32emu`** & **`larkmjc/rv8`**: Dual-mode repos — B1 covers ONLY their user-mode ELF syscall-emulation tiers (`rv32emu` Newlib user-mode + Wasm T1C JIT; `rv8` `rv-sim`/`rv-jit`); their full-system Linux kernel boot modes (`rv32emu` system mode, `rv8` `rv-sys`) belong to **Track A2**.
   - **`Wasm-Thin-Kernel-Interfaces/WALI`**, **`Lind-Project/lind-wasm`**, **`WAVM/Wavix`**: Excluded from B1 (require recompilation to Wasm, do not run unmodified native ELF) → **Track B2** (if in scope there).
   - **`sysprog21/kbox`** (LKL + Linux seccomp): Excluded from B1 (Linux-only + boots real Linux kernel via LKL); note for A1/A2 if LKL is discussed.
