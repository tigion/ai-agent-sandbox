#!/usr/bin/env bash

# Launch pi inside the sandbox container, mounting
# the workspace and needed data from the host.
#
# Usage: ./run.sh [args...]
#   Any arguments are passed through to pi.

set -euo pipefail

DIR=$(dirname "$(realpath "$0")")
source "$DIR/../../lib/require_bash.sh" # Must be sourced first
source "$DIR/../../lib/checks.sh"
source "$DIR/../../lib/container.sh"
source "$DIR/../../lib/run.sh"
source "$DIR/config.sh"

# --- Environment variables ---

# Command to run inside the container.
TOOL_CMD=pi

# Home directory inside the container.
CONTAINER_HOME=/root

# Project directory (host -> container). Mounted read-write.
SOURCE_WORKSPACE=$PWD
TARGET_WORKSPACE=/workspace

# Config directory (host -> prepare -> container).
SOURCE_CONFIG=$HOME/.pi/agent
TARGET_CONFIG=$CONTAINER_HOME/.pi-agent

# Sessions directory (host -> container). Mounted read-write.
# One session directory per workspace, outside of the host sessions directory.
# This prevents the sandbox from seeing other sessions.
WS_SESSION_NAME=$(get_workspace_sessions_name "$SOURCE_WORKSPACE")
SOURCE_SESSIONS=$HOME/.pi/agent/sessions-sandbox/$WS_SESSION_NAME
TARGET_SESSIONS=$CONTAINER_HOME/.pi-agent/sessions
mkdir -p "$SOURCE_SESSIONS"

# omlx secrets (host -> container). Mounted read-only.
SOURCE_SECRETS=$HOME/.secrets/omlx
TARGET_SECRETS=$CONTAINER_HOME/.secrets/omlx

# --- Pre-flight checks ---

require_workspace "$SOURCE_WORKSPACE"
require_dir "$SOURCE_CONFIG" "Config directory"
require_dir "$SOURCE_SECRETS" "Secrets directory"

require_container_cli
ensure_container_system
require_container_image "$TOOL_IMAGE"

# --- Config preparations ---

# Pi needs a writable config directory, so we copy the needed files from the
# host config into a temporary directory that is mounted read-write inside the
# container.
#
# We also rewrite the baseUrl in models.json to point to the host instead of the
# container, so that Pi can reach the model servers running on the host.

CONFIG_ITEMS=(
  AGENTS.md
  auth.json
  extensions
  models.json
  prompts
  skills
  settings.json
)
create_temporary_config "$SOURCE_CONFIG" "${CONFIG_ITEMS[@]}"
rewrite_base_url "$SOURCE_CONFIG_TMP/models.json"

# --- Container mounts ---

mount_args=(
  --mount "type=bind,source=$SOURCE_WORKSPACE,target=$TARGET_WORKSPACE"
)

# Mount .git read-only on top of the workspace to protect hooks and config.
if [[ "${SANDBOX_PROTECT_GIT:-1}" == "1" ]] && is_git_repo "$SOURCE_WORKSPACE"; then
  mount_args+=(--mount "type=bind,source=$SOURCE_WORKSPACE/.git,target=$TARGET_WORKSPACE/.git,readonly")
fi

mount_args+=(
  --mount "type=bind,source=$SOURCE_CONFIG_TMP,target=$TARGET_CONFIG"
  --mount "type=bind,source=$SOURCE_SESSIONS,target=$TARGET_SESSIONS"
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
  --env "PI_CODING_AGENT_DIR=$TARGET_CONFIG" \
  --env "PI_CODING_AGENT_SESSION_DIR=$TARGET_SESSIONS" \
  "${mount_args[@]}" \
  "$TOOL_IMAGE" \
  "${command[@]}"
