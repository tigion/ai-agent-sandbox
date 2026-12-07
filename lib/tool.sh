# vim: ft=bash
# shellcheck shell=bash

# Exits with an error unless $1 names an existing directory in tools/.
require_tool() {
  local tool=${1:-}

  if [[ -z "$tool" ]]; then
    echo "Error: No tool specified." >&2
    declare -F usage >/dev/null && usage
    exit 1
  fi

  # Reject names that could escape the tools/ directory.
  if [[ "$tool" == */* || "$tool" == "." || "$tool" == ".." ]]; then
    echo "Error: Invalid tool name '$tool'." >&2
    exit 1
  fi

  if [[ ! -d "$DIR/tools/$tool" ]]; then
    echo "Error: Tool '$DIR/tools/$tool' not found in tools/ directory." >&2
    exit 1
  fi
}
