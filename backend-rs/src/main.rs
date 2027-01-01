//! `mn2pdf-rs` — Metanorma XML to PDF converter on the Arrolio Rust stack.
//!
//! CLI-compatible with the Java mn2pdf entry point for the non-CSA flavor
//! pipeline:
//! `mn2pdf-rs --xml-file <XML> --xsl-file <XSL> --pdf-file <PDF> [--param k=v]...`
//!
//! XSLT runs through moxml/leptris, XSL-FO layout and PDF rendering through
//! Arrolio; no JVM, Saxon or Apache FOP is invoked.

use std::collections::BTreeMap;
use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

use arrolio::diagnostics::Severity;
use arrolio::FoOutputProfile;
use mn2pdf_rs::{render, Mn2pdfError, RenderRequest, DEFAULT_PAGE_MASTER, MN2PDF_VERSION};

const HELP: &str = "\
mn2pdf-rs — Metanorma XML to PDF (Arrolio Rust backend)

Usage:
  mn2pdf-rs --xml-file <XML> --xsl-file <XSL> --pdf-file <PDF>
            [--param name=value]... [--font-path <dir>]...
            [--profile <name>] [--page-master <name>] [--base-dir <dir>]
            [--debug] [--skip-pdf-generation] [--version] [--help]

Options:
  -x, --xml-file <file>       Presentation XML input (required)
  -s, --xsl-file <file>       Composite XSLT stylesheet (required)
  -o, --pdf-file <file>       Output PDF file (required)
  -p, --param <name=value>    Top-level XSLT parameter (repeatable)
  -f, --font-path <dir>       Extra font directory (repeatable)
  -m, --font-manifest <file>  Accepted for CLI compatibility; fonts are
                              discovered from Fontist (~/.fontist/fonts)
  -d, --debug                 Write the intermediate FO to <pdf>.fo.xml
      --skip-pdf-generation   With --debug: write the FO only, no PDF
      --profile <name>        pdf (default), pdfa4, pdfa4f, pdfa4e, pdfua2,
                              wtpdf1r, wtpdf1a, pdfa2b, pdfx4, pdfx1a2003
      --page-master <name>    Page master (default document:right)
      --base-dir <dir>        Base directory for relative image paths
  -v, --version               Print the application version
  -h, --help                  Show this help

The Java encryptions/portfolio/certification flags are not served by the
Arrolio backend and are rejected when requested.
";

const VERSION_TAKING: &[&str] = &[
    "--xml-file",
    "--xsl-file",
    "--xsl-file-override",
    "--pdf-file",
    "--param",
    "--font-path",
    "--font-manifest",
    "--profile",
    "--page-master",
    "--base-dir",
    "--pdf-portfolio",
    "--keystore",
    "--keystore-password",
    "--encryption-parameters",
    "--encryption-length",
    "--owner-password",
    "--user-password",
    "--allow-print",
    "--allow-print-hq",
    "--allow-copy-content",
    "--allow-edit-content",
    "--allow-edit-annotations",
    "--allow-fill-in-forms",
    "--allow-access-content",
    "--allow-assemble-document",
    "--encrypt-metadata",
];

const FLAG_OPTIONS: &[&str] = &[
    "--debug",
    "--skip-pdf-generation",
    "--split-by-language",
    "--syntax-highlight",
    "--version",
    "--help",
];

fn canonical_option(arg: &str) -> &str {
    match arg {
        "-x" => "--xml-file",
        "-s" => "--xsl-file",
        "-so" => "--xsl-file-override",
        "-pp" => "--pdf-portfolio",
        "-ks" => "--keystore",
        "-ks_pass" => "--keystore-password",
        "-o" => "--pdf-file",
        "-p" => "--param",
        "-f" => "--font-path",
        "-m" => "--font-manifest",
        "-ep" => "--encryption-parameters",
        "-el" => "--encryption-length",
        "-op" => "--owner-password",
        "-up" => "--user-password",
        "-ap" => "--allow-print",
        "-aph" => "--allow-print-hq",
        "-ac" => "--allow-copy-content",
        "-aec" => "--allow-edit-content",
        "-aea" => "--allow-edit-annotations",
        "-af" => "--allow-fill-in-forms",
        "-aac" => "--allow-access-content",
        "-aad" => "--allow-assemble-document",
        "-em" => "--encrypt-metadata",
        "-d" => "--debug",
        "-skippdf" => "--skip-pdf-generation",
        "-split" => "--split-by-language",
        "-hl" => "--syntax-highlight",
        "-v" => "--version",
        "-h" => "--help",
        other => other,
    }
}

struct Parsed {
    values: BTreeMap<String, Vec<String>>,
    flags: Vec<String>,
}

