# Architecture

Deep dive into how Claude Code Pipelines work.

## Two Parallel Pipelines

The system provides two independent pipelines that can also collaborate:

```
Dev Pipeline                          Design Pipeline
============                          ===============
Senior Architect                      Creative Director
8 Specialist Analysts (parallel)      11 Design Specialists (selective, parallel)
Senior Project Manager                Art Director
Senior Architect (cross-eval)         Creative Director (cross-eval)
--- USER APPROVAL ---                 --- USER APPROVAL ---
Senior DevOps Engineer                Production Manager
Senior Executor                       Design Executor
Senior Code Reviewer                  Design Reviewer
```

**Collaboration point**: Design pipeline output (tokens, specs, wireframes) can feed directly into the dev pipeline as input. Handoff happens via `docs/design-dev-handoff/`.

## Pipeline Tiers

Both pipelines support three tiers that control depth and tool availability:

| Tier | Agents | External Tools | Time | Use Case |
|------|--------|----------------|------|----------|
| Light (`--light`) | 3 (dev) / CD+2+AD (design) | None | ~15 min | Daily quick checks |
| Standard (default) | 8 (dev) / Selected (design) | insecure-defaults, semgrep, supply-chain, diff-review | ~45 min | Weekly runs |
| Deep (`--deep`) | 8+ (dev) / All 11 (design) | All standard + codeql + second-opinion | ~90 min | Monthly audits |

Agents automatically adjust their scan depth based on the active tier. See individual agent configurations for tier-specific behavior.

## Execution Modes

Three modes control how Phase 5 (Execution) and Phase 5.5 (Review) interact:

| Mode | Flow | Max Iterations | Default In |
|------|------|----------------|------------|
| Linear | Executor -> Reviewer -> done | 1 | Light, Standard |
| Ring (`--ring`) | Executor <-> Reviewer loop | 3 | Deep |
| Ralph (`--ralph`) | Self-referential loop | 10 | Manual |

See [Execution Modes](EXECUTION-MODES.md) for detailed documentation.

## Phase Structure

### Phase 1: Direction Setting

A senior role (Architect or Creative Director) analyzes the task and writes targeted guidance for each Phase 2 specialist. This prevents agents from overlapping and ensures each specialist focuses on their domain.

**Output**: A single report with per-specialist sections.

### Phase 2: Parallel Specialist Analysis

Multiple specialists analyze the codebase or design brief simultaneously. Each reads:
1. The Phase 1 report (specifically their section)
2. Their own learnings from previous runs
3. The shared findings file (if other agents have already written critical findings)

**Shared Findings Protocol**: When a Phase 2 agent discovers something CRITICAL or HIGH severity, they immediately write it to `phase-2-shared-findings.md`. Other agents read this file before starting their analysis. This enables cross-pollination without sequential execution.

**External Tools (Standard + Deep tiers)**: Some Phase 2 agents run external security tools and include their findings in dedicated report sections. The Security Auditor runs insecure-defaults and semgrep. The Data Engineer runs supply-chain-risk-auditor.

**Output**: One report per specialist.

### Phase 3: Consolidation

The PM (or Art Director for design) reads ALL Phase 2 reports plus Phase 1 and:
1. Deduplicates overlapping findings (common: 20-40% overlap)
2. Resolves conflicts using the conflict resolution matrix
3. Prioritizes into a sprint plan (typically 2 sprints: foundation then features)
4. Consolidates SARIF/external tool findings from Phase 2 reports (standard + deep tiers)
5. Records pipeline metrics (agent value, deduplication ratio, tier, execution mode)

**Output**: A consolidated sprint plan with concrete, actionable items.

### Phase 3.5: Cross-Evaluation

The Phase 1 leader re-reads everything and evaluates the PM's plan against their original vision:
- Are architectural decisions honored?
- Are there gaps the PM missed?
- Is the prioritization sound?

**Verdict**: STRONG (proceed) / ADJUST (minor changes needed) / REWRITE (major issues).

