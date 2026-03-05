# Structured Learnings Schema

Structured learnings are stored as JSON arrays in `.json` files within this directory. Each learning object follows the schema below.

## Schema

```json
{
  "pattern": "Description of the pattern observed",
  "context": "When/where this applies",
  "outcome": "What happened when applied",
  "confidence": 0.5,
  "tags": ["security", "architecture"],
  "source": "senior-architect",
  "project": "my-project",
  "uses": 0,
  "lastUsed": "2026-01-01",
  "deprecated": false
}
```

## Field Reference

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `pattern` | string | Yes | A concise description of the pattern or lesson learned. Should be specific enough to be actionable. Example: "Module-scope env vars break tests - read process.env inside handler" |
| `context` | string | Yes | When and where this pattern applies. Describes the situation, framework, or conditions under which this learning is relevant. Example: "Next.js API routes with Vitest, where env vars are read at module load time" |
| `outcome` | string | Yes | What happened when the pattern was applied (or not applied). The concrete result. Example: "Moving env reads inside handlers fixed 12 flaky tests across 3 test suites" |
| `confidence` | number | Yes | How reliable this learning is, on a scale from 0.0 to 1.0. New learnings start at 0.5. Increases by 0.2 on successful application (max 1.0). Decreases by 0.15 on failed application (min 0.0). |
| `tags` | string[] | Yes | Categorization tags for filtering. Common tags: `security`, `architecture`, `testing`, `performance`, `data`, `execution`, `pipeline`, `design`, `accessibility`, `deployment`. Use lowercase. |
| `source` | string | Yes | Which agent or person discovered this learning. Maps to agent filenames without extension. Examples: `senior-architect`, `senior-security-auditor`, `senior-qa-engineer`. |
| `project` | string | Yes | Which project this learning originated from. Use a short slug. Example: `my-saas-app`, `marketing-site`. |
| `uses` | number | Yes | How many times this learning has been referenced or applied. Starts at 0. Incremented each time an agent uses this learning in a pipeline run. |
| `lastUsed` | string | Yes | ISO date (YYYY-MM-DD) of when this learning was last applied. Set to creation date initially. Updated each time the learning is used. Used by the consolidation script to identify stale learnings. |
| `deprecated` | boolean | Yes | Whether this learning is still active. Set to `false` initially. The consolidation script automatically marks learnings as `true` when confidence drops below 0.3 and they have not been used in 90+ days. Deprecated learnings are excluded from default queries. |

## File Organization

Organize learnings by theme. Suggested files:

- `security.json` - Authentication, authorization, input validation, OWASP patterns
- `architecture.json` - Code structure, patterns, module organization
- `testing.json` - Test strategies, mocking, coverage patterns
- `performance.json` - Bundle size, query optimization, caching
- `data.json` - Schema design, migrations, data integrity
- `execution.json` - Build process, deployment, CI/CD patterns
- `design.json` - UI patterns, accessibility, component design
- `pipeline.json` - Meta-learnings about the pipeline process itself

Each file contains a JSON array of learning objects:

```json
[
  { "pattern": "...", "context": "...", ... },
  { "pattern": "...", "context": "...", ... }
]
```

## Confidence Lifecycle

```
New learning discovered          -> confidence: 0.5
Successfully applied once        -> confidence: 0.7  (+0.2)
Successfully applied twice       -> confidence: 0.9  (+0.2)
Successfully applied three times -> confidence: 1.0  (+0.2, capped)
Failed application               -> confidence: 0.75 (-0.15)
Multiple failures                -> confidence: 0.0  (min), eventually deprecated
```

## Querying

Use the provided scripts to query and maintain learnings:

```bash
# Find all security learnings
./scripts/learnings-query.sh --tag security

# Find high-confidence learnings
./scripts/learnings-query.sh --confidence 0.8

# Show statistics
./scripts/learnings-query.sh --stats

# Run consolidation (find duplicates, mark outdated)
./scripts/learnings-consolidate.sh

# Dry run consolidation (report only)
./scripts/learnings-consolidate.sh --dry-run
```
