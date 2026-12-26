# 极致动态伸缩 × 任意原生 Linux ELF × 共享持久化 FS：AI Agent 执行环境架构与选型指南

> **基准日期**：2026-12-26  
> **配套全景调研**：[开源无特权跨平台软件层轻量级沙箱全景深度调研报告](survey-2026-12.md)（130 个 OSI 开源项目 / 194 个本地源码审计仓库）  
> **目标执行环境定义**：在**零特权宿主机或普通 Kubernetes Pod**（无 `/dev/kvm`、无 root、无 Docker 守护进程、无 `CAP_SYS_ADMIN`）中，构建同时满足以下四项硬指标的 AI Agent 执行沙箱：
> 1. **极致动态伸缩（Elastic Scale-to-Zero & Sub-40 ms Wake）**：空闲即归还内存或缩容至零，请求到达时在 `<1 ms` 至 `40 ms` 内唤醒并执行；
> 2. **任意原生 Linux ELF（Unmodified Native ELF）**：直接运行未修改的发行版工具链与二进制（`bash`/`git`/`rg`/`jq`/Python C 扩展/静态或动态链接 ELF），无需针对 Wasm 重新编译；
> 3. **轻量 Shell / Python / TypeScript 负载友好**：避免为几行胶水脚本付出秒级启动或百兆级常驻内存代价；
> 4. **共享持久化文件系统（Decoupled Shared Persistent FS）**：计算壳可随时销毁、扩缩容或分叉，但工作区数据在宿主机/对象存储/跨实例间保持一致且可安全隔离（`:ro` / `:rw` / `:cow`）。

---

## 1. 两大核心架构分水岭

在动手选型之前，架构师必须先明确两道决定性能天花板、并发密度与合规成本的分水岭：

### 分水岭一：任意原生 Linux ELF（Track A1 / A2 / B1） vs 预编译 Wasm（Track B2）

| 维度 | 原生 Linux ELF 路线（Track A1 / B1） | 预编译 Wasm / 虚拟 POSIX 路线（Track B2） |
|---|---|---|
| **可执行物边界** | 直接运行未修改的 `aarch64` / `x86_64` Linux ELF（静态、musl、glibc、`pip` C 扩展、任意 CLI） | **不可运行原生 ELF**；仅能运行预编译为 Wasm/WASI 的工具或宿主内置命令 |
| **冷启 / 热唤醒** | 热池 `<1 ms`；快照恢复 `2–40 ms`；冷启动 `20–185 ms` | 缓存命中 `745 ns – 34.4 µs`；热命令 `0.6–5.6 ms` |
| **内存与并发密度** | 空载 RSS 约 `48–107 MiB`（需关注 `virtio-balloon` 内存回收与 `vm.max_map_count`） | 空载 KB 级至 `~50 MiB`（单节点可达数百至数千并发） |
| **开源许可合规** | Track A1 普遍拆分 **MIT/Apache 宿主 + `GPL-2.0-only` Linux 内核**；Track B1 存在纯 **MIT**（`nixvm`）与 **Apache-2.0**（`paludarium`） | 普遍为 **MIT / Apache-2.0**（个别含商业徽章或 AGPL 核，需核查） |

**结论**：只要业务要求“用户或 Agent 可随时拉取并运行任意原生 Linux 二进制、私有 CLI 或编译型扩展”，就必须落入 **Track A1** 或 **Track B1**；反之，若工具集可提前收敛为可控白名单，则应通过**分层路由**将高频轻量请求拦截在 **Track B2**。

### 分水岭二：轻量 TypeScript 执行（QuickJS / esbuild / ZapCode） vs 仿真器内运行完整 V8

AI Agent 的 TypeScript / JavaScript 工作负载呈现明显的双峰分布：

