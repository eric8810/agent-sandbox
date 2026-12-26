# Track A1 Survey: Real Linux / Unix / OS Kernels Compiled to WebAssembly

**Survey Date:** 2026-12-26  
**Track Scope:** Open-source, unprivileged (no KVM, root, Docker daemon, or `CAP_SYS_ADMIN` required at runtime) projects that compile a real Linux/Unix/BSD/XNU/Plan 9/microkernel directly to WebAssembly, OR host such a Wasm-compiled OS kernel across Wasmtime, V8/Node/browser, Go, Erlang/BEAM, Cloudflare Workers/Durable Objects, or AOT `wasm2c`/`wasm2nif` runtimes.  
**Anchor Repository:** `https://github.com/Aditya1404Sal/wasmkernel`  
**Local Clone Root:** `repos/a1/`  
**Verified Totals:** **46 distinct Track A1 projects** across **52 locally cloned repositories** (plus 5 locally cloned out-of-scope/reference repositories verified from source = **57 total valid local git clones**, and 15+ additional excluded candidates audited via GitHub API/source).

---

## Executive Summary & Architectural Landscape (2026-12-26)

Between late 2025 and December 2026, compiling real operating system kernels directly to WebAssembly transitioned from a NOMMU proof-of-concept into a mature, multi-runtime, multi-OS sandbox category (Fidelity Tier **L4 — Full Real Kernel**):

1. **The Split-Kernel + Software-MMU Breakthrough (`unkernel` paradigm):** Pioneered by `joelseverin/linux-wasm` (`arch/wasm` NOMMU, Nov 2025) and brought to full MMU/native-ELF maturity by `pithings/unkernel` (Linux 7.4 `arch/wasm` with Sv48 page tables + Zig-based `kwemu` AArch64 EL0 interpreter/Wasm-JIT, 7,792★), the dominant A1 design compiles the **real OS kernel** (scheduler, VFS, ext4/EROFS/overlayfs, page cache, signals, cgroups, TCP/IP) directly to WebAssembly while running unmodified native user-space ELF/Mach-O binaries via an embedded EL0 CPU translator/JIT. Syscalls, page faults, and `fork()` execute at near-native Wasm speed (`~170 ns` `getppid`, `~57 µs` `fork+exit+wait` in Node; `~85 ns` syscalls in Go/Roomette) without emulating hardware traps or a PC motherboard.
2. **Independent Multi-ISA & Native-Host Compilers:** By Dec 2026, the category is no longer single-engine or Node/JSPI-only:
   - **Rust + Wasmtime (zero JSPI, native SMP):** `Aditya1404Sal/wasmkernel` (anchor; 24–25 ms open, 34–36 ms live fork, 3.0–4.6 ms warm exec, WIT component interface, Lean 4-verified optional macOS HVF lane) and `NJannasch/unkernel-rs` (cross-OS Linux/macOS/Windows, Python `pip` + Rust + MCP `wrap-mcp`, `< 1 ms` `VmPool::acquire()`, `:cow` 9P draft workspaces, Landlock ABI v4 outer ring).
   - **Pure Go Custom Wasm-to-Native Compiler + Dual-ISA DBT:** `adrianliechti/roomette` (zero cgo, zero Wasmtime; compiles Linux 7.4 Wasm straight to host machine code and translates **both `linux/arm64` [incl. SVE] and `linux/amd64` [up to AVX-512]** simultaneously in one kernel, 8.9 MiB embedded overhead, 64 MiB–128 GiB RAM with `virtio-balloon` reclamation) and its single-binary OCI/BuildKit/Docker-API engine `adrianliechti/timmy`.
   - **Independent Multi-ISA Browser/Node Engine:** `tidemarksh/tidemark` Light Machines (`user` mode: independent Rust Wasm engine + `third_party/linux/arch/wasm` running unmodified `x86-64-v2`, `Armv8.0-A`, and `RVA23` userland up to 64 vCPUs, booting Debian 13 cloud image faster than QEMU TCG and even faster than KVM boot!).
   - **AOT Wasm-to-Native-Language & CIL Kernel Compilation (`wasm2go` / `wasm2cs` / Wasm-to-CIL):** A rapidly growing sub-ecosystem eliminates the WebAssembly VM at runtime altogether by AOT-translating `unkernel`'s wasm64 Linux kernel into standalone native Go/Plan 9 assembly (`goccy/go-linux` + `goccy/linuxwasm2go`, 802★ — 23 ms boot, 2–3 ms restore, dual `arm64`/`amd64`, verified `BasicBlockJIT`, single 75 MB `CGO_ENABLED=0` binary with `//go:embed` OCI image), standalone C#/NativeAOT (`guitarrapc/cs-linux` + `guitarrapc/linuxwasm2cs`, 107★ — verified x64/arm64 `BasicBlockJIT` + opt-in zero-KVM arm64 Linux `CSLINUX_DIRECT=1` seccomp-signal host-CPU lane matching Docker within ~14% on shell loops), or .NET CoreCLR/NativeAOT CIL (`mayuki/Rulidot`, 83★ — bundles `Rilica` LLVM-bitcode-to-CIL Linux 7.4 assemblies *and* includes `Rulidot.Runtime` Wasm-to-CIL compiler directly loading/running `vmlinux`/`vmlinux32.wasm` kernels; 41–50 ms warm boot, 13 ms restore, 23,838 req/s Redis SET, 28.0 s `.NET SDK 10` full build).
   - **AOT Static C / Zero-JIT Native Compilation:** `benoitc/unkernel_beam` (`wasm2nif` AOT C11 NIF on Erlang/OTP 29: 137–138 ms cold boot, 33–34 ms restore, zero runtime JIT/RWX mappings) and `SbinFZ/app-os-vm` (`wasm2c` + hand-written ARM64 assembly coroutine switcher `uk_co_switch`: 157 ms boot to Debian 13 natively on iOS with zero WebView/JIT).
   - **NOMMU Native-Wasm Userland & Hybrid NOMMU+JIT:** `tombl/linux` + `tombl/distro` (`lowland`, SMP Linux 7.1.5 `arch/wasm` NOMMU) and `SiliconState/WASM_Spindle` (full Chrome coding workbench with BusyBox, CPython 3.14, QuickJS-NG, Git 2.56.1 in **19.94 MB** unpacked, 94 ms median command latency) trade unmodified ELF compatibility for dramatic size reductions and native Wasm user-code speed; `Pogo-Bash/rvwasm` bridges both worlds on patched `joelseverin/linux-wasm` NOMMU by running KDE Plasma 6.3.6 / Qt 6.8.2 natively as Wasm while executing unmodified Debian `riscv64` ELF binaries (Firefox ESR, Chromium, Konsole, `apt-get`) via its `rv` riscv64→Wasm JIT (4.5×–8.3× faster than QEMU TCG).
   - **Serverless Edge (Cloudflare Durable Objects):** `acoyfellow/spore` (`core-tiny.wasm` shrunk to **1.702 MiB gzip-9**, 5.86 ms V8 compile, ~21 ms boot), `nyacg/computer-made-of-pages` (100 GB sparse ext4 paged in R2, 53 ms disk-only live forks), and `southpolesteve/computerplease` (SSH-keyed DO + SQLite swap).
   - **Non-Linux Real OS Kernels on Wasm:** FreeBSD 16-CURRENT (`stass/freebsd-unkernel`), NetBSD / OpenBSD / Zircon (`tsirysndr/unkernel`), Apple XNU (`LakoMoor/xnu-unkernel`, `Yhozen/unxnu`, `lucasgelfond/xnu-metal-unkernel`), Plan 9 / 9front (`burk3/9tab`), Android 13–17 LineageOS (`Aditya1404Sal/wasmdroid`, `PycKamil/undroid`), and bare-metal Rust Linux-ABI kernel (`netoneko/akuma`).
3. **Critical Dual-Licensing Reality:** Nearly all Track A1 hosts/SDKs are permissively licensed (**MIT**, **Apache-2.0**, or **BSD-2-Clause**), while the compiled Linux kernel artifact (`unkernel.wasm`, `smp.wasm`, `roomette.wasm`, `vmlinux`, and AOT-translated derivatives `goccy/linuxwasm2go`, `guitarrapc/linuxwasm2cs`, and `Rulidot`'s `unkernel.cil.dll`) is **GPL-2.0-only** (and `kwemu` / `Rulidot`'s `kernel/cpu/` are **GPL-2.0-or-later**). XNU ports mix **APSL-2.0** (XNU) with **GPL-2.0-or-later** (`kwemu`), which prevents redistributing combined XNU+kwemu binaries in some builds (explicitly noted by `tsirysndr/unkernel-assets`). Embedders distributing bundled kernels, statically linked translated-kernel binaries, or live-RAM snapshots (`.ukram` / `KWSNAP1`) must comply with corresponding source obligations.

---

## Master Comparison Matrix (All 46 Track A1 Projects)

| # | Project (Repo) | Sub-tier | Stars | Last Commit | Primary Lang | Host / Kernel License | Kernel & Guest Arch | Native ELF / Binaries? | Host Runtime(s) | Cold / Warm / Fork Latency (Cited) | Min Engine + Image Size |
|---:|---|---|---:|---|---|---|---|---|---|---|---|
| 1 | `pithings/unkernel` | A1.1 | 7,792 | 2026-12-25 | TS / Zig / C | MIT (SDK/web) + **GPL-2.0-only** (Linux) / **GPL-2.0-or-later** (`kwemu`) | Linux 7.4 (`arch/wasm` Sv48), `aarch64` | Yes (unmodified `aarch64` ELF) | Node 24.20+, Chrome 137+, Firefox 153+, Safari 27+ (JSPI) | ~70 ms to `/init`; ~300 ms Alpine prompt; ~57 µs `fork+exit+wait` | `unkernel.wasm` 12.73 MiB (4.80 MiB gz) + `alpine.erofs` 3.86 MiB |
| 2 | `adrianliechti/roomette` | A1.1 | 11 | 2026-12-25 | Go / Asm / C | MIT (Go/browser host) + **GPL-2.0-only** (Linux) / GPL-2.0-or-later | Linux 7.4 (`arch/wasm` Sv48), **`aarch64` + `x86-64`** | Yes (both `arm64` & `amd64` ELF simultaneously!) | Native Go 1.27.4+ (zero cgo) + Chrome/Edge browser SDK | ~124 ms boot; 85 ns syscall; optional HVF/KVM direct accel | Embedded kernel+initrd +8.9 MiB (`roomette.wasm` 9.20 MiB) |
| 3 | `tidemarksh/tidemark` (`user` Light Machines) + `tidemarksh/kernel` | A1.1 | 22 / 1 | 2026-12-19 | Rust / TS | MIT OR Apache-2.0 (engine/SDK) + **GPL-2.0** (`third_party/linux`) | Linux (`third_party/linux/arch/wasm`), **x86-64, Arm64, RISC-V64** | Yes (unmodified x86-64/i386/arm64/riscv64 ELF + Docker) | Chrome/Edge (JSPI + COOP/COEP), Node.js, Wasmtime tool | 23–27 s Debian 13 cloud image (faster than 37 s KVM / 75 s TCG); Suspend/Pause | Custom build (`cargo xtask linux`, no GitHub release assets yet) |
| 4 | `zyx-tw/cabin` | A1.1 | 0 | 2026-12-10 | TS / C | MIT (SDK) + **GPL-2.0** (kernel/images) | Linux 7.3 (`unkernel` fork + netfilter/cgroups/LVM/systemd), `aarch64` | Yes (`aarch64` ELF, Docker, k3s, systemd) | Node 24+, Chrome/Edge/Firefox/Safari (JSPI) | ~1.2 s warm Chromium boot; ~40 s k3s Ready | `unkernel.wasm` 23.11 MiB (8.79 MiB gz) + `alpine.erofs` 3.86 MiB / `debian-docker.erofs` 151.43 MiB |
| 5 | `JeremySu0818/unkernel` (`x86-exp`) | A1.1 | 1 | 2026-12-04 | Zig / TS / C | MIT (SDK) + **GPL-2.0** (kernel/kwemu) | Linux 7.x (`unkernel` fork), **`x86-64` / `i386`** + `aarch64` | Yes (native `x86-64`/`i386` ELF via x86-to-Wasm JIT v2) | Node 24+, JSPI browsers | Comparable to `unkernel`; JIT v2 module chaining | Source build (~13 MiB class bundle) |
| 6 | `gxjones/skyline` | A1.1 | 0 | 2026-12-07 | C | MIT (`re_emu`) + **GPL-2.0-only** (`kernel/`) | Linux (`arch/wasm` wasm64 Sv48), `aarch64` | Yes (early subset: static/dynamic Alpine `sh`, musl) | Node.js (wasm64) | Early PoC (no published benchmarks) | Source build (`kernel.wasm`, no releases) |
| 7 | `joelseverin/linux-wasm` | A1.2 | 1,318 | 2026-05-14 | C / JS / Py | **GPL-2.0-only** (repo/patches) | Linux 7.0 (`arch/wasm` **NOMMU** `wasm32`/`wasm64`) | **No** (Wasm `.wasm` `-fPIC` binfmt only) | Browser (Web Workers + SAB) | Sub-second BusyBox boot (experimental) | Source build (no GitHub releases) |
| 8 | `tombl/linux` + `tombl/distro` (`lowland`) | A1.2 | 182 / 13 | 2026-12-26 | C / TS / Nix | **GPL-2.0 WITH Linux-syscall-note** (`linux`) + MIT (`distro`/`lowland`) | Linux 7.1.5 (`arch/wasm` **NOMMU** SMP up to 64 CPUs) | **No** (Wasm-compiled musl/BusyBox/Rust/Go/exnref binaries) | Node 24.15+, Chrome/Edge 137+, Firefox 131+, Safari 27.0+ | Fast SMP NOMMU boot (no CPU emulation overhead) | Single npm `lowland` pkg + EROFS images (built via Nix) |
| 9 | `SiliconState/WASM_Spindle` | A1.2 | 0 | 2026-12-21 | Rust / JS | MIT (`spindle`/`dext-engine`) + **GPL-2.0** (`tombl/linux` 7.1.5 kernel) | Linux 7.1.5 (`arch/wasm` **NOMMU** `wasm32`) | **No** (curated static `wasm32` toolchain + R1 SHA-256 allowlist) | Chrome 153+ MV3 Extension | 0.64–1.52 s cold boot; **94 ms** p50 cmd; `< 2 ms` SQLite tools | **19.94 MB unpacked** (`18.87 MB` ZIP incl. kernel + Python 3.14 + Git + QuickJS) |
| 10 | `okuoku/wasmlinux-project` + `okuoku/lkl-wasm` | A1.2 | 94 / 25 | 2024-10-20 | CMake / C / C++20 | **GPL-2.0** (LKL Linux 6.1.0); runner unlicensed | Linux 6.1.0 **LKL** (`arch/lkl`) compiled to `wasm32` | **No** (patched musl + BusyBox Wasm binaries) | Browser (Emscripten) or native C++20 + `libuv` | PoC prototype (unbenchmarked) | Source build (no releases) |
| 11 | `Aditya1404Sal/wasmdroid` | A1.3 | 2,530 | 2026-12-25 | Go / JS / C | MIT (app) + BSD-3/ISC (relay) + **GPL-2.0** (`unkernel` kernel) | Android 15/16/17 (LineageOS 22–24) on Wasm Linux + binder/BPF, `aarch64` | Yes (unmodified Android `arm64-v8a` APKs & ELF) | Chrome/Edge/Firefox/Opera (desktop & Android; no iOS) | ~1 min cold; **~2.6 s** snapshot restore | ~400 MB initial download (~200 MB snap + 750–850 MB sys img) |
| 12 | `PycKamil/undroid` | A1.3 | 75 | 2026-12-02 | Shell / JS | MIT (web/scripts) + **GPL-2.0-only** (kernel patches) + MPL-2.0 (`wland`) | Android 13 (LineageOS 20) on Wasm Linux, `aarch64` | Yes (64-bit `arm64` APKs) | Chrome/Edge/Firefox/Safari (WebGL2 + COOP/COEP) | Browser boot from preboot data template | Local build (`kernel.wasm` + Waydroid `system.img`/`vendor.img`) |
| 13 | `stass/freebsd-unkernel` | A1.3 | 27 | 2026-12-04 | TS / Shell / C | BSD-2-Clause (new code) + **GPL-2.0-or-later** (`kwemu` linked -> built kernel GPL) | **FreeBSD 16-CURRENT** (`sys/wasm` wasm64->wasm32), `arm64` | Yes (unmodified FreeBSD/arm64 ELF + `pkg`) | Node.js, JSPI browsers (no COOP/COEP needed for UP) | **~2.5 s** instant-boot snapshot | ~4 MB stripped kernel + ~52 MB `minimal.uzip` + ~9.4 MiB instant snap |
| 14 | `tsirysndr/unkernel` + `tsirysndr/unkernel-assets` | A1.3 | 3 / 4 | 2026-12-22 | TS / Shell / Rust | MIT (`unkernel-assets`/SDK) + **GPL-2.0** (Linux/kwemu) + BSD/Apache (Net/Free/OpenBSD/Zircon) | **Linux+ZFS, NetBSD, FreeBSD, OpenBSD, Zircon** (+ XNU build), `aarch64` | Yes (unmodified arm64 ELF per OS) | Bun CLI, Rust/Wasmtime (`unkernel-native`), patched `workerd`, Node | Automated boot-tested nightly builds | `openbsd.wasm` 2.00 MiB (0.66 gz), `zircon.wasm` 2.56 MiB, `freebsd.wasm` 4.13 MiB, `unkernel.wasm` (ZFS) 18.08 MiB, `netbsd.wasm` 24.25 MiB |
| 15 | `LakoMoor/xnu-unkernel` | A1.3 | 8 | 2026-12-02 | Python / C / JS | BSD-2-Clause (scripts/host) + **APSL-2.0** (XNU) + GPL-2.0-or-later (`kwemu`) | **Apple XNU 12377.121.6** (wasm64), Darwin `arm64` | Yes (Darwin `arm64` Mach-O: zsh, bash, busybox) | Node 24+, JSPI + memory64 browsers | Interactive zsh boot (sub-second class) | `xnu-unkernel-node.tar.gz` **5.14 MiB** (v0.1.1 release) |
| 16 | `Yhozen/unxnu` | A1.3 | 0 | 2026-12-02 | C / JS | **APSL-2.0** (XNU) + BSD-2-Clause + MIT (desktop/LVGL) + GPL-2.0-or-later (`kwemu`/Doom) | **Apple XNU 12377.121.6** (wasm64), **universal `arm64` + `x86-64`** Mach-O | Yes (arm64 + x86-64 fat Mach-O, `arch -x86_64`, Doom, LVGL desktop) | Node 22+ (JSPI), Chromium 156 (COOP/COEP) | **0.33 s** headless zsh; **0.52–0.80 s** warm Chromium; 1.79–2.02 s desktop | `xnu-x86.wasm` 11.38 MB (3.41 MB gz) + `rootfs` 33.31 MB (15.45 MB gz) |
| 17 | `lucasgelfond/xnu-metal-unkernel` | A1.3 | 141 | 2026-12-05 | JS / C | MIT (glue) + **APSL-2.0** (XNU) + **GPL-2.0-or-later** (`kwemu`) + **AGPL-3.0-only** (`AirWgsl`) | **Apple XNU** (wasm) + Metal->WebGPU (`AirWgsl`), macOS 26.6 `arm64` | Yes (user-supplied macOS 26.6 image; Apple EULA caveat!) | Chrome (WebGPU + JSPI) | Slow/WIP (demo GIF sped up 7x) | User builds image locally on macOS (no closed Apple bits in repo) |
| 18 | `burk3/9tab` | A1.3 | 4 | 2026-12-01 | C / JS | MIT (9front + host) + **GPL-2.0-or-later** (`kwemu` -> built kernel GPL) | **9front (Plan 9)** (wasm64->wasm32), `arm64` | Yes (unmodified 9front `arm64` binaries: rio, 9P, factotum, rcpu) | Node.js, Chrome/Edge/Firefox (JSPI + EH; no memory64 needed) | Sub-second Plan 9 node boot; multi-tab grid | Built from source (`9tab.wasm` + `root.tar.gz`) |
| 19 | `netoneko/akuma` (`akuma-kernel-wasm`) | A1.3 | 8 | 2026-12-26 | Rust (`no_std`) | BSD-2-Clause (`akuma-kernel-wasm-core`) + **GPL-2.0-or-later** (`akuma-kernel-wasm` links `kwemu`) | **Akuma OS** (custom Rust kernel, ~140 Linux syscalls, Sv48), `aarch64` | Yes (unmodified Alpine `aarch64` static/dynamic ELF: `busybox`, `apk`, `curl`) | Node 24+, Chrome/Edge 133+, Firefox 134+ (memory64) | ~11 M guest insns/s (`apk update` 17 s with JIT) | Custom Rust cdylib + ustar rootfs archive |
| 20 | **`Aditya1404Sal/wasmkernel`** *(Anchor)* | A1.4 | 76 | 2026-12-25 | Rust | **MIT** (crates) + **GPL-2.0-only** (`kernel/patches` & kernel set) | Linux 7.x (`unkernel` Set R), `aarch64` (1–16 CPUs) | Yes (`aarch64` Alpine + `apk`) | Native Rust / **Wasmtime 48** (macOS arm64, Linux arm64/x86_64; opt-in macOS HVF native lane) | **0.23–0.37 s** base build; **24–25 ms** warm `open`; **34–36 ms** live `fork` (9–10 ms pause); **3.0–4.6 ms** `true` | `smp.wasm` **11.99 MiB** + `alpine.erofs` **3.86 MiB** (16 MB set); 24 MB `.cwasm` cache; **48–100 MiB RSS** |
| 21 | `NJannasch/unkernel-rs` | A1.4 | 36 | 2026-12-26 | Rust / Py | **MIT OR Apache-2.0** (host/SDK) + **GPL-2.0-only** (downloaded `unkernel.wasm`) | Linux 7.3.4+ (`unkernel` SMP delta), FreeBSD/OpenBSD/x86_64 via `--bundle`, `aarch64` (1–16 vCPUs) | Yes (`aarch64` Alpine/Debian/OCI images + FreeBSD/OpenBSD) | Native Rust / **Wasmtime 48** (**Linux, macOS, Windows**), Python `pip`, CLI, MCP (`wrap-mcp`) | **~185 ms** warm boot (64 MiB) / 254–315 ms Alpine; **~40 ms** `vm.fork()` / `.ukram` / `KWSNAP1` restore; **`< 1 ms`** `VmPool::acquire()` | **15 MiB** native binary (5.6–6.7 MiB tar.gz; **5.9 MiB** Python wheel); **51–73 MiB RSS** |
| 22 | `benoitc/unkernel_beam` | A1.4 | 75 | 2026-12-15 | Erlang / C | **Apache-2.0** (host) + **GPL-2.0** (`unkernel.wasm` / FreeBSD) | Linux 7.3.8+ (`unkernel`) & **FreeBSD 16-CURRENT**, `aarch64` | Yes (`aarch64` Alpine/Debian/FreeBSD ELF) | **Erlang/OTP 29 BEAM**: `erlang_wasm` (pure Erlang), `erlang_wasmtime` (Wasmtime 51 NIF), **`wasm2nif` (AOT C11 NIF)** | `nif`: **137–138 ms** cold / **33–34 ms** restore; `wasmtime`: 565–892 ms; `wasm`: 2.1–4.1 s | 17.5–19.5 MiB prebuilt OTP29 archive; **125–154 MiB** peak RSS (`nif`, 64–512 MiB guest) |
| 23 | `SbinFZ/app-os-vm` (`UnkernelDebian`) | A1.4 | 7 | 2026-12-01 | Obj-C / C / Asm | **MIT** (app) + **GPL-2.0-only** (`unkernel.wasm` transpiled via `wasm2c`) | Linux 7.3.4+ (`unkernel`), Debian 13 `arm64` | Yes (unmodified Debian 13 `arm64` ELF) | **Native iOS 16+ / iPadOS Mach-O** (`wasm2c` static C + `uk_co_switch` ARM64 coroutines; zero WebView/JIT) | **157 ms** kernel boot to Debian 13 shell on iPhone 15 Pro Max | `libunkernel.a` (8 `wasm2c` C shards) + `debian.erofs` 74 MiB |
| 24 | `r33drichards/unkernel-shell-sdk` | A1.4 | 0 | 2026-11-29 | Rust / UniFFI | **MIT** (SDK) + `unkernel` dual license | Linux 7.x (`unkernel`), `aarch64` + read-only `/nix/store` | Yes (`aarch64` Bash + Nixpkgs closures) | Rust + UniFFI (Python/Swift/Kotlin) supervising local Node 24+ | Node `unkernel` boot + checkpoint/restore of live Bash PTY | Thin Rust/UniFFI wrapper over Node `unkernel` (128 MiB guest) |
| 25 | `nautrahq/nautra-linux` | A1.4 | 0 | 2026-12-13 | Almide / Rust | **MIT OR Apache-2.0** + **GPL-2.0-only** (fetched `unkernel.wasm`) | Linux 7.x (`unkernel`), `aarch64` | Yes (`aarch64` Linux images) | Almide + Rust native host (Wasmtime, zero hypervisor/root/daemon) | 12 µs disk read; instant checkpoint `pipe`/`join` restore | Embedded inside `nautra` binary + cached kernel |
| 26 | `adrianliechti/timmy` | A1.4 | 3 | 2026-12-25 | Go | **No LICENSE file in repo** (embeds MIT `roomette` + GPL-2.0-only Linux + Alpine/BuildKit/crun) | Linux 7.4 (`roomette`), **`arm64` + `amd64`** OCI images | Yes (unmodified `linux/arm64` & `linux/amd64` Docker images + BuildKit) | Single Go binary on **macOS, Windows, Linux** (amd64 & arm64) | **0.40 s** `timmy run --rm alpine true` (1 CPU), 0.47 s (2 CPU) | **37.85–38.59 MiB** compressed single-binary release (all-in-one!) |
| 27 | `fzakaria/tabc` | A1.4 | 563 | 2026-12-09 | Go / TS | **MIT** (`tabc`) + **GPL-2.0** (`unkernel`) | Linux 7.3 (`unkernel`), `aarch64` OCI containers | Yes (unmodified `linux/arm64` OCI images + `tocker compose`) | Go supervisor + headless/visible Chromium tab (**Linux, macOS, Windows**) | ~1 s `tabc restore` from `tabc park` live memory snapshot | **13.86–14.34 MiB** compressed `tabc` release (+ system Chrome/Chromium) |
| 28 | `taeold/unoci` | A1.4 | 69 | 2026-12-13 | JS / Rust | **MIT** (`cli/package.json`, no root LICENSE) + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `linux/arm64` OCI -> EROFS | Yes (unmodified `linux/arm64` Docker/Compose stacks) | Node 24.20+, Bun 1.3+, JSPI browsers, CF Workers proxy | `nats` 2.5 s, `nginx` 2.7 s, `redis` 3.2 s, `postgres` 3.5 s warm (43 s cold) | Lazy HTTP 206 Range EROFS (<5% read on cold Python boot) |
| 29 | `OskarLebuda/untainer` | A1.4 | 59 | 2026-12-18 | TS | **MIT** (`untainer`) + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `aarch64` lazy EROFS micro-images | Yes (`linux/arm64` OCI images) | Node 24.20+, Web browsers (Web Worker) | Sub-second kernel + lazy chunk-on-demand start | Static chunked EROFS micro-images + `unkernel` npm pkg |
| 30 | `taeold/undocker` | A1.4 | 42 | 2026-11-22 | JS | **MIT** (`package.json`/README, no root LICENSE) + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `linux/arm64` OCI layers | Yes (`linux/arm64` OCI via `overlayfs` + `unshare` + `chroot`) | Browser tab (JSPI) | Browser `unkernel` boot + layer gunzip over 9P | Static Vite web bundle + `unkernel` + mirrored starter images |
| 31 | `nyacg/computer-made-of-pages` | A1.4 | 100 | 2026-12-08 | TS | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`, `jit: false`), `aarch64` Alpine | Yes (`aarch64` Alpine + even `workerd` glibc!) | Cloudflare Durable Objects (`workerd` + R2 + SQLite) | 3.1–3.8 s prod cold boot (0.13–0.3 s local); **53 ms** DO disk fork; 0.1–0.3 s warm hook | 64 MiB guest RAM; 100 GB sparse ext4 = 45–165 non-zero 64 KiB R2 pages |
| 32 | `acoyfellow/spore` | A1.4 | 46 | 2026-12-24 | JS / TS | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.3.4+ (`unkernel` + custom **`core-tiny.wasm`**), `aarch64` | Yes (static `aarch64-linux-musl` + Alpine/R2 `/opt/spore` tools) | Cloudflare Durable Objects (`workerd` + SQLite + R2) | **~21 ms** DO boot; **5.86 ms** V8 compile / **4 ms** sidecar startup (`core-tiny.wasm`) | **`core-tiny.wasm` 1.702 MiB gzip-9** (4.99 MiB raw); ~4.96–8.1 MiB Worker gzip |
| 33 | `southpolesteve/computerplease` | A1.4 | 38 | 2026-12-01 | TS / Go | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel` + `CONFIG_SWAP`/`ZSWAP`/`ZRAM`), `aarch64` Alpine | Yes (`aarch64` Alpine + dropbear + bash + codex + bwrap) | Cloudflare Durable Objects + Spectrum TCP :22 | Pioneer DO `unkernel` boot + SQLite hibernation | 64 MiB guest RAM + 128 MiB SQLite swap + 128 MiB SQLite ext4 disk |
| 34 | `NotASithLord/peerd` | A1.4 | 439 | 2026-12-13 | JS | **Apache-2.0** + vendored `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `aarch64` | Yes (`aarch64` Alpine inside browser WebVM) | Chrome MV3 (WebVMs Chromium-only; Firefox for Notebooks/Apps) | Browser `unkernel` WebVM boot in dedicated worker heap | Vendored `unkernel` pinned by SHA-256 in `vendor.lock.json` |
| 35 | `gregbell/unlab` | A1.4 | 186 | 2026-12-09 | TS / C | **MIT** + custom-built `unkernel` (`GPL-2.0-only`) | Linux 7.x (custom `unlab` kernel config), `aarch64` Alpine/Debian | Yes (`aarch64` Alpine/Debian/Lab with `tcpdump`, `nginx`, `strace`) | Browser tab (up to 16 VMs + 8 L2 switches) + `unlab.run` CLI/MCP | Browser boot; ~10 s/GiB disk checkpoint | 256 MiB/VM default; **16 idle Alpine VMs ≈ 1.2 GiB total browser RAM** |
| 36 | `aravind-manoj/BrowserLinux` | A1.4 | 112 | 2026-12-05 | TS | **MIT** + `unkernel` releases (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel` releases), `aarch64` Alpine/Debian | Yes (`aarch64` Alpine/Debian + GPU/WebUSB/WebSerial/Tailscale) | Chrome 137+ MV3 Side Panel Extension | Browser `unkernel` boot + on-demand RAM snapshot suspend/resume | **1.47 MiB** extension ZIP (`v0.1.2`); kernels/images downloaded to Chrome profile |
| 37 | `lukeed/cryosleep` | A1.4 | 19 | 2026-12-01 | TS | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `aarch64` Alpine/Debian | Yes (`aarch64` Alpine/Debian) | JSPI browsers, Node, Bun (`bunx cryosleep`) | Live freeze/resume over URL `#fragment` (`age` encrypted) | **~5 MB** idle Alpine encrypted pod |
| 38 | `jauntsh/jaunt` (`denyszhak/jaunt`) | A1.4 | 15 | 2026-12-06 | TS | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `aarch64` Alpine/Base | Yes (`aarch64` Alpine/Base, preserves PIDs & memory) | Node 24+, JSPI browsers, S3 + Postgres/SQLite server | **0.70 s** restore (256 MiB idle) / **1.23 s** (1 GiB idle) incl. 100 Mbit/s download | **4.15–4.74 MiB** first upload; **381–534 KiB** incremental repeat upload |
| 39 | `benoitpetit/bocal` | A1.4 | 9 | 2026-12-25 | TS / Go | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `aarch64` Alpine | Yes (`aarch64` Alpine) | Local daemon + CLI + stdio MCP (Linux x86_64 ref, macOS arm64) | Local daemon `unkernel` boot | Separate `bocal-unkernel-aarch64-v1` guest image release |
| 40 | `xbtoshi/unkernel-box` | A1.4 | 5 | 2026-12-04 | JS | **MIT** + `unkernel` (`MIT AND GPL-2.0-only`) | Linux 7.x (`unkernel`), `aarch64` Base/Alpine/Debian | Yes (`aarch64` ELF) | Node 24+ (CLI, stdio MCP `unkernel-mcp`, ESM SDK) | **~50 ms** (`< 100 ms`) claimed base shell boot | Thin ESM wrapper + `unkernel` npm pkg (RAM-only `/sandbox`) |
| 41 | `meillaya/armory` | A1.4 | 0 | 2026-12-06 | JS / Rust / C | **MIT OR Apache-2.0** (host/CLI) + **GPL-2.0** (`kwtrace.wasm` kernel) | Linux 7.x (`unkernel` + `kwtrace.c` syscall tap/fault gate), `aarch64` | Yes (`aarch64` Alpine/Debian ELF) | Node 24+, JSPI browsers (Web Workers + OPFS), native Rust (`wasmtime 51`) | 328–452 ms for 8 restores; 4-machine cluster replay in 1.2 s; 200 chaos branches in 9.0 s | `kwtrace.wasm` **14.46 MiB** (`v0.7.0`); 256 KiB content-addressed gzip chunks (delta = few KiB) |
| 42 | `goccy/go-linux` + `goccy/linuxwasm2go` | A1.4 | 802 / 2 | 2026-12-26 | Go / Plan 9 Asm | **MIT** (`go-linux` host) + **GPL-2.0-only** (`linuxwasm2go` kernel) | Linux 7.3.8 (`unkernel` wasm64 -> `wasm2go`), **`arm64` + `amd64`** | Yes (unmodified `linux/arm64` & `linux/amd64` ELF + OCI) | Pure Go 1.25.12+ (`CGO_ENABLED=0`, zero Wasm runtime): macOS, Linux, Windows (partial) | **23 ms** base boot / **50 ms** OCI / **2–3 ms** restore (M5); **46 ms** Postgres restore; **0.9 ms** exec | Standalone `golinux` **25.2–26.9 MB** gz (Linux/macOS), **41.4–47.0 MB** zip (Win); 75 MB w/ embedded Alpine; **107.2 MiB** Redis RSS |
| 43 | `guitarrapc/cs-linux` + `guitarrapc/linuxwasm2cs` | A1.4 | 107 / 2 | 2026-12-25 | C# / Shell | **MIT** (`cs-linux` host) + **GPL-2.0-only** (`LinuxWasm2Cs` kernel) | Linux 7.3.8 (`unkernel` wasm64 UP+SMP -> `wasm2cs`), `arm64` | Yes (unmodified `linux/arm64` ELF, OCI, Wayland/Android viewer) | .NET 11 / NativeAOT: Linux, macOS, Windows (x64 & arm64); opt-in arm64 `CSLINUX_DIRECT=1` (zero KVM) / `--hypervisor` | **13 ms** template / **70–80 ms** warm boot; **16.7–48.9 ms** restore; **1.1–5.4 ms** exec; **1.6 s** 1M loop (`DIRECT=1` vs 1.4 s Docker) | Standalone `cslinux` **25.3–28.3 MB** archive (~44 MB bin); `LinuxWasm2Cs` **120.0 MB** nupkg; **300.8–430.8 MiB** Redis RSS |
| 44 | `mayuki/Rulidot` | A1.4 | 83 | 2026-12-25 | C# | **MIT** (host/CLI/`Rulidot.Runtime`) + **GPL-2.0-only** (`kernel/` CIL) + **GPL-2.0-or-later** (`kernel/cpu/`) | Linux 7.4 (`unkernel` via `Rilica` LLVM->CIL + **`Rulidot.Runtime` Wasm->CIL** for `vmlinux`/`vmlinux32.wasm`), `aarch64` | Yes (unmodified `linux/arm64` ELF, OCI, Aspire, Testcontainers, Avalonia/WPF Wayland) | .NET 10+ / NativeAOT: Linux (x64/arm64), macOS (arm64), Windows (x64/arm64); opt-in `--hypervisor` | **41–50 ms** warm boot (AOT); **13 ms** restore; **0.45 ms** exec; **83 ms** CLI Alpine; **23,838 req/s** Redis SET; **28.0 s** .NET SDK build | Standalone `rulidot` **20.2–23.7 MB** / `rulic` **21.7–25.4 MB**; `Rulidot.Kernel` **15.65 MB** nupkg; `Rulidot.Runtime` **115.6 KB**; **339.5 MiB** Redis RSS |
| 45 | `Pogo-Bash/rvwasm` | A1.2 | 6 | 2026-12-24 | C / JS | **GPL-2.0-or-later** (repo, relicensed 2026-10-12) + **GPL-2.0-only** (`linux-wasm` patches) + MIT (`vdec`/`vkwg`) | Patched `linux-wasm` (**NOMMU**), **Hybrid** (native Wasm Qt6/KDE + `riscv64` ELF via `rv` JIT) | **Yes (hybrid)** — unmodified Debian `riscv64` ELF (Firefox/Chromium/apt) + native Wasm KDE Plasma | Desktop Chrome/Edge/Brave (WebGL2/WebGPU + COOP/COEP + SAB; static HTTPS or Docker + `rvRelay`) | **866–912 ms** boot (vs 4,013 ms QEMU); CoreMark **8.3×**, `sha256` **6.0×**, `sort` **7.4×** faster than QEMU TCG | Source build (`docker/release.sh`); 1 MiB chunk-streamed OPFS disk (~5 GB free); **4–8 GiB** tab RAM w/ KDE |
| 46 | `michidk/sidebyside` | A1.4 | 189 | 2026-12-18 | TS | **MIT OR Apache-2.0** (`LICENSE-MIT`/`APACHE`) + `unkernel` (`MIT AND GPL-2.0-only`) + `wland` (MPL-2.0) | Linux 7.x (`unkernel@0.3.0-261211`), `aarch64` multi-VM nixpkgs browsers | Yes (unmodified nixpkgs `aarch64` Firefox, Firefox ESR, Chromium, Epiphany, NetSurf) | Static SPA in desktop browsers (`coi-serviceworker` COOP/COEP + SAB + Wisp relay) | **52.0 s** cold incognito Chromium (1–3 min 3 browsers); **~20 s** saved VM resume; **2.523 s** Wasm zstd decode (4.37× JS) | ~800 MiB first download (shared Cache Storage); **~2 GiB RAM/VM** (6 GiB for 3); snaps **333–697 MB**/browser |

