package org.metanorma.fop;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.logging.Handler;
import java.util.logging.Logger;
import java.util.logging.StreamHandler;
import java.util.stream.Collectors;

import org.apache.commons.cli.ParseException;
import org.apache.commons.lang3.StringUtils;
import org.apache.fop.complexscripts.util.JapaneseToNumbers;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.cos.COSArray;
import org.apache.pdfbox.cos.COSBase;
import org.apache.pdfbox.cos.COSDictionary;
import org.apache.pdfbox.cos.COSName;

import org.apache.pdfbox.pdmodel.*;
import org.apache.pdfbox.pdmodel.common.filespecification.PDComplexFileSpecification;
import org.apache.pdfbox.pdmodel.common.filespecification.PDEmbeddedFile;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureElement;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureNode;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureTreeRoot;
import org.apache.pdfbox.pdmodel.font.PDFont;
import org.apache.pdfbox.pdmodel.encryption.AccessPermission;
import org.apache.pdfbox.pdmodel.encryption.PDEncryption;

import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotation;
import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotationFileAttachment;
import org.apache.pdfbox.text.PDFTextStripper;
import org.junit.Rule;
import org.junit.Test;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertTrue;
import org.junit.Before;
import org.junit.BeforeClass;
import org.junit.rules.TestName;

import org.junit.contrib.java.lang.system.EnvironmentVariables;
import org.junit.contrib.java.lang.system.ExpectedSystemExit;
import org.junit.contrib.java.lang.system.SystemOutRule;
import org.junit.contrib.java.lang.system.SystemErrRule;
import org.metanorma.Constants;
import org.metanorma.utils.LoggerHelper;

public class mn2pdfTests {

    private static final Logger logger = Logger.getLogger(LoggerHelper.LOGGER_NAME);

    private static OutputStream logCapturingStream;
    private static StreamHandler customLogHandler;

    private static final Logger loggerGlobal = Logger.getLogger("");

    private static OutputStream logGlobalCapturingStream;
    private static StreamHandler customLogGlobalHandler;

    @Rule
    public final ExpectedSystemExit exitRule = ExpectedSystemExit.none();

    @Rule
    public final SystemOutRule systemOutRule = new SystemOutRule().enableLog();
    
    @Rule
    public final SystemErrRule systemErrRule = new SystemErrRule().enableLog();

    @Rule
    public final EnvironmentVariables envVarRule = new EnvironmentVariables();

    @Rule public TestName name = new TestName();

    StringBuilder tagsTree = new StringBuilder();

    @BeforeClass
    public static void setUpBeforeClass() throws Exception {
        LoggerHelper.setupLogger();
    }
    
    @Before
    public void attachLogCapturer()
    {
        logCapturingStream = new ByteArrayOutputStream();
        Handler[] handlers = logger.getParent().getHandlers();
        customLogHandler = new StreamHandler(logCapturingStream, handlers[0].getFormatter());
        logger.addHandler(customLogHandler);

        logGlobalCapturingStream = new ByteArrayOutputStream();
        Handler[] handlersGlobal = loggerGlobal.getHandlers(); //getParent()
        customLogGlobalHandler = new StreamHandler(logGlobalCapturingStream, handlersGlobal[0].getFormatter());
        loggerGlobal.addHandler(customLogGlobalHandler);
    }
    
    public String getTestCapturedLog() throws IOException
    {
        customLogHandler.flush();
        return logCapturingStream.toString();
    }

    public String getTestCapturedLogGlobal() throws IOException
    {
        customLogGlobalHandler.flush();
        return logGlobalCapturingStream.toString();
    }
    
    @Test
    public void notEnoughArguments() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        exitRule.expectSystemExitWithStatus(-1);
        String[] args = new String[]{"1", "2", "3"};
        mn2pdf.main(args);

