---
id: knowledge-base-check
version: "1.0"
description: "Protocol for deciding what is 'already known' before treating it as an unknown. Reads project status, graphs, past experiments, and code. Outputs a KNOWN/UNKNOWN classification with citations."
portable: true
token_estimate: 1500
---

# Knowledge Base Check

A claim is **KNOWN** only if it has a citation. Default for everything else: **UNKNOWN**.

---

## 1. Sources to Check (in order)

Check in this order — stop as soon as a citation is found:

| # | Source | What it answers |
|---|---|---|
| 1 | **Agent graph** (`experiments/decompose/.graph/graph.json`) | Has this been investigated before? Which variables failed? |
| 2 | **Project graph** (`graphify-out/graph.json`) | What does the code look like? God nodes? Communities? |
| 3 | **Cross-graph join** (both, joined on FileRef ID) | Which prior investigations touched a god node? |
| 4 | `track/STATUS.md` | Shipped vs. WIP features |
| 5 | `track/BUGS.md` | Known bugs, fixes, files touched |
| 6 | `track/GUIDELINES.md` | Conventions, do/don't rules |
| 7 | Product spec files | Product intent, scope decisions |
| 8 | `experiments/decompose/*/learnings.md` | Raw form (use if agent graph is stale) |
| 9 | `logs/` | Runtime evidence |
| 10 | Source code | Direct read — only when all above are silent |

**Always start with the two graphs.** Falling back to raw `learnings.md` is only required if `experiments/decompose/.graph/` is older than the most recent investigation folder.

---

## 2. Citation Format

Every KNOWN claim records exactly one citation:

| Type | Format | Example |
|---|---|---|
| File line | `path:line` | `services/auth/src/middleware.ts:42` |
| Bug | `BUG-NNN` | `BUG-019` |
| Past experiment | `experiments/<slug>/runs.jsonl:N` | `experiments/decompose/2026-05-01-auth-fix/runs.jsonl:3` |
| Trace event | `trace:<traceId>:<event>` | `trace:abc123:auth.request` |
| Doc | `<doc>:<heading>` | `track/GUIDELINES.md:#auth-rules` |

If you cannot produce a citation in one of these forms, the claim is **NOT KNOWN**.

---

## 3. Classification Output

For each assumption in the objective's procedure:

```
| Assumption | Status | Citation / Why unknown |
|---|---|---|
| Auth middleware validates JWT | UNKNOWN | grep on src/middleware returned no JWT validation |
| Pool manager assigns on /assign | KNOWN | services/pool-manager/src/routes.ts:67 |
| Snapshot written on idle timeout | UNKNOWN | function exists but no end-to-end trace observed |
```

Every UNKNOWN becomes a `VAR-N` in the variable tree.

---

## 4. Anti-Patterns

- ❌ Marking something KNOWN because "it must be — the demo works." Demo evidence ≠ citation.
- ❌ Citing a planning doc as evidence of implementation. A spec says what *should* exist; only code or a passing experiment proves what *does* exist.
- ❌ Treating a graph node's existence as a behavior guarantee. The graph proves a function is referenced, not that it works.
- ❌ Skipping `track/BUGS.md` — a fix may already exist for what you're about to investigate.
- ❌ Reading the entire codebase. Read only what the assumption requires.

---

## 5. Quick Recipes

**"Does endpoint X exist?"**
1. `grep_search` for the route pattern in the routes directory.
2. If found → KNOWN with `file:line`.
3. If not found → UNKNOWN.

**"Was bug Y fixed?"**
1. Check `track/BUGS.md` for BUG entries matching the symptom.
2. If fixed entry found with commit hash → KNOWN.
3. If open entry found → KNOWN as unfixed.
4. If not found → UNKNOWN.

**"Is feature Z implemented?"**
1. Check `track/STATUS.md` Done column for the feature.
2. If present → verify with a `grep` for a key function/variable.
3. Both match → KNOWN. Either absent → UNKNOWN.
