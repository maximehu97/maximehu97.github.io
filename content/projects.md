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

- 每位成员拥有独立的个人助理 Agent，基于 A2A 协议自动协商空闲时间、解决日程冲突。
- 支持排会、周末团建策划、投票点单等群聊场景，原生支持 `@` 提及与多轮协商。

### Awesome GUI Agent Safety

围绕 GUI Agent 安全性的文献、评测基准与开源资源整理。

> [!TIP]
> 后续新增项目时，只需在 `content/projects.md` 中添加一行 `{{</* repo url="https://github.com/maximehu97/<repo>" */>}}`，构建时会自动拉取仓库描述、语言、星标与更新时间。
