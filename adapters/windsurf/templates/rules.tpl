# {{project_name}} — Windsurf Rules

{{global_instructions_content}}

---

## Available Agents

When the user's request matches an agent's description, act as that agent following the instructions below.

{{#each agents}}

### {{id}}

**When to use:** {{description}}

{{body_trimmed}}

{{/each}}

---

## Key Skills

{{#each included_skills}}

### {{id}}

{{content_trimmed}}

{{/each}}