impl Parsed {
    fn last(&self, name: &str) -> Option<&str> {
        self.values
            .get(name)
            .and_then(|values| values.last())
            .map(String::as_str)
    }

    fn all(&self, name: &str) -> &[String] {
        self.values.get(name).map(Vec::as_slice).unwrap_or(&[])
    }

    fn has(&self, name: &str) -> bool {
        self.flags.iter().any(|flag| flag == name)
    }
}

fn parse_args(args: &[String]) -> std::result::Result<Parsed, Mn2pdfError> {
    let mut parsed = Parsed {
        values: BTreeMap::new(),
        flags: Vec::new(),
    };
    let mut index = 0usize;
    while index < args.len() {
        let arg = &args[index];
        let (raw_name, inline_value) = match arg.split_once('=') {
            Some((name, value)) if name.starts_with('-') => (name, Some(value.to_string())),
            _ => (arg.as_str(), None),
        };
        let name = canonical_option(raw_name);
        if FLAG_OPTIONS.contains(&name) {
            if inline_value.is_some() {
                return Err(Mn2pdfError::Usage(format!(
                    "option {name} does not take a value"
                )));
            }
            parsed.flags.push(name.to_string());
            index += 1;
            continue;
        }
        if VERSION_TAKING.contains(&name) {
            let value = if let Some(value) = inline_value {
                value
            } else {
                index += 1;
                args.get(index)
                    .cloned()
                    .ok_or_else(|| Mn2pdfError::Usage(format!("option {name} requires a value")))?
            };
            parsed
                .values
                .entry(name.to_string())
                .or_default()
                .push(value);
            index += 1;
            continue;
        }
        return Err(Mn2pdfError::Usage(format!("unknown argument: {arg}")));
    }
    Ok(parsed)
}

fn expand_tilde(path: &str) -> PathBuf {
    if let Some(rest) = path.strip_prefix("~/") {
        if let Some(home) = env::var_os("HOME") {
            return PathBuf::from(home).join(rest);
        }
    }
    PathBuf::from(path)
}

fn parse_param(raw: &str) -> std::result::Result<(String, String), Mn2pdfError> {
    let Some((name, value)) = raw.split_once('=') else {
        return Err(Mn2pdfError::Usage(format!(
            "--param expects name=value, got {raw:?}"
        )));
    };
    if name.is_empty() {
        return Err(Mn2pdfError::Usage(format!(
            "--param has an empty parameter name: {raw:?}"
        )));
    }
    Ok((name.to_string(), value.to_string()))
}

fn reject_java_only(parsed: &Parsed) -> std::result::Result<(), Mn2pdfError> {
    const UNSUPPORTED: &[(&str, &str)] = &[
        ("--xsl-file-override", "stylesheet override merge"),
        ("--keystore", "PDF certification"),
        ("--keystore-password", "PDF certification"),
        ("--encryption-parameters", "PDF encryption"),
        ("--encryption-length", "PDF encryption"),
        ("--owner-password", "PDF encryption"),
        ("--user-password", "PDF encryption"),
        ("--encrypt-metadata", "PDF encryption"),
        ("--allow-print", "PDF encryption"),
        ("--allow-print-hq", "PDF encryption"),
        ("--allow-copy-content", "PDF encryption"),
        ("--allow-edit-content", "PDF encryption"),
        ("--allow-edit-annotations", "PDF encryption"),
        ("--allow-fill-in-forms", "PDF encryption"),
        ("--allow-access-content", "PDF encryption"),
        ("--allow-assemble-document", "PDF encryption"),
        ("--split-by-language", "split-by-language PDFs"),
        ("--syntax-highlight", "syntax highlighting"),
    ];
    for (option, feature) in UNSUPPORTED {
        if parsed.last(option).is_some() || parsed.has(option) {
            return Err(Mn2pdfError::Unsupported(format!(
                "{feature} ({option}) is not served by the Arrolio Rust backend; \
                 pre-merge override stylesheets or use the Java reference build"
            )));
        }
    }
    if let Some(value) = parsed.last("--pdf-portfolio") {
        if value.eq_ignore_ascii_case("true") {
            return Err(Mn2pdfError::Unsupported(
                "PDF portfolio generation (--pdf-portfolio true) is not served by the \
                 Arrolio Rust backend"
                    .to_string(),
            ));
        }
    }
    Ok(())
}