- **峰一（占 80%+ 场景）：轻量脚本、JSON/AST 转换、API 胶水与工具编排**。若在纯软件 CPU 仿真器（无硬件 KVM）内启动完整 Node.js / V8，会遭遇**“双层 JIT 放大效应”**——V8 自身启动初始化堆内存即需数十至上百 MiB，且 V8 动态生成的机器码又必须再经由外层 A1/B1 的软件 DBT/解释器逐条译码（实测 `userland-run/nano` 纯解释器运行未修改 RV64 Node.js v25 时，HTTP 吞吐慢原生 48×，密集计算循环慢 523×–1,278×）。
  - **推荐做法**：对轻量 TS 脚本，采用 **`esbuild`（或 `swc`）剥离类型 + `QuickJS` / `ZapCode` / `Boa` 执行**（如 `eryx` 集成 QuickJS、`bashkit` 集成 ZapCode、`WASM_Spindle` 集成 QuickJS-NG），启动延迟控制在 **亚毫秒至数毫秒**、额外内存仅 **数 MiB**。
- **峰二（重度前端工程场景）：完整 `npm`/`pnpm`、Next.js、Vite、原生 N-API 或复杂 Node 22/Bun 工程**。
  - **推荐做法**：进入具备高速原生 JIT/DBT 的 Track A1/B1 引擎（如 `roomette` 双架构 DBT、`Rulidot` AArch64→x64 JIT 跑 Node 22 套件仅 `3.4 s`、`nixvm` `rsemu-jit` + 可选 KVM/HVF 运行 `node:22-alpine` 与 `oven/bun`）。

---

## 2. 三层解耦弹性架构（Immutable Base + Shared Persistent FS + Scale-to-Zero Compute）

要实现“**单 Agent 会话按毫秒按需拉起、闲置归零不占内存、但多轮对话与多子 Agent 共享同一份持久工作区**”，必须把**系统镜像、用户工作区、计算实例**彻底解耦：

### ASCII 架构全景图

```text
+==================================================================================+
|                        Agent Orchestrator / Router (Unprivileged Pod)            |
|  - Route lightweight shell/Py/QuickJS (optional B2 fast lane: eryx / bashkit)    |
|  - Route arbitrary native ELF / full POSIX workloads to Layer 3 Compute Pool     |
+========================================+=========================================+
                                         |  acquire (<1 ms) / wake (2-40 ms)
                                         v
+----------------------------------------------------------------------------------+
| LAYER 3: Stateless Compute Shell  [Scale-to-Zero on Idle | Ephemeral RAM + CPU]  |
|  +-----------------------+   +-----------------------+   +--------------------+  |
|  | Sandbox Instance #1   |   | Sandbox Instance #2   |   | Warm Pool / Snap   |  |
|  | - A1 Linux-in-Wasm or |   | - Forked Sub-Agent    |   | - VmPool (<1 ms)   |  |
|  |   B1 Syscall Emulator |   | - Isolated /tmp (CoW) |   | - KWSNAP1 / .ukram |  |
|  | - virtio-balloon RSS  |   | - Default Egress=Deny |   | - 4 KiB CoW RAM    |  |
|  |   Reclaim on Idle     |   | - Destroy on Idle ->0 |   |   (vpod pattern)   |  |
|  +-----------+-----------+   +-----------+-----------+   +--------------------+  |
|              |                           |                                       |
+==============|===========================|=======================================+
               |                           |
       (Read-Only Shared Pages)    (In-Process / VirtIO / 9P Mount)
               |                           |
               v                           v
+----------------------------------+  +--------------------------------------------+
| LAYER 1: Immutable Read-Only Base|  | LAYER 2: Decoupled Shared Persistent FS    |
|  - EROFS / SquashFS rootfs       |  |  - Survives compute destroy & scale-to-0   |
|  - Shared page cache across VMs  |  |  - Pluggable host/remote FS backends:      |
|    * alpine.erofs (3.86 MiB)     |  |    * roomette: virtiofs.FS (1.2 GiB/s,     |
|    * nixvm SquashFS + PageSource |  |      zero-copy direct guest page fill)     |
|    * unoci HTTP Range EROFS      |  |    * unkernel-rs: 9P2000.L over vsock:564  |
|      (<5% image fetched on boot) |  |      (:ro | :rw | :cow + WorkspaceDiff)    |
|  - Mounted as OverlayFS lower    |  |    * wasmkernel: Arc<dyn Fs> over 9P:564   |
|                                  |  |    * nixvm: MountFs Trait (170-210 ns,     |
|                                  |  |      TOCTOU-safe Passthrough + Overlay)    |
|                                  |  |  - Optional remote persistence:            |
|                                  |  |    R2 64 KiB sparse pages / S3 incremental |
+----------------------------------+  +--------------------------------------------+
```

