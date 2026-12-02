#!/usr/bin/env bash

# Launch opencode inside the sandbox container, mounting
# the workspace and needed data from the host.
#
# Usage: ./run.sh [args...]
#   Any arguments are passed through to opencode.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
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

# The workspace must not be the home directory or root directory.
workspace=$(realpath "$SOURCE_WORKSPACE")
if [[ "$workspace" == "$(realpath "$HOME")" || "$workspace" == "/" ]]; then
  echo "Error: Refusing to mount '$workspace' as workspace." >&2
  exit 1
fi

# The workspace must be a git repository.
if [[ ! -e "$SOURCE_WORKSPACE/.git" ]]; then
  echo "Error: '$SOURCE_WORKSPACE' is not a git repository." >&2
  exit 1
fi

# The config directory must exist.
if [[ ! -d "$SOURCE_CONFIG" ]]; then
  echo "Error: Config directory '$SOURCE_CONFIG' does not exist." >&2
  exit 1
fi

# The extra container config file must exist.
if [[ ! -f "$SOURCE_CONTAINER_CONFIG" ]]; then
  echo "Error: Config file '$SOURCE_CONTAINER_CONFIG' does not exist." >&2
  exit 1
fi

# The secrets directory must exist.
if [[ ! -d "$SOURCE_SECRETS" ]]; then
  echo "Error: Secrets directory '$SOURCE_SECRETS' does not exist." >&2
  exit 1
fi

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
