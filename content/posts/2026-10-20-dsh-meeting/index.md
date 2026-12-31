+++
title = "dsh-meeting：基于 A2A 的局域网多智能体冲突协商插件"
date = 2026-10-20T18:00:00+08:00
description = "每人一个 DeepSeek Harness 个人助理，在局域网内通过 A2A 协议自动发现彼此并协商排会、约周末团建与投票点奶茶。"
categories = ["项目", "Multi-Agent"]
tags = ["编程", "工具配置"]
images = ['cover.webp']
+++

> [!TIP] 项目定位
>
> **dsh-meeting** 是一个面向 **DeepSeek Harness（DSH）** 的多智能体冲突协商插件。它抛弃中心化调度服务器，让局域网里的每个人在本机运行一位只代表自己的 AI 助理，通过 **A2A 协议**与 **mDNS 自动发现**互相协商日程、团建与团餐，在保护个人隐私的前提下由本人最终拍板。

{{< repo url="https://github.com/maximehu97/dsh-meeting" >}}

## 为什么做这件事

约一个三五人的会议，现实里往往充满低效的来回拉扯：群里问一圈谁有空、大家翻日历、发现完全没有交集、再私聊某位同事“午休能不能让一下”、最后手动订会议室发邀请。约周末团建或团奶茶就更复杂了——除了凑时间，还要顾及每个人的隐性安排与乳糖不耐、坚果过敏等口味忌口。

`dsh-meeting` 的设计围绕四条核心原则展开：

| 设计原则 | 具体实现 |
| :--- | :--- |
| **一机一助理** | 每位助理仅代表单个人，只读写本机 `~/.dsh-meeting/state.json` 中的日程、偏好与原始记录 |
| **去中心化 A2A 协商** | 助理之间直接收发结构化报文，不需要中心服务器 |
| **隐私脱敏对外** | 对外仅暴露「可用 / 勉强 / 需本人点头」，绝不泄露具体原因（例如不会说 12:00–13:30 是午休） |
| **高敏决策本人拍板** | 涉及占用受保护时段等决定，通过 `ask_owner` 弹出手机端确认卡片，`grant_exemption` 仅在本人 30 分钟内点头后生效 |

## 协商协议与报文流

当发起人对助理说“约刘经理、赵经理周四开个一小时的双十一联合方案会，越早越好”时，多智能体之间会完成一轮类 TCP 握手式的冲突协商：

```pele
sequenceDiagram
  accTitle: dsh-meeting A2A 多智能体排会协议流
  accDescr: 发起方助理通过 SYN、SYN-ACK、RELAX、PROPOSE、ACK 与 CONFIRM 完成去中心化协商。
  participant A as 李经理的助理
  participant B as 刘经理的助理
  participant Owner as 刘经理本人（手机页）
  A->>B: SYN（请求周四可用时段）
  B-->>A: SYN-ACK（返回脱敏忙闲：空闲 / 勉强 / 需本人点头）
  Note over A: 本机求交，发现最早时段需松绑午休
  A->>B: RELAX（松绑请求）
  B->>Owner: ask_owner 弹出确认卡片
  Owner-->>B: 选择保留午休
  B-->>A: 拒绝松绑
  A->>B: PROPOSE（改提 14:00-15:00）
  B-->>A: ACK（同意）
  A->>B: CONFIRM（订会议室并同步写入双方日历）
```

除了同级排会的三次握手，协议还内置了另外三类高频协作原语：

- **上级通知（`NOTICE`）**：直接通知下属会议时间，下属助理根据主人偏好自动把低优先级冲突日程（如 1on1）顺延。
- **隐性档案提取与团建求交**：首次协商周末团建时，助理先读取本机原始记录（家庭群、备忘录、12306 订单、体检报告），提炼出个人档案写入「记住的」，再在全局寻找代价最小的让步方案。
- **奶茶投票（`VOTE` / `BALLOT`）**：各助理依据忌口为备选店铺打分（0–3 分，忌口可一票否决），平票交由发起人拍板并自动汇总成免配送费团单。

