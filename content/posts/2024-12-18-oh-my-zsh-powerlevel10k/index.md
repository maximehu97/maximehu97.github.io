+++
title = "Oh My ZSH 和 Powerlevel10k"
date = 2024-12-18T12:00:00+08:00
categories = ["终端", "ZSH"]
tags = ["Linux", "工具配置"]
images = ['cover.webp']
+++

> [!NOTE] 导读
>
> 相比 Linux 默认的 Bash，**Zsh + Oh My Zsh + Powerlevel10k** 能带来更清晰的 Git 状态提示、实时命令补全与语法高亮。本文记录从零配置到常用插件启用的完整步骤。

## 安装流程总览

```pele
flowchart LR
  accTitle: Zsh 环境配置流程
  accDescr: 依次安装 Zsh、Oh My Zsh、Powerlevel10k 主题及三大效率插件。
  Zsh["1. 安装并切换 Zsh"] --> OMZ["2. 安装 Oh My Zsh"] --> P10K["3. 配置 Powerlevel10k"] --> Plug["4. 安装补全与高亮插件"]
```

## 1. 安装 Zsh 并切换默认 Shell

```bash
sudo apt install zsh wget git
whereis zsh
# 将当前用户的默认 Shell 切换为 Zsh
chsh -s /usr/bin/zsh "$USER"
```

重新打开终端后会进入 Zsh 首次设置向导，选择选项 `2` 生成默认配置即可。

## 2. 安装 Oh My Zsh 与 Powerlevel10k

使用官方一键脚本安装 Oh My Zsh，再克隆 Powerlevel10k 主题：

```bash {title="install-omz-p10k.sh"}
sh -c "$(wget -O- https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
```

编辑 `~/.zshrc`，修改主题配置项：

```bash {title="~/.zshrc"}
ZSH_THEME="powerlevel10k/powerlevel10k"
```

在 `nano` 中依次按 {{< kbd "Ctrl+O" >}}、{{< kbd "Enter" >}} 和 {{< kbd "Ctrl+X" >}} 保存退出，重启终端即可进入向导；后续随时可重新调整样式：

```bash
p10k configure
```

## 3. 必装效率插件

| 插件名称 | 核心作用 |
| :--- | :--- |
| `zsh-completions` | 补充更多 CLI 工具的自动补全定义 |
| `zsh-autosuggestions` | 根据历史记录灰色提示下一段命令，按右方向键采纳 |
| `zsh-syntax-highlighting` | 实时高亮合法命令与错误拼写 |

```bash {title="install-plugins.sh"}
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

git clone https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"
git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
```

在 `~/.zshrc` 中启用插件（并将 `zsh-completions` 加入 `fpath`）：

```bash {title="~/.zshrc"}
fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src
plugins=(git zsh-completions zsh-autosuggestions zsh-syntax-highlighting)
```

## 卸载 Oh My Zsh 或切回 Bash

卸载 Oh My Zsh（不会删除 Zsh 本身）：

```bash
uninstall_oh_my_zsh
```

查看系统已安装的 Shell 并切换回 Bash：

```bash
cat /etc/shells
chsh -s /bin/bash
```

