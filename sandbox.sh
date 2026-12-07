#!/usr/bin/env bash

# Launch a tool inside the sandbox container.
#
# Run with --help for usage information.

set -euo pipefail

usage() {
  echo "Usage: $(basename "$0") [options] <tool> [args...]"
  echo ""
  echo "Options:"
  echo "  --shell            Start an interactive shell instead of the tool."
  echo "  --no-git-check     Allow running outside a git repository."
  echo "  --no-git-protect   Mount .git read-write (default: read-only)."
  echo "  --help             Show this help message."
}

DIR=$(dirname "$(realpath "$0")")
source "$DIR/lib/require_bash.sh" # Must be sourced first
source "$DIR/lib/tool.sh"

export SANDBOX_REQUIRE_GIT=1
export SANDBOX_PROTECT_GIT=1
export SANDBOX_RUN_TOOL=1
while [[ "${1:-}" == -* ]]; do
  case "$1" in
    --no-git-check)
      SANDBOX_REQUIRE_GIT=0
      ;;
    --no-git-protect)
      SANDBOX_PROTECT_GIT=0
      ;;
    --shell)
      SANDBOX_RUN_TOOL=0
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'." >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

require_tool "${1:-}" && TOOL=$1
shift # Use only the remaining arguments for the tool.

RUN="$DIR/tools/$TOOL/run.sh"

if [[ ! -x "$RUN" ]]; then
  echo "Error: Tool '$TOOL' has no executable run.sh." >&2
  exit 1
fi

exec "$RUN" "$@"