### Mermaid 请求与伸缩时序流

```mermaid
flowchart TB
    REQ["Agent Tool Call (Shell / Python / TS / Native ELF)"] --> GATE{"是否需要未修改原生 ELF 或完整 POSIX 工具链?"}

    GATE -- "否 (可选极速热路径)" --> B2["Tier-0 B2 进程内快车道: eryx (745 ns 缓存) / bashkit (34.4 us) — QuickJS + CPython 3.14 + 共享 VFS"]
    GATE -- "是 (完整原生 Linux ELF)" --> POOL{"热池 / 活体快照命中?"}

    POOL -- "命中 VmPool" --> W1["低于 1 ms 取出实例 (unkernel-rs)"]
    POOL -- "恢复快照 / Fork" --> W2["2-40 ms 唤醒: go-linux 2-3 ms / wasmkernel 24-36 ms / unkernel-rs ~40 ms"]
    POOL -- "冷启动" --> W3["20-185 ms 冷启: nixvm 20 ms / go-linux 23 ms / roomette 124 ms"]

    W1 --> RUN["Layer 3 计算壳挂载 Layer 1 (只读 EROFS/SquashFS) + Layer 2 (共享持久化 FS: virtiofs.FS / 9P / MountFs)"]
    W2 --> RUN
    W3 --> RUN
    RUN --> IDLE{"会话进入空闲?"}
    IDLE -- "短空闲 (保活)" --> BAL["virtio-balloon 主动归还空闲页 (roomette: 474 MiB -> 194 MiB)"]
    IDLE -- "长空闲 (缩容至零)" --> ZERO["保存增量检查点 (381-534 KiB) 并销毁计算壳 — Layer 2 共享工作区持久化保留"]
```

---

## 3. 源码实测 Top 3 深度对比与选型指南

针对“**极致动态伸缩 + 任意原生 Linux ELF + 共享持久化 FS**”这一组合目标，我们从全量 130 个项目中结合本地源码核验，筛选出三条架构路径清晰、工程成熟度最高的 Top 3 方案（含锚点同门组合）：

### 核心指标横向对比

