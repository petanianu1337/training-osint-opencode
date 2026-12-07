#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"

usage() {
  cat <<'EOF'
Usage: ./install.sh --profile <participant|instructor> [--dry-run]

Options:
  --profile PROFILE  Required installation profile.
  --dry-run          Print the module plan without changing the device.
  --help             Show this help text.

Only --dry-run is allowed while SCAFFOLD_ONLY=true. Released training packages
set this value to false after validation is complete.
EOF
}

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
    --help | -h)
      usage
      exit 0
      ;;
    *)
      usage >&2
      die "Unknown argument: $1"
      ;;
  esac
done

validate_profile "$PROFILE"
load_versions "$ROOT_DIR"
add_user_local_bin_to_path

if is_true "${SCAFFOLD_ONLY:-true}" && ! is_true "$DRY_RUN"; then
  die "Installation is locked pending release validation. Run with --dry-run only."
fi

modules=(
  "01-system.sh"
  "02-opencode-check.sh"
  "03-skills.sh"
  "04-openosint.sh"
  "05-playwright-mcp.sh"
  "06-cli-tools.sh"
)

log_info "Training stack: ${TRAINING_STACK_VERSION}"
log_info "Profile: ${PROFILE}"
log_info "Dry-run: ${DRY_RUN}"

for module_name in "${modules[@]}"; do
  module_path="${ROOT_DIR}/installers/${module_name}"
  [[ -r "$module_path" ]] || die "Missing installer module: ${module_path}"

  module_args=(--profile "$PROFILE")
  if is_true "$DRY_RUN"; then
    module_args+=(--dry-run)
  fi

  log_info "Running module ${module_name}"
  bash "$module_path" "${module_args[@]}"
done

if is_true "$DRY_RUN"; then
  log_info "Installer dry-run completed without changing the device."
else
  log_info "Installer completed for profile '${PROFILE}'."
fi