---

## Detailed Project Evaluations

### Sub-tier A1.1 — Real-MMU Linux-to-Wasm Kernel Engines (Unmodified Native ELF Userland)

#### 1. `pithings/unkernel`
- **Metadata:**
  - **Repo URL:** https://github.com/pithings/unkernel
  - **Local Clone Path:** `repos/a1/pithings__unkernel`
  - **Stars / Last Commit:** 7,792★ | `0e61fec` (2026-12-25)
  - **License:** Dual/mixed — **GPL-2.0-or-later** root (`LICENSE`), **GPL-2.0-only** for Linux 7.4 kernel patches & `kernel/tools/fake-llvm`, **Apache-2.0 WITH LLVM-exception** for `kernel/patches/llvm`, **MIT** (`LICENSE-MIT`) for JavaScript SDK & web app (`js/`, `web/`). Published npm package `unkernel` (`package.json`) declares **`MIT AND GPL-2.0-only`** because it bundles `unkernel.wasm` + static BusyBox.
  - **Primary Language / Embeddability:** TypeScript, Zig 0.16 (`kwemu`), C (Linux `arch/wasm`). Embeddable via zero-dependency npm package `unkernel` (`unkernel/node`, `unkernel/web`, `.d.mts`), CLI (`npx unkernel`), Web Worker API, and browser desktop (`unkernel.dev`).
- **Constraint 1 — Performance (citing `README.md`, `package.json`, `kernel/README.md`):**
  - **Boot latency:** Kernel reaches `/init` in **~70 ms**; Alpine prompt appears in **~0.3 s** after `node` launches. `worker: true` adds ~150 ms startup for worker thread creation, then identical runtime speed.
  - **Syscalls & Fork (measured 2026-11-14 under Node, `assets/performance.svg`):** `getppid` **172 ns** (vs 110 ns native, 320 ns qemu-user, 1,662 ns qemu-system); 64-byte `read(/dev/zero)` **172 ns** (vs 161 ns native, 2,247 ns qemu-system); pipe write+read **482 ns** (vs 417 ns native, 7,256 ns qemu-system); **`fork + exit + wait` 57 µs** (faster than 73 µs native, vs 1,178 µs qemu-system!).
  - **Single-command overhead:** Warm `exec()` round-trip **~2.5 ms** under Node (both inline and worker modes, measured 2026-12-01).
  - **Snapshot / Restore:** Live whole-VM `vm.snapshot()` / `createKernel({ restore })` in `KWSNAP1` format (supports `forkDisks: true` in-memory `CowDisk` branching and detachable PTYs).
  - **CPU Execution Model & JIT:** Kernel runs natively as lowered 32-bit-memory Wasm (compiled from wasm64 via Binaryen 134 `wasm-opt`). User space (`aarch64`) runs on **`kwemu`** (Zig): tier-1 decoded-op interpreter (**250–300 MIPS** integer under Node, 2026-11-17) + tier-2 **AArch64-to-Wasm JIT** (1.6×–2.3× speedup: ash loop 2.5 s vs 4.0 s, `seq 100000 | sort -r` 3.1 s vs 7.1 s, `gzip|gunzip` 3.5 s vs 6.5 s; OpenSSL AES-128-GCM **~100 MB/s**, SHA-256 **~160 MB/s** via Wasm SIMD). Cold startup code (`npm`, `apk search` 0.8 s, `apk add python3` 3.4 s) and FP/AdvSIMD floats stay on interpreter.
  - **SMP & Concurrency:** Up to **`MAX_CPUS = 16`** (`cpus: 4` delivers ~3× parallel speedup; bundled kernel ships UP-to-SMP binary patch). Requires JSPI (`WebAssembly.Suspending`) for kernel task switches; in browsers, SMP/workers require COOP/COEP (`SharedArrayBuffer`). Multiple kernels on one JS thread time-slice; `worker: true` runs parallel worker threads.
  - **FS I/O Model:** Paravirtual `kwblk` (EROFS read-only distro + persistent ext4 `kwdata` overlay via local file, HTTP 206 Range, OPFS, or IndexedDB) + 9P over `kwvsock` (`cache=readahead,metatimeout=1000`, so host edits take up to 1 s to appear).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Real Linux 7.4 Kernel + Real Sv48 MMU)**.
  - **Guest OS & Arch:** Unmodified **`aarch64` (`linux/arm64`)** ARMv8.0-A + FP/AdvSIMD/AES/PMULL/SHA1-3/JSCVT/CRC32/LSE/DotProd/RCpc. Ships Alpine 3.24 and Debian 13 images; boots Ubuntu 26.10 with `systemd` to `multi-user.target`; supports x86-64/i386 via guest `box64`/`qemu-user`.
  - **POSIX & Syscall Completeness:** Real Linux `fork()` (CoW), `mmap()`, signals, pthreads, `epoll`, `/proc`, ext4, overlayfs, tmpfs, loop, FUSE, 9P, cgroups, namespaces, `userfaultfd`, `fanotify`, TUN, `AF_VSOCK`, `/dev/shm` zero-copy, `/dev/fb0`, `evdev`, ALSA, V4L2 camera, virtio-gpu (Mesa virgl -> WebGL2, Vulkan -> WebGPU via `kwvk-naga.wasm`, VA-API -> WebCodecs), Web Serial/Bluetooth/USB, and built-in JS Tailscale/DERP VPN. Missing: IPv6, hardware breakpoints/watchpoints, full Wisp half-close (`SHUT_WR`).
  - **Real Workloads:** `sh`/`bash`, `python3`, `node`/`npm` (shims or native install; `node --version` shim download 14 s), `git`, `gcc`/`rustc`, local HTTP/WebSocket servers (`vm.fetch()`/`websocketOver()` over vsock without network), Firefox/Chromium/Zed/Xfce Wayland apps via `wland`, `llama.cpp`/Ollama on WebGPU.
  - **Supported Hosts:** Node.js >= 24.20 (unprivileged Pod, macOS, Linux, Windows); Chrome/Edge 137+ (desktop & Android), Firefox 153+, Safari 27+ / iOS 27+. Browser SMP/workers require COOP+COEP (`SharedArrayBuffer`); single-CPU inline runs without COOP/COEP.
- **Constraint 3 — Footprint & Resource Consumption (verified via `gh release view v0.3.0-261211-8c60aa6` + `README.md`):**
  - **Engine & Bundle Sizes:** `unkernel.wasm` (bundled UP + SMP patch + base initramfs + datadisk template) = **12.73 MiB** raw (**4.80 MiB gzip**); `unkernel-up.wasm` = **10.57 MiB** (3.86 MiB gz); `unkernel-smp.wasm` = **11.78 MiB** (4.11 MiB gz); `unkernel.tgz` npm pkg = **6.28 MiB**. Optional GPU add-ons loaded on demand: `virgl.wasm` 0.47 MiB (0.18 MiB gz), `kwvk-naga.wasm` 1.41 MiB (0.44 MiB gz).
  - **Minimum Bootable Image:** Base BusyBox shell = **0 B** extra (embedded in `unkernel.wasm`); Alpine 3.24 (`alpine.erofs`) = **3.86 MiB** (`4,046,848 B`); Debian 13 (`debian.erofs`) = **74.19 MiB** (`77,791,232 B`). Browser page initial transfer ≈ **10 MB**.
  - **Idle RSS vs Reserved VM:** Default `memoryMiB = 2048` on Node; Alpine boots in as little as **48 MiB** guest RAM. **No memory balloon:** host pages fault in lazily on guest touch and stay pinned until VM stops (writing & deleting 700 MiB in `/tmp` leaves Node at ~900 MiB). Each additional SMP CPU adds **9 MiB** guest RAM (**24 MiB** once code cache grows). Measured peak Node RSS for 128 MiB Alpine guest ≈ **231.9 MiB** (cited in `unkernel-rs` bench).
  - **Snapshot Size:** Free pages & clean page cache excluded, yet scales with `memoryMiB` (metadata/page structs): idle base shell = **22 MiB** at 512 MiB RAM, **46 MiB** at 2 GiB, **76 MiB** at 4 GiB. `decodeSnapshot()` allocates full `ArrayBuffer` (counted in Node `arrayBuffers`).

---

#### 2. `adrianliechti/roomette`
- **Metadata:**
  - **Repo URL:** https://github.com/adrianliechti/roomette
  - **Local Clone Path:** `repos/a1/adrianliechti__roomette`
  - **Stars / Last Commit:** 11★ | `8ab16b9` (2026-12-25)
  - **License:** **MIT** (`LICENSE`) for the entire Go host, translators, and browser SDK; **GPL-2.0-only WITH Linux-syscall-note** for the embedded Linux 7.4 kernel (`bundle/LICENSE`), **GPL-2.0-or-later** for CPU adapter, **GPL-2.0** for BusyBox.
  - **Primary Language / Embeddability:** Pure Go (1.27.4+) + hand-written Go assembly (zero cgo, zero Wasmtime, zero helper process) + JavaScript browser SDK (`browser/`). Embeddable as Go module (`go get github.com/adrianliechti/roomette`) or static browser JS SDK (`browser/roomette.js`).
