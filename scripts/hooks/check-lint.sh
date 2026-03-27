#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Ruff Lint  —  checks for code quality issues
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail
source "$(dirname "$0")/_common.sh"
check_uv

echo ""
echo -e "${CYAN}${BOLD}🔍  RUFF LINT${RESET}"
echo -e "${DIVIDER}"

OUTPUT=$(uv run ruff check --force-exclude "$@" 2>&1) && EXIT=0 || EXIT=$?

if [ $EXIT -eq 0 ]; then
    echo -e "${GREEN}${BOLD}  ✓  No lint issues found${RESET}"
    echo ""
    exit 0
fi

echo -e "${RED}${BOLD}  ✗  Lint errors detected${RESET}"
echo ""
echo "$OUTPUT"
echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Auto-fix${RESET} safe issues:          ${CYAN}uv run ruff check --fix src tests${RESET}"
echo -e "  ${BOLD}Auto-fix${RESET} including unsafe:     ${CYAN}uv run ruff check --fix --unsafe-fixes src tests${RESET}"
echo -e "  ${BOLD}Fix all${RESET} (lint + format):       ${CYAN}make format${RESET}"
echo ""
echo -e "  ${DIM}Rules reference: https://docs.astral.sh/ruff/rules/${RESET}"
echo ""
exit $EXIT
