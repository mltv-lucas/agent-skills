#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$REPO_DIR/skills"

# Standard skill discovery directories for Antigravity, Claude Code, OpenCode, and universal ~/.agents
TARGETS=(
  "$HOME/.gemini/config/skills"
  "$HOME/.claude/skills"
  "$HOME/.config/opencode/skills"
  "$HOME/.agents/skills"
)

if [ ! -d "$SKILLS_SRC" ]; then
  echo "Error: skills directory not found at $SKILLS_SRC" >&2
  exit 1
fi

echo "Installing Agent Skills from: $SKILLS_SRC"
echo ""

for target in "${TARGETS[@]}"; do
  mkdir -p "$target"
  for skill_path in "$SKILLS_SRC"/*/; do
    [ -d "$skill_path" ] || continue
    skill_name="$(basename "$skill_path")"
    dest="$target/$skill_name"

    if [ -L "$dest" ]; then
      current_link="$(readlink "$dest")"
      if [ "$current_link" = "${skill_path%/}" ]; then
        echo "  [OK]   $dest -> ${skill_path%/}"
        continue
      fi
      rm "$dest"
    elif [ -d "$dest" ]; then
      backup_dir="$HOME/.agent-skills-backups/$(date +%Y%m%d%H%M%S)"
      mkdir -p "$backup_dir"
      echo "  [MOVE] Existing directory backed up to $backup_dir/$skill_name"
      mv "$dest" "$backup_dir/$skill_name"
    fi

    ln -s "${skill_path%/}" "$dest"
    echo "  [LINK] $dest -> ${skill_path%/}"
  done
done

echo ""
echo "Done! All skills are now linked for Antigravity, Claude Code, OpenCode, and ~/.agents."
echo "Note: Personal configs (config.local.yaml) are gitignored and initialized automatically on first use."