        String capturedLog = getTestCapturedLog();
        //assertTrue(systemOutRule.getLog().contains(mn2pdf.USAGE));
        assertTrue(capturedLog.contains(mn2pdf.USAGE));
    }

    /*@Test
    public void fopConfingNotExists() {
    	exitRule.expectSystemExitWithStatus(-1);

    	ClassLoader classLoader = getClass().getClassLoader();
		String config = classLoader.getResource("pdf_fonts_config.xml").getFile();

		String[] args = new String[] { "1", "2", "3", "4" };
 		mn2pdf.main(args);

 		assertTrue(systemOutRule.getLog().contains(
 				String.format(mn2pdf.INPUT_NOT_FOUND, mn2pdf.FOP_CONFIG_INPUT, args[0])));
    }*/
    
    @Test
    public void xmlNotExists() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        exitRule.expectSystemExitWithStatus(-1);

        String fontpath = System.getProperty("buildDirectory") + File.separator + ".." + File.separator + "fonts";

        String[] args = new String[]{"--xml-file", "1", "--xsl-file", "2", "--pdf-file", "3"};
        mn2pdf.main(args);

        String capturedLog = getTestCapturedLog();
        //assertTrue(systemOutRule.getLog().contains(
        assertTrue(capturedLog.contains(
                String.format(Constants.INPUT_NOT_FOUND, Constants.XML_INPUT, args[1])));
    }

    @Test
    public void xslNotExists() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        exitRule.expectSystemExitWithStatus(-1);

        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = System.getProperty("buildDirectory") + File.separator + ".." + File.separator + "fonts";
        String xml = classLoader.getResource("G.191.xml").getFile();

        String[] args = new String[]{"--xml-file", xml, "--xsl-file", "3", "--pdf-file", "4"};
        mn2pdf.main(args);

        String capturedLog = getTestCapturedLog();
        //assertTrue(systemOutRule.getLog().contains(
        assertTrue(capturedLog.contains(
                String.format(Constants.INPUT_NOT_FOUND, Constants.XSL_INPUT, args[2])));
    }

    /*@Test
    public void missingEnvVariable() {
    	exitRule.expectSystemExitWithStatus(-1);
    	envVarRule.clear(fontConfig.ENV_FONT_PATH);

    	ClassLoader classLoader = getClass().getClassLoader();
		String config = classLoader.getResource("pdf_fonts_config.xml").getFile();
		String xml = classLoader.getResource("G.191.xml").getFile();
		String xsl = classLoader.getResource("itu.recommendation.xsl").getFile();

		String[] args = new String[] { config, xml, xsl, "4" };
 		mn2pdf.main(args);

 		assertTrue(systemOutRule.getLog().contains(fontConfig.ENV_FONT_PATH));
    }*/
    @Test
    public void success() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("G.191.xml").getFile();
        String xsl = classLoader.getResource("itu.recommendation.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "G.191.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));
    }

    @Test
    public void checkLogMessages() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("rice-en.final.metadata.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso-rice.log.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};

        mn2pdf.main(args);

        String capturedLog = getTestCapturedLogGlobal();
        // test for https://github.com/apache/xmlgraphics-fop/commit/159ea69c42bad08acecd723a64347aceacce2ae4
        assertTrue(!capturedLog.contains("Default page-height set to"));
        assertTrue(!capturedLog.contains("Default page-width set to"));
        https://github.com/apache/xmlgraphics-fop/commit/bafb8efb2ca0c0499722d14594c510f168dc3658
        assertTrue(!capturedLog.contains("coverage set class table not yet supported"));
        // C"_2"H"_2
        assertTrue(!capturedLog.contains("String-valued property starts with quote but doesn't end with quote"));
        assertTrue(capturedLog.contains("Found in the character sequence"));
        // for https://github.com/metanorma/xmlgraphics-fop/commit/f9a1eab2b82de6621819b615ed336cdd63e9372d and
        // https://github.com/metanorma/mn2pdf/issues/181
        assertTrue(StringUtils.countMatches(capturedLog, "not available in font") > 8);
    }

    @Test
    public void checkLogMessagesOverflow() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("rice-en.final.overflow.xml").getFile();
        String xsl = classLoader.getResource("iec.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iec-rice.overflow.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};

        mn2pdf.main(args);

        String capturedLog = getTestCapturedLog();
        // check for id="__internal_layout__test" (to skip warnings about overflow)
        assertTrue(!capturedLog.contains("exceed the available area in the inline-progression direction by"));
        // check for overflowing table
        assertTrue(capturedLog.contains("is wider than the available width of page. Please check this overflowing table on the page 1"));
        // check for localize place of overflowing, https://github.com/metanorma/xmlgraphics-fop/commit/4276335f46642a6094335dc929eef5881030a2f0
        assertTrue(capturedLog.contains("The contents of fo:region-body on page 2 exceed its viewport by"));

    }

    // Test for https://github.com/metanorma/xmlgraphics-fop/commit/d4a2d295b307f94230f1329100f5b3de72e8eaa9
    @Test
    public void successJeuclidAtts() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("test.jeuclid_atts.xml").getFile();
        String xsl = classLoader.getResource("test.jeuclid_atts.xsl").getFile();
        String pdfName = "test.jeuclid_atts.pdf";
        Path pdf = Paths.get(System.getProperty("buildDirectory"), pdfName);
        Path xml_if = Paths.get(System.getProperty("buildDirectory"), pdfName + ".if.xml");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString(), "--debug"};

        mn2pdf.main(args);

        assertTrue(Files.exists(xml_if));
        String strIF = Files.lines(xml_if).collect(Collectors.joining(System.lineSeparator()));

        assertTrue(strIF.contains("jeuclid:scriptSizeMult=\"2\""));
    }

    // Test for https://github.com/metanorma/xmlgraphics-fop/commit/fe2bea21938dd1c44c1e2d3f5532ef742c582fff
    @Test
    public void successSetPDFVersion() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xsl = classLoader.getResource("test.set_pdf_version.xsl").getFile();
        String xml = classLoader.getResource("test.set_pdf_version.xml").getFile();
        String pdfName = "test.set-pdf-version.pdf";
        Path pdf = Paths.get(System.getProperty("buildDirectory"), pdfName);

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};

        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));
    }

    @Test
    public void testLigatures() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xsl = classLoader.getResource("test.ligatures.xsl").getFile();
        String xml = classLoader.getResource("test.ligatures.xml").getFile();
        String pdfNameEN = "test.ligatures.en.pdf";
        Path pdfEN = Paths.get(System.getProperty("buildDirectory"), pdfNameEN);

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdfEN.toAbsolutePath().toString(), "--param", "lang", "en"};

        mn2pdf.main(args);

        assertTrue(Files.exists(pdfEN));

        String pdftextEN = "";
        //PDDocument  doc;
        try (PDDocument doc = Loader.loadPDF(pdfEN.toFile())) {
            //doc = PDDocument.load(pdf.toFile());
            pdftextEN = new PDFTextStripper().getText(doc);
        } catch (IOException ex) {
            System.out.println(ex.toString());
        }
        System.out.println(pdftextEN);
        System.out.println(pdftextEN.trim());

        assertTrue(pdftextEN.trim().equals("ti, fi, tt, ij, ff, fl, ffi, ffl"));

        String pdfNameAR = "test.ligatures.ar.pdf";
        Path pdfAR = Paths.get(System.getProperty("buildDirectory"), pdfNameAR);

        args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdfAR.toAbsolutePath().toString(), "--param", "lang", "ar"};

        mn2pdf.main(args);

        assertTrue(Files.exists(pdfAR));

        String pdftextAR = "";
        try (PDDocument doc = Loader.loadPDF(pdfAR.toFile())) {
            //doc = PDDocument.load(pdf.toFile());
            pdftextAR = new PDFTextStripper().getText(doc);
        } catch (IOException ex) {
            System.out.println(ex.toString());
        }
        System.out.println(pdftextAR);
        System.out.println(pdftextAR.trim());

        String os = System.getProperty("os.name").toLowerCase();
        if (os.contains("win")) { // latest Cambria font on Windows only contains ligatures
            // \u061c for testing Arabic Text Marker, https://github.com/metanorma/isodoc/issues/354
            assertTrue(pdftextAR.trim().equals("ti, \uE000i, tt, ij, ff, \uE000l, f\uE000i, f\uE000l\u061C"));
        }
    }

    @Test
    public void checkKanjiNoReplaceCharacters() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xsl = classLoader.getResource("test.kanji.nonreplace.xsl").getFile();
        String xml = classLoader.getResource("test.kanji.nonreplace.xml").getFile();
        String pdfName = "test.kanji.nonreplace.pdf";
        Path pdf = Paths.get(System.getProperty("buildDirectory"), pdfName);

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString(), "--param", "lang", "en"};

        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));

        String pdftext = "";
        try (PDDocument doc = Loader.loadPDF(pdf.toFile())) {
            pdftext = new PDFTextStripper().getText(doc);
        } catch (IOException ex) {
            System.out.println(ex.toString());
        }
        System.out.println(pdftext);

        assertTrue(pdftext.trim().equals("作成すべきメタデータ項目"));
    }

    @Test
    public void checkHiddenTextForMath() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        String xml = classLoader.getResource("test.hidden_math.xml").getFile();
        String pdfName = "test.hidden_math.pdf";
        Path pdf = Paths.get(System.getProperty("buildDirectory"), pdfName);

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString(), "--param", "lang", "en"};

        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));

        String pdftext = "";
        String hiddentext = "";
        try (PDDocument doc = Loader.loadPDF(pdf.toFile())) {
            PDFHiddenTextStripper pdfHiddenTextStripper = new PDFHiddenTextStripper();
            pdftext = pdfHiddenTextStripper.getText(doc);
            hiddentext = pdfHiddenTextStripper.getTransparentText();
        } catch (IOException ex) {
            System.out.println(ex.toString());
        }

        assertTrue(hiddentext.trim().equals("t 90"));
    }

    @Test
    public void checkMathMLAssociatedFiles() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), "..", "fonts").toString();
        String xml = classLoader.getResource("test.mathml_attachments.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        String override = classLoader.getResource("test.mathml_attachment.xsl").getFile();
        String pdfName = "test.mathml_attachments.pdf";
        Path pdf = Paths.get(System.getProperty("buildDirectory"), pdfName);

        String[] args = new String[]{"--font-path", fontpath, "--xml-file", xml,
                "--xsl-file", xsl, "--xsl-file-override", override,
                "--pdf-file", pdf.toAbsolutePath().toString(), "--param", "lang", "en"};

        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));

        try (PDDocument document = Loader.loadPDF(pdf.toFile())) {
            List<PDStructureElement> formulas = new ArrayList<>();
            PDStructureTreeRoot structureTreeRoot = document.getDocumentCatalog().getStructureTreeRoot();
            for (Object kid : structureTreeRoot.getKids()) {
                collectFormulaElements(kid, formulas);
            }
            assertEquals(2, formulas.size());

            for (PDStructureElement formula : formulas) {
                // MathML remains attached to the formula as ActualText
                assertTrue(formula.getActualText().contains("<math"));

                COSArray af = formula.getCOSObject().getCOSArray(COSName.AF);
                assertNotNull(af);
                assertEquals(1, af.size());

                PDComplexFileSpecification fileSpec =
                        new PDComplexFileSpecification((COSDictionary) af.getObject(0));
                assertTrue(fileSpec.getFile().endsWith(".mml"));

                COSBase relationship = fileSpec.getCOSObject().getDictionaryObject(COSName.AF_RELATIONSHIP);
                assertEquals("Supplement", ((COSName) relationship).getName());

                PDEmbeddedFile embeddedFile = fileSpec.getEmbeddedFileUnicode();
                if (embeddedFile == null) {
                    embeddedFile = fileSpec.getEmbeddedFile();
                }
                assertNotNull(embeddedFile);
                assertEquals("application/mathml+xml", embeddedFile.getSubtype());

                String mathml = new String(embeddedFile.toByteArray(), StandardCharsets.UTF_8);
                assertTrue(mathml.contains("<math xmlns=\"http://www.w3.org/1998/Math/MathML\""));
            }

            // Associated Files must stay hidden from the Embedded Files name tree
            COSDictionary catalog = document.getDocumentCatalog().getCOSObject();
            COSDictionary names = catalog.getCOSDictionary(COSName.NAMES);
            if (names != null) {
                assertTrue(names.getItem(COSName.EMBEDDED_FILES) == null);
            }
        }
    }

    @Test
    public void successPortfolio() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("collection.presentation.xml").getFile();
        String xsl = classLoader.getResource("iec.international-standard.xsl").getFile();
        String keystore = classLoader.getResource("keystore.p12").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "collection.portfolio.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString(), "--pdf-portfolio", "\"true\"", "--keystore", keystore, "--keystore-password", "123456"};
        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));
    }

    /*@Test
    public void additionalXMLnotfound() throws ParseException, IOException {
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("iec-rice.xml").getFile();
        String xsl = classLoader.getResource("iec.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iec-rice.pdf");

        String additionalXMLs = "iec-rice.fr.xml";
        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--param", "additionalXMLs=" + additionalXMLs, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);
        
        assertTrue(systemErrRule.getLog().contains(additionalXMLs + " (")); //"Can not load requested doc"
    }*/
    
    @Test
    public void successFontReplacement() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        
        String xml = classLoader.getResource("G.191.xml").getFile();
        String xsl = classLoader.getResource("itu.recommendation.testfont.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "itu.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);
        
        String embed_url = Paths.get(fontpath, "TestFont.ttf").toString();
        /*try 
            embed_url = new File(embed_url).toURI().toURL().toString();
        } catch (MalformedURLException ex) {}*/