**Output**: An evaluation report with the verdict and specific feedback.

### User Approval Gate

The pipeline pauses. The user receives:
1. The consolidated sprint plan (Phase 3)
2. The cross-evaluation (Phase 3.5)

The user approves, requests changes, or rejects.

### Phase 4: Infrastructure Check

DevOps (or Production Manager) validates:
- Build pipeline status
- Deployment readiness
- Blocking infrastructure issues
- Any hard stops that would prevent execution

**Output**: A readiness report with blocking/non-blocking issues.

### Phase 5: Execution

The Executor implements the sprint plan item by item:
1. Reads Phase 1 (architecture), Phase 3 (plan), Phase 3.5 (evaluation), Phase 4 (blockers)
2. Executes each item with verification
3. Writes a checkpoint after each item
4. Self-fixes bugs found during execution (documented)
5. Escalates after 3+ unexpected findings

**Checkpoint format**:
```
[CHECKPOINT item-number] status=DONE|FAILED|SKIPPED
- Done: [what was implemented]
- Tests: [GREEN/RED/SKIPPED + details]
- Surprises: [unexpected findings, 0 if all as planned]
- Files: [modified files]
```

**Output**: An execution report with per-item status.

### Phase 5.5: Quality Gate

The Code Reviewer (or Design Reviewer) reviews all changes:
- Against acceptance criteria
- Code quality / design integrity
- Test coverage / brand consistency
- Security / accessibility
- UI compliance against Web Interface Guidelines (for UI changes)

**External Tools (Standard + Deep tiers)**: The Code Reviewer runs diff-review on executor changes. In deep tier, codeql and second-opinion are also available.

**Verdict**: GO / CONDITIONAL GO / NO-GO.

**Output**: A review report with the verdict and specific issues.

### Phase 6: Learning Capture

Every agent that participated updates their learnings:
1. Markdown session log (human-readable narrative)
2. Structured JSON learnings (machine-queryable)
3. Shared learnings (cross-agent patterns)

## Data Flow Between Phases

```
Phase 1 Report
  |
  +--> Phase 2 Agent A Report ----+
  +--> Phase 2 Agent B Report ----+--> Phase 3 Consolidated Plan
  +--> Phase 2 Agent C Report ----+      |
  +--> Phase 2 Shared Findings ---+      +--> Phase 3.5 Evaluation
  |                                      |      |
  +--------------------------------------+      v
  |                                        USER APPROVAL
  |                                             |
  +---> Phase 4 Readiness Report <--------------+
  |         |
  +---------+--> Phase 5 Execution Report
                     |
                     v
                 Phase 5.5 Review Report
                     |
                     v
                 Phase 6 Learnings
```

**Reading rules per phase**:
- Phase 1: Reads nothing (starts fresh from codebase)
- Phase 2: Reads Phase 1 + shared findings
- Phase 3: Reads Phase 1 + ALL Phase 2
- Phase 3.5: Reads Phase 1 + ALL Phase 2 + Phase 3
- Phase 4: Reads Phase 1 + Phase 3 + Phase 3.5
- Phase 5: Reads Phase 1 + Phase 3 + Phase 3.5 + Phase 4
- Phase 5.5: Reads EVERYTHING

## Trail of Bits Integration

External security tools are integrated at specific phases and tiers:

```
Phase 2 (Analysis):
  Security Auditor --> insecure-defaults (standard+deep)
  Security Auditor --> semgrep (standard: important-only, deep: full)
  Data Engineer -----> supply-chain-risk-auditor (standard: top-20, deep: full)

Phase 3 (Consolidation):
  PM --> Extracts and deduplicates SARIF/external findings from Phase 2 reports

Phase 5.5 (Review):
  Code Reviewer --> diff-review (standard+deep)
  Code Reviewer --> codeql (deep only)
  Code Reviewer --> second-opinion on CRITICALs (deep only)
```

See [Trail of Bits Integration](TRAIL-OF-BITS.md) for full documentation.

## Ring Mode Mechanics

