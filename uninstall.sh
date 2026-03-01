#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="$HOME/.claude/skills/dev-pipeline"

if [ -d "$SKILL_DIR" ]; then
  rm -rf "$SKILL_DIR"
  echo "Uninstalled /dev-pipeline skill."
else
  echo "Skill not found at $SKILL_DIR — nothing to remove."
fi
