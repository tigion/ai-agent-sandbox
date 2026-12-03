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
require_safe_workspace() {
  local dir
  dir=$(realpath "$1")

  if [[ "$dir" == "$(realpath "$HOME")" || "$dir" == "/" ]]; then
    echo "Error: Refusing to mount '$dir' as workspace." >&2
    exit 1
  fi
}

# Exits with an error unless the directory is a git repository.
require_git_repo() {
  if [[ ! -e "$1/.git" ]]; then
    echo "Error: '$1' is not a git repository." >&2
    exit 1
  fi
}
