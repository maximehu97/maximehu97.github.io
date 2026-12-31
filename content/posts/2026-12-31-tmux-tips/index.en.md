+++
title = "My tmux Setup and Everyday Habits"
date = 2026-12-31T20:00:00+08:00
description = "Personal notes on the tmux shortcuts, SSH workflow habits, zero-dependency ~/.tmux.conf, and TPM plugins I rely on every day on remote servers."
categories = ["Terminal", "Linux"]
tags = ["Linux", "Tooling"]
images = ['cover.webp']
+++

> [!NOTE] Context
>
> Working over SSH on remote Linux boxes every day, **tmux** is one of the few tools I genuinely cannot live without. Whenever I spin up a new machine I end up hunting down the same handful of settings and shortcuts, so I finally wrote down my everyday habits and `~/.tmux.conf` in one place.

{{< repo url="https://github.com/tmux/tmux" >}}

## The Three-Layer Mental Model

When I first picked up tmux, the keybindings felt cryptic until the **Client–Server** hierarchy clicked:

- **Session**: An isolated workspace—I usually name mine `train`, `dev`, or `eval`. Everything runs under the background `tmux server`, so training runs keep going even when SSH drops or I close my laptop.
- **Window**: A tab inside a session, numbered along the status bar.
- **Pane**: A split inside a window. My default setup is code or training logs on the left, `nvidia-smi` or `htop` on the right.

```pele
flowchart LR
  accTitle: tmux Client-Server Hierarchy
  accDescr: Terminal clients attach to a background tmux server managing sessions, windows, and tiled panes.
  Client["Terminal Client (SSH / Local)"] -->|"attach / detach"| Server["tmux Server (Background)"]
  Server --> S1["Session A (train)"]
  Server --> S2["Session B (dev)"]
  S1 --> W1["Window 1 (Main)"]
  S1 --> W2["Window 2 (Logs)"]
  W1 --> P1["Pane 1 (Training Script)"]
  W1 --> P2["Pane 2 (nvidia-smi)"]
```

## Installation & Everyday Session Commands

{{< tabs label="Install tmux" >}}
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
{{< tab title="RHEL / Arch" >}}
```bash
# RHEL / Rocky / CentOS
sudo dnf install -y tmux

# Arch Linux
sudo pacman -S tmux
```
{{< /tab >}}
{{< /tabs >}}

Outside tmux, these five commands cover almost everything I type:

```bash {title="tmux-session-basics.sh"}
# Always name sessions—numbered ones (0, 1, 2) become unrecognizable within a day
tmux new -s work

# List running sessions
tmux ls

# Reattach to an existing session
tmux a -t work

# Attach if it exists, otherwise create it—my daily go-to
tmux new -As work

# Kill a finished session
tmux kill-session -t work
```

## The Shortcuts I Actually Remember

Inside tmux, commands start with the **Prefix** key—{{< kbd "Ctrl+B" >}} by default—followed by a single key. In practice, these cover ~90% of my day:

| Scope | Key (after Prefix) | What I use it for |
| :--- | :--- | :--- |
| **Session** | {{< kbd "d" >}} | Detach cleanly while jobs stay alive in the background |
| **Session** | {{< kbd "s" >}} / {{< kbd "$" >}} | Interactive session picker / rename session |
| **Window** | {{< kbd "c" >}} / {{< kbd "," >}} | New window / rename current window |
| **Window** | {{< kbd "n" >}} / {{< kbd "p" >}} / {{< kbd "0" >}}–{{< kbd "9" >}} | Jump to next, previous, or numbered window |
| **Window** | {{< kbd "w" >}} | Tree view of all sessions and windows with live preview |
| **Pane** | {{< kbd "%" >}} / {{< kbd "\"" >}} | Split left/right or top/bottom |
| **Pane** | {{< kbd "z" >}} | Toggle full-screen **zoom** on the active pane (lifesaver for stack traces) |
| **Pane** | {{< kbd "q" >}} / {{< kbd "Space" >}} | Flash pane numbers to jump / cycle layouts |
| **Pane** | {{< kbd "!" >}} / {{< kbd "x" >}} | Break pane into its own window / close active pane |

## Habits That Actually Save Time

### One-Command SSH + Auto-Attach

I alias SSH with `tmux new -As` so reconnecting after a flaky network drop puts me right back where I left off:

