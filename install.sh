#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SRC="$REPO_DIR/skills"
PROFILE="${1:-all}"

case "$PROFILE" in
  personal)
    CATEGORIES=("common" "personal")
    ;;
  work)
    CATEGORIES=("common" "work")
    ;;
  all)
    CATEGORIES=("common" "personal" "work")
    ;;
  -h|--help)
    echo "Usage: ./install.sh [all|personal|work]"
    echo "  all       Install common + personal + work skills (default)"
    echo "  personal  Install common + personal skills"
    echo "  work      Install common + work skills"
    exit 0
    ;;
  *)
    echo "Error: Unknown profile '$PROFILE'. Use: all, personal, or work." >&2
    exit 1
    ;;
esac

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

echo "Installing Agent Skills (profile: $PROFILE) from: $SKILLS_SRC"
echo "Categories: ${CATEGORIES[*]}"
echo ""

for target in "${TARGETS[@]}"; do
  mkdir -p "$target"

  # Remove stale/broken symlinks pointing into this repo
  for existing in "$target"/*; do
    [ -L "$existing" ] || continue
    link_target="$(readlink "$existing")"
    if [[ "$link_target" == "$SKILLS_SRC/"* ]] && [ ! -e "$existing" ]; then
      rm "$existing"
      echo "  [CLEAN] Removed stale link $existing"
    fi
  done

  for category in "${CATEGORIES[@]}"; do
    cat_dir="$SKILLS_SRC/$category"
    [ -d "$cat_dir" ] || continue

    for skill_path in "$cat_dir"/*/; do
      [ -d "$skill_path" ] || continue
      skill_name="$(basename "$skill_path")"
      dest="$target/$skill_name"
      src="${skill_path%/}"

      if [ -L "$dest" ]; then
        current_link="$(readlink "$dest")"
        if [ "$current_link" = "$src" ]; then
          echo "  [OK]   [$category] $dest -> $src"
          continue
        fi
        rm "$dest"
      elif [ -d "$dest" ]; then
        backup_dir="$HOME/.agent-skills-backups/$(date +%Y%m%d%H%M%S)"
        mkdir -p "$backup_dir"
        echo "  [MOVE] Existing directory backed up to $backup_dir/$skill_name"
        mv "$dest" "$backup_dir/$skill_name"
      fi

      ln -s "$src" "$dest"
      echo "  [LINK] [$category] $dest -> $src"
    done
  done
done

echo ""
echo "Done! Profile '$PROFILE' is now linked for Antigravity, Claude Code, OpenCode, and ~/.agents."
echo "Note: Personal configs (config.local.yaml) are gitignored and initialized automatically on first use."
