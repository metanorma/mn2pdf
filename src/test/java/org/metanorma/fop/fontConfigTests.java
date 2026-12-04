package org.metanorma.fop;

import org.metanorma.fop.fonts.FOPFont;
import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;
import javax.xml.parsers.ParserConfigurationException;
import org.apache.commons.cli.ParseException;

import org.junit.Assume;
import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.TemporaryFolder;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.contrib.java.lang.system.EnvironmentVariables;
import org.junit.contrib.java.lang.system.ExpectedSystemExit;
import org.junit.contrib.java.lang.system.SystemOutRule;
import org.junit.contrib.java.lang.system.SystemErrRule;

public class fontConfigTests {

    @Rule
    public final ExpectedSystemExit exitRule = ExpectedSystemExit.none();

    @Rule
    public final SystemOutRule systemOutRule = new SystemOutRule().enableLog();
    
    @Rule
    public final SystemErrRule systemErrRule = new SystemErrRule().enableLog();

    @Rule
    public final TemporaryFolder tempFolder = new TemporaryFolder();

    @Rule
    public final EnvironmentVariables envVarRule = new EnvironmentVariables();

    
    @Test
    public void testUsedFontList() throws ParseException, ParserConfigurationException, IOException, Exception {

        ClassLoader classLoader = getClass().getClassLoader();
        String xml = classLoader.getResource("G.191.xml").getFile();
        SourceXMLDocument sourceXMLDocument = new SourceXMLDocument(new File(xml));
        
        String xsl = classLoader.getResource("itu.recommendation.xsl").getFile();        
        XSLTconverter xsltConverter = new XSLTconverter(new File(xsl));
        xsltConverter.transform(sourceXMLDocument);
        
        fontConfig fontcfg = new fontConfig();
        fontcfg.setSourceDocumentFontList(sourceXMLDocument.getDocumentFonts());
        List<FOPFont> fonts = fontcfg.getUsedFonts();
        
        assertTrue(!fonts.isEmpty());
        assertTrue(fonts.size() >= 59);
    }

    @Test
    public void TestGetFontStyles() {
        fontConfig fontcfg = new fontConfig();
        Map<String,String> tc1 = fontcfg.getFontStyles("Regular");
        assertTrue(tc1.get("weight").equals("normal"));
        assertTrue(tc1.get("style").equals("normal"));
        
        Map<String,String> tc2 = fontcfg.getFontStyles("Bold");
        assertTrue(tc2.get("weight").equals("bold"));
        assertTrue(tc2.get("style").equals("normal"));
        
        Map<String,String> tc3 = fontcfg.getFontStyles("Bold Italic");
        assertTrue(tc3.get("weight").equals("bold"));
        assertTrue(tc3.get("style").equals("italic"));
        
        Map<String,String> tc4 = fontcfg.getFontStyles("Thin");
        assertTrue(tc4.get("weight").equals("100"));
        assertTrue(tc4.get("style").equals("normal"));
        
        Map<String,String> tc5 = fontcfg.getFontStyles("SemiBold Italic");
        assertTrue(tc5.get("weight").equals("600"));
        assertTrue(tc5.get("style").equals("italic"));

        // compound one-word styles: the trailing italic/oblique is the
        // style, the prefix is the weight (the ITC Stone Sans web fonts
        // name their styles without spaces). Medium maps to the default
        // weight: a family whose lightest cut is Medium has no 400 face,
        // and registering the file at 500 makes FOP skip the family for
        // normal-weight text entirely (the body fell through to the next
        // family in the chain).
        Map<String,String> tc6 = fontcfg.getFontStyles("Medium");
        assertTrue(tc6.get("weight").equals("normal"));
        assertTrue(tc6.get("style").equals("normal"));

        Map<String,String> tc7 = fontcfg.getFontStyles("MediumItalic");
        assertTrue(tc7.get("weight").equals("normal"));
        assertTrue(tc7.get("style").equals("italic"));

        Map<String,String> tc8 = fontcfg.getFontStyles("SemiBoldOblique");
        assertTrue(tc8.get("weight").equals("600"));
        assertTrue(tc8.get("style").equals("italic"));

        Map<String,String> tc9 = fontcfg.getFontStyles("LightItalic");
        assertTrue(tc9.get("weight").equals("300"));
        assertTrue(tc9.get("style").equals("italic"));
    }

