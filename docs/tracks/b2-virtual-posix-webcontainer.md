# Track B2: Virtual POSIX / WASI-WASIX OS, Open-Source WebContainer Alternatives & Agent Virtual-OS Sandboxes

- **Survey Date:** 2026-12-26
- **Track Scope:** Open-source (OSI-approved), unprivileged (no KVM, no Hypervisor.framework, no root, no Docker daemon, no `CAP_SYS_ADMIN`, no Linux-only kernel namespaces/ptrace), cross-OS / browser / in-process software-layer sandboxes simulating a POSIX / OS / multi-tool shell + VFS environment.
- **Local Clone Root:** `repos/b2/`
- **Canonical Included Count (Track B2 Main):** **24** OSI open-source projects (backed by 27 local Git clones; Wasmer/WASIX, Waffle, and Amla Sandbox each span 2 companion repos counted as 1 canonical system):
  - **B2.1 — WASIX / WASI-POSIX Virtual OS Kernels, Shells & Virtualizers:** 12 projects (11 full POSIX/WASI OS or shell runtimes + 1 WASI P2 component virtualizer `WASI-Virt` explicitly scoped as sub-tier `B2-Virt`)
  - **B2.2 — Open-Source WebContainer Alternatives (Browser Node.js / Virtual-OS Runtimes):** 5 projects
  - **B2.3 — 2025–2026 Agent-Native Virtual-Bash / Virtual-POSIX + VFS Sandboxes:** 7 projects
- **Appendix (NOT counted in B2 total):** 2 Closed/Semi-Closed Benchmark Reference Families (`StackBlitz WebContainers`, `Leaning Technologies CheerpX / WebVM / BrowserPod`), backed by 4 local reference clones.
- **Excluded / Rejected Candidates Audited:** 32 projects documented with source-level proof (including non-OSI source-available engines like `R1ck404/Nodepod` and `Sandpack/nodebox-runtime`, OS-native/Linux-only/root-requiring tools like `tursodatabase/agentfs`, `anthropics/sandbox-runtime`, `Wasm-Thin-Kernel-Interfaces/WALI`, and `Lind-Project/lind-wasm`, host-OS shell libraries like `reubeno/brush`, thin language bindings like `tersePrompts/bashkit4j`, hardware microVMs like `boxlite` and `microsandbox`, L1 interpreters like `pydantic/monty` and `capsulerun/runtime`, and cross-track handoffs like `deepclause/agentvm` → Track A2).

> **Fundamental Architectural Invariant Across All Track B2 Projects:** None of the 24 B2 projects execute unmodified native Linux ELF binaries (`x86_64`/`aarch64` machine code). Executables must either be recompiled to WebAssembly (`wasm32-wasip1`/`wasip2`/`wasip3`/WASIX/Emscripten/custom Wasm POSIX ABI), written in JS/TS/Python for an embedded runtime, or implemented as built-in shell commands inside the host runtime.

---

## 1. Master Comparison Matrix (24 Canonical Included B2 Projects)

| # | Project | Sub-track | Stars | Last Commit (HEAD) | Verified License | Fidelity | Cold / Warm Start | Runnable Executables | Hosts & Browser COOP/COEP | Footprint (Verified Artifact) |
|---|---|---|---:|---|---|---|---|---|---|---|
| 1 | **Wasmer / WASIX** (`wasmerio/wasmer` + `wasmer-sdk`) | B2.1 | 21,331 / 1,281 | 2026-12-04 / 2026-11-07 | **MIT** (`wasmer` core/WASIX); **Modified MIT** (`wasmer-sdk`, badge >1M MAU/`$1M` rev) | **L2** (WASIX POSIX kernel) | 0.14 ms create, 5.6 ms warm cmd, 25 ms e2e Python (`RESULTS-2026-09-01.md`) | WASIX/WASI Wasm (bash, Python, Edge.js, PHP, Postgres, Clang); **no native ELF** | macOS/Linux/Win, unpriv Pod, Browser (**COOP/COEP SAB req** for threads/WASIX) | CLI release 300–316 MB (incl. LLVM); `@wasmer/sdk` 1.88 MB tgz / 5.60 MB unpacked |
| 2 | **Kandelo** (`Automattic/kandelo`) | B2.1 | 44 | 2026-11-10 | **Split GPL-2.0-or-later** (kernel/host/SDK) + **MIT** (`libc/musl-overlay`, `libc/glue`) | **L2+** (Multi-proc Wasm POSIX kernel) | ~26–27 ms/worker (Node bundled, 8 workers in 212 ms); real `fork`/`vfork` | Kandelo-SDK Wasm (bash, GNU coreutils, nginx, PHP, WordPress, MariaDB, CPython, Ruby, SpiderMonkey, Clang, Git, Vim, DOOM); **no native ELF** | Node.js (macOS/Linux/Win), Browser (**COOP/COEP SAB mandatory**) | `bash` 0.80 MB, `coreutils` 1.04 MB, `cpython` 7.51 MB (`binaries-abi-v42` zst) |
| 3 | **Waffle** (`waffle-computer/kernel` + `waffle-computer/os`) | B2.1 | 0 / 0 *(2,370 PRs)* | 2026-12-26 / 2026-12-24 | **MIT** (`kernel/LICENSE`; *no root LICENSE in `os`*); opt-in pkgs carry own SPDX (`git-wasi` GPL-2.0-only) | **L2+** (Multi-proc WASI+POSIX kernel) | Lazy per-service boot (306 KiB gz Vite FS startup); `wafflify` continuation `fork()` | `wasm32-wasip1` (`dash`, Bash Web, CPython 3.15.2 w/ `os.fork()`, Git 2.56.0, Bun, `rg`, `jq`, `bsdtar`, `coreutils`, `btop`, Wayland); **no native ELF** | Browser (**COOP/COEP SAB mandatory**), Node 26, Bun | WASI core **34.5 KB** gz, FS kernel **209.5 KB** gz, runtime+spawn **261.9 KB** gz (`@waffle-os/runtime` 27.0 MB unpacked) |
| 4 | **Eryx** (`eryx-org/eryx`) | B2.1 | 98 | 2026-12-23 | **MIT OR Apache-2.0** | **L2** (WASI P2/P3 multi-runtime) | ~3 ms first / **745 ns** Tier-1 cached; ~18 ms wizer pre-init (`eryx-architecture.md`) | WASI P2/P3 components (`brush` bash, `uutils`, `rg`, `jq`, `curl`, `git`, `gh`, `sqlite3`, `go`), CPython 3.14 (+ `.so` numpy), QuickJS; **no native ELF** | Rust/Python/JS hosts (macOS/Linux/Win), unpriv Pod, MCP/gRPC; JS Wasm preview | Precompile tar 16.4–22.3 MB; `@eryx-org/eryx` 41.4 MB unpacked; `runtime-python.wasm` 31 MB (~10 MB zst), ~50 MB peak RAM |
| 5 | **JSWASI** (`antmicro/jswasi`) | B2.1 | 95 | 2026-12-22 | **Apache-2.0** | **L2** (Browser WASI+ext kernel) | Sub-second browser init + rootfs tar extract | `wasm32-wasi` + `wasi_ext_lib` binaries (`wash` shell, `coreutils`, `wasibox`, `ox`, CPython-wasi); **no native ELF** | Browser (**COOP/COEP SAB req** for `Atomics.notify` worker syscalls) | Minimal TS/esbuild single-file `jswasi.js` + external `jswasi-rootfs` tar |
| 6 | **Wanix** (`tractordev/wanix`) | B2.1 | 871 | 2026-10-26 | **MIT** | **L2** (Plan 9 browser virtual OS) | Sub-second CDN asset load + worker boot | `wasm32-wasip1` (`browser_wasi_shim`), Go/TinyGo `gojs` (`rc.wasm` shell), JS workers, optional `v86` x86 plugin; **no native ELF** (without v86) | Browser (OPFS/Service Worker; SAB only if threaded tasks/v86 used) | `wanix.wasm` 3.43 MB + `wanix.min.js` 0.51 MB + `rc.wasm` 6.70 MB (`v0.4-preview`) |
| 7 | **CoWasm** (`sagemathinc/cowasm`) | B2.1 | 561 | 2026-08-09 | **BSD-3-Clause** | **L2** (POSIX-in-Wasm + dynlink) | Fast worker startup; 3 parallel CPython `sum(10^7)` in 905 ms (`README.md`) | Dynamically linked `-fPIC` Wasm `.so` binaries (`dash`, BSD coreutils, CPython 3.14 + NumPy/SymPy, SQLite, libgit2, Lua); **no native ELF** | Node.js (macOS/Linux), Browser (**COOP/COEP SAB** for sync worker I/O/signals), Electron | Modular npm packages (`@cowasm/kernel`, `dash-wasm`, `python-wasm`); ~6 GB full source build |
| 8 | **Cockle** (`jupyterlite/cockle`) | B2.1 | 25 | 2026-12-17 | **BSD-3-Clause** | **L2-** (Browser Emscripten/WASM shell) | Fast TS worker boot + lazy Emscripten-forge `.wasm` fetch | Built-in TS cmds + Emscripten-forge Wasm (`coreutils`, `awk`, `sed`, `grep`, `rg`, `jq`, `findutils`, `git2cpp`, `vim`, `nano`, `lua`); **no native ELF** | Browser (works **with OR without COOP/COEP**: Coincident SAB or Comlink+SW) | `jupyterlite-cockle-1.10.1.tgz` 281 KB (1.26 MB unpacked) + on-demand Emscripten packages |
| 9 | **wasi-sh** (`alganet/wasi-sh`) | B2.1 | 7 | 2026-09-04 | **Split ISC** (JS host/shim) + **GPL-2.0** (BusyBox `busybox.wasm`, `build/COPYING`) | **L2-** (Fork-free BusyBox WASI shell) | Near-instant `run()`; 0 ms guest `writeSync` on OPFS cache (`README.md`) | BusyBox `ash` + compiled-in applets (`grep`/`sed`/`awk`/`find`/`sort`...) + host JS builtins; **no native ELF** | Node.js 20+, Browser (**NO COOP/COEP** for `run()`; **SAB req** for interactive `spawn()`) | `wasi-sh` npm 823 KB unpacked (includes `busybox.wasm` + zero deps!) |
| 10 | **wasmsh** (`mayflower/wasmsh`) | B2.1 | 23 | 2026-09-22 | **Apache-2.0** | **L2-** (Rust-to-Wasm Bash + Pyodide) | ~300 ms cold / **~6 ms** snapshot restore; ~1.5 ms warm bash, ~3 ms Python (`performance-testing.md`) | Clean-room Rust Bash VM + 88 builtins + Python 3.13 (Pyodide/micropip); **no native ELF** | Browser Worker, Node.js, K8s scalable V8-worker pool (**no COOP/COEP** for basic mode) | `wasmsh-standalone` 3.42 MB tar.gz; `wasmsh-pyodide` 8.09 MB tar.gz (59.2 MB npm unpacked); ~80 MB RSS/session |
| 11 | **wsh** (`dzfrias/wsh`) | B2.1 | 6 | 2024-03-31 | **MIT** | **L2-** (Alpha Wasm shell + engine) | Sub-millisecond embedded interpreter startup | Wasm/WASI modules executed via built-in spec-compliant Rust `wsh-engine`; **no native ELF** | macOS/Linux/Win native CLI (unprivileged Rust binary) | Compact Rust binary (`wsh-engine` + `wasi` crates; no binary release) |
| 12 | **WASI-Virt** (`bytecodealliance/WASI-Virt`) | B2.1 *(B2-Virt)* | 237 | 2026-12-18 | **Apache-2.0** | **B2-Virt** (WASI P2 virtualizer, no shell) | Zero runtime boot overhead (compile-time component composition) | Any WASI Preview 2 component (encapsulates FS/env/clocks/random/sockets/HTTP); **no shell/process model** | Any WASI P2 host (Wasmtime, JCO/browser, wasmCloud, unpriv Pod) | `virtual_adapter-wasip2.wasm` **221.1 KB** (`lib/`) |
| 13 | **Vivari** (`maitrungduc1410/vivari`) | B2.2 | 134 | 2026-12-20 | **MIT** | **L2** (Browser Node/Bun/Python OS) | Parallel Fetcher+FS worker boot; 512 MiB OPFS dep-cache skips `npm install` | **Real Node v26.14 `lib/`**, real `npm`/`yarn`/`pnpm`, Bun, CPython (Pyodide), Next.js 16 RSC, Vite/Nuxt/SvelteKit, SQLite/PGlite, `sh`+coreutils; **no native ELF** | Browser (**COOP/COEP SAB mandatory**, Kernel/FS/Fetcher/Process Workers + SW) | `@vivari/core` v1.14.2: **9.21 MB** unpacked (29 files); zlib VFS cuts `node_modules` RAM ~70% |
| 14 | **Dyspel WebContainer** (`Dyspel/webcontainer`) | B2.2 | 21 | 2026-12-24 | **MIT** | **L2** (Drop-in `@webcontainer/api` Rust/WASM) | Sub-second Rust/WASM kernel boot; binary `@webcontainer/snapshot` mount/export | JS/TS Node compat (92.4% Node 24 APIs, 97.9% of 2k npm pkgs load), 47/48 framework matrix cells green (Vite 8/Next/SvelteKit/Astro/Nuxt), `jsh`/`sh`, `git`; **no native ELF** | Browser (sandboxed `<iframe sandbox="allow-scripts">` by default; **COOP/COEP optional**, req only for real worker threads/`WC_REAL_FORK=1`), Node.js ≥20.16, server-resident mode | **~200 KB gzipped** Rust/WASM kernel; `@dyspel/webcontainer` **6.75 MB** unpacked |
| 15 | **almostnode** (`macaly/almostnode`) | B2.2 | 1,191 | 2026-02-14 | **MIT** | **L2-** (Browser Node.js + VFS) | Sub-100 ms JS container init; SW dev server | JS/TS (via `esbuild-wasm`), pure-JS npm packages & CLI bins (`vitest`, `eslint`, `tsc`), Vite/Next.js; **no native ELF / `.node`** | Browser (**NO COOP/COEP req**; Service Worker + cross-origin iframe for untrusted code) | ~250 KB gzipped core (`README.md`); 16.0 MB npm unpacked |
| 16 | **Lifo** (`lifo-sh/lifo`) | B2.2 | 574 | 2026-12-18 | **MIT** (`packages/core/package.json`; *no root LICENSE file*) | **L2-** (TS browser/Node mini-OS) | **0.58 ms** Node / **0.66 ms** browser warm / **27 ms** browser cold (`bench/RESULTS.md`) | JS/TS Node compat (Vite/Express/Expo/npm), 60+ Unix builtins, Wasm pkgs (`python`/Pyodide, `ffmpeg`, `git`, `vi`); **no native ELF** | Browser (**NO COOP/COEP req**; `WorkerSandbox` on box origin for isolation), Node.js, standalone binary | **305 KB** gz core (423 KB tgz / 1.85 MB unpacked); 58.6 MB `bun --compile` bin; 10.6 MB browser heap / 65.7 MB Node RSS |
| 17 | **OpenWebContainer** (`thecodacus/OpenWebContainer`) | B2.2 | 196 | 2025-08-20 | **MIT** (root) / **ISC** (`packages/core/package.json`) | **L2-** (Early QuickJS+ZenFS container) | Sub-second Web Worker + QuickJS Wasm init | JS/ESM via `quickjs-emscripten` + 12 basic shell commands (`ls/cd/cat/cp/...`); **no pipes/npm yet, no native ELF** | Browser Web Worker (**NO COOP/COEP req**) | `@zenfs/core` + `quickjs-emscripten` (~1–2 MB Wasm+JS; unreleased on npm) |
| 18 | **just-bash** (`vercel-labs/just-bash`) | B2.3 | 4,557 | 2026-12-24 | **Apache-2.0** (`packages/just-bash/LICENSE`) | **L2-** (TS Virtual Bash + VFS) | Sub-ms in-process TS parse+exec | 70+ TS builtins (`awk`/`sed`/`jq`/`yq`/`rg`/`xan`/`tar`); Node-only opt-in QuickJS `js-exec`, CPython-WASM `python3`, `sql.js` `sqlite3`; **no native ELF** | Node.js ≥20.19, Edge, Browser core (**NO COOP/COEP req**; Node-only for Py/JS/SQLite) | `just-bash` v3.6.5 npm: **22.3 MB** unpacked (986 files, includes vendored Wasm/workers) |
| 19 | **Bashkit** (`everruns/bashkit`) *(incl. `bashkit4j` JVM binding)* | B2.3 | 470 | 2026-12-25 | **MIT** | **L2-** (Rust+WASM Virtual Bash + VFS) | **34.4 µs** startup (`hotpath`), **0.66 ms** avg (**14.3× faster than GNU Bash** on 96 cases) | 150+ Rust builtins (`awk`/`jq`/`rg`/`git`/`curl`), optional Monty / CPython-3.14-WASM / ZapCode TS / Turso SQLite; **no native ELF** | Rust, Python (PyO3), JS/TS (NAPI-RS), Browser/Edge (WASM), C API, Java (`bashkit4j` JNA), unpriv Pod | C API release **9.75–10.88 MB**; `@everruns/bashkit` npm 240.5 MB unpacked (multi-arch NAPI+WASM) |
| 20 | **gbash** (`ewhauser/gbash`) | B2.3 | 61 | 2026-10-23 | **Apache-2.0** | **L2-** (Go Virtual Bash + VFS) | Sub-ms in-process Go exec | 90+ Go coreutils + contrib (`awk`/`jq`/`yq`/`sqlite3`/`html-to-markdown`/`python`/`nodejs`); **no native ELF** | Go library, CLI, JSON-RPC server (macOS/Linux/Win), unpriv Pod, Browser WASM | Release `gbash` **5.9–6.6 MB** tar.gz; `gbash-extras` **11.0–19.0 MB** (`v0.0.41`) |
| 21 | **agent-sandbox** (`Parassharmaa/agent-sandbox`) | B2.3 | 37 | 2026-12-07 | **MIT** | **L2-** (Wasmtime AOT shell + Boa JS) | **<13 ms** cold AOT WASM / **~55 µs** cached (`README.md`) | Single WASI `toolbox` binary: `sh`/`bash` interpreter + 80+ Rust Unix tools (`grep`/`sed`/`awk`/`jq`/`git`/`tar`/`zip`/`curl`) + Boa JS (`node`); **no native ELF** | Rust crate, Node.js N-API (macOS/Linux/Win), unpriv Pod | `@parassharmaa/agent-sandbox` 229 MB unpacked (multi-platform NAPI + AOT Wasmtime) |
| 22 | **rust-bash** (`shantanugoel/rust-bash`) | B2.3 | 36 | 2026-04-05 | **MIT** | **L2-** (Rust+WASM Virtual Bash + VFS) | Sub-ms native Rust/NAPI; low-ms browser WASM | 80 Rust commands (`brush-parser` + `jaq` + `awk`/`sed`/`grep`/`curl`) + custom `VirtualCommand` trait; **no native ELF** | Rust crate, CLI + MCP server, Node.js native addon, Browser WASM (`wasm-bindgen`) | `rust-bash` v0.7.0 npm: **43.3 MB** unpacked (native addons + `rust_bash_bg.wasm`) |
| 23 | **sbsh** (`mrtc0/sbsh`) | B2.3 | 4 | 2026-12-23 | **MIT** | **L2-** (Go Virtual Bash + wazero CPython) | Sub-ms Go builtins; wazero Wasm init for Python | Go `mvdan/sh` fork + ~30 Go builtins (`goawk`/`gojq`/`grep`/`sed`/`diff`/`patch`/`curl`) + embedded CPython 3.14.6 Wasm (`wazero`); **no native ELF** | Go 1.25+ library & standalone CLI (macOS/Linux/Win), unpriv Pod (zero CGO) | Embedded `pywasm/dist/python.wasm` = **7.88 MB** (7,878 KB) |
| 24 | **Amla Sandbox** (`amlalabs/amla-sandbox` + `amla-sandbox-core`) | B2.3 | 348 / 1 | 2026-05-15 | **MIT** (Python host) + **AGPL-3.0-or-later OR BUSL-1.1** (`amla-sandbox-core/Cargo.toml`) | **L2-** (Capability-gated Wasmtime shell+JS) | Sub-10 ms Wasmtime instantiation (with `amla-precompile`) | Rust virtual shell (`amla-sandbox-shell` + `jaq`), QuickJS JS (`amla-sandbox-js`), block-store VFS, capability-gated host tools; **no native ELF** | Python ≥3.11 (`wasmtime>=29`), macOS/Linux/Win, unpriv Pod | `amla_sandbox.wasm` release asset = **14.59 MB** (`v0.2.8`) |

