---
id: design-patterns
version: "1.0"
description: "Page-level layout patterns for UI surfaces. Defines the structural skeleton for: auth-gated app pages (dashboard, detail, session), public marketing pages, login/signup, and modal-anchored flows. Each pattern has a copy-paste HTML skeleton."
portable: true
token_estimate: 1800
---

# Design Patterns — Page-Level Layout Skeletons

---

## Pattern 1: Auth-Gated App Page (Dashboard, Detail, List)

For any page that requires authentication — workspace dashboard, agent detail, session view.

```html
<!DOCTYPE html>
<html class="bg-black text-white" lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Page Title — App Name</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap" rel="stylesheet" />
  <style>body { font-family: 'Inter', sans-serif; }</style>
</head>
<body class="min-h-screen bg-black text-white">

  <!-- Top navigation bar -->
  <nav class="border-b border-zinc-800 px-6 py-4 flex items-center justify-between">
    <div class="flex items-center gap-6">
      <span class="font-bold text-white">AppName</span>
      <!-- Primary nav links -->
      <a href="#" class="text-sm text-zinc-400 hover:text-white">Dashboard</a>
      <a href="#" class="text-sm text-white font-medium">Current Page</a>
    </div>
    <div class="flex items-center gap-3">
      <!-- User menu / credits / notifications -->
      <span class="text-sm text-zinc-400">user@example.com</span>
    </div>
  </nav>

  <!-- Page layout: optional sidebar + main content -->
  <div class="flex min-h-[calc(100vh-61px)]">

    <!-- Optional sidebar (remove if not needed) -->
    <aside class="w-56 border-r border-zinc-800 px-4 py-6 flex-shrink-0">
      <nav class="flex flex-col gap-1">
        <a href="#" class="px-3 py-2 text-sm text-white bg-zinc-800 rounded">Active Item</a>
        <a href="#" class="px-3 py-2 text-sm text-zinc-400 hover:text-white hover:bg-zinc-900 rounded">Nav Item</a>
      </nav>
    </aside>

    <!-- Main content -->
    <main class="flex-1 px-8 py-8">
      
      <!-- Page header -->
      <div class="flex items-center justify-between mb-8">
        <div>
          <h1 class="text-2xl font-semibold text-white">Page Title</h1>
          <p class="text-zinc-400 text-sm mt-1">Brief page description</p>
        </div>
        <button class="px-4 py-2 bg-white text-black text-sm font-medium">
          Primary Action
        </button>
      </div>

      <!-- Page content — swap based on state -->
      <div data-show="default">
        <!-- Default state: real content here -->
      </div>
      <div data-show="loading" style="display:none">
        <!-- Loading skeleton -->
        <div class="animate-pulse space-y-4">
          <div class="h-16 bg-zinc-900 border border-zinc-800"></div>
          <div class="h-16 bg-zinc-900 border border-zinc-800"></div>
        </div>
      </div>
      <div data-show="empty" style="display:none">
        <!-- Empty state -->
        <div class="flex flex-col items-center py-20 gap-4">
          <p class="text-white font-semibold">Nothing here yet</p>
          <p class="text-zinc-400 text-sm">Create your first item to get started.</p>
          <button class="px-4 py-2 bg-white text-black text-sm font-medium">Create Item</button>
        </div>
      </div>
      <div data-show="error" style="display:none">
        <!-- Error state -->
        <div class="bg-red-500/10 border border-red-500/20 p-4 flex gap-3 items-start">
          <span class="text-red-400">⚠</span>
          <div>
            <p class="text-red-400 font-medium text-sm">Something went wrong</p>
            <p class="text-zinc-400 text-sm mt-1">Try refreshing the page or contact support.</p>
          </div>
        </div>
      </div>

    </main>
  </div>

</body>
</html>
```

---

## Pattern 2: Login / Sign Up

