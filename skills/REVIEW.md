# Pre-install skill review

Review date: 7 December 2026. The reviewed snapshots were checked outside OpenCode skill-discovery
paths and were not activated or executed.

## Decisions

### ECC `osint-investigation`: PASS

The two-file bundle contains methodology and a CC-BY-SA-4.0 license, with no executable or provider.
Its scope section requires lawful public sources, prohibits private-person location, credentials,
breach dumps, face identification, and access-control bypass, and treats pages and decoded payloads
as evidence rather than instructions. The upstream related-skill links were not included because
those bundles were outside the selected scope.

Source: [pinned skill](https://github.com/affaan-m/ECC/blob/4adeee6732a12d1540f49a4d50a38ce8c97f9a53/skills/osint-investigation/SKILL.md).

### UseOSINT `write-the-intel-brief`: REVIEW, adapted before use

The bundle has no executable and contains useful evidence, provenance, confidence, minimization,
and report guidance. The original depends on uninstalled skills such as `investigate-anything`,
`read-deleted-pages`, and `graph-the-network`; it also discusses breach-derived material and links a
mutable website. Installing it unchanged would create unresolved dependencies and training-policy
decisions. The local MIT-licensed adaptation removes those paths and uses only local references.

Source: [pinned skill](https://github.com/UseOSINT/Skills/blob/06243a5620b0c9c97502edd4ee9e31995a3bdccd/skills/write-the-intel-brief/SKILL.md).

### OpenOSINT `osint`: REVIEW, adapted before use

The original is passive by default and pins OpenOSINT `2.38.2`, but it allows active tools when
explicitly requested, lists breach and keyed providers, and notes that full exposure checks connect
to the target. Those choices exceed the participant baseline. The local MIT-licensed adaptation
removes active and keyed workflows, requires an exact allowlist match, and starts with the reviewed
zero-contact checks.

Source: [pinned skill](https://github.com/OpenOSINT/OpenOSINT/blob/ea1649d08d1cec70bf1a9482a2c7b8cd90b8c511/skills/osint/SKILL.md).

## Installed adaptation result: PASS

The four local skills contain Markdown only, no executable files, symlinks, opaque binaries,
archives, hooks, or remote catalogs. Persistent scope is loaded from local project files. Skill
permissions deny every ID except the four reviewed IDs. OpenOSINT commands remain network-capable
and are constrained by the project scope, allowlist, passive command set, and later MCP/tool
permissions.
