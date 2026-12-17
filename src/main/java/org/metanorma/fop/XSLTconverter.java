package org.metanorma.fop;

import java.io.*;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.Iterator;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.*;
import javax.xml.transform.stream.StreamResult;
import javax.xml.transform.stream.StreamSource;
import javax.xml.xpath.XPath;
import javax.xml.xpath.XPathConstants;
import javax.xml.xpath.XPathExpression;
import javax.xml.xpath.XPathFactory;

import static org.metanorma.Constants.DEBUG;
import static org.metanorma.Constants.ERROR_EXIT_CODE;
import static org.metanorma.fop.PDFGenerator.logger;
import static org.metanorma.fop.Util.getStreamFromResources;

import org.metanorma.Constants;
import org.metanorma.utils.LoggerHelper;
import org.w3c.dom.Document;
import org.w3c.dom.Node;
import org.xml.sax.SAXException;

/**
 *
 * @author Alexander Dyuzhev
 */
public class XSLTconverter {
    
    protected static final Logger logger = Logger.getLogger(LoggerHelper.LOGGER_NAME);
    
    //private Properties xslparams = new Properties();

    Document sourceXSLT;

    File tmpfileXSL;

    private Transformer transformerFO;
    
    private long startTime;
    
    public XSLTconverter(File fXSL) {
        
        TransformerFactory factoryFO = TransformerFactory.newInstance();
        try {
            sourceXSLT = getDocument(fXSL);
            transformerFO = factoryFO.newTransformer(new StreamSource(fXSL));
        } catch (TransformerConfigurationException ex) {
            ex.printStackTrace(System.err);
            System.exit(ERROR_EXIT_CODE);
        }
        // transformerFO.setOutputProperty(OutputKeys.ENCODING, "UTF-16"); // to fix issue with UTF-16 surrogate pairs
        transformerFO.setOutputProperty(OutputKeys.ENCODING, Constants.XML_ENCODING);
    }

    public XSLTconverter(File fXSL, File fXSLoverride, String preprocessXSLT, String outPath) {
        TransformerFactory factoryFO = TransformerFactory.newInstance();
        try {
            sourceXSLT = getDocument(fXSL);

            if (fXSLoverride != null || !preprocessXSLT.isEmpty()) {
				// content of fXSL file
                byte[] xslBytes = Files.readAllBytes(fXSL.toPath());
                String xsltString = new String(xslBytes, StandardCharsets.UTF_8);
                // DEBUG:
                /*System.out.println("Default charset: " + Charset.defaultCharset().displayName());
                System.out.println("file.encoding: " + System.getProperty("file.encoding"));
                System.out.println("xslBytes length=" + xslBytes.length);
                System.out.println("xsltString length=" + xsltString.length());
                System.out.println("source '" + fXSL.getAbsolutePath() + "':");
                System.out.println(xsltString);*/
                if (fXSLoverride != null) {
                    try {
                        // merge main XSL and override XSL by merge_override.xsl
                        Source mergeXSL = new StreamSource(getStreamFromResources(getClass().getClassLoader(), "merge_override.xsl"));
                        TransformerFactory factory = TransformerFactory.newInstance();
                        Transformer transformer = factory.newTransformer(mergeXSL);
                        transformer.setParameter("override_xsl", fXSLoverride.getAbsolutePath());
                        Source src = new StreamSource(new StringReader(xsltString));
                        StringWriter resultWriter = new StringWriter();
                        StreamResult sr = new StreamResult(resultWriter);
                        transformer.transform(src, sr);
                        xsltString = resultWriter.toString();
                        //DEBUG
                        //System.out.println("updated:");
                        //System.out.println(xsltString);
                    } catch (Exception ex) {
                        ex.printStackTrace(System.err);
                    }
                }

                if (!preprocessXSLT.isEmpty()) {
                    String xsltEnd = "</xsl:stylesheet>";
                    // add preprocess XSLT at the end of main XSLT
                    xsltString = xsltString.replace(xsltEnd, preprocessXSLT + xsltEnd);

                    // SystemId Unknown; Line #0; Column #0; Unknown error in XPath.
                    // SystemId Unknown; Line #10648; Column #30; java.lang.NullPointerException
                    //transformerFO = factoryFO.newTransformer(new StreamSource(new StringReader(xsltString)));
                }
                // save XSLT to the file
                String tmpXSL = outPath + ".xsl";

                /*BufferedWriter writer = new BufferedWriter(new FileWriter(tmpXSL));
                writer.write(xsltString);
                writer.close();*/
                try (BufferedWriter writer = new BufferedWriter(new OutputStreamWriter(new FileOutputStream(tmpXSL), StandardCharsets.UTF_8))) {
                    writer.write(xsltString);
                }

                tmpfileXSL = new File(tmpXSL);
                transformerFO = factoryFO.newTransformer(new StreamSource(tmpfileXSL));
                // read parameters/variables from the merged stylesheet so that
                // values supplied by an override XSLT (e.g. pdfa.xsl) take effect
                sourceXSLT = getDocument(tmpfileXSL);
            } else {
                transformerFO = factoryFO.newTransformer(new StreamSource(fXSL));
            }
        } catch (TransformerConfigurationException | IOException ex) {
            ex.printStackTrace(System.err);
            System.exit(ERROR_EXIT_CODE);
        }

        // transformerFO.setOutputProperty(OutputKeys.ENCODING, "UTF-16"); // to fix issue with UTF-16 surrogate pairs
        transformerFO.setOutputProperty(OutputKeys.ENCODING, Constants.XML_ENCODING);
    }

