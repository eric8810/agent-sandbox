# agent-sandbox

> **开源无特权跨平台软件层轻量级沙箱全景调研（2026 年 12 月）** × **极致弹性共享持久化 FS AI Agent 执行环境架构指南**

[![Survey Date](https://img.shields.io/badge/Survey_Date-2026--12--26-blue)](docs/survey-2026-12.md)
[![OSI Projects](https://img.shields.io/badge/OSI_Open--Source_Projects-130-brightgreen)](docs/survey-2026-12.md)
[![Audited Repos](https://img.shields.io/badge/Locally_Audited_Repos-194-informational)](repos-manifest.json)
[![Audit Gates](https://img.shields.io/badge/5_Audit_Gates-ALL_PASS_(0_Defects)-success)](docs/audit/verifier-audit.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

本仓库整理并公开截至 **2026 年 12 月 26 日** 的**开源、无特权、跨平台软件层轻量级沙箱**全景源码级调研成果，以及面向 **AI Agent 弹性执行环境（极致动态伸缩 + 任意原生 Linux ELF + 轻量 Shell/Python/TS + 共享持久化文件系统）** 的工程架构与选型指南。

所有纳入统计的 **130 个 OSI 认证开源项目**（共 **194 个**本地克隆审计仓库，含对照基线与排除取证）均满足**零特权硬门槛**——运行时不依赖 `/dev/kvm`、Apple `Hypervisor.framework` / `Virtualization.framework`、`libkrun`、Docker/containerd 守护进程、root 权限、`CAP_SYS_ADMIN` 或仅限 Linux 宿主的 namespaces/`ptrace`/`seccomp`——并全部通过 5 项独立审计门禁核验（0 跨赛道重复计数、194/194 Git 克隆与许可证实测一致）。

---

## 仓库导航

| 文件 / 目录 | 内容说明 |
|---|---|
| [docs/survey-2026-12.md](docs/survey-2026-12.md) | **全景综合深度调研报告（中文）**：130 项全景统计、Top 18 旗舰深度对比、三大硬约束拆解、帕累托前沿与 5 大避坑指南、全量 130 项索引与 4 大附录 |
| [docs/architecture-elastic-agent-sandbox.md](docs/architecture-elastic-agent-sandbox.md) | **弹性共享 FS AI Agent 执行环境架构与选型指南（中文）**：两大架构分水岭、三层解耦架构图、源码核验 Top 3 深度选型与 6 大工程借鉴机制 |
| [docs/audit/verifier-audit.md](docs/audit/verifier-audit.md) | **独立交叉审计与 5 门禁签收报告（English）**：去重台账、盘面完整性校验、假开源/伪无特权拆穿清单与许可拆分说明 |
| [docs/tracks/a1-wasm-linux-kernel.md](docs/tracks/a1-wasm-linux-kernel.md) | **Track A1 底层调研**：真实 OS 内核直接编译为 WebAssembly 及多语言 AOT 宿主（46 项 / 52 纳入克隆） |
| [docs/tracks/a2-wasm-cpu-emulators.md](docs/tracks/a2-wasm-cpu-emulators.md) | **Track A2 底层调研**：纯软件 / Wasm 硬件与 CPU 仿真器运行完整 OS（44 项 / 48 纳入克隆） |
| [docs/tracks/b1-userspace-syscall-emu.md](docs/tracks/b1-userspace-syscall-emu.md) | **Track B1 底层调研**：无 Guest 内核的用户态二进制翻译 + Linux/POSIX 系统调用仿真（16 项 / 19 纳入克隆 + 3 Linux 对照） |
| [docs/tracks/b2-virtual-posix-webcontainer.md](docs/tracks/b2-virtual-posix-webcontainer.md) | **Track B2 底层调研**：虚拟 POSIX / WASI-WASIX OS、开源 WebContainer 与 Agent 虚拟 Bash+VFS（24 项 / 27 纳入克隆 + 4 闭源对照） |
| [repos-manifest.json](repos-manifest.json) | **194 个本地审计仓库精确清单**：记录每个仓库的赛道、相对路径、分类桶、GitHub URL、审计时精确 `commit_sha` 与 `commit_date` |
| [scripts/clone-repos.sh](scripts/clone-repos.sh) | **一键并行复现脚本**：读取 `repos-manifest.json` 按赛道并行浅克隆（`--track` / `--jobs` / `--dry-run`）至本地 `./repos/`（已 `.gitignore`） |
| [LICENSE](LICENSE) | 本仓库文档与脚本的 MIT 许可证 |

---

## 全景统计总览（2026-12-26）

| 技术赛道 | 赛道定位与技术路线 | 纳入 OSI 开源项目（去重） | 纳入本地克隆 | 附录对照（不计入 130） | 已审计排除（本地取证克隆） | 审计克隆合计 | 5 项审计门禁 |
|---|---|---:|---:|---:|---:|---:|---|
| **Track A1** | 真实 OS 内核直接编译为 WebAssembly（及 AOT 翻译宿主） | **46** | **52** | 0 | 20+ *(5)* | **57** | PASS (0 缺陷) |
| **Track A2** | 纯软件 / Wasm 硬件与 CPU 仿真器运行完整 OS | **44** | **48** | 0 | 36 *(7)* | **55** | PASS (0 缺陷) |
| **Track B1** | 无 Guest 内核：用户态二进制翻译 + Linux/POSIX 系统调用仿真 | **16** | **19** | **3**（Linux 限定：`bwrap`/`proot`/`gVisor`） | 28 *(15)* | **37** | PASS (0 缺陷) |
| **Track B2** | 虚拟 POSIX / WASI-WASIX OS、开源 WebContainer 与 Agent 虚拟 Bash+VFS | **24** | **27** | **2 家族 / 4 克隆**（闭源：`WebContainers`/`CheerpX-WebVM-BrowserPod`） | 32 *(14)* | **45** | PASS (0 缺陷) |
| **合计（去重）** | **四赛道 0 跨轨重复（重叠集合 `{}`）** | **130** | **146** | **5 家族（7 克隆）** | **116+ *(41)*** | **194** | **全部 PASS** |

---

## 弹性共享 FS × 原生 Linux ELF Agent 沙箱 Top 3 推荐

完整架构图、源码接口剖析与工程借鉴（`go-linux`、`Rulidot`、`vpod`、`computer-made-of-pages`、`jaunt`、B2 `eryx`/`bashkit` 双层路由）请阅读 **[docs/architecture-elastic-agent-sandbox.md](docs/architecture-elastic-agent-sandbox.md)**：

1. **Top 1 综合工程最强（无特权 Go Pod / 1.2 GiB/s 共享 FS / `virtio-balloon` 内存回收 / 双架构 `arm64`+`amd64`）**：[`adrianliechti/roomette`](https://github.com/adrianliechti/roomette)
   - 源码验证 `virtiofs/virtiofs.go`（guest CPU 同步零拷贝直填页，`virtiofs.FS` 可插拔接口）与 `balloon.go`（5 s 空载将 RSS 从 474 MiB 自动回收至 194 MiB）；纯 Go 零 cgo，仅增 +8.9 MiB，单内核同时运行 `arm64`(SVE) 与 `amd64`(AVX-512)。
2. **Top 2 Rust 进程内嵌 & AI Agent 开箱即用（`<1 ms` 热池 / `:ro`:`:rw`:`:cow` 9P 共享工作区 / 零守护进程 OCI / Landlock 外环）**：[`NJannasch/unkernel-rs`](https://github.com/NJannasch/unkernel-rs) + 同门锚点 [`Aditya1404Sal/wasmkernel`](https://github.com/Aditya1404Sal/wasmkernel)
   - `unkernel-rs`（`src/fs9p.rs`）：`<1 ms` `VmPool::acquire()`、~40 ms `vm.fork()`、51–73 MiB RSS、`:cow` 草稿工作区 + `WorkspaceDiff`、Landlock ABI v4 + VMI TLS + `--secret` 脱敏、跨 Linux/macOS/Windows 三端。
   - `wasmkernel`（`crates/wasmkernel/src/mounts.rs`）：`Arc<dyn Fs>` 非阻塞挂载、24–25 ms 热 `open` / 34–36 ms 活体 `fork`（父停顿 9–10 ms）、48–100 MiB RSS、独创 `wasmkernel:sandbox@0.1.0` WIT 组件接口与 Lean 4 验证可选 HVF 通道。
3. **Top 3 架构上限最高 & 唯一纯 MIT 零 GPL（170–210 ns 进程内 `MountFs` / 4 架构 / Python 3.13 + Node 22 + Bun / KVM-HVF 无缝升级）**：[`KarpelesLab/nixvm`](https://github.com/KarpelesLab/nixvm)
   - `src/fs/mod.rs` 进程内 `MountFs` Trait（零 FUSE/9P 协议序列化，支持 `Overlay` + TOCTOU-safe `Passthrough` + `PageSource`）；覆盖 `x86-64`/`i386`/`AArch64`/`ARMv7`；无特权环境走 `rsemu`/`rsemu-jit`（20 ms Alpine shell），有 KVM/HVF 宿主机时零代码改造无缝加速；**全仓纯 MIT，无 GPL-2.0 内核分发义务**。

---

## 快速复现 194 个本地审计仓库

本仓库不直接提交 194 个第三方 Git 仓库源码，而是通过 [repos-manifest.json](repos-manifest.json) 与 [scripts/clone-repos.sh](scripts/clone-repos.sh) 提供可重复的并行浅克隆复现：

```bash
# 1. 预演检查（不实际下载，列出全部 194 个目标路径与审计提交 SHA）
./scripts/clone-repos.sh --dry-run

# 2. 按需仅克隆指定赛道（例如 Track A1，8 并发）
./scripts/clone-repos.sh --track a1 --jobs 8

# 3. 复现全部 4 个赛道共 194 个审计仓库到 ./repos/（已加入 .gitignore）
./scripts/clone-repos.sh --track all --jobs 8
```

---

## 许可证与上游合规说明

- **本仓库内容（文档、调研报告、架构指南、清单与脚本）**：采用 **[MIT License](LICENSE)** 开源发布（`Copyright (c) 2026 eric8810`）。
- **上游第三方项目许可警示（尤其是 Track A1 的 GPL-2.0 拆分）**：本仓库引用的 130 个开源项目各自遵循其上游许可证。特别提醒——绝大多数 **Track A1** 项目的宿主/SDK 为 `MIT`/`Apache-2.0`/`BSD`，但其编译后的 Linux 内核产物（`.wasm`、AOT 翻译内核包或含内核内存页的活体快照）为 **`GPL-2.0-only`**（`kwemu` 为 `GPL-2.0-or-later`）；在内部 SaaS 服务端运行通常不触发对外分发义务，但对外分发静态绑定内核的二进制客户端或快照前请务必审查对应源码合规要求。详见 [docs/survey-2026-12.md §4.2](docs/survey-2026-12.md#42-避坑-2开源许可陷阱双许可拆分与缺失-license-文件隐患)。
