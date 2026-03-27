#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: MyPy  —  static type checking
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
echo -e "${CYAN}${BOLD}🔒  MYPY TYPE CHECK${RESET}"
echo -e "${DIVIDER}"

OUTPUT=$(uv run mypy --config-file=pyproject.toml src 2>&1) && EXIT=0 || EXIT=$?

if [ $EXIT -eq 0 ]; then
    echo -e "${GREEN}${BOLD}  ✓  No type errors found${RESET}"
    echo ""
    exit 0
fi

echo -e "${RED}${BOLD}  ✗  Type errors detected${RESET}"
echo ""

while IFS= read -r line; do
    if echo "$line" | grep -q ": error:"; then
        FILE=$(echo "$line" | cut -d: -f1)
        LINE_NUM=$(echo "$line" | cut -d: -f2)
        ERROR_MSG=$(echo "$line" | sed 's/^[^:]*:[^:]*: error: //')

        echo -e "    ${RED}✗${RESET}  ${BOLD}${FILE}${RESET}:${CYAN}${LINE_NUM}${RESET}"
        echo -e "       ${ERROR_MSG}"
        echo ""
    elif echo "$line" | grep -q "Found [0-9]"; then
        echo -e "  ${DIM}${line}${RESET}"
    fi
done <<< "$OUTPUT"

echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Type errors must be fixed manually.${RESET} Common fixes:"
echo ""
echo -e "    ${DIM}•${RESET} ${BOLD}Wrong type in assignment${RESET}       → Change the variable annotation or the value"
echo -e "    ${DIM}•${RESET} ${BOLD}Incompatible argument type${RESET}     → Pass the correct type to the function"
echo -e "    ${DIM}•${RESET} ${BOLD}Missing type annotation${RESET}        → Add type hints:  ${CYAN}def foo(x: int) -> str:${RESET}"
echo -e "    ${DIM}•${RESET} ${BOLD}Missing return type${RESET}            → Add return type:  ${CYAN}def foo() -> None:${RESET}"
echo -e "    ${DIM}•${RESET} ${BOLD}Module has no attribute${RESET}        → Check the import or add a type stub"
echo ""
echo -e "  ${BOLD}Run manually:${RESET}   ${CYAN}uv run mypy src${RESET}"
echo -e "  ${BOLD}Or use Make:${RESET}    ${CYAN}make type-check${RESET}"
echo ""
echo -e "  ${DIM}Docs: https://mypy.readthedocs.io/en/stable/error_code_list.html${RESET}"
echo ""
exit $EXIT
