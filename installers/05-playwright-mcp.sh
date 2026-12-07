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

expected_command=$(jq -cn '[
  "playwright-mcp",
  "--browser", "chromium",
  "--isolated",
  "--headless",
  "--block-service-workers",
  "--no-webmcp",
  "--allowed-origins", "https://osint.lab-hw.my.id",
  "--codegen", "none",
  "--image-responses", "omit",
  "--output-dir", "evidence/browser",
  "--output-max-size", "52428800",
  "--timeout-action", "5000",
  "--timeout-navigation", "30000",
  "--idle-timeout", "300000"
]')
actual_command=$(jq -c '.mcp.servers.playwright.command // []' "$config_file")
[[ "$actual_command" == "$expected_command" ]] \
  || die "Playwright MCP command differs from the reviewed isolated-browser command."

jq -e '
  .mcp.servers.playwright.type == "local" and
  .mcp.servers.playwright.codemode == false and
  (.mcp.servers.playwright.disabled | type == "boolean")
' "$config_file" >/dev/null \
  || die "Playwright MCP must remain a local server with direct tool permissions."

expected_permissions=$(printf '%s\n' \
  "playwright_*"$'\t'"*"$'\t'"deny" \
  "playwright_browser_navigate"$'\t'"*"$'\t'"allow" \
  "playwright_browser_snapshot"$'\t'"*"$'\t'"allow" \
  "playwright_browser_find"$'\t'"*"$'\t'"allow" \
  "playwright_browser_take_screenshot"$'\t'"*"$'\t'"allow" \
  "playwright_browser_network_requests"$'\t'"*"$'\t'"allow" \
  "playwright_browser_network_request"$'\t'"*"$'\t'"allow" \
  "playwright_browser_console_messages"$'\t'"*"$'\t'"allow" \
  "playwright_browser_close"$'\t'"*"$'\t'"allow" | sort)
actual_permissions=$(jq -r '
  [.permissions[]
    | select(.action | startswith("playwright_"))
    | [.action, .resource, .effect]
    | @tsv]
  | .[]
' "$config_file" | sort)
[[ "$actual_permissions" == "$expected_permissions" ]] \
  || die "Playwright MCP permissions differ from the reviewed evidence-only allowlist."

if command -v node >/dev/null 2>&1; then
  node_version=$(node --version 2>/dev/null)
  node_major=$(version_major "$node_version") \
    || die "Unable to parse Node.js version '${node_version}'."
  ((node_major >= NODE_MINIMUM_MAJOR)) \
    || die "Playwright MCP requires Node.js major ${NODE_MINIMUM_MAJOR} or newer."
elif is_true "$DRY_RUN"; then
  plan_only "Require Node.js major ${NODE_MINIMUM_MAJOR} or newer from 01-system.sh."
else
  die "Node.js is required before installing Playwright MCP. Run 01-system.sh first."
fi

if ! command -v npm >/dev/null 2>&1; then
  if is_true "$DRY_RUN"; then
    plan_only "Require npm from 01-system.sh."
  else
    die "npm is required before installing Playwright MCP. Run 01-system.sh first."
  fi
fi

if is_true "$DRY_RUN"; then
  plan_only "Verify npm integrity for @playwright/mcp@${PLAYWRIGHT_MCP_VERSION}: ${PLAYWRIGHT_MCP_NPM_INTEGRITY}"
  plan_only "Install @playwright/mcp@${PLAYWRIGHT_MCP_VERSION} in ${HOME}/.local."
  plan_only "Install the pinned Chromium runtime and its supported system dependencies."
  plan_only "Create ${ROOT_DIR}/evidence/browser with user-only permissions."
  plan_only "Enable only the local isolated Playwright MCP entry after installation succeeds."
  exit 0
fi

registry_integrity=$(npm view "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" dist.integrity 2>/dev/null) \
  || die "Unable to read Playwright MCP integrity from the npm registry."
[[ "$registry_integrity" == "$PLAYWRIGHT_MCP_NPM_INTEGRITY" ]] \
  || die "Playwright MCP npm integrity does not match versions.env; installation stopped."

installed_version=$(npm list --global --prefix "${HOME}/.local" \
  "@playwright/mcp" --depth=0 --json 2>/dev/null \
  | jq -r '.dependencies["@playwright/mcp"].version // empty') || installed_version=''
if [[ "$installed_version" == "$PLAYWRIGHT_MCP_VERSION" ]] \
  && command -v playwright-mcp >/dev/null 2>&1; then
  log_info "Playwright MCP ${PLAYWRIGHT_MCP_VERSION} is already installed."
else
  run_cmd "Install Playwright MCP ${PLAYWRIGHT_MCP_VERSION} in the user-local prefix." \
    npm install --global --prefix "${HOME}/.local" \
    "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}"
fi

command -v playwright-mcp >/dev/null 2>&1 \
  || die "Playwright MCP installation completed but its command is unavailable in PATH."

npm_root=$(npm root --global --prefix "${HOME}/.local")
mcp_package_root="${npm_root}/@playwright/mcp"
[[ -r "${mcp_package_root}/package.json" ]] \
  || die "Unable to locate the installed Playwright MCP package."
runtime_version=$(jq -r '.dependencies.playwright // empty' "${mcp_package_root}/package.json")
[[ "$runtime_version" == "$PLAYWRIGHT_RUNTIME_VERSION" ]] \
  || die "Playwright runtime version '${runtime_version}' differs from pinned '${PLAYWRIGHT_RUNTIME_VERSION}'."

playwright_package_json=$(node -e '
  process.stdout.write(require.resolve("playwright/package.json", {paths: [process.argv[1]]}));
' "$mcp_package_root")
playwright_cli="$(dirname -- "$playwright_package_json")/cli.js"
[[ -r "$playwright_cli" ]] || die "Unable to locate the pinned Playwright browser installer."

run_cmd "Install the pinned Chromium runtime and required OS libraries." \
  node "$playwright_cli" install --with-deps chromium
run_cmd "Create the browser evidence directory." mkdir -p "${ROOT_DIR}/evidence/browser"
run_cmd "Restrict the browser evidence directory to the current user." \
  chmod 700 "${ROOT_DIR}/evidence/browser"

set_mcp_server_disabled "$config_file" playwright false
log_info "Playwright MCP ${PLAYWRIGHT_MCP_VERSION} and its isolated Chromium runtime are installed."
