#!/bin/bash
# Learnings Consolidation Script
# Finds duplicates, marks outdated learnings, reports patterns
#
# Usage:
#   ./scripts/learnings-consolidate.sh           # Full consolidation
#   ./scripts/learnings-consolidate.sh --dry-run  # Report only, no changes
#   ./scripts/learnings-consolidate.sh --report   # Generate report only

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"
PIPELINE_DIR="$BASE_DIR/learnings/dev-pipeline/structured"
DESIGN_DIR="$BASE_DIR/learnings/design-pipeline/structured"
REPORT_FILE="$BASE_DIR/learnings/consolidation-report.md"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Check if jq is available
if ! command -v jq &> /dev/null; then
    echo -e "${RED}Error: jq is not installed. Install with: brew install jq${NC}"
    exit 1
fi

# Parse arguments
DRY_RUN=false
REPORT_ONLY=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --dry-run) DRY_RUN=true; shift ;;
        --report) REPORT_ONLY=true; shift ;;
        -h|--help)
            echo "Usage: $0 [--dry-run] [--report]"
            echo "  --dry-run  Report only, no changes"
            echo "  --report   Generate report only"
            exit 0
            ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; exit 1 ;;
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
TOTAL=$(echo "$ALL_LEARNINGS" | jq 'length')

echo -e "${BLUE}=== Learnings Consolidation ===${NC}"
echo -e "Total learnings: ${GREEN}$TOTAL${NC}"
echo ""

# === STEP 1: Find potential duplicates ===
echo -e "${CYAN}--- Step 1: Duplicate Detection ---${NC}"

# Compare patterns on similarity (simple word overlap)
DUPLICATES=$(echo "$ALL_LEARNINGS" | jq -r '
  [range(length)] as $indices |
  [
    $indices[] as $i |
    $indices[] as $j |
    select($i < $j) |
    {
      i: $i,
      j: $j,
      pattern_i: .[$i].pattern,
      pattern_j: .[$j].pattern,
      tags_i: .[$i].tags,
      tags_j: .[$j].tags,
      conf_i: .[$i].confidence,
      conf_j: .[$j].confidence,
      # Check tag overlap
      shared_tags: ([.[$i].tags[], .[$j].tags[]] | group_by(.) | map(select(length > 1)) | length),
      total_tags: ([.[$i].tags[], .[$j].tags[]] | unique | length)
    } |
    select(.shared_tags > 0 and (.shared_tags / .total_tags) > 0.5) |
    select(
      (.pattern_i | ascii_downcase | split(" ")) as $words_i |
      (.pattern_j | ascii_downcase | split(" ")) as $words_j |
      ([$words_i[] as $w | select([$words_j[] | select(. == $w)] | length > 0)] | length) as $shared |
      ($words_i | length) as $len_i |
      ($words_j | length) as $len_j |
      (if $len_i < $len_j then $len_i else $len_j end) as $min_len |
      ($shared / $min_len) > 0.5
    )
  ]
')

DUP_COUNT=$(echo "$DUPLICATES" | jq 'length')
echo -e "Potential duplicates found: ${YELLOW}$DUP_COUNT${NC}"

if [ "$DUP_COUNT" -gt 0 ]; then
    echo ""
    echo "$DUPLICATES" | jq -r '.[] | "  Pair: \"\(.pattern_i)\" <-> \"\(.pattern_j)\"\n    Confidence: \(.conf_i) vs \(.conf_j) | Shared tags: \(.shared_tags)/\(.total_tags)\n"'
fi

# === STEP 2: Find outdated learnings ===
echo -e "${CYAN}--- Step 2: Outdated Learnings ---${NC}"

TODAY=$(date +%Y-%m-%d)
NINETY_DAYS_AGO=$(date -v-90d +%Y-%m-%d 2>/dev/null || date -d "90 days ago" +%Y-%m-%d 2>/dev/null || echo "2025-12-04")

DEPRECATED=$(echo "$ALL_LEARNINGS" | jq --arg cutoff "$NINETY_DAYS_AGO" '[
  .[] |
  select(.deprecated != true) |
  select(.confidence < 0.3) |
  select(.lastUsed < $cutoff)
]')

DEP_COUNT=$(echo "$DEPRECATED" | jq 'length')
echo -e "Outdated (confidence < 0.3 and > 90 days unused): ${YELLOW}$DEP_COUNT${NC}"

if [ "$DEP_COUNT" -gt 0 ]; then
    echo ""
    echo "$DEPRECATED" | jq -r '.[] | "  - \(.pattern) (confidence: \(.confidence), last used: \(.lastUsed))"'
fi

# === STEP 3: Top learnings per domain ===
echo ""
echo -e "${CYAN}--- Step 3: Top Learnings per Domain ---${NC}"

for DOMAIN in security architecture execution testing design pipeline data performance; do
    TOP=$(echo "$ALL_LEARNINGS" | jq --arg tag "$DOMAIN" '[.[] | select(.deprecated != true) | select(.tags | index($tag))] | sort_by(-.confidence) | .[0:3]')
    COUNT=$(echo "$TOP" | jq 'length')

    if [ "$COUNT" -gt 0 ]; then
        echo ""
        echo -e "  ${GREEN}$DOMAIN${NC} ($COUNT):"
        echo "$TOP" | jq -r '.[] | "    [\(.confidence)] \(.pattern)"'
    fi
done

# === STEP 4: Generate report ===
echo ""
echo -e "${CYAN}--- Step 4: Generate Report ---${NC}"

ACTIVE=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.deprecated != true)] | length')
HIGH_CONF=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.confidence >= 0.8 and .deprecated != true)] | length')
LOW_CONF=$(echo "$ALL_LEARNINGS" | jq '[.[] | select(.confidence < 0.3 and .deprecated != true)] | length')

