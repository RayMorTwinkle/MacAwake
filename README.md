<div align="center">

<img src="Resources/logo.png" alt="MacAwake 图标" width="96">

# 🌙 MacAwake

### 合上盖子，让未完成的事继续。

编译还没结束，你却已经要出门了？让菜单栏里的小月亮陪 Mac 再工作一会儿。

[![macOS 13+](https://img.shields.io/badge/macOS-13%2B-24243e?style=for-the-badge&logo=apple&logoColor=white)](Package.swift)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?style=for-the-badge&logo=swift&logoColor=white)](Package.swift)
[![GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-8064d6?style=for-the-badge)](LICENSE)
[![在线体验](https://img.shields.io/badge/GitHub%20Pages-在线体验-5978d8?style=for-the-badge&logo=github&logoColor=white)](https://raymortwinkle.github.io/MacAwake/)
[![中文宣传片](https://img.shields.io/badge/▶-中文宣传片-e879a1?style=for-the-badge)](https://raymortwinkle.github.io/MacAwake/media/promo.mp4)
[![Star](https://img.shields.io/badge/⭐-点亮%20Star-f2b84b?style=for-the-badge)](https://github.com/RayMorTwinkle/MacAwake)

[✨ 在线交互体验站](https://raymortwinkle.github.io/MacAwake/) · [🎬 观看中文宣传片](https://raymortwinkle.github.io/MacAwake/media/promo.mp4) · [🚀 3 分钟上手](#quick-start) · [📊 实测对比](#evaluation) · [🏗️ 核心架构](#architecture)

</div>

<div align="center">

<a href="https://raymortwinkle.github.io/MacAwake/media/promo.mp4"><img src="docs/media/showcase-1.png" alt="MacAwake 中文宣传片封面，点击观看视频" width="100%"></a>

**▶ 点击封面，看看 MacAwake 的故事**　·　[✨ 打开在线交互体验站 ↗](https://raymortwinkle.github.io/MacAwake/)

<video controls width="100%" poster="docs/media/showcase-1.png">
  <source src="docs/media/promo.mp4" type="video/mp4">
  当前阅读器不支持视频播放，请打开宣传片链接。
</video>

<sub>GitHub README 可能不显示内嵌播放器，可以直接<a href="https://raymortwinkle.github.io/MacAwake/media/promo.mp4">观看宣传片</a>。以下画面为宣传片中的原理演示，并非应用界面截图。</sub>

<table>
  <tr>
    <td align="center"><img src="docs/media/showcase-2.png" alt="会话意图与系统回读的核对示意" width="100%"><br><strong>记住选择，重新核对</strong><br>发现偏离，尝试重新施加设置。</td>
    <td align="center"><img src="docs/media/showcase-3.png" alt="MacAwake 中文宣传片画面" width="100%"><br><strong>一轮月亮，陪你继续</strong><br>从菜单栏开始，让任务多跑一会儿。</td>
  </tr>
</table>

</div>

## 💡 为什么做它？

🌙 下载到一半、编译还在跑，合上 MacBook 却可能让任务停下来。MacAwake 把合盖不休眠放进菜单栏：选好时长，等系统确认开启，再安心去忙别的。⏱️ 到期时它会尝试恢复设置；如果开启还没得到确认，也会明明白白告诉你。

## ✨ 核心亮点

- 🌙 **一轮月亮，就是开关**：左键打开菜单；右键或 Control + 点击直接切换。实心月亮表示已观测到开启，时钟表示开启尚待确认。
- ⏱️ **时间交给你决定**：30 分钟、1 小时、2 小时、4 小时、自定义或不限时；需要多一点时间，也可以延长 30 分钟。
- 🧭 **记住选择，持续核对**：比较会话意图与系统读数，发现不一致时尝试重新施加设置；尚未确认时仍可取消请求。
- 🔋 **状态和工具，一处看见**：查看电池与会话状态，也能使用能效调度、自动化规则和合盖统计。
- 🛠️ **原生构建，开放复验**：Swift 编写的 macOS 菜单栏应用，源码、测试和评测记录都在仓库里。

<a id="architecture"></a>
## 🏗️ 工作原理

你选择的「希望保持清醒」和系统读回的「实际状态」各有位置。MacAwake 持续核对两者，再把确认结果反馈给你。

```mermaid
flowchart LR
    U["🌙 菜单栏 / 主窗口"] --> C["会话控制器<br/>意图与到期时间"]
    C --> E["MacAwakeCore<br/>计算下一步"]
    E --> C
    C --> W["PowerManager<br/>通过 pmset 写入"]
    W --> S["macOS 电源设置"]
    S --> R["PowerStateReader<br/>读取系统状态"]
    R --> C
    C --> F["反馈层<br/>已确认 / 待确认"]
    F --> U
```

读取优先使用 IOKit 私有符号，不可用时降级到 `pmset -g`；写入依赖管理员授权和 `pmset`。**发出开启请求，并不等于系统已经确认开启。**

<a id="evaluation"></a>
## 📊 实测改善：同一组故障，前后对照

当开启写入被拒绝时，旧版仍显示已开启；重构后显示「尚未确认开启」，并保留取消请求的入口。下表是同一驱动、同一期望值下的**断言通过数**：

| 定向回放 | Before · 基线 | After · 重构后 |
| :--- | ---: | ---: |
| 菜单、会话及到期通知 | 4 / 8 | **8 / 8** |
| 电源回读与电池文本 | 9 / 17 | **17 / 17** |
| 定时输入与合盖统计 | 16 / 29 | **29 / 29** |
| 原有回归套件 | 98 / 98 | **98 / 98** |

<details>
<summary><strong>🔬 这些数字怎么来的？</strong></summary>

这是围绕缺陷挑选的固定样例通过数，不是用户故障率、性能或续航数据。基线为 `daa8c30`，复测对象为 `c9725f0`；环境为 macOS 15.3.1、arm64、Swift 6.1.2。菜单回放使用真实菜单与会话控制器，电源读写、通知等由测试替身接管。

本轮没有测量真实合盖、睡眠完成、管理员交互、能耗或修复延迟。到期解除失败时，控制器仍会结束会话并可能尝试立即睡眠；此次改进的是反馈，未改变该策略。完整方法、原始输出和其他局限见 [评测报告](docs/evals/refactor-1126-report.md)。在包含基线提交的普通 Git 克隆中，可用 `./docs/evals/artifacts/replay-pair.sh` 复现成对回放。

</details>

<a id="quick-start"></a>
## 🚀 3 分钟本地跑起来

准备 **macOS 13 或更新版本**和 **Swift 6 工具链**，打开终端：

```bash
git clone https://github.com/RayMorTwinkle/MacAwake.git
cd MacAwake
./scripts/build.sh 2.0.0
open build/MacAwake.app
```

构建时间取决于本机环境；脚本生成本机 **ad-hoc 签名**的 App。需要验证核心逻辑与隔离回放时，在仓库根目录运行 `./scripts/run-tests.sh`。

1. 🌙 点击菜单栏月亮，选择时长。自定义支持 `90`、`1.5h`、`1 小时 30 分钟`；有歧义的 `1,5h` 会被拒绝。
2. 🔑 首次修改电源设置可能需要管理员授权。看到**实心月亮**再合盖；显示待确认时，可以等待后续核对或取消开启请求。
3. ⏰ 用完可手动关闭。**「到点后强制睡眠」默认开启**，可在菜单中关闭；关闭后到期只尝试恢复常规睡眠设置。

> 合盖运行会耗电、发热，请保持通风，不要放进包里运行。设置可能在重启后继续生效；正常退出时 App 会尝试释放定时会话，不限时会话保留当前系统值。

<details>
<summary><strong>🔐 授权范围与卸载</strong></summary>

首次授权会创建 `/etc/sudoers.d/macawake`，允许当前用户免密执行 `/usr/bin/pmset`，**覆盖该程序的参数范围**，并非只允许某个开关参数。卸载时先退出 MacAwake，再按需恢复设置并移除授权：

```bash
sudo pmset -a disablesleep 0
sudo rm -f /etc/sudoers.d/macawake
```

</details>

## 📚 延伸阅读 & 许可

- ✨ [在线交互体验站](https://raymortwinkle.github.io/MacAwake/)：模拟写入失败、外部改写和会话到期。
- 🎬 [中文宣传片](https://raymortwinkle.github.io/MacAwake/media/promo.mp4) · [仓库中的视频](docs/media/promo.mp4)
- 📊 [评测报告](docs/evals/refactor-1126-report.md) · [原始回放记录](docs/evals/artifacts/)
- 🌍 [English guide（较早版本）](README_en.md) · [Ray 的个人主页](https://raymor.top)
- 📄 [GPL-3.0 开源协议](LICENSE)

感谢 [LidAwake](https://github.com/NeoSpecies/LidAwake) 带来的功能启发，以及 [SVG Repo](https://www.svgrepo.com/) 提供的 MacBook 图标轮廓。能效调度参考了 [EfficiencyTool](https://github.com/Mmohet/EfficiencyTool)。

<div align="center">

**如果 MacAwake 帮你留住了一段未完成的工作，欢迎点个 ⭐ Star。**

<sub>MacAwake · 合上盖子，让未完成的事继续</sub>

</div>
