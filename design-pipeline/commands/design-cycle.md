# /design-cycle

Run a complete design pipeline from brief to delivery.

## Pipeline Tiers

Three levels depending on goal and available time:

| Tier | Flag | Goal | Designers | Time |
|------|------|------|-----------|------|
| Light | `--light` | Quick concept check | CD + 2 designers + AD + Executor + Reviewer | ~15 min |
| Standard | (default) | Full design run | CD + selected designers + AD + PM + Executor + Reviewer | ~45 min |
| Deep | `--deep` | Deep design audit | CD + all 11 designers + AD + PM + Executor + Reviewer | ~90 min |

### `/design-cycle --light` (Quick)

Fast pipeline for concept validation or small adjustments.

**Phase 1: Creative Director** (abbreviated)
- Select maximum 2 designers (core specialists for the project type)
- Short guidance, no extensive moodboard

**Phase 2: Designers** (max 2, parallel)

**Phase 3: Art Director** (compact)
- Abbreviated consolidation report
- Straight to deliverable specs

**Phase 3.5: SKIP** - No cross-evaluation

**USER APPROVAL**

**Phase 4: SKIP** - No Production Manager

**Phase 5: Design Executor**

**Phase 5.5: Design Reviewer**

**Phase 6: LEARN** (compact)

---

### `/design-cycle` (Standard, default)

Full pipeline, selected designers.

**Phase 1: Creative Director**
- Full creative direction and visual tone
- Select designers based on project type matrix

**Phase 2: Design Specialists** (selective, parallel)
The Creative Director determines which of the 11 specialists are called:
- Brand Designer (visual identity)
- Marketing Designer (promotional materials)
- UI/UX Designer (digital interfaces)
- Web Designer (website design)
- Motion Designer (animations/video)
- Packaging Designer (physical packaging/merchandise)
- Editorial Designer (publications/layout)
- Environmental Designer (signage/spatial)
- Illustrator (original artwork)
- Infographic Designer (data visualization)
- DTP Specialist (print production)

**Phase 3: Art Direction** (consolidation)
1. Visual coherence check across all designs
2. Resolve style conflicts
3. Define design system
4. Plan and prioritize deliverables

**Phase 3.5: Plan Evaluation** (cross-evaluation)
1. Creative Director evaluates the Art Director plan
2. Tests against the creative vision from Phase 1
3. Verdict: STRONG / ADJUST / REWRITE

**USER APPROVAL**

**Phase 4: Production Check**
1. Validate file specifications
2. Print vs digital readiness
3. Technical feasibility

**Phase 5: Execution**
1. Create concrete deliverables (specs, CSS, SVG, style guides)
2. Verify against Art Director specs

**Phase 5.5: Design Review** (quality gate)
1. Review all deliverables against original brief
2. GO / CONDITIONAL GO / NO-GO verdict

**Phase 6: LEARN**
- Full learning cycle with JSON updates

---

### `/design-cycle --deep` (Thorough)

All 11 designers active, maximum depth.

**Phase 1: Creative Director**
- Extended analysis + moodboard + references

**Phase 2: Designers** (all 11, parallel)

**Phase 3: Art Director** (extended)
- Full visual coherence audit
- Cross-media consistency check

**Phase 3.5: Plan Evaluation**

**USER APPROVAL**

**Phase 4: Production Check** (extended)
- Per-deliverable technical specs
- Vendor recommendations

**Phase 5: Design Executor**

**Phase 5.5: Design Reviewer**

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
| Ring | `--ring` | Designers <-> Art Director iteration loop (max 3) |
| Ralph | `--ralph` | Self-referential loop until completion promise |

Modes are combinable with tiers: `/design-cycle --light --ring` or `/design-cycle --deep --ralph`

### Linear Mode (default)

Standard flow: Phase 5 (Executor) -> Phase 5.5 (Reviewer) -> done.

### Ring Mode (`--ring`)

Iterative loop between Designers and Art Director:

```
Designers (create) -> Art Director (review) -> [GOOD? -> proceed to Production]
                                             -> [NOT GOOD? -> back to Designers with feedback]
```

**Rules:**
- Maximum 3 iterations. After 3 rounds: escalate to user
- The Art Director writes a `ring-feedback.md` with per-designer feedback on NOT GOOD
- Each iteration refines the design based on concrete Art Director instructions
- Iteration counter: `[RING 1/3]`, `[RING 2/3]`, `[RING 3/3]`

**When to use:**
- New brand identity where visual direction is not yet established
- Conceptual design where multiple iterations are expected
- Cross-media campaigns where coherence across media is crucial

### Ralph Mode (`--ralph`)

Self-referential loop that keeps iterating until a completion promise is met. Replaces Phase 5 + 5.5 with a Ralph Loop.

**When to use:**
- Complex visual systems where scope becomes clear during execution
- Design system builds with many interdependencies
- Tasks where "keep refining until it is right" is the right approach

**Rules:**
- Max 10 iterations (configurable)
- Completion promise must be measurable (all deliverables approved, coherence score >= 8/10, etc.)
- If max iterations reached without completion: escalate to user with report

---

## How to Use

Type: /design-cycle [project description]

Examples:
- /design-cycle Brand identity for new SaaS product
- /design-cycle --light Logo feedback round
- /design-cycle --deep Full brand identity for new venue
- /design-cycle --ring Social media campaign for product launch

## Project Type Quick Select

At startup the pipeline asks which project type it is. This determines which specialists are selected:

| Type | Default Designers |
|------|-------------------|
| Brand Identity | brand, marketing, environmental, illustrator |
| Website | web, ui-ux, brand |
| Social Campaign | marketing, motion |
| Signage System | environmental, brand |
| Corporate Identity | brand, dtp |
| Merchandise | brand, illustrator, packaging |
| Publication | editorial, dtp |
| Product Launch | marketing, web, motion, brand |
| Conference/Event | environmental, editorial, marketing |

## Reports

All reports are written to: `docs/design-pipeline-reports/`

## Collaboration with Dev Pipeline

The design pipeline can seamlessly collaborate with the development pipeline:
- Design output (tokens, specs, wireframes) can serve as input for `/full-cycle`
- Handoff via: `docs/design-dev-handoff/`

## Reference

Shared framework: `.claude/agents/design-shared-framework.md`
Agent files: `.claude/agents/`

## Pipeline Metrics

After each design pipeline run, metrics are tracked. The Art Director fills this in during consolidation (Phase 3). This provides insight into which designers add the most value per project type.

## Learnings Consolidation

After Phase 6 (LEARN) you can optionally run a consolidation:

```bash
./scripts/learnings-consolidate.sh
```
