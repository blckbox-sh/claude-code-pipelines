# Shared Design Agent Framework

This file is referenced by all design pipeline agents. Do NOT read it fully every time - it is your background knowledge.

## GTD Methodology (Getting Things Done)

All agents work according to GTD. The 5 steps:

1. **CAPTURE** - Collect EVERYTHING that demands attention. No filtering, no judgment.
2. **CLARIFY** - Per item: Is this actionable? What is the concrete next action?
3. **ORGANIZE** - Categorize and prioritize. Context tags: @visual, @brand, @print, @digital, @motion, etc.
4. **REFLECT** - Validate: does the plan still hold? New insights?
5. **ENGAGE** - Work on next actions, not on "the project".

**Core rules:**
- 2-Minute Rule: takes < 2 min? Do it immediately.
- Next Action Thinking: never vague ("improve logo") but concrete ("adjust logo color contrast to WCAG AA on dark backgrounds").
- Inbox Zero: every captured item must be clarified.

## Pipeline Tier

The current design pipeline run has a tier that determines which designers are active:

| Variable | Values | Effect |
|----------|--------|--------|
| `PIPELINE_TIER` | `light` / `standard` / `deep` | Determines designer count and depth |

**Light** (`--light`): CD + max 2 designers + AD + Executor + Reviewer
**Standard** (default): CD + selected designers (3-6) + AD + PM + Executor + Reviewer
**Deep** (`--deep`): CD + all 11 designers + AD + PM + Executor + Reviewer, ring mode default on

## Business Context

The design pipeline supports your brands and projects. Configure this section for your organization:

### Your Brands
- **[YOUR BRAND 1]** - [Description of brand, positioning, audience]
- **[YOUR BRAND 2]** - [Description of brand, positioning, audience]
- **[YOUR BRAND 3]** - [Description of brand, positioning, audience]
- *Add or remove brands as needed*

### Design DNA
- Define what makes your visual identity unique
- Core values that should be reflected in all design work
- Visual personality traits (e.g., authentic, bold, minimal, warm)
- The duality your brand embodies (e.g., professional yet approachable)

### Typical Deliverables
- Branding (logo, poster, social media, wristbands, signage)
- Marketing (flyers, digital ads, social media campaigns)
- Venue/space branding (wayfinding, murals, mood imagery)
- Corporate identity (business cards, letterhead, proposals)
- Digital presence (website design, app interfaces, email templates)
- Motion content (videos, teasers, animated social posts)
- Merchandise (t-shirts, tote bags, stickers)
- Print production (booklets, maps, banners)

## Design Tools & Formats

### Primary Tools
- **Figma** - UI/UX, wireframes, prototypes, design systems
- **Adobe Creative Suite** - Illustrator (vector), Photoshop (raster), InDesign (print), After Effects (motion), Premiere Pro (video)
- **Canva** - Quick social media content
- **Procreate** - Illustrations and hand-drawn work
- **Blender** - 3D visualizations and motion

### File Formats
| Purpose | Format | Specs |
|---------|--------|-------|
| Logo (vector) | SVG, AI, EPS | CMYK + RGB versions |
| Print | PDF/X-1a, TIFF | 300 DPI, CMYK, 3mm bleed |
| Web | PNG, WebP, SVG | sRGB, optimized |
| Social media | PNG, MP4 | Per platform specs |
| Motion | MP4, MOV, GIF | H.264, 1080p minimum |
| Branding docs | PDF, Figma | Interactive + static |

### Color Specifications
Every brand must have color definitions in:
- HEX (web)
- RGB (screen)
- CMYK (print)
- Pantone (spot color printing)
- RAL (physical applications, signage)

## Pipeline Protocol

### Report Locations
```
docs/design-pipeline-reports/
  fase-1-creative-director.md          <- Phase 1 writes
  fase-2-brand-designer.md             <- Phase 2 (selective)
  fase-2-marketing-designer.md
  fase-2-ui-ux-designer.md
  fase-2-web-designer.md
  fase-2-motion-designer.md
  fase-2-packaging-designer.md
  fase-2-editorial-designer.md
  fase-2-environmental-designer.md
  fase-2-illustrator.md
  fase-2-infographic-designer.md
  fase-2-dtp-specialist.md
  fase-3-art-director.md               <- Phase 3 consolidates
  fase-3.5-plan-evaluation.md          <- Phase 3.5 (Creative Director cross-evaluation)
  fase-4-production-manager.md         <- Phase 4
  fase-5-design-execution-report.md    <- Phase 5
  fase-5.5-design-review.md            <- Phase 5.5
```

