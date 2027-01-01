# Frozen parity oracle artifacts (mn2pdf#503)

These directories hold the **frozen reference outputs** of the Java
Saxon/FO P implementation for the non-CSA flavor corpora. They are
committed so the Arrolio Rust backend parity gates run in CI without a
JVM, Saxon or Apache FOP, and so parity measurements stay reproducible.

Each `corpus/<flavor>/` directory contains:

| File | Role |
|---|---|
| `document.presentation.xml` | Presentation XML input (frozen corpus snapshot) |
| `stylesheet.xsl` | Composite XSLT stylesheet (core + flavor, frozen) |
| `reference.fo` | Java/Saxon XSL-FO reference output (transform oracle) |
| `reference.pdf` | Java/FOP PDF reference output (layout/render oracle) |
| `oracle.json` | Provenance, expected page count, gate thresholds and SHA-256 digests |

## Gates

The Rust backend parity suite (`backend-rs/tests/parity.rs`) runs each
corpus through the production pipeline (`moxml`/`leptris` XSLT →
Arrolio FO layout → eikogram PDF) and requires:

* zero XSL-FO error diagnostics;
* rendered page count equal to the frozen page count;
* **transform layer**: structural XSL-FO token similarity against
  `reference.fo` ≥ 99% (element structure + normalized text; namespace
  declarations and attribute values are not part of the token stream);
* **text/layout layer**: normalized paragraph similarity against
  `reference.pdf` ≥ 68.92% (the shared Arrolio `PdfDiff` gate).

The committed snapshots cover EVS, OIML and IALA. ELF and WMO corpus
snapshots were not available in the 2027-01-02 corpus freeze; adding
their directories (same five-file layout) enables their gates without
code changes.

## Regenerating (reference maintenance only)

`make oracle` runs the Java reference jar over the committed inputs and
rewrites `reference.pdf`/`reference.fo` + `oracle.json` SHA-256 digests
(see `scripts/regen-oracle.sh`). It is also available as the manual
`oracle-reference` GitHub workflow. Neither the production backend, the
test workflow nor the release workflow invokes Java.
