#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"
parse_module_args "$@"
load_versions "$ROOT_DIR"
require_installation_enabled
add_user_local_bin_to_path

config_file="${ROOT_DIR}/opencode.json"
[[ -r "$config_file" ]] || die "OpenCode project configuration is missing: ${config_file}"
jq empty "$config_file" || die "OpenCode project configuration is not valid JSON."

expected_command=$(jq -cn '["openosint-mcp"]')
actual_command=$(jq -c '.mcp.servers.openosint.command // []' "$config_file")
[[ "$actual_command" == "$expected_command" ]] \
  || die "OpenOSINT MCP command differs from the reviewed local stdio command."

jq -e '
  .mcp.servers.openosint.type == "local" and
  .mcp.servers.openosint.codemode == false and
  (.mcp.servers.openosint.disabled | type == "boolean") and
  .mcp.servers.openosint.environment.OPENOSINT_ALLOW_ACTIVE == "0" and
  .mcp.servers.openosint.environment.OPENOSINT_MAX_TOOL_CALLS == "15" and
  .mcp.servers.openosint.environment.OPENOSINT_MAX_TOOL_CALLS_MULTI == "15"
' "$config_file" >/dev/null \
  || die "OpenOSINT MCP must remain local, direct-tool, passive-only, and request-limited."

expected_permissions=$(printf '%s\n' \
  "openosint_*"$'\t'"*"$'\t'"deny" \
  "openosint_search_dns"$'\t'"*"$'\t'"allow" \
  "openosint_search_rdap"$'\t'"*"$'\t'"allow" \
  "openosint_search_whois"$'\t'"*"$'\t'"allow" \
  "openosint_search_ip"$'\t'"*"$'\t'"allow" \
  "openosint_generate_dorks"$'\t'"*"$'\t'"allow" | sort)
actual_permissions=$(jq -r '
  [.permissions[]
    | select(.action | startswith("openosint_"))
    | [.action, .resource, .effect]
    | @tsv]
  | .[]
' "$config_file" | sort)
[[ "$actual_permissions" == "$expected_permissions" ]] \
  || die "OpenOSINT MCP permissions differ from the reviewed passive allowlist."

if ! command -v uv >/dev/null 2>&1; then
  if is_true "$DRY_RUN"; then
    plan_only "Require uv ${UV_VERSION} from 01-system.sh."
  else
    die "uv is required before installing OpenOSINT. Run 01-system.sh first."
  fi
fi

installed_openosint_version() {
  local tool_dir=''
  local tool_python=''

  tool_dir=$(uv tool dir 2>/dev/null) || return 1
  tool_python="${tool_dir}/openosint/bin/python"
  [[ -x "$tool_python" ]] || return 1
  "$tool_python" -c \
    'from importlib.metadata import version; print(version("openosint"))' 2>/dev/null
}

if is_true "$DRY_RUN"; then
  plan_only "Download the OpenOSINT ${OPENOSINT_VERSION} wheel from ${OPENOSINT_WHEEL_URL}."
  plan_only "Verify OpenOSINT wheel SHA-256 ${OPENOSINT_WHEEL_SHA256}."
  plan_only "Install the verified wheel into a uv-managed user tool environment."
  plan_only "Enable only the local OpenOSINT MCP entry after installation succeeds."
  exit 0
fi

current_version=$(installed_openosint_version || true)
if [[ "$current_version" == "$OPENOSINT_VERSION" ]] \
  && command -v openosint-mcp >/dev/null 2>&1; then
  log_info "OpenOSINT ${OPENOSINT_VERSION} is already installed."
else
  temp_dir=$(mktemp -d)
  trap 'rm -rf -- "$temp_dir"' EXIT
  wheel_path="${temp_dir}/openosint-${OPENOSINT_VERSION}-py3-none-any.whl"

  run_cmd "Download OpenOSINT ${OPENOSINT_VERSION}." \
    curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
    --output "$wheel_path" "$OPENOSINT_WHEEL_URL"
  printf '%s  %s\n' "$OPENOSINT_WHEEL_SHA256" "$wheel_path" \
    | sha256sum --check --status \
    || die "OpenOSINT wheel checksum verification failed."
  run_cmd "Install OpenOSINT ${OPENOSINT_VERSION} as a user-local uv tool." \
    uv tool install --force "$wheel_path"
fi

command -v openosint-mcp >/dev/null 2>&1 \
  || die "OpenOSINT installation completed but openosint-mcp is unavailable in PATH."
current_version=$(installed_openosint_version || true)
[[ "$current_version" == "$OPENOSINT_VERSION" ]] \
  || die "Unable to verify OpenOSINT ${OPENOSINT_VERSION}; found '${current_version:-none}'."

set_mcp_server_disabled "$config_file" openosint false
log_info "OpenOSINT ${OPENOSINT_VERSION} installed; its local passive-only MCP entry is enabled."
