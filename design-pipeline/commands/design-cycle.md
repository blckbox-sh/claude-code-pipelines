# /design-cycle

Run a complete design pipeline from brief to delivery.

## What This Does

This is the graphic design pipeline, the visual counterpart of `/full-cycle` for development. Orchestrated by 16 specialized agents across 8 phases.

### Phase 1: Creative Direction
1. Interpret the design brief
2. Determine creative direction and visual tone
3. Select which design specialists are needed
4. Write per-designer guidance

### Phase 2: Design Specialists (selective, parallel)
The Creative Director determines which of the 11 specialists are called:
- **Brand Designer** - Visual identity systems
- **Marketing Designer** - Promotional materials
- **UI/UX Designer** - Digital interfaces
- **Web Designer** - Website design
- **Motion Designer** - Animations and video
- **Packaging Designer** - Physical packaging and merchandise
- **Editorial Designer** - Publications and layout
- **Environmental Designer** - Signage and spatial design
- **Illustrator** - Original artwork
- **Infographic Designer** - Data visualization
- **DTP Specialist** - Print production

### Phase 3: Art Direction (consolidation)
1. Visual coherence check across all designs
2. Resolve style conflicts
3. Define design system
4. Plan and prioritize deliverables

### Phase 3.5: Plan Evaluation (cross-evaluation)
1. Creative Director evaluates the Art Director plan
2. Tests against the creative vision from Phase 1
3. Identifies gaps, deviations, and missing media
4. Verdict: STRONG / ADJUST / REWRITE
5. User receives plan + evaluation for approval

### USER APPROVAL GATE
The pipeline pauses here. You review the design plan and evaluation, then approve or request changes.

### Phase 4: Production Check
1. Validate file specifications
2. Print vs digital readiness
3. Technical feasibility
4. Vendor recommendations

### Phase 5: Execution
1. Create concrete deliverables (specs, CSS, SVG, style guides)
2. Verify against Art Director specs
3. Respect production requirements

### Phase 5.5: Design Review (quality gate)
1. Review all deliverables against original brief
2. Brand integrity check
3. GO / CONDITIONAL GO / NO-GO verdict

### Phase 6: Learn
1. Each agent updates their learnings file
2. New patterns are stored as structured JSON
3. Existing learnings get confidence adjustments
4. Shared learnings are updated

## How to Use

Type: /design-cycle [project description]

Examples:
- /design-cycle Brand identity for new SaaS product
- /design-cycle Website redesign for community platform
- /design-cycle Social media campaign for product launch
- /design-cycle Signage and wayfinding system for conference
- /design-cycle Event program booklet design

## Ring Mode (optional)

Use `--ring` for iterative design tasks:

```
/design-cycle --ring [project description]
```

### What Ring Mode Does

Instead of the linear flow (Phase 2 -> 3 -> done), it starts a design iteration loop:

```
Designers (create) -> Art Director (review) -> [GOOD? -> proceed to Production]
                                             -> [NOT GOOD? -> back to Designers with feedback]
```

**Rules:**
- Maximum 3 iterations. After 3 rounds: escalate to user
- The Art Director writes a `ring-feedback.md` with per-designer feedback on NOT GOOD
- Each iteration refines the design based on concrete Art Director instructions
- Iteration counter: `[RING 1/3]`, `[RING 2/3]`, `[RING 3/3]`

### When to Use Ring Mode
- New brand identity where visual direction is not yet established
- Conceptual design where multiple iterations are expected
- Cross-media campaigns where coherence across media is crucial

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

After the LEARN phase you can optionally run a consolidation:

```bash
./scripts/learnings-consolidate.sh
```
