# Trail of Bits Security Integration

How external security tools from Trail of Bits are integrated into the pipeline.

## Overview

Claude Code Pipelines integrates several security analysis tools developed by or inspired by Trail of Bits. These tools are available as Claude Code skills/plugins and are activated by specific agents at specific tiers.

## Available Plugins

### insecure-defaults
**What it does:** Scans the codebase for insecure default configurations - fail-open auth, hardcoded secrets, permissive CORS, debug modes left enabled, weak password requirements.

**Activated by:** Security Auditor (Phase 2)
**Available in:** Standard and Deep tiers
**Command:** `/insecure-defaults`

### semgrep
**What it does:** Static analysis with cross-file taint tracking. Detects security vulnerabilities using pattern-based rules and data flow analysis. Outputs findings in SARIF format.

**Activated by:** Security Auditor (Phase 2)
**Available in:** Standard (important-only mode) and Deep (full mode)
**Command:** `/semgrep`

### supply-chain-risk-auditor
**What it does:** Audits project dependencies for known vulnerabilities, maintenance status, and supply chain risks. Checks for typosquatting, abandoned packages, and excessive permissions.

**Activated by:** Data Engineer (Phase 2)
**Available in:** Standard (top-20 production deps) and Deep (full audit including devDependencies)
**Command:** `/supply-chain-risk-auditor`

### diff-review (Differential Review)
**What it does:** Security-focused review of code changes with blast radius analysis. Identifies what the changes affect, what new attack surface is introduced, and whether security boundaries are maintained.

**Activated by:** Code Reviewer (Phase 5.5)
**Available in:** Standard and Deep tiers
**Command:** `/diff-review`

### codeql
**What it does:** Interprocedural data flow and taint tracking analysis. Finds complex vulnerabilities that span multiple functions and files, like SQL injection through three layers of function calls.

**Activated by:** Code Reviewer (Phase 5.5)
**Available in:** Deep tier only
**Command:** `/codeql`
**Note:** Requires a CodeQL database for the project. If unavailable, the reviewer documents it as SKIPPED.

### second-opinion
**What it does:** Routes CRITICAL findings to an external LLM for independent cross-checking. Provides a "second pair of eyes" on the most severe issues.

**Activated by:** Code Reviewer (Phase 5.5)
**Available in:** Deep tier only (CRITICAL findings only)
**Command:** `/second-opinion`

## Tool Distribution Per Tier

```
Light Tier
  No external tools

Standard Tier
  Phase 2:  insecure-defaults (Security Auditor)
            semgrep important-only (Security Auditor)
            supply-chain top-20 (Data Engineer)
  Phase 5.5: diff-review (Code Reviewer)

Deep Tier
  Phase 2:  insecure-defaults (Security Auditor)
            semgrep full (Security Auditor)
            supply-chain full (Data Engineer)
  Phase 5.5: diff-review (Code Reviewer)
             codeql (Code Reviewer)
             second-opinion on CRITICALs (Code Reviewer)
```

## How Findings Flow Through the Pipeline

1. **Phase 2 agents run tools** and include findings in their reports under dedicated sections ("Insecure Defaults Scan", "Static Analysis (Semgrep)", "Dependency Health")

2. **PM consolidation (Phase 3)** extracts SARIF and external findings, deduplicates them against manual agent findings, and integrates them into the sprint plan based on severity

3. **Executor (Phase 5)** implements fixes as prioritized by the PM

4. **Code Reviewer (Phase 5.5)** runs diff-review on the executor's changes and optionally codeql/second-opinion in deep tier to validate that fixes are correct

## Installation

These tools are Claude Code skills/plugins. To install them:

```bash
# Install individual plugins
claude plugins install trail-of-bits/insecure-defaults
claude plugins install trail-of-bits/differential-review
claude plugins install trail-of-bits/semgrep
claude plugins install trail-of-bits/supply-chain-risk-auditor
claude plugins install trail-of-bits/codeql
claude plugins install trail-of-bits/second-opinion
```

Check the Trail of Bits Claude Code plugins repository for the latest installation instructions, as the exact commands may change.

## Configuration

No special configuration is required beyond installation. The pipeline agents automatically invoke the correct tools at the correct tier.

If a tool is not installed, the agent will:
1. Note it as "SKIPPED: [tool] not available" in their report
2. Continue with manual analysis
3. The pipeline does not fail - external tools are additive, not required

## When to Use Each Tier

- **Light (`--light`)**: Daily development, small features, quick checks. No external tools needed.
- **Standard (default)**: Weekly pipeline runs. insecure-defaults and semgrep catch common patterns. supply-chain keeps dependencies healthy. diff-review validates executor output.
- **Deep (`--deep`)**: Monthly audits or before major releases. Full static analysis, complete dependency audit, interprocedural data flow analysis, and external validation of critical findings.
