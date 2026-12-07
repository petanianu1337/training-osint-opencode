# Agent Skills

OpenCode discovers the four reviewed project skills in `.opencode/skills`. They are delivered with
the project and are not installed into a user's global skill directory.

- `osint-training-guardrails`: mandatory scope and evidence gate.
- `osint-investigation`: evidence-led investigation and falsification method.
- `osint`: restricted OpenOSINT workflow for allowlisted lab targets.
- `write-the-intel-brief`: evidence-to-report workflow.

`SOURCES.md` records pinned upstream commits and licenses. `REVIEW.md` records the pre-install
decisions. `manifest.sha256` prevents silent bundle changes. `installers/03-skills.sh` verifies the
skill IDs, checksums, file types, and OpenCode permission allowlist.
