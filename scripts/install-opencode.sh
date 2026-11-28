#!/usr/bin/env bash
# Install Agent Skills from this repository for OpenCode.
#
# Usage:
#   ./scripts/install-opencode.sh --global [skill-name ...]
#   ./scripts/install-opencode.sh --project <path-to-repo> [skill-name ...]
#
# Examples:
#   ./scripts/install-opencode.sh --global
#   ./scripts/install-opencode.sh --global angular-signals-expert nestjs-clean-architecture
#   ./scripts/install-opencode.sh --project ../my-app

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

MODE=""
TARGET_PROJECT=""
REQUESTED_SKILLS=()

usage() {
  cat <<EOF
Usage:
  $0 --global [skill-name ...]
  $0 --project <path-to-repo> [skill-name ...]

Options:
  --global               Install skills globally to ~/.config/opencode/skills/
  --project <path>       Install skills into <path>/.opencode/skills/
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --global)
      MODE="global"
      shift
      ;;
    --project)
      MODE="project"
      TARGET_PROJECT="${2:-}"
      if [[ -z "$TARGET_PROJECT" ]]; then
        echo "Error: --project requires a target directory path." >&2
        exit 2
      fi
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 2
      ;;
    *)
      REQUESTED_SKILLS+=("$1")
      shift
      ;;
  esac
done

if [[ -z "$MODE" ]]; then
  echo "Error: Specify either --global or --project <path>." >&2
  usage >&2
  exit 2
fi

if [[ "$MODE" == "global" ]]; then
  DEST_DIR="$HOME/.config/opencode/skills"
else
  if [[ ! -d "$TARGET_PROJECT" ]]; then
    echo "Error: Target project directory '$TARGET_PROJECT' does not exist." >&2
    exit 2
  fi
  DEST_DIR="$TARGET_PROJECT/.opencode/skills"
fi

ALL_SKILLS=()
for skill_md in "$REPO_ROOT"/*/SKILL.md; do
  [[ -f "$skill_md" ]] || continue
  ALL_SKILLS+=("$(basename "$(dirname "$skill_md")")")
done

if [[ "${#REQUESTED_SKILLS[@]}" -eq 0 ]]; then
  SKILLS_TO_INSTALL=("${ALL_SKILLS[@]}")
else
  SKILLS_TO_INSTALL=("${REQUESTED_SKILLS[@]}")
fi

mkdir -p "$DEST_DIR"

INSTALLED=0
for skill in "${SKILLS_TO_INSTALL[@]}"; do
  src="$REPO_ROOT/$skill"
  if [[ ! -f "$src/SKILL.md" ]]; then
    echo "Error: Skill '$skill' not found in $REPO_ROOT" >&2
    exit 1
  fi

  rm -rf "${DEST_DIR:?}/${skill:?}"
  cp -R "$src" "$DEST_DIR/$skill"
  chmod +x "$DEST_DIR/$skill"/scripts/*.sh 2>/dev/null || true
  echo "[INSTALLED] $skill -> $DEST_DIR/$skill"
  INSTALLED=$((INSTALLED + 1))
done

echo ""
echo "Done! Installed $INSTALLED OpenCode skill(s) into: $DEST_DIR"
