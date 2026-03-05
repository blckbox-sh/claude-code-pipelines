# Claude Code Pipelines

Multi-agent development and design pipelines for Claude Code.

## What is this?

Claude Code Pipelines is a framework that orchestrates multiple specialized AI agents into structured workflows for software development and graphic design. Instead of one agent doing everything, each phase has dedicated specialists that analyze, plan, execute, and review -- producing higher quality output through separation of concerns.

The system includes two parallel pipelines:

- **Dev Pipeline** - 13 agents for code analysis, planning, execution, and review
- **Design Pipeline** - 16 agents for creative direction, design, production, and review

Both pipelines share a learning system that accumulates structured knowledge across runs, improving agent performance over time.

## Architecture

```
Phase 1          Phase 2              Phase 3       Phase 3.5
Architect -----> 8 Specialists -----> PM ---------> Architect
(guidance)       (parallel analysis)  (consolidate)  (cross-eval)

                                                         |
                                                         v
                                                    USER APPROVAL
                                                         |
                                                         v

Phase 4          Phase 5              Phase 5.5     Phase 6
DevOps --------> Executor ----------> Code Review -> LEARN
(infra check)    (implementation)     (quality gate)  (capture)
```

**Design Pipeline** follows the same structure with different roles:

```
Phase 1          Phase 2              Phase 3       Phase 3.5
Creative Dir --> 11 Designers ------> Art Director -> Creative Dir
(direction)      (selective, parallel) (consolidate)  (cross-eval)

                                                         |
                                                         v
                                                    USER APPROVAL
                                                         |
                                                         v

Phase 4          Phase 5              Phase 5.5     Phase 6
Production Mgr > Executor ----------> Design Review -> LEARN
(specs check)    (deliverables)       (quality gate)   (capture)
```

## Quick Start

```bash
# 1. Clone this repo
git clone https://github.com/blckbox/claude-code-pipelines.git

# 2. Navigate to your project
cd /path/to/your-project

# 3. Install the pipelines
/path/to/claude-code-pipelines/install.sh --all

# 4. Customize the shared framework for your tech stack
#    Edit .claude/agents/shared-framework.md
#    Fill in your framework, language, ORM, database, etc.

# 5. Run the dev pipeline
#    In Claude Code, type:
/full-cycle Add user authentication with RBAC

# 6. Or run the design pipeline
/design-cycle Brand identity for new product launch
```

## Dev Pipeline

13 specialized agents working in 8 phases:

| Phase | Agent | Role |
|-------|-------|------|
| 1 | Senior Architect | Analyzes codebase, writes guidance for all specialists |
| 2 | Senior Refactor Dev | Code quality, DRY violations, dead code |
| 2 | Senior UI/UX Dev | Component patterns, accessibility, design consistency |
| 2 | Senior Security Auditor | Auth, input validation, OWASP risks |
| 2 | Senior QA Engineer | Test coverage, edge cases, test quality |
| 2 | Senior Performance Engineer | Bundle size, queries, caching |
| 2 | Senior Data Engineer | Schema design, migrations, data integrity |
| 2 | Senior Product Innovator | Feature gaps, UX improvements, quick wins |
| 2 | Senior Dashboard Analyst | Data presentation, information hierarchy |
| 3 | Senior Project Manager | Consolidates all findings into sprint plan |
| 3.5 | Senior Architect (2nd pass) | Cross-evaluates the PM plan against Phase 1 vision |
| 4 | Senior DevOps Engineer | Build pipeline, deployment readiness |
| 5 | Senior Executor | Implements the sprint plan |
| 5.5 | Senior Code Reviewer | Quality gate: GO / CONDITIONAL GO / NO-GO |

Phase 2 agents share critical findings in real-time via a shared findings file, so agents can incorporate each other's discoveries.

## Design Pipeline

16 specialized agents working in 8 phases:

| Phase | Agent | Role |
|-------|-------|------|
| 1 | Creative Director | Interprets brief, sets visual direction, selects designers |
| 2 | Brand Designer | Visual identity systems |
| 2 | Marketing Designer | Promotional materials |
| 2 | UI/UX Designer | Digital interfaces |
| 2 | Web Designer | Website design |
| 2 | Motion Designer | Animations and video |
| 2 | Packaging Designer | Physical packaging and merchandise |
| 2 | Editorial Designer | Publications and layout |
| 2 | Environmental Designer | Signage and spatial design |
| 2 | Illustrator | Original artwork |
| 2 | Infographic Designer | Data visualization |
| 2 | DTP Specialist | Print production |
| 3 | Art Director | Visual coherence, style conflict resolution |
| 3.5 | Creative Director (2nd pass) | Cross-evaluates AD plan against creative vision |
| 4 | Production Manager | File specs, print/digital readiness, vendor recs |
| 5 | Design Executor | Creates concrete deliverables |
| 5.5 | Design Reviewer | Brand integrity check, final quality gate |

Phase 2 is selective: the Creative Director chooses which designers are needed based on the project type. Not all 11 run every time.

## Ring Mode

For iterative tasks where the first implementation likely needs refinement, use Ring Mode:

```
/full-cycle --ring [task description]
/design-cycle --ring [project description]
```

Ring Mode replaces the linear Phase 5 -> 5.5 flow with an iteration loop:

```
Executor -> Reviewer -> [GO? -> done]
                     -> [FIX? -> back to Executor with concrete feedback]
```

Rules:
- Maximum 3 iterations before escalating to the user
- Each iteration includes concrete, per-item feedback
- The reviewer writes a `ring-feedback.md` with specific instructions
- Counter is tracked: `[RING 1/3]`, `[RING 2/3]`, `[RING 3/3]`

**Use Ring Mode for:** Complex architecture, many edge cases, exploratory refactoring.
**Skip Ring Mode for:** Standard runs, small fixes, clear and well-scoped tasks.

## Learning System

The pipeline accumulates knowledge across runs using structured JSON learnings:

1. **Before each run**: Agents read existing learnings relevant to their domain
2. **After each run**: Agents write new learnings and update confidence on existing ones
3. **Confidence tracking**: Learnings start at 0.5, increase on successful application (+0.2), decrease on failure (-0.15)
4. **Auto-deprecation**: Learnings with confidence below 0.3 that haven't been used in 90+ days are automatically deprecated
5. **Consolidation**: A script finds duplicates, marks stale learnings, and reports patterns

```bash
# Query learnings
./scripts/learnings-query.sh --tag security
./scripts/learnings-query.sh --confidence 0.8
./scripts/learnings-query.sh --stats

# Consolidate
./scripts/learnings-consolidate.sh
./scripts/learnings-consolidate.sh --dry-run
```

See `templates/learnings/structured/README.md` for the full schema documentation.

## Customization

The key customization point is `shared-framework.md` - this file is read by every agent and defines your tech stack, architecture patterns, deploy protocol, and conflict resolution rules.

See [docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md) for a complete guide on:
- Filling in shared-framework.md for your tech stack
- Adding or removing agents
- Customizing conflict resolution
- Setting up the learning system
- Integration with CI/CD

## Architecture Deep Dive

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for detailed documentation on:
- Pipeline phase structure and data flow
- Report chain between phases
- Ring mode mechanics
- Learning system architecture
- Conflict resolution rules

## License

MIT License. See [LICENSE](LICENSE) for details.
