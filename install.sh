#!/bin/bash
# Claude Code Pipelines - Installer v2.0.0
# Installs pipeline agents, commands, and learnings structure into your project.
#
# Usage:
#   ./install.sh --dev      Install dev pipeline only
#   ./install.sh --design   Install design pipeline only
#   ./install.sh --all      Install both pipelines

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="2.0.0"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Target = current working directory (where user runs from)
TARGET_DIR="$(pwd)"

usage() {
    echo "Claude Code Pipelines v${VERSION} - Installer"
    echo ""
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --dev      Install dev pipeline only (13 agents)"
    echo "  --design   Install design pipeline only (16 agents)"
    echo "  --all      Install both pipelines"
    echo "  --target   Target directory (default: current working directory)"
    echo "  -h, --help Show this help"
    echo ""
    echo "Example:"
    echo "  cd /path/to/my-project"
    echo "  /path/to/claude-code-pipelines/install.sh --all"
    exit 0
}

INSTALL_DEV=false
INSTALL_DESIGN=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --dev) INSTALL_DEV=true; shift ;;
        --design) INSTALL_DESIGN=true; shift ;;
        --all) INSTALL_DEV=true; INSTALL_DESIGN=true; shift ;;
        --target) TARGET_DIR="$2"; shift 2 ;;
        -h|--help) usage ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage ;;
    esac
done

if [ "$INSTALL_DEV" = false ] && [ "$INSTALL_DESIGN" = false ]; then
    echo -e "${RED}Error: Specify --dev, --design, or --all${NC}"
    echo ""
    usage
fi

echo -e "${BLUE}=== Claude Code Pipelines v${VERSION} Installer ===${NC}"
echo -e "Source:  ${CYAN}$SCRIPT_DIR${NC}"
echo -e "Target:  ${CYAN}$TARGET_DIR${NC}"
echo ""

# === Create directory structure ===
echo -e "${CYAN}--- Creating directory structure ---${NC}"

mkdir -p "$TARGET_DIR/.claude/agents"
mkdir -p "$TARGET_DIR/.claude/commands"
mkdir -p "$TARGET_DIR/docs/pipeline-reports"

echo -e "  ${GREEN}Created${NC} .claude/agents/"
echo -e "  ${GREEN}Created${NC} .claude/commands/"
echo -e "  ${GREEN}Created${NC} docs/pipeline-reports/"