//        String newPath = Paths.get(fontpath, "SourceSansPro-Regular.ttf").toString();
        String newPath = Paths.get(fontpath, "NotoSans-Regular.ttf").toString();
        
        String capturedLog = getTestCapturedLog();
        //assertTrue(systemOutRule.getLog().contains(
        assertTrue(capturedLog.contains(
            String.format(fontConfig.WARNING_FONT, embed_url, "TestFont", "normal", "normal", "400", "NotoSans-Regular", newPath)) ||
                capturedLog.contains(
                        String.format(fontConfig.WARNING_FONT_NO_FILE, "TestFont", "TestFont","normal", "400",  "normal", "normal", "400", "NotoSans-Regular", newPath)));
        assertTrue(Files.exists(pdf));
    }
    
    @Test
    public void successNonPDFUAmode() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("rice-en.svgtest.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso-rice.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);
        
        String capturedLog = getTestCapturedLog();
        //assertTrue(systemOutRule.getLog().contains(Constants.WARNING_NONPDFUA));
        assertTrue(capturedLog.contains(Constants.WARNING_NONPDFUA));
        assertTrue(Files.exists(pdf));
    }
    
    @Test
    public void checkResultedPDF() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("rice-en.final.metadata.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso-rice.allmetadata.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);
        
        // check all font embedded
        boolean allEmbedded = true;
        
        int pagecount = 0;
        String PDFtitle = "";
        String PDFauthors = "";
        String PDFsubject = "";
        String PDFkeywords = "";
        
        //PDDocument  doc;
        try (PDDocument doc = Loader.loadPDF(pdf.toFile())) {
            //doc = PDDocument.load(pdf.toFile());
        
            PDPageTree  pages = doc.getDocumentCatalog().getPages();
            for (int i = 0; i < pages.getCount(); i++) {
                PDPage page = pages.get(i);
                PDResources resources = page.getResources();                
                for (COSName cosname: resources.getFontNames()) {                    
                    PDFont font = resources.getFont(cosname);
                    allEmbedded = font.isEmbedded();
                    if (!allEmbedded) {
                        break;
                    }
                }
            }
        
            // check metadata fields
            PDDocumentInformation info = doc.getDocumentInformation();            
            pagecount = doc.getNumberOfPages();
            PDFtitle = info.getTitle();
            PDFauthors = info.getAuthor();
            PDFsubject = info.getSubject();
            PDFkeywords = info.getKeywords();
     
        } catch (IOException ex) {
            allEmbedded = false;
            System.out.println(ex.toString());
        }
        
        assertTrue(pagecount>0);
        assertTrue(PDFtitle.length() != 0);
        assertTrue(PDFauthors.length() != 0);
        //assertTrue(PDFsubject.length() != 0);
        assertTrue(PDFkeywords.length() != 0);
        assertTrue(allEmbedded);
    }

    @Test
    public void checkResultedEncryptedPDF() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("rice-en.final.metadata.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        String encryption_params = classLoader.getResource("pdf-encryption.yaml").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso-rice.encrypted.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString(), "--encryption-parameters", encryption_params};
        mn2pdf.main(args);
        
        // check pdf permissions
        int encryptionLength = 128;
        boolean allowPrint = true;
        boolean allowPrintHQ = true;
        boolean allowCopyContent = true;
        boolean allowEditContent = true;
        boolean allowEditAnnotations = true;
        boolean allowFillInForms = true;
        boolean allowAccessContent = true;
        boolean allowAssembleDocument = true;
        boolean encryptMetadata = false;
                
        //PDDocument  doc;
        try (PDDocument doc = Loader.loadPDF(pdf.toFile(), "userpass")) {
            //doc = PDDocument.load(pdf.toFile(), "userpass");
        
            AccessPermission ap = doc.getCurrentAccessPermission();
            allowPrint = ap.canPrint();
            allowPrintHQ = ap.canPrintFaithful();// ap.canPrintDegraded();
            allowCopyContent = ap.canExtractContent();
            allowEditContent = ap.canModify();
            allowEditAnnotations = ap.canModifyAnnotations();
            allowFillInForms = ap.canFillInForm();
            allowAccessContent = ap.canExtractForAccessibility();
            allowAssembleDocument = ap.canAssembleDocument();
            PDEncryption penc = doc.getEncryption();
            encryptionLength = penc.getLength();
            encryptMetadata = penc.isEncryptMetaData();
            
        } catch (IOException ex) {
            System.out.println(ex.toString());
        }
        
        assertTrue(encryptionLength == 256);
        assertTrue(allowPrint == false);
        assertTrue(allowPrintHQ == false);
        assertTrue(allowCopyContent == false);
        assertTrue(allowEditContent == false);
        assertTrue(allowEditAnnotations == false);
        assertTrue(allowFillInForms == false);
        assertTrue(allowAccessContent == false);
        assertTrue(allowAssembleDocument == false);
        assertTrue(encryptMetadata == true);
        
    }

    @Test
    public void successSVGRendering() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("iso.svgtest.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso.svgtest.pdf");

        String os = System.getProperty("os.name").toLowerCase();
        System.out.println("OS: " + os);
        String manifestParam = "";
        String manifestFile = "";
        if (os.contains("mac") || os.contains("darwin") || os.contains("nux") || os.contains("win")) {
            manifestParam = "--font-manifest";
            manifestFile = classLoader.getResource("manifest.yml").getFile();
        }

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString(), manifestParam, manifestFile};
        mn2pdf.main(args);

        String capturedLog = getTestCapturedLog();
        assertTrue(!capturedLog.contains("SVG graphic could not be rendered"));
        assertTrue(Files.exists(pdf));
    }

    @Test
    public void checkSpacesInPDF() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("iso.zerowidthspacetest.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso.zerowidthspacetest.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);

        String pdftext = "";
        //PDDocument  doc;
        try (PDDocument doc = Loader.loadPDF(pdf.toFile())) {
            //doc = PDDocument.load(pdf.toFile());
            pdftext = new PDFTextStripper().getText(doc);
        } catch (IOException ex) {
            System.out.println(ex.toString());
        }
        assertTrue(pdftext.contains("the_integers") && pdftext.contains("elementary_space") && pdftext.contains("make_elementary_space"));
    }

    @Test
    public void checkAttachments() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("test_attachments.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "test.attachments.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));
        // check two attachments - one is embedded file, one is fileattachment annotation

        //PDDocument doc;
        int countFileAttachmentAnnotation = 0;
        int countFileAttachmentEmbedded = 0;
        try (PDDocument doc = Loader.loadPDF(pdf.toFile())) {
            //doc = PDDocument.load(pdf.toFile());

            int numberOfPages = doc.getNumberOfPages();
            for (int pageIndex = 0; pageIndex < numberOfPages; pageIndex++) {
                PDPage page = doc.getPage(pageIndex);
                List<PDAnnotation> annotations = page.getAnnotations();

                for (PDAnnotation annotation: annotations) {
                    if (annotation instanceof PDAnnotationFileAttachment) {
                        countFileAttachmentAnnotation ++;
                    }
                }
                //document.getPage(pageIndex).setAnnotations(annotations);
            }

            PDDocumentNameDictionary namesDictionary = new PDDocumentNameDictionary(doc.getDocumentCatalog());
            PDEmbeddedFilesNameTreeNode efTree = namesDictionary.getEmbeddedFiles();
            if (efTree != null)
            {
                Map<String, PDComplexFileSpecification> names = efTree.getNames();
                countFileAttachmentEmbedded = names.size();
            }

        } catch (IOException ex) {
            System.out.println(ex.toString());
        }

        assertTrue(countFileAttachmentAnnotation == 1);
        //see metanorma\fop\annotations\FileAttachmentAnnotation.java:
        // 0 becaise remove attachments which have FileAttachment annotation equivalent
        //assertTrue(countFileAttachmentEmbedded == 0);
        // https://github.com/metanorma/mn2pdf/issues/424
        assertTrue(countFileAttachmentEmbedded == 1);

    }

    @Test
    public void checkSurrogatePairs() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("iso.surrogatepair.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso.surrogatepair.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));
    }

    @Test
    public void checkSurrogatePairsCharByChar() throws ParseException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("iso.surrogatepair.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.char-by-char.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso.surrogatepair.char-by-char.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));
    }

    @Test
    public void checkTagsTree() throws ParseException, IOException {
        System.out.println(name.getMethodName());
        ClassLoader classLoader = getClass().getClassLoader();
        String fontpath = Paths.get(System.getProperty("buildDirectory"), ".." , "fonts").toString();
        String xml = classLoader.getResource("iso.document-en.presentation.xml").getFile();
        String xsl = classLoader.getResource("iso.international-standard.xsl").getFile();
        Path pdf = Paths.get(System.getProperty("buildDirectory"), "iso.tagstree.pdf");

        String[] args = new String[]{"--font-path", fontpath, "--xml-file",  xml, "--xsl-file", xsl, "--pdf-file", pdf.toAbsolutePath().toString()};
        mn2pdf.main(args);

        assertTrue(Files.exists(pdf));

        try (PDDocument document = Loader.loadPDF(pdf.toFile())) {
            PDStructureTreeRoot structureTreeRoot = document.getDocumentCatalog().getStructureTreeRoot();

            // https://github.com/metanorma/metanorma-pdfa/issues/70
            // https://github.com/metanorma/xmlgraphics-fop/issues/100
            assertTrue(structureTreeRoot.getParentTree().getLowerLimit() == null);
            assertTrue(structureTreeRoot.getParentTree().getUpperLimit() == null);
            assertTrue(((COSDictionary)document.getDocumentCatalog().getNames().getCOSObject()).getItem("Limits") == null);

            List<Object> kids = structureTreeRoot.getKids();

            for (Object kid : kids) {
                tagsTree(kid);
            }
        }
        //System.out.println(tagsTree.toString());

        String fileTagsTree = classLoader.getResource("tags_tree.txt").getPath();

        List<String> lines = Files.readAllLines(new File(fileTagsTree).toPath());
        String tagsTreeExpect = String.join("\n", lines) + "\n";

        assertTrue(tagsTree.toString().equals(tagsTreeExpect));
    }


    @Test
    public void checkJapaneseNumbering() throws ParseException {
        System.out.println(name.getMethodName());
        String j1 = JapaneseToNumbers.numToWord(1);
        String j11 = JapaneseToNumbers.numToWord(11);
        String j23 = JapaneseToNumbers.numToWord(23);
        assertTrue(j1.equals("一"));
        assertTrue(j11.equals("十一"));
        assertTrue(j23.equals("二十三"));
    }

    private void collectFormulaElements(Object element, List<PDStructureElement> formulas) {
        if (element instanceof PDStructureNode) {
            PDStructureNode node = (PDStructureNode) element;
            if (node instanceof PDStructureElement) {
                PDStructureElement structureElement = (PDStructureElement) node;
                if ("Formula".equals(structureElement.getStructureType())) {
                    formulas.add(structureElement);
                }
            }
            for (Object kid : node.getKids()) {
                collectFormulaElements(kid, formulas);
            }
        }
    }

    private void tagsTree(Object element) {
        if (element instanceof PDStructureNode) {
            List<Object> kids = ((PDStructureNode) element).getKids();
            for (int i = 0; i < kids.size(); i++) {
                Object kid = kids.get(i);

                if (kid instanceof PDStructureElement) {
                    PDStructureElement pdStructureElement = (PDStructureElement) kid;

                    List<String> tree = new ArrayList<>();
                    tree.add(pdStructureElement.getStructureType());

                    PDStructureNode p = pdStructureElement.getParent();

                    while (p instanceof PDStructureElement) {
                        PDStructureElement se = (PDStructureElement)p;
                        tree.add(se.getStructureType());
                        p = se.getParent();
                    }
                    Collections.reverse(tree);
                    for (String item : tree) {
                        tagsTree.append(" -> " + item);
                    }
                    tagsTree.append("\n");

                    tagsTree(kid);
                }
            }
        }
    }

}
