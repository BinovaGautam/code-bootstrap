# Portable Agents — Setup Instructions for a New Project

> **Audience:** a coding agent (Claude Code, or a human) installing five project-agnostic
> Claude Code agents into a fresh repository. Follow the steps top-to-bottom. Every path is
> relative to the **target repo root** unless stated otherwise.

## What you are installing

Five agents that carry no application-stack coupling — pure project-management,
investigation, and browser-automation logic:

| Agent | Command surface | Purpose |
|---|---|---|
| `decompose-agent` | `/decompose`, `/decompose-plan` | Break an objective into a testable variable tree, run leaf experiments bottom-up, hand off a verified fix brief |
| `decision-graph-agent` | `/build-decision-graph`, `/audit-decisions`, `review pivot: …` | Build/audit a decision register; gate pivots before implementation |
| `track-agent` | "what's next?", "mark #N done", "register decision …" | Keep `track/STATUS.md` + `track/DECISIONS.md` accurate; execute archive/register/pivot mutations |
| `plan-agent` | "here is my plan …" | Turn a plan into agents/skills/prompts and register issues in the tracker |
| `playwright-agent` | "test the UI", "browser test" | Browser automation + backend log cross-check |

Graphify is **optional but recommended** for `decompose-agent` and `decision-graph-agent`
(they degrade gracefully to raw-file search without it). Full graphify setup is Step 5.

---

## Prerequisites

1. **Claude Code** installed and pointed at the target repo. Agents live in `.claude/agents/`
   and are invoked as `/<agent-name>` (drop the `.agent.md` suffix).
2. **The source bundle** — you need the five `*.agent.md` files, five skill directories,
   `decompose.config.yaml`, and `build_agent_graph.py` from the origin repo. If you don't
   have the origin repo checked out, obtain these files first; this document tells you
   exactly which ones and where they go.
3. **Python 3.10+** — only if you want graphify (Step 5).
4. **Playwright MCP server** configured in the environment — only if you want
   `playwright-agent`. This is an MCP server registration, **not** a repo file. Without it,
   the agent's `mcp_*_browser_*` tools are unavailable.

---

## Target directory structure

After setup the target repo contains:

```
<target-repo>/
├── .claude/
│   ├── agents/
│   │   ├── decompose-agent.agent.md
│   │   ├── decision-graph-agent.agent.md
│   │   ├── track-agent.agent.md
│   │   ├── plan-agent.agent.md
│   │   └── playwright-agent.agent.md
│   ├── skills/
│   │   ├── how-to-test/SKILL.md            # decompose dep
│   │   ├── knowledge-base-check/SKILL.md   # decompose dep
│   │   ├── experiment-runner/SKILL.md      # decompose dep
│   │   ├── decision-tracking/SKILL.md      # decision-graph + track dep
│   │   └── general-playwright/SKILL.md     # playwright dep
│   └── decompose.config.yaml               # decompose portability config (EDIT THIS)
├── track/
│   ├── STATUS.md                           # created empty in Step 7
│   ├── DECISIONS.md                        # created empty in Step 7
│   └── GUIDELINES.md                       # optional, created empty in Step 7
├── experiments/
│   └── decompose/
│       ├── build_agent_graph.py            # deterministic agent-graph builder
│       └── .graph/                         # written by the builder (git-ignore optional)
├── graphify-out/                           # project graph output (Step 5, optional)
└── .graphifyignore                         # optional; archived paths go here
```

---

## Step 1 — Create the directory skeleton

```bash
cd <target-repo>
mkdir -p .claude/agents .claude/skills track experiments/decompose
```

## Step 2 — Copy the files

Copy from the **origin repo** (`$SRC`) into the target (`$DST`). Set both first:

```bash
SRC=/path/to/origin-repo     # e.g. the agenlly checkout
DST=<target-repo>

# Agents (5)
cp "$SRC"/.claude/agents/{decompose-agent,decision-graph-agent,track-agent,plan-agent,playwright-agent}.agent.md \
   "$DST"/.claude/agents/

# Skills (5 directories)
cp -r "$SRC"/.claude/skills/{how-to-test,knowledge-base-check,experiment-runner,decision-tracking,general-playwright} \
   "$DST"/.claude/skills/

# Decompose config + agent-graph builder
cp "$SRC"/.claude/decompose.config.yaml   "$DST"/.claude/
cp "$SRC"/experiments/decompose/build_agent_graph.py "$DST"/experiments/decompose/
```

> `build_agent_graph.py` is a **deterministic, no-LLM** parser. It reads the schema markers
> (`# Investigation:`, `## VAR-…`, `runs.jsonl` rows, backticked `path:line`, `BUG-NNN`,
> `trace:…` tokens, `# Handoff Brief`, `Specialist agent:`) and emits `.graph/graph.json`.
> Copy it verbatim — do not edit it.

## Step 3 — Remove hardcoded absolute paths (REQUIRED)

`track-agent` and `plan-agent` embed the origin author's absolute path in their `git`
commands. The agent already runs with the repo as its working directory, so the `cd` is both
non-portable and redundant. Strip it.