---

## 2. Sub-track B2.1: WASIX / WASI-POSIX Virtual OS Kernels, Shells & Virtualizers

### 2.1.1 Wasmer / WASIX (`wasmerio/wasmer` + `wasmerio/wasmer-sdk`)

- **Metadata:**
  - **Repos:** `https://github.com/wasmerio/wasmer` (21,331★, HEAD `5684dea` `2026-12-04`, v7.6.0) + companion `https://github.com/wasmerio/wasmer-sdk` (1,281★, HEAD `ddbd6cd` `2026-11-07`, `wasmer-sdk-js-v0.19.1`; replaces legacy `wasmerio/wasmer-js`, which redirects here).
  - **Local Clones:** `repos/b2/wasmerio__wasmer`, `repos/b2/wasmerio__wasmer-sdk`.
  - **License:** **`wasmerio/wasmer`** (including `lib/wasix`, `lib/virtual-fs`, `lib/virtual-net`, `lib/journal`) is **MIT**. **`wasmerio/wasmer-sdk`** uses a **Modified MIT License** (`wasmerio__wasmer-sdk/LICENSE`): adds a commercial badgeware clause requiring prominent display of `"Wasmer"` on the UI if used in commercial products/services with >1M MAU or >`$1M` monthly revenue.
  - **Language & Embeddability:** Rust core; embeds as Rust crates (`wasmer`, `wasmer-wasix`), standalone `wasmer` CLI, and multi-language SDKs (`@wasmer/sdk` npm for Browser & Node.js, Python native SDK, Swift macOS preview, Rust SDK).
