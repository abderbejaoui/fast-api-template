#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Hook: Commitizen  —  validates commit message format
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

COMMIT_MSG_FILE="$1"
COMMIT_MSG=$(head -n 1 "$COMMIT_MSG_FILE")

echo ""
echo -e "${CYAN}${BOLD}📝  COMMIT MESSAGE CHECK${RESET}"
echo -e "${DIVIDER}"

uv run cz check --commit-msg-file "$COMMIT_MSG_FILE" > /dev/null 2>&1 && EXIT=0 || EXIT=$?

if [ $EXIT -eq 0 ]; then
    echo -e "${GREEN}${BOLD}  ✓  Commit message is valid${RESET}"
    echo ""
    exit 0
fi

echo -e "${RED}${BOLD}  ✗  Invalid commit message${RESET}"
echo ""
echo -e "  ${BOLD}Your message:${RESET}    ${RED}\"${COMMIT_MSG}\"${RESET}"
echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  📋 REQUIRED FORMAT${RESET}"
echo ""
echo -e "  ${BOLD}Template:${RESET}   ${CYAN}<type>(<scope>): <description>${RESET}"
echo -e "  ${DIM}            scope is optional${RESET}"
echo ""
echo -e "  ${BOLD}Valid types:${RESET}"
echo ""
echo -e "    ${GREEN}feat${RESET}        A new feature"
echo -e "    ${GREEN}fix${RESET}         A bug fix"
echo -e "    ${GREEN}docs${RESET}        Documentation only changes"
echo -e "    ${GREEN}style${RESET}       Formatting, missing semicolons, etc. (no code change)"
echo -e "    ${GREEN}refactor${RESET}    Code change that neither fixes a bug nor adds a feature"
echo -e "    ${GREEN}perf${RESET}        Performance improvement"
echo -e "    ${GREEN}test${RESET}        Adding or correcting tests"
echo -e "    ${GREEN}build${RESET}       Changes to build system or dependencies"
echo -e "    ${GREEN}ci${RESET}          Changes to CI configuration"
echo -e "    ${GREEN}chore${RESET}       Other changes that don't modify src or test files"
echo -e "    ${GREEN}revert${RESET}      Reverts a previous commit"
echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ✅ EXAMPLES OF VALID MESSAGES${RESET}"
echo ""
echo -e "    ${GREEN}feat: add user registration endpoint${RESET}"
echo -e "    ${GREEN}fix(auth): correct token expiration calculation${RESET}"
echo -e "    ${GREEN}docs: update API examples in README${RESET}"
echo -e "    ${GREEN}refactor: extract database logic into service layer${RESET}"
echo -e "    ${GREEN}test: add unit tests for payment module${RESET}"
echo -e "    ${GREEN}chore: bump ruff to v0.10${RESET}"
echo ""
echo -e "${DIVIDER}"
echo -e "${YELLOW}${BOLD}  ⚡ HOW TO FIX${RESET}"
echo ""
echo -e "  ${BOLD}Option 1:${RESET}  Use the interactive helper:   ${CYAN}make cz${RESET}"
echo -e "  ${BOLD}Option 2:${RESET}  Rewrite your message manually:"
echo ""
echo -e "             ${CYAN}git commit -m \"feat: <your description>\"${RESET}"
echo ""
echo -e "  ${DIM}Spec: https://www.conventionalcommits.org/en/v1.0.0/${RESET}"
echo ""
exit $EXIT