```html
<body class="min-h-screen bg-black flex items-center justify-center">
  <div class="w-full max-w-sm">
    <!-- Logo / wordmark -->
    <div class="text-center mb-8">
      <span class="text-2xl font-bold text-white">AppName</span>
      <p class="text-zinc-400 text-sm mt-2">Sign in to continue</p>
    </div>
    
    <!-- Auth form -->
    <div class="bg-zinc-900 border border-zinc-800 p-8">
      <!-- Error banner (hidden by default) -->
      <div data-show="error" class="bg-red-500/10 border border-red-500/20 p-3 mb-4" style="display:none">
        <p class="text-red-400 text-sm">Invalid email or password.</p>
      </div>

      <form class="flex flex-col gap-4">
        <div>
          <label class="block text-sm font-medium text-zinc-300 mb-1.5">Email</label>
          <input type="email" placeholder="you@example.com"
            class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 text-white placeholder-zinc-500 text-sm focus:outline-none focus:border-zinc-500" />
        </div>
        <div>
          <label class="block text-sm font-medium text-zinc-300 mb-1.5">Password</label>
          <input type="password" placeholder="••••••••"
            class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 text-white placeholder-zinc-500 text-sm focus:outline-none focus:border-zinc-500" />
        </div>
        <button type="submit" class="w-full py-2 bg-white text-black text-sm font-medium hover:bg-zinc-200 transition-colors mt-2">
          Sign In
        </button>
      </form>

      <!-- Divider + OAuth (optional) -->
      <div class="flex items-center gap-3 my-4">
        <div class="flex-1 h-px bg-zinc-800"></div>
        <span class="text-zinc-600 text-xs">or</span>
        <div class="flex-1 h-px bg-zinc-800"></div>
      </div>
      <button class="w-full py-2 bg-zinc-800 text-white text-sm border border-zinc-700 hover:bg-zinc-700 flex items-center justify-center gap-2">
        Continue with GitHub
      </button>

      <p class="text-center text-zinc-500 text-xs mt-6">
        Don't have an account? <a href="#" class="text-white hover:underline">Sign up</a>
      </p>
    </div>
  </div>
</body>
```

---

## Pattern 3: Public Marketing Page

```html
<body class="bg-black text-white min-h-screen">
  <!-- Marketing nav -->
  <nav class="border-b border-zinc-900 px-8 py-5 flex items-center justify-between max-w-7xl mx-auto">
    <span class="font-bold">AppName</span>
    <div class="flex items-center gap-8">
      <a href="#" class="text-sm text-zinc-400 hover:text-white">Features</a>
      <a href="#" class="text-sm text-zinc-400 hover:text-white">Pricing</a>
      <a href="/login" class="text-sm text-zinc-400 hover:text-white">Sign in</a>
      <a href="/signup" class="px-4 py-2 bg-white text-black text-sm font-medium">Get started</a>
    </div>
  </nav>

  <!-- Hero -->
  <section class="max-w-4xl mx-auto px-8 py-24 text-center">
    <h1 class="text-5xl font-bold text-white leading-tight mb-6">One-line hero headline</h1>
    <p class="text-xl text-zinc-400 mb-8 max-w-2xl mx-auto">Supporting subheadline — one or two sentences max.</p>
    <div class="flex gap-4 justify-center">
      <a href="/signup" class="px-6 py-3 bg-white text-black font-medium">Get started free</a>
      <a href="#features" class="px-6 py-3 bg-zinc-900 text-white border border-zinc-800">See how it works</a>
    </div>
  </section>

  <!-- Feature grid -->
  <section id="features" class="max-w-6xl mx-auto px-8 py-16">
    <div class="grid grid-cols-3 gap-6">
      <div class="bg-zinc-900 border border-zinc-800 p-6">
        <div class="text-2xl mb-3">⚡</div>
        <h3 class="text-white font-semibold mb-2">Feature title</h3>
        <p class="text-zinc-400 text-sm">Short description of this feature and why it matters.</p>
      </div>
      <!-- repeat for each feature -->
    </div>
  </section>
</body>
```

---

## Pattern 4: Modal-Anchored Flow (Multi-step in a Modal)

For flows that stay in a modal while content updates behind (payment, onboarding, confirmation):

```html
<!-- Step indicator at top of modal -->
<div class="flex items-center gap-2 mb-6">
  <span class="w-6 h-6 bg-white text-black text-xs font-bold flex items-center justify-center">1</span>
  <span class="flex-1 h-px bg-zinc-700"></span>
  <span class="w-6 h-6 bg-zinc-700 text-zinc-400 text-xs font-bold flex items-center justify-center">2</span>
  <span class="flex-1 h-px bg-zinc-800"></span>
  <span class="w-6 h-6 bg-zinc-800 text-zinc-600 text-xs font-bold flex items-center justify-center">3</span>
</div>

<!-- Step content changes based on current step -->
<div data-step="1"><!-- step 1 content --></div>
<div data-step="2" style="display:none"><!-- step 2 content --></div>
<div data-step="3" style="display:none"><!-- step 3 content --></div>

<!-- Navigation -->
<div class="flex justify-between mt-6">
  <button onclick="prevStep()" class="px-4 py-2 text-zinc-400 text-sm hover:text-white">Back</button>
  <button onclick="nextStep()" class="px-4 py-2 bg-white text-black text-sm font-medium">Next</button>
</div>
```
