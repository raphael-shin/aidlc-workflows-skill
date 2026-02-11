#!/bin/bash

# AI-DLC Plugin Installer
# Installs the AI-DLC plugin for Claude Code via marketplace or manual copy.

set -e

# Resolve the directory containing this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

echo "How would you like to install the AI-DLC plugin?"
echo ""
echo "  1) Plugin marketplace (recommended)"
echo "     - Add this repo as a marketplace, then install via /plugin"
echo "     - Supports /plugin update for easy updates"
echo ""
echo "  2) Manual copy to global skills (~/.claude/skills/aidlc)"
echo "     - Legacy method, available across all projects"
echo ""
echo "  3) Manual copy to local skills (./.claude/skills/aidlc)"
echo "     - Legacy method, only available in current project"
echo ""
read -p "Enter your choice (1, 2, or 3): " choice

case $choice in
    1)
        echo ""
        if [ "$HAS_CLAUDE" = false ]; then
            echo -e "${YELLOW}Claude CLI not found. Showing manual instructions instead.${NC}"
            echo ""
            echo "Run these commands inside Claude Code:"
            echo ""
            echo -e "  ${BLUE}/plugin marketplace add ${SCRIPT_DIR}${NC}"
            echo -e "  ${BLUE}/plugin install aidlc@aidlc-workflows${NC}"
            echo ""
            echo "Or if this repo is on GitHub:"
            echo ""
            echo -e "  ${BLUE}/plugin marketplace add <owner>/<repo>${NC}"
            echo -e "  ${BLUE}/plugin install aidlc@aidlc-workflows${NC}"
        else
            echo -e "${BLUE}Adding marketplace...${NC}"
            claude plugin marketplace add "$SCRIPT_DIR" 2>/dev/null || true
            echo ""
            echo -e "${BLUE}Installing plugin...${NC}"
            claude plugin install aidlc@aidlc-workflows 2>/dev/null || true
            echo ""
            echo -e "${GREEN}Plugin installed via marketplace.${NC}"
            echo -e "${YELLOW}To update later: /plugin update aidlc@aidlc-workflows${NC}"
        fi
        ;;
    2)
        echo ""
        echo -e "${BLUE}Installing globally...${NC}"
        TARGET="$HOME/.claude/skills/aidlc"
        mkdir -p "$HOME/.claude/skills"
        [ -d "$TARGET" ] && rm -rf "$TARGET"
        cp -R "$SCRIPT_DIR/plugins/aidlc/skills/aidlc" "$TARGET"
        echo -e "${GREEN}Skill installed at: ${TARGET}${NC}"
        echo -e "${YELLOW}Note: Global skills are available in all your Claude Code projects.${NC}"
        ;;
    3)
        echo ""
        echo -e "${BLUE}Installing locally...${NC}"
        TARGET="./.claude/skills/aidlc"
        mkdir -p "./.claude/skills"
        [ -d "$TARGET" ] && rm -rf "$TARGET"
        cp -R "$SCRIPT_DIR/plugins/aidlc/skills/aidlc" "$TARGET"
        echo -e "${GREEN}Skill installed at: ${TARGET}${NC}"
        echo -e "${YELLOW}Note: Local skills are only available in this project directory.${NC}"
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
echo -e "  ${BLUE}/aidlc:aidlc [your task description]${NC}    (plugin method)"
echo -e "  ${BLUE}/aidlc [your task description]${NC}           (manual method)"
echo ""
