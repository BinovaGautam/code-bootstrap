---
id: ux-feedback-loop
version: "1.0"
description: "User feedback discipline — where and how the app communicates state, errors, and progress. Defines when to use inline error vs toast vs modal, loading state taxonomy, empty state rules, success confirmation patterns, and a 'no silent failure' checklist."
portable: true
token_estimate: 1600
---

# UX Feedback Loop — State Communication Discipline

The golden rule: **Every user action that can fail must have a visible outcome.**

---

## Error Placement Matrix

| Error type | Where it goes | Never |
|---|---|---|
| Field validation (missing, format) | Inline, below the field | Toast, modal |
| Async form submit failure | Inline banner at form top, all fields stay populated | Toast that hides in 3s |
| Global auth failure (401/403) | Redirect to login, or inline banner at page top | Modal |
| Recoverable background failure | Toast (persists until dismissed) | Silently ignore |
| Unrecoverable / data-loss risk | Modal with explanation + action | Toast |
| Empty result (no items found) | Inline empty state in the content area | Nothing |

---

## Loading State Taxonomy

Three types. Use the right one:

| Type | Pattern | When |
|---|---|---|
| **Skeleton** | Gray placeholder blocks matching content shape | Page load, list refresh |
| **Spinner + label** | Centered spinner + `"Saving..."` / `"Creating..."` text | Button submit, async action |
| **Inline indicator** | Small spinner adjacent to the element updating | Partial-page refresh |

Rules:
- **Never block the entire page** for a single field load
- **Spinner with label > spinner alone** — users need to know what's loading
- **Skeleton > blank screen** — blank feels broken; skeleton feels fast
- Loading state should appear in ≤200ms or users assume nothing happened

---

## Empty State Rules

Every list, table, or collection has an explicit empty state.

Empty state contains:
1. **Icon or illustration** (optional but strongly preferred)
2. **One-line title** — what is empty and why that's OK
3. **One-line hint** — what the user can do next
4. **CTA button** — direct action to resolve the empty state

```html
<!-- Empty state pattern -->
<div data-show="empty" class="flex flex-col items-center py-16 gap-4">
  <div class="text-zinc-600 text-4xl">⬜</div>
  <p class="text-white font-medium">No items yet</p>
  <p class="text-zinc-400 text-sm">Create your first item to get started</p>
  <button class="btn-primary">Create Item</button>
</div>
```

---

## Success Confirmation Patterns

| Action | Confirmation pattern |
|---|---|
| Form submit / create | Navigate to the new item OR inline success banner (auto-dismiss after 4s) |
| Delete / destructive | Toast confirming deletion + optional undo (5s window) |
| Settings save | Inline "Saved" checkmark adjacent to the save button (auto-dismiss 2s) |
| Copy to clipboard | Tooltip "Copied!" adjacent to element (auto-dismiss 2s) |
| Long-running async | Progress indicator → toast on completion |

Rules:
- **Success messages auto-dismiss** — they confirm, then get out of the way
- **Destructive actions**: consider a brief undo window before the action is final
- **Never show "Success" without context** — say what succeeded

---

## No Silent Failure Checklist

Before shipping any interactive component, verify each of these:

- [ ] Every API call has a catch block that shows an error to the user
- [ ] Every form submit disables the submit button during the request
- [ ] Every loading state has a timeout after which an error state is shown
- [ ] Every empty collection has an empty state (never just invisible)
- [ ] Error messages are human-readable (not `"Error: fetch failed"`)
- [ ] Auth errors navigate to login (not silently fail)
- [ ] Network errors do not silently retry in the background without user indication

---

## Toast Behavior Rules

- Use a toast library or standard component — never custom floating divs
- Maximum one toast visible at a time (new ones replace old, or queue)
- Error toasts: persist until dismissed — don't auto-hide errors
- Success toasts: auto-dismiss after 4 seconds
- Toast position: top-right for desktop, bottom-center for mobile

---

## Modal Usage Rules

Modals are for:
- Destructive confirmation ("Are you sure you want to delete X?")
- Multi-step flows that shouldn't navigate away
- Complex forms with many fields

Modals are NOT for:
- Simple error messages — use inline or toast
- Loading states — use skeleton/spinner on the existing page
- Success confirmations — use inline or toast

Always provide an explicit close action (X button + Escape key).
