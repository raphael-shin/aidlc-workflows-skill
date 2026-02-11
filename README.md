# AI-DLC Workflows Skill for Claude Code

A Claude Code plugin that brings [AI-DLC (AI-Driven Development Life Cycle)](https://github.com/awslabs/aidlc-workflows) into your development workflow.

## What is AI-DLC?

AI-DLC is an open-source software development methodology created by [AWS Labs](https://github.com/awslabs/aidlc-workflows). It provides a structured yet adaptive development lifecycle that AI coding assistants follow to guide projects from initial requirements through to working code.

Traditional software development methodologies (Waterfall, Agile, etc.) were designed for human teams. AI-DLC is designed specifically for AI-assisted development, where the AI acts as an experienced software architect that:

- **Analyzes your requirements** and asks clarifying questions when needed
- **Plans the optimal approach** based on complexity and risk
- **Adapts the process** -- skips unnecessary steps for simple changes, provides comprehensive coverage for complex projects
- **Documents everything** with a complete record of decisions and rationale
- **Maintains approval gates** -- never proceeds to the next stage without your explicit confirmation

The core principle is: **the workflow adapts to the work, not the other way around.** The AI intelligently assesses what stages are needed based on user intent clarity, existing codebase state, complexity and scope of change, and risk assessment.

## Three-Phase Adaptive Workflow

AI-DLC organizes development into three phases. Each phase contains multiple stages, and each stage is either **ALWAYS** executed or **CONDITIONAL** (only when it adds value).

```
                     User Request
                          |
                          v
    +-----------------------------------------+
    |     INCEPTION PHASE                     |
    |     Planning & Application Design       |
    |-----------------------------------------|
    | * Workspace Detection       (ALWAYS)    |
    | * Reverse Engineering       (COND)      |
    | * Requirements Analysis     (ALWAYS)    |
    | * User Stories              (COND)      |
    | * Workflow Planning         (ALWAYS)    |
    | * Application Design        (COND)      |
    | * Units Generation          (COND)      |
    +-----------------------------------------+
                          |
                          v
    +-----------------------------------------+
    |     CONSTRUCTION PHASE                  |
    |     Design, Implementation & Test       |
    |-----------------------------------------|
    | * Per-Unit Loop (for each unit):        |
    |   - Functional Design       (COND)      |
    |   - NFR Requirements        (COND)      |
    |   - NFR Design              (COND)      |
    |   - Infrastructure Design   (COND)      |
    |   - Code Generation         (ALWAYS)    |
    | * Build and Test            (ALWAYS)    |
    +-----------------------------------------+
                          |
                          v
    +-----------------------------------------+
    |     OPERATIONS PHASE                    |
    |     Deploy & Run (Placeholder)          |
    +-----------------------------------------+
                          |
                          v
                      Complete
```

### Phase 1: INCEPTION -- *What* to build and *Why*

The Inception phase focuses on understanding the project context, gathering requirements, and planning the execution strategy.

| Stage | Condition | Description |
|-------|-----------|-------------|
| **Workspace Detection** | ALWAYS | Scans the workspace to determine if this is a greenfield (new) or brownfield (existing) project |
| **Reverse Engineering** | CONDITIONAL | Analyzes existing codebase -- architecture, APIs, dependencies (brownfield only) |
| **Requirements Analysis** | ALWAYS | Gathers and validates requirements with adaptive depth (minimal/standard/comprehensive) |
| **User Stories** | CONDITIONAL | Creates user personas and stories when user-facing features are involved |
| **Workflow Planning** | ALWAYS | Creates the execution plan showing which stages will run and why |
| **Application Design** | CONDITIONAL | High-level component identification and service layer design for new components |
| **Units Generation** | CONDITIONAL | Decomposes complex systems into independent units of work |

### Phase 2: CONSTRUCTION -- *How* to build it

The Construction phase designs, implements, and tests each unit of work. For projects with multiple units, each unit goes through the full design-to-code loop before moving to the next.

**Per-Unit Loop** (repeats for each unit of work):

| Stage | Condition | Description |
|-------|-----------|-------------|
| **Functional Design** | CONDITIONAL | Detailed business logic and data model design |
| **NFR Requirements** | CONDITIONAL | Performance, security, scalability requirements and tech stack selection |
| **NFR Design** | CONDITIONAL | Incorporates non-functional requirement patterns into the design |
| **Infrastructure Design** | CONDITIONAL | Maps design to actual infrastructure services and deployment architecture |
| **Code Generation** | ALWAYS | Two-part process: (1) Planning with detailed steps, (2) Generation of code, tests, and artifacts |

**After all units are complete:**

| Stage | Condition | Description |
|-------|-----------|-------------|
| **Build and Test** | ALWAYS | Comprehensive build instructions, unit tests, integration tests, and performance tests |

### Phase 3: OPERATIONS -- *Deploy* and *Run* (Future)

The Operations phase is currently a placeholder for future expansion. It will eventually include deployment planning, monitoring setup, incident response procedures, and maintenance workflows. All build and test activities are currently handled in the Construction phase.

### Adaptive Execution in Practice

Not every stage runs for every project. AI-DLC evaluates each stage independently:

| Project Type | Stages Executed |
|-------------|-----------------|
| Simple bug fix | Workspace Detection, Requirements Analysis, Code Generation, Build & Test |
| New feature in existing project | Full Inception + selective Construction stages per unit |
| New application from scratch | Full Inception (all stages) + full Construction + all per-unit design stages |

The depth of each stage also adapts:
- **Minimal** -- Simple, clear request with low risk
- **Standard** -- Normal complexity with moderate requirements
- **Comprehensive** -- Complex, high-risk projects needing detailed treatment

## Installation

### Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI installed
- Git

### Method 1: Plugin Install (Recommended)

The `/plugin` command allows you to install and manage this skill directly within Claude Code.

**Step 1.** Add this repository as a plugin marketplace:

```
/plugin marketplace add raphael-shin/aidlc-workflows-skill
```

Or from a local clone:

```
/plugin marketplace add /path/to/aidlc-workflows-skill
```

**Step 2.** Install the plugin:

```
/plugin install aidlc-workflow
```

**Step 3.** Verify the installation:

```
/plugin list
```

You should see `aidlc-workflow` in the installed plugins list.

**Updating:**

```
/plugin update aidlc-workflow
```

### Method 2: Install Script

Clone the repository and run the interactive installer:

```bash
git clone https://github.com/raphael-shin/aidlc-workflows-skill.git
cd aidlc-workflows-skill
bash install.sh
```

The installer provides three options:

1. **Plugin marketplace** -- Same as Method 1, automated via script
2. **Global skills** -- Copies to `~/.claude/skills/aidlc` (available across all projects)
3. **Local skills** -- Copies to `./.claude/skills/aidlc` (current project only)

### Method 3: Manual Copy

Copy the skill files directly to your Claude Code skills directory.

**Global (all projects):**

```bash
mkdir -p ~/.claude/skills
cp -R plugins/aidlc-workflow/skills/aidlc ~/.claude/skills/aidlc
```

**Local (current project only):**

```bash
mkdir -p .claude/skills
cp -R plugins/aidlc-workflow/skills/aidlc .claude/skills/aidlc
```

## Usage

Once installed, start the AI-DLC workflow in Claude Code:

```
/aidlc-workflow:aidlc Build a REST API with user authentication
```

Or if installed manually (Method 2/3):

```
/aidlc Build a REST API with user authentication
```

You can also trigger the workflow with natural language phrases like "Using AI-DLC", "Start AI-DLC", or "AI-DLC로".

### Session Continuity

AI-DLC tracks workflow state in `aidlc-docs/aidlc-state.md`. If a session is interrupted, starting a new session automatically detects the previous state and offers to resume where you left off.

### Output Structure

All documentation produced by the workflow is stored in `aidlc-docs/`:

```
aidlc-docs/
├── inception/           # Requirements, plans, design artifacts
├── construction/        # Per-unit designs and code plans
├── operations/          # Future deployment artifacts
├── aidlc-state.md       # Workflow state tracking
└── audit.md             # Complete interaction audit trail
```

Application code is generated in the workspace root, not inside `aidlc-docs/`.

## Updating

### Quick Update (recommended for manual installs)

If you installed via Method 2 or 3, run this to sync upstream rules and update your installation in one step:

```bash
bash install.sh --update
```

This will:
1. Pull the latest rules from [awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)
2. Re-copy updated files to all detected installation locations

### Plugin Update

If you installed via the plugin marketplace:

```
/plugin update aidlc-workflow
```

### Syncing Upstream Rules Only

To sync upstream rules without re-installing:

```bash
bash plugins/aidlc-workflow/scripts/sync-rules.sh
```

This script clones or updates the upstream repository and copies the rule files into `plugins/aidlc-workflow/skills/aidlc/references/`, rewriting internal cross-reference paths for Claude Code compatibility.

## Project Structure

```
aidlc-workflows-skill/
├── README.md
├── install.sh                          # Interactive installer
└── plugins/
    └── aidlc-workflow/
        ├── .claude-plugin/
        │   └── plugin.json             # Plugin metadata
        ├── scripts/
        │   └── sync-rules.sh           # Upstream rule sync script
        └── skills/
            └── aidlc/
                ├── SKILL.md            # Main skill definition
                └── references/         # Rule documentation (26 files)
                    ├── core-workflow.md
                    ├── common/         # Shared rules (11 files)
                    ├── inception/      # Inception phase rules (7 files)
                    ├── construction/   # Construction phase rules (6 files)
                    └── operations/     # Operations phase rules (1 file)
```

## License

MIT-0 -- See [awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows) for the original license.
