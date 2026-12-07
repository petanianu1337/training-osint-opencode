---
name: OSINT Investigation
description: Evidence-led methodology for a scoped synthetic OSINT case: extract clues, maintain competing hypotheses, run the cheapest safe falsifier, and report uncertainty.
license: CC-BY-SA-4.0
metadata:
  origin: https://github.com/affaan-m/ECC/tree/4adeee6732a12d1540f49a4d50a38ce8c97f9a53/skills/osint-investigation
  adapted: true
---

# OSINT investigation

This training adaptation is derived from ECC's `osint-investigation` skill. It applies only after
`osint-training-guardrails` has passed the target and action.

## 1. Define the question

Record the exact question, relevant date, known identifiers, supplied artifacts, desired precision,
permitted tools, request budget, and stop condition. State what observation would answer the
question and what would refute the leading explanation.

Preserve these distinctions:

- Shared hosting is not ownership.
- A matching username or avatar is not a matching person.
- Upload, publication, archive, and capture times are different claims.
- A current record does not establish historical state.
- A tool result is not automatically an independently verified source.

## 2. Inventory originals before searching

List supplied files, pages, metadata, embedded assets, alternate frames, and explicit hints. Keep
original bytes unchanged. Work on copies and record every transformation. Hash retained artifacts.
Do not abandon an unread original because a search result looks convincing.

## 3. Maintain two ledgers

Use an evidence queue:

```text
ID | source/artifact | date | observation | status | check/output | claim affected
```

Use a hypothesis ledger:

```text
ID | exact claim | support | strongest contradiction | untested dependency | falsifier | status
```

Evidence status is `unprocessed`, `processed`, `blocked`, or `irrelevant`. Hypothesis status is
`open`, `leading`, `contradicted`, or `verified`. A blocked check is not a disproved hypothesis.

## 4. Choose the cheapest decisive test

Before expanding the leading theory, name the fastest safe test that could distinguish it from a
credible alternative. Record expected outcomes before running the check. Prefer primary records,
original artifacts, independent source mechanisms, exact-object comparison, dated records, and
geometry over repeated keyword searches.

An inconclusive result neither confirms nor rejects a hypothesis. Preserve contradictions instead
of explaining them away. When repeated actions do not change evidence, candidates, confidence, or
contradictions, change the original, representation, source environment, or method.

## 5. Verify identity, lineage, and time

For every material claim retain the publisher, source class, relevant date, access time, exact
supporting observation, lineage, contradiction, and what the source does not establish. Multiple
articles copied from one release count as one lineage. Services wrapping the same database are not
independent corroboration.

Test namesakes and near-matches deliberately. For images, compare multiple independent clue
families and an incompatible candidate or viewpoint. Metadata and OCR values are leads until they
survive contextual verification. Generative restoration cannot supply missing factual detail.

## 6. Converge or stop

A definitive answer requires:

- The exact entity, relationship, date, and requested precision are supported.
- Material originals are processed or their effect is bounded.
- The strongest credible alternative was tested.
- At least one deliberate falsification attempt is recorded.
- Contradictions are resolved or explicitly limit the conclusion.

Stop when the time budget ends, a decisive source is unavailable, checks cannot distinguish the
candidates, or further collection would exceed scope. Return the best provisional answer, strongest
contradiction, open gap, and next safe discriminator.

## Output

```text
Answer: exact provisional or definitive claim; confidence and reason
Scope: question, date, precision, allowed actions, limitations
Evidence: observations with evidence IDs and citations
Inference: reasoning steps and competing explanation
Falsification: test, expected outcomes, actual observation
Negative findings: absent, blocked, rejected, and unperformed checks
Unresolved: contradictions and gaps
Next: one safe discriminator or reason to stop
```

This adaptation excludes private-person location, face identification, credential or breach-data
collection, active reconnaissance, outreach, recurring monitoring, and unrelated skill pivots.
