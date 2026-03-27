#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Merge Conflicts  —  catches leftover conflict markers
# ─────────────────────────────────────────────────────────────────────────────
set -uo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

DIVIDER="${DIM}──────────────────────────────────────────────────────────────${RESET}"

FOUND=0

for file in "$@"; do
    [ -f "$file" ] || continue

    # Skip markdown/docs — they may contain conflict marker examples
    case "$file" in
        *.md|docs/*) continue ;;
    esac

    MATCHES=$(grep -n '^<\{7\} \|^>\{7\} \|^=\{7\}$' "$file" 2>/dev/null || true)

    if [ -n "$MATCHES" ]; then
        if [ $FOUND -eq 0 ]; then
            echo ""
            echo -e "${CYAN}${BOLD}⚔️   MERGE CONFLICT CHECK${RESET}"
            echo -e "${DIVIDER}"
            echo -e "${RED}${BOLD}  ✗  Merge conflict markers found${RESET}"
            echo ""
        fi
        FOUND=1

        while IFS= read -r match; do
            LINE_NUM=$(echo "$match" | cut -d: -f1)
            MARKER=$(echo "$match" | cut -d: -f2-)
            echo -e "    ${RED}→${RESET}  ${BOLD}${file}${RESET}:${CYAN}${LINE_NUM}${RESET}  ${DIM}${MARKER}${RESET}"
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
echo -e "  Open each file above and resolve the conflict by choosing one side:"
echo ""
echo -e "    ${DIM}<<<<<<<${RESET} HEAD"
echo -e "    ${GREEN}your changes${RESET}"
echo -e "    ${DIM}=======${RESET}"
echo -e "    ${CYAN}incoming changes${RESET}"
echo -e "    ${DIM}>>>>>>>${RESET} branch-name"
echo ""
echo -e "  Remove the markers and keep the correct code, then ${CYAN}git add${RESET} and commit."
echo ""
exit 1
