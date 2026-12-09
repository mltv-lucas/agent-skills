#!/usr/bin/env bash
set -euo pipefail

# Scaffold a new QA Polish Loop run directory with board.md, tickets/, and screenshots/.
# Usage: init_qa_run.sh <run-slug> [base-dir]
# Example: init_qa_run.sh "checkout-polish" "docs/qa"

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ] || [ -z "${1:-}" ]; then
  echo "Usage: $0 <run-slug> [base-dir]"
  echo "  run-slug  Short identifier (e.g. 'home-redesign' or 'commute-flow')"
  echo "  base-dir  Parent directory for QA runs (default: docs/qa)"
  exit 1
fi

RAW_SLUG="$1"
BASE_DIR="${2:-docs/qa}"
DATE_STR="$(date +%Y-%m-%d)"
SLUG="$(printf '%s' "$RAW_SLUG" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
RUN_ID="${DATE_STR}-${SLUG}"
RUN_DIR="${BASE_DIR%/}/${RUN_ID}"

mkdir -p "$RUN_DIR/tickets" "$RUN_DIR/screenshots"

BOARD_FILE="$RUN_DIR/board.md"
if [ ! -f "$BOARD_FILE" ]; then
  cat > "$BOARD_FILE" <<EOF
# QA Polish Report — ${RAW_SLUG}

- **Run ID**: \`${RUN_ID}\`
- **Date**: \`${DATE_STR}\`
- **Target**: \`<Platform(s) · Build/Commit · Themes Tested>\`
- **Status**: \`IN_PROGRESS\`
- **Rounds Completed**: \`0 / 5\`
- **Done-When Gate**: \`0 open P0 / P1 / P2\` + E2E smoke pass + automated checks green

## Test Charter (User Journeys)
1. [ ] **Journey 1**: <Describe end-to-end user story>

## Ticket Board

| ID | Severity | Type | Summary | Status | Round Opened | Round Verified | Ticket |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :--- |
| — | — | — | *(No tickets filed yet)* | — | — | — | — |

## Round History
- **Preflight**: Initialized QA run directory \`${RUN_DIR}\`.

## Before / After Visual Gallery (Human Review)
*(Populated as tickets are verified with Before & After screenshots.)*

## Deferred \`P3-Polish\` Ideas (Optional for Human)
- *(None yet)*
EOF
fi

echo "Initialized QA run at: $RUN_DIR"
echo "  Board:       $BOARD_FILE"
echo "  Tickets:     $RUN_DIR/tickets"
echo "  Screenshots: $RUN_DIR/screenshots"
