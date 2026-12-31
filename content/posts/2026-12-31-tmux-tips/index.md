+++
title = "tmux 常用技巧与配置记录"
date = 2026-12-31T20:00:00+08:00
description = "整理我平时连远程服务器跑实验、写代码时最常用的 tmux 习惯、快捷键、自用 ~/.tmux.conf 和几个顺手插件。"
categories = ["终端", "Linux"]
tags = ["Linux", "工具配置"]
images = ['cover.webp']
+++

> [!NOTE] 写在前面
>
> 平时连远程 Linux 服务器跑实验、盯训练日志，几乎每天都离不开 **tmux**。之前换新机器总要到处翻配置、临时查几个生僻命令，干脆把我自己真正在用的一套习惯、快捷键和 `~/.tmux.conf` 整理下来，方便以后直接抄，也留作备忘。

{{< repo url="https://github.com/tmux/tmux" >}}

## 先理清三层概念

刚接触 tmux 那阵，我也被一堆快捷键绕得头大。后来发现，只要脑子里先立住它的 **Client–Server** 结构和三层嵌套，很多按键其实都顺理成章：

- **Session（会话）**：最外层的工作区，比如我常按任务起名叫 `train`、`dev`、`eval`。它挂在后台的 `tmux server` 里，SSH 断线、电脑合盖或者换一台设备连上去，里面的训练脚本都还在照常跑。
- **Window（窗口）**：Session 里的标签页，底部状态栏会按数字排开。
- **Pane（窗格）**：把一个 Window 切分成几块小终端。我最常见的布局就是左边跑脚本、右边盯 `nvidia-smi` 或 `htop`。

```pele
flowchart LR
  accTitle: tmux 客户端与三层模型架构
  accDescr: 终端客户端附着到后台 tmux 服务，服务管理多个会话，会话包含窗口，窗口可切分为多个窗格。
  Client["终端客户端 (SSH / 本机)"] -->|"attach / detach"| Server["tmux Server (后台常驻)"]
  Server --> S1["Session A (train)"]
  Server --> S2["Session B (dev)"]
  S1 --> W1["Window 1 (主任务)"]
  S1 --> W2["Window 2 (日志监控)"]
  W1 --> P1["Pane 1 (训练脚本)"]
  W1 --> P2["Pane 2 (nvidia-smi)"]
```

## 安装与日常会话命令

装环境本身没什么门槛，按机器系统一行就行：

{{< tabs label="不同系统安装 tmux" >}}
{{< tab title="Ubuntu / Debian" >}}
```bash
sudo apt update && sudo apt install -y tmux
tmux -V
```
{{< /tab >}}
{{< tab title="macOS (Homebrew)" >}}
```bash
brew install tmux
tmux -V
```
{{< /tab >}}
{{< tab title="CentOS / Rocky / Arch" >}}
```bash
# RHEL / Rocky / CentOS
sudo dnf install -y tmux

# Arch Linux
sudo pacman -S tmux
```
{{< /tab >}}
{{< /tabs >}}

在 tmux 外部管理会话，我平时真正高频敲的也就下面这五条：

```bash {title="tmux-session-basics.sh"}
# 新建并命名一个会话（一定要命名，不然全叫 0、1、2 过两天自己都认不出）
tmux new -s work

# 查看当前后台挂着哪些会话
tmux ls

# 重新接回指定会话
tmux a -t work

# 有就接回，没有就顺手新建——这是我用得最多的一条
tmux new -As work

# 任务彻底结束，关掉整个会话
tmux kill-session -t work
```

## 我真正记得住的快捷键

tmux 内部命令默认都得先按一遍**前缀键（Prefix）** {{< kbd "Ctrl+B" >}}，松手再按功能键。完整键表很长，不过用久了会发现，日常 90% 的操作其实都落在这十几个键里。

### 会话（Session）

| 快捷键（先按 Prefix） | 用途 |
| :--- | :--- |
| {{< kbd "d" >}} | **Detach**：暂时离开当前会话，进程留在后台继续跑 |
| {{< kbd "s" >}} | 列出所有会话，方向键预览画面直接切 |
| {{< kbd "$" >}} | 重命名当前会话 |
| {{< kbd "(" >}} / {{< kbd ")" >}} | 切到上一个 / 下一个会话 |

### 窗口（Window）

| 快捷键（先按 Prefix） | 用途 |
| :--- | :--- |
| {{< kbd "c" >}} | 新建窗口 |
| {{< kbd "," >}} | 重命名当前窗口 |
| {{< kbd "n" >}} / {{< kbd "p" >}} | 切到下一个（next）/ 上一个（previous）窗口 |
| {{< kbd "0" >}} – {{< kbd "9" >}} | 按编号直达对应窗口 |
| {{< kbd "w" >}} | 树状展开全部会话和窗口，带实时缩略预览 |
| {{< kbd "&" >}} | 关闭当前窗口（会先确认一次） |

