#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Shared setup for all hook scripts
# Source this at the top of every hook:  source "$(dirname "$0")/_common.sh"
# ─────────────────────────────────────────────────────────────────────────────

# Ensure uv is in PATH (installed to ~/.local/bin or ~/.cargo/bin)
for p in "$HOME/.local/bin" "$HOME/.cargo/bin"; do
    [[ -d "$p" ]] && [[ ":$PATH:" != *":$p:"* ]] && export PATH="$p:$PATH"
done

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

DIVIDER="${DIM}──────────────────────────────────────────────────────────────${RESET}"

# Verify uv is available
check_uv() {
    if ! command -v uv &> /dev/null; then
        echo ""
        echo -e "${RED}${BOLD}  ⚠  SETUP ERROR: 'uv' not found in PATH${RESET}"
        echo ""
        echo -e "  ${BOLD}Install uv:${RESET}    ${CYAN}curl -LsSf https://astral.sh/uv/install.sh | sh${RESET}"
        echo -e "  ${BOLD}Then run:${RESET}      ${CYAN}make dev${RESET}"
        echo ""
        exit 1
    fi
}
