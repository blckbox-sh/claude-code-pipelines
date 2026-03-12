# Execution Modes

How work gets done in Phase 5 (Execution) and Phase 5.5 (Review).

## Three Modes

| Mode | Flag | Max Iterations | Use Case |
|------|------|----------------|----------|
| Linear | (default) | 1 | Standard tasks with clear scope |
| Ring | `--ring` | 3 | Tasks needing iterative feedback |
| Ralph | `--ralph` | 10 | Stubborn problems needing persistence |

All three modes can be combined with any tier: `--light`, standard (default), or `--deep`.

## Linear Mode (Default)

The simplest mode. Executor builds, Reviewer checks, done.

```
Phase 5               Phase 5.5
+-----------+         +-------------+
| Executor  | ------> | Code Review | ------> DONE
| (build)   |         | (check)     |
+-----------+         +-------------+
```

**Use when:**
- Tasks are well-defined and clear
- Small to medium scope
- Acceptance criteria are unambiguous
- Standard weekly pipeline runs

**Behavior:**
1. Executor reads the PM plan and implements item by item
2. Executor writes checkpoints per item
3. Code Reviewer reviews all changes
4. Reviewer gives GO / CONDITIONAL GO / NO-GO verdict
5. Pipeline ends

## Ring Mode (`--ring`)

An iterative loop where the Reviewer sends the Executor back with concrete feedback. Converges toward a GO verdict through refinement.

```
                    +---------------------------+
                    |                           |
                    v                           |
+-----------+      +-------------+              |
| Executor  | ---> | Code Review | --[FIX]------+
| (build)   |      | (check)     |
+-----------+      +-------------+
                         |
                         +--[GO]-------> DONE
```

**Use when:**
- Complex architecture where the first attempt needs feedback
- Features with many edge cases discovered during review
- Refactoring where impact becomes clear only after implementation
- Deep tier (enabled by default)

**Behavior:**
1. Executor implements the plan (same as linear)
2. Reviewer evaluates: GO or FIX
3. On FIX: Reviewer writes `ring-feedback.md` with per-item instructions
4. Executor reads feedback and applies only the requested fixes
5. Reviewer evaluates again
6. Repeat until GO or max 3 iterations

### Ring Feedback Document

When the Reviewer gives a FIX verdict, they write a structured feedback file:

```markdown
# Ring Feedback [RING 1/3]

## Verdict: FIX

## Per-Item Instructions
### Item: Add input validation to user endpoint
- **Problem:** Missing length check on username field
- **Fix:** Add Zod schema with min(3).max(50) constraint
- **Verification:** Test with empty string and 100-char string

### Item: Update error messages
- **Problem:** Error messages expose internal DB column names
- **Fix:** Replace with generic user-facing messages
- **Verification:** Trigger each error and check response body
```

### Convergence Expectations

- Round 1: Addresses most issues (typically 60-80% of FIX items resolved)
- Round 2: Handles remaining edge cases and integration issues
- Round 3: Final polish (should be rare to reach this)

If issues INCREASE between rounds (more FIX items, not fewer), that itself is an escalation trigger. Something is fundamentally wrong with the approach.

### After Max Iterations

If 3 rounds complete without a GO verdict, the Reviewer writes an escalation report:
- What still does not pass after 3 attempts
- Why it is not converging
- Recommendation: scope adjustment, architecture revisit, or user decision needed

## Ralph Mode (`--ralph`)

A self-referential loop that keeps going until a measurable completion promise is met. Named after the "Ralph Loop" concept of persistent iteration.

```
+--------------------------------------------------+
|                                                  |
v                                                  |
+-----------+      +-------------------+           |
| Execute   | ---> | Check completion  | --[NO]----+
| (work)    |      | promise met?      |
+-----------+      +-------------------+
                         |
                         +--[YES]-------> DONE
```

**Use when:**
- Stubborn bugs that need "keep hammering until it works"
- Complex refactors where scope is unclear upfront
- Tasks with a clear measurable goal but unclear path to get there

**Behavior:**
1. User defines a completion promise (must be measurable)
2. The loop executes work toward the promise
3. After each iteration, checks if the promise is met
4. If not met: loops back with accumulated context
5. If met: exits with success report
6. If max iterations (default 10): escalates to user

### Completion Promise Examples

Good promises (measurable):
- "All tests passing and no TypeScript errors"
- "API responds with 200 on all documented endpoints"
- "Build succeeds and bundle size under 500KB"

Bad promises (vague):
- "Code is clean" (subjective)
- "Everything works" (undefined)
- "Performance is good" (no threshold)

### Ralph vs Ring

| Aspect | Ring | Ralph |
|--------|------|-------|
| Iterations | 3 max | 10 max |
| Feedback | Structured per-item | Self-referential |
| Roles | Executor + Reviewer | Single agent loop |
| Goal | Quality convergence | Promise fulfillment |
| Best for | Review-driven refinement | Goal-driven persistence |

## Combining Modes with Tiers

Modes and tiers are independent axes:

```
             Light          Standard        Deep
Linear    /full-cycle     /full-cycle     /full-cycle
          --light                         --deep

Ring      /full-cycle     /full-cycle     /full-cycle
          --light --ring  --ring          --deep --ring (*)

Ralph     /full-cycle     /full-cycle     /full-cycle
          --light --ralph --ralph         --deep --ralph
```

(*) Deep tier enables ring mode by default. You do not need to pass `--ring` explicitly.

## Design Pipeline Modes

The design pipeline supports the same three modes with different roles:

| Mode | Dev Pipeline | Design Pipeline |
|------|-------------|-----------------|
| Linear | Executor -> Reviewer | Design Executor -> Design Reviewer |
| Ring | Executor <-> Code Reviewer | Designers <-> Art Director |
| Ralph | Self-referential code loop | Self-referential design loop |

The ring mode in design is particularly useful for brand identity work where visual direction needs multiple rounds of refinement between designers and the Art Director.
