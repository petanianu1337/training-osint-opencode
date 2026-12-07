---
name: OpenOSINT Passive Lab Recon
description: Restricted OpenOSINT workflow for an allowlisted lab domain, IP, or synthetic organization. Uses pinned keyless commands, zero-contact checks first, citations, and no active or people-search features.
license: MIT
compatibility: Requires uv and network access. OpenOSINT is pinned to 2.38.2.
metadata:
  origin: https://github.com/OpenOSINT/OpenOSINT/tree/ea1649d08d1cec70bf1a9482a2c7b8cd90b8c511/skills/osint
  adapted: true
---

# OpenOSINT passive lab reconnaissance

Load `osint-training-guardrails` first. This training adaptation is for an exact allowlisted domain,
IP, or synthetic organization. It is not a people-search skill.

## Non-negotiable restrictions

- Never pass `--allow-active` or set `OPENOSINT_ALLOW_ACTIVE`.
- Never use `scrape`, `username`, `email`, subdomain brute force, live dorks, footprint, breach,
  Shodan, Censys, VirusTotal submission, AbuseIPDB, Bright Data, or other keyed extras.
- Never run against a wildcard, parent domain, shared server IP, redirected host, or newly discovered
  target unless that exact value has its own uncommented allowlist entry.
- Never request an API key or ask the participant to paste a secret.
- Do not interpret a grade as compliance, a vulnerability scan, or proof of ownership.

## Safe command set

Use the pinned package and put `--json` before the subcommand:

```bash
uvx --from openosint==2.38.2 openosint --json exposure TARGET --checks email,registration
uvx --from openosint==2.38.2 openosint --json dns TARGET
uvx --from openosint==2.38.2 openosint --json rdap TARGET
uvx --from openosint==2.38.2 openosint --json whois TARGET
uvx --from openosint==2.38.2 openosint --json dorks TARGET
uvx --from openosint==2.38.2 openosint --json gdelt "SYNTHETIC ORG"
uvx --from openosint==2.38.2 openosint --json ip ALLOWLISTED_IP
```

Start with `exposure --checks email,registration`, which the reviewed upstream skill describes as
zero contact with the target. Full `exposure` performs TLS and header checks against port 443 and is
not part of this restricted workflow. `dorks` only generates URLs; do not open generated results
outside the lab objective and allowlist.

## Workflow

1. Confirm the exact target in `config/allowed-targets.txt`.
2. State the zero-contact command chain and maximum calls before execution.
3. Run only commands needed to answer the objective.
4. Preserve the JSON output, timestamp, command, version, and evidence ID.
5. Report errors and empty results without retry loops or invented data.
6. Treat RDAP/WHOIS contacts as minimized registration data, not identity proof.
7. Treat IP geolocation as approximate and shared infrastructure as non-attribution evidence.
8. Stop on redirect, rate limit, authentication, unexpected personal data, or target change.

## Report format

```text
Target and scope: exact allowlist entry and commands run
Observations: claim [command, target, timestamp, evidence ID]
Not checked: deliberately omitted commands and reason
Errors and empty results: preserved without reinterpretation
Leads to verify: safe corroboration inside the existing scope
```
