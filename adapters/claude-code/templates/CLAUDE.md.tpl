# {{project_name}} — Claude Code Instructions

Read this file on every session.

{{global_instructions_content}}

---

## Stack

{{stack_section}}

---

## Project Structure

{{structure_section}}

---

## Skills

The following skills are available as slash commands:

{{#each skills}}
- `/skill-{{id}}` — {{description}}
{{/each}}

---

## Agents

The following agents are available as slash commands:

{{#each agents}}
- `/{{id}}` — {{description}}
{{/each}}
