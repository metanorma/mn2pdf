package org.metanorma.fop.tags;

import org.apache.pdfbox.Loader;
import org.apache.pdfbox.cos.COSArray;
import org.apache.pdfbox.cos.COSBase;
import org.apache.pdfbox.cos.COSDictionary;
import org.apache.pdfbox.cos.COSName;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDDocumentNameDictionary;
import org.apache.pdfbox.pdmodel.PDEmbeddedFilesNameTreeNode;
import org.apache.pdfbox.pdmodel.common.PDNameTreeNode;
import org.apache.pdfbox.pdmodel.common.filespecification.PDComplexFileSpecification;
import org.apache.pdfbox.pdmodel.common.filespecification.PDEmbeddedFile;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureElement;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureNode;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureTreeRoot;
import org.metanorma.utils.LoggerHelper;
import org.w3c.dom.Document;

import javax.xml.parsers.DocumentBuilderFactory;
import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Calendar;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.logging.Logger;

/**
 * Attaches the MathML representation of each Formula structure element as an
 * Associated File (PDF 2.0, ISO 32000-2 clause 14.13.6).
 *
 * The file specification is referenced from the Formula structure element's
 * /AF array with /AFRelationship /Supplement, as required for MathML formula
 * representations by the Well-Tagged PDF guidance. It is intentionally NOT
 * added to the document catalog's /Names /EmbeddedFiles name tree, so viewers
 * do not list these machine-readable MathML files in their Embedded Files UI.
 */
public class MathMLAttachment {

    protected static final Logger logger = Logger.getLogger(LoggerHelper.LOGGER_NAME);

    private static final String XML_DECLARATION = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n";

    private static final String MATHML_MIME_TYPE = "application/mathml+xml";

    private static final String AF_RELATIONSHIP_SUPPLEMENT = "Supplement";

    private static final String MATHML_DESCRIPTION = "MathML representation of formula";

    public void process(File pdf) throws IOException {
        Path pdf_tmp = Paths.get(pdf.getAbsolutePath() + "_mathml_tmp");
        Files.copy(Paths.get(pdf.getAbsolutePath()), pdf_tmp, StandardCopyOption.REPLACE_EXISTING);

        try (PDDocument document = Loader.loadPDF(pdf_tmp.toFile())) {
            process(document);

            Files.deleteIfExists(pdf.toPath());
            document.save(pdf);
        } catch (IOException ex) {
            logger.severe("Can't process MathML associated files.");
            ex.printStackTrace();
        } finally {
            Files.deleteIfExists(pdf_tmp);
        }
    }

    /**
     * Add an Associated File for each Formula structure element that carries
     * MathML in its /ActualText (or in a child Figure's /ActualText).
     *
     * @param document the PDF document to update
     * @throws IOException if the existing embedded file streams cannot be read
     */
    public void process(PDDocument document) throws IOException {
        PDStructureTreeRoot structureTreeRoot = document.getDocumentCatalog().getStructureTreeRoot();
        if (structureTreeRoot == null) {
            return;
        }

        AttachmentContext context = new AttachmentContext(document);
        for (Object kid : structureTreeRoot.getKids()) {
            processStructureNode(kid, context);
        }
    }

    private void processStructureNode(Object element, AttachmentContext context) throws IOException {
        if (!(element instanceof PDStructureNode)) {
            return;
        }
        PDStructureNode structureNode = (PDStructureNode) element;

        if (structureNode instanceof PDStructureElement) {
            PDStructureElement structureElement = (PDStructureElement) structureNode;
            if ("Formula".equals(structureElement.getStructureType())) {
                attachMathML(structureElement, context);
            }
        }

        for (Object kid : structureNode.getKids()) {
            processStructureNode(kid, context);
        }
    }

