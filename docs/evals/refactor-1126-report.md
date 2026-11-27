# 点了「开启」之后，菜单有证据亮起月亮吗？

MacAwake 的一次缺陷取证与修复 · Batch 4 / 2026-11-26

拒绝一次电源设置写入，旧版菜单仍显示「状态：合盖不休眠（不限时）」。在相同的故障下，新版显示「状态：尚未确认开启」，用户可以取消请求。外部更改被成功修复的场景，在两版都能通过。此次修复集中在用户能否相信菜单、定时输入和统计摘要。

## 实验结果

基线为 `backup1126` 的 `daa8c300ab4f92b758fe357f59b8633ba0689a96`。复测对象为本地重构提交 `c9725f0130a6c3f28c90326bf1010cbfd5e7b41a`。每行的两次运行共用同一驱动与期望值。每个分数表示通过的断言数 / 此组断言数。

| 观察对象 | 基线 | 重构后 | 原始输出 |
| --- | ---: | ---: | --- |
| 原有回归套件 | 98/98 | 98/98 | [前](artifacts/core-before.txt) · [后](artifacts/core-after.txt) |
| 定时输入与合盖统计 | 16/29 | 29/29 | [前](artifacts/core-before.txt) · [后](artifacts/core-after.txt) |
| 电源回读与电池文本 | 9/17 | 17/17 | [前](artifacts/power-before.txt) · [后](artifacts/power-after.txt) |
| 菜单、会话及到期通知 | 4/8 | 8/8 | [前](artifacts/menu-before.txt) · [后](artifacts/menu-after.txt) |

两个版本都完成了 Release GUI 编译。完整测试入口的重构后运行也已留档。两次编译都有既存警告，涉及进程名字符串转换和自动化页的 SwiftUI 绑定闭包。本次没有把编译耗时用作性能指标。[完整入口输出](artifacts/all-tests-after.txt)

## 能从失败行追到什么

| 输入或操作 | 旧版行为 | 新版行为 |
| --- | --- | --- |
| 系统读回关闭，开启请求的写入失败 | 持有会话就显示已开启 | 待确认图标、菜单和主窗口标题，保留取消操作 |
| 定时已到，解除防休眠写入失败 | 通知声称已恢复并强制睡眠 | 提示恢复尚未确认 |
| 已恢复设置，立即睡眠请求失败 | 通知声称已强制睡眠 | 告知已发出请求，保留对实际入睡的区分 |
| 输入 `1,5h` | 删除逗号，得到 54,000 秒 | 拒绝歧义输入；`1.5h` 仍得到 5,400 秒 |
| 先出现提示语中的字段名，再出现正式字段 | 取到提示语中的值 | 按行首字段解析，遇到矛盾读数返回 unknown |
| 120 秒的入睡记录与倒序 30 秒记录一起汇总 | 平均 45 秒 | 剔除倒序样本，平均 120 秒；真实零秒仍参与均值 |

「不休眠」是系统设置，「希望保持清醒」是会话意图。旧 UI 把两者用一个“或”连在一起。这能正确回答“下次点击该关闭吗”，却无法回答“系统现在开了吗”。现在菜单和主窗口从同一个反馈层取图标、待确认状态和动作语义。可取消的会话在写入失败后仍然存在。历史计数改称“已自动重新施加设置”，因为读数未知也可能触发写入，无法据此断定是哪一个外部程序改写。原有收敛器继续在后续事件中比较期望值与观测值。[反馈层](../../Sources/MacAwake/SessionFeedback.swift) · [菜单](../../Sources/MacAwake/AppDelegate.swift)

时长解析先读数字，再读单位，只在完整的分量间接受逗号。统计聚合也保留了一个重要区别：时钟倒退表示这段时间未知，真实零秒则是一个有效观测。事件仍保存在原来的 Codable 模型中，界面仍可计数。[时长解析](../../Sources/MacAwakeCore/Duration.swift) · [统计聚合](../../Sources/MacAwakeCore/StatsCore.swift)

## 如何复现

需要 macOS、Swift 6 工具链以及包含基线提交的普通 Git 克隆。从仓库根目录执行。脚本向新的临时目录写日志，运行结束前会打印目录名，已有记录可以继续用于比对。

```sh
./scripts/run-tests.sh
./docs/evals/artifacts/replay-pair.sh
```

第二条命令默认从固定备份提交导出源码，与当前工作树对照。要锁定已提交的新版本，可以运行 `./docs/evals/artifacts/replay-pair.sh daa8c300ab4f92b758fe357f59b8633ba0689a96 c9725f0130a6c3f28c90326bf1010cbfd5e7b41a`。基线含已知反例，单跑旧代码的相关回放会返回 1。成对脚本还检查结算行，编译故障不能冒充预期失败。[成对入口](artifacts/replay-pair.sh) · [构建与 Core 评测器](artifacts/evaluate-core.sh)

