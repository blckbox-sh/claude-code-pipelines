# /full-cycle

Run a complete plan -> build -> test -> review cycle using the full development agent pipeline.

## What This Does

This is your end-to-end development workflow, orchestrated by 13 specialized agents across 8 phases.

### Phase 0: Planning
1. Create task in projects/inbox/ with TASK_TEMPLATE.md
2. Define acceptance criteria
3. Estimate scope
4. Get your approval before proceeding

### Phase 1: Architecture (Senior Architect)
1. Analyze the codebase and task requirements
2. Identify architectural implications
3. Write guidance for each Phase 2 specialist
4. Define the technical direction

### Phase 2: Specialist Analysis (8 agents, parallel)
The following specialists analyze the codebase in parallel:
- **Refactor Dev** - Code quality, DRY violations, dead code
- **UI/UX Dev** - Component patterns, accessibility, design consistency
- **Security Auditor** - Auth, input validation, OWASP risks
- **QA Engineer** - Test coverage, edge cases, test quality
- **Performance Engineer** - Bundle size, queries, caching
- **Data Engineer** - Schema design, migrations, data integrity
- **Product Innovator** - Feature gaps, UX improvements, quick wins
- **Dashboard Analyst** - Data presentation, information hierarchy, KPIs

Each reads the Phase 1 report and writes their own findings report.

### Phase 3: Consolidation (Project Manager)
1. Read ALL Phase 2 reports
2. Deduplicate overlapping findings
3. Prioritize into sprint plan (Sprint 1: foundation, Sprint 2: features)
4. Record pipeline metrics

### Phase 3.5: Plan Evaluation (Architect cross-evaluation)
1. Architect re-reads the PM's consolidated plan
2. Checks against Phase 1 vision
3. Identifies gaps, risks, or misaligned priorities
4. Verdict: STRONG / ADJUST / REWRITE
5. User receives plan + evaluation for approval

### USER APPROVAL GATE
The pipeline pauses here. You review the sprint plan and evaluation, then approve or request changes.

### Phase 4: DevOps Check (DevOps Engineer)
1. Validate build pipeline
2. Check deployment readiness
3. Identify blocking infrastructure issues
4. Write deploy instructions

### Phase 5: Execution (Senior Executor)
1. Execute sprint plan item by item
2. Write checkpoints per completed item
3. Run tests after each change
4. Self-fix bugs found during execution
5. Escalate after 3+ surprises

### Phase 5.5: Code Review (Senior Code Reviewer)
1. Review all changes against acceptance criteria
2. Check code quality, test coverage, security
3. Verdict: GO / CONDITIONAL GO / NO-GO

### Phase 6: Learn
1. Each agent updates their learnings file
2. New patterns are stored as structured JSON
3. Existing learnings get confidence adjustments
4. Shared learnings are updated

## How to Use

Type: /full-cycle [project description]

Example: /full-cycle Add user authentication with role-based access control

## Ring Mode (optional)

Use `--ring` for iterative tasks where the first implementation likely needs feedback:

```
/full-cycle --ring [project description]
```

### What Ring Mode Does

Instead of the linear flow (Phase 5 -> 5.5 -> done), it starts an iteration loop:

```
Executor (build) -> Code Reviewer (check) -> [GO? -> done]
                                           -> [FIX? -> back to Executor with feedback]
```

**Rules:**
- Maximum 3 iterations. After 3 rounds without GO verdict: escalate to user
- Each iteration builds on the previous - the executor receives concrete FIX instructions from the reviewer
- The reviewer writes a `ring-feedback.md` with per-item instructions on FIX
- Iteration counter is tracked: `[RING 1/3]`, `[RING 2/3]`, `[RING 3/3]`

### When to Use Ring Mode
- Complex architecture choices where the first attempt needs feedback
- Features with many edge cases that are discovered iteratively
- Refactoring tasks where impact only becomes clear after implementation

### When NOT to Use
- Standard pipeline runs (linear works fine)
- Small fixes or mechanical changes
- Tasks where scope is clear and well-defined

## Approval Gates
- After planning: "Ready to implement?"
- After Phase 3.5: "Approve this sprint plan?"
- After review: "Ready to ship?"

## What This Command Ensures
- Nothing ships without review
- All work is documented
- Lessons are captured
- Clean task lifecycle

## Pipeline Metrics

After each pipeline run, metrics are automatically tracked. The PM fills this in during consolidation (Phase 3). Over time this provides insight into:
- Which agents add the most unique value
- How the deduplication ratio develops
- Which project types generate more/fewer findings

View metrics via: `./scripts/learnings-query.sh --stats`

## Learnings Consolidation

After Phase 6 (LEARN) you can optionally run a consolidation:

```bash
./scripts/learnings-consolidate.sh
```

This finds duplicates, marks outdated learnings, and reports top patterns per domain. Run this periodically or after intensive pipeline runs.
