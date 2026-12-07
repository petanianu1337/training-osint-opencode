#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"
parse_module_args "$@"
load_versions "$ROOT_DIR"
require_installation_enabled

add_user_local_bin_to_path

normalize_opencode_version() {
  local raw_version=$1

  raw_version=${raw_version##* }
  raw_version=${raw_version#v}
  printf '%s\n' "$raw_version"
}

installed_version=''
if command -v opencode >/dev/null 2>&1; then
  installed_version=$(normalize_opencode_version "$(opencode --version 2>/dev/null)")
fi

if [[ -n "$installed_version" ]]; then
  if [[ "$installed_version" == "$OPENCODE_VERSION" ]]; then
    log_info "OpenCode ${OPENCODE_VERSION} is already installed at $(command -v opencode)."
    exit 0
  fi

  installed_major=$(version_major "$installed_version") || installed_major=''
  expected_major=$(version_major "$OPENCODE_VERSION") || die "Invalid pinned OpenCode version."
  if [[ -n "$installed_major" ]] && ((installed_major == expected_major)); then
    log_warn "OpenCode ${installed_version} is installed instead of pinned ${OPENCODE_VERSION}."
    log_info "The existing compatible major version is preserved; the installer will not replace it."
    exit 0
  fi

  die "OpenCode ${installed_version} is incompatible with pinned major ${expected_major}. Review it manually; no replacement was attempted."
fi

if [[ "$PROFILE" == "instructor" ]]; then
  if is_true "$DRY_RUN"; then
    plan_only "Require an existing OpenCode installation for the instructor profile; no replacement will be attempted."
    exit 0
  fi
  die "OpenCode is missing for the instructor profile. Install or restore it manually before continuing; this module will not replace the VPS installation."
fi

if command -v node >/dev/null 2>&1; then
  node_version=$(node --version 2>/dev/null)
  node_major=$(version_major "$node_version") || die "Unable to parse Node.js version '${node_version}'."
  ((node_major >= NODE_MINIMUM_MAJOR)) \
    || die "Node.js major ${NODE_MINIMUM_MAJOR} or newer is required; found ${node_version}."
elif is_true "$DRY_RUN"; then
  plan_only "Require Node.js major ${NODE_MINIMUM_MAJOR} or newer from 01-system.sh."
else
  die "Node.js is required before installing OpenCode. Run 01-system.sh first."
fi

if ! command -v npm >/dev/null 2>&1; then
  if is_true "$DRY_RUN"; then
    plan_only "Require npm from 01-system.sh."
  else
    die "npm is required before installing OpenCode. Run 01-system.sh first."
  fi
fi

if is_true "$DRY_RUN"; then
  plan_only "Verify npm integrity for ${OPENCODE_NPM_PACKAGE}@${OPENCODE_VERSION}: ${OPENCODE_NPM_INTEGRITY}"
else
  if ! registry_integrity=$(npm view \
    "${OPENCODE_NPM_PACKAGE}@${OPENCODE_VERSION}" dist.integrity 2>/dev/null); then
    die "Unable to read OpenCode package integrity from the npm registry."
  fi
  [[ "$registry_integrity" == "$OPENCODE_NPM_INTEGRITY" ]] \
    || die "OpenCode npm integrity does not match versions.env; installation stopped."
fi

run_cmd "Install OpenCode ${OPENCODE_VERSION} for the participant in the user-local prefix." \
  npm install --global --prefix "${HOME}/.local" \
  "${OPENCODE_NPM_PACKAGE}@${OPENCODE_VERSION}"

if is_true "$DRY_RUN"; then
  plan_only "Verify OpenCode ${OPENCODE_VERSION} after installation."
  exit 0
fi

command -v opencode >/dev/null 2>&1 \
  || die "OpenCode installation completed but the command is not available in PATH. Add ${HOME}/.local/bin to PATH."
installed_version=$(normalize_opencode_version "$(opencode --version 2>/dev/null)")
[[ "$installed_version" == "$OPENCODE_VERSION" ]] \
  || die "OpenCode version verification failed: expected ${OPENCODE_VERSION}, found ${installed_version}."
log_info "OpenCode ${installed_version} installation verified."
