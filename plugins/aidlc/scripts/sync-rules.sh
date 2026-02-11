#!/bin/bash
# sync-rules.sh — Sync AI-DLC rule files from upstream GitHub repository
# into skills/aidlc/references/ with flattened structure and rewritten paths.
#
# Maintains a persistent .upstream/ clone for fast incremental updates.
#   - First run:  git clone --depth 1
#   - Later runs: git pull (fast, only fetches delta)
#
# Usage: ./sync-rules.sh
# Run from any directory; the script resolves paths relative to itself.

set -euo pipefail

REPO_URL="https://github.com/awslabs/aidlc-workflows.git"

# Resolve directories relative to this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
REFERENCES_DIR="$PLUGIN_DIR/skills/aidlc/references"
UPSTREAM_DIR="$PLUGIN_DIR/.upstream"

echo "Syncing AI-DLC rules from upstream..."
echo "  Source: $REPO_URL"
echo "  Target: $REFERENCES_DIR"

# Clone or pull upstream
if [ -d "$UPSTREAM_DIR/.git" ]; then
    echo "  Updating existing clone..."
    git -C "$UPSTREAM_DIR" pull --quiet
else
    echo "  Cloning upstream (first time)..."
    rm -rf "$UPSTREAM_DIR"
    git clone --depth 1 --quiet "$REPO_URL" "$UPSTREAM_DIR"
fi

UPSTREAM_RULES="$UPSTREAM_DIR/aidlc-rules/aws-aidlc-rules"
UPSTREAM_DETAILS="$UPSTREAM_DIR/aidlc-rules/aws-aidlc-rule-details"

# Verify upstream structure
if [ ! -d "$UPSTREAM_RULES" ] || [ ! -d "$UPSTREAM_DETAILS" ]; then
    echo "Error: Unexpected upstream repo structure." >&2
    exit 1
fi

# Create target directories
mkdir -p "$REFERENCES_DIR"/{common,inception,construction,operations}

# Copy core workflow
cp "$UPSTREAM_RULES/core-workflow.md" "$REFERENCES_DIR/core-workflow.md"

# Copy phase-specific rule details
for phase in common inception construction operations; do
    if [ -d "$UPSTREAM_DETAILS/$phase" ]; then
        cp "$UPSTREAM_DETAILS/$phase/"*.md "$REFERENCES_DIR/$phase/"
    fi
done

# Rewrite internal cross-reference paths
# Upstream files reference paths like:
#   .kiro/steering/aws-aidlc-rules/
#   .kiro/aws-aidlc-rule-details/
#   .amazonq/rules/aws-aidlc-rules/
#   .amazonq/aws-aidlc-rule-details/
# These all need to point to references/ instead.

# Detect sed in-place flag (macOS vs GNU)
if sed --version 2>/dev/null | grep -q GNU; then
    SED_INPLACE=(sed -i)
else
    SED_INPLACE=(sed -i '')
fi

# Find all .md files in references/
while IFS= read -r -d '' mdfile; do
    # Rewrite .kiro paths
    "${SED_INPLACE[@]}" \
        -e 's|\.kiro/steering/aws-aidlc-rules/|references/|g' \
        -e 's|\.kiro/aws-aidlc-rule-details/|references/|g' \
        -e 's|\.kiro/steering/aws-aidlc-rule-details/|references/|g' \
        "$mdfile"

    # Rewrite .amazonq paths
    "${SED_INPLACE[@]}" \
        -e 's|\.amazonq/rules/aws-aidlc-rules/|references/|g' \
        -e 's|\.amazonq/aws-aidlc-rule-details/|references/|g' \
        -e 's|\.amazonq/rules/aws-aidlc-rule-details/|references/|g' \
        "$mdfile"
done < <(find "$REFERENCES_DIR" -name '*.md' -print0)

# Count synced files
FILE_COUNT=$(find "$REFERENCES_DIR" -name '*.md' | wc -l | tr -d ' ')

echo "Sync complete: $FILE_COUNT rule files in references/"
echo ""
echo "To update later, just run this script again (uses git pull)."
