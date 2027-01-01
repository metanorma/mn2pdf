//! Frozen-oracle parity gates for the Arrolio Rust backend.
//!
//! Each non-CSA flavor corpus under `oracle/corpus/<flavor>/` freezes:
//! - `document.presentation.xml` — presentation XML input,
//! - `stylesheet.xsl` — composite XSLT stylesheet,
//! - `reference.fo` — Java/Saxon XSL-FO reference output,
//! - `reference.pdf` — Java FOP reference PDF,
//! - `oracle.json` — provenance, page count and gate thresholds.
//!
//! The gates compare:
//! - transform layer: structural XSL-FO token similarity vs `reference.fo`,
//! - layout/text layer: normalized paragraph similarity vs `reference.pdf`
//!   (Arrolio `PdfDiff`, the same gate as the arrolio-rs flavor suite),
//! - page count equality,
//! - zero FO error diagnostics.

use std::fs;
use std::path::{Path, PathBuf};

use arrolio::diagnostics::Severity;
use arrolio::harness::pdf_diff::PdfDiff;
use arrolio::harness::text_extractor::pdftotext_available;
use mn2pdf_rs::{
    fo_structure_tokens, render, token_similarity, RenderRequest, DEFAULT_MIN_FO_SIMILARITY,
    DEFAULT_MIN_SIMILARITY, DEFAULT_PAGE_MASTER,
};

struct Flavor {
    name: &'static str,
    pages: usize,
}

const FLAVORS: &[Flavor] = &[
    Flavor {
        name: "evs",
        pages: 17,
    },
    Flavor {
        name: "oiml",
        pages: 30,
    },
    Flavor {
        name: "iala",
        pages: 15,
    },
];

fn oracle_dir() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("..")
        .join("oracle")
        .join("corpus")
}

fn font_dirs() -> Vec<PathBuf> {
    std::env::var_os("MN2PDF_PARITY_FONT_DIRS")
        .map(|raw| {
            raw.to_string_lossy()
                .split(':')
                .filter(|entry| !entry.is_empty())
                .map(PathBuf::from)
                .collect()
        })
        .unwrap_or_default()
}

fn run_flavor(flavor: &Flavor) {
    if !pdftotext_available() {
        eprintln!(
            "{} parity: skipping - pdftotext is not available on PATH",
            flavor.name
        );
        return;
    }
    let dir = oracle_dir().join(flavor.name);
    let xml = fs::read_to_string(dir.join("document.presentation.xml"))
        .unwrap_or_else(|e| panic!("read {} XML: {e}", flavor.name));
    let xsl = fs::read_to_string(dir.join("stylesheet.xsl"))
        .unwrap_or_else(|e| panic!("read {} stylesheet: {e}", flavor.name));
    let reference_fo = fs::read_to_string(dir.join("reference.fo"))
        .unwrap_or_else(|e| panic!("read {} reference FO: {e}", flavor.name));
    let reference_pdf = dir.join("reference.pdf");
    assert!(
        reference_pdf.is_file(),
        "missing reference PDF for {}",
        flavor.name
    );

    let request = RenderRequest {
        xml,
        stylesheet: xsl,
        params: Default::default(),
        font_dirs: font_dirs(),
        font_paths: Default::default(),
        base_dir: Some(dir.clone()),
        page_master: DEFAULT_PAGE_MASTER.to_string(),
        profile: arrolio::FoOutputProfile::Pdf,
    };
    let output = render(&request).unwrap_or_else(|e| panic!("{} render: {e}", flavor.name));
    let errors = output
        .report
        .diagnostics
        .iter()
        .filter(|diagnostic| diagnostic.severity == Severity::Error)
        .count();
    assert_eq!(errors, 0, "{} FO render reported errors", flavor.name);
    assert_eq!(
        output.report.pps.len(),
        flavor.pages,
        "{} rendered page count",
        flavor.name
    );

    // Transform layer: structural FO tokens vs the frozen Java reference.
    let ours_tokens = fo_structure_tokens(&output.fo)
        .unwrap_or_else(|e| panic!("{} FO tokens: {e}", flavor.name));
    let reference_tokens = fo_structure_tokens(&reference_fo)
        .unwrap_or_else(|e| panic!("{} reference FO tokens: {e}", flavor.name));
    let fo_similarity = token_similarity(&ours_tokens, &reference_tokens);
    println!(
        "{} parity: FO structure {:.2}% ({} vs {} tokens, gate {:.2}%)",
        flavor.name,
        fo_similarity * 100.0,
        ours_tokens.len(),
        reference_tokens.len(),
        DEFAULT_MIN_FO_SIMILARITY * 100.0
    );
    assert!(
        fo_similarity >= DEFAULT_MIN_FO_SIMILARITY,
        "{} FO transform parity {:.2}% is below the {:.2}% gate",
        flavor.name,
        fo_similarity * 100.0,
        DEFAULT_MIN_FO_SIMILARITY * 100.0
    );

    // Layout/render layer: normalized paragraph similarity vs the frozen PDF.
    let out_dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("parity");
    fs::create_dir_all(&out_dir).expect("create parity output dir");
    let ours_pdf = out_dir.join(format!("{}.pdf", flavor.name));
    fs::write(&ours_pdf, &output.report.bytes).expect("write rendered PDF");
    let diff = PdfDiff::new(
        ours_pdf.to_string_lossy().into_owned(),
        reference_pdf.to_string_lossy().into_owned(),
    )
    .call();
    println!(
        "{} parity: PDF {:.2}% similarity ({} vs {} pages, gate {:.2}%)",
        flavor.name,
        diff.overall_similarity * 100.0,
        diff.ours_pages,
        diff.theirs_pages,
        DEFAULT_MIN_SIMILARITY * 100.0
    );
    assert_eq!(
        diff.ours_pages, diff.theirs_pages,
        "{} text-extracted page count matches the reference",
        flavor.name
    );
    assert!(
        diff.overall_similarity >= DEFAULT_MIN_SIMILARITY,
        "{} PDF parity {:.2}% is below the {:.2}% gate",
        flavor.name,
        diff.overall_similarity * 100.0,
        DEFAULT_MIN_SIMILARITY * 100.0
    );
}

#[test]
fn evs_flavor_parity_gate() {
    run_flavor(&FLAVORS[0]);
}

#[test]
fn oiml_flavor_parity_gate() {
    run_flavor(&FLAVORS[1]);
}

#[test]
fn iala_flavor_parity_gate() {
    run_flavor(&FLAVORS[2]);
}
