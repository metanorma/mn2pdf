# Arrolio Rust backend (mn2pdf#503)

## Production path

Production PDF generation no longer invokes a JVM, Saxon or Apache FOP.
`make all` builds the `mn2pdf-rs` binary from `backend-rs/`:

```sh
mn2pdf-rs --xml-file <XML> --xsl-file <XSL> --pdf-file <PDF> \
          [--param name=value]... [--font-path <dir>]...
```

Pipeline:

1. **XSLT** — `arrolio::xslt::transform` (moxml/leptris engine, including the
   Metanorma Java-helper extension shim and the Xalan/EXSLT compatibility
   normalizations). No Saxon, no JVM.
2. **XSL-FO layout and PDF** — Arrolio FO front end → PSM/PPS layout →
   eikogram PDF renderer (fonts, images, prepress/conformance profiles).

Compatible CLI flags: `--xml-file/-x`, `--xsl-file/-s`, `--pdf-file/-o`,
`--param/-p name=value` (repeatable), `--font-path/-f` (repeatable),
`--font-manifest/-m` (accepted; fonts are discovered from Fontist in
`~/.fontist/fonts`), `--debug` (writes `<pdf>.fo.xml`), `--skip-pdf-generation`
(with `--debug`), `--version/-v`, `--help/-h`, plus the backend additions
`--profile`, `--page-master` (default `document:right`) and `--base-dir`.

Java-only CSA features are explicitly rejected with exit code 2 rather
than simulated: `--xsl-file-override` style merge, PDF encryption flags,
PDF portfolio, certification/keystore, `--split-by-language` and
`--syntax-highlight`.

## Frozen oracle and parity gates

`oracle/corpus/{evs,oiml,iala}/` contains the frozen Java/Saxon/FOP
reference artifacts (presentation XML, composite XSLT, reference FO,
reference PDF, metadata). `backend-rs/tests/parity.rs` runs the production
pipeline and enforces the transform-layer structural FO gate (≥ 99%) and the
text/layout paragraph-similarity gate (≥ 68.92%) against those frozen
artifacts — no Java is required in the test or release CI paths.

Regenerating the oracle (`make oracle`, or the manual `oracle-reference`
workflow) is reference maintenance only; it builds the preserved Java
sources (`make java-reference`).

## Migration

1. Release workflow publishes `mn2pdf-rs-<version>-{Linux-x86_64,macOS-x86_64,macOS-arm64,Windows-x86_64}.tar.gz`
   assets and dispatches `metanorma/mn2pdf-ruby` with `backend: arrolio-rust`.
2. `mn2pdf-ruby` (and downstream Metanorma flavors) switch to the Rust
   binary for non-CSA flavors. The Java jar is no longer built or attached to
   production releases.
3. The Java source (`src/main/java`), resources/XSL (`src/main/resources`),
   Maven build (`pom.xml`, `make java-reference`) and the original test
   resources remain in the repository unchanged as the reference oracle.

## Rollback

* Run an older release that still ships the Java jar, or build the preserved
  Java reference locally with `make java-reference` (requires JDK 8 + Maven)
  and invoke `java -jar target/mn2pdf-2.85.jar ...` as before.
* The XSL and Java sources are untouched, so rollback needs no code change
  beyond selecting the Java artifact.
* To regenerate parity artifacts from the Java reference, run `make oracle`
  (or dispatch `.github/workflows/oracle-reference.yml`).

## CI / packaging

* `.github/workflows/test.yml` runs the Rust backend unit/CLI tests and the
  frozen-oracle parity gates on Ubuntu (installing only PDF text tools and
  Fontist fonts — no JDK/Maven), plus a release build matrix for Linux,
  macOS and Windows.
* `.github/workflows/release.yml` builds and uploads the Rust binaries for
  the four release targets; it installs no JDK and runs no Maven.
* `.github/workflows/oracle-reference.yml` is a manual,
  `workflow_dispatch`-only Java reference job.