- **Constraint 1 — Performance (citing `README.md`, `accel/README.md`, `tools/kernel/README.md`):**
  - **Boot & Kernel Compilation:** Custom single-pass parallel Wasm-to-native compiler (`internal/kernel`) compiles `roomette.wasm` on all host cores at `Run` startup (leaving ~20 MiB temporary Go heap garbage freed before PID 1 starts). Guest boot takes **~124 ms** (117 ms without `CONFIG_MEMCG`) on 4-core x86-64; Linux hugepages (2 MiB) speed memory-heavy guests by ~20%.
  - **Syscall & Microbenchmarks:** Direct machine-code entry from compiled kernel into translated user code yields **`85 ns`** per syscall for ARM64 guests and **`88 ns`** for x86-64 guests on ARM64 host (`87 ns` with 4 CPUs); guest `clock_gettime` via custom ARM64/x86-64 vDSO takes **~85 ns** (vs ~300 ns syscall). Pipe ping-pong between 2 CPUs on 4-core Linux: **11 µs** median (using Linux futex + adaptive 200 µs spin-poll).
  - **Dual-ISA Dynamic Binary Translators (`internal/a64`, `internal/x64`):** Per-physical-page translation (shared across processes & across SMP CPUs via shared 128–256 MiB code cache; 7-ASID TLB cache per CPU with incremental 64-entry flush log). Rewrites AArch64 (with SVE 128-bit) and x86-64-v3/v4 (with AVX2/AVX-512) directly to host ARM64 or x86-64 machine code with strict x86 TSO memory ordering on ARM64 SMP hosts (verified by 200k-round litmus tests). On Apple M4, translated vs optional `hvf` accel (`accel/README.md`): `loop` 0.749 s vs 0.241 s, `sort` 0.168 s vs 0.072 s, `gzip` 0.198 s vs 0.071 s, `spawn x300` **0.014 s** (translated beats 0.024 s `hvf`!), `syscall x600k` **0.048 s** (translated beats 0.646 s `hvf` by 13×!). On Cortex-X925/Zen 5, pure software translation is ~1.4×–4.7× slower on compute and 10×–60× faster on syscalls than nested KVM!
  - **Optional Direct Execution (`Config.Accelerator`):** Automatically uses Apple Hypervisor.framework (if codesigned), Linux `/dev/kvm`, or Capybara OS for same-arch compute-heavy phases while switching back to software translation for syscall-heavy phases; falls back seamlessly to pure unprivileged translation (`accel.None`) whenever unavailable (unprivileged Pods, unsigned macOS, Windows, SMP, or >4 GiB RAM).
  - **I/O & Networking:** Standard `virtio-mmio` devices (`VIRTIO_F_EVENT_IDX`): **`virtio-net`** on gVisor TCP/IP stack achieves **~1.2 GiB/s download / 550 MiB/s upload** (up to 11 GiB/s 4-CPU upload on Apple M4); **`virtio-vsock`** **1.5–2.3 GiB/s**; **`virtio-fs`** **~1.2 GiB/s** cached read/write, 20 µs `stat`; **`virtio-blk`** with seekable zstd `zdisk` and sparse 4 KiB CoW overlays (overhead only on metadata flushes: 0.31 s vs 0.24 s for 200 fsyncs).
  - **SMP & Concurrency:** **1–16 vCPUs** (`CONFIG_SMP`), each on a host goroutine/OS thread. No snapshot/live-fork support (deliberately removed in `tools/kernel/README.md` step 3 to slim kernel).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Linux 7.4 Kernel + Real Sv48 MMU)**.
  - **Guest OS & Arch:** Unmodified little-endian Linux ELF64 for **BOTH `linux/arm64` (ARMv8.0+ incl. SVE 128-bit, PAC, crypto, TBI0)** AND **`linux/amd64` (x86-64-v3 / AVX-512 v4)** simultaneously inside the *same* kernel (`execve` dispatches by ELF machine type!). Tested with Debian, Alpine, Ubuntu, Go builds (`go build -a std`), Clang compiling `kernel/sched/core.c`, PostgreSQL, Elasticsearch, and ~260 gVisor syscall test binaries.
  - **POSIX & Container Completeness:** Full `fork`/CoW, `mmap`, signals, pthreads, `epoll`, namespaces, overlayfs, `seccomp` (separate arm64 & x86-64 tables), **Landlock ABI 11**, `cgroup2` (`memory`, `cpu`, `pids`, `cpuset`, `io.stat`), `nf_tables`/`iptables-nft`, bridges/veth, BPF cgroup hooks (shared host/guest `localhost` loopback), `fs-verity`, keyrings — **passes `kubeadm` checks** and runs `crun`/BuildKit/Kubernetes 1.37!
  - **Supported Hosts:** Unprivileged Linux (amd64/arm64, incl. unprivileged K8s Pods with `accel.None`), macOS (arm64 tested; Intel compiles), Windows (amd64/arm64 compile, CI-tested via `timmy`, full upfront memory commit limit), plus **Web Browsers** (Chrome/Edge with JSPI via `browser/` SDK + `roomette32.wasm`, 1 CPU, ≤3968 MiB RAM, OPFS disks, no browser network).
- **Constraint 3 — Footprint & Resource Consumption (verified on local files `bundle/` & `README.md`):**
  - **Engine & Bundle Size:** Embedded kernel + initramfs adds **~8.9 MiB** to Go binary (`bundle/roomette.wasm` = **9.20 MiB** SMP wasm64; `bundle/roomette32.wasm` = **9.11 MiB** browser wasm32).
  - **Memory & Balloon Reclamation:** Configurable **64 MiB – 128 GiB** (`3 GiB` default); virtual address reservation is 8 GiB (for ≤4 GiB guests) or next-power-of-2 + 4 GiB. Only touched pages consume RSS (~1.6% touched at boot for `struct page` = ~48 MiB for 3 GiB, ~2 GiB for 128 GiB). **Uniquely includes `virtio-balloon` free-page reporting & host-pressure inflation**, returning freed guest RAM to the host within seconds AND shrinking idle CPU TLB tables (474 MiB -> 194 MiB after 5 s idle)! On Windows, entire `Config.Memory` commits upfront.
  - **Disk Overlays:** Sparse 4 KiB CoW deltas (32 KiB RAM bitmap per GiB disk) + `zdisk` seekable Zstd read-only images + TRIM/`discard` hole-punching on ext4/XFS/Btrfs/APFS/NTFS.

---

#### 3. `tidemarksh/tidemark` (Light Machines / `user` Subsystem) + `tidemarksh/kernel`
- **Metadata:**
  - **Repo URL:** https://github.com/tidemarksh/tidemark (companion early RISC-V userland kernel: https://github.com/tidemarksh/kernel)
  - **Local Clone Path:** `repos/a1/tidemarksh__tidemark` and `.../a1/tidemarksh__kernel`
  - **Stars / Last Commit:** 22★ (`tidemark`, `ca489c0`, 2026-12-19) | 1★ (`kernel`, `0132857`, 2026-08-04)
  - **License:** Dual **Apache-2.0 OR MIT** (`LICENSE-APACHE`, `LICENSE-MIT`) for engine, devices, SDK, and app; **GPL-2.0** for `third_party/linux` (`docs/architecture/user.md`); `tidemarksh/kernel` is **Apache-2.0**.
  - **Primary Language / Embeddability:** Rust (`crates/engine`, `crates/io`, `crates/user`) + TypeScript (`packages/sdk`, `packages/user`). Embeddable as browser/Node JS SDK (`@tidemarksh/user`, `@tidemarksh/sdk`), CLI (`tidemark`), or web app (`vm.tidemark.sh`, `play.tidemark.sh`).
  - **Cross-Track Note:** `tidemark` ships TWO products on one Rust engine: `system` (full q35/virt UEFI PC emulator -> **Track A2**) and `user` (**Light Machines**: real Linux kernel compiled to WebAssembly, no PC emulated -> **Track A1**). Only `user` is counted here.
