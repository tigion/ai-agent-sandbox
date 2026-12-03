#!/usr/bin/env bash

# Launch opencode inside the sandbox container, mounting
# the workspace and needed data from the host.
#
# Usage: ./run.sh [args...]
#   Any arguments are passed through to opencode.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
source "$DIR/../../lib/checks.sh"
source "$DIR/../../lib/container.sh"
source "$DIR/config.sh"

# Home directory inside the container.
CONTAINER_HOME=/root

# Project directory (host -> container). Mounted read-write.
SOURCE_WORKSPACE=$PWD
TARGET_WORKSPACE=/workspace

# opencode config directory (host -> container). Mounted read-only.
SOURCE_CONFIG=$HOME/.config/opencode
TARGET_CONFIG=$CONTAINER_HOME/.config/opencode

# Config file used inside the container, passed via OPENCODE_CONFIG.
# Lives in the mounted config directory.
SOURCE_CONTAINER_CONFIG=$SOURCE_CONFIG/opencode.container.json
TARGET_CONTAINER_CONFIG=$TARGET_CONFIG/opencode.container.json

# opencode data directory (host -> container). Mounted read-write.
# Separate from the host's own data so sandbox sessions stay isolated.
SOURCE_DATA=$HOME/.local/share/opencode-sandbox
TARGET_DATA=$CONTAINER_HOME/.local/share/opencode

# omlx secrets (host -> container). Mounted read-only.
SOURCE_SECRETS=$HOME/.secrets/omlx
TARGET_SECRETS=$CONTAINER_HOME/.secrets/omlx

require_safe_workspace "$SOURCE_WORKSPACE"
require_git_repo "$SOURCE_WORKSPACE"
require_dir "$SOURCE_CONFIG" "Config directory"
require_file "$SOURCE_CONTAINER_CONFIG" "Container config file"
require_dir "$SOURCE_SECRETS" "Secrets directory"

# Create the data directory if it does not exist.
mkdir -p "$SOURCE_DATA"

require_container_cli
ensure_container_system
require_container_image "$TOOL_IMAGE"

# Run the container with the specified environment variables and mounts.
container run --rm -it \
  --env OPENCODE_ENV=sandbox \
  --env "OPENCODE_CONFIG=$TARGET_CONTAINER_CONFIG" \
  --mount "type=bind,source=$SOURCE_WORKSPACE,target=$TARGET_WORKSPACE" \
  --mount "type=bind,source=$SOURCE_CONFIG,target=$TARGET_CONFIG,readonly" \
  --mount "type=bind,source=$SOURCE_DATA,target=$TARGET_DATA" \
  --mount "type=bind,source=$SOURCE_SECRETS,target=$TARGET_SECRETS,readonly" \
  "$TOOL_IMAGE" \
  opencode "$@"
