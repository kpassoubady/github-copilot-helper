#!/usr/bin/env bash
#
# install.sh — Install GitHub Copilot customizations to a target project or globally.
#
# Files are copied to the locations Copilot discovers:
#   Project: .github/copilot-instructions.md, .github/instructions/, .github/prompts/,
#            .github/agents/, .github/skills/, .github/hooks/
#   Global:  ~/.copilot/ (override with COPILOT_HOME) with the same layout, minus prompts
#
# Usage:
#   ./install.sh /path/to/project           # Install to project
#   ./install.sh -g                         # Install globally (~/.copilot)
#   ./install.sh -d /path/to/project        # Dry run
#   ./install.sh -f /path/to/project        # Force overwrite
#   ./install.sh -a /path/to/project        # Also write AGENTS.md
#   ./install.sh -m instructions /path/to   # Specific modules only
#
set -euo pipefail

# Global install location (Copilot's user-level home)
GLOBAL_DIR="${COPILOT_HOME:-$HOME/.copilot}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors (disabled if not a terminal)
if [[ -t 1 ]]; then
  RED='\033[0;31m'
  GREEN='\033[0;32m'
  YELLOW='\033[1;33m'
  CYAN='\033[0;36m'
  BOLD='\033[1m'
  NC='\033[0m'
else
  RED='' GREEN='' YELLOW='' CYAN='' BOLD='' NC=''
fi

# Available modules
ALL_MODULES=(instructions prompts rules templates agents skills hooks)

usage() {
  echo -e "${BOLD}Usage:${NC} ./install.sh [options] [target-project-path]"
  echo ""
  echo -e "${BOLD}Options:${NC}"
  echo "  -g, --global      Install globally to ~/.copilot (user-level, or \$COPILOT_HOME)"
  echo "  -f, --force       Overwrite existing files (default: skip)"
  echo "  -d, --dry-run     Show what would be installed without copying"
  echo "  -a, --agents-md   Also install base instructions as AGENTS.md (project mode only)"
  echo "  -m, --modules     Comma-separated list of modules (default: all)"
  echo "  -h, --help        Show this help message"
  echo ""
  echo -e "${BOLD}Modules:${NC} instructions, prompts, rules, templates, agents, skills, hooks"
  echo ""
  echo -e "${BOLD}Examples:${NC}"
  echo "  ./install.sh -g                        # Global install"
  echo "  ./install.sh ~/projects/myapp          # Project install"
  echo "  ./install.sh -f ~/projects/myapp"
  echo "  ./install.sh -m instructions ~/projects/myapp"
  echo "  ./install.sh -d -m instructions,rules ~/projects/myapp"
}

# Defaults
FORCE=false
DRY_RUN=false
GLOBAL_INSTALL=false
AGENTS_MD=false
MODULES=()
TARGET_PATH=""

# Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    -g|--global)    GLOBAL_INSTALL=true; shift ;;
    -f|--force)     FORCE=true; shift ;;
    -d|--dry-run)   DRY_RUN=true; shift ;;
    -a|--agents-md) AGENTS_MD=true; shift ;;
    -m|--modules)
      IFS=',' read -ra MODULES <<< "$2"
      shift 2
      ;;
    -h|--help)      usage; exit 0 ;;
    -*)             echo -e "${RED}Unknown option: $1${NC}"; usage; exit 1 ;;
    *)              TARGET_PATH="$1"; shift ;;
  esac
done

# Determine target path and destination root
if [[ "$GLOBAL_INSTALL" == true ]]; then
  TARGET_PATH="$GLOBAL_DIR"
  DEST_ROOT="$TARGET_PATH"
  if [[ ! -d "$TARGET_PATH" ]]; then
    if [[ "$DRY_RUN" == false ]]; then
      mkdir -p "$TARGET_PATH"
    fi
  fi
elif [[ -z "$TARGET_PATH" ]]; then
  echo -e "${RED}Error: Target project path is required (or use -g for global install).${NC}"
  usage
  exit 1
elif [[ -d "$TARGET_PATH" ]]; then
  TARGET_PATH="$(cd "$TARGET_PATH" && pwd)"
  DEST_ROOT="$TARGET_PATH/.github"
else
  echo -e "${RED}Error: Target path does not exist: $TARGET_PATH${NC}"
  exit 1
fi