| 评估维度 | **Top 1：`adrianliechti/roomette`**<br>*(Go 无特权服务端综合最强)* | **Top 2：`NJannasch/unkernel-rs`** + **[`Aditya1404Sal/wasmkernel`](https://github.com/Aditya1404Sal/wasmkernel)**<br>*(Rust 进程内嵌 & AI Agent 开箱即用)* | **Top 3：`KarpelesLab/nixvm`**<br>*(纯 MIT 零 GPL & 架构上限最高)* |
|---|---|---|---|
| **技术赛道 / 保真度** | Track A1 (`A1.1`) — **L4 真 Linux 7.4 内核** | Track A1 (`A1.4`) — **L4 真 Linux 7.x 内核** | Track B1 — **L3 无 Guest 内核（241 系统调用）** |
| **源码实测共享 FS 抽象** | `virtiofs/virtiofs.go` — Go `virtiofs.FS` 接口（FUSE over virtqueue，guest CPU 同步零拷贝直填页） | `unkernel-rs`: `src/fs9p.rs`（9P2000.L over vsock:564，`:ro`/`:rw`/`:cow` + `WorkspaceDiff`）<br>`wasmkernel`: `crates/wasmkernel/src/mounts.rs`（`MountSpec { fs: Arc<dyn Fs> }`） | `src/fs/mod.rs` — Rust `MountFs` Trait（仅需 `stat`/`read_at`/`readdir` 三个只读方法，支持 `Overlay` / TOCTOU-safe `Passthrough` / `PageSource`） |
| **共享 FS 与 Syscall 性能** | **1.2 GiB/s** 缓存读写 / 20 µs `stat` / **85 ns** syscall | 9P over vsock 564；`wasmkernel` 热 `true` **3.0–4.6 ms** | **170–210 ns** 进程内系统调用（零协议编解码、零 virtqueue 往返） |
| **动态伸缩与内存回收** | **`balloon.go` (`virtio-balloon`)**：空闲 5 s 自动从 474 MiB 回收至 194 MiB + 宿主机内存紧张时主动缩容；冷启 ~124 ms | `unkernel-rs`: **`<1 ms`** `VmPool::acquire()`、**~40 ms** `vm.fork()` / 恢复、51–73 MiB RSS<br>`wasmkernel`: **24–25 ms** 热 `open`、**34–36 ms** 活体 `fork`（父停顿 9–10 ms）、48–100 MiB RSS | `rsemu` **20 ms** 启动 Alpine shell；跨引擎快照（`.nxs`）；宿主机具备 KVM/HVF 时零改造无缝切换原生硬件虚拟化 |
| **原生 ELF 架构覆盖** | **单内核同时运行 `arm64`(SVE) 与 `amd64`(AVX-512)** | `aarch64` 为主（`unkernel-rs` 另支持 x86_64 bundle、FreeBSD、OpenBSD） | **4 大 ISA 原生通吃**：`x86-64`、`i386`、`AArch64`、`ARMv7` |
| **Shell / Python / TS 实测** | 完整发行版、BuildKit/`crun`、Go/内核编译、Docker API（`timmy` 0.40 s Alpine OCI） | 完整 Alpine + `apk` + 零守护进程 OCI 拉取 + MCP `wrap-mcp`；`wasmkernel` 独创 **WIT (`wasm32-wasip2`)** 组件接口 | 实测 `python:3.13`（含 `pip` 编译 C 扩展）、`node:22-alpine`（`npm ci` + V8 JIT）、`oven/bun`、`dotnet/sdk:9.0`、`apt`/`apk` |
| **安全隔离与外部依赖** | 纯 Go（零 cgo、零 Wasmtime），内核仅增 **+8.9 MiB**；支持 Linux/macOS/Win/浏览器 | `unkernel-rs`: Linux **Landlock ABI v4 外环** + Freeze-on-Ask + Level-3 VMI TLS + `--secret` 脱敏（三端）<br>`wasmkernel`: Wasmtime 48 + Lean 4 证明可选 HVF（Linux/macOS） | 零宿主 syscall 透传、TOCTOU-safe 路径挂载、DNS/SNI/Host 出口白名单、`NIXVM_DENY_SYSCALLS`、支持 Linux/macOS/Win/浏览器 Wasm |
| **开源许可合规** | `MIT` (宿主) + **`GPL-2.0-only`** (Linux 内核) | `MIT` / `MIT OR Apache-2.0` (宿主) + **`GPL-2.0-only`** (Linux 内核) | **全仓纯 `MIT`（零 GPL-2.0 内核传染）** |

---

### Top 1 详析：`adrianliechti/roomette` — 服务端无特权 Pod 的综合工程最强

如果核心战场是 **Go 后端服务 / 无特权 Kubernetes Pod**，且希望**长驻多租户高密度不发生内存膨胀（RSS 棘轮效应）**，[`adrianliechti/roomette`](https://github.com/adrianliechti/roomette) 是目前架构完成度最均衡的方案：

1. **零拷贝同步 `virtiofs.FS` 共享文件系统（`virtiofs/virtiofs.go`）**：
   - `roomette` 直接实现了 Linux 原生 `CONFIG_VIRTIO_FS` 协议。与传统虚拟机通过额外 I/O 线程转发 FUSE 请求不同，源码注释明确指出其**在发起请求的当前 guest CPU 上同步应答，零线程切换、零中间缓冲区拷贝**——读请求直接将宿主机文件内容写入 guest 页内存，实测缓存读写达 **1.2 GiB/s**、单次 `stat` 仅 **20 µs**。
   - `virtiofs.FS` 是标准 Go 接口（`Stat`/`ReadDir`/`Open`/`Create`/`Rename`/`SetAttr`/`CopyFrom`/`XattrFS`），不仅可以用 `virtiofs.NewDir()` 挂载宿主机持久化目录，还可以直接封装自定义对象存储、远程分布式文件系统或只读内存 `io/fs.FS`（`FromFS`），完美契合 Layer 2 解耦要求。
2. **稀缺的双向 `virtio-balloon` 内存自动回收（`balloon.go`）**：
   - 绝大多数 Wasm 沙箱（含原版 Node `unkernel`）存在致命的“内存只涨不跌”问题：一旦 Agent 在 `/tmp` 写入并删除数百 MiB 中间文件，宿主 RSS 便永久锁死在高位直到销毁 VM。
   - `roomette` 在 `balloon.go` 同时实现了 VirtIO 1.2 规范的 **Free Page Reporting**（`VIRTIO_BALLOON_F_REPORTING`：guest 释放内存后自动以 4 MiB 块上报并归还宿主机 OS）与 **Host Pressure Reclaim**（`watch()` 每秒检测 `host.MemoryShort()`，主动查询 `MemAvailable` 并回收 guest 页缓存），实测空载 5 秒后可将 RSS 从 **474 MiB 回落至 194 MiB**，显著拉升单 Pod 的弹性伸缩密度。
3. **单内核双架构 + 极低嵌入成本**：
   - 纯 Go 自研 Wasm→原生编译器（零 cgo、零 Wasmtime 依赖），内核仅增加 **+8.9 MiB** 二进制体积，且能在**同一个 Linux 7.4 内核中同时运行 `arm64`（含 SVE）和 `amd64`（含 AVX-512）ELF**，配合同作者的 `adrianliechti/timmy` 可直接接管 OCI/BuildKit/Docker Engine API。
4. **选型注意**：若对外分发静态内嵌内核的二进制产品，需遵守内嵌 Linux 内核的 `GPL-2.0-only` 源码披露义务；纯内部 SaaS 服务端部署则无分发触发风险。

---

### Top 2 详析：`NJannasch/unkernel-rs` + 同门锚点 `Aditya1404Sal/wasmkernel` — Rust 进程内嵌与 AI Agent 开箱即用

如果控制面是 **Rust / Python / MCP 生态**，追求 **亚毫秒热池、极速活体 `fork()` 探索分支、以及专为 Coding Agent 设计的安全工作流**，应优先在 Rust Wasmtime 48 双雄之间按需选择（或组合使用）：

1. **`NJannasch/unkernel-rs`：面向 AI Agent 的安全与共享工作区集大成者（`src/fs9p.rs`）**：
   - **三模式 9P2000.L 共享工作区**：`src/fs9p.rs` 通过 `virtio-vsock` 端口 `564` 提供基于 `cap-std` 能力目录句柄的 9P2000.L 服务（从系统调用层面杜绝符号链接与路径穿越逃逸，并自动剥离 `S_ISUID`/`S_ISGID` 位），支持：
     - `:ro`（严格 `EROFS` 只读共享参考仓库）；
     - `:rw`（直写共享持久化工作区）；
     - `:cow`（**草稿模式 Copy-on-Write 覆写层**，支持最多 8,192 个活跃 fid；Agent 在沙箱内任意修改/删除文件均暂存于 `WorkspaceSnapshot` 内存层，宿主可通过 `WorkspaceDiff` 审阅结构化变更/统一 diff 后再选择性 `commit` 或 `discard`）。
   - **极致伸缩原语**：`VmPool::acquire()` 实现 **`<1 ms`** 后台预热池取出；`vm.fork()`、`.ukram` 与上游兼容 `KWSNAP1` 快照恢复仅需 **~40 ms**；单实例空载 RSS 仅 **51–73 MiB**，天然兼容 Linux / macOS / Windows 三端及零守护进程 OCI 拉取。
   - **Agent 纵深防御**：Linux 宿主机自动叠套 **Landlock ABI v4 外环**（禁用宿主 TCP 绑定与越权路径）、支持 **Freeze-on-Ask**（审批期间冻结整机时钟）、Level-3 VMI TLS 检测以及 `--secret` 宿主侧密钥注入与输出脱敏。
2. **同门锚点 `Aditya1404Sal/wasmkernel`：极简 Rust 嵌入式引擎与 Wasm Component 互操作（`crates/wasmkernel/src/mounts.rs`）**：
   - **最干净的宿主挂载抽象**：`crates/wasmkernel/src/mounts.rs` 提供 `MountSpec { path, fs: Arc<dyn Fs>, opts }`，通过非阻塞 channel loop 在 vsock 564 上动态挂载/卸载任意自定义 Rust `Fs` 实现，并实时统计 `MountStats`（请求数、错误数、读写字节数）。
   - **更紧凑的热启与活体分叉**：依托 Set R 定制补丁（arm64 自定义 vDSO + 修复 Binaryen 误删的 6,530 条 `atomic.fence` 屏障），实测热 `open` 仅 **24–25 ms**、活体 `fork` **34–36 ms**（父实例停顿仅 **9–10 ms**）、单条 `true` 命令 **3.0–4.6 ms**，空载 RSS 仅 **48–100 MiB**，压缩基础快照仅 **3.4–4.7 MB**。
   - **独特扩展能力**：原生导出 **WASI P2 WIT 接口（`wasmkernel:sandbox@0.1.0`）**，便于 Wasm 化的 Agent 插件直接编排完整 Linux 沙箱；且在 macOS 上附带经 **Lean 4 形式化验证（37,126 条迹向量）** 的可选 HVF 加速通道。
   - **二者取舍**：需要 Windows 支持、`:cow` diff 审阅、零守护进程 OCI、Python wheel 与 Landlock/VMI 全套 Agent 防护选 **`unkernel-rs`**；需要最精简可控的 Rust 嵌入式内核库、25 ms 热启 / 9 ms 父停顿 `fork` 或 WIT 组件接口选 **`wasmkernel`**。

---

### Top 3 详析：`KarpelesLab/nixvm` — 唯一纯 MIT 零 GPL 且架构上限最高的无内核多架构引擎

如果企业面临**严格的商业闭源分发 / 零 GPL-2.0 法务红线**，或者希望在**无特权 Pod 用纯软件执行、有裸金属/KVM/HVF 节点时无缝切换至原生硬件虚拟化**，[`KarpelesLab/nixvm`](https://github.com/KarpelesLab/nixvm) 具备全场最高的长期架构上限：

1. **进程内 `MountFs` Trait：消除一切 Guest 内核协议税（`src/fs/mod.rs`）**：
   - 因为属于 Track B1（无 Guest 内核，Rust 进程内直接处理 **241 个** Linux 系统调用），文件系统请求不再经过 guest VFS → virtqueue/vsock → FUSE/9P 序列化 → 宿主反序列化，而是通过 `MountTable` 最长前缀匹配直接路由至 `MountFs` Trait，系统调用往返低至 **170–210 ns**！
   - `MountFs` 的设计极其精炼：只读后端仅需实现 **`stat`、`read_at`、`readdir`** 三个方法，所有写方法默认返回 `EROFS`；内置 `SquashFs`（只读基座）+ `Overlay`（CoW 上层）+ **TOCTOU/符号链接免疫的 `Passthrough`**（共享持久化工作区）+ `PageSource`（不可变文件免锁按页直读映射）+ `PageStore`（共享内存页池）。
2. **四架构通吃 + 重度语言生态验证**：
   - 单一引擎覆盖 **`x86-64`、`i386`、`AArch64`、`ARMv7`** 四大 ISA，内置 OCI 镜像直拉器并缓存扁平化 SquashFS 根镜像。
   - 已在真实录制工作负载中验证运行原版 **`python:3.13`**（含 `pip install` 编译 C 扩展）、**`node:22-alpine`**（`npm install`/`npm ci` + V8 JIT）、**`oven/bun`**（含 workers、`bun install`、`bun build`）以及 **`dotnet/sdk:9.0`**（注：完整多核重载基准在 KVM 后端录制；无特权环境自动回退至 `rsemu` 解释器或 `rsemu-jit` 动态翻译引擎，后者在 AArch64 提速 **3–13×**、x86-64 提速 **1.5–7×**）。
3. **平滑的“无特权软件 → 硬件加速”演进阶梯**：
   - 同一套 Rust API、同一份 `MountFs` 持久化文件系统与同一套 `.nxs` 跨引擎快照，在无特权 Pod 与浏览器里自动走 `rsemu` / `rsemu-jit` / `wasm32`，一旦部署到具备 `/dev/kvm`（Linux x86-64）或 `Hypervisor.framework`（macOS arm64）的节点即可无缝开启硬件加速，彻底避免日后推倒重来。
4. **纯 MIT 零 GPL 合规红利**：
   - 全仓库采用单一 **MIT** 许可，不包含任何 `GPL-2.0` Linux 内核代码，非常适合闭源商业客户端、本地 IDE 插件或 OEM 私有化交付。
5. **当前边界与取舍**：处于 `pre-1.0` 活跃演进期，且作为 L3 系统调用仿真器（241 syscall），极端依赖冷门内核特性（如嵌套 Docker/iptables/自定义内核模块）的场景仍不及 L4 真内核方案（`roomette`/`unkernel-rs`）。

---

## 4. 高价值工程借鉴组件（Honorable Architectural References）

即便最终选定上述 Top 3 之一作为底座，以下 6 个经本地源码验证的专项机制也极其值得吸收进自研弹性沙箱架构中：

| 项目 | 源码锚点 | 核心可借鉴架构机制 | 实测关键量化数据 |
|---|---|---|---|
| **[`goccy/go-linux`](https://github.com/goccy/go-linux)** *(A1.4)* | `fs.go:60` `func (vm *Machine) FS(ctx)` | **跨 VM 直接挂载（VM-to-VM Shared FS）**：将一台 VM 的文件系统直接暴露为可读写 `io/fs.FS` 并作为另一台 VM 的 `Mount`，零 tar 打包、零宿主机临时目录拷贝；纯 Go `CGO_ENABLED=0` AOT 编译内核 | 基础启 **23 ms** / OCI **50 ms** / 活体恢复 **2–3 ms**（恢复运行态 PostgreSQL 17 仅 **46 ms**）；Redis RSS 仅 **107.2 MiB** |
| **[`mayuki/Rulidot`](https://github.com/mayuki/Rulidot)** *(A1.4)* | `src/Rulidot.Host/Devices/VirtioBalloon.cs`、`docs/perf/benchmark.json` | **无 KVM x64 持续高吞吐优化 + `virtio-balloon`**：展示在 x64 无 KVM 环境下，通过 NativeAOT + 高效 AArch64→x64 JIT 压榨出服务端数据库与编译器的极致吞吐 | Redis SET **23,838 req/s**、Node 22 套件 **3.4 s**、`.NET 10` 全量构建 **28.0 s**；热启 **41–50 ms** / 恢复 **13 ms** / `Exec` **0.45 ms** |
| **[`capsulerun/vpod`](https://github.com/capsulerun/vpod)** *(A2)* | `crates/machine/src/cow_ram.rs` (`CowRam::clone_shared`) | **4 KiB 粒度 Copy-on-Write Guest RAM 共享**：通过 `base: Arc<Vec<u8>>` + `pages: Vec<Option<Box<[u8]>>>` 让多个同源沙箱共享同一份只读基线内存页，仅在写缺页时按 4 KiB 分配私有页，大幅降低高并发内存占用 | **`<1 s`** LZ4 快照恢复、脏页增量挂起、**~5×** AoT 提速、10 MB WASI 0.2 单二进制 |
| **[`nyacg/computer-made-of-pages`](https://github.com/nyacg/computer-made-of-pages)** *(A1.4)* | `paged-disk.ts` | **对象存储 64 KiB 稀疏页引擎（Scale-to-Zero 远程持久化范式）**：不可变 4 MiB R2 基础分片 + append-only Fold Generations + SQLite 4 KiB 脏块 Overlay + 多级 LRU 缓存，实现无状态计算节点间毫秒级磁盘分叉 | 100 GB 稀疏 ext4 起步仅需 **45–165 R2 页**；Durable Object 活体磁盘分叉仅 **53 ms** |
| **[`jauntsh/jaunt`](https://github.com/jauntsh/jaunt)** *(A1.4)* | `README.md` / 增量加密检查点协议 | **内容寻址增量检查点与跨端迁移**：只上传变更的加密内存/磁盘块，将休眠唤醒的存储与带宽成本压缩至数百 KiB，适合长周期多轮 Agent 会话的冷热分层 | 首次上传 4.15–4.74 MiB，**重复增量保存仅 `381–534 KiB`**；100 Mbit/s 链路恢复 256 MiB 仅 **0.70 s**（1 GiB 1.23 s） |
| **[`eryx-org/eryx`](https://github.com/eryx-org/eryx)** & **[`everruns/bashkit`](https://github.com/everruns/bashkit)** *(B2)* | `eryx`: `crates/eryx/src/pool.rs`、`crates/eryx-server/src/mounts.rs`<br>`bashkit`: `crates/bashkit/docs/live_mounts.md`、`docs/snapshotting.md` | **Tier-0 分层路由回退（Fast Lane）**：当 Agent 请求仅涉及 Shell 流水线、文本检索、Python 数据分析或轻量 JS/TS（无需任意原生 ELF）时，直接命中 B2 进程内快车道，并与后置 A1/B1 共享同一份 Layer 2 工作区 | `eryx`: **745 ns** Tier-1 池命中、CPython 3.14 `.so` + QuickJS + `rg`/`git`/`go`；`bashkit`: **34.4 µs** 启动、**14.3× 快于 GNU Bash**、CoW `SnapshotGraph` + ZapCode/Monty |

---

## 5. 一句话决策矩阵

| 你的首要约束 | 推荐主力底座 | 建议搭配的增强机制 |
|---|---|---|
| **Go 服务端无特权 Pod，长驻高密度 + 1.2 GiB/s 共享 FS + 双架构 (`arm64`+`amd64`)** | **`adrianliechti/roomette`**（+ `timmy`） | 启用 `balloon.go` 自动内存回收 + 自定义 `virtiofs.FS` 对接共享工作区；轻量脚本可前置 `gbash`/`sbsh` |
| **Rust / Python / MCP Coding Agent，需要 `<1 ms` 热池 + `:cow` 审阅工作区 + Landlock 纵深防御** | **`NJannasch/unkernel-rs`**（或精简内嵌/WIT 选 **`Aditya1404Sal/wasmkernel`**） | 用 `:cow` 9P 承接不可信代码修改 + `WorkspaceDiff` 审阅提交；借鉴 `vpod` `CowRam` 与 `jaunt` 增量检查点优化冷存储 |
| **商业闭源分发 / 严禁 GPL-2.0，且需跨 4 ISA 与未来无缝升级至 KVM / HVF** | **`KarpelesLab/nixvm`** | 直接实现进程内 `MountFs` Trait 对接共享持久化存储；无特权走 `rsemu-jit`，有硬件节点自动切 KVM/HVF |
| **90% 以上为轻量 Shell / Python / TS 工具调用，仅偶发需要原生 ELF** | **双层路由：`eryx` / `bashkit`（热路径） + Top 1/2/3（重负载）** | 共享同一份 Layer 2 持久化工作区，兼得微秒级吞吐与 100% 原生 Linux 逃生舱 |
