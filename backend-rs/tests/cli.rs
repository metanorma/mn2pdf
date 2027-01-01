//! CLI contract tests for the Arrolio Rust backend (no Java involved).

use std::fs;
use std::path::PathBuf;
use std::process::Command;

use mn2pdf_rs::MN2PDF_VERSION;

const XSL: &str = r#"<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">
  <xsl:output method="xml" encoding="UTF-8"/>
  <xsl:param name="msg" select="'default'"/>
  <xsl:template match="/">
    <fo:root xmlns:fo="http://www.w3.org/1999/XSL/Format">
      <fo:layout-master-set>
        <fo:simple-page-master master-name="document:right" page-width="210mm" page-height="297mm">
          <fo:region-body/>
        </fo:simple-page-master>
      </fo:layout-master-set>
      <fo:page-sequence master-reference="document:right">
        <fo:flow flow-name="xsl-region-body">
          <fo:block><xsl:value-of select="$msg"/><xsl:text> </xsl:text><xsl:value-of select="//t"/></fo:block>
        </fo:flow>
      </fo:page-sequence>
    </fo:root>
  </xsl:template>
</xsl:stylesheet>
"#;

fn temp_dir(tag: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("mn2pdf-rs-cli-{}-{}", std::process::id(), tag));
    fs::create_dir_all(&dir).expect("create temp dir");
    dir
}

fn bin() -> &'static str {
    env!("CARGO_BIN_EXE_mn2pdf-rs")
}

#[test]
fn version_and_usage_exit_codes() {
    let out = Command::new(bin())
        .arg("--version")
        .output()
        .expect("run --version");
    assert!(out.status.success());
    assert_eq!(String::from_utf8_lossy(&out.stdout).trim(), MN2PDF_VERSION);

    let out = Command::new(bin())
        .arg("--help")
        .output()
        .expect("run --help");
    assert!(out.status.success());
    assert!(String::from_utf8_lossy(&out.stdout).contains("mn2pdf-rs"));

    let out = Command::new(bin())
        .args(["--xml-file", "x.xml"])
        .output()
        .expect("run missing options");
    assert_eq!(out.status.code(), Some(2), "usage errors exit 2");

    let out = Command::new(bin())
        .args(["--definitely-unknown"])
        .output()
        .expect("run unknown option");
    assert_eq!(out.status.code(), Some(2));
}

#[test]
fn xslt_file_override_is_rejected_with_explicit_error() {
    let out = Command::new(bin())
        .args([
            "--xml-file",
            "x.xml",
            "--xsl-file",
            "s.xsl",
            "--pdf-file",
            "o.pdf",
            "--xsl-file-override",
            "override.xsl",
        ])
        .output()
        .expect("run override");
    assert_eq!(out.status.code(), Some(2));
    let stderr = String::from_utf8_lossy(&out.stderr);
    assert!(
        stderr.contains("stylesheet override merge") && stderr.contains("Arrolio Rust backend"),
        "stderr: {stderr}"
    );
}

#[test]
fn render_cli_produces_pdf_and_honors_params_and_debug() {
    let dir = temp_dir("render");
    let xml = dir.join("in.xml");
    let xsl = dir.join("sheet.xsl");
    let pdf = dir.join("out.pdf");
    fs::write(&xml, "<r><t>world</t></r>").unwrap();
    fs::write(&xsl, XSL).unwrap();

    // Debug + skip-pdf-generation writes the intermediate FO only.
    let fo_path = PathBuf::from(format!("{}.fo.xml", pdf.display()));
    let out = Command::new(bin())
        .args([
            "--xml-file",
            xml.to_str().unwrap(),
            "--xsl-file",
            xsl.to_str().unwrap(),
            "--pdf-file",
            pdf.to_str().unwrap(),
            "--param",
            "msg=hello",
            "--debug",
            "--skip-pdf-generation",
        ])
        .output()
        .expect("run debug render");
    assert!(
        out.status.success(),
        "stderr: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    let fo = fs::read_to_string(&fo_path).expect("FO written");
    assert!(fo.contains("hello"), "param applied in FO: {fo}");
    assert!(fo.contains("world"), "input text in FO: {fo}");
    assert!(!pdf.exists(), "skip-pdf-generation suppresses the PDF");

    // Normal run writes a PDF.
    let out = Command::new(bin())
        .args([
            "-x",
            xml.to_str().unwrap(),
            "-s",
            xsl.to_str().unwrap(),
            "-o",
            pdf.to_str().unwrap(),
            "-p",
            "msg=hello",
        ])
        .output()
        .expect("run render");
    assert!(
        out.status.success(),
        "stderr: {}",
        String::from_utf8_lossy(&out.stderr)
    );
    let bytes = fs::read(&pdf).expect("PDF written");
    assert!(bytes.starts_with(b"%PDF-"), "PDF header");

    let _ = fs::remove_file(&xml);
    let _ = fs::remove_file(&xsl);
    let _ = fs::remove_file(&pdf);
    let _ = fs::remove_file(&fo_path);
    let _ = fs::remove_dir(&dir);
}
