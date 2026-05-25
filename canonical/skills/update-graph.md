---
id: update-graph
version: "1.0"
description: "Rebuild the graphify knowledge graph after a git commit. Runs the full AST extraction pipeline and writes updated graph.json + GRAPH_REPORT.md. Use after every successful git commit to keep the graph current."
portable: true
token_estimate: 800
---

# Update Graph

Rebuilds the project knowledge graph after code changes.

---

## When to Run

- After every successful `git commit`
- After a large refactor or file reorganization
- When you notice `graphify-out/graph.json` is stale (older than recent commits)

---

## Command

```bash
# From the project root
python3.12 -m graphify.watch --once {{PROJECT_ROOT}}
```

Replace `{{PROJECT_ROOT}}` with the absolute path to your project root, or `.` if already in the project directory.

---

## Outputs

| File | Contents |
|---|---|
| `graphify-out/graph.json` | Full AST-derived knowledge graph (nodes + edges) |
| `graphify-out/GRAPH_REPORT.md` | Human-readable summary: god nodes, communities, coupling hot spots |
| `graphify-out/cache/` | Incremental build cache (do not edit manually) |

---

## What the Graph Tracks

- All source files and their exported symbols (functions, classes, types)
- Import relationships (who imports what from where)
- Community clusters (groups of tightly coupled files)
- God nodes (files with high betweenness centrality — high blast radius if changed)

---

## Reading the Graph Before a Change

Before editing files that appear in `GRAPH_REPORT.md` as god nodes:

1. Check `graphify-out/GRAPH_REPORT.md` — is the file you're changing a god node?
2. If yes: changes have **high blast radius** — verify all callers
3. Use `mcp_graphify_get_neighbors(node_id)` to find all direct dependents
4. Use `mcp_graphify_shortest_path(from, to)` to trace blast radius across communities

---

## Excluding Directories

To exclude a directory from the next build, add it to `.graphifyignore` (one path per line):

```
node_modules/
dist/
graphify-out/
.git/
```

---

## Verification After Rebuild

After running, confirm the graph is fresh:

```bash
# Check the graph was written
ls -la graphify-out/graph.json

# Check it includes your latest files
grep -c "\"file\":" graphify-out/graph.json
```
