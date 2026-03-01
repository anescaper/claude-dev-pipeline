#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="dev-pipeline"
SKILL_DIR="$HOME/.claude/skills/$SKILL_NAME"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$SCRIPT_DIR/skill/$SKILL_NAME/SKILL.md"

if [ ! -f "$SOURCE" ]; then
  echo "Error: SKILL.md not found at $SOURCE"
  exit 1
fi

mkdir -p "$SKILL_DIR"
cp "$SOURCE" "$SKILL_DIR/SKILL.md"

echo "Installed /dev-pipeline to $SKILL_DIR/SKILL.md"
echo ""
echo "Usage:  /dev-pipeline <task description or GitHub issue numbers>"
echo ""
echo "Example:"
echo "  /dev-pipeline Add authentication with JWT and rate limiting"
echo "  /dev-pipeline #12 #13 #15"
