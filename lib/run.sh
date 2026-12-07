# vim: ft=bash
# shellcheck shell=bash

# Returns a unique name for the sessions directory of a given workspace.
get_workspace_sessions_name() {
  local workspace_real
  workspace_real=$(realpath "$1") || return 1

  local project_hash
  project_hash=$(printf '%s' "$workspace_real" | shasum -a 256 | cut -c1-12) || return 1

  printf '%s-%s\n' "$(basename "$workspace_real")" "$project_hash"
}

# Returns the path to a temporary config directory for the given workspace,
# creating it if necessary.
create_temporary_config() {
  local src=$1
  shift 1

  SOURCE_CONFIG_TMP=$(mktemp -d)

  TMP_DIRS+=("$SOURCE_CONFIG_TMP")

  local item
  for item in "$@"; do
    if [[ -e "$src/$item" ]]; then
      cp -a "$src/$item" "$SOURCE_CONFIG_TMP/"
    fi
  done
}

# Rewrites the baseUrl in the given file to point to the host
# instead of the container.
rewrite_base_url() {
  local file=$1
  [[ -f "$file" ]] || return 0

  local from=${2:-127.0.0.1} to=${3:-host.container.internal}

  local from_re
  from_re=${from//./\\.} # Escape dots for regex

  sed -E "/\"baseUrl\"[[:space:]]*:/s#${from_re}#${to}#g" "$file" >"$file.new"
  mv "$file.new" "$file"
}