In **`.claude/agents/track-agent.agent.md`** — every occurrence of:
```
cd /Users/binovagautam/projects/agenlly && git add ...
```
becomes:
```
git add ...
```

In **`.claude/agents/plan-agent.agent.md`** — its Step 6 commit block:
```
cd /Users/binovagautam/projects/agenlly && git add -A
```
becomes:
```
git add -A
```

Verify none remain:
```bash
grep -rn "binovagautam\|/projects/agenlly" .claude/agents/ || echo "clean"
```

## Step 4 — Rewrite `decompose.config.yaml` for the new project

This file is the **entire portability mechanism** for `decompose-agent`. It never hardcodes
paths in the agent body — it reads them here. Edit each section for the target repo:

- `project.name` / `project.description`
- `knowledge_sources` — point at files that actually exist; **delete** entries that don't.
  The agent checks these top-to-bottom before treating anything as unknown.
- `handoff_targets` — map service/area → the target project's specialist agents. If you
  copied none of the app-specific agents, set `default:` to whatever agent writes code there
  and drop the `by_area` map.
- `sandbox_tools` — strip tools the target lacks (e.g. remove `redis-cli`/`psql` if there's
  no Redis/Postgres; fix the `docker exec` container names).
- `limits` — recursion safety; defaults (`max_depth: 4`, `max_leaves_per_session: 20`) are
  usually fine.
- `graphify.enabled` — set `false` now if you're skipping Step 5. The agent's Phase B has a
  raw-file fallback and will still run.

