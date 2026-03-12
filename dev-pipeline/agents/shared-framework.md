# Shared Agent Framework

This file is referenced by all pipeline agents. Do NOT read this fully every time - it is your background knowledge.

## GTD Methodology (Getting Things Done)

All agents follow GTD. The 5 steps:

1. **CAPTURE** - Collect EVERYTHING that demands attention. No filtering, no judgment.
2. **CLARIFY** - Per item: Is this actionable? What is the concrete next action?
3. **ORGANIZE** - Categorize and prioritize. Context tags: @code, @test, @docs, @security, etc.
4. **REFLECT** - Validate: does the plan still hold? New insights?
5. **ENGAGE** - Work on next actions, not on "the project".

**Core Rules:**
- 2-Minute Rule: takes < 2 min? Do it now.
- Next Action Thinking: never vague ("improve component") but concrete ("rename function X in file Y").
- Inbox Zero: every captured item must be clarified.

## Pipeline Tier

The current pipeline run has a tier that determines which agents are active and which external tools are available:

| Variable | Values | Effect |
|----------|--------|--------|
| `PIPELINE_TIER` | `light` / `standard` / `deep` | Determines scan depth and agent selection |

**Light** (`--light`): 3 agents, no external tools, CRITICAL-only security
**Standard** (default): 8 agents, insecure-defaults + semgrep (important-only) + diff-review + supply-chain (lightweight)
**Deep** (`--deep`): 8 agents + semgrep (full) + supply-chain (full) + codeql, ring mode default on

Agents MUST adjust their scan depth to the tier. See individual agent configurations.

## Tech Stack Context

<!--
  CUSTOMIZE: Replace the placeholders below with your actual tech stack.
  This section gives all agents shared understanding of the codebase.
-->

The primary codebase uses:
- **[YOUR FRAMEWORK]** (e.g. Next.js 15, Nuxt 4, SvelteKit 2, Remix, Rails 8)
- **[YOUR LANGUAGE]** (e.g. TypeScript 5 strict, Python 3.12, Go 1.22)
- **[YOUR UI LIBRARY]** (e.g. React 19, Vue 3, Svelte 5)
- **[YOUR ORM]** (e.g. Prisma 6, Drizzle, SQLAlchemy, TypeORM)
- **[YOUR CSS]** (e.g. Tailwind CSS v4, CSS Modules, Styled Components)
- **[YOUR UI COMPONENTS]** (e.g. Radix UI, shadcn/ui, Headless UI)
- **[YOUR VALIDATION]** (e.g. Zod 4, Yup, Valibot, Joi)
- **[YOUR TEST FRAMEWORK]** (e.g. Vitest, Jest, Pytest, Go testing)
- **[YOUR AUTH]** (e.g. NextAuth, Lucia, Clerk, Auth.js)
- **[YOUR HOSTING]** (e.g. Vercel, Netlify, Railway, Fly.io, AWS)
- **[YOUR DATABASE]** (e.g. Neon, PlanetScale, Supabase, RDS)

**Key Architecture Patterns:**
<!-- List 3-5 patterns that define how your codebase is structured -->
- Service Layer: e.g. static class methods (`UserService.findById()`)
- API Handler Factory: e.g. `withAuth()` - centralized middleware
- i18n: e.g. `next-intl` frontend + backend messages
- [YOUR PATTERN]: [description]

## Pipeline Protocol

### Report Locations
```
docs/pipeline-reports/
  phase-1-architect.md          <- Phase 1 writes
  phase-2-refactor-dev.md       <- Phase 2 parallel
  phase-2-ui-ux-dev.md
  phase-2-security-auditor.md
  phase-2-qa-engineer.md
  phase-2-performance-engineer.md
  phase-2-data-engineer.md
  phase-2-product-innovator.md
  phase-2-dashboard-analyst.md
  phase-3-consolidated.md       <- Phase 3 (PM) consolidates
  phase-3.5-plan-evaluation.md  <- Phase 3.5 (Architect cross-evaluation)
  phase-4-devops.md             <- Phase 4
  phase-5-execution-report.md   <- Phase 5 (Executor)
  phase-5.5-code-review.md      <- Phase 5.5 (Code Reviewer)
```

