+++
title = "dsh-meeting: LAN Multi-Agent Conflict Negotiation Plugin via A2A"
date = 2026-10-20T18:00:00+08:00
description = "A decentralized DeepSeek Harness plugin where each person runs a personal AI assistant that negotiates schedules, weekend outings, and group tea orders over LAN A2A."
categories = ["Projects", "Multi-Agent"]
tags = ["Multi-Agent", "Tooling"]
images = ['cover.webp']
+++

> [!TIP] Overview
>
> **dsh-meeting** is a decentralized multi-agent negotiation plugin for **DeepSeek Harness (DSH)**. Instead of relying on a central scheduling server, every participant runs a local assistant that discovers peers via **mDNS** and negotiates meetings, outings, and group orders through **A2A**—keeping private reasons local while leaving sensitive trade-offs to human approval.

{{< repo url="https://github.com/maximehu97/dsh-meeting" >}}

## Core Design Principles

| Principle | Implementation |
| :--- | :--- |
| **One Assistant per Person** | Each assistant reads only its owner's local schedule, preferences, and raw notes in `~/.dsh-meeting/state.json` |
| **Peer-to-Peer A2A** | Structured JSON-RPC packets (`SYN`, `SYN-ACK`, `RELAX`, `PROPOSE`, `ACK`, `CONFIRM`) flow directly between nodes |
| **Privacy by Default** | External peers only see `free / tight / needs-owner-approval`, never the underlying private reason |
| **Human-in-the-Loop Gate** | `ask_owner` pops a mobile approval card; `grant_exemption` only activates within 30 minutes of explicit owner approval |

## Negotiation Protocol

```pele
sequenceDiagram
  accTitle: dsh-meeting A2A Negotiation Flow
  accDescr: Peer assistants negotiate slots via SYN, SYN-ACK, RELAX, PROPOSE, ACK, and CONFIRM.
  participant A as Initiator Assistant
  participant B as Peer Assistant
  participant Owner as Peer Owner (Mobile UI)
  A->>B: SYN (request availability)
  B-->>A: SYN-ACK (sanitized availability levels)
  A->>B: RELAX (request exception for tight slot)
  B->>Owner: ask_owner approval card
  Owner-->>B: Decline lunch override
  B-->>A: Decline relaxation
  A->>B: PROPOSE (next intersection slot)
  B-->>A: ACK
  A->>B: CONFIRM (book room & sync calendars)
```

## Architecture & Installation

The bundle patch adds three components to a DSH profile: the local node (`:4500`, REST + SSE + local MCP), the `meeting` assistant preset (scoped strictly to local MCP tools), and inbound A2A (`@amaster.ai/dsh-a2a` on `:41500`).

```bash {title="install.sh"}
dsh plugin --profile web add \
  https://github.com/maximehu97/dsh-meeting/releases/latest/download/dsh-meeting.tgz
```

> [!CAUTION] Network Boundary
>
> `dsh-meeting` has no authentication or transport encryption and is intended strictly for trusted LANs. For cross-network organizational use without open ports, see the DingTalk edition: [dsh-meeting-DD](/en/posts/2026-10-21-dsh-meeting-dd/).
