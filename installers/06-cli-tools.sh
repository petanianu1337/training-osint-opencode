#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"
parse_module_args "$@"
load_versions "$ROOT_DIR"
require_installation_enabled
add_user_local_bin_to_path

wrapper_source="${ROOT_DIR}/bin/osint-case"
wrapper_destination="${HOME}/.local/bin/osint-case"
sherlock_manifest="${ROOT_DIR}/config/sherlock-sites.json"

[[ "$SHERLOCK_SITE_TIMEOUT_SECONDS" =~ ^[1-9][0-9]*$ ]] \
  || die "SHERLOCK_SITE_TIMEOUT_SECONDS must be a positive integer."
[[ "$SHERLOCK_RUN_TIMEOUT_SECONDS" =~ ^[1-9][0-9]*$ ]] \
  || die "SHERLOCK_RUN_TIMEOUT_SECONDS must be a positive integer."

[[ -x "$wrapper_source" ]] || die "Evidence wrapper is missing or not executable: ${wrapper_source}"
[[ -r "$sherlock_manifest" ]] || die "Sherlock manifest is missing: ${sherlock_manifest}"
jq -e '
  length == 5 and
  all(.[];
    .errorType == "status_code" and
    (.url | startswith("https://osint.lab-hw.my.id/")) and
    (.urlMain | startswith("https://osint.lab-hw.my.id/")))
' "$sherlock_manifest" >/dev/null \
  || die "Sherlock manifest must contain exactly five status-code endpoints on the lab domain."

if ! command -v exiftool >/dev/null 2>&1; then
  if is_true "$DRY_RUN"; then
    plan_only "Require ExifTool from 01-system.sh."
  else
    die "ExifTool is required. Run 01-system.sh first."
  fi
fi

if ! command -v pipx >/dev/null 2>&1; then
  if is_true "$DRY_RUN"; then
    plan_only "Require pipx from 01-system.sh."
  else
    die "pipx is required before installing Sherlock. Run 01-system.sh first."
  fi
fi

installed_sherlock_version() {
  local metadata=''

  metadata=$(pipx runpip sherlock-project show sherlock-project \
    --disable-pip-version-check 2>/dev/null) || return 1
  awk -F': ' '$1 == "Version" {print $2; exit}' <<<"$metadata"
}

if is_true "$DRY_RUN"; then
  plan_only "Verify ExifTool is available from the system dependency module."
  plan_only "Download Sherlock ${SHERLOCK_VERSION} from ${SHERLOCK_WHEEL_URL}."
  plan_only "Verify Sherlock wheel SHA-256 ${SHERLOCK_WHEEL_SHA256}."
  plan_only "Install Sherlock ${SHERLOCK_VERSION} in an isolated user-local pipx environment."
  plan_only "Link ${wrapper_destination} to the reviewed project evidence wrapper."
  plan_only "Create ${ROOT_DIR}/evidence with user-only permissions."
  exit 0
fi

current_version=$(installed_sherlock_version || true)
if [[ "$current_version" == "$SHERLOCK_VERSION" ]] \
  && command -v sherlock >/dev/null 2>&1; then
  log_info "Sherlock ${SHERLOCK_VERSION} is already installed in pipx."
else
  temp_dir=$(mktemp -d)
  trap 'rm -rf -- "$temp_dir"' EXIT
  wheel_path="${temp_dir}/sherlock_project-${SHERLOCK_VERSION}-py3-none-any.whl"
  run_cmd "Download Sherlock ${SHERLOCK_VERSION}." \
    curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
    --output "$wheel_path" "$SHERLOCK_WHEEL_URL"
  printf '%s  %s\n' "$SHERLOCK_WHEEL_SHA256" "$wheel_path" \
    | sha256sum --check --status \
    || die "Sherlock wheel checksum verification failed."
  run_cmd "Install Sherlock ${SHERLOCK_VERSION} in an isolated pipx environment." \
    pipx install --force "$wheel_path"
fi

current_version=$(installed_sherlock_version || true)
[[ "$current_version" == "$SHERLOCK_VERSION" ]] \
  || die "Unable to verify Sherlock ${SHERLOCK_VERSION}; found '${current_version:-none}'."
command -v sherlock >/dev/null 2>&1 \
  || die "Sherlock installation completed but its command is unavailable in PATH."

run_cmd "Create the user-local executable directory." mkdir -p "${HOME}/.local/bin"
if [[ -e "$wrapper_destination" && ! -L "$wrapper_destination" ]]; then
  die "Refusing to replace non-symlink ${wrapper_destination}. Move it manually and rerun."
fi
run_cmd "Link the evidence wrapper into the user-local executable directory." \
  ln -sfn "$wrapper_source" "$wrapper_destination"
run_cmd "Create the project evidence directory." mkdir -p "${ROOT_DIR}/evidence"
run_cmd "Restrict the project evidence directory to the current user." \
  chmod 700 "${ROOT_DIR}/evidence"

log_info "CLI OSINT and evidence utilities completed for profile '${PROFILE}'."