    private void attachMathML(PDStructureElement formula, AttachmentContext context) throws IOException {
        if (hasAssociatedFiles(formula)) {
            return;
        }

        String mathml = getMathML(formula);
        if (mathml == null) {
            return;
        }

        PDComplexFileSpecification fileSpec = context.findByMathML(mathml);
        if (fileSpec == null) {
            fileSpec = createFileSpec(context, mathml);
            context.register(fileSpec, mathml);
        } else if (!AF_RELATIONSHIP_SUPPLEMENT.equals(getAFRelationship(fileSpec))) {
            fileSpec.getCOSObject().setItem(COSName.AF_RELATIONSHIP,
                    COSName.getPDFName(AF_RELATIONSHIP_SUPPLEMENT));
        }

        addAssociatedFile(formula, fileSpec);
    }

    private boolean hasAssociatedFiles(PDStructureElement element) {
        COSArray af = element.getCOSObject().getCOSArray(COSName.AF);
        return af != null && af.size() > 0;
    }

    private void addAssociatedFile(PDStructureElement element, PDComplexFileSpecification fileSpec) {
        COSDictionary dictionary = element.getCOSObject();
        COSArray af = dictionary.getCOSArray(COSName.AF);
        if (af == null) {
            af = new COSArray();
            dictionary.setItem(COSName.AF, af);
        }
        af.add(fileSpec);
    }

    private String getMathML(PDStructureElement formula) {
        String mathml = normalizeMathML(formula.getActualText());
        if (mathml == null) {
            mathml = findMathMLInKids(formula);
        }
        return mathml;
    }

    private String findMathMLInKids(PDStructureNode node) {
        for (Object kid : node.getKids()) {
            if (kid instanceof PDStructureElement) {
                PDStructureElement element = (PDStructureElement) kid;
                String mathml = normalizeMathML(element.getActualText());
                if (mathml != null) {
                    return mathml;
                }
                mathml = findMathMLInKids(element);
                if (mathml != null) {
                    return mathml;
                }
            }
        }
        return null;
    }

    private static String normalizeMathML(String value) {
        if (value == null) {
            return null;
        }
        String mathml = value.replaceFirst("^\\s*<\\?xml[^>]*\\?>\\s*", "").trim();
        if (!mathml.startsWith("<math") && !mathml.matches("(?s)^<[A-Za-z0-9_:-]+:math\\b.*")) {
            return null;
        }
        if (!isValidXML(mathml)) {
            logger.warning("Skipping MathML associated file: invalid MathML in /ActualText.");
            return null;
        }
        return mathml;
    }

    private static boolean isValidXML(String xml) {
        try {
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            factory.setNamespaceAware(true);
            factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            Document document = factory.newDocumentBuilder().parse(new ByteArrayInputStream(xml.getBytes(StandardCharsets.UTF_8)));
            return document.getDocumentElement() != null;
        } catch (Exception ex) {
            return false;
        }
    }

    private PDComplexFileSpecification createFileSpec(AttachmentContext context, String mathml) throws IOException {
        byte[] mathmlBytes = (XML_DECLARATION + mathml).getBytes(StandardCharsets.UTF_8);

        PDEmbeddedFile embeddedFile = new PDEmbeddedFile(context.document, new ByteArrayInputStream(mathmlBytes));
        embeddedFile.setSubtype(MATHML_MIME_TYPE);
        embeddedFile.setSize(mathmlBytes.length);
        Calendar calendar = Calendar.getInstance();
        embeddedFile.setCreationDate(calendar);
        embeddedFile.setModDate(calendar);

        String filename = context.nextFilename();
        PDComplexFileSpecification fileSpec = new PDComplexFileSpecification();
        fileSpec.setFile(filename);
        fileSpec.setFileUnicode(filename);
        fileSpec.setEmbeddedFile(embeddedFile);
        fileSpec.setEmbeddedFileUnicode(embeddedFile);
        fileSpec.setFileDescription(MATHML_DESCRIPTION);
        fileSpec.getCOSObject().setItem(COSName.AF_RELATIONSHIP,
                COSName.getPDFName(AF_RELATIONSHIP_SUPPLEMENT));
        return fileSpec;
    }

