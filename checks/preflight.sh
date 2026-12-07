#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"

usage() {
  printf 'Usage: %s --profile <participant|instructor>\n' "$0"
}

PROFILE=''
while (($# > 0)); do
  case "$1" in
    --profile)
      (($# >= 2)) || die "--profile requires a value."
      PROFILE=$2
      shift 2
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

[[ -r /etc/os-release ]] || die "Cannot read /etc/os-release."
# /etc/os-release is the system source of truth for distribution identity.
# shellcheck disable=SC1091
source /etc/os-release

case "${ID:-unknown}" in
  ubuntu | kali) ;;
  *) die "OS '${ID:-unknown}' is unsupported. Use Ubuntu or Kali Linux." ;;
esac

case "$(uname -m)" in
  x86_64 | aarch64 | arm64) ;;
  *) die "Architecture '$(uname -m)' is unsupported. Use x86_64 or arm64." ;;
esac

memory_kib=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
disk_kib=$(df -Pk "$ROOT_DIR" | awk 'NR == 2 {print $4}')

log_info "Profile: ${PROFILE}"
log_info "OS: ${PRETTY_NAME:-unknown}"
log_info "Architecture: $(uname -m)"
log_info "Memory KiB: ${memory_kib:-unknown}"
log_info "Available disk KiB: ${disk_kib:-unknown}"

if ((memory_kib < 4194304)); then
  log_warn "Less than 4 GiB RAM is available; browser-based exercises may be slow."
fi
if ((disk_kib < 5242880)); then
  log_warn "Less than 5 GiB disk space is available in the workspace filesystem."
fi

commands=(bash curl git jq unzip file python3 pipx uv node npm opencode exiftool pdfinfo dig whois sha256sum shellcheck shfmt)
for command_name in "${commands[@]}"; do
  if command -v "$command_name" >/dev/null 2>&1; then
    log_info "Command available: ${command_name}"
  else
    log_warn "Command missing: ${command_name}"
  fi
done

if command -v node >/dev/null 2>&1; then
  node_version=$(node --version 2>/dev/null)
  node_major=$(version_major "$node_version") || node_major=''
  if [[ -n "$node_major" ]] && ((node_major >= NODE_MINIMUM_MAJOR)); then
    log_info "Node.js version is compatible: ${node_version}"
  else
    log_warn "Node.js ${node_version} is older than required major ${NODE_MINIMUM_MAJOR}."
  fi
fi

case ":${PATH}:" in
  *":${HOME}/.local/bin:"*) ;;
  *) log_warn "${HOME}/.local/bin is not in PATH; user-local commands may need a new login shell." ;;
esac

log_info "Preflight completed without changing the device."