### 窗格（Pane）

| 快捷键（先按 Prefix） | 用途 |
| :--- | :--- |
| {{< kbd "%" >}} | 左右分屏（垂直切分） |
| {{< kbd "\"" >}} | 上下分屏（水平切分） |
| 方向键 | 在相邻窗格之间切焦点 |
| {{< kbd "z" >}} | **Zoom**：把当前窗格临时拉满全屏，再按一次还原（看长报错时极好用） |
| {{< kbd "q" >}} | 弹出窗格编号，按数字直接跳过去 |
| {{< kbd "Space" >}} | 轮换几种内置布局（平铺、主从、等宽等高） |
| {{< kbd "{" >}} / {{< kbd "}" >}} | 与前一个 / 后一个窗格对调位置 |
| {{< kbd "!" >}} | 把当前窗格单独拆成一个新窗口 |
| {{< kbd "x" >}} | 关闭当前窗格（顺手的话直接 `exit` 或 {{< kbd "Ctrl+D" >}} 也一样） |

## 几个用顺手就回不去的习惯

### SSH 一步直连并恢复现场

我习惯把 SSH 和 `tmux new -As` 绑成一条命令，直接写进 Shell alias：

```bash {title="ssh-tmux-alias.sh"}
# 连上服务器自动进入 main 会话，不在就顺手建一个
ssh gpu-server -t "tmux new -As main"
```

这样即便网络抖一下断了，重新敲一遍命令，刚才敲到一半的命令行和日志全都在原地等着，几乎感觉不到中断。

### 复制模式翻日志、搜报错

默认状态下滚轮翻看长输出经常不太听话，我一般直接按 {{< kbd "Ctrl+B" >}} 再按 {{< kbd "[" >}} 进 **Copy Mode**（右上角会冒出黄色的行号提示）：

1. 配合下面配好的 vi 键位，用 `j` / `k` / `Ctrl+U` / `Ctrl+D` 或者 {{< kbd "PageUp" >}} / {{< kbd "PageDown" >}} 翻历史输出。
2. 直接按 `?` 往上搜关键词（比如 `?Traceback`、`?OOM`），用 `n` / `N` 跳着找，比肉眼滚屏快得多。
3. 找到想抄的片段，按 `v` 开始选，按 `y` 或 {{< kbd "Enter" >}} 复制并退出；看完直接按 `q` 退出复制模式。
4. 贴回终端用 {{< kbd "Ctrl+B" >}} 再按 {{< kbd "]" >}}。

> [!NOTE] 跨 SSH 同步到本机剪贴板（OSC 52）
>
> 现在用的 Ghostty、iTerm2、WezTerm、Alacritty、Windows Terminal 基本都原生支持 **OSC 52**。只要在 `~/.tmux.conf` 里加上 `set -g set-clipboard on`，在远端服务器里选完按 `y`，文字就直接进本机剪贴板了，省去了折腾 X11 转发的麻烦。

### 多窗格同步敲命令（Synchronize Panes）

偶尔要在好几台节点或容器里跑同一套检查命令，我会在一个窗口里切出对应数量的窗格，按 {{< kbd "Ctrl+B" >}} 输入 {{< kbd ":" >}} 进命令栏：

```text
:setw synchronize-panes on
```

开完之后敲的任何命令都会同步发给当前窗口里所有窗格。唯一要注意的是**用完一定要马上关掉**，免得后面一顺手把不该同步的操作广播出去：

```text
:setw synchronize-panes off
```

### 把别的窗口里的窗格“抓”过来对比

{{< kbd "Ctrl+B" >}} + {{< kbd "!" >}} 是把窗格拆出去，反过来也可以把另一个窗口里的窗格合并到当前画面并排看日志：

```text
# 把 2 号窗口的第 1 个窗格上下合并进来
:join-pane -s :2.1

# 想要左右并排对比，加一个 -h
:join-pane -h -s :2.1
```

### 嵌套 tmux（本机套远端）怎么切前缀键

有时候我本机已经开着 tmux，里面又 SSH 连上了服务器并 attach 了远端的 tmux。这时候直接按 {{< kbd "Ctrl+B" >}} 会被外层截住。常见有两种处理方式：

1. **连按两下前缀键**：按两次 {{< kbd "Ctrl+B" >}}，外层就会把前缀透传给内层（比如脱离内层会话就是 `Ctrl+B` `Ctrl+B` `d`）。
2. **内外错开前缀键**：本机改成 `Ctrl+A`，服务器保留默认的 `Ctrl+B`，各自相安无事。

### 固定布局写成小脚本

像有些项目每次进去都是“左边写代码、右上盯资源、右下看日志”，懒得天天手切的话，丢一个十来行的脚本在项目里最省心：

