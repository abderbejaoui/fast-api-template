#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Large Files  —  blocks files exceeding size limit
# ─────────────────────────────────────────────────────────────────────────────
set -uo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

DIVIDER="${DIM}──────────────────────────────────────────────────────────────${RESET}"

MAX_KB=500
FOUND=0

for file in "$@"; do
    [ -f "$file" ] || continue

    SIZE_KB=$(( $(wc -c < "$file") / 1024 ))

    if [ "$SIZE_KB" -gt "$MAX_KB" ]; then
        if [ $FOUND -eq 0 ]; then
            echo ""
            echo -e "${CYAN}${BOLD}📦  LARGE FILE CHECK${RESET}  ${DIM}(max: ${MAX_KB} KB)${RESET}"
            echo -e "${DIVIDER}"
            echo -e "${RED}${BOLD}  ✗  Files exceeding size limit${RESET}"
            echo ""
        fi
        FOUND=1
        echo -e "    ${RED}→${RESET}  ${BOLD}${file}${RESET}  ${DIM}(${SIZE_KB} KB — exceeds ${MAX_KB} KB limit)${RESET}"
    fi
done

if [ $FOUND -eq 0 ]; then
    exit 0
fi

echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Option 1:${RESET}  Remove the file from staging:   ${CYAN}git reset HEAD <file>${RESET}"
echo -e "  ${BOLD}Option 2:${RESET}  Add to .gitignore:              ${CYAN}echo '<file>' >> .gitignore${RESET}"
echo -e "  ${BOLD}Option 3:${RESET}  Use Git LFS for large files:    ${CYAN}git lfs track '<pattern>'${RESET}"
echo ""
exit 1