# === Install Dev Pipeline ===
if [ "$INSTALL_DEV" = true ]; then
    echo ""
    echo -e "${CYAN}--- Installing Dev Pipeline (13 agents) ---${NC}"

    # Copy agents
    DEV_AGENTS_SRC="$SCRIPT_DIR/dev-pipeline/agents"
    if [ -d "$DEV_AGENTS_SRC" ]; then
        for agent_file in "$DEV_AGENTS_SRC"/*.md; do
            if [ -f "$agent_file" ]; then
                cp "$agent_file" "$TARGET_DIR/.claude/agents/"
                echo -e "  ${GREEN}Copied${NC} agents/$(basename "$agent_file")"
            fi
        done
    else
        echo -e "  ${YELLOW}Warning: No dev pipeline agents found at $DEV_AGENTS_SRC${NC}"
    fi

    # Copy command
    DEV_CMD_SRC="$SCRIPT_DIR/dev-pipeline/commands/full-cycle.md"
    if [ -f "$DEV_CMD_SRC" ]; then
        cp "$DEV_CMD_SRC" "$TARGET_DIR/.claude/commands/full-cycle.md"
        echo -e "  ${GREEN}Copied${NC} commands/full-cycle.md"
    fi

    # Create learnings directories
    mkdir -p "$TARGET_DIR/learnings/dev-pipeline/structured"
    mkdir -p "$TARGET_DIR/learnings/dev-pipeline/markdown"
    echo -e "  ${GREEN}Created${NC} learnings/dev-pipeline/"

    # Copy learnings template
    LEARNINGS_TEMPLATE="$SCRIPT_DIR/templates/learnings/structured"
    if [ -d "$LEARNINGS_TEMPLATE" ]; then
        for template_file in "$LEARNINGS_TEMPLATE"/*.md "$LEARNINGS_TEMPLATE"/*.json; do
            if [ -f "$template_file" ]; then
                cp "$template_file" "$TARGET_DIR/learnings/dev-pipeline/structured/"
                echo -e "  ${GREEN}Copied${NC} learnings template: $(basename "$template_file")"
            fi
        done
    fi

    echo -e "  ${GREEN}Dev pipeline installed${NC}"
fi

# === Install Design Pipeline ===
if [ "$INSTALL_DESIGN" = true ]; then
    echo ""
    echo -e "${CYAN}--- Installing Design Pipeline (16 agents) ---${NC}"

    mkdir -p "$TARGET_DIR/docs/design-pipeline-reports"
    mkdir -p "$TARGET_DIR/docs/design-dev-handoff"

    # Copy agents
    DESIGN_AGENTS_SRC="$SCRIPT_DIR/design-pipeline/agents"
    if [ -d "$DESIGN_AGENTS_SRC" ]; then
        for agent_file in "$DESIGN_AGENTS_SRC"/*.md; do
            if [ -f "$agent_file" ]; then
                cp "$agent_file" "$TARGET_DIR/.claude/agents/"
                echo -e "  ${GREEN}Copied${NC} agents/$(basename "$agent_file")"
            fi
        done
    else
        echo -e "  ${YELLOW}Warning: No design pipeline agents found at $DESIGN_AGENTS_SRC${NC}"
    fi

    # Copy command
    DESIGN_CMD_SRC="$SCRIPT_DIR/design-pipeline/commands/design-cycle.md"
    if [ -f "$DESIGN_CMD_SRC" ]; then
        cp "$DESIGN_CMD_SRC" "$TARGET_DIR/.claude/commands/design-cycle.md"
        echo -e "  ${GREEN}Copied${NC} commands/design-cycle.md"
    fi

    # Create learnings directories
    mkdir -p "$TARGET_DIR/learnings/design-pipeline/structured"
    mkdir -p "$TARGET_DIR/learnings/design-pipeline/markdown"
    echo -e "  ${GREEN}Created${NC} learnings/design-pipeline/"

    # Copy learnings template
    LEARNINGS_TEMPLATE="$SCRIPT_DIR/templates/learnings/structured"
    if [ -d "$LEARNINGS_TEMPLATE" ]; then
        for template_file in "$LEARNINGS_TEMPLATE"/*.md "$LEARNINGS_TEMPLATE"/*.json; do
            if [ -f "$template_file" ]; then
                cp "$template_file" "$TARGET_DIR/learnings/design-pipeline/structured/"
                echo -e "  ${GREEN}Copied${NC} learnings template: $(basename "$template_file")"
            fi
        done
    fi

    echo -e "  ${GREEN}Design pipeline installed${NC}"
fi

# === Copy scripts ===
echo ""
echo -e "${CYAN}--- Installing scripts ---${NC}"

mkdir -p "$TARGET_DIR/scripts"
for script_file in "$SCRIPT_DIR/scripts"/*.sh; do
    if [ -f "$script_file" ]; then
        cp "$script_file" "$TARGET_DIR/scripts/"
        chmod +x "$TARGET_DIR/scripts/$(basename "$script_file")"
        echo -e "  ${GREEN}Copied${NC} scripts/$(basename "$script_file")"
    fi
done

# === Summary ===
echo ""
echo -e "${GREEN}=== Installation Complete (v${VERSION}) ===${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "  1. Customize the shared framework for your tech stack:"
echo "     Edit: .claude/agents/shared-framework.md"
echo "     Fill in your framework, language, ORM, etc."
echo ""
if [ "$INSTALL_DEV" = true ]; then
    echo "  2. Run the dev pipeline:"
    echo "     /full-cycle [describe your task]"
    echo ""
    echo "     Tiers:  /full-cycle --light    (daily, ~15 min)"
    echo "             /full-cycle             (weekly, ~45 min)"
    echo "             /full-cycle --deep      (monthly, ~90 min)"
    echo ""
    echo "     Modes:  /full-cycle --ring      (iterative Executor<->Reviewer)"
    echo "             /full-cycle --ralph     (loop until completion promise)"
    echo ""
fi
if [ "$INSTALL_DESIGN" = true ]; then
    echo "  3. Run the design pipeline:"
    echo "     /design-cycle [describe your project]"
    echo ""
    echo "     Tiers:  /design-cycle --light   (quick, ~15 min)"
    echo "             /design-cycle            (standard, ~45 min)"
    echo "             /design-cycle --deep     (thorough, ~90 min)"
    echo ""
fi
echo "  4. (Optional) Install Trail of Bits security plugins:"
echo "     See docs/TRAIL-OF-BITS.md for setup instructions"
echo ""
echo "  5. After pipeline runs, consolidate learnings:"
echo "     ./scripts/learnings-consolidate.sh"
echo ""
echo "  6. Query learnings:"
echo "     ./scripts/learnings-query.sh --stats"
echo ""
echo -e "${YELLOW}Note: You need jq installed for the learnings scripts.${NC}"
echo -e "${YELLOW}Install with: brew install jq (macOS) or apt install jq (Linux)${NC}"
