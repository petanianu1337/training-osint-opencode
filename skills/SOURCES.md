# Skill sources

The project installs reviewed local adaptations rather than loading mutable remote catalogs.

| Local skill | Upstream | Pinned commit | License | Adaptation |
|---|---|---|---|---|
| `osint-training-guardrails` | Local project | N/A | MIT | Original project guidance |
| `osint-investigation` | [affaan-m/ECC](https://github.com/affaan-m/ECC) | `4adeee6732a12d1540f49a4d50a38ce8c97f9a53` | CC-BY-SA-4.0 | Reduced to the synthetic, passive training workflow; unrelated skill pivots removed |
| `write-the-intel-brief` | [UseOSINT/Skills](https://github.com/UseOSINT/Skills) | `06243a5620b0c9c97502edd4ee9e31995a3bdccd` | MIT | Removed unavailable skill dependencies, breach material, private-person workflows, and mutable website references |
| `osint` | [OpenOSINT/OpenOSINT](https://github.com/OpenOSINT/OpenOSINT) | `ea1649d08d1cec70bf1a9482a2c7b8cd90b8c511` | MIT | Restricted to pinned, keyless, allowlisted commands; active and keyed workflows removed |

Source review date: 7 December 2026. Repository content may change after the pinned commits and does
not alter the copies installed here.
