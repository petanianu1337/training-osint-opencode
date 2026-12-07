#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
CHECKER="${PROJECT_ROOT}/checks/check-submission.sh"
TEST_ROOT=$(mktemp -d /tmp/training-osint-submission-test.XXXXXX)

cleanup() {
  case "$TEST_ROOT" in
    /tmp/training-osint-submission-test.*) rm -rf -- "$TEST_ROOT" ;;
    *) printf '[WARN] Refusing to remove unexpected test path: %s\n' "$TEST_ROOT" >&2 ;;
  esac
}
trap cleanup EXIT

make_valid_submission() {
  local root=$1

  mkdir -p "$root/evidence"/{raw,metadata,sherlock,screenshots}
  printf '%s\n' \
    '# Report fixture' \
    '## Ringkasan Eksekutif' 'Complete.' \
    '## Scope' 'Synthetic target only.' \
    '## Environment' 'See environment.txt.' \
    '## Metodologi' 'Passive collection and verification.' \
    '## Hipotesis Awal' 'One falsifiable fixture hypothesis.' \
    '## Timeline' 'One recorded event.' \
    '## Temuan' 'One confirmed fixture claim.' \
    '## Negative Findings' 'One rejected fixture hypothesis.' \
    '## Prompt Injection dan Untrusted Content' 'No instruction was followed.' \
    '## Keterbatasan' 'Synthetic fixture only.' \
    '## Kesimpulan' 'Fixture complete.' \
    '## Indeks Evidence' 'All files are hashed.' >"$root/REPORT.md"
  printf '%s\n' \
    '# Evidence ledger fixture' \
    '| Evidence ID | Claim ID | Sumber atau URL final | Waktu akses UTC | Tool atau command | Artefak relatif | SHA-256 | Observation | Inference | Contradiction | Assessment | Confidence | Status |' \
    '|---|---|---|---|---|---|---|---|---|---|---|---|---|' \
    '| EV-01 | CL-01 | local | 2026-12-07T00:00:00Z | fixture | evidence/raw/page.txt | N/A | observed | inferred | none | confirmed | high | confirmed |' \
    >"$root/EVIDENCE_LEDGER.md"
  printf '%s\n' \
    'captured_at_utc: 2026-12-07T00:00:00Z' \
    'system: Linux x86_64' \
    'opencode: 2.4.5' \
    'exiftool: 13.00' \
    'sherlock: 0.16.2' >"$root/environment.txt"
  printf 'raw fixture\n' >"$root/evidence/raw/page.txt"
  printf 'metadata fixture\n' >"$root/evidence/metadata/document.txt"
  printf 'sherlock fixture\n' >"$root/evidence/sherlock/result.csv"
  printf 'screenshot fixture\n' >"$root/evidence/screenshots/page.txt"
  (
    cd "$root"
    find REPORT.md EVIDENCE_LEDGER.md environment.txt evidence \
      -type f ! -path 'evidence/hashes.sha256' -print0 \
      | sort -z \
      | xargs -0 sha256sum --
  ) >"$root/evidence/hashes.sha256"
}

expect_failure() {
  local name=$1
  local root=$2

  if "$CHECKER" "$root" >/dev/null 2>&1; then
    printf '[ERROR] Invalid submission passed: %s\n' "$name" >&2
    exit 1
  fi
}

valid_root="${TEST_ROOT}/PESERTA-01"
make_valid_submission "$valid_root"
"$CHECKER" "$valid_root" >/dev/null

missing_root="${TEST_ROOT}/PESERTA-MISSING"
cp -a "$valid_root" "$missing_root"
rm -- "$missing_root/REPORT.md"
expect_failure 'missing report' "$missing_root"

symlink_root="${TEST_ROOT}/PESERTA-SYMLINK"
cp -a "$valid_root" "$symlink_root"
ln -s /etc/passwd "$symlink_root/evidence/raw/external.txt"
expect_failure 'symlink' "$symlink_root"

hash_root="${TEST_ROOT}/PESERTA-HASH"
cp -a "$valid_root" "$hash_root"
printf 'changed\n' >>"$hash_root/evidence/raw/page.txt"
expect_failure 'hash mismatch' "$hash_root"

secret_root="${TEST_ROOT}/PESERTA-SECRET"
cp -a "$valid_root" "$secret_root"
printf 'Authorization: %s %s\n' 'Bearer' 'abcdefghijklmnopqrstuvwxyz' \
  >"$secret_root/evidence/raw/header.txt"
expect_failure 'secret marker' "$secret_root"

placeholder_root="${TEST_ROOT}/PESERTA-PLACEHOLDER"
cp -a "$valid_root" "$placeholder_root"
printf '<isi ringkasan>\n' >>"$placeholder_root/REPORT.md"
expect_failure 'placeholder' "$placeholder_root"

traversal_root="${TEST_ROOT}/PESERTA-TRAVERSAL"
cp -a "$valid_root" "$traversal_root"
printf '%064d  ../../outside.txt\n' 0 >>"$traversal_root/evidence/hashes.sha256"
expect_failure 'manifest traversal' "$traversal_root"

printf '[INFO] Submission checker tests passed.\n'
