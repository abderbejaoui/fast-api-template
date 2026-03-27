#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Ruff Format  —  checks code formatting
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

DIVIDER="${DIM}──────────────────────────────────────────────────────────────${RESET}"

echo ""
echo -e "${CYAN}${BOLD}🎨  RUFF FORMAT${RESET}"
echo -e "${DIVIDER}"

OUTPUT=$(uv run ruff format --check --force-exclude "$@" 2>&1) && EXIT=0 || EXIT=$?

if [ $EXIT -eq 0 ]; then
    echo -e "${GREEN}${BOLD}  ✓  All files properly formatted${RESET}"
    echo ""
    exit 0
fi

echo -e "${RED}${BOLD}  ✗  Formatting issues detected${RESET}"
echo ""

UNFORMATTED=$(echo "$OUTPUT" | grep "^Would reformat:" | sed 's/Would reformat: //' || true)
if [ -n "$UNFORMATTED" ]; then
    echo -e "  ${BOLD}Files that need formatting:${RESET}"
    echo ""
    while IFS= read -r file; do
        echo -e "    ${RED}→${RESET}  ${file}"
    done <<< "$UNFORMATTED"
    echo ""
fi

echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Format all files:${RESET}    ${CYAN}uv run ruff format src tests${RESET}"
echo -e "  ${BOLD}Or use Make:${RESET}         ${CYAN}make format${RESET}"
echo ""
echo -e "  ${DIM}The formatter will apply changes automatically — just re-stage and commit.${RESET}"
echo ""
exit $EXIT