- **Constraint 1 — Performance (citing `docs/performance.md`, `docs/architecture/engine.md`, `docs/architecture/user.md`):**
  - **Head-to-Head Benchmarks (`docs/performance.md`, Debian 13 `genericcloud-amd64`, 2 vCPUs, 2048 MiB, headless Chromium 155 on AMD Ryzen AI MAX+ 395):**
    - Boot to guest-agent ready: **23–27 s** on Tidemark Light vs **37 s KVM** vs **75 s QEMU TCG** vs **56 s Tidemark PC**! (Boot to login prompt: **26–30 s** vs 37 s KVM / 74–75 s TCG.)
    - `sha256sum` 20 MB: **0.52–0.73 s** (vs 0.2 s KVM, 0.43 s QEMU TCG).
    - Perl sum 3M integers: **0.95 s** (faster than 1.05 s QEMU TCG; 4.75× KVM's 0.2 s).
    - `seq 100000 | sort -r | md5sum`: **0.52 s** (faster than 0.64 s QEMU TCG; ~3.5× KVM's 0.1–0.2 s).
    - 100k shell loop: **2.25 s** (faster than 2.31–2.39 s QEMU TCG; 7.3× KVM's 0.31 s).
    - Python JSON (2,000 lists): **1.82–2.03 s** (faster than 2.31–2.52 s QEMU TCG; ~7.5× KVM's 0.2–0.3 s).
  - **CPU Translation Engine (`docs/architecture/engine.md`):** Independent Rust block interpreter -> function-unit Wasm translator (compiles after 64 calls into multi-unit Wasm modules; 262,080 unit slots; 1 translation thread + **4 background ahead-of-time compile threads** so vCPUs rarely stall; unused modules evicted after 60 s). Supports both 32-bit and 64-bit guest Wasm memories (`engine.wasm`, `engine-64.wasm`).
  - **SMP & Suspend:** Up to **64 vCPUs** (`tm_vcpu_run_regs` called from Wasm Linux kernel; JSPI task switching), >4 GiB memory, full **Suspend & Pause** (saves memory + devices incl. guest OpenGL state to OPFS).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Debian-cloud-configured Linux kernel compiled to Wasm + Real MMU)**.
  - **Guest OS & Arch:** Unmodified **x86-64 (`x86-64-v2`)**, **32-bit x86**, **Arm64 (`Armv8.0-A`)**, and **RISC-V64 (`RVA23`)** Linux distributions (Debian 13 cloud images, Code OSS arm64 server, full **Docker inside a browser tab**).
  - **Devices:** Shared PCI/virtio stack (`crates/user/wasm`): qcow2 disks in OPFS, virtio-gpu (VirGL on WebGL2, **Venus Vulkan on WebGPU**), virtual networks between machines + Wisp relay (`tm-relay`), web portal opening guest web servers in their own browser tabs.
  - **Supported Hosts:** Chrome and Edge (JSPI + COOP/COEP `SharedArrayBuffer` required; Firefox untested); Node.js SDK; Wasmtime test harness (`tools/`).
- **Constraint 3 — Footprint & Resource Consumption (`docs/architecture/web.md`):**
  - **Engine & Image Size:** No prebuilt GitHub Releases yet (Nix + `cargo xtask` build). Runs full cloud images (e.g. Debian 13 genericcloud qcow2 stored in OPFS).
  - **Memory & Threading:** Uses 4 separate Wasm shared memories (guest RAM, machine module, engine blocks, translated module store). High worker count per running machine: `N` processor threads + 1 translator thread + 4 compile threads + 1 disk/files thread + 1 network thread + 1 timer watcher (+ 1 GPU worker) = **8 + N threads per active VM**. Unused translated Wasm modules drop after 60 s to reclaim browser memory.

---

#### 4. `zyx-tw/cabin`
- **Metadata:**
  - **Repo URL:** https://github.com/zyx-tw/cabin
  - **Local Clone Path:** `repos/a1/zyx-tw__cabin`
  - **Stars / Last Commit:** 0★ (daily CI sync + GitHub releases) | `49a5af0` (2026-12-10)
  - **License:** **MIT** (`LICENSE-MIT`, SDK/tools) + **GPL-2.0** (`LICENSE`, Linux 7.3 kernel & guest images).
  - **Primary Language / Embeddability:** TypeScript + Linux Kconfig/patches. Published npm package `@zyx-tw/cabin` (`createKernel`, `Switch`), CLI `node js/cli.ts`, browser/Vite/Next.js SDK.
- **Constraint 1 — Performance (citing `README.md`):**
  - **Boot & Latency:** Warm Chromium desktop boot **~1.2 s**, key echo **~56 ms**. Full **k3s Kubernetes node reaches `Ready` in ~40 s** (2-node cluster over virtual `Switch` tested in CI).
  - **Execution & Limits:** Same `unkernel` Wasm kernel + `kwemu` JIT + JSPI architecture. Known concurrency bug: `io_uring` on ≥2 CPUs can hang (~1/10 runs, unkillable); snapshot can return `EBUSY` during netns teardown.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Server-Grade Linux 7.3 Kernel in Wasm)**.
  - **Guest OS & Arch:** Unmodified `aarch64` Alpine & Debian (`debian-docker.erofs` with Docker shim & `cabin-systemd enable` for `systemd` as PID 1).
  - **Kernel Feature Delta vs Upstream `unkernel`:** Adds full **Docker bridge networking (`-p`, NAT, DNS)**, **Kubernetes (`k3s` & Talos-in-Docker)**, legacy `iptables` + `nftables` + `conntrack` + `IPVS` + `ipset` + `IPv6` + `tc` + `WireGuard`, full **cgroup v2** (`cpu`, `cpuset`, `memory`, `io`, `pids`, `freezer`), **LVM, RAID, LUKS, XFS, btrfs, squashfs, FAT, exFAT, NFSv4, zram, `io_uring`**, **AppArmor, Landlock, Yama**, and multi-guest L2 **`Switch`** + WebSocket/socket trunks.
  - **Supported Hosts:** Node 24+, JSPI browsers (COOP/COEP required for ≥2 CPUs).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.2.0-261210-49a5af0`):**
  - **Engine Size:** `unkernel.wasm` bundle = **23.11 MiB** raw (**8.79 MiB gz**) — roughly 2× upstream `unkernel` due to extra kernel subsystems (`unkernel-up.wasm` 20.21 MiB / 7.24 MiB gz; `unkernel-smp.wasm` 21.20 MiB / 7.42 MiB gz; `unkernel.tgz` 10.10 MiB).
  - **Bootable Images:** `alpine.erofs` **3.86 MiB**, `debian.erofs` **74.18 MiB**, `debian-docker.erofs` **151.43 MiB**.

---

#### 5. `JeremySu0818/unkernel` (`x86-exp` / `x64-main`)
- **Metadata:**
  - **Repo URL:** https://github.com/JeremySu0818/unkernel
  - **Local Clone Path:** `repos/a1/JeremySu0818__unkernel`
  - **Stars / Last Commit:** 1★ (source of upstream PR #100 & Roomette's x86-64 ABI!) | `74c2ebd` (2026-12-04, `x64: Enable JIT module chaining and v2 regions (#195)`)
  - **License:** **GPL-2.0-or-later** (`LICENSE`) + **MIT** (`LICENSE-MIT`, JS SDK/web) + **GPL-2.0-only** (Linux kernel patches).
  - **Primary Language / Embeddability:** Zig (`src/emu/harness_x64.zig`, `jitcore.zig`, `kwemu.zig`), C, TypeScript. Fork of `unkernel` (used via `--bundle` in `unkernel-rs` and browser builds like Arch Linux x86-64 in the browser).
- **Constraint 1 — Performance:**
  - Adds direct **x86-64/i386-to-Wasm JIT v2 regions with JIT module chaining** inside `kwemu`, avoiding double-emulation (`box64`/`qemu-user` inside AArch64 `kwemu`) for x86-64 guest ELF binaries.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Linux 7.x Kernel in Wasm)**. Runs unmodified **`x86-64` and `i386` Linux ELF binaries** (including Arch Linux x86-64 with `pacman` and SMP) alongside `aarch64` inside `unkernel`'s Sv48 MMU kernel.
  - **Supported Hosts:** Node 24+, JSPI browsers, and `unkernel-rs --bundle` (verified in `unkernel-rs/README.md`).
- **Constraint 3 — Footprint:** Same ~12–14 MiB Wasm kernel bundle class as upstream `unkernel` (built from source; no GitHub releases).

---

#### 6. `gxjones/skyline`
- **Metadata:**
  - **Repo URL:** https://github.com/gxjones/skyline
  - **Local Clone Path:** `repos/a1/gxjones__skyline`
  - **Stars / Last Commit:** 0★ | `59ef9aa` (2026-12-07)
  - **License:** **MIT** (`LICENSE`, freestanding C emulator `re_emu`) + **GPL-2.0-only** (`kernel/` and combined `kernel.wasm`).
  - **Primary Language / Embeddability:** Freestanding C (no libc, no allocator) + Node runner (`kernel/linux/run.mjs`).
- **Constraint 1 — Performance:**
  - Decoded-block (≤16 instructions/block) freestanding C AArch64 interpreter compiled to `wasm64` (`libre_emu.a`). **No JIT yet**; single-CPU only; no published latency benchmarks.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Early PoC — real Linux `arch/wasm` Sv48 MMU linked in `kernel/linux/link.sh`)**.
  - **Capabilities & Limits:** Runs static & dynamic Alpine `sh` and `cat /note` via musl loader (`-fno-vectorize` integer + minimal scalar double/NEON subset; ~25 syscalls in standalone `kernel.wasm`, Linux rootfs in `kernel/linux/`). **No disk, network, framebuffer, SMP, LSE, or browser page yet.**
- **Constraint 3 — Footprint:** Built from source (`make kernel`); places 256 MiB RAM after image end; no prebuilt releases.

---

### Sub-tier A1.2 — NOMMU & LKL Linux-to-Wasm Kernels (Wasm-Native Userland, No CPU Emulator)

#### 7. `joelseverin/linux-wasm`
- **Metadata:**
  - **Repo URL:** https://github.com/joelseverin/linux-wasm
  - **Local Clone Path:** `repos/a1/joelseverin__linux-wasm`
  - **Stars / Last Commit:** 1,318★ | `3103d5c` (2026-05-14)
  - **License:** **GPL-2.0-only** (`LICENSE`: `SPDX-License-Identifier: GPL-2.0-only`).
  - **Primary Language / Embeddability:** C (Linux 7.0 `arch/wasm` patches), Python (`fake-llvm`), Shell (`linux-wasm.sh`), minimal JS Web Worker runtime (`runtime/`). Build-script repository rather than packaged SDK.
- **Constraint 1 — Performance (citing `README.md`):**
  - **Execution Model:** Zero CPU emulation — both the Linux 7.0 kernel and Wasm userland execute natively in the browser's Wasm engine (`wasm32_nommu` and experimental `wasm64_nommu`). All KUnit tests pass for both `wasm32` and `wasm64`.
  - **Limits:** Minimal debugging JS host; no snapshotting/forking benchmarks; kernel execution suspension still listed under Future work.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4-NOMMU** (real Linux 7.0 kernel, but **no MMU**).
  - **Guest Arch & Userland:** **Wasm-only** (`wasm binfmt` executes `-fPIC`/`-shared` `.wasm` executables compiled with patched LLVM 18.1.2 + patched `musl 1.2.5` + patched `BusyBox 1.36.1` in `initramfs.cpio.gz`). **Cannot run unmodified native ELF binaries; no real CoW `fork()`** (relies on `vfork()` / NOMMU semantics). No virtio or device tree yet (only web console + pty).
  - **Real Workloads:** Interactive BusyBox shell only (`ls`, `cat`, `mv`, basic pipes/signals/pty); no `python3`, `node`, `git`, `gcc`, or package manager out of the box.
  - **Supported Hosts:** Web browsers with Web Workers + `SharedArrayBuffer` (COOP/COEP required). Historical significance: direct ancestor of `pithings/unkernel`'s `arch/wasm` port and `wasm-ld` linker-script patches.
- **Constraint 3 — Footprint:** No prebuilt GitHub releases; builds from source via `./linux-wasm.sh` or Docker container (`vmlinux` + compressed `initramfs.cpio.gz`).

---

#### 8. `tombl/linux` + `tombl/distro` (`lowland`)
- **Metadata:**
  - **Repo URL:** https://github.com/tombl/linux and https://github.com/tombl/distro
  - **Local Clone Path:** `repos/a1/tombl__linux` and `.../a1/tombl__distro`
  - **Stars / Last Commit:** 182★ (`linux`, `2dc59bc78`, 2026-12-26) + 13★ (`distro`, `2d78b2e`, 2026-12-26)
  - **License:** **GPL-2.0 WITH Linux-syscall-note** (`tombl/linux/COPYING`) + **MIT** (`tombl/distro/license.md` for `lowland` SDK/tooling).
  - **Primary Language / Embeddability:** C (Linux 7.1.5 `arch/wasm`), TypeScript (`lowland/machine`, `lowland/guest`), Nix (`flake.nix`). Packaged as a single npm package `lowland` (built via `pnpm run pack:lowland`).
- **Constraint 1 — Performance (citing `arch/wasm/Kconfig`, `CHANGELOG.md`):**
  - **Execution Model:** Native Wasm execution for both kernel and userland (no CPU emulation!); uses standardized **`exnref` WebAssembly Exception Handling** + `wasm-opt` (shrinks kernel by ~1/6).
  - **SMP & VirtIO:** Full **`CONFIG_SMP` up to `NR_CPUS = 64`** (`arch/wasm/Kconfig`), 64 KiB page size (`HAVE_PAGE_SIZE_64KB`), multi-worker cross-CPU sync, zero-copy `virtio-blk` (`VIRTIO_BLK_F_SEG_MAX = 128`, concurrent `readv`/`writev`), `virtio-fs` (NodeFS + OPFS + File System Access API), `virtio-net` (multi-guest virtual Ethernet + IPv4/TCP/UDP/DNS/HTTP), `virtio-vsock`, `virtio-console`, `virtio-rng`.
  - **Limits:** No live-RAM snapshot/fork API in `lowland`; `clone3()` returns `ENOSYS`.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4-NOMMU** (real Linux 7.1.5 kernel with `CONFIG_MMU = n` and `ARCH_NOMMU_PER_MM_ADDRESS_SPACE`).
  - **Guest Arch & Userland:** **Wasm-only** (Clang 23.1.8, BusyBox 1.38.0, OpenSSL 3.5.10, custom `tombl/musl`, `tombl/go`, Rust multi-threaded programs, EROFS rootfs). Supports `posix_spawn()`, private user memory, `memfd_create()` + sealing (via `read`/`write`, **no `mmap()`**), POSIX named semaphores, `inotify`, `/dev/shm`, `ps`/`top`/`getrusage()`, `apk upgrade` for Wasm-compiled packages. **Cannot run unmodified x86-64/ARM64 ELF binaries or real `fork()`/`mmap()`.**
  - **Supported Hosts:** Node.js >= 24.15; Chrome/Edge 137+, Firefox 131+, Safari 27.0+ (requires `exnref` Wasm EH; Web Workers + COOP/COEP for SMP/OPFS).
- **Constraint 3 — Footprint:** No GitHub Releases yet (Nix-built `lowland.tgz` + EROFS images). Sparse tmpfs files do not allocate RAM for holes; tmpfs defaults to 50% of guest RAM with `ENOSPC` enforcement.

---

#### 9. `SiliconState/WASM_Spindle`
- **Metadata:**
  - **Repo URL:** https://github.com/SiliconState/WASM_Spindle
  - **Local Clone Path:** `repos/a1/SiliconState__WASM_Spindle`
  - **Stars / Last Commit:** 0★ (v0.2.0 released 2026-12-20) | `3870a31` (2026-12-21)
  - **License:** **MIT** (`spindle/LICENSE`, `dext-engine/LICENSE`) + **GPL-2.0** (bundled `tombl/linux` 7.1.5 `arch/wasm` kernel; full notices in `spindle/chrome/THIRD-PARTY.md`).
  - **Primary Language / Embeddability:** Rust (`spindle-embed` compiled to Wasm) + vanilla JS/ESM Chrome MV3 extension + SQLite store. Distributed as self-contained unpacked Chrome extension ZIP (`Wasm-Spindle-Chrome.zip`).
- **Constraint 1 — Performance (citing `docs/benchmarks.md`, measured on Chrome 153):**
  - **Cold Boot:** **`0.64 – 1.52 s`** (Linux 7.1.5 + `sh` = `1,521 ms` cold in headless Chrome 153).
  - **Command Latency (100-command agent corpus, 100/100 passed):** **`94 ms`** median (p50), `2,557 ms` p95. By category: CLI **`59 ms`**, shell **`76 ms`**, JS **`194 ms`**, Python **`598 ms`**, Git **`657 ms`**, net **`696 ms`**, npm **`3,571 ms`**. Zero-boot SQLite store tools (`list_files`, `glob`, `grep`): **`< 2 ms`**.
  - **Differential Parity:** **12/12 multi-step projects (43/43 steps)** matched isolated Bubblewrap Linux on exit code, output, and SHA-256 workspace tree.
  - **Execution Model:** 100% native `wasm32` execution (zero CPU emulator); lazy Wasm compilation with streaming SHA-256 verification (`0 MB` pinned SAB at boot, down from `34.80 MB`).
- **Constraint 2 — Simulatable System (citing `docs/compatibility.md`):**
  - **Fidelity Tier:** **L4-NOMMU** (real Linux 7.1.5 `arch/wasm` NOMMU kernel).
  - **Guest Arch & Userland:** **Wasm-only** (`wasm32` static musl toolchain; **cannot run stock Alpine/Debian ARM64/x86-64 ELFs or native Node addons**; no arbitrary `fork()`). Ships an unusually rich curated Wasm userland: upgraded BusyBox `hush` (`[[ ]]`, `{a,b}`, `PIPESTATUS`), static **CPython 3.14** (`_ssl`, `_lzma`, `sqlite3`, Pillow 13.0, pure-Python `pip 26.3.1`), **QuickJS-NG v0.18.0** with Node/TS/npm shim, **`git 2.56.1`**, `sqlite3`, `jq 1.8.2`, **`rg` (ripgrep+PCRE2)**, Dropbear `ssh`, and multicall `spindle-nettools` (`curl 8.24` + `openssl 3.5.10` + proxy).
  - **Security Model:** Cryptographic R1 SHA-256 binary allowlist (`programs.json`, rejects untrusted Wasm with `-ENOEXEC`), `MS_NOEXEC` writable mounts, network-off by default, Chrome DNR SSRF redirect protection.
  - **Supported Hosts:** **Chrome 153+ browser extension only** (unpacked MV3; no Node/CLI/Pod host).
- **Constraint 3 — Footprint & Resource Consumption (verified via `gh release view v0.2.0` + `docs/benchmarks.md`):**
  - **Total Self-Contained Footprint:** **`19.94 MB` unpacked** (`19,939,906 B`, 1,684 files) / **`18.87 MB` release ZIP** (`18,874,444 B`) — a **−70.9% reduction** vs the original Alpine/v86 dual-Linux build (`68.63 MB`).
  - **Breakdown:** `wasm-linux/` = **16.33 MB** (`vmlinux.wasm.zst` + 1,587 zstd content-addressed rootfs blobs, incl. `spindle-nettools` 1.21 MB zstd & QuickJS-NG ~310 KB zstd); `web/` (`spindle-embed` + SQLite Wasm) = 2.05 MB; UI/IDE = 1.42 MB.
  - **RAM & Storage:** `0 MB` pre-compiled Wasm SAB pinned at boot; OPFS-backed persistent pip/npm caches + atomic SQLite workspace revisions.

---

#### 10. `okuoku/wasmlinux-project` + `okuoku/lkl-wasm`
- **Metadata:**
  - **Repo URL:** https://github.com/okuoku/wasmlinux-project and https://github.com/okuoku/lkl-wasm
  - **Local Clone Path:** `repos/a1/okuoku__wasmlinux-project` and `.../a1/okuoku__lkl-wasm`
  - **Stars / Last Commit:** 94★ (`wasmlinux-project`, `405ac2d`, 2024-10-20) + 25★ (`lkl-wasm`, `3520da949`, 2024-01-28)
  - **License:** **GPL-2.0 WITH Linux-syscall-note** (`lkl-wasm/COPYING`); `wasmlinux-project` has no root LICENSE file.
  - **Primary Language / Embeddability:** C (LKL Linux 6.1.0), CMake, C++20 (`hostrunner` with `libuv` or Emscripten). Early PoC prototype; no packaged SDK or GitHub releases.
- **Constraint 1 — Performance:**
  - **Execution Model:** Compiles **LKL (Linux Kernel Library)** (`arch/lkl`, Linux 6.1.0) to `wasm32` using **stock unpatched Clang/LLVM** (unlike `linux-wasm`/`unkernel`'s patched `wasm-ld`). LKL is `!SMP` (single-threaded kernel library); early PoC with no published latency benchmarks.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4-LKL (NOMMU library kernel)**.
  - **Guest Arch & Userland:** **Wasm-only** (patched `okuoku/wasmlinux-musl` + `okuoku/wasmlinux-busybox`); **cannot run unmodified native ELF binaries or real `fork()`**. Demonstrates basic BusyBox shell in browser (`wasmlinux-demo.pages.dev`).
  - **Supported Hosts:** Web browsers (via Emscripten build of `hostrunner`) and native desktop/servers supporting C++20 + `libuv` (macOS/Linux/Windows).
- **Constraint 3 — Footprint:** No prebuilt GitHub releases; requires recursive submodule build on a case-sensitive filesystem. Historical significance: pioneered stock-LLVM LKL-to-Wasm compilation prior to the 2025–2026 `arch/wasm` wave.

---

#### 45. `Pogo-Bash/rvwasm` *(Sub-tier A1.2 — Hybrid NOMMU `linux-wasm` + Userspace `rv` RISC-V JIT + Native-Wasm KDE Plasma)*
- **Metadata:**
  - **Repo URL:** https://github.com/Pogo-Bash/rvwasm (live demo: `plasmaontheweb.com`)
  - **Local Clone Path:** `repos/a1/Pogo-Bash__rvwasm`
  - **Stars / Last Commit:** 6★ | `43a4e15` (2026-12-24)
  - **License:** **OSI-compliant `GPL-2.0-or-later`** (`COPYING`, `LICENSE.md` — explicitly notes it was relicensed from noncommercial to `GPL-2.0-or-later` on 2026-10-12 to comply with `linux-wasm`'s GPL-2.0 runtime!) + **`GPL-2.0-only`** (`patches/kernel-*.diff`, `patches/linux-wasm-*.diff` derived from `joelseverin/linux-wasm`) + **MIT** (`gpu/vdec/` video decoder, `vkwg` Vulkan-on-WebGPU driver in `gpu/webgpu/mesa/...`, musl/virgl patches) + **BSD-3-Clause** (Berkeley SoftFloat 3) + upstream Qt 6.8.2 / KDE Frameworks 6.13 / Plasma 6.3.6 / Mesa / Debian licenses (`THIRD-PARTY.md`).
  - **Primary Language / Embeddability:** C (`rv` riscv64→Wasm JIT, kernel/native patches), JavaScript (`wlserver` Wayland compositor, `gpuserver`, `hostnode`), CMake/Docker build (`docker/release.sh`). Deployable as a pure static HTTPS site (`tools/static-site.sh`, offline) or with Docker + Caddy + `rvRelay` (allowlisted DNS/HTTP/HTTPS relay).
- **Constraint 1 — Performance (citing `results/rv-2026-10-04.txt` vs `results/qemu-2026-10-04.txt`, 5-run medians vs QEMU TCG baseline):**
  - **Boot Latency:** **`866–912 ms`** kernel boot (vs `4,013 ms` QEMU TCG — **4.5× faster**!).
  - **Compute & Shell Benchmarks (`rv` riscv64→Wasm JIT vs QEMU TCG):** CoreMark **`373` ticks** (vs `83–84` native = ~4.5× slower than native, **8.3× faster** than QEMU's `3,094`!); `sha256` 16 MiB **`430 ms`** (vs `2,590 ms` QEMU — **6.0× faster**); `md5` 16 MiB **`160 ms`** (vs `930 ms`); `gzip` **`690 ms`** (vs `3,770 ms`); `sort` **`4,030 ms`** (vs `29,630 ms` — **7.4× faster**); `awk` **`3,890 ms`** (vs `30,920 ms` — **7.9× faster**); `spawn200` **`3,610 ms`** (vs `6,340 ms`); `pipeline` **`1,680 ms`** (vs `3,480 ms`).
  - **Hybrid Execution Model:** Patches `joelseverin/linux-wasm` NOMMU kernel (memory sizing, signals/traps, sound card; each task is a Web Worker sharing one linear Wasm memory; no `fork()` — uses `vfork`/`posix_spawn`). Keeps the UI responsive by compiling the **KDE Plasma 6.3.6 / Qt 6.8.2 desktop shell (`plasmashell`) natively straight to WebAssembly** while translating **unmodified Debian `riscv64` ELF binaries** on the fly through `rv` (riscv64 → Wasm → browser JIT).
- **Constraint 2 — Simulatable System (`README.md`, `docs/overview.md`):**
  - **Fidelity Tier:** **L4-NOMMU Hybrid (Real `linux-wasm` NOMMU Kernel + Dual Native-Wasm & `riscv64` ELF Userland)**.
  - **Guest OS & Workloads:** Full Debian `riscv64` desktop: KDE Plasma 6 (Konsole, Dolphin, Kate, System Settings), lighter IceWM/X.Org option, **unmodified Firefox ESR & Chromium (RevyOS)**, `apt-get install`, `pip`, `npm`, `git`, CJK IME input, OpenGL/Vulkan via Mesa `virgl`/`Zink`/`venus` + `virglrenderer` → WebGL2/WebGPU (`?exec=webgpu`), VA-API hardware video decoding via WebCodecs (`mpv`), and PulseAudio/ALSA over AudioWorklet. Note: NOMMU limitation means classic `fork()` is unsupported (`vfork`/`posix_spawn` used instead).
  - **Supported Hosts:** **Desktop Chrome, Edge, and Brave only** (requires HTTPS or `localhost`, mandatory COOP+COEP `SharedArrayBuffer`, OPFS, WebGL2/WebGPU). Firefox, Safari, and mobile browsers are **not supported**.
- **Constraint 3 — Footprint (`README.md`):**
  - **Distribution & Disk:** No prebuilt GitHub release archives yet (`docker/release.sh` builds `dist/`); system disk streams lazily in **1 MiB** chunks into browser OPFS (hundreds of MB to a few GB transferred per visitor; **5 GB** free local disk recommended).
  - **Runtime Memory:** Desktop session consumes **`4–8 GiB` browser tab RAM** (8 GB host RAM minimum for light session; **16 GB RAM** + Apple M1/recent x64 8-core CPU recommended).

---
### Sub-tier A1.3 — Non-Linux & Mobile Real OS Kernels Compiled to WebAssembly

#### 11. `Aditya1404Sal/wasmdroid`
- **Metadata:**
  - **Repo URL:** https://github.com/Aditya1404Sal/wasmdroid
  - **Local Clone Path:** `repos/a1/Aditya1404Sal__wasmdroid`
  - **Stars / Last Commit:** 2,530★ | `0be2318` (2026-12-25)
  - **License:** **MIT** (`LICENSE`) for app/site/scripts; Go relay includes BSD-3-Clause / ISC / MIT deps (`relay/LICENSES.md`); bundled `unkernel` submodule (branch `wasmdroid/v12`) is **GPL-2.0-or-later / GPL-2.0-only** (Linux kernel patches) + **MIT** (JS SDK). Android images carry LineageOS / F-Droid / microG licenses.
  - **Primary Language / Embeddability:** Go (`wasmdroid-relay` + MCP server), JavaScript/Web app (`wasmdroid.dev`), C/Zig (Android-patched `unkernel`). Embeddable via local Node server (`node local/run.mjs`), browser tabs, and **`wasmdroid-relay mcp`** (21 stdio MCP tools over encrypted WebRTC data channels).
- **Constraint 1 — Performance (citing `README.md`):**
  - **Cold vs Snapshot Restore:** Cold Android boot takes **~1 minute**; browser launches from a pre-booted snapshot, reaching interactive touch screen in **~2.6 s** after pressing Start.
  - **Execution & SMP:** Runs on `unkernel`'s Wasm Linux kernel patched with Android **Binder, BPF, and touchscreen** drivers; LineageOS `arm64-v8a` userland runs on `kwemu` + Wasm JIT across **4 or 8 SMP CPUs** sharing one memory. OpenGL ES renders via Mesa `virgl` -> `virglrenderer.wasm` -> WebGL2.
  - **Networking & Sharing:** Public Wisp relay in Finland caps TCP web ports at 3 MB/s; private local Go relay (`relay/`) removes cap and adds UDP + `adb connect 127.0.0.1:15555`. Live phone state can be saved locally, exported as a file, or transferred peer-to-peer over WebRTC (`Share`). Up to **8 concurrent phones** in one browser sharing an in-browser LAN (`10.0.2.15+`).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Real Android Linux Kernel + LineageOS Userspace)**.
  - **Guest OS & Arch:** Unmodified **Android 15, 16, and 17** (**LineageOS 22.2, 23.2, and 24**) on **`arm64-v8a`** only (no 32-bit APKs). Includes microG (Google sign-in), Aurora Store, Fennec, drag-and-drop `.apk`/`.apks`/`.xapk`/`.apkm` installation, `adb` / Android Studio debugging, root terminal, and 21-tool MCP phone control.
  - **Supported Hosts:** Desktop Chrome, Edge, Firefox, Opera, and Chrome on Android (requires JSPI + WebGL2 + COOP/COEP). **No iPhone/iPad (Safari iOS) support yet.**
- **Constraint 3 — Footprint & Resource Consumption (`README.md`):**
  - **Image & Snapshot Size:** System image **750–850 MB** (lazy streamed after boot); pre-booted snapshot **~200 MB** (even for Lite/480p/720p). Initial download before Start ≈ **~400 MB** (cached in OPFS, SHA-256 verified); local runner (`node local/run.mjs`) requires **~1.3–1.4 GB** disk (2.2 GB for all profiles).
  - **Memory:** Guest RAM = **2048 MB** (Full) or **1536 MB** (Android 17 Lite, 480p, 4 CPUs). Browser tab consumes **~2.5 GB (Lite) to ~2.8 GB (Full 1080p)** host RAM; 720p/480p save ~4%/7% RAM.

---

#### 12. `PycKamil/undroid`
- **Metadata:**
  - **Repo URL:** https://github.com/PycKamil/undroid
  - **Local Clone Path:** `repos/a1/PycKamil__undroid`
  - **Stars / Last Commit:** 75★ | `af35b0a` (2026-12-02)
  - **License:** **MIT** (`LICENSE`, page/scripts/worker) + **GPL-2.0-only** (`patches/kernel/`) + **MIT AND GPL-2.0-only** (`unkernel`) + **MPL-2.0 AND MIT** (`wland`).
  - **Primary Language / Embeddability:** Shell / Docker image builder + JavaScript web page (`undroid.dev`).
- **Constraint 1 — Performance:** Boots Waydroid LineageOS 20 on `unkernel` with 2 or 4 vCPUs (default 4), `virgl` WebGL2 or `wland` Wayland compositing, and pre-booted `data-preboot-10.kwsparse.gz` template persisted in OPFS/IndexedDB.
- **Constraint 2 — Simulatable System:** **L4 (Real Wasm Linux + Android 13 / LineageOS 20 `arm64`)**. Drag-and-drop 64-bit APKs, no Google Play/GApps (derivative `Albermonte/undroid` adds Android 16 + microG). Hosts: Chrome, Edge, Firefox, Safari with WebGL2 + COOP/COEP (`SharedArrayBuffer`).
- **Constraint 3 — Footprint:** Default **1024 MiB** guest RAM (`?mem=2048` supported); requires locally built `kernel.wasm`, `base.cpio`, Waydroid `system.img`/`vendor.img`, and `alpine.erofs` (no prebuilt GitHub releases in repo).

---

#### 13. `stass/freebsd-unkernel`
- **Metadata:**
  - **Repo URL:** https://github.com/stass/freebsd-unkernel (kernel source: `stass/freebsd-src-wasm` branch `wasm`)
  - **Local Clone Path:** `repos/a1/stass__freebsd-unkernel`
  - **Stars / Last Commit:** 27★ | `6b2a2a6` (2026-12-04)
  - **License:** **BSD-2-Clause** for new FreeBSD/scripts code; links `kwemu` (**GPL-2.0-or-later**) and derived `unkernel` pieces (**GPL-2.0**), so **built kernel binaries are distributed under GPL** (`README.md`).
  - **Primary Language / Embeddability:** C (`sys/wasm` in `freebsd-src-wasm`), TypeScript/Shell (`web/`, `scripts/`). Boots on `unkernel`'s JS SDK (Node & browser), `unkernel_beam`, and `unkernel-rs --distro freebsd`.
- **Constraint 1 — Performance (citing `README.md`, `docs/build.md`):**
  - **Instant Boot Snapshot:** Pre-baked instant-boot snapshot (`scripts/mkinstant.ts`) starts multi-user FreeBSD in **~2.5 s** in browsers (`scripts/test-instant.sh`). Supports Pause/Continue session suspend/resume to IndexedDB.
  - **Execution Model:** Compiles FreeBSD 16-CURRENT kernel (`sys/wasm`, LLVM 23) to wasm64, then lowers to 32-bit memory via Binaryen (`wasm-opt --memory64-lowering --table64-lowering -O2`) so Safari & non-memory64 browsers run it (`KB_WASM64=1` keeps wasm64). Single-CPU (UP) `libkwemu.a` + `kwemu` JIT. Includes QEMU TCG benchmark suite (`scripts/bench.sh`: sha256, xz, 1-byte `dd`, `fork+exec /usr/bin/true`, pipes, tar, 1500 MB `fsync` to `/data`; results kept locally outside git).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Real FreeBSD 16-CURRENT Kernel + Software MMU)**.
  - **Guest OS & Arch:** Unmodified **FreeBSD 16-CURRENT `arm64`** (`FreeBSD-set-minimal` pkgbase, `kwbox` crunched rescue binary). Passes `tests/fbtest.c` (`fork`, `exec`, signals/sigframe, `mmap`, CoW, `libthr` threads); multi-user `rc` boot to root login on UFS-in-`geom_uzip` + `nullfs`/`unionfs` writable `/data` layer; **`pkg install python3` works and persists across reboots** (`scripts/test-pkg.sh`).
  - **Supported Hosts:** Node.js, static web hosts (`freebsd.deglitch.com` — **needs NO COOP/COEP headers** for UP kernel, only `application/wasm` + HTTP Range requests!), JSPI browsers (Chrome, Edge, Safari), plus `unkernel-rs` and `unkernel_beam`.
- **Constraint 3 — Footprint & Resource Consumption (`docs/build.md`, `unkernel_beam/README.md`):**
  - **Kernel & Distro Size:** Stripped lowered kernel ≈ **~4–5 MB**; compressed minimal UFS root image (`minimal.uzip`, zstd) ≈ **~52 MB** (cited in `unkernel_beam` pinned hash download); instant-boot snapshot + data disk template ≈ **~9.4 MiB gzip**; sparse 4 GiB writable data disk (`OPFS` in browser).

---

#### 14. `tsirysndr/unkernel` + `tsirysndr/unkernel-assets`
- **Metadata:**
  - **Repo URL:** https://github.com/tsirysndr/unkernel and https://github.com/tsirysndr/unkernel-assets
  - **Local Clone Path:** `repos/a1/tsirysndr__unkernel` and `.../a1/tsirysndr__unkernel-assets`
  - **Stars / Last Commit:** 3★ (`unkernel`, `9fd3faf`, 2026-12-22) + 4★ (`unkernel-assets`, `d2392a1`, 2026-12-21)
  - **License:** **MIT** (`unkernel-assets/LICENSE`, JS SDK) + **GPL-2.0** (`unkernel/LICENSE`, Linux & `kwemu`). Explicitly **withholds publishing `xnu.wasm`** due to **APSL-2.0 vs GPL-2.0-or-later** license conflict (`unkernel-assets/README.md`).
  - **Primary Language / Embeddability:** TypeScript, Shell, C, Zig, Rust (`native/wasmtime-host`). Distributed as single-file **Bun standalone CLI** (`brew install tsirysndr/tap/unkernel`), **Rust/Wasmtime CLI (`unkernel-native`)**, and **patched self-hosted `workerd-unkernel`** archives across macOS/Linux (x86_64 & aarch64, glibc & musl).
- **Constraint 1 — Performance (`unkernel-assets/README.md`):**
  - Nightly CI builds & boot-tests **every** OS kernel (single-CPU AND 2-CPU SMP `-mp` variants for NetBSD, FreeBSD, OpenBSD, Zircon, plus Linux+OpenZFS). Bun CLI uses JavaScriptCore (JSPI + memory64 flag; requires AVX2 on x86_64). Rust `unkernel-native` precompiles kernels on Wasmtime.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Multi-OS Real Kernels Compiled to Wasm64)** — uniquely covers **FIVE real OS kernels** in one nightly pipeline:
    1. **Linux + OpenZFS (`CONFIG_ZFS=y`)** — boots 10 distros (`alpine`, `debian`, `ubuntu`, `arch`, `fedora`, `alma`, `rocky`, `opensuse`, `gentoo`, `slackware`, `nixos` EROFS images!)
    2. **NetBSD** (`GENERIC` & `GENERIC_MP`, multi-user base sets)
    3. **FreeBSD** (`GENERIC` & `GENERIC_MP`, multi-user)
    4. **OpenBSD** (`GENERIC` & `GENERIC.MP`, multi-user)
    5. **Zircon** (Fuchsia's microkernel, UP & SMP; requires matching ZBI boot image)
    6. *(Local macOS build only: **XNU** via `kernel/xnu.sh`)*
  - **Supported Hosts:** macOS & Linux (`x86_64`/`aarch64`, unprivileged CLI / Pod via `unkernel-native` or Bun CLI), plus self-hosted `workerd-unkernel` and `unkernel-rs --bundle`.
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v261211-d4484de` on `tsirysndr/unkernel-assets`):**
  - **Verified Exact Kernel Sizes:**
    - `openbsd.wasm` = **2.00 MiB** (**0.66 MiB gz**) | `openbsd-mp.wasm` = **2.03 MiB** (0.67 MiB gz) | `openbsd.img.gz` = **330.71 MiB**
    - `zircon.wasm` = **2.56 MiB** (**0.63 MiB gz**) | `zircon-mp.wasm` = **2.56 MiB** (0.63 MiB gz)
    - `freebsd.wasm` = **4.13 MiB** (**1.36 MiB gz**) | `freebsd-mp.wasm` = **4.07 MiB** (1.35 MiB gz) | `freebsd.img.gz` = **685.66 MiB**
    - `unkernel.wasm` (Linux + OpenZFS) = **18.08 MiB** (**6.99 MiB gz**)
    - `netbsd.wasm` = **24.25 MiB** (**6.47 MiB gz**) | `netbsd-mp.wasm` = **24.48 MiB** (6.57 MiB gz) | `netbsd.img.gz` = **354.07 MiB**
  - **Host Binary Sizes:** `unkernel-native` (Rust/Wasmtime) = **18.30–21.37 MiB** tar.gz; `unkernel` (Bun standalone) = **46.16–56.51 MiB** tar.gz; `workerd-unkernel` = **41.18–46.48 MiB** tar.gz. Full fat distro `.erofs` images in this release are 1.07–1.66 GiB each.

---

#### 15. `LakoMoor/xnu-unkernel`
- **Metadata:**
  - **Repo URL:** https://github.com/LakoMoor/xnu-unkernel
  - **Local Clone Path:** `repos/a1/LakoMoor__xnu-unkernel`
  - **Stars / Last Commit:** 8★ | `6b422a9` (2026-12-02)
  - **License:** **BSD-2-Clause** (build scripts, host code, original user-space) + **APSL-2.0** (XNU 12377.121.6 patches) + **GPL-2.0-or-later** (`kwemu` from `unkernel`). No root `LICENSE` file; licensing stated in `README.md`.
  - **Primary Language / Embeddability:** Python (build orchestration), C (XNU wasm port & Mach-O userland), JavaScript (Node & web host). Prebuilt Node bundle on GitHub Releases (`v0.1.1`).
- **Constraint 1 — Performance:** Compiles real open-source Apple XNU `12377.121.6` to `wasm64` (`xnu.wasm`) linked with `kwemu` (`-Dkwemu-jit=true`); runs single-CPU in-memory initrd (`rootfs.cpio`) on Node 24+ or browser with JSPI + `memory64`.
- **Constraint 2 — Simulatable System:** **L4 (Real Open-Source Apple XNU Kernel in Wasm64)**. Runs Darwin/`arm64` Mach-O executables built with open-source Darwin-ABI musl sysroot + `ld64.lld` (zero Apple SDK required!): interactive `zsh`, `bash`, BusyBox, `neofetch`, in-kernel `libpthread` kext. **Filesystem is RAM-only (resets on reboot); no networking, no dynamic `dyld`, no macOS proprietary frameworks.**
- **Constraint 3 — Footprint (`gh release view v0.1.1`):** Total runnable Node bundle (`xnu-unkernel-node.tar.gz`, incl. `xnu.wasm` + `rootfs.cpio` + Node host) = **`5.14 MiB`** (`5,391,849 B`)! Source archive = `43.11 MiB`.

---

#### 16. `Yhozen/unxnu`
- **Metadata:**
  - **Repo URL:** https://github.com/Yhozen/unxnu
  - **Local Clone Path:** `repos/a1/Yhozen__unxnu`
  - **Stars / Last Commit:** 0★ (extensive stress-tested repo) | `e4f026f` (2026-12-02)
  - **License:** Mixed — **APSL-2.0** (XNU & `kwfb`), **BSD-2-Clause** (host/scripts/x86guest), **MIT** (LVGL desktop & web page), **GPL-2.0-or-later** (`kwemu` & Doom.app), **BSD-3-Clause** (Freedoom).
  - **Primary Language / Embeddability:** C, JavaScript (Node & Chromium web demo). Builds on top of `LakoMoor/xnu-unkernel` + `Yhozen/unkernel` (`x64-memory-operands` kwemu branch).
- **Constraint 1 — Performance (citing `README.md` measured logs on Linux x86_64 & Chromium 156):**
  - **Boot Latency:** Headless Node boot to `load_init_program` **0.26 s**, `zsh` prompt **0.33 s**. Chromium 156: cold first load **2.15 s** (warm **0.52–0.80 s** to prompt; **1.79–2.02 s** to full graphical Mac-style desktop first frame).
  - **CPU & JIT (CoreMark ≥10 s runs):** arm64 Mach-O = **941.7 it/s** (no JIT) -> **2,103–2,397 it/s** (kwemu JIT, 2.2× speedup); x86-64 Mach-O = **168.7 it/s** (no JIT) -> **214.9–283.7 it/s** (kwemu x86 JIT, ~8× slower than arm64); `pisco`-lifted Linux x86-64 ELF running on XNU = **1,346 it/s** (4.7× emulated x86).
  - **Graphics & Stability:** `/dev/fb0` (`kwfb`) hits **436 full frames/s** headless; Doom.app runs at **45–66 fps** headless (~44 fps in Chromium). Stress-tested across **1,080 parallel boots** (6 at a time): **1,080/1,080 finished**, **1,074/1,080 completely clean** (4 recovered SIGILLs, 2 Life.app crashes; zero kernel panics/hangs).
  - **Cross-Kernel Live Process Teleport:** Live Lua process snapshotted at `read()` (**~20 KB gzip**, 627–706 KB raw) teleports **XNU → Linux (`unkernel`) → XNU** in one browser tab in **8.3–9.5 s**!
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Real Open-Source XNU 12377.121.6 Kernel in Wasm64)**.
  - **Guest Arch & Features:** **Universal (fat) `arm64` + `x86-64` Mach-O** with Rosetta-style sticky `arch -x86_64` (`P_AFFINITY`), pthreads (`bsdthread_*`), Mach-O `__thread` TLV without `dyld`, controlling PTY + SIGWINCH, `/dev/fb0` LVGL Mac-style window server (Finder, Terminal, Activity Monitor, Spotlight, Calculator, Life.app Intel, Doom.app), SQLite 3.50.4, Lua 5.4.7, QuickJS, MicroPython 1.29.0 — 100% built from open-source code, zero Apple binaries. **Limits:** Single CPU, static Mach-O only (no `dyld`, no Cocoa/AppKit), 4 MB writable `kwramfs` cap.
  - **Supported Hosts:** Node 22+ (JSPI) and Chromium 156+ (COOP/COEP + JSPI + memory64).
- **Constraint 3 — Footprint (`README.md`):** `xnu-x86.wasm` = **11.38 MB** (**3.41 MB gzip-9**); `rootfs-x86.cpio` = **33.31 MB** (**15.45 MB gz**) without Doom, **51.43 MB** (**21.90 MB gz**) with Doom/Freedoom WAD.

---

#### 17. `lucasgelfond/xnu-metal-unkernel`
- **Metadata:**
  - **Repo URL:** https://github.com/lucasgelfond/xnu-metal-unkernel
  - **Local Clone Path:** `repos/a1/lucasgelfond__xnu-metal-unkernel`
  - **Stars / Last Commit:** 141★ | `723ca40` (2026-12-05)
  - **License:** Highly mixed — **MIT** (repo glue), **APSL-2.0** (Apple XNU, HFS+, libpthread, IOHIDFamily patches), **GPL-2.0-or-later** (`kwemu` & `xnulinux` Metal plugin), **AGPL-3.0-only** (`third_party/AirWgsl`), **Apache-2.0** (`libdispatch`), **BSD-2-Clause-Patent** (Metal shim).
  - **Primary Language / Embeddability:** C/C++, JavaScript/Svelte web app (`xnu-metal-unkernel.lucasgelfond.online`).
- **Constraint 1 — Performance:** Early WIP; README explicitly notes it is *"still quite slow"* (demo GIF sped up 7×). Translates Metal GPU instructions to WebGPU via `AirWgsl`.
- **Constraint 2 — Simulatable System:** **L4 (Real Apple XNU compiled to Wasm)**. Boots real **macOS 26.6** userland in Chrome — **CRITICAL LEGAL/OPERATIONAL CAVEAT:** repo ships zero closed-source Apple code; users must extract their own macOS 26.6 image on a physical Mac, and README warns virtualizing macOS on non-Mac devices violates Apple's EULA. Thus unsuitable as a general unprivileged Linux/Pod sandbox, included strictly as a notable open-source Wasm-compiled XNU + Metal-to-WebGPU kernel experiment.
- **Constraint 3 — Footprint:** No prebuilt image releases (user uploads locally extracted macOS image into Svelte app).

---

#### 18. `burk3/9tab`
- **Metadata:**
  - **Repo URL:** https://github.com/burk3/9tab
  - **Local Clone Path:** `repos/a1/burk3__9tab`
  - **Stars / Last Commit:** 4★ | `5942838` (2026-12-01)
  - **License:** Dual — **MIT** (`LICENSE`, 9front-derived & host code) + **GPL-2.0-or-later** (`emu/` = `kwemu`), so **built kernel modules (`9tab.wasm`, `9tab-jit.wasm`) are GPL-2.0-or-later**.
  - **Primary Language / Embeddability:** C (9front kernel), Zig (`kwemu`), zero-dependency plain ESM JavaScript (Node CLI `host/cli.mjs`, browser `9tab.us`, Cloudflare Workers/DO hub `grid.9tab.us`).
- **Constraint 1 — Performance:** Compiles the real **9front (Plan 9)** kernel to wasm64, then lowers to 32-bit Wasm memory via Binaryen (`wasm-opt --table64-lowering`), paired with `kwemu` + Wasm JIT (`9tab-jit.wasm`). Browser tabs on one device form an L2 Ethernet grid locally over `BroadcastChannel` (zero server) or across devices via a Node/Cloudflare DO Ethernet switch hub (`server/switch.mjs`).
- **Constraint 2 — Simulatable System:** **L4 (Real Plan 9 / 9front Kernel in Wasm)**. Runs unmodified **9front `arm64`** binaries (`rio` window system, 9front native IP stack, DHCP, **9P**, `factotum`, `dp9ik`, `rcpu`): first tab acts as file/auth/DHCP/cpu server; other tabs/CLI nodes join as cpu servers or `rio` terminals. **Hosts:** Node.js, Chrome, Edge, Firefox (needs JSPI + Wasm exception handling; **no `memory64` needed**; Safari untested).
- **Constraint 3 — Footprint:** Built from source (`node tools/build.mjs` + `node tools/mkseedroot.mjs` from official 9front arm64 QEMU seed); zero npm dependencies; no GitHub releases yet.

---

#### 19. `netoneko/akuma` (`crates/akuma-kernel-wasm`)
- **Metadata:**
  - **Repo URL:** https://github.com/netoneko/akuma (web site repo: `netoneko/live.akuma.sh`)
  - **Local Clone Path:** `repos/a1/netoneko__akuma`
  - **Stars / Last Commit:** 8★ | `e359775` (2026-12-26)
  - **License:** **BSD-2-Clause** (`LICENSE`, `akuma-kernel-wasm-core` ~4,300 LOC); **`crates/akuma-kernel-wasm`** (~450 LOC machine half) is **GPL-2.0-or-later** because it links `kwemu`.
  - **Primary Language / Embeddability:** `no_std` Rust compiled to `wasm64-unknown-unknown` (`cdylib`), hosted by JS (`live.akuma.sh`, Node 24+ via `run.sh`).
- **Constraint 1 — Performance (citing `docs/reference/subsystems/wasm.md`):**
  - **Execution & Throughput:** Replaces Linux entirely with Akuma's own Rust kernel (using non-blocking restart-on-block syscalls instead of JSPI stacks!) while reusing `kwemu` + JIT. Measured 2026-11-26 under Node: **`apk update` 17 s** with JIT (29 s without), **`apk add curl` 76 s** (118 s without), **~11 M guest instructions/s** (<1% time in Akuma kernel, 78% in kwemu/JIT/transitions).
  - **Concurrency Limits:** Single CPU, **16 process/thread slots max**, round-robin without kernel stacks, eager-copy `fork()` (no CoW yet).
- **Constraint 2 — Simulatable System (`docs/reference/subsystems/wasm.md`):**
  - **Fidelity Tier:** **L4-Custom (Independent Clean-Room Rust OS Kernel with Linux AArch64 Syscall ABI + Sv48 MMU)**.
  - **Guest Arch & Workloads:** Runs unmodified **Alpine `aarch64`** static & dynamic ELF binaries (`ld-musl`, `dlopen`, `busybox`, `apk`, `curl` 8.23 + OpenSSL 3.5 TLS 1.3 + HTTP/2 + UDP DNS, PTY `N_TTY` job control, `/proc`, signals + `rt_sigreturn`, `ppoll`/`pselect6`, `futex`/`pthread`). Missing: `epoll`, CoW `fork`, lazy file `mmap`, ext2 on Wasm (uses in-memory ustar rootfs), permissions (everyone is root), SMP, browser networking (browser demo `live.akuma.sh` is offline; Node has direct sockets).
  - **Supported Hosts:** Node 24+, Chrome/Edge 133+, Firefox 134+ (requires `memory64`; not yet lowered to `wasm32`).
- **Constraint 3 — Footprint:** 8 MiB static kernel heap arena (`linked_list_allocator`) + guest RAM from `memory.grow`; no standalone GitHub release artifacts yet.

---

### Sub-tier A1.4 — Cross-Runtime Hosts, AOT Native Hosts, Edge/DO Hosts & Sandbox/Container Platforms Built on Wasm-Compiled Kernels

#### 20. `Aditya1404Sal/wasmkernel` *(Survey Anchor Repository)*
- **Metadata:**
  - **Repo URL:** https://github.com/Aditya1404Sal/wasmkernel
  - **Local Clone Path:** `repos/a1/Aditya1404Sal__wasmkernel`
  - **Stars / Last Commit:** 76★ | `2f9781e` (2026-12-25)
  - **License:** **MIT** (`LICENSE`, all 6 Rust crates on crates.io: `wasmkernel`, `wasmkernel-sandbox`, `wasmkernel-wit`, `wasmkernel-guest`, `wasmkernel-lane`, `wasmkernel-server`) + **GPL-2.0-only** (`kernel/LICENSE-GPL-2.0`, `kernel/patches/0001..0003` & distributed kernel set `smp.wasm`) + **GPL-2.0-or-later** (`kernel/patches/0004`).
  - **Primary Language / Embeddability:** Rust (edition 2024, Rust 1.95+, **`wasmtime =48.0.10`**). Embeddable as zero-async-runtime Rust library (`wasmkernel-sandbox = "0.1"`), CLI (`wasmkernel`), **Wasm Component WIT interface (`wasmkernel:sandbox@0.1.0` via `wasmkernel-wit` + `wasmkernel-guest` for `wasm32-wasip2` agents!)**, loopback HTTP server (`wasmkernel-server`), and Golem agent integration (`integrations/golem-compute`).
- **Constraint 1 — Performance (citing `README.md`, `kernel/README.md`, `docs/wall.md`, measured 2026-12-17 on Apple M5 Pro at 1/2/4 CPUs with kernel Set Q):**
  - **First-Time Kernel AOT Compile (Cranelift):** **~0.5 s** (cached on disk as 24 MB compiled artifact).
  - **Base Build (Cold Boot):** **0.23–0.37 s** empty `prepare`; **4.2–4.5 s** with `apk add python3 git curl jq`; reloading cached base in new process **~45 ms**; `Sandboxes::new` **27–28 ms**.
  - **Warm Instantiate (`open`):** **`24–25 ms`** median from in-memory base!
  - **Live Fork (`fork`):** **`34–36 ms`** call-to-return (parent pause during live snapshot = **`9–10 ms`**!; 38–58 ms right after a command); first command in new fork **6 ms** (2–4 CPUs) / **15 ms** (1 CPU).
  - **Single-Command Overhead:** Warm `true` command = **`3.0–4.6 ms`** median!
  - **Save / Restore (`KWSNAP1` + zstd, wire-compatible both ways with Node `unkernel`!):** `save` **46–63 ms** (empty) / **0.22–0.26 s** (Python+git+curl+jq); `restore` in new process **36–51 ms** (empty) / **~0.1 s** (Python+git+curl+jq). Note from `SECURITY.md`: off macOS, forking/saving a written data disk does a sparse copy (not reflink clone), pausing for seconds.
  - **CPU Execution Model & Optional Native Lane:** By default 100% pure Wasm in Wasmtime 48 (Cranelift AOT for kernel + `kwemu`, **zero Node/JSPI**, **1–16 SMP CPUs** with patch `0004` preserving all 6,530 `atomic.fence` barriers that Binaryen `-O2` otherwise stripped!). **Experimental opt-in Native Lane (`crates/wasmkernel-lane`, off by default, macOS arm64 only):** runs guest EL0 directly on Apple Silicon via Hypervisor.framework while keeping Linux kernel authority in Wasm — backed by a **Lean 4 formal verification proof (`proofs/wall/`, Lean 4 v4.37.1)** proving outer fence + inner legal-TLB isolation across 1–64 CPUs + ring/exit modes, tied to Rust code by **37,126 trace vectors**!
  - **Concurrency Limits:** On Linux, **`vm.max_map_count`** bounds concurrent sandboxes per process (`Sandboxes::new` auto-caps `limits.max_sandboxes` to fit). Patch `0001` fixes secondary CPU panic wait leaks so Wasmtime cleanly tears down threads after guest panic.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Real Linux 7.x Kernel + Sv48 MMU + custom arm64 vDSO via Set R patch `0003`)**.
  - **Guest OS & Arch:** Unmodified **`aarch64` Alpine 3.24.4** (`alpine.erofs` + `/etc/kw-apk-enable` for `main`+`community` `apk`). Full Linux POSIX (`fork`, threads, pipes, signals, `epoll`, sockets, `python3`, `git`, `curl`, `jq`, compilers, local servers).
  - **Isolation & Egress (`SECURITY.md`):** Default `Egress::None` (zero DNS/connections); explicit domain allowlist (`Egress::allow_hosts`), time/output `Limits`, per-sandbox host memory/CPU caps. `wasmkernel-server` explicitly flagged *"not hardened yet for other people's accounts"*.
  - **Supported Hosts:** **macOS (`arm64` tested; `x86_64` untested) and Linux (`arm64` & `x86_64`, fully unprivileged — works in unprivileged K8s Pods)**. **No Windows or Web browser support.**
- **Constraint 3 — Footprint & Resource Consumption (`gh release view kernels-d972500-d7.1-wkcpu.2-vdso.2-fence.1` + `README.md`):**
  - **Kernel Set Download:** **15.85 MiB (~16 MB)** total = `smp.wasm` (**11.99 MiB**, `12,573,368 B`) + `alpine.erofs` (**3.86 MiB**, `4,046,848 B`).
  - **Disk Cache & Snapshots:** Compiled Cranelift kernel cache = **24 MB** (`~/.cache/wasmkernel` or `~/Library/Caches/wasmkernel`). Saved base = **3.4–3.8 MB** (empty) / **~30 MB** (Python+git+curl+jq). Saved sandbox = **3.6–4.7 MB** (empty) / **30–32 MB** (Python+git+curl+jq).
  - **Idle RSS & Threads:** Default guest RAM = 512 MiB (`Config::memory_mib`); actual **idle host RSS = `48–100 MiB`**. Each idle sandbox adds **`3` host threads at 1 CPU, `5` threads at 2 CPUs, and `7` threads at 4 CPUs** (1 kernel thread per CPU + host driver threads).

---

#### 21. `NJannasch/unkernel-rs`
- **Metadata:**
  - **Repo URL:** https://github.com/NJannasch/unkernel-rs
  - **Local Clone Path:** `repos/a1/NJannasch__unkernel-rs`
  - **Stars / Last Commit:** 36★ | `3b8275e` (2026-12-26, `v0.17.1`)
  - **License:** Dual **MIT OR Apache-2.0** (`LICENSE-MIT`, `LICENSE-APACHE`) for Rust host/CLI/Python bindings; downloaded `unkernel.wasm` is **GPL-2.0-only** (`pithings/unkernel`), and `.ukram` live-RAM checkpoints carry upstream GPL-2.0 kernel/distro bytes (`README.md`).
  - **Primary Language / Embeddability:** Rust (`wasmtime =48.0.10`, edition 2024) + Python (`pip install unkernel-rs` wheels for Linux x86_64/aarch64, macOS arm64, Windows x64). Embeddable as Rust crate (`crates.io`), Python package (`PyPI`), standalone CLI (`unkernel-rs`), concurrent NDJSON `serve` controller, and **MCP server (`mcp`) + untrusted MCP wrapper (`wrap-mcp`)**!
- **Constraint 1 — Performance (citing `README.md` `unkernel-rs bench` on Linux x86_64 host, 128 MiB Alpine 3.24.4 guest):**
  - **Module Compile & Load:** ~2.2 s cold Cranelift AOT -> **5–6 ms** HMAC-authenticated `.cwasm` reload -> **0 ms** in-process cache.
  - **Warm Boot to first `exec("true")`:** **`~185 ms`** (64 MiB minimal) / **`254–315 ms`** (Alpine) — beating Node.js `v23.11.1` (`379 ms`).
  - **Live Fork / Snapshot Restore / Warm Pool:** 1-line `vm.fork()` (with automatic guest RNG reseeding) & `.ukram` / upstream **`KWSNAP1`** restore in **`~40 ms`**; background-replenished **`VmPool::acquire()` in `< 1 ms`**!
  - **CPU Execution & JIT:** Zero Node/JSPI (unpacks SMP delta `unkernel.kernel.smp.kwpatch` onto `wasmtime::SharedMemory` with per-CPU globals switched via `mpsc::sync_channel(1)`). Cranelift compiles guest `kwemu` JIT fragments (structurally validated by `src/jit.rs`): `seq 50000 | sort -r` = **2,419 ms** JIT ON vs 4,228 ms JIT OFF (**1.75× speedup**, vs 1,340 ms on V8/Node). Supports **1–16 vCPUs**.
  - **FS I/O:** 9P2000.L host mounts (`:ro`, `:rw`, and **in-memory Copy-on-Write `:cow`** up to 8,192 live fids with unified diff preview `workspace_diff_unified`, commit, or discard), sparse 4 GiB ext4 overlays, and Tier-A disk+workspace snapshots (`.uksnap`, up to 64 GiB logical / 256 MiB dirty blocks).
- **Constraint 2 — Simulatable System (`README.md`, `SECURITY.md`):**
  - **Fidelity Tier:** **L4 (Full Real Linux 7.3.4+ Kernel + Real Sv48 MMU — plus multi-kernel `--bundle` support)**.
  - **Guest OS & Arch:** Pinned `aarch64` Alpine 3.24.4, Debian 13, **FreeBSD 16.0-CURRENT**, **OpenBSD 8.0-current**, **Linux + OpenZFS**, and **`Linux x86_64`** (via `@JeremySu0818`/`tsirysndr` bundles), PLUS **zero-daemon HTTPS OCI image pulls** (`--image alpine:3.21`, `ubuntu:24.04`, `python:3.13-alpine`, `node:22-alpine`, up to 128 layers / 4 GiB tar, SHA-256 verified).
  - **Defense-in-Depth & Agent Security (`SECURITY.md`):**
    1. **Ring 1 (Linux only):** Outer Linux **Landlock ABI v4 + `PR_SET_NO_NEW_PRIVS`** (`--sandbox` / `--require-sandbox`) confining host FS & TCP before guest starts.
    2. **Ring 2 (Wasmtime):** Bounded `SharedMemory` (48–2048 MiB), `StoreLimits`, epoch preemption (`--vm-timeout-ms`), **Freeze-on-Ask** (pauses entire guest OS & clock on sensitive reads/writes/egress), **Level-3 VMI** (reads guest `task_struct` & TLS keys straight from `SharedMemory` for zero-MITM `--vmi-tls`), `--sinkhole` local 200-OK trap, `--secret VAR@host` host-side HTTPS credential injection with response scrubbing, and `audit-pkg` npm/pip detonation scorer.
  - **Supported Hosts:** **Linux (x86_64/aarch64, incl. unprivileged K8s Pods), macOS (arm64), and Windows (x64)** — zero Docker, zero KVM, zero WSL2, zero Node, zero root! (No browser host.)
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.17.1` + `README.md`):**
  - **Engine Binary Size:** **15 MiB** unpacked native binary (**5.58–6.68 MiB** compressed release archives across macOS/Linux/Windows; **5.9 MiB** Python wheel!).
  - **Idle / Peak Host RSS:** **`51–73 MiB`** peak RSS for 128 MiB Alpine VM (**3.2× less RAM** than Node.js's 231.9 MiB!).
  - **Snapshot Size:** `.ukram` gzipped live-RAM checkpoint ≈ **~5 MB**; downloads pinned `unkernel.wasm` (~12.7 MiB) + `alpine.erofs` (3.86 MiB) once into shared cache.

---

#### 22. `benoitc/unkernel_beam`
- **Metadata:**
  - **Repo URL:** https://github.com/benoitc/unkernel_beam
  - **Local Clone Path:** `repos/a1/benoitc__unkernel_beam`
  - **Stars / Last Commit:** 75★ | `657d915` (2026-12-15)
  - **License:** **Apache-2.0** (`LICENSE`, Erlang host) + **GPL-2.0 / GPL-2.0-or-later** (`unkernel.wasm` / FreeBSD downloaded separately).
  - **Primary Language / Embeddability:** Erlang/OTP 29 (`rebar3`) + C NIFs. Embeddable as Erlang/Elixir OTP library (`unkernel_beam:boot/1`, `exec/3`, `mount/3`, `snapshot/2`), Unix-domain control socket for Python workers, or web terminal via Livery.
- **Constraint 1 — Performance (citing `README.md` & `docs/performance.md`, Apple M5 Pro Mac mini, 24 GiB RAM, OTP 29.1.3):**
  - Uniquely offers **3 pluggable Wasm execution backends** with full side-by-side benchmarks:
    1. **`nif` (`wasm2nif` — kernel AOT-compiled to portable C11 NIF, ZERO runtime JIT / ZERO RWX executable mappings!):** First Linux command in **`137–138 ms`** (from fresh BEAM node!), first command after snapshot restore in **`33–34 ms`**! Offline `apk search` = **466–475 ms**. Runs 11–17% slower than `wasmtime` on CPU-heavy loops (`seq 300000 | sha256sum`: 1.77 s vs 1.57 s), **50–70× faster** than pure-Erlang `wasm`. At 10 busy 64 MiB workers: 218.5 jobs/min, p99 BEAM timer delay only **1.14 ms** (idle guests hold zero schedulers!).
    2. **`wasmtime` (`erlang_wasmtime` C NIF wrapping Wasmtime 51):** First Linux command **`565–892 ms`** (incl. Cranelift compile), restore **469–526 ms**, offline `apk search` **421–425 ms**, 260.5 jobs/min at 10 workers, 316.0 jobs/min at 16 workers.
    3. **`wasm` (`erlang_wasm` pure Erlang — zero native code in BEAM address space, full Erlang process fault isolation!):** Compiled unit (`make unit`, ~2 min / 3.5 GB build) boots in **2.10–4.1 s** (interpreted 23.5–25.6 s), warm `exec/3` **34–39 ms**, restore **0.88–1.9 s**. Concurrency sweep (zlib 1.3.1 C compile with TinyCC in 64 MiB Alpine workers): scales cleanly to **10 busy workers** (5.23 builds/min, p99 timer delay 4.16 ms), peaks at **16 workers** (5.98 builds/min), degrades at 24 workers.
  - **Snapshot Portability:** `uk_snapshot` files (**6.28 MiB** saved in **182 ms** for provisioned Alpine workspace) are **cross-backend portable** (save on `wasm`, restore on `nif` or `wasmtime`!).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Real Linux 7.3.8+ AND FreeBSD 16-CURRENT Kernels in Wasm)**.
  - **Guest OS & Arch:** Unmodified **`aarch64`** Alpine, Debian, custom headless `beam-linux`, and **FreeBSD 16-CURRENT** (`kernel => freebsd`). Single CPU (UP), console, 9P host mounts, vsock, TCP/UDP host networking; no display/GPU/audio/USB.
  - **Supported Hosts:** **Linux (x86_64, arm64) and macOS (Apple Silicon)** with Erlang/OTP 29 (works unprivileged in K8s Pods; `nif` backend even works in strict **no-JIT / W^X** environments!).
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.3.0` + `docs/performance.md`):**
  - **Release Bundles:** Prebuilt OTP 29 deployment archives (kernel + compiled unit + NIF) = **17.45–19.53 MiB** tar.gz; FreeBSD kernel + image = 5 MB + 52 MB.
  - **Peak Node RSS (512 MiB Alpine guest):** **`nif` = `153–154 MiB`** (64 MiB worker: **125 MiB** for 1 worker, **415 MiB** for 10 workers, **611 MiB** for 16 workers!!); `wasmtime` = **562–567 MiB** (854 MiB for 10 workers); `wasm` pure-Erlang = **1,093–1,113 MiB** (590–600 MiB with `memory => native`, 3,947 MiB for 10 workers). Minimum viable Alpine C-build RAM = **64 MiB** (32 MiB OOMs).

---

#### 23. `SbinFZ/app-os-vm` (`UnkernelDebian`)
- **Metadata:**
  - **Repo URL:** https://github.com/SbinFZ/app-os-vm
  - **Local Clone Path:** `repos/a1/SbinFZ__app-os-vm`
  - **Stars / Last Commit:** 7★ | `62cd94d` (2026-12-01)
  - **License:** **MIT** (`LICENSE`) for app/drivers; transpiles `unkernel.wasm` (**GPL-2.0-only** Linux + **GPL-2.0-or-later** `kwemu`) via `wasm2c` into `libunkernel.a` (implying GPL obligations on redistributed compiled `.ipa`).
  - **Primary Language / Embeddability:** Objective-C, C11, ARM64 Assembly (`uk_co_switch`). Native iOS/iPadOS UIKit app (`.ipa`, sideloadable without jailbreak or JIT entitlements).
- **Constraint 1 — Performance (citing `README.md`):**
  - **Boot Latency:** **`157 ms`** kernel boot to Debian 13 shell on physical **iPhone 15 Pro Max** (`~145 ms` on Apple Silicon iOS Simulator)!
  - **Execution Model:** Ahead-of-time static transpilation via WABT **`wasm2c --num-outputs=8`** (~1.47M lines of C -> `libunkernel.a`), compiled with Clang (`-DWASM_RT_USE_MMAP=0 -DWASM_RT_MEMCHECK_BOUNDS_CHECK=1`), paired with a **naked ARM64 assembly coroutine switcher (`uk_co_switch`)** replacing JSPI across dedicated 512 KiB kernel task stacks. Forces **`jit=0`** (`kwemu` decoded-instruction interpreter) so **zero runtime JIT / RWX entitlements** are needed on locked-down iOS!
  - **I/O & Display:** Pure C/Obj-C paravirtual drivers (`kwblk` 4 KiB CoW hash overlay persisted to `Documents/debian_cow.overlay`, `kwfb` `/dev/fb0` at 30–60 FPS via `CADisplayLink`, `kwinput` `evdev`, `kwvsock`/`kwtty` multi-tab PTY + background pipes, `UKNetStack` SLIRP user-space NAT).
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.3.4+ `arch/wasm` Sv48 MMU)**. Runs unmodified **Debian 13 (Trixie) `arm64`** ELF binaries (`bash`, coreutils, `glimmer`, custom `/dev/fb0` multi-window desktop, TCP/UDP tools). Single CPU, `jit=0`; strictly confined to iOS app sandbox (no raw RF/USB/Wi-Fi monitor mode). **Hosts:** Native **iOS 16+ / iPadOS** only (no WebView, no JS engine, no JIT!).
- **Constraint 3 — Footprint:** `debian.erofs` = **74 MiB** read-only + 4 GiB sparse ext4 CoW overlay; guest RAM = **512 MiB** bounds-checked heap; `libunkernel.a` statically linked into app Mach-O binary.

---

#### 24. `r33drichards/unkernel-shell-sdk`
- **Metadata:**
  - **Repo URL:** https://github.com/r33drichards/unkernel-shell-sdk
  - **Local Clone Path:** `repos/a1/r33drichards__unkernel-shell-sdk`
  - **Stars / Last Commit:** 0★ | `d34ca6e` (2026-11-29)
  - **License:** **MIT** (`LICENSE`, SDK source); supervises pinned `unkernel` Node runtime (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** Rust + **UniFFI** (generates **Python, Swift, and Kotlin** native host bindings). Supervises a local Node 24+ child running `unkernel` (NOT a native Wasmtime port).
- **Constraint 1 — Performance:** Inherits Node `unkernel` boot/exec performance; adds `checkpoint(path)` / `restore(config, path)` + `attach_terminal(id)` resuming the exact live Bash PID, local variables, functions, and cwd.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`)**. Uniquely mounts signed **`aarch64-linux` Nixpkgs closures** read-only at `/nix/store` (zero guest Nix daemon or WASI cross-compilation!) for arbitrary native Linux CLI tools (`ripgrep`, etc.). No guest networking; 8 attached PTYs max; experimental single-user local SDK. **Hosts:** Native Linux and macOS with local Node 24+ and Nix (not iOS/Android).
- **Constraint 3 — Footprint:** Fixed **128 MiB** guest RAM budget, RAM-backed root overlay (persists only via mode-`0600` unencrypted checkpoints), ~19 KB repo + Node/unkernel + Nix store closure.

