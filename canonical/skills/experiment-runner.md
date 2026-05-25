---
id: experiment-runner
version: "1.0"
description: "Protocol for executing a single leaf experiment in an isolated sandbox. Covers sandbox selection, idempotency, pre-committed pass/fail criteria, evidence capture, and the runs.jsonl record format."
portable: true
token_estimate: 1100
---

# Experiment Runner

One leaf = one variable = one experiment = one outcome.

---

## 1. The Experiment Record (immutable, written before running)

Every leaf must have these fields filled in `tree.md` BEFORE the experiment runs:

```yaml
VAR-N: <claim to verify>
  sandbox:    <tool id from decompose.config.yaml sandbox_tools>
  cmd:        <exact command, curl, grep pattern, or UI action>
  inputs:     <env vars, seed state, headers, body>
  expected:   <what counts as PASS — concrete, observable>
  fail_if:    <what counts as FAIL — concrete, observable>
  timeout:    <minutes, ≤ limits.max_minutes_per_leaf>
```

If any field is vague, the experiment is not ready. Refine first.

---

## 2. Sandbox Selection — Lowest Cost First

| Tool | When to pick it |
|---|---|
| `grep` | Code presence, route registration, hardcoded values |
| `curl` | Endpoint behavior, response shape, headers, status codes |
| `redis-cli` | Key existence, TTL, value, list/hash contents |
| `psql` | Row existence, schema column, FK validity |
| `docker-logs` | Last-resort runtime error inspection |
| `trace-file` | Distributed event flow across services |
| `playwright` | UI interaction that cannot be triggered another way |
| `run-script` | Last resort. Requires user approval. |

**Rule:** If two tools could answer the question, pick the cheaper one. If you're reaching for `playwright` for a question `curl` could answer, you've misframed the variable.

---

## 3. Pre-Run Checklist

Before executing:

1. ✅ Pass/fail criteria written in `tree.md`.
2. ✅ Tool is in `sandbox_tools`.
3. ✅ Tool is read-only OR user has approved a destructive run.
4. ✅ Inputs are reproducible — same command tomorrow gives the same answer.
5. ✅ Dependent variables (`depends_on`) all PASSED.

If any box is unchecked, do not run.

---

## 4. Execution

1. Run the command (sync mode, timeout from spec).
2. Capture: command, exit code, stdout (head + tail if large), stderr.
3. Compare actual against `expected` and `fail_if`. Result is one of:
   - `pass` — matches `expected`
   - `fail` — matches `fail_if`
   - `partial` — matches some but not all of `expected`
   - `blocked` — could not run (missing prereq, timeout, infra error)

Never invent a fourth outcome. If the result is unclear, it's `partial` and the variable needs splitting.

---

## 5. Recording — `runs.jsonl`

Append exactly one JSONL line per execution:

```json
{
  "ts": "<iso-datetime>",
  "slug": "<investigation-slug>",
  "var": "VAR-N",
  "tool": "<sandbox-tool-id>",
  "cmd": "<exact command run>",
  "exit_code": 0,
  "result": "pass",
  "evidence": "<one-line — what you observed>",
  "learning": "<one-line — what this proves or disproves>"
}
```

The `runs.jsonl` file is **append-only**. Never edit an existing line — add a new line for a re-run.

---

## 6. After the Experiment

1. Update `VAR-N` status in `tree.md` to `pass | fail | partial | blocked`.
2. If `pass`: mark parent variable as partially resolved (only fully resolved when ALL children pass).
3. If `fail`: do NOT spawn a fix yourself. Either:
   - Surface a sub-variable that explains the failure (recurse)
   - Or mark the parent as ready for hand-off
4. If `partial`: split the variable into two more specific variables.
5. If `blocked`: surface the blocker to the user.

---

## 7. Idempotency Rule

Every experiment must be safely re-runnable. If running the experiment twice produces different results:
- The experiment is not properly isolated
- There is a hidden dependency (cleanup step needed, state not reset)
- Document this as a finding in `learning`

A non-idempotent experiment is classified as `partial`, not `pass`.