A **generic starter** is in [Appendix A](#appendix-a--generic-decomposeconfigyaml). Paste it
over the copied file and fill in the blanks if that's easier than trimming the origin's.

## Step 5 — Set up graphify (optional, recommended)

Graphify gives `decompose-agent` a **project graph** (read-only: god nodes, communities,
blast radius) and an **agent graph** (read-write: prior investigations). `decision-graph-agent`
also uses the project graph to infer the `Files` column. Skip this whole step and both agents
still work via raw-file search.

### 5a — Install graphify

```bash
# Preferred: isolated tool install
uv tool install graphifyy        # provides the `graphify` CLI on PATH

# Or via pip
python3 -m pip install graphifyy
# If the environment is externally managed:
python3 -m pip install graphifyy --break-system-packages

# Verify
graphify --help >/dev/null && echo "graphify OK"
```

### 5b — Build the project graph (read-only graph the agents consult)

```bash
cd <target-repo>
graphify . --no-viz        # builds graphify-out/graph.json + GRAPH_REPORT.md
# Full pipeline with interactive HTML: graphify .
```

Output lands in `graphify-out/`. This is the path `decompose.config.yaml` →
`graphify.project_graph.output` points at (default `graphify-out/`).

### 5c — Auto-rebuild on commit (keeps the graph fresh)

```bash
graphify hook install      # installs .git/hooks/post-commit (+ post-checkout)
# Rebuilds only changed code files, no LLM, runs once per commit.
# Remove later with: graphify hook uninstall
```

### 5d — Bootstrap the decompose agent graph

The agent graph is built by the copied `build_agent_graph.py`, **not** the graphify CLI
(graphify ships no one-shot markdown→graph command; this script fills that gap). It has zero
LLM cost. It runs automatically at the end of each investigation (decompose Phase G), but seed
an empty graph now so the first run has somewhere to write:

```bash
cd <target-repo>
python3 experiments/decompose/build_agent_graph.py    # writes experiments/decompose/.graph/graph.json
```

The exact rebuild command the agent invokes is set in `decompose.config.yaml` →
`graphify.agent_graph.rebuild_cmd`. The origin uses a shebang-resolution trick to find the
right interpreter; if you hit interpreter issues, simplify it to a plain:
```yaml
rebuild_cmd: 'python3 experiments/decompose/build_agent_graph.py'
```

### 5e — Create `.graphifyignore` (optional)

When `track-agent`/`decision-graph-agent` archive superseded artifacts, they append the moved
paths here so graphify stops indexing them. Create it empty:
```bash
touch <target-repo>/.graphifyignore
```

## Step 6 — Genericize `playwright-agent` (only if using it)

The copied `playwright-agent.agent.md` has origin-specific bits. Edit:

1. **Skill loads** — remove the `openclaw-chat-playwright` line (origin-only). Keep the
   `general-playwright` line.
2. **Dev-stack table** — replace the "Demo Stack" URL/container table and the hardcoded
   upload path (`/Users/binovagautam/projects/agenlly/`) with the target project's real dev
   URLs and docker container names, or delete the section and let the agent discover them at
   runtime.
3. **MCP server** — confirm the Playwright MCP server is registered in the environment's MCP
   config. The agent's `mcp_*_browser_*` tools come from that server, not from the repo.

## Step 7 — Bootstrap the tracker files

`track-agent` and `plan-agent` read/write these. Create them (empty is fine — the agents
populate structure on first use):

```bash
cd <target-repo>
touch track/STATUS.md track/DECISIONS.md track/GUIDELINES.md
```

Then seed the decision register by running **`decision-graph-agent`** with
`/build-decision-graph` once — it sweeps whatever docs exist in the repo and reconstructs
`track/DECISIONS.md` from scratch.

## Step 8 — Verify

Run each smoke test inside the target repo via Claude Code:

| Agent | Smoke test | Pass condition |
|---|---|---|
| `track-agent` | Ask "what should I work on next?" | Reads STATUS.md without error (empty is OK) |
| `decision-graph-agent` | Run `/build-decision-graph` | Produces a `track/DECISIONS.md` and a summary count |
| `decompose-agent` | `/decompose-plan <trivial objective>` | Reads `decompose.config.yaml`, prints a variable tree, references **no** origin paths |
| `plan-agent` | Paste a 2-line plan | Prints the PLAN BRIEF and **stops** for approval |
| `playwright-agent` | "navigate to <dev-url> and snapshot" | Playwright MCP tools resolve and return a snapshot |

Also confirm cleanliness:
```bash
grep -rn "binovagautam\|Agenlly\|agenlly" .claude/agents/ .claude/decompose.config.yaml
# Expect only intentional persona text, no hardcoded paths or stale project names.
```

---

## Dependency matrix (reference)

| Agent | Hard deps (fails without) | Soft deps (degrades) | External (non-repo) |
|---|---|---|---|
| `decompose-agent` | `decompose.config.yaml`; skills `how-to-test`, `knowledge-base-check`, `experiment-runner` | graphify project + agent graph | — |
| `decision-graph-agent` | skill `decision-tracking`; `track/DECISIONS.md` convention | `graphify-out/graph.json` for `Files` inference | — |
| `track-agent` | skill `decision-tracking`; `track/` dir | `finalPlan/…`, `GUIDELINES.md` context | — |
| `plan-agent` | `.claude/{agents,skills,prompts}/` dirs it writes into | STATUS.md schema (shared w/ track-agent); stack-rules doc for conflict checks | — |
| `playwright-agent` | skill `general-playwright` | project dev-URL/container table | **Playwright MCP server** |

All five use only Claude Code's base `read/edit/search/execute` tools plus (for playwright)
the Playwright MCP server. No other MCP servers required.

---

## Appendix A — Generic `decompose.config.yaml`

Paste over the copied file and fill the `<…>` blanks. Delete sections that don't apply.

```yaml
# Decompose Agent — Project Configuration (portable; agent reads this every invocation)
# All paths are relative to the repository root.

project:
  name: "<PROJECT NAME>"
  description: "<one line>"

# Knowledge base — checked top-to-bottom BEFORE assuming anything is unknown.
knowledge_sources:
  status:
    - track/STATUS.md
    - track/DECISIONS.md
  architecture:
    - graphify-out/GRAPH_REPORT.md     # remove if graphify disabled
    - graphify-out/graph.json          # remove if graphify disabled
  product:
    - README.md                        # point at real docs in this repo
  past_experiments:
    - experiments/
  domain_skills_dir: .claude/skills/

# Where the agent writes per-investigation memory.
agent_memory:
  root: experiments/decompose/
  layout:
    tree:      tree.md
    runs:      runs.jsonl
    learnings: learnings.md
    handoff:   handoff.md

# When an investigation ends in a fix, which agent owns it. Map area -> agent.
handoff_targets:
  default: <your-default-code-agent>
  by_area: {}                          # e.g. { "src/api": api-agent }

# Sandbox tools the experiment-runner may use. Lowest cost first. Strip what you lack.
sandbox_tools:
  - id: curl
    cost: low
    use_for: "HTTP endpoints, JSON responses"
  - id: grep
    cost: low
    use_for: "Code presence, route registration, hardcoded values"
  # - id: psql          # add only if this project has Postgres
  # - id: redis-cli     # add only if this project has Redis
  #   cmd: "docker exec -i <redis-container> redis-cli"

# Recursion safety.
limits:
  max_depth: 4
  max_leaves_per_session: 20
  max_minutes_per_leaf: 10

# What may run without asking.
auto_execute:
  read_only_tools: true
  destructive_tools: false
  full_stack_boot: false

# Graphify two-graph model. Set enabled:false to skip entirely.
graphify:
  enabled: true
  project_graph:
    output: graphify-out/
    role: read-only
    scan_paths: [ src/ ]               # point at this project's code roots
    rebuild_trigger: git_commit
  agent_graph:
    output: experiments/decompose/.graph/
    role: read-write
    scan_paths: [ experiments/decompose/ ]
    rebuild_trigger: investigation_complete
    rebuild_cmd: 'python3 experiments/decompose/build_agent_graph.py'
```

> The origin's config carries a fuller `graphify.schema` (node/edge taxonomy) and
> `wiki_queries` block. Those are **optional** — `build_agent_graph.py` hardcodes the same
> marker parsing, so the agent graph builds without them. Copy them over only if you want the
> in-config query reference.