Ring Mode replaces the linear Phase 5 -> 5.5 -> done flow with an iteration loop:

```
                 +---------------------------+
                 |                           |
                 v                           |
Phase 5: Executor ----> Phase 5.5: Reviewer -+
(implement/fix)          |
                         |---> GO verdict: exit loop, done
                         |---> FIX verdict: write ring-feedback.md, loop back
```

### Ring Feedback Document

When the reviewer gives a FIX verdict, they write `ring-feedback.md`:

```markdown
# Ring Feedback [RING N/3]

## Overall Assessment
[Brief summary of what needs fixing]

## Per-Item Feedback

### Item 1: [name]
- Status: PASS / NEEDS FIX
- Issue: [what is wrong]
- Fix: [concrete instruction]

### Item 2: [name]
- Status: PASS / NEEDS FIX
- Issue: [what is wrong]
- Fix: [concrete instruction]
```

The Executor reads this and applies only the fixes, then the Reviewer checks again.

### Iteration Limits

- Maximum 3 iterations (configurable)
- After 3 rounds without GO: escalate to user with a summary of all 3 rounds
- Each round should address fewer issues (convergence expected)
- If issues increase between rounds, that itself is an escalation trigger

## Learning System Architecture

```
learnings/
  dev-pipeline/
    structured/           <- JSON files with machine-queryable learnings
      security.json
      architecture.json
      testing.json
      ...
    markdown/             <- Human-readable session logs per agent
      senior-architect.md
      senior-qa-engineer.md
      ...
  design-pipeline/
    structured/
    markdown/
```

### Confidence Tracking

Each learning has a confidence score (0.0 to 1.0):

| Event | Confidence Change |
|-------|-------------------|
| New learning discovered | Set to 0.5 |
| Successfully applied | +0.2 (max 1.0) |
| Failed application | -0.15 (min 0.0) |
| Below 0.3 + unused 90 days | Auto-deprecated |

### Query and Maintenance

Two scripts maintain the learning system:

- `learnings-query.sh`: Search, filter, and view statistics
- `learnings-consolidate.sh`: Find duplicates, mark outdated, generate health report

### Learning Lifecycle

```
Discovery --> Active (0.5) --> Proven (0.7-1.0) --> Mature (1.0, high uses)
                  |                                       |
                  v                                       v
              Failed (0.35) --> Deprecated (< 0.3)    Stable (maintained)
```

## Conflict Resolution

When Phase 2 agents produce conflicting recommendations, the PM resolves them using these rules:

| Domain | Winner | Rationale |
|--------|--------|-----------|
| Authentication and authorization | Security Auditor | Security cannot be compromised |
| Database schema and migrations | Data Engineer | Schema decisions have long-term impact |
| Performance timing and indexing | Performance Engineer | Measurable performance metrics |
| Quick wins and user-facing improvements | Product Innovator | User value prioritized |
| Data presentation and dashboards | Dashboard Analyst | Information hierarchy expertise |
| Speculative features | YAGNI principle | Do not build what is not needed |
| All other conflicts | PM arbitrates | PM has full context from all reports |

These rules are defined in `shared-framework.md` and can be customized per project.

## Report Locations

All reports live in `docs/pipeline-reports/` (dev) or `docs/design-pipeline-reports/` (design):

```
docs/pipeline-reports/
  phase-1-architect.md
  phase-2-refactor-dev.md
  phase-2-ui-ux-dev.md
  phase-2-security-auditor.md
  phase-2-qa-engineer.md
  phase-2-performance-engineer.md
  phase-2-data-engineer.md
  phase-2-product-innovator.md
  phase-2-dashboard-analyst.md
  phase-2-shared-findings.md
  phase-3-consolidated.md
  phase-3.5-plan-evaluation.md
  phase-4-devops.md
  phase-5-execution-report.md
  phase-5.5-code-review.md
```

Reports are ephemeral. After a pipeline run is complete and learnings are captured, reports can be archived or deleted. The learnings system preserves the durable knowledge.