# Default to all modules if none specified
if [[ ${#MODULES[@]} -eq 0 ]]; then
  for mod in "${ALL_MODULES[@]}"; do
    [[ -d "$SCRIPT_DIR/$mod" ]] && MODULES+=("$mod")
  done
fi

# Validate modules
for mod in "${MODULES[@]}"; do
  if [[ ! -d "$SCRIPT_DIR/$mod" ]]; then
    echo -e "${YELLOW}Warning: Module '$mod' not found. Skipping.${NC}"
  fi
done

# Stats
copied=0
skipped=0
overwritten=0

# Copy a file, rewriting repo-relative hook paths to absolute ones for global installs
# (project installs keep `.github/hooks/...`, which resolves from the repository root).
copy_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ "$GLOBAL_INSTALL" == true && ( "$src" == *.json || "$src" == */agents/*.md ) ]]; then
    local hooks_dir="$DEST_ROOT/hooks"
    hooks_dir="${hooks_dir//\\/\\\\}"
    hooks_dir="${hooks_dir//&/\\&}"
    hooks_dir="${hooks_dir//|/\\|}"
    sed "s|\.github/hooks/|$hooks_dir/|g" "$src" > "$dest"
    if [[ -x "$src" ]]; then chmod +x "$dest"; fi
  else
    cp -p "$src" "$dest"
  fi
}

install_file() {
  local src="$1"
  local dest="$2"

  # Skip hidden/system files
  local basename
  basename="$(basename "$src")"
  [[ "$basename" == .* ]] && return

  if [[ -f "$dest" ]]; then
    if [[ "$FORCE" == true ]]; then
      [[ "$DRY_RUN" == false ]] && copy_file "$src" "$dest"
      echo -e "  ${YELLOW}[overwrite]${NC} $dest"
      overwritten=$((overwritten + 1))
    else
      echo -e "  ${CYAN}[skip]${NC} $dest (exists)"
      skipped=$((skipped + 1))
    fi
  else
    [[ "$DRY_RUN" == false ]] && copy_file "$src" "$dest"
    echo -e "  ${GREEN}[copy]${NC} $dest"
    copied=$((copied + 1))
  fi
}

echo ""
echo -e "${BOLD}GitHub Copilot Helper Installer${NC}"
if [[ "$GLOBAL_INSTALL" == true ]]; then
  echo -e "Mode: ${GREEN}Global${NC} (user-level)"
else
  echo -e "Mode: ${CYAN}Project${NC}"
fi
echo -e "Target: ${CYAN}$TARGET_PATH${NC}"
if [[ "$DRY_RUN" == true ]]; then
  echo -e "${YELLOW}(dry run — no files will be modified)${NC}"
fi
echo ""

for mod in "${MODULES[@]}"; do
  [[ ! -d "$SCRIPT_DIR/$mod" ]] && continue

  echo -e "${BOLD}[$mod]${NC}"

  case "$mod" in
    instructions)
      # base.md is the repo-wide instruction file; the rest are path-specific *.instructions.md
      while IFS= read -r -d '' file; do
        name="$(basename "$file" .md)"
        if [[ "$name" == "base" ]]; then
          install_file "$file" "$DEST_ROOT/copilot-instructions.md"
          if [[ "$AGENTS_MD" == true && "$GLOBAL_INSTALL" == false ]]; then
            install_file "$file" "$TARGET_PATH/AGENTS.md"
          fi
        else
          install_file "$file" "$DEST_ROOT/instructions/$name.instructions.md"
        fi
      done < <(find "$SCRIPT_DIR/instructions" -maxdepth 1 -name "*.md" -type f -print0)
      ;;
    prompts)
      if [[ "$GLOBAL_INSTALL" == true ]]; then
        echo -e "  ${CYAN}[skip]${NC} Prompt files have no user-level ~/.copilot location. Use a project install."
      else
        while IFS= read -r -d '' file; do
          install_file "$file" "$DEST_ROOT/prompts/$(basename "$file" .md).prompt.md"
        done < <(find "$SCRIPT_DIR/prompts" -maxdepth 1 -name "*.md" -type f -print0)
      fi
      ;;
    rules)
      while IFS= read -r -d '' file; do
        install_file "$file" "$DEST_ROOT/instructions/rules/$(basename "$file" .md).instructions.md"
      done < <(find "$SCRIPT_DIR/rules" -maxdepth 1 -name "*.md" -type f -print0)
      ;;
    templates)
      while IFS= read -r -d '' file; do
        install_file "$file" "$DEST_ROOT/copilot-helper/templates/$(basename "$file")"
      done < <(find "$SCRIPT_DIR/templates" -maxdepth 1 -name "*.md" -type f -print0)
      ;;
    agents)
      # Flatten agents/<group>/<name>.md to agents/<name>.agent.md
      while IFS= read -r -d '' file; do
        install_file "$file" "$DEST_ROOT/agents/$(basename "$file" .md).agent.md"
      done < <(find "$SCRIPT_DIR/agents" -type f -name "*.md" ! -path "*/.*" -print0)
      ;;
    skills|hooks)
      while IFS= read -r -d '' file; do
        install_file "$file" "$DEST_ROOT/$mod/${file#$SCRIPT_DIR/$mod/}"
      done < <(find "$SCRIPT_DIR/$mod" -type f ! -path "*/.*" -print0)
      ;;
  esac

  echo ""
done

# Point out leftovers from older versions of this installer (never deleted automatically)
if [[ "$GLOBAL_INSTALL" == false && "$DRY_RUN" == false ]]; then
  for legacy in agents skills hooks prompts rules templates; do
    if [[ -d "$TARGET_PATH/.github/copilot/$legacy" ]]; then
      echo -e "${YELLOW}Note:${NC} found legacy '.github/copilot/$legacy' from an older install. Copilot does not read it; remove it manually."
    fi
  done
  if [[ -f "$TARGET_PATH/.vscode/settings.json" ]] && grep -q 'github.copilot.advanced' "$TARGET_PATH/.vscode/settings.json"; then
    echo -e "${YELLOW}Note:${NC} .vscode/settings.json still has a legacy 'github.copilot.advanced' hooks block. Hooks now load from .github/hooks/*.json; remove the old block."
  fi
fi

echo -e "${BOLD}Done.${NC} ${GREEN}$copied copied${NC}, ${CYAN}$skipped skipped${NC}, ${YELLOW}$overwritten overwritten${NC}"
