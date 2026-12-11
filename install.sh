#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$REPO_DIR/skills"
MANIFEST="$REPO_DIR/ecosystem-skills.txt"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/llewellyns-labs-skills"
UPSTREAM_DIR="$DATA_DIR/upstream"

TARGETS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.cursor/skills"
  "$HOME/.gemini/config/skills"
)

MODE="install"
DRY_RUN=false
FORCE=false
LOCAL_ONLY=false
UPDATE=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force) FORCE=true ;;
    --local-only) LOCAL_ONLY=true ;;
    --update) UPDATE=true ;;
    --uninstall) MODE="uninstall" ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [--dry-run] [--force] [--local-only] [--update] [--uninstall]

Installs Llewellyn's Labs skills (./skills/*) and the first-party ecosystem
skills listed in ecosystem-skills.txt into:
  - ~/.agents/skills
  - ~/.claude/skills
  - ~/.codex/skills
  - ~/.cursor/skills
  - ~/.gemini/config/skills

Options:
  --dry-run      Print actions without cloning or modifying symlinks
  --force        Replace existing symlinks that point elsewhere
  --local-only   Install only this repo's ./skills/* (skip ecosystem-skills.txt)
  --update       Pull latest commits for cached upstream ecosystem skill repos
  --uninstall    Remove symlinks created by this installer
EOF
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

link_skill() {
  local skill_path="$1"
  local skill_name
  skill_name="$(basename "$skill_path")"

  for target_root in "${TARGETS[@]}"; do
    local dest="$target_root/$skill_name"
    if [[ "$MODE" == "uninstall" ]]; then
      if [[ -L "$dest" ]]; then
        local link_target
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

    run mkdir -p "$target_root"
    if [[ -L "$dest" ]]; then
      local link_target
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
      echo "skipped $dest (existing non-symlink file/dir; move it aside first)" >&2
    else
      run ln -s "$skill_path" "$dest"
      echo "linked  $dest -> $skill_path"
    fi
  done
}

# 1. Local Llewellyn's Labs skills
for skill_path in "$SKILLS_DIR"/*; do
  [[ -d "$skill_path" ]] || continue
  link_skill "$skill_path"
done

# 2. Ecosystem skills from ecosystem-skills.txt
if [[ "$LOCAL_ONLY" == true || ! -f "$MANIFEST" ]]; then
  exit 0
fi

# Collect unique repos and their requested sparse paths (bash 3.2 compatible)
REPOS=()
ENTRIES=()
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%%#*}"
  # trim whitespace
  line="$(printf '%s' "$line" | awk '{$1=$1; print}')"
  [[ -z "$line" ]] && continue
  read -r repo branch relpath <<< "$line"
  if [[ -z "${repo:-}" || -z "${branch:-}" || -z "${relpath:-}" ]]; then
    echo "Invalid manifest line: $line" >&2
    exit 2
  fi
  ENTRIES+=("$repo|$branch|$relpath")
  found=false
  for existing in "${REPOS[@]+"${REPOS[@]}"}"; do
    if [[ "$existing" == "$repo|$branch" ]]; then
      found=true
      break
    fi
  done
  if ! "$found"; then
    REPOS+=("$repo|$branch")
  fi
done < "$MANIFEST"

if [[ "$MODE" == "install" ]]; then
  run mkdir -p "$UPSTREAM_DIR"
  for repo_spec in "${REPOS[@]+"${REPOS[@]}"}"; do
    IFS='|' read -r repo branch <<< "$repo_spec"
    safe_dir="$UPSTREAM_DIR/${repo//\//__}"
    repo_url="https://github.com/${repo}.git"

    paths=()
    for entry in "${ENTRIES[@]}"; do
      IFS='|' read -r e_repo e_branch e_path <<< "$entry"
      if [[ "$e_repo" == "$repo" && "$e_branch" == "$branch" ]]; then
        paths+=("$e_path")
      fi
    done

    if [[ ! -d "$safe_dir/.git" ]]; then
      echo "fetch   $repo ($branch) -> $safe_dir"
      run git clone --quiet --depth 1 --filter=blob:none --sparse --branch "$branch" "$repo_url" "$safe_dir"
      run git -C "$safe_dir" sparse-checkout set --no-cone "${paths[@]}"
    else
      if "$UPDATE"; then
        echo "update  $repo ($branch)"
        run git -C "$safe_dir" fetch --quiet --depth 1 origin "$branch"
        run git -C "$safe_dir" reset --quiet --hard "origin/$branch"
      fi
      run git -C "$safe_dir" sparse-checkout set --no-cone "${paths[@]}"
    fi
  done
fi

for entry in "${ENTRIES[@]+"${ENTRIES[@]}"}"; do
  IFS='|' read -r repo branch relpath <<< "$entry"
  safe_dir="$UPSTREAM_DIR/${repo//\//__}"
  skill_path="$safe_dir/$relpath"
  if [[ "$MODE" == "install" && "$DRY_RUN" == false && ! -f "$skill_path/SKILL.md" ]]; then
    echo "error   missing SKILL.md at $skill_path (from $repo:$relpath)" >&2
    exit 1
  fi
  link_skill "$skill_path"
done
