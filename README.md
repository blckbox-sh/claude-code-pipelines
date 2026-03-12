# Claude Code Pipelines

Multi-agent development and design pipelines for Claude Code. v2.0.

## What is this?

Claude Code Pipelines is a framework that orchestrates multiple specialized AI agents into structured workflows for software development and graphic design. Instead of one agent doing everything, each phase has dedicated specialists that analyze, plan, execute, and review -- producing higher quality output through separation of concerns.

The system includes two parallel pipelines:

- **Dev Pipeline** - 13 agents for code analysis, planning, execution, and review
- **Design Pipeline** - 16 agents for creative direction, design, production, and review

Both pipelines support three tiers (Light/Standard/Deep), three execution modes (Linear/Ring/Ralph), and a learning system that accumulates structured knowledge across runs.

## What's New in v2

- **Pipeline Tiers**: Light (~15 min), Standard (~45 min), Deep (~90 min) - agents adjust scan depth automatically
- **Trail of Bits Integration**: 6 external security tools (semgrep, insecure-defaults, supply-chain, diff-review, codeql, second-opinion) activated per tier
- **Execution Modes**: Linear (default), Ring (iterative feedback loop), Ralph (persistent loop with completion promise)
- **Design Pipeline Tiers**: Design pipeline now supports Light/Standard/Deep with the same execution modes
- **Web Interface Guidelines**: UI/UX Dev and Code Reviewer use a structured accessibility and UI compliance checklist
- **SARIF Consolidation**: PM integrates external tool findings (SARIF format) into sprint planning

See [CHANGELOG.md](CHANGELOG.md) for the full list of changes.

## Architecture

```
                          Dev Pipeline
                          ============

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
                        Design Pipeline
                        ===============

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
git clone https://github.com/blckbox-sh/claude-code-pipelines.git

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

## Pipeline Tiers

Both pipelines support three tiers that control depth and external tool usage:

| Tier | Flag | Agents | External Tools | Time |
|------|------|--------|----------------|------|
| Light | `--light` | 3 | None | ~15 min |
| Standard | (default) | 8 | insecure-defaults, semgrep, supply-chain, diff-review | ~45 min |
| Deep | `--deep` | 8+ | All standard + codeql + second-opinion | ~90 min |

```bash
/full-cycle --light Fix login button alignment     # Quick daily check
/full-cycle Add payment processing                 # Standard weekly run
/full-cycle --deep Monthly security audit          # Deep monthly audit
```

## Execution Modes

Three modes control how the Executor and Reviewer interact:

| Mode | Flag | Description |
|------|------|-------------|
| Linear | (default) | Executor -> Reviewer -> done |
| Ring | `--ring` | Executor <-> Reviewer loop (max 3 iterations) |
| Ralph | `--ralph` | Self-referential loop until completion promise met |

```bash
/full-cycle --ring Complex API refactoring          # Iterative feedback
/full-cycle --deep --ralph Fix all failing tests    # Persistent until done
```

See [docs/EXECUTION-MODES.md](docs/EXECUTION-MODES.md) for detailed documentation.

## Trail of Bits Security Integration

External security tools are activated automatically based on the pipeline tier:

| Tool | Standard | Deep | What It Does |
|------|----------|------|-------------|
| insecure-defaults | Yes | Yes | Fail-open defaults, hardcoded secrets |
| semgrep | Important-only | Full | Static analysis, taint tracking |
| supply-chain | Top-20 deps | Full audit | Dependency risk assessment |
| diff-review | Yes | Yes | Security-focused change review |
| codeql | - | Yes | Interprocedural data flow analysis |
| second-opinion | - | Yes | External LLM cross-check on CRITICALs |

See [docs/TRAIL-OF-BITS.md](docs/TRAIL-OF-BITS.md) for setup and configuration.

## Dev Pipeline

13 specialized agents working in 8 phases:

| Phase | Agent | Role |
|-------|-------|------|
| 1 | Senior Architect | Analyzes codebase, writes guidance for all specialists |
| 2 | Senior Refactor Dev | Code quality, DRY violations, dead code |
| 2 | Senior UI/UX Dev | Component patterns, accessibility, WIG compliance |
| 2 | Senior Security Auditor | Auth, OWASP risks, external security scans |
| 2 | Senior QA Engineer | Test coverage, edge cases, test quality |
| 2 | Senior Performance Engineer | Bundle size, queries, caching |
| 2 | Senior Data Engineer | Schema design, migrations, supply-chain audit |
| 2 | Senior Product Innovator | Feature gaps, UX improvements, quick wins |
| 2 | Senior Dashboard Analyst | Data presentation, information hierarchy |
| 3 | Senior Project Manager | Consolidates all findings into sprint plan |
| 3.5 | Senior Architect (2nd pass) | Cross-evaluates the PM plan against Phase 1 vision |
| 4 | Senior DevOps Engineer | Build pipeline, deployment readiness |
| 5 | Senior Executor | Implements the sprint plan with checkpoints |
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
- Configuring Trail of Bits security tools
- Integration with CI/CD

## Documentation

| Document | Description |
|----------|-------------|
| [Architecture](docs/ARCHITECTURE.md) | Pipeline phases, data flow, learning system |
| [Customization](docs/CUSTOMIZATION.md) | How to adapt pipelines to your project |
| [Execution Modes](docs/EXECUTION-MODES.md) | Linear, Ring, and Ralph modes explained |
| [Trail of Bits](docs/TRAIL-OF-BITS.md) | External security tool integration |
| [Changelog](CHANGELOG.md) | Version history and changes |

## License

MIT License. See [LICENSE](LICENSE) for details.
