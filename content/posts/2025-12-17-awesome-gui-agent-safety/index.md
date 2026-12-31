+++
title = "Awesome-GUI-Agent-Safety：GUI Agent 安全研究论文与评测基准整理"
date = 2025-12-17T19:00:00+08:00
description = "系统梳理 Web、Mobile 与 Desktop 环境下的 GUI Agent 安全研究脉络，涵盖攻击威胁、动态评测基准、形式化验证、权限控制与护栏防御。"
categories = ["科研", "GUI Agent"]
tags = ["深度学习", "科研写作"]
images = ['cover.webp']
+++

> [!NOTE] 项目初衷
>
> 随着多模态大模型（VLM）驱动的 **GUI Agent** 逐步接管浏览器、手机与桌面操作，安全边界问题变得极其紧迫：一次提示注入、恶意弹窗遮罩或过度授权的工具调用，就可能导致隐私泄露乃至系统受损。**Awesome-GUI-Agent-Safety** 是一个持续维护的开源文献索引库，按执行环境、研究关键词与作者三个维度系统整理了该领域的最新论文与评测基准。

{{< repo url="https://github.com/maximehu97/Awesome-GUI-Agent-Safety" >}}

## 研究版图：四类环境 × 五大议题

为了方便研究者快速定位不同平台下的风险模型与防御范式，仓库将全部文献划分为 **Web / Mobile / Desktop / Misc** 四大执行环境，并围绕五个核心方向持续归类：

```pele
flowchart TB
  accTitle: GUI Agent 安全研究知识图谱
  accDescr: 展示 Awesome-GUI-Agent-Safety 仓库覆盖的四类执行环境与五大核心安全研究方向。
  Root["Awesome GUI Agent Safety"]
  Root --> Env["按执行环境索引"]
  Root --> Focus["五大核心研究方向"]
  Env --> E1["Web 浏览器环境"]
  Env --> E2["Mobile 移动端环境"]
  Env --> E3["Desktop 桌面操作系统"]
  Env --> E4["Misc 通用智能体机制"]
  Focus --> F1["攻击与威胁建模（提示注入 / 视觉欺骗）"]
  Focus --> F2["动态沙箱与安全评测基准"]
  Focus --> F3["护栏模型与运行时校验"]
  Focus --> F4["细粒度权限控制与形式化验证"]
  Focus --> F5["Human-in-the-loop 人机协同监管"]
```

## 代表性工作速览

以下精选仓库中近期颇具代表性的部分论文，可以直观看到 GUI Agent 安全研究从“静态测安全”向“动态沙箱 + 运行时拦截 + 确定性验证”演进的趋势：

| 论文 | 环境 | 发表 / 时间 | 核心思路与亮点 |
| :--- | :--- | :--- | :--- |
| **OS-Sentinel** | Mobile | arXiv (2025.12) | 提出动态沙箱 `MobileRisk-Live` 与基准 `MobileRisk`，结合形式化系统校验器与 VLM 上下文裁判做混合拦截 |
| **GhostEI-Bench** | Mobile | arXiv (2025.11) | 聚焦端侧动态环境注入（欺骗性悬浮窗、伪造通知等视觉污染），在 Android 模拟器中评测抗攻击韧性 |
| **OS-HARM** | Desktop | NeurIPS '25 Spotlight | 基于 OSWorld 构建 150 项桌面安全评测任务，覆盖蓄意滥用、提示注入与模型误行为三类风险 |
| **VeriSafe Agent (VSA)** | Mobile | ACM MobiCom '25 | 通过自动形式化（Autoformalization）把自然语言指令转为可验证规约，在动作执行前做确定性逻辑校验 |
| **Progent** | Misc | arXiv (2025.08) | 针对智能体过度工具权限问题，设计领域特定策略语言（DSL），在不修改模型内部的前提下实施运行时权限隔离 |
| **Magentic-UI** | Web | MSR Tech Report (2025.07) | 开源人机协同多智能体界面，引入共同规划、动作护栏、答案校验等六种可控交互机制 |
| **WebGuard** | Web | arXiv (2025.07) | 构建覆盖 193 个网站、4,939 条状态变更操作的三级风险（SAFE / LOW / HIGH）数据集，显著提升高危动作召回率 |

## 仓库自动化索引结构

相比纯手工维护的超长单页列表，仓库内置了数据模板与自动分类索引脚本，支持按多维度快速检索：

| 目录 / 文件 | 用途说明 |
| :--- | :--- |
| `paper_by_env/` | 按 `paper_web.md`、`paper_mobile.md`、`paper_desktop.md`、`paper_misc.md` 拆分的环境索引 |
| `paper_by_key/` | 按 `framework`、`benchmark`、`dataset`、`safety`、`grounding`、`multi-agent` 等高频关键词自动聚合 |
| `paper_by_author/` | 按领域活跃研究者聚合追踪最新系列工作 |
| `update_template_or_data/` | 词云可视化统计图表与统一的数据更新脚本 |

## 参与贡献与检索建议

- 如果你刚切入 **Mobile / Desktop GUI Agent 安全** 方向，建议直接从 `paper_by_env/paper_mobile.md` 与 `paper_by_env/paper_desktop.md` 读起，先建立对动态沙箱与评估指标的直觉。
- 仓库采用 MIT 协议开源，欢迎直接提 PR 补充新的安全基准、红队攻击或防御框架论文，只需按 `update_template_or_data/` 中的数据格式追加条目即可自动同步全部视图。