---

#### 25. `nautrahq/nautra-linux`
- **Metadata:**
  - **Repo URL:** https://github.com/nautrahq/nautra-linux
  - **Local Clone Path:** `repos/a1/nautrahq__nautra-linux`
  - **Stars / Last Commit:** 0★ (parent `nautrahq/nautra` 4★) | `19bda5b` (2026-12-13)
  - **License:** Dual **MIT OR Apache-2.0** (`LICENSE-MIT`, `LICENSE-APACHE`) + **GPL-2.0-only** for SHA-256-pinned fetched `unkernel.wasm`.
  - **Primary Language / Embeddability:** Almide + Rust native Wasmtime host (evolved from `unkernel-rs 0.11.3`), embedded inside `nautra run --linux`.
- **Constraint 1 — Performance:** Native Wasmtime host (no Node/JSPI/KVM/root); cites **`12 µs` guest disk read** latency; supports immutable `checkpoint` -> repeatable `pipe` and vsock `join --port 900` resumes (reseeding kernel RNG on each resume).
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel` `aarch64`)**. Runs unmodified `aarch64` Linux images with host directory shares and vsock server joining; capability/secret gating lives in parent `nautra`. **Hosts:** Native Linux/macOS (unprivileged process).
- **Constraint 3 — Footprint:** Embedded inside `nautra` binary; downloads SHA-256-verified `unkernel.wasm` + disk images into host cache.

---
#### 26. `adrianliechti/timmy`
- **Metadata:**
  - **Repo URL:** https://github.com/adrianliechti/timmy
  - **Local Clone Path:** `repos/a1/adrianliechti__timmy`
  - **Stars / Last Commit:** 3★ (`v0.2.8` released 2026-12-25) | `e07b3f6` (2026-12-25)
  - **License:** **No root `LICENSE` file in repository as of `e07b3f6`** (note license hygiene gap!). Embeds `adrianliechti/roomette` (**MIT** host + **GPL-2.0-only** Linux 7.4 kernel) + pinned Alpine/BuildKit/`crun` guest image.
  - **Primary Language / Embeddability:** Pure Go (1.27.4+). Single standalone executable (`timmy`) OR embeddable Go CLI package (`github.com/adrianliechti/timmy/cli`).
- **Constraint 1 — Performance (citing `README.md`):**
  - **Container Cold Start (`timmy run --rm alpine true`, idle 4-core x86-64 Linux):** **`0.40 s`** (1 CPU), **`0.47 s`** (2 CPUs), **`0.48 s`** (4 CPUs); 8 GiB guest RAM adds +0.07 s.
  - **Layer Caching & Builds:** Unpacks each OCI image once onto a cached disk (keeps last 8 images), then gives each container an instant sparse CoW delta layer (~2× faster subsequent `python:3.13-slim` starts). BuildKit runs in its own guest (default half host CPUs, 2–16 CPUs, 4 GiB RAM). Heavy `go build -a std` on busy 4-core host: 480 s (1 CPU) / 474 s (2 CPU).
  - **Execution Model:** Inherits `roomette`'s Wasm-to-native Linux 7.4 kernel + AArch64 (SVE) & x86-64-v3/v4 (AVX-512) binary translators (automatically picks host-matching OCI arch, seamlessly translates the other!).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Linux 7.4 Kernel + `crun` + BuildKit + Docker Engine API v1.47)**.
  - **Guest OS & Workloads:** Runs unmodified **`linux/arm64` AND `linux/amd64`** OCI images, multi-platform `Dockerfile` builds (`timmy build`, `docker buildx`), `timmy compose run`, AND full **`timmy daemon`** compatible with `docker` 29, `docker compose` 5, Testcontainers (with Ryuk), and Dev Containers CLI! Supports `virtio-fs` mounts (including NTFS WSL LX symlinks on Windows without Admin/Dev Mode!), shared host `localhost` loopback, `--network isolated|public-only|private`, `--cap-add`, and enterprise proxy/CA injection.
  - **Supported Hosts:** **macOS (`arm64` & `amd64`), Linux (`arm64` & `amd64`, incl. unprivileged K8s Pods), and Windows (`amd64` & `arm64`)** — all CI-tested on GitHub hosted runners (`ubuntu-24.04`, `ubuntu-24.04-arm`, `windows-2025`, `macos-15`, `macos-15-intel`) with zero hypervisor or root!
- **Constraint 3 — Footprint (`gh release view v0.2.8` + `README.md`):**
  - **All-in-One Binary Archive:** **`37.85 – 38.59 MiB`** tar.gz across all 6 OS/arch pairs (includes Go runtime + `roomette` Linux 7.4 Wasm kernel + embedded Alpine + BuildKit + `crun`!).
  - **Memory:** Default container = 1 CPU, 2 GiB guest RAM (lazy-touched via `virtio-balloon` on Linux/macOS; **commits upfront on Windows**, so 10 Compose services commit 20 GiB unless `mem_limit` is set).

---

#### 27. `fzakaria/tabc`
- **Metadata:**
  - **Repo URL:** https://github.com/fzakaria/tabc
  - **Local Clone Path:** `repos/a1/fzakaria__tabc`
  - **Stars / Last Commit:** 563★ | `81a1835` (2026-12-09, `v1.3.0`)
  - **License:** **MIT** (`LICENSE`) for `tabc`; boots `unkernel` (**GPL-2.0** kernel / MIT SDK).
  - **Primary Language / Embeddability:** Go + TypeScript/Chromium tab host. Single binary `tabc` (also acts as `tocker` daemonless Docker/Compose wrapper, or `runc`-drop-in OCI runtime for Docker/Podman).
- **Constraint 1 — Performance (`README.md`):**
  - **Execution & Live Snapshots:** Spawns a headless (or visible `--open`) Chromium tab running `unkernel`; OCI layers are served on demand from the Go supervisor (never unpacked upfront). **`tabc park <container> warm.snap`** captures live running memory while the container keeps running; **`tabc restore warm.snap`** resumes the live process in **~1 s** (with kernel RNG reseeded, sockets reset; also supports tab-to-tab handoff). Default 2 vCPUs.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Real Linux 7.3 `unkernel` inside Chromium's browser sandbox)**.
  - **Guest OS & Workloads:** Unmodified `linux/arm64` OCI images (`alpine`, `python:3.13-alpine`, `nginx:alpine`, `redis`, `debian bash`, multi-service `tocker compose up` with 1 tab per service), `-p` port publishing, `-v` live mounts (on Windows all files appear root-owned), `--network` DNS.
  - **Supported Hosts:** **Linux, macOS, and Windows** (x86-64 & arm64) without Docker/KVM/VM — requires local Chrome, Chromium, or Edge executable (`TABC_CHROMIUM`).
- **Constraint 3 — Footprint (`gh release view v1.3.0`):**
  - **Binary Archive:** **`13.86 – 14.34 MiB`** tar.gz/zip across Linux/macOS/Windows (`amd64`/`arm64`), excluding Chrome/Chromium browser process overhead (which adds Chromium's multi-process tab RAM on top of guest RAM).

---

#### 28. `taeold/unoci`
- **Metadata:**
  - **Repo URL:** https://github.com/taeold/unoci
  - **Local Clone Path:** `repos/a1/taeold__unoci`
  - **Stars / Last Commit:** 69★ | `9646953` (2026-12-13)
  - **License:** **MIT** declared in `cli/package.json` (no root `LICENSE` file); depends on `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** JavaScript/TypeScript + Rust (`unoci.wasm` EROFS converter). Embeddable via `npx @unoci/cli` (Docker + Compose CLI without daemon) or `unoci.dev/v0/...` HTTP Range EROFS URLs passed directly to `unkernel`.
