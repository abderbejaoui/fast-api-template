#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: YAML / TOML  —  validates config file syntax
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

    EXT="${file##*.}"
    ERROR=""

    if [[ "$EXT" == "yaml" || "$EXT" == "yml" ]]; then
        ERROR=$(uv run python3 -c "
import yaml, sys
try:
    yaml.safe_load(open('$file'))
except yaml.YAMLError as e:
    print(e)
    sys.exit(1)
" 2>&1) && continue
    elif [[ "$EXT" == "toml" ]]; then
        ERROR=$(uv run python3 -c "
import tomllib, sys
try:
    tomllib.load(open('$file', 'rb'))
except Exception as e:
    print(e)
    sys.exit(1)
" 2>&1) && continue
    else
        continue
    fi

    if [ $FOUND -eq 0 ]; then
        echo ""
        echo -e "${CYAN}${BOLD}📋  CONFIG FILE SYNTAX${RESET}"
        echo -e "${DIVIDER}"
        echo -e "${RED}${BOLD}  ✗  Invalid config file syntax${RESET}"
        echo ""
    fi
    FOUND=1

    echo -e "    ${RED}→${RESET}  ${BOLD}${file}${RESET}"
    echo -e "       ${DIM}${ERROR}${RESET}"
    echo ""
done

if [ $FOUND -eq 0 ]; then
    exit 0
fi

echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  Check the syntax of the file above. Common issues:"
echo ""
echo -e "    ${DIM}•${RESET} ${BOLD}YAML${RESET}: incorrect indentation, missing colons, tabs instead of spaces"
echo -e "    ${DIM}•${RESET} ${BOLD}TOML${RESET}: unclosed brackets, missing quotes, duplicate keys"
echo ""
echo -e "  ${DIM}Tip: use an editor with YAML/TOML syntax highlighting to spot errors.${RESET}"
echo ""
exit 1
