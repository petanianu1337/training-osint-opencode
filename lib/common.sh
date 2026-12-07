#!/usr/bin/env bash

if [[ -n "${TRAINING_OSINT_COMMON_LOADED:-}" ]]; then
  return 0
fi
TRAINING_OSINT_COMMON_LOADED=1

log_info() {
  printf '[INFO] %s\n' "$*"
}

log_warn() {
  printf '[WARN] %s\n' "$*" >&2
}

die() {
  printf '[ERROR] %s\n' "$*" >&2
  exit 1
}

is_true() {
  [[ "${1:-false}" == "true" ]]
}

validate_profile() {
  case "${1:-}" in
    instructor | participant) ;;
    *) die "Profile must be 'instructor' or 'participant'." ;;
  esac
}

add_user_local_bin_to_path() {
  local user_bin="${HOME}/.local/bin"

  case ":${PATH}:" in
    *":${user_bin}:"*) ;;
    *) export PATH="${user_bin}:${PATH}" ;;
  esac
}

version_major() {
  local version=$1

  version=${version#v}
  version=${version%%.*}
  [[ "$version" =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' "$version"
}

print_command() {
  local argument

  printf '    '
  for argument in "$@"; do
    printf '%q ' "$argument"
  done
  printf '\n'
}

run_cmd() {
  local description=$1
  shift

  if is_true "${DRY_RUN:-false}"; then
    log_info "DRY-RUN: ${description}"
    print_command "$@"
    return 0
  fi

  log_info "$description"
  "$@"
}

set_mcp_server_disabled() {
  local config_file=$1
  local server_name=$2
  local disabled=$3
  local temp_file=''

  [[ "$disabled" == "true" || "$disabled" == "false" ]] \
    || die "MCP disabled state must be true or false."
  [[ -f "$config_file" ]] || die "OpenCode configuration is missing: ${config_file}"
  jq -e --arg server "$server_name" '.mcp.servers[$server] != null' "$config_file" >/dev/null \
    || die "MCP server '${server_name}' is missing from ${config_file}."

  temp_file=$(mktemp "${config_file}.tmp.XXXXXX")
  if ! jq --arg server "$server_name" --argjson disabled "$disabled" \
    '.mcp.servers[$server].disabled = $disabled' "$config_file" >"$temp_file"; then
    rm -f -- "$temp_file"
    die "Unable to update MCP server '${server_name}' in ${config_file}."
  fi
  chmod --reference="$config_file" "$temp_file"
  mv -- "$temp_file" "$config_file"
}

plan_only() {
  log_info "PLANNED: $*"
}

load_versions() {
  local root_dir=$1
  local versions_file="${root_dir}/versions.env"

  [[ -r "$versions_file" ]] || die "Cannot read ${versions_file}."
  set -a
  # versions.env is maintained by this project and contains shell assignments only.
  # shellcheck disable=SC1090
  source "$versions_file"
  set +a
}

require_installation_enabled() {
  if is_true "${SCAFFOLD_ONLY:-true}" && ! is_true "${DRY_RUN:-false}"; then
    die "Installation is disabled while SCAFFOLD_ONLY=true. Use --dry-run until all modules are complete."
  fi
}

parse_module_args() {
  PROFILE=''
  DRY_RUN=false

  while (($# > 0)); do
    case "$1" in
      --profile)
        (($# >= 2)) || die "--profile requires a value."
        PROFILE=$2
        shift 2
        ;;
      --dry-run)
        DRY_RUN=true
        shift
        ;;
      *) die "Unknown module argument: $1" ;;
    esac
  done

  validate_profile "$PROFILE"
  export PROFILE DRY_RUN
}
