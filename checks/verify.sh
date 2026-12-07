#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"
add_user_local_bin_to_path

usage() {
  cat <<'EOF'
Usage: ./checks/verify.sh [--framework-only | --system-only]

  --framework-only  Validate participant files and Bash syntax without checking installed tools.
  --system-only     Validate system dependencies and OpenCode without checking OSINT tools.
EOF
}

framework_only=false
system_only=false
while (($# > 0)); do
  case "$1" in
    --framework-only)
      framework_only=true
      shift
      ;;
    --system-only)
      system_only=true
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

required_files=(
  "install.sh"
  "uninstall.sh"
  "versions.env"
  "opencode.json"
  "README.md"
  "SCOPE.md"
  "PARTICIPANT_RULES.md"
  "lib/common.sh"
  "installers/01-system.sh"
  "installers/02-opencode-check.sh"
  "installers/03-skills.sh"
  "installers/04-openosint.sh"
  "installers/05-playwright-mcp.sh"
  "installers/06-cli-tools.sh"
  "bin/osint-case"
  "checks/preflight.sh"
  "checks/test-evidence-wrapper.sh"
  "checks/check-submission.sh"
  "checks/test-submission-checker.sh"
  "checks/verify.sh"
  "config/cli-policy.md"
  "config/mcp-policy.md"
  "config/sherlock-sites.json"
  "skills/manifest.sha256"
  "skills/SOURCES.md"
  "skills/REVIEW.md"
  "participant/osint-persona/CASE_BRIEF.md"
  "participant/INSTALLATION.md"
  "participant/PRACTICE_GUIDE.md"
  "participant/PROMPT_GUIDE.md"
  "participant/SUBMISSION.md"
  "participant/slides/OSINT-dengan-OpenCode-Peserta.pptx"
  "templates/EVIDENCE_LEDGER.md"
  "templates/REPORT_TEMPLATE.md"
  "labs/osint-persona/README.md"
  "labs/osint-persona/artifacts/meridian-field-brief.pdf"
  "labs/osint-persona/artifacts/field-note.xmp"
  "labs/osint-persona/artifacts/lumen-archive.txt"
  "labs/osint-persona/artifacts/manifest.json"
  "sesi1/README.md"
  "sesi1/sesi-1.md"
  "sesi2/README.md"
  "sesi2/sesi-2.md"
  "sesi2/PROSEDUR_SUBMISSION.md"
  "sesi2/SUBMISSION_TEMPLATE/README.md"
  "sesi2/SUBMISSION_TEMPLATE/environment.txt"
  "THIRD_PARTY_NOTICES.md"
)

shell_files=()
for relative_path in "${required_files[@]}"; do
  absolute_path="${ROOT_DIR}/${relative_path}"
  [[ -r "$absolute_path" ]] || die "Required file is missing: ${relative_path}"
  if [[ "$relative_path" == *.sh || "$relative_path" == "bin/osint-case" ]]; then
    shell_files+=("$absolute_path")
  fi
done

for shell_file in "${shell_files[@]}"; do
  bash -n "$shell_file"
done
log_info "Participant files and Bash syntax passed."

jq empty "${ROOT_DIR}/opencode.json" \
  || die "OpenCode project configuration is not valid JSON."
jq -e '
  .mcp.servers.openosint.type == "local" and
  .mcp.servers.openosint.codemode == false and
  .mcp.servers.openosint.environment.OPENOSINT_ALLOW_ACTIVE == "0" and
  .mcp.servers.playwright.type == "local" and
  .mcp.servers.playwright.codemode == false and
  (.mcp.servers.openosint.disabled | type == "boolean") and
  (.mcp.servers.playwright.disabled | type == "boolean")
' "${ROOT_DIR}/opencode.json" >/dev/null \
  || die "OpenCode MCP configuration does not satisfy the passive local baseline."
log_info "OpenCode MCP configuration baseline passed."

jq -e '
  length == 5 and
  all(.[]; .url | startswith("https://osint.lab-hw.my.id/"))
' "${ROOT_DIR}/config/sherlock-sites.json" >/dev/null \
  || die "Sherlock manifest does not satisfy the five-endpoint lab-only baseline."

"${ROOT_DIR}/checks/test-evidence-wrapper.sh"
"${ROOT_DIR}/checks/test-submission-checker.sh"

jq -e '
  .schema == 1 and .synthetic == true and
  (.files | length == 3) and
  ([.files[].name] | sort) == ["field-note.xmp", "lumen-archive.txt", "meridian-field-brief.pdf"]
' "${ROOT_DIR}/labs/osint-persona/artifacts/manifest.json" >/dev/null \
  || die "Synthetic artifact manifest is invalid."

while IFS=$'\t' read -r expected_digest artifact_name; do
  artifact_path="${ROOT_DIR}/labs/osint-persona/artifacts/${artifact_name}"
  actual_digest=$(sha256sum -- "$artifact_path" | awk '{print $1}')
  [[ "$actual_digest" == "$expected_digest" ]] \
    || die "Synthetic artifact checksum failed: ${artifact_name}"
done < <(jq -r '.files[] | [.sha256, .name] | @tsv' \
  "${ROOT_DIR}/labs/osint-persona/artifacts/manifest.json")
log_info "Synthetic artifact checksums passed."

if is_true "$framework_only"; then
  exit 0
fi

load_versions "$ROOT_DIR"

missing=0
system_commands=(bash curl git jq unzip file python3 pipx uv node npm opencode exiftool pdfinfo dig whois sha256sum shellcheck shfmt)
commands=("${system_commands[@]}")
if ! is_true "$system_only"; then
  commands+=(sherlock osint-case)
fi
for command_name in "${commands[@]}"; do
  if command -v "$command_name" >/dev/null 2>&1; then
    log_info "Verified command: ${command_name}"
  else
    log_warn "Missing installed command: ${command_name}"
    missing=1
  fi
done

((missing == 0)) || die "Installation verification failed. Run the completed installer first."

node_version=$(node --version 2>/dev/null)
node_major=$(version_major "$node_version") || die "Unable to parse Node.js version '${node_version}'."
((node_major >= NODE_MINIMUM_MAJOR)) \
  || die "Node.js ${node_version} is older than required major ${NODE_MINIMUM_MAJOR}."

installed_opencode_version=$(opencode --version 2>/dev/null)
installed_opencode_version=${installed_opencode_version##* }
installed_opencode_version=${installed_opencode_version#v}
installed_opencode_major=$(version_major "$installed_opencode_version") \
  || die "Unable to parse OpenCode version '${installed_opencode_version}'."
pinned_opencode_major=$(version_major "$OPENCODE_VERSION") \
  || die "Unable to parse pinned OpenCode version '${OPENCODE_VERSION}'."
((installed_opencode_major == pinned_opencode_major)) \
  || die "OpenCode ${installed_opencode_version} is incompatible with pinned major ${pinned_opencode_major}."

if ! is_true "$system_only"; then
  sherlock_version_output=$(sherlock --version 2>/dev/null)
  installed_sherlock_version=$(sed -n 's/^Sherlock v//p' <<<"$sherlock_version_output")
  [[ "$installed_sherlock_version" == "$SHERLOCK_VERSION" ]] \
    || die "Sherlock version verification failed: expected ${SHERLOCK_VERSION}, found ${installed_sherlock_version:-unknown}."
fi

log_info "Installed tool verification passed without running an active scan."
