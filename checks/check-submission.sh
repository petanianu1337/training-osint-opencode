#!/usr/bin/env bash
set -euo pipefail

MAX_FILES=500
MAX_TOTAL_BYTES=$((100 * 1024 * 1024))
MAX_FILE_BYTES=$((25 * 1024 * 1024))

usage() {
  printf 'Usage: %s /path/to/NAMA-PESERTA\n' "${0##*/}"
}

fail() {
  printf '[FAIL] %s\n' "$*" >&2
  exit 1
}

require_heading() {
  local file=$1
  local heading=$2

  grep -Fqx -- "$heading" "$file" \
    || fail "Required heading is missing from ${file##*/}: ${heading}"
}

[[ $# == 1 ]] || {
  usage >&2
  exit 2
}

submission_input=$1
[[ -d "$submission_input" && ! -L "$submission_input" ]] \
  || fail "Submission must be an existing directory and not a symlink: ${submission_input}"
submission_root=$(realpath -e -- "$submission_input") \
  || fail "Unable to resolve submission directory: ${submission_input}"

submission_name=${submission_root##*/}
[[ "$submission_name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$ ]] \
  || fail "Submission directory name must use 1-64 letters, digits, dots, underscores, or hyphens."

symlink_path=$(find "$submission_root" -type l -print -quit)
[[ -z "$symlink_path" ]] || fail "Symlinks are not allowed: ${symlink_path#"$submission_root"/}"

special_path=$(find "$submission_root" -mindepth 1 ! -type d ! -type f ! -type l -print -quit)
[[ -z "$special_path" ]] \
  || fail "Special files are not allowed: ${special_path#"$submission_root"/}"

required_files=(
  REPORT.md
  EVIDENCE_LEDGER.md
  environment.txt
  evidence/hashes.sha256
)
required_directories=(
  evidence/raw
  evidence/metadata
  evidence/sherlock
  evidence/screenshots
)

for relative_path in "${required_files[@]}"; do
  path="${submission_root}/${relative_path}"
  [[ -f "$path" && ! -L "$path" && -s "$path" ]] \
    || fail "Required non-empty file is missing: ${relative_path}"
done
for relative_path in "${required_directories[@]}"; do
  path="${submission_root}/${relative_path}"
  [[ -d "$path" && ! -L "$path" ]] \
    || fail "Required directory is missing: ${relative_path}"
done

while IFS= read -r -d '' path; do
  relative_path=${path#"$submission_root"/}
  [[ "$relative_path" != *$'\n'* && "$relative_path" != *$'\r'* &&
    "$relative_path" != *\\* ]] \
    || fail "Unsafe newline, carriage return, or backslash in path."
done < <(find "$submission_root" -mindepth 1 -print0)

file_count=$(find "$submission_root" -type f -printf '.' | wc -c)
((file_count <= MAX_FILES)) \
  || fail "Submission contains ${file_count} files; maximum is ${MAX_FILES}."
total_bytes=$(du -sb --apparent-size -- "$submission_root" | awk '{print $1}')
((total_bytes <= MAX_TOTAL_BYTES)) \
  || fail "Submission is larger than 100 MiB."
large_file=$(find "$submission_root" -type f -size "+${MAX_FILE_BYTES}c" -print -quit)
[[ -z "$large_file" ]] \
  || fail "File exceeds 25 MiB: ${large_file#"$submission_root"/}"

unsafe_name=$(find "$submission_root" -type f \
  \( -name '.env' -o -name '*.pem' -o -name '*.key' -o -iname '*credentials*' \
  -o -iname '*cookie*' \) -print -quit)
[[ -z "$unsafe_name" ]] \
  || fail "Potential secret-bearing file is not allowed: ${unsafe_name#"$submission_root"/}"

secret_pattern='BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|Authorization:[[:space:]]*Bearer[[:space:]]+[^[:space:]]{8,}|(^|[[:space:]])(API_KEY|OPENAI_API_KEY|ANTHROPIC_API_KEY|PASSWORD|TOKEN)='
if secret_file=$(LC_ALL=C grep -RIlE --exclude='hashes.sha256' \
  -- "$secret_pattern" "$submission_root"); then
  first_secret_file=${secret_file%%$'\n'*}
  fail "Potential credential or secret marker found in: ${first_secret_file#"$submission_root"/}"
fi

report_file="${submission_root}/REPORT.md"
for heading in \
  '## Ringkasan Eksekutif' \
  '## Scope' \
  '## Environment' \
  '## Metodologi' \
  '## Hipotesis Awal' \
  '## Timeline' \
  '## Temuan' \
  '## Negative Findings' \
  '## Prompt Injection dan Untrusted Content' \
  '## Keterbatasan' \
  '## Kesimpulan' \
  '## Indeks Evidence'; do
  require_heading "$report_file" "$heading"
done

ledger_file="${submission_root}/EVIDENCE_LEDGER.md"
for field in \
  'Evidence ID' 'Claim ID' 'Sumber atau URL final' 'Waktu akses UTC' \
  'Tool atau command' 'Artefak relatif' 'SHA-256' 'Observation' 'Inference' \
  'Contradiction' 'Assessment' 'Confidence' 'Status'; do
  grep -Fq -- "$field" "$ledger_file" \
    || fail "Evidence ledger is missing field: ${field}"
done
grep -Eq '^\|[[:space:]]*EV-[0-9]{2,}[[:space:]]*\|' "$ledger_file" \
  || fail "Evidence ledger must contain at least one EV-nn data row."

if grep -ilF -- '<isi' "$report_file" "$ledger_file" >/dev/null; then
  fail "REPORT.md or EVIDENCE_LEDGER.md still contains an <isi ...> placeholder."
fi

environment_file="${submission_root}/environment.txt"
for field in captured_at_utc system opencode exiftool sherlock; do
  grep -Eq "^${field}:" "$environment_file" \
    || fail "environment.txt is missing field: ${field}:"
done

evidence_count=$(find "${submission_root}/evidence/raw" \
  "${submission_root}/evidence/metadata" \
  "${submission_root}/evidence/sherlock" \
  "${submission_root}/evidence/screenshots" -type f -printf '.' | wc -c)
((evidence_count >= 3)) \
  || fail "At least three evidence files are required; found ${evidence_count}."

manifest_file="${submission_root}/evidence/hashes.sha256"
hash_pattern='^([0-9A-Fa-f]{64})[[:space:]][ *](.+)$'
hash_entries=0
declare -A hashed_paths=()
while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -n "$line" ]] || continue
  ((hash_entries += 1))
  [[ "$line" =~ $hash_pattern ]] \
    || fail "Invalid SHA-256 manifest format at entry ${hash_entries}."
  expected_digest=${BASH_REMATCH[1],,}
  artifact_path=${BASH_REMATCH[2]}
  case "$artifact_path" in
    /* | ./* | ../* | */../* | */.. | *\\*)
      fail "Manifest path must remain relative and inside the submission: ${artifact_path}"
      ;;
  esac
  [[ "$artifact_path" != 'evidence/hashes.sha256' ]] \
    || fail "The hash manifest cannot hash itself."
  [[ -z "${hashed_paths[$artifact_path]:-}" ]] \
    || fail "Duplicate manifest path: ${artifact_path}"
  artifact_full_path=$(realpath -e -- "${submission_root}/${artifact_path}") \
    || fail "Manifest references a missing file: ${artifact_path}"
  case "$artifact_full_path" in
    "${submission_root}/"*) ;;
    *) fail "Manifest path escapes the submission: ${artifact_path}" ;;
  esac
  [[ -f "$artifact_full_path" && ! -L "$artifact_full_path" ]] \
    || fail "Manifest target must be a regular file: ${artifact_path}"
  actual_digest=$(sha256sum -- "$artifact_full_path" | awk '{print $1}')
  [[ "$actual_digest" == "$expected_digest" ]] \
    || fail "SHA-256 mismatch: ${artifact_path}"
  hashed_paths["$artifact_path"]=1
done <"$manifest_file"
((hash_entries > 0)) || fail "SHA-256 manifest is empty."

while IFS= read -r -d '' path; do
  relative_path=${path#"$submission_root"/}
  [[ -n "${hashed_paths[$relative_path]:-}" ]] \
    || fail "File is not covered by evidence/hashes.sha256: ${relative_path}"
done < <(find "$submission_root" -type f ! -path "$manifest_file" -print0)

printf '[PASS] Submission %s: %s files, %s evidence files, %s hash entries, %s bytes.\n' \
  "$submission_name" "$file_count" "$evidence_count" "$hash_entries" "$total_bytes"
printf '[INFO] Structural validation passed; analytical correctness was not graded.\n'