## 系统架构与模块拆分

插件通过 `cordis.patch.yml` 的 bundle patch 向本机 DSH 进程注入三个核心组件，不改动已有模型与对话配置：

```pele
flowchart LR
  accTitle: dsh-meeting 单机节点架构
  accDescr: 展示本机节点、助理 preset、入站 A2A 以及 mDNS 局域网发现之间的关系。
  UI["手机页 / DSH 侧栏 (:4500)"] <-->|"REST + SSE"| Node["本机节点 dsh-meeting (:4500)"]
  Node <-->|"MCP Streamable HTTP (127.0.0.1)"| Agent["助理 preset: meeting"]
  Node -->|"出站 A2A JSON-RPC"| PeerA2A["同事节点 A2A (:41500)"]
  PeerNode["同事本机节点 (:4500)"] -->|"入站 A2A"| InA2A["@amaster.ai/dsh-a2a (:41500)"]
  InA2A --> Agent
  Node <-->|"mDNS _dshmeet._tcp"| LAN["局域网自动发现"]
```

| 源码路径 | 核心职责 |
| :--- | :--- |
| `lib/index.js` / `lib/client.js` | Cordis 插件入口与 DSH 网页侧栏「约会议」页面注册 |
| `lib/node.mjs` | 本机状态管理、出站 A2A 调用、mDNS 发现（每 15s 心跳）与 `/peer/*` HTTP 路由 |
| `lib/mcp.mjs` | 向助理暴露 `send_a2a`、`reply_a2a`、`ask_owner`、`grant_exemption` 等 MCP 工具 |
| `lib/engine.mjs` | 带日期的忙闲交集计算、代价最小松绑与投票计票引擎 |
| `web/` | 面向手机端与桌面的响应式交互界面，内置 13 人示例公司通讯录与 `@` 群聊 |

## 快速安装与上手

前提：已安装 DeepSeek Harness 网页版或桌面版，且目标 profile 的默认模型已就绪。

{{< tabs label="dsh-meeting 安装方式" >}}
{{< tab title="DSH 网页界面安装" >}}
1. 打开 DSH 网页端，进入左侧栏 **插件 → 添加插件**。
2. 粘贴以下发布包地址并点击安装：

```text
https://github.com/maximehu97/dsh-meeting/releases/latest/download/dsh-meeting.tgz
```

3. 启用插件并重启 `dsh web`，侧栏即出现「📅 约会议」（也可直接访问 `http://127.0.0.1:4500/`）。
{{< /tab >}}
{{< tab title="CLI 命令行安装" >}}
```bash {title="install-dsh-meeting.sh"}
dsh plugin --profile web add \
  https://github.com/maximehu97/dsh-meeting/releases/latest/download/dsh-meeting.tgz
```

如果想在独立 profile 中运行，可从 Releases 下载 `dsh-meeting-kit-<版本>.zip`，解压后执行 `./install.sh && ./start.sh`。
{{< /tab >}}
{{< /tabs >}}

### 局域网端口清单

| 端口 | 用途 | 局域网放行 |
| :--- | :--- | :--- |
| `4500/TCP` | 手机页、节点间 `/peer/*`（`/mcp` 仅绑定 `127.0.0.1`） | 是 |
| `41500/TCP` | 入站 A2A 服务（`@amaster.ai/dsh-a2a`） | 是 |
| `5353/UDP` | mDNS 组播自动发现（不通时可手动填 IP / 邀请码） | 可选 |

> [!CAUTION] 局域网安全提醒
>
> `dsh-meeting` 面向可信局域网演示与团队内网协作，**未包含鉴权与传输加密**。切勿在公共 Wi-Fi 运行或将其端口暴露到公网；跨网络真实组织协作请使用钉钉版 [dsh-meeting-DD](/posts/2026-10-21-dsh-meeting-dd/)。
