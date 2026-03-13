# GSD → OpenClaw Command Map

## Full Command Reference

| GSD Command | Workflow File | gsd-tools init | Sub-agents | OpenClaw Feasibility |
|-------------|--------------|----------------|------------|---------------------|
| `/gsd:new-project` | `new-project.md` | `init new-project` | 4 (researcher) + 1 (synthesizer) + 1 (roadmapper) | ✅ Full |
| `/gsd:map-codebase` | `map-codebase.md` | `init map-codebase` | 7 parallel mappers | ✅ Full |
| `/gsd:new-milestone` | `new-milestone.md` | `init new-milestone` | Same as new-project | ✅ Full |
| `/gsd:discuss-phase N` | `discuss-phase.md` | — | 0 (conversational) | ✅ Full |
| `/gsd:research-phase N` | `research-phase.md` | `init research-phase N` | 1 researcher | ✅ Full |
| `/gsd:list-phase-assumptions N` | `list-phase-assumptions.md` | — | 0 (analysis) | ✅ Full |
| `/gsd:plan-phase N` | `plan-phase.md` | `init execute-phase N` | 1 planner + 1 checker | ✅ Full |
| `/gsd:execute-phase N` | `execute-phase.md` | `init execute-phase N` | 1+ executors per wave | ✅ Full |
| `/gsd:execute-plan` | `execute-plan.md` | `init execute-phase N` | 1 executor | ✅ Full |
| `/gsd:quick` | `quick.md` | `init quick` | 1 planner + 1 executor | ✅ Full |
| `/gsd:progress` | `progress.md` | — | 0 (reads STATE.md) | ✅ Full |
| `/gsd:resume-work` | `resume-project.md` | — | 0 (reads STATE.md) | ✅ Full |
| `/gsd:pause-work` | `pause-work.md` | — | 0 (writes state) | ✅ Full |
| `/gsd:verify-work N` | `verify-work.md` | — | 1-3 verifiers | ✅ Full |
| `/gsd:add-phase` | `add-phase.md` | — | 0 (file edit) | ✅ Full |
| `/gsd:insert-phase` | `insert-phase.md` | — | 0 (file edit) | ✅ Full |
| `/gsd:remove-phase` | `remove-phase.md` | — | 0 (file edit) | ✅ Full |
| `/gsd:complete-milestone` | `complete-milestone.md` | — | 0 (archive) | ✅ Full |
| `/gsd:audit-milestone` | `audit-milestone.md` | — | 1 integration checker | ✅ Full |
| `/gsd:plan-milestone-gaps` | `plan-milestone-gaps.md` | — | 0 (analysis) | ✅ Full |
| `/gsd:add-todo` | `add-todo.md` | — | 0 (file write) | ✅ Full |
| `/gsd:check-todos` | `check-todos.md` | — | 0 (list/select) | ✅ Full |
| `/gsd:debug` | `diagnose-issues.md` | — | 1 investigator | ✅ Full |
| `/gsd:settings` | `settings.md` | — | 0 (config edit) | ✅ Full |
| `/gsd:set-profile` | `set-profile.md` | — | 0 (config edit) | ✅ Full |
| `/gsd:cleanup` | `cleanup.md` | — | 0 (file ops) | ✅ Full |
| `/gsd:health` | `health.md` | — | 0 (analysis) | ✅ Full |
| `/gsd:update` | `update.md` | — | 0 (npx) | ✅ Full |

## Execution Pattern

For any GSD command:

```
1. cd /path/to/project
2. Run: node ~/.claude/get-shit-done/bin/gsd-tools.cjs init <workflow> [args]
3. Read: ~/.claude/get-shit-done/workflows/<workflow>.md
4. Follow steps, replacing Task() with sessions_spawn()
5. Write output artifacts to .planning/
```

## Sub-agent Prompt Template

When a GSD workflow calls `Task()`, use:

```
sessions_spawn(
    task="""
    [ROLE from workflow]
    
    Working directory: /path/to/project
    Read .planning/STATE.md first for project context.
    Read .planning/config.json for workflow settings.
    
    [SPECIFIC TASK from workflow step]
    
    Write output to: [PATH from workflow]
    """,
    mode="run",
    model="opus",  # adjust per GSD profile
    cwd="/path/to/project"
)
```

## Model Profile Mapping

| GSD Profile | GSD Role | GSD Model | OpenClaw Model |
|------------|----------|-----------|----------------|
| quality | All roles | opus | `anthropic/claude-opus-4-6` |
| balanced | Planner | opus | `anthropic/claude-opus-4-6` |
| balanced | Executor | sonnet | default (sonnet 4.6) |
| balanced | Verifier | sonnet | default (sonnet 4.6) |
| budget | Writer | sonnet | default (sonnet 4.6) |
| budget | Research | haiku | `anthropic/claude-haiku-3-5` |