- **Constraint 1 — Performance:**
  - **Measured Latency** (`wasmerio__wasmer-sdk/benchmarks/sandboxes/RESULTS-2026-09-01.md`, Apple M5 Max, 30 sequential samples, warm local `.wasmer` cache):
    - New sandbox creation: **0.140 ms p50 / 0.161 ms p95** (1,471× faster than local Docker CLI 206 ms, 3,694× faster than E2B 517 ms).
    - Warm per-command floor: **5.569 ms p50 / 5.910 ms p95**.
    - End-to-end new sandbox + CPython 3.13.5 no-op: **25.049 ms p50 / 25.449 ms p95**.
    - Warm application startup inside sandbox: Python **24.9 ms**, Node/Edge.js **36.9 ms**, PHP 8.3 **39.0 ms**, Postgres-ready (PGlite/WASIX) **36.3 ms**.
  - **Execution Speed & JIT/AoT:** Native runtime supports Cranelift, LLVM, and Singlepass compilers (near-native AoT/JIT Wasm speed); browser SDK runs on host browser V8/SpiderMonkey/JSC Wasm JIT.
  - **Fork / Snapshot / Restore:** Full WASIX `proc_fork` / `proc_exec` (`lib/wasix/src/syscalls/wasix/proc_fork.rs`) plus journaling snapshot/restore engine (`lib/journal/src/lib.rs`, `WritableJournal` trait capturing Wasm memory, FDs, threads, sockets for checkpoint/restore).
  - **VFS I/O & Concurrency:** Rust `virtual-fs` (`mem_fs`, `tmp_fs`, `overlay_fs`, `cow_file`, `webc_volume_fs`, `host_fs`, `limiter`); full multi-threaded worker pool (`sys-thread` natively, Web Workers in browser; Node worker memory-retirement fix in `#583`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2** (Virtual POSIX/WASIX OS kernel — the most mature WASI POSIX superset).
  - **Runnable Executables:** WASI Preview 1 and **WASIX** WebAssembly binaries (`wasm32-wasix`, packaged as `.webc` in Wasmer registry). **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** `lib/wasix/src/syscalls/wasix/` implements `proc_fork`, `proc_exec`/`proc_exec2..4`, `proc_join`, `proc_signal`, `futex_wait`/`wake`, `epoll_create`/`ctl`/`wait`, `fd_pipe`, `fd_dup2`, `chdir`/`getcwd`, `dlopen`/`dlsym`, virtual networking (`port_bridge`, `port_dhcp_acquire`, `port_route_*`, TCP/UDP sockets, WISP/Epoxy-TLS in browser).
  - **Real Workloads (`wasmer-sh/README.md` & `wasmer-sdk/README.md`):** Bash (`wasmer/bash`), Python 3.13, Node.js-compat (`Edge.js` / Express / Next.js), PHP web server (via Service Worker), PostgreSQL 18 / PGlite + `psql`, Clang/C, FFmpeg, `pnpm` (over WISP), Pi coding agent.
  - **Supported Hosts:** macOS (arm64/x64), Linux (amd64/aarch64/riscv64), Windows (amd64), unprivileged Kubernetes Pods (zero privileges required), Web browsers (**COOP/COEP + `SharedArrayBuffer` required** for WASIX threads/sync syscalls).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** Full `wasmer` v7.6.0 CLI tarballs (bundling LLVM+Cranelift+Singlepass): `wasmer-darwin-arm64.tar.gz` **300.75 MB**, `wasmer-linux-amd64.tar.gz` **315.81 MB**, `wasmer-linux-riscv64.tar.gz` **94.04 MB**, `wasmer-windows.exe` **125.21 MB** (`gh release view v7.6.0`). Browser/JS SDK `@wasmer/sdk` v0.19.1: **1.88 MB** `.tgz` / **5.60 MB** unpacked (`npm view`).
  - **Toolchain/Rootfs & Memory:** Packages streamed/cached on demand as `.webc` archives; per-sandbox overhead is a lightweight Wasm linear memory + Tokio task/worker; browser WASIX spawns dedicated Web Workers per guest thread/process.

---

### 2.1.2 Kandelo (`Automattic/kandelo`)

- **Metadata:**
  - **Repo:** `https://github.com/Automattic/kandelo` (44★, HEAD `f861211` `2026-11-10`, pushed `2026-12-26`).
  - **Local Clone:** `repos/b2/Automattic__kandelo`.
  - **License:** **Split License** (`Automattic__kandelo/LICENSE`, `COPYING`, `COPYING.runtime`): **GPL-2.0-or-later** for the platform (`crates/`, `host/`, `sdk/`, `scripts/`, `examples/`) and **MIT** for user-program runtime glue (`libc/musl-overlay/`, `libc/glue/`), explicitly modeled on Linux + musl so proprietary programs compiled for Kandelo are not GPL-encumbered.
  - **Language & Embeddability:** Rust (`no_std` Wasm kernel in `crates/kernel`) + TypeScript host runtime (`host/src/`) + custom Clang/musl cross-compilation SDK (`crates/kandelo-cc`, `crates/fork-instrument`); embeddable in Web browsers and Node.js.
- **Constraint 1 — Performance:**
  - **Architecture & Syscall Model (`docs/architecture.md`):** Single centralized Wasm kernel instance in a dedicated worker thread (`CentralizedKernelWorker`) serving per-process sub-workers via `SharedArrayBuffer` + `Atomics.waitAsync` (running kernel on main thread degrades syscall throughput 3–4×).
  - **Worker Spawn & Fork (`docs/measurements/`):**
    - Cached bundled Node worker startup: **212.3 ms median for 8 workers** (~26.5 ms/worker) vs 649.2 ms via `tsx` (`docs/measurements/`).
    - True `fork()` via binary-rewriting stack-unwind/replay (`crates/fork-instrument`, ABI 43) copying `WebAssembly.Memory`; zero-copy **`vfork()`** (mode 1, `2026-08-10-vfork-readiness.md`) aliases parent `Shared WebAssembly.Memory` without copying bytes; non-forking **`posix_spawn()`** (`SYS_SPAWN 500`) avoids fork rewind completely.
  - **Execution Speed:** Native Wasm JIT (V8/SpiderMonkey/JSC) with wasm32 & wasm64 support (`host_proc_read_bytes` takes 64-bit guest addresses).
  - **VFS I/O:** In-kernel VFS for `/` (zstd-compressed boot image + lazy deferred fetches) and tmpfs scratch mounts; host-delegated handle-only `*at` I/O for mounted Node directories or browser OPFS with persistent journal compaction.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2+** — the deepest open-source POSIX conformance layer built natively for Wasm processes.
  - **Runnable Executables:** Upstream C/C++/Rust software cross-compiled to Wasm via Kandelo's SDK + `musl-overlay` + `fork-instrument`. **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness (`docs/posix-status.md`, `docs/posix-test-report.md`):** Open POSIX Test Suite (LTP): **161 PASS / 0 FAIL** / 13 XFAIL (Wasm-opaque `sigaltstack`, `munmap` page unmapping, `pwd.h`) / 4 SKIP. Implements `fork()`, `vfork()`, `posix_spawn()`, `execve()`/`execveat()` (with `#!` scripts), `clone(CLONE_VM|CLONE_THREAD)` pthreads, `waitpid`/`waitid`, `pipe`/`pipe2`/named FIFOs (16 MiB quota), PTYs + termios, signals + `signalfd`, `epoll`, `eventfd`/`timerfd`, `memfd`, POSIX advisory & OFD file locks (`F_SETLK`/`F_OFD_SETLK`), SysV IPC (`shm`/`sem`/`msg`), `AF_UNIX`/`AF_INET` sockets, `mmap`/`MAP_SHARED`, and Wayland/Cage graphics (23/24 cases passing).
  - **Real Workloads (`README.md`):** Bash 5.2, dash, GNU coreutils 9.6, Nginx, PHP, WordPress, MariaDB, SQLite, CPython 3.13, Ruby, Perl, SpiderMonkey-based Node.js, Clang/LLVM C/C++ compiler inside guest, Git, Vim, nano, Freeciv, DOOM, Quake, LÖVE.
  - **Supported Hosts:** Browser (Chromium, Firefox, WebKit; **mandatory COOP/COEP + `SharedArrayBuffer` + `Atomics.waitAsync`**; ships an isolation Service Worker fallback for static hosts) and Node.js (macOS/Linux/Windows, unprivileged Pod).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Release Package Sizes (`gh release view binaries-abi-v42`, zstd-compressed Wasm32):** `bash-5.2.37` **0.80 MB**, `coreutils-9.6` **1.04 MB**, `cpython-3.13.3` **7.51 MB**, `curl-8.11.1` **1.08 MB**, `bc` **0.06 MB**, `bzip2` **0.05 MB**.
  - **Memory & Threading (`docs/measurements/2026-07-28-process-memory-retirement-rss.md`, `2026-09-24-webkit-machine-switch-thread-census.txt`):** 1 settled machine uses ~19 engine threads in WebKit (2 `WebCore: Worker` — 1 kernel + 1 process — plus JS engine/GC/Wasm worklist threads); each live process/pthread requires its own Worker thread + `WebAssembly.Memory` (4 MiB coalesced GC pressure allocation bounds retired-backing RSS; 256-child sequential-spawn regression test caps late growth at ≤2 MiB/child / ≤64 MiB total).

---

### 2.1.2b Waffle (`waffle-computer/kernel` + companion `waffle-computer/os`)

- **Metadata:**
  - **Repos:** `https://github.com/waffle-computer/kernel` (0★, 2,370 PRs, HEAD `b99dcb5` `2026-12-26`, `@waffle-os/runtime` v0.0.212) + companion `https://github.com/waffle-computer/os` (0★, 210 PRs, HEAD `0a4ef3f` `2026-12-24`).
  - **Local Clones:** `repos/b2/waffle-computer__kernel`, `repos/b2/waffle-computer__os`.
  - **License:** **MIT** (`waffle-computer__kernel/LICENSE`, Copyright 2026 Shaul Lavochkin); **hygiene caveat:** companion `waffle-computer/os` currently has **no root `LICENSE` file**. Published optional guest program packages carry their own SPDX licenses (`@waffle-os/base` MIT permissive bundle; opt-in `@waffle-os/git-wasi` `GPL-2.0-only`, `@waffle-os/diffutils` `MIT AND GPL-3.0-or-later`, `@waffle-os/python` `MIT AND PSF-2.0`).
  - **Language & Embeddability:** TypeScript + Rust (`crates/wafflify`, `packages/waffle-relay`); embeddable via `@waffle-os/runtime` npm package (with `@waffle-os/runtime/vite` plugin, `@waffle-os/runtime/workspaces`, `@waffle-os/runtime/preview`, `@waffle-os/relay`) in Web browsers, Node 26, and Bun.
- **Constraint 1 — Performance (`README.md`, `docs/benchmarks/README.md`, `docs/status.md`):**
  - **Lazy Service Boot:** `createRuntime()` starts only the VFS kernel worker immediately; process supervisor, loopback network, and display service load lazily on first use. Minimal Vite filesystem app transfers only **313,137 B (306 KiB) gzipped** in Chromium.
  - **Syscall Transport & Fork:** Fixed **68 KiB `SharedArrayBuffer` filesystem lane** (4 KiB control + 64 KiB payload) per guest with `Atomics.wait` — fixed size avoids Safari's large up-front SAB reservation issues. Guest binaries execute directly on host V8/SpiderMonkey/JSC Wasm JIT (zero CPU emulation, no Asyncify/JSPI needed). `crates/wafflify` instruments signal checkpoints (including across Wasm SIMD) for clean `SIGINT`/`SIGKILL` preemption and continuation-based **`fork()`** for prepared single-threaded WASI commands.
  - **Workspace Snapshots & Persistence:** Memory or OPFS persistent volumes via I/O worker pool with Web Locks exclusive lease (`onBusy: "error"|"wait"`), plus portable `WAFDA001` workspace export/import archives without loading the full runtime.
- **Constraint 2 — Simulatable System (`README.md`, `docs/status.md`):**
  - **Fidelity Tier:** **L2+** — Direct MIT-licensed multi-process WASI + POSIX browser/Node OS kernel peer to `Automattic/kandelo`.
  - **Runnable Executables:** `wasm32-wasip1` programs compiled with Waffle's `wasi-libc` 0.4.34 / WASI SDK 35.0, C/C++20, Rust, and static Wayland client SDK (plus prepared `wafflify` receipt). **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Real PIDs, jobs, sessions, Linux signals 1–31 & 34–64, timers, `waitpid`/`waitid`, `fork()` (prepared private/supervised pthread commands), WASI pthreads, 64 KiB shared-memory pipe rings, pathname & Linux abstract `AF_UNIX` stream sockets with `SCM_RIGHTS` FD passing & `SO_PEERCRED`, kernel PTYs (`/dev/ptmx`, `/dev/pts/N`, `termios`, `SIGWINCH`), hard links, symlinks, FIFOs, `flock`/`fcntl` advisory & OFD byte-range locks, `memfd_create` with seals, `shm_open`, bounded writable `MAP_SHARED`, virtual IPv4/IPv6 TCP/UDP/DNS loopback + optional `@waffle-os/relay` TCP/UDP egress, and WebGL2/WebGPU/Wayland display presentation.
  - **Real Workloads (`README.md`, `os/README.md`):** Unmodified `dash`, Bash Web, **CPython 3.15.2 with `os.fork()`**, **unmodified Git 2.56.0** (`git-wasi`), **Bun in the browser**, `uutils` coreutils + `findutils` + `grep` + `ripgrep` + `sed` + `awk` + `jq 1.8.2` + `bsdtar` + `btop`, `yaml-cpp`, Wayland clients (`weston-simple-shm`), Sprockt IDE.
  - **Supported Hosts:** Web browsers (Chromium, Firefox, WebKit; **mandatory COOP/COEP + `SharedArrayBuffer`**; Vite plugin injects COOP/COEP/CORP automatically), Node 26 (with optional Linux host directory mounts), and Bun.
- **Constraint 3 — Footprint & Resource Consumption (`docs/benchmarks/README.md`, `npm view @waffle-os/runtime`, `gh release view @waffle-os/relay@0.0.212`):**
  - **Verified Gzipped Component Sizes (2026-12-14/22, Bun 1.4.4):** WASI core **34.5 KB**, VFS guest adapter **24.7 KB**, OPFS I/O worker **7.8 KB**, Filesystem kernel **209.5 KB**, Process implementation **157.6 KB**, Runtime entry through first spawn **261.9 KB**, Loopback network **51.7 KB**, Display SW **12.5–50.3 KB**, `wafflify-*.wasm` (lazy on first fork) **428.3 KB**; `@waffle-os/runtime` v0.0.212 npm unpacked **27.04 MB** (2,130 files); optional native `@waffle-os/relay` musl binaries **3.03–3.26 MB**.
  - **Threads & Stack Depth:** Dedicated VFS kernel worker + lazy process-table/network/display workers + 1 worker per active guest process; measured guest recursion depth before stack overflow: 8,000–16,500 (Bun), 9,070 (Chromium 159), 16,000–91,000 (Firefox 159), 10,000–11,000 (WebKit 27.2).

---

### 2.1.3 Eryx (`eryx-org/eryx`)

- **Metadata:**
  - **Repo:** `https://github.com/eryx-org/eryx` (98★, HEAD `2853aba` `2026-12-23`, v0.17.1; used in production at Grafana).
  - **Local Clone:** `repos/b2/eryx-org__eryx`.
  - **License:** **Dual MIT OR Apache-2.0** (`LICENSE-MIT`, `LICENSE-APACHE`).
  - **Language & Embeddability:** Rust (`wasmtime` Component Model + WASI Preview 2/Preview 3); embeddable via Rust crate (`eryx`), Python (`pyeryx`), Node.js/JS (`@eryx-org/eryx`), standalone MCP server, or gRPC server (`crates/eryx-server`).
- **Constraint 1 — Performance (`docs/eryx-architecture.md`):**
  - **Cold / Warm Start:**
    - Embedded runtime (no extensions): **~3 ms** first creation → **~745 ns** subsequent (Tier-1 `InstancePreCache` hit — ~2,800× speedup).
    - Raw `.wasm` without cache: **~500 ms** Wasmtime compile; Tier-2 disk `.cwasm` cache: **~10–50 ms**.
    - With `wasmtime-wizer` pre-initialization (`preinit`): **~450 ms** one-time template → **~18 ms** per sandbox (~25× speedup).
    - Late-linked native Python extensions (e.g., 19 NumPy `.so` files): **~1,700 ms** first link/compile → **~1 µs** Tier-1 hit / **10–50 ms** Tier-2 disk hit.
  - **Execution & Callback Speed:** Native-compiled Cranelift Wasm speed; host callbacks **~10–50 µs**, async suspend/resume **~100–200 µs**.
  - **Snapshot / Restore:** Built-in session `snapshot-state()` / `restore-state()` (Python pickle + VFS/disk state via `eryx-vfs` and `eryx-diskfs`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2** (Multi-runtime WASI P2/P3 sandbox combining POSIX shell + real CLI Wasm components + CPython + QuickJS).
  - **Runnable Executables:** WASI Preview 2/3 command components (embedded `uutils` coreutils + signed OCI builds from `ghcr.io/eryx-org/commands`: `ripgrep`, `jq`, `curl`, `git`, `gh`, `sqlite3`, `go`), CPython 3.14 (including WASI `.so` native extensions like NumPy/pydantic-core via built-in `libdl` late-linking), QuickJS (`quickjs-ng`), `rolldown` bundler. **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** `brush` bash-compatible shell (`crates/eryx-guest-shell`, `wasm32-wasip3` / `wasip2`) with streaming pipelines, nested `sh`/`bash`, shebangs, built-in `grep`, commands spawning sub-commands (`git` spawning `git`, `go` spawning compiler), per-command mounts/env/network policy. No raw Linux `fork()` or raw host sockets (networking & secrets are strictly host-mediated).
  - **Real Workloads:** Bash pipelines, full CPython 3.14 + NumPy/pure-Python wheels, QuickJS (`fetch`, `node:fs`), `git`, `gh`, `rg`, `jq`, `sqlite3`, `curl`, Go compilation.
  - **Supported Hosts:** macOS (arm64/x64), Linux (amd64/arm64), Windows (x64), unprivileged Kubernetes Pods; JS/WASM package (`js/eryx`) targets browser/Node via `wasm32-wasip2`.
- **Constraint 3 — Footprint & Resource Consumption (`docs/eryx-architecture.md`, `gh release view eryx-precompile-v0.17.1`):**
  - **Binary / Bundle Sizes:** `eryx-precompile` release archives **16.40–17.97 MB** (macOS/Linux `.tar.xz`), **22.25 MB** (Windows `.zip`); `@eryx-org/eryx` npm **41.38 MB** unpacked; `runtime-python.wasm` **31 MB** uncompressed (~10 MB zst base libs, `libpython3.14.so` 28 MB / 7.1 MB zst), `python-stdlib.tar.gz` **2.94 MB** (50 MB unpacked); late-linked `runtime+numpy.wasm` **~57 MB**.
  - **Memory & Limits:** Base Python sandbox peak **~50 MB** RAM (~150 MB with NumPy; +12 MB with `preinit`); default `ResourceLimits`: 256 MB max memory, 30 s exec timeout, Wasmtime fuel metering, 1,000 max callbacks.

---

### 2.1.4 JSWASI (`antmicro/jswasi`)

- **Metadata:**
  - **Repo:** `https://github.com/antmicro/jswasi` (95★, HEAD `646643f` `2026-12-22`).
  - **Local Clone:** `repos/b2/antmicro__jswasi`.
  - **License:** **Apache-2.0** (`LICENSE`).
  - **Language & Embeddability:** TypeScript (`src/`, zero npm runtime bloat; `make embed MINIFY=1` bundles into single `dist/jswasi.js` via `esbuild`; `make standalone` adds `hterm` browser terminal).
- **Constraint 1 — Performance:**
  - **Execution Model (`src/process-manager.ts`, `src/syscalls.ts`):** Each WASI process runs in its own Web Worker; synchronous syscalls block the guest Worker and signal the main-thread/kernel `ProcessManager` via `SharedArrayBuffer` + `Atomics.store`/`Atomics.notify`.
  - **Startup & VFS I/O:** Sub-second kernel init + rootfs tar extraction (`third_party/js-untar.js`, `third_party/vfs.js`, IndexedDB via `idb-keyval.js`); no published microbenchmark suite in repo; Wasm guest execution runs at browser Wasm JIT speed.
  - **Concurrency:** Limited by browser Web Worker count (1 Worker per active process in `ProcessManager`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2** (Browser WASI + POSIX-extended microkernel).
  - **Runnable Executables:** `wasm32-wasi` binaries plus programs compiled against Antmicro's `wasi_ext_lib` extensions; supports `#!` script dispatch alongside `\0asm` magic detection (`src/process-manager.ts`). **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Process spawn/wait/exit/foreground-background tracking, FD table with `FDFLAG_CLOEXEC`, `cwd`/`chdir`, env vars, signals, character devices (`src/devices.ts`), virtual filesystem + File System Access API (`fsa-filesystem`) + synthetic `/proc` (`proc-filesystem`). No full `fork()` or raw TCP sockets.
  - **Real Workloads (`README.md`):** Default `jswasi-rootfs` runs `wash` shell, `coreutils` (`ls`, `cat`, etc.), `wasibox`, `ox` terminal text editor, CPython (`antmicro/python-wasi`), terminal games.
  - **Supported Hosts:** Web browsers only (**requires COOP/COEP + `SharedArrayBuffer`** for `Atomics` syscall synchronization; optional Service Worker in `src/service-worker.ts`).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Engine Size:** Tiny pure-TypeScript kernel (`src/` is ~14 TS files; `syscalls.ts` 42.5 KB, `process-manager.ts` 17 KB); minified `dist/jswasi.js` is tens of KB; rootfs archive size depends on bundled Wasm apps (typically several MB for coreutils + Python).
  - **Memory & Threads:** 1 Web Worker per active guest process + shared VFS memory in host JS heap / IndexedDB.

---

### 2.1.5 Wanix (`tractordev/wanix`)

- **Metadata:**
  - **Repo:** `https://github.com/tractordev/wanix` (871★, HEAD `dd17950` `2026-10-26`, `v0.4-preview`).
  - **Local Clone:** `repos/b2/tractordev__wanix`.
  - **License:** **MIT** (`LICENSE`).
  - **Language & Embeddability:** Go 1.26 (compiled to Wasm) + TypeScript Web Components (`<wanix-namespace>`, `<wanix-bind>`, `<wanix-task>`, `<wanix-term>`); embeddable via `wanix` npm package (`0.4.0-beta`) or static CDN (`wanix.min.js` + `wanix.wasm`).
- **Constraint 1 — Performance:**
  - **Boot & Execution:** Client-side static asset load (`wanix.wasm` + `wanix.min.js`), sub-second namespace boot; WASI tasks run via `@bjorn3/browser_wasi_shim` in Web Workers at browser Wasm JIT speed; Go/TinyGo tasks run via `gojs`. No formal benchmark suite in repo.
  - **VFS I/O & Namespaces:** Plan 9-style per-task composable `io/fs` namespace (`fs/memfs`, `fs/cowfs`, `fs/httpfs`, `fs/p9kit` 9P protocol, `fs/fusekit`, `fs/r2fs`, `#web/opfs` browser OPFS). Each `<wanix-task>` gets its own isolated namespace and can export/import namespaces over 9P.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2** (Plan 9-inspired virtual OS & composable namespace runtime in the browser).
  - **Runnable Executables:** `wasm32-wasip1` binaries (`wasi` driver), Go/TinyGo Wasm (`gojs` driver, e.g., `rc.wasm` Plan 9 shell), JS workers (`js` driver). *Optional* `v86` task driver (`#vm/v86` — Track A2 hardware emulator) can be mounted as a guest task if native x86 Linux is needed; core Wanix itself **cannot run unmodified native Linux ELF binaries**.
  - **POSIX Completeness:** Plan 9 "everything is a file" control files (`#task/1/ctl`, `#task/1/term`, `#web/opfs`, pipes in `fs/pipe`, signals in `fs/signal`, `fs/cowfs` copy-on-write). Does not aim for strict Linux `fork()`/`epoll` ABI parity.
  - **Real Workloads:** Interactive `rc` shell, WASI CLI binaries, OPFS-backed persistent editors, browser VS Code workbench (`workbench.zip`), local-first apps, agent sandboxes.
  - **Supported Hosts:** Web browsers (pure static CDN hosting; **no COOP/COEP required** for core namespace/WASI/OPFS tasks; SAB needed only if guest tasks use Wasm threads).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.4-preview`, `npm view wanix`):**
  - **Engine & Asset Sizes:** `wanix.wasm` **3.43 MB** (3,598 KB), `wanix.min.js` **0.51 MB** (532 KB), `wanix.js` **0.76 MB**, `rc.wasm` shell **6.70 MB**; optional extras: `v86.tgz` 1.60 MB, `wanix-linux.tgz` 9.28 MB, `workbench.zip` 22.57 MB. `wanix@0.4.0-beta` npm unpacked: **28.19 MB**.
  - **Threads & Memory:** 1 core Wanix worker + 1 Web Worker per running task; OPFS/ramfs memory proportional to workspace data.

---

### 2.1.6 CoWasm (`sagemathinc/cowasm`)

- **Metadata:**
  - **Repo:** `https://github.com/sagemathinc/cowasm` (561★, HEAD `cd51273` `2026-08-09`).
  - **Local Clone:** `repos/b2/sagemathinc__cowasm`.
  - **License:** **BSD-3-Clause** (`LICENSE`; deliberately avoids GPL in core runtime).
  - **Language & Embeddability:** Zig (cross-compiler + POSIX runtime) + C/C++ + TypeScript; embeddable as npm packages (`@cowasm/kernel`, `dash-wasm`, `python-wasm`) in Node.js, Web browsers, and Electron.
- **Constraint 1 — Performance (`README.md`):**
  - **Execution Speed & Parallelism:** CPython 3.14 `sum(range(10**7))` executes in **~0.89 s** in `python-wasm` on Node.js; **3 parallel async workers** execute the same loop concurrently in **905 ms wall-clock** (true linear multi-core scaling via worker threads).
  - **Dynamic Linking (`core/dylink`):** Uses LLVM `-fPIC` Wasm dynamic libraries (`.so` shared modules) to share libc/OpenSSL/math libraries across executables without duplicating code per binary.
  - **VFS I/O:** Reuses mature Node `memfs` in browser and native FS / `posix-node` C addon in Node.js.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2** (POSIX-in-Wasm multi-binary runtime with real `dash` shell + dynamic linking).
  - **Runnable Executables:** C/C++/Fortran/Zig programs compiled to CoWasm's dynamically linked WASI/POSIX ABI (`core/dash`, `core/coreutils`, `core/sqlite`, `core/libgit2`, `core/lua`, `core/luatex`, `core/less`, `core/tar`, `core/openssl`, `python/cpython` 3.14 + NumPy/SymPy/PARI/GP). **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Custom `@cowasm/kernel` + `wasi-js` + `posix-node` (native C addon for missing Node POSIX calls) + `posix-browser`; supports real `libedit` terminal editing, signals (Ctrl-C interrupt in Python/dash), pipes, `memfs`, >80% of CPython test suite passing. Limited multi-user/full-`fork()` POSIX semantics ("WASM not being a multiuser POSIX system").
  - **Real Workloads:** Interactive `dash` shell, BSD coreutils, scientific/symbolic Python 3.14 (NumPy, SymPy, Cython, PARI/GP), SQLite, Lua, `libgit2`.
  - **Supported Hosts:** macOS & Linux (Node.js x86_64/arm64, unprivileged Pod), Web browsers (**COOP/COEP + `SharedArrayBuffer`** required for synchronous worker stdin/signals), Electron. Note: building from source on Windows requires WSL2/Docker (`README.md`).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** Modular per-package npm distribution (`@cowasm/kernel`, `dash-wasm`, `python-wasm`, dynamically shared `.so` Wasm modules); full monorepo source build requires ~6 GB disk space (`README.md`). Each async instance runs in 1 worker thread with its own Wasm linear memory.

---

### 2.1.7 Cockle (`jupyterlite/cockle`)

- **Metadata:**
  - **Repo:** `https://github.com/jupyterlite/cockle` (25★, HEAD `df87537` `2026-12-17`, v1.10.1; powers JupyterLite terminal).
  - **Local Clone:** `repos/b2/jupyterlite__cockle`.
  - **License:** **BSD-3-Clause** (`LICENSE`).
  - **Language & Embeddability:** TypeScript + Emscripten-compiled Wasm binaries; embeddable via `@jupyterlite/cockle` npm package in browsers (standalone or JupyterLite).
- **Constraint 1 — Performance:**
  - **Execution Model (`src/`, `README.md`):** Shell parser, globbing, expansion, pipes, and built-ins execute in TypeScript inside a Web Worker; external CLI commands load cached Emscripten `.js`+`.wasm` modules (`command_module_cache.ts`) running at browser Wasm JIT speed.
  - **Synchronous Stdin Transport:** Dual-mode worker transport — **Coincident** worker (uses `SharedArrayBuffer` when COOP/COEP headers exist) OR **Comlink** worker (falls back to Service Worker for synchronous stdin when COOP/COEP headers are absent!).
  - **VFS I/O:** Emscripten `FS` / `PROXYFS` / `drive_fs.ts` backed by browser storage / JupyterLite DriveFS.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2-** (In-browser bash-like shell + real Emscripten/Wasm CLI binary suite).
  - **Runnable Executables:** Built-in TS commands, JS commands, main-thread external commands, and **Emscripten-forge** Wasm packages (`awk`, `coreutils`, `findutils`, `git2cpp`, `grep`, `jq`, `less`, `lua`, `nano`, `ripgrep`, `sed`, `tree`, `vim`, `luac`). Requires matching Emscripten ABI version (`emscripten 6.0.8` for cockle ≥1.9.0). **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Bash-like command parsing, pipes, redirects, aliases, env vars, globs, POSIX signals (`posix_signal.ts`), `termios` (`external_termios.ts`), line discipline, pager. No real `fork()`, pthreads across commands, or raw sockets.
  - **Real Workloads:** Interactive terminal shell, `coreutils`, `git` (`git2cpp`), `vim`/`nano`, `rg`/`grep`/`awk`/`sed`/`jq`, `lua`, plus `mamba`/micromamba JS integration.
  - **Supported Hosts:** Web browsers (**works both WITH COOP/COEP via Coincident SAB AND WITHOUT COOP/COEP via Comlink + Service Worker**).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v1.10.1`, `npm view`):**
  - **Bundle Size:** `jupyterlite-cockle-1.10.1.tgz` = **281 KB** (**1.26 MB** unpacked); Emscripten-forge Wasm command packages are fetched/deployed modularly (tens of KB to a few MB per tool).
  - **Threads & Memory:** 1 Web Worker (plus optional Service Worker); browser JS heap + Emscripten linear memory per active command.

---

### 2.1.8 wasi-sh (`alganet/wasi-sh`)

- **Metadata:**
  - **Repo:** `https://github.com/alganet/wasi-sh` (7★, HEAD `a1c6c3e` `2026-09-04`, v0.11.0).
  - **Local Clone:** `repos/b2/alganet__wasi-sh`.
  - **License:** **Split License** — **ISC** (`LICENSE`, `package.json`) for the JS host runtime/shim/worker, and **GPL-2.0** (`build/COPYING`) for the bundled BusyBox source/binary compiled into `dist/busybox.wasm`.
  - **Language & Embeddability:** Zero-dependency ESM JavaScript (`src/*.mjs`) + patched BusyBox C compiled to `wasm32-wasi`; embeddable via `npm install wasi-sh` in any modern browser or Node.js ≥20 (`wasi-sh/node`).
- **Constraint 1 — Performance (`README.md`, `ARCHITECTURE.md`):**
  - **Execution Model:** Real BusyBox `ash` + applets compiled to a single `wasm32-wasi` binary (`dist/busybox.wasm`) using Wasm exception-handling `setjmp`/`longjmp` and a fork-free patch (`build/ash-forkfree.patch`) plus a minimal **27-import** WASI Preview 1 shim + 9 `env.__host_*` hooks (`__host_pipe`, `__host_dup`, `__host_dup2`, `__host_winsize`, `__host_interrupt`, host builtins).
  - **VFS I/O Benchmarks (`README.md`):**
    - `memoryFs` (default): copy-on-write over caller `Uint8Array`, unique inodes (`dev:ino`), **0 ms** guest `writeSync` (vs 355 ms–1,686 ms naive sync).
    - Chromium OPFS cache (2,000 files / 15 MB): hydrate **~500 ms**, guest `writeSync` **0 ms**, background write-back **~13 ms**, heap ~6× project size.
    - IndexedDB vs direct OPFS (`WebAccess`) for 2,041 files / 6.9 MB: IndexedDB **194 ms** seed / **183 ms** read vs OPFS WebAccess **34,799 ms** / **3,121 ms**.
  - **Concurrency & Fork:** Deliberately **fork-free** — subshells and pipelines run sequentially/cooperatively inside one Wasm instance via `__host_pipe`/`__host_dup2` without spawning OS processes or extra Workers.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2-** (Real POSIX BusyBox `ash` + applets compiled to WASI, single-process fork-free).
  - **Runnable Executables:** Compiled-in BusyBox `ash` + coreutils applets (`grep`, `sed`, `awk`, `find`, `sort`, `head`, `tail`, `seq`, `tr`, `cut`, `wc`, `tar`, `wget`...) + pluggable JS host builtins (`__host_builtin_run`). **Cannot execute external Wasm or native Linux ELF binaries.**
  - **POSIX Completeness:** Real BusyBox `ash` POSIX shell semantics (pipes, command substitution `$(...)`, redirections, `read -t`, `SIGWINCH` resize, cooperative `^C` interrupt, `/dev/hostreq` HTTP/request port). No symlinks (`path_readlink` → `EINVAL`), no true `fork()`, no raw sockets.
  - **Real Workloads:** Hermetic POSIX shell scripts, text/data pipelines (`awk`/`sed`/`grep`/`find`), interactive browser terminals, host-bridged HTTP request handlers (`/dev/hostreq`).
  - **Supported Hosts:** Browser (**NO COOP/COEP headers needed** for `run()`! Only interactive `spawn()` requires `SharedArrayBuffer` ring buffer for blocking `Atomics.wait` stdin), Node.js ≥20 (inline or `worker_threads`), unprivileged Pods.
- **Constraint 3 — Footprint & Resource Consumption (`npm view wasi-sh`):**
  - **Bundle Size:** Entire `wasi-sh` v0.11.0 npm package (including `dist/busybox.wasm`, zero dependencies!) is only **822.9 KB** unpacked (42 files) — one of the smallest real-BusyBox WASI shells in existence.
  - **Threads & Memory:** 1 plain Web Worker (browser) or inline (Node); single Wasm linear memory instance.

---

### 2.1.9 wasmsh (`mayflower/wasmsh`)

- **Metadata:**
  - **Repo:** `https://github.com/mayflower/wasmsh` (23★, HEAD `beb3eff` `2026-09-22`, v0.9.0).
  - **Local Clone:** `repos/b2/mayflower__wasmsh`.
  - **License:** **Apache-2.0** (`LICENSE`; root workspace `package.json` notes MIT for npm wrapper; core explicitly clean-room non-GPL).
  - **Language & Embeddability:** Clean-room Rust shell compiler/VM (`wasmsh-lex`/`parse`/`hir`/`ir`/`vm`/`fs`/`builtins`) compiled to `wasm32-unknown-unknown` (standalone browser) or `wasm32-unknown-emscripten` (Pyodide); embeddable via `wasmsh-runtime` crate, `@mayflowergmbh/wasmsh-pyodide`, `@mayflowergmbh/langchain-wasmsh`, Python `langchain-wasmsh`, and Helm chart (`deploy/helm/wasmsh`) for K8s pools.
- **Constraint 1 — Performance (`README.md`, `docs/guides/performance-testing.md`):**
  - **Startup & Snapshot Restore (Apple Silicon local runner compose benchmark):**
    - Cold session create (worker spawn bound): **~300 ms**.
    - **Snapshot restore** (once template worker is warm): **~6 ms**.
    - Warm bash command through dispatcher: **~1.5 ms**; warm `python3 -c` round-trip: **~3 ms**.
  - **Concurrency & Density:** Horizontal K8s scalable runner pool with per-session V8 heap envelopes (`MAX_OLD_GENERATION_MB=48`, `YOUNG=8`, `STACK=1`, `CODE_RANGE=8`); sized at **~500–800 concurrent warm sessions** on a 64 GB / 40-core node, **~100 session creates/s** burst throughput (`README.md`). Load bench harness defaults to `n=2000, c=100` (200,000 restores).
  - **Resource Caps:** Deterministic bytecode step budgets terminate runaway loops / fork-bombs.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2-** (Clean-room Rust-to-Wasm Bash VM + VFS + optional Pyodide Python 3.13).
  - **Runnable Executables:** 88 built-in Rust utilities (`grep`, `sed`, `awk`, `jq`, `tar`, `curl`, etc.) + Python 3.13 with `pip`/`micropip` pure-Python packages sharing the VFS. **Cannot run arbitrary external Wasm or native Linux ELF binaries.**
  - **POSIX Completeness (`SUPPORTED.md`):** Rich Bash syntax (pipelines + `|&`, `&&`/`||`, `if`/`while`/`until`/`for ((;;))`/`case` w/ `;&`/`;;&`/`select`, `(( ))`, `[[ ]]`, subshells, functions, heredocs `<<`/`<<-`/`<<<`, process substitution `<(cmd)`/`>(cmd)`, brace expansion, extglob). Missing `coproc` and full job-control stop/continue signals. Network `curl`/`wget` gated by host hostname allowlist.
  - **Real Workloads:** LLM Deep Agent coding/data workflows (Bash + 88 tools + Python 3.13 + micropip + VFS).
  - **Supported Hosts:** Browser Web Worker (offline), Node.js (macOS/Linux/Win), unprivileged Kubernetes Pods (Helm scalable pool; no Docker/KVM/root).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.9.0`, `npm view`, `docs/guides/performance-testing.md`):**
  - **Artifacts:** `wasmsh-standalone-v0.9.0.tar.gz` **3.42 MB**; `wasmsh-pyodide-v0.9.0.tar.gz` **8.09 MB** (`@mayflowergmbh/wasmsh-pyodide` npm **59.24 MB** unpacked).
  - **Idle RSS & Threads:** **~80 MB RSS** per active Pyodide+bash session in steady state (1 isolated V8 worker per session in scalable runner).

---

### 2.1.10 wsh (`dzfrias/wsh`)

- **Metadata:**
  - **Repo:** `https://github.com/dzfrias/wsh` (6★, HEAD `8bfeab3` `2024-03-31` — inactive since early 2024).
  - **Local Clone:** `repos/b2/dzfrias__wsh`.
  - **License:** **MIT** (`LICENSE`).
  - **Language & Embeddability:** Rust (`crates/wsh-engine` custom Wasm interpreter, `crates/wasi`, `crates/wsh-lang`, `crates/wsh-parser`, `crates/wsh-cmp`); standalone native CLI binary.
- **Constraint 1 — Performance:**
  - Embedded custom Rust Wasm interpreter (`wsh-engine`) passing the official WebAssembly core specification testsuite (`README.md`), with Criterion benches in `crates/wsh-engine/benches/benchmark.rs` and `crates/wsh-parser/benches/benchmark.rs`. Interpreter-based (slower than Cranelift/LLVM JIT on compute-heavy Wasm, sub-ms startup).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2-** (Early/experimental Wasm-first interactive shell with in-memory suspended disk side effects).
  - **Runnable Executables:** WebAssembly/WASI modules plus loading exported Wasm functions interactively into the shell. **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Explicitly alpha (`README.md`: *"Some POSIX-style shell functionality does not exist yet"*); basic WASI + in-memory FS suspension; no `fork()`, sockets, or full POSIX coreutils suite.
  - **Supported Hosts:** macOS, Linux, Windows (native Rust CLI, unprivileged).
- **Constraint 3 — Footprint & Resource Consumption:**
  - Compact single Rust binary (no prebuilt GitHub release assets); low idle RSS (single-process Rust interpreter).

---

### 2.1.11 WASI-Virt (`bytecodealliance/WASI-Virt`) — *Sub-Tier B2-Virt (Component Virtualizer)*

- **Metadata:**
  - **Repo:** `https://github.com/bytecodealliance/WASI-Virt` (237★, HEAD `ee89fc8` `2026-12-18`, v0.2.0).
  - **Local Clone:** `repos/b2/bytecodealliance__wasi-virt`.
  - **License:** **Apache-2.0** (`LICENSE`).
  - **Language & Embeddability:** Rust CLI & library (`wasi-virt` crate) composing a Wasm virtual adapter (`virtual-adapter/`) into any WASI Preview 2 component via `wac-graph` / `wasm-tools compose`.
- **Constraint 1 — Performance:**
  - **Zero extra runtime boot penalty:** Virtualization is baked into the Wasm component graph at build/composition time (`walrus` + `wasm-opt`), executing directly inside the host Wasm runtime (Wasmtime/JCO/V8) at full Wasm JIT/AoT speed with zero cross-process IPC.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **B2-Virt** (WASI Preview 2 OS-interface virtualizer, **not** a standalone shell/process OS — included because Track B2 explicitly covers `wasi-virt` as a foundational WASI virtualization layer).
  - **Capabilities (`README.md`, `src/`):** Allow/deny or virtualize all WASI P2 subsystems: **Filesystem** (embedded read-only VFS or remapped/pass-through host preopens, writable pass-through added in `#176`), **Env**, **Config**, **Clocks**, **Random**, **HTTP**, **Sockets**, **Stdio**, **Exit**.
  - **Runnable Executables:** Any WASI Preview 2 component; **no shell, no `fork()`/`exec()`, no native ELF**.
  - **Supported Hosts:** Completely host-agnostic (runs on any WASI P2 / Component Model host: Wasmtime, browsers via `jco`, wasmCloud, unprivileged Pods).
- **Constraint 3 — Footprint & Resource Consumption (`lib/`):**
  - **Adapter Size (local repo artifacts):** `lib/virtual_adapter-wasip2.wasm` = **221.1 KB** (249.9 KB debug), `lib/package-wasip2.wasm` = **113.1 KB**, `lib/wasi_snapshot_preview1.reactor.wasm` = **54.0 KB**. Zero extra threads; memory overhead is purely embedded virtual files.

---

## 3. Sub-track B2.2: Open-Source WebContainer Alternatives (Browser Node.js / Virtual-OS Runtimes)

### 3.1.0a Vivari (`maitrungduc1410/vivari`)

- **Metadata:**
  - **Repo:** `https://github.com/maitrungduc1410/vivari` (134★, HEAD `5c3fd77` `2026-12-20`, v1.14.2).
  - **Local Clone:** `repos/b2/maitrungduc1410__vivari`.
  - **License:** **MIT** (`LICENSE`, `package.json`, `@vivari/core`).
  - **Language & Embeddability:** TypeScript/JavaScript + Rust (`packages/vfs`, `packages/codec`, `packages/crypto` compiled to Wasm via `wasm-pack`); embeddable via `@vivari/core` (framework-agnostic SDK) and `@vivari/react` npm packages, plus full browser Studio IDE.
- **Constraint 1 — Performance (`ARCHITECTURE.md`, `README.md`):**
  - **Architecture & Syscall Latency:** Multi-worker browser OS topology (Kernel Worker, Rust/Wasm File System Worker, Fetcher Worker, optional OPFS WAL Mirror Worker, and 1 Process Worker per PID). Synchronous Node APIs (`fs.readFileSync`, `require()`, `execSync`) block the guest Web Worker via `Atomics.wait()` over a per-process **1 MiB `SharedArrayBuffer` syscall window** (`DATA_BYTES = 1 << 20`, 512 KiB chunked fd I/O; large payloads/HTTP responses transfer via zero-copy `ArrayBuffer` or chunked frames).
  - **Parallel Package Fetching & Dependency Cache:** `OP_FETCH_ASYNC` runs up to 10 concurrent deduplicated downloads in the Fetcher Worker; **512 MiB LRU OPFS dependency cache (`dep-cache.js`)** snapshots entire `node_modules` trees keyed by lockfile/package.json (plus optional prebuilt CDN snapshots) to skip `npm install` on subsequent opens.
  - **VFS Compression & Snapshots:** Rust `vivari-vfs` stores cold files ≥4 KiB **zlib-compressed** (`FileBody::Zip`) with a 48 MiB hot-read cache — cutting FS worker linear-memory footprint by **~70%** for large `node_modules`. Built-in `Vivari.snapshot()` / `Vivari.restore()` packs gzipped VFS tree archives; write-behind OPFS mirroring supports an append-only `journal.wal` mirror lane.
  - **Ctrl-C Signal Latency:** CPython/Pyodide interrupt mirrored into `control[5]` (`Py_EmscriptenSignalBuffer`) with **~5 ms** measured interrupt latency (`ARCHITECTURE.md` §7.1.1).
- **Constraint 2 — Simulatable System (`README.md`, `ARCHITECTURE.md`):**
  - **Fidelity Tier:** **L2** — Highest-fidelity open-source MIT browser WebContainer alternative: runs **Node v26.14.0's actual vendored `lib/*.js`** (`fs`, `stream`, `http`, `net`, `crypto`, `zlib`, `worker_threads`, etc.) over thin `internalBinding` adapters rather than hand-written shims.
  - **Runnable Executables:** Real **Node.js**, **Bun** compatibility (`Bun` global, `bun:sqlite`, zero-config `.ts`/`.tsx` via Sucrase), real unmodified **`npm@10.9.2`**, **`yarn`**, **`pnpm`**, **`corepack`**, real **CPython** (via Pyodide + offline scientific stack NumPy/pandas/SciPy/scikit-learn/FastAPI/Flask/Django), **`sqlite3`**, **PGlite (PostgreSQL in Wasm)**, Wasm SWC/esbuild/rolldown/tsgo/ruff, interactive `sh` + coreutils (`echo`/`cat`/`ls`/`grep`/`head`/`tail`/`wc`/`cp`/`mv`), and local-only `isomorphic-git`. **Cannot run unmodified native Linux ELF binaries or native `.node` C++ addons** (Turbopack unsupported; `node-gyp` is stubbed so Wasm fallbacks load).
  - **POSIX & Tooling Completeness:** PID table, process subtrees, pipes, redirections (`2>&1`), `$(...)`, signals (`SIGINT`/`SIGWINCH`), advisory `OP_FILE_LOCK` (SQLite 5-level locks), TTY/readline, `fs.watch`, virtual port HTTP previews via Service Worker (including wildcard per-port origin via Cloudflare Worker), plus an in-guest **Chrome DevTools Protocol (CDP) step debugger** (breakpoints, call stack, block-scope eval via `acorn` instrumentation + separate debug SAB).
  - **Real Workloads:** **Next.js 16 App Router with React Server Components (`next dev`)**, Vite (React 19, Vue, Svelte 5, Preact, Solid, Qwik, Lit with HMR), Nuxt 4, SvelteKit, Astro, React Router, Angular, Tailwind, webpack, Vitest, Express, NestJS, Python web & data-science stacks, SQLite, Postgres.
  - **Supported Hosts:** Modern Web browsers **only** — **mandatory COOP/COEP headers (`SharedArrayBuffer` + `Atomics.wait`)**; `Vivari.boot()` rejects early with `ERR_NOT_ISOLATED` if headers are absent. Not API drop-in compatible with `@webcontainer/api` (deliberately WebContainer-shaped `FileSystemTree` on `mount()`, own SDK API).
- **Constraint 3 — Footprint & Resource Consumption (`npm view @vivari/core`, `ARCHITECTURE.md`):**
  - **Package & Artifact Sizes:** `@vivari/core` v1.14.2 npm unpacked = **9.21 MB** (29 files); local repo artifacts include `sqlite3.wasm` **844.5 KB** and vendored `npm-pack.bin` (~2,400 files unpacked into VFS at boot and persisted in OPFS).
  - **Memory & Threads:** 3–4 baseline Web Workers (Kernel, FS, Fetcher, optional OPFS Mirror) + 1 Process Worker per running PID (+ 1 MiB SAB per client); zlib VFS reduces `node_modules` linear memory by ~70%; built-in per-PID memory attribution (`proc-mem` + `esbuildWasmBytes()`).

---

### 3.1.0b Dyspel WebContainer (`Dyspel/webcontainer`)

- **Metadata:**
  - **Repo:** `https://github.com/Dyspel/webcontainer` (21★, HEAD `8274369` `2026-12-24`, `v0.1.0-rc.10` / npm `@dyspel/webcontainer@0.1.0-rc.5`).
  - **Local Clone:** `repos/b2/Dyspel__webcontainer`.
  - **License:** **MIT** (`LICENSE`, `README.md`, `npm view @dyspel/webcontainer`).
  - **Language & Embeddability:** Rust (`crates/{kernel,vfs,process,shell,network,package,node-compat}` compiled to `wasm32-unknown-unknown` via `wasm-bindgen`) + TypeScript; **drop-in `@webcontainer/api` compatible** (`npm install @dyspel/webcontainer`), running in **both Web browsers AND Node.js ≥20.16** (including a **server-resident mode** running the kernel on Node driven from a browser tab).
- **Constraint 1 — Performance (`README.md`, `docs/CAPABILITY-MATRIX.md`):**
  - **Boot & Kernel Overhead:** Ultra-compact Rust/WASM kernel (**~200 KB gzipped**, built with `opt-level = "z"`, `lto = true`, `panic = "abort"`).
  - **Binary Snapshots & Persistence:** Supports genuine upstream **msgpack `{d,f,c}` binary `@webcontainer/snapshot`** format in and out (`mount(binary)`, `export({format:'binary'|'zip'|'json'})`), plus IndexedDB and OPFS persistence.
  - **Security Isolation by Default:** `WebContainer.boot()` runs the container inside an **`<iframe sandbox="allow-scripts">` with an opaque origin + CSP (`connectSrc`)** so installed npm packages and `postinstall` scripts cannot read host cookies, storage, DOM, or `fetch()` as the host origin (`isolation: 'same-realm'` is opt-in only).
- **Constraint 2 — Simulatable System (`README.md`, `docs/CAPABILITY-MATRIX.md` P35 2026-12-14/18):**
  - **Fidelity Tier:** **L2** — Most complete open-source MIT **drop-in `@webcontainer/api`** implementation.
  - **Runnable Executables:** JS/TS Node.js modules, npm packages (`npm install`/`ci`/`run`/`npx`/`pnpm`/`yarn` against public registry), napi-rs `wasm32-wasi` fallbacks (e.g., Vite 8 `rolldown`), `jsh`/`sh` shell + coreutils (`cat`/`ls`/`cp`/`mv`/`rm`/`mkdir`/`touch`/`head`/`tail`/`grep`/`echo`/`pwd`/`which`/`env`), and `git` (`isomorphic-git`). **Cannot run unmodified native Linux ELF binaries or native `.node` addons.**
  - **Verified Compatibility Metrics (`docs/CAPABILITY-MATRIX.md`):**
    - **Framework matrix:** **47 of 48 cells green** across **Vite, Next.js (Pages + App Router + API routes + HMR), Remix, SvelteKit, Astro, Nuxt, Qwik, and Vite 8 (rolldown)** (dev boot+serve, build, isolated serve, HMR, HMR under isolation, build served).
    - **Node 24 API census:** **1,112 of 1,204 (92.4%)** Node 24 built-in members present as of 2026-12-18 (only 92 missing: `cluster`, TLS server, sync crypto keygen, undocumented internals).
    - **npm ecosystem sample:** **~97.9%** of 2,000 sampled packages load via `require()`.
  - **Known Limitations:** Shell lacks `sed`, `awk`, `find`, and loops; `fs` has no permissions/ownership/timestamps/hard links; external raw TCP/TLS requires a self-hosted TCP-over-WebSocket relay (`WC_TLS_RELAY_URL`; plain HTTPS via `fetch()` works directly); `child_process.fork()` is cooperative by default (real threads via `WC_REAL_FORK=1`).
  - **Supported Hosts:** Web browsers (**NO COOP/COEP required** for default cooperative mode; COOP/COEP SAB enables real worker threads for `eval`/Wasm pool workers like `rolldown` and `WC_REAL_FORK=1`), Node.js ≥20.16 (macOS/Linux/Windows, unprivileged Pod), and hybrid server-resident mode.
- **Constraint 3 — Footprint & Resource Consumption (`README.md`, `npm view @dyspel/webcontainer`):**
  - **Bundle & Package Sizes:** Rust/WASM kernel **~200 KB gzipped**; `@dyspel/webcontainer` v0.1.0-rc.5 npm unpacked = **6.75 MB** (260 files).
  - **Threads:** Isolated sandbox iframe + Service Worker (for preview URLs) + cooperative workers (or real Web Workers for `eval`/Wasm pools on cross-origin-isolated pages).

---

### 3.1.1 almostnode (`macaly/almostnode`)

- **Metadata:**
  - **Repo:** `https://github.com/macaly/almostnode` (1,191★, HEAD `6ab61f3` `2026-02-14`, v0.2.14).
  - **Local Clone:** `repos/b2/macaly__almostnode`.
  - **License:** **MIT** (`LICENSE`, `package.json`).
  - **Language & Embeddability:** TypeScript; embeddable via `npm install almostnode` (also exports `almostnode/vite`, `almostnode/next`).
- **Constraint 1 — Performance:**
  - **Startup & Execution:** Pure JS/TS container initialization (sub-100 ms; no multi-MB Node Wasm engine download); guest JS runs directly on browser V8/SpiderMonkey/JSC JIT; TS/TSX transformed via `esbuild-wasm`.
  - **VFS & Snapshots:** In-memory `VirtualFS` (`src/virtual-fs.ts`) with snapshot serialization (`VirtualFS.fromSnapshot(vfsSnapshot)`); Service Worker (`__sw__.js`) intercepts `/__virtual__/<port>/` HTTP requests for zero-backend HMR previews.
  - **Security Isolation Caveat (`README.md`):** `createContainer()` runs on the main thread with full DOM/page access — unsafe for untrusted code. Untrusted code **must** use `createRuntime({ sandbox: '<cross-origin-url>' })` (enforced by default unless `dangerouslyAllowSameOrigin` is set) to isolate via cross-origin iframe + Service Worker.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L2-** (Browser-native Node.js API & dev-server compatibility runtime + VFS).
  - **Runnable Executables:** JavaScript/TypeScript modules, pure-JS npm packages and CLI bins (`vitest`, `eslint`, `tsc`), built-in `ViteDevServer` & `NextDevServer`. **Cannot run native Linux ELF binaries, native `.node` addons, or arbitrary POSIX/C binaries.**
  - **POSIX / Node Completeness:** 40+ shimmed Node.js 20 core modules (`src/shims/`: `fs`, `path`, `http`, `events`, `crypto`, `stream`, `child_process`, `chokidar`, `cluster`, `buffer`, `async_hooks`, etc.), client-side npm package installer with automatic `node_modules/.bin` stubs. Limited shell/POSIX semantics compared to bash/WASIX.
  - **Real Workloads:** Vite + React/Vue/Svelte with React Refresh HMR, Next.js App Router dev server, Express/HTTP dev servers, Vitest, TypeScript (`tsc`), client-side AI web-app builders (built for Macaly).
  - **Supported Hosts:** Modern Web browsers (Chrome, Firefox, Safari, Edge) — **NO COOP/COEP or `SharedArrayBuffer` required**! (Service Worker needed only for HTTP dev-server preview URLs; optional Web Worker execution.)
- **Constraint 3 — Footprint & Resource Consumption (`README.md`, `npm view almostnode`):**
  - **Bundle Size:** **~250 KB gzipped** core browser bundle (documented in `README.md` comparison table vs ~2 MB); full `almostnode@0.2.14` npm package unpacked **16.00 MB** (283 files, includes source/demos/types).
  - **Threads & Memory:** Runs on main thread, optional Web Worker, or cross-origin sandbox iframe + 1 Service Worker; memory bounded by browser tab JS heap + in-memory `VirtualFS`.

---

### 3.1.2 Lifo (`lifo-sh/lifo`)

- **Metadata:**
  - **Repo:** `https://github.com/lifo-sh/lifo` (574★, HEAD `9b72f06` `2026-12-18`, `@lifo-sh/core` v0.11.1).
  - **Local Clone:** `repos/b2/lifo-sh__lifo`.
  - **License:** **MIT** declared in `packages/core/package.json` (`"license": "MIT"`) and `npm view @lifo-sh/core`; **hygiene caveat:** there is currently **no root `LICENSE` file** in the monorepo.
  - **Language & Embeddability:** TypeScript monorepo (`@lifo-sh/core`, `@lifo-sh/ui`, `lifo-sh` CLI, `orchd`, plus modular packages `lifo-pkg-git`, `lifo-pkg-python`, `lifo-pkg-ffmpeg`, `lifo-pkg-vi`, `lifo-pkg-nano`, `lifo-pkg-bun`, `lifo-pkg-nix`, `lifo-adapter-next`); runs identically in **Web browsers, Node.js, serverless, and as a standalone single binary (`bun --compile`)**.
- **Constraint 1 — Performance (`bench/RESULTS.md`, `bench/COMPARISON.md`, Node v22.19.0 & Chromium, 2026-07-14):**
  - **Boot Latency:**
    - In-process Node `Sandbox.create()`: **0.58 ms avg** (p50 **0.43 ms** / p95 **2.96 ms**).
    - Browser (Chromium) warm boot: **0.66 ms avg** (p50 **0.30 ms** / p95 **6.40 ms**); cold boot incl. core bundle load: **~27 ms** (26 ms fetch+parse+eval + 0.7 ms boot — ~250× faster than StackBlitz WebContainers' 6.6 s in the same harness!).
    - Standalone single binary (`bun --compile`): **40.7 ms avg** (p50 40.7 ms / p95 44.5 ms).
  - **Command & VFS Throughput (`bench/RESULTS.md`):**
    - Commands (`true`): **202K ops/s** (Node), **357K ops/s** (browser).
    - VFS write (1 KiB): **451K ops/s** (Node), **294K ops/s** (browser).
    - VFS read (1 KiB): **594K ops/s** (Node), **833K ops/s** (browser).
  - **Snapshots & Concurrency:** Supports portable snapshots (`bench/test-snapshot-portability.mjs`). Single-threaded cooperative concurrency per box (`docs/understand/limitations.md`: CPU-bound JS blocks other programs in the same box).
  - **Security Isolation Caveat (`docs/understand/security.md`):** Default in-page/in-process `Sandbox` provides **JS-level namespace separation, NOT a security boundary** (guest `Function('return document.title')()` can reach page globals or Node `process`). Browser deployments requiring isolation **must** use `WorkerSandbox` hosted on a separate registrable "box origin" (`serveBoxFrame()` + sandboxed iframe + Service Worker).
- **Constraint 2 — Simulatable System (`docs/understand/limitations.md`, `README.md`):**
  - **Fidelity Tier:** **L2-** (Clean-room TypeScript browser/Node Unix-like OS + shell + Node compat + Wasm package layer).
  - **Runnable Executables:** JS/TS Node compat (with Wasm stand-ins for `esbuild`, SWC, Rollup parser, Tailwind oxide), 60+ built-in Unix commands, Wasm packages (`python3` via Pyodide ~6 MB first download, `ffmpeg`, `git`, `vi`, `nano`). **Cannot run native Linux ELF binaries** in core box (experimental Wasm-Linux guest preview exists only for optional `lifo-pkg-nix`/Alpine).
  - **POSIX Completeness:** Bash-like shell (pipes, redirects, brace expansion, subshells, heredocs, `read`; missing arrays, `[[ ]]`, `(( ))`, `trap`, unquoted word splitting), virtual `ps`/ports (`net`/`http` servers in-box), VFS + optional IndexedDB persistence. Outbound networking via host `fetch`/WebSocket (no raw TCP/UDP).
  - **Real Workloads:** `npm install`, Vite 8, Express, Expo/Metro, Next.js adapter, `git`, `python3` (Pyodide), `ffmpeg` (Wasm), coding-agent sandbox.
  - **Supported Hosts:** Web browsers (**NO COOP/COEP headers required**!), Node.js (macOS/Linux/Windows), unprivileged Pods, standalone single binary.
- **Constraint 3 — Footprint & Resource Consumption (`bench/RESULTS.md`, `npm view @lifo-sh/core`):**
  - **Bundle / Binary Size:** Core gzipped bundle **305 KB**, npm `.tgz` **423 KB**, `@lifo-sh/core` v0.11.1 unpacked **1.85 MB** (538 files); standalone `bun --compile` single binary **58.62 MB**.
  - **Memory & Threads:** In-process Node **65.7 MB RSS / 10.4 MB JS heap**; Chromium browser **10.6 MB JS heap**; 1 thread/worker per `WorkerSandbox` (+ optional preview Service Worker).

---

### 3.1.3 OpenWebContainer (`thecodacus/OpenWebContainer`)

- **Metadata:**
  - **Repo:** `https://github.com/thecodacus/OpenWebContainer` (196★, HEAD `9550cef` `2025-08-20`, v0.1.0).
  - **Local Clone:** `repos/b2/thecodacus__OpenWebContainer`.
  - **License:** **MIT** (root `LICENSE`, `Readme.md`) / **ISC** in `packages/core/package.json`.
  - **Language & Embeddability:** TypeScript (`@open-web-container/core`, `@open-web-container/api`); early-stage browser library (not yet published to npm).
- **Constraint 1 — Performance:**
  - Executes inside a dedicated Web Worker (`packages/core/src/worker-entry.ts`) running `quickjs-emscripten` (`@jitl/quickjs-singlefile-browser-release-sync`/`asyncify`) over `@zenfs/core` in-memory VFS. Sub-second worker + QuickJS init; QuickJS interprets JS (slower than V8 JIT, but provides genuine Wasm-level memory isolation from the host page unlike raw `eval`/same-realm shims!). No benchmarks in repo.
- **Constraint 2 — Simulatable System (`Readme.md`, `packages/core/src/`):**
  - **Fidelity Tier:** **L2-** (Early prototype browser virtual container with QuickJS + ZenFS + basic shell).
  - **Runnable Executables:** ES Modules / JavaScript executed inside isolated QuickJS contexts + 12 basic shell built-ins (`ls`, `cd`, `pwd`, `mkdir`, `touch`, `rm`, `rmdir`, `cat`, `echo`, `cp`, `mv`) with `>`/`>>` redirection. **No native ELF; pipes (`|`), npm installer, signals, and full HTTP server simulation are still unimplemented roadmap items (`Readme.md`).**
  - **Supported Hosts:** Web browsers (**NO COOP/COEP required**; standard Web Worker).
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Footprint:** `@zenfs/core` + `quickjs-emscripten` singlefile Wasm bundle (~1–2 MB total); 1 Web Worker per container instance.

---

## 4. Sub-track B2.3: 2025–2026 Agent-Native Virtual-Bash / Virtual-POSIX + VFS Sandboxes

### 4.1.1 just-bash (`vercel-labs/just-bash`)

- **Metadata:**
  - **Repo:** `https://github.com/vercel-labs/just-bash` (4,557★, HEAD `b6e39d4` `2026-12-24`, v3.6.5).
  - **Local Clone:** `repos/b2/vercel-labs__just-bash`.
  - **License:** **Apache-2.0** (`packages/just-bash/LICENSE`, `npm view just-bash`).
  - **Language & Embeddability:** TypeScript monorepo; embeddable via `npm install just-bash` (ESM/CJS + `./browser` bundle + Vercel `@vercel/sandbox` drop-in `Sandbox` API + `just-bash` CLI + `bash-tool` AI SDK wrapper).
- **Constraint 1 — Performance:**
  - **Startup & Execution:** Sub-millisecond in-process TypeScript recursive-descent parser + AST interpreter (`packages/just-bash/src/parser/`, `interpreter/`) — zero OS process spawning, zero container/VM overhead. Each `exec()` gets isolated shell state (env/cwd/functions reset) over a shared VFS.
  - **VFS I/O:** Four pluggable filesystems: `InMemoryFs` (default, lazy sync/async file loaders), `OverlayFs` (copy-on-write over host dir, default 1 GiB `maxMemoryBytes`), `ReadWriteFs` (hard-link-isolated host dir), and `MountableFs` (composite mount tree).
  - **Execution Limits (`packages/just-bash/README.md`):** `normal` and `hardened` profiles capping `maxCallDepth` (100), `maxCommandCount` (20,000), `maxSourceBytes` (8 MiB), `maxFileSystemBytes` (256 MiB), `maxOutputSize` (32 MiB), `maxArchiveBytes` (256 MiB), `maxDatabaseBytes` (128 MiB), `maxExecutionTimeMs` (30 s), plus `AbortSignal` cancellation and reversible host-realm `DefenseInDepthBox` hardening.
- **Constraint 2 — Simulatable System (`packages/just-bash/README.md`):**
  - **Fidelity Tier:** **L2-** (Simulated Bash + VFS + opt-in Wasm runtimes).
  - **Runnable Executables:** **70+ built-in TS commands** (`cat`, `cp`, `ls`, `find`, `tree`, `awk`, `sed`, `grep`, `rg`, `cut`, `diff`, `sort`, `uniq`, `wc`, `xargs`, `jq`, `yq`, `xan`, `gzip`, `tar`, `curl`, `html-to-markdown`, `sh`/`bash`, etc.) + custom `defineCommand()` hooks. **Opt-in Node-only runtimes:** `js-exec` (QuickJS Wasm w/ 64 MB RAM cap & Node `fs`/`path`/`child_process`/`fetch` shims), `python3`/`python` (CPython Emscripten Wasm in worker), `sqlite3` (`sql.js` Wasm in worker). **Cannot run unmodified native Linux ELF binaries, `git`, compilers, or persistent HTTP servers.**
  - **POSIX Completeness:** Pipes, redirections (`>`, `>>`, `2>`, `2>&1`, `<`), `&&`/`||`/`;`, variables/parameter expansion, globs, `if`/`for`/`while`/`until`, functions + `local`, symlinks & hard links, AST transform plugins (`BashTransformPipeline`). No `fork()`, background daemons, raw sockets, or PTYs. Network (`curl`) disabled by default; opt-in origin+path-prefix allowlist with redirect-safe header credential injection.
  - **Supported Hosts:** Node.js ≥20.19 (macOS/Linux/Windows, unprivileged Pod), Edge runtimes, and Web browsers (**NO COOP/COEP required** for core shell+VFS; note `python3`, `sqlite3`, `js-exec`, `OverlayFs`, `ReadWriteFs` are **Node-only** and unavailable in browser!).
- **Constraint 3 — Footprint & Resource Consumption (`npm view just-bash`, `packages/just-bash/README.md`):**
  - **Package Size:** `just-bash` v3.6.5 npm package = **22.31 MB** unpacked (986 files; includes Node/browser bundles + `sqlite3`/`python3` worker assets).
  - **Memory & Caveats:** Core runs single-threaded in host JS heap; opt-in `js-exec` capped at 64 MB; README explicitly warns that Node worker `resourceLimits` do **not** reliably cap Wasm linear memory for CPython or `sql.js`.

---

### 4.1.2 Bashkit (`everruns/bashkit`)

- **Metadata:**
  - **Repo:** `https://github.com/everruns/bashkit` (470★, HEAD `1ffe628` `2026-12-25`, v0.25.0).
  - **Local Clone:** `repos/b2/everruns__bashkit`.
  - **License:** **MIT** (`LICENSE`, `Cargo.toml`).
  - **Language & Embeddability:** Rust 2024 workspace (`crates/bashkit`, `bashkit-cli`, `bashkit-wasm`, `bashkit-js` NAPI-RS, `bashkit-python` PyO3, `bashkit-capi`, `bashkit-java`, `bashkit-scripted-tool`); embeds across Rust, Python, Node/Bun/Deno, Browser WASM, C, and Java (including community JVM 17+ JNA binding [`tersePrompts/bashkit4j`](https://github.com/tersePrompts/bashkit4j), 4★, MIT, v0.3.0, cross-referenced here without double-counting).
- **Constraint 1 — Performance (`crates/bashkit/benches/results/`, `crates/bashkit-bench/results/`):**
  - **Startup & Per-Command Latency (Criterion release LTO, linux-x86_64):**
    - `startup/empty`: **34.4 µs**; `startup/echo_hi`: **35.6 µs**; `startup/assign_echo`: **37.6 µs** (`criterion-hotpath-attrs+shopt`).
    - Per-invocation builtin overhead: `:` **3.32 µs**, `echo` **4.00 µs**, `printf` **4.10 µs**, `cat` **14.0 µs**, `ls` **60.8 µs** (`criterion-builtin_args`).
  - **Speed vs Native GNU Bash (`crates/bashkit-bench/results/bench-1600ca61ae8a-linux-x86_64-1795653548.md`):** Across 96 test cases (100% output match vs GNU Bash 5.2.37): **63.21 ms total (0.658 ms avg)** vs GNU Bash **906.89 ms total (9.447 ms avg)** — **14.3× faster than native Bash** on short-lived commands (eliminating OS `fork`/`exec` overhead!).
  - **VFS I/O Throughput (`criterion-file_ops`):** `cat` 1 MB in **2.97 ms (~329 MiB/s)**, 50 MB in **223 ms (~225 MiB/s)**; `grep -c` 1 MB in **3.70 ms (~264 MiB/s)**; `ls -R` 1,000 files in **1.25 ms**; `find` 1,000 files in **1.77 ms**; `rg` 1,000 files in **3.21 ms**; AWK top-level regex **1.28 M lines/s** (`criterion-awk-regex`).
  - **Snapshotting & Branching (`docs/snapshotting.md`):** Both single-blob `snapshot()`/`from_snapshot()` AND **content-addressed incremental commits (`bash.commit()`, `SnapshotGraph`)** where unchanged file chunks are 32-byte hash references for zero-copy multi-turn agent forks and rewinds!
- **Constraint 2 — Simulatable System (`README.md`, `crates/bashkit/src/builtins/`):**
  - **Fidelity Tier:** **L2-** (High-compliance Rust in-process Virtual Bash + VFS + optional embedded runtimes).
  - **Runnable Executables:** **150+ built-in Rust commands** (coreutils, `awk`, `sed`, `grep`, `rg`, `jq`/`jaq`, `csv`, `diff`, `find`, `tar`/`gzip`, `curl`, `ssh`/`scp`/`sftp` via `russh`, `dotenv`, `envsubst`, plus experimental virtual `git` on VFS) + optional embedded runtimes: **Python** (`bashkit-monty` OR real **CPython 3.14 in Wasm** via `bashkit-cpython-wasm`), **TypeScript** (`ZapCode`), and **SQLite** (Turso). **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Substantial IEEE 1003.1-2024 Shell Command Language (arrays, associative arrays, `declare -i/-u/-l/-r`, namerefs, `set -e/-u/-x/-o pipefail`, `shopt`, functions, pipes, redirects). Static pre-execution `analyze()` AST inspection + 450+ documented security threats (`knowledge/security/threat-model.md`). No host `fork`/`exec`; network allowlist off by default.
  - **Supported Hosts:** macOS, Linux, Windows, unprivileged Pods (pure Rust/Tokio), Web browsers & Edge via `bashkit-wasm` (**NO COOP/COEP required**).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view`, `npm view @everruns/bashkit`):**
  - **Binary / Package Sizes:** `bashkit-capi` release tarballs **9.75 MB** (macOS x64) – **10.88 MB** (Windows x64 zip); `@everruns/bashkit` v0.25.0 npm unpacked **240.49 MB** (bundles multi-architecture NAPI-RS native binaries + WASM/optional runtimes).
  - **Memory & Concurrency:** Multi-tenant in-process async Rust instances (each `Bash` instance is completely independent, KB-scale idle memory for empty VFS, zero OS threads per idle sandbox).

---

### 4.1.3 gbash (`ewhauser/gbash`)

- **Metadata:**
  - **Repo:** `https://github.com/ewhauser/gbash` (61★, HEAD `64eb596` `2026-10-23`, pushed `2026-12-24`, v0.0.41).
  - **Local Clone:** `repos/b2/ewhauser__gbash`.
  - **License:** **Apache-2.0** (`LICENSE`).
  - **Language & Embeddability:** Pure Go 1.26 (inspired by `just-bash`); embeddable as Go library (`github.com/ewhauser/gbash`), CLI (`gbash` / `gbash-extras`), JSON-RPC persistent session server (`github.com/ewhauser/gbash/server`), and in-repo Go-to-WASM JS packages (`@ewhauser/gbash-wasm/browser` & `/node`).
- **Constraint 1 — Performance:**
  - **Startup & Execution:** Sub-millisecond in-process Go shell execution (`internal/shell` + registry-backed Go command handlers) — zero host subprocess creation, deterministic replay, structured trace events.
  - **VFS & Budgets:** Default in-memory VFS + read-only overlay host directory mounts; static policy caps command count, loop iterations, glob expansion, substitution depth, and stdout/stderr capture sizes.
- **Constraint 2 — Simulatable System (`README.md`, `SPEC.md`, `contrib/`):**
  - **Fidelity Tier:** **L2-** (Deterministic pure-Go virtual Bash + VFS).
  - **Runnable Executables:** **90+ built-in Go commands** with tracked GNU coreutils compatibility + official `contrib/` modules (`awk`, `jq`, `yq`, `sqlite3`, `html-to-markdown`, `xan`-style CSV, plus experimental `contrib/python` and `contrib/nodejs` and `codingtools`). Unknown commands never fall through to host binaries. **Cannot run unmodified native Linux ELF binaries.**
  - **POSIX Completeness:** Pragmatic Bash subset (`if`/`for`/`while`/`case`, pipes, redirects, functions, `declare`/`local`/`shopt`/`trap`/`mapfile`/`read`). Explicit non-goals (`SPEC.md`): no job control, no host TTY/readline, no host subprocess passthrough, no raw sockets (`curl` gated by allowlist + private-IP blocking).
  - **Supported Hosts:** macOS, Linux, Windows (static Go binary, zero CGO), unprivileged Kubernetes Pods, and Web browsers via Go-to-WASM (**NO COOP/COEP required**).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.0.41`):**
  - **Binary Sizes:** `gbash` core release archives: **5.90 MB** (linux-arm64) – **6.56 MB** (windows-amd64); `gbash-extras` (with `awk`/`jq`/`yq`/`sqlite3`/`html-to-markdown`): **11.04–19.03 MB**.
  - **Memory & Concurrency:** Lightweight Go goroutines + in-memory VFS per session; persistent sessions share VFS/env cleanly in-process or over JSON-RPC.

---

### 4.1.4 agent-sandbox (`Parassharmaa/agent-sandbox`)

- **Metadata:**
  - **Repo:** `https://github.com/Parassharmaa/agent-sandbox` (37★, HEAD `50115d9` `2026-12-07`, v0.4.0/0.4.1).
  - **Local Clone:** `repos/b2/Parassharmaa__agent-sandbox`.
  - **License:** **MIT** (`LICENSE`, `Cargo.toml`).
  - **Language & Embeddability:** Rust 2024 (`wasmtime 41` + `wasmtime-wasi 41` host + `wasm/toolbox` compiled to WASI); embeddable as Rust crate (`agent-sandbox`) and Node.js N-API package (`@parassharmaa/agent-sandbox`, prebuilt for macOS arm64/x64, Linux x64/arm64, Windows x64).
- **Constraint 1 — Performance (`README.md`, `crates/agent-sandbox/Cargo.toml`):**
  - **Startup Latency:** AOT-precompiled Wasmtime toolbox (`build-dependencies: wasmtime = "41"`) achieves **<13 ms cold start** and **~55 µs cached** instantiation.
  - **Execution & Resource Caps:** Compiled Wasmtime native execution; enforces Wasmtime **fuel**, wall-clock timeout, and linear memory limits; `sandbox.diff()` tracks workspace file changes.
- **Constraint 2 — Simulatable System (`README.md`, `wasm/toolbox/Cargo.toml`):**
  - **Fidelity Tier:** **L2-** (WASI-isolated single-binary toolbox: shell + 80+ Unix tools + Boa JS).
  - **Runnable Executables:** Built-in `sh`/`bash` interpreter, **80+ Rust Unix utilities** (`cat`, `grep`, `find`, `sed`, `awk`, `jq`, `git`, `tar`, `zip`, `diff`, `sha256sum`, `curl` intercepted via SSRF-safe `agent-fetch` with private-IP blocking), and embedded **Boa JavaScript engine (`boa_engine 0.21`)** exposed as `node` / `execJs()`. **Cannot run unmodified native Linux ELF binaries, Python, or arbitrary user-compiled Wasm.**
  - **POSIX Completeness:** Shell pipelines, redirections, variables, loops, functions, command substitution; explicitly does **not** support job control, signal handling, or process spawning (`README.md`).
  - **Supported Hosts:** macOS (arm64/x64), Linux (x64/arm64), Windows (x64), unprivileged Pods (host Wasmtime; **not** a browser bundle).
- **Constraint 3 — Footprint & Resource Consumption (`npm view @parassharmaa/agent-sandbox`):**
  - **Package Size:** `@parassharmaa/agent-sandbox` v0.4.1 unpacked = **229.02 MB** (9 files: multi-platform prebuilt N-API binaries bundling Wasmtime 41 + AOT-compiled `toolbox` containing `boa_engine`); `wasm/toolbox` compiled with `opt-level = "z"`, `lto = true`, `strip = true`.
  - **Threads & Memory:** Runs inside Tokio async runtime with Wasmtime store memory caps per sandbox.

---

### 4.1.5 rust-bash (`shantanugoel/rust-bash`)

- **Metadata:**
  - **Repo:** `https://github.com/shantanugoel/rust-bash` (36★, HEAD `68d6dba` `2026-04-05`, v0.7.0).
  - **Local Clone:** `repos/b2/shantanugoel__rust-bash`.
  - **License:** **MIT** (`LICENSE`, `Cargo.toml`).
  - **Language & Embeddability:** Rust 2024 (`brush-parser` + `jaq-core` + `wasm-bindgen` + `cbindgen` C FFI); embeddable as Rust crate (`rust-bash`), standalone CLI + built-in **MCP server** (`src/mcp.rs`), C library, and `npm install rust-bash` (auto-selects native Node.js addon or universal browser/Node WASM `rust_bash_bg.wasm`).
- **Constraint 1 — Performance:**
  - **Execution & Limits (`README.md`, `Cargo.toml`):** In-process Rust interpreter over `brush-parser` AST (sub-ms native, low-ms browser WASM), zero OS subprocesses; enforces **10 configurable execution bounds** (time, commands, loops, output size, call depth, string length, glob results, substitution depth, heredoc size, brace expansion).
  - **VFS:** `InMemoryFs` (default), `OverlayFs` (CoW), `ReadWriteFs`, and `MountableFs`.
- **Constraint 2 — Simulatable System (`README.md`, `src/commands/`):**
  - **Fidelity Tier:** **L2-** (Rust/WASM virtual Bash + VFS).
  - **Runnable Executables:** **80 built-in Rust commands** (`echo`, `cat`, `grep`, `awk`, `sed`, `jq` via `jaq`, `find`, `sort`, `diff`, `tar`/`gzip`, sandboxed `curl` via `ureq` with URL/method/redirect/size allowlist) + custom `VirtualCommand` Rust/TS extensions. **Cannot run native Linux ELF, Python, Node, `git`, or compilers.**
  - **POSIX Completeness:** Full Bash syntax via `brush-parser` (pipelines, redirects, variables, control flow, functions, command substitution, globs, brace expansion, arithmetic, heredocs, `case`). No `fork()`, signals, raw sockets, or PTYs.
  - **Supported Hosts:** macOS, Linux, Windows, unprivileged Pods, and Web browsers via `wasm-bindgen` (`rustbash.dev`; **NO COOP/COEP required**).
- **Constraint 3 — Footprint & Resource Consumption (`npm view rust-bash`):**
  - **Package Size:** `rust-bash` v0.7.0 npm unpacked = **43.25 MB** (30 files: prebuilt native Node addons + `wasm/rust_bash_bg.wasm`). Zero idle host threads per sandbox instance.

---

### 4.1.6 sbsh (`mrtc0/sbsh`)

- **Metadata:**
  - **Repo:** `https://github.com/mrtc0/sbsh` (4★, HEAD `3b8eb2d` `2026-12-23`, pushed `2026-12-26`).
  - **Local Clone:** `repos/b2/mrtc0__sbsh`.
  - **License:** **MIT** (`LICENSE`, `THIRD_PARTY_LICENSES`).
  - **Language & Embeddability:** Pure Go 1.25 (zero CGO); embeddable Go library (`github.com/mrtc0/sbsh/sandbox`) and standalone `sbsh` CLI (`go install`).
- **Constraint 1 — Performance:**
  - **Execution Model (`README.md`, `go.mod`):** Shell commands execute in-process as Go functions (`mrtc0/sh/v3` fork of `mvdan/sh`, `goawk`, `gojq`, `afero` VFS) with sub-ms startup and zero `fork`/`exec`; Python runs **CPython 3.14.6 compiled to Wasm** inside pure-Go **`wazero v1.12.0`** (compiler mode on amd64/arm64, interpreter fallback elsewhere) with zero host capabilities except the sandbox VFS mount.
  - **Limits & Host Isolation:** Host directory mounts strictly enforced via Go's `os.Root` (`openat2` + `RESOLVE_BENEATH` semantics) + `--deny-path` glob filters (e.g., `**/.env`); network closed by default, opened via policy-checked `http.Client` (host/wildcard/IP/CIDR allowlist); default 30 s timeout and 4 MiB stdout/stderr cap.
- **Constraint 2 — Simulatable System (`README.md`, `sandbox/builtins/`):**
  - **Fidelity Tier:** **L2-** (Pure-Go virtual shell + VFS + embedded Wasm CPython).
  - **Runnable Executables:** ~30 Go builtins (`awk`, `base64`, `cat`, `cp`, `curl`, `cut`, `diff`, `find`, `grep`, `gzip`, `head`, `jq`, `ls`, `mkdir`, `mv`, `patch`, `rm`, `sed`, `seq`, `sort`, etc.) + embedded **CPython 3.14.6** (`python` command) + host-registered Go `command.RunFunc` extensions. **Cannot run unmodified native Linux ELF binaries, Node.js, `git`, or compilers.**
  - **POSIX Completeness:** `mvdan/sh`-grade Bash syntax (pipelines, redirections, globs, heredocs, functions); no `fork`/`exec`, signals, PTYs, or raw sockets.
  - **Supported Hosts:** macOS, Linux, Windows (pure Go, zero CGO), unprivileged Kubernetes Pods; not targeted at browsers.
- **Constraint 3 — Footprint & Resource Consumption:**
  - **Embedded Artifact Size (verified locally):** `pywasm/dist/python.wasm` = **7.88 MB** (7,878.3 KB), embedded directly into the Go binary via `pywasm/embed.go`. Lightweight goroutine execution with zero background daemons.

---

### 4.1.7 Amla Sandbox (`amlalabs/amla-sandbox` + `amlalabs/amla-sandbox-core`)

- **Metadata:**
  - **Repos:** `https://github.com/amlalabs/amla-sandbox` (348★, HEAD `169384f` `2026-05-15`, v0.2.8) + `https://github.com/amlalabs/amla-sandbox-core` (1★, HEAD `c224830` `2026-05-15`, v0.2.8).
  - **Local Clones:** `repos/b2/amlalabs__amla-sandbox`, `repos/b2/amlalabs__amla-sandbox-core`.
  - **License:** **MIT** (`amla-sandbox/LICENSE`) for the Python host/SDK; **Dual `AGPL-3.0-or-later OR BUSL-1.1`** (`amla-sandbox-core/Cargo.toml` line 25 — OSI-compliant via AGPL-3.0-or-later; note: `amla-sandbox-core` does not include a root `LICENSE` file and declares its license in `Cargo.toml`).
  - **Language & Embeddability:** Rust core compiled to `wasm32-wasip1` (`amla_sandbox.wasm`) + Python ≥3.11 host SDK (`pip install amla-sandbox`, powered by `wasmtime>=29.0.0`, with LangGraph/CodeAct integrations).
- **Constraint 1 — Performance:**
  - **Startup & Execution:** In-process Wasmtime execution with optional AOT precompilation CLI (`amla-precompile`, `pyproject.toml`) achieving sub-10 ms warm/precompiled instantiation; zero Docker/VM overhead.
  - **VFS & Scheduler:** Block-store virtual filesystem with lazy block store and page cache (`crates/amla-sandbox-vfs/src/`), cooperative async scheduler (`amla-sandbox-scheduler`), and QuickJS JS runtime (`crates/amla-sandbox-js`, Criterion bench `js_runtime`).
- **Constraint 2 — Simulatable System (`crates/amla-sandbox/Cargo.toml`, `amla-sandbox/README.md`):**
  - **Fidelity Tier:** **L2-** (Capability-constrained WASI shell + QuickJS + VFS agent sandbox).
  - **Runnable Executables:** Custom Rust virtual shell (`amla-sandbox-shell`: AST/lexer/parser/globs/jobs/builtins + `jaq` JSON processor) and QuickJS JavaScript (`amla-sandbox-js`), both sharing `amla-sandbox-vfs` and governed by a cryptographic/declarative **capability & parameter-constraint DSL** (`ToolCallCap`, `ConstraintSet`, `max_calls`). **No network, no shell escape, no Python guest, no unmodified native Linux ELF.**
  - **POSIX Completeness:** Pipelines (`echo 'hello' | tr 'a-z' 'A-Z'`), globs, env, basic job/IO handles inside the Wasm guest; no `fork()`/`exec()`, raw sockets, or external binary loading.
  - **Supported Hosts:** macOS, Linux, Windows, unprivileged Pods (Python ≥3.11 + `wasmtime`); not a browser bundle.
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.2.8 -R amlalabs/amla-sandbox-core`):**
  - **WASM Engine Binary:** `amla_sandbox.wasm` = **14.59 MB** (15,293,582 bytes), bundled directly inside the PyPI wheel (`src/amla_sandbox/_wasm/*.wasm`). Single in-process Wasmtime store per sandbox.

---

## 5. Appendix: Closed-Source / Semi-Closed Benchmark Reference Baselines *(NOT Counted in Track B2 Total)*

These two commercial/source-available families represent the proprietary industry ceiling against which open-source Track B2 runtimes are benchmarked. Both have public GitHub repositories for docs/UI/wrappers, while their **core virtualization/execution engines are closed-source**.

### A.1 StackBlitz WebContainers (`stackblitz/webcontainer-core` + `@webcontainer/api`)

- **Open vs. Closed Boundary (Verified Locally):**
  - **Open:** `stackblitz/webcontainer-core` (4,666★, MIT, local clone `repos/b2/stackblitz__webcontainer-core`) is **only an issue tracker and browser-config stub** (`README.md`, `repro.md`, `browsers/brave` — zero engine source code). `@webcontainer/api` (npm v1.6.4, MIT, **180.7 KB** unpacked) is a thin loader/RPC client.
  - **Closed / Proprietary:** The actual WebContainer micro-OS & Wasm-compiled Node.js runtime is closed-source proprietary software served from StackBlitz's CDN. Free for personal/open-source/prototype use; commercial/enterprise production embedding requires a paid license (`webcontainers.io/enterprise`).
- **Benchmark & System Profile:**
  - **Architecture:** Browser-native Wasm micro-OS executing a real Wasm build of Node.js + in-memory VFS + Service Worker HTTP proxy (`localhost` previews) + `jsh` shell.
  - **Measured Browser Performance (`lifo-sh__lifo/bench/COMPARISON.md`, headless Chromium):** Cold start to ready box **~6.6 s** (1.0 s import + 5.6 s boot), first command **~0.7 s**.
  - **Footprint & Host Requirements:** Documented runtime weight **~75–85 MB** streamed into a Web Worker; **browser-only** (no server/Node execution); **mandatory COOP/COEP headers (`SharedArrayBuffer`)**.
  - **Simulatable System (L2-Node):** Highest in-browser Node.js fidelity (real Node engine, `npm`/`pnpm`/`yarn`, Vite, Next.js, Webpack, Express, TypeScript, `jsh` shell), but **cannot run unmodified native Linux ELF binaries** or native `.node` addons (requires Wasm builds like `esbuild-wasm`).

### A.2 Leaning Technologies CheerpX / WebVM / BrowserPod (`leaningtech/webvm`, `cheerpx-meta`, `browserpod-meta`)

- **Open vs. Closed Boundary (Verified Locally):**
  - **Open:** `leaningtech/webvm` (17,564★, **Apache-2.0**, HEAD `05a35c0` `2026-12-22`, local clone `repos/b2/leaningtech__webvm`) open-sources the Svelte/xterm frontend UI, service worker, and Debian/Alpine Dockerfiles — **not the engine**. `leaningtech/cheerpx-meta` (111★) and `leaningtech/browserpod-meta` (289★, BrowserPod 5.0, HEAD `cff18e8` `2026-12-22`) are meta/docs/thin-client repos (`@leaningtech/cheerpx` v1.5.4 = **26.6 KB** unpacked; `@leaningtech/browserpod` v5.0.0 = **37.7 KB** unpacked).
  - **Closed / Proprietary Core Engines:**
    - **CheerpX** (`leaningtech__cheerpx-meta/LICENSE.txt`): Proprietary closed-source 32-bit x86-to-Wasm JIT + Linux syscall emulator + virtual block filesystem. Free only for personal and open-source projects; commercial/self-hosted use requires a Commercial License.
    - **BrowserPod** (`leaningtech__browserpod-meta/LICENSE.txt`): Proprietary closed-source Wasm Linux-like microVM running Wasm builds of Node.js, Rust, Go (v5.0), Python (preview), `bash`, `git`, `ripgrep`, `npm`/`pnpm`, and AI CLIs (Claude Code, Codex). Governed by **BrowserPod Community Licence v1.0 (effective 13 November 2026)**: free for personal, commercial, and production use via LeaningTech CDN with required `"Powered by BrowserPod"` attribution; self-hosting/redistribution of engine binaries requires a commercial agreement.
- **Benchmark & System Profile:**
  - **CheerpX / WebVM (L3/L4-Hybrid x86-in-Browser):** Runs **unmodified 32-bit x86 Linux ELF binaries** (full Debian / Alpine + Xorg/i3, GCC, Python, Ruby, Node) via dynamic x86→Wasm JIT + Linux syscall emulation (no guest Linux kernel booted; closer to Track B1 in architecture!). Disk images streamed on-demand via HTTP range requests (`gh release view ext2_image -R leaningtech/webvm`: `debian_mini` **600.00 MB**, `debian_large` **1,907.35 MB**). Networking via Tailscale WebSocket relay or BrowserPod Edge.
  - **BrowserPod (L2 Wasm MicroVM):** Boots a Linux-compatible Wasm kernel in browser with block-streaming VFS + OPFS/IndexedDB persistence, multi-threaded Web Workers, xterm.js/ghosttyweb PTYs, CORS `fetch()` or **BrowserPod Edge** (Portals + TCP). Requires **COOP/COEP (`SharedArrayBuffer`)**; Chromium best supported; **cannot run native CPU npm addons** (requires Wasm overrides for `esbuild`, `rollup`, `@parcel/watcher`).

---

## 6. Excluded / Rejected Candidates Checked (Source-Verified)

Every candidate below was inspected (via local clone or live GitHub API/README/Cargo.toml/LICENSE) and **strictly excluded** from the Track B2 main count of 24.

| Candidate | Stars | Inspected Source / Local Proof | Exact Exclusion Reason |
|---|---:|---|---|
| **Nodepod** (`R1ck404/Nodepod`, formerly `ScelarOrg/NodePod`) | 199 | Local clone `ScelarOrg__NodePod/LICENSE` & `package.json`: `"license": "MIT WITH Commons-Clause"` (Commons Clause v1.0) | **Non-OSI Source-Available** (prohibits selling the software; notable technical WebContainer peer running Vite 8 + 40+ Node shims, 20.9 MB unpacked, but fails OSI open-source gate). |
| **Nodebox** (`Sandpack/nodebox-runtime`) | 892 | Local clone `Sandpack__nodebox-runtime/LICENSE`: `"Sustainable Use License Version 1.0"` | **Non-OSI Source-Available** (non-OSI EULA/SUL restricting commercial hosting/redistribution). |
| **AgentFS** (`tursodatabase/agentfs`) | 3,562 | Local clone `tursodatabase__agentfs/cli/src/sandbox/{linux.rs,linux_ptrace.rs,darwin.rs}` & `sandbox/Cargo.toml` | **Host OS Primitives / VFS-Only Split:** `agentfs-sdk` is a SQLite VFS storage layer without a shell/OS runtime; `agentfs run` sandbox uses **Linux-only FUSE+mount namespaces / `reverie-ptrace` (requires root/`CAP_SYS_PTRACE`)** or **macOS `sandbox-exec`+NFS**. |
| **LocalSandbox** (`coplane/localsandbox`) | 158 | Local clone `coplane__localsandbox/pyproject.toml` & `README.md` | **No LICENSE file + Composite Wrapper:** Unlicensed Python/Deno shim composing `just-bash` + `agentfs` + `pyodide` (not an independent engine, lacks OSI license). |
| **AgentVM** (`deepclause/agentvm`) | 80 | Local clone `deepclause__agentvm/README.md`: *"created using container2wasm (c2w)"*, RISC-V Linux VM | **Cross-Track Handoff → Track A2:** Wasm CPU emulator booting real Alpine Linux via `container2wasm` (NOT a virtual POSIX layer). |
| **Capsule** (`capsulerun/runtime`) | 306 | Local clone `capsulerun__runtime/crates/capsule-core/Cargo.toml` (`wasmtime`, `rustpython-parser`, `swc_ecma_parser`) | **Excluded (L1 Language Task Runner):** Executes decorated Python/JS `@task` functions in Wasm; no POSIX shell, VFS OS model, or multi-tool CLI environment. |
| **Monty** (`pydantic/monty`) | 10,354 | GitHub API & README (`pydantic/monty`) | **Excluded (L1 Interpreter):** Minimal Rust Python interpreter without POSIX/OS/shell simulation. |
| **Wassette** (`microsoft/wassette`) | 990 | GitHub API & README (`microsoft/wassette`) | **Excluded (MCP Component Runner):** Runs individual Wasm components as MCP tools via Wasmtime; no virtual OS/POSIX shell environment. |
| **brush** (`reubeno/brush`) | 2,545 | Local clone `reubeno__brush/README.md` & `brush-core/Cargo.toml` (MIT, HEAD `bc8353d` `2026-12-25`, v0.6.0): uses `tokio::process`/`nix` against host OS; WASI 0.3 marked *Experimental* (*"many significant gaps"*) | **Excluded (Host-OS Shell & Embeddable Library, No VFS/Sandbox):** Everyday Bash-compatible shell executing host binaries directly without a virtual filesystem or sandbox isolation layer; serves as an upstream shell engine/parser embedded inside true B2 sandboxes (`eryx-org/eryx`, `shantanugoel/rust-bash`). |
| **bashkit4j** (`tersePrompts/bashkit4j`) | 4 | Local clone `tersePrompts__bashkit4j/pom.xml` & `native/bashkit.h` (MIT, HEAD `15dc371` `2026-09-06`, v0.3.0): `"Java bindings for bashkit"` via JNA 5.14.0 over prebuilt Rust C API shared libs | **Excluded (Thin Binding / Deduplicated):** Not an independent JVM virtual-bash engine; thin JNA wrapper over `everruns/bashkit`'s C ABI — cross-referenced under `everruns/bashkit` (#19) without double-counting. |
| **browser_wasi_shim** (`bjorn3/browser_wasi_shim`) | 435 | Local clone `bjorn3__browser_wasi_shim/README.md` & `src/` | **Excluded (Low-Level WASI Shim):** Pure-JS `wasi_snapshot_preview1` library (114.6 KB unpacked) used *by* Wanix and others; provides no shell, process model, or runnable OS. |
| **wasi-vfs** (`kateinoigakukun/wasi-vfs`) | 189 | Local clone `kateinoigakukun__wasi-vfs/README.md` | **Excluded (Build-Time Static VFS Packer):** Embeds read-only files into `wasi-libc` `.wasm` binaries (authors recommend `WASI-Virt` for WASI P2); no shell or process runtime. |
| **vscode-wasm** (`microsoft/vscode-wasm`) | 462 | Local clone `microsoft__vscode-wasm/package.json` | **Excluded (IDE-Coupled Extension Host):** WASI host tightly coupled to VS Code's extension host API, not a standalone embeddable cross-OS sandbox. |
| **wasi-fs-access** (`GoogleChromeLabs/wasi-fs-access`) | 349 | Local clone `GoogleChromeLabs__wasi-fs-access/README.md` (HEAD `2021-10-24`) | **Excluded (Archived-Era Demo):** 2021 Asyncify + File System Access API demo proxying directly to host user filesystem (unmaintained demo, not an isolated VFS sandbox). |
| **SingleStore WASIX** (`singlestore-labs/wasix`) | 39 | GitHub API & README (`singlestore-labs/wasix`) | **Excluded (Compile-Time C Stubs):** Unrelated experimental C header/stub library for WASI SDK builds, not a runtime or sandbox. |
| **kernel-wasm** (`wasmerio/kernel-wasm`) | 756 | GitHub API & README (`wasmerio/kernel-wasm`, `2020-02-28`, GPL-2.0) | **Excluded (Requires Root / Linux Kernel Module):** Runs Wasm inside the Linux kernel; requires root and Linux kernel privileges. |
| **WALI** (`Wasm-Thin-Kernel-Interfaces/WALI`) | 234 | Local clone `Wasm-Thin-Kernel-Interfaces__WALI/README.md` (MIT, HEAD `2026-12-24`): *"Native Linux Host"* / *"Non-Linux Host (Docker Image)"*; `sudo ./toolchains/binfmt/binfmt_register.sh` | **Excluded (Linux-Only Host Syscall Passthrough, No Virtual OS/VFS):** WAMR (`iwasm`) passes raw Linux syscalls directly to the host Linux kernel with no virtual filesystem or cross-OS isolation boundary; non-Linux hosts require Docker. |
| **Lind-Wasm** (`Lind-Project/lind-wasm`) | 25 | Local clone `Lind-Project__lind-wasm/docs/getting-started.md` (Apache-2.0 + modified `src/glibc`, HEAD `eaae4bc` `2026-12-09`): *"targets linux/amd64 only"* & *"Running a program needs root. `lind_run` re-executes itself under `sudo` because the runtime `chroot`s into the Lind filesystem."* | **Excluded (Linux/amd64-Only + Requires Root/`sudo chroot`):** Despite Wasmtime SFI cages + `rawposix`/`3i` grates, current runtime requires `linux/amd64` (Docker on macOS/WSL2 on Windows) and root/`sudo` for `chroot`, violating the unprivileged cross-OS gate. |
| **Wavix** (`WAVM/Wavix`) | 75 | GitHub API (`pushed_at: 2019-08-23`) | **Excluded (Abandoned Historical Precursor):** Unmaintained since 2019; historical POSIX-on-WAVM research prototype superseded by WASIX/Kandelo. |
| **Sandpack** (`codesandbox/sandpack`) | 6,282 | GitHub API & README (`codesandbox/sandpack`) | **Excluded (Frontend JS Bundler UI):** Client-side browser JS/CSS bundler toolkit (server-side Node execution delegates to proprietary Nodebox). |
| **BoxLite** (`boxlite-ai/boxlite`) | 2,796 | GitHub API & README (`boxlite-ai/boxlite`) | **Excluded (Hardware MicroVM):** Requires KVM (Linux) or Apple Hypervisor.framework (macOS) to boot OCI Linux microVMs. |
| **OpenSandbox** (`opensandbox-group/OpenSandbox`) | 18,627 | GitHub API & README (`opensandbox-group/OpenSandbox`) | **Excluded (Docker / K8s / Firecracker):** Orchestrates Docker containers, Kubernetes Pods, and Firecracker microVMs. |
| **microsandbox** (`superradcompany/microsandbox`) | 9,600 | GitHub API & README (`superradcompany/microsandbox`) | **Excluded (Hardware MicroVM / libkrun):** Local-first microVM runtime backed by `libkrun` (KVM/HVF). |
| **Gondolin** (`earendil-works/gondolin`) | 2,613 | GitHub API & README (`earendil-works/gondolin`) | **Excluded (MicroVM / Cross-Track Note):** Boots Linux microVMs via `libkrun` (HVF/KVM) or QEMU; belongs outside B2 (check A2 only if pure-software QEMU TCG mode is considered). |
| **Cloudflare Sandbox SDK** (`cloudflare/sandbox-sdk`) | 1,184 | GitHub API & README (`cloudflare/sandbox-sdk`) | **Excluded (Cloud-Only Containers):** Requires Cloudflare Durable Objects + Cloudflare Containers edge infrastructure. |
| **NVIDIA OpenShell** (`ai-openshell/openshell`) | 22,774 | GitHub API & README (`ai-openshell/openshell`) | **Excluded (Docker / Podman / K8s / MicroVM):** Policy wrapper orchestrating Docker, Podman, microVMs, or Kubernetes pods. |
| **Anthropic Sandbox Runtime (`srt`)** (`anthropics/sandbox-runtime`) | 8,604 | GitHub API & README (`anthropics/sandbox-runtime`) | **Excluded (Host OS Process Jail):** Uses macOS `sandbox-exec` (Seatbelt) and Linux `bubblewrap` (OS-native primitives, no virtual OS/POSIX layer). |
| **LiteBox** (`microsoft/litebox`) | 3,407 | GitHub API & README (`microsoft/litebox`) | **Cross-Track Handoff → Track B1:** Security-focused library OS with North shims / South platforms running native binaries/kernel-or-user-mode syscall interception, not a B2 virtual POSIX/WASI runtime. |
| **Puter** (`HeyPuter/puter`) | 44,405 | GitHub API & README (`HeyPuter/puter`, AGPL-3.0) | **Excluded (Cloud Web Desktop / Server Platform):** Node.js/Express/Docker-backed Internet OS web desktop, not a local unprivileged POSIX/CLI sandbox. |
| **daedalOS** (`DustinBrett/daedalOS`) | 13,139 | GitHub API & README (`DustinBrett/daedalOS`, MIT) | **Excluded (Browser Desktop UI Shell):** Web desktop UI wrapping BrowserFS/iframes/external emulators (v86), not a standalone embeddable POSIX sandbox. |
| **OS.js** (`os-js/OS.js`) | 7,084 | GitHub API & README (`os-js/OS.js`) | **Excluded (Web Desktop Platform):** Browser desktop UI framework, not a POSIX/OS execution sandbox. |
| **sandfs** (`lydakis/sandfs`) | 10 | GitHub API & README (`lydakis/sandfs`, MIT) | **Excluded (VFS Storage Layer Only):** Copy-on-write lazy filesystem for agents without a shell, process model, or execution runtime. |

---

## 7. Cross-Track Deduplication & Boundary Notes

1. **`Automattic/kandelo` & `waffle-computer/kernel` → Canonical Track B2 (NOT A1):** Both implement clean-room POSIX/WASI operating-system kernels for WebAssembly programs (Kandelo in Rust `no_std` Wasm; Waffle in host TypeScript + Rust `wafflify`) and **cannot run unmodified native Linux ELF binaries** (unlike A1's real Linux kernels compiled to Wasm such as `unkernel`/`wasmkernel`). Flagged here in case A1 also discovers them.
2. **`deepclause/agentvm` → Handed off to Track A2 (NOT counted in B2):** Source-verified as a Node.js wrapper around a `container2wasm` (c2w) RISC-V Linux Wasm VM (`agentvm-alpine-python.wasm`). Cloned locally in `b2/deepclause__agentvm` as exclusion proof; ensure A2 captures it if notable.
3. **`tractordev/wanix` → Canonical Track B2 (NOT A2):** Core Wanix is a Plan 9-inspired virtual OS namespace & WASI/GoJS task runtime (`wanix.wasm`); `v86` is only an optional mountable plugin.
4. **`microsoft/litebox` → Flagged for Track B1 check (NOT counted in B2):** Library OS with syscall/platform shims for Linux/Windows native execution; verify whether B1 includes or excludes it.
5. **Cross-Track Verification of Track B1 Handoffs (`WALI`, `lind-wasm`, `Wavix`):** Both `Wasm-Thin-Kernel-Interfaces/WALI` and `Lind-Project/lind-wasm` were cloned locally into `repos/b2/` and verified from source. Both are **Excluded** from Track B2 main: WALI is a Linux-only raw host-kernel syscall passthrough (requires Docker on macOS/Windows, no VFS/sandbox boundary), Lind-Wasm currently requires `linux/amd64` + root/`sudo` (`chroot` in `lind_run`, verified in `docs/getting-started.md`), and `WAVM/Wavix` has been unmaintained since 2019.
6. **Licensing Nuances Verified Locally for Synthesis:**
   - `wasmerio/wasmer` (MIT) vs `wasmerio/wasmer-sdk` (Modified MIT with >1M MAU/`$1M` monthly revenue `"Wasmer"` badge clause).
   - `waffle-computer/kernel` (MIT) vs companion `waffle-computer/os` (no root `LICENSE` file); opt-in userland program packages declare their own SPDX licenses (e.g., `@waffle-os/git-wasi` GPL-2.0-only, `@waffle-os/diffutils` MIT AND GPL-3.0-or-later).
   - `Automattic/kandelo`: Split **GPL-2.0-or-later** (platform) + **MIT** (user-program libc/glue).
   - `alganet/wasi-sh`: Split **ISC** (JS host) + **GPL-2.0** (BusyBox guest binary `build/COPYING`).
   - `amlalabs/amla-sandbox` (MIT Python host) + `amlalabs/amla-sandbox-core` (**AGPL-3.0-or-later OR BUSL-1.1** in `Cargo.toml`, no root `LICENSE` file).
   - `lifo-sh/lifo`: **MIT** in `packages/core/package.json` & npm, but **no root `LICENSE` file** in repo.
   - `R1ck404/Nodepod` (`MIT WITH Commons-Clause`) and `Sandpack/nodebox-runtime` (`Sustainable Use License v1.0`): verified non-OSI source-available and excluded from main OSI totals.
