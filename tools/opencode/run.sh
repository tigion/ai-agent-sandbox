#!/usr/bin/env bash

# Launch opencode inside the sandbox container, mounting
# the workspace and needed data from the host.
#
# Usage: ./run.sh [args...]
#   Any arguments are passed through to opencode.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
source "$DIR/../../lib/require_bash.sh" # Must be sourced first
source "$DIR/../../lib/checks.sh"
source "$DIR/../../lib/container.sh"
source "$DIR/../../lib/run.sh"
source "$DIR/config.sh"

# --- Environment variables ---

# Command to run inside the container.
TOOL_CMD=opencode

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

# opencode share directory (host -> container). Mounted read-write.
# Separate from the host's own share so sandbox share (sessions) stay isolated.
WS_SESSION_NAME=$(get_workspace_sessions_name "$SOURCE_WORKSPACE")
SOURCE_SHARE=$HOME/.local/share/opencode-sandbox/$WS_SESSION_NAME
TARGET_SHARE=$CONTAINER_HOME/.local/share/opencode
mkdir -p "$SOURCE_SHARE"

# omlx secrets (host -> container). Mounted read-only.
SOURCE_SECRETS=$HOME/.secrets/omlx
TARGET_SECRETS=$CONTAINER_HOME/.secrets/omlx

# --- Pre-flight checks ---

require_workspace "$SOURCE_WORKSPACE"
require_dir "$SOURCE_CONFIG" "Config directory"
require_file "$SOURCE_CONTAINER_CONFIG" "Container config file"
require_dir "$SOURCE_SECRETS" "Secrets directory"

require_container_cli
ensure_container_system
require_container_image "$TOOL_IMAGE"

# --- Config preparations ---

# TODO: Evaluate: Mount read-only or use a temporary config copy?

# --- Container mounts ---

mount_args=(
  --mount "type=bind,source=$SOURCE_WORKSPACE,target=$TARGET_WORKSPACE"
)

# Mount .git read-only on top of the workspace to protect hooks and config.
if [[ "${SANDBOX_PROTECT_GIT:-1}" == "1" ]] && is_git_repo "$SOURCE_WORKSPACE"; then
  mount_args+=(--mount "type=bind,source=$SOURCE_WORKSPACE/.git,target=$TARGET_WORKSPACE/.git,readonly")
fi

mount_args+=(
  --mount "type=bind,source=$SOURCE_CONFIG,target=$TARGET_CONFIG,readonly"
  --mount "type=bind,source=$SOURCE_SHARE,target=$TARGET_SHARE"
  --mount "type=bind,source=$SOURCE_SECRETS,target=$TARGET_SECRETS,readonly"
)

# --- Container run ---

# Run tool or an interactive shell inside the container.
if [[ "${SANDBOX_RUN_TOOL:-1}" == "1" ]]; then
  command=("$TOOL_CMD" "$@")
else
  echo "Skipping $TOOL_CMD call because --shell was specified."
  command=(bash)
fi

# Run the container with the specified environment variables and mounts.
container run --rm -it \
  --env APPLE_CONTAINER=1 \
  --env "OPENCODE_CONFIG=$TARGET_CONTAINER_CONFIG" \
  "${mount_args[@]}" \
  "$TOOL_IMAGE" \
  "${command[@]}"