```bash
ssh gpu-server -t "tmux new -As main"
```

### Searching Logs in Copy Mode

Pressing {{< kbd "Ctrl+B" >}} then {{< kbd "[" >}} enters **Copy Mode**:

- With vi keys enabled below, I scroll using `j` / `k` / `Ctrl+U` / `Ctrl+D`.
- Pressing `?` searches backward (e.g., `?Traceback` or `?OOM`), and `n` / `N` hops between matches.
- `v` starts a selection, `y` or {{< kbd "Enter" >}} yanks and exits, and {{< kbd "Ctrl+B" >}} {{< kbd "]" >}} pastes.
- With `set -g set-clipboard on`, modern terminals (Ghostty, iTerm2, WezTerm, Alacritty, Windows Terminal) sync yanked text straight into my local clipboard via **OSC 52** over SSH without X11 forwarding.

### Broadcasting Commands Across Panes

When I need to run the same inspection command across multiple nodes or containers, I split them into panes in one window and run from tmux's prompt ({{< kbd "Ctrl+B" >}} {{< kbd ":" >}}):

```text
:setw synchronize-panes on
# Always turn it off immediately afterwards:
:setw synchronize-panes off
```

### Pulling a Pane Back for Side-by-Side Comparison

Just as {{< kbd "Ctrl+B" >}} {{< kbd "!" >}} pops a pane into its own window, `join-pane` pulls one back into the current view:

```text
:join-pane -h -s :2.1
```

### Handling Nested tmux

Sometimes I am already inside a local tmux session and SSH into a remote server running another tmux. Hitting {{< kbd "Ctrl+B" >}} twice sends the prefix through to the inner session—or I map my local prefix to `Ctrl+A` while leaving remote servers on the default `Ctrl+B`.

### Scripting Fixed Layouts

For workspaces I open repeatedly, a tiny shell script beats splitting panes by hand:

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

## My `~/.tmux.conf`

The defaults feel a bit stiff—no mouse support, awkward split keys, new panes ignoring the working directory, and Escape lag in Vim. Here is the zero-dependency config I copy onto every new box:

```tmux {title="~/.tmux.conf"}
# Core UX
set -g mouse on
set -g history-limit 50000
set -sg escape-time 0
set -g default-terminal "tmux-256color"
set -ag terminal-overrides ",xterm-256color:RGB"
set -g set-clipboard on

# 1-based indexing & auto renumbering
set -g base-index 1
setw -g pane-base-index 1
set -g renumber-windows on

# Intuitive splits & new windows keeping the current directory
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
bind c new-window -c "#{pane_current_path}"

# Vim-style pane navigation & resizing
bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5

# Vi copy mode
setw -g mode-keys vi
bind -T copy-mode-vi v send-keys -X begin-selection
bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel

# Quick reload (Prefix + r)
bind r source-file ~/.tmux.conf \; display-message "tmux.conf reloaded!"

# Minimal status bar
set -g status-position bottom
set -g status-interval 5
set -g status-left-length 30
set -g status-right "#H | %m-%d %H:%M"
```

Reload live without killing running sessions:

```bash
tmux source-file ~/.tmux.conf
```

## TPM Plugins & Reboot Persistence

On dev machines that occasionally reboot, I add **TPM (Tmux Plugin Manager)** so my pane layouts and directories come back automatically:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Append to `~/.tmux.conf`, reload, and press {{< kbd "Ctrl+B" >}} + {{< kbd "I" >}} (`Shift+i`):

```tmux {title="~/.tmux.conf (append)"}
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-sensible'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @plugin 'tmux-plugins/tmux-yank'

set -g @continuum-restore 'on'

run '~/.tmux/plugins/tpm/tpm'
```

> [!WARNING] What Persistence Does Not Cover
>
> `tmux-resurrect` and `tmux-continuum` restore sessions, pane layouts, and directories—not the in-memory state of interrupted GPU jobs. Long runs still need proper checkpoints.

## References

- [tmux Official Repository & Wiki](https://github.com/tmux/tmux/wiki)

- [TPM — Tmux Plugin Manager](https://github.com/tmux-plugins/tpm)

- [tmux-resurrect — Persist tmux environment across system restarts](https://github.com/tmux-plugins/tmux-resurrect)
