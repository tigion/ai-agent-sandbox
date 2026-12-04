#!/usr/bin/env bash

# Launch a tool inside the sandbox container.
#
# Usage: ./sandbox.sh [--no-git] <tool> [args...]
#   --no-git   Allow running outside a git repository.
#   <tool>     The name of the tool to run.
#   Any arguments are passed through to the tool.

set -euo pipefail

usage() {
  echo "Usage: $0 [--no-git] <tool> [args...]" >&2
}

DIR=$(dirname "$(realpath "$0")")
source "$DIR/lib/tool.sh"

unset SANDBOX_REQUIRE_GIT
if [[ "${1:-}" == "--no-git" ]]; then
  export SANDBOX_REQUIRE_GIT=0
  shift # Remove the --no-git flag from the arguments.
fi

require_tool "${1:-}" && TOOL=$1
shift # Use only the remaining arguments for the tool.

RUN="$DIR/tools/$TOOL/run.sh"

if [[ ! -x "$RUN" ]]; then
  echo "Error: Tool '$TOOL' has no executable run.sh." >&2
  exit 1
fi

exec "$RUN" "$@"
