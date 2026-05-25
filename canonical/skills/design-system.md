---
id: design-system
version: "1.0"
description: "Canonical visual design tokens and component recipes. Load when designing any UI surface, writing HTML mockups, or reviewing UI code for token compliance. Defines: color palette, typography, spacing, sharp-edge rule, and copy-paste HTML recipes."
portable: true
token_estimate: 2200
---

# Design System Tokens + Component Recipes

> This skill uses `{{TOKEN}}` placeholders for project-specific values.
> Replace at migration time:
> - `{{PRIMARY_BG}}` — main background color (e.g. `bg-black` or `bg-zinc-950`)
> - `{{ACCENT}}` — primary accent color (e.g. `emerald-400` or `blue-500`)
> - `{{FONT_SANS}}` — body font (e.g. `Inter`)
> - `{{FONT_MONO}}` — code font (e.g. `JetBrains Mono`)
> - `{{BORDER_RADIUS}}` — corner style (`rounded-none` for sharp, `rounded-lg` for rounded)

---

## Color Palette

```css
/* Background layers */
bg-black / bg-zinc-950   /* page */
bg-zinc-900              /* card, panel */
bg-zinc-800              /* elevated card, hover */
bg-zinc-700              /* pressed state */

/* Text */
text-white               /* primary text */
text-zinc-300            /* secondary text */
text-zinc-400            /* muted text, placeholder */
text-zinc-500            /* disabled text */
text-zinc-600            /* very muted */

/* Accent (fill with {{ACCENT}}) */
text-{{ACCENT}}          /* links, highlights */
bg-{{ACCENT}}            /* primary button, badge */

/* Status */
text-emerald-400         /* success */
text-red-400             /* error */
text-yellow-400          /* warning */
text-blue-400            /* info */

/* Borders */
border-zinc-800          /* default border */
border-zinc-700          /* hover border */
border-zinc-600          /* focus border */
```

---

## Typography

```css
/* Font families */
font-sans: {{FONT_SANS}}, system-ui, sans-serif
font-mono: {{FONT_MONO}}, monospace

/* Sizes */
text-xs      /* 12px — labels, badges, timestamps */
text-sm      /* 14px — secondary text, table rows */
text-base    /* 16px — body text */
text-lg      /* 18px — subheadings */
text-xl      /* 20px — section headings */
text-2xl     /* 24px — page headings */
text-3xl     /* 30px — hero */

/* Weights */
font-normal  /* body */
font-medium  /* labels, navigation */
font-semibold/* headings */
font-bold    /* emphasis */
```

---

## Spacing Scale

Use multiples of 4px. Common values:

```
gap-1 (4px)   — tight inline groups
gap-2 (8px)   — compact elements
gap-3 (12px)  — form labels + inputs
gap-4 (16px)  — default section spacing
gap-6 (24px)  — card padding
gap-8 (32px)  — section separation
gap-12 (48px) — major section breaks
p-4 / p-6    — card padding
```

---

## Sharp Edge Rule

All interactive components use `{{BORDER_RADIUS}}`. By default, sharp (no border radius). Match the project's established convention — never mix rounded and sharp in the same surface.

---

## Component Recipes

### Card

```html
<div class="bg-zinc-900 border border-zinc-800 p-6 {{BORDER_RADIUS}}">
  <h3 class="text-white font-semibold text-base">Card Title</h3>
  <p class="text-zinc-400 text-sm mt-1">Card description text here.</p>
</div>
```

### Button — Primary

```html
<button class="px-4 py-2 bg-{{ACCENT}} text-black font-medium text-sm {{BORDER_RADIUS}} hover:opacity-90 transition-opacity disabled:opacity-50">
  Label
</button>
```

### Button — Secondary

```html
<button class="px-4 py-2 bg-zinc-800 text-white font-medium text-sm {{BORDER_RADIUS}} hover:bg-zinc-700 transition-colors border border-zinc-700">
  Label
</button>
```

