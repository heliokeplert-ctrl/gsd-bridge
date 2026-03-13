---
name: gsd-bridge
description: Bridge GSD (Get Shit Done) project management framework to OpenClaw. Use when managing software projects with structured phases, milestones, and execution plans. Triggers on "gsd", "get shit done", "project planning", "map codebase", "plan phase", "execute phase", "milestone", "gsd:new-project", "gsd:quick", or when user asks for structured project management workflows. Requires GSD installed at ~/.claude/get-shit-done/ (npx get-shit-done-cc@latest).
---

# GSD Bridge for OpenClaw

Bridge the [GSD](https://github.com/gsd-build/get-shit-done) (Get Shit Done) project management framework to OpenClaw environments. GSD is designed for Claude Code CLI but its workflows, tooling, and `.planning/` structure work in OpenClaw with adapter patterns.

## Prerequisites

GSD must be installed: `npx get-shit-done-cc@latest`
Location: `~/.claude/get-shit-done/` (workflows, templates, references, bin)

Verify: `cat ~/.claude/get-shit-done/VERSION`

## Architecture

GSD has three layers:
1. **`gsd-tools.cjs`** — Node CLI for init, state, config, slug generation, verification
2. **`workflows/*.md`** — Markdown execution instructions (30+ commands)
3. **`.planning/`** — Project artifacts (PROJECT.md, ROADMAP.md, STATE.md, phases/)

In Claude Code, `Task()` spawns sub-agents. In OpenClaw, use `sessions_spawn` instead.

## Command Reference

See `references/command-map.md` for the full GSD → OpenClaw command mapping.

## Core Workflow

### 1. Initialize Project

For new projects:
```bash
cd /path/to/project
node ~/.claude/get-shit-done/bin/gsd-tools.cjs init new-project
```
Then read `~/.claude/get-shit-done/workflows/new-project.md` and follow steps.

For existing codebases (brownfield), map first:
```bash
node ~/.claude/get-shit-done/bin/gsd-tools.cjs init map-codebase
```
Then read `~/.claude/get-shit-done/workflows/map-codebase.md`.

### 2. Plan Phase
```bash
node ~/.claude/get-shit-done/bin/gsd-tools.cjs init execute-phase "1"
```
Read `~/.claude/get-shit-done/workflows/plan-phase.md` and follow steps.

### 3. Execute Phase
```bash
node ~/.claude/get-shit-done/bin/gsd-tools.cjs init execute-phase "1"
```
Read `~/.claude/get-shit-done/workflows/execute-phase.md`.

For each plan, spawn a sub-agent:
```
sessions_spawn(task="Execute plan per .planning/phases/XX/XX-YY-PLAN.md. Read STATE.md first.", mode="run")
```

### 4. Verify
Read `~/.claude/get-shit-done/workflows/verify-work.md`.

### 5. Quick Tasks
For small ad-hoc work that doesn't need full phase planning:
```bash
node ~/.claude/get-shit-done/bin/gsd-tools.cjs init quick
```
Read `~/.claude/get-shit-done/workflows/quick.md`.

## Adapter Patterns

### Task() → sessions_spawn

GSD workflows use `Task(prompt, model)`. Replace with:

```python
sessions_spawn(
    task="<prompt from workflow>",
    mode="run",
    model="opus",  # or per GSD config: quality/balanced/budget
    cwd="/path/to/project"
)
```

### Model Profiles

GSD has 3 profiles configured in `.planning/config.json`:
- **quality**: Opus everywhere
- **balanced**: Opus for planning, Sonnet for execution (default)
- **budget**: Sonnet for writing, Haiku for research

Map to OpenClaw models:
- Opus → `anthropic/claude-opus-4-6`
- Sonnet → `anthropic/claude-sonnet-4-6` (default)

### Parallelization

GSD groups plans into "waves" — plans in the same wave can run in parallel.
In OpenClaw: spawn multiple `sessions_spawn` calls for same-wave plans, wait for all to complete.

### Checkpoints

GSD workflows have checkpoint types: `human-verify`, `decision`, `quality-gate`.
In OpenClaw: present checkpoint to user via Discord message with components (buttons).

## File Structure

```
project/
└── .planning/
    ├── PROJECT.md          # Vision and scope
    ├── ROADMAP.md          # Phase breakdown
    ├── STATE.md            # Project memory (survives context resets)
    ├── REQUIREMENTS.md     # Scoped requirements (REQ-IDs)
    ├── config.json         # Workflow settings
    ├── codebase/           # 7 analysis docs (brownfield)
    ├── research/           # Domain research
    ├── phases/             # Phase plans and summaries
    │   └── 01-name/
    │       ├── 01-01-PLAN.md
    │       └── 01-01-SUMMARY.md
    ├── quick/              # Quick task plans
    ├── todos/              # Captured ideas
    │   ├── pending/
    │   └── done/
    └── debug/              # Debug sessions
```

## When to Use GSD vs Ad-Hoc

| Scenario | Use GSD | Use Ad-Hoc |
|----------|---------|------------|
| New feature with 3+ days work | ✅ | |
| Bug fix < 1 hour | | ✅ |
| Major refactor | ✅ | |
| One-off script | | ✅ |
| Multi-phase project | ✅ | |
| Quick config change | | ✅ (or `/gsd:quick`) |

## Key gsd-tools.cjs Commands

```bash
# Initialize workflow context
node ~/.claude/get-shit-done/bin/gsd-tools.cjs init <workflow> [args]

# State management
node ~/.claude/get-shit-done/bin/gsd-tools.cjs state [--cwd path]

# Find phase directory
node ~/.claude/get-shit-done/bin/gsd-tools.cjs find-phase <number>

# Phase plan index
node ~/.claude/get-shit-done/bin/gsd-tools.cjs phase-plan-index <number>

# Config
node ~/.claude/get-shit-done/bin/gsd-tools.cjs config-get <key>
node ~/.claude/get-shit-done/bin/gsd-tools.cjs config-set <key> <value>

# Generate URL-safe slug
node ~/.claude/get-shit-done/bin/gsd-tools.cjs generate-slug "Phase Name"

# Verify summary
node ~/.claude/get-shit-done/bin/gsd-tools.cjs verify-summary <path>

# Git commit with GSD convention
node ~/.claude/get-shit-done/bin/gsd-tools.cjs commit "message"
```
