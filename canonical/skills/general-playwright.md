---
id: general-playwright
version: "1.0"
description: "Playwright automation patterns — navigation, snapshots, clicking, typing, file upload, form submission, waiting for streaming responses, handling stale modal state, reading large snapshot files, debugging via console logs and terminal."
portable: true
token_estimate: 1800
---

# General Playwright Automation

## Core Tool Loop

Every Playwright session follows this loop:

```
navigate(url)
  → wait(N) if dynamic content expected
  → snapshot()                       ← get the current page state
  → grep snapshot file for refs      ← find ref= IDs for elements
  → interact (click / type / upload)
  → wait(N) or wait_for(text)       ← wait for response
  → snapshot()                       ← verify result
```

---

## Snapshot Handling

Snapshots are written to temp files when large (>5KB). Always check the result:

```bash
# Read relevant section
tail -100 "<snapshot_path>"

# Search for specific elements
grep -n "button\|textbox\|ref=" "<snapshot_path>" | head -20
grep -n "Attach\|Send\|Submit" "<snapshot_path>" | tail -10
grep -n "error\|Error\|failed" "<snapshot_path>"
```

Key patterns to grep for:
- `button "Submit"` — submit buttons
- `textbox "..."` — input fields
- `[ref=eNNN]` — all interactive elements
- `paragraph [ref=eNNN]` — response text
- `"error"` — error messages

---

## Navigation

```javascript
navigate(url)   // always wait for Title before continuing
wait(3)         // allow WebSocket connections / dynamic content to settle
```

For apps using WebSocket, a 3-second wait after navigation ensures the WS handshake completes.

---

## Clicking

Always use `ref=` IDs from the most recent snapshot:

```javascript
click(ref="eNNN")
```

**Element refs change after every DOM mutation.** Always take a fresh snapshot before interacting.

---

## Typing

```javascript
click(ref="eNNN")         // focus the input first
type(text="hello world")  // then type
```

For clearing and retyping:
```javascript
triple_click(ref="eNNN")  // select all
type(text="new value")    // replaces selection
```

---

## Waiting

```javascript
// Wait for text to appear
wait_for(text="Message sent")

// Wait fixed time (use sparingly)
wait(2)

// Wait for network to settle
wait_for(selector="[data-loaded]")
```

For streaming responses (SSE, WebSocket), wait for the completion indicator, not just first content.

---

## Form Submission

```javascript
// 1. Find the input
snapshot()
// grep: grep -n "textbox" snapshot_path | head -5

// 2. Type into it
click(ref="eNNN")
type(text="my input")

// 3. Submit
click(ref="eButton")    // or press_key("Enter")

// 4. Wait for response
wait_for(text="Success")

// 5. Verify
snapshot()
```

---

## File Upload

```javascript
// 1. Click the file input trigger
click(ref="eNNN")       // the "Attach" button

// 2. Confirm file chooser is open
snapshot()
// grep: grep -n "file\|chooser" snapshot_path

// 3. Upload
file_upload(paths=["/absolute/path/to/file.ext"])

// 4. Verify attachment
snapshot()
// grep: grep -n "Attachment\|attached" snapshot_path
```

Important: Only absolute paths within the project workspace are allowed.

---

## Stale Modal / State Recovery

If the page gets into an inconsistent state (modal open but unresponsive):

```javascript
// Option 1: press Escape
press_key("Escape")
wait(1)
snapshot()

// Option 2: navigate back and retry
navigate_back()
wait(2)
snapshot()

// Option 3: full page reload
navigate(url)   // navigate to the same URL
```

---

## Debugging — Console Messages

```javascript
// Check for JavaScript errors
console_messages()
// Look for: errors, warnings, failed network requests
```

---

## Debugging — Network Requests

```javascript
// Inspect API calls made during the test
network_requests()
// Filter for status >= 400 to find failures
```

---

## Backend Log Verification

After UI interactions, always cross-check backend:

```bash
# Get recent logs from a service container
docker logs <container-name> 2>&1 | tail -20

# Filter for errors
docker logs <container-name> 2>&1 | grep -E "error|ERROR|5[0-9]{2}" | tail -10

# Check a specific service started
docker ps --filter "name=<service>" --format "table {{.Names}}\t{{.Status}}"
```

---

## Common Failure Patterns

| Symptom | Likely cause | Fix |
|---|---|---|
| `ref=` not found in snapshot | Element not rendered yet | Add `wait_for()` before snapshot |
| Click does nothing | Stale ref from old snapshot | Re-snapshot, get fresh ref |
| Modal doesn't close | JS error in handler | Check `console_messages()` |
| Form submit fails silently | Missing required field | Check for inline error in snapshot |
| Streaming text doesn't appear | WebSocket not connected | Add `wait(3)` after navigation |