fn run(args: &[String]) -> std::result::Result<(), Mn2pdfError> {
    let parsed = parse_args(args)?;
    if parsed.has("--help") {
        print!("{HELP}");
        return Ok(());
    }
    if parsed.has("--version") {
        println!("{MN2PDF_VERSION}");
        return Ok(());
    }
    reject_java_only(&parsed)?;

    let xml_path = PathBuf::from(
        parsed
            .last("--xml-file")
            .ok_or_else(|| Mn2pdfError::Usage("missing required option --xml-file".to_string()))?,
    );
    let xsl_path = PathBuf::from(
        parsed
            .last("--xsl-file")
            .ok_or_else(|| Mn2pdfError::Usage("missing required option --xsl-file".to_string()))?,
    );
    let pdf_path = PathBuf::from(
        parsed
            .last("--pdf-file")
            .ok_or_else(|| Mn2pdfError::Usage("missing required option --pdf-file".to_string()))?,
    );

    let xml = fs::read_to_string(&xml_path).map_err(|source| Mn2pdfError::Io {
        path: xml_path.clone(),
        source,
    })?;
    let stylesheet = fs::read_to_string(&xsl_path).map_err(|source| Mn2pdfError::Io {
        path: xsl_path.clone(),
        source,
    })?;

    let mut params = BTreeMap::new();
    for raw in parsed.all("--param") {
        let (name, value) = parse_param(raw)?;
        params.insert(name, value);
    }

    let mut font_dirs: Vec<PathBuf> = parsed
        .all("--font-path")
        .iter()
        .map(|raw| expand_tilde(raw))
        .collect();
    if font_dirs.is_empty() {
        if let Some(home) = env::var_os("HOME") {
            let default_dir = PathBuf::from(home).join(".metanorma").join("fonts");
            if default_dir.is_dir() {
                font_dirs.push(default_dir);
            }
        }
    }
    if let Some(manifest) = parsed.last("--font-manifest") {
        if !manifest.is_empty() && parsed.has("--debug") {
            eprintln!(
                "mn2pdf-rs: note: --font-manifest {manifest} is handled by Fontist; \
                 installed fonts are discovered from ~/.fontist/fonts"
            );
        }
    }

    let base_dir = parsed
        .last("--base-dir")
        .map(PathBuf::from)
        .or_else(|| xml_path.parent().map(Path::to_path_buf));
    let profile = match parsed.last("--profile") {
        Some(name) => FoOutputProfile::from_name(name)
            .map_err(|error| Mn2pdfError::Usage(format!("invalid --profile {name:?}: {error}")))?,
        None => FoOutputProfile::Pdf,
    };
    let page_master = parsed
        .last("--page-master")
        .map(str::to_string)
        .or_else(|| env::var("MN2PDF_PAGE_MASTER").ok())
        .filter(|value| !value.trim().is_empty())
        .unwrap_or_else(|| DEFAULT_PAGE_MASTER.to_string());

    let debug = parsed.has("--debug");
    let skip_pdf = parsed.has("--skip-pdf-generation") && debug;

    let request = RenderRequest {
        xml,
        stylesheet,
        params,
        font_dirs,
        font_paths: BTreeMap::new(),
        base_dir,
        page_master,
        profile,
    };
    let output = render(&request)?;

    for diagnostic in &output.transform_diagnostics {
        eprintln!(
            "mn2pdf-rs: transform {}: {}",
            severity_name(diagnostic.severity),
            diagnostic.message
        );
    }
    for diagnostic in &output.report.diagnostics {
        eprintln!(
            "mn2pdf-rs: fo {} [{}]: {}",
            severity_name(diagnostic.severity),
            diagnostic.code,
            diagnostic.message
        );
    }

    if debug {
        let fo_path = PathBuf::from(format!("{}.fo.xml", pdf_path.display()));
        fs::write(&fo_path, output.fo.as_bytes()).map_err(|source| Mn2pdfError::Io {
            path: fo_path.clone(),
            source,
        })?;
        eprintln!("mn2pdf-rs: FO written to {}", fo_path.display());
    }
    if skip_pdf {
        return Ok(());
    }
    let errors = output
        .report
        .diagnostics
        .iter()
        .filter(|diagnostic| diagnostic.severity == Severity::Error)
        .count();
    if errors > 0 {
        return Err(Mn2pdfError::Fo(format!(
            "{errors} FO error diagnostic(s); PDF not written"
        )));
    }
    fs::write(&pdf_path, &output.report.bytes).map_err(|source| Mn2pdfError::Io {
        path: pdf_path,
        source,
    })?;
    Ok(())
}

fn severity_name(severity: Severity) -> &'static str {
    match severity {
        Severity::Error => "error",
        Severity::Warning => "warning",
        Severity::Info => "info",
    }
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().skip(1).collect();
    match run(&args) {
        Ok(()) => ExitCode::SUCCESS,
        Err(error @ Mn2pdfError::Usage(_)) | Err(error @ Mn2pdfError::Unsupported(_)) => {
            eprintln!("mn2pdf-rs: {error}");
            ExitCode::from(2)
        }
        Err(error) => {
            eprintln!("mn2pdf-rs: {error}");
            ExitCode::from(1)
        }
    }
}
