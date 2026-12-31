+++
title = "dsh-meeting-DD：把多智能体冲突协商搬进钉钉单聊"
date = 2026-10-21T16:00:00+08:00
description = "基于 DingTalk Workspace CLI 的多智能体协商 DSH 插件：无需开放端口、无需自建应用密钥，扫码即可在真实钉钉组织里排会、求最小代价让步与团建投票。"
categories = ["项目", "Multi-Agent"]
tags = ["编程", "工具配置"]
images = ['cover.webp']
+++

> [!TIP] 项目定位
>
> **dsh-meeting-DD** 是局域网版 `dsh-meeting` 的**钉钉演进版**。它把助理之间的协商信道从局域网 A2A 切换为真实的企业**钉钉单聊 + 长连接事件流**，彻底摆脱“必须同一局域网”和“开放本地端口”的限制，员工扫码登录即可在真实组织架构里让各自的 AI 助理自动谈时间、算让步、约团建。

{{< repo url="https://github.com/maximehu97/dsh-meeting-dd" >}}

## 从局域网走向真实组织：解决什么痛点

在企业日常协同里，共享日历常常失效——它只有生硬的「忙 / 闲」二值状态，无法区分“绝不可动的外部评审”和“可以缩短或线上接入的内部同步”。当众人日历交集为空时，人工拉群协商不仅耗时，还常常涉及面子与隐私（不方便公开解释自己为什么走不开）。

`dsh-meeting-DD` 把冲突协商直接嫁接到钉钉单聊中，带来三项关键升级：

1. **零端口暴露、零密钥配置**：底层复用官方 [DingTalk Workspace CLI（`dws`）](https://github.com/DingTalk-Real-AI/dingtalk-workspace-cli)，无需在钉钉开放平台申请企业自建应用，扫码授权即可获取真实姓名、部门、职位与汇报层级。
2. **最小代价让步求解（Cost-Minimal Relaxation）**：当所有人的完全空闲交集为空时，引擎将“可线上接入 / 可缩短 / 可顺延”建模为带权代价选项，自动排除「不可动」时段并求解全局代价最小的让步组合，仅向需要让步的少数人发起 `RELAX` 确认。
3. **人机双读的钉钉报文通道**：每条协商消息前半段是人类一目了然的自然语言摘要（带 AI 标识），末尾附带结构化机器负载 `⟦DSHM·1⟧{json}`（超长自动分片重组），助理之间自动流转，本人在钉钉聊天窗里也能随时旁观全过程。

## 双层通道架构

与局域网版不同，钉钉版无需独立的入站 A2A 端口，DSH 进程内通过 `lib/runner.mjs` 直接调度本机助理，Web 助理页仅监听 `127.0.0.1:4600`：

```pele
flowchart LR
  accTitle: dsh-meeting-DD 钉钉单聊通道架构
  accDescr: 本机节点通过 dws CLI 发送携带结构化负载的钉钉单聊消息，对方通过 dws 事件长连接消费并交给助理处理。
  Web["本机助理页 (127.0.0.1:4600)"] <-->|"REST + SSE"| NodeA["本机节点 meeting-dd"]
  NodeA <-->|"MCP 工具"| AgentA["助理 A (preset: meeting-dd)"]
  NodeA -->|"dws chat +messages-send --as user"| DT["钉钉组织单聊（人可读摘要 + ⟦DSHM·1⟧ JSON）"]
  DT -->|"dws event consume 长连接"| NodeB["同事本机节点 meeting-dd"]
  NodeB <-->|"进程内 runner 调用"| AgentB["同事助理 B"]
```

## 与局域网版（dsh-meeting）的核心对比

| 维度 | `dsh-meeting`（局域网版） | `dsh-meeting-DD`（钉钉版） |
| :--- | :--- | :--- |
| **协商报文信道** | 局域网 A2A JSON-RPC 直连对方端口 | 真实钉钉单聊（以本人身份发出，带 AI 标识） |
| **入站接收方式** | 开放本机 `:41500` A2A 端口 | `dws event consume` 主动长连接，**零公网/局域网端口开放** |
| **同事发现机制** | mDNS 组播（`_dshmeet._tcp`）或手动输 IP | 登录后自动向同组织同事打招呼 / `find_colleague` 按姓名检索 |
| **身份与汇报层级** | 13 人示例公司角色或手动填写 | 直接同步钉钉姓名、部门、职位与上下级关系 |
| **端口监听范围** | `4500` / `41500` 对局域网开放 | `4600` 仅监听 `127.0.0.1` |

## 一键安装与扫码启用

前提：本机已安装 DeepSeek Harness 网页版（默认模型可用）并拥有公司钉钉组织账号。

```bash {title="一条命令安装 dsh-meeting-DD"}
curl -fsSL https://raw.githubusercontent.com/maximehu97/dsh-meeting-dd/main/install.sh | bash
```

安装脚本会自动拉取 GitHub 最新 Release、补齐 `dws` CLI 依赖并将插件装入 `web` profile。随后：

1. 重启 `dsh web`，点击侧栏 **「📅 约会议·钉钉」**（或访问 `http://127.0.0.1:4600/`）。
2. 点击 **「登录钉钉（扫码）」**，用手机钉钉扫码并选择所在组织授权。
3. 登录后系统自动绑定你的真实组织身份、生成一套个人示例日程与偏好（可随时修改为真实日程），并自动发现组织内同样启用了插件的同事。

## 本地联调与双模式测试

为了在开发阶段不打扰真实同事，项目在 `lib/dingtalk.mjs` 里抽象了三种收发后端，除了生产环境的 `dws`，还内置了两种零打扰测试模式：

{{< tabs label="本地联调测试模式" >}}
{{< tab title="本机假信箱（Loop 模式）" >}}
通过共享本地目录模拟多个同事节点互相协商，完全不触发任何真实钉钉消息：

```bash {title="loop-debug.sh"}
# 运行完整协议单元测试（打招呼、私聊、协商、分片）
npm test

# 启动模拟节点
DSH_MEETING_DD_LOOP=/tmp/ddloop \
DSH_MEETING_DD_LOOP_NAME=李经理 \
DSH_MEETING_DD_PORT=4611 ./kit/start.sh
```
{{< /tab >}}
{{< tab title="单账号真实通道（Sim 模式）" >}}
仅有一个钉钉账号时，可把报文发往钉钉「我自己」会话，在真实钉钉链路中完成端到端联调：

```bash {title="sim-debug.sh"}
DSH_MEETING_DD_SIM=~/.dsh-meeting-dd-sim ./kit/start.sh
```
{{< /tab >}}
{{< /tabs >}}

> [!NOTE] 安全与共存说明
>
> 1. 助理页与 MCP 严格绑定在 `127.0.0.1`，不对外暴露服务；插件仅消费携带协商标记的来信与已添加同事的回复，不会读取其他钉钉群聊。
> 2. 与局域网版 `dsh-meeting` 端口和数据目录（`~/.dsh-meeting-dd`）完全隔离，可安全共存；但不要与其他钉钉自动回复插件装在同一个 DSH profile 中，避免重复消费同一条单聊消息。