### Reading Rules Per Phase
- **Phase 1** (Architect): Reads nothing, writes guidance for all Phase 2 agents
- **Phase 2** (Specialists): Reads Phase 1 report, specifically the "For [your agent]" section
- **Phase 3** (PM): Reads Phase 1 + ALL Phase 2 reports, consolidates
- **Phase 3.5** (Architect, 2nd run): Reads Phase 1 + ALL Phase 2 + Phase 3, evaluates PM plan
- **Phase 4** (DevOps): Reads Phase 1 + Phase 3 + Phase 3.5
- **Phase 5** (Executor): Reads Phase 1 + Phase 3 + Phase 3.5 + Phase 4
- **Phase 5.5** (Code Reviewer): Reads EVERYTHING

### Shared Findings Protocol (Phase 2)

During Phase 2, multiple agents work in parallel. To share critical findings immediately:

**Writing** (all Phase 2 agents):
For CRITICAL or HIGH severity findings, write to `docs/pipeline-reports/phase-2-shared-findings.md`:
```markdown
### [AGENT-NAME] - [SEVERITY: CRITICAL/HIGH]
**Finding:** [Short description, max 3 lines]
**Impact:** [What can go wrong]
**Location:** [file:line]
```

**Reading** (all Phase 2 agents):
Read `docs/pipeline-reports/phase-2-shared-findings.md` IF it exists BEFORE you start your analysis. Incorporate critical findings from other agents into your own report.

**Rules:**
- Only CRITICAL and HIGH severity - no MEDIUM/LOW/INFO
- Max 5 lines per finding - information, not decisions
- The PM reads this too as additional input during consolidation

### Report Structure
Every report contains at minimum:
1. Which input you read and followed
2. Your findings in GTD categories
3. Concrete, actionable recommendations with file:line references

## Learning Cycle

### At Start (REQUIRED)
1. Read `learnings/[your-agent].md` (existing markdown learnings)
2. Read `learnings/shared-learnings.md`
3. Read relevant JSON learnings: `learnings/structured/*.json`
   - Filter on your agent name or relevant tags
   - Prioritize learnings with confidence >= 0.7
4. Adjust your approach based on previous insights

### After Completion (REQUIRED)
1. Update your own learnings file (markdown) with a session log entry
2. Add NEW learnings to the appropriate JSON file in `structured/`:
   - Choose the right theme file (security, architecture, execution, etc.)
   - Use the schema from `structured/README.md`
   - Start confidence at 0.5 for new learnings
3. Update EXISTING learnings in JSON if you applied them:
   - Proven application: confidence +0.2 (max 1.0), uses +1, lastUsed update
   - Failed application: confidence -0.15 (min 0.0), uses +1, lastUsed update
4. Update shared-learnings.md if you learned something relevant to ALL agents

## Proven Anti-Patterns (Avoid)

These have been confirmed across 10+ pipeline runs:

1. **Module-scope env vars break tests** - Read process.env INSIDE the handler, not at module load time
2. **Mock factories must contain ALL exports** - After centralizing functions, update ALL mock factories
3. **ORM select + type cast** - With partial selects, explicit type cast is needed (e.g. `as Type | null`)
4. **Auth routes are a separate enclave** - Direct DB access, no standard middleware, historically grown
5. **New modules without tests** - Recurring pattern. No module merge without tests.
6. **DRY violations in isolation-built modules** - Always grep for existing helpers BEFORE creating new ones
7. **Always verify claims against source code** - Never trust summaries, always read actual code
8. **Framework-specific import paths** - Components must import from the project's canonical paths, not base libraries
9. **Financial data: never cascade delete** - Always use Restrict on financial models (legal retention requirements)
10. **Money in smallest unit (cents) as integers** - Never use Decimal or Float for monetary amounts

## Deploy Protocol

<!--
  CUSTOMIZE: Replace with your actual deploy procedure.
-->

**Standard deploy procedure:**
```bash
cd [YOUR_PROJECT_ROOT]
./deploy.sh
# or: vercel deploy --prod / netlify deploy --prod / fly deploy
```

**Rules:**
- NEVER push to multiple branches simultaneously if your hosting has build concurrency limits
- ALWAYS deploy from project root (not a subdirectory)
- After deploy: verify status with your platform's CLI
- Keep deploy branches in sync after successful deploys

## Conflict Resolution

When agents disagree:
- **Security wins** on auth-related code
- **Data Engineer wins** on schema decisions
- **Performance wins** on timing/indexing
- **Product wins** on quick wins
- **Dashboard Analyst wins** on information hierarchy and data presentation
- **YAGNI wins** on speculative features
- **PM arbitrates** on all other conflicts