- **Constraint 1 — Performance (citing `README.md` measured stock OCI entrypoint startups):**
  - `nats:2-alpine` **2.5 s**, `nginx:alpine` **2.7 s**, `mailpit` **3.0 s**, `redis:7-alpine` **3.2 s**, `memcached:1-alpine` **3.5 s**, `valkey:8-alpine` **3.7 s**, `caddy:2-alpine` **7.3 s**, `mongo:7` **8.0 s**, `postgres:17-alpine` **~43 s cold / 3.5 s warm** (with named volume), `mariadb:11` **~119 s cold / ~44 s warm**.
  - **CPU Slowdown Reported:** Explicitly notes **~2–3× slower on Redis** and **~5–8× slower on heavy SQL DDL** than native Docker due to `kwemu` JIT.
  - **Lazy Streaming:** LZ4-compressed EROFS fetched in 256 KiB HTTP 206 Range chunks; a cold Python boot reads **< 5%** of the image.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `linux/arm64` OCI images only)**. Full `docker` & `docker compose` CLI parity (`run`, `exec`, `logs`, `cp`, `up --wait`, `depends_on`, healthchecks, named ext4 volumes, live bind mounts, container-to-container DNS; no `docker build`). **Hosts:** Node 24.20+, Bun 1.3+, JSPI browsers (via `unoci.dev`), self-hosted proxy on Node/Bun/Cloudflare Workers.
- **Constraint 3 — Footprint:** Hard proxy caps: `MAX_IMAGE_UNPACKED_MIB = 384`, `MAX_LAYER_COMPRESSED_BYTES = 100 MiB`, 80k inodes/layer. Shares common base layers across images.

---

#### 29. `OskarLebuda/untainer`
- **Metadata:**
  - **Repo URL:** https://github.com/OskarLebuda/untainer
  - **Local Clone Path:** `repos/a1/OskarLebuda__untainer`
  - **Stars / Last Commit:** 59★ | `eaf4a58` (2026-12-18, `v0.2.0`)
  - **License:** **MIT** (`LICENSE`, `THIRD-PARTY.md`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript (`pnpm add untainer`). Node 24.20+ & browser Web Worker SDK (`createRuntime`, `rt.run`, `web.fetch`) + CLI (`untainer build node:24-alpine`).
- **Constraint 1 — Performance:** Inspired by eStargz & Nydus — converts OCI images into content-addressed static chunk files on EROFS with startup prefetching so containers boot before downloading the full image; runs in a Web Worker (`worker: true`) by default.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `linux/arm64` OCI images)**. Runs web servers, Compose stacks, Node/Alpine containers with Wisp browser networking (`#13`), 9P, and vsock HTTP forwarding (`web.fetch`). **Hosts:** Node 24.20+ and JSPI browsers.
- **Constraint 3 — Footprint:** `memoryMiB: 256` default browser example + static chunked EROFS micro-images hosted on GitHub/static CDN + `unkernel` npm bundle.

---

#### 30. `taeold/undocker`
- **Metadata:**
  - **Repo URL:** https://github.com/taeold/undocker
  - **Local Clone Path:** `repos/a1/taeold__undocker`
  - **Stars / Last Commit:** 42★ | `c6ae588` (2026-11-22)
  - **License:** **MIT** (`package.json`, `README.md`; no root `LICENSE` file) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** JavaScript / Vite web app (`undocker.web.app`).
- **Constraint 1 — Performance:** Browser downloads OCI layers, decompresses via Web `DecompressionStream`, mounts over 9P into `unkernel`, unpacks into `tmpfs`, stacks via `overlayfs`, and launches via `unshare` + `chroot`.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `linux/arm64`)**. Minimal `/bin/docker` script (`pull`, `run`, `ps`, `images`, `exec`, `logs`, `kill`); starter mirrored images (`alpine`, `nginx:alpine-slim`, `python:3.13-alpine`, `fbdoom`); no `iptables` bridge networking or `seccomp`; arbitrary Docker Hub/GHCR pulls require local CORS proxy. **Hosts:** JSPI browsers.
- **Constraint 3 — Footprint:** Tiny Vite web app + `unkernel` bundle; unpacked layers live in guest `tmpfs` RAM.

---

