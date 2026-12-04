package org.metanorma.fop;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Handler;
import java.util.logging.Level;
import java.util.logging.LogRecord;
import java.util.logging.Logger;
import javax.xml.transform.TransformerException;
import org.apache.commons.cli.ParseException;
import org.metanorma.utils.LoggerHelper;

import org.junit.Rule;
import org.junit.Test;
import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import org.junit.contrib.java.lang.system.EnvironmentVariables;
import org.junit.contrib.java.lang.system.ExpectedSystemExit;
import org.junit.contrib.java.lang.system.SystemOutRule;
import org.junit.contrib.java.lang.system.SystemErrRule;

public class SourceXMLDocumentTests {

    @Rule
    public final ExpectedSystemExit exitRule = ExpectedSystemExit.none();

    @Rule
    public final SystemOutRule systemOutRule = new SystemOutRule().enableLog();
    
    @Rule
    public final SystemErrRule systemErrRule = new SystemErrRule().enableLog();

    @Rule
    public final EnvironmentVariables envVarRule = new EnvironmentVariables();

    
    @Test
    public void testGetLanguageList() throws ParseException {
        ClassLoader classLoader = getClass().getClassLoader();
        String xml = classLoader.getResource("G.191.xml").getFile();
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument(new File(xml));
        
        ArrayList<String> langs = sourceXMLDocument.getLanguagesList();
        assertTrue(langs.size() == 1);
        assertTrue(langs.get(0).equals("en"));
    }
    
    @Test
    public void testGetImageFilePath() throws ParseException {
        ClassLoader classLoader = getClass().getClassLoader();
        String xml = classLoader.getResource("rice-en.svgtest.xml").getFile();
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument(new File(xml));
        
        String path = sourceXMLDocument.getImageFilePath();
        assertTrue(path.length() > 0);
        Path tmpPath = Paths.get(sourceXMLDocument.getTempPath(), "images.xml");
        assertTrue(Files.exists(tmpPath));        
        sourceXMLDocument.flushTempPath();
        Path tmpPathNotExist = Paths.get(sourceXMLDocument.getTempPath());
        assertTrue(!Files.exists(tmpPath));
    }
    
    @Test    
    public void testGetDocumentFonts() throws ParseException, TransformerException {
        ClassLoader classLoader = getClass().getClassLoader();
        String xml = classLoader.getResource("G.191.xml").getFile();
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument(new File(xml));
        
        String xsl = classLoader.getResource("itu.recommendation.xsl").getFile();
        XSLTconverter xsltConverter = new XSLTconverter(new File(xsl));
        xsltConverter.transform(sourceXMLDocument);
        List<String> fonts = sourceXMLDocument.getDocumentFonts();
        
        assertTrue(fonts.size() == 16);
        assertTrue(fonts.get(1).equals("STIX Two Math"));
    }

    @Test
    public void testGetDocumentFontsSkipsBlankNames() {
        // metanorma-pdfa#134: a blank name, registered as a font, ends the
        // render in FOP with "font-triplet without name".
        String fo = "<fo:root xmlns:fo=\"http://www.w3.org/1999/XSL/Format\" font-family=\"\">"
                + "<fo:block font-family=\"'', serif\">a</fo:block>"
                + "<fo:block style=\"font-family: ; font-size:10pt\">b</fo:block>"
                + "<fo:block font-family=\"Noto Sans,\">c</fo:block>"
                + "<style type=\"text/css\">.x { font-family: '' }</style>"
                + "</fo:root>";
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument("<doc/>");
        sourceXMLDocument.setXMLFO(fo);

        List<String> fonts = sourceXMLDocument.getDocumentFonts();

        assertEquals(Arrays.asList("serif", "Noto Sans"), fonts);
    }

    @Test
    public void testGetDocumentFontsWarnsOfBlankNames() {
        // The same empty declaration on several elements is reported once,
        // with the declaration the user can look for in the presentation XML.
        String fo = "<fo:root xmlns:fo=\"http://www.w3.org/1999/XSL/Format\">"
                + "<fo:block style=\";font-family:\">a</fo:block>"
                + "<fo:block style=\";font-family:\">b</fo:block>"
                + "<fo:block font-family=\"'', Noto Sans\">c</fo:block>"
                + "</fo:root>";
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument("<doc/>");
        sourceXMLDocument.setXMLFO(fo);

        List<String> warnings = new ArrayList<>();
        Handler warningHandler = new Handler() {
            @Override
            public void publish(LogRecord record) {
                if (record.getLevel() == Level.WARNING) {
                    warnings.add(record.getMessage());
                }
            }

            @Override
            public void flush() {}

            @Override
            public void close() {}
        };
        Logger logger = Logger.getLogger(LoggerHelper.LOGGER_NAME);
        logger.addHandler(warningHandler);
        List<String> fonts;
        try {
            fonts = sourceXMLDocument.getDocumentFonts();
        } finally {
            logger.removeHandler(warningHandler);
        }

        assertEquals(Arrays.asList("Noto Sans"), fonts);
        assertEquals(Arrays.asList(
                "WARNING: blank font name ignored, 1 occurrence: font-family value ''', Noto Sans'",
                "WARNING: blank font name ignored, 2 occurrences: font-family value ';font-family:'"),
                warnings);
    }

    @Test
    public void testGetDocumentPreprocessXSLT() {
        ClassLoader classLoader = getClass().getClassLoader();
        String xml = classLoader.getResource("a.presentation.xml").getFile();
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument(new File(xml));

        String strProcessXSLT = sourceXMLDocument.getPreprocessXSLT();

        String strProcessXSLTEtalon = "<!-- note/name -->\n" +
                "<xsl:template xmlns:xsl=\"http://www.w3.org/1999/XSL/Transform\" match=\"*[local-name() = 'note']/*[local-name() = 'name']\" mode=\"update_xml_step1\" priority=\"5\"> \n" +
                "  <xsl:copy>\n" +
                "    <xsl:apply-templates select=\"@*|node()\"/><xsl:if test=\"normalize-space() != ''\">:<tab /></xsl:if>\n" +
                "  </xsl:copy>\n" +
                "</xsl:template>\n" +
                "\n";

        assertTrue(strProcessXSLT.equals(strProcessXSLTEtalon));
    }

    @Test
    public void testTablesCellsCount() {
        ClassLoader classLoader = getClass().getClassLoader();
        String xml = classLoader.getResource("G.191.xml").getFile();
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument(new File(xml));
        Map<String,Integer> tablesCellsCount = sourceXMLDocument.getTablesCellsCountMap();
        int countCells = sourceXMLDocument.getCountTableCells();
        assertTrue(tablesCellsCount.size() == 26);
        assertTrue(countCells == 692);
    }
}
