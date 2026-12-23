package org.metanorma.fop.annotations;

import org.apache.pdfbox.cos.COSDictionary;
import org.apache.pdfbox.cos.COSName;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.common.COSObjectable;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDObjectReference;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureElement;
import org.apache.pdfbox.pdmodel.documentinterchange.logicalstructure.PDStructureTreeRoot;
import org.apache.pdfbox.pdmodel.documentinterchange.taggedpdf.StandardStructureTypes;
import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotation;
import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotationHighlight;
import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotationLink;
import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotationText;
import org.junit.Test;

import java.io.IOException;
import java.util.Arrays;
import java.util.Map;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;

public class AnnotationTests {

    private static PDDocument taggedDocument(PDStructureElement documentElement) {
        PDDocument document = new PDDocument();
        PDPage page = new PDPage();
        document.addPage(page);
        PDStructureTreeRoot root = new PDStructureTreeRoot();
        document.getDocumentCatalog().setStructureTreeRoot(root);
        root.appendKid(documentElement);
        return document;
    }

    @Test
    public void reviewHighlightIsNestedInAnnotTagWithContents() throws IOException {
        PDStructureElement documentElement = new PDStructureElement(StandardStructureTypes.DOCUMENT, null);
        try (PDDocument document = taggedDocument(documentElement)) {
            PDPage page = document.getPage(0);
            PDAnnotationHighlight highlight = new PDAnnotationHighlight();
            PDAnnotationText postIt = new PDAnnotationText();
            postIt.setRichContents("<body><p dir=\"ltr\">Propose to <span>deprecate</span></p></body>");
            PDAnnotationLink link = new PDAnnotationLink();
            page.setAnnotations(Arrays.asList(highlight, postIt, link));

            new Annotation().tagUntaggedMarkupAnnotations(document);

            assertEquals("Highlighted text", highlight.getContents());
            assertEquals("Propose to deprecate", postIt.getContents());
            assertEquals(-1, link.getStructParent());

            Map<Integer, COSObjectable> parentTree =
                    document.getDocumentCatalog().getStructureTreeRoot().getParentTree().getNumbers();
            for (PDAnnotation annotation : new PDAnnotation[] {highlight, postIt}) {
                assertTrue(annotation.getStructParent() >= 0);
                COSObjectable value = parentTree.get(annotation.getStructParent());
                assertNotNull(value);
                COSDictionary annotElement = (COSDictionary) value.getCOSObject();
                assertEquals(COSName.ANNOT, annotElement.getCOSName(COSName.S));
                assertSame(documentElement.getCOSObject(), annotElement.getCOSDictionary(COSName.P));
                assertSame(page.getCOSObject(), annotElement.getCOSDictionary(COSName.PG));
                COSDictionary objRef = annotElement.getCOSDictionary(COSName.K);
                assertEquals(COSName.OBJR, objRef.getCOSName(COSName.TYPE));
                assertSame(annotation.getCOSObject(), objRef.getCOSDictionary(COSName.OBJ));
                assertTrue(documentElement.getKids().stream().anyMatch(
                        kid -> kid instanceof PDStructureElement
                                && ((PDStructureElement) kid).getCOSObject() == annotElement));
            }
        }
    }

    @Test
    public void alreadyTaggedOrHiddenAnnotationsAreLeftAlone() throws IOException {
        PDStructureElement documentElement = new PDStructureElement(StandardStructureTypes.DOCUMENT, null);
        try (PDDocument document = taggedDocument(documentElement)) {
            PDPage page = document.getPage(0);
            PDAnnotationText tagged = new PDAnnotationText();
            tagged.setContents("Already tagged");
            tagged.setStructParent(7);
            PDAnnotationHighlight hidden = new PDAnnotationHighlight();
            hidden.setHidden(true);
            page.setAnnotations(Arrays.asList(tagged, hidden));

            new Annotation().tagUntaggedMarkupAnnotations(document);

            assertEquals(7, tagged.getStructParent());
            assertEquals(-1, hidden.getStructParent());
            assertTrue(documentElement.getKids().isEmpty());
        }
    }

    @Test
    public void existingContentsIsKept() {
        PDAnnotationText postIt = new PDAnnotationText();
        postIt.setContents("Reviewer note");
        Annotation.ensureContents(postIt);
        assertEquals("Reviewer note", postIt.getContents());
    }

    @Test
    public void untaggedDocumentIsLeftAlone() throws IOException {
        try (PDDocument document = new PDDocument()) {
            PDPage page = new PDPage();
            document.addPage(page);
            PDAnnotationHighlight highlight = new PDAnnotationHighlight();
            page.setAnnotations(Arrays.asList(highlight));

            new Annotation().tagUntaggedMarkupAnnotations(document);

            assertEquals(-1, highlight.getStructParent());
        }
    }
}