    // metanorma#789 / mn2pdf#476: a manifest entry's numeric weight, when
    // present, is what its FOPFontTriplet registers at; the style name only
    // decides when the key is absent. CI installs Calibri through fontist
    // (.github/mscorefonts.yml) under a layout that differs per platform, so
    // the file is located rather than hardcoded (the stock manifest.yml paths
    // exist nowhere).
    @Test
    public void testManifestNumericWeight() throws Exception {
        Path font = findFontistFont("calibri.ttf");
        Assume.assumeTrue("fontist Calibri not installed: the manifest weight test needs a loadable font", font != null);

        String path = font.toAbsolutePath().toString().replace("\\", "/");
        File manifest = tempFolder.newFile("manifest-weights.yml");
        Files.write(manifest.toPath(), (
                "Probe Weighted Family:\n"
              + "  Regular:\n"                                  // no weight key: the style name decides, as before
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "  Book:\n"                                      // weight: 500, and the family has a 400 face
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "    weight: 500\n"
              + "Probe Nameonly Family:\n"                       // control: the same style name without the key
              + "  Book:\n"
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "Probe Medium Beside Regular Family:\n"          // pdfa#129: a 400 face exists, Medium keeps its 500
              + "  Regular:\n"
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "    weight: 400\n"
              + "  Medium:\n"
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "    weight: 500\n"
              + "Probe Medium Alone Family:\n"                   // pdfa#129: no 400 face, Medium is the normal face
              + "  Medium:\n"
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "    weight: 500\n"
              + "Probe Cut Black:\n"                              // a cut named as its own family: addressed by name at normal
              + "  Regular:\n"
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "    weight: 900\n"
              + "Probe Cut Demi:\n"                               // the same, with a weight word the name table does not know
              + "  Regular:\n"
              + "    full_name: Calibri\n"
              + "    paths:\n"
              + "    - \"" + path + "\"\n"
              + "    weight: 600\n"
        ).getBytes(StandardCharsets.UTF_8));

        fontConfig fontcfg = new fontConfig();
        try {
            fontcfg.setFontManifest(manifest);

            assertManifestTriplet("Probe Weighted Family", "normal", "normal");
            assertManifestTriplet("Probe Weighted Family", "500", "normal");
            assertManifestTriplet("Probe Nameonly Family", "normal", "normal");
            assertNoManifestTriplet("Probe Nameonly Family", "500", "normal");
            assertManifestTriplet("Probe Medium Beside Regular Family", "normal", "normal");
            assertManifestTriplet("Probe Medium Beside Regular Family", "500", "normal");
            assertManifestTriplet("Probe Medium Alone Family", "normal", "normal");
            assertNoManifestTriplet("Probe Medium Alone Family", "500", "normal");
            assertManifestTriplet("Probe Cut Black", "normal", "normal");
            assertManifestTriplet("Probe Cut", "900", "normal");
            assertManifestTriplet("Probe Cut Demi", "normal", "normal");
            assertNoManifestTriplet("Probe Cut Demi", "600", "normal");
        } finally {
            // fopFonts is static and shared by every test in this JVM
            fontConfig.fopFonts.removeIf(f -> f.getName().startsWith("Probe "));
        }
    }

    private static void assertManifestTriplet(String name, String weight, String style) {
        assertTrue("manifest font triplet " + name + "/" + weight + "/" + style + " is not registered",
                hasManifestTriplet(name, weight, style));
    }

    private static void assertNoManifestTriplet(String name, String weight, String style) {
        assertFalse("manifest font triplet " + name + "/" + weight + "/" + style + " must not be registered",
                hasManifestTriplet(name, weight, style));
    }

    private static boolean hasManifestTriplet(String name, String weight, String style) {
        return fontConfig.fopFonts.stream()
                .filter(f -> f.getSource().equals("manifest"))
                .flatMap(f -> f.getFont_triplet().stream())
                .anyMatch(t -> t.getName().equals(name)
                        && t.getWeight().equals(weight)
                        && t.getStyle().equals(style));
    }

    private static Path findFontistFont(String filename) throws IOException {
        Path fonts = Paths.get(System.getProperty("user.home"), ".fontist", "fonts");
        if (!Files.isDirectory(fonts)) {
            return null;
        }
        try (Stream<Path> walk = Files.walk(fonts)) {
            return walk.filter(p -> p.getFileName().toString().equalsIgnoreCase(filename))
                    .findFirst().orElse(null);
        }
    }

}
