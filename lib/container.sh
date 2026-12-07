# vim: ft=bash
# shellcheck shell=bash

# shellcheck disable=SC2034
BASE_IMAGE="localhost/ai-agent-sandbox/base:latest"
TMP_DIRS=()

is_started=0

# Exits with an error if the container CLI is not installed.
require_container_cli() {
  if ! command -v container >/dev/null 2>&1; then
    echo "Error: 'container' CLI not found." >&2
    exit 1
  fi
}

is_container_system_running() {
  container system status >/dev/null 2>&1
}

# Starts the container system if it is not already running.
ensure_container_system() {
  if ! is_container_system_running; then
    echo "Starting container system..."
    container system start
    echo
    is_started=1
  fi
}

# Stops the container system if it was started by this script.
stop_container_system() {
  if [[ "$is_started" == "1" ]]; then
    echo
    echo "Stopping container system..."
    container system stop || true
    is_started=0
  fi
}

# Succeeds if the given image exists.
container_image_exists() {
  container image inspect "$1" >/dev/null 2>&1
}

# Exits with an error if the container image does not exist.
require_container_image() {
  if ! container_image_exists "$1"; then
    echo "Error: Container image '$1' not found. Please build it first." >&2
    exit 1
  fi
}

cleanup() {
  stop_container_system
  rm -rf "${TMP_DIRS[@]}"
}

trap cleanup EXIT
