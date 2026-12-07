#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=lib/common.sh
source "${ROOT_DIR}/lib/common.sh"
parse_module_args "$@"
load_versions "$ROOT_DIR"

require_installation_enabled

skill_root="${ROOT_DIR}/.opencode/skills"
manifest="${ROOT_DIR}/skills/manifest.sha256"
config_file="${ROOT_DIR}/opencode.json"
expected_skills=(osint-training-guardrails osint-investigation osint write-the-intel-brief)

[[ -d "$skill_root" ]] || die "Project skill directory is missing: ${skill_root}"
[[ -r "$manifest" ]] || die "Skill checksum manifest is missing: ${manifest}"
[[ -r "$config_file" ]] || die "OpenCode project configuration is missing: ${config_file}"

jq empty "$config_file" || die "OpenCode project configuration is not valid JSON."

mapfile -t actual_skills < <(
  find "$skill_root" -mindepth 2 -maxdepth 2 -type f -name SKILL.md \
    -printf '%h\n' | xargs -r -n1 basename | sort
)
expected_sorted=$(printf '%s\n' "${expected_skills[@]}" | sort)
actual_sorted=$(printf '%s\n' "${actual_skills[@]}" | sort)
[[ "$actual_sorted" == "$expected_sorted" ]] \
  || die "Project skill IDs differ from the four-item allowlist."

mapfile -t manifest_files < <(awk '{print $2}' "$manifest" | sort)
mapfile -t actual_files < <(
  cd "$ROOT_DIR"
  find .opencode/skills -type f -printf '%p\n' | sort
)
manifest_file_list=$(printf '%s\n' "${manifest_files[@]}")
actual_file_list=$(printf '%s\n' "${actual_files[@]}")
[[ "$actual_file_list" == "$manifest_file_list" ]] \
  || die "Project skill files differ from the reviewed checksum manifest."

if find "$skill_root" -type l -print -quit | grep -q .; then
  die "Symlinks are not allowed inside project skill bundles."
fi
if find "$skill_root" -type f -perm /111 -print -quit | grep -q .; then
  die "Executable files are not allowed inside project skill bundles."
fi
if find "$skill_root" ! -type d ! -type f -print -quit | grep -q .; then
  die "Only regular files and directories are allowed inside project skill bundles."
fi

(
  cd "$ROOT_DIR"
  sha256sum --check --strict "skills/manifest.sha256"
)

skill_permissions=$(jq -r '
  [.permissions[] | select(.action == "skill") | [.resource, .effect] | @tsv] | .[]
' "$config_file")
for skill_id in "${expected_skills[@]}"; do
  grep -Fqx "${skill_id}"$'\t'"allow" <<<"$skill_permissions" \
    || die "OpenCode configuration does not allow skill '${skill_id}'."
done
grep -Fqx "*"$'\t'"deny" <<<"$skill_permissions" \
  || die "OpenCode configuration must deny unreviewed skill IDs by default."

expected_permissions=$(printf '%s\n' \
  "*"$'\t'"deny" \
  "osint-training-guardrails"$'\t'"allow" \
  "osint-investigation"$'\t'"allow" \
  "osint"$'\t'"allow" \
  "write-the-intel-brief"$'\t'"allow" | sort)
actual_permissions=$(printf '%s\n' "$skill_permissions" | sort)
[[ "$actual_permissions" == "$expected_permissions" ]] \
  || die "OpenCode skill permissions contain an unexpected rule."

plan_only "Use four project-scoped, checksum-verified Agent Skills for profile '${PROFILE}'."
log_info "Agent Skill verification completed without installing a global skill."
