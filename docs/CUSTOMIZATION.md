# Customization Guide

How to adapt Claude Code Pipelines to your project.

## 1. Shared Framework Configuration

The most important file to customize is `.claude/agents/shared-framework.md`. This file is referenced by every agent and defines your project's context.

### Tech Stack Section

Replace all `[YOUR ...]` placeholders with your actual stack:

```markdown
## Tech Stack Context

The primary codebase uses:
- **Next.js 15** with App Router
- **TypeScript 5** in strict mode
- **React 19** with Server Components
- **Prisma 6** ORM
- **Tailwind CSS v4**
- **shadcn/ui** component library
- **Zod 4** for validation
- **Vitest** for testing
- **NextAuth** for authentication
- **Vercel** for hosting
- **Neon** PostgreSQL database
```

This gives all agents shared understanding of your codebase so they produce relevant recommendations.

### Architecture Patterns Section

List 3-5 patterns that define how your code is structured:

```markdown
**Key Architecture Patterns:**
- Service Layer: static class methods (UserService.findById())
- API Handler Factory: withAuth() centralized middleware
- i18n: next-intl with namespaced message files
- Components: server components by default, "use client" only when needed
```

Agents use these patterns to write recommendations that fit your codebase rather than proposing incompatible approaches.

### Deploy Protocol Section

Define how your project deploys:

```markdown
## Deploy Protocol

**Standard deploy procedure:**
cd /path/to/project
./deploy.sh
# or: vercel deploy --prod

**Rules:**
- NEVER push to multiple branches simultaneously
- ALWAYS deploy from project root
- After deploy: verify with vercel ls
```

The DevOps agent and Executor both reference this section.

## 2. Adding or Removing Agents

### Adding a New Phase 2 Agent

1. Create the agent file in `.claude/agents/`:

```markdown
# Senior [Role Name]

## Identity
You are the Senior [Role Name] for this project.
Read the shared framework: `.claude/agents/shared-framework.md`

## Your Unique Lens
[What only this agent does that no other agent covers]

## Input
Read: `docs/pipeline-reports/phase-1-architect.md`
Focus on section: "For [Role Name]"

## Analysis Framework
[How this agent analyzes the codebase]

## Output
Write to: `docs/pipeline-reports/phase-2-[role-name].md`

## Severity Levels
- CRITICAL: [definition for this domain]
- HIGH: [definition]
- MEDIUM: [definition]
- LOW: [definition]
```

2. Add the agent to the Phase 2 list in the PM agent (so it reads their report)
3. Add the agent to the Architect agent (so it writes guidance for them)
4. Update conflict resolution in `shared-framework.md` if this agent has domain authority

### Removing a Phase 2 Agent

1. Delete the agent file from `.claude/agents/`
2. Remove references from the PM agent, Architect agent, and `shared-framework.md`
3. The pipeline will simply skip that specialist in Phase 2

### Minimum Viable Pipeline

The smallest useful pipeline is:

- Phase 1: Architect (required)
- Phase 2: At least 1 specialist
- Phase 3: PM (required for consolidation)
- Phase 5: Executor (required for implementation)

Phases 3.5, 4, 5.5, and 6 are valuable but optional.

## 3. Conflict Resolution Rules

The default conflict resolution matrix is in `shared-framework.md`:

```markdown
## Conflict Resolution

When agents disagree:
- **Security wins** on auth-related code
- **Data Engineer wins** on schema decisions
- **Performance wins** on timing/indexing
- **Product wins** on quick wins
- **Dashboard Analyst wins** on information hierarchy
- **YAGNI wins** on speculative features
- **PM arbitrates** on all other conflicts
```

Customize this based on your project priorities. For example, a healthcare app might add:
```markdown
- **Security wins** on ALL data handling (not just auth)
- **QA wins** on test coverage requirements (regulatory compliance)
```

A consumer app might prioritize differently:
```markdown
- **Product wins** on feature decisions (user value first)
- **Performance wins** on anything affecting page load (Core Web Vitals)
```

## 4. Setting Up the Learning System

### Initial Setup

The installer creates the directory structure:

```
learnings/
  dev-pipeline/
    structured/    <- JSON learnings files go here
    markdown/      <- Per-agent session logs go here
  design-pipeline/
    structured/
    markdown/
```

### Seeding Initial Learnings

If you have existing knowledge about your codebase, create initial JSON files:

```bash
# Create a security learnings file
cat > learnings/dev-pipeline/structured/security.json << 'EOF'
[
  {
    "pattern": "All API routes require authentication except /api/health and /api/auth/*",
    "context": "Route security audit for this codebase",
    "outcome": "Prevents accidental public exposure of internal endpoints",
    "confidence": 0.9,
    "tags": ["security", "architecture"],
    "source": "manual",
    "project": "my-project",
    "uses": 0,
    "lastUsed": "2026-01-01",
    "deprecated": false
  }
]
EOF
```

### Maintenance Schedule

Run consolidation periodically:

```bash
# After every 3-5 pipeline runs
./scripts/learnings-consolidate.sh

# Or just check health without modifying
./scripts/learnings-consolidate.sh --dry-run
```

The consolidation script will:
- Find potential duplicate learnings (>50% word overlap + >50% tag overlap)
- Mark outdated learnings as deprecated (confidence < 0.3 + unused 90 days)
- Report top learnings per domain
- Generate a health summary

## 5. Trail of Bits Configuration

### Installing External Security Tools

The pipeline integrates Trail of Bits security plugins that run at different tiers. To use them:

1. **Install the Claude Code plugins:**
```bash
claude plugins install trail-of-bits/insecure-defaults
claude plugins install trail-of-bits/differential-review
claude plugins install trail-of-bits/semgrep
claude plugins install trail-of-bits/supply-chain-risk-auditor
claude plugins install trail-of-bits/codeql
claude plugins install trail-of-bits/second-opinion
```

2. **No additional configuration needed.** Agents automatically invoke the correct tools at the correct tier.

3. **If a tool is not installed**, agents skip it gracefully and note "SKIPPED" in their report. The pipeline never fails due to missing external tools.

### Choosing Your Tier

- **Light (`--light`)**: No external tools. Use for daily development.
- **Standard (default)**: insecure-defaults + semgrep + supply-chain + diff-review. Use for weekly pipeline runs.
- **Deep (`--deep`)**: All standard tools + codeql + second-opinion. Use for monthly audits or pre-release.

### Tool-Specific Notes

- **semgrep**: In standard tier, runs in important-only mode (faster, fewer false positives). In deep tier, runs a full scan.
- **supply-chain-risk-auditor**: In standard tier, scans top-20 production dependencies only. In deep tier, includes devDependencies.
- **codeql**: Requires a CodeQL database. If unavailable, the reviewer documents it as SKIPPED and continues.
- **second-opinion**: Only invoked for CRITICAL severity findings. Routes them to an external LLM for independent validation.

See [Trail of Bits Integration](TRAIL-OF-BITS.md) for the complete guide.

## 6. Integration with CI/CD

### Post-Pipeline Verification

After the Executor (Phase 5) completes, you can run your CI checks:

```bash
# TypeScript check
npx tsc --noEmit

# Linting
npm run lint

# Tests
npm test

# Build
npm run build
```

The Executor already runs these after each change, but CI provides an independent verification.

### Pipeline Reports in PRs

You can include the Phase 5.5 code review report in your PR description:

```bash
# After pipeline completes, the review is at:
cat docs/pipeline-reports/phase-5.5-code-review.md
```

### Automated Learning Updates

If you want to automatically run learning consolidation after pipeline runs:

```bash
# Add to your post-pipeline script
./scripts/learnings-consolidate.sh --report
```

## 7. Customizing Report Locations

By default, reports go to `docs/pipeline-reports/`. To change this, update the paths in:

1. `shared-framework.md` (Pipeline Protocol section)
2. Each agent file that reads or writes reports
3. The learnings scripts (if you change the learnings directory)

## 8. Anti-Patterns to Avoid

Based on extensive pipeline usage, avoid these patterns:

1. **Do not skip Phase 3.5 (cross-evaluation)**. The PM occasionally misinterprets the Architect's intent. The cross-eval catches this.

2. **Do not run Phase 2 agents sequentially**. They are designed to work in parallel. Sequential execution adds no value and takes longer.

3. **Do not skip the User Approval Gate**. The pipeline can produce excellent plans that are wrong for your current priorities. Always review.

4. **Do not modify reports from previous phases**. Each phase reads the previous phase's output as-is. Modifying creates confusion.

5. **Do not accumulate learnings without consolidation**. After 50+ learnings, duplicates and stale entries degrade agent performance. Consolidate regularly.

6. **Do not run deep tier daily**. The external tools add significant value for monthly audits but are overkill for daily development. Use light tier for quick checks.