- **环境**　macOS 15.3.1、arm64、Apple Swift 6.1.2、SDK 15.5。两组均采用优化编译和 UTC。编译器信息、源文件与驱动摘要写在各组日志开头。
- **Core**　从每个版本编译实际解析、会话和聚合代码。同一份输入覆盖正常语法、越界、歧义，以及正常、未结束和倒序的统计样本。[驱动](../../Tests/ReliabilityReplay/main.swift)
- **电源文本**　同一组手工构造的文本传给各版本的生产解析器。未知、矛盾和词边界均有精确的期望输出。[驱动](../../Tools/PowerReplay/main.swift)
- **菜单**　编译各自版本的真实 `AppDelegate`、`SessionController` 和 AppKit 菜单。临时副本附加只供回放的探针，能读取菜单标题和通知正文。电源读写、通知投递、偏好与周边服务均由测试替身接管。定时到期通过传入已经越过的截止时间触发。[菜单探针](../../Tools/SessionReplay/MenuProbe.swift) · [替身](../../Tools/SessionReplay/Fixtures.swift)

## 三个面试视角

**产品经理｜用户究竟在依据什么做决定？** 用户看到实心月亮，就可能合盖离开。权限被拒后，“我还希望它开着”仍然成立，“我现在可以放心合盖”缺少依据。为这种情形提供可取消的待确认状态，同时保留正常状态下的一键开关。演示时先模拟写入拒绝，再恢复写入，观察动作与反馈如何变化。

**AI Agent 开发｜如何验收一条带系统副作用的指令？** 可以把工具返回、持久意图和外部观测分别记录。这个项目的反例是“发出了 sleep 请求”被翻译成“已经睡了”。用内存替身注入拒绝，读取最终用户看见的字符串，再用成功修复漂移的正例防止修好失败提示却伤到正常路径。这种验收也适用于会写文件或更新任务状态的执行 Agent。

**后训练与评测｜如何识别总分掩盖的错误？** 两版的旧套件都是 98/98。加入一组预先写明期望的失败场景，才看见“接受不合法输入”和“成功文案缺证据”两类问题。训练评估可以据此设计带反事实的成对样本，例如同一请求分别返回成功、明确失败、未知读数。这里的样本是围绕缺陷挑选的回归集，没有留出集，也没有做模型后训练。逐项判定可以复验，真实用户故障率仍需另行采样。

## 适用边界与 SKIPPED_BLACKBOX

本轮验证了运行中的 Swift 逻辑、实际构造的菜单和隔离的事件顺序。真实机器的合盖、睡眠完成、管理员交互、不同 macOS 版本的兼容性、能耗和修复延迟均未在本轮测量。强制退出仍会丢失进程内的处理机会。到期解除若失败，现有控制器仍会结束会话并可能尝试立即睡眠，本轮改进了反馈，未改变该底层策略。正常退出时解除失败后的持久化恢复同样需要真机验证。

以下路径相对仓库根目录。它们保留基线版本和调用契约。没有采集个人电池、进程、授权或运行日志。

| 保留范围 | 文件 |
| --- | --- |
| 会话控制与具名商业工具的历史观测 | `Sources/MacAwake/SessionController.swift`、`Sources/MacAwakeCore/Session.swift` |
| 管理员授权与特权电源写入 | `Sources/MacAwake/SudoersManager.swift`、`Sources/MacAwake/PowerManager.swift` |
| 私有系统读取、亮度及进程级服务 | `Sources/MacAwake/PowerStateReader.swift`、`PowerSnapshotService.swift`、`BrightnessService.swift`、`ProcessScanner.swift`、`TaskPolicyService.swift`（后四个亦在 `Sources/MacAwake/`） |
| 既有调度参照、动作执行与记录路径 | `Sources/MacAwake/AppPickerStore.swift`、`EfficiencyEngine.swift`、`AutomationEngine.swift`、`StatsRecorder.swift`、`Logger.swift`、`Sources/MacAwakeCore/EfficiencyCore.swift` |
| 已有授权文案、旧测试与历史说明 | 两种语言原有的 `Localizable.strings`、`Tests/MacAwakeTests/main.swift`、`scripts/build.sh`、`README_en.md`；中文 README 的原有技术与排错原文保留于折叠区 |

另一个源码审阅发现是统计记录器在检查“是否已收口”之前调用了 `popLast()`，重复收口可能移走最后一条已完成记录。这条路径在保留范围内，尚未用完整的真机睡眠/开盖序列复现，不计入任何修复指标。
