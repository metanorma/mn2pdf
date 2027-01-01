//! Metanorma XML to PDF conversion on the Arrolio Rust stack.
//!
//! The pipeline is the Java-free production path:
//! 1. XSLT (flavor stylesheet) via `moxml`/`leptris` (`arrolio::xslt::transform`),
//! 2. XSL-FO 1.1 layout and PDF rendering via Arrolio (`arrolio::fo_pdf::render_pdf`).
//!
//! No JVM, Saxon or Apache FOP is invoked. The Java implementation and the XSL
//! sources remain in the repository as the reference oracle for parity tests.

use std::collections::BTreeMap;
use std::fmt;
use std::path::PathBuf;

use arrolio::diagnostics::Diagnostic;
use arrolio::fo_pdf::{render_pdf, FoRenderOptions, FoRenderReport};
use arrolio::xslt::transform;
use arrolio::FoOutputProfile;

/// CLI-compatible application version (matches the Java mn2pdf version line).
pub const MN2PDF_VERSION: &str = "2.85";

/// Page master used for the Metanorma ISO/IHO-derived flavor layouts.
pub const DEFAULT_PAGE_MASTER: &str = "document:right";

/// Paragraph-similarity gate shared with the Arrolio flavor parity suite.
pub const DEFAULT_MIN_SIMILARITY: f64 = 0.6892;

/// Structural XSL-FO token-sequence similarity gate.
pub const DEFAULT_MIN_FO_SIMILARITY: f64 = 0.99;

/// Failure classes of the Rust backend.
#[derive(Debug)]
pub enum Mn2pdfError {
    /// A file could not be read or written.
    Io {
        path: PathBuf,
        source: std::io::Error,
    },
    /// The XSLT transform failed.
    Xslt(String),
    /// The XSL-FO compile/layout/render failed.
    Fo(String),
    /// CLI usage error (exit code 2).
    Usage(String),
    /// A Java-only feature was requested on the production backend.
    Unsupported(String),
}

impl fmt::Display for Mn2pdfError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Mn2pdfError::Io { path, source } => {
                write!(f, "cannot access {}: {source}", path.display())
            }
            Mn2pdfError::Xslt(message) => write!(f, "XSLT transform failed: {message}"),
            Mn2pdfError::Fo(message) => write!(f, "FO to PDF failed: {message}"),
            Mn2pdfError::Usage(message) => write!(f, "usage error: {message}"),
            Mn2pdfError::Unsupported(message) => write!(f, "{message}"),
        }
    }
}

impl std::error::Error for Mn2pdfError {}

/// Result alias for the backend.
pub type Result<T> = std::result::Result<T, Mn2pdfError>;

/// One render request: source XML, composite XSLT stylesheet, top-level XSLT
/// parameters, font configuration and output profile.
#[derive(Debug, Clone)]
pub struct RenderRequest {
    /// Presentation XML input.
    pub xml: String,
    /// Composite XSLT stylesheet (core + flavor).
    pub stylesheet: String,
    /// Top-level `xsl:param` overrides (plain string values).
    pub params: BTreeMap<String, String>,
    /// Extra font directories scanned before the engine defaults.
    pub font_dirs: Vec<PathBuf>,
    /// Explicit font family → file path overrides.
    pub font_paths: BTreeMap<String, String>,
    /// Base directory for relative image references (defaults to the XML
    /// input directory in the CLI).
    pub base_dir: Option<PathBuf>,
    /// Page master name (defaults to [`DEFAULT_PAGE_MASTER`]).
    pub page_master: String,
    /// Output profile (default [`FoOutputProfile::Pdf`]).
    pub profile: FoOutputProfile,
}

impl Default for RenderRequest {
    fn default() -> Self {
        RenderRequest {
            xml: String::new(),
            stylesheet: String::new(),
            params: BTreeMap::new(),
            font_dirs: Vec::new(),
            font_paths: BTreeMap::new(),
            base_dir: None,
            page_master: DEFAULT_PAGE_MASTER.to_string(),
            profile: FoOutputProfile::Pdf,
        }
    }
}

/// Successful render output: the XSL-FO intermediate and the PDF report.
#[derive(Debug)]
pub struct RenderOutput {
    /// Generated XSL-FO document.
    pub fo: String,
    /// Transform diagnostics emitted while preparing/applying the stylesheet.
    pub transform_diagnostics: Vec<Diagnostic>,
    /// FO compile/layout/render report (bytes, diagnostics, PSM/PPS).
    pub report: FoRenderReport,
}

