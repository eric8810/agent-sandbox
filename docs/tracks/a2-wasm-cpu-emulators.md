# Track A2 Survey: Pure-Software & WebAssembly Hardware/CPU Emulators Running Full OS (Unprivileged, Cross-OS)

**Survey Date:** 2026-12-26  
**Track:** Track A2 (Pure-Software & WebAssembly Hardware/CPU Emulators)  
**Anchor Reference:** [`Aditya1404Sal/wasmkernel`](https://github.com/Aditya1404Sal/wasmkernel) (Track A1 — real Linux kernel compiled directly to Wasm; Track A2 covers the adjacent paradigm: **L4 full-OS execution via pure-software or Wasm-compiled hardware/CPU emulation** with zero KVM, zero root, zero Docker daemon at runtime, and zero `CAP_SYS_ADMIN`).  
**Local Clone Root:** `repos/a2/`  
**Verified Totals:**
- **Included OSI-licensed Open-Source Track A2 Projects:** **44 distinct projects** backed by **48 locally cloned GitHub repositories** (every included repo verified on disk under `repos/a2/`).
- **Excluded / Out-of-Scope / Cross-Track Candidates Checked:** **36 candidates** documented in the Excluded table (7 of which were locally cloned into `repos/a2/_excluded/` for license/boundary/deduplication verification, including `tidemarksh/tidemark` whose canonical track is A1 per Gate 4 deduplication).

---

## Executive Summary & Architectural Landscape (Late 2026)

Track A2 represents the highest compatibility ceiling among unprivileged software sandboxes (**L4 Full OS**): unmodified guest kernels (`Linux`, `FreeBSD`, `OpenBSD`, `Haiku`, `Android AOSP`, `Windows`, `DOS`, `xv6`) boot on emulated CPUs, MMUs, interrupt controllers, and VirtIO/PCI/ISA devices inside standard unprivileged host processes or WebAssembly browser sandboxes.

Three major architectural breakthroughs occurred across 2025–2026 within Track A2:
1. **Browser-Native 64-Bit Guest-to-Wasm JIT + Parallel SMP (`waarm64`, `v64`, `v86_64`, `rv64.js`, `Vetro`; plus cross-track reference `tidemarksh/tidemark` `system` mode counted canonically in A1)**: Full-system emulation in the browser moved beyond single-core 32-bit x86 (`copy/v86`) and now approaches or exceeds native QEMU TCG inside a browser tab. **`gbl08ma/waarm64`** achieves **5,175 integer MIPS** and **10,080 CoreMark it/s** on Apple M4 in Chromium (vs 12,500 it/s native QEMU TCG), outperforming `pithings/unkernel` by **1.78×–1.85×** and `copy/v86` by **3.89×–4.04×** on Debian Perl (`docs/comparison.md`) while supporting up to 8 SMP Web Workers, 16 GiB RAM, VirGL/WebGL2, and Venus/WebGPU 3D. **`speedyHKjournalist/v64`** and **`portlandhodl/v86_64`** bring 64-bit `x86_64` (and in `v64`, `aarch64` + 1–8 SMP) to the `v86` lineage (~530 MIPS JIT in `v86_64`). *(Cross-track note: `tidemarksh/tidemark` — canonically counted in Track A1 — also includes a full-hardware `system` mode across `x86-64-v2`/`Armv8.0-A`/`RVA23` that beats native QEMU 11.1.2 TCG on Debian 13 amd64 boot and Python; see Cross-Track Handoffs & Excluded Table.)*
2. **Pre-Booted Snapshot + WASI/AoT Sandboxes for AI Agents & Unprivileged Pods (`capsulerun/vpod`, `deepclause/agentvm`, `prime-radiant-inc/external-sandbox-v86`, `container2wasm/container2wasm`)**: Solving the 10–30s cold Linux boot penalty via Wizer or machine-state snapshots yields **<1s snapshot restore** (`vpod`, `v86`) and **~10ms warm `exec`** (`agentvm`). **`capsulerun/vpod`** compiles an RV64GC machine to a WASI 0.2 component with ahead-of-time RISC-V→Wasm translation (~5× CPU speedup) running identically in unprivileged Kubernetes Pods (10–11 MB CLI binary) and browsers.
3. **Upstream QEMU Wasm64 Convergence & Fast Native Pure-Software Engines (`qemu/qemu` v11.2.50, `ktock/qemu-wasm`, `LekKit/RVVM`, `sylirre/arm64emu-system`)**: Upstream **`qemu/qemu`** (v11.2.50, Dec 2026) merged official `host_os=emscripten` + `host_arch=wasm64` (`-m64 -sMEMORY64=1/2`) using TCI, while **`ktock/qemu-wasm`** pioneers a custom `tcg/wasm32` dynamic JIT with Multi-Threaded TCG (MTTCG). For native unprivileged cross-OS pods/desktops (macOS/Linux/Windows without KVM), **`LekKit/RVVM`** (dual MPL-2.0/GPL-3.0, native tracing RVJIT faster than QEMU TCG) and **`sylirre/arm64emu-system`** (Apache-2.0, ~370 MIPS native JIT) deliver compact, embeddable alternatives to full QEMU TCG.

---

## Quick Comparison Matrix — Flagship & Notable Track A2 Projects

| # | Project | Stars | Last Commit | License (Local Verified) | Guest Arch(s) | Engine & Speed | Snapshot / Restore | SMP | Min Engine Size | Hosts (Pod / Web+SAB / Native) |
|---|---|---:|---|---|---|---|---|---|---|---|
| 1 | `copy/v86` | 23,866 | 2026-12-26 | BSD-2-Clause (+MIT floppy) | x86-32 (i686) | x86→Wasm JIT; ~4× slower than waarm64 | Yes (`save_state` + zstd; 1.8s resume) | No (1 vCPU) | `v86.wasm` 1.87 MB + `libv86.js` 0.34 MB | Pod (Node), Web (no SAB req), macOS/Lin/Win |
| 2 | `speedyHKjournalist/v64` | 57 | 2026-12-22 | BSD-2-Clause (+MIT floppy) | x86-32/64, ARM32/64 | Unified page-tier Wasm JIT + tail-call chain | Yes (suspend/resume, SMP snap) | Yes (1–8 Workers) | ~2–4 MB Wasm (`v86.wasm`, `v86-arm64.wasm`) | Pod (Node), Web (COOP/COEP for parallel), macOS/Lin/Win |
| 3 | `portlandhodl/v86_64` | 5 | 2026-12-26 | BSD-2-Clause (+MIT floppy) | x86-64, x86-32 | 64-bit x86→Wasm JIT (~530 MIPS vs ~80 interp) | Yes (`save_state` + zstd) | No (1 vCPU) | `v86.wasm` 3.01 MB (`mem64`: 3.04 MB) | Pod (Node), Web (no SAB req), macOS/Lin/Win |
| 4 | `gbl08ma/waarm64` | 64 | 2026-12-01 | MIT | AArch64 (ARM64) | A64→Wasm JIT (~5,175 int MIPS M4; 10,080 CoreMark) | Yes (compressed + 3D state; 2.9s Alpine demo) | Yes (1–8 Workers) | ~6.1 MiB full web page/Wasm bundle | Web (Chromium-first, COOP/COEP/SAB req), Node bench |
| 5 | `capsulerun/vpod` | 85 | 2026-12-12 | Apache-2.0 | RV64GC | WASI 0.2 interp + AoT RV64→Wasm (~5× CPU boost) | Yes (<1s restore; dirty-page suspend) | No (1 vCPU) | 10.07–11.18 MB CLI; WASI 0.2 component | Pod (Linux/Wasmtime), Web (TS SDK/OPFS), macOS/Win |
| 6 | `container2wasm/container2wasm` | 2,847 | 2026-12-16 | Apache-2.0 | x86_64, riscv64, aarch64 | Wraps Bochs/TinyEMU (WASI) or QEMU-Wasm (`--to-js`) | Yes (Wizer pre-booted Wasm snapshot) | Yes (`VM_CORE_NUMS` on QEMU) | CLI 5.65–6.21 MB; `c2w-net-proxy.wasm` 20.6 MB | Pod (Wasmtime/WAMR/Wazero), Web (COOP/COEP for pty/QEMU), macOS/Lin/Win |
| 7 | `ktock/qemu-wasm` | 442 | 2025-09-04 | GPL-2.0 / LGPL-2.1 | x86_64, aarch64, riscv64 | Custom `tcg/wasm32` dynamic JIT + MTTCG | QEMU migration (`QEMU_MIGRATION`) | Yes (MTTCG pthreads) | Multi-10 MB Emscripten Wasm + `TOTAL_MEMORY=2300MB` | Web (COOP/COEP/SAB req), Emscripten/Node |
| 8 | `qemu/qemu` (v11.2.50) | 14,294 | 2026-12-26 | GPL-2.0 / LGPL-2.1 | x86_64, aarch64, riscv64, 25+ ISAs | Native TCG JIT (~5–15× native); Emscripten `wasm64` TCI | Yes (`savevm`/`loadvm`/migrate) | Yes (MTTCG) | ~15–40 MB/target native binary | Pod (unpriv TCG), Web (`emscripten`/`wasm64` + SAB), macOS/Lin/Win |
| 9 | `ibuildthecloud/rv64.js` | 8 | 2026-08-17 | MIT | RV64GCV | Rust CPU + Wasm JIT (beats v86 11/13 rows in Chrome 150) | Partial / roadmap | No (1 hart) | `rv64_wasm.wasm` 4.49 MB + `rv64.js` 0.08 MB | Web (no SAB req for single-core), Node/Pod |
| 10 | `1vcian/Vetro` | 28 | 2026-12-23 | AGPL-3.0-only | AArch64 (ARMv8.0) | Rust+Wasm JIT + 1–4 SMP Workers | Yes (7.0–7.5s warm restore; record/replay) | Yes (1–4 Workers) | Web Wasm + 709 MB AOSP snap (small Linux demo) | Web (Chrome/Edge 137+, COOP/COEP SW), Native Connect 12–27 MB |
| 11 | `LekKit/RVVM` | 1,330 | 2026-12-23 | MPL-2.0 OR GPL-3.0 | RV64GCB, RV32 | Native RVJIT (x64/arm64/rv64/la64; >QEMU TCG); Wasm interp | Yes (`rvvm_snapshot.c`) | Yes (SMP) | <1 MB native binary (`librvvm`); Wasm via Emscripten | Pod (native + seccomp), Web (Emscripten), macOS/Lin/Win/BSD |
| 12 | `cartesi/machine-emulator` | 114 | 2026-11-30 | LGPL-3.0-or-later | RV64GC | High-speed deterministic C++ interpreter (no JIT) | Yes (`cm_store`/`cm_load`/`cm_clone_stored` CoW/`cm_fork`) | No (1 hart, deterministic) | `.deb` 58–61 MB (incl. libs/Lua); ~32 MiB Wasm (via `webcm`) | Pod (Linux/macOS C/Lua/JSON-RPC), Web (via Emscripten) |
| 13 | `deepclause/agentvm` | 80 | 2026-11-05 | MIT | RV64 (TinyEMU via c2w) | `node:wasi` TinyEMU interp + exp Region JIT (2.9× Py) | Yes (Wizer warm snap; 1.07s boot, 10ms `exec`) | No (1 hart) | 460.6 MiB (`482,969,196` B) all-in-one Alpine+Py+Node Wasm | Pod / macOS / Lin / Win (pure Node >=20) |
| 14 | `prime-radiant-inc/external-sandbox-v86` | 11 | 2026-11-16 | Apache-2.0 | x86-32 (`v86`) | `v86` x86→Wasm JIT inside Node.js HTTP/WS/Codex server | Boot from bundled bzImage+initrd | No (1 vCPU) | ~36 MB npm pkg (incl. 7.3 MiB kernel + 26.3 MiB initrd) | Pod / macOS / Linux (Node >=22; Win excluded for POSIX 9p) |
| 19 | Fabrice Bellard `TinyEMU` (4 forks) | 153 / 100 | 2026-11-08 (`a3f`) | MIT (+BSD-2 SLIRP) | RV32/64/128, x86 | Portable C interpreter (`riscv_cpu.c`) | Read-only snapshot mode (`-rw` opt-in) | No (1 hart) | ~200–400 KB native; ~200–500 KB Emscripten Wasm | Pod (native/WASI), Web (Emscripten, no SAB), macOS/Lin/iOS |
| 23 | `s-macke/jor1k` | 1,803 | 2022-07-27 | BSD-2-Clause | OpenRISC OR1K (+RV32) | JS / asm.js + Wasm (`js/wasm/riscv.c`) interpreter | No | Yes (2–16 cores, coop) | <1 MB JS/asm.js bundle | Web (no SAB req), Node |
| 25 | `bochs-emu/Bochs` | 1,417 | 2026-12-25 | LGPL-2.1 | x86-32 / x86-64 (AVX-512) | Pure C++ interpreter (~10–50 MIPS native; WASI via c2w) | Yes (save/restore state) | Yes (SMP) | 7.66–8.07 MB installer/RPM (`v3.1`) | Pod (native/WASI via c2w), Web (via c2w/Emscripten), macOS/Lin/Win |
| 26 | `hchunhui/tiny386` | 793 | 2026-12-20 | BSD-3-Clause | i386–i686/SSSE3, amd64 | C99 interp + computed-goto predecode (`USE_FAST=pd`) | No | No (1 vCPU) | 2 MB release archive; Clang Wasm (`wasm/`) | Pod/Native (Linux/Win/ESP32), Web (Clang Wasm, no SAB) |
| 27 | `sylirre/arm64emu-system` | 6 | 2026-08-24 | Apache-2.0 | AArch64 (ARMv8-A) | Predecoded interp (~89.7 MIPS) + native JIT (~370 MIPS) | No | No (1 vCPU) | Sub-MB zero-dep C11 binary | Pod/Native (Linux/macOS/Android JNI; no Wasm build) |
| 28 | `cnlohr/mini-rv32ima` | 2,217 | 2025-12-21 | MIT / BSD / CC0 | RV32IMA (no-MMU) | ~400-LOC C interpreter (~450 CoreMark; ~½ QEMU) | Trivial struct copy (`MiniRV32IMAState`) | No (1 hart) | **~18 KB** native executable | Pod/Native (macOS/Lin/Win/MCU), Wasm-portable |

---

## Group 1 — Tier-1 Modern Wasm/Browser & Multi-Host Full-OS Emulators (12 Projects)

### 1. `copy/v86` — Canonical Browser & Node.js x86 PC Emulator with x86-to-Wasm JIT
- **Metadata:**
  - **Repo URL:** https://github.com/copy/v86
  - **Local Clone Path:** `repos/a2/copy__v86`
  - **Stars / Last Commit:** 23,866★ | `2026-12-26` (`3b34a0f`: `cpu: reload bzImage on reboot (#1690)`)
  - **License:** `BSD-2-Clause` (`LICENSE`) + `MIT` for QEMU-derived Intel 82078 floppy controller (`LICENSE.MIT`); embeds `lib/zstd/zstddeclib.c` (BSD-3-Clause)
  - **Language:** Rust (CPU/JIT compiled to Wasm via `Cargo.toml` `cdylib`) + JavaScript/TypeScript (`v86.d.ts`)
  - **Embeddability:** Official npm package `v86` (`package.json`, ESM `build/libv86.mjs`, browser + Node.js API, TypeScript definitions)
- **Constraint 1 — Performance:**
  - **Cold boot & Warm/Snapshot restore:** Buildroot cold boot **3.9 s**; Arch Linux saved-state resume **1.8 s** (measured in Chromium 155 headless, cited in `gbl08ma__waarm64/docs/comparison.md` §3). First-class `await emulator.save_state()` / `restore_state()` with zstd compression (`tools/docker/debian/build-state-9p.js`, `tests/benchmark/snapshot.js`). Supports state cloning/forking by restoring the same saved state buffer into multiple `V86` instances.
  - **CPU Engine & Native Slowdown:** Rust interpreter + page-granular **x86-to-WebAssembly JIT** (`docs/how-it-works.md`, `src/rust/cpu/jit.rs`) using stackifier control flow, `br_table` dispatch, lazy flags, and a 4 MiB software TLB. Measured on Arch i686 Perl (`work.pl`): **39.3 s** (Apple M4 Chrome 158) / **45.8 s** (Linux VM Chromium 155) — **3.89×–4.04× slower than `waarm64`**, roughly **~20–50× slower than native** depending on syscall/page-fault density.
  - **SMP:** No (`Readme.md`: "Some features are missing, in particular: Multicore, 64-bit extensions"). Single vCPU only.
  - **Virtual FS / Disk I/O:** VirtIO-9p (`docs/filesystem.md`, `docs/linux-9p-image.md`), IDE disk/ISO-9660 with async HTTP range requests, VirtIO-net/NE2000/Wisp/fetch networking.
  - **Concurrency Limits:** Single-threaded Wasm32 linear memory (practical guest RAM ceiling ~1–2 GiB; JIT Wasm module count capped to avoid browser V8/SpiderMonkey memory blowup per `docs/how-it-works.md`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (hardware PC emulation: Pentium 4–class 32-bit x86 + SSE3 + Berkeley SoftFloat FPU, SeaBIOS, PIC/PIT/partial APIC, VGA/SVGA Bochs VBE, SB16, VirtIO).
  - **Guest Arch & OSes:** `i386`/`i686` (32-bit x86 only). Verified guests (`Readme.md`, `tools/docker/`): Alpine Linux, Arch Linux 32, Debian (Xfce), Buildroot, DSL, FreeBSD, OpenBSD, Haiku, 9front, QNX, ReactOS, FreeDOS, MS-DOS 6.22, Windows 1.01–2000.
  - **Unmodified ELF & Workloads:** Full unmodified 32-bit x86 Linux ELF binaries, `apk`/`apt`/`pacman`, `sh`/`bash`, `python3`, `git`, `gcc`/`tcc`, local HTTP servers (`127.0.0.1` inside guest or via Wisp/relay). Note: modern 64-bit-only binaries (`node >= 20` official x64, `rustc` modern x64 toolchains) cannot run due to 32-bit-only ISA.
  - **Supported Hosts:** Unprivileged Kubernetes Pods (via Node.js), all major Web browsers (**does NOT require COOP/COEP/`SharedArrayBuffer`**), macOS/Linux/Windows.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view latest -R copy/v86`):** `v86.wasm` **1.87 MB**, `v86-fallback.wasm` **1.90 MB**, `libv86.js`/`libv86.mjs` **0.34 MB** (~2.21 MB uncompressed total).
  - **Min Bootable OS Image:** Buildroot demo downloads **5.5 MiB**; Arch saved-state demo **15.3 MiB**; Alpine 3.21 (`bzimage` + `initrd.img`) ~33.6 MiB (`external-sandbox-v86/images/linux/image.json`).
  - **Idle RSS / Guest RAM / Threads / Snapshots:** Tab PSS measured at prompt: **28 MiB** steady for Arch (845 MiB peak during state restore), **355 MiB** for Buildroot (`waarm64/docs/comparison.md`). 1 thread (main thread or single Web Worker). Zstd-compressed snapshots (with `init_on_free=on`) shrink 512 MiB–1.6 GiB RAM states to ~15–80 MiB.

---

### 2. `speedyHKjournalist/v64` — 64-Bit x86_64 & ARM64/ARM32 Multi-Core Wasm JIT Evolution of v86
- **Metadata:**
  - **Repo URL:** https://github.com/speedyHKjournalist/v64
  - **Local Clone Path:** `repos/a2/speedyHKjournalist__v64`
  - **Stars / Last Commit:** 57★ | `2026-12-22` (`469a91b`: ChromeOS Flex PR #93)
  - **License:** `BSD-2-Clause` (`LICENSE`) + `MIT` floppy (`LICENSE.MIT`)
  - **Language:** Rust (Wasm cores) + JavaScript/TypeScript
  - **Embeddability:** Browser/Node ES module (`package.json`, `build/libv86.mjs`, `build/v86.wasm`, `build/v86-arm64.wasm`, `build/vcpu-worker.js`)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm Restore:** Alpine 3.24 `x86_64` (Linux 6.18 official ISO) boots to login + probes in **1:16 / 1:52 / 2:08** (min:s) on 1/2/4 cores in debug build with page tier vs 16–140 min interpreted (`docs/x86-64.md`). Supports full VM suspend/resume and SMP snapshots (`docs/aarch64.md`, `README.md`).
  - **CPU Engine:** Unified **x64 page-tier Wasm JIT** (`docs/ir-design.md`, `src/rust/x64/pagegen.rs`) compiling 64-bit, compat, 32-bit, 16-bit, real, and v8086 modes into Wasm functions with **Wasm tail-call chaining (`x64_chaining`)** and multi-page spans (`x64_page_clusters`), plus a separate `aarch64` Wasm core (`Cargo.toml` feature `aarch64` → `build/v86-arm64.wasm`) with its own page-tier JIT.
  - **SMP:** **Yes (1–8 vCPUs)** in cooperative mode (1 thread) OR **parallel mode** (`Cargo.toml` feature `parallel`, `docs/multicore.md`) running AP cores in dedicated vCPU Web Workers sharing coherent guest RAM (4-core parallel speedup 1.59× compute over 1 core).
  - **Virtual FS / Disk I/O:** RAW, QCOW2, VHD, VHDX, VDI, VMDK, OVA import, IDE/AHCI (`q35`), VirtIO-blk/net/9p/GPU (VirGL OpenGL + Venus Vulkan via WebGPU).
  - **Concurrency Limits:** Supports extended guest RAM beyond Wasm32 4 GiB limit (verified up to **6.5 GiB** RAM on x86_64 Alpine per `docs/x86-64.md`). Parallel SMP requires browser `SharedArrayBuffer`.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`i440fx` + `q35`/AHCI PC; ARM `virt` GICv3 + PCIe + VirtIO, `ranchu`).
  - **Guest Arch & OSes:** `x86_64`, `x86-32`, `aarch64`, `arm32`. Verified guests (`README.md`, `docs/`): Alpine 3.24 x86_64, Linux ARM64/ARM32, Android-x86, Android 16 ARM64, ChromeOS Flex, DOS, Windows 3.x/9x/NT–11 (Windows 8.1 x64 desktop verified on 1/2/4 cores), plus experimental iOS/Symbian targets.
  - **Unmodified ELF & Workloads:** Full 64-bit `x86_64` and `aarch64` unmodified Linux ELF binaries, `apk`/`apt`, `bash`, `python3`, `node`, `git`, compilers, GUI/3D apps.
  - **Supported Hosts:** Web browsers (COOP/COEP/`SharedArrayBuffer` required for parallel SMP workers; cooperative mode runs without SAB), Node.js 24+ (Pod/macOS/Linux/Windows).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** Modular Rust→Wasm cores (`v86.wasm` x86/x64, `v86-arm64.wasm` ARM64, built with `opt-level=3`, `lto=true`, `codegen-units=1` per `Cargo.toml`). No prebuilt GitHub release assets published yet (built via `Makefile`).
  - **Guest RAM & Threads:** Configurable up to 6.5+ GiB; 1 host thread (cooperative) or `N + 1` Web Workers (parallel SMP). Persistent browser disks/overlays stored via OPFS/IndexedDB.

---

### 3. `portlandhodl/v86_64` — Focused 64-Bit x86-64 Long-Mode Fork of v86 with `mem64`
- **Metadata:**
  - **Repo URL:** https://github.com/portlandhodl/v86_64
  - **Local Clone Path:** `repos/a2/portlandhodl__v86_64`
  - **Stars / Last Commit:** 5★ | `2026-12-25` (`b67b8f5`, active daily PRs)
  - **License:** `BSD-2-Clause` (`LICENSE`) + `MIT` floppy (`LICENSE.MIT`)
  - **Language:** Rust (Wasm) + JavaScript
  - **Embeddability:** Browser & Node.js ES module (`package.json`, `libv86.mjs`, `v86.d.ts`, VirtualBox-style JSON machine profiles)
- **Constraint 1 — Performance:**
  - **Cold Boot & Snapshots:** Alpine Linux 3.19 `x86_64` boots from official ISO (SeaBIOS + ISOLINUX) to interactive root shell in **~28 s** with 64-bit JIT (`README.md`). Retains `v86`'s `save_state`/`restore_state` + zstd snapshots (`tools/docker/alpine/build-state.js`).
  - **CPU Engine & Measured Speed:** Full long-mode + SSE–SSE4.2 interpreter (**~80 MIPS**) + 64-bit **x86-64→Wasm JIT** keeping guest registers in `i64` Wasm locals (**~530 MIPS** peak JIT; **~150 MIPS** average running Debian Live Xfce desktop, `README.md`).
  - **SMP:** No (single vCPU, inherited from `copy/v86`).
  - **Virtual FS / Disk I/O:** HTTP range-request streaming for multi-GB ISOs (4.4 GB Debian, 6.5 GB Ubuntu), direct `bzImage` + `initrd`, 9p filesystem, Wisp networking proxy (`@mercuryworkshop/wisp-js`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (48-bit canonical addresses, 4-level paging 4 KiB/2 MiB, NX, SMEP, SYSCALL/SYSRET, SSE4.2, full 32-bit `v86` backwards compatibility).
  - **Guest Arch & OSes:** `x86_64` + `i686`. Verified (`README.md`): Alpine 3.19 x86_64, Debian testing amd64 (Xfce desktop), Ubuntu 26.04.1 LTS amd64 (GNOME desktop), ELF64 multiboot kernels, plus all 32-bit `v86` OSes.
  - **Unmodified ELF & Workloads:** Standard modern `x86_64` Linux ELF binaries (including unmodified Bitcoin Core x86_64 in ecosystem demos), `apk`/`apt`, `bash`, `python3`, `node`, `git`, `gcc`.
  - **Supported Hosts:** Web browsers (single-core Wasm, no SAB required; `v86-mem64.wasm` uses Wasm Memory64 for up to 16 GiB RAM per `Cargo.toml`), Node.js (Pod/macOS/Linux/Windows).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view latest -R portlandhodl/v86_64`):** `v86.wasm` **3.01 MB**, `v86-mem64.wasm` **3.04 MB**, `v86-fallback.wasm` **3.06 MB**, `libv86.js`/`libv86.mjs` **0.36 MB** (~3.37 MB total).
  - **Guest RAM & Threads:** Default 512 MiB (Alpine) to 1,636 MiB (Debian) or up to **16 GiB** via `mem64` feature (`Cargo.toml`). 1 host thread.

---

### 4. `gbl08ma/waarm64` — Whole-System Multi-Core AArch64 Computer in Wasm with 3D GPU & Fast JIT
- **Metadata:**
  - **Repo URL:** https://github.com/gbl08ma/waarm64
  - **Local Clone Path:** `repos/a2/gbl08ma__waarm64`
  - **Stars / Last Commit:** 64★ | `2026-12-01` (`5bc4a58`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** Rust (CPU/JIT/devices compiled to Wasm) + TypeScript/Svelte 5 frontend
  - **Embeddability:** Static web app / embeddable Wasm core (`core/`, `web/`, `tools/dist.ts`, Playwright/Node benchmark harness)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm Restore (`bench/boot/REPORT.md`, `docs/comparison.md`):**
    - Minimal Buildroot Linux 6.18.54 + 6.4 MB BusyBox initramfs (even interpreter-only M3 baseline): **441 ms cold / 436 ms warm** to `/init` on Apple M4 Chrome 153 (**689 ms cold / 674 ms warm** on Ryzen 7 5800X3D Linux); **0.8 s** full boot to power-off with JIT.
    - Stock Alpine cold boot to power-off: **9.9 s**; Alpine template snapshot resume: **2.9–3.0 s** local (100 Mbps modelled) / **4.1–4.3 s** deployed; Arch Desktop Demo cold boot: **31.7 s** (`docs/comparison.md` §3).
    - Full **compressed snapshots & live suspend/resume including active 3D GPU contexts** (`docs/comparison.md` §2).
  - **CPU Engine & Native Slowdown:** Three-tier Rust engine: plain interpreter → block interpreter (`dec_mips` ~515 MIPS micro, ~259 MIPS Alpine boot) → **AArch64-to-Wasm gadget JIT** (`core/src/jit/`, inline TLB, NEON→Wasm SIMD128, AES/SHA crypto extensions). Measured on Apple M4 Chromium 153 (`docs/comparison.md` §3): **5,175 integer MIPS**, **CoreMark 10,080 it/s** (vs **12,500 it/s native QEMU TCG** — ~80% of native QEMU TCG speed inside a browser!), **232 MB/s AES-128-GCM**. Head-to-head Debian 13 arm64 Perl (`bench/compare/work.pl`): **10.1 s** (M4) / **11.3 s** (VM) — **1.78×–1.85× faster than `unkernel`** and **3.89×–4.04× faster than `copy/v86`**! Measured 4.7× faster Buildroot boot than `ktock/qemu-wasm` arm64.
  - **SMP:** **Yes — up to 8 vCPUs**, each on a dedicated Web Worker with real Wasm atomics (`docs/comparison.md`).
  - **Virtual FS / Disk I/O:** Up to 16 disks (`qcow2`, compressed `qcow2`, `raw`, `ISO`), OPFS browser overlays, HTTP chunked remote disks with boot-trace prefetch, live host folder sharing via File System Access API over VirtIO-9p.
  - **Concurrency Limits:** Up to **16 GiB RAM** (past 3 GiB via NUMA spill memories, `docs/spill-memories.md`). Requires COOP/COEP + `SharedArrayBuffer` for parallel SMP workers.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (stock EDK2 UEFI firmware, GICv3, PL011, xHCI USB passthrough via WebUSB/WebHID, VirtIO-blk/net/9p/snd/gpu, Mesa VirGL OpenGL ES 3.0 passing 61,425/61,425 dEQP tests + Venus Vulkan on WebGPU + VA-API hardware video decode via WebCodecs).
  - **Guest Arch & OSes:** `aarch64` (`arm64`). Stock unmodified Debian 13, Arch Linux, Alpine, Buildroot (even proprietary ARM64 Linux binaries; Steam client launches).
  - **Unmodified ELF & Workloads:** Full `aarch64` ELF ecosystem, `apk`/`apt`/`pacman`, `bash`, `python3`, `node`, `git`, `gcc`/`rustc`, `ptrace`/`strace`/`gdb` (unlike `unkernel`!), Firefox/Chromium + WebGL + YouTube inside the tab.
  - **Supported Hosts:** Chromium-based Web browsers (Chrome/Edge, **COOP/COEP + `SharedArrayBuffer` required**; Firefox works slower/smaller guests without WebUSB). Node.js used for spike/bench harnesses (`bench/spike/node.ts`), not packaged as a server Pod CLI yet.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine & Image Size:** Full web app + Wasm bundle **6.1 MiB** (`docs/comparison.md` §3); Alpine demo download **24.7 MB** total (page + 15.7 MB template snapshot + initial disk reads); Arch Desktop Demo **420 MiB** (414 MiB streamed disk).
  - **Idle RSS / Memory / Threads:** Desktop Demo tab PSS **2.2 GiB** over browser baseline (`docs/comparison.md` §3); minimal Buildroot uses 256 MiB guest RAM. Host threads = 1 main + 1 device worker + `N` vCPU workers (1–8).

---

### 5. `capsulerun/vpod` — Portable WASI 0.2 RV64GC Linux Sandbox with <1s Snapshots & AoT Translation
- **Metadata:**
  - **Repo URL:** https://github.com/capsulerun/vpod
  - **Local Clone Path:** `repos/a2/capsulerun__vpod`
  - **Stars / Last Commit:** 85★ | `2026-12-12` (`3ce9bd5`: per-host network allow list enforced in sandbox #117)
  - **License:** `Apache-2.0` (`LICENSE`)
  - **Language:** Rust (Edition 2024: `riscv-core`, `machine`, `wasi-component`, `vpod`, `vpod-translate`) + TypeScript & Python SDKs
  - **Embeddability:** Native CLI (`vpod`, embedding Wasmtime 31), WASI 0.2 component (`vpod-wasi-cli.wasm`), TypeScript SDK (`@capsule-run/vpod` for browser & Node), Python SDK (`pip install vpod` using `wasmtime>=25`)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm/Snapshot Restore:** Boots by restoring a pre-booted LZ4-compressed machine snapshot (CPU registers + RAM + filesystem) captured post-boot in **well under 1 second** (`README.md`); suspend writes only dirty memory pages back to disk and can resume in a different process/host!
  - **CPU Engine & Native Slowdown:** RV64GC interpreter (`crates/riscv-core`) + **Ahead-of-Time (AoT) RISC-V→Rust→Wasm static translation** (`crates/vpod-translate`, `aot` feature): hot guest code paths profiled at snapshot build time are translated into native Rust functions compiled directly into the Wasm component itself, yielding **~5× speedup on CPU-bound workloads** while preserving full MMU/memory checks (`README.md`, `sdks/performance-workloads.json`: `throughputFloor: 0.2`, `throughputFloorAot: 0.6`).
  - **SMP:** No (`README.md`: "RV64GC, single vCPU").
  - **Virtual FS / Disk I/O:** Strict WASI 0.2 boundary — explicit host directory mounts, user-mode TCP/TLS network stack (`rustls` inside `crates/machine`) with per-host allowlist, OPFS snapshot caching in browser.
  - **Concurrency Limits:** Wasm32 linear memory (snapshots shipped in 256 MB / 512 MB / 1024 MB memory tiers per `registry/catalog.json`); each sandbox is an isolated Wasmtime/browser instance, enabling high multi-tenant density in unprivileged Pods.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (complete RV64GC machine booting unmodified Linux kernel + Alpine Linux 3.23.0 userspace + Capsulev guest agent).
  - **Guest Arch & OSes:** `riscv64` (`RV64GC` — no RVV vector extension). Default images (`registry/catalog.json`): `alpine-3.23.0-256mb`, `vsnap-base-256mb/512mb/1024mb` (Alpine 3.23.0 + `ca-certificates`, `Python 3`, `uv`).
  - **Unmodified ELF & Workloads:** Unmodified `riscv64` ELF binaries, `apk`, persistent `sh`/shell sessions, stateful Python REPL (`sandbox.code.run`), `uv`, compilers, daemons, local HTTP servers, process/file syscall trace summaries (`sdks/trace-summaries.json`).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (zero root/KVM/Docker; pure Wasmtime user process), **Web browsers** (`@capsule-run/vpod`, browser OPFS cache, single-threaded Wasm component — no SAB required for base execution), **macOS / Linux / Windows** (official binaries for all 5 targets).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view v0.8.6 -R capsulerun/vpod`):** Complete self-contained CLI (including Wasmtime 31 + embedded `vpod-wasi-cli.wasm`): **10.07 MB** (Linux arm64), **10.55 MB** (macOS arm64), **10.90 MB** (macOS x64), **11.02 MB** (Windows x64), **11.18 MB** (Linux x64).
  - **Guest RAM & Snapshots:** 256 MB / 512 MB / 1024 MB guest RAM tiers (`registry/catalog.json`), LZ4-compressed snapshots (`lz4_flex`) with dirty-page delta suspend. 1 guest execution thread per sandbox.

---

### 6. `container2wasm/container2wasm` (`c2w`) — OCI Container-to-Wasm Converter (Bochs / TinyEMU / QEMU-Wasm)
- **Metadata:**
  - **Repo URL:** https://github.com/container2wasm/container2wasm (moved from `ktock/container2wasm`)
  - **Local Clone Path:** `repos/a2/container2wasm__container2wasm`
  - **Stars / Last Commit:** 2,847★ | `2026-12-09` (`0d95052`, pushed `2026-12-16`; `v0.8.5` released `2026-11-04`)
  - **License:** `Apache-2.0` (`LICENSE`; converted `.wasm` bundles incorporate MIT TinyEMU, LGPL-2.1 Bochs, or GPL-2.0 QEMU + GPL-2.0 Linux kernel + BusyBox/runc)
  - **Language:** Go (CLI converter + `c2w-net`) + Docker BuildKit pipeline + C/C++ emulators
  - **Embeddability:** CLI (`c2w` produces portable WASI `.wasm` or browser JS+Wasm bundles); runs on Wasmtime, WAMR, Wasmer, WasmEdge, Wazero, Node `node:wasi`, or browsers (via `browser_wasi_shim` + `xterm-pty`)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm Restore:** Build-time **Wizer** pre-initialization (`OPTIMIZATION_MODE=wizer` in `Dockerfile`) boots the Linux kernel and freezes the initialized Wasm linear memory snapshot so runtime startup skips kernel boot (~1–3 s to container entrypoint; e.g., `deepclause/agentvm` measures ~1.07 s cold start on a c2w Wizer image). Note: **conversion time** requires Docker BuildKit (build-time only); **runtime** requires zero Docker/root/KVM!
  - **CPU Engine & Native Slowdown:** Dispatches by target & output mode (`README.md`, `Dockerfile`):
    - WASI `riscv64`: `ktock/tinyemu-c2w` (TinyEMU interpreter, ~50–100× slower than native)
    - WASI `x86_64`: `ktock/Bochs` (Bochs interpreter, ~100–300× slower than native)
    - Browser `--to-js` (`x86_64`, `aarch64`, `riscv64`): `ktock/qemu-wasm` (TCG→Wasm JIT + MTTCG, faster than Bochs/TinyEMU interpreters)
  - **SMP:** Single-core on WASI (TinyEMU/Bochs); multi-core (`VM_CORE_NUMS=<N>`) supported on Emscripten/QEMU-Wasm (`examples/emscripten/README.md`).
  - **Virtual FS / Disk I/O:** `wasi-vfs` embeds container rootfs inside `.wasm` (or `--external-bundle` mounts at runtime); host directory sharing via WASI `--mapdir` / VirtIO-9p; networking via `c2w-net` / `c2w-net-proxy.wasm` (`gvisor-tap-vsock`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (real Linux kernel + `runc` OCI container spec inside emulated hardware).
  - **Guest Arch & OSes:** `x86_64`, `riscv64`, `aarch64` (and cross-arch via binfmt at build time). Converts standard OCI images: Ubuntu 22.04, Debian, Alpine, Python, Node.js, etc.
  - **Unmodified ELF & Workloads:** Runs unmodified OCI container binaries, `apk`/`apt` (with `c2w-net` or CORS-permissive fetch proxy), `bash`, `python3`, `node`, `git`, `vim`, `gcc` (CPU-heavy compiles are slow on Bochs/TinyEMU WASI).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (via any WASI runtime: Wasmtime/Wazero/WAMR/Wasmer), **Web browsers** (requires **COOP/COEP + `SharedArrayBuffer`** for `xterm-pty` and QEMU-Wasm pthreads per `examples/*/xterm-pty.conf`), **macOS / Linux / Windows**.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view v0.8.5 -R container2wasm/container2wasm`):** `c2w` converter CLI **6.21 MB** (linux-amd64) / **5.65 MB** (linux-arm64); browser network proxy `c2w-net-proxy.wasm` **20.60 MB**.
  - **Bootable Image & Memory:** Generated standalone Wizer `.wasm` embeds VM RAM (`VM_MEMORY_SIZE_MB=128` default in `Dockerfile`) + kernel + container rootfs → typically **50–150 MB** for minimal Alpine/BusyBox up to **300–500+ MB** for Ubuntu/Python/Node images (e.g., `agentvm-alpine-python.wasm` is 460.6 MiB).

---

### 7. `ktock/qemu-wasm` — Patched QEMU 8.2.0 for Browser with Custom `tcg/wasm32` Dynamic JIT & MTTCG
- **Metadata:**
  - **Repo URL:** https://github.com/ktock/qemu-wasm
  - **Local Clone Path:** `repos/a2/ktock__qemu-wasm`
  - **Stars / Last Commit:** 442★ | `2025-09-04` (`0ef7b4e`, pushed `2026-02-06`; based on QEMU `VERSION` `8.2.0`)
  - **License:** `GPL-2.0` (`COPYING`, `LICENSE`) / `LGPL-2.1` (`COPYING.LIB`)
  - **Language:** C (QEMU + Emscripten JS glue)
  - **Embeddability:** Browser ES6 module (`-sEXPORT_ES6=1`, `emscripten-pty.js`); serves as the `--to-js` backend for `container2wasm`
- **Constraint 1 — Performance:**
  - **Cold Boot & Snapshots:** Boots full Linux (x86_64/aarch64/riscv64); measured in `waarm64/docs/comparison.md` §1 as booting Buildroot arm64 **4.7× slower than `waarm64`**. Supports QEMU VM migration snapshots (`QEMU_MIGRATION=true` in `container2wasm/Dockerfile`).
  - **CPU Engine:** Custom **`tcg/wasm32`** backend (`tcg/wasm32.c`, `tcg/wasm32.h`) that dynamically translates QEMU TCG Translation Blocks (TBs) into standalone WebAssembly modules via `instantiate_wasm` (`EM_JS`) at runtime, with garbage-collected instance recycling (`FinalizationRegistry`) and fallback TCI interpreter.
  - **SMP:** **Yes** — Multi-Threaded TCG (**MTTCG**) compiled with `-pthread -sPROXY_TO_PTHREAD=1 -matomics -mbulk-memory` (`README.md`).
  - **Virtual FS / Disk I/O:** Full QEMU `virtfs` (9p), VirtIO-blk/net, Emscripten FS, `xterm-pty` console.
  - **Concurrency Limits:** Build flags reserve **`-sTOTAL_MEMORY=2300MB`** (`README.md`) in a single Wasm32 shared linear memory; heavy memory reservation limits concurrent browser tabs.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (QEMU `softmmu` full system emulation).
  - **Guest Arch & OSes:** `x86_64`, `aarch64`, `riscv64` (`README.md` build targets; extensible to other QEMU softmmu targets). Runs Alpine, Debian, Ubuntu, Buildroot, Zephyr, UEFI (`YangGangUEFI/qemu-wasm-uefi`).
  - **Unmodified ELF & Workloads:** Complete unmodified 64-bit Linux ELF ecosystem (`apk`/`apt`, `bash`, `python3`, `node`, `git`, `gcc`), subject to browser CPU/memory ceilings.
  - **Supported Hosts:** Web browsers (**strictly requires COOP/COEP + `SharedArrayBuffer`** for pthreads + `PROXY_TO_PTHREAD` + Asyncify), Node/Emscripten.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** Large Emscripten build linking statically compiled `glib 2.75`, `zlib`, `libffi`, and QEMU softmmu (~20–40+ MB per target Wasm binary; no prebuilt GitHub releases in this repo).
  - **Memory & Threads:** Pre-allocates **2,300 MB** (`-sTOTAL_MEMORY=2300MB`, `-sMALLOC=mimalloc`) in default `README.md` build; spawns multiple Web Worker pthreads (main proxy + vCPU MTTCG threads + I/O).

---

### 8. `qemu/qemu` (Upstream v11.2.50 — Native Unprivileged TCG & Upstreamed Emscripten/Wasm64 TCI)
- **Metadata:**
  - **Repo URL:** https://github.com/qemu/qemu
  - **Local Clone Path:** `repos/a2/qemu__qemu`
  - **Stars / Last Commit:** 14,294★ | `2026-12-26` (upstream `VERSION` `11.2.50`)
  - **License:** `GPL-2.0` (`COPYING`, `LICENSE`) / `LGPL-2.1` (`COPYING.LIB`) + permissive firmware components
  - **Language:** C (+ Rust experimental device crates)
  - **Embeddability:** Standalone CLI (`qemu-system-*`), QMP JSON control socket, libvirt/wrapper integration, Emscripten `wasm64` build
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm Restore:** Native TCG boots minimal Alpine/Buildroot Linux in ~2–8 s; supports full live VM snapshots (`savevm`/`loadvm` on QCOW2, memory migration files, ~0.2–1 s restore depending on RAM).
  - **CPU Engine & Native Slowdown:**
    - **Native hosts (unprivileged TCG, `-accel tcg`):** Mature dynamic binary translator targeting `x86_64`, `aarch64`, `riscv64`, `ppc64`, `s390x`, `loongarch64`, `sparc64` (`tcg/`). Typically **~5–15× slower than native** (CoreMark ~12,500 it/s on Apple M4 per `waarm64/docs/comparison.md`).
    - **Web/Emscripten target (newly merged upstream!):** `configure:186,357,474` and `meson.build:57,59` officially support `host_os=emscripten` + `host_arch=wasm64` (`-m64 -sMEMORY64=1` or `--wasm64-32bit-address-limit` `-sMEMORY64=2`), executing via **`tcg/tci`** (Tiny Code Interpreter — no `tcg/wasm` JIT backend merged upstream yet, so much slower than `ktock/qemu-wasm` or `waarm64`).
  - **SMP:** Yes — Multi-Threaded TCG (MTTCG) on native hosts and Emscripten pthreads.
  - **Virtual FS / Disk I/O:** Gold-standard VirtIO-blk/scsi/9p/net/vsock/gpu, QCOW2 backing-file copy-on-write overlays, user-mode SLIRP/passt networking (no root/TAP needed).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (reference implementation for virtualized hardware).
  - **Guest Arch & OSes:** 25+ architectures (`x86_64`, `i386`, `aarch64`, `arm`, `riscv64`, `riscv32`, `mips`, `ppc64`, `sparc`, `s390x`, `m68k`, etc.); virtually every OS ever built (Linux, BSDs, Windows, DOS, macOS, Plan 9, Haiku, RTOS).
  - **Unmodified ELF & Workloads:** 100% unmodified ELF, `apk`/`apt`, `bash`, `python3`, `node`, `git`, `gcc`/`rustc`, HTTP servers, nested containers.
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (zero `/dev/kvm`, zero root, using `-accel tcg -netdev user`), **macOS / Linux / Windows / BSD**, and **Web browsers** (experimental upstream Emscripten `wasm64` + COOP/COEP/SAB).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** ~15–40 MB per `qemu-system-<arch>` native binary plus shared libs (`glib`, `pixman`, `slirp`, firmware ROMs).
  - **Idle RSS & CoW:** Guest RAM allocated lazily via host demand-paging (idle Alpine 256 MiB VM uses ~40–90 MiB RSS; QCOW2 overlays provide near-zero disk CoW per sandbox; KSM/file-backed RAM sharing possible). Spawns 1 main + `N` vCPU + I/O threads.

---

### 9. `ibuildthecloud/rv64.js` — Rust RV64GCV CPU + Wasm JIT Outperforming v86 on Browser Workloads
- **Metadata:**
  - **Repo URL:** https://github.com/ibuildthecloud/rv64.js
  - **Local Clone Path:** `repos/a2/ibuildthecloud__rv64.js`
  - **Stars / Last Commit:** 8★ | `2026-08-17` (`v0.2.0` released `2026-08-17`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** Rust (workspace: `rv64-core`, `rv64-dbt`, `rv64-linux`, `rv64-run`, `rv64-system`, `rv64-wasm`) + JavaScript ESM (`web/rv64.js`)
  - **Embeddability:** Clean typed JS/TS ESM API (`RV64.create`, `rv64.d.ts`) for browsers and Node.js (`examples/boot-linux.mjs`)
- **Constraint 1 — Performance:**
  - **Cold Boot & Benchmark vs `copy/v86` (`PERFORMANCE_PROGRESS.md`):** Authoritative R080 117-trial scorecard in Chrome 150 / V8 15.0 passes **11/13 workloads vs `copy/v86`**: faster than `v86` on **Python** (`0.875×` elapsed), **SHA-256** (`0.608×`), and **shared 9P I/O** (`0.655×`); loses only on Matched Boot (**2,338.4 ms** vs `v86` 1,562.2 ms, 1.50×) and Compile (1,058.8 ms vs 718.3 ms, 1.47×). Note: owner marked the JIT parity exercise concluded as of `2026-08-10`.
  - **CPU Engine:** Rust RV64GCV (`VLEN=128, ELEN=64`, Sv39/Sv48) interpreter + **WebAssembly dynamic binary translation (JIT)** (`crates/rv64-dbt`) in both full-system and experimental user-mode loops.
  - **SMP / Snapshots:** Single hart (no SMP); no production snapshot/fork API yet.
  - **Virtual FS / Disk I/O:** TinyEMU-derived machine model with VirtIO-console, VirtIO-blk (`ext4`), VirtIO-9p (host directory & in-memory), and VirtIO-net via Fetch, WISP, wsproxy, or browser-local LAN (`README.md`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (direct Linux kernel boot; also includes experimental static-ELF user-mode runner, explicitly documented as incomplete).
  - **Guest Arch & OSes:** `riscv64` (`RV64GCV`). Demo runs **Alpine 3.24 on Linux 6.12** with working `apk` networking (`README.md`).
  - **Unmodified ELF & Workloads:** Standard `riscv64` Linux ELF binaries, `apk`, `sh`, `python3`, `gcc`/`tcc`, 9p file sharing.
  - **Supported Hosts:** Web browsers (single-core Wasm, no SAB required for standard boot), Node.js (Pod/macOS/Linux/Windows).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine & Image Size (`gh release view v0.2.0` & `demo-images-v4 -R ibuildthecloud/rv64.js`):** `rv64_wasm.wasm` **4.49 MB**, `rv64.js` **0.08 MB**, `rv64.d.ts` **0.01 MB**; demo Linux kernel `modern-Image` **4.01 MB**, Alpine rootfs `modern-alpine.ext4` **75.0 MB** (512 MiB default guest RAM in example). 1 host thread / Web Worker.

---

### 10. `1vcian/Vetro` — Full-System 4-Core ARM64 Android 15 & Linux Emulator in Rust+Wasm with Out-of-Band Inspection
- **Metadata:**
  - **Repo URL:** https://github.com/1vcian/Vetro
  - **Local Clone Path:** `repos/a2/1vcian__Vetro`
  - **Stars / Last Commit:** 28★ | `2026-12-23` (`93b8293`)
  - **License:** `AGPL-3.0-only` (`LICENSE`, `NOTICE`)
  - **Language:** Rust (nightly, Edition 2024) + TypeScript/WebAssembly
  - **Embeddability:** Browser SPA / single-iframe embed (`Vetro Live`), plus native `Vetro Connect` relay (`connect-v0.1.1` for Linux/macOS/Windows)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm Snapshot Restore (`README.md`):** Cold Android AOSP 15 boot takes 13–28 min on slow test machines, so visitors restore a **ready-made 4-core snapshot**: **7.0–7.5 s warm resume** (15.0–15.4 s first visit including 8.0–8.2 s download of 708 MiB snapshot on Apple M2 Pro Chrome 158). Minesweeper launch after force-stop: **1.95–2.24 s** vs 1.58 s on native HVF Android SDK emulator! Also ships a quick BusyBox Linux demo guest supporting deterministic single-instruction **record and replay**.
  - **CPU Engine:** Rust ARMv8.0-A interpreter + **guest-to-WebAssembly JIT** with pre-published `.jit` hot-code hint files (`0.21–0.25 MB`) and dynamic guest clock scaling (100 MHz base up to 4× speed; pause/re-base <=10.8 ms).
  - **SMP:** **Yes — 1 to 4 parallel cores**, each in its own Web Worker sharing JIT-compiled code and Wasm memory (`?cpus=1|2|4`, `auto`).
  - **Virtual FS / Disk I/O:** Demand-paged remote disk chunks + browser overlay outside RAM (`ADR 0107`), out-of-band RAM scanner/patcher, network inspector (HAR/pcapng, clear TLS 1.3 inspection).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (ARM64 full hardware system).
  - **Guest Arch & OSes:** `aarch64` (ARMv8.0). Boots **AOSP 15 Android + microG** (4,100+ F-Droid apps, ADB over browser) AND a **minimal Linux + BusyBox shell** demo.
  - **Unmodified ELF & Workloads:** Unmodified ARM64 Linux/Android ELF & ART binaries, `sh`, ADB shell, real Android apps.
  - **Supported Hosts:** Desktop Chromium browsers (Chrome/Edge 137+; installs a Service Worker to enable **COOP/COEP + `SharedArrayBuffer`** for 4-core SMP; degrades to 1 core on older browsers). Optional native `Vetro Connect` bridge on Linux/macOS/Windows.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine & Image Size (`gh release view image-160cb2d` & `connect-v0.1.1 -R 1vcian/Vetro`):** Ready-made 4-core AOSP snapshot `ready-phone-light-4core-*.snap` **709.36 MB** (+ 160–240 MiB demand-fetched disk blocks on first use), `boot.img` 64 MB, `init_boot.img` 8 MB, `.jit` hints 0.21 MB. Native `Vetro Connect` binary: 12.02–26.86 MB.
  - **Threads:** 1–4 vCPU Web Workers + UI/I/O threads.

---

### 11. `LekKit/RVVM` — High-Performance Dual-Licensed C RISC-V VM with Tracing RVJIT & Emscripten Wasm Target
- **Metadata:**
  - **Repo URL:** https://github.com/LekKit/RVVM
  - **Local Clone Path:** `repos/a2/LekKit__RVVM`
  - **Stars / Last Commit:** 1,330★ | `2026-12-23` (`47c7c7a`)
  - **License:** **Dual `MPL-2.0` OR `GPL-3.0`** (`LICENSE-MPL` AND `LICENSE-GPL` verified locally — GitHub API only displays GPL-3.0!)
  - **Language:** C11 (zero mandatory external deps; optional SDL2/X11/Wayland)
  - **Embeddability:** Standalone CLI (`rvvm`), shared/static C library **`librvvm`**, JNI Java bindings (`src/bindings/jni/`), Libretro core, Emscripten Wasm build (`project.mk`: `OS=emscripten`, `USE_SDL=2`)
- **Constraint 1 — Performance:**
  - **Cold Boot & Snapshots:** Native RVJIT boots Linux in ~1–3 s; includes snapshot serialization subsystem (`src/core/rvvm_snapshot.c`, `SNAP_MAGIC "\x7Frvvm-snapshot0\xFF"`).
  - **CPU Engine & Native Slowdown:** Spec-compliant `rv64imafdcb` + Zkr/Zicbom/Zicboz/Sstc interpreter + **RVJIT tracing JIT** (`src/rvjit/`) with native backends for **`x86_64`, `arm64`, `arm`, `riscv64`, `loongarch64`** — documented as **faster than QEMU TCG** (`README.md`, roughly ~3–8× native). On Emscripten/Wasm (`USE_JIT=0`), falls back to optimized C interpreter (~30–80× slower than native).
  - **SMP:** **Yes** — full multi-hart SMP with multi-threaded I/O.
  - **Virtual FS / Disk I/O:** NVMe storage with **TRIM** (host space deallocation), multi-threaded async block I/O, built-in userland networking stack (no root/TAP needed), HID/framebuffer/UART, optional Linux seccomp/OpenBSD pledge self-isolation (`USE_ISOLATION=ON` in `CMakeLists.txt`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (plus WIP userland emulation in `src/rvvm_user_main.c`).
  - **Guest Arch & OSes:** `riscv64` (`rv64imafdcb`) and `riscv32`. Verified guests (`README.md`): Linux (Debian, Alpine, Buildroot via OpenSBI/U-Boot), **FreeBSD**, **OpenBSD**, **Haiku**.
  - **Unmodified ELF & Workloads:** Full unmodified RISC-V ELF, `apk`/`apt`, `bash`, `python3`, `node`, `git`, `gcc`/`rustc`, local HTTP servers, X11/Wayland desktops.
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (native C binary + built-in seccomp isolation, zero KVM/root), **macOS / Linux / Windows / BSD / Haiku / Serenity / Redox**, and **Web browsers** (Emscripten Wasm demo at `lekkit.github.io/test/index.html`, interpreter mode).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** Ultra-lean C11 codebase compiling to **<1 MB** native executable/shared library (`librvvm`; no prebuilt tarballs attached to `v0.6` GitHub release, CI nightly artifacts).
  - **Guest RAM & Threads:** Configurable from 16 MiB to multiple GiB; 1 host thread per vCPU + async I/O threads; NVMe TRIM reclaims unused disk blocks on host.

---

### 12. `cartesi/machine-emulator` — Deterministic Verifiable RV64GC Linux Emulator with CoW Fork/Snapshots & Emscripten Wasm
- **Metadata:**
  - **Repo URL:** https://github.com/cartesi/machine-emulator
  - **Local Clone Path:** `repos/a2/cartesi__machine-emulator`
  - **Stars / Last Commit:** 114★ | `2026-11-30` (`0a64f7b`, pushed `2026-12-11`; `v0.23.0` released `2026-11-24`)
  - **License:** `LGPL-3.0-or-later` (`COPYING`, `LICENSES.md`; bundled third-party deps Apache-2.0/MIT/BSD-3-Clause)
  - **Language:** C++20 + Lua 5.4 scripting
  - **Embeddability:** C API (`libcartesi.so`/`.dylib`, `src/cm.h`), CLI (`cartesi-machine`), Lua bindings, JSON-RPC remote control server (`libcartesi_jsonrpc`), and Emscripten Wasm compilation (proven in `edubart/webcm` — see Excluded table for `webcm`'s missing repo license)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm/Fork/Snapshot Restore:** Native cold Linux boot ~2–5 s; supports **sub-100ms process-level CoW branching via Unix `fork()`** (`cm_fork()`), persistent directory snapshots (`cm_store()` / `cm_load()`), and **filesystem reflink CoW cloning (`cm_clone_stored()`)** (`src/cm.h`, `CHANGELOG.md`).
  - **CPU Engine & Native Slowdown:** Highly optimized **deterministic C++ RV64GC interpreter** (no JIT, guaranteeing bit-for-bit identical cryptographic Merkle root hashes across architectures). Roughly **~20–50× slower than native** on CPU-bound tasks; multi-threaded Merkle hash-tree updates (`CHANGELOG.md`).
  - **SMP:** No (single RV64GC hart by design for strict determinism).
  - **Virtual FS / Disk I/O:** Flash drives (ext2/ext4 memory-mapped backing stores), VirtIO-net and VirtIO-9p host shared filesystem (in non-verifiable prototyping mode), `cmio` yield channel (used by `webcm` for browser Fetch HTTPS proxying).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (complete RV64GC privileged + unprivileged ISA, deterministic Linux 6.5+).
  - **Guest Arch & OSes:** `riscv64` (`RV64GC`). Runs Ubuntu, Debian, Alpine (`edubart/webcm` boots Alpine 3.22.2 + Linux 6.5.13 with `bash`, `neovim`, `tcc`, `git`, `lua`, `micropython`, `sqlite`, `gcompat`, `apk`).
  - **Unmodified ELF & Workloads:** Full unmodified `riscv64` ELF binaries, `apk`/`apt`, `bash`, `python3`, `git`, `gcc`/`tcc`, HTTP servers (inside guest or via VirtIO-net/proxy).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (Linux amd64/arm64, zero KVM/root), **macOS / Linux**, and **Web browsers** via Emscripten (e.g., `edubart/webcm` runs single-threaded with Asyncify + Fetch — **no COOP/COEP/SAB required** unless using `xterm-pty` SAB mode).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine & Image Size (`gh release view v0.23.0 -R cartesi/machine-emulator`):** Debian package `machine-emulator_amd64.deb` **60.86 MB**, `machine-emulator_arm64.deb` **58.20 MB** (includes shared libs, Lua runtime, tools, uarch ROM). When compiled via Emscripten with zlib-compressed Linux 6.5.13 + Alpine 3.22.2 (`edubart/webcm`), the **entire all-in-one Wasm bundle (`webcm.wasm`) is 32 MiB** (`RAM_SIZE=256 MiB`, `ROOTFS_SIZE=384 MiB`, `TOTAL_MEMORY=768 MB`).
  - **CoW & Threads:** Full OS page-cache + reflink CoW sharing across forked/cloned stored machines; 1 execution thread (+ worker pool only during Merkle hash updates).

---

## Group 2 — AI-Agent & Browser-Sandbox Wrappers Built on Track A2 Emulators (7 Projects)

### 13. `deepclause/agentvm` — Zero-Dependency Node.js AI-Agent Linux Sandbox (c2w/TinyEMU + Pre-Warmed Wizer Snapshot + Region JIT)
- **Metadata:**
  - **Repo URL:** https://github.com/deepclause/agentvm
  - **Local Clone Path:** `repos/a2/deepclause__agentvm`
  - **Stars / Last Commit:** 80★ | `2026-11-05` (`183135f`, `package.json` v0.5.0)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** JavaScript (pure Node.js `>=20` built-in `node:wasi`, zero npm runtime dependencies)
  - **Embeddability:** npm package `deepclause-agentvm` (`AgentVM` JS API, CLI `agentvm`, JSON-RPC `serve` mode, Vercel AI SDK `tool()` helper)
- **Constraint 1 — Performance:**
  - **Cold Boot & Warm Command Latency (`V2.md`, `CHANGELOG.md`):** Persistent warm VM achieves **~1.07 s cold boot** (from Wizer snapshot) and **~10 ms warm `exec`**! Pre-warmed v0.5.0 snapshot (caching Linux page/dentry caches for Python/Node/npm/git/pi before Wizer freeze) cuts cold first runs in a fresh VM: `python3 -c pass` **3.3 s → 0.65 s**, `node -e 0` **5.7 s → 1.7 s**, `npm --version` **11.5 s → 7.4 s** (`CHANGELOG.md`).
  - **CPU Engine:** `container2wasm` TinyEMU RV64 interpreter inside `node:wasi` + **opt-in experimental Region JIT (`AGENTVM_JIT_V2=1`)** compiling hot RISC-V page-confined CFGs to Wasm in a background worker (`CHANGELOG.md`: **2.9×** CPU-bound Python, **2.0×** `node` startup, **1.5×** `node` int loop; off by default).
  - **SMP:** No (1 RV64 hart in a Node `worker_threads` worker).
  - **Virtual FS / Disk I/O:** Live host directory mounts (`mounts: {'/mnt/data': './folder'}`) via WASI preopened dirs + 9p, persistent root overlay tests, pure-JS userspace TCP/UDP/DNS NAT stack (`src/network.js`) over QEMU-framed Ethernet sockets, framebuffer + audio (runs Doom).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (real Linux kernel + Alpine Linux 3.21.9 `riscv64`).
  - **Guest Arch & OSes:** `riscv64` Alpine 3.21.9 pre-loaded with **Python 3.12.16**, **Node.js 22.23.4**, `npm`, `git`, `pi`.
  - **Unmodified ELF & Workloads:** Full unmodified `riscv64` ELF binaries, `apk`, `sh`/`bash`, `python3`, `node`/`npm`, `git`, outbound HTTP/HTTPS/DNS (with firewall policy).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods**, **macOS / Linux / Windows** (anywhere Node.js `>=20` runs — zero Docker/Wasmtime/native binaries required at runtime). Not a browser-tab runtime (relies on `node:wasi` + `net.Socket`).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Image Size (`agentvm-alpine-python.wasm` Git LFS pointer verified locally):** **482,969,196 bytes (460.6 MiB)** for the pre-warmed Alpine+Python+Node Wizer snapshot (`CHANGELOG.md`: grew from 374 MB to 482 MB when page/dentry cache warmup was added).
  - **Memory & Threads:** Loads full Wasm linear memory snapshot in-process (~500–700 MiB RSS per VM); 1 main Node event loop + 1 VM Worker (+ 1 JIT compiler worker when `AGENTVM_JIT_V2=1`).

---

### 14. `prime-radiant-inc/external-sandbox-v86` — Node.js HTTP/WS/Codex Agent Sandbox Wrapping v86 + Live 9p Mounts
- **Metadata:**
  - **Repo URL:** https://github.com/prime-radiant-inc/external-sandbox-v86
  - **Local Clone Path:** `repos/a2/prime-radiant-inc__external-sandbox-v86`
  - **Stars / Last Commit:** 11★ | `2026-11-16` (`4134917`, v0.4.0)
  - **License:** `Apache-2.0` (`LICENSE`)
  - **Language:** TypeScript (Node.js `>=22`) + C guest agent (`guest/agent/agent.c`)
  - **Embeddability:** `npx external-sandbox-v86`, HTTP `POST /exec`, WebSocket `/exec/ws`, Codex `exec-server` protocol (`/codex`), browser xterm UI at `http://127.0.0.1:8686/`
- **Constraint 1 — Performance:**
  - **Cold Boot & Execution:** Boots bundled 32-bit Alpine 3.21.0 directly via `bzimage` + `initrd.img` on `v86` `0.5.458` (`images/linux/image.json`), keeping VM warm across `/exec` calls via a custom C guest agent (`guest/agent/agent.c`). No VM snapshot restore by default; relies on persistent warm VM process.
  - **CPU Engine:** `copy/v86` x86-32→Wasm JIT.
  - **SMP / FS I/O:** 1 vCPU; **live read-write host directory mounts over `virtio-9p` (`9p2000.L`)** at `/mnt/<name>` with zero import/export step; network disabled by default, optional allowlisted HTTP(S) egress proxy with **host-side API-key placeholder substitution** (`README.md`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (Linux `6.12.114-r0` + Alpine 3.21.0 i386, commands run as unprivileged guest UID/GID 1000).
  - **Guest Arch & OSes:** `i386` Alpine 3.21.0 bundled with `bash`, `python3`, `git`, `ripgrep`, BusyBox (`--packages` adds Alpine packages at boot).
  - **Unmodified ELF & Workloads:** 32-bit x86 ELF, `apk`, `bash`, `python3`, `git`, `ripgrep`. Base image omits `node`/`npm` (runs Node on host).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (Linux), **macOS**, **Linux** (Node `>=22`; Windows explicitly excluded in `docs/npm.md` due to POSIX 9p host-mount assumptions).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Package & Image Size (`images/linux/image.json`, `README.md`):** Total npm download **~36 MB** including `bzimage` **7.34 MiB** (7,696,896 B), `initrd.img` **26.26 MiB** (27,540,153 B), `seabios.bin` 128 KiB, `vgabios.bin` 35.5 KiB, plus `v86` ~2.2 MB.
  - **Guest RAM & Threads:** Configured `memoryMiB: 512` (`image.json`); single Node.js process running 1 `v86` instance.

---

### 15. `MercuryWorkshop/anuraOS` — Offline Browser PWA WebOS & Linux Dev Environment on Forked v86
- **Metadata:**
  - **Repo URL:** https://github.com/MercuryWorkshop/anuraOS
  - **Local Clone Path:** `repos/a2/MercuryWorkshop__anuraOS`
  - **Stars / Last Commit:** 548★ | `2026-11-04` (`cc18239`, pushed `2026-11-10`; v2.0.0)
  - **License:** `AGPL-3.0-only` (`LICENSE`, `package.json`)
  - **Language:** JavaScript / TypeScript + Rust (`MercuryWorkshop/v86` fork)
  - **Embeddability:** Self-hosted static PWA (`anura.zip`), modular `Anura-API` (`anura.x86.openpty()`, `anura.x86.emulator`)
- **Constraint 1 — Performance:**
  - **Boot & Engine:** Embeds `MercuryWorkshop/v86` (32-bit x86→Wasm JIT) with `v86` saved-state fast resume, PTY multiplexing (`openpty`), and X11/Wayland graphical Linux window forwarding onto the browser desktop.
  - **SMP & FS I/O:** Single vCPU; synced Filer/IndexedDB VFS + `v86` 9p / virtual HDD (`anura.x86hdd`), outbound networking via Wisp (`libcurl.js`/WebSocket relay).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (x86 Alpine/Debian Linux inside ChromeOS-style browser PWA).
  - **Guest Arch & OSes:** `i386` Alpine Linux (default `make rootfs-alpine`) and custom x86 rootfses.
  - **Unmodified ELF & Workloads:** 32-bit x86 Linux ELF, `apk`, `sh`/`bash`, `python3`, `git`, graphical X11 Linux apps.
  - **Supported Hosts:** Web browsers (Chromium primary target per `README.md`; offline PWA; COOP/COEP not mandatory for single-core v86). Note: building rootfs from source requires Linux x86/Docker, runtime is 100% browser-side.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Bundle Size (`gh release view latest -R MercuryWorkshop/anuraOS`):** Continuous build `anura.zip` **30.93 MB** (contains full webOS + v86 Wasm + assets; separate Linux rootfs image). Single vCPU Worker + browser UI thread.

---

### 16. `Len4m/browser-agent-v86-poc` — Static-SPA Browser AI-Agent Sandbox on v86 Alpine
- **Metadata:**
  - **Repo URL:** https://github.com/Len4m/browser-agent-v86-poc
  - **Local Clone Path:** `repos/a2/Len4m__browser-agent-v86-poc`
  - **Stars / Last Commit:** 9★ | `2026-09-08` (`v0.9.8-beta.12`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** TypeScript (static SPA)
  - **Embeddability:** Self-contained static web SPA (`v86 ^0.5.445`, `@xterm/xterm`, `@huggingface/transformers`)
- **Constraint 1 — Performance:**
  - **Boot, Snapshots & Engine:** Uses `copy/v86` x86-to-Wasm JIT with immutable root profiles, browser-persistent workspaces, and **portable snapshots** (`README.md`). Separates user terminal (`serial0`), AI agent tool bus (`serial1` / `/dev/ttyS1`), and multiplexed PTYs (`serial2` / `/dev/ttyS2`).
  - **SMP / Network:** 1 vCPU; optional WebSocket `wsnic` networking (local or relay).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`i386` Alpine Linux with Python 3 guest runner preinstalled).
  - **Unmodified ELF & Workloads:** 32-bit Alpine ELF, `apk`, `sh`, `python3` agent tool execution driven by in-browser WebGPU/WASM Transformers.js or local Ollama.
  - **Supported Hosts:** Web browsers (100% static SPA, no server or Docker at runtime; COOP/COEP optional unless WebGPU/threaded Transformers.js requires SAB).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine & RAM:** Standard `v86` ~2.2 MB Wasm+JS + Alpine x86 profile (~30–60 MB image); runs in 1 VM thread + browser LLM worker.

---

### 17. `progrium/env86` — Go CLI & Embeddable VM Wrapper for v86 (Archived)
- **Metadata:**
  - **Repo URL:** https://github.com/progrium/env86
  - **Local Clone Path:** `repos/a2/progrium__env86`
  - **Stars / Last Commit:** 67★ | `2025-01-02` (Archived)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** Go (`go.mod` — `chromedp`, `hugelgupf/p9`, `progrium/go-netstack`)
  - **Embeddability:** Go CLI (`env86 boot/prepare/serve/network/create`) and Go library
- **Constraint 1 — Performance:**
  - **Boot & Engine:** Wraps `copy/v86` inside headless Chrome (`chromedp`) or WebView2/WKWebView (`tractor.dev/toolkit-go/desktop`), booting from prebuilt `v86` initial state snapshots + 9p filesystem (`hugelgupf/p9`) and userspace Go TCP/IP (`go-netstack`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`i386` Alpine 3.18+ Linux from Dockerfiles via `env86 create`, runtime is unprivileged `v86` in Chrome/WebView).
  - **Supported Hosts:** Web static export (`env86 prepare`), macOS / Linux / Windows / unprivileged Pod (requires Chromium/WebView for headless execution).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Go binary + Chromium/WebView overhead (~150–300 MiB RSS per headless browser VM) + `v86` state/image tarball.

---

### 18. `Darin755/browser-linux` — Standalone Browser Buildroot Linux Shell on v86
- **Metadata:**
  - **Repo URL:** https://github.com/Darin755/browser-linux (migrated mirror on Codeberg)
  - **Local Clone Path:** `repos/a2/Darin755__browser-linux`
  - **Stars / Last Commit:** 193★ | `2026-11-02` (`6d70045`)
  - **License:** `GPL-3.0` (`LICENSE`; bundles BSD-2-Clause `v86`, `xterm.js`, `localForage`)
  - **Language:** JavaScript / HTML
  - **Embeddability:** Embeddable iframe (`embed.html`) & static GitHub Pages site
- **Constraint 1 — Performance:**
  - **Engine & Persistence:** `copy/v86` x86-32→Wasm JIT with IndexedDB/`localForage` state persistence; single vCPU, no COOP/COEP required.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (custom Buildroot x86 Linux ISO, `Darin755/browser-buildroot`).
  - **Workloads & Hosts:** BusyBox/Linux CLI tools in any modern Web browser (zero server).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** `v86` ~2.2 MB + minimal Buildroot ISO (~10–25 MB); 1 browser thread.

---

### 18b. `flisk-sh/linux2wasm` — Dual-Engine Zero-Server Browser Linux Pod (`v86` Fallback + `unkernel` Auto)
*(Transferred from Track A1 during cross-track deduplication — counted canonically here in Track A2 for its `v86` browser-pod engine while explicitly noting its dual-engine `unkernel` auto-selection on JSPI browsers.)*
- **Metadata:**
  - **Repo URL:** https://github.com/flisk-sh/linux2wasm
  - **Local Clone Path:** `repos/a2/flisk-sh__linux2wasm`
  - **Stars / Last Commit:** 0★ | `2026-12-25` (`d675172`; `v0.2.0` released `2026-11-29`)
  - **License:** `MIT` (`LICENSE`, `package.json`)
  - **Language:** JavaScript (ESM `pod.js`, `unkernel.js`)
  - **Embeddability:** Single-import browser ESM library (`startBrowserPod({ base, engine: 'auto' | 'v86' | 'unkernel' })` with `write()`, `read()`, `run()`, `stop()`)
- **Constraint 1 — Performance:**
  - **Cold Boot (`README.md`):** In `engine: 'v86'` mode, starts in **~3–8 s** (~3 s once browser-cached, ~12.6 MB first download); in `'auto'` mode on JSPI browsers (Chrome/Edge 137+, Firefox 153+, Safari 27+), delegates to `unkernel` (~0.1 s cached, ~16 MB first download). Single command at a time, 1 MB stdout/stderr cap, no network.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`v86` mode boots Linux 6.8 + BusyBox `sh`/`sed`/`awk`/`tar`/`gzip`/`curl`/`wget` — shell-only, 128 MB RAM; `unkernel` mode adds Alpine 3.24 + offline Python 3.14).
  - **Supported Hosts:** All Web browsers (`v86` fallback requires **no JSPI and no COOP/COEP/SAB**).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint (`README.md`):** `v86` engine + Linux 6.8/BusyBox bundle **~12.6 MB** first download, **128 MB** guest RAM (in-memory only, ephemeral on tab reload).

---
## Group 3 — Foundational, Cross-OS & Minimalist Pure-Software / Wasm Hardware Emulators (25 Projects across 29 Cloned Repos)

### 19. Fabrice Bellard's `TinyEMU` Ecosystem (4 Cloned GitHub Mirrors/Forks: `dearchap/tinyemu`, `fernandotcl/TinyEMU`, `a3f/TinyEMU`, `ktock/tinyemu-c2w`)
- **Metadata:**
  - **Upstream:** https://bellard.org/tinyemu/ (powers https://bellard.org/jslinux/)
  - **Cloned Repos & Paths:**
    - `dearchap/tinyemu` (100★ | commit `2018-10-09`, v`2018-09-23`) — `repos/a2/dearchap__tinyemu`
    - `fernandotcl/TinyEMU` (153★ | commit `2020-05-25`, v`2019-02-10` + macOS/iOS/SDL2/ELF/initrd, archived) — `repos/a2/fernandotcl__TinyEMU`
    - `a3f/TinyEMU` (3★ | commit `2026-11-08`, v`2019-12-21` + audio + modern `emsdk` Wasm build) — `repos/a2/a3f__TinyEMU`
    - `ktock/tinyemu-c2w` (1★ | commit `2024-08-26`, WASI-patched TinyEMU powering `container2wasm` riscv64) — `repos/a2/ktock__tinyemu-c2w`
  - **License:** `MIT` (`MIT-LICENSE.txt`); bundled `slirp/` userspace TCP/IP stack is `BSD-2-Clause` (`fernandotcl/TinyEMU/README.md`)
  - **Language:** C (minimalist ~10K LOC; native `Makefile` + Emscripten `Makefile.js`)
  - **Embeddability:** Standalone C CLI (`temu`), C library (`libtemu.a` in `fernandotcl`), Emscripten JS/Wasm (`js/riscvemu64-wasm.js`, `js/riscvemu32-wasm.js`), WASI module (`ktock/tinyemu-c2w`)
- **Constraint 1 — Performance:**
  - **Boot & Snapshots:** Native RISC-V Linux boots in ~1–3 s; browser Emscripten Wasm boots Buildroot RISC-V in ~2–5 s. Disk images open in copy-on-write **snapshot mode by default** (non-persistent unless `-rw` passed, `dearchap/tinyemu/readme.txt`). No built-in RAM suspend/resume (added externally via Wizer in `container2wasm`).
  - **CPU Engine:** Clean portable C **interpreter** (`riscv_cpu.c`, 32/64/128-bit XLEN + softfp). No JIT (~40–100× slower than native). Note: TinyEMU's built-in `x86` machine (`x86_machine.c`) uses Linux KVM (`-no-accel` falls back to software? Actually Bellard's open-source TinyEMU `readme.txt` explicitly notes `x86 system emulator based on KVM` — the pure-software browser x86 JSLinux engine is NOT open-sourced; **only the RISC-V RV32/RV64/RV128 target is pure-software & Wasm!**).
  - **SMP / FS I/O:** Single hart; VirtIO-console, VirtIO-net (SLIRP user-mode NAT, no root), VirtIO-blk, VirtIO-9p (`fs_disk.c`, plus HTTP remote 9p `fs_net.c`/`fs_wget.c` for zero-download streaming rootfs!), SimpleFB/SDL2.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (RV32/RV64/RV128 IMAFDQC, Sv32/Sv39/Sv48).
  - **Guest Arch & OSes:** `riscv32`, `riscv64`, `riscv128`. Boots Buildroot Linux, Alpine, Fedora RISC-V, Apache NuttX (`lupyuen/nuttx-tinyemu`), seL4 (`ChuanyuXue/sel4.run`).
  - **Unmodified ELF & Workloads:** Unmodified `riscv64`/`riscv32` ELF binaries, `apk`, `sh`/`bash`, `python3`, `git`, `tcc`/`gcc` (interpreter speed limits large compiles).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (native C or WASI), **Web browsers** (Emscripten Wasm or asm.js — **no COOP/COEP/SAB required**), **macOS / Linux / iOS**.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** Native `temu` binary ~200–400 KB; Emscripten `riscvemu64-wasm.wasm` ~200–500 KB (`INITIAL_MEMORY=67108864` = 64 MiB default in `a3f/TinyEMU/Makefile.js` with `ALLOW_MEMORY_GROWTH=1`). Minimal Buildroot RISC-V kernel + rootfs ~6–15 MB. Single host thread.

---

### 20. `jtolio/tinyemu-go` — Pure-Go (Zero-CGO) Transliteration of TinyEMU RISC-V Linux Emulator
- **Metadata:**
  - **Repo URL:** https://github.com/jtolio/tinyemu-go
  - **Local Clone Path:** `repos/a2/jtolio__tinyemu-go`
  - **Stars / Last Commit:** 77★ | `2026-01-27`
  - **License:** `MIT` (`LICENSE`)
  - **Language:** Go (`go 1.25.5`, zero CGO)
  - **Embeddability:** Pure Go library (`temubox/example/main.go`) directly embeddable into Go server apps & unprivileged Pods without C toolchains or FFI
- **Constraint 1 — Performance:**
  - **Engine & Speed:** Pure-Go RV64GC interpreter transliterated from TinyEMU; no JIT (~1.5–3× slower than C TinyEMU due to Go bounds checks/GC, i.e., ~80–200× slower than native). Single hart, VirtIO console/9p/block.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv64` Linux kernel + rootfs, e.g., Alpine/Buildroot).
  - **Supported Hosts:** **Unprivileged Kubernetes Pods**, **macOS / Linux / Windows** (cross-compiles anywhere Go runs, including `GOOS=js GOARCH=wasm`).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Compiles into a ~3–5 MB standalone static Go binary; guest RAM allocated as Go byte slice (e.g., 64–256 MiB); minimal goroutine overhead.

---

### 21. `chipsalliance/dromajo` — TinyEMU-Derived RV64GC Linux Emulator with Cycle Checkpointing
- **Metadata:**
  - **Repo URL:** https://github.com/chipsalliance/dromajo
  - **Local Clone Path:** `repos/a2/chipsalliance__dromajo`
  - **Stars / Last Commit:** 244★ | `2024-11-16` (`8c0c1e3`)
  - **License:** `Apache-2.0` (`LICENSE`) + `MIT` (`MIT-LICENSE.txt`, TinyEMU origin)
  - **Language:** C / C++ (CMake)
  - **Embeddability:** Standalone CLI (`dromajo`) + static C library (`libdromajo_cosim.a` + `dromajo_cosim.h`)
- **Constraint 1 — Performance:**
  - **Boot, Snapshots & Engine:** Fast C++ RV64GC interpreter (ISA 2.3 / priv 1.11, Sv39/Sv48) specifically engineered to boot Linux, **generate deterministic cycle-accurate checkpoints**, and resume checkpoints instantly (`README.md`). Supports SMP multi-hart simulation.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv64` Linux + BusyBox/Buildroot/SPEC benchmarks).
  - **Supported Hosts:** **Unprivileged Pods**, **Linux / macOS** (native C++ — no browser Wasm port).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Sub-MB native binary + library; checkpoint files scale with configured guest RAM (64–256+ MiB).

---

### 22. `ading2210/linuxpdf` — TinyEMU RISC-V Linux Compiled to asm.js Running Inside a PDF File
- **Metadata:**
  - **Repo URL:** https://github.com/ading2210/linuxpdf
  - **Local Clone Path:** `repos/a2/ading2210__linuxpdf`
  - **Stars / Last Commit:** 5,254★ | `2025-02-02` (`9d6ff29`)
  - **License:** `GPL-3.0` (`LICENSE`; wraps MIT TinyEMU)
  - **Language:** C (Emscripten asm.js) + JavaScript + Python PDF generator
  - **Embeddability:** Self-contained `.pdf` file (`linux.pdf`) opening in Chromium/Firefox built-in PDFium/PDF.js viewers
- **Constraint 1 — Performance:**
  - **Boot & Engine:** TinyEMU RV32/RV64 (`vm_32.cfg`, `vm_64.cfg`) compiled with Emscripten to **non-Wasm asm.js** (required by PDFium's V8 sandbox without Wasm) — cold boot takes ~3–6 s inside Chrome PDF viewer (~100–300× slower than native). Single-threaded, no snapshots, virtual keyboard/ASCII framebuffer rendered via PDF text fields.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv32`/`riscv64` Linux + BusyBox inside a static PDF).
  - **Workloads & Hosts:** Minimal BusyBox shell inside Chromium/Firefox PDF viewers (novelty/proof-of-concept demonstrating unprivileged software-only Linux portability).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Single ~5–10 MB PDF embedding asm.js TinyEMU + Linux kernel + initramfs.

---

### 23. `s-macke/jor1k` — Classic Browser OpenRISC 1000 (+ RISC-V) Linux Emulator with 2–16 Core SMP
- **Metadata:**
  - **Repo URL:** https://github.com/s-macke/jor1k
  - **Local Clone Path:** `repos/a2/s-macke__jor1k`
  - **Stars / Last Commit:** 1,803★ | `2022-07-27` (`3c7103b`, pushed `2025-11-01`)
  - **License:** `BSD-2-Clause` (`LICENSE.md`)
  - **Language:** JavaScript (asm.js + `js/wasm/riscv.c` WebAssembly experiment)
  - **Embeddability:** Browser JS bundle (`jor1kGUI`), Web Worker execution, educational embed (UIUC CS courses)
- **Constraint 1 — Performance:**
  - **Boot & Engine:** Boots OpenRISC Linux in ~3–8 s using `safe`, `smp`, or **`asm` (asm.js)** CPU interpreters (`test/cpu-facade.js`) plus a Wasm RISC-V core (`js/wasm/riscv.c`). No JIT (~50–150× slower than native); no VM snapshots.
  - **SMP:** **Yes** — cooperative multi-core SMP demo supporting 2, 4, 8, or 16 cores (`README.md`, stability decreases at higher counts).
  - **Virtual FS / Disk I/O:** Custom 9p filesystem (`js/worker/filesystem/`) streaming files on demand over HTTP, virtual Ethernet via WebSocket relay, Linux framebuffer / Wayland / terminal.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (OpenRISC `or1k` + experimental `riscv32`, plus RTEMS RTOS).
  - **Guest OSes & Workloads:** OpenRISC Linux with BusyBox, `gcc` (edit-compile-run C in browser!), `python`, `lua`, `perl`, `nasm`, `vim`. Niche `or1k` ISA lacks modern prebuilt Alpine/Debian packages (`apk`/`apt`).
  - **Supported Hosts:** All Web browsers (**no COOP/COEP/SAB required**), Node.js.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** <1 MB JS/asm.js emulator; minimal `or1k` Linux kernel ~2–3 MB + on-demand 9p files; default 32–64 MiB guest RAM; 1 Web Worker.

---

### 24. `nepx/halfix` — Portable C99 x86-32 PC Emulator (Native + Emscripten Wasm) with Savestates
- **Metadata:**
  - **Repo URL:** https://github.com/nepx/halfix
  - **Local Clone Path:** `repos/a2/nepx__halfix`
  - **Stars / Last Commit:** 795★ | `2021-01-28` (`37a2d13`, pushed `2022-12-26`)
  - **License:** `GPL-3.0` (`LICENSE`)
  - **Language:** C99 + Node.js build driver (`makefile.js`) + Emscripten Wasm (`--enable-wasm`)
  - **Embeddability:** Native CLI (SDL/GTK3/Win32/TUI) and browser JS/Wasm (`libhalfix.js`, `runtime.js`)
- **Constraint 1 — Performance:**
  - **Boot, Snapshots & Engine:** Pure C99 x86-32 interpreter (FPU, MMX, SSE, SSE2, partial SSE3, PAE — no JIT, slower than `v86` JIT). Includes full **savestate serialization** (`src/state.c`, `tools/autogen_savestate.js`, `runtime.js`: `saveState()`). Single vCPU (no SMP).
  - **Disk I/O:** Chunked 256 KiB HTTP disk images (`tools/imgsplit.js`), IDE/ACPI/i440FX/VGA Bochs VBE; browser disks capped at 4 GB (`compatibility.md`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`i386`/`i686` PC with Bochs BIOS or SeaBIOS).
  - **Guest OSes (`compatibility.md`):** Buildroot/Linux, DOS, Windows 1.01/2.02/3.1/95/98SE/ME/NT 4.0/2000/XP (even Windows XP verified booting in browser!).
  - **Supported Hosts:** **Web browsers** (Emscripten Wasm/asm.js, **no COOP/COEP/SAB required**), **macOS / Linux / Windows / unprivileged Pods** (TUI display mode `src/display-tui.c`).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Compact C99 build (~1–2 MB native/Wasm); guest RAM configurable **1 MB to 3,584 MB** (32–128 MB typical); 1 thread.

---

### 25. `bochs-emu/Bochs` (+ Historical Emscripten Port `codinguncut/jsbochs`) — Reference Pure-Software IA-32/x86-64 Interpreter
- **Metadata:**
  - **Repo URLs & Local Clone Paths:**
    - `bochs-emu/Bochs` (1,417★ | commit `2026-12-25`, v3.1) — `repos/a2/bochs-emu__Bochs`
    - `codinguncut/jsbochs` (38★ | commit `2012-10-20`, historical Emscripten Bochs PoC) — `repos/a2/codinguncut__jsbochs`
  - **License:** `LGPL-2.1` (`LICENSE`)
  - **Language:** C++
  - **Embeddability:** Standalone cross-platform CLI/GUI, WASI-compiled backend in `container2wasm` (`ktock/Bochs` for x86_64 containers), embeddable CPU via `bochscpu`
- **Constraint 1 — Performance:**
  - **Engine & Slowdown:** Pure C++ instruction interpreter supporting everything from 386 to modern `x86_64` with AVX-512 (`bochs/README`). Native speed ~10–50 MIPS (~50–200× slower than native); `codinguncut/jsbochs` measured 0.04 MIPS in 2012 JS (`jsbochs/README.md`), while modern WASI-SDK Bochs inside `container2wasm` achieves single-digit MIPS (~100–300× slower than native). Supports **SMP** and full **save/restore state** (`bochs` snapshot dirs).
  - **FS / Network:** IDE/SATA/PCI/USB/SLIRP user-mode networking.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (complete cycle-accurate x86/x86_64 PC).
  - **Guest Arch & OSes:** `i386` through `x86_64` (AVX/AVX2/AVX-512). Boots virtually any x86/x86_64 Linux, BSD, DOS, Windows 95–11.
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (native C++ or WASI via `container2wasm`), **macOS / Linux / Windows / Android**, **Web browsers** (via `container2wasm` WASI-browser or Emscripten).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view REL_3_1_FINAL -R bochs-emu/Bochs`):** Windows installer `Bochs-win64-3.1.exe` **7.66 MB**, Linux `bochs-3.1-1.x86_64.rpm` **8.07 MB**. Guest RAM configurable from 4 MB to multiple GB.

---

### 26. `hchunhui/tiny386` — Ultra-Compact ~6K-LOC C99 i386–amd64 PC Emulator with Computed-Goto Predecode & Clang Wasm Build
- **Metadata:**
  - **Repo URL:** https://github.com/hchunhui/tiny386
  - **Local Clone Path:** `repos/a2/hchunhui__tiny386`
  - **Stars / Last Commit:** 793★ | `2026-12-20` (continuous build release)
  - **License:** `BSD-3-Clause` (`LICENSE`)
  - **Language:** C99 (zero mandatory deps: `gcc -O3 *.c -o tiny386_headless -lm`) + Clang bare-Wasm (`wasm/Makefile`, `wasm/Makefile.amd64`, custom `wasm/libc/libc.c`)
  - **Embeddability:** Tiny standalone native binary, MCU embed (ESP32-S3/P4), bare Clang Wasm browser demo (`https://hchunhui.github.io/tiny386`)
- **Constraint 1 — Performance:**
  - **Engine & Speed:** ~6K-LOC i386–i686/SSSE3 + optional **`amd64` (64-bit long mode)** interpreter with two accelerated tiers: `USE_FAST=y` fast path and **`USE_FAST=pd` computed-goto predecoded block cache** (`README.md`). Direct Linux kernel boot via JSLinux-inspired `linuxstart` stub (skips BIOS). Single vCPU; no snapshots.
  - **Peripherals:** SeaBIOS, PIC/PIT/DMA/PS2/RTC, VGA Bochs VBE, IDE (compressed CISO optional), NE2000 + `libslirp` user-mode networking, SB16/Adlib.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`i386`/`i686` + `x86_64` long mode).
  - **Guest OSes:** Modern Linux (direct `bzImage` or ISO), DOS, Windows 95/98/NT (even runs Win9x on ESP32-S3!).
  - **Supported Hosts:** **Unprivileged Pods** (`tiny386_headless`), **Web browsers** (Clang bare Wasm — **no Emscripten, no COOP/COEP/SAB required**), **Linux / Windows / macOS / ESP32**.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view continuous -R hchunhui/tiny386`):** Full release bundle `tiny386.tar.xz` **2.00 MB**; stripped headless native or Wasm binary is only a few hundred KB. Single host thread.

---

### 27. `sylirre/arm64emu-system` — Zero-Dependency C11 AArch64 `virt` UEFI Linux Emulator with Native JIT (~370 MIPS)
- **Metadata:**
  - **Repo URL:** https://github.com/sylirre/arm64emu-system
  - **Local Clone Path:** `repos/a2/sylirre__arm64emu-system`
  - **Stars / Last Commit:** 6★ | `2026-08-24` (`55c8128`, pushed `2026-09-09`)
  - **License:** `Apache-2.0` (`LICENSE`, `NOTICE`)
  - **Language:** C11 (zero external dependencies: libc + POSIX + `libm` only!)
  - **Embeddability:** Standalone CLI (`arm64emu`), embeddable library (`-DANDROID_JNI` exposing `arm64emu_main()` + `--console-fd` fd multiplexing)
- **Constraint 1 — Performance:**
  - **Measured Speed (`docs/pd.md`, `docs/jit.md`):** Measured on real EDK2 UEFI + Linux boot (400M–1.6B instructions):
    - Plain interpreter (`--no-pd`): **~36.5 MIPS** (10.97 s for 400M insns)
    - Predecoded computed-goto interpreter (default): **~89.7 MIPS** (**2.46×**, 4.46 s)
    - Opt-in native JIT (`--jit`, x86-64 first-class + AArch64 backend, block chaining, W^X `memfd` fallback): **~370 MIPS** (**~10×** over plain interpreter, >99.9% instructions native!)
  - **SMP / Snapshots:** Single vCPU; no snapshots yet.
  - **Virtual FS / Disk / Net:** `virtio-9p` (`--virtfs DIR,tag=...,ro`), repeatable `virtio-blk` (`--drive`), `virtio-console` (`hvc0`..`hvcN`), built-in user-space NAT (`src/net/`, `--netfwd tcp|udp:HOST:GUEST`, zero root/TAP!).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (QEMU `virt` machine: ARMv8-A, GICv2, PL011, PL031, PSCI, PCIe host bridge, real EDK2 `QEMU_EFI.fd` UEFI firmware).
  - **Guest Arch & OSes:** `aarch64` Linux (Alpine, BusyBox/initramfs, disk-backed distros).
  - **Unmodified ELF & Workloads:** Full unmodified `aarch64` Linux ELF, `apk`, `sh`/`bash`, `python3`, `git`, compilers, forwarded HTTP servers.
  - **Supported Hosts:** **Unprivileged Kubernetes Pods** (zero deps, W^X fallback even if RWX mmap blocked), **Linux / macOS / Android** (no browser Wasm target — native POSIX C11).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Zero-dependency C11 binary compiles to **<500 KB**; configurable `-m` guest RAM; single execution thread.

---

### 28. `cnlohr/mini-rv32ima` — ~400-LOC Single-Header C RV32IMA No-MMU Linux Emulator (~18 KB Binary)
- **Metadata:**
  - **Repo URL:** https://github.com/cnlohr/mini-rv32ima
  - **Local Clone Path:** `repos/a2/cnlohr__mini-rv32ima`
  - **Stars / Last Commit:** 2,217★ | `2025-12-21` (`84858f5`)
  - **License:** Tri-licensed **`MIT` OR `BSD` OR `CC0`** (`LICENSE`, `mini-rv32ima/mini-rv32ima.h` line 1)
  - **Language:** C (single STB-style header `mini-rv32ima.h`, ~400 LOC, zero deps — not even libc!)
  - **Embeddability:** Trivially embeddable in C/C++/Rust/Wasm/GPU shaders/microcontrollers (`MiniRV32IMAStep()` takes `struct MiniRV32IMAState` + flat RAM pointer)
- **Constraint 1 — Performance:**
  - **Engine & Speed (`README.md`):** Tight flat-RAM C interpreter achieving **~450 CoreMark** on laptop (~**½ the speed of QEMU**!), zero MMU/TLB walk overhead.
  - **Snapshots:** Entire CPU state is a fixed 12×`uint4` struct (`MiniRV32IMAState`, 192 bytes) + contiguous RAM array — instant trivial memcpy snapshot/fork!
  - **SMP / I/O:** Single hart (`RV32A` stubbed); CLINT + 8250 UART + SYSCON MMIO; initramfs embedded in kernel image (no VirtIO/9p by default).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (NOMMU Linux)** — boots real Linux RV32-NOMMU (`uClinux`) + BusyBox, `tcc`, Doom!
  - **Limitations:** **No MMU** means no `fork()` (only `vfork()`), no virtual memory protection between guest processes, flat/FDPIC binaries only (cannot run standard glibc/musl MMU distro `apk`/`apt` packages).
  - **Supported Hosts:** **Unprivileged Pods**, **macOS / Linux / Windows**, **Web browsers** (trivially compiles to tiny Wasm), **ESP32/RP2040/bare-metal**.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`README.md`):** Demo CLI compiles to **~18 KB**! Boots Linux in **<16–64 MB RAM** (down to <8 MB on MCUs); 1 host thread.

---

### 29. `sysprog21/semu` — Minimalist C RV32IMA MMU Linux Emulator with Full VirtIO Suite
- **Metadata:**
  - **Repo URL:** https://github.com/sysprog21/semu
  - **Local Clone Path:** `repos/a2/sysprog21__semu`
  - **Stars / Last Commit:** 318★ | `2026-11-05` (`a9752fb`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** C (Makefile, optional SDL2/PortAudio/minislirp)
  - **Embeddability:** Standalone lightweight CLI (`semu`) + GDB stub (`mini-gdbstub`)
- **Constraint 1 — Performance:**
  - **Engine & I/O:** RV32IMA + Sv32 MMU interpreter with coroutine-based event-driven scheduling (`coro.c`). Supports `virtio-blk` (external ext4 rootfs default), `virtio-net` (`minislirp` user-mode or TAP/vmnet), `virtio-gpu` (2D DRM/KMS), `virtio-input`, `virtio-snd`. Single hart; no snapshots.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (real RV32 Sv32 MMU Linux v6.7/v6.12 + full BusyBox/ext4 userland).
  - **Supported Hosts:** **Unprivileged Pods** (headless `-H` + `minislirp`), **Linux / macOS** (native C; no Wasm build).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Prebuilt Image Size (`gh release view prebuilt -R sysprog21/semu`):** Compressed Linux kernel `Image.bz2` **2.54 MB** + `rootfs.cpio.bz2` **3.47 MB** (**~6.0 MB** total minimal bootable system; `test-tools.img.bz2` 44.07 MB). Sub-MB native binary.

---

### 30. `wkoszek/emuko` — Rust RV64GC Linux Emulator with ARM64/x86_64 JIT, Zstd Snapshots & HTTP/WS Daemon
- **Metadata:**
  - **Repo URL:** https://github.com/wkoszek/emuko
  - **Local Clone Path:** `repos/a2/wkoszek__emuko`
  - **Stars / Last Commit:** 102★ | `2026-04-07`
  - **License:** `Apache-2.0` (`LICENSE`)
  - **Language:** Rust (only 2 deps: `zstd`, `ureq`)
  - **Embeddability:** CLI + persistent daemon (`emukod`) exposing HTTP REST API (`http://127.0.0.1:7788/v1/api/`) & WebSocket UART (`ws://127.0.0.1:7788/v1/ws/uart`)
- **Constraint 1 — Performance:**
  - **Engine & Slowdown (`README.md` — candidly self-reported!):** RV64IMAFDC + Sv39 MMU with native JIT on ARM64 and x86_64 hosts + interpreter fallback. Currently **~3× slower than QEMU in interpreter mode** and **~29× slower than QEMU in JIT mode** (because basic-block chaining is not yet implemented).
  - **Snapshots:** First-class full-machine zstd snapshot save/restore (`emuko snap`, `src/snapshot.rs`), single-step control (`emuko step N`), pause/continue (`emuko stop`/`con`). Single hart; UART 16550/CLINT/PLIC/SBI 1.0 (no VirtIO-9p/net yet).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv64` Debian netboot kernel + initrd downloaded via `emuko dow`) + bare-metal ELF execution (`emuko run`).
  - **Supported Hosts:** **Unprivileged Pods**, **macOS (ARM64/x64) / Linux (ARM64/x64)** (no browser Wasm target).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Tiny release Rust binary (`lto = "fat"`, `strip = "debuginfo"` -> ~2–4 MB); zstd-compressed machine snapshots.

---

### 31. `d0iasm/rvemu` — Embeddable Rust + Wasm RV64GC System Emulator (`crates.io`)
- **Metadata:**
  - **Repo URL:** https://github.com/d0iasm/rvemu
  - **Local Clone Path:** `repos/a2/d0iasm__rvemu`
  - **Stars / Last Commit:** 967★ | `2023-10-01` (`f55eb5b`, pushed `2024-05-29`)
  - **License:** `MIT` (`LICENSE`, `Cargo.toml`)
  - **Language:** Rust (`wasm-bindgen` / `wasm-pack` target)
  - **Embeddability:** Published Rust crate `rvemu` (`cdylib` + `rlib`), CLI `rvemu-cli`, web package `lib/rvemu-wasm`
- **Constraint 1 — Performance:**
  - **Engine:** Pure Rust RV64GC + Sv39 interpreter (no JIT, single hart, no snapshots); UART, CLINT, PLIC, VirtIO-blk.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv64` xv6-riscv + Linux `bbl.bin` + `busybear.bin` BusyBox). Linux support noted as "ongoing" (basic shell works; lacks full VirtIO-net/9p for modern distros).
  - **Supported Hosts:** **Web browsers** (single-threaded Wasm via `wasm-bindgen`, **no COOP/COEP/SAB required**), **macOS / Linux / Windows / Pods**.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Lightweight Rust crate (~100–300 KB Wasm); 128 MiB default DRAM; 1 thread.

---

### 32. `takahirox/riscv-rust` — Rust + Wasm RV32/RV64 Linux & xv6 System Emulator (`crates.io` + npm)
- **Metadata:**
  - **Repo URL:** https://github.com/takahirox/riscv-rust
  - **Local Clone Path:** `repos/a2/takahirox__riscv-rust`
  - **Stars / Last Commit:** 699★ | `2021-08-22` (`8ee69d7`, pushed `2023-04-06`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** Rust + WebAssembly
  - **Embeddability:** Rust crate `riscv_emu_rust`, npm Wasm package `riscv_emu_rust_wasm`, CLI, browser demo
- **Constraint 1 — Performance:**
  - **Engine:** Pure Rust RV32/RV64 IMAFD/C + Sv32/Sv39 interpreter (no JIT, single hart, no snapshots); OpenSBI + legacy BBL boot, VirtIO-blk, UART, interactive debugger.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv64`/`riscv32` Linux + xv6-riscv; no VirtIO-net/9p).
  - **Supported Hosts:** **Web browsers** (no SAB required), **macOS / Linux / Windows / Pods**.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Small Rust/Wasm library (<500 KB Wasm); configurable RAM; 1 thread.

---

### 33. `bane9/rv64gc-emu` — C++20 RV64GC (Sv39/48/57) Linux Emulator with Native & Emscripten Wasm Builds
- **Metadata:**
  - **Repo URL:** https://github.com/bane9/rv64gc-emu
  - **Local Clone Path:** `repos/a2/bane9__rv64gc-emu`
  - **Stars / Last Commit:** 111★ | `2026-12-21` (`8c6af78`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** C++20 (CMake, `fmt`, optional SDL2 / `NATIVE_CLI` / `USE_EMSCRIPTEN`)
  - **Embeddability:** Tiny native CLI/SDL binary (`rv64gc_emu`) + Emscripten Wasm build (`CMakeLists.txt`: `-s USE_PTHREADS=1 -s PTHREAD_POOL_SIZE=4`)
- **Constraint 1 — Performance:**
  - **Engine:** Full RV64IMAFDCSU interpreter with Sv39/Sv48/Sv57 MMU passing official `riscv-tests`; no JIT, single hart, VirtIO-MMIO block disk, 16550 UART, raw framebuffer (runs Doom + Buildroot Linux).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (`riscv64` OpenSBI + Linux + Buildroot).
  - **Supported Hosts:** **Unprivileged Pods** (`NATIVE_CLI=1`), **macOS / Linux / Windows**, **Web browsers** (Emscripten build uses `USE_PTHREADS=1` → requires **COOP/COEP + `SharedArrayBuffer`**).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view v1.0.0 -R bane9/rv64gc-emu`):** `rv64gc_emu_ubuntu` **0.24 MB**, `rv64gc_emu_macOS` **0.26 MB**! Default guest RAM 64 MiB (`-m` configurable).

---

### 34. `franzflasch/riscv_em` — Readable Plain-C RV32-MMU / RV64-NOMMU Linux Emulator
- **Metadata:**
  - **Repo URL:** https://github.com/franzflasch/riscv_em
  - **Local Clone Path:** `repos/a2/franzflasch__riscv_em`
  - **Stars / Last Commit:** 152★ | `2026-12-24`
  - **License:** `GPL-3.0` (`LICENSE`)
  - **Language:** Plain C (CMake, `pthread` only)
  - **Embeddability:** Clean educational C binary (`riscv_em`, `.deb` CPack support)
- **Constraint 1–3:** Spec-mirroring interpreter (RV32IMA + Sv32 MMU with OpenSBI, or RV64IMA + NOMMU uClinux; PMP; CLINT/PLIC/8250 UART; `/dev/pmem0` RAM disk up to 200 MB). No JIT, single hart, sub-200 KB binary; runs unprivileged on Linux/macOS/Pods (no Wasm target).

---

### 35. `WerWolv/riscv-emulator` — Minimal C++ RV32IMA Linux Emulator with WebAssembly Exports
- **Metadata:**
  - **Repo URL:** https://github.com/WerWolv/riscv-emulator
  - **Local Clone Path:** `repos/a2/WerWolv__riscv-emulator`
  - **Stars / Last Commit:** 62★ | `2026-04-18` (`5848c2f`)
  - **License:** `MIT` (`LICENSE`)
  - **Language:** C++ (CMake)
  - **Embeddability:** Modular `/lib` RV32IMA emulator + `/main` native CLI & WebAssembly bindings (`README.md`)
- **Constraint 1–3:** Minimalist RV32IMA interpreter booting custom Linux kernel + device tree (`/boot`) both natively and in WebAssembly. No JIT/SMP/snapshots; educational bring-up companion (<500 KB binary, minimal RAM).

---

### 36. `kitaharata/rvwasm` — Pure-Go `GOOS=js GOARCH=wasm` Multi-Hart RV64IMAC OpenSBI/Linux Browser Emulator
- **Metadata:**
  - **Repo URL:** https://github.com/kitaharata/rvwasm
  - **Local Clone Path:** `repos/a2/kitaharata__rvwasm`
  - **Stars / Last Commit:** 3★ | `2026-06-15` (`v1.1.0`)
  - **License:** `BSD-2-Clause` (`LICENSE`)
  - **Language:** Go 1.23.2 (`GOOS=js GOARCH=wasm`)
  - **Embeddability:** Static browser bundle (`rvwasm-web.zip`), zero server
- **Constraint 1–3:**
  - **Performance & SMP:** Pure-Go Wasm RV64IMAC + Sv39 + PMP interpreter with **1 to 8 cooperatively scheduled harts** (single browser thread, no SAB needed!), OpenSBI 1.8.1 (`fw_payload`/`fw_jump`/`fw_dynamic`), 16550 UART, CLINT, PLIC, VirtIO. No JIT/snapshots.
  - **Footprint (`gh release view v1.1.0 -R kitaharata/rvwasm`):** Complete web bundle `rvwasm-web.zip` **2.00 MB**.

---

### 37. `Stiven-Gjekaj/hartwood` — Zero-`unsafe` Pure-Rust RV64GC Native & Browser Wasm Linux Emulator (56 MIPS, 130 KB Web)
- **Metadata:**
  - **Repo URL:** https://github.com/Stiven-Gjekaj/hartwood
  - **Local Clone Path:** `repos/a2/Stiven-Gjekaj__hartwood`
  - **Stars / Last Commit:** 0★ | `2026-12-07` (`b22e97d`; `v1.0.0` released `2026-11-14`)
  - **License:** `GPL-3.0` (`LICENSE`)
  - **Language:** Rust (100% safe Rust — **no `unsafe` code** + `wasm-bindgen` web worker)
  - **Embeddability:** Single native CLI (`hartwood run`) + browser Web Worker demo (`crates/wasm`)
- **Constraint 1 — Performance:**
  - **Measured Speed (`README.md`, `CHANGELOG.md`):** Pure safe-Rust RV64GC + Sv39 + PMP + Sstc interpreter (no JIT) running at **~56 MIPS on Linux 6.18.63** and **~94 MIPS on xv6** natively; boots OpenSBI 1.9 + Linux 6.18 + BusyBox to shell in **~3 seconds** at **~50 MIPS** inside a Chromium Web Worker on Apple M5! Passes all 244/244 official `riscv-tests` for RV64GC. Single hart; no snapshots.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 Full OS** (QEMU `virt` peripherals: CLINT, PLIC, 16550 UART, VirtIO-blk, auto-generated DTB). Boots Linux 6.18.63 + BusyBox and xv6-riscv.
  - **Supported Hosts:** **Unprivileged Pods**, **macOS / Linux / Windows** (official static musl/macOS/Windows binaries), **Web browsers** (Web Worker — **no COOP/COEP/SAB required**).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size (`gh release view v1.0.0 -R Stiven-Gjekaj/hartwood`):** Native binaries **0.78 MB** (Windows x64), **0.91 MB** (macOS arm64), **0.95 MB** (macOS x64), **1.09 MB** (Linux arm64 musl), **1.13 MB** (Linux x64 musl); complete browser bundle `hartwood-web-1.0.0.tar.gz` **0.13 MB (130 KB)**!

---

### 38. `riscv-software-src/riscv-isa-sim` (Spike) — Official RISC-V Reference Full-System Simulator
- **Metadata:**
  - **Repo URL:** https://github.com/riscv-software-src/riscv-isa-sim
  - **Local Clone Path:** `repos/a2/riscv-software-src__riscv-isa-sim`
  - **Stars / Last Commit:** 3,315★ | `2026-12-25` (`7d673bd`, pushed `2026-12-26`)
  - **License:** `BSD-3-Clause` (`LICENSE`)
  - **Language:** C++
  - **Embeddability:** Standalone CLI (`spike`) + shared/static C++ libraries (`libriscv`, `libfesvr`)
- **Constraint 1–3:**
  - **Engine & Speed:** Golden reference interpreter supporting the broadest RISC-V ISA set (`RV32/64I/E/M/A/F/D/Q/C/B/V/P`, Hypervisor `H`, Crypto `Zk*`, `RVA23`, multi-hart SMP). Slower than QEMU TCG/RVVM (~10–50 MIPS, no JIT), no built-in VM snapshots.
  - **System & Hosts:** L4 full OS booting OpenSBI + Linux + BusyBox/Buildroot (also `pk` proxy kernel); runs unprivileged on **Linux / macOS / unprivileged Pods** (no official browser Wasm port). Native binary ~5–15 MB.

---

### 39. `86Box/86Box` — Cross-Platform Cycle-Accurate x86 PC Emulator with Dynamic Recompiler
- **Metadata:**
  - **Repo URL:** https://github.com/86Box/86Box
  - **Local Clone Path:** `repos/a2/86Box__86Box`
  - **Stars / Last Commit:** 5,116★ | `2026-12-26` (`d567c04`; `v6.0` released `2026-05-31`)
  - **License:** `GPL-2.0` (`COPYING`)
  - **Language:** C / C++ (Qt GUI)
  - **Embeddability:** Standalone desktop app (not headless Pod or browser Wasm oriented)
- **Constraint 1–3:**
  - **Engine & System:** Cycle-accurate IBM PC emulator (8086 through Pentium II/Celeron/Cyrix/AMD K6) with **dynamic recompiler** (`x86_64`/`arm64` host backends, plus `NDR` interpreter builds). Boots legacy Linux, BSD, OS/2, DOS, Windows 1.0–XP. Single-CPU focus, SLIRP/PCap networking.
  - **Hosts & Footprint (`gh release view v6.0 -R 86Box/86Box`):** Unprivileged **Linux / macOS / Windows** (no Web/Wasm, GUI-centric so poor fit for headless Pods). AppImage **89.63 MB** (x86_64) / **85.25 MB** (arm64), macOS universal **118.36 MB**, Windows 64 **57.26 MB**.

---

### 40. `jeffpar/pcjs` — Pure-JavaScript Browser IBM PC / 8086–80386 Emulator
- **Metadata:**
  - **Repo URL:** https://github.com/jeffpar/pcjs
  - **Local Clone Path:** `repos/a2/jeffpar__pcjs`
  - **Stars / Last Commit:** 1,236★ | `2026-12-24` (`1f5d0c0`, v2.00.0)
  - **License:** `MIT` (`LICENSE.txt`, `package.json` — verified locally; GitHub API showed `NOASSERTION`)
  - **Language:** JavaScript (pure JS, no Wasm)
  - **Embeddability:** Browser JS modules & Node.js (`>=20.19`) CLI
- **Constraint 1–3:** Pure-JS cycle-accurate 8086/80286/80386 emulator with state save/restore; boots MS-DOS, PC DOS, Minix, Windows 1.0–95, early 386 Linux/OS/2 in any browser (**no COOP/COEP/SAB required**). Not suitable for modern Linux (`apk`/`apt`/Python3/Node) due to 386-era ceiling and pure-JS interpreter speed.

---

### 41. `atrosinenko/qemujs` — Historical Emscripten QEMU Port with Proof-of-Concept Wasm JIT
- **Metadata:**
  - **Repo URL:** https://github.com/atrosinenko/qemujs
  - **Local Clone Path:** `repos/a2/atrosinenko__qemujs`
  - **Stars / Last Commit:** 279★ | `2019-05-12` (`abeace6`)
  - **License:** `GPL-2.0` (`COPYING`, `LICENSE`) / `LGPL-2.1` (`COPYING.LIB`)
  - **Language:** C (Emscripten)
  - **Embeddability:** Historical proof-of-concept predecessor to `ktock/qemu-wasm`
- **Constraint 1–3:** Single-threaded Emscripten QEMU supporting 32-bit guests only, with a PoC machine-code-to-Wasm JIT (`README.md`); lacks block device support (initrd-only). Superseded by `ktock/qemu-wasm` and upstream `qemu/qemu` wasm64.

---

### 42. `riscv-software-src/riscv-angel` — Historical JavaScript RV64 Linux Browser Simulator
- **Metadata:**
  - **Repo URL:** https://github.com/riscv-software-src/riscv-angel
  - **Local Clone Path:** `repos/a2/riscv-software-src__riscv-angel`
  - **Stars / Last Commit:** 358★ | `2017-01-25` (`a0cef06`, pushed `2020-08-25`)
  - **License:** `BSD-3-Clause` (`LICENSE`, UC Regents)
  - **Language:** JavaScript
  - **Embeddability:** Static HTML/JS browser page (`run.html`)
- **Constraint 1–3:** Historical pure-JS RV64 interpreter booting legacy ~2014 draft-spec `riscv-linux` + BusyBox in browsers (no SAB required). Unmaintained and incompatible with modern ratified RISC-V kernels.

---

### 43. `kketch/muvirt` — Early-Stage Unprivileged Rust + QEMU-TCG Cross-OS/Wasm VM Wrapper
- **Metadata:**
  - **Repo URL:** https://github.com/kketch/muvirt
  - **Local Clone Path:** `repos/a2/kketch__muvirt`
  - **Stars / Last Commit:** 0★ | `2025-09-21` (`9706ab5`)
  - **License:** `Apache-2.0` (`LICENSE`)
  - **Language:** Rust (Edition 2024) + C (QEMU TCG components)
  - **Embeddability:** Standalone binary / Rust workspace (`crates/`)
- **Constraint 1–3:** Early-stage project aiming to run unmodified `x86_64` and `arm64` Linux guests without KVM/hardware virtualization across Linux, macOS, Windows, and eventually browsers/MCP (`README.md`) by wrapping QEMU TCG components in Rust. Pre-alpha / experimental.

---

## Cross-Track Deduplication & Boundary Notes

1. **Confirmed Track A1 (Linux kernel compiled directly to Wasm — NOT A2):**
   - **`tidemarksh/tidemark`** (22★, dual `MIT OR Apache-2.0`, `2026-12-19`): **Canonical Track A1** per Gate 4 deduplication (keeping `tidemark` + `tidemarksh/kernel` intact as one of the 3 independent real-MMU Linux-to-Wasm engines). Cross-reference note for A2 capability: Tidemark also implements a full-hardware `system` Machines mode (`crates/system/platform/{x86_64-q35,aarch64-virt,riscv64-virt}`, UEFI, up to 64 vCPUs, >4 GiB RAM, VirGL/WebGL2 + Venus/WebGPU, `suspend()`/`restore`, ~7.5 MB PC Wasm bundle, running in browsers with COOP/COEP/SAB and in Node.js via `@tidemarksh/sdk`). Locally verified benchmarks (`repos/a2/_excluded/tidemarksh__tidemark/docs/performance.md`, Debian 13 amd64 2 vCPU 2 GiB RAM, Chromium 155 vs native QEMU 11.1.2 TCG): boot to login **60–61 s** vs **74–75 s** QEMU TCG (37 s KVM), guest agent **56 s** vs **75 s** QEMU TCG, Python JSON **1.90–1.92 s** vs **2.31–2.52 s** QEMU TCG, shell loop 100k **2.33 s** vs **2.31–2.39 s** QEMU TCG, Perl 3M **1.10–1.11 s** vs **1.05 s** QEMU TCG.
   - **`Pogo-Bash/rvwasm`** (6★, pushed `2026-12-24`): README Architecture explicitly documents Joel Severin's `linux-wasm` (no-MMU Linux kernel compiled to Wasm, tasks as Web Workers) + userspace `rv` riscv64→Wasm JIT + native Wasm KDE Plasma. Belongs in **Track A1**, not A2.
   - **`michidk/sidebyside`** (189★, Apache-2.0, `2026-12-18`), **`gregbell/unlab`** (186★, MIT, `2026-12-15`), **`aravind-manoj/BrowserLinux`** (112★, MIT, `2026-12-05`), **`northcutted/wasmcode`** (4★), **`k5njm/kubewasm`** (4★), **`jkroepke/webtux`** (0★): All verified via README/source as built on **`pithings/unkernel`** or direct kernel-to-Wasm -> **Track A1**.
2. **Confirmed Track B1 (Userspace binary translation / syscall emulation — NOT A2):**
   - **`sysprog21/rv32emu`** (606★, MIT) & **`larkmjc/rv8`** (727★, MIT): Both are dual-mode (primarily famous for fast userspace `rv-jit`/`rv32emu` ELF execution, while also having secondary system modes). Already counted canonically in **Track B1** (confirmed during Gate 4 deduplication) — moved `larkmjc__rv8` to `repos/a2/_excluded/` and deferred both to **B1** to preserve strict 1-track deduplication (Track A2 covers `sysprog21/semu` as NCKU's dedicated full-system Linux emulator).
   - **`sylirre/arm64chroot`** (referenced in `sylirre/arm64emu-system/docs/jit.md`), **`ryo-rm/armuser`**, **`backkem/wasmshim`**, **`OthmaneBlial/universe`**, **`xarantolus/ax`**, **`danoon2/Boxedwine`**, **`vgrichina/berrry-wine`**: All userspace syscall/Win32 emulators without guest kernel -> **Track B1**.
3. **Confirmed Track A2 (transferred from A1 & B1, Gate 4 confirmed):**
   - **`capsulerun/vpod`** (85★, Apache-2.0): Boots a real Linux kernel inside an RV64GC WASI 0.2 machine — excluded from Track B1 and **canonically included in Track A2 (#5 above)**.
   - **`deepclause/agentvm`** (80★, MIT): Uses `container2wasm`/TinyEMU RV64 — excluded by A1/B2 and **canonically included in Track A2 (#13 above)**.
   - **`flisk-sh/linux2wasm`** (0★, MIT): Dual-engine browser pod (`v86` + `unkernel`) — excluded from Track A1 during cross-track deduplication and **canonically included in Track A2 (#18b above)**.
   - **`nullpo-head/emcc-gaia-simu`** (11★, `NONE`): Cloned and inspected under `repos/a2/_excluded/` — excluded for missing repository LICENSE file and bespoke University of Tokyo GAIA ISA.
4. **Benchmark Reference Discovered (Useful Across All Tracks):**
   - **`leaningtech/tabbench`** (5★, MIT, `2026-12-04`): Reproducible browser Linux benchmark suite (currently comparing `unkernel` vs `BrowserPod` vs `CheerpX`, with `v86`, `JSLinux`, `waarm64` on roadmap); complements `gbl08ma/waarm64/docs/comparison.md` (which already measured `waarm64` vs `unkernel` vs `copy/v86` head-to-head on Chrome 158!).

---

## Excluded / Out-of-Scope & Cross-Track Candidates Checked

| Candidate | Repo / Source | Stars | Category / Reason for Exclusion from Track A2 | Local Verification / Proof |
|---|---|---:|---|---|
| **WebVM / CheerpX** | `leaningtech/webvm` | 17,564 | **Closed-source proprietary engine** (and B1 architecture: CheerpX is a closed-source 32-bit x86→Wasm JIT + syscall emulator with no guest kernel; only the WebVM UI/Dockerfiles are Apache-2.0; free only for personal/non-commercial exploration). Handed to B2 Closed Appendix. | GitHub API + `waarm64/docs/comparison.md` §1, §6; `leaningtech/tabbench` README |
| **StackBlitz WebContainers** | Commercial / closed | — | **Closed-source proprietary engine** + virtual POSIX Node runtime (Track B2 Closed Appendix). | Public docs + `tabbench` |
| **BrowserPod** | LeaningTech (commercial/closed runtime) | — | **Closed-source AOT-Wasm virtual POSIX runtime** (Track B2). | `leaningtech/tabbench` README |
| **`edubart/webcm`** | `edubart/webcm` | 54 | **No repository LICENSE file** (all rights reserved on `webcm.cpp` / `https-proxy` wrapper glue, though it compiles LGPL-3.0 `cartesi/machine-emulator` to a 32 MiB Wasm Alpine bundle). Cloned & verified under `repos/a2/_excluded/edubart__webcm`; technical metrics documented under `cartesi/machine-emulator` (#12). | Local clone `repos/a2/_excluded/edubart__webcm`: 0 license files, no SPDX header |
| **`kilian-ai/linuxontab`** | `kilian-ai/linuxontab` | 155 | **No repository LICENSE file** for wrapper code (`README.md` only cites upstream `v86` BSD-2-Clause & `xterm.js` MIT); thin v86 + Alpine web UI wrapper (1.24 GB git repo with binary blobs). | Local clone `repos/a2/_excluded/kilian-ai__linuxontab`: `README.md:128-132`, no `LICENSE` |
| **`gtxzsxxk/temu`** | `gtxzsxxk/temu` | 91 | **No repository LICENSE file** (all rights reserved by default; C RV32IMA Sv32 Linux interpreter, ~315 CoreMark). | Local clone `repos/a2/_excluded/gtxzsxxk__temu`: 0 license files |
| **`TonyLianLong/uARM.wasm`** | `TonyLianLong/uARM.wasm` | 35 | **Non-OSI / Non-Commercial license** (`LICENSE.txt`: *"can be used for non-commercial purposes"*); historical 2018 Emscripten ARMv5TE Linux port. | Local clone `repos/a2/_excluded/TonyLianLong__uARM.wasm/LICENSE.txt` |
| **`nullpo-head/emcc-gaia-simu`** | `nullpo-head/emcc-gaia-simu` | 11 | **No repository LICENSE file** (`NONE`) + bespoke student ISA (University of Tokyo GAIA running ported MIT xv6 in Emscripten JS, last commit `2015-06-27`). | Local clone `repos/a2/_excluded/nullpo-head__emcc-gaia-simu` (0 license files) |
| **`larkmjc/rv8`** | `larkmjc/rv8` | 727 | **Cross-Track Deduplication → Track B1** (counted canonically in Track B1 for `rv-sim`/`rv-jit`; also has `rv-sys` soft-MMU system mode). | Local clone `repos/a2/_excluded/larkmjc__rv8` + Track B1 deduplication |
| **`sysprog21/rv32emu`** | `sysprog21/rv32emu` | 606 | **Cross-Track Deduplication → Track B1** (counted canonically in Track B1 for user-mode ELF + JIT; Track A2 counts `sysprog21/semu` #29 as NCKU's dedicated full-system Linux emulator). | GitHub API + Track B1 deduplication |
| **`tidemarksh/tidemark` (`system` Machines mode)** | `tidemarksh/tidemark` | 22 | **Cross-Track Deduplication → Canonical Track A1** (Gate 4 deduplication keeps `tidemark` + `tidemarksh/kernel` intact in A1; dual `MIT OR Apache-2.0`). Full-hardware `system` mode (`x86_64-q35`/`aarch64-virt`/`riscv64-virt`, UEFI, up to 64 vCPUs, VirGL/Venus 3D, ~7.5 MB Wasm bundle, beats native QEMU 11.1.2 TCG on Debian 13 boot 60–61 s vs 74–75 s and Python JSON 1.90–1.92 s vs 2.31–2.52 s) is preserved above as a cross-reference note. | Local clone `repos/a2/_excluded/tidemarksh__tidemark` (`docs/performance.md`, `docs/sdk/README.md`, `Cargo.toml`) + Gate 4 deduplication |
| **`Pogo-Bash/rvwasm`** | `Pogo-Bash/rvwasm` | 6 | **Track A1 (Kernel compiled to Wasm)** — runs Joel Severin's `linux-wasm` kernel compiled to Wasm + userspace `rv` riscv64→Wasm JIT. | Verified via `Pogo-Bash/rvwasm` README Architecture diagram |
| **`pithings/unkernel` & `Aditya1404Sal/wasmkernel`** | `pithings/unkernel`, `Aditya1404Sal/wasmkernel` | — | **Track A1** — real Linux kernel compiled directly to WebAssembly. | Track A1 survey scope |
| **`Aditya1404Sal/wasmdroid`** | `Aditya1404Sal/wasmdroid` | 2,530 | **Track A1** — Android 15–17 running on a real Linux kernel compiled to WebAssembly. | GitHub GraphQL metadata + Track A1 survey |
| **`michidk/sidebyside`** | `michidk/sidebyside` | 189 | **Track A1** — desktop browsers in Linux VMs powered by `pithings/unkernel`. | README: "VM: unkernel, a Linux kernel compiled to WebAssembly" |
| **`gregbell/unlab`** | `gregbell/unlab` | 186 | **Track A1** — browser Linux network lab built on `pithings/unkernel`. | README: "built on pithings/unkernel" |
| **`aravind-manoj/BrowserLinux`** | `aravind-manoj/BrowserLinux` | 112 | **Track A1** — Chrome extension managing ARM64 Linux VMs powered by `pithings/unkernel`. | README: "Powered by unkernel" |
| **`jkroepke/webtux`** | `jkroepke/webtux` | 0 | **Track A1** — Linux compiled to WebAssembly for arm64 container images. | GitHub GraphQL description |
| **`jart/blink` / `robalb/blink`** | `jart/blink` | 7,629 | **Track B1** — userspace x86-64 Linux ELF + syscall emulator (no guest kernel). | Track B1 survey |
| **`libriscv/libriscv`** | `libriscv/libriscv` | 1,145 | **Track B1** — userspace RVA23 RISC-V ELF sandbox without guest kernel. | Track B1 survey |
| **`userland-run/nano` / `KarpelesLab/nixvm` / `backkem/wasmshim` / `ryo-rm/armuser` / `OthmaneBlial/universe` / `xarantolus/ax`** | Various | 0–96 | **Track B1** — userspace binary translation / syscall emulation without guest kernel. | GitHub API descriptions + Track B1 survey |
| **`FEX-Emu/FEX` / `ptitSeb/box64` / `ptitSeb/box86` / `felix86-emu/felix86`** | Various | 723–8,570 | **Track B1 & Linux-only userspace** — host-Linux user-mode x86→ARM64/RV64 translators requiring Linux host kernel (no guest kernel, not cross-OS/Wasm). | GitHub GraphQL + B1 `_excluded/` |
| **`danoon2/Boxedwine` / `vgrichina/berrry-wine` / `jenissimo/bottleship`** | Various | 178–1,129 | **Windows Win32 HLE / Wine userspace emulators** (emulate Win32/Wine syscall layer for Windows apps rather than booting a real OS kernel). | GitHub GraphQL + `fcambus/jsemu` |
| **`wasmerio/wasmer` / `wasmer-js`** | `wasmerio/wasmer` | 21,331 | **Track B2** — WASIX/WASI virtual POSIX runtime (no guest OS kernel or hardware CPU emulation). | Track B2 survey |
| **`unicorn-engine/unicorn`** | `unicorn-engine/unicorn` | 9,700 | **CPU-only library framework** — strips out QEMU's devices, interrupts, BIOS, block/net/serial controllers; cannot boot a full OS out of the box without building a separate machine layer. | Upstream architecture |
| **`caiiiycuk/js-dos` / `dosbox-staging/dosbox-staging` / `joncampbell123/dosbox-x`** | Various | 1,354–3,860 | **Primarily DOS HLE / retro gaming emulators** (`js-dos` has no root `LICENSE` file in v8 repo and focuses on DOS/Win9x game bundles with HLE DOS interrupts; `dosbox-staging` is pure DOS gaming HLE; `dosbox-x` can boot legacy Win9x/DOS but is not a modern Linux/POSIX sandbox). | GitHub API + READMEs |
| **Firecracker / libkrun / Kata Containers / Lima / UTM / Quickemu / Multipass / Apple Virtualization.framework / KVM** | Various | — | **Hardware virtualization hypervisors** — require `/dev/kvm`, Apple `Virtualization.framework`, Hyper-V, or privileged host daemons; violates Track A2 unprivileged pure-software constraint. | Survey unprivileged boundary |
| **JSLinux (`bellard.org/jslinux`) x86_64/i686 browser engine** | bellard.org | — | **Closed-source x86 JS/Wasm binary** — while Fabrice Bellard open-sourced TinyEMU's RISC-V pure-software & Wasm code (MIT, included as #19), his browser x86/x86_64 JSLinux emulator source is NOT publicly released (`dearchap/tinyemu/readme.txt`: open-source TinyEMU x86 target requires KVM). | Verified in local `dearchap__tinyemu/readme.txt` & `a3f__TinyEMU/Makefile` |
| **`ktock/container2wasm` (old URL)** | `ktock/container2wasm` | 8 | **Repository moved / redirect stub** — official repo is `container2wasm/container2wasm` (2,847★, included as #6). | Verified via `gh api repos/ktock/container2wasm` |
| **`leaningtech/tabbench`** | `leaningtech/tabbench` | 5 | **Benchmark harness, not an emulator** — valuable cross-track performance reference (MIT, `2026-12-04`) comparing `unkernel`, `BrowserPod`, and `CheerpX`. | README verified via GitHub API |
| **`yu314-coder/Bootbox`** | `yu314-coder/Bootbox` | 11 | **No repository LICENSE file** (`NONE`) and iPadOS-specific boot manager app rather than cross-OS/Web sandbox. | GitHub GraphQL metadata |
| **`NJU-ProjectN/nemu`** | `NJU-ProjectN/nemu` | 1,138 | **University course skeleton (`ICS PA`)** — teaching lab framework whose CPU/device logic is intentionally incomplete for student assignments (MulanPSL-2.0 / teaching repo). | GitHub GraphQL metadata |
| **`9code1994/OtoriscV` / `bajrangCoder/riscv-emu`** | Various | 0–1 | **No repository LICENSE file** (`NONE`) — excluded for missing OSI license. | GitHub GraphQL metadata |
| **`Warm-Virtual/Warm64`** | `Warm-Virtual/Warm64` | 1 | **No repository LICENSE file** (`NONE`) / empty stub repository. | GitHub GraphQL metadata |
| **`tvlad1234/pico-rv32ima`** | `tvlad1234/pico-rv32ima` | 309 | **Embedded MCU-only fork** of `cnlohr/mini-rv32ima` targeting RP2040 microcontroller hardware specifically. | GitHub GraphQL metadata |
| **`Steve3184/mcrvemu` / `rebane2001/x86CSS` / `gaidardzhiev/vertigo`** | Various | 2–945 | **Novelty / esoteric targets** (Minecraft datapack, CSS-only CPU, NVIDIA CUDA GPU) — not unprivileged cross-OS/Wasm sandboxes. | GitHub GraphQL metadata |
