# vim: ft=bash
# shellcheck shell=bash

# Exits with an error unless the current Bash version is at least 4.4.
require_bash_4_4() {
  local major=${BASH_VERSINFO[0]:-0} minor=${BASH_VERSINFO[1]:-0}
  local min_major=4 min_minor=4

  if ((major < min_major || (major == min_major && minor < min_minor))); then
    printf 'Error: Bash %d.%d or newer is required (found: %s).\n' \
      "$min_major" "$min_minor" "${BASH_VERSION:-unknown}" >&2
    exit 1
  fi
}

require_bash_4_4