/// Runs XSLT → XSL-FO → PDF on the Arrolio Rust stack.
pub fn render(request: &RenderRequest) -> Result<RenderOutput> {
    let mut params = request.params.clone();
    // Java mn2pdf always sets final_transform (XSLTconverter.transform); the
    // flavor stylesheets ignore it when undeclared, and honor it if declared.
    params
        .entry("final_transform".to_string())
        .or_insert_with(|| "true".to_string());

    let transformed = transform(&request.xml, &request.stylesheet, &params)
        .map_err(|error| Mn2pdfError::Xslt(error.to_string()))?;

    let options = FoRenderOptions {
        base_dir: request.base_dir.clone(),
        font_dirs: request.font_dirs.clone(),
        font_paths: request.font_paths.clone(),
        page_master: if request.page_master.is_empty() {
            None
        } else {
            Some(request.page_master.clone())
        },
        profile: request.profile,
        ..FoRenderOptions::default()
    };

    let report = render_pdf(&transformed.output, &options)
        .map_err(|error| Mn2pdfError::Fo(error.to_string()))?;
    Ok(RenderOutput {
        fo: transformed.output,
        transform_diagnostics: transformed.diagnostics,
        report,
    })
}

/// Structural XSL-FO token sequence: start element (qualified name), normalized
/// non-empty text, end element — namespace declarations and attribute values
/// ignored. Used by the frozen-oracle FO parity gate.
pub fn fo_structure_tokens(fo: &str) -> Result<Vec<String>> {
    let document = moxml::document::Document::parse(fo.as_bytes())
        .map_err(|error| Mn2pdfError::Fo(format!("FO is not well-formed XML: {error}")))?;
    let mut tokens = Vec::new();
    let root = document.root();
    walk_fo_tokens(&document, root, &mut tokens)
        .map_err(|error| Mn2pdfError::Fo(format!("FO token walk failed: {error}")))?;
    Ok(tokens)
}

fn walk_fo_tokens(
    document: &moxml::document::Document,
    id: moxml::document::NodeId,
    tokens: &mut Vec<String>,
) -> std::result::Result<(), moxml::document::Error> {
    let name = document.name(id)?.qualified();
    tokens.push(format!("S:{name}"));
    for child in document.children(id)? {
        match child {
            moxml::document::Child::Element(child_id) => {
                walk_fo_tokens(document, child_id, tokens)?;
            }
            moxml::document::Child::Text(text) | moxml::document::Child::CData(text) => {
                let normalized = text.split_whitespace().collect::<Vec<_>>().join(" ");
                if !normalized.is_empty() {
                    tokens.push(format!("T:{normalized}"));
                }
            }
            moxml::document::Child::Comment(_)
            | moxml::document::Child::ProcessingInstruction { .. }
            | moxml::document::Child::EntityReference(_) => {}
        }
    }
    tokens.push(format!("E:{name}"));
    Ok(())
}

/// Similarity of two token sequences (longest common subsequence ratio over
/// token multiset/positions; `1.0` for identical sequences). Mirrors the
/// paragraph similarity shape of `arrolio::harness::pdf_diff::PdfDiff`.
pub fn token_similarity(a: &[String], b: &[String]) -> f64 {
    if a.is_empty() && b.is_empty() {
        return 1.0;
    }
    if a.is_empty() || b.is_empty() {
        return 0.0;
    }
    // Same greedy ordered matching the paragraph diff uses: match identical
    // tokens in order; unmatched tokens count against the longer sequence.
    let mut i = 0usize;
    let mut j = 0usize;
    let mut matched = 0usize;
    while i < a.len() && j < b.len() {
        if a[i] == b[j] {
            matched += 1;
            i += 1;
            j += 1;
        } else if let Some(offset) = b[j + 1..].iter().position(|t| *t == a[i]) {
            j += offset + 1;
        } else if let Some(offset) = a[i + 1..].iter().position(|t| *t == b[j]) {
            i += offset + 1;
        } else {
            i += 1;
            j += 1;
        }
    }
    let total = a.len().max(b.len());
    matched as f64 / total as f64
}
