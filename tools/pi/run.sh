#!/usr/bin/env bash

# Launch pi inside the sandbox container, mounting
# the workspace and needed data from the host.
#
# Usage: ./run.sh [args...]
#   Any arguments are passed through to pi.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
source "$DIR/../../lib/checks.sh"
source "$DIR/../../lib/container.sh"
source "$DIR/config.sh"

# Command to run inside the container.
TOOL_CMD=pi

# Home directory inside the container.
CONTAINER_HOME=/root

# Project directory (host -> container). Mounted read-write.
SOURCE_WORKSPACE=$PWD
TARGET_WORKSPACE=/workspace

# Config directory (host -> container). Mounted read-write.
SOURCE_CONFIG=$HOME/.pi-sandbox/agent
TARGET_CONFIG=$CONTAINER_HOME/.pi-sandbox/agent

# omlx secrets (host -> container). Mounted read-only.
SOURCE_SECRETS=$HOME/.secrets/omlx
TARGET_SECRETS=$CONTAINER_HOME/.secrets/omlx

require_workspace "$SOURCE_WORKSPACE"
require_dir "$SOURCE_CONFIG" "Config directory"
require_dir "$SOURCE_SECRETS" "Secrets directory"

require_container_cli
ensure_container_system
require_container_image "$TOOL_IMAGE"

mount_args=(
  --mount "type=bind,source=$SOURCE_WORKSPACE,target=$TARGET_WORKSPACE"
)

# Mount .git read-only on top of the workspace to protect hooks and config.
if [[ "${SANDBOX_PROTECT_GIT:-1}" == "1" ]] && is_git_repo "$SOURCE_WORKSPACE"; then
  mount_args+=(--mount "type=bind,source=$SOURCE_WORKSPACE/.git,target=$TARGET_WORKSPACE/.git,readonly")
fi

mount_args+=(
  --mount "type=bind,source=$SOURCE_CONFIG,target=$TARGET_CONFIG"
  --mount "type=bind,source=$SOURCE_SECRETS,target=$TARGET_SECRETS,readonly"
)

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
  --env "PI_CODING_AGENT_DIR=$TARGET_CONFIG" \
  "${mount_args[@]}" \
  "$TOOL_IMAGE" \
  "${command[@]}"
