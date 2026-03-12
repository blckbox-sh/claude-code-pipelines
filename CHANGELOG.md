# Changelog

## v2.0.0 (2026-03-12)

### New Features

**Pipeline Tiers**
- Three tiers for both dev and design pipelines: Light (`--light`), Standard (default), Deep (`--deep`)
- Light tier: 3 agents, ~15 min, CRITICAL-only security, no external tools
- Standard tier: 8 agents, ~45 min, includes external security scanning
- Deep tier: 8 agents + external tools, ~90 min, ring mode on by default
- Agents automatically adjust their scan depth based on the active tier

**Trail of Bits Security Integration**
- 6 external security tools integrated across pipeline tiers
- `insecure-defaults`: fail-open defaults detection (standard + deep)
- `semgrep`: static analysis with taint tracking (standard: important-only, deep: full)
- `supply-chain-risk-auditor`: dependency risk audit (standard: top-20, deep: full)
- `diff-review`: security-focused differential review (standard + deep)
- `codeql`: interprocedural data flow analysis (deep only)
- `second-opinion`: external LLM cross-check on CRITICALs (deep only)

**Execution Modes**
- Three modes: Linear (default), Ring (`--ring`), Ralph (`--ralph`)
- Ring mode: Executor <-> Reviewer iterative loop (max 3 iterations)
- Ralph mode: self-referential loop with completion promise (max 10 iterations)
- Modes combine with tiers: `--light --ring`, `--deep --ralph`, etc.
- Deep tier enables ring mode by default

**Design Pipeline Tiers**
- Design pipeline now supports Light/Standard/Deep tiers
- Light: CD + 2 designers + AD + Executor + Reviewer
- Standard: CD + selected designers + full pipeline
- Deep: CD + all 11 designers + full pipeline, ring mode default

### Improvements

**Agent Updates**
- Security Auditor: tier-dependent scan depth, semgrep integration in standard tier
- Code Reviewer: WIG compliance check, codeql + second-opinion in deep tier, checkpoint-aware review
- Data Engineer: supply-chain audit integration, tier-dependent analysis
- UI/UX Dev: Web Interface Guidelines (WIG) checklist added
- Project Manager: SARIF consolidation for external tool findings, tier/mode in metrics
- Art Director: metrics registration protocol for design runs

**Shared Framework**
- Pipeline Tier section added with tier definitions
- All project-specific references removed for clean generalization

**Documentation**
- New: Trail of Bits Integration Guide (`docs/TRAIL-OF-BITS.md`)
- New: Execution Modes Guide (`docs/EXECUTION-MODES.md`)
- New: This changelog
- Updated: Architecture docs with tier system and execution modes
- Updated: Customization guide with Trail of Bits configuration
- Updated: README with v2 features

**Learnings System**
- Added realistic example learning entry for reference
- Pipeline metrics now track tier and execution mode

### Breaking Changes

None. v2 is backward compatible with v1 pipeline configurations. New features (tiers, modes, external tools) are opt-in.

---

## v1.0.0 (2026-03-05)

Initial release.

- 13 dev pipeline agents across 8 phases
- 16 design pipeline agents across 8 phases
- GTD methodology across all agents
- Learning system with confidence tracking
- Ring mode for iterative execution
- Shared findings protocol for Phase 2 cross-pollination
- Phase 3.5 cross-evaluation by architect/creative director
- Checkpoint protocol for executor accountability
- Conflict resolution matrix
- Install script for easy setup
