#!/usr/bin/env bash
# Claude Code Simple Setting — Installer (macOS / Linux / WSL / Git Bash)
# Copies the bundled .claude assets into the user's home directory.
#
# Usage:
#   bash install/install.sh                # interactive (asks before overwriting existing)
#   bash install/install.sh --force        # overwrite without asking
#   bash install/install.sh --merge        # keep existing files, only add missing
#   bash install/install.sh --dry-run      # preview only

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SRC="$PKG_ROOT/.claude"
DEST="$HOME/.claude"

MODE="ask"
DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --force) MODE="force" ;;
    --merge) MODE="merge" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown arg: $arg" >&2; exit 1 ;;
  esac
done

echo "Source : $SRC"
echo "Target : $DEST"
echo "Mode   : $MODE  (dry-run=$DRY_RUN)"
echo

if [ ! -d "$SRC" ]; then
  echo "ERROR: source .claude not found at $SRC" >&2
  exit 1
fi

if [ -d "$DEST" ] && [ "$MODE" = "ask" ]; then
  read -r -p "$DEST already exists. Backup & overwrite? [y/N/m=merge] " ans
  case "$ans" in
    y|Y) MODE="force" ;;
    m|M) MODE="merge" ;;
    *) echo "Aborted."; exit 0 ;;
  esac
fi

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "DRY: $*"
  else
    eval "$@"
  fi
}

# Backup existing
if [ -d "$DEST" ] && [ "$MODE" = "force" ]; then
  STAMP="$(date +%Y%m%d_%H%M%S)"
  BACKUP="${DEST}.backup_${STAMP}"
  echo "Backing up existing $DEST -> $BACKUP"
  run "mv \"$DEST\" \"$BACKUP\""
fi

run "mkdir -p \"$DEST\""

copy_item() {
  local item="$1"
  local src="$SRC/$item"
  local dst="$DEST/$item"
  [ -e "$src" ] || { echo "skip (missing): $item"; return; }

  if [ "$MODE" = "merge" ] && [ -e "$dst" ]; then
    if [ -d "$src" ]; then
      # merge directory: copy only files that don't exist
      while IFS= read -r -d '' f; do
        rel="${f#$src/}"
        target="$dst/$rel"
        if [ ! -e "$target" ]; then
          run "mkdir -p \"$(dirname "$target")\""
          run "cp \"$f\" \"$target\""
        fi
      done < <(find "$src" -type f -print0)
    else
      echo "keep existing: $item"
    fi
  else
    if [ -d "$src" ]; then
      run "mkdir -p \"$dst\""
      run "cp -r \"$src/.\" \"$dst/\""
    else
      run "cp \"$src\" \"$dst\""
    fi
  fi
  echo "  ok: $item"
}

# Top-level files
for f in CLAUDE.md CLAUDE_kr.md Claude_Code_Component_Catalog.md \
         settings.json settings.local.json statusline.sh; do
  copy_item "$f"
done

# Directories
for d in agents skills rules templates; do
  copy_item "$d"
done

# Make statusline.sh executable
if [ "$DRY_RUN" -eq 0 ] && [ -f "$DEST/statusline.sh" ]; then
  chmod +x "$DEST/statusline.sh"
fi

echo
echo "Install complete."
echo "Next: open Claude Code and run /doctor to verify."
echo "Tip:  jq is recommended for the status line. Install with:"
echo "      macOS  -> brew install jq"
echo "      Linux  -> sudo apt install jq   (or your package manager)"
