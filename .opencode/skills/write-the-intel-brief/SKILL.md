---
name: Write the Intel Brief
description: Turn the training evidence ledger into a concise report that separates observation, inference, and assessment; preserves provenance; records negative findings; and minimizes personal data.
license: MIT
metadata:
  origin: https://github.com/UseOSINT/Skills/tree/06243a5620b0c9c97502edd4ee9e31995a3bdccd/skills/write-the-intel-brief
  adapted: true
---

# Write the intelligence brief

Use only evidence collected within the project scope. Do not initiate new collection while writing
the report. If a required claim lacks evidence, mark the gap instead of searching beyond scope.

## Classify every claim

- `Observation`: what the analyst directly saw, with source and timestamp.
- `Inference`: a visible reasoning step from named observations.
- `Assessment`: an analytic judgement with probability and confidence.

Rewrite any sentence whose category is ambiguous. A tool result or repeated claim cannot be
promoted to observation without its original evidence.

## Source every retained claim

Record the exact URL or artifact, UTC retrieval time, tool and version, query or safe command,
evidence ID, archive or local-copy reference, and SHA-256 when a file is retained. A screenshot is
an illustration unless the underlying page or artifact and capture method are also preserved.

## Lead with the answer

The first paragraph answers the objective question and states probability plus confidence. Keep one
judgement per sentence. Use the controlled probability terms in
`references/estimative-language.md`; confidence describes evidence quality, not likelihood.

## Include negative findings and gaps

Separate:

- `Checked and absent`: source and coverage are known.
- `Could not check`: access, time, or capability prevented the check.
- `Rejected candidate`: evidence contradicted the lead.
- `Not performed`: the action was outside scope or unnecessary.

Name the main gap, why it remains open, and what authorized evidence would close it.

## Minimize data

Exclude uninvolved people, personal identifiers, credentials, cookies, tokens, private contact
details, and any information not required by the objective. Do not retain an unredacted personal
case file. Follow the seven-day retention rule in `SCOPE.md`.

## Produce the report

Use `references/report-template.md`. Ensure that:

1. The scope and exact synthetic target are explicit.
2. Every material statement has an evidence ID.
3. Observation, inference, and assessment remain separate.
4. The strongest alternative and falsification result are visible.
5. Tool errors, empty results, limitations, and unperformed checks remain visible.
6. No claim exceeds the evidence or converts a namesake into an identity match.
