# Code-bootstrap

A platform-portable AI developer team. Write once in canonical format, deploy to any AI coding tool.

---

## What Is This?

`exportTools/` is a **write-once, deploy-anywhere** system for your AI coding assistant setup.

You define agents (decompose, plan, track, diagnostics, design, devops, playwright, test) and skills (how-to-test, security, hosting, design system, etc.) in a canonical format — then `migrate-agent` renders them into whatever AI tool you're using.

```
exportTools/canonical/          ← source of truth (edit here)
exportTools/adapters/           ← platform renderers
exportTools/agents/             ← migrate-agent (the entry point)
exportTools/manifest.yaml       ← deployment ledger + drift detection
exportTools/track.config.yaml   ← project configuration template
```

---

## Supported Platforms

| Platform | Instructions file | Agent format | Skills |
|---|---|---|---|
| **GitHub Copilot** | `.github/copilot-instructions.md` | `.github/agents/*.agent.md` | `.github/skills/*/SKILL.md` |
| **Claude Code** | `CLAUDE.md` | `.claude/commands/*.md` (slash commands) | Inlined in CLAUDE.md |
| **Cursor** | `.cursor/rules/global.mdc` | `.cursor/rules/*.mdc` (rules) | Inlined or separate rules |
| **Windsurf** | `.windsurfrules` | Merged into `.windsurfrules` | Merged into `.windsurfrules` |

---

## Quick Start

### New Project (Bootstrap)

```
# In your AI chat:
@migrate-agent bootstrap
```

The agent will ask 3 questions (platform, project name, stack) then scaffold everything.

### Switching AI Tools (Migration)

```
@migrate-agent migrate github-copilot claude-code
```

Reads your current Copilot setup → renders to Claude Code format → reports any gaps.

### After Editing Canonical Files (Sync)

```
@migrate-agent sync
```

Re-renders only the changed assets to your active platform.

### Check What's Deployed

```
@migrate-agent status
```

Shows which assets are up-to-date, stale, drifted, or missing.

---

## Canonical Asset List

### Agents

| ID | Description |
|---|---|
| `decompose-agent` | Recursive investigation — breaks unknowns into testable variables |
| `plan-agent` | Define iterations, create agents/skills/prompts, update STATUS.md |
| `track-agent` | Kanban state machine — next/done/start/summarize/depends |
| `diagnostics-agent` | Runtime error diagnosis from logs → BUG-NNN → fix → commit |
| `design-agent` | Static HTML mockups with state switcher, never writes React |
| `devops-agent` | Dockerfiles, CI/CD, docker-compose, cloud provisioning |
| `playwright-agent` | Browser automation — navigate, snapshot, click, type, verify |
| `test-agent` | Writes tests only — unit, integration, E2E |

### Skills

| ID | Description |
|---|---|
| `how-to-test` | The Loop — decompose objectives into isolated variables |
| `knowledge-base-check` | Citation protocol — KNOWN vs UNKNOWN classification |
| `experiment-runner` | Leaf experiment execution — pass/fail criteria, runs.jsonl |
| `security-rules` | JWT, API keys, webhooks, OWASP Top 10, SSRF |
| `general-playwright` | Snapshot handling, element resolution, file upload patterns |
| `hosting` | Dockerfile patterns, docker-compose, health checks |
| `ux-feedback-loop` | Error placement, loading taxonomy, empty states, no silent failure |
| `design-system` | Color tokens, typography, component recipes (with `{{TOKEN}}` placeholders) |
| `design-patterns` | Page-level HTML skeletons (dashboard, login, marketing, modal flow) |
| `update-graph` | Graphify knowledge graph rebuild after commits |

---

## Manifest + Drift Detection

`manifest.yaml` tracks every deployed file with a SHA-256 checksum.

- If you edit canonical files → assets become **stale** → `sync` re-renders them
- If you edit platform files directly (bypassing canonical) → assets become **drifted** → `sync` warns before overwriting
- Every `sync`/`migrate`/`bootstrap` updates the manifest

---

## Adding a New Agent or Skill

1. Create `exportTools/canonical/agents/{id}.yaml` or `exportTools/canonical/skills/{id}.md`
2. Add the asset to `manifest.yaml` under `assets.agents` or `assets.skills`
3. Run `@migrate-agent sync` to deploy it to your active platform

---

## Directory Structure

```
exportTools/
├── manifest.yaml                    ← deployment ledger (source of truth for state)
├── track.config.yaml                ← generic project config template
├── decompose.config.yaml            ← generic decompose config template
├── README.md                        ← this file
│
├── canonical/                       ← edit here, never edit platform files directly
│   ├── global-instructions.md       ← 4 universal coding principles + project-agnostic rules
│   ├── agents/
│   │   ├── decompose-agent.yaml
│   │   ├── plan-agent.yaml
│   │   ├── track-agent.yaml
│   │   ├── diagnostics-agent.yaml
│   │   ├── design-agent.yaml
│   │   ├── devops-agent.yaml
│   │   ├── playwright-agent.yaml
│   │   └── test-agent.yaml
│   └── skills/
│       ├── how-to-test.md
│       ├── knowledge-base-check.md
│       ├── experiment-runner.md
│       ├── security-rules.md
│       ├── general-playwright.md
│       ├── hosting.md
│       ├── ux-feedback-loop.md
│       ├── design-system.md
│       ├── design-patterns.md
│       └── update-graph.md
│
├── agents/
│   └── migrate-agent.agent.md       ← the entry agent (deploy this first)
│
└── adapters/                        ← platform renderers (do not edit canonical body)
    ├── github-copilot/
    │   ├── adapter.yaml
    │   └── templates/
    ├── claude-code/
    │   ├── adapter.yaml
    │   └── templates/
    ├── cursor/
    │   ├── adapter.yaml
    │   └── templates/
    └── windsurf/
        ├── adapter.yaml
        └── templates/
```
