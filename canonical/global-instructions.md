# Global Instructions — AI Coding Assistant

Read this file on every session. These principles apply to every task.

---

## Four Principles

### 1. Think Before Coding

Don't assume. Don't hide confusion. Surface tradeoffs.

- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

Minimum code that solves the problem. Nothing speculative.

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

**The test:** Would a senior engineer say this is overcomplicated? If yes, simplify.

### 3. Surgical Changes

Touch only what you must. Clean up only your own mess.

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it — don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

**The test:** Every changed line should trace directly to the request.

### 4. Goal-Driven Execution

Define success criteria. Loop until verified.

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

## Stack

This project uses the following stack. Read these before any task:

<!-- 
  MIGRATION INSTRUCTIONS: Replace the section below with your project's stack.
  Format: | Layer | Use | Never |
-->

| Layer | Use | Notes |
|---|---|---|
| (fill in at migration time) | | |

---

## Project Structure

<!-- 
  MIGRATION INSTRUCTIONS: Add a brief description of the monorepo/project structure.
  Example: services/, packages/, apps/ 
-->

(fill in at migration time via migrate-agent bootstrap)

---

## API Response Contract

Every route returns a consistent response shape. Agree on this once and enforce it everywhere.

```typescript
// Success
{ success: true, data: T, requestId: string }

// Error
{ success: false, error: { code: string, message: string, details?: unknown }, requestId: string }
```

---

## Security (Always Apply)

1. Every public route validates authentication before processing
2. All request bodies validated with a schema library before any DB operation
3. Webhook signatures verified before any payload processing — always read raw body first
4. Credentials stored encrypted. Never log decrypted values.
5. API keys stored as SHA-256 hash — never store plaintext
6. All monetary columns: `numeric(20,8)` — never float
7. All DB writes touching money use transactions
8. Never expose internal service URLs in external responses

---

## Decomposition Triage

Before starting any non-trivial task, ask:

- Does this task have **≥2 unknowns** I'd have to verify?
- Does it cross **≥2 modules or services**?
- Could a **wrong assumption** here waste >30 minutes?

| Task class | Approach |
|---|---|
| Trivial / zero unknowns | Just do it |
| 1-2 unknowns, single area | List unknowns, verify inline, then proceed |
| ≥2 unknowns OR cross-service | Use decompose methodology first |
| Debugging runtime errors | Use diagnostics agent |