    private String getAFRelationship(PDComplexFileSpecification fileSpec) {
        COSBase relationship = fileSpec.getCOSObject().getDictionaryObject(COSName.AF_RELATIONSHIP);
        return relationship instanceof COSName ? ((COSName) relationship).getName() : null;
    }

    private static class AttachmentContext {

        private final PDDocument document;

        private final Map<String, PDComplexFileSpecification> existingByMathML = new HashMap<>();

        private final Set<String> usedFilenames = new HashSet<>();

        private int nextIndex = 1;

        AttachmentContext(PDDocument document) throws IOException {
            this.document = document;
            collectExisting(document);
        }

        PDComplexFileSpecification findByMathML(String mathml) {
            return existingByMathML.get(mathml);
        }

        void register(PDComplexFileSpecification fileSpec, String mathml) {
            existingByMathML.put(mathml, fileSpec);
            if (fileSpec.getFile() != null) {
                usedFilenames.add(fileSpec.getFile());
            }
            if (fileSpec.getFileUnicode() != null) {
                usedFilenames.add(fileSpec.getFileUnicode());
            }
        }

        String nextFilename() {
            String filename;
            do {
                filename = String.format("formula-%d.mml", nextIndex++);
            } while (usedFilenames.contains(filename));
            usedFilenames.add(filename);
            return filename;
        }

        private void collectExisting(PDDocument document) throws IOException {
            PDDocumentNameDictionary names = document.getDocumentCatalog().getNames();
            if (names != null) {
                PDEmbeddedFilesNameTreeNode embeddedFiles = names.getEmbeddedFiles();
                if (embeddedFiles != null) {
                    collectNameTree(embeddedFiles);
                }
            }

            COSArray catalogAF = document.getDocumentCatalog().getCOSObject().getCOSArray(COSName.AF);
            if (catalogAF != null) {
                collectCOSArray(catalogAF);
            }
        }

        private void collectNameTree(PDNameTreeNode<PDComplexFileSpecification> node) throws IOException {
            Map<String, PDComplexFileSpecification> names = node.getNames();
            if (names != null) {
                for (PDComplexFileSpecification fileSpec : names.values()) {
                    collectFileSpec(fileSpec);
                }
            }
            List<PDNameTreeNode<PDComplexFileSpecification>> kids = node.getKids();
            if (kids != null) {
                for (PDNameTreeNode<PDComplexFileSpecification> kid : kids) {
                    collectNameTree(kid);
                }
            }
        }

        private void collectCOSArray(COSArray array) throws IOException {
            for (int i = 0; i < array.size(); i++) {
                COSBase item = array.getObject(i);
                if (item instanceof COSDictionary) {
                    collectFileSpec(new PDComplexFileSpecification((COSDictionary) item));
                }
            }
        }

        private void collectFileSpec(PDComplexFileSpecification fileSpec) throws IOException {
            if (fileSpec == null) {
                return;
            }
            if (fileSpec.getFile() != null) {
                usedFilenames.add(fileSpec.getFile());
            }
            if (fileSpec.getFileUnicode() != null) {
                usedFilenames.add(fileSpec.getFileUnicode());
            }
            PDEmbeddedFile embeddedFile = fileSpec.getEmbeddedFileUnicode();
            if (embeddedFile == null) {
                embeddedFile = fileSpec.getEmbeddedFile();
            }
            if (embeddedFile == null) {
                return;
            }
            String content = new String(embeddedFile.toByteArray(), StandardCharsets.UTF_8);
            String mathml = normalizeMathML(content);
            if (mathml != null && !existingByMathML.containsKey(mathml)) {
                existingByMathML.put(mathml, fileSpec);
            }
        }
    }
}
