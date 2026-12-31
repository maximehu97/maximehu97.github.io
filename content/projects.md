+++
title = '项目'
description = '开源项目、智能体工具与研究资源整理。'
toc = true
+++

这里集中展示我在 GitHub（[@maximehu97](https://github.com/maximehu97)）上维护的技术项目与开源工具。

## 开源项目

{{< repo-grid >}}
{{< repo url="https://github.com/maximehu97/dsh-meeting" >}}
{{< repo url="https://github.com/maximehu97/dsh-meeting-dd" >}}
{{< repo url="https://github.com/maximehu97/Awesome-GUI-Agent-Safety" description="GUI Agent 安全、评测基准与防御方法相关论文与开源资源整理。" >}}
{{< /repo-grid >}}

## 项目简介

### DSH Meeting（多智能体冲突协商插件）

面向 DeepSeek Harness（DSH）生态的多智能体协作插件，支持局域网与钉钉两种部署形态：

- **局域网版**（`dsh-meeting`）：每位成员拥有独立的个人助理 Agent，基于 A2A 协议与 mDNS 自动协商空闲时间、约团建与投票点奶茶，详见 [dsh-meeting 项目博客](/posts/2026-10-20-dsh-meeting/)。
- **钉钉版**（`dsh-meeting-dd`）：通过 DingTalk Workspace CLI（`dws`）把多智能体冲突协商与最小代价让步搬进钉钉单聊，零端口暴露、扫码即用，详见 [dsh-meeting-DD 项目博客](/posts/2026-10-21-dsh-meeting-dd/)。

### Awesome GUI Agent Safety

围绕 Web / Mobile / Desktop 环境下的 GUI Agent 安全性文献、动态评测基准、形式化验证与护栏防御的开源索引库，详见 [Awesome-GUI-Agent-Safety 介绍博客](/posts/2025-12-17-awesome-gui-agent-safety/)。

> [!TIP]
> 后续新增项目时，只需在 `content/projects.md` 中添加一行 `{{</* repo url="https://github.com/maximehu97/<repo>" */>}}`，构建时会自动拉取仓库描述、语言、星标与更新时间。
