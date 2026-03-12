# /full-cycle

Run a complete plan -> build -> test -> review cycle using the full development agent pipeline.

## Pipeline Tiers

Three levels depending on goal and available time:

| Tier | Flag | Goal | Agents | Time |
|------|------|------|--------|------|
| Light | `--light` | Daily quick check | 3 | ~15 min |
| Standard | (default) | Weekly full run | 8 | ~45 min |
| Deep | `--deep` | Monthly deep audit | 8 + external | ~90 min |

### `/full-cycle --light` (Daily)

Fast pipeline for daily checks or small features.

**Phase 1: Architect** (abbreviated)
- Direction and scope only, no deep analysis
- Short guidance for the 3 selected agents

**Phase 2: Specialists** (3 agents, parallel)
- senior-security-auditor (CRITICAL findings only, no MEDIUM/LOW)
- senior-qa-engineer
- senior-refactor-dev

**Phase 3: PM Consolidation** (compact)
- Abbreviated report, no extensive deduplication
- Straight to sprint items

**Phase 3.5: SKIP** - No architect cross-evaluation

**USER APPROVAL**

**Phase 4: SKIP** - No DevOps

**Phase 5: Executor**

**Phase 5.5: Code Reviewer**

**Phase 6: LEARN** (compact)
- New learnings only, no consolidation

**No external tools** (no semgrep, codeql, supply-chain scans)

---

### `/full-cycle` (Standard, weekly)

Full pipeline, all agents.

**Phase 1: Architect**
- Full architecture analysis and guidance

**Phase 2: Specialists** (8 agents, parallel)
- senior-security-auditor (**+ insecure-defaults** + **semgrep** important-only mode)
- senior-qa-engineer
- senior-refactor-dev
- senior-ui-ux-dev
- senior-performance-engineer
- senior-data-engineer (**+ supply-chain-risk-auditor** lightweight: top-20 deps, skip devDeps)
- senior-product-innovator
- senior-dashboard-analyst

**Phase 3: PM Consolidation**
- Full deduplication and sprint planning

**Phase 3.5: Architect Cross-Evaluation**

**USER APPROVAL**

**Phase 4: DevOps**

**Phase 5: Executor**

**Phase 5.5: Code Reviewer** (**+ diff-review** as extra validation)

**Phase 6: LEARN**
- Full learning cycle with JSON updates

---

### `/full-cycle --deep` (Monthly)

Deep audit with external security tools.

**Phase 1: Architect**
- Full analysis + extra focus on architectural debt and security posture

**Phase 2: Specialists** (8 agents + external, parallel)
- senior-security-auditor (**+ insecure-defaults** + **semgrep** full mode)
- senior-qa-engineer
- senior-refactor-dev
- senior-ui-ux-dev
- senior-performance-engineer
- senior-data-engineer (**+ supply-chain-risk-auditor** full dependency audit incl. devDeps)
- senior-product-innovator
- senior-dashboard-analyst

**Phase 3: PM Consolidation**
- Extended report with external tool findings integrated

**Phase 3.5: Architect Cross-Evaluation**

**USER APPROVAL**

**Phase 4: DevOps**

**Phase 5: Executor**

**Phase 5.5: Code Reviewer** (**+ diff-review** + **codeql** scan if available)

**Phase 6: LEARN**
- Extended learnings consolidation
- `./scripts/learnings-consolidate.sh` automatically runs

**Ring mode default ON** (max 3 iterations)

---

## Execution Modes

Three modes for Phase 5 + 5.5:

| Mode | Flag | Use Case |
|------|------|----------|
| Linear | (default) | Standard sequential flow |
| Ring | `--ring` | Executor <-> Reviewer loop (max 3) |
| Ralph | `--ralph` | Self-referential loop until completion promise |

Modes are combinable with tiers: `/full-cycle --light --ring` or `/full-cycle --deep --ralph`

### Linear Mode (default)

Standard flow: Phase 5 (Executor) -> Phase 5.5 (Code Reviewer) -> done.

### Ring Mode (`--ring`)

Iterative loop between Executor and Code Reviewer:

```
Executor (build) -> Code Reviewer (check) -> [GO? -> done]
                                           -> [FIX? -> back to Executor with feedback]
```

**Rules:**
- Maximum 3 iterations. After 3 rounds without GO verdict: escalate to user
- Each iteration builds on the previous - the executor receives concrete FIX instructions from the reviewer
- The reviewer writes a `ring-feedback.md` with per-item instructions on FIX
- Iteration counter is tracked: `[RING 1/3]`, `[RING 2/3]`, `[RING 3/3]`

**When to use:**
- Complex architecture choices where the first attempt needs feedback
- Features with many edge cases that are discovered iteratively
- Refactoring tasks where impact only becomes clear after implementation

### Ralph Mode (`--ralph`)

Self-referential loop that keeps iterating until a completion promise is met. Replaces Phase 5 + 5.5 with a Ralph Loop.

```
/ralph-loop [executor task] --completion-promise 'ALL TESTS PASSING AND CODE REVIEWED' --max-iterations 10
```

**When to use:**
- Stubborn bugs where multiple iterations are needed
- Complex refactors where scope becomes clear during execution
- Tasks where "keep hammering until it works" is the right approach

**Rules:**
- Max 10 iterations (configurable)
- Completion promise must be measurable (tests passing, no errors, etc.)
- If max iterations reached without completion: escalate to user with report

---

## Approval Gates
- After planning: "Ready to implement?"
- After implementation: "Ready for review?"
- After review: "Ready to ship?"

## What This Command Ensures
- Nothing ships without review
- All work is documented
- Lessons are captured
- Clean task lifecycle

## Trail of Bits Integration

The following external security tools are available per tier:

| Tool | Light | Standard | Deep | When |
|------|-------|----------|------|------|
| `/insecure-defaults` | - | Phase 2 (security) | Phase 2 (security) | Fail-open defaults detection |
| `/diff-review` | - | Phase 5.5 (reviewer) | Phase 5.5 (reviewer) | Security-focused diff review |
| `/semgrep` | - | Phase 2 (security, important-only) | Phase 2 (security, full) | Static analysis, taint tracking |
| `/supply-chain-risk-auditor` | - | Phase 2 (data-eng, top-20 deps) | Phase 2 (data-eng, full incl. devDeps) | Dependency risk audit |
| `/codeql` | - | - | Phase 5.5 (reviewer) | Interprocedural data flow scan |
| `/second-opinion` | - | - | Phase 5.5 (reviewer) | External LLM cross-check on CRITICALs |

See [Trail of Bits Integration Guide](../../docs/TRAIL-OF-BITS.md) for setup and configuration.

## Pipeline Metrics

After each pipeline run, metrics are automatically tracked. The PM fills this in during consolidation (Phase 3). Over time this provides insight into:
- Which agents add the most unique value
- How the deduplication ratio develops
- Which project types generate more/fewer findings
- Tier effectiveness (light vs standard vs deep)

View metrics via: `./scripts/learnings-query.sh --stats`

## Learnings Consolidation

After Phase 6 (LEARN) you can optionally run a consolidation:

```bash
./scripts/learnings-consolidate.sh
```

This finds duplicates, marks outdated learnings, and reports top patterns per domain. Run this periodically or after intensive pipeline runs. In `--deep` tier this runs automatically.
