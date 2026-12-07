# vim: ft=bash
# shellcheck shell=bash

# Exits with an error unless the directory exists.
require_dir() {
  if [[ ! -d "$1" ]]; then
    echo "Error: ${2:-Directory} '$1' does not exist." >&2
    exit 1
  fi
}

# Exits with an error unless the file exists.
require_file() {
  if [[ ! -f "$1" ]]; then
    echo "Error: ${2:-File} '$1' does not exist." >&2
    exit 1
  fi
}

# Exits with an error if the directory is the home directory or the root directory.
refuse_home_and_root() {
  local dir
  dir=$(realpath "$1")

  if [[ "$dir" == "$(realpath "$HOME")" || "$dir" == "/" ]]; then
    echo "Error: Refusing to mount '$dir' as workspace." >&2
    exit 1
  fi
}

is_git_repo() {
  [[ -e "$1/.git" ]]
}

# Exits with an error unless the directory is a git repository.
require_git_repo() {
  if ! is_git_repo "$1"; then
    echo "Error: '$1' is not a git repository." >&2
    exit 1
  fi
}

# Exits with an error unless the directory is a usable workspace.
# The git check is skipped when SANDBOX_REQUIRE_GIT=0 (--no-git-check).
require_workspace() {
  refuse_home_and_root "$1"

  if [[ "${SANDBOX_REQUIRE_GIT:-1}" == "1" ]]; then
    require_git_repo "$1"
  fi
}