#### 31. `nyacg/computer-made-of-pages`
- **Metadata:**
  - **Repo URL:** https://github.com/nyacg/computer-made-of-pages
  - **Local Clone Path:** `repos/a1/nyacg__computer-made-of-pages`
  - **Stars / Last Commit:** 100★ | `1063b07` (2026-12-08)
  - **License:** **MIT** (`LICENSE`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript on **Cloudflare Workers + Durable Objects + R2 + SQLite**. HTTP `/exec`, WebSocket terminal, CGI/port `/root/hooks`, cron alarms, and `/m/ID/fork`.
- **Constraint 1 — Performance (citing `README.md` & `docs/results.md`, production CF Durable Objects, `unkernel 0.2.0`, `jit: false`, 64 MiB RAM):**
  - **Boot Latency:** Local `wrangler dev` **0.13–0.3 s**; production CF Durable Object cold boot **3.1–3.8 s** (lazy `pump`/`direct` mode; 1 s from edge cache, ~5–10 s after idle tidy).
  - **Live Disk Fork:** **`53 ms`** inside Durable Object (`1.3 s` HTTP round-trip); shares all immutable R2 64 KiB pages (8 bytes/page map copy only) and boots independent fork in ~3.9–5 s!
  - **HTTP Hook Latency:** Warm `run` hook **0.1–0.3 s**; warm `port` hook (Python HTTP server) **0.12 s** (9.8 s cold); sleeping machine wake **2.5–6 s**.
  - **I/O & CPU Throughput:** `jit: false` interpreter hashes at **2–3 MB/s** (`sha256sum` 16 MiB = 6.0 s). Cold 16 MiB disk read = **2.1–2.3 s** from R2, **0.50–0.65 s** from edge cache, **0.20 s** (~80–120 MB/s) from DO SQLite cache.
  - **Known Edge Failure Modes (`docs/results.md`):** Occasional DO 128 MB isolate memory reset on back-to-back reboots (auto-retried 3×); unresolved occasional guest livelock until 5-min CPU limit (`limits.cpu_ms = 300s`).
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64` Alpine 3.24)**. Even runs **Cloudflare's own 159 MB `workerd` glibc binary** inside the 64 MiB Linux guest (demand-paged via MMU, 32–35 MB RSS, running an inner Durable Object inside Linux inside a Durable Object!). Outbound TCP ports 80/443 only (≤16 sockets, private IPs blocked), DoH DNS, host-command `agent` on Workers AI. **Hosts:** Cloudflare Workers Paid (Durable Objects + R2) or local `wrangler dev`.
- **Constraint 3 — Footprint:** **64 MiB guest RAM** inside 128 MiB DO isolate; **100 GB logical sparse ext4** starts at only **45–165 non-zero 64 KiB pages** in R2; automated idle tidy swept 585 machines from 30.4 GB down to **0.07 GB** SQLite! Operating cost cited as ~0.5¢/hour active.

---

#### 32. `acoyfellow/spore`
- **Metadata:**
  - **Repo URL:** https://github.com/acoyfellow/spore
  - **Local Clone Path:** `repos/a1/acoyfellow__spore`
  - **Stars / Last Commit:** 46★ | `bf35a41` (2026-12-24)
  - **License:** **MIT** (`LICENSE`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** JavaScript/TypeScript (Effect v4) on Cloudflare Durable Objects. Unified 5-front-door platform: Web Workbench, Two-Way Git Smart HTTP, Streamable HTTP MCP (27 tools), OpenAPI REST, WebSocket PTY + CLI (`bin/spore.mjs`).
- **Constraint 1 — Performance (citing `README.md` & `gh release view kernel-core-tiny-v7.3.4`):**
  - **Ultra-Shrunk Kernel (`core-tiny.wasm`, `kw_tiny.config`, `-Os`, `KWEMU_JIT=0`, desktop drivers stripped):** **`5.86 ms` V8 compile**, **`4 ms` sidecar Worker startup**, **`~21 ms` Linux 7.3 boot** inside a Cloudflare Durable Object!
  - **Snapshots & Rewind:** Transactional 25-step DO SQLite workspace history + **RAM page-delta snapshots** + workspace fork (`POST /api/fork`, copies files only, not live processes) + dry-run `shadow: true` execution.
  - **Security Overhead:** Synchronous kernel-boundary syscall enforcement (`kw_warden` + 8-byte temporal bitboard blocking `openat`/`execve`/`connect` with `-EPERM`), `semguard` Datalog checks, and Ed25519 hash-chained execution receipts.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.3.4+ `unkernel`, `aarch64`, 64 MiB RAM, `jit: false`)**. Runs static `aarch64-linux-musl` binaries (`jq`, `qjs`, `sqlite3`, plus lazy R2 `/opt/spore` toolchain: `tcc`, `micropython`, `lua`, `janet`, `esbuild`, `rg`, `valkey`, `nats`, `typst`, `opa`) with Plan 9 `/workspace` & `/mnt/*` VFS mounts; airgapped by default (secret-taint-aware HTTP egress proxy). **Hosts:** Cloudflare Workers Paid (SQLite DO + R2) or local `npm run dev`.
- **Constraint 3 — Footprint (`gh release view kernel-core-tiny-v7.3.4` + `README.md`):**
  - **`core-tiny.wasm` = `4.99 MiB` raw / `1.702 MiB` gzip-9** (**−54.7%** smaller than stock 3.76 MiB gzip `unkernel`! Sidecar Worker `spore-kernel-exec` = **1.904 MiB total gzip**).
  - Full Spore Worker bundle (including `unkernel.wasm` + static `jq`/`qjs`/`sqlite3`) ≈ **4.96–8.1 MiB gzip** (fits under Cloudflare Workers Paid 10 MiB limit); guest RAM = **64 MiB**.

---

#### 33. `southpolesteve/computerplease`
- **Metadata:**
  - **Repo URL:** https://github.com/southpolesteve/computerplease
  - **Local Clone Path:** `repos/a1/southpolesteve__computerplease`
  - **Stars / Last Commit:** 38★ | `05175e1` (2026-12-01)
  - **License:** **MIT** (`LICENSE`) + **GPL-2.0-or-later** (`image/kw-sshd`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript + Go-in-Wasm SSH gateway (`Spectrum TCP :22 -> Worker -> Durable Object`).
- **Constraint 1 — Performance (`README.md`):** Pioneered running `unkernel` inside Cloudflare Durable Objects, contributing the critical `workerd` fixes (`Atomics.waitAsync` out-of-request guard and JSPI parked-stack leak patch on kernel stop). Keeps all SQLite block reads synchronous to avoid `workerd` Promise stalls; 1 live kernel per isolate thread (500 ms lease); 5-min DO CPU limit.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel` rebuilt with `CONFIG_SWAP`, `ZSWAP`, `ZRAM` lz4/lzo!)**. Persistent SSH-keyed `aarch64` Alpine VM (`ssh ssh.computerplease.dev`) with `dropbear`, `bash`, `codex`, `bubblewrap`, host-bridged `agent` (Workers AI), outbound TCP 80/443 (with demo MITM CA for Cloudflare IP ranges). **Hosts:** Cloudflare Workers Paid + Spectrum TCP (or local `npm run dev` on port 2222).
- **Constraint 3 — Footprint:** **64 MiB guest RAM** + **128 MiB SQLite-backed guest swap** + **128 MiB SQLite-backed ext4 disk** (~101 MiB free at first boot); max 2 sessions/VM.

---

#### 34. `NotASithLord/peerd`
- **Metadata:**
  - **Repo URL:** https://github.com/NotASithLord/peerd
  - **Local Clone Path:** `repos/a1/NotASithLord__peerd`
  - **Stars / Last Commit:** 439★ | `232f0a7` (2026-12-13)
  - **License:** **Apache-2.0** (`LICENSE`) + vendored `unkernel` (`MIT AND GPL-2.0-only`, SHA-256 pinned in `extension/vendor/vendor.lock.json`).
  - **Primary Language / Embeddability:** Zero-build vanilla JS/ESM Chrome & Firefox MV3 browser extension (`peerd-engine` WebVM actor).
- **Constraint 1 — Performance:** Runs `unkernel` Linux WebVMs inside isolated dedicated browser Worker heaps alongside sealed JS Notebooks and WASI actors; zero npm runtime deps; automated red-team verification suite (`docs/security/RED-TEAM-RESULTS.md`).
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64`)** exposed to browser-native AI agents with keyless per-environment actors, strict egress policy gates, and OPFS persistence. **Hosts:** WebVMs are **Chromium MV3 only** (Firefox MV3 runs Notebooks/Apps without WebVM).
- **Constraint 3 — Footprint:** Vendored `unkernel` inside extension package; OPFS storage + dedicated Worker heap per active WebVM.

---

#### 35. `gregbell/unlab`
- **Metadata:**
  - **Repo URL:** https://github.com/gregbell/unlab
  - **Local Clone Path:** `repos/a1/gregbell__unlab`
  - **Stars / Last Commit:** 186★ | `96a6097` (2026-12-09)
  - **License:** **MIT** (`LICENSE`) + custom-rebuilt `unkernel` Linux kernel (`GPL-2.0-only` patches in `kernel/patches/linux/`).
  - **Primary Language / Embeddability:** TypeScript + custom Linux kernel config + Go (`tailcat` SSH sharing) + Node CLI/MCP (`npx unlab.run`, `npx unlab.run mcp`) + Chrome WebMCP.
- **Constraint 1 — Performance (`README.md`):** Boots up to **16 concurrent Linux VMs** wired across **8 virtual L2 switches** (real 802.1w RSTP failover in <1 ms, 802.1Q VLAN trunks, `netem` delay/loss/reorder/rate/MTU impairment, 10k-frame `.pcap` capture) inside ONE browser tab! Disk checkpoints run live (~10 s/GiB; restore ~20 s/GiB, disks only, no RAM checkpoint).
- **Constraint 2 — Simulatable System:** **L4 (Custom-built Linux 7.x `unkernel`, `aarch64` Alpine, Debian, and preloaded `lab` image with `iproute2`, `tcpdump`, `curl`, `dig`, `ssh`/`sshd`, `nginx`, `strace`, `e2fsprogs`)**. 2 vCPUs default per VM; supports `ssh`/`scp`/`rsync` via local CLI (`*.unlab`) and remote SSH sharing over Tailcat DERP. **Hosts:** Desktop browsers (Chromium 155 tested; COOP/COEP for SMP) + Node 22.12+ CLI/MCP bridge (Linux/macOS).
- **Constraint 3 — Footprint (`README.md`):** Each VM defaults to 256 MiB guest RAM + sparse 4 GiB IndexedDB disk (up to 4 extra 64 GiB disks). **Measured real multi-VM density: 16 idle 256 MiB Alpine VMs (4 GiB configured) consumed only `~1.2 GiB` total browser RAM** (~75 MiB actual RSS/VM!).

---

#### 36. `aravind-manoj/BrowserLinux`
- **Metadata:**
  - **Repo URL:** https://github.com/aravind-manoj/BrowserLinux
  - **Local Clone Path:** `repos/a1/aravind-manoj__BrowserLinux`
  - **Stars / Last Commit:** 112★ | `255868f` (2026-12-05, `v0.1.2`)
  - **License:** **MIT** (`LICENSE`, `THIRD-PARTY.md`) + downloaded `unkernel` releases (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript / Bun / Tailwind Chrome 137+ MV3 side-panel extension.
- **Constraint 1 — Performance:** Runs up to 4 active `unkernel` Web Workers concurrently by default (configurable vCPU/RAM budgets, JIT toggle) supervised by a hidden `vm-host` extension page; supports on-demand & auto RAM-snapshot **Suspend/Resume** preserving running processes.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64` Alpine/Debian)**. Exposes full `unkernel` device suite in Chrome: `/dev/fb0`, `virtio-gpu` (OpenGL/Vulkan/VA-API), audio/mic/camera, Web Serial, WebUSB, Web Bluetooth, Tailscale exit nodes, FreeWisp/custom Wisp, and sandboxed local guest HTTP preview. **Hosts:** Chrome 137+ unpacked extension (cannot list on Chrome Web Store due to remotely downloaded Wasm policy).
- **Constraint 3 — Footprint (`gh release view v0.1.2`):** Extension ZIP = **`1.47 MiB`** (`browserlinux-0.1.2-chrome.zip`); kernels & distro images downloaded & shared across VMs in Chrome profile; default VM = 1 vCPU, 512 MiB RAM, sparse 4 GiB persistent data disk.

---

#### 37. `lukeed/cryosleep`
- **Metadata:**
  - **Repo URL:** https://github.com/lukeed/cryosleep
  - **Local Clone Path:** `repos/a1/lukeed__cryosleep`
  - **Stars / Last Commit:** 19★ | `5a62de3` (2026-12-01, `v0.1.2`)
  - **License:** **MIT** (`license`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript monorepo (`@cryosleep/{pod,intercom,blackbox,shuttle,bridge,preflight,wisp}`, CLI `cryosleep`, GitHub Action `preflight`).
- **Constraint 1 — Performance:** Freezes live `unkernel` Linux machines mid-command into `age`-encrypted gzip pods (key stays in URL `#fragment` so server stores ciphertext only); supports cross-device handoff (`shuttle`), WebRTC multiplayer shared terminals (`bridge`), and PR preview pods (`preflight`). Restores require exact matching `unkernel` build.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64` Alpine/Debian)**. **Hosts:** JSPI browsers (Chrome 137+, Firefox 153+, Safari 27+), Node, Bun (`bunx cryosleep`), and GitHub Actions.
- **Constraint 3 — Footprint (`README.md`):** Idle Alpine encrypted pod ≈ **`~5 MB`**.

---

#### 38. `jauntsh/jaunt` (formerly `denyszhak/jaunt`)
- **Metadata:**
  - **Repo URL:** https://github.com/jauntsh/jaunt (redirects from `denyszhak/jaunt`)
  - **Local Clone Path:** `repos/a1/jauntsh__jaunt`
  - **Stars / Last Commit:** 15★ | `7a0d371` (2026-12-06)
  - **License:** **MIT** (`LICENSE`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript SDK (`@jauntsh/sdk`), CLI (`jaunt`), self-hosted S3 + Postgres/SQLite checkpoint server.
- **Constraint 1 — Performance (citing `README.md`, Apple Silicon Mac, Node 24, 100 Mbit/s paced S3 link):**
  - **Restore Latency (incl. download):** **`0.70 s`** (256 MiB idle Alpine), **`1.23 s`** (1 GiB idle Alpine), **`3.58 s`** (256 MiB with 32 MiB random RAM data).
  - **Incremental Checkpointing:** Uploads only changed encrypted chunks; supports live save while running, rollback (`machine.rollback`), immutable share links, and local ↔ browser ↔ cloud handoff preserving PIDs and in-memory shell state.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64` Alpine/Base)**. Open TCP sockets reset on restore; host mounts stay on original host; destination requires identical kernel build & CPU count. **Hosts:** Node 24+, JSPI browsers (incl. phones), cloud hosts.
- **Constraint 3 — Footprint (`README.md`):** First checkpoint upload = **`4.15 MiB`** (256 MiB idle) / **`4.74 MiB`** (1 GiB idle) / `36.16 MiB` (32 MiB incompressible random RAM); repeat incremental save = **`381 – 534 KiB`**!

---

#### 39. `benoitpetit/bocal`
- **Metadata:**
  - **Repo URL:** https://github.com/benoitpetit/bocal
  - **Local Clone Path:** `repos/a1/benoitpetit__bocal`
  - **Stars / Last Commit:** 9★ | `e9701b6` (2026-12-25)
  - **License:** **MIT** (`LICENSE`, `docs/licenses/`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** TypeScript + Go; local daemon (`bocal daemon start`), CLI (`bocal sandbox create|exec|destroy`), and stdio MCP server (`bocal serve --stdio`).
- **Constraint 1 — Performance:** Daemon-managed local `unkernel` Alpine sandboxes with async status polling and exec; no published latency benchmarks.
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64` Alpine)**. Explicitly warns *"experimental and single-user, not a boundary for hostile workloads"*. **Hosts:** Linux x86_64 (verified reference host), macOS arm64 (supported with degraded host isolation).
- **Constraint 3 — Footprint:** Fetches dedicated `bocal-unkernel-aarch64-v1` guest image from GitHub Releases into local cache.

---

#### 40. `xbtoshi/unkernel-box`
- **Metadata:**
  - **Repo URL:** https://github.com/xbtoshi/unkernel-box
  - **Local Clone Path:** `repos/a1/xbtoshi__unkernel-box`
  - **Stars / Last Commit:** 5★ | `26d59cd` (2026-12-04, `v0.1.1`)
  - **License:** **MIT** (`LICENSE`) + `unkernel` (`MIT AND GPL-2.0-only`).
  - **Primary Language / Embeddability:** JavaScript/ESM npm package (`unkernel-box`), CLI (`npx unkernel-box`), zero-dependency stdio MCP server (`unkernel-mcp` exposing `unkernel_exec` and persistent `unkernel_session_*`), and JS SDK (`bootSandbox`).
- **Constraint 1 — Performance (`README.md`):** Claims **`~50 ms` (`< 100 ms`)** air-gapped base shell boot on Node 24+ (zero download); outputs structured JSON telemetry (`boot_ms`, `exec_ms`, `fs_changes`, `net_events`).
- **Constraint 2 — Simulatable System:** **L4 (Real Linux 7.x `unkernel`, `aarch64` Base/Alpine/Debian)**. Security-hardened defaults: air-gapped by default, explicit `--allow <domain>` allowlist, RFC1918/loopback/link-local/`.local` SSRF guard, read-only `--ro` host mounts, ephemeral RAM-only `/sandbox` wiped on exit. **Hosts:** Node.js >= 24 (macOS, Linux, Windows, unprivileged Pods).
- **Constraint 3 — Footprint:** Tiny 13 KB wrapper repo + `unkernel` npm bundle (~6.28 MiB tgz) + optional cached `alpine.erofs` (3.86 MiB).

---

#### 41. `meillaya/armory`
- **Metadata:**
  - **Repo URL:** https://github.com/meillaya/armory
  - **Local Clone Path:** `repos/a1/meillaya__armory`
  - **Stars / Last Commit:** 0★ (`v0.7.0` released 2026-12-04; active `v0.8` on main) | `bae7fda` (2026-12-06)
  - **License:** Dual **MIT OR Apache-2.0** (`LICENSE-MIT`, `LICENSE-APACHE`) for JS/Rust host & CLI + **GPL-2.0** (`kwtrace.wasm` patched `unkernel` kernel).
  - **Primary Language / Embeddability:** JavaScript/Node CLI + Browser Web Worker UI (`armory serve`) + **Native Rust host (`native/`, `wasmtime = "51"`, crates `armory-core`, `armory-wasm`, `armory-host-abi`)**.
- **Constraint 1 — Performance (citing `README.md`):**
  - **Fan-out Snapshot Restore (`fire`):** Restoring 8 independent machines takes **328 ms** inline / **452 ms** across worker threads (for CPU-bound work, 8 workers beat inline 4.1×: **22.0 s vs 90.6 s**). `cluster` replays 4 identical machines from one checkpoint in **1.2 s** (0.4 s/machine, 761/761 syscalls matched).
  - **Deterministic Fault Matrix (`chaos`):** 200 fault-injected branches across 8 parallel workers on a 50-file DB fixture completed in **9.0 s wall time** (catching 50 crashes, 100 corruptions, incl. 49 simulated power-loss rollbacks to last `fsync`!).
  - **Zero-eBPF / Zero-ptrace Syscall Tracing & Gating:** Compiles `arch/wasm/kernel/kwtrace.c` and `struct kw_fault` directly into the Wasm Linux kernel — lock-free per-CPU syscall ring (8,192 records/CPU) read directly from Wasm linear memory, plus up to 16 baked-in allow/deny/redirect/short-write/SIGKILL/powerloss rules enforced with **zero host root, BTF, eBPF, seccomp, or ptrace**!
- **Constraint 2 — Simulatable System:** **L4 (Patched Linux 7.x `unkernel` with `kwtrace` + `kw_clock` replay tape, `aarch64` Alpine/Debian)**. Supports exact-time `CLOCK_REALTIME` replay, mid-execution `KW_TRAP_PARK` breakpoints (`--break openat:/etc/passwd`), and portable policies baked straight into snapshot memory. **Hosts:** Node 24+, JSPI browsers (COOP/COEP + OPFS chunk cache), and native Rust Wasmtime 51 host (`native/`).
- **Constraint 3 — Footprint (`gh release view v0.7.0` + `README.md`):**
  - **Traced Kernel:** `kwtrace.wasm` = **`14.46 MiB`** (`15,157,931 B`).
  - **Content-Addressed Chunk Store:** 256 KiB raw-hashed gzipped snapshot chunks shared across all artifacts & time-travel checkpoints (`--base` delta artifacts are only a **few KiB**!).

---

#### 42. `goccy/go-linux` + `goccy/linuxwasm2go`
- **Metadata:**
  - **Repo URLs:** https://github.com/goccy/go-linux (host library, CLI `golinux`, Docker Engine API `engine`) + https://github.com/goccy/linuxwasm2go (AOT-translated Go + Plan 9 assembly kernel module; built and SLSA-attested by `goccy/linux-wasm` `v0.5.1` using `goccy/wasm2go`)
  - **Local Clone Paths:** `repos/a1/goccy__go-linux` & `repos/a1/goccy__linuxwasm2go`
  - **Stars / Last Commit:** **802★** (`go-linux`, HEAD `56c6eb7`, 2026-12-26, latest `v0.3.0`) + **2★** (`linuxwasm2go`, HEAD `6f80d43`, 2026-12-26, latest `v0.5.0`)
  - **License:** Dual — **`goccy/go-linux` = MIT** (`LICENSE`; `internal/zstd` carries Go stdlib BSD-3-Clause); **`goccy/linuxwasm2go` = GPL-2.0-only** (`LICENSE`/`COPYING`, translated from `pithings/unkernel` commit `09fd645` `x86-exp` Linux v7.3.8 + BusyBox 1.37.0 initramfs; `kwbox` tools GPL-2.0-or-later, musl/Zig MIT). README explicitly warns that because `go-linux` statically links `linuxwasm2go`, distributing compiled binaries triggers GPL-2.0 obligations (while internal/server network execution does not).
  - **Primary Language / Embeddability:** Pure Go (`go 1.25.12`, **`CGO_ENABLED=0`**, zero Wasmtime/runtime dependency) + generated Plan 9 Assembly (`linuxwasm2go` spans 139 sub-packages `p0`–`p138`). Embeddable as Go library (`github.com/goccy/go-linux`, `oci`, `net`, `engine`), CLI (`golinux run|save|dockerd`), in-process Docker Engine API daemon (`engine.Listen` for `testcontainers-go`), and single-file self-contained binaries with `//go:embed` OCI images (`oci.Read`).
- **Constraint 1 — Performance (citing `goccy__go-linux/README.md` on Apple M5 arm64 + independent cross-runtime x64 benchmark in `mayuki__Rulidot/docs/perf/benchmark.json` on 4-core Intel Xeon 2.30 GHz Ubuntu 24.04 no-KVM):**
  - **Boot, Restore & Exec (Apple M5 arm64, `README.md`):** Base boot to first command result = **`23 ms`**; OCI image boot = **`50 ms`**; embedded single-binary Alpine first result = **`59 ms`**; live snapshot restore to first result = **`2–3 ms`** (restoring a running PostgreSQL 17 instance accepts connections **`46 ms`** after `Restore` vs ~8 s cold `initdb`); `redis:7-alpine` boot to first answer = **`~160 ms`**; single `Exec` = **`0.9 ms`** base / `2.9 ms` OCI.
  - **Cross-Runtime Head-to-Head (x64 Xeon interpreter mode, `benchmark.json`):** Warm in-process start **`71 ms`** (first **`98 ms`**), snapshot **`12 ms`**, restore **`15.4 ms`**, single `Exec` **`1.4 ms`**, CLI `alpine:3.21` **`459 ms`**, Redis 7 SET **`7,669 req/s`** (`p50 5.383 ms`, host RSS **`107.2 MiB`** — lowest RSS of all 3 Go/C# translated runtimes!).
  - **CPU Execution Model & Verified JITs:** Kernel executes natively as AOT-compiled Go + Plan 9 assembly (translated from `unkernel`'s wasm64 `vmlinux` by `wasm2go` with 6 function-table dispatch hooks via `cmd/kwslots`). Guest EL0 defaults to `kwemu` (`NoJIT`, safest); two opt-in machine-code-verified JITs (Spectre v1 masked, page-table-checked before execution): **`BasicBlockJIT`** (arm64 AND x86-64 hosts on Linux/macOS; translates after 4 runs: **12.8×** shell loop, **12×** `sha256sum`, **4.1×** `sort` on arm64; **4.9×** shell loop, **3.1×** `sha256sum`, **6.3×** `gzip` on AMD EPYC 7763) and **`RegionJIT`** (arm64 hosts via Wasm after 2^17 insns: 2.1×–6×). Host Go functions can also execute directly inside the guest as native-speed `linux.Program` processes!
  - **SMP & Limits:** **`CPU.Count` 1–16** (each vCPU on its own goroutine; 4 parallel shell loops scale from 1.30 s on 1 CPU -> 0.83 s on 2 -> **0.45 s** on 4 with `BasicBlockJIT`); `Limits.CPUs` fractional CPU throttling (e.g., `1.5`), `Limits.MemoryBytes`, `CodeMemoryBytes` (256 MiB default JIT cap).
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Real Linux v7.3.8 Kernel + Sv48 MMU, AOT-translated from Wasm to Go)**.
  - **Guest OS & Arch:** Unmodified **`linux/arm64` AND `linux/amd64`** ELF binaries & OCI images (arm64 preferred for JIT; amd64 always interpreted on `kwemu`, serialized to 1 CPU at a time on arm64 hosts for TSO safety). Ships BusyBox 1.37.0 base + supports `alpine`, `redis`, `postgres`, `python`, `node`, multi-container `linux.Network` service DNS, `Publish` TCP/UDP port forwarding, `vm.FS` direct Go `io/fs.FS` access, `dockerd` API (`testcontainers-go`), and `CopyTo`/`CopyFrom`. No `docker build`.
  - **Isolation & Supported Hosts:** Zero-config `linux.Config{}` reaches nothing on host; explicit host dir traversal/symlink confinement + per-connection host DNS/IP allow/deny rules (`net.Allow`/`Deny`/`Permit`); optional `System.RandomizeAddresses`. **macOS and Linux (amd64 & arm64)** supported in full (unprivileged Pods, zero root/cgo/KVM) with guarded guest memory reservation. **Windows (amd64 & arm64)** partial: *no memory guard* (guest RAM sits on Go heap — README explicitly warns NOT to use as a security boundary on Windows), eager memory commit, no JIT, no raw PTY mode.
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.3.0` + `goccy__linuxwasm2go` local files + `README.md`):**
  - **Standalone CLI Releases (`v0.3.0`):** `golinux_v0.3.0_linux_arm64.tar.gz` = **`25.23 MB`** (`24.06 MiB`), `linux_amd64.tar.gz` = **`25.82 MB`**, `darwin_arm64.tar.gz` = **`25.75 MB`**, `darwin_amd64.tar.gz` = **`25.89 MB`**, `.deb`/`.rpm`/`.apk` = `25.22–26.88 MB`; `windows_arm64.zip` = **`41.44 MB`**, `windows_amd64.zip` = **`46.97 MB`**. Single `CGO_ENABLED=0` binary with embedded 8.6 MB `alpine:3.22` image = **`75 MB`**.
  - **Translated Kernel Source Module (`goccy/linuxwasm2go` `v0.5.0`):** `585 MiB` checked-out git repo containing 139 generated Go/Plan 9 asm packages + `data.bin` (`2.23 MB`) + `initrd.cpio` (`1.61 MB`).
  - **Runtime Memory & SMP Overhead:** Measured host RSS running `redis:7-alpine` = **`107.2 MiB`** (`benchmark.json`); each additional SMP vCPU takes **`~9 MiB`** of guest RAM; OCI images convert once into a shared read-only file cache while per-VM writes stay in private memory.

---

#### 43. `guitarrapc/cs-linux` + `guitarrapc/linuxwasm2cs`
- **Metadata:**
  - **Repo URLs:** https://github.com/guitarrapc/cs-linux (host library `CsLinux`, CLI `cslinux`, Docker Engine API `CsLinux.Engine`) + https://github.com/guitarrapc/linuxwasm2cs (AOT-translated C# NuGet kernel package `LinuxWasm2Cs` built via `guitarrapc/wasm2cs`)
  - **Local Clone Paths:** `repos/a1/guitarrapc__cs-linux` & `repos/a1/guitarrapc__linuxwasm2cs`
  - **Stars / Last Commit:** **107★** (`cs-linux`, HEAD `3e69344`, 2026-12-25, latest `v0.1.1`) + **2★** (`linuxwasm2cs`, HEAD `d9bace1`, 2026-12-24, latest `v0.23.0`)
  - **License:** Dual — **`guitarrapc/cs-linux` = MIT** (`LICENSE`, porting parts of MIT `go-linux`); **`guitarrapc/linuxwasm2cs` (`LinuxWasm2Cs`) = GPL-2.0-only** (`LICENSE`, translated from `pithings/unkernel` `v0.3.0-261211-8c60aa6` Linux v7.3.8 UP + SMP wasm64 kernels + BusyBox 1.37.0 initramfs; `kwbox` GPL-2.0-or-later, musl/Zig MIT; SLSA-attested).
  - **Primary Language / Embeddability:** Pure C# / .NET 11 (NativeAOT or ReadyToRun, zero native runtime libraries). Embeddable as NuGet package `CsLinux`, global .NET tool `CsLinux.Cli` (`cslinux`), standalone NativeAOT binary, or in-process Docker Engine API 1.47 daemon (`CsLinux.Engine.DockerDaemon.Listen` for Testcontainers).
- **Constraint 1 — Performance (citing `guitarrapc__cs-linux/README.md`, `docs/speed.md`, and `mayuki__Rulidot/docs/perf/benchmark.json`):**
  - **Boot, Restore & Exec (x64 4-core):** From saved boot template (on by default) = **`~13 ms`** (`70–80 ms` warm boot; `0.1–1.0 s` cold depending on AOT vs JIT; CLI `alpine:3.21` **`146 ms`** interp / **`177 ms`** block JIT); snapshot of fresh boot (14 MiB) = **`18–30 ms`**; in-process restore = **`16.7 ms`** interp / **`20.0 ms`** region / **`48.9 ms`** block JIT (whole NativeAOT CLI restore = `66–80 ms`); single `ExecAsync` = **`1.1 ms`** interp / **`4–5.4 ms`** block JIT.
  - **4 Execution Lanes (incl. Zero-KVM Native Host CPU Mode!):**
    1. **Interpreter (`GuestJit.None`):** Custom C# interpreter (~2× faster than `kwemu`; `CSLINUX_INTERP=kwemu` fallback); matches/slightly beats `go-linux` interpreter (2.2–2.3 s vs 2.5 s on 20k shell loop).
    2. **Region JIT (`GuestJit.Region`):** Compiles hot regions (2^17 insns) via Wasm → IL (3.0×–8.1× speedup; requires CoreCLR JIT, not NativeAOT).
    3. **Verified Basic-Block JIT (`GuestJit.BasicBlock`, CLI default `--jit=block`):** Translates hot arm64 blocks straight to **x64 AND arm64** machine code after 4–8 hits with machine-code verification (software TLB + branch confinement): **14.5×** shell loop, **19.8×** `sha256sum`, **6.7×** `sort`; in `benchmark.json` x64: Redis 7 SET **`19,782 req/s`** (`p50 2.223 ms`), Node 22 suite **`6.8 s`**, `.NET SDK 10` full build **`63.4 s`**.
    4. **Unprivileged Direct Host-CPU Execution (`CSLINUX_DIRECT=1`, opt-in on arm64 Linux 6.12+ with 4 KiB pages, ZERO `/dev/kvm`!):** Runs unmodified guest arm64 user code directly on the host CPU inside a minimal seccomp-trapped host process (`Jit/Direct/stub.c`) where syscalls and page faults become signals delivered to the C#-translated Linux kernel (`DirectCpu.cs`), dynamically switching short-lived processes to block JIT and long-lived compute to direct execution! On AWS/GitHub Neoverse N2 (arm64, zero KVM): 1M shell loop **`1.6 s`** (vs `9.1 s` block JIT and **`1.4 s` Docker**!), `.NET new+build+run` **`9.7 s`** (vs `48.8 s` block JIT, `3.9 s` Docker; `5.0 s` vs `2.2 s` Docker on Neoverse V3!).
    5. *(Optional arm64 `--hypervisor`: Hypervisor.framework on Apple Silicon or `/dev/kvm` on arm64 Linux, up to 15 CPUs, off by default.)*
  - **SMP & Sandboxing:** Up to **16 SMP vCPUs** (`--cpus`), periodic free-page reclamation (`TrimInterval`), and on Linux `cslinux run` isolates the kernel/CPUs/memory in a locked helper process (`--sandbox`, `docs/sandbox.md`) that cannot open files, sockets, or spawn processes.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Real Linux v7.3.8 Kernel + Sv48 MMU, AOT-translated from Wasm to C#)**.
  - **Guest OS & Arch:** Unmodified **`linux/arm64`** ELF binaries, Alpine/Debian distros, and OCI images (shares `go-linux`'s converted EROFS cache format!). Supports Docker Engine API 1.47 (`docker volume`, `MachineNetwork`, `HostProgram` .NET delegates as guest processes) PLUS rich unkernel display stack via `--display` browser viewer: `/dev/fb0`, `virtio-gpu` + virgl WebGL2, VA-API WebCodecs, sound, `wland` Wayland windows, `/dev/kwshm`, and **Android container images (`docs/android.md`)**!
  - **Supported Hosts:** **Linux, macOS, and Windows on both `x64` (x86-64-v3 AVX2 default; `-v2` buildable) and `arm64`** — CI smoke-tested across all 6 RIDs. Unprivileged (no root/Docker/KVM required); Windows host mounts share NTFS/symlink caveats.
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.1.1` + `gh release view v0.23.0 -R guitarrapc/linuxwasm2cs` + `benchmark.json`):**
  - **Standalone NativeAOT Releases (`v0.1.1`):** Compressed CLI archives across all 6 OS/arch targets = **`25.30–28.25 MB`** (`24.13–26.94 MiB`, e.g., `cslinux_v0.1.1_linux_amd64.tar.gz` 27.73 MB, `darwin_arm64.tar.gz` 27.71 MB, `windows_amd64.zip` 25.30 MB); uncompressed NativeAOT binary = **`~44 MB`** (`README.md`).
  - **NuGet Packages:** `CsLinux.0.1.1.nupkg` = **`8.62 MB`**; `CsLinux.Cli.<rid>.0.1.1.nupkg` = `26.58–29.08 MB`; translated kernel `LinuxWasm2Cs.0.23.0.nupkg` = **`120.01 MB`** (`114.45 MiB`, carrying both UP and SMP ReadyToRun/C# kernels + initramfs).
  - **Runtime Memory & Snapshots:** Default guest RAM = `256 MiB`; measured host RSS while running `redis:7-alpine` (`benchmark.json`) = **`300.8 MiB`** (interp) / **`430.8 MiB`** (block JIT) / **`460.9 MiB`** (region JIT); fresh-boot snapshot ≈ **`14–15 MiB`**.

---

#### 44. `mayuki/Rulidot`
- **Metadata:**
  - **Repo URL:** https://github.com/mayuki/Rulidot
  - **Local Clone Path:** `repos/a1/mayuki__Rulidot`
  - **Stars / Last Commit:** **83★** | `8d2691d` (2026-12-25, latest `v0.3.0`)
  - **License:** Mixed/multi-part (`LICENSE`, `THIRD-PARTY.md`) — **MIT** for Rulidot's host, CLI, containers, Aspire/Testcontainers integrations, and `Rulidot.Runtime` Wasm-to-CIL compiler (plus MIT `unkernel` JS SDK ports & `Rilica.Runtime`); **GPL-2.0-only** for `kernel/` (`unkernel.cil.dll`, `unkernel.smp.cil.dll`, `unkernel.link` Linux 7.4 kernel assemblies); **GPL-2.0-or-later** for `kernel/cpu/` custom C# AArch64 CPU engine. Distributed `Rulidot.Cli` and `rulic` binaries are `MIT + GPL-2.0`.
  - **Primary Language / Embeddability:** C# (.NET 10+ / Native AOT, zero Node/Wasmtime/Docker/WSL). Embeddable as NuGet libraries (`Rulidot`, `Rulidot.Runtime`, `Rulidot.Kernel`, `Rulidot.Host`, `Rulidot.Containers`, `Rulidot.Containers.DockerApi`, `Rulidot.Aspire.Hosting`, `Rulidot.Testcontainers`), global .NET tools (`rulidot`, `rulic`), standalone Native AOT executables, and **`rulic bundle`** single-file executable OCI containers.
  - **Track A1 Architectural Classification (Dual Kernel Pipeline — Verified in `README.md` & `src/Rulidot.Runtime/`):** By default, `Rulidot.Kernel` ships `unkernel`'s Linux 7.4 `memory64` kernel compiled straight from LLVM bitcode to .NET CIL by `mayuki/Rilica` (`kernel/unkernel.cil.dll` 15.71 MB, `kernel/unkernel.smp.cil.dll` 17.34 MB) for maximum CoreCLR/NativeAOT speed. **Critically, Rulidot ALSO includes `Rulidot.Runtime` — a full WebAssembly-to-CIL compiler & linear memory runtime (`src/Rulidot.Runtime/Wasm/`, `Compilation/WasmCompiler.cs`, `FunctionCompiler.SimdDirect.cs`, `FunctionCompiler.Atomics.cs`) that directly compiles and executes WebAssembly Linux kernels (`vmlinux` or `vmlinux32.wasm` up to 4 GiB) at startup** (`README.md:188`), squarely qualifying Rulidot as a cross-OS Wasm-kernel host runtime alongside its faster LLVM-to-CIL default lane.
- **Constraint 1 — Performance (citing `mayuki__Rulidot/docs/perf/benchmark.json` — same-host head-to-head vs `go-linux` and `cs-linux` on 4-core Intel Xeon 2.30 GHz Ubuntu 24.04 VM, no KVM, 2026-12-18):**
  - **Startup, Snapshot & Exec (Native AOT JIT / Native AOT Interp / Single-File JIT):**
    - In-process warm boot (median 2nd–4th VM): **`50.0 ms`** (AOT JIT) / **`41.0 ms`** (AOT Interp) / **`58.0 ms`** (Single-File JIT) — vs `go-linux` `71.0 ms`, `cs-linux` block JIT `300.0 ms` (`70.0 ms` interp).
    - First machine start: **`67.0 ms`** (AOT JIT) / **`57.0 ms`** (AOT Interp) / `199.0 ms` (Single-File JIT).
    - Live snapshot / restore: snapshot **`10.0 ms`** (AOT JIT) / `8.0 ms` (AOT Interp); restore to first result **`13.0 ms`** (AOT JIT & Interp) / `15.0 ms` (Single-File JIT; `25–34 ms` with `PlaceholderBlockDevice` OCI templates).
    - Single `Exec`: **`0.45 ms`** (AOT JIT & Interp) / **`0.55 ms`** (Single-File JIT) — fastest of all three!
    - CLI `rulic run --rm alpine:3.21 cat /etc/alpine-release`: **`83 ms`** (AOT JIT) / **`78 ms`** (AOT Interp) vs `cs-linux` `146–177 ms` and `go-linux` `459 ms`!
    - CLI `redis:7-alpine` start to first `PONG`: **`133 ms`** (AOT JIT) vs `cs-linux` `273 ms` and `go-linux` `1,219 ms`.
  - **Sustained Compute & Server Throughput (`benchmark.json`, x64 host, ZERO KVM):**
    - **Shell suite (3 rounds Alpine BusyBox):** **`4.5 s`** total (`0.55 s` 100k loop, `0.05 s` `/bin/true` ×300) vs `cs-linux` block JIT `7.0 s` and `go-linux` interp `72.2 s`.
    - **Redis 7 (`redis-benchmark -n 20000`, 50 clients):** **`23,838 req/s`** SET (`p50 1.887 ms`), **`24,272 req/s`** GET, **`27,586 req/s`** INCR, **`25,674 req/s`** PING_MBULK — beating `cs-linux` block JIT (`19,782` SET / `13,569` GET) and `go-linux` interp (`7,669` SET).
    - **Node.js 22 (`node:22-alpine` whole benchmark):** **`3.4 s`** (AOT JIT; `0.09 s` warm `node -e 0`, `0.60 s` `npm --version`, `0.02 s` 8 MiB SHA-256) vs `cs-linux` block JIT `6.8 s` and `go-linux` interp `39.3 s`.
    - **`.NET SDK 10` (`new console` + `restore` + `build` + run + `--no-incremental`):** **`28.0 s`** (Single-File JIT) / **`30.7 s`** (AOT JIT) — **2.1× faster than `cs-linux` block JIT (`63.4 s`)** and **8.7× faster than `go-linux` interp (`242.6 s`)**! Also runs `vpxenc` VP9 SIMD video encoding (`docs/perf/README.md`).
  - **CPU Engine & SMP:** Custom C# AArch64 CPU engine (`kernel/cpu/`) with 3 software backends — **native x64/ARM64 machine-code JIT** (default, 3–4× faster than upstream `kwemu`), **IL-to-CoreCLR JIT** (`RULIDOT_CPU_BACKEND=il`), and **threaded interpreter** (`none`) — plus optional opt-in `--hypervisor` (WHP/KVM/HVF, off by default). Supports up to **16 SMP CPUs** and **`virtio_balloon` free-page reporting** (`madvise`/`DiscardVirtualMemory`) reclaiming freed guest RAM back to the host OS!
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Full Real Linux 7.4 Kernel + Sv48 MMU, via CIL or Wasm-to-CIL)**.
  - **Guest OS & Arch:** Unmodified **`aarch64` (`linux/arm64`)** Alpine, Debian, BusyBox, and OCI container images. Guest memory `--mem` scales up to **`1 TiB`** (`memory64` CIL; up to `4 GiB` for `vmlinux32.wasm`). Supports Docker Engine API 1.48 (`rulic`), `.NET Aspire` (`UseRulidotContainers()`), `Rulidot.Testcontainers`, C# Plan 9 `ManagedFileSystem`, host commands (`kwcmd`), managed char devices (`rlcdev`), audio (`rulidot-snd`), and experimental Avalonia/WPF Wayland desktop (with Windows `virglrenderer`).
  - **Supported Hosts:** **Linux (`x64`/`arm64`), macOS (`arm64`), and Windows (`x64`/`arm64`)** — 100% unprivileged, zero Docker, WSL, KVM, Node.js, or Wasmtime required.
- **Constraint 3 — Footprint & Resource Consumption (`gh release view v0.3.0` + `mayuki__Rulidot/kernel/` + `benchmark.json`):**
  - **Standalone Native AOT Binaries (`v0.3.0`):** `rulidot` = **`20.21–23.67 MB`** (`19.28–22.58 MiB`: `win-arm64.zip` 20.21 MB, `osx-arm64.tar.gz` 21.09 MB, `linux-arm64.tar.gz` 21.79 MB, `linux-x64.tar.gz` 23.67 MB); `rulic` (full OCI container CLI) = **`21.73–25.44 MB`** (`20.73–24.26 MiB`).
  - **NuGet Packages (`v0.3.0`):** `Rulidot.Kernel.0.3.0.nupkg` = **`15.65 MB`** (`14.92 MiB`, carrying `unkernel.cil.dll` 15.71 MB + `unkernel.smp.cil.dll` 17.34 MB); `Rulidot.Runtime.0.3.0.nupkg` (Wasm-to-CIL compiler) = **`115.6 KB`**; `Rulidot.0.3.0.nupkg` = `109.9 KB`; `Rulidot.Containers.0.3.0.nupkg` = `326.2 KB`; `Rulidot.Aspire.Hosting.0.3.0.nupkg` = `10.76 MB`.
  - **Runtime Memory (`benchmark.json`):** Host RSS while running `redis:7-alpine` = **`339.2–339.5 MiB`** (Native AOT interp/JIT) / **`414.7–415.9 MiB`** (Single-File interp/JIT) / `519.9 MiB` (IL backend); active `virtio_balloon` reclaims freed guest RAM during long sessions.

---

#### 46. `michidk/sidebyside`
- **Metadata:**
  - **Repo URL:** https://github.com/michidk/sidebyside (live static site: `https://michidk.github.io/sidebyside/`)
  - **Local Clone Path:** `repos/a1/michidk__sidebyside`
  - **Stars / Last Commit:** **189★** | `c290ee1` (2026-12-18)
  - **License:** Dual **`MIT OR Apache-2.0`** (`LICENSE-MIT`, `LICENSE-APACHE`, `package.json`) for the app/VM-frame code + bundled `unkernel@0.3.0-261211-8c60aa6` (`MIT AND GPL-2.0-only`) + `wland@0.1.0-261208` (MPL-2.0) + runtime-streamed nixpkgs closures.
  - **Primary Language / Embeddability:** TypeScript (TanStack Start static SPA + Bun-bundled `vm.html` iframes). Zero-backend static site deployable on GitHub Pages, Cloudflare Pages, Netlify, or `python3 -m http.server` over HTTPS/`localhost`.
- **Constraint 1 — Performance (citing `README.md` & `docs/performance/loading.md`):**
  - **Cold Load vs Saved VM Resume:** First cold load takes **1–3 minutes** to stream ~800 MiB across Firefox + Chromium + Epiphany (incognito Chromium single-run smoke test: first window rendered in **`52.0 s`** with empty cache; subsequent visits skip downloads via shared browser Cache Storage). With opt-in saved VM sessions (`&sessions=1`), **resumed Chromium reaches ready state in `~20 s`** (vs ~60 s cold).
  - **Streaming Wasm NAR Decompression (`docs/performance/loading.md`):** Decodes 156 MiB zstd-compressed Chromium nixpkgs NAR (expanding to 678 MiB) in **`2.523 s` median** via streaming `zstddec.wasm` vs `11.013 s` pure JS `fzstd` (**4.37× speedup**, `16.125 MiB` Wasm scratch memory); fonts package `27.73 ms` vs `152.58 ms`.
  - **Multi-VM Scheduling & Visibility Pacing:** Each browser runs in its own `unkernel` Linux VM inside a dedicated `vm.html` iframe (allocating up to **4 CPU threads/VM**, capped at **2 in Firefox**). Uses `IntersectionObserver` + `wland.setVisible` to halt offscreen pane rendering while preserving live VM state.
- **Constraint 2 — Simulatable System:**
  - **Fidelity Tier:** **L4 (Multiple Concurrent Real Linux 7.x `unkernel` VMs + `wland` Wayland Compositor)**.
  - **Guest OS & Workloads:** Boots real, signature-verified **nixpkgs `aarch64`** Linux desktop browsers side-by-side — **Firefox (Gecko), Firefox ESR, Chromium (Blink), Epiphany (WebKit), and NetSurf** — mounted lazily on demand at `/nix/store` from `cache.nixos.org` (every NAR checked against pinned NarHash). Drives guest Chromium via DevTools Protocol and Firefox via WebDriver BiDi over `unkernel`'s `vm.connect()` (`127.0.0.1:9222`), with live URL/viewport/mobile switching and unified console collection. Guest browsers render in software (no guest GL/Vulkan forwarding; host presents pixels via WebGL or Canvas 2D); guest TCP goes over Wisp (`wisp.mercurywork.shop` or local `npx wisp-js-server` on `127.0.0.1:5001`).
  - **Supported Hosts:** Desktop browsers with **COOP/COEP + `SharedArrayBuffer`** (self-bootstrapped on static hosts via `coi-serviceworker` / `isolation.js`); requires **>= 8 GiB desktop RAM**.
- **Constraint 3 — Footprint (`README.md`):**
  - **Initial Transfer & Deduplication:** **`~800 MiB`** first-visit download for Firefox + Chromium + Epiphany combined (shared Nix libraries deduplicated across all VMs in browser Cache Storage).
  - **Runtime Memory & Saved Snapshots:** **`~2 GiB` tab RAM per visible browser VM** (`~6 GiB` for the default 3-browser grid). Opt-in saved VM snapshots (`&sessions=1`) occupy **`333 MB`** (Epiphany), **`513 MB`** (Chromium), and **`697 MB`** (Firefox) in origin private storage.

---

## Excluded / Out-of-Scope / Cross-Track Candidates Checked

Every candidate below was checked via local source clone (where noted) or GitHub API and **explicitly excluded from Track A1's 46-project count**, with cross-track handoffs documented for independent audit:

| Candidate Repo / Project | Stars | Verification Source | Exact Exclusion Reason & Target Track |
|---|---:|---|---|
| `deepclause/agentvm` | 80 | **Locally cloned** (`repos/a1/deepclause__agentvm/README.md`) | **Flagged to Track A2:** Uses `container2wasm (c2w)` + patched **TinyEMU RISC-V CPU emulator** + Wizer snapshot (`patches/tinyemu-*.patch`), NOT a Linux kernel compiled directly to Wasm. |
| `tidemarksh/tidemark` (`system` PC/UEFI product) | 22 | **Locally cloned** (`repos/a1/tidemarksh__tidemark/docs/architecture/README.md`) | **Dual-track split — `system` flagged to Track A2:** `crates/system` emulates full `x86_64-q35`/`aarch64-virt`/`riscv64-virt` hardware + EDK2 UEFI (Track A2). Only its `user` Light Machines Linux-in-Wasm subsystem is counted in Track A1 (#3). |
| `Yhozen/pisco` | 5 | **Locally cloned** (`repos/a1/Yhozen__pisco/README.md`) | **Flagged to Track B1:** Static AOT x86/x86-64 binary lifter (`PE/ELF -> C -> clang -> app.wasm`) linked with a userspace Win32/D3D/Linux syscall emulation runtime (`rt/`), **no guest OS kernel**. |
| `arizkami/unkernel_native` | 2 | **Locally cloned** (`repos/a1/arizkami__unkernel_native/README.md`) | **Excluded (Non-Wasm, Windows-only):** Despite its name, compiles Linux 6.18 `ARCH=lkl` to a native Windows x86-64 COFF object (`lkl.o`) inside `unkernel.exe` (PE32+) with x86 `syscall` binary patching. **Zero WebAssembly.** |
| `fzakaria/tabernetes` | 400 | **Locally cloned** (`repos/a1/fzakaria__tabernetes/README.md`) | **Excluded (Control plane requires root/Linux):** Kubernetes control plane over `tabc`; README states *"On any x86-64 Linux machine with systemd, root, and a kernel that has bridges and network namespaces."* Its unprivileged OCI runtime `tabc` is included in Track A1 (#27). |
| `denyszhak/awesome-unkernel` | 126 | **Locally cloned** (`repos/a1/denyszhak__awesome-unkernel/README.md`) | **Excluded (Curated Index):** Reference awesome-list of unkernel projects, not a runnable sandbox/kernel. Used for exhaustive discovery. |
| `Wasm-Thin-Kernel-Interfaces/WALI` | 234 | GitHub API + org inspect | **Flagged to Track B1/B2:** Virtualizes Linux userspace syscalls directly to host OS inside WAMR/Wasmtime (`wali-musl-libc`); does NOT compile a Linux kernel to WebAssembly. |
| `flisk-sh/linux2wasm` | 0 | GitHub API (`description`) | **Flagged to Track A2:** Wrapper defaulting to `v86` when browser lacks JSPI (primary repo description is v86 on Wasm). |
| `gbl08ma/waarm64` | N/A | GitHub API (404/MISS) + `awesome-unkernel` | **Flagged to Track A2:** Full 64-bit ARM hardware computer emulator in a browser tab (not a Wasm-compiled kernel); GitHub repo returned 404 on 2026-12-26 (`waarm64.com`). |
| `imxieyi/Kernarium` | 4,009 | GitHub API + `unkernel` credits | **Excluded (Non-Wasm):** Native iOS/Android ARM64 port of Linux kernel (architectural inspiration for `unkernel`, NOT WebAssembly). |
| `tsirysndr/bsdkrun` / `aerol-ai/microvm` | 45 / 53 | GitHub API | **Excluded (Hardware Virtualization):** Require KVM / `libkrun` / Hypervisor.framework. |
| `AFK-surf/xnulinux` / `0xJacky/unxnu` | — | `Yhozen/unxnu/README.md` | **Excluded (Non-Wasm / Hypervisor):** Loads XNU as Linux `xnu.ko` at EL1 or runs on `krunkit` hypervisor, not WebAssembly. |
| `cisco-open/camblet-driver` / `BrianMath/kernel-wasm-runtime-freebsd` | 82 / — | GitHub API + web search | **Excluded (Inverted Direction / Privileged):** Embeds a Wasm runtime *inside* a native Linux/FreeBSD kernel module (requires root/kernel module). |
| `second-state/wasmedge-seL4` / `shi3z/qedos` / `nesl/zephyr-wasm` / `apache/nuttx` WAMR | 2–... | GitHub API + web search | **Excluded (Inverted Direction):** Runs WasmEdge/WAMR *on top of* bare-metal seL4, Zephyr, or NuttX RTOS; does not compile those kernels to Wasm. |
| `nullpo-head/emcc-gaia-simu` | — | Web search | **Flagged to Track A2:** Custom CPU hardware simulator compiled with Emscripten booting xv6 (hardware emulator). |
| `raweden/tinybsd` & `raweden/netbsd` | 3 / 1 | GitHub API + clone check (`tinybsd` empty working tree) | **Excluded (Abandoned / Incomplete):** Stalled 2023–2024 BSD-to-Wasm forks (`raweden/tinybsd` default `main` branch had an empty tree / stalled clone; no bootable kernel). |
| `pithings/wland` | 377 | GitHub API + `unkernel` README | **Excluded (Graphics Component):** Wayland compositor compiled to Wasm (companion display server for `unkernel`, not an OS kernel). |
| `copy/v86`, `ktock/container2wasm`, `ktock/qemu-wasm`, `kody-w/brainstem-linux` (0★) | — | Known A2 seeds / GitHub API README | **Track A2:** Full-system hardware/CPU emulators running unmodified guest kernels & ISAs (`brainstem-linux` packs an Alpine VM emulator snapshot into a single 62 MB HTML file). |
| `goccy/linux-wasm` (1★), `goccy/xnu-wasm` (0★), `goccy/xnuwasm2go` (0★) | 0–1 | GitHub API (`users/goccy/repos`) | **Build pipelines / early WIP:** `goccy/linux-wasm` is the CI build & SLSA attestation pipeline feeding `goccy/linuxwasm2go` (#42); `xnu-wasm`/`xnuwasm2go` are nascent Dec 2026 XNU `wasm2go` build experiments (0★, no host runtime release). |
| `Albermonte/undroid` (9★), `dugongzi/wasmdroidx` (21★), `ivarvong/unkernel-worker` (6★), `vakharwalad23/backspin` (1★), `iddar/uncontainer` (10★), `escalay/loaner` (0★), `conao3/cargo-unkernel` (2★), `conao3/rust-cloaksh` (0★), `ArnoChenFx/unkernel` (0★), `thomas-roos/meta-unkernel` (25★) | 0–25 | GitHub API + `awesome-unkernel` | **Not separately enumerated (thin downstream derivatives / image builders):** Built directly on top of included A1 engines (`unkernel`, `unkernel-rs`, `wasmdroid`, `PycKamil/undroid`) or Yocto guest-image layers (`meta-unkernel`) without introducing a distinct Wasm kernel or host architecture; representative flagship platforms in each category are fully cloned and evaluated above. |

---

## Local Clone Verification Manifest (`repos/a1/`)

All **57 repositories** cloned under `repos/a1/`:

- **52 Included Track A1 Repositories (46 Projects):**
  1. `pithings__unkernel` (#1)
  2. `adrianliechti__roomette` (#2)
  3. `tidemarksh__tidemark` + `tidemarksh__kernel` (#3)
  4. `zyx-tw__cabin` (#4)
  5. `JeremySu0818__unkernel` (#5)
  6. `gxjones__skyline` (#6)
  7. `joelseverin__linux-wasm` (#7)
  8. `tombl__linux` + `tombl__distro` (#8)
  9. `SiliconState__WASM_Spindle` (#9)
  10. `okuoku__wasmlinux-project` + `okuoku__lkl-wasm` (#10)
  11. `Aditya1404Sal__wasmdroid` (#11)
  12. `PycKamil__undroid` (#12)
  13. `stass__freebsd-unkernel` (#13)
  14. `tsirysndr__unkernel` + `tsirysndr__unkernel-assets` (#14)
  15. `LakoMoor__xnu-unkernel` (#15)
  16. `Yhozen__unxnu` (#16)
  17. `lucasgelfond__xnu-metal-unkernel` (#17)
  18. `burk3__9tab` (#18)
  19. `netoneko__akuma` (#19)
  20. `Aditya1404Sal__wasmkernel` (#20 — Anchor)
  21. `NJannasch__unkernel-rs` (#21)
  22. `benoitc__unkernel_beam` (#22)
  23. `SbinFZ__app-os-vm` (#23)
  24. `r33drichards__unkernel-shell-sdk` (#24)
  25. `nautrahq__nautra-linux` (#25)
  26. `adrianliechti__timmy` (#26)
  27. `fzakaria__tabc` (#27)
  28. `taeold__unoci` (#28)
  29. `OskarLebuda__untainer` (#29)
  30. `taeold__undocker` (#30)
  31. `nyacg__computer-made-of-pages` (#31)
  32. `acoyfellow__spore` (#32)
  33. `southpolesteve__computerplease` (#33)
  34. `NotASithLord__peerd` (#34)
  35. `gregbell__unlab` (#35)
  36. `aravind-manoj__BrowserLinux` (#36)
  37. `lukeed__cryosleep` (#37)
  38. `jauntsh__jaunt` (#38)
  39. `benoitpetit__bocal` (#39)
  40. `xbtoshi__unkernel-box` (#40)
  41. `meillaya__armory` (#41)
  42. `goccy__go-linux` + `goccy__linuxwasm2go` (#42)
  43. `guitarrapc__cs-linux` + `guitarrapc__linuxwasm2cs` (#43)
  44. `mayuki__Rulidot` (#44)
  45. `Pogo-Bash__rvwasm` (#45 — Sub-tier A1.2)
  46. `michidk__sidebyside` (#46 — Sub-tier A1.4)
- **5 Cloned Out-of-Scope / Reference Repositories (Verified & Excluded Above):**
  - `deepclause__agentvm` (Track A2 — TinyEMU/c2w)
  - `Yhozen__pisco` (Track B1 — AOT binary lifter)
  - `arizkami__unkernel_native` (Excluded — Windows native COFF LKL, no Wasm)
  - `fzakaria__tabernetes` (Excluded — K8s server requires root/Linux)
  - `denyszhak__awesome-unkernel` (Reference index)
