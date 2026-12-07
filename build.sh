#!/usr/bin/env bash

# Build the base image and the image of the given tool.
#
# Usage: ./build.sh <tool> [--update]
#   <tool>     The name of the tool to build the image.
#   --update   Force a rebuild by disabling Docker layer caching.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
source "$DIR/lib/require_bash.sh" # Must be sourced first
source "$DIR/lib/checks.sh"
source "$DIR/lib/tool.sh"
source "$DIR/lib/container.sh"

usage() {
  echo "Usage: $0 <tool> [--update]" >&2
}

require_tool "${1:-}" && TOOL=$1

TOOL_CONFIG="$DIR/tools/$TOOL/config.sh"
require_file "$TOOL_CONFIG" "Tool config file"
# shellcheck source=/dev/null
source "$TOOL_CONFIG"

REBUILD=0
if [[ "${2:-}" == "--update" ]]; then
  REBUILD=1
fi

BASE_DOCKERFILE="$DIR/base/Dockerfile"
require_file "$BASE_DOCKERFILE" "Base Dockerfile"

TOOL_DOCKERFILE="$DIR/tools/$TOOL/Dockerfile"
require_file "$TOOL_DOCKERFILE" "Tool Dockerfile"

BUILD_ARGS=()
[[ "$REBUILD" == "1" ]] && BUILD_ARGS+=(--no-cache)

require_container_cli
ensure_container_system

if [[ "$REBUILD" == "1" ]] || ! container_image_exists "$BASE_IMAGE"; then
  container build \
    "${BUILD_ARGS[@]}" \
    --tag "$BASE_IMAGE" --file "$BASE_DOCKERFILE" "$DIR/base"
fi

container build \
  "${BUILD_ARGS[@]}" \
  --tag "$TOOL_IMAGE" --file "$TOOL_DOCKERFILE" "$DIR/tools/$TOOL"
