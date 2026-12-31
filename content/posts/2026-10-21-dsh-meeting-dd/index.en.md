+++
title = "dsh-meeting-DD: Multi-Agent Negotiation Over DingTalk Direct Messages"
date = 2026-10-21T16:00:00+08:00
description = "Bringing decentralized multi-agent scheduling, cost-minimal conflict relaxation, and group polls into real DingTalk organizations via DingTalk Workspace CLI with zero open ports."
categories = ["Projects", "Multi-Agent"]
tags = ["Multi-Agent", "Tooling"]
images = ['cover.webp']
+++

> [!TIP] Overview
>
> **dsh-meeting-DD** brings the decentralized multi-agent negotiation protocol of `dsh-meeting` into real enterprise **DingTalk** organizations via the official **DingTalk Workspace CLI (`dws`)**—requiring no open ports, no DingTalk Open Platform keys, and no shared LAN.

{{< repo url="https://github.com/maximehu97/dsh-meeting-dd" >}}

## Dual-Readable DingTalk Transport

Instead of exposing a LAN A2A port, each assistant sends direct DingTalk messages containing a human-readable summary plus a structured machine payload (`⟦DSHM·1⟧{json}`, auto-chunked when long) and receives replies via a persistent `dws event consume` stream:

```pele
flowchart LR
  accTitle: dsh-meeting-DD Architecture
  accDescr: Local assistant nodes exchange negotiation payloads over DingTalk direct messages using dws CLI.
  UI["Assistant UI (127.0.0.1:4600)"] <--> NodeA["Local Node meeting-dd"]
  NodeA <--> AgentA["Assistant A"]
  NodeA -->|"dws chat +messages-send"| DT["DingTalk O2O Chat (Human Summary + ⟦DSHM·1⟧ JSON)"]
  DT -->|"dws event consume"| NodeB["Peer Node meeting-dd"]
  NodeB <--> AgentB["Peer Assistant B"]
```

## LAN Edition vs. DingTalk Edition

| Aspect | `dsh-meeting` (LAN) | `dsh-meeting-DD` (DingTalk) |
| :--- | :--- | :--- |
| **Transport** | Direct LAN A2A JSON-RPC | DingTalk 1:1 messages (`--as user`, AI-tagged) |
| **Inbound Ports** | `4500` / `41500` exposed to LAN | **Zero exposed ports** (`4600` bound to `127.0.0.1`) |
| **Discovery** | mDNS (`_dshmeet._tcp`) or IP | Auto-greeting inside DingTalk org / name lookup |
| **Conflict Solver** | Intersection + manual relax | Cost-minimal relaxation across flexible commitments |

## Quick Start

```bash {title="install-dd.sh"}
curl -fsSL https://raw.githubusercontent.com/maximehu97/dsh-meeting-dd/main/install.sh | bash
```

Restart `dsh web`, open `http://127.0.0.1:4600/`, and scan the QR code with DingTalk to automatically sync your org identity and discover colleagues running the plugin.
