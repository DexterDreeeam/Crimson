# Crimson

Crimson is a **2D pixel-art game built on Godot 4** with heavy AI-assisted development.

> **Current scope:** This repo holds the engineering scaffolding (instructions, agent catalog, skills, experience layout) and a placeholder for the Godot project. The Godot project itself, the gameplay systems, art pipeline, and shipping toolchain will be filled in as development proceeds.

---

## Table of Contents

- [1. Overview](#1-overview)
- [2. Architecture](#2-architecture)
- [3. Technology Stack](#3-technology-stack)
- [4. Repository Layout](#4-repository-layout)
- [5. AI-Assisted Development](#5-ai-assisted-development)
- [6. Contributor Rules](#6-contributor-rules)

---

## 1. Overview

Crimson serves three goals:

1. **Ship a polished 2D pixel-art game on Godot 4** for PC (Windows / Linux / macOS) and optionally web export.
2. **Use AI agents as primary collaborators** across coding, asset generation, level design, and QA — keeping a solo / small-team operating model.
3. **Treat the dev workflow itself as a first-class artefact** — the agent catalog, skills, experience files, and AI tooling configuration in `.copilot/` and `.github/` are explicitly versioned so the development process is reproducible across machines and contributors.

```mermaid
flowchart LR
    A[Designer Idea] --> B[project-manager Plan]
    B --> C[engineering-programmer<br/>Tooling & CI]
    B --> D[Gameplay & Scenes<br/>Godot 4 / GDScript]
    B --> E[Asset Pipeline<br/>PixelLab / ComfyUI / Suno]
    C --> F[(Built Game)]
    D --> F
    E --> F
    F --> G[gdUnit4 + Headless Playtest]
    G --> B
```

---

## 2. Architecture

<details>
<summary><strong>High-Level Layers</strong></summary>

```mermaid
flowchart TD
    subgraph Game [Game Runtime — game/]
        SCN[Scenes<br/>.tscn]
        SCR[Scripts<br/>.gd]
        RES[Resources<br/>.tres, sprites, audio]
        TST[Tests<br/>gdUnit4]
    end

    subgraph Tools [Dev Tooling — tools/]
        ASG[Asset-gen scripts]
        PLT[Headless playtest harness]
        CLI[CLI dispatcher]
    end

    subgraph Meta [Project Metadata — .copilot/ + .github/]
        INS[instructions.md]
        AGT[agents/]
        SKL[skills/]
        EXP[experience/]
    end

    SCR --> SCN
    RES --> SCN
    TST --> SCR
    Meta -.guides.-> Game
    Meta -.guides.-> Tools
    Tools -.builds / tests.-> Game
```

</details>

---

## 3. Technology Stack

| Layer | Technology |
|-------|-----------|
| Engine | Godot 4 (LTS line) |
| Gameplay code | GDScript |
| Tooling / scripts | Python 3.11+ |
| Unit tests | gdUnit4 |
| End-to-end playtests | Godot `--headless` driven from `tools/playtest/` |
| Source control | git |
| AI coding | Cursor + Claude Code / Copilot CLI + Godot MCP server |
| Pixel-art generation | PixelLab.ai, ComfyUI workflows |
| 3D (if needed) | Meshy |
| Music / SFX (prototype) | Suno, ElevenLabs Sound, Freesound (CC0) |
| Automated QA | gdUnit4, optional `modl.ai` for external playtest agents |

---

## 4. Repository Layout

```
.
├── .copilot/
│   └── instructions.md           # Global rules for human + AI contributors
├── .github/
│   ├── agents/                   # Agent personas (project-manager, engineering-programmer, …)
│   ├── skills/                   # Reusable workflow recipes (gitcommit, requirement, …)
│   └── experience/               # Accumulated lessons (per agent + per domain × aspect)
├── game/                         # Godot project root (project.godot lives here)
│   ├── scenes/
│   ├── scripts/
│   ├── assets/
│   └── test/                     # gdUnit4 test suites
├── tools/                        # Dev-time scripts (asset-gen, playtest, CLI dispatcher)
├── .temp/                        # Logs and throwaway scripts (git-ignored)
└── README.md
```

Generated artefacts, build outputs, large binaries, and caches are git-ignored.

---

## 5. AI-Assisted Development

Crimson is designed from day one around AI agents as primary collaborators rather than occasional code-completion helpers.

- **Per-project instruction file** at `.copilot/instructions.md` is the single source of truth for project rules. Every AI session loads it first.
- **Agent catalog** under `.github/agents/` defines specialist personas with explicit trigger phrases, scope boundaries, and experience-loading conventions.
- **Skills** under `.github/skills/` capture reusable workflows (e.g. "commit and push", "add a new project requirement") so the AI does them the same way every time.
- **Experience files** under `.github/experience/` are updated **by aspect, never by date**, so the project's accumulated learning stays searchable and consolidated.

Recommended AI tooling stack (subject to evolution):

- **IDE**: Cursor (or any LSP-capable editor) with the official Godot LSP plugin.
- **Coding agent**: Claude Code or GitHub Copilot CLI for terminal-driven agentic work; `Coding-Solo/godot-mcp` server for editor introspection.
- **Asset agents**: PixelLab.ai for sprites, ComfyUI for batch generation, Suno / ElevenLabs for prototype audio.

The first defence against the LLM tendency to emit **Godot 3** code is the project rule in `instructions.md` §2 — agents must verify every Godot API call against the running editor / LSP, not against memory.

---

## 6. Contributor Rules

The full ruleset lives at [`.copilot/instructions.md`](.copilot/instructions.md). The highlights:

- **Chinese chat, English files.** All conversations are in Chinese; everything written to disk is English.
- **No git commit / push unless explicitly told to commit.**
- **GDScript is the gameplay language.** Use Godot 4 idioms, never Godot 3.
- **Do not create files at the repo root** without an explicit instruction.
- **Update experience by aspect, never by date.**
- **Generated assets** must include a sibling `*.source.md` recording the prompt, tool, and model version used to produce them (required for Steam AI disclosure).
