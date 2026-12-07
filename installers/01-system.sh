#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"
parse_module_args "$@"
load_versions "$ROOT_DIR"
require_installation_enabled

[[ -r /etc/os-release ]] || die "Cannot read /etc/os-release."
# /etc/os-release is the system source of truth for distribution identity.
# shellcheck disable=SC1091
source /etc/os-release

case "${ID:-unknown}" in
  ubuntu | kali) ;;
  *) die "Unsupported OS '${ID:-unknown}'. Supported distributions: Ubuntu and Kali Linux." ;;
esac

case "$(uname -m)" in
  x86_64 | aarch64 | arm64) ;;
  *) die "Unsupported architecture '$(uname -m)'. Supported architectures: x86_64 and arm64." ;;
esac

add_user_local_bin_to_path

system_packages=(
  ca-certificates
  coreutils
  curl
  dnsutils
  file
  git
  jq
  libatomic1
  libimage-exiftool-perl
  pipx
  poppler-utils
  python3
  python3-venv
  shellcheck
  shfmt
  tar
  unzip
  whois
  xz-utils
)

missing_packages=()
for package_name in "${system_packages[@]}"; do
  if dpkg-query -W -f='${Status}' "$package_name" 2>/dev/null | grep -qx 'install ok installed'; then
    continue
  fi
  missing_packages+=("$package_name")
done

sudo_command=()
if ((EUID != 0)); then
  if command -v sudo >/dev/null 2>&1; then
    sudo_command=(sudo)
  elif is_true "$DRY_RUN"; then
    sudo_command=(sudo)
    log_warn "sudo is not available here; dry-run will still show the intended APT commands."
  else
    die "Root privileges are required to install APT packages. Install sudo or run as root."
  fi
fi

apt_command=("${sudo_command[@]}" env DEBIAN_FRONTEND=noninteractive)

if ((${#missing_packages[@]} > 0)); then
  run_cmd "Refresh APT metadata." "${apt_command[@]}" apt-get update
  run_cmd "Install required Ubuntu/Kali packages: ${missing_packages[*]}" \
    "${apt_command[@]}" apt-get install --yes --no-install-recommends "${missing_packages[@]}"
else
  log_info "All required APT packages are already installed."
fi

ensure_uv() {
  local current_version=''

  if command -v uv >/dev/null 2>&1; then
    current_version=$(uv --version 2>/dev/null | awk 'NR == 1 {print $2}')
  fi

  if [[ "$current_version" == "$UV_VERSION" ]]; then
    log_info "uv ${UV_VERSION} is already installed."
    return 0
  fi

  if [[ -n "$current_version" ]]; then
    log_warn "uv ${current_version} is installed; the training stack pins ${UV_VERSION}."
  fi
  run_cmd "Install uv ${UV_VERSION} in the current user's pipx environment." \
    pipx install --force "uv==${UV_VERSION}"
}

ensure_node() {
  local current_version=''
  local current_major=''
  local architecture=''
  local archive_name=''
  local expected_sha256=''
  local install_parent="${HOME}/.local/opt"
  local install_dir=''
  local download_url=''
  local destination=''
  local executable_name=''

  if command -v node >/dev/null 2>&1; then
    current_version=$(node --version 2>/dev/null)
    current_major=$(version_major "$current_version") || current_major=''
  fi

  if [[ -n "$current_major" ]] && ((current_major >= NODE_MINIMUM_MAJOR)); then
    log_info "Node.js ${current_version} satisfies the minimum major version ${NODE_MINIMUM_MAJOR}."
    return 0
  fi

  case "$(uname -m)" in
    x86_64)
      architecture=x64
      expected_sha256=$NODE_LINUX_X64_SHA256
      ;;
    aarch64 | arm64)
      architecture=arm64
      expected_sha256=$NODE_LINUX_ARM64_SHA256
      ;;
  esac

  archive_name="node-v${NODE_FALLBACK_VERSION}-linux-${architecture}.tar.xz"
  install_dir="${install_parent}/node-v${NODE_FALLBACK_VERSION}-linux-${architecture}"
  download_url="https://nodejs.org/dist/v${NODE_FALLBACK_VERSION}/${archive_name}"

  if [[ -x "${install_dir}/bin/node" ]]; then
    log_info "Pinned Node.js fallback already exists at ${install_dir}."
  elif is_true "$DRY_RUN"; then
    plan_only "Download ${download_url}."
    plan_only "Verify SHA-256 ${expected_sha256}."
    plan_only "Extract Node.js into ${install_dir}."
  else
    (
      temp_dir=$(mktemp -d)
      trap 'rm -rf -- "$temp_dir"' EXIT
      run_cmd "Download Node.js ${NODE_FALLBACK_VERSION}." \
        curl --fail --silent --show-error --location \
        --output "${temp_dir}/${archive_name}" "$download_url"
      printf '%s  %s\n' "$expected_sha256" "${temp_dir}/${archive_name}" | sha256sum --check --status \
        || die "Node.js checksum verification failed for ${archive_name}."
      run_cmd "Create the user-local Node.js directory." mkdir -p "$install_parent"
      run_cmd "Extract Node.js ${NODE_FALLBACK_VERSION}." \
        tar --extract --file "${temp_dir}/${archive_name}" --directory "$install_parent"
    )
  fi

  run_cmd "Create the user-local executable directory." mkdir -p "${HOME}/.local/bin"
  for executable_name in node npm npx corepack; do
    destination="${HOME}/.local/bin/${executable_name}"
    if [[ -e "${install_dir}/bin/${executable_name}" ]]; then
      if [[ -e "$destination" && ! -L "$destination" ]]; then
        die "Refusing to replace non-symlink ${destination}. Move it manually and rerun."
      fi
      run_cmd "Link ${executable_name} into the user-local executable directory." \
        ln -sfn "${install_dir}/bin/${executable_name}" "$destination"
    elif is_true "$DRY_RUN"; then
      plan_only "Link ${executable_name} from ${install_dir}/bin after extraction."
    fi
  done
}

ensure_uv
ensure_node

log_info "System dependency module completed for profile '${PROFILE}'."
