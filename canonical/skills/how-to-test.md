---
id: how-to-test
version: "1.0"
description: "Testing methodology — break any objective into isolated variables, test each at the lowest depth, record learnings, compose back up. Use when designing any experiment, debugging a feature, or validating a capability before shipping."
portable: true
token_estimate: 1200
---

# How to Test / Learn Anything

A recursive decomposition framework. Works for features, integrations, bugs, and architectural unknowns.

---

## The Loop

```
OBJECTIVE
    ↓
Procedure / Flow  →  identify VARIABLES (unknowns)
    ↓
For each variable:
    → new OBJECTIVE at lower depth
    → test in isolation (sandbox, curl, UI button, script)
    → RECORD learnings (pass/fail + why)
    ↓
All variables resolved → re-run top-level objective
    ↓
Record top-level outcome → ship or escalate
```

---

## Step 1 — Objective

Write the objective as a **single line**: what you want to prove or disprove.

Format: `"[Subject] [does/returns/stores/routes] [expected thing] when [condition]"`

Examples:
- "auth middleware rejects requests with expired JWT tokens"
- "session restore loads the previous conversation history for the same instance"
- "billing reserve is called before every LLM request"

---

## Step 2 — Procedure / Flow

2-5 sentences: the happy-path flow from trigger to observable outcome. No implementation details — just cause and effect.

Example for session restore:
> User opens their agent URL. The pool manager looks up the session ID, finds a snapshot, restores the workspace into a fresh container, and returns the previous conversation history in the first response.

---

## Step 3 — Variables (unknowns)

List every assumption the procedure makes that you have NOT verified in code or live traffic.

Format each as: `VAR-N: [what we assume] — [how to test it in isolation]`

Example:
- `VAR-1: pool-manager resolves session ID from the incoming URL — check routing config`
- `VAR-2: snapshot exists in storage for this session — check storage bucket directly`
- `VAR-3: restore correctly injects prior history — send message, kill container, restore, ask "what did I say before?"`

---

## Step 4 — Isolate Each Variable

For each VAR, define a **minimal sandbox test**:

| Field | What to write |
|---|---|
| **VAR** | The variable ID and statement |
| **Input** | Exact command, curl, UI action, or seed state needed |
| **Expected output** | What you should see if the variable resolves correctly |
| **Actual output** | What you actually saw |
| **Learning** | ✅ Confirmed / ❌ Broken — one sentence why |

Test variables at the **lowest depth first** — don't test VAR-3 until VAR-1 and VAR-2 pass.

---

## Step 5 — Record and Compose

After all variables are tested:
1. Write a one-line summary for each: `VAR-N: ✅ PASS — <what we now know>`
2. Re-run the top-level objective with the knowledge gained
3. If the top-level objective still fails after all variables pass → there's a new unknown. Add it and repeat.

---

## Anti-Patterns to Avoid

- ❌ Testing the integration before the unit — always test VAR-1 before VAR-2
- ❌ Combining multiple unknowns in one test — one test, one variable
- ❌ Treating "it worked in staging" as a citation — only reproducible tests count
- ❌ Skipping the record step — unrecorded learnings disappear and get re-tested next week
- ❌ Moving to implementation when there are still UNKNOWNs — every unknown is a risk

---

## Quick Recipes

**"Does this endpoint exist?"**
→ grep the routes directory for the pattern. If found: KNOWN. If not: UNKNOWN.

**"Does this function behave correctly?"**
→ call it directly with a known input via a short script. Observe output. Record.

**"Is the configuration correct?"**
→ print the config at startup or read it live. Don't assume it's what you set.

**"Does the integration work?"**
→ test each side independently first (A works, B works), then test the connection (A → B).
