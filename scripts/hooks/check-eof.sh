#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: End of File  —  ensures files end with a single newline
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
    [ -s "$file" ] || continue  # skip empty files

    # Check if file ends with newline
    if [ "$(tail -c 1 "$file" | wc -l)" -eq 0 ]; then
        if [ $FOUND -eq 0 ]; then
            echo ""
            echo -e "${CYAN}${BOLD}📄  END OF FILE CHECK${RESET}"
            echo -e "${DIVIDER}"
            echo -e "${RED}${BOLD}  ✗  Files missing final newline${RESET}"
            echo ""
        fi
        FOUND=1
        echo -e "    ${RED}→${RESET}  ${BOLD}${file}${RESET}  ${DIM}(no newline at end of file)${RESET}"

        # Fix it
        echo "" >> "$file"
    fi
done

if [ $FOUND -eq 0 ]; then
    exit 0
fi

echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Already fixed!${RESET}  The hook added the missing newline."
echo -e "  Just ${CYAN}git add${RESET} the changed files and commit again."
echo ""
exit 1