```bash {title="dev-layout.sh"}
#!/usr/bin/env bash
SESSION="dev"

if ! tmux has-session -t "$SESSION" 2>/dev/null; then
  tmux new-session -d -s "$SESSION" -n editor -c "$PWD"
  tmux split-window -h -t "$SESSION:editor" -c "$PWD"
  tmux split-window -v -t "$SESSION:editor.2" -c "$PWD"
  tmux send-keys -t "$SESSION:editor.2" "htop" C-m
  tmux select-pane -t "$SESSION:editor.1"
fi

tmux attach -t "$SESSION"
```

## 我自用的 `~/.tmux.conf`

tmux 默认配置说实话有点硌手：不能点鼠标、`%` 和 `"` 分屏不好记、新开窗格默认不继承当前目录、Vim 按 Esc 还有一小段延迟。下面是我攒了挺久的一份零依赖配置，拿到新机器基本直接粘进去就能顺手用：

```tmux {title="~/.tmux.conf"}
# ---------- 基础体验 ----------
# 开启鼠标支持（点击切窗格、拖边界调大小、滚轮翻页）
set -g mouse on

# 把回滚历史拉大（默认 2000 行看训练日志很快就被冲掉）
set -g history-limit 50000

# 去掉 Esc 延迟，消除 Vim / Neovim 切模式卡顿
set -sg escape-time 0

# 256 色与真彩色支持
set -g default-terminal "tmux-256color"
set -ag terminal-overrides ",xterm-256color:RGB"

# 开启 OSC 52 剪贴板同步
set -g set-clipboard on

# ---------- 编号顺手一点 ----------
# 窗口和窗格从 1 开始编号（键盘上 1 比 0 好按太多）
set -g base-index 1
setw -g pane-base-index 1
# 关掉中间的窗口后自动重排
set -g renumber-windows on

# ---------- 分屏与导航 ----------
# 用 | 和 - 替代 % 和 "，并且新窗口/窗格继承当前目录
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
bind c new-window -c "#{pane_current_path}"

# Vim 风格切窗格
bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R

# Prefix + H/J/K/L 连续微调窗格尺寸
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5

# 复制模式用 vi 键位
setw -g mode-keys vi
bind -T copy-mode-vi v send-keys -X begin-selection
bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel

# Prefix + r 一键重载配置
bind r source-file ~/.tmux.conf \; display-message "tmux.conf reloaded!"

# ---------- 简洁状态栏 ----------
set -g status-position bottom
set -g status-interval 5
set -g status-left-length 30
set -g status-right "#H | %m-%d %H:%M"
```

写完不用关掉现有会话，直接重载一次就生效：

```bash
tmux source-file ~/.tmux.conf
```

## 插件管理（TPM）与重启恢复

如果开发机偶尔需要重启、又不想每次重新一个个建会话和切目录，我会再配一个 **TPM（Tmux Plugin Manager）**：

```bash {title="install-tpm.sh"}
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

然后在 `~/.tmux.conf` 末尾加上这几行：

```tmux {title="~/.tmux.conf（末尾追加）"}
# 插件列表
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'tmux-plugins/tmux-yank'

# 定期自动存档，重新启动 tmux 时恢复上次布局
set -g @continuum-restore 'on'

# 这一行必须放最后
run '~/.tmux/plugins/tpm/tpm'
```

重载之后在 tmux 里按 {{< kbd "Ctrl+B" >}} 再按大写 {{< kbd "I" >}}（`Shift+i`），TPM 会把这几个插件自动拉下来装好。

| 插件 | 我主要用它干嘛 |
| :--- | :--- |
| `tmux-sensible` | 补齐一组大家公认比较合理的默认项 |
| `tmux-resurrect` | 手动保存（`Prefix` + `Ctrl+S`）和恢复（`Prefix` + `Ctrl+R`）会话、窗口布局与工作目录 |
| `tmux-continuum` | 配合上面那个每 15 分钟自动后台存档，重启后自动还原 |
| `tmux-yank` | 自动兼容 Linux（`xclip`/`xsel`/`wl-copy`）和 macOS（`pbcopy`）的系统剪贴板 |

> [!WARNING] 一点边界提醒
>
> `tmux-resurrect` 恢复的是**会话布局、窗格结构和目录**，并不能给正在跑的训练或编译进程做内存快照。长任务该打的 Checkpoint 还是不能省。

## 参考

- [tmux 官方 GitHub 仓库与 Wiki 文档](https://github.com/tmux/tmux/wiki)

- [TPM — Tmux Plugin Manager](https://github.com/tmux-plugins/tpm)

- [tmux-resurrect — Persist tmux environment across system restarts](https://github.com/tmux-plugins/tmux-resurrect)
