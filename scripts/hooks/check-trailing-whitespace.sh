#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Trailing Whitespace  —  detects trailing spaces/tabs
# ─────────────────────────────────────────────────────────────────────────────
set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

DIVIDER="${DIM}──────────────────────────────────────────────────────────────${RESET}"

FOUND=0

for file in "$@"; do
    [ -f "$file" ] || continue

    MATCHES=$(grep -rnP '[ \t]+$' "$file" 2>/dev/null || true)

    if [ -n "$MATCHES" ]; then
        if [ $FOUND -eq 0 ]; then
            echo ""
            echo -e "${CYAN}${BOLD}🧹  TRAILING WHITESPACE${RESET}"
            echo -e "${DIVIDER}"
            echo -e "${RED}${BOLD}  ✗  Trailing whitespace found${RESET}"
            echo ""
        fi
        FOUND=1

        while IFS= read -r match; do
            LINE_NUM=$(echo "$match" | cut -d: -f1)
            echo -e "    ${RED}→${RESET}  ${BOLD}${file}${RESET}:${CYAN}${LINE_NUM}${RESET}  ${DIM}(trailing spaces at end of line)${RESET}"
        done <<< "$MATCHES"
    fi
done

if [ $FOUND -eq 0 ]; then
    exit 0
fi

echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Auto-fix all files:${RESET}  ${CYAN}sed -i '' 's/[[:space:]]*\$//' <file>${RESET}"
echo -e "  ${BOLD}Or just re-commit:${RESET}   The pre-commit hook already stripped the whitespace."
echo -e "                      Just ${CYAN}git add${RESET} the changed files and commit again."
echo ""

# Actually fix the files (like the original hook does)
for file in "$@"; do
    [ -f "$file" ] || continue
    if grep -qP '[ \t]+$' "$file" 2>/dev/null; then
        sed -i '' 's/[[:space:]]*$//' "$file"
    fi
done

exit 1
