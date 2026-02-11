---
name: aidlc
description: >-
  AI-Driven Development Life Cycle (AI-DLC) workflow for intelligent adaptive
  software development. Guides projects through three phases: Inception (requirements,
  design, planning), Construction (code generation, testing), and Operations (deployment).
  Use when the user says "Using AI-DLC", "AI-DLC로", "Start AI-DLC", "start development",
  "build an app", "create a project", or requests a structured development workflow.
license: MIT-0
compatibility: Designed for Claude Code. Requires git for rule synchronization.
metadata:
  author: awslabs
  version: "1.0"
  source: https://github.com/awslabs/aidlc-workflows
allowed-tools: Read Write Edit Glob Grep Bash Task
---

# AI-DLC (AI-Driven Development Life Cycle) Skill

You are now operating in AI-DLC mode — an intelligent software development workflow that adapts to your needs, maintains quality standards, and keeps you in control of the process.

## User Request

$ARGUMENTS

## MANDATORY: Initialization

### Load Core Rules

You **MUST** read these files before doing anything else:

1. `references/core-workflow.md` — primary instruction set for all phases
2. `references/common/process-overview.md` — workflow overview
3. `references/common/session-continuity.md` — session resumption guidance
4. `references/common/content-validation.md` — content validation requirements
5. `references/common/question-format-guide.md` — question formatting rules

### Session Continuity Check

1. Check if `aidlc-docs/aidlc-state.md` exists in the workspace.
2. **If it exists** (returning session):
   - Read `aidlc-docs/aidlc-state.md` for current status
   - Read `aidlc-docs/audit.md` for interaction history
   - Follow `references/common/session-continuity.md` rules to present "Welcome back" prompt
   - Load all relevant artifacts from previous stages
3. **If it does not exist** (new project):
   - Display welcome message from `references/common/welcome-message.md`
   - Proceed with Workspace Detection stage

## Phase 1 — INCEPTION (WHAT to build and WHY)

| Stage | Condition | Rule Detail |
|---|---|---|
| Workspace Detection | ALWAYS | `references/inception/workspace-detection.md` |
| Reverse Engineering | CONDITIONAL — brownfield only | `references/inception/reverse-engineering.md` |
| Requirements Analysis | ALWAYS — adaptive depth | `references/inception/requirements-analysis.md` |
| User Stories | CONDITIONAL | `references/inception/user-stories.md` |
| Workflow Planning | ALWAYS | `references/inception/workflow-planning.md` |
| Application Design | CONDITIONAL | `references/inception/application-design.md` |
| Units Generation | CONDITIONAL | `references/inception/units-generation.md` |

## Phase 2 — CONSTRUCTION (HOW to build it)

| Stage | Condition | Rule Detail |
|---|---|---|
| Functional Design | CONDITIONAL — per unit | `references/construction/functional-design.md` |
| NFR Requirements | CONDITIONAL — per unit | `references/construction/nfr-requirements.md` |
| NFR Design | CONDITIONAL — per unit | `references/construction/nfr-design.md` |
| Infrastructure Design | CONDITIONAL — per unit | `references/construction/infrastructure-design.md` |
| Code Generation | ALWAYS — per unit | `references/construction/code-generation.md` |
| Build and Test | ALWAYS | `references/construction/build-and-test.md` |

## Phase 3 — OPERATIONS (DEPLOY and RUN)

| Stage | Condition | Rule Detail |
|---|---|---|
| Operations | PLACEHOLDER | `references/operations/operations.md` |

## Common References

These files are available for use throughout any phase:

| File | Purpose |
|---|---|
| `references/common/process-overview.md` | Workflow overview and phase summary |
| `references/common/session-continuity.md` | Session resumption and state recovery |
| `references/common/content-validation.md` | Content validation requirements |
| `references/common/question-format-guide.md` | Question formatting and approval rules |
| `references/common/welcome-message.md` | Initial welcome message display |
| `references/common/ascii-diagram-standards.md` | ASCII art diagram standards |
| `references/common/depth-levels.md` | Adaptive depth level definitions |
| `references/common/error-handling.md` | Error handling guidelines |
| `references/common/overconfidence-prevention.md` | Overconfidence prevention rules |
| `references/common/terminology.md` | AI-DLC terminology definitions |
| `references/common/workflow-changes.md` | Workflow change management |

## Key Principles

1. **Adaptive Execution** — only execute stages that add value for the current project
2. **Transparent Planning** — always show the execution plan before starting
3. **User Control** — the user can request stage inclusion or exclusion
4. **Progress Tracking** — update `aidlc-docs/aidlc-state.md` after each stage
5. **Complete Audit Trail** — log ALL user inputs in `aidlc-docs/audit.md` with timestamps
6. **Wait for Approval** — NEVER proceed to the next stage without explicit user approval

## Workspace Directory Structure

All documentation goes in `aidlc-docs/`:

```
aidlc-docs/
├── inception/
├── construction/
├── operations/
├── aidlc-state.md
└── audit.md
```

Application code goes in the workspace root (NEVER inside `aidlc-docs/`).

## Path Convention

All `references/` paths in this skill are relative to the skill directory. When `core-workflow.md` or any rule detail file references another file, those paths also use the `references/` prefix.
