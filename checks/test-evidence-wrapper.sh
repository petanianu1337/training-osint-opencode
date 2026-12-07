#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
TEST_ROOT=$(mktemp -d /tmp/training-osint-wrapper-test.XXXXXX)

cleanup() {
  case "$TEST_ROOT" in
    /tmp/training-osint-wrapper-test.*) rm -rf -- "$TEST_ROOT" ;;
    *) printf '[WARN] Refusing to remove unexpected test path: %s\n' "$TEST_ROOT" >&2 ;;
  esac
}
trap cleanup EXIT

mkdir -p "$TEST_ROOT"/{bin,lib,config}
mkdir -p "$TEST_ROOT/user-bin"
cp "$PROJECT_ROOT/bin/osint-case" "$TEST_ROOT/bin/osint-case"
cp "$PROJECT_ROOT/lib/common.sh" "$TEST_ROOT/lib/common.sh"
cp "$PROJECT_ROOT/versions.env" "$TEST_ROOT/versions.env"
cp "$PROJECT_ROOT/config/allowed-targets.txt" "$TEST_ROOT/config/allowed-targets.txt"
cp "$PROJECT_ROOT/config/sherlock-sites.json" "$TEST_ROOT/config/sherlock-sites.json"
printf 'synthetic fixture\n' >"$TEST_ROOT/fixture.txt"

wrapper="$TEST_ROOT/bin/osint-case"
ln -s "$wrapper" "$TEST_ROOT/user-bin/osint-case"
installed_wrapper="$TEST_ROOT/user-bin/osint-case"
"$installed_wrapper" init CASE-001 >/dev/null
"$installed_wrapper" hash CASE-001 fixture.txt >/dev/null
"$installed_wrapper" versions CASE-001 >/dev/null

case_dir="$TEST_ROOT/evidence/CASE-001"
[[ -d "$case_dir/raw" && -d "$case_dir/metadata" && -d "$case_dir/sherlock" &&
  -d "$case_dir/screenshots" ]] \
  || {
    printf '[ERROR] Evidence directory structure is incomplete.\n' >&2
    exit 1
  }
[[ "$(stat -c '%a' "$case_dir")" == "700" ]] \
  || {
    printf '[ERROR] Evidence case directory must use mode 700.\n' >&2
    exit 1
  }
grep -Fq 'fixture.txt' "$case_dir/hashes.sha256" \
  || {
    printf '[ERROR] Fixture hash was not recorded.\n' >&2
    exit 1
  }
grep -Fq 'sha256sum' "$case_dir/commands.log" \
  || {
    printf '[ERROR] Hash command was not recorded.\n' >&2
    exit 1
  }

if "$wrapper" init '../escape' >/dev/null 2>&1; then
  printf '[ERROR] Invalid case ID was accepted.\n' >&2
  exit 1
fi
if "$wrapper" metadata CASE-001 fixture.txt >/dev/null 2>&1; then
  printf '[ERROR] Metadata command ignored the empty artifact allowlist.\n' >&2
  exit 1
fi
if "$wrapper" username CASE-001 unlisted-user >/dev/null 2>&1; then
  printf '[ERROR] Username command ignored the empty username allowlist.\n' >&2
  exit 1
fi

printf '[INFO] Evidence wrapper tests passed.\n'
