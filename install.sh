#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$REPO_DIR/skills"

TARGETS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.gemini/config/skills"
)

MODE="install"
DRY_RUN=false
FORCE=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force) FORCE=true ;;
    --uninstall) MODE="uninstall" ;;
    -h|--help)
      echo "Usage: $0 [--dry-run] [--force] [--uninstall]"
      echo "Symlinks Llewellyn's Labs skills into ~/.agents/skills, ~/.claude/skills, ~/.codex/skills, and ~/.gemini/config/skills."
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

run() {
  if "$DRY_RUN"; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

for target_root in "${TARGETS[@]}"; do
  if [[ "$MODE" == "install" ]]; then
    run mkdir -p "$target_root"
  fi
  for skill_path in "$SKILLS_DIR"/*; do
    [[ -d "$skill_path" ]] || continue
    skill_name="$(basename "$skill_path")"
    dest="$target_root/$skill_name"

    if [[ "$MODE" == "uninstall" ]]; then
      if [[ -L "$dest" ]]; then
        link_target="$(readlink "$dest")"
        if [[ "$link_target" == "$skill_path" ]]; then
          run rm "$dest"
          echo "removed $dest"
        else
          echo "skipped $dest (points to $link_target)"
        fi
      fi
      continue
    fi

    if [[ -L "$dest" ]]; then
      link_target="$(readlink "$dest")"
      if [[ "$link_target" == "$skill_path" ]]; then
        echo "ok      $dest"
        continue
      fi
      if "$FORCE"; then
        run ln -sfn "$skill_path" "$dest"
        echo "updated $dest -> $skill_path"
      else
        echo "skipped $dest (existing symlink -> $link_target; pass --force to replace)"
      fi
    elif [[ -e "$dest" ]]; then
      echo "skipped $dest (existing non-symlink directory/file; move it aside first)" >&2
    else
      run ln -s "$skill_path" "$dest"
      echo "linked  $dest -> $skill_path"
    fi
  done
done
