#!/bin/bash

# AI-DLC Plugin Installer
# Installs the AI-DLC plugin for Claude Code via marketplace or manual copy.

set -euo pipefail

# Resolve the directory containing this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_SKILL="$SCRIPT_DIR/plugins/aidlc-workflow/skills/aidlc"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║       AI-DLC (AI-Driven Development Life Cycle)            ║"
echo "║                    Plugin Installer                        ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verify source skill directory exists
if [ ! -d "$SOURCE_SKILL" ] || [ ! -f "$SOURCE_SKILL/SKILL.md" ]; then
    echo -e "${RED}Error: Skill source not found at $SOURCE_SKILL${NC}"
    echo -e "${RED}Please run this script from the repository root.${NC}"
    exit 1
fi

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo -e "${RED}Error: git is not installed. Please install git first.${NC}"
    exit 1
fi

# Check if claude CLI exists (for plugin method)
HAS_CLAUDE=false
if command -v claude &> /dev/null; then
    HAS_CLAUDE=true
fi

# Handle --update flag for quick re-install
if [ "${1:-}" = "--update" ]; then
    echo -e "${BLUE}Update mode: re-syncing upstream and re-installing...${NC}"
    echo ""

    # Run sync if script exists
    SYNC_SCRIPT="$SCRIPT_DIR/plugins/aidlc-workflow/scripts/sync-rules.sh"
    if [ -f "$SYNC_SCRIPT" ]; then
        echo -e "${BLUE}Step 1/2: Syncing upstream rules...${NC}"
        bash "$SYNC_SCRIPT"
        echo ""
    fi

    # Re-install to all detected locations
    UPDATED=0
    GLOBAL_TARGET="$HOME/.claude/skills/aidlc"
    if [ -d "$GLOBAL_TARGET" ]; then
        echo -e "${BLUE}Step 2/2: Updating global installation...${NC}"
        cp -R "$SOURCE_SKILL/" "$GLOBAL_TARGET/"
        echo -e "${GREEN}  Updated: $GLOBAL_TARGET${NC}"
        UPDATED=$((UPDATED + 1))
    fi

    LOCAL_TARGET="./.claude/skills/aidlc"
    if [ -d "$LOCAL_TARGET" ]; then
        echo -e "${BLUE}Step 2/2: Updating local installation...${NC}"
        cp -R "$SOURCE_SKILL/" "$LOCAL_TARGET/"
        echo -e "${GREEN}  Updated: $LOCAL_TARGET${NC}"
        UPDATED=$((UPDATED + 1))
    fi

    if [ $UPDATED -eq 0 ]; then
        echo -e "${YELLOW}No existing installation found. Run install.sh without --update for first install.${NC}"
        exit 1
    fi

    # Verify
    echo ""
    echo -e "${GREEN}Update complete. $UPDATED installation(s) updated.${NC}"
    exit 0
fi

echo "How would you like to install the AI-DLC plugin?"
echo ""
echo "  1) Plugin marketplace (recommended)"
echo "     - Add this repo as a marketplace, then install via /plugin"
echo "     - Supports /plugin update for easy updates"
echo ""
echo "  2) Manual copy to global skills (~/.claude/skills/aidlc)"
echo "     - Available across all projects"
echo "     - Update with: bash install.sh --update"
echo ""
echo "  3) Manual copy to local skills (./.claude/skills/aidlc)"
echo "     - Only available in current project"
echo "     - Update with: bash install.sh --update"
echo ""
read -p "Enter your choice (1, 2, or 3): " choice

install_skill() {
    local TARGET="$1"
    local TARGET_DIR
    TARGET_DIR="$(dirname "$TARGET")"

    mkdir -p "$TARGET_DIR"

    # Backup existing installation
    if [ -d "$TARGET" ]; then
        echo -e "${YELLOW}  Existing installation found. Creating backup...${NC}"
        local BACKUP="${TARGET}.backup.$(date +%Y%m%d%H%M%S)"
        mv "$TARGET" "$BACKUP"
        echo -e "${YELLOW}  Backup saved to: $BACKUP${NC}"
    fi

    # Copy skill files
    cp -R "$SOURCE_SKILL" "$TARGET"

    # Verify installation
    local FILE_COUNT
    FILE_COUNT=$(find "$TARGET" -name '*.md' | wc -l | tr -d ' ')
    if [ "$FILE_COUNT" -lt 5 ]; then
        echo -e "${RED}  Warning: Only $FILE_COUNT markdown files copied. Installation may be incomplete.${NC}"
        return 1
    fi

    echo -e "${GREEN}  Installed $FILE_COUNT files to: $TARGET${NC}"
    return 0
}

case $choice in
    1)
        echo ""
        if [ "$HAS_CLAUDE" = false ]; then
            echo -e "${YELLOW}Claude CLI not found. Showing manual instructions instead.${NC}"
            echo ""
            echo "Run these commands inside Claude Code:"
            echo ""
            echo -e "  ${BLUE}/plugin marketplace add raphael-shin/aidlc-workflows-skill${NC}"
            echo -e "  ${BLUE}/plugin install aidlc-workflow${NC}"
            echo ""
            echo "Or use a local path:"
            echo ""
            echo -e "  ${BLUE}/plugin marketplace add ${SCRIPT_DIR}${NC}"
            echo -e "  ${BLUE}/plugin install aidlc-workflow${NC}"
        else
            echo -e "${BLUE}Adding marketplace...${NC}"
            if ! claude plugin marketplace add "$SCRIPT_DIR" 2>&1; then
                echo -e "${YELLOW}Marketplace add had issues. You can try manually in Claude Code:${NC}"
                echo -e "  ${BLUE}/plugin marketplace add ${SCRIPT_DIR}${NC}"
            fi
            echo ""
            echo -e "${BLUE}Installing plugin...${NC}"
            if ! claude plugin install aidlc-workflow 2>&1; then
                echo -e "${YELLOW}Plugin install had issues. You can try manually in Claude Code:${NC}"
                echo -e "  ${BLUE}/plugin install aidlc-workflow${NC}"
            fi
            echo ""
            echo -e "${GREEN}Plugin installed via marketplace.${NC}"
            echo -e "${YELLOW}To update later: /plugin update aidlc-workflow${NC}"
        fi
        ;;
    2)
        echo ""
        echo -e "${BLUE}Installing globally...${NC}"
        if install_skill "$HOME/.claude/skills/aidlc"; then
            echo -e "${YELLOW}Note: Global skills are available in all your Claude Code projects.${NC}"
        fi
        ;;
    3)
        echo ""
        echo -e "${BLUE}Installing locally...${NC}"
        if install_skill "./.claude/skills/aidlc"; then
            echo -e "${YELLOW}Note: Local skills are only available in this project directory.${NC}"
        fi
        ;;
    *)
        echo -e "${RED}Invalid choice. Please run the script again and select 1, 2, or 3.${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    Installation Complete!                   ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "To use AI-DLC in Claude Code:"
echo -e "  ${BLUE}/aidlc-workflow:aidlc [your task description]${NC}    (plugin method)"
echo -e "  ${BLUE}/aidlc [your task description]${NC}           (manual method)"
echo ""
echo "To update after upstream changes:"
echo -e "  ${BLUE}bash install.sh --update${NC}               (sync + re-install)"
echo ""
