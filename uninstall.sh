#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"

usage() {
  cat <<'EOF'
Usage: ./uninstall.sh --profile <participant|instructor> [--dry-run]

The scaffold does not remove system packages or user data. Removal actions will
only be added for components recorded by the completed installer.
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

state_file="${ROOT_DIR}/.state/install-manifest.tsv"
if [[ ! -f "$state_file" ]]; then
  log_info "No project install manifest exists. Nothing will be removed."
  exit 0
fi

die "Uninstall actions are not implemented while SCAFFOLD_ONLY=${SCAFFOLD_ONLY:-true}."
