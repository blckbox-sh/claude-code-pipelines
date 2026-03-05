#!/bin/bash
# Learnings Query Script
# Search structured pipeline and design learnings
#
# Usage:
#   ./scripts/learnings-query.sh --tag security
#   ./scripts/learnings-query.sh --project my-app
#   ./scripts/learnings-query.sh --confidence 0.8
#   ./scripts/learnings-query.sh --source senior-architect
#   ./scripts/learnings-query.sh --deprecated
#   ./scripts/learnings-query.sh --all

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
PIPELINE_DIR="$BASE_DIR/learnings/dev-pipeline/structured"
DESIGN_DIR="$BASE_DIR/learnings/design-pipeline/structured"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --tag TAG           Filter by tag (e.g. security, prisma)"
    echo "  --project PROJECT   Filter by project (e.g. my-app)"
    echo "  --confidence MIN    Filter by minimum confidence (0.0-1.0)"
    echo "  --source AGENT      Filter by source agent (e.g. senior-architect)"
    echo "  --deprecated        Show only deprecated learnings"
    echo "  --all               Show all learnings"
    echo "  --stats             Show statistics"
    echo "  --top N             Show top N learnings by confidence (default: 10)"
    echo "  -h, --help          Show this help"
    exit 0
}

# Check if jq is available
if ! command -v jq &> /dev/null; then
    echo -e "${RED}Error: jq is not installed. Install with: brew install jq${NC}"
    exit 1
fi

# Parse arguments
TAG=""
PROJECT=""
MIN_CONFIDENCE=""
SOURCE=""
SHOW_DEPRECATED=false
SHOW_ALL=false
SHOW_STATS=false
TOP_N=10

while [[ $# -gt 0 ]]; do
    case $1 in
        --tag) TAG="$2"; shift 2 ;;
        --project) PROJECT="$2"; shift 2 ;;
        --confidence) MIN_CONFIDENCE="$2"; shift 2 ;;
        --source) SOURCE="$2"; shift 2 ;;
        --deprecated) SHOW_DEPRECATED=true; shift ;;
        --all) SHOW_ALL=true; shift ;;
        --stats) SHOW_STATS=true; shift ;;
        --top) TOP_N="$2"; shift 2 ;;
        -h|--help) usage ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; usage ;;
    esac
done

# Collect all JSON files
ALL_FILES=()
if [ -d "$PIPELINE_DIR" ]; then
    while IFS= read -r f; do
        ALL_FILES+=("$f")
    done < <(find "$PIPELINE_DIR" -name "*.json" -type f 2>/dev/null)
fi
if [ -d "$DESIGN_DIR" ]; then
    while IFS= read -r f; do
        ALL_FILES+=("$f")
    done < <(find "$DESIGN_DIR" -name "*.json" -type f 2>/dev/null)
fi

if [ ${#ALL_FILES[@]} -eq 0 ]; then
    echo -e "${YELLOW}No learnings files found.${NC}"
    exit 0
fi

# Combine all learnings
ALL_LEARNINGS=$(cat "${ALL_FILES[@]}" | jq -s 'add')

# Build jq filter
FILTER="."

if [ "$SHOW_DEPRECATED" = true ]; then
    FILTER="$FILTER | map(select(.deprecated == true))"
elif [ "$SHOW_ALL" != true ]; then
    FILTER="$FILTER | map(select(.deprecated != true))"
fi

if [ -n "$TAG" ]; then
    FILTER="$FILTER | map(select(.tags | index(\"$TAG\")))"
fi

if [ -n "$PROJECT" ]; then
    FILTER="$FILTER | map(select(.project == \"$PROJECT\"))"
fi

if [ -n "$MIN_CONFIDENCE" ]; then
    FILTER="$FILTER | map(select(.confidence >= $MIN_CONFIDENCE))"
fi

if [ -n "$SOURCE" ]; then
    FILTER="$FILTER | map(select(.source == \"$SOURCE\"))"
fi

# Sort by confidence (high to low)
FILTER="$FILTER | sort_by(-.confidence)"

if [ "$SHOW_STATS" = true ]; then
    echo -e "${BLUE}=== Learnings Statistics ===${NC}"
    echo ""

    TOTAL=$(echo "$ALL_LEARNINGS" | jq 'length')
    ACTIVE=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.deprecated != true)] | length')
    DEPRECATED=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.deprecated == true)] | length')
    HIGH_CONF=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.confidence >= 0.8 and .deprecated != true)] | length')
    LOW_CONF=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.confidence < 0.3 and .deprecated != true)] | length')

    echo -e "Total learnings:        ${GREEN}$TOTAL${NC}"
    echo -e "Active:                 ${GREEN}$ACTIVE${NC}"
    echo -e "Deprecated:             ${YELLOW}$DEPRECATED${NC}"
    echo -e "High confidence (>0.8): ${GREEN}$HIGH_CONF${NC}"
    echo -e "Low confidence (<0.3):  ${RED}$LOW_CONF${NC}"
    echo ""

    echo -e "${BLUE}--- Per Tag ---${NC}"
    echo "$ALL_LEARNINGS" | jq -r '[.[] | select(.deprecated != true) | .tags[]] | group_by(.) | map({tag: .[0], count: length}) | sort_by(-.count) | .[] | "\(.tag): \(.count)"'
    echo ""

    echo -e "${BLUE}--- Per Source ---${NC}"
    echo "$ALL_LEARNINGS" | jq -r '[.[] | select(.deprecated != true)] | group_by(.source) | map({source: .[0].source, count: length, avg_confidence: ([.[].confidence] | add / length * 100 | round / 100)}) | sort_by(-.count) | .[] | "\(.source): \(.count) learnings (avg confidence: \(.avg_confidence))"'
    echo ""

    echo -e "${BLUE}--- Per Project ---${NC}"
    echo "$ALL_LEARNINGS" | jq -r '[.[] | select(.deprecated != true)] | group_by(.project) | map({project: .[0].project, count: length}) | sort_by(-.count) | .[] | "\(.project): \(.count)"'

    exit 0
fi

# Apply filter and show results
RESULTS=$(echo "$ALL_LEARNINGS" | jq "$FILTER | .[:$TOP_N]")
COUNT=$(echo "$RESULTS" | jq 'length')

if [ "$COUNT" -eq 0 ]; then
    echo -e "${YELLOW}No learnings found matching these filters.${NC}"
    exit 0
fi

echo -e "${BLUE}=== $COUNT Learnings found ===${NC}"
echo ""

echo "$RESULTS" | jq -r '.[] | "[\(.confidence | tostring | .[0:4])] \(.pattern)\n  Context: \(.context)\n  Outcome: \(.outcome)\n  Tags: \(.tags | join(", "))\n  Source: \(.source) | Uses: \(.uses) | Last: \(.lastUsed)\n"'
