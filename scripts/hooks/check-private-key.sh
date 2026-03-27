#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Private Key Detection  —  prevents secrets from being committed
# ─────────────────────────────────────────────────────────────────────────────
set -uo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

DIVIDER="${DIM}──────────────────────────────────────────────────────────────${RESET}"

PATTERNS=(
    "-----BEGIN RSA PRIVATE KEY-----"
    "-----BEGIN DSA PRIVATE KEY-----"
    "-----BEGIN EC PRIVATE KEY-----"
    "-----BEGIN OPENSSH PRIVATE KEY-----"
    "-----BEGIN PGP PRIVATE KEY BLOCK-----"
    "-----BEGIN PRIVATE KEY-----"
)

FOUND=0

for file in "$@"; do
    [ -f "$file" ] || continue

    for pattern in "${PATTERNS[@]}"; do
        MATCH=$(grep -n "$pattern" "$file" 2>/dev/null || true)
        if [ -n "$MATCH" ]; then
            if [ $FOUND -eq 0 ]; then
                echo ""
                echo -e "${RED}${BOLD}🔑  PRIVATE KEY DETECTED${RESET}"
                echo -e "${DIVIDER}"
                echo -e "${RED}${BOLD}  ✗  Private key or secret found in staged files!${RESET}"
                echo ""
            fi
            FOUND=1

            LINE_NUM=$(echo "$MATCH" | head -1 | cut -d: -f1)
            echo -e "    ${RED}→${RESET}  ${BOLD}${file}${RESET}:${CYAN}${LINE_NUM}${RESET}  ${DIM}(contains: ${pattern})${RESET}"
        fi
    done
done

if [ $FOUND -eq 0 ]; then
    exit 0
fi

echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${RED}${BOLD}NEVER commit private keys to a repository!${RESET}"
echo ""
echo -e "  ${BOLD}Step 1:${RESET}  Remove from staging:    ${CYAN}git reset HEAD <file>${RESET}"
echo -e "  ${BOLD}Step 2:${RESET}  Add to .gitignore:      ${CYAN}echo '<file>' >> .gitignore${RESET}"
echo -e "  ${BOLD}Step 3:${RESET}  Use environment variables or a secrets manager instead."
echo ""
echo -e "  ${DIM}If this was already pushed, rotate the key immediately.${RESET}"
echo ""
exit 1
