#!/usr/bin/env bash

# Build the sandbox container image from the Dockerfile.
#
# Usage: ./build.sh [--update]
#   --update   Force a rebuild by disabling Docker layer caching.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
source "$DIR/lib.sh"

DOCKERFILE="$DIR/Dockerfile"

BUILD_ARGS=()
if [[ "${1:-}" == "--update" ]]; then
  BUILD_ARGS+=(--no-cache)
fi

ensure_container_system

container build \
  "${BUILD_ARGS[@]}" \
  --tag "$IMAGE" --file "$DOCKERFILE" "$DIR"