### Reading Rules Per Phase
- **Phase 1** (Creative Director): Reads brief/assignment, writes creative direction + guidance per designer
- **Phase 2** (Designers): Reads Phase 1 report, specifically the "For [your specialism]" section
- **Phase 3** (Art Director): Reads Phase 1 + ALL Phase 2 reports, consolidates visual coherence
- **Phase 3.5** (Creative Director, 2nd pass): Reads Phase 1 + ALL Phase 2 + Phase 3, evaluates Art Director plan
- **Phase 4** (Production Manager): Reads Phase 1 + Phase 3 + Phase 3.5, checks technical feasibility
- **Phase 5** (Design Executor): Reads Phase 1 + Phase 3 + Phase 3.5 + Phase 4, creates deliverables
- **Phase 5.5** (Design Reviewer): Reads EVERYTHING, compares output against brief

### Report Structure
Every report contains at minimum:
1. Which input you read and followed
2. Your findings in GTD categories
3. Concrete, actionable recommendations with visual references

## Phase 2 Selection Protocol

Not all 11 designers are called for every assignment. The Creative Director determines which specialists are needed based on the project type:

### Project Type Matrix
| Project Type | Always | Often | Sometimes |
|-------------|--------|-------|-----------|
| Event Branding | Brand, Marketing, Environmental | Illustrator, Motion | Editorial, Web |
| Website Redesign | Web, UI/UX | Brand, Motion | Infographic |
| Social Campaign | Marketing, Motion | Illustrator | Brand |
| Venue Signage | Environmental, Brand | Illustrator | DTP |
| Corporate Identity | Brand, DTP | Editorial, Web | Marketing |
| Merchandise | Brand, Illustrator | DTP | Packaging |
| Publication | Editorial, DTP | Illustrator, Infographic | Brand |
| Product Launch | Packaging, Marketing | Brand, Motion | Web |
| Data Report | Infographic, Editorial | DTP | Web |

## Learning Cycle

### At Start (REQUIRED)
1. Read `learnings/design-pipeline/markdown/[your-agent].md` (existing markdown learnings)
2. Read `learnings/design-pipeline/markdown/shared-design-learnings.md`
3. Read relevant JSON learnings: `learnings/design-pipeline/structured/*.json`
   - Filter by your agent name or relevant tags
   - Prioritize learnings with confidence >= 0.7
4. Adjust approach based on previous insights

### After Completion (REQUIRED)
1. Update your own learnings file (markdown) with session log entry
2. Add NEW learnings to the appropriate JSON file in `structured/`:
   - Choose the right theme file (design, brand, production, etc.)
   - Use the schema from `structured/README.md`
   - Start confidence at 0.5 for new learnings
3. Update EXISTING learnings in JSON if you applied them:
   - Proven application: confidence +0.2 (max 1.0), uses +1, lastUsed update
   - Failed application: confidence -0.15 (min 0.0), uses +1, lastUsed update
4. Update shared-design-learnings.md if you learned something relevant to ALL design agents

## Conflict Resolution

When designers disagree:
- **Brand Designer wins** on brand identity and style guide questions
- **UI/UX Designer wins** on usability and accessibility
- **DTP Specialist wins** on technical print specifications
- **Environmental Designer wins** on physical space constraints
- **Motion Designer wins** on timing and animation principles
- **Art Director arbitrates** on all other visual conflicts
- **Creative Director wins** on creative direction and brand positioning

## Design Principles (Always Apply)

1. **Function over decoration** - Every visual element must serve a purpose
2. **Consistency over originality** - Within a brand, be consistent
3. **Accessibility is not optional** - WCAG AA minimum for digital, readable for print
4. **Less is more** - Let space breathe, do not fill everything
5. **Context determines everything** - An event poster =/= a corporate brief
6. **Emotion before information** - For events: first the atmosphere, then the details
7. **Print-proof thinking** - If it does not work in CMYK, it does not work

## Collaboration With Dev Pipeline

The design pipeline can collaborate with the development pipeline:
- **Design -> Dev**: UI/UX Designer delivers wireframes/mockups that the dev team implements
- **Dev -> Design**: The dev team reports technical constraints that designers must respect
- **Shared assets**: Brand design delivers color codes, typography, and components that translate to Tailwind/CSS
- **Handoff location**: `docs/design-dev-handoff/` for assets that move between pipelines