### Button — Destructive

```html
<button class="px-4 py-2 bg-red-600 text-white font-medium text-sm {{BORDER_RADIUS}} hover:bg-red-500 transition-colors">
  Delete
</button>
```

### Input

```html
<input 
  type="text" 
  placeholder="Enter value..."
  class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 text-white placeholder-zinc-500 text-sm {{BORDER_RADIUS}} focus:outline-none focus:border-zinc-500"
/>
```

### Badge

```html
<!-- Status badges -->
<span class="px-2 py-0.5 text-xs font-medium bg-emerald-400/10 text-emerald-400 {{BORDER_RADIUS}}">Active</span>
<span class="px-2 py-0.5 text-xs font-medium bg-red-400/10 text-red-400 {{BORDER_RADIUS}}">Error</span>
<span class="px-2 py-0.5 text-xs font-medium bg-zinc-700 text-zinc-300 {{BORDER_RADIUS}}">Inactive</span>
```

### Table Row

```html
<table class="w-full text-sm">
  <thead>
    <tr class="border-b border-zinc-800 text-zinc-400 text-left">
      <th class="pb-3 font-medium">Name</th>
      <th class="pb-3 font-medium">Status</th>
    </tr>
  </thead>
  <tbody>
    <tr class="border-b border-zinc-800/50 hover:bg-zinc-900/50 transition-colors">
      <td class="py-3 text-white">Row value</td>
      <td class="py-3 text-zinc-400">Secondary</td>
    </tr>
  </tbody>
</table>
```

### Modal

```html
<!-- Backdrop -->
<div class="fixed inset-0 bg-black/60 z-40 flex items-center justify-center">
  <!-- Modal -->
  <div class="bg-zinc-900 border border-zinc-800 p-6 w-full max-w-md {{BORDER_RADIUS}} relative">
    <button class="absolute top-4 right-4 text-zinc-400 hover:text-white">✕</button>
    <h2 class="text-white font-semibold text-lg mb-4">Modal Title</h2>
    <p class="text-zinc-400 text-sm mb-6">Modal body content here.</p>
    <div class="flex justify-end gap-3">
      <button class="px-4 py-2 bg-zinc-800 text-white text-sm {{BORDER_RADIUS}}">Cancel</button>
      <button class="px-4 py-2 bg-{{ACCENT}} text-black text-sm font-medium {{BORDER_RADIUS}}">Confirm</button>
    </div>
  </div>
</div>
```

### Empty State

```html
<div class="flex flex-col items-center py-16 gap-4">
  <div class="text-zinc-600 text-5xl">⬜</div>
  <p class="text-white font-semibold">Nothing here yet</p>
  <p class="text-zinc-400 text-sm">Create your first item to get started.</p>
  <button class="px-4 py-2 bg-{{ACCENT}} text-black font-medium text-sm {{BORDER_RADIUS}}">
    Create
  </button>
</div>
```

### Loading Skeleton

```html
<div class="animate-pulse">
  <div class="h-4 bg-zinc-800 {{BORDER_RADIUS}} w-3/4 mb-2"></div>
  <div class="h-4 bg-zinc-800 {{BORDER_RADIUS}} w-1/2"></div>
</div>
```

### Error State

```html
<div class="bg-red-500/10 border border-red-500/20 p-4 {{BORDER_RADIUS}} flex gap-3 items-start">
  <span class="text-red-400 text-lg">⚠</span>
  <div>
    <p class="text-red-400 font-medium text-sm">Something went wrong</p>
    <p class="text-zinc-400 text-sm mt-1">Error description here. Try again or contact support.</p>
  </div>
</div>
```

### Alert — Info

```html
<div class="bg-blue-500/10 border border-blue-500/20 p-4 {{BORDER_RADIUS}} flex gap-3 items-start">
  <span class="text-blue-400 text-lg">ℹ</span>
  <p class="text-zinc-300 text-sm">Informational message here.</p>
</div>
```
