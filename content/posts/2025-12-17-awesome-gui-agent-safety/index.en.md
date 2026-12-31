+++
title = "Awesome-GUI-Agent-Safety: Curating Benchmarks, Attacks & Defenses for GUI Agents"
date = 2025-12-17T19:00:00+08:00
description = "A structured literature index organizing GUI Agent safety research across Web, Mobile, and Desktop environments—covering threat models, dynamic benchmarks, formal verification, and guardrails."
categories = ["Research", "GUI Agent"]
tags = ["GUI Agent", "Research"]
images = ['cover.webp']
+++

> [!NOTE] Motivation
>
> As vision-language **GUI Agents** take over real web browsers, mobile devices, and desktop operating systems, prompt injections, deceptive visual overlays, and over-privileged tool calls can cause immediate privacy leakage or system damage. **Awesome-GUI-Agent-Safety** provides a continuously curated index of papers organized by environment, keyword, and author.

{{< repo url="https://github.com/maximehu97/Awesome-GUI-Agent-Safety" >}}

## Research Taxonomy

```pele
flowchart TB
  accTitle: GUI Agent Safety Taxonomy
  accDescr: Four execution environments and five research tracks indexed in Awesome-GUI-Agent-Safety.
  Root["Awesome GUI Agent Safety"]
  Root --> Env["By Environment"]
  Root --> Track["By Research Track"]
  Env --> E1["Web"]
  Env --> E2["Mobile"]
  Env --> E3["Desktop"]
  Env --> E4["Misc"]
  Track --> T1["Attacks & Environmental Injection"]
  Track --> T2["Dynamic Sandboxes & Benchmarks"]
  Track --> T3["Guardrail Models & Runtime Judges"]
  Track --> T4["Privilege Control & Formal Verification"]
  Track --> T5["Human-in-the-Loop Oversight"]
```

## Highlighted Works

| Paper | Env | Venue / Date | Key Contribution |
| :--- | :--- | :--- | :--- |
| **OS-Sentinel** | Mobile | arXiv (2025.12) | Introduces `MobileRisk-Live` sandbox and hybrid formal + VLM contextual validation |
| **GhostEI-Bench** | Mobile | arXiv (2025.11) | Evaluates mobile agents against dynamic visual environmental injections on Android emulators |
| **OS-HARM** | Desktop | NeurIPS '25 Spotlight | 150-task OSWorld safety benchmark covering misuse, prompt injection, and model misbehavior |
| **VeriSafe Agent (VSA)** | Mobile | ACM MobiCom '25 | Autoformalizes user instructions into deterministic runtime action verification rules |
| **Progent** | Misc | arXiv (2025.08) | Programmable privilege control DSL restricting over-privileged tool access at runtime |
| **Magentic-UI** | Web | MSR Report (2025.07) | Open-source human-in-the-loop web agent interface with co-planning and action guards |
| **WebGuard** | Web | arXiv (2025.07) | 4,939-action three-tier (`SAFE` / `LOW` / `HIGH`) dataset for training generalizable web guardrails |

## Repository Structure

- `paper_by_env/` — Split views for Web, Mobile, Desktop, and Misc environments.
- `paper_by_key/` — Aggregated reading lists by topic (`benchmark`, `safety`, `grounding`, `multi-agent`, etc.).
- `update_template_or_data/` — Keyword wordcloud statistics and structured update scripts for community PRs.