    public Transformer getTransformer ()
    {
        return transformerFO;
    }

    private Document getDocument (File file) {
        Document doc;
        try {
            DocumentBuilderFactory dbFactory = DocumentBuilderFactory.newInstance();
            DocumentBuilder dBuilder = dbFactory.newDocumentBuilder();
            InputStream xsltstream = new FileInputStream(file);
            doc = dBuilder.parse(xsltstream);
            return doc;
        }  catch (Exception ex) {
            ex.printStackTrace(System.err);
            System.exit(ERROR_EXIT_CODE);
        }
        return null;
    }
    
    public void setParams(Properties xslparams) {
        //this.xslparams = xslparams;
        Iterator xslparamsIterator = xslparams.keySet().iterator();
        while(xslparamsIterator.hasNext()){
            String name   = (String) xslparamsIterator.next();
            String value = xslparams.getProperty(name);
            
            transformerFO.setParameter(name, value);
        }
    }
    
    public void setParam(String name, Object value) {
        transformerFO.setParameter(name, value);
    }
    
    public Object getParam(String name) {
        return transformerFO.getParameter(name);
    }

    public void transform(SourceXMLDocument sourceXMLDocument) throws TransformerException {
        transform(sourceXMLDocument, true);
    }

    public void transform(SourceXMLDocument sourceXMLDocument, boolean isFinalTransform) throws TransformerException {

        String methodName = getClass().getSimpleName() + "." + (new Object(){}.getClass().getEnclosingMethod().getName());
        Profiler.addMethodCall(methodName);
        startTime = System.currentTimeMillis();

        //Setup input for XSLT transformation
        Source src = sourceXMLDocument.getStreamSource();
        
        //Util.OutputJaxpImplementationInfo();
            
        // Step 0. Convert XML to FO file with XSL
        StringWriter resultWriter = new StringWriter();
        StreamResult sr = new StreamResult(resultWriter);

        transformerFO.setParameter("final_transform", String.valueOf(isFinalTransform));
        //Start XSLT transformation and FO generating
        transformerFO.transform(src, sr);

        String xmlFO = resultWriter.toString();
        
        sourceXMLDocument.setXMLFO(xmlFO);

        Profiler.printProcessingTime(methodName, startTime);
        Profiler.removeMethodCall();
    }

    private String readValue(String xpath) {
        String value = "";
        try {
            XPath xPath = XPathFactory.newInstance().newXPath();
            XPathExpression query = xPath.compile(xpath);
            Node textElement = (Node)query.evaluate(sourceXSLT, XPathConstants.NODE);
            if(textElement != null) {
                value = textElement.getTextContent();
            }
        } catch (Exception ex) {
            logger.severe(ex.toString());
        }
        return value;
    }

    public boolean hasParamAddMathAsText() {
        String param_add_math_as_text = readValue("/*[local-name() = 'stylesheet']/*[local-name() = 'param'][@name = 'add_math_as_text']");
        return param_add_math_as_text.equalsIgnoreCase("true");
    }

    public boolean hasParamAddMathAsAttachment() {
        String param_add_math_as_attachment = readValue("/*[local-name() = 'stylesheet']/*[local-name() = 'param'][@name = 'add_math_as_attachment']");
        return param_add_math_as_attachment.equalsIgnoreCase("true");
    }

    public boolean isApplyAutolayoutAlgorithm() {
        String variable_isApplyAutolayoutAlgorithm = readValue("/*[local-name() = 'stylesheet']/*[local-name() = 'variable'][@name = 'isApplyAutolayoutAlgorithm_']");
        return variable_isApplyAutolayoutAlgorithm.trim().equalsIgnoreCase("true");
    }

    public boolean isIgnoreComplexScripts() {
        String variable_isIgnoreComplexScripts = readValue("/*[local-name() = 'stylesheet']/*[local-name() = 'variable'][@name = 'isIgnoreComplexScripts']");
        return variable_isIgnoreComplexScripts.trim().equalsIgnoreCase("true");
    }

    public void deleteTmpXSL() {
        if (tmpfileXSL != null) {
            try {
                Files.deleteIfExists(tmpfileXSL.toPath());
            } catch (IOException e) {
                e.printStackTrace(System.err);
            }
        }
    }

}