cat > "$REPORT_FILE" << EOF
# Learnings Consolidation Report

**Date:** $TODAY
**Total learnings:** $TOTAL
**Active:** $ACTIVE
**High confidence (>= 0.8):** $HIGH_CONF
**Low confidence (< 0.3):** $LOW_CONF

## Actions

### Potential Duplicates ($DUP_COUNT)
$(echo "$DUPLICATES" | jq -r 'if length > 0 then .[] | "- \"\(.pattern_i)\" <-> \"\(.pattern_j)\" (confidence: \(.conf_i) vs \(.conf_j))" else "No duplicates found." end')

### Outdated ($DEP_COUNT)
$(echo "$DEPRECATED" | jq -r 'if length > 0 then .[] | "- \(.pattern) (confidence: \(.confidence), last used: \(.lastUsed))" else "No outdated learnings." end')

## Top Patterns per Domain

$(for DOMAIN in security architecture execution testing design pipeline data performance; do
    TOP=$(echo "$ALL_LEARNINGS" | jq --arg tag "$DOMAIN" '[.[] | select(.deprecated != true) | select(.tags | index($tag))] | sort_by(-.confidence) | .[0:3]')
    COUNT=$(echo "$TOP" | jq 'length')
    if [ "$COUNT" -gt 0 ]; then
        echo "### $DOMAIN"
        echo "$TOP" | jq -r '.[] | "- [\(.confidence)] \(.pattern)"'
        echo ""
    fi
done)

## Summary

- **Health:** $(if [ "$LOW_CONF" -gt "$HIGH_CONF" ]; then echo "ATTENTION NEEDED - more low than high confidence learnings"; elif [ "$DEP_COUNT" -gt 5 ]; then echo "CLEANUP NEEDED - $DEP_COUNT outdated learnings"; else echo "GOOD - most learnings are active and reliable"; fi)
- **Recommendation:** $(if [ "$DUP_COUNT" -gt 3 ]; then echo "Merge duplicates manually - keep the highest confidence entry"; else echo "No immediate action needed"; fi)
EOF

echo -e "Report written to: ${GREEN}$REPORT_FILE${NC}"

# === STEP 5: Mark deprecated (only if not dry-run) ===
if [ "$DRY_RUN" = false ] && [ "$REPORT_ONLY" = false ] && [ "$DEP_COUNT" -gt 0 ]; then
    echo ""
    echo -e "${CYAN}--- Step 5: Mark Deprecated ---${NC}"

    for FILE in "${ALL_FILES[@]}"; do
        UPDATED=$(jq --arg cutoff "$NINETY_DAYS_AGO" '[
          .[] |
          if (.deprecated != true) and (.confidence < 0.3) and (.lastUsed < $cutoff)
          then . + {deprecated: true}
          else .
          end
        ]' "$FILE")

        CHANGES=$(diff <(jq '.' "$FILE") <(echo "$UPDATED" | jq '.') 2>/dev/null | grep -c "^[<>]" || true)

        if [ "$CHANGES" -gt 0 ]; then
            echo "$UPDATED" | jq '.' > "$FILE"
            echo -e "  ${YELLOW}Updated:${NC} $FILE ($CHANGES changes)"
        fi
    done

    echo -e "${GREEN}Deprecated learnings marked.${NC}"
else
    if [ "$DRY_RUN" = true ]; then
        echo -e "${YELLOW}Dry-run mode - no changes made.${NC}"
    fi
fi

echo ""
echo -e "${GREEN}=== Consolidation Complete ===${NC}"
