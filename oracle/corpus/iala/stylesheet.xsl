<?xml version="1.0" encoding="UTF-8"?>
<!-- cover page --><xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:fo="http://www.w3.org/1999/XSL/Format" xmlns:mn="https://www.metanorma.org/ns/standoc" xmlns:mnx="https://www.metanorma.org/ns/xslt" xmlns:mathml="http://www.w3.org/1998/Math/MathML" xmlns:xalan="http://xml.apache.org/xalan" xmlns:fox="http://xmlgraphics.apache.org/fop/extensions" xmlns:java="http://xml.apache.org/xalan/java" xmlns:redirect="http://xml.apache.org/xalan/redirect" exclude-result-prefixes="java xalan" extension-element-prefixes="redirect" version="1.0">

	<xsl:output method="xml" encoding="UTF-8" indent="no"/>

	<xsl:key name="kfn" match="mn:fn[not(ancestor::*[self::mn:table or self::mn:figure or self::mn:localized-strings] and not(ancestor::mn:fmt-name))]" use="@reference"/>

	<xsl:key name="kid" match="*" use="@id"/>

	<xsl:variable name="debug">false</xsl:variable>

	
	<xsl:variable name="variables" select="xalan:nodeset($variables_)"/>

	<!-- Example:
		<item level="1" id="Foreword" display="true">Foreword</item>
		<item id="term-script" display="false">3.2</item>
	-->
	<xsl:variable name="contents_">
		<xsl:variable name="bundle" select="count(//mn:metanorma) &gt; 1"/>
		<xsl:for-each select="//mn:metanorma">
			<xsl:variable name="num"><xsl:number level="any" count="mn:metanorma"/></xsl:variable>
			<xsl:variable name="docidentifier"><xsl:value-of select="mn:bibdata/mn:docidentifier[@type = 'IHO']"/></xsl:variable>
			<xsl:variable name="docnumber_">
				<xsl:choose>
					<xsl:when test="ancestor::*[local-name() = 'doc-container'] and       (preceding::mn:metanorma/mn:bibdata/mn:docidentifier[@type = 'IHO'] = $docidentifier or       following::mn:metanorma/mn:bibdata/mn:docidentifier[@type = 'IHO'] = $docidentifier)">
						<xsl:variable name="doc_container_id" select="ancestor::*[local-name() = 'doc-container']/@id"/>
						<xsl:value-of select="ancestor::*[local-name() = 'metanorma-collection']//*[local-name() = 'entry'][@target = $doc_container_id]/*[local-name() = 'identifier']"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:value-of select="$docidentifier"/>
						<xsl:if test="normalize-space($docidentifier) = ''">
							<xsl:value-of select="mn:bibdata/mn:docidentifier[1]"/>
						</xsl:if>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>
			<xsl:variable name="docnumber" select="normalize-space($docnumber_)"/>
			<xsl:variable name="current_document">
				<xsl:copy-of select="."/>
			</xsl:variable>

			<xsl:for-each select="xalan:nodeset($current_document)"> <!-- <xsl:for-each select="."> -->
				<mnx:doc num="{$num}" firstpage_id="firstpage_id_{$num}" title-part="{$docnumber}" bundle="{$bundle}"> <!-- 'bundle' means several different documents (not language versions) in one xml -->
					<mnx:contents>
						<xsl:call-template name="processPrefaceSectionsDefault_Contents"/>
						<xsl:call-template name="processMainSectionsDefault_Contents"/>
						<xsl:apply-templates select="//mn:indexsect" mode="contents"/>

						<xsl:call-template name="processTablesFigures_Contents"/>
					</mnx:contents>
				</mnx:doc>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="contents" select="xalan:nodeset($contents_)"/>

	<xsl:template name="layout-master-set">
		<fo:layout-master-set>
			<!-- cover page -->
			<fo:simple-page-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="cover-page" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<xsl:variable name="cover-page-header-extent">
					<xsl:choose>
						<xsl:when test="$iala_is_annex">60</xsl:when>
						<xsl:otherwise>48</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:variable name="cover-page-footer-extent">
					<xsl:choose>
						<xsl:when test="$iala_is_standard or $iala_is_model_course">40</xsl:when>
						<xsl:when test="$iala_is_information_paper">105</xsl:when>
						<xsl:when test="$iala_is_report">44</xsl:when>
						<xsl:when test="$iala_is_manual">25</xsl:when>
						<xsl:otherwise>31</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:variable name="cover-page-start-extent">
					<xsl:choose>
						<xsl:when test="$iala_is_annex or $iala_is_information_paper">25</xsl:when>
						<xsl:otherwise>6</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:variable name="cover-page-end-extent">
					<xsl:choose>
						<xsl:when test="$iala_is_annex or $iala_is_information_paper">25</xsl:when>
						<xsl:otherwise>6</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<fo:region-body margin-top="{$cover-page-header-extent}mm" margin-bottom="{$cover-page-footer-extent}mm" margin-left="{$cover-page-start-extent}mm" margin-right="{$cover-page-end-extent}mm"/>
				<fo:region-before region-name="cover-page-header" extent="48mm"/>
				<fo:region-after region-name="cover-page-footer" extent="{$cover-page-footer-extent}mm"/>
				<fo:region-start extent="{$cover-page-start-extent}mm"/>
				<fo:region-end extent="{$cover-page-end-extent}mm"/>
			</fo:simple-page-master>

			<fo:simple-page-master master-name="first" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm"/>
				<fo:region-before region-name="header" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="odd" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm"/>
				<fo:region-before region-name="header-odd" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="odd-landscape" page-width="{$pageHeight}mm" page-height="{$pageWidth}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm"/>
				<fo:region-before region-name="header-odd" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="even" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight2}mm" margin-right="{$marginLeftRight1}mm"/>
				<fo:region-before region-name="header-even" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight2}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight1}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="even-landscape" page-width="{$pageHeight}mm" page-height="{$pageWidth}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight2}mm" margin-right="{$marginLeftRight1}mm"/>
				<fo:region-before region-name="header-even" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight2}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight1}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="blankpage" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight2}mm" margin-right="{$marginLeftRight1}mm"/>
				<fo:region-before region-name="header-blank" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight2}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight1}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="blankpage-landscape" page-width="{$pageHeight}mm" page-height="{$pageWidth}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight2}mm" margin-right="{$marginLeftRight1}mm"/>
				<fo:region-before region-name="header-blank" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight2}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight1}mm"/>
			</fo:simple-page-master>
			<!-- Preface pages -->
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="preface">
				<fo:repeatable-page-master-alternatives>
					<xsl:if test="$iala_is_rescirc">
						<fo:conditional-page-master-reference page-position="first" master-reference="page-first"/>
					</xsl:if>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="page"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="page"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="preface-landscape">
				<fo:repeatable-page-master-alternatives>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="page-landscape"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="page-landscape"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>
			<!-- Document pages -->
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="document">
				<fo:repeatable-page-master-alternatives>
					<xsl:if test="$iala_is_rescirc">
						<fo:conditional-page-master-reference page-position="first" master-reference="page-first"/>
					</xsl:if>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="page"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="page"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="document-portrait">
				<fo:repeatable-page-master-alternatives>
					<xsl:if test="$iala_is_rescirc">
						<fo:conditional-page-master-reference page-position="first" master-reference="page-first"/>
					</xsl:if>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="page"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="page"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="document-landscape">
				<fo:repeatable-page-master-alternatives>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="page-landscape"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="page-landscape"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>

			<!-- Index pages (two columns) -->
			<fo:simple-page-master master-name="index-odd" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm" xsl:use-attribute-sets="indexsect-region-body-style"/>
				<fo:region-before region-name="header-odd" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>
			<fo:simple-page-master master-name="index-even" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight2}mm" margin-right="{$marginLeftRight1}mm" xsl:use-attribute-sets="indexsect-region-body-style"/>
				<fo:region-before region-name="header-even" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight2}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight1}mm"/>
			</fo:simple-page-master>
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="index">
				<fo:repeatable-page-master-alternatives>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="page"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="page"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>
		
				
			<!-- Cover page -->
			
		
			<fo:simple-page-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="page" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm"/>
				<fo:region-before region-name="header" extent="{$marginTop}mm"/> 
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>
			
			<fo:simple-page-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="page-landscape" page-width="{$pageHeight}mm" page-height="{$pageWidth}mm">
				<fo:region-body margin-top="{$marginTop}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm"/>
				<fo:region-before region-name="header" extent="{$marginTop}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>

			<!-- first body page of the resolutions and circular letters: the
			     letterhead zone differs from the continuation pages (circular
			     letters ride the printed letterhead logo in a tall header
			     region, named header-first so the running header stays off
			     page 1) -->
			<fo:simple-page-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="page-first" page-width="{$pageWidth}mm" page-height="{$pageHeight}mm">
				<fo:region-body margin-top="{$marginTopFirst}mm" margin-bottom="{$marginBottom}mm" margin-left="{$marginLeftRight1}mm" margin-right="{$marginLeftRight2}mm"/>
				<fo:region-before region-name="{$iala_first_header_region}" extent="{$marginTopFirst}mm"/>
				<fo:region-after region-name="footer" extent="{$marginBottom}mm"/>
				<fo:region-start region-name="left-region" extent="{$marginLeftRight1}mm"/>
				<fo:region-end region-name="right-region" extent="{$marginLeftRight2}mm"/>
			</fo:simple-page-master>

			<!-- Preface pages -->
			
			
			<!-- Document pages -->
			
			
			<fo:page-sequence-master xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" master-name="document_ga_annex">
				<fo:repeatable-page-master-alternatives>
					<fo:conditional-page-master-reference odd-or-even="even" master-reference="even"/>
					<fo:conditional-page-master-reference odd-or-even="odd" master-reference="odd"/>
				</fo:repeatable-page-master-alternatives>
			</fo:page-sequence-master>
			
			
			
			
			
		</fo:layout-master-set>
	</xsl:template> <!-- END: layout-master-set -->

	<xsl:template match="/">

		<fo:root xml:lang="{$lang}">
			<xsl:variable name="root-style">
				<root-style xsl:use-attribute-sets="root-style"/>
			</xsl:variable>
			<xsl:call-template name="insertRootStyle">
				<xsl:with-param name="root-style" select="$root-style"/>
			</xsl:call-template>

			<xsl:call-template name="layout-master-set"/>

			<fo:declarations>
				<xsl:call-template name="addPDFUAmeta"/>
			</fo:declarations>

			<xsl:call-template name="addBookmarks">
				<xsl:with-param name="contents" select="$contents"/>
			</xsl:call-template>

			<xsl:variable name="updated_xml">
				<xsl:call-template name="updateXML"/>
			</xsl:variable>

			<xsl:if test="$debug = 'true'">
				<redirect:write file="updated_xml.xml">
					<xsl:copy-of select="$updated_xml"/>
				</redirect:write>
			</xsl:if>

			<!-- <xsl:for-each select="xalan:nodeset($updated_xml)/*"> -->
			<xsl:for-each select="xalan:nodeset($updated_xml)//mn:metanorma">
				<xsl:variable name="num"><xsl:number level="any" count="mn:metanorma"/></xsl:variable>

				<xsl:variable name="setVariable" select="java:org.metanorma.fop.global.Variables.setVariable('num', $num)"/>

				<xsl:variable name="current_document">
					<xsl:copy-of select="."/>
				</xsl:variable>

				<xsl:for-each select="xalan:nodeset($current_document)">

					<xsl:call-template name="cover-pages"/>

					<xsl:call-template name="inner-cover-page"/>

					<xsl:variable name="updated_xml_with_pages">
						<xsl:call-template name="processPrefaceAndMainSectionsIHO_items"/>
					</xsl:variable>

					<xsl:for-each select="xalan:nodeset($updated_xml_with_pages)"> <!-- set context to preface/sections -->

						<xsl:for-each select=".//mn:page_sequence[parent::mn:preface][normalize-space() != '' or .//mn:image or .//*[local-name() = 'svg']]">

							<!-- Preface Pages -->
							<fo:page-sequence xsl:use-attribute-sets="page-sequence-preface">
								<xsl:call-template name="refine_page-sequence-preface"/>

								<xsl:attribute name="master-reference">
									<xsl:text>preface</xsl:text>
									<xsl:call-template name="getPageSequenceOrientation"/>
								</xsl:attribute>

								<xsl:call-template name="insertFootnoteSeparatorCommon"/>
								<xsl:call-template name="insertHeaderFooter">
									<xsl:with-param name="font-weight">normal</xsl:with-param>
									<xsl:with-param name="orientation"><xsl:call-template name="getPageSequenceOrientation"/></xsl:with-param>
								</xsl:call-template>
								<fo:flow flow-name="xsl-region-body" role="SKIP">
									<!-- <xsl:if test="@type = 'toc'">
										<xsl:attribute name="role">SKIP</xsl:attribute>
									</xsl:if> -->

									<!-- <xsl:if test="position() = 1">
										<fo:block-container margin-left="-1.5mm" margin-right="-1mm">
											<fo:block-container margin-left="0mm" margin-right="0mm" border="0.5pt solid black" >
												<fo:block-container margin-top="6.5mm" margin-left="7.5mm" margin-right="8.5mm" margin-bottom="7.5mm">
													<fo:block-container margin="0">
														<fo:block text-align="justify">
															<xsl:apply-templates select="/mn:metanorma/mn:boilerplate/*[local-name() != 'feedback-statement']"/>
														</fo:block>
													</fo:block-container>
												</fo:block-container>
											</fo:block-container>
										</fo:block-container>
										<fo:block break-after="page"/>
									</xsl:if> -->

									<!-- Contents, Document History, ... except Foreword and Introduction -->
									<!-- <xsl:call-template name="processPrefaceSectionsDefault"/> -->
									<xsl:apply-templates select="*[not(self::mn:foreword) and not(self::mn:introduction)]"/>

								</fo:flow>
							</fo:page-sequence>
							<!-- End Preface Pages -->
							<!-- =========================== -->
							<!-- =========================== -->
						</xsl:for-each>

						<xsl:for-each select=".//mn:page_sequence[mn:foreword or mn:introduction][parent::mn:preface][normalize-space() != '' or .//mn:image or .//*[local-name() = 'svg']]">

							<!-- Preface Pages -->
							<fo:page-sequence xsl:use-attribute-sets="page-sequence-preface">
								<xsl:call-template name="refine_page-sequence-preface"/>

								<xsl:call-template name="insertFootnoteSeparatorCommon"/>
								<xsl:call-template name="insertHeaderFooter">
									<xsl:with-param name="font-weight">normal</xsl:with-param>
									<xsl:with-param name="orientation"><xsl:call-template name="getPageSequenceOrientation"/></xsl:with-param>
								</xsl:call-template>
								<fo:flow flow-name="xsl-region-body" role="SKIP">

									<!-- Foreword, Introduction -->
									<xsl:apply-templates select="*[self::mn:foreword or self::mn:introduction]"/>

								</fo:flow>
							</fo:page-sequence>
							<!-- End Preface Pages -->
							<!-- =========================== -->
							<!-- =========================== -->
						</xsl:for-each>

						<xsl:for-each select=".//mn:page_sequence[not(parent::mn:preface)][normalize-space() != '' or .//mn:image or .//*[local-name() = 'svg']]">

							<xsl:variable name="page_sequence_content">
								<xsl:apply-templates/>
							</xsl:variable>

							<xsl:if test="xalan:nodeset($page_sequence_content)/node()">

								<fo:page-sequence xsl:use-attribute-sets="page-sequence-main">
									<xsl:call-template name="refine_page-sequence-main"/>

									<xsl:call-template name="insertFootnoteSeparatorCommon"/>
									<xsl:call-template name="insertHeaderFooter">
										<xsl:with-param name="orientation"><xsl:call-template name="getPageSequenceOrientation"/></xsl:with-param>
									</xsl:call-template>
									<fo:flow flow-name="xsl-region-body" role="SKIP">
										<fo:block-container role="SKIP">

											<!-- <fo:block font-size="16pt" font-weight="bold" margin-bottom="18pt" role="H1"><xsl:value-of select="$title-en"/></fo:block> -->

											<!-- <xsl:apply-templates select="/*/*[local-name()='sections']/*[local-name()='clause'][@type='scope']" /> -->
											<!-- Normative references  -->
											<!-- <xsl:apply-templates select="/*/*[local-name()='bibliography']/*[local-name()='references'][@normative='true']" /> -->
											<!-- Terms and definitions -->
											<!-- <xsl:apply-templates select="/*/*[local-name()='sections']/*[local-name()='terms']" />
											<xsl:apply-templates select="/*/*[local-name()='sections']/*[local-name()='definitions']" />
											<xsl:apply-templates select="/*/*[local-name()='sections']/*[local-name() != 'terms' and local-name() != 'definitions' and not(@type='scope')]" /> -->

											<!-- <xsl:call-template name="processMainSectionsDefault"/> -->

											<!--<xsl:apply-templates /> -->
											<xsl:copy-of select="$page_sequence_content"/>

											<xsl:if test="$table_if = 'true'"><fo:block/></xsl:if>
										</fo:block-container>
									</fo:flow>
								</fo:page-sequence>
							</xsl:if>
					<!-- </xsl:if> -->
						</xsl:for-each>
					</xsl:for-each>
				</xsl:for-each>

					<!-- <xsl:if test="/mn:metanorma/mn:annex">
						<fo:page-sequence master-reference="document">
							<fo:static-content flow-name="xsl-footnote-separator">
								<fo:block>
									<fo:leader leader-pattern="rule" leader-length="30%"/>
								</fo:block>
							</fo:static-content>
							<xsl:call-template name="insertHeaderFooter"/>
							<fo:flow flow-name="xsl-region-body">
								<fo:block-container>								
									<xsl:apply-templates select="/*/*[local-name()='annex']" />
									
									<xsl:if test="$table_if = 'true'"><fo:block/></xsl:if>
								</fo:block-container>
							</fo:flow>
						</fo:page-sequence>
					</xsl:if> -->

					<!-- <xsl:if test="/*/*[local-name()='bibliography']/*[local-name()='references'][not(@normative='true')]">
						<fo:page-sequence master-reference="document">
							<fo:static-content flow-name="xsl-footnote-separator">
								<fo:block>
									<fo:leader leader-pattern="rule" leader-length="30%"/>
								</fo:block>
							</fo:static-content>
							<xsl:call-template name="insertHeaderFooter"/>
							<fo:flow flow-name="xsl-region-body">
								<fo:block-container>	 -->
									<!-- Bibliography -->
									<!-- <xsl:apply-templates select="/*/*[local-name()='bibliography']/*[local-name()='references'][not(@normative='true')]" />
									
									<xsl:if test="$table_if = 'true'"><fo:block/></xsl:if>
								</fo:block-container>
							</fo:flow>
						</fo:page-sequence>
					</xsl:if> -->

					<!-- =========================== -->
					<!-- End Document Pages -->
					<!-- =========================== -->
					<!-- =========================== -->
			</xsl:for-each>

			<xsl:call-template name="back-page"/>

		</fo:root>
	</xsl:template>

	<xsl:template name="cover-page">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="num"/>
		<!-- The information-paper leaflet cover: the published form is a
				plain title page - the doctype line, the subtitle, the title,
				the date, the IALA-AISM logo over the pre-2014 address block;
				no docidentifier, no URN and no banner block. -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_information_paper">
		<fo:page-sequence master-reference="cover-page" force-page-count="no-force" initial-page-number="1">
			<fo:static-content flow-name="cover-page-footer" role="SKIP">
				<fo:block-container font-size="11pt" text-align="center" role="SKIP" margin-top="3mm" margin-left="1.5mm">
					<xsl:call-template name="insertFooterText_var5"/>
				</fo:block-container>
			</fo:static-content>
			<fo:flow flow-name="xsl-region-body">
				<xsl:call-template name="insert_firstpage_id"><xsl:with-param name="num" select="$num"/></xsl:call-template>
				<fo:block text-align="center" font-size="25pt" font-weight="bold" margin-top="8mm" text-transform="uppercase" role="H1">
					<xsl:text>Information Paper</xsl:text>
				</fo:block>
				
				<xsl:variable name="subtitle" select="(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:cover-subtitle[1] | /mn:metanorma/mn:bibdata/mn:title[@type = 'subtitle'][normalize-space(@language) = '' or @language = 'en'][1])[1]"/>
				<xsl:if test="normalize-space($subtitle) != ''">
					<fo:block-container margin-left="26mm" margin-right="26mm" text-align="center" margin-top="8mm">
						<fo:block-container margin-left="0mm" margin-right="0mm">
							<fo:block text-align="center" font-weight="bold" font-size="20pt">
								<xsl:text>(</xsl:text><xsl:value-of select="normalize-space($subtitle)"/><xsl:text>)</xsl:text>
							</fo:block>
						</fo:block-container>
					</fo:block-container>
				</xsl:if>
				
				<fo:block text-align="center" font-size="21pt" font-weight="bold" margin-top="32mm" line-height="1.3" role="H2">
					<xsl:apply-templates select="/mn:metanorma/mn:bibdata/mn:title[@type = 'main' and (@language = 'en' or normalize-space(@language) = '')][1]/node()"/>
				</fo:block>
				<fo:block text-align="center" font-size="21pt" font-weight="bold" margin-top="16mm">
					<xsl:call-template name="convertDate">
						<xsl:with-param name="date" select="/mn:metanorma/mn:bibdata/mn:date[@type = 'published']/mn:on"/>
					</xsl:call-template>
				</fo:block>
				
			</fo:flow>
		</fo:page-sequence>
		</xsl:if>

		<!-- resolutions and circular letters carry no cover page: the
		     letterhead rides the first document page (see the rescirc
		     header templates below) -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="not($iala_is_rescirc) and not($iala_is_information_paper)">
		<fo:page-sequence master-reference="cover-page" force-page-count="no-force" initial-page-number="1" color="{$color_corporate_blue}">
			<!-- Logo -->
			<fo:static-content flow-name="cover-page-header" id="__internal_layout__coverpage_image_{$num}_{generate-id()}" role="SKIP">
				<fo:block text-align="center" margin-left="0.5mm" margin-top="3mm" font-size="0pt">
					<xsl:if test="$iala_is_annex">
						<xsl:attribute name="margin-left">-5mm</xsl:attribute>
						<xsl:attribute name="margin-top">11mm</xsl:attribute>
					</xsl:if>
					<fo:instream-foreign-object content-width="47mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
						<xsl:if test="$iala_is_annex">
							<xsl:attribute name="content-width">23.5mm</xsl:attribute>
						</xsl:if>
						<xsl:copy-of select="$IALA-Logo-full"/>
					</fo:instream-foreign-object>
				</fo:block>
			</fo:static-content>
			
			<xsl:if test="not($iala_is_annex)">
			<fo:static-content flow-name="cover-page-footer" role="SKIP">
				<fo:block-container border-top="1pt solid {$color_corporate_blue}" font-size="0pt" margin-left="2.5mm" margin-right="-3.5mm" role="SKIP">
					<xsl:if test="$iala_is_manual">
						<xsl:attribute name="border-top">none</xsl:attribute>
					</xsl:if>
				
					<fo:block role="SKIP"><fo:wrapper role="artifact"> </fo:wrapper></fo:block>
				</fo:block-container>
				<xsl:choose>
					<!-- Legacy brand (<= 2023): Saint Germain address block and the
						bilingual organization name of the former association -->
					<xsl:when test="$iala_is_model_course or (($iala_is_standard or $iala_is_recommendation) and $iala_era_legacy)">
						<fo:block-container margin-left="17mm" margin-top="6mm" font-size="8pt" line-height="1.21" role="SKIP">
							<xsl:if test="$iala_is_model_course">
								<xsl:attribute name="margin-top">11mm</xsl:attribute>
							</xsl:if>
							<fo:block-container margin-left="0mm" role="SKIP">
								<xsl:call-template name="insertFooterText_var2"/>
							</fo:block-container>
						</fo:block-container>
					</xsl:when>
					
					<!-- Report -->
					<xsl:when test="$iala_is_report or $iala_is_manual">
						<fo:block-container margin-left="2mm" margin-top="4mm" font-size="8pt" line-height="1.21" role="SKIP">
							<xsl:if test="$iala_is_manual">
								<xsl:attribute name="margin-top">1mm</xsl:attribute>
							</xsl:if>
							<fo:block-container margin-left="0mm" role="SKIP">
								<xsl:call-template name="insertFooterText_var3"/>
							</fo:block-container>
						</fo:block-container>
					</xsl:when>
					
					<!-- Transitional brand (2024-2025): legacy address block with the
						new organization name and iala.int -->
					<xsl:when test="($iala_is_standard or $iala_is_recommendation) and $iala_era_transitional">
						<fo:block-container margin-left="17mm" margin-top="6mm" line-height="1.21" role="SKIP">
							<fo:block-container margin-left="0mm" role="SKIP" color="black">
								<xsl:call-template name="insertFooterText_var1">
									<xsl:with-param name="font-size">8</xsl:with-param>
									<xsl:with-param name="link_text-decoration">underline</xsl:with-param>
								</xsl:call-template>
							</fo:block-container>
						</fo:block-container>
					</xsl:when>
					<xsl:otherwise>
						<!-- <fo:block text-align="center" font-size="10pt" role="SKIP">
							<fo:block margin-top="9mm" font-weight="bold">
								<xsl:value-of select="/mn:metanorma/mn:bibdata/mn:contributor[mn:role/@type = 'publisher']/mn:organization/mn:name"/>
							</fo:block>
							<fo:block>
								<fo:basic-link external-destination="http://www.iala.int" fox:alt-text="www.iala.int">www.iala.int</fo:basic-link>
							</fo:block>
						</fo:block> -->
						
						<!-- insert PDF with the text in 'Avenir Next LT Pro' font:
							International Organization for Marine Aids to Navigation
							www.iala.int -->
						<fo:block margin-top="9mm" margin-left="-2mm" text-align="center" font-size="0pt" role="SKIP">
							<fo:external-graphic src="{translate(normalize-space($image-cover-page-bottom-text),' ', '')}" fox:placement="Block">
								<xsl:call-template name="addAltText">
									<xsl:with-param name="name">www.iala.int</xsl:with-param>
								</xsl:call-template>
							</fo:external-graphic>
						</fo:block>
					</xsl:otherwise>
				</xsl:choose>
			</fo:static-content>
			</xsl:if>
			
			<fo:flow flow-name="xsl-region-body">
				<xsl:call-template name="insert_firstpage_id"><xsl:with-param name="num" select="$num"/></xsl:call-template>
				
				<xsl:if test="$iala_is_annex">
					<fo:block font-size="26pt" role="SKIP">
						<fo:block margin-bottom="14pt">
							<xsl:call-template name="getVariable"><xsl:with-param name="variable">docidentifier</xsl:with-param></xsl:call-template>
						</fo:block>
						<fo:block margin-bottom="48pt">
							<xsl:value-of select="normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:service)"/>
							<xsl:if test="$iala_title_en != ''">:</xsl:if>
						</fo:block>
						<fo:block border-bottom="0.5pt solid rgb(172, 218, 240)">
							<xsl:value-of select="$iala_title_en"/>
						</fo:block>
					</fo:block>
				</xsl:if>
				
				<xsl:if test="not($iala_is_annex)">
				<!-- yellow arc -->
				<fo:block font-size="0pt" margin-bottom="-0.8mm">
					<fo:instream-foreign-object content-width="197mm" content-height="2.75mm" scaling="non-uniform" fox:alt-text="Image Arc" fox:placement="Block">
						<svg xmlns="http://www.w3.org/2000/svg" x="0px" y="0px" viewBox="0 0 80 40" style="enable-background:new 0 0 80 40;">
							<path d="M0,40C0,17.9,17.9,0,40,0s40,17.9,40,40" fill="{$color_corporate_yellow}"/>
						</svg>
					</fo:instream-foreign-object>
				</fo:block>
				
				<!-- Example: GUIDELINE -->
				<fo:block-container height="52mm" color="white" display-align="center">
					<xsl:if test="$iala_is_manual">
						<xsl:attribute name="height">45mm</xsl:attribute>
					</xsl:if>
					<xsl:variable name="doctype"><xsl:call-template name="getVariable"><xsl:with-param name="variable">doctype</xsl:with-param></xsl:call-template></xsl:variable>
					<xsl:attribute name="background-color">
						<xsl:choose>
							<!-- Recommendations carry base doctype 'standard', so the
								light-blue branch keys on the IALA doctype, not the base one -->
							<xsl:when test="$iala_is_recommendation"><xsl:value-of select="$color_primary_recommendation_50"/></xsl:when>
							<xsl:when test="$iala_is_model_course"><xsl:value-of select="$color_primary_model_course"/></xsl:when>
							<xsl:when test="$iala_is_standard or $doctype = 'standard'"><xsl:value-of select="$color_corporate_blue"/></xsl:when>
							<xsl:when test="$iala_is_report"><xsl:value-of select="$color_primary"/></xsl:when>
							
							<!-- default, for doctype 'guideline' -->
							<xsl:otherwise><xsl:value-of select="$color_corporate_light_blue"/></xsl:otherwise>
						</xsl:choose>
					</xsl:attribute>


					<fo:block font-size="25pt" font-weight="bold" margin-left="17mm" margin-right="17mm" margin-top="4pt" text-transform="uppercase" line-height="1">
						<xsl:if test="$iala_is_manual">
							<xsl:attribute name="margin-left">15mm</xsl:attribute>
							<xsl:attribute name="margin-right">15mm</xsl:attribute>
							<xsl:attribute name="text-align">center</xsl:attribute>
							<xsl:attribute name="font-weight">normal</xsl:attribute>
							<xsl:attribute name="text-transform">none</xsl:attribute>
							<xsl:call-template name="recursiveSmallCaps">
								<xsl:with-param name="text" select="$iala_title_en"/>
								<xsl:with-param name="ratio">0.8</xsl:with-param>
							</xsl:call-template>
						</xsl:if>
					
						<!-- Publications dated before 2026 read "IALA STANDARD" /
							"IALA GUIDELINE" / "IALA MODEL COURSE" on the banner -->
						<xsl:if test="$iala_iala_prefix">
							<xsl:text>IALA </xsl:text>
						</xsl:if>
						<xsl:if test="not($iala_is_report or $iala_is_manual)">
							<xsl:call-template name="getVariable"><xsl:with-param name="variable">doctype_full</xsl:with-param></xsl:call-template>
						</xsl:if>
						<xsl:if test="$iala_is_report">
							<xsl:value-of select="$iala_title_en"/>
						</xsl:if>
						
						<xsl:if test="$iala_is_manual">
							<xsl:value-of select="$linebreak"/>
							<fo:inline font-size="14pt" font-weight="bold">
								<xsl:call-template name="getVariable"><xsl:with-param name="variable">date</xsl:with-param></xsl:call-template>
							</fo:inline>
						</xsl:if>
						
						<!-- Published recommendations print the recital qualifier as the
							second banner line, in the case the document prints -->
						<xsl:if test="$iala_is_recommendation and $iala_normativity != ''">
							<xsl:value-of select="$linebreak"/>
							<fo:inline text-transform="none"><xsl:value-of select="$iala_normativity"/></fo:inline>
						</xsl:if>
					</fo:block>
				</fo:block-container>
				
				<fo:block-container height="10mm" role="SKIP">
					<xsl:if test="$iala_is_manual">
						<xsl:attribute name="height">3mm</xsl:attribute>
					</xsl:if>
					<fo:block role="SKIP" font-size="1pt"><fo:wrapper role="artifact"> </fo:wrapper></fo:block>
				</fo:block-container>
				</xsl:if>
				
				<xsl:if test="$iala_is_manual">
					<fo:block font-size="0pt">
						<xsl:variable name="image">
							<xsl:for-each select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:coverpage-image/mn:image[1]">
								<xsl:copy>
									<xsl:copy-of select="@*"/>
									<xsl:attribute name="width">198mm</xsl:attribute>
									<xsl:copy-of select="node()"/>
								</xsl:copy>
							</xsl:for-each>
						</xsl:variable>
						<!-- <xsl:apply-templates select="xalan:nodeset($image)/node()"/> -->
						<xsl:for-each select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:coverpage-image/mn:image[1]">
							<xsl:call-template name="insertPageImage">
								<xsl:with-param name="bitmap_width">198</xsl:with-param>
							</xsl:call-template>
						</xsl:for-each>
					</fo:block>
					
					<fo:block-container absolute-position="fixed" left="16mm" top="125mm" height="144mm" width="180mm" color="white" role="SKIP" display-align="center">
						<fo:block role="SKIP" font-size="12pt">
							<xsl:apply-templates select="/mn:metanorma/mn:preface/mn:clause[mn:fmt-title[normalize-space() = 'Abstract']]/node()[not(self::mn:fmt-title)]"/>
						</fo:block>
					</fo:block-container>
					
				</xsl:if>
				
				<xsl:if test="not($iala_is_manual)">
					<fo:block-container margin-left="17mm" margin-right="55mm">
						<xsl:if test="$iala_is_recommendation">
							<xsl:attribute name="margin-right">17mm</xsl:attribute>
						</xsl:if>
						<xsl:if test="$iala_is_model_course">
							<xsl:attribute name="margin-right">10mm</xsl:attribute>
						</xsl:if>
						<xsl:if test="$iala_is_report or $iala_is_annex">
							<xsl:attribute name="margin-left">0mm</xsl:attribute>
							<xsl:attribute name="margin-right">0mm</xsl:attribute>
						</xsl:if>
						<fo:block-container margin-left="0mm" margin-right="0mm">
							<fo:table table-layout="fixed" width="100%" role="SKIP">
								<fo:table-body role="SKIP">
									<fo:table-row role="SKIP" height="100mm">
										<xsl:if test="$iala_is_annex">
											<xsl:attribute name="height">93mm</xsl:attribute>
										</xsl:if>
										<fo:table-cell role="SKIP" font-size="25pt" text-transform="uppercase" line-height="1.07">
											<fo:block role="SKIP">
												<xsl:if test="not($iala_is_report or $iala_is_annex)">
													<fo:block>
														<xsl:if test="$iala_is_standard or $iala_is_model_course">
															<xsl:attribute name="margin-bottom">3mm</xsl:attribute>
														</xsl:if>
														<!-- Example: G1199 -->
														<xsl:call-template name="getVariable"><xsl:with-param name="variable">docidentifier</xsl:with-param></xsl:call-template>
													</fo:block>
													<!-- Example: VTS DIGITAL COMMUNICATIONS -->
													<xsl:call-template name="insert_title"/>
												</xsl:if>
												
												<xsl:if test="$iala_is_model_course">
													<xsl:variable name="subtitle" select="normalize-space((/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:cover-subtitle[1] | /mn:metanorma/mn:bibdata/mn:title[@type = 'subtitle'][normalize-space(@language) = '' or @language = 'en'][1])[1])"/>
													<xsl:if test="$subtitle != ''">
														<fo:block margin-top="3mm">
															<xsl:value-of select="$subtitle"/>
														</fo:block>
													</xsl:if>
												</xsl:if>
												
												<xsl:if test="$iala_is_report">
													<fo:block text-align="center">
														<xsl:apply-templates select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:coverpage-image/mn:image"/>
														<fo:block font-size="28pt" font-weight="bold" margin-top="12mm" margin-bottom="1mm">
															<xsl:apply-templates select="/mn:metanorma/mn:preface/mn:clause[@type = 'report-title']/mn:fmt-title/node()"/>
														</fo:block>
														<fo:block font-family="Times New Roman" font-size="22pt" font-weight="bold" line-height="1.43" text-transform="none">
															<xsl:apply-templates select="/mn:metanorma/mn:preface/mn:clause[@type = 'report-title']/mn:p/node()"/>
														</fo:block>
													</fo:block>
												</xsl:if>
											</fo:block>
										</fo:table-cell>
									</fo:table-row>
									<fo:table-row role="SKIP" height="41mm" display-align="after">
										<fo:table-cell role="SKIP" font-weight="bold" padding-left="1mm">
											<xsl:if test="not($iala_is_report)">
												<fo:block font-size="25pt" line-height="1.08">
													<!-- Example: Edition 1.0 -->
													<xsl:call-template name="getVariable"><xsl:with-param name="variable">edition</xsl:with-param></xsl:call-template>
												</fo:block>
												<fo:block font-size="14pt">
													<xsl:if test="$iala_is_annex">
														<xsl:attribute name="margin-top">6pt</xsl:attribute>
													</xsl:if>
													<xsl:call-template name="getVariable"><xsl:with-param name="variable">date</xsl:with-param></xsl:call-template>
												</fo:block>
												<fo:block font-size="14pt" margin-top="12pt" text-transform="lowercase">
													<xsl:if test="$iala_is_annex">
														<xsl:attribute name="margin-top">16pt</xsl:attribute>
														<xsl:attribute name="font-size">11pt</xsl:attribute>
													</xsl:if>
													<xsl:if test="$iala_is_standard">
														<xsl:attribute name="margin-bottom">10mm</xsl:attribute>
													</xsl:if>
													<xsl:call-template name="getVariable"><xsl:with-param name="variable">urn</xsl:with-param></xsl:call-template>
												</fo:block>
											</xsl:if>
											
											<xsl:if test="$iala_is_report">
												<fo:table table-layout="fixed" width="100%" role="SKIP" font-size="11pt" line-height="1.2">
													<fo:table-body role="SKIP">
														<fo:table-row role="SKIP">
															<fo:table-cell role="SKIP">
																<fo:block>
																	<xsl:for-each select="/mn:metanorma/mn:bibdata/mn:contributor[mn:role/@type = 'author']">
																		<fo:block margin-left="1mm"><xsl:value-of select="normalize-space(mn:person//mn:completename)"/></fo:block>
																		<fo:block margin-left="1mm" font-weight="normal"><xsl:value-of select="normalize-space(mn:role)"/></fo:block>
																	</xsl:for-each>
																</fo:block>
															</fo:table-cell>
															<fo:table-cell role="SKIP" text-align="right" display-align="before">
																<fo:block margin-right="10mm">
																	<xsl:call-template name="rescirc_date"/>
																</fo:block>
															</fo:table-cell>
														</fo:table-row>
													</fo:table-body>
												</fo:table>
											</xsl:if>
										</fo:table-cell>
									</fo:table-row>
								</fo:table-body>
							</fo:table>
						</fo:block-container>
					</fo:block-container>
				</xsl:if>
			</fo:flow>
		</fo:page-sequence>
		</xsl:if>

		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_report">
			<!-- Published IALA reports carry a blank verso after the cover;
					the page still carries the running header and footer. -->
			<fo:page-sequence master-reference="page" force-page-count="no-force">
				<xsl:call-template name="insertHeaderFooter"/>
				<fo:flow flow-name="xsl-region-body">
					<fo:block-container height="100%" display-align="center">
						<fo:block text-align="center">
							<fo:external-graphic src="{translate(normalize-space($Image-Blank-Page-Watermark),' ', '')}" content-width="102mm" fox:placement="Block" fox:alt-text="Blank page watermark"/>
						</fo:block>
					</fo:block-container>
				</fo:flow>
			</fo:page-sequence>
		</xsl:if>
	</xsl:template>

	<xsl:template name="inner-cover-page">
		<!-- ============ THE GENERAL ASSEMBLY approval page ============ -->
		<!-- Legacy-era standards open with the General Assembly recitals,
			printed between the cover and the contents. When the source
			encodes the page as a real recitals clause it prints verbatim;
			the fallback renders the house boilerplate with only the APPROVES
			line document specific (docnumber + title from bibdata). The page
			carries no header or footer in the published PDF. -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_standard"> <!--  and $iala_era_old -->
			<fo:page-sequence master-reference="page" format="1" force-page-count="no-force">
				<fo:flow flow-name="xsl-region-body">
					<fo:block-container margin-left="7mm" margin-right="9.5mm">
						<fo:block-container margin-left="0mm" margin-right="0mm">
							<xsl:choose>
								<xsl:when test="/mn:metanorma/mn:preface/mn:clause[@type = 'recitals'] | /mn:metanorma/mn:sections/mn:clause[@type = 'recitals']">
									<xsl:apply-templates select="(/mn:metanorma/mn:preface/mn:clause[@type = 'recitals'] | /mn:metanorma/mn:sections/mn:clause[@type = 'recitals'])[1]/node()"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:variable name="clause_general_assembly_default">
										<mn:clause type="recitals">
											<mn:fmt-title depth="1" id="_clause_general_assembly_default_title">The General Assembly</mn:fmt-title>
											<mn:p><mn:strong>BEARING IN MIND</mn:strong> the provisions of the United Nations Convention on the Law of the Sea (UNCLOS) and the International Convention for the Safety of Life at Sea (SOLAS),</mn:p>
											<mn:p><mn:strong>RECOGNIZING</mn:strong> that the aim of IALA is to foster the safe, economic and efficient movement of vessels, through improvement and harmonization of Marine Aids to Navigation world-wide,</mn:p>
											<mn:p><mn:strong>RECALLING</mn:strong> article 7 of the IALA Constitution regarding the authority, duties and functions of the General Assembly,</mn:p>
											<mn:p><mn:strong>RECALLING ALSO</mn:strong> that a goal of the work of IALA is that Marine Aids to Navigation are developed and harmonized through international cooperation and the provision of standards as described in the Strategic Vision,</mn:p>
											<mn:p><mn:strong>HAVING CONSIDERED</mn:strong> the advice of the Council provided to General Assembly at its 13th Session,</mn:p>
											<mn:p><mn:strong>APPROVES</mn:strong> the IALA Standard <xsl:value-of select="normalize-space(/mn:metanorma/mn:bibdata/mn:docnumber)"/> <xsl:apply-templates select="/mn:metanorma/mn:bibdata/mn:title[@type = 'main']/node()"/>, and</mn:p>
											<mn:p><mn:strong>INVITES</mn:strong> members and Marine Aids to Navigation authorities world-wide to undertake to implement the provisions of the Standard.</mn:p>
										</mn:clause>
									</xsl:variable>
									<xsl:apply-templates select="xalan:nodeset($clause_general_assembly_default)/mn:clause/node()"/>
								</xsl:otherwise>
							</xsl:choose>
						</fo:block-container>
					</fo:block-container>
				</fo:flow>
			</fo:page-sequence>
		</xsl:if>

		<!-- ============ DOCUMENT REVISION page ============ -->
		<!-- Recommendations open with the DOCUMENT REVISION page (no contents
			page in the published PDF; the contents clause is dropped for them
			in update_xml_step1 below). When the source carries a real revision
			clause it renders from the sections flow (first clause, first page
			after the cover) through the revision-clause template below; this
			synthetic placeholder only fills the slot when no rows are
			encoded. -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_recommendation and not(/mn:metanorma/mn:sections/mn:clause[@type = 'revision'] | /mn:metanorma/mn:preface/mn:clause[@type = 'revision'])">
			<fo:page-sequence master-reference="page" format="1" force-page-count="no-force">
				<xsl:call-template name="insertHeaderFooter"/>
				<fo:flow flow-name="xsl-region-body">
					<xsl:variable name="synth_revision_table_">
						<xsl:call-template name="make_document_revision_clause">
							<xsl:with-param name="populate_row">false</xsl:with-param>
						</xsl:call-template>
					</xsl:variable>
					<xsl:variable name="synth_revision_table">
						<xsl:apply-templates select="xalan:nodeset($synth_revision_table_)/mn:clause" mode="update_xml_step1"/>
					</xsl:variable>
					<xsl:apply-templates select="xalan:nodeset($synth_revision_table)/mn:clause"/>
				</fo:flow>
			</fo:page-sequence>
		</xsl:if>
	</xsl:template> <!-- inner-cover-page -->

	<xsl:template name="back-page">
	</xsl:template>

	<xsl:template name="insertListOf_Title">
		<xsl:param name="title"/>
		<fo:block xsl:use-attribute-sets="toc-listof-title-style">
			<xsl:call-template name="refine_toc-listof-title-style"/>
			<xsl:value-of select="$title"/>
		</fo:block>
	</xsl:template>

	<xsl:template name="insertListOf_Item">
		<fo:block xsl:use-attribute-sets="toc-listof-item-style">
			<xsl:call-template name="refine_toc-listof-item-style"/>
			<fo:wrapper role="Reference">
				<fo:basic-link internal-destination="{@id}">
					<xsl:call-template name="setAltText">
						<xsl:with-param name="value" select="@alt-text"/>
					</xsl:call-template>
					<xsl:variable name="item">
						<!-- mnx:table/mn:fmt-name, mnx:figure/mn:fmt-name, mnx:example/mn:fmt-name -->
						<xsl:apply-templates select="mn:fmt-name" mode="contents_item"/>
					</xsl:variable>
					<xsl:apply-templates select="xalan:nodeset($item)/node()"/>
					<fo:inline keep-together.within-line="always" role="SKIP">
						<fo:leader xsl:use-attribute-sets="toc-leader-style"><xsl:call-template name="refine_toc-leader-style"/></fo:leader>
						<fo:inline role="SKIP"><fo:page-number-citation ref-id="{@id}" role="SKIP"/></fo:inline>
					</fo:inline>
				</fo:basic-link>
			</fo:wrapper>
		</fo:block>
	</xsl:template>

	<xsl:template name="processPrefaceAndMainSectionsIHO_items">

		<xsl:variable name="updated_xml_step_move_pagebreak">
			<xsl:element name="{$root_element}" namespace="{$namespace_full}">
				<xsl:call-template name="copyCommonElements"/>
				<xsl:call-template name="insertPrefaceSectionsPageSequences"/>

				<!-- <xsl:call-template name="insertMainSectionsPageSequences"/> -->

				<xsl:call-template name="insertSectionsInPageSequence"/>
				<xsl:call-template name="insertAnnexInSeparatePageSequences"/>
				<xsl:call-template name="insertBibliographyInSeparatePageSequences"/>
				<xsl:call-template name="insertIndexInSeparatePageSequences"/>

			</xsl:element>
		</xsl:variable>

		<xsl:variable name="updated_xml_step_move_pagebreak_filename" select="concat($output_path,'_main_', java:getTime(java:java.util.Date.new()), '.xml')"/>

		<redirect:write file="{$updated_xml_step_move_pagebreak_filename}">
			<xsl:copy-of select="$updated_xml_step_move_pagebreak"/>
		</redirect:write>

		<xsl:copy-of select="document($updated_xml_step_move_pagebreak_filename)"/>

		<xsl:if test="$debug = 'true'">
			<redirect:write file="page_sequence_preface_and_main.xml">
				<xsl:copy-of select="$updated_xml_step_move_pagebreak"/>
			</redirect:write>
		</xsl:if>

		<xsl:call-template name="deleteFile">
			<xsl:with-param name="filepath" select="$updated_xml_step_move_pagebreak_filename"/>
		</xsl:call-template>
	</xsl:template>

	<xsl:template match="mn:preface//mn:clause[@type = 'toc']" name="toc" priority="4">
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_report">
			<fo:block break-before="page" font-size="1pt" role="SKIP"/>
		</xsl:if>
		
		<!-- Table of Contents -->
		<fo:block xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" xsl:use-attribute-sets="toc-container-style">
			<xsl:call-template name="refine_toc-container-style"/>
			<xsl:call-template name="addTagElementT"/>
		
			<fo:table role="SKIP" table-layout="fixed" width="100%">
				<fo:table-column column-width="100%"/>
				<!-- repeat CONTENTS on each page -->
				<fo:table-header role="SKIP">
					<fo:table-row role="SKIP" height="33mm" display-align="after">
						<fo:table-cell role="SKIP" text-align="left">
							<fo:block role="SKIP">
								<xsl:apply-templates select="mn:fmt-title"/>
							</fo:block>
						</fo:table-cell>
					</fo:table-row>
				</fo:table-header>
				<fo:table-body role="SKIP">
					<fo:table-row role="SKIP">
						<fo:table-cell role="SKIP" text-align="left">
							<xsl:apply-templates select="node()[not(self::mn:fmt-title)]"/>
							
							<xsl:if test="count(*) = 1 and mn:fmt-title"> <!-- if there isn't user ToC -->
								
								<fo:block-container margin-right="8mm" role="SKIP">
									<fo:block-container margin-right="0mm" role="SKIP">
										<fo:block role="SKIP" xsl:use-attribute-sets="toc-style">
											<xsl:call-template name="refine_toc-style"/>
										
											<fo:block role="TOC">
												<xsl:apply-templates select="$contents/mnx:doc[@num = $num]/mnx:contents/mnx:item[@display = 'true']">
													<xsl:with-param name="num" select="$num"/>
												</xsl:apply-templates>
											</fo:block>
											
											<xsl:call-template name="insertListsOf">
												<xsl:with-param name="num" select="$num"/>
											</xsl:call-template>
										</fo:block>
									</fo:block-container>
								</fo:block-container>
							</xsl:if>
						</fo:table-cell>
					</fo:table-row>
				</fo:table-body>
			</fo:table>
		</fo:block>
	</xsl:template>

	<xsl:template name="insertListsOf">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="num"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="tables" select="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:tables/mnx:table[normalize-space(mn:fmt-name) != '']"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="figures" select="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:figures/mnx:figure[normalize-space(mn:fmt-name) != '']"/>
		<xsl:choose xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns">
			<xsl:when test="$iala_is_manual">
				<xsl:if test="$tables or $figures">
					<fo:block xsl:use-attribute-sets="toc-listof-title-style">
						<xsl:call-template name="refine_toc-listof-title-style"/>
						<xsl:text>LIST OF TABLES AND FIGURES</xsl:text>
					</fo:block>
					<fo:block role="TOC">
						<xsl:for-each select="$tables">
							<xsl:call-template name="insertListOf_Item"/>
							<xsl:if test="position() = last()">
								<fo:block role="SKIP"><fo:wrapper role="artifact"> </fo:wrapper></fo:block>
							</xsl:if>
						</xsl:for-each>
						<xsl:for-each select="$figures">
							<xsl:call-template name="insertListOf_Item"/>
						</xsl:for-each>
					</fo:block>
				</xsl:if>
			</xsl:when>
			<xsl:when test="$iala_is_report">
				<xsl:if test="$figures">
					<fo:block break-before="page" font-size="1pt" role="SKIP"/>
					<xsl:call-template name="insertListOfFigures">
						<xsl:with-param name="num" select="$num"/>
					</xsl:call-template>
				</xsl:if>
				<xsl:if test="$tables">
					<xsl:call-template name="insertListOfTables">
						<xsl:with-param name="num" select="$num"/>
					</xsl:call-template>
				</xsl:if>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="insertListOfTables">
					<xsl:with-param name="num" select="$num"/>
				</xsl:call-template>
				<xsl:call-template name="insertListOfFigures">
					<xsl:with-param name="num" select="$num"/>
				</xsl:call-template>
				<xsl:call-template name="insertListOfExamples">
					<xsl:with-param name="num" select="$num"/>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertListOfTables">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="num"/>
		<!-- List of Tables -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:tables/mnx:table[not(@root = 'annex')]">
			<xsl:call-template name="insertListOf_Title">
				<xsl:with-param name="title" select="$toc_title_lists/mnx:doc[@num = $num]/mnx:title-list-tables"/>
			</xsl:call-template>
			<fo:block role="TOC">
				<xsl:for-each select="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:tables/mnx:table[not(@root = 'annex')]">
					<xsl:call-template name="insertListOf_Item"/>
				</xsl:for-each>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<xsl:template name="insertListOfFigures">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="num"/>
		<!-- List of Figures -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:figures/mnx:figure[not(@root = 'annex')]">
			<xsl:call-template name="insertListOf_Title">
				<xsl:with-param name="title" select="$toc_title_lists/mnx:doc[@num = $num]/mnx:title-list-figures"/>
			</xsl:call-template>
			<fo:block role="TOC">
				<xsl:for-each select="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:figures/mnx:figure[not(@root = 'annex')]">
					<xsl:call-template name="insertListOf_Item"/>
				</xsl:for-each>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<xsl:template name="insertListOfExamples">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="num"/>
		<!-- List of Examples -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:examples/mnx:example[not(@root = 'annex')]">
			<xsl:call-template name="insertListOf_Title">
				<xsl:with-param name="title" select="$toc_title_lists/mnx:doc[@num = $num]/mnx:title-list-examples"/>
			</xsl:call-template>
			<fo:block role="TOC">
				<xsl:for-each select="$contents/mnx:doc[@num = $num]/mnx:contents//mnx:examples/mnx:example[not(@root = 'annex')]">
					<xsl:call-template name="insertListOf_Item"/>
				</xsl:for-each>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:preface//mn:clause[@type = 'toc']/mn:fmt-title" priority="3">
		<fo:block xsl:use-attribute-sets="toc-title-style">
			<xsl:call-template name="refine_toc-title-style"/>
			<fo:block-container width="18.3mm" border-bottom="1.25pt solid black" role="SKIP">
				<fo:block line-height="75%" role="SKIP">
					<!-- <xsl:call-template name="getLocalizedString">
						<xsl:with-param name="key">table_of_contents</xsl:with-param>
					</xsl:call-template> -->
					<xsl:apply-templates/>
				</fo:block>
			</fo:block-container>
		</fo:block>
	</xsl:template>

	<xsl:template match="mnx:contents//mnx:item[@display = 'true']">
		<xsl:variable name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
		<fo:block role="TOCI">
			<fo:list-block xsl:use-attribute-sets="toc-item-block-style" role="SKIP">

				<xsl:call-template name="refine_toc-item-block-style"/>

				<fo:list-item role="SKIP">
					<fo:list-item-label end-indent="label-end()">
						<fo:block id="__internal_layout__toc_sectionnum_{$num}_{generate-id()}" role="SKIP">
							<xsl:if test="@section != '' and not(@type = 'annex')"> <!-- output below   -->
								<xsl:value-of select="@section"/>
							</xsl:if>
						</fo:block>
					</fo:list-item-label>
					<fo:list-item-body start-indent="body-start()" role="SKIP">
						<fo:block xsl:use-attribute-sets="toc-item-style" role="Reference">
							<xsl:call-template name="refine_toc-item-style"/>
							<xsl:variable name="alt_text"><xsl:apply-templates select="mnx:title" mode="bookmarks"/></xsl:variable>
							<fo:basic-link internal-destination="{@id}" fox:alt-text="{$alt_text}">
								<xsl:apply-templates select="mnx:title"/>
								<fo:inline keep-together.within-line="always" role="SKIP">
									<fo:leader xsl:use-attribute-sets="toc-leader-style"><xsl:call-template name="refine_toc-leader-style"/></fo:leader>
									<fo:inline role="SKIP"><fo:page-number-citation ref-id="{@id}" role="SKIP"/></fo:inline>
								</fo:inline>
							</fo:basic-link>
						</fo:block>
					</fo:list-item-body>
				</fo:list-item>
			</fo:list-block>

			<xsl:if test="mnx:item[@display = 'true']">
				<fo:block role="TOC">
					<xsl:apply-templates select="mnx:item[@display = 'true']"/>
				</fo:block>
			</xsl:if>
		</fo:block>
	</xsl:template>

	<!-- ============================= -->
	<!-- CONTENTS                                       -->
	<!-- ============================= -->

	<!-- element with title -->
	<xsl:template match="*[mn:title or mn:fmt-title]" mode="contents">
		<xsl:variable name="level">
			<xsl:call-template name="getLevel">
				<xsl:with-param name="depth" select="mn:fmt-title/@depth | mn:title/@depth"/>
			</xsl:call-template>
		</xsl:variable>

		<xsl:variable name="display">
			<xsl:choose>
				<xsl:when test="@id = '_document_history' or mn:title = 'Document History'">false</xsl:when>
				<xsl:when test="$level &lt;= $toc_level">true</xsl:when>
				<xsl:otherwise>false</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="skip">
			<xsl:choose>
				<xsl:when test="@type = 'toc'">true</xsl:when>
				<xsl:when test="ancestor-or-self::mn:bibitem">true</xsl:when>
				<xsl:when test="ancestor-or-self::mn:term">true</xsl:when>
				<xsl:otherwise>false</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:if test="$skip = 'false'">

			<xsl:variable name="section">
				<xsl:call-template name="getSection"/>
			</xsl:variable>

			<xsl:variable name="title">
				<xsl:call-template name="getName"/>
			</xsl:variable>
			<xsl:variable name="variant_title">
				<xsl:if test="not(self::mn:annex)">
					<xsl:copy-of select="mn:variant-title[@type = 'toc']/node()"/>
				</xsl:if>
			</xsl:variable>

			<xsl:variable name="type">
				<xsl:value-of select="local-name()"/>
			</xsl:variable>

			<xsl:variable name="root">
				<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
				<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
			</xsl:variable>

			<mnx:item id="{@id}" level="{$level}" section="{$section}" type="{$type}" root="{$root}" display="{$display}">
				<xsl:if test="$type = 'indexsect'">
					<xsl:attribute name="level">1</xsl:attribute>
				</xsl:if>
				<mnx:title>
					<xsl:choose>
						<xsl:when test="normalize-space($variant_title) != ''">
							<xsl:apply-templates select="xalan:nodeset($variant_title)" mode="contents_item"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="xalan:nodeset($title)" mode="contents_item"/>
						</xsl:otherwise>
					</xsl:choose>
				</mnx:title>
				<xsl:if test="$type != 'indexsect'">
					<xsl:apply-templates mode="contents"/>
				</xsl:if>
			</mnx:item>

		</xsl:if>

	</xsl:template>

	<xsl:template match="mn:strong" mode="contents_item" priority="2">
		<xsl:apply-templates mode="contents_item"/>
	</xsl:template>

	<!-- ============================= -->
	<!-- END CONTENTS                                 -->
	<!-- ============================= -->
	<!-- ============================= -->

	<xsl:template match="mn:requirement | mn:recommendation | mn:permission" priority="2" mode="update_xml_step1">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:requirement | mn:recommendation | mn:permission" priority="2">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block-container id="{@id}" xsl:use-attribute-sets="recommendation-style">
			<fo:block-container margin="2mm">
				<fo:block-container margin="0">
					<fo:block>
						<xsl:apply-templates/>
					</fo:block>
				</fo:block-container>
			</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<xsl:template match="mn:fmt-provision" priority="2" mode="update_xml_step1">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:fmt-provision/mn:div" priority="2">
		<fo:inline><xsl:copy-of select="@id"/><xsl:apply-templates/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:metanorma/mn:bibdata/mn:edition">
		<xsl:call-template name="capitalize">
			<xsl:with-param name="str">
				<xsl:call-template name="getLocalizedString">
					<xsl:with-param name="key">edition</xsl:with-param>
				</xsl:call-template>
			</xsl:with-param>
		</xsl:call-template>
		<xsl:text> </xsl:text>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:metanorma/mn:bibdata/mn:date[@type = 'published']">
		<xsl:call-template name="convertDate">
			<xsl:with-param name="date" select="."/>
			<xsl:with-param name="format" select="'short'"/>
		</xsl:call-template>
	</xsl:template>

	<xsl:template match="mn:feedback-statement//mn:br" priority="2">
		<fo:block/>
	</xsl:template>

	<xsl:template match="mn:feedback-statement//mn:sup" priority="2">
		<fo:inline font-size="62%" baseline-shift="35%">
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="node()">
		<xsl:apply-templates/>
	</xsl:template>

	<!-- ====== -->
	<!-- title      -->
	<!-- ====== -->

	<xsl:template match="mn:clause" priority="3">
		<xsl:if test="parent::mn:preface or (parent::mn:page_sequence and local-name(../..) = 'preface')">
			<fo:block break-after="page"/>
		</xsl:if>
		<!-- <xsl:choose>
			<xsl:when test="mn:fmt-title">
				<xsl:apply-templates />
			</xsl:when>
			<xsl:otherwise> -->
		<xsl:call-template name="setNamedDestination"/>
		<fo:block>
			<xsl:call-template name="setId"/>

			<xsl:call-template name="sections_element_style"/>

			<xsl:copy-of select="@role"/>

			<xsl:call-template name="addReviewHelper"/>
			<xsl:call-template name="addTagElementT"/>
			<xsl:apply-templates/>
		</fo:block>
			<!-- </xsl:otherwise>
		</xsl:choose> -->
	</xsl:template>

	<xsl:template match="mn:fmt-title" name="title">

		<xsl:variable name="element-name">
			<xsl:choose>
				<xsl:when test="../@inline-header = 'true'">fo:inline</xsl:when>
				<xsl:otherwise>fo:block</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:call-template name="setNamedDestination"/>

		<xsl:variable name="title_styles">
			<styles xsl:use-attribute-sets="title-style"><xsl:call-template name="refine_title-style"/></styles>
		</xsl:variable>

		<xsl:element name="{$element-name}">
			<!-- Note: space-before and margin-top added to parent fo:block -->
			<xsl:copy-of select="xalan:nodeset($title_styles)/styles/@*"/>

			<xsl:call-template name="setIDforNamedDestinationInline"/>

			<xsl:apply-templates/>
			<xsl:apply-templates select="following-sibling::*[1][mn:variant-title][@type = 'sub']" mode="subtitle"/>
		</xsl:element>

		<xsl:if test="$element-name = 'fo:inline' and not(following-sibling::mn:p)">
			<fo:block><xsl:value-of select="$linebreak"/></fo:block>
		</xsl:if>
	</xsl:template>
	<!-- ====== -->
	<!-- ====== -->

	<xsl:template match="mn:p" name="paragraph">
		<xsl:param name="inline" select="'false'"/>
		<xsl:param name="split_keep-within-line"/>
		<xsl:variable name="previous-element" select="local-name(preceding-sibling::*[1])"/>
		<xsl:variable name="element-name">
			<xsl:choose>
				<xsl:when test="$inline = 'true'">fo:inline</xsl:when>
				<xsl:when test="../@inline-header = 'true' and $previous-element = 'fmt-title'">fo:inline</xsl:when> <!-- first paragraph after inline title -->
				<xsl:when test="parent::mn:admonition">fo:inline</xsl:when>
				<xsl:when test="ancestor::*[self::mn:recommendation or self::mn:requirement or self::mn:permission] and not(preceding-sibling::mn:p)">fo:inline</xsl:when>
				<xsl:otherwise>fo:block</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:call-template name="setNamedDestination"/>

		<xsl:variable name="p_styles">
			<styles xsl:use-attribute-sets="p-style">
				<xsl:call-template name="refine_p-style"><xsl:with-param name="element-name" select="$element-name"/></xsl:call-template>
			</styles>
		</xsl:variable>

		<xsl:element name="{$element-name}">
			<xsl:copy-of select="xalan:nodeset($p_styles)/styles/@*"/>

			<xsl:apply-templates>
				<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
			</xsl:apply-templates>
		</xsl:element>
		<xsl:if test="$element-name = 'fo:inline' and not($inline = 'true') and not(parent::mn:admonition) and   not(ancestor::*[self::mn:recommendation or self::mn:requirement or self::mn:permission])">
			<fo:block margin-bottom="12pt">
				<!--  <xsl:if test="ancestor::mn:annex">
					<xsl:attribute name="margin-bottom">0</xsl:attribute>
				 </xsl:if> -->
				<xsl:value-of select="$linebreak"/>
			</fo:block>
		</xsl:if>
		<xsl:if test="$inline = 'true'">
			<fo:block> </fo:block>
		</xsl:if>
	</xsl:template>

	<!-- note in list item -->
	<!-- <xsl:template match="mn:ul//mn:note  | mn:ol//mn:note" priority="2">
		<fo:block id="{@id}">
			<xsl:apply-templates />
		</fo:block>
	</xsl:template> -->

	<xsl:template match="mn:li//mn:p//text()">
		<xsl:choose>
			<xsl:when test="contains(., '&#9;')">
				<fo:inline white-space="pre"><xsl:value-of select="."/></fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="."/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- <xsl:template match="mn:example/mn:p" priority="2">
			<fo:block-container xsl:use-attribute-sets="example-p-style">
				<fo:block-container margin-left="0mm">
					<fo:block>
						<xsl:apply-templates />
					</fo:block>
				</fo:block-container>
			</fo:block-container>
	</xsl:template> -->

	<xsl:template match="mn:pagebreak" priority="2">
		<xsl:copy-of select="."/>
	</xsl:template>

	<!-- https://github.com/metanorma/mn-native-pdf/issues/214 -->
	<xsl:template match="mn:index"/>

	<xsl:template match="mn:indexsect">
	<fo:block id="{@id}" xsl:use-attribute-sets="indexsect-title-block-style">
			<xsl:apply-templates select="mn:fmt-title"/>
		</fo:block>
		<fo:block role="Index">
			<xsl:apply-templates select="*[not(self::mn:fmt-title)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template name="insertHeaderFooter">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="orientation"/>
		
		<xsl:call-template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertHeader">
			<xsl:with-param name="orientation" select="$orientation"/>
		</xsl:call-template>
		
		<xsl:call-template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertFooter"/>
	</xsl:template>

	<xsl:template name="insertHeader">
		<xsl:choose xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns">
			<xsl:when test="$iala_is_annex">
				<fo:static-content flow-name="header" role="artifact">
					<fo:block text-align="right" margin-top="11mm" margin-right="17mm" font-size="0pt">
						<fo:instream-foreign-object content-width="13mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
							<xsl:copy-of select="$IALA-Logo-full"/>
						</fo:instream-foreign-object>
					</fo:block>
				</fo:static-content>
			</xsl:when>
			<xsl:when test="$iala_is_letter">
				<!-- Circular letters: page 1 rides the printed letterhead logo
				     (big, centred, high on the sheet) in the header-first
				     region of the page-first master; the continuation pages
				     keep the small right-hand logo of the published template -->
				<fo:static-content flow-name="header-first" role="artifact">
					<fo:block text-align="center" margin-left="-6mm" margin-top="3mm" font-size="0pt">
						<fo:instream-foreign-object content-width="47mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
							<xsl:copy-of select="$IALA-Logo-full"/>
						</fo:instream-foreign-object>
					</fo:block>
				</fo:static-content>
				<fo:static-content flow-name="header" role="artifact">
					<fo:block text-align="right" margin-top="6mm" margin-right="-1.5mm" font-size="0pt">
						<xsl:if test="xalan:nodeset($IALA-Logo)/*">
							<fo:instream-foreign-object content-width="15mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
								<xsl:copy-of select="$IALA-Logo"/>
							</fo:instream-foreign-object>
						</xsl:if>
					</fo:block>
				</fo:static-content>
			</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA') and mn:annex">
				<fo:static-content flow-name="header-odd" role="artifact">
					<fo:block-container absolute-position="fixed" left="10mm" top="9mm">
						<fo:block>
							<xsl:if test="xalan:nodeset($IALA-Logo)/*">
								<fo:instream-foreign-object content-width="9.5mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
									<xsl:copy-of select="$IALA-Logo"/>
								</fo:instream-foreign-object>
							</xsl:if>
						</fo:block>
					</fo:block-container>
					<fo:block-container height="100%" font-size="11pt">
						<fo:block padding-top="12.5mm" text-align="right">
							<xsl:value-of select="$iala_docid_slash"/>
							<xsl:value-of select="$linebreak"/>
							<fo:inline>Annex, page <fo:page-number/></fo:inline>
						</fo:block>
					</fo:block-container>
				</fo:static-content>
				<fo:static-content flow-name="header-even" role="artifact">
					<fo:block-container absolute-position="fixed" left="195mm" top="3mm">
						<fo:block>
							<xsl:if test="xalan:nodeset($IALA-Logo)/*">
								<fo:instream-foreign-object content-width="9.5mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
									<xsl:copy-of select="$IALA-Logo"/>
								</fo:instream-foreign-object>
							</xsl:if>
						</fo:block>
					</fo:block-container>
					<fo:block-container height="100%" font-size="11pt">
						<fo:block padding-top="12.5mm" text-align="right">
							<xsl:value-of select="$iala_docid_slash"/>
							<xsl:value-of select="$linebreak"/>
							<fo:inline>Annex, page <fo:page-number/></fo:inline>
						</fo:block>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			<xsl:when test="$iala_is_rescirc">
				<!-- the published resolutions carry no running header: the
				     letterhead logo rides the first body page in the flow -->
				<fo:static-content flow-name="header" role="artifact">
					<fo:block font-size="0pt" role="SKIP"><fo:wrapper role="artifact"> </fo:wrapper></fo:block>
				</fo:static-content>
			</xsl:when>
			<xsl:when test="$iala_is_information_paper">
				<fo:static-content flow-name="header" role="artifact">
					<fo:block-container margin-left="5mm" margin-right="4mm">
						<fo:block-container margin-left="0mm" margin-right="0mm">
							<fo:block-container font-size="12pt" border-bottom="0.2pt solid black" margin-top="13mm">
								<fo:block text-align="center" line-height="1.14">
									<xsl:text>Information Paper</xsl:text>
									<xsl:text> – </xsl:text>
									<xsl:value-of select="normalize-space(/mn:metanorma/mn:bibdata/mn:title[@type = 'main' and (@language = 'en' or normalize-space(@language) = '')][1])"/>
									<xsl:value-of select="$linebreak"/>
									<xsl:call-template name="convertDate">
										<xsl:with-param name="date" select="/mn:metanorma/mn:bibdata/mn:date[@type = 'published']/mn:on"/>
									</xsl:call-template>
								</fo:block>
							</fo:block-container>
						</fo:block-container>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			<xsl:when test="$iala_is_report"><!-- no header --></xsl:when>
			<xsl:otherwise>
				<fo:static-content flow-name="header" role="artifact">
					<fo:block text-align="right" margin-top="7.5mm" margin-right="-4.5mm" font-size="0pt">
						<xsl:if test="$iala_is_standard">
							<xsl:attribute name="margin-right">-1mm</xsl:attribute>
						</xsl:if>
						<xsl:if test="xalan:nodeset($IALA-Logo)/*">
							<fo:instream-foreign-object content-width="7.25mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
								<xsl:if test="$iala_is_manual">
									<xsl:attribute name="content-width">10mm</xsl:attribute>
								</xsl:if>
								<xsl:copy-of select="$IALA-Logo"/>
							</fo:instream-foreign-object>
						</xsl:if>
					</fo:block>
				</fo:static-content>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertHeaderBlank">
		<xsl:param name="orientation"/>
		<xsl:variable name="title_header">
			<xsl:call-template name="getVariableCopyOf"><xsl:with-param name="variable">title_header</xsl:with-param></xsl:call-template>
		</xsl:variable>
		<fo:static-content flow-name="header-blank" role="artifact">
			<fo:block-container height="100%" font-size="8pt">
				<fo:block padding-top="12.5mm">
					<fo:table table-layout="fixed" width="100%">
						<fo:table-column column-width="proportional-column-width(1)"/>
						<fo:table-column column-width="proportional-column-width(10)"/>
						<fo:table-column column-width="proportional-column-width(1)"/>
						<fo:table-body>
							<fo:table-row>
								<fo:table-cell><fo:block><fo:page-number/></fo:block></fo:table-cell>
								<fo:table-cell text-align="center"><fo:block><xsl:copy-of select="$title_header"/></fo:block></fo:table-cell>
								<fo:table-cell><fo:block> </fo:block></fo:table-cell>
							</fo:table-row>
						</fo:table-body>
					</fo:table>
				</fo:block>
			</fo:block-container>
			<fo:block-container position="absolute" left="40.5mm" top="130mm" height="4mm" width="79mm" border="0.75pt solid black" text-align="center" display-align="center" line-height="100%">
				<xsl:if test="$orientation = '-landscape'">
					<xsl:attribute name="left">84mm</xsl:attribute>
					<xsl:attribute name="top">87mm</xsl:attribute>
				</xsl:if>
				<fo:block>Page intentionally left blank</fo:block>
			</fo:block-container>
		</fo:static-content>
	</xsl:template>

	<xsl:template name="insertFooter">
		<xsl:choose xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns">
			<xsl:when test="$iala_is_annex">
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block text-align="center" font-size="10pt" color="rgb(8, 55, 75)" margin-top="5mm">
						<xsl:text>Page </xsl:text>
						<fo:inline font-weight="bold"><fo:page-number/></fo:inline>
						<xsl:text> of </xsl:text>
						<xsl:variable name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
						<fo:inline font-weight="bold"><fo:page-number-citation ref-id="lastBlock{$num}"/></fo:inline>
					</fo:block>
				</fo:static-content>
			</xsl:when>
			
			<xsl:when test="$iala_is_letter">
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block-container margin-top="7mm" margin-left="3mm">
						<fo:block-container margin-left="0mm">
							<fo:block margin-top="4mm">
								<xsl:call-template name="insertFooterText_var1"/>
							</fo:block>
						</fo:block-container>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			<xsl:when test="$iala_is_rescirc and number($iala_year) &lt; 2016">
				<fo:static-content flow-name="footer" role="artifact">
					<!-- the legacy (A12-era) print sets the association address
					     block in 10pt Century Gothic: right-aligned first line,
					     centred address lines, no rule above -->
					<fo:block-container font-family="Century Gothic" font-size="10pt" margin-top="6mm" line-height="1.25" text-align="right" color="{$color_primary_resolution}" margin-right="-10mm">
						<fo:block-container margin-right="0mm">
							<xsl:call-template name="insertFooterText_var4"/>
						</fo:block-container>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block-container margin-top="5mm" margin-left="-15mm" margin-right="-20mm" border-top="1pt solid {$color_corporate_blue}">
						<fo:block-container margin-left="0mm" margin-right="0mm">
							<fo:block-container margin-left="108mm">
								<fo:block-container margin-left="0mm">
									<fo:table table-layout="fixed" width="100%" role="SKIP" margin-top="3mm">
										<fo:table-column column-width="proportional-column-width(15)"/>
										<fo:table-column column-width="proportional-column-width(60)"/>
										<fo:table-body role="SKIP">
											<fo:table-row role="SKIP">
												<fo:table-cell role="SKIP" display-align="center" padding-top="1mm">
													<fo:block>
														<fo:instream-foreign-object content-width="16.5mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
															<xsl:copy-of select="$IALA-Logo-full"/>
														</fo:instream-foreign-object>
													</fo:block>
												</fo:table-cell>
												<fo:table-cell role="SKIP" display-align="center" padding-left="1mm">
													<fo:block>
														<xsl:call-template name="insertFooterText_var1">
															<xsl:with-param name="font-size">6.7</xsl:with-param>
														</xsl:call-template>
													</fo:block>
												</fo:table-cell>
											</fo:table-row>
										</fo:table-body>
									</fo:table>
								</fo:block-container>
							</fo:block-container>
						</fo:block-container>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			
			<xsl:when test="$iala_rescirc_a1x">
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block-container font-size="8pt" role="SKIP">
						<xsl:call-template name="insertFooterText_var3"/>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			
			<xsl:when test="$iala_is_rescirc">
				<!-- the published PDFs carry no footer text for resolutions
				     and circular letters: the address block is a graphic -->
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block-container border-top="0.2pt solid black" font-size="0pt" margin-top="4.5mm" role="SKIP">
						<fo:block role="SKIP"><fo:wrapper role="artifact"> </fo:wrapper></fo:block>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>

			<xsl:when test="$iala_is_manual">
				<!-- Published manual footer: gold rule over the association
						name and title, then the publication date left and the
						"____ P N" page stamp right, as printed in the 2017
						MRCP -->
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block-container font-size="9pt" font-weight="normal" margin-top="3mm" color="{$color_corporate_blue}" border-top="0.75pt solid {$color_corporate_yellow}" line-height="1.43">
						<fo:block margin-top="2mm">
							<xsl:text>IALA </xsl:text>
							<xsl:call-template name="insert_title"/>
						</fo:block>
						<fo:block>
							<xsl:call-template name="getVariable"><xsl:with-param name="variable">date</xsl:with-param></xsl:call-template>
						</fo:block>
						<fo:block text-align="right">
							<fo:inline color="{$color_corporate_yellow}">_____</fo:inline>
							<xsl:text> P </xsl:text><fo:page-number/>
						</fo:block>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			
			<xsl:when test="$iala_is_report">
				<!-- Published 2021-report footer: plain title line, then the
						centred "Page N" Word stamp -->
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block-container font-size="9pt" color="{$color_primary_report}" line-height="1.43">
						<fo:block margin-left="3mm" margin-top="7mm">
							<xsl:call-template name="insert_title">
								<xsl:with-param name="prefix">Report of the </xsl:with-param>
							</xsl:call-template>
						</fo:block>
						<fo:block text-align="center">
							<xsl:text>Page </xsl:text>
							<fo:page-number/>
							<xsl:text> of </xsl:text>
							<xsl:variable name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
							<fo:page-number-citation ref-id="lastBlock{$num}"/>
						</fo:block>
					</fo:block-container>
				</fo:static-content>
			</xsl:when>
			
			<xsl:when test="$iala_is_information_paper">
				<!-- the published leaflet footer: "Information Paper – <title> /
						<date>" left, "Page n" right -->
				<fo:static-content flow-name="footer" role="artifact">
					<fo:block text-align="center" font-size="13pt" margin-top="5mm">
						<xsl:text>Page </xsl:text>
						<fo:page-number/>
						<xsl:text> of </xsl:text>
						<xsl:variable name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
							<fo:page-number-citation ref-id="lastBlock{$num}"/>
					</fo:block>
				</fo:static-content>
			</xsl:when>
		<xsl:otherwise>

		<fo:static-content flow-name="footer" role="artifact">
			<fo:block-container font-size="7.56pt" font-weight="bold" color="{$color_corporate_blue}" border-top="0.2pt solid black" line-height="1.43">
				<fo:block margin-top="4.2mm">
					<!-- Publications dated before 2026 open with the
						"IALA" association prefix -->
					<xsl:if test="$iala_iala_prefix">
						<xsl:text>IALA </xsl:text>
					</xsl:if>
					<xsl:call-template name="getVariable"><xsl:with-param name="variable">doctype_full</xsl:with-param></xsl:call-template>
					<!-- Recommendations carry the recital qualifier in the running
							title, sentence-cased as printed -->
					<xsl:if test="$iala_is_recommendation and $iala_normativity != ''">
						<xsl:text> </xsl:text>
						<xsl:call-template name="iala_sentence_case">
							<xsl:with-param name="str" select="$iala_normativity"/>
						</xsl:call-template>
					</xsl:if>
					<xsl:text> </xsl:text>
					<xsl:call-template name="getVariable"><xsl:with-param name="variable">docidentifier</xsl:with-param></xsl:call-template>
					<xsl:choose>
						<xsl:when test="$iala_is_standard"><xsl:text> – </xsl:text></xsl:when>
						<xsl:otherwise><xsl:text> </xsl:text></xsl:otherwise>
					</xsl:choose>
					<xsl:choose>
						<!-- the published model courses join the docidentifier with
							the course subtitle: "IALA Model Course C2007-1 – Radar
							Beacons (Racon) Maintenance" -->
						<xsl:when test="$iala_is_model_course and normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:cover-subtitle | /mn:metanorma/mn:bibdata/mn:title[@type = 'subtitle']) != ''">
							<xsl:text> – </xsl:text>
							<xsl:value-of select="normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:cover-subtitle | /mn:metanorma/mn:bibdata/mn:title[@type = 'subtitle'])"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:variable name="title">
								<xsl:choose>
									<xsl:when test="$iala_running_title != ''">
										<item><xsl:value-of select="$iala_running_title"/></item>
									</xsl:when>
									<xsl:otherwise>
										<xsl:call-template name="getVariableCopyOf"><xsl:with-param name="variable">title</xsl:with-param></xsl:call-template>
									</xsl:otherwise>
								</xsl:choose>
							</xsl:variable>
							<xsl:for-each select="xalan:nodeset($title)/item">
								<xsl:text> </xsl:text>
								<xsl:copy-of select="node()"/>
							</xsl:for-each>
						</xsl:otherwise>
					</xsl:choose>
				</fo:block>
				<fo:block>
					<xsl:if test="not($iala_is_standard and $iala_era_old)">
						<xsl:attribute name="text-align-last">justify</xsl:attribute>
					</xsl:if>
					<xsl:call-template name="getVariable"><xsl:with-param name="variable">edition</xsl:with-param></xsl:call-template>
					<xsl:text> </xsl:text>
					<fo:inline text-transform="lowercase"><xsl:call-template name="getVariable"><xsl:with-param name="variable">urn</xsl:with-param></xsl:call-template></fo:inline>
					<!-- Legacy standards carry the page number on a third,
						publication-date line -->
					<xsl:if test="not($iala_is_standard and $iala_era_old)">
						<fo:leader leader-pattern="space"/>
						<xsl:text>P </xsl:text><fo:page-number/><fo:wrapper role="artifact"> </fo:wrapper>
					</xsl:if>
				</fo:block>
				<xsl:if test="$iala_is_standard and $iala_era_old">
					<fo:block text-align-last="justify">
						<xsl:call-template name="getVariable"><xsl:with-param name="variable">date</xsl:with-param></xsl:call-template>
						<fo:leader leader-pattern="space"/>
						<xsl:text>P </xsl:text><fo:page-number/><fo:wrapper role="artifact"> </fo:wrapper>
					</fo:block>
				</xsl:if>
			</fo:block-container>
		</fo:static-content>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertHeaderFooterBlank">
		<xsl:call-template name="insertHeaderBlank"/>
		<xsl:call-template name="insertFooter"/>
	</xsl:template>

	<xsl:template match="mn:logo[@type = 'desc' or @type = 'mark' or @type = 'sign']">
		<fo:instream-foreign-object content-width="25.9mm" fox:alt-text="Image Logo IHO" fox:placement="Block">
			<xsl:if test="@type = 'desc'"><xsl:attribute name="content-width">25.8mm</xsl:attribute></xsl:if>
			<xsl:copy-of select="mn:image/*[local-name() = 'svg']"/>
			<xsl:if test="not(mn:image/*[local-name() = 'svg'])">
				<xsl:copy-of select="$svg_empty"/>
			</xsl:if>
		</fo:instream-foreign-object>
	</xsl:template>

	<!-- https://www.metanorma.org/ns/standoc -->
	<xsl:variable name="namespace_full" select="namespace-uri(//mn:metanorma[1])"/>

	<!-- https://www.metanorma.org/ns/xsl -->
	<xsl:variable name="namespace_mn_xsl">https://www.metanorma.org/ns/xslt</xsl:variable>

	<xsl:variable name="root_element">metanorma</xsl:variable>

	<!---examples: 2013, 2024 -->
	<!-- TO DO: delete -->
	<xsl:variable name="document_scheme" select="normalize-space(//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:document-scheme)"/>

	<!-- string, not node. Will be evaluated via xalan:evaluate -->
	<xsl:variable name="bibdataContextNode">/mn:metanorma/mn:bibdata</xsl:variable>

	<!-- external parameters -->
	<xsl:param name="svg_images"/> <!-- svg images array -->
	<xsl:variable name="images" select="document($svg_images)"/>
	<xsl:param name="basepath"/> <!-- base path for images -->
	<xsl:param name="mn2pdfpath"/> <!-- mn2pdf working directory -->
	<xsl:param name="inputxml_basepath"/> <!-- input xml file path -->
	<xsl:param name="inputxml_filename"/> <!-- input xml file name -->
	<xsl:param name="output_path"/> <!-- output PDF file name -->
	<xsl:param name="outputpdf_basepath"/> <!-- output PDF folder -->
	<xsl:param name="external_index"/><!-- path to index xml, generated on 1st pass, based on FOP Intermediate Format -->
	<xsl:param name="syntax-highlight">false</xsl:param> <!-- syntax highlighting feature, default - off -->
	<xsl:param name="add_math_as_text">true</xsl:param> <!-- add math in text behind svg formula, to copy-paste formula from PDF as text -->

	<xsl:param name="table_if">false</xsl:param> <!-- generate extended table in IF for autolayout-algorithm -->
	<xsl:param name="table_widths"/> <!-- (debug: path to) xml with table's widths, generated on 1st pass, based on FOP Intermediate Format -->
	<!-- Example: <tables>
		<table page-width="509103" id="table1" width_max="223561" width_min="223560">
			<column width_max="39354" width_min="39354"/>
			<column width_max="75394" width_min="75394"/>
			<column width_max="108813" width_min="108813"/>
			<tbody>
				<tr>
					<td width_max="39354" width_min="39354">
						<p_len>39354</p_len>
						<word_len>39354</word_len>
					</td>
					
		OLD:
			<tables>
					<table id="table_if_tab-symdu" page-width="75"> - table id prefixed by 'table_if_' to simple search in IF 
						<tbody>
							<tr>
								<td id="tab-symdu_1_1">
									<p_len>6</p_len>
									<p_len>100</p_len>  for 2nd paragraph
									<word_len>6</word_len>
									<word_len>20</word_len>
								...
	-->

	<!-- for command line debug: <xsl:variable name="table_widths_from_if" select="document($table_widths)"/> -->
	<xsl:variable name="table_widths_from_if" select="xalan:nodeset($table_widths)"/>

	<xsl:variable name="table_widths_from_if_calculated_">
		<xsl:for-each select="$table_widths_from_if//table">
			<xsl:copy>
				<xsl:copy-of select="@*"/>
				<xsl:call-template name="calculate-column-widths-autolayout-algorithm"/>
			</xsl:copy>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="table_widths_from_if_calculated" select="xalan:nodeset($table_widths_from_if_calculated_)"/>

	<xsl:param name="table_if_debug">false</xsl:param> <!-- set 'true' to put debug width data before table or dl -->

	<!-- for table auto-layout algorithm, see <xsl:template match="*[local-name()='table']" priority="2"> -->
	<xsl:param name="table_only_with_id"/> <!-- Example: 'table1' -->
	<xsl:param name="table_only_with_ids"/> <!-- Example: 'table1 table2 table3 ' -->

	<!-- don't remove and rename this variable, it's using in mn2pdf tool -->
	<xsl:variable name="isApplyAutolayoutAlgorithm_">true
	</xsl:variable>
	<xsl:variable name="isApplyAutolayoutAlgorithm" select="normalize-space($isApplyAutolayoutAlgorithm_)"/>

	<xsl:variable name="isGenerateTableIF"><xsl:value-of select="$table_if"/></xsl:variable>
	<!-- <xsl:variable name="isGenerateTableIF" select="normalize-space(normalize-space($table_if) = 'true' and 1 = 1)"/> -->

	<xsl:variable name="lang">
		<xsl:call-template name="getLang"/>
	</xsl:variable>

	<xsl:variable name="inputxml_filename_prefix">
		<xsl:choose>
			<xsl:when test="contains($inputxml_filename, '.presentation.xml')">
				<xsl:value-of select="substring-before($inputxml_filename, '.presentation.xml')"/>
			</xsl:when>
			<xsl:when test="contains($inputxml_filename, '.xml')">
				<xsl:value-of select="substring-before($inputxml_filename, '.xml')"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$inputxml_filename"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>

	<!-- Note 1: Each xslt has declated variable `namespace` that allows to set some properties, processing logic, etc. for concrete xslt.
	You can put such conditions by using xslt construction `xsl:if test="..."` or <xsl:choose><xsl:when test=""></xsl:when><xsl:otherwiste></xsl:otherwiste></xsl:choose>,
	BUT DON'T put any another conditions together with $namespace = '...' (such conditions will be ignored). For another conditions, please use nested xsl:if or xsl:choose -->

	<!-- Note 2: almost all localized string determined in the element //localized-strings in metanorma xml, but there are a few cases when:
	 - string didn't determined yet
	 - we need to put the string on two-languages (for instance, on English and French both), but xml contains only localized strings for one language
	 - there is a difference between localized string value and text that should be displayed in PDF
	-->
	<xsl:variable name="titles_">
		<!-- These titles of Table of contents renders different than determined in localized-strings -->
		<!-- <title-toc lang="en">
			<xsl:if test="$namespace = 'csd' or $namespace = 'ieee' or $namespace = 'iho' or $namespace = 'mpfd' or $namespace = 'ogc' or $namespace = 'unece-rec'">
				<xsl:text>Contents</xsl:text>
			</xsl:if>
			<xsl:if test="$namespace = 'csa' or $namespace = 'm3d' or $namespace = 'nist-sp' or $namespace = 'ogc-white-paper'">
				<xsl:text>Table of Contents</xsl:text>
			</xsl:if>
			<xsl:if test="$namespace = 'gb'">
				<xsl:text>Table of contents</xsl:text>
			</xsl:if>
		</title-toc> -->
		<title-toc lang="en">Table of contents</title-toc>
		<!-- <title-toc lang="fr">
			<xsl:text>Sommaire</xsl:text>
		</title-toc> -->
		<!-- <title-toc lang="zh">
			<xsl:choose>
				<xsl:when test="$namespace = 'gb'">
					<xsl:text>目次</xsl:text>
				</xsl:when>
				<xsl:otherwise>
					<xsl:text>Contents</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</title-toc> -->
		<title-toc lang="zh">目次</title-toc>

		<title-part lang="en">
		</title-part>
		<title-part lang="fr">
		</title-part>
		<title-part lang="zh">第 # 部分:</title-part>
	</xsl:variable>
	<xsl:variable name="titles" select="xalan:nodeset($titles_)"/>

	<xsl:variable name="ace_tag">ace-tag_</xsl:variable>

	<xsl:variable name="toc_title_lists_">
		<xsl:for-each select="//mn:metanorma">
			<xsl:variable name="num"><xsl:number level="any" count="mn:metanorma"/></xsl:variable>
			<xsl:variable name="docid"><xsl:call-template name="getDocumentId"/></xsl:variable>
			<xsl:variable name="current_document">
				<xsl:copy-of select="."/>
			</xsl:variable>
			<xsl:for-each select="xalan:nodeset($current_document)">
				<mnx:doc id="{$docid}" num="{$num}">
					<mnx:title-list-tables>
						<xsl:variable name="toc_table_title" select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='table']/mn:title"/>
						<xsl:value-of select="$toc_table_title"/>
						<xsl:if test="normalize-space($toc_table_title) = ''">
							<xsl:call-template name="getLocalizedString">
								<xsl:with-param name="key">toc_tables</xsl:with-param>
							</xsl:call-template>
						</xsl:if>
					</mnx:title-list-tables>

					<mnx:title-list-figures>
						<xsl:variable name="toc_figure_title" select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='figure']/mn:title"/>
						<xsl:value-of select="$toc_figure_title"/>
						<xsl:if test="normalize-space($toc_figure_title) = ''">
							<xsl:call-template name="getLocalizedString">
								<xsl:with-param name="key">toc_figures</xsl:with-param>
							</xsl:call-template>
						</xsl:if>
					</mnx:title-list-figures>

					<mnx:title-list-examples>
						<xsl:variable name="toc_example_title" select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='example']/mn:title"/>
						<xsl:value-of select="$toc_example_title"/>
						<xsl:if test="normalize-space($toc_example_title) = ''">
							<xsl:call-template name="getLocalizedString">
								<xsl:with-param name="key">toc_examples</xsl:with-param>
							</xsl:call-template>
						</xsl:if>
					</mnx:title-list-examples>

					<mnx:title-list-recommendations>
						<xsl:variable name="toc_requirement_title" select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='requirement']/mn:title"/>
						<xsl:value-of select="$toc_requirement_title"/>
						<xsl:if test="normalize-space($toc_requirement_title) = ''">
							<xsl:call-template name="getLocalizedString">
								<xsl:with-param name="key">toc_recommendations</xsl:with-param>
							</xsl:call-template>
						</xsl:if>
					</mnx:title-list-recommendations>
				</mnx:doc>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="toc_title_lists" select="xalan:nodeset($toc_title_lists_)"/>

	<xsl:variable name="bibdata">
		<xsl:copy-of select="//mn:metanorma/mn:bibdata"/>
		<xsl:copy-of select="//mn:metanorma/mn:localized-strings"/>
	</xsl:variable>

	<!-- Characters -->
	<xsl:variable name="nbsp"> </xsl:variable>
	<xsl:variable name="linebreak"> </xsl:variable>
	<xsl:variable name="em_space"> </xsl:variable>
	<xsl:variable name="tab_zh">　</xsl:variable>
	<xsl:variable name="non_breaking_hyphen">‑</xsl:variable>
	<xsl:variable name="thin_space"> </xsl:variable>
	<xsl:variable name="zero_width_space">​</xsl:variable>
	<xsl:variable name="hair_space"> </xsl:variable>
	<xsl:variable name="en_dash">–</xsl:variable>
	<xsl:variable name="em_dash">—</xsl:variable>
	<xsl:variable name="nonbreak_space_em_dash_space"> — </xsl:variable>
	<xsl:variable name="nonbreak_space_em_dash"> —</xsl:variable>
	<xsl:variable name="cr">&#13;</xsl:variable>
	<xsl:variable name="lf">
</xsl:variable>

	<xsl:variable name="lower">abcdefghijklmnopqrstuvwxyz</xsl:variable>
	<xsl:variable name="upper">ABCDEFGHIJKLMNOPQRSTUVWXYZ</xsl:variable>

	<xsl:variable name="en_chars" select="concat($lower,$upper,',.`1234567890-=~!@#$%^*()_+[]{}\|?/')"/>

	<!--
	<metanorma-extension>
		<presentation-metadata>
			<papersize>letter</papersize>
		</presentation-metadata>
	</metanorma-extension>
	-->

	<xsl:variable name="papersize" select="java:toLowerCase(java:java.lang.String.new(normalize-space(//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:papersize)))"/>
	<xsl:variable name="papersize_width_">
		<xsl:choose>
			<xsl:when test="$papersize = 'letter'">215.9</xsl:when>
			<xsl:when test="$papersize = 'a4'">210</xsl:when>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable name="papersize_width" select="normalize-space($papersize_width_)"/>
	<xsl:variable name="papersize_height_">
		<xsl:choose>
			<xsl:when test="$papersize = 'letter'">279.4</xsl:when>
			<xsl:when test="$papersize = 'a4'">297</xsl:when>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable name="papersize_height" select="normalize-space($papersize_height_)"/>

	<!-- page width in mm -->
	<xsl:variable name="pageWidth_">
		<xsl:choose>
			<xsl:when test="$papersize_width != ''"><xsl:value-of select="$papersize_width"/></xsl:when>
			<xsl:otherwise>210
			</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable name="pageWidth" select="normalize-space($pageWidth_)"/>

	<!-- page height in mm -->
	<xsl:variable name="pageHeight_">
		<xsl:choose>
			<xsl:when test="$papersize_height != ''"><xsl:value-of select="$papersize_height"/></xsl:when>
			<xsl:otherwise>297
			</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable name="pageHeight" select="normalize-space($pageHeight_)"/>

	<!-- Page margins in mm (just digits, without 'mm')-->
	<!-- marginLeftRight1 and marginLeftRight2 - is left or right margin depends on odd/even page,
	for example, left margin on odd page and right margin on even page -->
	<xsl:variable name="marginLeftRight1_">24.5
	</xsl:variable>
	

	<xsl:variable name="marginLeftRight2_">25
	</xsl:variable>
	

	<xsl:variable name="marginTop_">25.4
	</xsl:variable>
	

	<xsl:variable name="marginBottom_">25.4
	</xsl:variable>
	

	<xsl:variable name="layout_columns_default">1</xsl:variable>
	<xsl:variable name="layout_columns_" select="normalize-space((//mn:metanorma)[1]/mn:metanorma-extension/mn:presentation-metadata/mn:layout-columns)"/>
	<xsl:variable name="layout_columns">
		<xsl:choose>
			<xsl:when test="$layout_columns_ != ''"><xsl:value-of select="$layout_columns_"/></xsl:when>
			<xsl:otherwise><xsl:value-of select="$layout_columns_default"/></xsl:otherwise>
		</xsl:choose>
	</xsl:variable>

	<xsl:attribute-set name="page-sequence-preface">
		<xsl:attribute name="master-reference">preface</xsl:attribute>
		<xsl:attribute name="format">i</xsl:attribute>
		<xsl:attribute name="force-page-count">end-on-even</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="format">1</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="force-page-count">no-force</xsl:attribute>
	</xsl:attribute-set> <!-- page-sequence-preface -->

	<xsl:template name="refine_page-sequence-preface">
		<xsl:param name="layoutVersion"/>
		<xsl:param name="doctype"/>
		<xsl:param name="num"/>
		<xsl:param name="skip_force_page_count">false</xsl:param>
		<xsl:attribute name="master-reference">
			<xsl:text>preface</xsl:text>
			<xsl:call-template name="getPageSequenceOrientation"/>
		</xsl:attribute>
	</xsl:template> <!-- refine_page-sequence-preface -->

	<xsl:attribute-set name="page-sequence-main">
		<xsl:attribute name="master-reference">document</xsl:attribute>
		<xsl:attribute name="format">1</xsl:attribute>
		<xsl:attribute name="force-page-count">end-on-even</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="force-page-count">no-force</xsl:attribute>
	</xsl:attribute-set> <!-- page-sequence-main -->

	<xsl:template name="refine_page-sequence-main">
		<xsl:param name="layoutVersion"/>
		<xsl:param name="doctype"/>
		<xsl:attribute name="master-reference">
			<xsl:text>document</xsl:text>
			<xsl:call-template name="getPageSequenceOrientation"/>
		</xsl:attribute>
		<xsl:if test="mn:indexsect">
			<xsl:attribute name="master-reference">index</xsl:attribute>
		</xsl:if>
		<xsl:if test="position() = 1">
			<xsl:attribute name="initial-page-number">1</xsl:attribute>
		</xsl:if>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="initial-page-number">auto</xsl:attribute>
		<!-- Published standards end on an even page number: a short document
			history page is followed by a blank filler page carrying the
			running footer (see the trailing page of S1050/S1060) -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_standard">
			<xsl:attribute name="force-page-count">end-on-even</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA') and mn:annex">
			<xsl:attribute name="master-reference">document_ga_annex</xsl:attribute>
			<xsl:attribute name="initial-page-number">1</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_page-sequence-main -->

	<xsl:variable name="font_noto_sans">Noto Sans, Noto Sans HK, Noto Sans JP, Noto Sans KR, Noto Sans SC, Noto Sans TC</xsl:variable>
	<xsl:variable name="font_noto_sans_mono">Noto Sans Mono, Noto Sans Mono CJK HK, Noto Sans Mono CJK JP, Noto Sans Mono CJK KR, Noto Sans Mono CJK SC, Noto Sans Mono CJK TC</xsl:variable>
	<xsl:variable name="font_noto_serif">Noto Serif, Noto Serif HK, Noto Serif JP, Noto Serif KR, Noto Serif SC, Noto Serif TC</xsl:variable>
	 <!-- root-style -->

	<xsl:template name="insertRootStyle">
		<xsl:param name="root-style"/>
		<xsl:variable name="root-style_" select="xalan:nodeset($root-style)"/>

		<xsl:variable name="additional_fonts___">
			<xsl:for-each select="//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:fonts |      //mn:metanorma[1]/mn:metanorma-extension/mn:presentation-metadata[mn:name = 'fonts']/mn:value |       //mn:metanorma[1]/mn:presentation-metadata[mn:name = 'fonts']/mn:value">
				<font><xsl:value-of select="."/></font>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="additional_fonts__">
			<!-- unique fonts -->
			<xsl:for-each select="xalan:nodeset($additional_fonts___)//font">
				<xsl:choose>
					<xsl:when test="preceding-sibling::font[text() = current()/text()]"><!-- skip --></xsl:when>
					<xsl:otherwise><xsl:copy-of select="."/></xsl:otherwise>
				</xsl:choose>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="additional_fonts_">
			<xsl:for-each select="xalan:nodeset($additional_fonts__)//font">
				<xsl:value-of select="."/><xsl:if test="position() != last()">, </xsl:if>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="additional_fonts" select="normalize-space($additional_fonts_)"/>

		<xsl:variable name="font_family_generic" select="$root-style_/root-style/@font-family-generic"/>

		<xsl:for-each select="$root-style_/root-style/@*">

			<xsl:choose>
				<xsl:when test="local-name() = 'font-family-generic'"><!-- skip, it's using for determine 'sans' or 'serif' --></xsl:when>
				<xsl:when test="local-name() = 'font-family'">

					<xsl:variable name="font_regional_prefix">
						<xsl:choose>
							<xsl:when test="$font_family_generic = 'Sans'">Noto Sans</xsl:when>
							<xsl:otherwise>Noto Serif</xsl:otherwise>
						</xsl:choose>
					</xsl:variable>

					<xsl:attribute name="{local-name()}">

						<xsl:variable name="font_extended">
							<xsl:choose>
								<xsl:when test="$lang = 'zh'"><xsl:value-of select="$font_regional_prefix"/> SC</xsl:when>
								<xsl:when test="$lang = 'hk'"><xsl:value-of select="$font_regional_prefix"/> HK</xsl:when>
								<xsl:when test="$lang = 'jp'"><xsl:value-of select="$font_regional_prefix"/> JP</xsl:when>
								<xsl:when test="$lang = 'kr'"><xsl:value-of select="$font_regional_prefix"/> KR</xsl:when>
								<xsl:when test="$lang = 'sc'"><xsl:value-of select="$font_regional_prefix"/> SC</xsl:when>
								<xsl:when test="$lang = 'tc'"><xsl:value-of select="$font_regional_prefix"/> TC</xsl:when>
							</xsl:choose>
						</xsl:variable>
						<xsl:if test="normalize-space($font_extended) != ''">
							<xsl:value-of select="$font_regional_prefix"/><xsl:text>, </xsl:text>
							<xsl:value-of select="$font_extended"/><xsl:text>, </xsl:text>
						</xsl:if>

						<xsl:variable name="font_family" select="."/>

						<xsl:choose>
							<xsl:when test="$additional_fonts = ''">
								<xsl:value-of select="$font_family"/>
							</xsl:when>
							<xsl:otherwise> <!-- $additional_fonts != '' -->
								<xsl:choose>
									<xsl:when test="contains($font_family, ',')">
										<xsl:value-of select="substring-before($font_family, ',')"/>
										<xsl:text>, </xsl:text><xsl:value-of select="$additional_fonts"/>
										<xsl:text>, </xsl:text><xsl:value-of select="substring-after($font_family, ',')"/>
									</xsl:when>
									<xsl:otherwise>
										<xsl:value-of select="$font_family"/>
										<xsl:text>, </xsl:text><xsl:value-of select="$additional_fonts"/>
									</xsl:otherwise>
								</xsl:choose>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:attribute>
				</xsl:when>
				<xsl:otherwise>
					<xsl:copy-of select="."/>
				</xsl:otherwise>
			</xsl:choose>

			<!-- <xsl:choose>
				<xsl:when test="local-name() = 'font-family'">
					<xsl:attribute name="{local-name()}">
						<xsl:value-of select="."/>, <xsl:value-of select="$additional_fonts"/>
					</xsl:attribute>
				</xsl:when>
				<xsl:otherwise>
					<xsl:copy-of select="."/>
				</xsl:otherwise>
			</xsl:choose> -->
		</xsl:for-each>
	</xsl:template> <!-- insertRootStyle -->

	<!-- ===================================== -->
	<!-- Update xml -->
	<!-- ===================================== -->

	<xsl:template name="updateXML">
		<xsl:if test="$debug = 'true'"><xsl:message>START updated_xml_step1</xsl:message></xsl:if>
		<xsl:variable name="startTime1" select="java:getTime(java:java.util.Date.new())"/>

		<!-- STEP1: Re-order elements in 'preface', 'sections' based on @displayorder -->
		<xsl:variable name="updated_xml_step1">
			<xsl:if test="$table_if = 'false'">
				<xsl:apply-templates mode="update_xml_step1"/>
			</xsl:if>
		</xsl:variable>

		<xsl:variable name="endTime1" select="java:getTime(java:java.util.Date.new())"/>
		<xsl:if test="$debug = 'true'">
			<xsl:message>DEBUG: processing time <xsl:value-of select="$endTime1 - $startTime1"/> msec.</xsl:message>
			<xsl:message>END updated_xml_step1</xsl:message>
			<!-- <redirect:write file="updated_xml_step1_{java:getTime(java:java.util.Date.new())}.xml">
				<xsl:copy-of select="$updated_xml_step1"/>
			</redirect:write> -->
		</xsl:if>

		<xsl:if test="$debug = 'true'"><xsl:message>START updated_xml_step2</xsl:message></xsl:if>
		<xsl:variable name="startTime2" select="java:getTime(java:java.util.Date.new())"/>

		<!-- STEP2: add 'fn' after 'eref' and 'origin', if referenced to bibitem with 'note' = Withdrawn.' or 'Cancelled and replaced...'  -->
		<xsl:variable name="updated_xml_step2">
			<xsl:if test="$table_if = 'false'">
				<xsl:copy-of select="$updated_xml_step1"/>
			</xsl:if>
		</xsl:variable>

		<xsl:variable name="endTime2" select="java:getTime(java:java.util.Date.new())"/>
		<xsl:if test="$debug = 'true'">
			<xsl:message>DEBUG: processing time <xsl:value-of select="$endTime2 - $startTime2"/> msec.</xsl:message>
			<xsl:message>END updated_xml_step2</xsl:message>
			<!-- <redirect:write file="updated_xml_step2_{java:getTime(java:java.util.Date.new())}.xml">
				<xsl:copy-of select="$updated_xml_step2"/>
			</redirect:write> -->
		</xsl:if>

		<xsl:if test="$debug = 'true'"><xsl:message>START updated_xml_step3</xsl:message></xsl:if>
		<xsl:variable name="startTime3" select="java:getTime(java:java.util.Date.new())"/>

		<xsl:variable name="updated_xml_step3">
			<xsl:choose>
				<xsl:when test="$table_if = 'false'">
					<xsl:apply-templates select="xalan:nodeset($updated_xml_step2)" mode="update_xml_enclose_keep-together_within-line"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates select="." mode="update_xml_enclose_keep-together_within-line"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="endTime3" select="java:getTime(java:java.util.Date.new())"/>
		<xsl:if test="$debug = 'true'">
			<xsl:message>DEBUG: processing time <xsl:value-of select="$endTime3 - $startTime3"/> msec.</xsl:message>
			<xsl:message>END updated_xml_step3</xsl:message>
			<!-- <redirect:write file="updated_xml_step3_{java:getTime(java:java.util.Date.new())}.xml">
				<xsl:copy-of select="$updated_xml_step3"/>
			</redirect:write> -->
		</xsl:if>

		<!-- <xsl:if test="$debug = 'true'"><xsl:message>START copying updated_xml_step3</xsl:message></xsl:if>
		<xsl:variable name="startTime4" select="java:getTime(java:java.util.Date.new())"/>  -->
		<xsl:copy-of select="$updated_xml_step3"/>
		<!-- <xsl:variable name="endTime4" select="java:getTime(java:java.util.Date.new())"/>
		<xsl:if test="$debug = 'true'">
			<xsl:message>DEBUG: processing time <xsl:value-of select="$endTime4 - $startTime4"/> msec.</xsl:message>
			<xsl:message>END copying updated_xml_step3</xsl:message>
		</xsl:if> -->

	</xsl:template>

	<!-- =========================================================================== -->
	<!-- STEP1:  -->
	<!--   - Re-order elements in 'preface', 'sections' based on @displayorder -->
	<!--   - Put Section title in the correct position -->
	<!--   - Ignore 'span' without style -->
	<!--   - Remove semantic xml part -->
	<!--   - Remove image/emf (EMF vector image for Word) -->
	<!--   - add @id, redundant for table auto-layout algorithm -->
	<!--   - process 'passthrough' element -->
	<!--   - split math by element with @linebreak into maths -->
	<!--   - rename fmt-title to title, fmt-name to name and another changes to convert new presentation XML to  -->
	<!--   - old XML without significant changes in XSLT -->
	<!-- =========================================================================== -->
	<xsl:template match="@*|node()" mode="update_xml_step1">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<!-- change section's order based on @displayorder value -->
	<xsl:template match="mn:preface" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>

			<xsl:variable name="nodes_preface_">
				<xsl:for-each select="*">
					<node id="{@id}"/>
				</xsl:for-each>
			</xsl:variable>
			<xsl:variable name="nodes_preface" select="xalan:nodeset($nodes_preface_)"/>

			<xsl:for-each select="*">
				<xsl:sort select="@displayorder" data-type="number"/>

				<!-- process Section's title -->
				<xsl:variable name="preceding-sibling_id" select="$nodes_preface/node[@id = current()/@id]/preceding-sibling::node[1]/@id"/>
				<xsl:if test="$preceding-sibling_id != ''">
					<xsl:apply-templates select="parent::*/*[@type = 'section-title' and @id = $preceding-sibling_id and not(@displayorder)]" mode="update_xml_step1"/>
				</xsl:if>

				<xsl:choose>
					<xsl:when test="@type = 'section-title' and not(@displayorder)"><!-- skip, don't copy, because copied in above 'apply-templates' --></xsl:when>
					<xsl:otherwise>
						<xsl:apply-templates select="." mode="update_xml_step1"/>
					</xsl:otherwise>
				</xsl:choose>

			</xsl:for-each>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:sections" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>

			<xsl:variable name="nodes_sections_">
				<xsl:for-each select="*">
					<node id="{@id}"/>
				</xsl:for-each>
			</xsl:variable>
			<xsl:variable name="nodes_sections" select="xalan:nodeset($nodes_sections_)"/>

			<!-- move section 'Normative references' inside 'sections' -->
			<xsl:for-each select="* |      ancestor::mn:metanorma/mn:bibliography/mn:references[@normative='true'] |     ancestor::mn:metanorma/mn:bibliography/mn:clause[mn:references[@normative='true']]">
				<xsl:sort select="@displayorder" data-type="number"/>

				<!-- process Section's title -->
				<xsl:variable name="preceding-sibling_id" select="$nodes_sections/node[@id = current()/@id]/preceding-sibling::node[1]/@id"/>
				<xsl:if test="$preceding-sibling_id != ''">
					<xsl:apply-templates select="parent::*/*[@type = 'section-title' and @id = $preceding-sibling_id and not(@displayorder)]" mode="update_xml_step1"/>
				</xsl:if>

				<xsl:choose>
					<xsl:when test="@type = 'section-title' and not(@displayorder)"><!-- skip, don't copy, because copied in above 'apply-templates' --></xsl:when>
					<xsl:otherwise>
						<xsl:apply-templates select="." mode="update_xml_step1"/>
					</xsl:otherwise>
				</xsl:choose>

			</xsl:for-each>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:bibliography" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<!-- copy all elements from bibliography except 'Normative references' (moved to 'sections') -->
			<xsl:for-each select="*[not(@normative='true') and not(*[@normative='true'])]">
				<xsl:sort select="@displayorder" data-type="number"/>
				<xsl:apply-templates select="." mode="update_xml_step1"/>
			</xsl:for-each>
		</xsl:copy>
	</xsl:template>

	<!-- Example with 'class': <span class="stdpublisher">ISO</span> <span class="stddocNumber">10303</span>-<span class="stddocPartNumber">1</span>:<span class="stdyear">1994</span> -->
	<xsl:template match="mn:span[@style or @class = 'stdpublisher' or @class = 'stddocNumber' or @class = 'stddocPartNumber' or @class = 'stdyear' or @class = 'fmt-hi' or @class = 'horizontal' or @class = 'norotate' or @class = 'halffontsize']" mode="update_xml_step1" priority="2">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>
	<!-- Note: to enable the addition of character span markup with semantic styling for DIS Word output -->
	<xsl:template match="mn:span" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>
	<xsl:template match="mn:sections/mn:p[starts-with(@class, 'zzSTDTitle')]/mn:span[@class] | mn:sourcecode//mn:span[@class]" mode="update_xml_step1" priority="2">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<!-- remove semantic xml -->
	<xsl:template match="mn:metanorma-extension/mn:metanorma/mn:source" mode="update_xml_step1"/>

	<!-- remove UnitML elements, big section especially in BIPM xml -->
	<xsl:template match="mn:metanorma-extension/*[local-name() = 'UnitsML']" mode="update_xml_step1"/>

	<!-- remove image/emf -->
	<xsl:template match="mn:image//mn:emf" mode="update_xml_step1"/>

	<!-- https://github.com/metanorma/metanorma/issues/540 -->
	<xsl:template match="mn:image[mn:altsource]" priority="3" mode="update_xml_step1">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:choose>
				<xsl:when test="mn:altsource[contains(@tag, 'pdf')]">
					<xsl:apply-templates select="mn:altsource[contains(@tag, 'pdf')]/@*" mode="update_xml_step1"/>
					<xsl:apply-templates select="mn:altsource[contains(@tag, 'pdf')]/node()" mode="update_xml_step1"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates select="mn:altsource[contains(@tag, 'default')]/@*" mode="update_xml_step1"/>
					<xsl:apply-templates select="mn:altsource[contains(@tag, 'default')]/node()" mode="update_xml_step1"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:copy>
	</xsl:template>

	<!-- remove preprocess-xslt -->
	<xsl:template match="mn:preprocess-xslt" mode="update_xml_step1"/>

	<xsl:template match="mn:stem" mode="update_xml_step1"/>

	<xsl:template match="mn:fmt-stem" mode="update_xml_step1">
		<!-- <xsl:element name="stem" namespace="{$namespace_full}"> -->
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:choose>
				<xsl:when test="mn:semx and count(node()) = 1">
					<xsl:choose>
						<xsl:when test="not(.//mn:passthrough) and not(.//*[@linebreak])">
							<xsl:copy-of select="mn:semx/node()"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="mn:semx/node()" mode="update_xml_step1"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:when>
				<xsl:otherwise>
					<xsl:choose>
						<xsl:when test="not(.//mn:passthrough) and not(.//*[@linebreak])">
							<xsl:copy-of select="node()"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="node()" mode="update_xml_step1"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:copy>
		<!-- </xsl:element> -->
	</xsl:template>

	<xsl:template match="mn:image[not(.//mn:passthrough)] |        mn:bibdata[not(.//mn:passthrough)] |        mn:localized-strings" mode="update_xml_step1">
		<xsl:copy-of select="."/>
	</xsl:template>

	<!-- https://github.com/metanorma/isodoc/issues/651 -->
	<!-- mn:sourcecode[not(.//mn:passthrough) and not(.//mn:fmt-name)] -->
	<xsl:template match="mn:sourcecode" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates select="mn:fmt-name" mode="update_xml_step1"/>
			<xsl:choose>
				<xsl:when test="mn:fmt-sourcecode">
					<xsl:choose>
						<xsl:when test="mn:fmt-sourcecode[not(.//mn:passthrough)] and not(.//mn:fmt-name)">
							<xsl:copy-of select="mn:fmt-sourcecode/node()"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="mn:fmt-sourcecode/node()" mode="update_xml_step1"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:when>
				<xsl:otherwise> <!-- If fmt-sourcecode is not present -->
					<xsl:choose>
						<xsl:when test="not(.//mn:passthrough) and not(.//mn:fmt-name)">
							<xsl:copy-of select="node()"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates select="node()[not(self::mn:fmt-name)]" mode="update_xml_step1"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:copy>
	</xsl:template>

	<!-- https://github.com/metanorma/isodoc/issues/651 -->
	<xsl:template match="mn:figure[mn:fmt-figure]" mode="update_xml_step1" priority="2">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates select="mn:fmt-name" mode="update_xml_step1"/>
			<xsl:apply-templates select="mn:fmt-figure/node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<!-- https://github.com/metanorma/isodoc/issues/652 -->
	<xsl:template match="mn:quote/mn:source" mode="update_xml_step1"/>
	<xsl:template match="mn:quote/mn:author" mode="update_xml_step1"/>
	<xsl:template match="mn:amend" mode="update_xml_step1"/>
	<!-- https://github.com/metanorma/isodoc/issues/687 -->
	<xsl:template match="mn:source" mode="update_xml_step1"/>

	<xsl:template match="mn:metanorma-extension/mn:attachment" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:if test="1 = 2"> <!-- remove attachment/text(), because attachments added in the template 'addPDFUAmeta' before applying 'update_xml_step1' -->
				<xsl:variable name="name_filepath" select="concat($inputxml_basepath, @name)"/>
				<xsl:variable name="file_exists" select="normalize-space(java:exists(java:java.io.File.new($name_filepath)))"/>
				<xsl:if test="$file_exists = 'false'"> <!-- copy attachment content only if file on disk doesnt exist -->
					<xsl:value-of select="normalize-space(.)"/>
				</xsl:if>
			</xsl:if>
		</xsl:copy>
	</xsl:template>

	<!-- add @id, mandatory for table auto-layout algorithm -->
	<xsl:template match="*[self::mn:dl or self::mn:table][not(@id)]" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:call-template name="add_id"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<!-- prevent empty thead processing in XSL-FO, remove it -->
	<xsl:template match="mn:table/mn:thead[count(*) = 0]" mode="update_xml_step1"/>

	<xsl:template name="add_id">
		<xsl:if test="not(@id)">
			<!-- add @id - first element with @id plus '_element_name' -->
			<xsl:variable name="prefix_id_" select="(.//*[@id])[1]/@id"/>
			<xsl:variable name="prefix_id"><xsl:value-of select="$prefix_id_"/><xsl:if test="normalize-space($prefix_id_) = ''"><xsl:value-of select="generate-id()"/></xsl:if></xsl:variable>
			<xsl:variable name="document_suffix" select="ancestor::mn:metanorma/@document_suffix"/>
			<xsl:attribute name="id"><xsl:value-of select="concat($prefix_id, '_', local-name(), '_', $document_suffix)"/></xsl:attribute>
		</xsl:if>
	</xsl:template>

	<!-- optimization: remove clause if table_only_with_id isn't empty and clause doesn't contain table or dl with table_only_with_id -->
	<xsl:template match="*[self::mn:clause or self::mn:p or self::mn:definitions or self::mn:annex]" mode="update_xml_step1">
		<xsl:choose>
			<xsl:when test="($table_only_with_id != '' or $table_only_with_ids != '') and self::mn:p and (ancestor::*[self::mn:table or self::mn:dl or self::mn:toc])">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:when>
			<!-- for table auto-layout algorithm -->
			<xsl:when test="$table_only_with_id != '' and not(.//*[self::mn:table or self::mn:dl][@id = $table_only_with_id])">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
				</xsl:copy>
			</xsl:when>
			<!-- for table auto-layout algorithm -->
			<xsl:when test="$table_only_with_ids != '' and not(.//*[self::mn:table or self::mn:dl][contains($table_only_with_ids, concat(@id, ' '))])">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
				</xsl:copy>
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:variable name="regex_passthrough">.*\bpdf\b.*</xsl:variable>
	<xsl:template match="mn:passthrough" mode="update_xml_step1">
		<!-- <xsl:if test="contains(@formats, ' pdf ')"> -->
		<xsl:if test="normalize-space(java:matches(java:java.lang.String.new(@formats), $regex_passthrough)) = 'true'">
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:if>
	</xsl:template>

	<!-- split math by element with @linebreak into maths -->
	<xsl:template match="mathml:math[.//mathml:mo[@linebreak] or .//mathml:mspace[@linebreak]]" mode="update_xml_step1">
		<xsl:variable name="maths">
			<xsl:apply-templates select="." mode="mathml_linebreak"/>
		</xsl:variable>
		<xsl:copy-of select="$maths"/>
	</xsl:template>

	<!-- update new Presentation XML -->
	<xsl:template match="mn:title[following-sibling::*[1][self::mn:fmt-title]]" mode="update_xml_step1"/>
	<xsl:template match="mn:name[following-sibling::*[1][self::mn:fmt-name]]" mode="update_xml_step1"/>
	<xsl:template match="mn:section-title[following-sibling::*[1][self::mn:p][@type = 'section-title' or @type = 'floating-title']]" mode="update_xml_step1"/>
	<xsl:template match="mn:floating-title[following-sibling::*[1][self::mn:p][@type = 'section-title' or @type = 'floating-title']]" mode="update_xml_step1"/>
	<!-- <xsl:template match="mn:preferred[following-sibling::*[not(local-name() = 'preferred')][1][local-name() = 'fmt-preferred']]" mode="update_xml_step1"/> -->
	<xsl:template match="mn:preferred" mode="update_xml_step1"/>
	<!-- <xsl:template match="mn:admitted[following-sibling::*[not(local-name() = 'admitted')][1][local-name() = 'fmt-admitted']]" mode="update_xml_step1"/> -->
	<xsl:template match="mn:admitted" mode="update_xml_step1"/>
	<!-- <xsl:template match="mn:deprecates[following-sibling::*[not(local-name() = 'deprecates')][1][local-name() = 'fmt-deprecates']]" mode="update_xml_step1"/> -->
	<xsl:template match="mn:deprecates" mode="update_xml_step1"/>
	<xsl:template match="mn:related" mode="update_xml_step1"/>
	<!-- <xsl:template match="mn:definition[following-sibling::*[1][local-name() = 'fmt-definition']]" mode="update_xml_step1"/> -->
	<xsl:template match="mn:definition" mode="update_xml_step1"/>
	<!-- <xsl:template match="mn:termsource[following-sibling::*[1][local-name() = 'fmt-termsource']]" mode="update_xml_step1"/> -->
	<xsl:template match="mn:termsource" mode="update_xml_step1"/>

	<xsl:template match="mn:term[@unnumbered = 'true'][not(.//*[starts-with(local-name(), 'fmt-')])]" mode="update_xml_step1"/>

	<xsl:template match="mn:p[@type = 'section-title' or @type = 'floating-title'][preceding-sibling::*[1][self::mn:section-title or self::mn:floating-title]]" mode="update_xml_step1">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:copy-of select="preceding-sibling::*[1][self::mn:section-title or self::mn:floating-title]/@depth"/>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:fmt-title" mode="update_xml_step1">
		<!-- <xsl:element name="title" namespace="{$namespace_full}"> -->
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:call-template name="addNamedDestinationAttribute"/>

			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
		<!-- </xsl:element> -->
	</xsl:template>

	<xsl:template name="addNamedDestinationAttribute">
	<xsl:variable name="docnum"><xsl:number level="any" count="mn:metanorma"/></xsl:variable>
	<xsl:variable name="caption_label" select="translate(normalize-space(.//mn:span[@class = 'fmt-caption-label']), ' ()', '')"/>

	<xsl:variable name="named_dest_">
		<xsl:choose>
			<xsl:when test="count(ancestor::mn:figure) &gt; 1"/> <!-- prevent id 'a)' -->
			<xsl:when test="ancestor::mn:note or ancestor::mn:example or        ancestor::mn:termnote or ancestor::mn:termexample or        ancestor::mn:admonition"/>
			<xsl:when test="$caption_label = '' and parent::mn:foreword">
				<xsl:variable name="foreword_number"><xsl:number count="mn:foreword" level="any"/></xsl:variable>
				<xsl:if test="$foreword_number = 1">Foreword</xsl:if>
			</xsl:when>
			<xsl:when test="$caption_label = '' and parent::mn:introduction">
				<xsl:variable name="introduction_number"><xsl:number count="mn:introduction" level="any"/></xsl:variable>
				<xsl:if test="$introduction_number = 1">Introduction</xsl:if>
			</xsl:when>
			<xsl:when test="$caption_label = ''"/>
			<xsl:when test="../@unnumbered = 'true'"/>
			<xsl:when test="normalize-space(java:matches(java:java.lang.String.new($caption_label), '[\x21-\xFF]+')) = 'false'"/>
			<!-- 1.1 in Appendix 1 -->
			<xsl:otherwise>
				<xsl:if test="ancestor::mn:annex and string(number(substring($caption_label, 1, 1))) != 'NaN'">
					<xsl:variable name="annex_caption_label" select="translate(normalize-space(ancestor::mn:annex[1]/mn:fmt-title//mn:span[@class = 'fmt-caption-label']), ' ()', '')"/>
					<xsl:value-of select="concat($annex_caption_label, '_')"/>
				</xsl:if>
				<xsl:if test="parent::mn:formula">Formula</xsl:if>
				<xsl:value-of select="$caption_label"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable name="named_dest" select="normalize-space($named_dest_)"/>
	<xsl:if test="$named_dest != ''">
		<xsl:variable name="named_dest_doc_">
			<xsl:value-of select="$named_dest"/>
			<xsl:if test="$docnum != '1'">_<xsl:value-of select="$docnum"/></xsl:if>
		</xsl:variable>
		<xsl:variable name="named_dest_doc" select="normalize-space($named_dest_doc_)"/>
		<xsl:if test="not(key('kid', $named_dest_doc))"> <!-- if element with id '$named_dest_doc' doesn't exist in the document -->
			<xsl:attribute name="named_dest"><xsl:value-of select="normalize-space($named_dest_doc)"/></xsl:attribute>
		</xsl:if>
	</xsl:if>
	</xsl:template>

	<xsl:template match="mn:fmt-name" mode="update_xml_step1">
		<xsl:choose>
			<xsl:when test="local-name(..) = 'p' and ancestor::mn:table">
				<xsl:apply-templates mode="update_xml_step1"/>
			</xsl:when>
			<xsl:otherwise>
				<!-- <xsl:element name="name" namespace="{$namespace_full}"> -->
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:call-template name="addNamedDestinationAttribute"/>

					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
				<!-- </xsl:element> -->
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- https://github.com/metanorma/metanorma-iso/issues/1535 -->
	<xsl:template match="mn:ol[mn:fmt-ol]" mode="update_xml_step1">
		<xsl:apply-templates select="mn:fmt-ol" mode="update_xml_step1"/>
	</xsl:template>

	<xsl:template match="mn:ul[mn:fmt-ul]" mode="update_xml_step1">
		<xsl:apply-templates select="mn:fmt-ul" mode="update_xml_step1"/>
	</xsl:template>

	<!-- li/fmt-name -->
	<xsl:template match="mn:li/mn:fmt-name" priority="2" mode="update_xml_step1">
		<xsl:attribute name="label"><xsl:value-of select="."/></xsl:attribute>
		<xsl:attribute name="full">true</xsl:attribute>
	</xsl:template>

	<xsl:template match="mn:fmt-preferred[mn:p]" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>
	<xsl:template match="mn:fmt-preferred[not(mn:p)] | mn:fmt-preferred/mn:p" mode="update_xml_step1">
		<xsl:element name="fmt-preferred" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template>

	<xsl:template match="mn:fmt-admitted[mn:p]" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>
	<xsl:template match="mn:fmt-admitted[not(mn:p)] | mn:fmt-admitted/mn:p" mode="update_xml_step1">
		<xsl:element name="fmt-admitted" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template>

	<xsl:template match="mn:fmt-deprecates[mn:p]" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>
	<xsl:template match="mn:fmt-deprecates[not(mn:p)] | mn:fmt-deprecates/mn:p" mode="update_xml_step1">
		<xsl:element name="fmt-deprecates" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template>

	<!-- <xsl:template match="mn:fmt-definition" mode="update_xml_step1">
		<xsl:element name="definition" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template>
	
	<xsl:template match="mn:fmt-termsource" mode="update_xml_step1">
		<xsl:element name="termsource" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template>
	
	<xsl:template match="mn:fmt-source" mode="update_xml_step1">
		<xsl:element name="source" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template> -->

	<xsl:template match="mn:span[                @class = 'fmt-caption-label' or                 @class = 'fmt-element-name' or                @class = 'fmt-caption-delim' or                @class = 'fmt-autonum-delim' or                @class = 'fmt-clause-delim']" mode="update_xml_step1" priority="3">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>

	<xsl:template match="mn:semx[not(@element = 'name')]" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>

	<xsl:template match="mn:fmt-xref-label" mode="update_xml_step1"/>

	<xsl:template match="mn:requirement | mn:recommendation | mn:permission" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>

	<xsl:template match="mn:requirement/*[not(starts-with(local-name(), 'fmt-'))] |             mn:recommendation/*[not(starts-with(local-name(), 'fmt-'))] |              mn:permission/*[not(starts-with(local-name(), 'fmt-'))]" mode="update_xml_step1"/>

	<xsl:template match="mn:fmt-provision" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>

	<xsl:template match="mn:identifier" mode="update_xml_step1"/>
	<!-- <xsl:template match="mn:fmt-identifier" mode="update_xml_step1">
		<xsl:element name="identifier" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template> -->

	<xsl:template match="mn:concept" mode="update_xml_step1"/>

	<xsl:template match="mn:fmt-concept" mode="update_xml_step1">
		<xsl:apply-templates mode="update_xml_step1"/>
	</xsl:template>

	<xsl:template match="mn:eref" mode="update_xml_step1"/>

	<!-- <xsl:template match="mn:fmt-eref" mode="update_xml_step1">
		<xsl:element name="eref" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template> -->

	<xsl:template match="mn:xref" mode="update_xml_step1"/>

	<!-- <xsl:template match="mn:fmt-xref" mode="update_xml_step1">
		<xsl:element name="xref" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template> -->

	<xsl:template match="mn:link" mode="update_xml_step1"/>

	<!-- <xsl:template match="mn:fmt-link" mode="update_xml_step1">
		<xsl:element name="link" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template> -->

	<xsl:template match="mn:origin" mode="update_xml_step1"/>

	<!-- <xsl:template match="mn:fmt-origin" mode="update_xml_step1">
		<xsl:element name="origin" namespace="{$namespace_full}">
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:element>
	</xsl:template> -->

	<xsl:template match="mn:erefstack" mode="update_xml_step1"/>

	<xsl:template match="mn:svgmap" mode="update_xml_step1"/>

	<xsl:template match="mn:annotation-container" mode="update_xml_step1"/>

	<xsl:template match="mn:fmt-identifier[not(ancestor::*[local-name() = 'bibdata'])]//text()" mode="update_xml_step1">
		<xsl:element name="{$element_name_keep-together_within-line}" namespace="{$namespace_full}">
			<xsl:value-of select="."/>
		</xsl:element>
	</xsl:template>

	<xsl:template match="@semx-id | @anchor" mode="update_xml_step1"/>

	<xsl:template match="mn:pagebreak" mode="update_xml_step1">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:attribute name="from_source_xml">true</xsl:attribute>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<!-- END: update new Presentation XML -->

	<!-- =========================================================================== -->
	<!-- END STEP1: update_xml_step1 -->
	<!-- =========================================================================== -->

	<!-- =========================================================================== -->
	<!-- STEP MOVE PAGEBREAK: move <pagebreak/> at top level under 'preface' and 'sections' -->
	<!-- =========================================================================== -->
	<xsl:template match="@*|node()" mode="update_xml_step_move_pagebreak">
		<xsl:param name="page_sequence_at_top">false</xsl:param>
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="update_xml_step_move_pagebreak">
				<xsl:with-param name="page_sequence_at_top" select="$page_sequence_at_top"/>
			</xsl:apply-templates>
		</xsl:copy>
	</xsl:template>

	<!-- replace 'pagebreak' by closing tags + page_sequence and  opening page_sequence + tags -->
	<xsl:template match="mn:pagebreak[not(following-sibling::*[1][self::mn:pagebreak])]" mode="update_xml_step_move_pagebreak">
		<xsl:param name="page_sequence_at_top"/>
		<!-- <xsl:choose>
			<xsl:when test="ancestor::mn:sections">
			
			</xsl:when>
			<xsl:when test="ancestor::mn:annex">
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy-of select="."/>
			</xsl:otherwise>
		</xsl:choose> -->

		<!-- determine pagebreak is last element before </fo:flow> or not -->
		<xsl:variable name="isLast">
			<xsl:for-each select="ancestor-or-self::*[ancestor::mn:preface or ancestor::mn:sections or ancestor-or-self::mn:annex]">
				<xsl:if test="following-sibling::*">false</xsl:if>
			</xsl:for-each>
			<xsl:if test="@from_source_xml = 'true'">false</xsl:if>
		</xsl:variable>

		<xsl:if test="contains($isLast, 'false')">

			<xsl:variable name="orientation" select="normalize-space(@orientation)"/>

			<xsl:variable name="tree_">
				<xsl:call-template name="makeAncestorsElementsTree">
					<xsl:with-param name="page_sequence_at_top" select="$page_sequence_at_top"/>
				</xsl:call-template>
			</xsl:variable>
			<xsl:variable name="tree" select="xalan:nodeset($tree_)"/>

			<!-- close fo:page-sequence (closing preceding fo elements) -->
			<xsl:call-template name="insertClosingElements">
				<xsl:with-param name="tree" select="$tree"/>
			</xsl:call-template>

			<xsl:text disable-output-escaping="yes">&lt;/page_sequence&gt;</xsl:text>

			<!-- create a new page_sequence (opening elements) -->
			<xsl:text disable-output-escaping="yes">&lt;page_sequence xmlns="</xsl:text><xsl:value-of select="$namespace_full"/>"<xsl:if test="$orientation != ''"> orientation="<xsl:value-of select="$orientation"/>"</xsl:if>
			<xsl:text> xmlns:fox="http://xmlgraphics.apache.org/fop/extensions"</xsl:text>
			<!-- prevent for role="Part_continue" for last pagebreak in preface, sections, annex -->
			<xsl:if test="(ancestor::mn:preface and following::*[ancestor::mn:preface])     or (ancestor::mn:sections and following::*[ancestor::mn:sections])     or (ancestor::mn:annex and following::*[ancestor::mn:annex])"><xsl:text> role="NonStruct"</xsl:text></xsl:if>
			<xsl:text disable-output-escaping="yes">&gt;</xsl:text>

			<xsl:call-template name="insertOpeningElements">
				<xsl:with-param name="tree" select="$tree"/>
			</xsl:call-template>

		</xsl:if>
	</xsl:template>

	<xsl:template name="makeAncestorsElementsTree">
		<xsl:param name="page_sequence_at_top"/>

		<xsl:choose>
			<xsl:when test="$page_sequence_at_top = 'true'">
				<xsl:for-each select="ancestor::*[ancestor::mn:metanorma]">
					<element pos="{position()}">
						<xsl:copy-of select="@*[local-name() != 'id']"/>
						<xsl:value-of select="name()"/>
					</element>
				</xsl:for-each>
			</xsl:when>
			<xsl:otherwise>
				<xsl:for-each select="ancestor::*[ancestor::mn:preface or ancestor::mn:sections or ancestor-or-self::mn:annex]">
					<element pos="{position()}">
						<xsl:copy-of select="@*[local-name() != 'id']"/>
						<xsl:value-of select="name()"/>
					</element>
				</xsl:for-each>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertClosingElements">
		<xsl:param name="tree"/>
		<xsl:for-each select="$tree//element">
			<xsl:sort data-type="number" order="descending" select="@pos"/>
			<xsl:text disable-output-escaping="yes">&lt;/</xsl:text>
				<xsl:value-of select="."/>
			<xsl:text disable-output-escaping="yes">&gt;</xsl:text>
			<xsl:if test="$debug = 'true'">
				<xsl:message>&lt;/<xsl:value-of select="."/>&gt;</xsl:message>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="insertOpeningElements">
		<xsl:param name="tree"/>
		<xsl:param name="xmlns"/>
		<xsl:param name="add_continue">true</xsl:param>
		<xsl:for-each select="$tree//element">
			<xsl:text disable-output-escaping="yes">&lt;</xsl:text>
				<xsl:value-of select="."/>
				<xsl:for-each select="@*[local-name() != 'pos']">
					<xsl:text> </xsl:text>
					<xsl:value-of select="local-name()"/>
					<xsl:text>="</xsl:text>
					<xsl:value-of select="."/>
					<xsl:text>"</xsl:text>
				</xsl:for-each>
				<xsl:if test="position() = 1 and $add_continue = 'true'"> continue="true"</xsl:if>
				<xsl:if test="$add_continue = 'true'"> role="NonStruct"</xsl:if><!-- the condition 'xsl:if' to prevent the attribute role for math -->
				<xsl:if test="position() = 1 and $xmlns != ''"> xmlns="<xsl:value-of select="$xmlns"/>"</xsl:if>
				<xsl:if test="starts-with(., 'mn:')"> xmlns:mn="<xsl:value-of select="$namespace_full"/>"</xsl:if>
			<xsl:text disable-output-escaping="yes">&gt;</xsl:text>
			<xsl:if test="$debug = 'true'">
				<xsl:message>&lt;<xsl:value-of select="."/>&gt;</xsl:message>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>

	<!-- move full page width figures, tables at top level -->
	<xsl:template match="*[self::mn:figure or self::mn:table][normalize-space(@width) != 'text-width']" mode="update_xml_step_move_pagebreak">
		<xsl:param name="page_sequence_at_top">false</xsl:param>
		<xsl:choose>
			<xsl:when test="$layout_columns != 1">

				<xsl:variable name="tree_">
					<xsl:call-template name="makeAncestorsElementsTree">
						<xsl:with-param name="page_sequence_at_top" select="$page_sequence_at_top"/>
					</xsl:call-template>
				</xsl:variable>
				<xsl:variable name="tree" select="xalan:nodeset($tree_)"/>

				<xsl:call-template name="insertClosingElements">
					<xsl:with-param name="tree" select="$tree"/>
				</xsl:call-template>

				<!-- <xsl:copy-of select="."/> -->
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:attribute name="top-level">true</xsl:attribute>
					<xsl:copy-of select="node()"/>
				</xsl:copy>

				<xsl:call-template name="insertOpeningElements">
					<xsl:with-param name="tree" select="$tree"/>
				</xsl:call-template>

			</xsl:when>
			<xsl:otherwise>
				<xsl:copy-of select="."/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- =========================================================================== -->
	<!-- END STEP MOVE PAGEBREAK: move <pagebreak/> at top level under 'preface' and 'sections' -->
	<!-- =========================================================================== -->

	<!-- =========================================================================== -->
	<!-- XML UPDATE STEP: enclose standard's name into tag 'keep-together_within-line'  -->
	<!-- keep-together_within-line for: a/b, aaa/b, a/bbb, /b -->
	<!-- keep-together_within-line for: a.b, aaa.b, a.bbb, .b  in table's cell ONLY  -->
	<!-- =========================================================================== -->
	<!-- Example: <keep-together_within-line>ISO 10303-51</keep-together_within-line> -->
	<xsl:template match="@*|node()" mode="update_xml_enclose_keep-together_within-line">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="update_xml_enclose_keep-together_within-line"/>
		</xsl:copy>
	</xsl:template>

	<xsl:variable name="express_reference_separators">_.\</xsl:variable>
	<xsl:variable name="express_reference_characters" select="concat($upper,$lower,'1234567890',$express_reference_separators)"/>
	<xsl:variable name="regex_express_reference">(^([A-Za-z0-9_.\\]+)$)</xsl:variable>

	<xsl:variable name="element_name_keep-together_within-line">keep-together_within-line</xsl:variable>
	<xsl:variable name="tag_keep-together_within-line_open">###<xsl:value-of select="$element_name_keep-together_within-line"/>###</xsl:variable>
	<xsl:variable name="tag_keep-together_within-line_close">###/<xsl:value-of select="$element_name_keep-together_within-line"/>###</xsl:variable>

	<!-- \S matches any non-whitespace character (equivalent to [^\r\n\t\f\v ]) -->
	<!-- <xsl:variable name="regex_solidus_units">((\b((\S{1,3}\/\S+)|(\S+\/\S{1,3}))\b)|(\/\S{1,3})\b)</xsl:variable> -->
	<!-- add &lt; and &gt; to \S -->
	<xsl:variable name="regex_S">[^\r\n\t\f\v \&lt;&gt;\u3000-\u9FFF]</xsl:variable>
	<xsl:variable name="regex_solidus_units">((\b((<xsl:value-of select="$regex_S"/>{1,3}\/<xsl:value-of select="$regex_S"/>+)|(<xsl:value-of select="$regex_S"/>+\/<xsl:value-of select="$regex_S"/>{1,3}))\b)|(\/<xsl:value-of select="$regex_S"/>{1,3})\b)</xsl:variable>

	<xsl:variable name="non_white_space">[^\s\u3000-\u9FFF]</xsl:variable>
	<xsl:variable name="regex_dots_units">((\b((<xsl:value-of select="$non_white_space"/>{1,3}\.<xsl:value-of select="$non_white_space"/>+)|(<xsl:value-of select="$non_white_space"/>+\.<xsl:value-of select="$non_white_space"/>{1,3}))\b)|(\.<xsl:value-of select="$non_white_space"/>{1,3})\b)</xsl:variable>

	<xsl:template match="text()[not( (ancestor::mn:bibdata and not(ancestor::mn:title)) or      ancestor::mn:fmt-link[not(contains(normalize-space(),' '))] or      ancestor::mn:sourcecode or      (ancestor::mn:tt and ancestor::mn:table and string-length() &gt; 20) or     ancestor::*[local-name() = 'math'] or     ancestor::*[local-name() = 'svg'] or     ancestor::mn:name or (ancestor::mn:fmt-name and not(ancestor::mn:semx[@element = 'name'])) or     starts-with(., 'http://') or starts-with(., 'https://') or starts-with(., 'www.') or normalize-space() = '' )]" name="keep_together_standard_number" mode="update_xml_enclose_keep-together_within-line">

		<xsl:variable name="parent" select="local-name(..)"/>

		<xsl:if test="1 = 2"> <!-- alternative variant -->

			<xsl:variable name="regexs">
				<!-- enclose standard's number into tag 'keep-together_within-line' -->
				<xsl:if test="not(ancestor::mn:table)"><regex><xsl:value-of select="$regex_standard_reference"/></regex></xsl:if>
				<!-- if EXPRESS reference -->
				<!-- keep-together_within-line for: a/b, aaa/b, a/bbb, /b -->
				<regex><xsl:value-of select="$regex_solidus_units"/></regex>
				<!-- keep-together_within-line for: a.b, aaa.b, a.bbb, .b  in table's cell ONLY -->
				<xsl:if test="ancestor::*[self::mn:td or self::mn:th]">
					<regex><xsl:value-of select="$regex_dots_units"/></regex>
				</xsl:if>
			</xsl:variable>

			<xsl:variable name="regex_replacement"><xsl:text>(</xsl:text>
				<xsl:for-each select="xalan:nodeset($regexs)/regex">
					<xsl:value-of select="."/>
					<xsl:if test="position() != last()">|</xsl:if>
				</xsl:for-each>
				<xsl:text>)</xsl:text>
			</xsl:variable>

			<!-- regex_replacement='<xsl:value-of select="$regex_replacement"/>' -->

			<xsl:variable name="text_replaced" select="java:replaceAll(java:java.lang.String.new(.), $regex_replacement, concat($tag_keep-together_within-line_open,'$1',$tag_keep-together_within-line_close))"/>

			<!-- text_replaced='<xsl:value-of select="$text_replaced"/>' -->

			<xsl:call-template name="replace_text_tags">
				<xsl:with-param name="tag_open" select="$tag_keep-together_within-line_open"/>
				<xsl:with-param name="tag_close" select="$tag_keep-together_within-line_close"/>
				<xsl:with-param name="text" select="$text_replaced"/>
			</xsl:call-template>
		</xsl:if>

		<xsl:if test="1 = 1">

		<!-- enclose standard's number into tag 'keep-together_within-line' -->
		<xsl:variable name="text">
			<xsl:element name="text" namespace="{$namespace_full}">
				<xsl:choose>
					<xsl:when test="ancestor::mn:table and not(ancestor::mn:fmt-name)"><xsl:value-of select="."/></xsl:when> <!-- no need enclose standard's number into tag 'keep-together_within-line' in table cells -->
					<xsl:otherwise>
						<xsl:variable name="text_" select="java:replaceAll(java:java.lang.String.new(.), $regex_standard_reference, concat($tag_keep-together_within-line_open,'$1',$tag_keep-together_within-line_close))"/>
						<!-- <xsl:value-of select="$text__"/> -->

						<xsl:call-template name="replace_text_tags">
							<xsl:with-param name="tag_open" select="$tag_keep-together_within-line_open"/>
							<xsl:with-param name="tag_close" select="$tag_keep-together_within-line_close"/>
							<xsl:with-param name="text" select="$text_"/>
						</xsl:call-template>

					</xsl:otherwise>
				</xsl:choose>
			</xsl:element>
		</xsl:variable>

		<xsl:variable name="text2">
			<xsl:element name="text" namespace="{$namespace_full}">
				<xsl:for-each select="xalan:nodeset($text)/*[local-name() = 'text']/node()"><xsl:copy-of select="."/>
				</xsl:for-each>
			</xsl:element>
		</xsl:variable>

		<!-- keep-together_within-line for: a/b, aaa/b, a/bbb, /b -->
		<xsl:variable name="text3">
			<xsl:element name="text" namespace="{$namespace_full}">
				<xsl:for-each select="xalan:nodeset($text2)/*[local-name() = 'text']/node()">
					<xsl:choose>
						<xsl:when test="self::text()">
							<xsl:variable name="text_units" select="java:replaceAll(java:java.lang.String.new(.),$regex_solidus_units,concat($tag_keep-together_within-line_open,'$1',$tag_keep-together_within-line_close))"/>
							<!-- <xsl:variable name="text_units">
								<xsl:element name="text" namespace="{$namespace_full}"> -->
									<xsl:call-template name="replace_text_tags">
										<xsl:with-param name="tag_open" select="$tag_keep-together_within-line_open"/>
										<xsl:with-param name="tag_close" select="$tag_keep-together_within-line_close"/>
										<xsl:with-param name="text" select="$text_units"/>
									</xsl:call-template>
								<!-- </xsl:element>
							</xsl:variable>
							<xsl:copy-of select="xalan:nodeset($text_units)/*[local-name() = 'text']/node()"/> -->
						</xsl:when>
						<xsl:otherwise><xsl:copy-of select="."/></xsl:otherwise> <!-- copy 'as-is' for <fo:inline keep-together.within-line="always" ...  -->
					</xsl:choose>
				</xsl:for-each>
			</xsl:element>
		</xsl:variable>

		<xsl:choose>
			<xsl:when test="ancestor::*[local-name() = 'td' or local-name() = 'th']">
				<!-- keep-together_within-line for: a.b, aaa.b, a.bbb, .b  in table's cell ONLY -->
				<xsl:for-each select="xalan:nodeset($text3)/*[local-name() = 'text']/node()">
					<xsl:choose>
						<xsl:when test="self::text()">
							<xsl:variable name="text_dots" select="java:replaceAll(java:java.lang.String.new(.),$regex_dots_units,concat($tag_keep-together_within-line_open,'$1',$tag_keep-together_within-line_close))"/>
							<!-- <xsl:variable name="text_dots">
								<xsl:element name="text" namespace="{$namespace_full}"> -->
									<xsl:call-template name="replace_text_tags">
										<xsl:with-param name="tag_open" select="$tag_keep-together_within-line_open"/>
										<xsl:with-param name="tag_close" select="$tag_keep-together_within-line_close"/>
										<xsl:with-param name="text" select="$text_dots"/>
									</xsl:call-template>
								<!-- </xsl:element>
							</xsl:variable>
							<xsl:copy-of select="xalan:nodeset($text_dots)/*[local-name() = 'text']/node()"/> -->
						</xsl:when>
						<xsl:otherwise><xsl:copy-of select="."/></xsl:otherwise> <!-- copy 'as-is' for <fo:inline keep-together.within-line="always" ...  -->
					</xsl:choose>
				</xsl:for-each>
			</xsl:when>
			<xsl:otherwise><xsl:copy-of select="xalan:nodeset($text3)/*[local-name() = 'text']/node()"/></xsl:otherwise>
		</xsl:choose>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:fmt-stem | mn:image" mode="update_xml_enclose_keep-together_within-line">
		<xsl:copy-of select="."/>
	</xsl:template>

	<xsl:template match="mn:semx" mode="update_xml_enclose_keep-together_within-line">
		<xsl:apply-templates mode="update_xml_enclose_keep-together_within-line"/>
	</xsl:template>

	<xsl:template name="replace_text_tags">
		<xsl:param name="tag_open"/>
		<xsl:param name="tag_close"/>
		<xsl:param name="text"/>
		<xsl:choose>
			<xsl:when test="contains($text, $tag_open)">
				<xsl:value-of select="substring-before($text, $tag_open)"/>
				<xsl:variable name="text_after" select="substring-after($text, $tag_open)"/>

				<xsl:element name="{substring-before(substring-after($tag_open, '###'),'###')}" namespace="{$namespace_full}">
					<xsl:value-of select="substring-before($text_after, $tag_close)"/>
				</xsl:element>

				<xsl:call-template name="replace_text_tags">
					<xsl:with-param name="tag_open" select="$tag_open"/>
					<xsl:with-param name="tag_close" select="$tag_close"/>
					<xsl:with-param name="text" select="substring-after($text_after, $tag_close)"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="$text"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- ===================================== -->
	<!-- END XML UPDATE STEP: enclose standard's name into tag 'keep-together_within-line'  -->
	<!-- ===================================== -->

	<!-- Example:
	<metanorma>
		<preface>
			<page_sequence>
				<clause...
			</page_sequence>
			<page_sequence>
				<clause...
			</page_sequence>
		</preface>
		<sections>
			<page_sequence>
				<clause...
			</page_sequence>
			<page_sequence>
				<clause...
			</page_sequence>
		</sections>
		<page_sequence>
			<annex ..
		</page_sequence>
		<page_sequence>
			<annex ..
		</page_sequence>
	</metanorma>
	-->
	<xsl:template name="processPrefaceAndMainSectionsDefault_items">

		<xsl:variable name="updated_xml_step_move_pagebreak">
			<xsl:element name="{$root_element}" namespace="{$namespace_full}">
				<xsl:call-template name="copyCommonElements"/>
				<xsl:call-template name="insertPrefaceSectionsPageSequences"/>
				<xsl:call-template name="insertMainSectionsPageSequences"/>
			</xsl:element>
		</xsl:variable>

		<xsl:variable name="updated_xml_step_move_pagebreak_filename" select="concat($output_path,'_main_', java:getTime(java:java.util.Date.new()), '.xml')"/>

		<redirect:write file="{$updated_xml_step_move_pagebreak_filename}">
			<xsl:copy-of select="$updated_xml_step_move_pagebreak"/>
		</redirect:write>

		<xsl:copy-of select="document($updated_xml_step_move_pagebreak_filename)"/>

		<xsl:if test="$debug = 'true'">
			<redirect:write file="page_sequence_preface_and_main.xml">
				<xsl:copy-of select="$updated_xml_step_move_pagebreak"/>
			</redirect:write>
		</xsl:if>

		<xsl:call-template name="deleteFile">
			<xsl:with-param name="filepath" select="$updated_xml_step_move_pagebreak_filename"/>
		</xsl:call-template>
	</xsl:template> <!-- END: processPrefaceAndMainSectionsDefault_items -->

	<xsl:template name="insertPrefaceSectionsPageSequences">
		<xsl:element name="preface" namespace="{$namespace_full}"> <!-- save context element -->
			<xsl:element name="page_sequence" namespace="{$namespace_full}">
				<xsl:for-each select="/*/mn:preface/*[not(self::mn:note or self::mn:admonition)]">
					<xsl:sort select="@displayorder" data-type="number"/>
					<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
				</xsl:for-each>
			</xsl:element>
		</xsl:element>
	</xsl:template> <!-- END: insertPrefaceSectionsPageSequences -->

	<xsl:template name="insertMainSectionsPageSequences">

		<xsl:call-template name="insertSectionsInPageSequence"/>

		<xsl:element name="page_sequence" namespace="{$namespace_full}">
			<xsl:for-each select="/*/mn:annex">
				<xsl:sort select="@displayorder" data-type="number"/>
				<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
			</xsl:for-each>
		</xsl:element>

		<xsl:element name="page_sequence" namespace="{$namespace_full}">
			<xsl:element name="bibliography" namespace="{$namespace_full}"> <!-- save context element -->
				<xsl:for-each select="/*/mn:bibliography/*[not(@normative='true')] |            /*/mn:bibliography/mn:clause[mn:references[not(@normative='true')]]">
					<xsl:sort select="@displayorder" data-type="number"/>
					<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
				</xsl:for-each>
			</xsl:element>
		</xsl:element>
	</xsl:template> <!-- END: insertMainSectionsPageSequences -->

	<xsl:template name="insertSectionsInPageSequence">
		<xsl:element xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="sections" namespace="{$namespace_full}"> <!-- save context element -->
			<xsl:element name="page_sequence" namespace="{$namespace_full}">
				<xsl:for-each select="/*/mn:sections/* | /*/mn:bibliography/mn:references[@normative='true']">
					<xsl:sort select="@displayorder" data-type="number"/>
					<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
				</xsl:for-each>
				<xsl:for-each select="/*/mn:bibliography/*[not(@normative='true')] |           /*/mn:bibliography/mn:clause[mn:references[not(@normative='true')]]">
					<!-- note: mn:reference with 'Further reading; doesn't contain @displayorder, therefore xsl:sort omitted -->
					<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
				</xsl:for-each>
			</xsl:element>
		</xsl:element>
	</xsl:template>

	<xsl:template name="insertMainSectionsInSeparatePageSequences">
		<xsl:element name="sections" namespace="{$namespace_full}"> <!-- save context element -->
			<xsl:for-each select="/*/mn:sections/* | /*/mn:bibliography/mn:references[@normative='true']">
				<xsl:sort select="@displayorder" data-type="number"/>
				<xsl:element name="page_sequence" namespace="{$namespace_full}">
					<xsl:attribute name="main_page_sequence"/>
					<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
				</xsl:element>
			</xsl:for-each>
		</xsl:element>

		<xsl:call-template name="insertAnnexAndBibliographyInSeparatePageSequences"/>

		<!-- <xsl:call-template name="insertBibliographyInSeparatePageSequences"/> -->

		<!-- <xsl:call-template name="insertIndexInSeparatePageSequences"/> -->
	</xsl:template> <!-- END: insertMainSectionsInSeparatePageSequences -->

	<xsl:template name="insertAnnexAndBibliographyInSeparatePageSequences">
		<xsl:for-each select="/*/mn:annex |           /*/mn:bibliography/*[not(@normative='true')] |           /*/mn:bibliography/mn:clause[mn:references[not(@normative='true')]] |          /*/mn:indexsect">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:choose>
				<xsl:when test="self::mn:annex or self::mn:indexsect">
					<xsl:element name="page_sequence" namespace="{$namespace_full}">
						<xsl:attribute name="main_page_sequence"/>
						<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
					</xsl:element>
				</xsl:when>
				<xsl:otherwise> <!-- bibliography -->
					<xsl:element name="bibliography" namespace="{$namespace_full}"> <!-- save context element -->
						<xsl:element name="page_sequence" namespace="{$namespace_full}">
							<xsl:attribute name="main_page_sequence"/>
							<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
						</xsl:element>
					</xsl:element>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="insertAnnexInSeparatePageSequences">
		<xsl:for-each select="/*/mn:annex">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:element name="page_sequence" namespace="{$namespace_full}">
				<xsl:attribute name="main_page_sequence"/>
				<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak"/>
			</xsl:element>
		</xsl:for-each>
	</xsl:template>
	<xsl:template name="insertBibliographyInSeparatePageSequences"/>
	<xsl:template name="insertIndexInSeparatePageSequences">
		<xsl:for-each select="/*/mn:indexsect">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:element name="page_sequence" namespace="{$namespace_full}">
				<xsl:attribute name="main_page_sequence"/>

				<!-- from common <xsl:template name="index-pages"> -->
				<xsl:variable name="docid">
					<xsl:call-template name="getDocumentId"/>
				</xsl:variable>

				<xsl:variable name="current_document_index_id">
					<xsl:apply-templates select="." mode="index_add_id">
						<xsl:with-param name="docid" select="$docid"/>
					</xsl:apply-templates>
				</xsl:variable>
				<xsl:variable name="current_document_index">
					<xsl:apply-templates select="xalan:nodeset($current_document_index_id)" mode="index_update"/>
				</xsl:variable>

				<!-- xalan:nodeset($current_document_index) -->
				<xsl:apply-templates select="xalan:nodeset($current_document_index)" mode="update_xml_step_move_pagebreak"/>
			</xsl:element>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="processAllSectionsDefault_items">
		<xsl:variable name="updated_xml_step_move_pagebreak">
			<xsl:element name="{$root_element}" namespace="{$namespace_full}">
				<xsl:call-template name="copyCommonElements"/>
				<xsl:element name="page_sequence" namespace="{$namespace_full}">
					<xsl:call-template name="insertPrefaceSections"/>
					<xsl:call-template name="insertMainSections"/>
				</xsl:element>
			</xsl:element>
		</xsl:variable>

		<xsl:variable name="updated_xml_step_move_pagebreak_filename" select="concat($output_path,'_preface_and_main_', java:getTime(java:java.util.Date.new()), '.xml')"/>
		<!-- <xsl:message>updated_xml_step_move_pagebreak_filename=<xsl:value-of select="$updated_xml_step_move_pagebreak_filename"/></xsl:message>
		<xsl:message>start write updated_xml_step_move_pagebreak_filename</xsl:message> -->
		<redirect:write file="{$updated_xml_step_move_pagebreak_filename}">
			<xsl:copy-of select="$updated_xml_step_move_pagebreak"/>
		</redirect:write>
		<!-- <xsl:message>end write updated_xml_step_move_pagebreak_filename</xsl:message> -->

		<xsl:copy-of select="document($updated_xml_step_move_pagebreak_filename)"/>

		<!-- TODO: instead of 
		<xsl:for-each select=".//mn:page_sequence[normalize-space() != '' or .//image or .//svg]">
		in each template, add removing empty page_sequence here
		-->

		<xsl:if test="$debug = 'true'">
			<redirect:write file="page_sequence_preface_and_main.xml">
				<xsl:copy-of select="$updated_xml_step_move_pagebreak"/>
			</redirect:write>
		</xsl:if>

		<!-- <xsl:message>start delete updated_xml_step_move_pagebreak_filename</xsl:message> -->
		<xsl:call-template name="deleteFile">
			<xsl:with-param name="filepath" select="$updated_xml_step_move_pagebreak_filename"/>
		</xsl:call-template>
		<!-- <xsl:message>end delete updated_xml_step_move_pagebreak_filename</xsl:message> -->
	</xsl:template> <!-- END: processAllSectionsDefault_items -->

	<xsl:template name="insertPrefaceSections">
		<xsl:element name="preface" namespace="{$namespace_full}"> <!-- save context element -->
			<xsl:for-each select="/*/mn:preface/*[not(self::mn:note or self::mn:admonition)]">
				<xsl:sort select="@displayorder" data-type="number"/>
				<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak">
					<xsl:with-param name="page_sequence_at_top">true</xsl:with-param>
				</xsl:apply-templates>
			</xsl:for-each>
		</xsl:element>
	</xsl:template>

	<xsl:template name="insertMainSections">
		<xsl:element name="sections" namespace="{$namespace_full}"> <!-- save context element -->

			<xsl:for-each select="/*/mn:sections/* | /*/mn:bibliography/mn:references[@normative='true']">
				<xsl:sort select="@displayorder" data-type="number"/>
				<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak">
					<xsl:with-param name="page_sequence_at_top">true</xsl:with-param>
				</xsl:apply-templates>
			</xsl:for-each>
		</xsl:element>

		<xsl:for-each select="/*/mn:annex">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak">
					<xsl:with-param name="page_sequence_at_top">true</xsl:with-param>
				</xsl:apply-templates>
		</xsl:for-each>

		<xsl:element name="bibliography" namespace="{$namespace_full}"> <!-- save context element -->
			<xsl:for-each select="/*/mn:bibliography/*[not(@normative='true')] |           /*/mn:bibliography/mn:clause[mn:references[not(@normative='true')]]">
				<xsl:sort select="@displayorder" data-type="number"/>
				<xsl:apply-templates select="." mode="update_xml_step_move_pagebreak">
					<xsl:with-param name="page_sequence_at_top">true</xsl:with-param>
				</xsl:apply-templates>
			</xsl:for-each>
		</xsl:element>
	</xsl:template>

	<xsl:template name="cover-pages">
		<xsl:param name="num"/>
		<xsl:call-template name="cover-page">
			<xsl:with-param name="num" select="$num"/>
		</xsl:call-template>
	</xsl:template>

	<!-- insert cover page image -->
	<!-- background cover image -->
	<xsl:template name="insertBackgroundPageImage">
		<xsl:param name="number">1</xsl:param>
		<xsl:param name="name">coverpage-image</xsl:param>
		<xsl:param name="suffix"/>
		<xsl:variable name="num" select="number($number)"/>
		<!-- background image -->
		<fo:block-container absolute-position="fixed" left="0mm" top="0mm" font-size="0" id="__internal_layout__coverpage{$suffix}_{$name}_{$number}_{generate-id()}">
			<fo:block>
				<xsl:for-each select="/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/*[local-name() = $name][1]/mn:image[$num]">

					<xsl:call-template name="insertPageImage"/>

				</xsl:for-each>
			</fo:block>
		</fo:block-container>
	</xsl:template>

	<!-- for https://github.com/metanorma/mn-native-pdf/issues/845 -->
	<xsl:template name="insertCoverPageFullImage">
		<xsl:param name="name">coverpage-image</xsl:param>
		<xsl:for-each select="//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/*[local-name() = $name][1]/mn:image">
			<fo:page-sequence master-reference="cover-page" force-page-count="no-force" initial-page-number="1">
				<fo:flow flow-name="xsl-region-body">
					<xsl:call-template name="insertBackgroundPageImage">
						<xsl:with-param name="number" select="position()"/>
					</xsl:call-template>
				</fo:flow>
			</fo:page-sequence>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="insertPageImage">
		<xsl:param name="svg_content_height" select="$pageHeight"/>
		<xsl:param name="bitmap_width" select="$pageWidth"/>
		<xsl:choose>
			<xsl:when test="*[local-name() = 'svg'] or java:endsWith(java:java.lang.String.new(@src), '.svg')">
				<fo:instream-foreign-object fox:alt-text="Image Front" fox:placement="Block">
					<xsl:attribute name="content-height"><xsl:value-of select="$svg_content_height"/>mm</xsl:attribute>
					<xsl:call-template name="getSVG"/>
				</fo:instream-foreign-object>
			</xsl:when>
			<xsl:when test="starts-with(@src, 'data:application/pdf;base64')">
				<fo:external-graphic src="{@src}" fox:alt-text="Image Front" fox:placement="Block"/>
			</xsl:when>
			<xsl:otherwise> <!-- bitmap image -->
				<xsl:variable name="coverimage_src" select="normalize-space(@src)"/>
				<xsl:if test="$coverimage_src != ''">
					<xsl:variable name="coverpage">
						<xsl:call-template name="getImageURL">
							<xsl:with-param name="src" select="$coverimage_src"/>
						</xsl:call-template>
					</xsl:variable>
					<fo:external-graphic src="{$coverpage}" width="{$bitmap_width}mm" content-height="scale-to-fit" scaling="uniform" fox:alt-text="Image Front" fox:placement="Block"/>
				</xsl:if>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getImageURL">
		<xsl:param name="src"/>
		<xsl:choose>
			<xsl:when test="starts-with($src, 'data:image')">
				<xsl:value-of select="$src"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="src_external"><xsl:call-template name="getImageSrcExternal"/></xsl:variable>
				<xsl:value-of select="concat('url(file:///', $src_external, ')')"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getSVG">
		<xsl:choose>
			<xsl:when test="*[local-name() = 'svg']">
				<xsl:apply-templates select="*[local-name() = 'svg']" mode="svg_update"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="svg_content" select="document(@src)"/>
				<xsl:for-each select="xalan:nodeset($svg_content)/node()">
					<xsl:apply-templates select="." mode="svg_update"/>
				</xsl:for-each>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- END: insert cover page image -->

	<!-- boilerplate sections styles -->
	<xsl:attribute-set name="copyright-statement-style">
	</xsl:attribute-set> <!-- copyright-statement-style -->

	<xsl:template name="refine_copyright-statement-style">
	</xsl:template>

	<xsl:attribute-set name="copyright-statement-title-style">
	</xsl:attribute-set> <!-- copyright-statement-title-style -->

	<xsl:template name="refine_copyright-statement-title-style">
	</xsl:template>

	<xsl:attribute-set name="copyright-statement-p-style">
	</xsl:attribute-set> <!-- copyright-statement-p-style -->

	<xsl:template name="refine_copyright-statement-p-style">

	</xsl:template>

	<xsl:attribute-set name="license-statement-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set> <!-- license-statement-style -->

	<xsl:template name="refine_license-statement-style">
	</xsl:template>

	<xsl:attribute-set name="license-statement-title-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set> <!-- license-statement-title-style -->

	<xsl:template name="refine_license-statement-title-style">
	</xsl:template>

	<xsl:attribute-set name="license-statement-p-style">
	</xsl:attribute-set> <!-- license-statement-p-style -->

	<xsl:template name="refine_license-statement-p-style">

	</xsl:template>

	<xsl:attribute-set name="legal-statement-style">
	</xsl:attribute-set> <!-- legal-statement-style -->

	<xsl:template name="refine_legal-statement-style">
	</xsl:template>

	<xsl:attribute-set name="legal-statement-title-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set> <!-- legal-statement-title-style -->

	<xsl:template name="refine_legal-statement-title-style">
	</xsl:template>

	<xsl:attribute-set name="legal-statement-p-style">
	</xsl:attribute-set> <!-- legal-statement-p-style -->

	<xsl:template name="refine_legal-statement-p-style">
		<xsl:if test="@align">
			<xsl:attribute name="text-align">
				<xsl:value-of select="@align"/>
			</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="feedback-statement-style">
	</xsl:attribute-set> <!-- feedback-statement-style -->

	<xsl:template name="refine_feedback-statement-style">
	</xsl:template>

	<xsl:attribute-set name="feedback-statement-title-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set> <!-- feedback-statement-title-style -->

	<xsl:template name="refine_feedback-statement-title-style">
	</xsl:template>

	<xsl:attribute-set name="feedback-statement-p-style">
	</xsl:attribute-set> <!-- feedback-statement-p-style -->

	<xsl:template name="refine_feedback-statement-p-style">
	</xsl:template>

	<!-- End boilerplate sections styles -->

	<!-- ================================= -->
	<!-- Preface boilerplate sections processing -->
	<!-- ================================= -->
	<xsl:template match="mn:copyright-statement">
		<fo:block xsl:use-attribute-sets="copyright-statement-style" role="SKIP">
			<xsl:call-template name="refine_copyright-statement-style"/>

			<xsl:apply-templates/>
		</fo:block>
	</xsl:template> <!-- copyright-statement -->

	<xsl:template match="mn:copyright-statement//mn:fmt-title">
		<!-- process in the template 'title' -->
		<xsl:call-template name="title"/>
	</xsl:template> <!-- copyright-statement//title -->

	<xsl:template match="mn:copyright-statement//mn:p">
		<!-- process in the template 'paragraph' -->
		<xsl:call-template name="paragraph"/>
	</xsl:template> <!-- copyright-statement//p -->

	<xsl:template match="mn:license-statement">
		<fo:block xsl:use-attribute-sets="license-statement-style">
			<xsl:call-template name="refine_license-statement-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template> <!-- license-statement -->

	<xsl:template match="mn:license-statement//mn:fmt-title">
		<!-- process in the template 'title' -->
		<xsl:call-template name="title"/>
	</xsl:template> <!-- license-statement/title -->

	<xsl:template match="mn:license-statement//mn:p">
		<!-- process in the template 'paragraph' -->
		<xsl:call-template name="paragraph"/>
	</xsl:template> <!-- license-statement/p -->

	<xsl:template match="mn:legal-statement">
		<xsl:param name="isLegacy">false</xsl:param>
		<fo:block xsl:use-attribute-sets="legal-statement-style">
			<xsl:call-template name="refine_legal-statement-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template> <!-- legal-statement -->

	<xsl:template match="mn:legal-statement//mn:fmt-title">
		<!-- process in the template 'title' -->
		<xsl:call-template name="title"/>

	</xsl:template> <!-- legal-statement/title -->

	<xsl:template match="mn:legal-statement//mn:p">
		<xsl:param name="margin"/>
		<!-- process in the template 'paragraph' -->
		<xsl:call-template name="paragraph">
			<xsl:with-param name="margin" select="$margin"/>
		</xsl:call-template>
	</xsl:template> <!-- legal-statement/p -->

	<xsl:template match="mn:feedback-statement">
		<fo:block xsl:use-attribute-sets="feedback-statement-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template> <!-- feedback-statement -->

	<xsl:template match="mn:feedback-statement//mn:fmt-title">
		<!-- process in the template 'title' -->
		<xsl:call-template name="title"/>
	</xsl:template>

	<xsl:template match="mn:feedback-statement//mn:p">
		<xsl:param name="skip_id">false</xsl:param>
		<xsl:param name="margin"/>
		<!-- process in the template 'paragraph' -->
		<xsl:call-template name="paragraph">
			<xsl:with-param name="skip_id" select="$skip_id"/>
			<xsl:with-param name="margin" select="$margin"/>
		</xsl:call-template>
	</xsl:template>

	<!-- ================================= -->
	<!-- END Preface boilerplate sections processing -->
	<!-- ================================= -->

	<xsl:attribute-set name="link-style">
		<xsl:attribute name="color">blue</xsl:attribute>
		<xsl:attribute name="text-decoration">underline</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_link-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_corporate_blue"/></xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:attribute name="color">black</xsl:attribute>
			<xsl:attribute name="font-weight">bold</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_link-style -->

	<xsl:template match="mn:fmt-link" name="link">
		<xsl:variable name="target_normalized" select="translate(@target, '\', '/')"/>
		<xsl:variable name="target_attachment_name" select="substring-after($target_normalized, '_attachments/')"/>
		<xsl:variable name="isLinkToEmbeddedFile" select="normalize-space(@attachment = 'true' and $pdfAttachmentsList//attachment[@filename = current()/@target])"/>
		<xsl:variable name="target">
			<xsl:choose>
				<xsl:when test="@updatetype = 'true'">
					<xsl:value-of select="concat(normalize-space(@target), '.pdf')"/>
				</xsl:when>
				<!-- link to the PDF attachment -->
				<xsl:when test="$isLinkToEmbeddedFile = 'true'">
					<xsl:variable name="target_file" select="java:org.metanorma.fop.Util.getFilenameFromPath(@target)"/>
					<xsl:value-of select="concat('url(embedded-file:', $target_file, ')')"/>
				</xsl:when>
				<!-- <xsl:when test="starts-with($target_normalized, '_') and contains($target_normalized, '_attachments/') and $pdfAttachmentsList//attachment[@filename = $target_attachment_name]">
					<xsl:value-of select="concat('url(embedded-file:', $target_attachment_name, ')')"/>
				</xsl:when>
				<xsl:when test="contains(@target, concat('_', $inputxml_filename_prefix, '_attachments'))">
					<xsl:variable name="target_" select="translate(@target, '\', '/')"/>
					<xsl:variable name="target__" select="substring-after($target_, concat('_', $inputxml_filename_prefix, '_attachments', '/'))"/>
					<xsl:value-of select="concat('url(embedded-file:', $target__, ')')"/>
				</xsl:when> -->

				<!-- <xsl:when test="not(starts-with(@target, 'http:') or starts-with(@target, 'https') or starts-with(@target, 'www') or starts-with(@target, 'mailto') or starts-with(@target, 'ftp'))">
					<xsl:variable name="target_" select="translate(@target, '\', '/')"/>
					<xsl:variable name="filename">
						<xsl:call-template name="substring-after-last">
							<xsl:with-param name="value" select="$target_"/>
							<xsl:with-param name="delimiter" select="'/'"/>
						</xsl:call-template>
					</xsl:variable>
					<xsl:variable name="target_filepath" select="concat($inputxml_basepath, @target)"/>
					<xsl:variable name="file_exists" select="normalize-space(java:exists(java:java.io.File.new($target_filepath)))"/>
					<xsl:choose>
						<xsl:when test="$file_exists = 'true'">
							<xsl:value-of select="concat('url(embedded-file:', $filename, ')')"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:value-of select="normalize-space(@target)"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:when> -->

				<xsl:otherwise>
					<xsl:value-of select="normalize-space(@target)"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="target_text">
			<xsl:choose>
				<xsl:when test="starts-with(normalize-space(@target), 'mailto:')">
					<xsl:value-of select="normalize-space(substring-after(@target, 'mailto:'))"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="normalize-space(@target)"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<fo:inline xsl:use-attribute-sets="link-style">

			<xsl:if test="starts-with(normalize-space(@target), 'mailto:') and not(ancestor::*[local-name() = 'td'])">
				<xsl:attribute name="keep-together.within-line">always</xsl:attribute>
			</xsl:if>

			<!-- <xsl:if test="$isLinkToEmbeddedFile = 'true'">
				<xsl:attribute name="color">inherit</xsl:attribute>
				<xsl:attribute name="text-decoration">none</xsl:attribute>
			</xsl:if> -->

			<xsl:call-template name="refine_link-style"/>

			<xsl:choose>
				<xsl:when test="$target_text = ''">
					<xsl:apply-templates/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:variable name="alt_text">
						<xsl:call-template name="getAltText"/>
					</xsl:variable>
					<xsl:call-template name="insert_basic_link">
						<xsl:with-param name="element">
							<fo:basic-link external-destination="{$target}" fox:alt-text="{$alt_text}">
								<xsl:if test="$isLinkToEmbeddedFile = 'true'">
									<xsl:attribute name="role">Annot</xsl:attribute>
								</xsl:if>
								<xsl:choose>
									<xsl:when test="normalize-space(.) = ''">
										<xsl:call-template name="add-zero-spaces-link-java">
											<xsl:with-param name="text" select="$target_text"/>
										</xsl:call-template>
									</xsl:when>
									<xsl:otherwise>
										<!-- output text from <link>text</link> -->
										<xsl:choose>
											<xsl:when test="starts-with(., 'http://') or starts-with(., 'https://') or starts-with(., 'www.')">
												<xsl:call-template name="add-zero-spaces-link-java">
													<xsl:with-param name="text" select="."/>
												</xsl:call-template>
											</xsl:when>
											<xsl:otherwise>
												<xsl:apply-templates/>
											</xsl:otherwise>
										</xsl:choose>
									</xsl:otherwise>
								</xsl:choose>
								<xsl:if test="$isLinkToEmbeddedFile = 'true'">
									<!-- paper clip icon rendering moved here from
									org/apache/pdfbox/pdmodel/interactive/annotation/handlers/PDFileAttachmentAppearanceHandler.java drawPaperclip
									for https://github.com/metanorma/metanorma-pdfa/issues/71 -->
									<xsl:call-template name="drawPaperClip"/>
								</xsl:if>
							</fo:basic-link>
							<!-- <xsl:if test="$isLinkToEmbeddedFile = 'true'">
								<!- - reserve space at right for PaperClip icon - ->
								<fo:inline keep-with-previous.within-line="always">&#xa0;&#xa0;&#xa0;&#xa0;&#xa0;&#xa0;&#xa0;&#xa0;</fo:inline>
							</xsl:if> -->
						</xsl:with-param>
					</xsl:call-template>
				</xsl:otherwise>
			</xsl:choose>
		</fo:inline>
	</xsl:template> <!-- link -->

	<xsl:template name="drawPaperClip">
		<fo:wrapper role="artifact">
			<fo:inline-container width="6mm" height="1mm" keep-with-previous.within-line="always" id="__internal_layout__attachment_{@target}_{generate-id()}">
				<!-- underline for paperclip icon -->
				<fo:block line-height="0.5">        </fo:block>
				<fo:block line-height="1" margin-top="-4mm" font-size="1pt" text-align="center">
					<xsl:if test="ancestor::mn:tr">
						<xsl:attribute name="margin-top">-3mm</xsl:attribute>
					</xsl:if>
					<fo:instream-foreign-object content-height="3.8mm" scaling="uniform" fox:alt-text="PaperClip" fox:placement="Inline">
						<xsl:copy-of select="$paperClipImage"/>
					</fo:instream-foreign-object>
				</fo:block>
			</fo:inline-container>
		</fo:wrapper>
	</xsl:template>

	<xsl:variable name="paperClipImage">
		<!-- <svg width="17" height="17" xmlns="http://www.w3.org/2000/svg">
			<path style="transform-origin: center; transform: scale(1, -1);"
			d="M 13.574 9.301
			L 8.926 13.949
			C 7.648 15.227 5.625 15.227 4.426 13.949
			C 3.148 12.676 3.148 10.648 4.426 9.449
			L 10.426 3.449
			C 11.176 2.773 12.301 2.773 13.051 3.449
			C 13.801 4.199 13.801 5.398 13.051 6.074
			L 7.875 11.25
			C 7.648 11.477 7.273 11.477 7.051 11.25
			C 6.824 11.023 6.824 10.648 7.051 10.426
			L 10.875 6.602
			C 11.176 6.301 11.176 5.852 10.875 5.551
			C 10.574 5.25 10.125 5.25 9.824 5.551
			L 6 9.449
			C 5.176 10.273 5.176 11.551 6 12.375
			C 6.824 13.125 8.102 13.125 8.926 12.375
			L 14.102 7.199
			C 15.449 5.852 15.449 3.75 14.102 2.398
			C 12.75 1.051 10.648 1.051 9.301 2.398
			L 3.301 8.398
			C 2.398 9.301 1.949 10.5 1.949 11.699
			C 1.949 14.324 4.051 16.352 6.676 16.352
			C 7.949 16.352 9.074 15.824 9.977 15
			L 14.625 10.352
			C 14.926 10.051 14.926 9.602 14.625 9.301
			C 14.324 9 13.875 9 13.574 9.301"
			stroke="none" fill="black" />
			</svg> -->
		<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 13.16 14.96">
			<path d="m11.63,7.05c.3.3.75.3,1.05,0,.3-.3.3-.75,0-1.05L8.03,1.35c-.9-.82-2.03-1.35-3.3-1.35C2.1,0,0,2.03,0,4.65c0,1.2.45,2.4,1.35,3.3l6,6c1.35,1.35,3.45,1.35,4.8,0,1.35-1.35,1.35-3.45,0-4.8L6.98,3.98c-.82-.75-2.1-.75-2.93,0-.82.82-.82,2.1,0,2.93l3.82,3.9c.3.3.75.3,1.05,0s.3-.75,0-1.05l-3.82-3.82c-.23-.22-.23-.6,0-.82.22-.23.6-.23.82,0l5.18,5.18c.75.68.75,1.88,0,2.62-.75.68-1.88.68-2.62,0L2.48,6.9c-1.28-1.2-1.28-3.23,0-4.5,1.2-1.28,3.22-1.28,4.5,0l4.65,4.65" style="stroke-width: 0px;"/>
		</svg>
	</xsl:variable>

	<xsl:attribute-set name="sourcecode-container-style">
	</xsl:attribute-set>

	<xsl:template name="refine_sourcecode-container-style">
		<xsl:if test="not(ancestor::mn:li) or ancestor::mn:example">
			<xsl:attribute name="margin-left">0mm</xsl:attribute>
		</xsl:if>

		<xsl:if test="ancestor::mn:example">
			<xsl:attribute name="margin-right">0mm</xsl:attribute>
		</xsl:if>

		<xsl:copy-of select="@id"/>

		<xsl:if test="parent::mn:note">
			<xsl:attribute name="margin-left">
				<xsl:choose>
					<xsl:when test="not(ancestor::mn:table)"><xsl:value-of select="$note-body-indent"/></xsl:when>
					<xsl:otherwise><xsl:value-of select="$note-body-indent-table"/></xsl:otherwise>
				</xsl:choose>
			</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="sourcecode-style">
		<xsl:attribute name="white-space">pre</xsl:attribute>
		<xsl:attribute name="wrap-option">wrap</xsl:attribute>
		<xsl:attribute name="role">Code</xsl:attribute>
		<xsl:attribute name="font-family">Fira Code, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="line-height">113%</xsl:attribute>
	</xsl:attribute-set> <!-- sourcecode-style -->

	<xsl:template name="refine_sourcecode-style">
		<xsl:call-template name="setKeepAttributes"/>
		<xsl:if test="ancestor::mn:sourcecode and parent::mn:td">
			<xsl:attribute name="role">SKIP</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_sourcecode-style -->

	<xsl:attribute-set name="sourcecode-number-style">
	</xsl:attribute-set>

	<xsl:template name="refine_sourcecode-number-style">
	</xsl:template>

	<xsl:attribute-set name="sourcecode-name-style">
		<xsl:attribute name="font-size">11pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<xsl:attribute name="keep-with-previous">always</xsl:attribute>
	</xsl:attribute-set> <!-- sourcecode-name-style -->

	<xsl:template name="refine_sourcecode-name-style">
	</xsl:template>

	<xsl:template name="add-zero-spaces-equal">
		<xsl:param name="text" select="."/>
		<xsl:variable name="zero-space-after-equals">==========</xsl:variable>
		<xsl:variable name="regex_zero-space-after-equals">(==========)</xsl:variable>
		<xsl:variable name="zero-space-after-equal">=</xsl:variable>
		<xsl:variable name="regex_zero-space-after-equal">(=)</xsl:variable>
		<xsl:variable name="zero-space">​</xsl:variable>
		<xsl:choose>
			<xsl:when test="contains($text, $zero-space-after-equals)">
				<!-- <xsl:value-of select="substring-before($text, $zero-space-after-equals)"/>
				<xsl:value-of select="$zero-space-after-equals"/>
				<xsl:value-of select="$zero-space"/>
				<xsl:call-template name="add-zero-spaces-equal">
					<xsl:with-param name="text" select="substring-after($text, $zero-space-after-equals)"/>
				</xsl:call-template> -->
				<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),$regex_zero-space-after-equals,concat('$1',$zero_width_space))"/>
			</xsl:when>
			<xsl:when test="contains($text, $zero-space-after-equal)">
				<!-- <xsl:value-of select="substring-before($text, $zero-space-after-equal)"/>
				<xsl:value-of select="$zero-space-after-equal"/>
				<xsl:value-of select="$zero-space"/>
				<xsl:call-template name="add-zero-spaces-equal">
					<xsl:with-param name="text" select="substring-after($text, $zero-space-after-equal)"/>
				</xsl:call-template> -->
				<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),$regex_zero-space-after-equal,concat('$1',$zero_width_space))"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$text"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- add-zero-spaces-equal -->

	<!-- =============== -->
	<!-- sourcecode  -->
	<!-- =============== -->

	<xsl:variable name="source-highlighter-css_" select="//mn:metanorma/mn:metanorma-extension/mn:source-highlighter-css"/>
	<xsl:variable name="sourcecode_css_" select="java:org.metanorma.fop.Util.parseCSS($source-highlighter-css_)"/>
	<xsl:variable name="sourcecode_css" select="xalan:nodeset($sourcecode_css_)"/>

	<xsl:template match="*[local-name() = 'property']" mode="css">
		<!-- don't delete leading and trailing spaces -->
		<!-- the list from https://www.data2type.de/en/xml-xslt-xslfo/xsl-fo/xsl-fo-introduction/blocks -->
		<xsl:variable name="allowed_attributes_">
			<xsl:text>
				background-attachment
				background-color
				background-image
				background-position-horizontal
				background-position-vertical
				background-repeat
				border
				border-after-color
				border-after-style
				border-after-width
				border-before-color
				border-before-style
				border-before-width
				border-bottom-color
				border-bottom-style
				border-bottom-width
				border-color
				border-end-color
				border-end-style
				border-end-width
				border-left-color
				border-left-style
				border-left-width
				border-right-color
				border-right-style
				border-right-width
				border-start-color
				border-start-style
				border-start-width
				border-style
				border-top-color
				border-top-style
				border-top-width
				border-width
				break-after
				break-before
				color
				country
				end-indent
				font-family
				font-model
				font-selection-strategy
				font-size
				font-size-adjust
				font-stretch
				font-style
				font-variant
				font-weight
				hyphenate
				hyphenation-character
				hyphenation-keep
				hyphenation-ladder-count
				hyphenation-push-character-count
				hyphenation-remain-character-count
				id
				intrusion-displace
				keep-together
				keep-with-next
				keep-with-previous
				language
				last-line-end-indent
				line-height
				line-height-shift-adjustment
				line-stacking-strategy
				linefeed-treatment
				margin
				margin-bottom
				margin-left
				margin-right
				margin-top
				orphans
				padding
				padding-after
				padding-before
				padding-bottom
				padding-end
				padding-left
				padding-right
				pause-after
				padding-start
				padding-top
				reference-orientation
				relative-position
				richness
				role
				script
				source-document
				space-after
				space-before
				span
				start-indent
				text-align
				text-align-last
				text-altitude
				text-depth
				text-indent
				visibility
				white-space-collapse
				white-space-treatment
				widows
				wrap-option
			</xsl:text>
		</xsl:variable>
		<xsl:variable name="allowed_attributes" select="concat(' ', normalize-space($allowed_attributes_), ' ')"/>
		<xsl:choose>
			<xsl:when test="contains($allowed_attributes, concat(' ', @name, ' '))">
				<xsl:attribute name="{@name}">
					<xsl:value-of select="@value"/>
				</xsl:attribute>
			</xsl:when>
			<xsl:when test="@name = 'border-radius'">
				<xsl:attribute name="fox:border-radius">
					<xsl:value-of select="@value"/>
				</xsl:attribute>
			</xsl:when>
			<xsl:otherwise>
				<!-- skip -->
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="get_sourcecode_attributes">
		<xsl:element name="sourcecode_attributes" use-attribute-sets="sourcecode-style">
			<xsl:variable name="_font-size">9.5<!-- inherit -->
			</xsl:variable>

			<xsl:variable name="font-size" select="normalize-space($_font-size)"/>
			<xsl:if test="$font-size != ''">
				<xsl:attribute name="font-size">
					<xsl:choose>
						<xsl:when test="$font-size = 'inherit'"><xsl:value-of select="$font-size"/></xsl:when>
						<xsl:when test="contains($font-size, '%')"><xsl:value-of select="$font-size"/></xsl:when>
						<xsl:when test="ancestor::mn:note"><xsl:value-of select="$font-size * 0.91"/>pt</xsl:when>
						<xsl:otherwise><xsl:value-of select="$font-size"/>pt</xsl:otherwise>
					</xsl:choose>
				</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates select="$sourcecode_css//class[@name = 'sourcecode']" mode="css"/>
		</xsl:element>
	</xsl:template>

	<!-- show sourcecode's name 'before' or 'after' source code -->
	<xsl:variable name="sourcecode-name-position"><xsl:text>after</xsl:text>
	</xsl:variable>

	<xsl:template match="mn:sourcecode" name="sourcecode">

		<xsl:variable name="sourcecode_attributes">
			<xsl:call-template name="get_sourcecode_attributes"/>
		</xsl:variable>

    <!-- <xsl:copy-of select="$sourcecode_css"/> -->

		<xsl:choose>
			<xsl:when test="$isGenerateTableIF = 'true' and (ancestor::*[local-name() = 'td'] or ancestor::*[local-name() = 'th'])">
				<!-- <xsl:for-each select="xalan:nodeset($sourcecode_attributes)/sourcecode_attributes/@*">					
					<xsl:attribute name="{name()}">
						<xsl:value-of select="."/>
					</xsl:attribute>
				</xsl:for-each> -->
				<xsl:copy-of select="xalan:nodeset($sourcecode_attributes)/sourcecode_attributes/@*"/>
				<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
			</xsl:when>

			<xsl:otherwise>
				<fo:block-container xsl:use-attribute-sets="sourcecode-container-style" role="SKIP">

					<xsl:call-template name="refine_sourcecode-container-style"/>

					<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">

						<!-- <xsl:if test="$namespace = 'rsd'"> -->
						<xsl:if test="$sourcecode-name-position = 'before'">
							<xsl:apply-templates select="mn:fmt-name"/> <!-- show sourcecode's name BEFORE content -->
						</xsl:if>

						<fo:block xsl:use-attribute-sets="sourcecode-style">

							<!-- <xsl:for-each select="xalan:nodeset($sourcecode_attributes)/sourcecode_attributes/@*">					
								<xsl:attribute name="{name()}">
									<xsl:value-of select="."/>
								</xsl:attribute>
							</xsl:for-each> -->
							<xsl:copy-of select="xalan:nodeset($sourcecode_attributes)/sourcecode_attributes/@*"/>

							<xsl:call-template name="refine_sourcecode-style"/>

							<!-- remove margin between rows in the table with sourcecode line numbers -->
							<xsl:if test="ancestor::mn:sourcecode[@linenums = 'true'] and ancestor::mn:tr[1]/following-sibling::mn:tr">
								<xsl:attribute name="margin-top">0pt</xsl:attribute>
								<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
							</xsl:if>

							<xsl:apply-templates select="node()[not(self::mn:fmt-name or self::mn:dl or self::mn:key)]"/>
						</fo:block>

						<xsl:apply-templates select="mn:dl | mn:key"/> <!-- Key table -->

						<!-- <xsl:choose>
							<xsl:when test="$namespace = 'rsd'"></xsl:when>
							<xsl:otherwise>
								<xsl:apply-templates select="mn:fmt-name" />  --><!-- show sourcecode's name AFTER content -->
							<!-- </xsl:otherwise>
						</xsl:choose> -->
						<xsl:if test="$sourcecode-name-position = 'after'">
							<xsl:apply-templates select="mn:fmt-name"/> <!-- show sourcecode's name AFTER content -->
						</xsl:if>

					</fo:block-container>
				</fo:block-container>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:sourcecode/text() | mn:sourcecode//mn:span/text()" priority="2">
		<xsl:choose>
			<!-- disabled -->
			<xsl:when test="1 = 2 and normalize-space($syntax-highlight) = 'true' and normalize-space(../@lang) != ''"> <!-- condition for turn on of highlighting -->
				<xsl:variable name="syntax" select="java:org.metanorma.fop.Util.syntaxHighlight(., ../@lang)"/>
				<xsl:choose>
					<xsl:when test="normalize-space($syntax) != ''"><!-- if there is highlighted result -->
						<xsl:apply-templates select="xalan:nodeset($syntax)" mode="syntax_highlight"/> <!-- process span tags -->
					</xsl:when>
					<xsl:otherwise> <!-- if case of non-succesfull syntax highlight (for instance, unknown lang), process without highlighting -->
						<xsl:call-template name="add_spaces_to_sourcecode"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="add_spaces_to_sourcecode"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- add sourcecode highlighting -->
	<xsl:template match="mn:sourcecode//mn:span[@class]" priority="2">
		<xsl:variable name="class" select="@class"/>

		<!-- Example: <1> -->
		<xsl:variable name="is_callout">
			<xsl:if test="parent::mn:dt">
				<xsl:variable name="dt_id" select="../@id"/>
				<xsl:if test="ancestor::mn:sourcecode//mn:callout[@target = $dt_id]">true</xsl:if>
			</xsl:if>
		</xsl:variable>

		<xsl:choose>
			<xsl:when test="$sourcecode_css//class[@name = $class]">
				<fo:inline>
					<xsl:apply-templates select="$sourcecode_css//class[@name = $class]" mode="css"/>
					<xsl:if test="$is_callout = 'true'">&lt;</xsl:if>
					<xsl:apply-templates/>
					<xsl:if test="$is_callout = 'true'">&gt;</xsl:if>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- outer table with line numbers for sourcecode -->
	<xsl:template match="mn:sourcecode[@linenums = 'true']/mn:table" priority="3"> <!-- *[local-name()='table'][@type = 'sourcecode'] |  -->
		<fo:block role="SKIP">
			<fo:table width="100%" table-layout="fixed" role="SKIP">
				<xsl:copy-of select="@id"/>
				<fo:table-column column-width="8%"/>
				<fo:table-column column-width="92%"/>
				<fo:table-body role="SKIP">
					<xsl:apply-templates/>
				</fo:table-body>
			</fo:table>
		</fo:block>
	</xsl:template>
	<xsl:template match="mn:sourcecode[@linenums = 'true']/mn:table/mn:tbody" priority="3"> <!-- *[local-name()='table'][@type = 'sourcecode']/*[local-name() = 'tbody'] |  -->
		<xsl:apply-templates/>
	</xsl:template>
	<xsl:template match="mn:sourcecode[@linenums = 'true']/mn:table//mn:tr" priority="3"> <!-- *[local-name()='table'][@type = 'sourcecode']//*[local-name()='tr'] |  -->
		<fo:table-row role="SKIP">
			<xsl:apply-templates/>
		</fo:table-row>
	</xsl:template>
	<!-- first td with line numbers -->
	<xsl:template match="mn:sourcecode[@linenums = 'true']/mn:table//mn:tr/*[local-name() = 'td'][not(preceding-sibling::*)]" priority="3"> <!-- *[local-name()='table'][@type = 'sourcecode'] -->
		<fo:table-cell role="SKIP">
			<fo:block role="SKIP">

				<!-- set attibutes for line numbers - same as sourcecode -->
				<xsl:variable name="sourcecode_attributes">
					<xsl:for-each select="following-sibling::*[local-name() = 'td']/mn:sourcecode">
						<xsl:call-template name="get_sourcecode_attributes"/>
					</xsl:for-each>
				</xsl:variable>
				<xsl:for-each select="xalan:nodeset($sourcecode_attributes)/sourcecode_attributes/@*[not(starts-with(local-name(), 'margin-') or starts-with(local-name(), 'space-') or starts-with(local-name(), 'role'))]">
					<xsl:attribute name="{name()}">
						<xsl:value-of select="."/>
					</xsl:attribute>
				</xsl:for-each>

				<xsl:apply-templates/>
			</fo:block>
		</fo:table-cell>
	</xsl:template>

	<!-- second td with sourcecode -->
	<xsl:template match="mn:sourcecode[@linenums = 'true']/mn:table//mn:tr/*[local-name() = 'td'][preceding-sibling::*]" priority="3"> <!-- *[local-name()='table'][@type = 'sourcecode'] -->
		<fo:table-cell role="SKIP">
			<fo:block role="SKIP">
				<xsl:apply-templates/>
			</fo:block>
		</fo:table-cell>
	</xsl:template>
	<!-- END outer table with line numbers for sourcecode -->

	<xsl:template name="add_spaces_to_sourcecode">
		<xsl:variable name="text_step1">
			<xsl:call-template name="add-zero-spaces-equal"/>
		</xsl:variable>
		<xsl:variable name="text_step2">
			<xsl:call-template name="add-zero-spaces-java">
				<xsl:with-param name="text" select="$text_step1"/>
			</xsl:call-template>
		</xsl:variable>

		<!-- <xsl:value-of select="$text_step2"/> -->

		<!-- add zero-width space after space -->
		<xsl:variable name="text_step3" select="java:replaceAll(java:java.lang.String.new($text_step2),' ',' ​')"/>

		<!-- split text by zero-width space -->
		<xsl:variable name="text_step4">
			<xsl:call-template name="split_for_interspers">
				<xsl:with-param name="pText" select="$text_step3"/>
				<xsl:with-param name="sep" select="$zero_width_space"/>
			</xsl:call-template>
		</xsl:variable>

		<xsl:for-each select="xalan:nodeset($text_step4)/node()">
			<xsl:choose>
				<xsl:when test="local-name() = 'interspers'"> <!-- word with length more than 30 will be interspersed with zero-width space -->
					<xsl:call-template name="interspers-java">
						<xsl:with-param name="str" select="."/>
					</xsl:call-template>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>

	</xsl:template> <!-- add_spaces_to_sourcecode -->

	<xsl:variable name="interspers_tag_open">###interspers123###</xsl:variable>
	<xsl:variable name="interspers_tag_close">###/interspers123###</xsl:variable>
	<!-- split string by separator for interspers -->
	<xsl:template name="split_for_interspers">
		<xsl:param name="pText" select="."/>
		<xsl:param name="sep" select="','"/>
		<!-- word with length more than 30 will be interspersed with zero-width space -->
		<xsl:variable name="regex" select="concat('([^', $zero_width_space, ']{31,})')"/> <!-- sequence of characters (more 31), that doesn't contains zero-width space -->
		<xsl:variable name="text" select="java:replaceAll(java:java.lang.String.new($pText),$regex,concat($interspers_tag_open,'$1',$interspers_tag_close))"/>
		<xsl:call-template name="replace_tag_interspers">
			<xsl:with-param name="text" select="$text"/>
		</xsl:call-template>
	</xsl:template> <!-- end: split string by separator for interspers -->

	<xsl:template name="replace_tag_interspers">
		<xsl:param name="text"/>
		<xsl:choose>
			<xsl:when test="contains($text, $interspers_tag_open)">
				<xsl:value-of select="substring-before($text, $interspers_tag_open)"/>
				<xsl:variable name="text_after" select="substring-after($text, $interspers_tag_open)"/>
				<interspers>
					<xsl:value-of select="substring-before($text_after, $interspers_tag_close)"/>
				</interspers>
				<xsl:call-template name="replace_tag_interspers">
					<xsl:with-param name="text" select="substring-after($text_after, $interspers_tag_close)"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="$text"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="interspers-java">
		<xsl:param name="str"/>
		<xsl:param name="char" select="$zero_width_space"/>
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new($str),'([^ -.:=_—])',concat('$1', $char))"/> <!-- insert $char after each char excep space, - . : = _ etc. -->
	</xsl:template>

	<xsl:template match="*" mode="syntax_highlight">
		<xsl:apply-templates mode="syntax_highlight"/>
	</xsl:template>

	<xsl:variable name="syntax_highlight_styles_">
		<style class="hljs-addition" xsl:use-attribute-sets="hljs-addition"/>
		<style class="hljs-attr" xsl:use-attribute-sets="hljs-attr"/>
		<style class="hljs-attribute" xsl:use-attribute-sets="hljs-attribute"/>
		<style class="hljs-built_in" xsl:use-attribute-sets="hljs-built_in"/>
		<style class="hljs-bullet" xsl:use-attribute-sets="hljs-bullet"/>
		<style class="hljs-char_and_escape_" xsl:use-attribute-sets="hljs-char_and_escape_"/>
		<style class="hljs-code" xsl:use-attribute-sets="hljs-code"/>
		<style class="hljs-comment" xsl:use-attribute-sets="hljs-comment"/>
		<style class="hljs-deletion" xsl:use-attribute-sets="hljs-deletion"/>
		<style class="hljs-doctag" xsl:use-attribute-sets="hljs-doctag"/>
		<style class="hljs-emphasis" xsl:use-attribute-sets="hljs-emphasis"/>
		<style class="hljs-formula" xsl:use-attribute-sets="hljs-formula"/>
		<style class="hljs-keyword" xsl:use-attribute-sets="hljs-keyword"/>
		<style class="hljs-link" xsl:use-attribute-sets="hljs-link"/>
		<style class="hljs-literal" xsl:use-attribute-sets="hljs-literal"/>
		<style class="hljs-meta" xsl:use-attribute-sets="hljs-meta"/>
		<style class="hljs-meta_hljs-string" xsl:use-attribute-sets="hljs-meta_hljs-string"/>
		<style class="hljs-meta_hljs-keyword" xsl:use-attribute-sets="hljs-meta_hljs-keyword"/>
		<style class="hljs-name" xsl:use-attribute-sets="hljs-name"/>
		<style class="hljs-number" xsl:use-attribute-sets="hljs-number"/>
		<style class="hljs-operator" xsl:use-attribute-sets="hljs-operator"/>
		<style class="hljs-params" xsl:use-attribute-sets="hljs-params"/>
		<style class="hljs-property" xsl:use-attribute-sets="hljs-property"/>
		<style class="hljs-punctuation" xsl:use-attribute-sets="hljs-punctuation"/>
		<style class="hljs-quote" xsl:use-attribute-sets="hljs-quote"/>
		<style class="hljs-regexp" xsl:use-attribute-sets="hljs-regexp"/>
		<style class="hljs-section" xsl:use-attribute-sets="hljs-section"/>
		<style class="hljs-selector-attr" xsl:use-attribute-sets="hljs-selector-attr"/>
		<style class="hljs-selector-class" xsl:use-attribute-sets="hljs-selector-class"/>
		<style class="hljs-selector-id" xsl:use-attribute-sets="hljs-selector-id"/>
		<style class="hljs-selector-pseudo" xsl:use-attribute-sets="hljs-selector-pseudo"/>
		<style class="hljs-selector-tag" xsl:use-attribute-sets="hljs-selector-tag"/>
		<style class="hljs-string" xsl:use-attribute-sets="hljs-string"/>
		<style class="hljs-strong" xsl:use-attribute-sets="hljs-strong"/>
		<style class="hljs-subst" xsl:use-attribute-sets="hljs-subst"/>
		<style class="hljs-symbol" xsl:use-attribute-sets="hljs-symbol"/>
		<style class="hljs-tag" xsl:use-attribute-sets="hljs-tag"/>
		<!-- <style class="hljs-tag_hljs-attr" xsl:use-attribute-sets="hljs-tag_hljs-attr"></style> -->
		<!-- <style class="hljs-tag_hljs-name" xsl:use-attribute-sets="hljs-tag_hljs-name"></style> -->
		<style class="hljs-template-tag" xsl:use-attribute-sets="hljs-template-tag"/>
		<style class="hljs-template-variable" xsl:use-attribute-sets="hljs-template-variable"/>
		<style class="hljs-title" xsl:use-attribute-sets="hljs-title"/>
		<style class="hljs-title_and_class_" xsl:use-attribute-sets="hljs-title_and_class_"/>
		<style class="hljs-title_and_class__and_inherited__" xsl:use-attribute-sets="hljs-title_and_class__and_inherited__"/>
		<style class="hljs-title_and_function_" xsl:use-attribute-sets="hljs-title_and_function_"/>
		<style class="hljs-type" xsl:use-attribute-sets="hljs-type"/>
		<style class="hljs-variable" xsl:use-attribute-sets="hljs-variable"/>
		<style class="hljs-variable_and_language_" xsl:use-attribute-sets="hljs-variable_and_language_"/>
	</xsl:variable>
	<xsl:variable name="syntax_highlight_styles" select="xalan:nodeset($syntax_highlight_styles_)"/>

	<xsl:template match="span" mode="syntax_highlight" priority="2">
		<!-- <fo:inline color="green" font-style="italic"><xsl:apply-templates mode="syntax_highlight"/></fo:inline> -->
		<fo:inline>
			<xsl:variable name="classes_">
				<xsl:call-template name="split">
					<xsl:with-param name="pText" select="@class"/>
					<xsl:with-param name="sep" select="' '"/>
				</xsl:call-template>
				<!-- a few classes together (_and_ suffix) -->
				<xsl:if test="contains(@class, 'hljs-char') and contains(@class, 'escape_')">
					<item>hljs-char_and_escape_</item>
				</xsl:if>
				<xsl:if test="contains(@class, 'hljs-title') and contains(@class, 'class_')">
					<item>hljs-title_and_class_</item>
				</xsl:if>
				<xsl:if test="contains(@class, 'hljs-title') and contains(@class, 'class_') and contains(@class, 'inherited__')">
					<item>hljs-title_and_class__and_inherited__</item>
				</xsl:if>
				<xsl:if test="contains(@class, 'hljs-title') and contains(@class, 'function_')">
					<item>hljs-title_and_function_</item>
				</xsl:if>
				<xsl:if test="contains(@class, 'hljs-variable') and contains(@class, 'language_')">
					<item>hljs-variable_and_language_</item>
				</xsl:if>
				<!-- with parent classes (_ suffix) -->
				<xsl:if test="contains(@class, 'hljs-keyword') and contains(ancestor::*/@class, 'hljs-meta')">
					<item>hljs-meta_hljs-keyword</item>
				</xsl:if>
				<xsl:if test="contains(@class, 'hljs-string') and contains(ancestor::*/@class, 'hljs-meta')">
					<item>hljs-meta_hljs-string</item>
				</xsl:if>
			</xsl:variable>
			<xsl:variable name="classes" select="xalan:nodeset($classes_)"/>

			<xsl:for-each select="$classes/*[local-name() = 'item']">
				<xsl:variable name="class_name" select="."/>
				<xsl:for-each select="$syntax_highlight_styles/style[@class = $class_name]/@*[not(local-name() = 'class')]">
					<xsl:attribute name="{local-name()}"><xsl:value-of select="."/></xsl:attribute>
				</xsl:for-each>
			</xsl:for-each>

			<!-- <xsl:variable name="class_name">
				<xsl:choose>
					<xsl:when test="@class = 'hljs-attr' and ancestor::*/@class = 'hljs-tag'">hljs-tag_hljs-attr</xsl:when>
					<xsl:when test="@class = 'hljs-name' and ancestor::*/@class = 'hljs-tag'">hljs-tag_hljs-name</xsl:when>
					<xsl:when test="@class = 'hljs-string' and ancestor::*/@class = 'hljs-meta'">hljs-meta_hljs-string</xsl:when>
					<xsl:otherwise><xsl:value-of select="@class"/></xsl:otherwise>
				</xsl:choose>
			</xsl:variable>
			<xsl:for-each select="$syntax_highlight_styles/style[@class = $class_name]/@*[not(local-name() = 'class')]">
				<xsl:attribute name="{local-name()}"><xsl:value-of select="."/></xsl:attribute>
			</xsl:for-each> -->

		<xsl:apply-templates mode="syntax_highlight"/></fo:inline>
	</xsl:template>

	<xsl:template match="text()" mode="syntax_highlight" priority="2">
		<xsl:call-template name="add_spaces_to_sourcecode"/>
	</xsl:template>

	<!-- end mode="syntax_highlight" -->

	<xsl:template match="mn:sourcecode/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<fo:block xsl:use-attribute-sets="sourcecode-name-style">
				<xsl:call-template name="refine_sourcecode-name-style"/>
				<xsl:apply-templates/>
			</fo:block>
		</xsl:if>
	</xsl:template>
	<!-- =============== -->
	<!-- END sourcecode  -->
	<!-- =============== -->

	<xsl:template match="mn:callout">
		<xsl:choose>
			<xsl:when test="normalize-space(@target) = ''">&lt;<xsl:apply-templates/>&gt;</xsl:when>
			<xsl:otherwise><fo:basic-link internal-destination="{@target}" fox:alt-text="{normalize-space()}">&lt;<xsl:apply-templates/>&gt;</fo:basic-link></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:callout-annotation">
		<xsl:variable name="annotation-id" select="@id"/>
		<xsl:variable name="callout" select="//*[@target = $annotation-id]/text()"/>
		<fo:block id="{$annotation-id}" white-space="nowrap">
			<fo:inline>
				<xsl:apply-templates>
					<xsl:with-param name="callout" select="concat('&lt;', $callout, '&gt; ')"/>
				</xsl:apply-templates>
			</fo:inline>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:callout-annotation/mn:p">
		<xsl:param name="callout"/>
		<fo:inline id="{@id}">
			<xsl:call-template name="setNamedDestination"/>
			<!-- for first p in annotation, put <x> -->
			<xsl:if test="not(preceding-sibling::mn:p)"><xsl:value-of select="$callout"/></xsl:if>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<!-- pre, strong, em, underline -->

	<!-- ========================= -->
	<!-- Rich text formatting -->
	<!-- ========================= -->

	<xsl:attribute-set name="pre-style">
		<xsl:attribute name="font-family">Courier New, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="font-family">Fira Code, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
		<xsl:attribute name="line-height">113%</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-family">Source Code Pro, Courier New, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
	</xsl:attribute-set> <!-- pre-style -->

	<xsl:template name="refine_pre-style">
	</xsl:template>

	<xsl:attribute-set name="tt-style">
		<xsl:attribute name="font-family">Courier New, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
		<xsl:attribute name="font-family">Courier New, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-family">Source Code Pro, Courier New, <xsl:value-of select="$font_noto_sans_mono"/></xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_tt-style">
		<xsl:variable name="_font-size">9.5 <!-- inherit -->
		</xsl:variable>
		<xsl:variable name="font-size" select="normalize-space($_font-size)"/>
		<xsl:if test="$font-size != ''">
			<xsl:attribute name="font-size">
				<xsl:choose>
					<xsl:when test="$font-size = 'inherit'"><xsl:value-of select="$font-size"/></xsl:when>
					<xsl:when test="contains($font-size, '%')"><xsl:value-of select="$font-size"/></xsl:when>
					<xsl:when test="ancestor::mn:note or ancestor::mn:example"><xsl:value-of select="$font-size * 0.91"/>pt</xsl:when>
					<xsl:otherwise><xsl:value-of select="$font-size"/>pt</xsl:otherwise>
				</xsl:choose>
			</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:variable name="color-added-text">
		<xsl:text>rgb(0, 255, 0)</xsl:text>
	</xsl:variable>
	<xsl:attribute-set name="add-style">
		<xsl:attribute name="color">red</xsl:attribute>
		<xsl:attribute name="text-decoration">underline</xsl:attribute>
		<!-- <xsl:attribute name="color">black</xsl:attribute>
				<xsl:attribute name="background-color"><xsl:value-of select="$color-added-text"/></xsl:attribute>
				<xsl:attribute name="padding-top">1mm</xsl:attribute>
				<xsl:attribute name="padding-bottom">0.5mm</xsl:attribute> -->
	</xsl:attribute-set>

	<xsl:template name="refine_add-style">
	</xsl:template>

	<xsl:variable name="add-style">
		<add-style xsl:use-attribute-sets="add-style">
			<xsl:call-template name="refine_add-style"/>
		</add-style>
	</xsl:variable>
	<xsl:template name="append_add-style">
		<xsl:copy-of select="xalan:nodeset($add-style)/add-style/@*"/>
	</xsl:template>

	<xsl:variable name="color-deleted-text">
		<xsl:text>red</xsl:text>
	</xsl:variable>
	<xsl:attribute-set name="del-style">
		<xsl:attribute name="color"><xsl:value-of select="$color-deleted-text"/></xsl:attribute>
		<xsl:attribute name="text-decoration">line-through</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_del-style">
	</xsl:template>

	<xsl:attribute-set name="strong-style">
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_strong_style">
		<xsl:if test="ancestor::*['preferred']">
			<xsl:attribute name="role">SKIP</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_strong_style -->

	<xsl:attribute-set name="em-style">
		<xsl:attribute name="font-style">italic</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_em_style">
	</xsl:template> <!-- refine_em_style -->

	<xsl:attribute-set name="sup-style">
		<xsl:attribute name="font-size">80%</xsl:attribute>
		<xsl:attribute name="vertical-align">super</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_sup-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-size">64%</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="vertical-align">top</xsl:attribute>
	</xsl:template>

	<xsl:attribute-set name="sub-style">
		<xsl:attribute name="font-size">80%</xsl:attribute>
		<xsl:attribute name="vertical-align">sub</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_sub-style">
	</xsl:template>

	<xsl:attribute-set name="underline-style">
		<xsl:attribute name="text-decoration">underline</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_underline-style">
	</xsl:template>

	<xsl:attribute-set name="hi-style">
		<xsl:attribute name="background-color">yellow</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_hi-style">
	</xsl:template>

	<xsl:attribute-set name="strike-style">
		<xsl:attribute name="text-decoration">line-through</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_strike-style">
	</xsl:template>

	<xsl:attribute-set name="hr-block-style">
		<xsl:attribute name="font-size">1pt</xsl:attribute>
		<xsl:attribute name="keep-with-previous">always</xsl:attribute>
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="padding-top">-2pt</xsl:attribute>
		<xsl:attribute name="space-after">4pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_hr-block-style">
	</xsl:template>

	<xsl:attribute-set name="hr-style">
		<xsl:attribute name="leader-pattern">rule</xsl:attribute>
		<xsl:attribute name="leader-length">100%</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_hr-style">
	</xsl:template>

	<xsl:template match="mn:br">
		<xsl:value-of select="$linebreak"/>
	</xsl:template>

	<xsl:template match="mn:hr">
		<fo:block xsl:use-attribute-sets="hr-block-style">
			<xsl:call-template name="refine_hr-block-style"/>
			<fo:leader xsl:use-attribute-sets="hr-style">
				<xsl:call-template name="refine_hr-style"/>
			</fo:leader>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:em">
		<fo:inline xsl:use-attribute-sets="em-style">
			<xsl:call-template name="refine_em_style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:strong | *[local-name()='b']">
		<xsl:param name="split_keep-within-line"/>
		<fo:inline xsl:use-attribute-sets="strong-style">
			<xsl:call-template name="refine_strong_style"/>

			<xsl:apply-templates>
				<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
			</xsl:apply-templates>
		</fo:inline>
	</xsl:template>

	<xsl:template match="*[local-name()='padding']">
		<fo:inline padding-right="{@value}"> </fo:inline>
	</xsl:template>

	<xsl:template match="mn:sup">
		<fo:inline xsl:use-attribute-sets="sup-style">
			<xsl:call-template name="refine_sup-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:sub">
		<fo:inline xsl:use-attribute-sets="sub-style">
			<xsl:call-template name="refine_sub-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:tt">
		<fo:inline xsl:use-attribute-sets="tt-style">
			<xsl:call-template name="refine_tt-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template> <!-- tt -->

	<xsl:variable name="regex_url_start">^(http://|https://|www\.)?(.*)</xsl:variable>
	<xsl:template match="mn:tt/text()" priority="2">
		<xsl:choose>
			<xsl:when test="java:replaceAll(java:java.lang.String.new(.), $regex_url_start, '$2') != ''">
				 <!-- url -->
				<xsl:call-template name="add-zero-spaces-link-java"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="add_spaces_to_sourcecode"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:underline">
		<fo:inline xsl:use-attribute-sets="underline-style">
			<xsl:call-template name="refine_underline-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<!-- ================= -->
	<!-- Added,deleted text -->
	<!-- ================= -->
	<xsl:template match="mn:add | mn:change-open-tag | mn:change-close-tag" name="tag_add">
		<xsl:param name="skip">true</xsl:param>
		<xsl:param name="block">false</xsl:param>
		<xsl:param name="type"/>
		<xsl:param name="text-align"/>
		<xsl:choose>
			<xsl:when test="starts-with(., $ace_tag) or self::mn:change-open-tag or self::mn:change-close-tag"> <!-- examples: ace-tag_A1_start, ace-tag_A2_end, C1_start, AC_start, or
							<change-open-tag>A<sub>1</sub></change-open-tag>, <change-close-tag>A<sub>1</sub></change-close-tag> -->
				<xsl:choose>
					<xsl:when test="$skip = 'true' and       ((local-name(../..) = 'note' and not(preceding-sibling::node())) or       (parent::mn:fmt-title and preceding-sibling::node()[1][self::mn:tab]) or      local-name(..) = 'formattedref' and not(preceding-sibling::node()))      and       ../node()[last()][self::mn:add][starts-with(text(), $ace_tag)]"><!-- start tag displayed in template name="note" and title --></xsl:when>
					<xsl:otherwise>
						<xsl:variable name="tag">
							<xsl:call-template name="insertTag">
								<xsl:with-param name="type">
									<xsl:choose>
										<xsl:when test="self::mn:change-open-tag">start</xsl:when>
										<xsl:when test="self::mn:change-close-tag">end</xsl:when>
										<xsl:when test="$type = ''"><xsl:value-of select="substring-after(substring-after(., $ace_tag), '_')"/> <!-- start or end --></xsl:when>
										<xsl:otherwise><xsl:value-of select="$type"/></xsl:otherwise>
									</xsl:choose>
								</xsl:with-param>
								<xsl:with-param name="kind">
									<xsl:choose>
										<xsl:when test="self::mn:change-open-tag or self::mn:change-close-tag">
											<xsl:value-of select="text()"/>
										</xsl:when>
										<xsl:otherwise>
											<xsl:value-of select="substring(substring-before(substring-after(., $ace_tag), '_'), 1, 1)"/> <!-- A or C -->
										</xsl:otherwise>
									</xsl:choose>
								</xsl:with-param>
								<xsl:with-param name="value">
									<xsl:choose>
										<xsl:when test="self::mn:change-open-tag or self::mn:change-close-tag">
											<xsl:value-of select="mn:sub"/>
										</xsl:when>
										<xsl:otherwise>
											<xsl:value-of select="substring(substring-before(substring-after(., $ace_tag), '_'), 2)"/> <!-- 1, 2, C -->
										</xsl:otherwise>
									</xsl:choose>
								</xsl:with-param>
							</xsl:call-template>
						</xsl:variable>
						<xsl:choose>
							<xsl:when test="$block = 'false'">
								<fo:inline>
									<xsl:copy-of select="$tag"/>
								</fo:inline>
							</xsl:when>
							<xsl:otherwise>
								<fo:block> <!-- for around figures -->
									<xsl:if test="$text-align != ''">
										<xsl:attribute name="text-align"><xsl:value-of select="$text-align"/></xsl:attribute>
									</xsl:if>
									<xsl:copy-of select="$tag"/>
								</fo:block>
							</xsl:otherwise>
						</xsl:choose>

					</xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:when test="@amendment">
				<fo:inline>
					<xsl:call-template name="insertTag">
						<xsl:with-param name="kind">A</xsl:with-param>
						<xsl:with-param name="value"><xsl:value-of select="@amendment"/></xsl:with-param>
					</xsl:call-template>
					<xsl:apply-templates/>
					<xsl:call-template name="insertTag">
						<xsl:with-param name="type">closing</xsl:with-param>
						<xsl:with-param name="kind">A</xsl:with-param>
						<xsl:with-param name="value"><xsl:value-of select="@amendment"/></xsl:with-param>
					</xsl:call-template>
				</fo:inline>
			</xsl:when>
			<xsl:when test="@corrigenda">
				<fo:inline>
					<xsl:call-template name="insertTag">
						<xsl:with-param name="kind">C</xsl:with-param>
						<xsl:with-param name="value"><xsl:value-of select="@corrigenda"/></xsl:with-param>
					</xsl:call-template>
					<xsl:apply-templates/>
					<xsl:call-template name="insertTag">
						<xsl:with-param name="type">closing</xsl:with-param>
						<xsl:with-param name="kind">C</xsl:with-param>
						<xsl:with-param name="value"><xsl:value-of select="@corrigenda"/></xsl:with-param>
					</xsl:call-template>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline xsl:use-attribute-sets="add-style">
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- add -->

	<xsl:template name="insertTag">
		<xsl:param name="type"/>
		<xsl:param name="kind"/>
		<xsl:param name="value"/>
		<xsl:variable name="add_width" select="string-length($value) * 20"/>
		<xsl:variable name="maxwidth" select="60 + $add_width"/>
			<fo:instream-foreign-object fox:alt-text="OpeningTag" baseline-shift="-10%" fox:placement="Inline"><!-- alignment-baseline="middle" -->
				<xsl:attribute name="height">3.5mm</xsl:attribute> <!-- 5mm -->
				<xsl:attribute name="content-width">100%</xsl:attribute>
				<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
				<xsl:attribute name="scaling">uniform</xsl:attribute>
				<!-- <svg xmlns="http://www.w3.org/2000/svg" width="{$maxwidth + 32}" height="80">
					<g>
						<xsl:if test="$type = 'closing' or $type = 'end'">
							<xsl:attribute name="transform">scale(-1 1) translate(-<xsl:value-of select="$maxwidth + 32"/>,0)</xsl:attribute>
						</xsl:if>
						<polyline points="0,0 {$maxwidth},0 {$maxwidth + 30},40 {$maxwidth},80 0,80 " stroke="black" stroke-width="5" fill="white"/>
						<line x1="0" y1="0" x2="0" y2="80" stroke="black" stroke-width="20"/>
					</g>
					<text font-family="Arial" x="15" y="57" font-size="40pt">
						<xsl:if test="$type = 'closing' or $type = 'end'">
							<xsl:attribute name="x">25</xsl:attribute>
						</xsl:if>
						<xsl:value-of select="$kind"/><tspan dy="10" font-size="30pt"><xsl:value-of select="$value"/></tspan>
					</text>
				</svg> -->
				<svg xmlns="http://www.w3.org/2000/svg" width="{$maxwidth + 32}" height="80">
					<g>
						<xsl:if test="$type = 'closing' or $type = 'end'">
							<xsl:attribute name="transform">scale(-1 1) translate(-<xsl:value-of select="$maxwidth + 32"/>,0)</xsl:attribute>
						</xsl:if>
						<polyline points="0,2.5 {$maxwidth},2.5 {$maxwidth + 20},40 {$maxwidth},77.5 0,77.5" stroke="black" stroke-width="5" fill="white"/>
						<line x1="9.5" y1="0" x2="9.5" y2="80" stroke="black" stroke-width="19"/>
					</g>
					<xsl:variable name="text_x">
						<xsl:choose>
							<xsl:when test="$type = 'closing' or $type = 'end'">28</xsl:when>
							<xsl:otherwise>22</xsl:otherwise>
						</xsl:choose>
					</xsl:variable>
					<text font-family="Arial" x="{$text_x}" y="50" font-size="40pt">
						<xsl:value-of select="$kind"/>
					</text>
					<text font-family="Arial" x="{$text_x + 33}" y="65" font-size="38pt">
						<xsl:value-of select="$value"/>
					</text>
				</svg>
			</fo:instream-foreign-object>
	</xsl:template>

	<xsl:template match="mn:del">
		<fo:inline xsl:use-attribute-sets="del-style">
			<xsl:call-template name="refine_del-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>
	<!-- ================= -->
	<!-- END Added,deleted text -->
	<!-- ================= -->

	<!-- highlight text -->
	<xsl:template match="mn:hi | mn:span[@class = 'fmt-hi']" priority="3">
		<fo:inline xsl:use-attribute-sets="hi-style">
			<xsl:call-template name="refine_hi-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="text()[ancestor::mn:smallcap]" name="smallcaps">
		<xsl:param name="txt"/>
		<!-- <xsl:variable name="text" select="normalize-space(.)"/> --> <!-- https://github.com/metanorma/metanorma-iso/issues/1115 -->
		<xsl:variable name="text">
			<xsl:choose>
				<xsl:when test="$txt != ''">
					<xsl:value-of select="$txt"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="ratio_">0.75
		</xsl:variable>
		<xsl:variable name="ratio" select="number(normalize-space($ratio_))"/>
		<fo:inline font-size="{$ratio * 100}%" role="SKIP">
				<xsl:if test="string-length($text) &gt; 0">
					<xsl:variable name="smallCapsText">
						<xsl:call-template name="recursiveSmallCaps">
							<xsl:with-param name="text" select="$text"/>
							<xsl:with-param name="ratio" select="$ratio"/>
						</xsl:call-template>
					</xsl:variable>
					<!-- merge neighboring fo:inline -->
					<xsl:for-each select="xalan:nodeset($smallCapsText)/node()">
						<xsl:choose>
							<xsl:when test="self::fo:inline and preceding-sibling::node()[1][self::fo:inline]"><!-- <xsl:copy-of select="."/> --></xsl:when>
							<xsl:when test="self::fo:inline and @font-size">
								<xsl:variable name="curr_pos" select="count(preceding-sibling::node()) + 1"/>
								<!-- <curr_pos><xsl:value-of select="$curr_pos"/></curr_pos> -->
								<xsl:variable name="next_text_" select="count(following-sibling::node()[not(local-name() = 'inline')][1]/preceding-sibling::node())"/>
								<xsl:variable name="next_text">
									<xsl:choose>
										<xsl:when test="$next_text_ = 0">99999999</xsl:when>
										<xsl:otherwise><xsl:value-of select="$next_text_ + 1"/></xsl:otherwise>
									</xsl:choose>
								</xsl:variable>
								<!-- <next_text><xsl:value-of select="$next_text"/></next_text> -->
								<fo:inline>
									<xsl:copy-of select="@*"/>
									<xsl:copy-of select="./node()"/>
									<xsl:for-each select="following-sibling::node()[position() &lt; $next_text - $curr_pos]"> <!-- [self::fo:inline] -->
										<xsl:copy-of select="./node()"/>
									</xsl:for-each>
								</fo:inline>
							</xsl:when>
							<xsl:otherwise>
								<xsl:copy-of select="."/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
				</xsl:if>
			</fo:inline>
	</xsl:template>

	<xsl:template name="recursiveSmallCaps">
    <xsl:param name="text"/>
    <xsl:param name="ratio">0.75</xsl:param>
    <xsl:variable name="char" select="substring($text,1,1)"/>
    <!-- <xsl:variable name="upperCase" select="translate($char, $lower, $upper)"/> -->
		<xsl:variable name="upperCase" select="java:toUpperCase(java:java.lang.String.new($char))"/>
    <xsl:choose>
      <xsl:when test="$char=$upperCase">
        <fo:inline font-size="{100 div $ratio}%" role="SKIP">
          <xsl:value-of select="$upperCase"/>
        </fo:inline>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$upperCase"/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="string-length($text) &gt; 1">
      <xsl:call-template name="recursiveSmallCaps">
        <xsl:with-param name="text" select="substring($text,2)"/>
        <xsl:with-param name="ratio" select="$ratio"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

	<xsl:template match="mn:strike">
		<fo:inline xsl:use-attribute-sets="strike-style">
			<xsl:call-template name="refine_strike-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<!-- Example: <span style="font-family:&quot;Noto Sans JP&quot;">styled text</span> -->
	<xsl:template match="mn:span[@style]" priority="2">
		<xsl:variable name="styles__">
			<xsl:call-template name="split">
				<xsl:with-param name="pText" select="concat(@style,';')"/>
				<xsl:with-param name="sep" select="';'"/>
			</xsl:call-template>
		</xsl:variable>

		<xsl:variable name="quot">"</xsl:variable>
		<xsl:variable name="styles_">
			<xsl:for-each select="xalan:nodeset($styles__)/mnx:item">
				<xsl:variable name="key" select="normalize-space(substring-before(., ':'))"/>
				<xsl:variable name="value_" select="normalize-space(substring-after(translate(.,$quot,''), ':'))"/>
				<xsl:variable name="value">
					<xsl:choose>
						<!-- if font-size is digits only -->
						<xsl:when test="$key = 'font-size' and translate($value_, '0123456789', '') = ''"><xsl:value-of select="$value_"/>pt</xsl:when>
						<xsl:otherwise>
							<xsl:value-of select="$value_"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:if test="$key = 'font-family' or           $key = 'font-size' or          $key = 'color' or          $key = 'baseline-shift' or          $key = 'line-height'          ">
					<style name="{$key}"><xsl:value-of select="$value"/></style>
				</xsl:if>
				<xsl:if test="$key = 'text-indent'">
					<style name="padding-left"><xsl:value-of select="$value"/></style>
				</xsl:if>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="styles" select="xalan:nodeset($styles_)"/>
		<xsl:choose>
			<xsl:when test="$styles/style">
				<fo:inline>
					<xsl:for-each select="$styles/style">
						<xsl:attribute name="{@name}"><xsl:value-of select="."/></xsl:attribute>
					</xsl:for-each>
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- END: span[@style] -->

	<!-- Note: to enable the addition of character span markup with semantic styling for DIS Word output -->
	<xsl:template match="mn:span">
		<xsl:apply-templates/>
	</xsl:template>

	<!-- Don't break standard's numbers -->
	<!-- Example : <span class="stdpublisher">ISO</span> <span class="stddocNumber">10303</span>-<span class="stddocPartNumber">1</span>:<span class="stdyear">1994</span> -->
	<xsl:template match="mn:span[@class = 'stdpublisher' or @class = 'stddocNumber' or @class = 'stddocPartNumber' or @class = 'stdyear']" priority="2">
		<xsl:choose>
			<xsl:when test="ancestor::mn:table"><xsl:apply-templates/></xsl:when>
			<xsl:when test="following-sibling::*[2][self::mn:span][@class = 'stdpublisher' or @class = 'stddocNumber' or @class = 'stddocPartNumber' or @class = 'stdyear']">
				<fo:inline keep-with-next.within-line="always" role="SKIP"><xsl:apply-templates/></fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<xsl:template match="text()[not(ancestor::mn:table) and preceding-sibling::*[1][self::mn:span][@class = 'stdpublisher' or @class = 'stddocNumber' or @class = 'stddocPartNumber' or @class = 'stdyear'] and   following-sibling::*[1][self::mn:span][@class = 'stdpublisher' or @class = 'stddocNumber' or @class = 'stddocPartNumber' or @class = 'stdyear']]" priority="2">
		<fo:inline keep-with-next.within-line="always" role="SKIP"><xsl:value-of select="."/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:span[contains(@style, 'text-transform:none')]//text()" priority="5">
		<xsl:value-of select="."/>
	</xsl:template>

	<xsl:template match="mn:pre" name="pre">
		<fo:block xsl:use-attribute-sets="pre-style">
			<xsl:call-template name="refine_pre-style"/>
			<xsl:copy-of select="@id"/>
			<xsl:choose>

				<xsl:when test="ancestor::mn:sourcecode[@linenums = 'true'] and ancestor::*[local-name() = 'td'][1][not(preceding-sibling::*)]"> <!-- pre in the first td in the table with @linenums = 'true' -->
					<xsl:attribute name="role">SKIP</xsl:attribute>
					<xsl:if test="ancestor::mn:tr[1]/following-sibling::mn:tr"> <!-- is current tr isn't last -->
						<xsl:attribute name="margin-top">0pt</xsl:attribute>
						<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
					</xsl:if>
					<fo:instream-foreign-object fox:alt-text="{.}" content-width="95%" fox:placement="Inline" role="artifact">
						<math xmlns="http://www.w3.org/1998/Math/MathML">
							<mtext><xsl:value-of select="."/></mtext>
						</math>
					</fo:instream-foreign-object>
				</xsl:when>

				<xsl:otherwise>
					<xsl:apply-templates/>
				</xsl:otherwise>

			</xsl:choose>
		</fo:block>
	</xsl:template> <!-- pre -->

	<!-- ========================= -->
	<!-- END Rich text formatting -->
	<!-- ========================= -->

	<xsl:attribute-set name="permission-style">
	</xsl:attribute-set>

	<xsl:template name="refine_permission-style">
	</xsl:template>

	<xsl:attribute-set name="permission-name-style">
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_permission-name-style">
	</xsl:template>

	<xsl:attribute-set name="permission-label-style">
	</xsl:attribute-set>

	<xsl:template name="refine_permission-label-style">
	</xsl:template>

	<xsl:attribute-set name="requirement-style">
	</xsl:attribute-set>

	<xsl:template name="refine_requirement-style">
	</xsl:template>

	<xsl:attribute-set name="requirement-name-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_requirement-name-style">
	</xsl:template>

	<xsl:attribute-set name="requirement-label-style">
	</xsl:attribute-set>

	<xsl:template name="refine_requirement-label-style">
	</xsl:template>

	<xsl:attribute-set name="subject-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="inherit-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="description-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="specification-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="measurement-target-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="verification-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="import-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="component-style">
	</xsl:attribute-set>

	<xsl:attribute-set name="recommendation-style">
		<xsl:attribute name="border">1pt solid black</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_recommendation-style">
	</xsl:template>

	<xsl:attribute-set name="recommendation-name-style">
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_recommendation-name-style">
	</xsl:template>

	<xsl:attribute-set name="recommendation-label-style">
	</xsl:attribute-set>

	<xsl:template name="refine_recommendation-label-style">
	</xsl:template>

	<!-- ========== -->
	<!-- permission -->
	<!-- ========== -->
	<xsl:template match="mn:permission">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="permission-style">
			<xsl:call-template name="refine_permission-style"/>
			<xsl:apply-templates select="mn:fmt-name"/>
			<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:permission/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<fo:inline xsl:use-attribute-sets="permission-name-style">
				<xsl:call-template name="refine_permission-name-style"/>
				<xsl:apply-templates/><xsl:text>:</xsl:text>
			</fo:inline>

		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:permission/mn:label">
		<fo:block xsl:use-attribute-sets="permission-label-style">
			<xsl:call-template name="refine_permission-label-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>
	<!-- ========== -->
	<!-- ========== -->

	<!-- ========== -->
	<!-- requirement -->
	<!-- ========== -->
	<xsl:template match="mn:requirement">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="requirement-style">
			<xsl:call-template name="refine_requirement-style"/>
			<xsl:apply-templates select="mn:fmt-name"/>
			<xsl:apply-templates select="mn:label"/>
			<xsl:apply-templates select="@obligation"/>
			<xsl:apply-templates select="mn:subject"/>
			<xsl:apply-templates select="node()[not(self::mn:fmt-name) and not(self::mn:label) and not(self::mn:subject)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:requirement/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<fo:inline xsl:use-attribute-sets="requirement-name-style">
				<xsl:call-template name="refine_requirement-name-style"/>
				<xsl:apply-templates/><xsl:text>:</xsl:text>
			</fo:inline>

		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:requirement/mn:label">
		<fo:block xsl:use-attribute-sets="requirement-label-style">
			<xsl:call-template name="refine_requirement-label-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:requirement/@obligation">
			<fo:block>
				<fo:inline padding-right="3mm">Obligation</fo:inline><xsl:value-of select="."/>
			</fo:block>
	</xsl:template>

	<xsl:template match="mn:requirement/mn:subject" priority="2">
		<fo:block xsl:use-attribute-sets="subject-style">
			<xsl:text>Target Type </xsl:text><xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- ========== -->
	<!-- ========== -->

	<!-- ========== -->
	<!-- recommendation -->
	<!-- ========== -->
	<xsl:template match="mn:recommendation">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="recommendation-style">
			<xsl:call-template name="refine_recommendation-style"/>
			<xsl:apply-templates select="mn:fmt-name"/>
			<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:recommendation/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<fo:inline xsl:use-attribute-sets="recommendation-name-style">
				<xsl:call-template name="refine_recommendation-name-style"/>
				<xsl:apply-templates/><xsl:text>:</xsl:text>
			</fo:inline>

		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:recommendation/mn:label">
		<fo:block xsl:use-attribute-sets="recommendation-label-style">
			<xsl:call-template name="refine_recommendation-label-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>
	<!-- ========== -->
	<!-- END recommendation -->
	<!-- ========== -->

	<!-- ========== -->
	<!-- ========== -->

	<xsl:template match="mn:subject">
		<fo:block xsl:use-attribute-sets="subject-style">
			<xsl:text>Target Type </xsl:text><xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:div">
		<fo:block><xsl:apply-templates/></fo:block>
	</xsl:template>

	<xsl:template match="mn:inherit | mn:component[@class = 'inherit'] |           mn:div[@type = 'requirement-inherit'] |           mn:div[@type = 'recommendation-inherit'] |           mn:div[@type = 'permission-inherit']">
		<fo:block xsl:use-attribute-sets="inherit-style">
			<xsl:text>Dependency </xsl:text><xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:description | mn:component[@class = 'description'] |           mn:div[@type = 'requirement-description'] |           mn:div[@type = 'recommendation-description'] |           mn:div[@type = 'permission-description']">
		<fo:block xsl:use-attribute-sets="description-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:specification | mn:component[@class = 'specification'] |           mn:div[@type = 'requirement-specification'] |           mn:div[@type = 'recommendation-specification'] |           mn:div[@type = 'permission-specification']">
		<fo:block xsl:use-attribute-sets="specification-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:measurement-target | mn:component[@class = 'measurement-target'] |           mn:div[@type = 'requirement-measurement-target'] |           mn:div[@type = 'recommendation-measurement-target'] |           mn:div[@type = 'permission-measurement-target']">
		<fo:block xsl:use-attribute-sets="measurement-target-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:verification | mn:component[@class = 'verification'] |           mn:div[@type = 'requirement-verification'] |           mn:div[@type = 'recommendation-verification'] |           mn:div[@type = 'permission-verification']">
		<fo:block xsl:use-attribute-sets="verification-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:import | mn:component[@class = 'import'] |           mn:div[@type = 'requirement-import'] |           mn:div[@type = 'recommendation-import'] |           mn:div[@type = 'permission-import']">
		<fo:block xsl:use-attribute-sets="import-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:div[starts-with(@type, 'requirement-component')] |           mn:div[starts-with(@type, 'recommendation-component')] |           mn:div[starts-with(@type, 'permission-component')]">
		<fo:block xsl:use-attribute-sets="component-style">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>
	<!-- ========== -->
	<!-- END  -->
	<!-- ========== -->

	<!-- ========== -->
	<!-- requirement, recommendation, permission table -->
	<!-- ========== -->
	<xsl:template match="mn:table[@class = 'recommendation' or @class='requirement' or @class='permission']">
		<fo:block-container margin-left="0mm" margin-right="0mm" margin-bottom="12pt" role="SKIP">
			<xsl:if test="ancestor::mn:table[@class = 'recommendation' or @class='requirement' or @class='permission']">
				<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
			</xsl:if>
			<xsl:call-template name="setNamedDestination"/>
			<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">
				<fo:table id="{@id}" table-layout="fixed" width="100%"> <!-- border="1pt solid black" -->
					<xsl:if test="ancestor::mn:table[@class = 'recommendation' or @class='requirement' or @class='permission']">
						<!-- <xsl:attribute name="border">0.5pt solid black</xsl:attribute> -->
					</xsl:if>
					<xsl:variable name="simple-table">
						<xsl:call-template name="getSimpleTable">
							<xsl:with-param name="id" select="@id"/>
						</xsl:call-template>
					</xsl:variable>
					<xsl:variable name="cols-count" select="count(xalan:nodeset($simple-table)//mn:tr[1]/mn:td)"/>
					<xsl:if test="$cols-count = 2 and not(ancestor::*[local-name()='table'])">
						<fo:table-column column-width="30%"/>
						<fo:table-column column-width="70%"/>
					</xsl:if>
					<xsl:apply-templates mode="requirement"/>
				</fo:table>
				<!-- fn processing -->
				<xsl:if test=".//mn:fn">
					<xsl:for-each select="mn:tbody">
						<fo:block font-size="90%" border-bottom="1pt solid black">
							<xsl:call-template name="table_fn_display"/>
						</fo:block>
					</xsl:for-each>
				</xsl:if>
			</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<xsl:template match="*[local-name()='thead']" mode="requirement">
		<fo:table-header>
			<xsl:apply-templates mode="requirement"/>
		</fo:table-header>
	</xsl:template>

	<xsl:template match="*[local-name()='tbody']" mode="requirement">
		<fo:table-body>
			<xsl:apply-templates mode="requirement"/>
		</fo:table-body>
	</xsl:template>

	<xsl:template match="*[local-name()='tr']" mode="requirement">
		<fo:table-row height="7mm" border-bottom="0.5pt solid grey">

			<xsl:if test="parent::*[local-name()='thead'] or starts-with(*[local-name()='td' or local-name()='th'][1], 'Requirement ') or starts-with(*[local-name()='td' or local-name()='th'][1], 'Recommendation ')">
				<xsl:attribute name="font-weight">bold</xsl:attribute>
			</xsl:if>

			<xsl:apply-templates mode="requirement"/>
		</fo:table-row>
	</xsl:template>

	<xsl:template match="*[local-name()='th']" mode="requirement">
		<fo:table-cell text-align="{@align}" display-align="center" padding="1mm" padding-left="2mm"> <!-- border="0.5pt solid black" -->
			<xsl:call-template name="setTextAlignment">
				<xsl:with-param name="default">left</xsl:with-param>
			</xsl:call-template>

			<xsl:call-template name="setTableCellAttributes"/>

			<fo:block role="SKIP">
				<xsl:apply-templates/>
			</fo:block>
		</fo:table-cell>
	</xsl:template>

	<xsl:template match="*[local-name()='td']" mode="requirement">
		<fo:table-cell text-align="{@align}" display-align="center" padding="1mm" padding-left="2mm"> <!-- border="0.5pt solid black" -->
			<xsl:if test="mn:table[@class = 'recommendation' or @class='requirement' or @class='permission']">
				<xsl:attribute name="padding">0mm</xsl:attribute>
				<xsl:attribute name="padding-left">0mm</xsl:attribute>
			</xsl:if>
			<xsl:call-template name="setTextAlignment">
				<xsl:with-param name="default">left</xsl:with-param>
			</xsl:call-template>

			<xsl:if test="following-sibling::*[local-name()='td'] and not(preceding-sibling::*[local-name()='td'])">
				<xsl:attribute name="font-weight">bold</xsl:attribute>
			</xsl:if>

			<xsl:call-template name="setTableCellAttributes"/>

			<fo:block role="SKIP">
				<xsl:apply-templates/>
			</fo:block>
		</fo:table-cell>
	</xsl:template>

	<xsl:template match="mn:p[@class='RecommendationTitle' or @class = 'RecommendationTestTitle']" priority="2">
		<fo:block font-size="11pt">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="*[local-name() = 'p2'][ancestor::mn:table[@class = 'recommendation' or @class='requirement' or @class='permission']]">
		<fo:block>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>
	<!-- ========== -->
	<!-- END requirement, recommendation, permission table -->
	<!-- ========== -->

	<xsl:attribute-set name="terms-style">
		<xsl:attribute name="role">Sect</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_terms-style">
	</xsl:template>

	<xsl:attribute-set name="term-style">
		<xsl:attribute name="role">Sect</xsl:attribute>
		<xsl:attribute name="margin-bottom">10pt</xsl:attribute>
	</xsl:attribute-set> <!-- term-style -->

	<xsl:template name="refine_term-style">
	</xsl:template>

	<xsl:attribute-set name="term-kind-style">
	</xsl:attribute-set>

	<xsl:template name="refine_term-kind-style">
	</xsl:template>

	<xsl:attribute-set name="term-number-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set> <!-- term-name-style -->

	<xsl:template name="refine_term-number-style">
	</xsl:template>

	<xsl:attribute-set name="term-preferred-block-style">
		<xsl:attribute name="line-height">1.1</xsl:attribute>
	</xsl:attribute-set> <!-- preferred-block-style -->

	<xsl:template name="refine_term-preferred-block-style">
	</xsl:template>

	<xsl:attribute-set name="term-preferred-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set> <!-- preferred-term-style -->

	<xsl:template name="refine_term-preferred-style">
		<xsl:if test="mn:strong">
			<xsl:attribute name="font-weight">normal</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="term-domain-style">
	</xsl:attribute-set> <!-- term-domain-style -->

	<xsl:template name="refine_term-domain-style">
	</xsl:template>

	<xsl:attribute-set name="term-admitted-style">
	</xsl:attribute-set> <!-- term-admitted-style -->

	<xsl:template name="refine_term-admitted-style">
	</xsl:template>

	<xsl:attribute-set name="term-deprecates-style">
	</xsl:attribute-set> <!-- term-deprecates-style -->

	<xsl:template name="refine_term-deprecates-style">
	</xsl:template>

	<xsl:attribute-set name="term-related-block-style" use-attribute-sets="term-preferred-block-style">
	</xsl:attribute-set>

	<xsl:template name="refine_term-related-block-style">
	</xsl:template>

	<xsl:attribute-set name="term-definition-style">
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
	</xsl:attribute-set> <!-- term-definition-style -->

	<xsl:template name="refine_term-definition-style">
	</xsl:template>

	<xsl:attribute-set name="term-termsource-style">
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set> <!-- term-termsource-style -->

	<xsl:template name="refine_term-termsource-style">
	</xsl:template> <!-- refine_term-termsource-style -->

	<xsl:attribute-set name="term-termsource-text-style">
	</xsl:attribute-set> <!-- term-termsource-text-style -->

	<xsl:template name="refine_term-termsource-text-style">
	</xsl:template>

	<xsl:attribute-set name="term-origin-style">
		<xsl:attribute name="color">blue</xsl:attribute>
		<xsl:attribute name="text-decoration">underline</xsl:attribute>
	</xsl:attribute-set> <!-- term-origin-style -->

	<xsl:template name="refine_term-origin-style">
	</xsl:template>

	<!-- ====== -->
	<!-- term      -->
	<!-- ====== -->

	<xsl:template match="mn:terms">
		<!-- <xsl:message>'terms' <xsl:number/> processing...</xsl:message> -->
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="terms-style">
			<xsl:call-template name="refine_terms-style"/>
			<xsl:call-template name="addTagElementT"/>

			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:term">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="term-style">
			<xsl:call-template name="refine_term-style"/>
			<xsl:call-template name="addTagElementT"/>

			<fo:block role="SKIP">

				<!-- element before fmt-defition -->
				<xsl:apply-templates select="node()[not(self::mn:fmt-name) and not(self::mn:fmt-definition) and not(preceding-sibling::mn:fmt-definition)]"/>
			</fo:block>

			<!-- elements after fmt-definition (include fmt-definition) -->
			<xsl:apply-templates select="node()[self::mn:fmt-definition or preceding-sibling::mn:fmt-definition]"/>

		</fo:block>
	</xsl:template>

	<xsl:template match="mn:term/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<!-- <xsl:variable name="level">
				<xsl:call-template name="getLevelTermName"/>
			</xsl:variable>
			<fo:inline role="H{$level}">
				<xsl:apply-templates />
			</fo:inline> -->
			<xsl:apply-templates/>
		</xsl:if>
	</xsl:template>
	<!-- ====== -->
	<!-- ====== -->

	<!-- ====== -->
	<!-- termsource -->
	<!-- origin -->
	<!-- modification -->
	<!-- ====== -->
	<xsl:template match="mn:fmt-termsource" name="termsource">
		<fo:block xsl:use-attribute-sets="term-termsource-style">

			<xsl:call-template name="refine_term-termsource-style"/>

			<!-- Example: [SOURCE: ISO 5127:2017, 3.1.6.02] -->
			<xsl:variable name="termsource_text">
				<xsl:apply-templates/>
			</xsl:variable>
			<xsl:copy-of select="$termsource_text"/>
			<!-- <xsl:choose>
				<xsl:when test="starts-with(normalize-space($termsource_text), '[')">
					<xsl:copy-of select="$termsource_text"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:if test="$namespace = 'bsi'">
						<xsl:choose>
							<xsl:when test="$document_type = 'PAS' and starts-with(mn:origin/@citeas, '[')"><xsl:text>{</xsl:text></xsl:when>
							<xsl:otherwise><xsl:text>[</xsl:text></xsl:otherwise>
						</xsl:choose>
					</xsl:if>
					<xsl:if test="$namespace = 'gb' or $namespace = 'iso' or $namespace = 'iec' or $namespace = 'itu' or $namespace = 'unece' or $namespace = 'unece-rec' or $namespace = 'nist-cswp'  or $namespace = 'nist-sp' or $namespace = 'ogc-white-paper' or $namespace = 'csa' or $namespace = 'csd' or $namespace = 'm3d' or $namespace = 'iho' or $namespace = 'bipm' or $namespace = 'jcgm'">
						<xsl:text>[</xsl:text>
					</xsl:if>
					<xsl:copy-of select="$termsource_text"/>
					<xsl:if test="$namespace = 'bsi'">
						<xsl:choose>
							<xsl:when test="$document_type = 'PAS' and starts-with(mn:origin/@citeas, '[')"><xsl:text>}</xsl:text></xsl:when>
							<xsl:otherwise><xsl:text>]</xsl:text></xsl:otherwise>
						</xsl:choose>
					</xsl:if>
					<xsl:if test="$namespace = 'gb' or $namespace = 'iso' or $namespace = 'iec' or $namespace = 'itu' or $namespace = 'unece' or $namespace = 'unece-rec' or $namespace = 'nist-cswp'  or $namespace = 'nist-sp' or $namespace = 'ogc-white-paper' or $namespace = 'csa' or $namespace = 'csd' or $namespace = 'm3d' or $namespace = 'iho' or $namespace = 'bipm' or $namespace = 'jcgm'">
						<xsl:text>]</xsl:text>
					</xsl:if>
				</xsl:otherwise>
			</xsl:choose> -->
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:fmt-termsource/text()[starts-with(., '[SOURCE: Adapted from: ') or     starts-with(., '[SOURCE: Quoted from: ') or     starts-with(., '[SOURCE: Modified from: ')]" priority="2">
		<xsl:text>[</xsl:text><xsl:value-of select="substring-after(., '[SOURCE: ')"/>
	</xsl:template>

	<xsl:template match="mn:fmt-termsource/text()">
		<xsl:if test="normalize-space() != ''">
			<xsl:value-of select="."/>
		</xsl:if>
	</xsl:template>

	<!-- text SOURCE: -->
	<xsl:template match="mn:fmt-termsource/mn:strong[1][following-sibling::*[1][self::mn:fmt-origin]]/text()">
		<fo:inline xsl:use-attribute-sets="term-termsource-text-style">
			<xsl:call-template name="refine_term-termsource-text-style"/>
			<xsl:value-of select="."/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:fmt-origin">
		<xsl:call-template name="insert_basic_link">
			<xsl:with-param name="element">
				<fo:basic-link internal-destination="{@bibitemid}" fox:alt-text="{@citeas}">
					<xsl:if test="normalize-space(@citeas) = ''">
						<xsl:attribute name="fox:alt-text"><xsl:value-of select="@bibitemid"/></xsl:attribute>
					</xsl:if>
					<fo:inline xsl:use-attribute-sets="term-origin-style">
						<xsl:call-template name="refine_term-origin-style"/>
						<xsl:apply-templates/>
					</fo:inline>
				</fo:basic-link>
			</xsl:with-param>
		</xsl:call-template>
	</xsl:template>

	<!-- not using, see https://github.com/glossarist/iev-document/issues/23 -->
	<xsl:template match="mn:modification">
		<xsl:variable name="title-modified">
			<xsl:call-template name="getLocalizedString">
				<xsl:with-param name="key">modified</xsl:with-param>
			</xsl:call-template>
		</xsl:variable>

		<xsl:variable name="text"><xsl:apply-templates/></xsl:variable>
		<xsl:choose>
			<xsl:when test="$lang = 'zh'"><xsl:text>、</xsl:text><xsl:value-of select="$title-modified"/><xsl:if test="normalize-space($text) != ''"><xsl:text>—</xsl:text></xsl:if></xsl:when>
			<xsl:otherwise><xsl:text>, </xsl:text><xsl:value-of select="$title-modified"/><xsl:if test="normalize-space($text) != ''"><xsl:text> — </xsl:text></xsl:if></xsl:otherwise>
		</xsl:choose>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:modification/mn:p">
		<fo:inline><xsl:apply-templates/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:modification/text()">
		<xsl:if test="normalize-space() != ''">
			<!-- <xsl:value-of select="."/> -->
			<xsl:call-template name="text"/>
		</xsl:if>
	</xsl:template>

	<!-- ====== -->
	<!-- ====== -->

	<!-- Preferred, admitted, deprecated -->
	<xsl:template match="mn:fmt-preferred">
		<xsl:variable name="level">
			<xsl:call-template name="getLevel"/>
		</xsl:variable>
		<xsl:variable name="font-size">inherit
		</xsl:variable>
		<xsl:variable name="levelTerm">
			<xsl:call-template name="getLevelTermName"/>
		</xsl:variable>
		<fo:block font-size="{normalize-space($font-size)}" role="H{$levelTerm}" xsl:use-attribute-sets="term-preferred-block-style">

			<xsl:call-template name="refine_term-preferred-block-style"/>

			<xsl:if test="parent::mn:term and not(preceding-sibling::mn:fmt-preferred)"> <!-- if first preffered in term, then display term's name -->

				<fo:block xsl:use-attribute-sets="term-number-style" role="SKIP">
					<xsl:call-template name="refine_term-number-style"/>

					<xsl:for-each select="ancestor::mn:term[1]/mn:fmt-name"><!-- change context -->
						<xsl:call-template name="setIDforNamedDestination"/>
					</xsl:for-each>

					<xsl:apply-templates select="ancestor::mn:term[1]/mn:fmt-name"/>
				</fo:block>
			</xsl:if>

			<fo:block xsl:use-attribute-sets="term-preferred-style" role="SKIP">
				<xsl:call-template name="refine_term-preferred-style"/>

				<xsl:apply-templates/>
			</fo:block>
		</fo:block>
	</xsl:template>

	<!-- <xsl:template match="mn:domain"> -->
		<!-- https://github.com/metanorma/isodoc/issues/607 
		<fo:inline xsl:use-attribute-sets="domain-style">&lt;<xsl:apply-templates/>&gt;</fo:inline>
		<xsl:text> </xsl:text> -->
		<!-- <xsl:if test="not(@hidden = 'true')">
			<xsl:apply-templates/>
		</xsl:if>
	</xsl:template> -->

	<!-- https://github.com/metanorma/isodoc/issues/632#issuecomment-2567163931 -->
	<xsl:template match="mn:domain"/>

	<xsl:template match="mn:fmt-admitted">
		<fo:block xsl:use-attribute-sets="term-admitted-style">
			<xsl:call-template name="refine_term-admitted-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:fmt-deprecates">
		<fo:block xsl:use-attribute-sets="term-deprecates-style">
			<xsl:call-template name="refine_term-deprecates-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- regarding ISO 10241-1:2011,  If there is more than one preferred term, each preferred term follows the previous one on a new line. -->
	<!-- in metanorma xml preferred terms delimited by semicolons -->
	<xsl:template match="mn:fmt-preferred/text()[contains(., ';')] | mn:fmt-preferred/mn:strong/text()[contains(., ';')]">
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.), ';', $linebreak)"/>
	</xsl:template>
	<!--  End Preferred, admitted, deprecated -->

	<xsl:template match="mn:fmt-related">
		<fo:block role="SKIP" xsl:use-attribute-sets="term-related-block-style">
			<xsl:call-template name="refine_term-related-block-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>
	<xsl:template match="mn:fmt-related/mn:p" priority="4">
		<fo:block>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- ========== -->
	<!-- definition -->
	<!-- ========== -->
	<xsl:template match="mn:fmt-definition">
		<fo:block xsl:use-attribute-sets="term-definition-style" role="SKIP">
			<xsl:call-template name="refine_term-definition-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:fmt-definition[preceding-sibling::mn:domain]">
		<xsl:apply-templates/>
	</xsl:template>
	<xsl:template match="mn:fmt-definition[preceding-sibling::mn:domain]/mn:p[1]">
		<fo:inline> <xsl:apply-templates/></fo:inline>
		<fo:block/>
	</xsl:template>
	<!-- ========== -->
	<!-- END definition -->
	<!-- ========== -->

	<xsl:template match="mn:definitions">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" role="Sect">
			<xsl:call-template name="addTagElementT"/>

			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:attribute-set name="termexample-style">
		<xsl:attribute name="font-size">10pt</xsl:attribute>
		<xsl:attribute name="margin-top">8pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">8pt</xsl:attribute>
		<xsl:attribute name="text-align">justify</xsl:attribute>
	</xsl:attribute-set> <!-- termexample-style -->

	<xsl:template name="refine_termexample-style">
	</xsl:template> <!-- refine_termexample-style -->

	<xsl:attribute-set name="termexample-name-style">
		<xsl:attribute name="padding-right">5mm</xsl:attribute>
	</xsl:attribute-set> <!-- termexample-name-style -->

	<xsl:template name="refine_termexample-name-style">
	</xsl:template>

	<xsl:attribute-set name="example-style">
		<!-- <xsl:attribute name="font-size">11pt</xsl:attribute> -->
		<xsl:attribute name="margin-top">4pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="text-align">justify</xsl:attribute>
	</xsl:attribute-set> <!-- example-style -->

	<xsl:template name="refine_example-style">
	</xsl:template> <!-- refine_example-style -->

	<xsl:attribute-set name="example-body-style">
	</xsl:attribute-set> <!-- example-body-style -->

	<xsl:template name="refine_example-body-style">
	</xsl:template>

	<xsl:attribute-set name="example-name-style">
		<!-- <xsl:attribute name="keep-with-next">always</xsl:attribute>
			<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
			<xsl:attribute name="font-weight">bold</xsl:attribute> -->
	</xsl:attribute-set> <!-- example-name-style -->

	<xsl:template name="refine_example-name-style">
	</xsl:template>

	<xsl:attribute-set name="example-p-style">
		<!-- <xsl:attribute name="font-size">11pt</xsl:attribute>
			<xsl:attribute name="margin-left">12.7mm</xsl:attribute> -->
		<xsl:attribute name="space-before">2pt</xsl:attribute>

	</xsl:attribute-set> <!-- example-p-style -->

	<xsl:template name="refine_example-p-style">
	</xsl:template> <!-- refine_example-p-style -->

	<!-- ====== -->
	<!-- termexample -->
	<!-- ====== -->
	<xsl:template match="mn:termexample">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="termexample-style">
			<xsl:call-template name="refine_termexample-style"/>
			<xsl:call-template name="setBlockSpanAll"/>

			<xsl:apply-templates select="mn:fmt-name"/>
			<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:termexample/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<fo:inline xsl:use-attribute-sets="termexample-name-style">
				<xsl:call-template name="refine_termexample-name-style"/>
				<xsl:apply-templates/> <!-- commented $namespace = 'ieee', https://github.com/metanorma/isodoc/issues/614-->
			</fo:inline>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:termexample/mn:p">
		<xsl:variable name="element">inline

			<xsl:value-of select="$example_display_in"/>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="contains($element, 'block')">
				<fo:block xsl:use-attribute-sets="example-p-style">

					<xsl:call-template name="refine_example-p-style"/>

					<xsl:apply-templates/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline><xsl:apply-templates/></fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- ====== -->
	<!-- ====== -->

	<!-- ====== -->
	<!-- example -->
	<!-- ====== -->

	<!-- There are a few cases:
	1. EXAMPLE text
	2. EXAMPLE
	        text
	3. EXAMPLE text line 1
	     text line 2
	4. EXAMPLE
	     text line 1
			 text line 2
	-->
	<xsl:variable name="example_display_in"><!-- don't change here, only for override xsl --></xsl:variable> <!-- block or inline -->
	<xsl:template match="mn:example" name="example">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block-container id="{@id}" xsl:use-attribute-sets="example-style" role="SKIP">

			<xsl:call-template name="setBlockSpanAll"/>

			<xsl:call-template name="refine_example-style"/>

			<xsl:variable name="fo_element">
				<xsl:if test=".//mn:table or .//mn:dl or *[not(self::mn:fmt-name)][1][self::mn:sourcecode]">block</xsl:if>
				<xsl:if test="normalize-space($example_display_in) != ''"><xsl:value-of select="$example_display_in"/></xsl:if>inline
			</xsl:variable>

			<fo:block-container margin-left="0mm" role="SKIP">

				<xsl:choose>

					<xsl:when test="contains(normalize-space($fo_element), 'block')">

						<!-- display name 'EXAMPLE' in a separate block  -->
						<fo:block>
							<xsl:apply-templates select="mn:fmt-name">
								<xsl:with-param name="fo_element" select="$fo_element"/>
							</xsl:apply-templates>
						</fo:block>

						<fo:block-container xsl:use-attribute-sets="example-body-style" role="SKIP">
							<xsl:call-template name="refine_example-body-style"/>
							<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">
								<xsl:variable name="example_body">
									<xsl:apply-templates select="node()[not(self::mn:fmt-name)]">
										<xsl:with-param name="fo_element" select="$fo_element"/>
									</xsl:apply-templates>
								</xsl:variable>
								<xsl:choose>
									<xsl:when test="xalan:nodeset($example_body)/*">
										<xsl:copy-of select="$example_body"/>
									</xsl:when>
									<xsl:otherwise><fo:block/><!-- prevent empty block-container --></xsl:otherwise>
								</xsl:choose>
							</fo:block-container>
						</fo:block-container>
					</xsl:when> <!-- end block -->

					<xsl:when test="contains(normalize-space($fo_element), 'list')">

						<xsl:variable name="provisional_distance_between_starts_">7
						</xsl:variable>
						<xsl:variable name="provisional_distance_between_starts" select="normalize-space($provisional_distance_between_starts_)"/>
						<xsl:variable name="indent_">0
						</xsl:variable>
						<xsl:variable name="indent" select="normalize-space($indent_)"/>

						<fo:list-block provisional-distance-between-starts="{$provisional_distance_between_starts}mm">
							<fo:list-item>
								<fo:list-item-label start-indent="{$indent}mm" end-indent="label-end()">
									<fo:block>
										<xsl:apply-templates select="mn:fmt-name">
											<xsl:with-param name="fo_element">block</xsl:with-param>
										</xsl:apply-templates>
									</fo:block>
								</fo:list-item-label>
								<fo:list-item-body start-indent="body-start()">
									<fo:block>
										<xsl:apply-templates select="node()[not(self::mn:fmt-name)]">
											<xsl:with-param name="fo_element" select="$fo_element"/>
										</xsl:apply-templates>
									</fo:block>
								</fo:list-item-body>
							</fo:list-item>
						</fo:list-block>
					</xsl:when> <!-- end list -->

					<xsl:otherwise> <!-- inline -->

						<!-- display 'EXAMPLE' and first element in the same line -->
						<fo:block>
							<xsl:apply-templates select="mn:fmt-name">
								<xsl:with-param name="fo_element" select="$fo_element"/>
							</xsl:apply-templates>
							<fo:inline>
								<xsl:apply-templates select="*[not(self::mn:fmt-name)][1]">
									<xsl:with-param name="fo_element" select="$fo_element"/>
								</xsl:apply-templates>
							</fo:inline>
						</fo:block>

						<xsl:if test="*[not(self::mn:fmt-name)][position() &gt; 1]">
							<!-- display further elements in blocks -->
							<fo:block-container xsl:use-attribute-sets="example-body-style" role="SKIP">
								<xsl:call-template name="refine_example-body-style"/>
								<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">
									<xsl:apply-templates select="*[not(self::mn:fmt-name)][position() &gt; 1]">
										<xsl:with-param name="fo_element" select="'block'"/>
									</xsl:apply-templates>
								</fo:block-container>
							</fo:block-container>
						</xsl:if>
					</xsl:otherwise> <!-- end inline -->

				</xsl:choose>
			</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<!-- example/name -->
	<xsl:template match="mn:example/mn:fmt-name">
		<xsl:param name="fo_element">block</xsl:param>

		<xsl:choose>
			<xsl:when test="ancestor::mn:appendix">
				<fo:inline>
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:when>
			<xsl:when test="contains(normalize-space($fo_element), 'block')">
				<fo:block xsl:use-attribute-sets="example-name-style">
					<xsl:apply-templates/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline xsl:use-attribute-sets="example-name-style">
					<xsl:call-template name="refine_example-name-style"/>
					<xsl:apply-templates/>:  <!-- $namespace = 'ieee', see https://github.com/metanorma/isodoc/issues/614  -->
				</fo:inline>
			</xsl:otherwise>
		</xsl:choose>

	</xsl:template>

	<!-- table/example/name, table/tfoot//example/name -->
	<xsl:template match="mn:table/mn:example/mn:fmt-name |  mn:table/mn:tfoot//mn:example/mn:fmt-name">
		<fo:inline xsl:use-attribute-sets="example-name-style">
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:example/mn:p">
		<xsl:param name="fo_element">block</xsl:param>

		<xsl:variable name="num"><xsl:number/></xsl:variable>
		<xsl:variable name="element">
			<xsl:value-of select="$fo_element"/>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="starts-with(normalize-space($element), 'block')">
				<fo:block-container role="SKIP">
					<xsl:if test="ancestor::mn:li and contains(normalize-space($fo_element), 'block')">
						<xsl:attribute name="margin-left">0mm</xsl:attribute>
						<xsl:attribute name="margin-right">0mm</xsl:attribute>
					</xsl:if>
					<fo:block xsl:use-attribute-sets="example-p-style">

						<xsl:call-template name="refine_example-p-style"/>

						<xsl:apply-templates/>
					</fo:block>
				</fo:block-container>
			</xsl:when>
			<xsl:when test="starts-with(normalize-space($element), 'list')">
				<fo:block xsl:use-attribute-sets="example-p-style">
					<xsl:apply-templates/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline xsl:use-attribute-sets="example-p-style">
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- example/p -->

	<!-- ====== -->
	<!-- ====== -->

	<!-- ========================== -->
	<!-- Table styles -->
	<!-- ========================== -->
	<xsl:variable name="table-border_">0.5pt solid black
	</xsl:variable>
	<xsl:variable name="table-border" select="normalize-space($table-border_)"/>

	<xsl:variable name="table-cell-border_">
	</xsl:variable>
	<xsl:variable name="table-cell-border" select="normalize-space($table-cell-border_)"/>

	<xsl:attribute-set name="table-container-style">
		<xsl:attribute name="margin-left">0mm</xsl:attribute>
		<xsl:attribute name="margin-right">0mm</xsl:attribute>
		<xsl:attribute name="font-size">9pt</xsl:attribute>
		<xsl:attribute name="space-after">18pt</xsl:attribute>
	</xsl:attribute-set> <!-- table-container-style -->

	<xsl:template name="refine_table-container-style">
		<xsl:param name="margin-side"/>
		<xsl:if test="contains(translate(@style, ' ', ''), 'border:none')">
			<xsl:attribute name="font-size">inherit</xsl:attribute>
		</xsl:if>
		<!-- end table block-container attributes -->
	<?extend?>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="in_annex" select="boolean(ancestor::mn:annex)"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="n_cols_">
			<xsl:choose>
				<xsl:when test="mn:colgroup"><xsl:value-of select="count(mn:colgroup/mn:col)"/></xsl:when>
				<xsl:otherwise><xsl:value-of select="count(mn:thead/mn:tr[1]/*)"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-size">
			<xsl:choose>
				<!-- the 2021 report prints its gap/measure matrices at the
						10pt body size -->
				<xsl:when test="@landscape = 'true' and $iala_is_report">10pt</xsl:when>
				<!-- the 2017 manual prints the many-column annex radio tables
						one step below the body size and the few-column annex
						matrices (the ITU recommendations table) a further step
						down, and the wide body matrices (Tables 1-2) in
						miniature -->
				<xsl:when test="@landscape = 'true' and $iala_is_manual and $in_annex and $n_cols_ &gt;= 8">9.5pt</xsl:when>
				<xsl:when test="@landscape = 'true' and $iala_is_manual and $in_annex">9pt</xsl:when>
				<xsl:when test="@landscape = 'true' and $iala_is_manual">6pt</xsl:when>
				<xsl:otherwise>10pt</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:template> <!-- refine_table-container-style -->

	<xsl:attribute-set name="table-style">
		<xsl:attribute name="table-omit-footer-at-break">true</xsl:attribute>
		<xsl:attribute name="table-layout">fixed</xsl:attribute>
		<xsl:attribute name="border"><xsl:value-of select="$table-border"/></xsl:attribute>
	</xsl:attribute-set><!-- table-style -->

	<xsl:template name="refine_table-style">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-side"/>
		<xsl:call-template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="setBordersTableArray"/>
		<xsl:call-template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="setNoBordersForTableList"/>
		<!-- the letter membership tables print trimmed, not full measure -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:attribute name="width">66%</xsl:attribute>
		</xsl:if>
		<!-- the A1x bilingual resolutions print the facing columns without
			the grid -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_a1x">
			<xsl:attribute name="border">none</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_table-style -->

	<xsl:attribute-set name="table-number-style">
	</xsl:attribute-set>

	<xsl:template name="refine_table-number-style">
	</xsl:template>

	<xsl:attribute-set name="table-name-style">
		<xsl:attribute name="role">Caption</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="font-size">10pt</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-size">11pt</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-weight">normal</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-style">italic</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_secondary_gray"/></xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="space-before">12pt</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set> <!-- table-name-style -->

	<xsl:template name="refine_table-name-style">
		<xsl:param name="continued"/>
		<xsl:if test="$continued = 'true'">
			<xsl:attribute name="role">SKIP</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_table-name-style -->

	<xsl:attribute-set name="table-row-style">
		<xsl:attribute name="min-height">4mm</xsl:attribute>
		<xsl:attribute name="min-height">3mm</xsl:attribute> <!-- + padding-top + padding-bottom -->
	</xsl:attribute-set>

	<xsl:attribute-set name="table-header-row-style" use-attribute-sets="table-row-style">
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="background-color">rgb(217, 217, 217)</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_table-header-row-style">

		<xsl:call-template name="setBordersTableArray"/>

		<xsl:call-template name="setNoBordersForTableList"/>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="background-color">transparent</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_corporate_blue"/></xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_model_course">
			<xsl:attribute name="color"><xsl:value-of select="$color_primary_model_course"/></xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_table-header-row-style -->

	<xsl:attribute-set name="table-footer-row-style" use-attribute-sets="table-row-style">
	</xsl:attribute-set>

	<xsl:template name="refine_table-footer-row-style">

		<xsl:call-template name="setNoBordersForTableList"/>
	</xsl:template> <!-- refine_table-footer-row-style -->

	<xsl:attribute-set name="table-body-row-style" use-attribute-sets="table-row-style">

	</xsl:attribute-set>

	<xsl:template name="refine_table-body-row-style">

		<xsl:call-template name="setBordersTableArray"/>

		<xsl:call-template name="setNoBordersForTableList"/>
	<?extend?>
		<!-- @type added in <xsl:template match="mn:table" mode="document_revision"> -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:table[@type = 'revision']">
			<!--not 15mm, because there are padding-top and padding-bottom -->
			<xsl:attribute name="min-height">12mm</xsl:attribute>
		</xsl:if>
		<!-- Published standards print roomy table rows (~13mm); the generated
			ones were text-height, squeezing sections 7-8 onto the previous page -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_standard and not(ancestor::mn:table[@type = 'revision'])">
			<xsl:attribute name="min-height">12mm</xsl:attribute>
		</xsl:if>
		<!-- The published G1195 spreads its landscape Annex A descriptors over
			five pages at roughly half a page per element row; the generated
			rows were text-height and packed the table tighter -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_guide_family and ancestor::mn:annex and ancestor::mn:table[@landscape = 'true'] and not(ancestor::mn:table[@type = 'revision'])">
			<xsl:attribute name="min-height">38mm</xsl:attribute>
		</xsl:if>
		<!-- The document history table never splits: it moves whole to the
			next page, leaving the clause heading at the bottom of the previous
			one (S1060 published layout) -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_standard and ancestor::mn:table[ancestor::mn:clause[mn:fmt-title[contains(translate(normalize-space(.), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz'), 'document history')]]]">
			<xsl:attribute name="keep-with-next">always</xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_a1x">
			<xsl:attribute name="min-height">0mm</xsl:attribute>
		</xsl:if>
		
	</xsl:template> <!-- refine_table-body-row-style -->

	<xsl:attribute-set name="table-header-cell-style">
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="padding-left">1mm</xsl:attribute>
		<xsl:attribute name="padding-right">1mm</xsl:attribute>
		<xsl:attribute name="display-align">center</xsl:attribute>
		<xsl:attribute name="padding-top">1.5mm</xsl:attribute>
		<xsl:attribute name="padding-left">2mm</xsl:attribute>
		<xsl:attribute name="padding-bottom">1.5mm</xsl:attribute>
		<xsl:attribute name="padding-right">1.5mm</xsl:attribute>
		<xsl:attribute name="border"><xsl:value-of select="$table-border"/></xsl:attribute>
	</xsl:attribute-set> <!-- table-header-cell-style -->

	<xsl:template name="refine_table-header-cell-style">

		<xsl:call-template name="setBordersTableArray"/>

		<xsl:if test="$lang = 'ar'">
			<xsl:attribute name="padding-right">1mm</xsl:attribute>
		</xsl:if>

		<xsl:call-template name="setTableCellAttributes"/>

		<xsl:if test="ancestor::mn:fmt-ol or ancestor::mn:fmt-ul">
			<xsl:attribute name="display-align">before</xsl:attribute>
			<xsl:attribute name="text-align">left</xsl:attribute>
			<xsl:if test="following-sibling::*">
				<xsl:attribute name="padding-right">4mm</xsl:attribute>
			</xsl:if>
			<xsl:call-template name="setNoBordersForTableList"/>
		</xsl:if>

	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="padding-left">4mm</xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:table[@landscape = 'true'] and ($iala_is_report or $iala_is_manual)">
			<xsl:attribute name="padding-left">2mm</xsl:attribute>
			<xsl:attribute name="padding-right">2mm</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_a1x">
			<xsl:attribute name="padding-left">0mm</xsl:attribute>
			<xsl:attribute name="padding-right">0mm</xsl:attribute>
			<xsl:attribute name="padding-top">3mm</xsl:attribute>
			<xsl:attribute name="padding-bottom">3mm</xsl:attribute>
			<xsl:attribute name="font-size">16pt</xsl:attribute>
			<!-- the printed French column wraps the resolution header after
					"de": under the substituted Carlito metrics the wrap
					reproduces with a small size lift on the French cell -->

		</xsl:if>
	</xsl:template> <!-- refine_table-header-cell-style -->

	<xsl:attribute-set name="table-cell-style">
		<xsl:attribute name="display-align">center</xsl:attribute>
		<xsl:attribute name="padding-left">1mm</xsl:attribute>
		<xsl:attribute name="padding-right">1mm</xsl:attribute>
		<xsl:attribute name="padding-top">1.5mm</xsl:attribute>
		<xsl:attribute name="padding-left">2mm</xsl:attribute>
		<xsl:attribute name="padding-bottom">1.5mm</xsl:attribute>
		<xsl:attribute name="padding-right">1.5mm</xsl:attribute>
		<xsl:attribute name="border"><xsl:value-of select="$table-border"/></xsl:attribute>
	</xsl:attribute-set> <!-- table-cell-style -->

	<xsl:template name="refine_table-cell-style">

		<xsl:if test="$lang = 'ar'">
			<xsl:attribute name="padding-right">1mm</xsl:attribute>
		</xsl:if>
		<xsl:if test="contains(translate(ancestor::mn:table/@style, ' ', ''), 'border:none')">
			<xsl:attribute name="padding-left">0mm</xsl:attribute>
		</xsl:if>

		<xsl:call-template name="setBordersTableArray"/>

		<xsl:if test="ancestor::mn:fmt-ol or ancestor::mn:fmt-ul">
			<xsl:attribute name="display-align">before</xsl:attribute>
			<xsl:attribute name="text-align">left</xsl:attribute>
			<xsl:if test="following-sibling::*">
				<xsl:attribute name="padding-right">4mm</xsl:attribute>
			</xsl:if>
			<xsl:call-template name="setNoBordersForTableList"/>
		</xsl:if>

	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="padding-left">4mm</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="display-align">center</xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_guide_family and not(ancestor::mn:table[@landscape = 'true'])">
			<!-- the published guide-family body tables set compact cells
				(the Annex D assessment matrix spreads over four pages) -->
			<xsl:if test="not(ancestor::mn:clause[@type = 'revision'])">
				<xsl:attribute name="padding-left">2.5mm</xsl:attribute>
				<xsl:attribute name="padding-right">1.5mm</xsl:attribute>
				<xsl:attribute name="padding-top">0.5mm</xsl:attribute>
				<xsl:attribute name="padding-bottom">0.5mm</xsl:attribute>
				<xsl:attribute name="font-size">9pt</xsl:attribute>
			</xsl:if>
			<xsl:attribute name="line-height">1.12</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:table[@landscape = 'true'] and ($iala_is_report or $iala_is_manual)">
			<xsl:attribute name="padding-left">2mm</xsl:attribute>
			<xsl:attribute name="padding-right">2mm</xsl:attribute>
			<xsl:attribute name="padding-top">1.25mm</xsl:attribute>
			<xsl:attribute name="padding-bottom">1.25mm</xsl:attribute>
			<xsl:choose>
				<!-- the manual's dense radio matrices print tight leading;
						the report's gap/measure tables keep the house
						line-height of the published 2021 PDF -->
				<xsl:when test="$iala_is_manual"><xsl:attribute name="line-height">1.15</xsl:attribute></xsl:when>
				<xsl:otherwise><xsl:attribute name="line-height">1.2</xsl:attribute></xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<!-- Published standards print roomy rows (~13mm) with the cell content
			centred; padding (not row min-height, unsupported by FOP here)
			reproduces the height and pushes the late sections to their own page -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_standard and not(ancestor::mn:table[@type = 'revision'])">
			<xsl:attribute name="padding-top">3.2mm</xsl:attribute>
			<xsl:attribute name="padding-bottom">3.2mm</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_a1x">
			<xsl:attribute name="padding-left">0mm</xsl:attribute>
			<xsl:attribute name="padding-right">0mm</xsl:attribute>
			<xsl:attribute name="padding-top">2.2mm</xsl:attribute>
			<xsl:attribute name="padding-bottom">2.2mm</xsl:attribute>
			<xsl:attribute name="border">none</xsl:attribute>
			<xsl:if test="following-sibling::mn:td">
				<xsl:attribute name="border-right">0.2pt solid black</xsl:attribute>
				<xsl:attribute name="padding-right">1mm</xsl:attribute>
			</xsl:if>
			<xsl:if test="preceding-sibling::mn:td">
				<xsl:attribute name="padding-left">2mm</xsl:attribute>
			</xsl:if>
			<xsl:variable name="a13_row" select="count(parent::mn:tr/preceding-sibling::mn:tr) + 1 + count(ancestor::mn:tbody[1]/preceding-sibling::mn:thead[1]/mn:tr)"/>
			<xsl:attribute name="font-size">
				<xsl:choose>
					<xsl:when test="$a13_row = 1 or $a13_row = 3">18pt</xsl:when>
					<xsl:when test="$a13_row = 2 or $a13_row = 4">16pt</xsl:when>
					<xsl:when test="$a13_row = 5 or $a13_row = 4">14pt</xsl:when>
					<xsl:otherwise>11pt</xsl:otherwise>
				</xsl:choose>
			</xsl:attribute>
			<xsl:if test="$a13_row &lt;= 3">
				<xsl:attribute name="color"><xsl:value-of select="$color_corporate_blue"/></xsl:attribute>
				<xsl:attribute name="padding-top">0mm</xsl:attribute>
				<xsl:attribute name="padding-bottom">0mm</xsl:attribute>
			</xsl:if>
			<xsl:if test="$a13_row = 4">
				<xsl:attribute name="padding-top">3mm</xsl:attribute>
				<xsl:attribute name="padding-bottom">0mm</xsl:attribute>
			</xsl:if>
			<xsl:if test="$a13_row = 5">
				<xsl:attribute name="padding-top">0mm</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<!-- the letter membership tables print compact: tight rows on a
			trimmed table width -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:attribute name="padding-top">0.2mm</xsl:attribute>
			<xsl:attribute name="padding-bottom">0.2mm</xsl:attribute>
		</xsl:if>
	<?extend?>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_model_course">
			<xsl:if test="ancestor::mn:table[1]/@plain = 'true'">
				<xsl:attribute name="font-size">11pt</xsl:attribute>
				<xsl:attribute name="padding-left">0mm</xsl:attribute>
			</xsl:if>
		</xsl:if>
	</xsl:template> <!-- refine_table-cell-style -->

	<xsl:attribute-set name="table-footer-cell-style">
		<xsl:attribute name="border">solid black 1pt</xsl:attribute>
		<xsl:attribute name="padding-left">1mm</xsl:attribute>
		<xsl:attribute name="padding-right">1mm</xsl:attribute>
		<xsl:attribute name="padding-top">1mm</xsl:attribute>
		<xsl:attribute name="border"><xsl:value-of select="$table-border"/></xsl:attribute>
	</xsl:attribute-set> <!-- table-footer-cell-style -->

	<xsl:template name="refine_table-footer-cell-style">

		<xsl:call-template name="setNoBordersForTableList"/>
	</xsl:template> <!-- refine_table-footer-cell-style -->

	<xsl:attribute-set name="table-note-style">
		<xsl:attribute name="font-size">10pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<xsl:attribute name="font-size">inherit</xsl:attribute>
		<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
		<xsl:attribute name="space-after">6pt</xsl:attribute>
	</xsl:attribute-set><!-- table-note-style -->

	<xsl:template name="refine_table-note-style">
		<xsl:if test="self::mn:note">
			<xsl:attribute name="role">Note</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_table-note-style -->

	<xsl:attribute-set name="table-fn-style">
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set> <!-- table-fn-style -->

	<xsl:template name="refine_table-fn-style">
	</xsl:template>

	<xsl:attribute-set name="table-fn-number-style">
		<!-- <xsl:attribute name="padding-right">5mm</xsl:attribute> -->
	</xsl:attribute-set> <!-- table-fn-number-style -->

	<xsl:template name="refine_table-fn-number-style">
	</xsl:template>

	<xsl:attribute-set name="table-fmt-fn-label-style">
		<xsl:attribute name="font-size">80%</xsl:attribute>
		<xsl:attribute name="vertical-align">super</xsl:attribute>
	</xsl:attribute-set> <!-- table-fmt-fn-label-style -->

	<xsl:template name="refine_table-fmt-fn-label-style">
	</xsl:template>

	<xsl:attribute-set name="table-fn-body-style">
	</xsl:attribute-set>

	<xsl:template name="refine_table-fn-body-style">
	</xsl:template>

	<xsl:attribute-set name="table-fn-p-style">
		<xsl:attribute name="role">P</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_table-fn-p-style">
	</xsl:template>

	<xsl:template name="setNoBordersForTableList">
		<xsl:if test="ancestor::mn:fmt-ol or ancestor::mn:fmt-ul">
			<xsl:attribute name="border">none</xsl:attribute>
			<xsl:attribute name="border-top">none</xsl:attribute>
			<xsl:attribute name="border-bottom">none</xsl:attribute>
			<xsl:attribute name="border-left">none</xsl:attribute>
			<xsl:attribute name="border-right">none</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<!-- ========================== -->
	<!-- END Table styles -->
	<!-- ========================== -->

	<xsl:template match="*[local-name()='table']" priority="2">
		<xsl:choose>
			<xsl:when test="$table_only_with_id != '' and @id = $table_only_with_id">
				<xsl:call-template name="table"/>
			</xsl:when>
			<xsl:when test="$table_only_with_id != ''"><fo:block/><!-- to prevent empty fo:block-container --></xsl:when>
			<xsl:when test="$table_only_with_ids != '' and contains($table_only_with_ids, concat(@id, ' '))">
				<xsl:call-template name="table"/>
			</xsl:when>
			<xsl:when test="$table_only_with_ids != ''"><fo:block/><!-- to prevent empty fo:block-container --></xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="table"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="*[local-name()='table']" name="table">

		<xsl:variable name="table-preamble">
		</xsl:variable>

		<xsl:variable name="table">

			<xsl:variable name="simple-table">
				<xsl:if test="$isGenerateTableIF = 'true' and $isApplyAutolayoutAlgorithm = 'true'">
					<xsl:call-template name="getSimpleTable">
						<xsl:with-param name="id" select="@id"/>
					</xsl:call-template>
				</xsl:if>
			</xsl:variable>

			<xsl:if test="$debug = 'true' and normalize-space($simple-table) != ''">
				<!-- <redirect:write file="simple-table_{@id}.xml">
					<xsl:copy-of select="$simple-table"/>
				</redirect:write> -->
			</xsl:if>
			<!-- <xsl:variable name="simple-table" select="xalan:nodeset($simple-table_)"/> -->

			<!-- simple-table=<xsl:copy-of select="$simple-table"/> -->

			<!-- Display table's name before table as standalone block -->
			<!-- $namespace = 'iso' or  -->
			<xsl:apply-templates select="mn:fmt-name"/> <!-- table's title rendered before table -->
			<xsl:if test="not(mn:fmt-name)"> <!-- for https://github.com/metanorma/mn-samples-jis/issues/75#issuecomment-3922169930 -->
				<xsl:apply-templates select="mn:name">
					<xsl:with-param name="process">true</xsl:with-param>
				</xsl:apply-templates>
			</xsl:if>
			<xsl:call-template name="table_name_fn_display"/>

			<xsl:variable name="cols-count" select="count(xalan:nodeset($simple-table)/*/mn:tr[1]/mn:td)"/>

			<xsl:variable name="colwidths">
				<xsl:if test="not(mn:colgroup/mn:col) and not(@class = 'dl')">
					<xsl:call-template name="calculate-column-widths">
						<xsl:with-param name="cols-count" select="$cols-count"/>
						<xsl:with-param name="table" select="$simple-table"/>
					</xsl:call-template>
				</xsl:if>
			</xsl:variable>
			<!-- <xsl:variable name="colwidths" select="xalan:nodeset($colwidths_)"/> -->

			<!-- DEBUG -->
			<xsl:if test="$table_if_debug = 'true'">
				<fo:block font-size="60%">
					<xsl:apply-templates select="xalan:nodeset($colwidths)" mode="print_as_xml"/>
				</fo:block>
			</xsl:if>

			<!-- <xsl:copy-of select="$colwidths"/> -->

			<!-- <xsl:text disable-output-escaping="yes">&lt;!- -</xsl:text>
			DEBUG
			colwidths=<xsl:copy-of select="$colwidths"/>
		<xsl:text disable-output-escaping="yes">- -&gt;</xsl:text> -->

			<xsl:variable name="margin-side">
				<xsl:choose>
					<xsl:when test="$isApplyAutolayoutAlgorithm = 'true'">0</xsl:when>
					<xsl:when test="$isApplyAutolayoutAlgorithm = 'skip'">0</xsl:when>
					<xsl:when test="sum(xalan:nodeset($colwidths)//column) &gt; 75">15</xsl:when>
					<xsl:otherwise>0</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>

			<xsl:call-template name="setNamedDestination"/>

			<fo:block-container xsl:use-attribute-sets="table-container-style" role="SKIP">

				<xsl:for-each select="mn:fmt-name">
					<xsl:call-template name="setIDforNamedDestination"/>
				</xsl:for-each>

				<xsl:call-template name="refine_table-container-style">
					<xsl:with-param name="margin-side" select="$margin-side"/>
				</xsl:call-template>

				<!-- display table's name before table for PAS inside block-container (2-columnn layout) -->

				<xsl:variable name="table_width_default">100%</xsl:variable>
				<xsl:variable name="table_width">
					<!-- for centered table always 100% (@width will be set for middle/second cell of outer table) --><xsl:value-of select="$table_width_default"/>
				</xsl:variable>

				<xsl:variable name="table_attributes">

					<xsl:element name="table_attributes" use-attribute-sets="table-style">

						<xsl:if test="$margin-side != 0">
							<xsl:attribute name="margin-left">0mm</xsl:attribute>
							<xsl:attribute name="margin-right">0mm</xsl:attribute>
						</xsl:if>

						<xsl:attribute name="width"><xsl:value-of select="normalize-space($table_width)"/></xsl:attribute>

						<xsl:call-template name="refine_table-style">
							<xsl:with-param name="margin-side" select="$margin-side"/>
						</xsl:call-template>

						<xsl:call-template name="setTableStyles">
							<xsl:with-param name="scope">table</xsl:with-param>
						</xsl:call-template>

					</xsl:element>
				</xsl:variable>

				<xsl:if test="$isGenerateTableIF = 'true'">
					<!-- to determine start of table -->
					<fo:block id="{concat('table_if_start_',@id)}" keep-with-next="always" font-size="1pt">Start table '<xsl:value-of select="@id"/>'.</fo:block>
				</xsl:if>

				<fo:table id="{@id}">

					<xsl:if test="$isGenerateTableIF = 'true'">
						<xsl:attribute name="wrap-option">no-wrap</xsl:attribute>
					</xsl:if>

					<xsl:for-each select="xalan:nodeset($table_attributes)/table_attributes/@*">
						<xsl:attribute name="{local-name()}">
							<xsl:value-of select="."/>
						</xsl:attribute>
					</xsl:for-each>

					<xsl:variable name="isNoteOrFnExist" select="./mn:note[not(@type = 'units')] or ./mn:example or .//mn:fn[not(parent::mn:fmt-name)] or ./mn:fmt-source"/>
					<xsl:if test="$isNoteOrFnExist = 'true'">
						<!-- <xsl:choose>
							<xsl:when test="$namespace = 'plateau'"></xsl:when>
							<xsl:otherwise>
								
							</xsl:otherwise>
						</xsl:choose> -->
						<xsl:attribute name="border-bottom">0pt solid black</xsl:attribute><!-- set 0pt border, because there is a separete table below for footer -->
					</xsl:if>

					<xsl:choose>
						<xsl:when test="$isGenerateTableIF = 'true'">
							<!-- generate IF for table widths -->
							<!-- example:
								<tr>
									<td valign="top" align="left" id="tab-symdu_1_1">
										<p>Symbol</p>
										<word id="tab-symdu_1_1_word_1">Symbol</word>
									</td>
									<td valign="top" align="left" id="tab-symdu_1_2">
										<p>Description</p>
										<word id="tab-symdu_1_2_word_1">Description</word>
									</td>
								</tr>
							-->
							<!-- <debug-simple-table><xsl:copy-of select="$simple-table"/></debug-simple-table> -->

							<xsl:apply-templates select="xalan:nodeset($simple-table)" mode="process_table-if"/>

						</xsl:when>
						<xsl:otherwise>

							<xsl:choose>
								<xsl:when test="mn:colgroup/mn:col">
									<xsl:for-each select="mn:colgroup/mn:col">
										<fo:table-column column-width="{@width}"/>
									</xsl:for-each>
								</xsl:when>
								<xsl:when test="@class = 'dl'">
									<xsl:for-each select=".//*[local-name()='tr'][1]/*">
										<fo:table-column column-width="{@width}"/>
									</xsl:for-each>
								</xsl:when>
								<xsl:otherwise>
									<xsl:call-template name="insertTableColumnWidth">
										<xsl:with-param name="colwidths" select="$colwidths"/>
									</xsl:call-template>
								</xsl:otherwise>
							</xsl:choose>

							<xsl:choose>
								<xsl:when test="not(*[local-name()='tbody']) and *[local-name()='thead']">
									<xsl:apply-templates select="*[local-name()='thead']" mode="process_tbody"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:apply-templates select="node()[not(self::mn:fmt-name) and not(self::mn:note) and not(self::mn:example) and not(self::mn:dl) and not(self::mn:key) and not(self::mn:fmt-source) and not(self::mn:p)          and not(self::mn:thead) and not(self::mn:tfoot) and not(self::mn:fmt-footnote-container)]"/> <!-- process all table' elements, except name, header, footer, note, source and dl which render separaterely -->
								</xsl:otherwise>
							</xsl:choose>

						</xsl:otherwise>
					</xsl:choose>

				</fo:table>

				<xsl:variable name="colgroup" select="mn:colgroup"/>

				<!-- https://github.com/metanorma/metanorma-plateau/issues/171 -->

				<xsl:for-each select="*[local-name()='tbody']"><!-- select context to tbody -->
					<xsl:call-template name="insertTableFooterInSeparateTable">
						<xsl:with-param name="table_attributes" select="$table_attributes"/>
						<xsl:with-param name="colwidths" select="$colwidths"/>
						<xsl:with-param name="colgroup" select="$colgroup"/>
					</xsl:call-template>
				</xsl:for-each>

				<!-- https://github.com/metanorma/metanorma-plateau/issues/171
				<xsl:if test="$namespace = 'plateau'">
					<xsl:apply-templates select="*[not(local-name()='thead') and not(local-name()='tbody') and not(local-name()='tfoot') and not(local-name()='name')]" />
					<xsl:for-each select="*[local-name()='tbody']"> - select context to tbody -
						<xsl:variable name="table_fn_block">
							<xsl:call-template name="table_fn_display" />
						</xsl:variable>
						<xsl:copy-of select="$table_fn_block"/>
					</xsl:for-each>
				</xsl:if> -->

				<xsl:if test="*[local-name()='bookmark']"> <!-- special case: table/bookmark -->
					<fo:block keep-with-previous="always" line-height="0.1">
						<xsl:for-each select="*[local-name()='bookmark']">
							<xsl:call-template name="bookmark"/>
						</xsl:for-each>
					</fo:block>
				</xsl:if>

			</fo:block-container>
		</xsl:variable> <!-- END: variable name="table" -->

		<xsl:variable name="isAdded" select="@added"/>
		<xsl:variable name="isDeleted" select="@deleted"/>

		<xsl:choose>
			<xsl:when test="@width and @width != 'full-page-width' and @width != 'text-width'">

				<!-- centered table when table name is centered (see table-name-style) -->
				<fo:table table-layout="fixed" width="100%" xsl:use-attribute-sets="table-container-style" role="SKIP">
					<fo:table-column column-width="proportional-column-width(1)"/>
					<fo:table-column column-width="{@width}"/>
					<fo:table-column column-width="proportional-column-width(1)"/>
					<fo:table-body role="SKIP">
						<fo:table-row role="SKIP">
							<fo:table-cell column-number="2" role="SKIP">
								<xsl:copy-of select="$table-preamble"/>
								<fo:block role="SKIP">
									<xsl:call-template name="setTrackChangesStyles">
										<xsl:with-param name="isAdded" select="$isAdded"/>
										<xsl:with-param name="isDeleted" select="$isDeleted"/>
									</xsl:call-template>
									<xsl:copy-of select="$table"/>
								</fo:block>
							</fo:table-cell>
						</fo:table-row>
					</fo:table-body>
				</fo:table>

			</xsl:when>
			<xsl:otherwise>
				<xsl:choose>
					<xsl:when test="$isAdded = 'true' or $isDeleted = 'true'">
						<xsl:copy-of select="$table-preamble"/>
						<fo:block>
							<xsl:call-template name="setTrackChangesStyles">
								<xsl:with-param name="isAdded" select="$isAdded"/>
								<xsl:with-param name="isDeleted" select="$isDeleted"/>
							</xsl:call-template>
							<xsl:copy-of select="$table"/>
						</fo:block>
					</xsl:when>
					<xsl:otherwise>
						<xsl:copy-of select="$table-preamble"/>
						<xsl:copy-of select="$table"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>

	</xsl:template>

	<xsl:template name="setBordersTableArray">
	</xsl:template>

	<!-- table/name-->
	<xsl:template match="mn:table[not(mn:fmt-name)]/mn:name"> <!-- for https://github.com/metanorma/mn-samples-jis/issues/75#issuecomment-3922169930 -->
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<xsl:call-template name="table_name"/>
		</xsl:if>
	</xsl:template>
	<xsl:template match="*[local-name()='table']/mn:fmt-name" name="table_name">
		<xsl:param name="continued"/>
		<xsl:param name="cols-count"/>
		<xsl:if test="normalize-space() != ''">

			<fo:block xsl:use-attribute-sets="table-name-style">
				<xsl:call-template name="refine_table-name-style">
					<xsl:with-param name="continued" select="$continued"/>
				</xsl:call-template>

				<!-- <Caption><P> tags, see https://github.com/metanorma/metanorma-pdfa/issues/81 -->
				<fo:block role="P">

					<xsl:if test="$continued = 'true'">
						<xsl:attribute name="role">SKIP</xsl:attribute>
					</xsl:if>

					<xsl:choose>
						<xsl:when test="$continued = 'true'">
						</xsl:when>
						<xsl:otherwise>
							<xsl:apply-templates/>
						</xsl:otherwise>
					</xsl:choose>

				</fo:block>
			</fo:block> <!-- END: Table name -->

			<!-- <xsl:if test="$namespace = 'bsi' or $namespace = 'pas' or $namespace = 'iec' or $namespace = 'iso'"> -->
			<xsl:if test="$continued = 'true'">

				<!-- to prevent the error 'THead element may contain only TR elements' -->

				<xsl:choose>
					<xsl:when test="string(number($cols-count)) != 'NaN'">
						<fo:table width="100%" table-layout="fixed" role="SKIP">
							<fo:table-body role="SKIP">
								<fo:table-row>
									<fo:table-cell role="TH" number-columns-spanned="{$cols-count}">
										<fo:block text-align="right" role="SKIP">
											<xsl:apply-templates select="../mn:note[@type = 'units']/node()"/>
										</fo:block>
									</fo:table-cell>
								</fo:table-row>
							</fo:table-body>
						</fo:table>
					</xsl:when>
					<xsl:otherwise>
						<fo:block text-align="right">
							<xsl:apply-templates select="../mn:note[@type = 'units']/node()"/>
						</fo:block>
					</xsl:otherwise>
				</xsl:choose>

			</xsl:if>
			<!-- </xsl:if> -->

		</xsl:if>
	</xsl:template> <!-- table/name -->

	<!-- workaround solution for https://github.com/metanorma/metanorma-iso/issues/1151#issuecomment-2033087938 -->
	<xsl:template match="*[local-name()='table']/mn:note[@type = 'units']/mn:p/text()" priority="4">
		<xsl:choose>
			<xsl:when test="preceding-sibling::mn:br">
				<!-- remove CR or LF at start -->
				<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),'^(&#13;&#10;|&#13;|&#10;)', '')"/>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- SOURCE: ... -->
	<xsl:template match="*[local-name()='table']/mn:fmt-source" priority="2">
		<xsl:call-template name="termsource"/>
	</xsl:template>

	<xsl:template name="calculate-columns-numbers">
		<xsl:param name="table-row"/>
		<xsl:variable name="columns-count" select="count($table-row/*)"/>
		<xsl:variable name="sum-colspans" select="sum($table-row/*/@colspan)"/>
		<xsl:variable name="columns-with-colspan" select="count($table-row/*[@colspan])"/>
		<xsl:value-of select="$columns-count + $sum-colspans - $columns-with-colspan"/>
	</xsl:template>

	<xsl:template name="calculate-column-widths">
		<xsl:param name="table"/>
		<xsl:param name="cols-count"/>
		<xsl:choose>
			<xsl:when test="$isApplyAutolayoutAlgorithm = 'true'">
				<xsl:call-template name="get-calculated-column-widths-autolayout-algorithm"/>
			</xsl:when>
			<xsl:when test="$isApplyAutolayoutAlgorithm = 'skip'"/>
			<xsl:otherwise>
				<xsl:call-template name="calculate-column-widths-proportional">
					<xsl:with-param name="cols-count" select="$cols-count"/>
					<xsl:with-param name="table" select="$table"/>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- ================================================== -->
	<!-- Calculate column's width based on text string max widths -->
	<!-- ================================================== -->
	<xsl:template name="calculate-column-widths-proportional">
		<xsl:param name="table"/>
		<xsl:param name="cols-count"/>
		<xsl:param name="curr-col" select="1"/>
		<xsl:param name="width" select="0"/>

		<!-- table=<xsl:copy-of select="$table"/> -->

		<xsl:if test="$curr-col &lt;= $cols-count">
			<xsl:variable name="widths">
				<xsl:choose>
					<xsl:when test="not($table)"><!-- this branch is not using in production, for debug only -->
						<xsl:for-each select="*[local-name()='thead']//*[local-name()='tr']">
							<xsl:variable name="words">
								<xsl:call-template name="tokenize">
									<xsl:with-param name="text" select="translate(*[local-name()='th'][$curr-col],'- —:', '    ')"/>
								</xsl:call-template>
							</xsl:variable>
							<xsl:variable name="max_length">
								<xsl:call-template name="max_length">
									<xsl:with-param name="words" select="xalan:nodeset($words)"/>
								</xsl:call-template>
							</xsl:variable>
							<width>
								<xsl:value-of select="$max_length"/>
							</width>
						</xsl:for-each>
						<xsl:for-each select="*[local-name()='tbody']//*[local-name()='tr']">
							<xsl:variable name="words">
								<xsl:call-template name="tokenize">
									<xsl:with-param name="text" select="translate(*[local-name()='td'][$curr-col],'- —:', '    ')"/>
								</xsl:call-template>
							</xsl:variable>
							<xsl:variable name="max_length">
								<xsl:call-template name="max_length">
									<xsl:with-param name="words" select="xalan:nodeset($words)"/>
								</xsl:call-template>
							</xsl:variable>
							<width>
								<xsl:value-of select="$max_length"/>
							</width>

						</xsl:for-each>
					</xsl:when>
					<xsl:otherwise>
						<!-- <curr_col><xsl:value-of select="$curr-col"/></curr_col> -->

						<!-- <table><xsl:copy-of select="$table"/></table>
						 -->
						<xsl:for-each select="xalan:nodeset($table)/*/*[local-name()='tr']">
							<xsl:variable name="td_text">
								<xsl:apply-templates select="*[local-name()='td'][$curr-col]" mode="td_text"/>
							</xsl:variable>
							<!-- <td_text><xsl:value-of select="$td_text"/></td_text> -->
							<xsl:variable name="words">
								<xsl:variable name="string_with_added_zerospaces">
									<xsl:call-template name="add-zero-spaces-java">
										<xsl:with-param name="text" select="$td_text"/>
									</xsl:call-template>
								</xsl:variable>
								<!-- <xsl:message>string_with_added_zerospaces=<xsl:value-of select="$string_with_added_zerospaces"/></xsl:message> -->
								<xsl:call-template name="tokenize">
									<!-- <xsl:with-param name="text" select="translate(td[$curr-col],'- —:', '    ')"/> -->
									<!-- 2009 thinspace -->
									<!-- <xsl:with-param name="text" select="translate(normalize-space($td_text),'- —:', '    ')"/> -->
									<xsl:with-param name="text" select="normalize-space(translate($string_with_added_zerospaces, '​­', '  '))"/> <!-- replace zero-width-space and soft-hyphen to space -->
								</xsl:call-template>
							</xsl:variable>
							<!-- words=<xsl:copy-of select="$words"/> -->
							<xsl:variable name="max_length">
								<xsl:call-template name="max_length">
									<xsl:with-param name="words" select="xalan:nodeset($words)"/>
								</xsl:call-template>
							</xsl:variable>
							<!-- <xsl:message>max_length=<xsl:value-of select="$max_length"/></xsl:message> -->
							<width>
								<xsl:variable name="divider">
									<xsl:choose>
										<xsl:when test="*[local-name()='td'][$curr-col]/@divide">
											<xsl:value-of select="*[local-name()='td'][$curr-col]/@divide"/>
										</xsl:when>
										<xsl:otherwise>1</xsl:otherwise>
									</xsl:choose>
								</xsl:variable>
								<xsl:value-of select="$max_length div $divider"/>
							</width>

						</xsl:for-each>

					</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>

			<!-- widths=<xsl:copy-of select="$widths"/> -->

			<column>
				<xsl:for-each select="xalan:nodeset($widths)//width">
					<xsl:sort select="." data-type="number" order="descending"/>
					<xsl:if test="position()=1">
							<xsl:value-of select="."/>
					</xsl:if>
				</xsl:for-each>
			</column>
			<xsl:call-template name="calculate-column-widths-proportional">
				<xsl:with-param name="cols-count" select="$cols-count"/>
				<xsl:with-param name="curr-col" select="$curr-col +1"/>
				<xsl:with-param name="table" select="$table"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template> <!-- calculate-column-widths-proportional -->

	<!-- ================================= -->
	<!-- mode="td_text" -->
	<!-- ================================= -->
	<!-- replace each each char to 'X', just to process the tag 'keep-together_within-line' as whole word in longest word calculation -->
	<xsl:template match="*[@keep-together.within-line or local-name() = 'keep-together_within-line']/text()" priority="2" mode="td_text">
		<!-- <xsl:message>DEBUG t1=<xsl:value-of select="."/></xsl:message>
		<xsl:message>DEBUG t2=<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),'.','X')"/></xsl:message> -->
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),'.','X')"/>

		<!-- if all capitals english letters or digits -->
		<xsl:if test="normalize-space(translate(., concat($upper,'0123456789'), '')) = ''">
			<xsl:call-template name="repeat">
				<xsl:with-param name="char" select="'X'"/>
				<xsl:with-param name="count" select="string-length(normalize-space(.)) * 0.5"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>

	<xsl:template match="text()" mode="td_text">
		<xsl:value-of select="translate(., $zero_width_space, ' ')"/><xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="mn:fmt-termsource" mode="td_text">
		<xsl:value-of select="mn:fmt-origin/@citeas"/>
	</xsl:template>

	<xsl:template match="mn:fmt-link" mode="td_text">
		<xsl:value-of select="@target"/>
	</xsl:template>

	<xsl:template match="*[local-name()='math']" mode="td_text" name="math_length">
		<xsl:if test="$isGenerateTableIF = 'false'">
			<xsl:variable name="mathml_">
				<xsl:for-each select="*">
					<xsl:if test="local-name() != 'unit' and local-name() != 'prefix' and local-name() != 'dimension' and local-name() != 'quantity'">
						<xsl:copy-of select="."/>
					</xsl:if>
				</xsl:for-each>
			</xsl:variable>
			<xsl:variable name="mathml" select="xalan:nodeset($mathml_)"/>

			<xsl:variable name="math_text">
				<xsl:value-of select="normalize-space($mathml)"/>
				<xsl:for-each select="$mathml//@open"><xsl:value-of select="."/></xsl:for-each>
				<xsl:for-each select="$mathml//@close"><xsl:value-of select="."/></xsl:for-each>
			</xsl:variable>
			<xsl:value-of select="translate($math_text, ' ', '#')"/><!-- mathml images as one 'word' without spaces -->
		</xsl:if>
	</xsl:template>
	<!-- ================================= -->
	<!-- END mode="td_text" -->
	<!-- ================================= -->
	<!-- ================================================== -->
	<!-- END Calculate column's width based on text string max widths -->
	<!-- ================================================== -->

	<!-- ================================================== -->
	<!-- Calculate column's width based on HTML4 algorithm -->
	<!-- (https://www.w3.org/TR/REC-html40/appendix/notes.html#h-B.5.2) -->
	<!-- ================================================== -->

	<!-- INPUT: table with columns widths, generated by table_if.xsl  -->
	<xsl:template name="calculate-column-widths-autolayout-algorithm">
		<xsl:param name="parent_table_page-width"/> <!-- for nested tables, in re-calculate step -->

		<!-- via intermediate format -->

		<!-- The algorithm uses two passes through the table data and scales linearly with the size of the table -->

		<!-- In the first pass, line wrapping is disabled, and the user agent keeps track of the minimum and maximum width of each cell. -->

		<!-- Since line wrap has been disabled, paragraphs are treated as long lines unless broken by BR elements. -->

		<xsl:variable name="page_width">
			<xsl:choose>
				<xsl:when test="$parent_table_page-width != ''">
					<xsl:value-of select="$parent_table_page-width"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="@page-width"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:if test="$table_if_debug = 'true'">
			<page_width><xsl:value-of select="$page_width"/></page_width>
		</xsl:if>

		<!-- There are three cases: -->
		<xsl:choose>
			<!-- 1. The minimum table width is equal to or wider than the available space -->
			<xsl:when test="@width_min &gt;= $page_width and 1 = 2"> <!-- this condition isn't working see case 3 below -->
				<!-- call old algorithm -->
				<case1/>
				<!-- <xsl:variable name="cols-count" select="count(xalan:nodeset($table)/*/tr[1]/td)"/>
				<xsl:call-template name="calculate-column-widths-proportional">
					<xsl:with-param name="cols-count" select="$cols-count"/>
					<xsl:with-param name="table" select="$table"/>
				</xsl:call-template> -->
			</xsl:when>
			<!-- 2. The maximum table width fits within the available space. In this case, set the columns to their maximum widths. -->
			<xsl:when test="@width_max &lt;= $page_width">
				<case2/>
				<autolayout/>
				<xsl:for-each select="column/@width_max">
					<column divider="100"><xsl:value-of select="."/></column>
				</xsl:for-each>
			</xsl:when>
			<!-- 3. The maximum width of the table is greater than the available space, but the minimum table width is smaller. 
			In this case, find the difference between the available space and the minimum table width, lets call it W. 
			Lets also call D the difference between maximum and minimum width of the table. 
			For each column, let d be the difference between maximum and minimum width of that column. 
			Now set the column's width to the minimum width plus d times W over D. 
			This makes columns with large differences between minimum and maximum widths wider than columns with smaller differences. -->
			<xsl:when test="(@width_max &gt; $page_width and @width_min &lt; $page_width) or (@width_min &gt;= $page_width)">
				<!-- difference between the available space and the minimum table width -->
				<_width_min><xsl:value-of select="@width_min"/></_width_min>
				<xsl:variable name="W" select="$page_width - @width_min"/>
				<W><xsl:value-of select="$W"/></W>
				<!-- difference between maximum and minimum width of the table -->
				<xsl:variable name="D" select="@width_max - @width_min"/>
				<D><xsl:value-of select="$D"/></D>
				<case3/>
				<autolayout/>
				<xsl:if test="@width_min &gt;= $page_width">
					<split_keep-within-line>true</split_keep-within-line>
				</xsl:if>
				<xsl:for-each select="column">
					<!-- difference between maximum and minimum width of that column.  -->
					<xsl:variable name="d" select="@width_max - @width_min"/>
					<d><xsl:value-of select="$d"/></d>
					<width_min><xsl:value-of select="@width_min"/></width_min>
					<e><xsl:value-of select="$d * $W div $D"/></e>
					<!-- set the column's width to the minimum width plus d times W over D.  -->
					<xsl:variable name="column_width_" select="round(@width_min + $d * $W div $D)"/> <!--  * 10 -->
					<xsl:variable name="column_width" select="$column_width_*($column_width_ &gt;= 0) - $column_width_*($column_width_ &lt; 0)"/> <!-- absolute value -->
					<column divider="100">
						<xsl:value-of select="$column_width"/>
					</column>
				</xsl:for-each>

			</xsl:when>
			<xsl:otherwise><unknown_case/></xsl:otherwise>
		</xsl:choose>

	</xsl:template> <!-- calculate-column-widths-autolayout-algorithm -->

	<xsl:template name="get-calculated-column-widths-autolayout-algorithm">

		<!-- if nested 'dl' or 'table' -->
		<xsl:variable name="parent_table_id" select="normalize-space(ancestor::*[local-name() = 'table' or local-name() = 'dl'][1]/@id)"/>
		<parent_table_id><xsl:value-of select="$parent_table_id"/></parent_table_id>

		<parent_element><xsl:value-of select="local-name(..)"/></parent_element>

		<ancestor_tree>
			<xsl:for-each select="ancestor::*">
				<ancestor><xsl:value-of select="local-name()"/></ancestor>
			</xsl:for-each>
		</ancestor_tree>

		<xsl:variable name="parent_table_page-width_">
			<xsl:if test="$parent_table_id != ''">
				<!-- determine column number in the parent table -->
				<xsl:variable name="parent_table_column_number">
					<xsl:choose>
						<!-- <xsl:when test="parent::mn:dd">2</xsl:when> -->
						<xsl:when test="(ancestor::*[local-name() = 'dd' or local-name() = 'table' or local-name() = 'dl'])[last()][local-name() = 'dd' or local-name() = 'dl']">2</xsl:when>
						<xsl:otherwise> <!-- parent is table -->
							<xsl:value-of select="count(ancestor::*[local-name() = 'td'][1]/preceding-sibling::*[local-name() = 'td']) + 1"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<!-- find table by id in the file 'table_widths' and get all Nth `<column>...</column> -->

				<xsl:variable name="parent_table_column_" select="$table_widths_from_if_calculated//table[@id = $parent_table_id]/column[number($parent_table_column_number)]"/>
				<xsl:variable name="parent_table_column" select="xalan:nodeset($parent_table_column_)"/>
				<!-- <xsl:variable name="divider">
					<xsl:value-of select="$parent_table_column/@divider"/>
					<xsl:if test="not($parent_table_column/@divider)">1</xsl:if>
				</xsl:variable> -->
				<xsl:value-of select="$parent_table_column/text()"/> <!--  * 10 -->
			</xsl:if>
		</xsl:variable>
		<xsl:variable name="parent_table_page-width" select="normalize-space($parent_table_page-width_)"/>

		<parent_table_page-width><xsl:value-of select="$parent_table_page-width"/></parent_table_page-width>

		<!-- get current table id -->
		<xsl:variable name="table_id" select="@id"/>

		<xsl:choose>
			<xsl:when test="$parent_table_id = '' or $parent_table_page-width = ''">
				<!-- find table by id in the file 'table_widths' and get all `<column>...</column> -->
				<xsl:copy-of select="$table_widths_from_if_calculated//table[@id = $table_id]/node()"/>
			</xsl:when>
			<xsl:otherwise>
				<!-- recalculate columns width based on parent table width -->
				<xsl:for-each select="$table_widths_from_if//table[@id = $table_id]">
					<xsl:call-template name="calculate-column-widths-autolayout-algorithm">
						<xsl:with-param name="parent_table_page-width" select="$parent_table_page-width"/> <!-- padding-left = 2mm  = 50000-->
					</xsl:call-template>
				</xsl:for-each>
			</xsl:otherwise>
		</xsl:choose>

	</xsl:template> <!-- get-calculated-column-widths-autolayout-algorithm -->

	<!-- ================================================== -->
	<!-- END: Calculate column's width based on HTML4 algorithm -->
	<!-- ================================================== -->

	<xsl:template match="mn:thead">
		<xsl:param name="cols-count"/>
		<fo:table-header>
			<xsl:apply-templates/>
		</fo:table-header>
	</xsl:template> <!-- thead -->

	<!-- template is using for iec, iso, jcgm, bsi only -->
	<xsl:template name="table-header-title">
		<xsl:param name="cols-count"/>
		<!-- row for title -->
		<fo:table-row role="SKIP">
			<fo:table-cell number-columns-spanned="{$cols-count}" border-left="1.5pt solid white" border-right="1.5pt solid white" border-top="1.5pt solid white" border-bottom="1.5pt solid black" role="SKIP">

				<xsl:call-template name="refine_table-header-title-style"/>

				<xsl:apply-templates select="ancestor::mn:table/mn:fmt-name">
					<xsl:with-param name="continued">true</xsl:with-param>
					<xsl:with-param name="cols-count" select="$cols-count"/>
				</xsl:apply-templates>

				<xsl:if test="not(ancestor::mn:table/mn:fmt-name)"> <!-- to prevent empty fo:table-cell in case of missing table's name -->
					<fo:block role="SKIP"/>
				</xsl:if>

			</fo:table-cell>
		</fo:table-row>
	</xsl:template> <!-- table-header-title -->

	<xsl:template name="refine_table-header-title-style">
	</xsl:template> <!-- refine_table-header-title-style -->

	<xsl:template match="*[local-name()='thead']" mode="process_tbody">
		<fo:table-body>
			<xsl:apply-templates/>
		</fo:table-body>
	</xsl:template>

	<xsl:template match="mn:tfoot">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template name="insertTableFooter">
		<xsl:param name="cols-count"/>
		<xsl:if test="../mn:tfoot">
			<fo:table-footer>
				<xsl:apply-templates select="../mn:tfoot"/>
			</fo:table-footer>
		</xsl:if>
	</xsl:template>

	<xsl:template name="insertTableFooterInSeparateTable">
		<xsl:param name="table_attributes"/>
		<xsl:param name="colwidths"/>
		<xsl:param name="colgroup"/>

		<xsl:variable name="isNoteOrFnExist" select="../mn:note[not(@type = 'units')] or       ../mn:example or       ../mn:dl or       ../mn:key or       (..//mn:fn[not(parent::mn:fmt-name)] and not(ancestor::mn:table[1]//mn:tfoot//mn:fmt-footnote-container)) or       ../mn:fmt-source or ../mn:p"/>
		<!-- in JIS fmt-footnote-container renders in tfoot, so no need render fn in the separate table -->

		<xsl:variable name="isNoteOrFnExistShowAfterTable_">
		</xsl:variable>
		<xsl:variable name="isNoteOrFnExistShowAfterTable" select="normalize-space($isNoteOrFnExistShowAfterTable_)"/>

		<xsl:if test="$isNoteOrFnExist = 'true' or $isNoteOrFnExistShowAfterTable = 'true'">

			<xsl:variable name="cols-count">
				<xsl:choose>
					<xsl:when test="xalan:nodeset($colgroup)//mn:col">
						<xsl:value-of select="count(xalan:nodeset($colgroup)//mn:col)"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:value-of select="count(xalan:nodeset($colwidths)//column)"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>

			<xsl:variable name="table_fn_block">
				<xsl:call-template name="table_fn_display"/>
			</xsl:variable>

			<xsl:variable name="tableWithNotesAndFootnotes">

				<fo:table keep-with-previous="always" role="TFoot">
					<xsl:for-each select="xalan:nodeset($table_attributes)/table_attributes/@*">
						<xsl:variable name="name" select="local-name()"/>
						<xsl:choose>
							<xsl:when test="$name = 'border-top'">
								<xsl:attribute name="{$name}">0pt solid black</xsl:attribute>
							</xsl:when>
							<xsl:when test="$name = 'border'">
								<xsl:attribute name="{$name}"><xsl:value-of select="."/></xsl:attribute>
								<xsl:attribute name="border-top">0pt solid black</xsl:attribute>
							</xsl:when>
							<xsl:otherwise>
								<xsl:attribute name="{$name}"><xsl:value-of select="."/></xsl:attribute>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>

					<xsl:for-each select="ancestor::mn:table[1]">
						<xsl:call-template name="setTableStyles">
							<xsl:with-param name="scope">table</xsl:with-param>
						</xsl:call-template>
					</xsl:for-each>

					<xsl:choose>
						<xsl:when test="xalan:nodeset($colgroup)//mn:col">
							<xsl:for-each select="xalan:nodeset($colgroup)//mn:col">
								<fo:table-column column-width="{@width}"/>
							</xsl:for-each>
						</xsl:when>
						<xsl:otherwise>
							<!-- $colwidths=<xsl:copy-of select="$colwidths"/> -->
							<xsl:call-template name="insertTableColumnWidth">
								<xsl:with-param name="colwidths" select="$colwidths"/>
							</xsl:call-template>
						</xsl:otherwise>
					</xsl:choose>

					<fo:table-body role="SKIP">
						<fo:table-row>
							<xsl:for-each select="ancestor::mn:table[1]">
								<xsl:call-template name="setTableStyles">
									<xsl:with-param name="scope">ancestor_table</xsl:with-param>
								</xsl:call-template>
							</xsl:for-each>

							<fo:table-cell xsl:use-attribute-sets="table-footer-cell-style" number-columns-spanned="{$cols-count}">

								<xsl:call-template name="refine_table-footer-cell-style"/>

								<xsl:for-each select="ancestor::mn:table[1]">
									<xsl:call-template name="setTableStyles">
										<xsl:with-param name="scope">ancestor_table_borders_only</xsl:with-param>
									</xsl:call-template>
								</xsl:for-each>

								<xsl:call-template name="setBordersTableArray"/>

								<!-- fn will be processed inside 'note' processing -->
								<xsl:apply-templates select="../mn:p"/>
								<xsl:apply-templates select="../mn:dl | ../mn:key"/>
								<xsl:apply-templates select="../mn:note[not(@type = 'units')]"/>
								<xsl:apply-templates select="../mn:example"/>
								<xsl:apply-templates select="../mn:fmt-source"/>

								<xsl:variable name="isDisplayRowSeparator">
								</xsl:variable>

								<!-- horizontal row separator -->
								<xsl:if test="normalize-space($isDisplayRowSeparator) = 'true'">
									<xsl:if test="(../mn:note[not(@type = 'units')] or ../mn:example) and normalize-space($table_fn_block) != ''">
										<fo:block-container border-top="0.5pt solid black" padding-left="1mm" padding-right="1mm">
											<xsl:call-template name="setBordersTableArray"/>
											<fo:block font-size="1pt"> </fo:block>
										</fo:block-container>
									</xsl:if>
								</xsl:if>

								<!-- fn processing -->
								<!-- <xsl:call-template name="table_fn_display" /> -->
								<xsl:copy-of select="$table_fn_block"/>

							</fo:table-cell>
						</fo:table-row>
					</fo:table-body>

				</fo:table>
			</xsl:variable>

			<xsl:if test="normalize-space($tableWithNotesAndFootnotes) != ''">
				<xsl:copy-of select="$tableWithNotesAndFootnotes"/>
			</xsl:if>

		</xsl:if>
	</xsl:template> <!-- insertTableFooterInSeparateTable -->

	<xsl:template match="mn:tbody">

		<xsl:variable name="cols-count">
			<xsl:choose>
				<xsl:when test="../mn:thead">
					<xsl:call-template name="calculate-columns-numbers">
						<xsl:with-param name="table-row" select="../mn:thead/mn:tr[1]"/>
					</xsl:call-template>
				</xsl:when>
				<xsl:otherwise>
					<xsl:call-template name="calculate-columns-numbers">
						<xsl:with-param name="table-row" select="./mn:tr[1]"/>
					</xsl:call-template>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:apply-templates select="../mn:thead">
			<xsl:with-param name="cols-count" select="$cols-count"/>
		</xsl:apply-templates>

		<xsl:call-template name="insertTableFooter">
			<xsl:with-param name="cols-count" select="$cols-count"/>
		</xsl:call-template>

		<fo:table-body>

			<xsl:apply-templates/>

		</fo:table-body>

	</xsl:template> <!-- tbody -->

	<!-- ======================================== -->
	<!-- mode="process_table-if"                  -->
	<!-- ======================================== -->
	<xsl:template match="/" mode="process_table-if">
		<xsl:param name="table_or_dl">table</xsl:param>
		<xsl:apply-templates mode="process_table-if">
			<xsl:with-param name="table_or_dl" select="$table_or_dl"/>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template match="*[local-name()='tbody']" mode="process_table-if">
		<xsl:param name="table_or_dl">table</xsl:param>

		<fo:table-body>
			<xsl:for-each select="*[local-name() = 'tr']">
				<xsl:variable name="col_count" select="count(*)"/>

				<!-- iteration for each tr/td -->

				<xsl:choose>
					<xsl:when test="$table_or_dl = 'table'">
						<xsl:for-each select="*[local-name() = 'td' or local-name() = 'th']/*">
							<fo:table-row number-columns-spanned="{$col_count}">
								<xsl:copy-of select="../@font-weight"/>
								<!-- <test_table><xsl:copy-of select="."/></test_table> -->
								<xsl:call-template name="td"/>
							</fo:table-row>
						</xsl:for-each>
					</xsl:when>
					<xsl:otherwise> <!-- $table_or_dl = 'dl' -->
						<xsl:for-each select="*[local-name() = 'td' or local-name() = 'th']">
							<xsl:variable name="is_dt" select="position() = 1"/>

							<xsl:for-each select="*">
								<!-- <test><xsl:copy-of select="."/></test> -->
								<fo:table-row number-columns-spanned="{$col_count}">
									<xsl:choose>
										<xsl:when test="$is_dt">
											<xsl:call-template name="insert_dt_cell"/>
										</xsl:when>
										<xsl:otherwise>
											<xsl:call-template name="insert_dd_cell"/>
										</xsl:otherwise>
									</xsl:choose>
								</fo:table-row>
							</xsl:for-each>
						</xsl:for-each>
					</xsl:otherwise>
				</xsl:choose>

			</xsl:for-each>
		</fo:table-body>
	</xsl:template> <!-- process_table-if -->
	<!-- ======================================== -->
	<!-- END: mode="process_table-if"             -->
	<!-- ======================================== -->

	<!-- ===================== -->
	<!-- Table's row processing -->
	<!-- ===================== -->
	<!-- row in table header (thead) thead/tr -->
	<xsl:template match="mn:thead/mn:tr" priority="2">
		<fo:table-row xsl:use-attribute-sets="table-header-row-style">

			<xsl:call-template name="refine_table-header-row-style"/>

			<xsl:call-template name="setTableRowAttributes"/>

			<xsl:apply-templates/>
		</fo:table-row>
	</xsl:template>

	<xsl:template name="setBorderUnderRow">
		<xsl:variable name="border_under_row_" select="normalize-space(ancestor::mn:table[1]/@border-under-row)"/>
		<xsl:choose>
			<xsl:when test="$border_under_row_ != ''">
				<xsl:variable name="table_id" select="ancestor::mn:table[1]/@id"/>
				<xsl:variable name="row_num_"><xsl:number level="any" count="mn:table[@id = $table_id]//mn:tr"/></xsl:variable>
				<xsl:variable name="row_num" select="number($row_num_) - 1"/> <!-- because values in border-under-row start with 0 -->
				<xsl:variable name="border_under_row">
					<xsl:call-template name="split">
						<xsl:with-param name="pText" select="$border_under_row_"/>
					</xsl:call-template>
				</xsl:variable>
				<xsl:if test="xalan:nodeset($border_under_row)/mnx:item[. = normalize-space($row_num)]">
					<xsl:attribute name="border-bottom"><xsl:value-of select="$table-border"/></xsl:attribute>
				</xsl:if>
			</xsl:when>
			<xsl:otherwise>
				<xsl:attribute name="border-bottom"><xsl:value-of select="$table-border"/></xsl:attribute>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- row in table footer (tfoot), tfoot/tr -->
	<xsl:template match="mn:tfoot/mn:tr" priority="2">
		<fo:table-row xsl:use-attribute-sets="table-footer-row-style">

			<xsl:call-template name="refine_table-footer-row-style"/>

			<xsl:call-template name="setTableRowAttributes"/>
			<xsl:apply-templates/>
		</fo:table-row>
	</xsl:template>

	<!-- row in table's body (tbody) -->
	<xsl:template match="*[local-name()='tr']">
		<fo:table-row xsl:use-attribute-sets="table-body-row-style">

			<xsl:if test="count(*) = count(*[local-name() = 'th'])"> <!-- row contains 'th' only -->
				<xsl:attribute name="keep-with-next">always</xsl:attribute>
			</xsl:if>

			<xsl:call-template name="refine_table-body-row-style"/>

			<xsl:call-template name="setTableRowAttributes"/>

			<xsl:apply-templates/>
		</fo:table-row>
	</xsl:template>

	<xsl:template name="setTableRowAttributes">

		<xsl:for-each select="ancestor::mn:table[1]">
			<xsl:call-template name="setTableStyles">
				<xsl:with-param name="scope">ancestor_table</xsl:with-param>
			</xsl:call-template>
		</xsl:for-each>
		<xsl:call-template name="setTableStyles"/>

	</xsl:template> <!-- setTableRowAttributes -->
	<!-- ===================== -->
	<!-- END Table's row processing -->
	<!-- ===================== -->

	<!-- cell in table header row -->
	<xsl:template match="*[local-name()='th']">
		<fo:table-cell xsl:use-attribute-sets="table-header-cell-style"> <!-- text-align="{@align}" -->
			<xsl:call-template name="setTextAlignment">
				<xsl:with-param name="default">center</xsl:with-param>
			</xsl:call-template>

			<xsl:copy-of select="@keep-together.within-line"/>

			<xsl:call-template name="refine_table-header-cell-style"/>

			<!-- experimental feature, see https://github.com/metanorma/metanorma-plateau/issues/30#issuecomment-2145461828 -->
			<!-- <xsl:choose>
				<xsl:when test="count(node()) = 1 and mn:span[contains(@style, 'text-orientation')]">
					<fo:block-container reference-orientation="270">
						<fo:block role="SKIP" text-align="start">
							<xsl:apply-templates />
						</fo:block>
					</fo:block-container>
				</xsl:when>
				<xsl:otherwise>
					<fo:block role="SKIP">
						<xsl:apply-templates />
					</fo:block>
				</xsl:otherwise>
			</xsl:choose> -->

			<fo:block role="SKIP">
				<xsl:apply-templates/>
				<xsl:if test="$isGenerateTableIF = 'false' and count(node()) = 0"> </xsl:if>
			</fo:block>
		</fo:table-cell>
	</xsl:template> <!-- cell in table header row - 'th' -->

	<xsl:template name="setTableCellAttributes">
		<xsl:if test="@colspan">
			<xsl:attribute name="number-columns-spanned">
				<xsl:value-of select="@colspan"/>
			</xsl:attribute>
		</xsl:if>
		<xsl:if test="@rowspan">
			<xsl:attribute name="number-rows-spanned">
				<xsl:value-of select="@rowspan"/>
			</xsl:attribute>
		</xsl:if>
		<xsl:call-template name="display-align"/>

		<xsl:for-each select="ancestor::mn:table[1]">
			<xsl:call-template name="setTableStyles">
				<xsl:with-param name="scope">ancestor_table_borders_only</xsl:with-param>
			</xsl:call-template>
		</xsl:for-each>
		<xsl:call-template name="setTableStyles"/>
	</xsl:template>

	<xsl:template name="display-align">
		<xsl:if test="@valign">
			<xsl:attribute name="display-align">
				<xsl:choose>
					<xsl:when test="@valign = 'top'">before</xsl:when>
					<xsl:when test="@valign = 'middle'">center</xsl:when>
					<xsl:when test="@valign = 'bottom'">after</xsl:when>
					<xsl:otherwise>before</xsl:otherwise>
				</xsl:choose>
			</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setTableStyles">
		<xsl:param name="scope">cell</xsl:param>
		<xsl:variable name="styles__">
			<xsl:call-template name="split">
				<xsl:with-param name="pText" select="concat(@style,';')"/>
				<xsl:with-param name="sep" select="';'"/>
			</xsl:call-template>
		</xsl:variable>
		<xsl:variable name="quot">"</xsl:variable>
		<xsl:variable name="styles_">
			<!-- PDF: Borderless tables https://github.com/metanorma/metanorma-jis/issues/344 -->
			<xsl:if test="@plain = 'true' or ancestor::mn:table/@plain = 'true'">
				<style name="border-top">none</style>
				<style name="border-right">none</style>
				<style name="border-left">none</style>
				<style name="border-bottom">none</style>
				<style name="color">inherit</style>
				<style name="background-color">transparent</style>
			</xsl:if>

			<xsl:for-each select="xalan:nodeset($styles__)/mnx:item">
				<xsl:variable name="key" select="normalize-space(substring-before(., ':'))"/>
				<xsl:variable name="value" select="normalize-space(substring-after(translate(.,$quot,''), ':'))"/>
				<xsl:if test="($key = 'color' and ($scope = 'cell' or $scope = 'table')) or       ($key = 'background-color' and ($scope = 'cell' or $scope = 'ancestor_table')) or      $key = 'border' or      $key = 'border-top' or      $key = 'border-right' or      $key = 'border-left' or      $key = 'border-bottom' or      $key = 'border-style' or      $key = 'border-width' or      $key = 'border-color' or      $key = 'border-top-style' or      $key = 'border-top-width' or      $key = 'border-top-color' or      $key = 'border-right-style' or      $key = 'border-right-width' or      $key = 'border-right-color' or      $key = 'border-left-style' or      $key = 'border-left-width' or      $key = 'border-left-color' or      $key = 'border-bottom-style' or      $key = 'border-bottom-width' or      $key = 'border-bottom-color'">
					<style name="{$key}"><xsl:value-of select="java:replaceAll(java:java.lang.String.new($value), 'currentColor', 'inherit')"/></style>
				</xsl:if>
				<xsl:if test="$key = 'border' and ($scope = 'table' or $scope = 'ancestor_table' or $scope = 'ancestor_table_borders_only')">
					<style name="{$key}-top"><xsl:value-of select="$value"/></style>
					<style name="{$key}-right"><xsl:value-of select="$value"/></style>
					<style name="{$key}-left"><xsl:value-of select="$value"/></style>
					<style name="{$key}-bottom"><xsl:value-of select="$value"/></style>
				</xsl:if>
				<xsl:if test="$key = 'page-break-inside' and $value = 'avoid'">
					<style name="keep-together.within-page">always</style>
				</xsl:if>
				<xsl:if test="$key = 'page-break-after' and $value = 'always'">
					<style name="break-after">page</style>
				</xsl:if>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="styles" select="xalan:nodeset($styles_)"/>
		<xsl:for-each select="$styles/style">
			<xsl:attribute name="{@name}"><xsl:value-of select="."/></xsl:attribute>
		</xsl:for-each>
	</xsl:template> <!-- setTableStyles -->

	<!-- cell in table body, footer -->
	<xsl:template match="*[local-name()='td']" name="td">
		<fo:table-cell xsl:use-attribute-sets="table-cell-style"> <!-- text-align="{@align}" -->
			<xsl:call-template name="setTextAlignment">
				<xsl:with-param name="default">left</xsl:with-param>
			</xsl:call-template>

			<xsl:copy-of select="@keep-together.within-line"/>

			<xsl:call-template name="refine_table-cell-style"/>

			<xsl:call-template name="setTableCellAttributes"/>

			<xsl:if test=".//mn:table"> <!-- if there is nested table -->
				<xsl:attribute name="padding-right">1mm</xsl:attribute>
			</xsl:if>

			<xsl:if test="$isGenerateTableIF = 'true'">
				<xsl:attribute name="border">1pt solid black</xsl:attribute> <!-- border is mandatory, to determine page width -->
				<xsl:attribute name="text-align">left</xsl:attribute>
			</xsl:if>

			<xsl:if test="$isGenerateTableIF = 'false'">
				<xsl:if test="@colspan and mn:note[@type = 'units']">
					<xsl:attribute name="text-align">right</xsl:attribute>
					<xsl:attribute name="border">none</xsl:attribute>
					<xsl:attribute name="border-bottom"><xsl:value-of select="$table-border"/></xsl:attribute>
					<xsl:attribute name="border-top">1pt solid white</xsl:attribute>
					<xsl:attribute name="border-left">1pt solid white</xsl:attribute>
					<xsl:attribute name="border-right">1pt solid white</xsl:attribute>
				</xsl:if>
			</xsl:if>

			<fo:block role="SKIP">

				<xsl:variable name="styles">
					<styles><xsl:call-template name="setTableStyles"/></styles>
				</xsl:variable>
				<xsl:copy-of select="xalan:nodeset($styles)/styles/@break-after"/>

				<xsl:if test="$isGenerateTableIF = 'true'">
					<xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute>
				</xsl:if>

				<xsl:apply-templates/>

				<xsl:if test="$isGenerateTableIF = 'true'"> <fo:inline id="{@id}_end">end</fo:inline></xsl:if> <!-- to determine width of text --> <!-- <xsl:value-of select="$hair_space"/> -->

				<xsl:if test="$isGenerateTableIF = 'false' and count(node()) = 0"> </xsl:if>

			</fo:block>
		</fo:table-cell>
	</xsl:template> <!-- td -->

	<!-- table/note, table/example, table/tfoot//note, table/tfoot//example -->
	<xsl:template match="mn:table/*[self::mn:note or self::mn:example] |       mn:table/mn:tfoot//*[self::mn:note or self::mn:example]" priority="2">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block xsl:use-attribute-sets="table-note-style">
			<xsl:copy-of select="@id"/>

			<xsl:call-template name="refine_table-note-style"/>

			<!-- Table's note/example name (NOTE, for example) -->
			<fo:inline xsl:use-attribute-sets="table-note-name-style">

				<xsl:call-template name="refine_table-note-name-style"/>

				<xsl:apply-templates select="mn:fmt-name"/>

			</fo:inline>

			<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
		</fo:block>
	</xsl:template> <!-- table/note -->

	<xsl:template match="mn:table/*[self::mn:note or self::mn:example]/mn:p |  mn:table/mn:tfoot//*[self::mn:note or self::mn:example][not(ancestor::mn:fn)]/mn:p" priority="2">
		<xsl:param name="fo_element">inline</xsl:param>
		<xsl:choose>
			<xsl:when test="contains($fo_element, 'block')">
				<fo:block role="P"><xsl:apply-templates/></fo:block>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline role="P"><xsl:apply-templates/></fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- ============================ -->
	<!-- table's footnotes rendering -->
	<!-- ============================ -->

	<!-- table/fmt-footnote-container -->
	<xsl:template match="mn:table/mn:fmt-footnote-container"/>

	<xsl:template match="mn:table/mn:tfoot//mn:fmt-footnote-container">
		<xsl:for-each select=".">
			<xsl:call-template name="table_fn_display"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="table_fn_display">
		<!-- <xsl:variable name="references">
			<xsl:if test="$namespace = 'bsi'">
				<xsl:for-each select="..//mn:fn[local-name(..) = 'name']">
					<xsl:call-template name="create_fn" />
				</xsl:for-each>
			</xsl:if>
			<xsl:for-each select="..//mn:fn[local-name(..) != 'name']">
				<xsl:call-template name="create_fn" />
			</xsl:for-each>
		</xsl:variable> -->
		<!-- <xsl:for-each select="xalan:nodeset($references)//fn">
			<xsl:variable name="reference" select="@reference"/>
			<xsl:if test="not(preceding-sibling::*[@reference = $reference])">  --> <!-- only unique reference puts in note-->
		<xsl:for-each select="..//mn:fmt-footnote-container/mn:fmt-fn-body">
				<fo:block xsl:use-attribute-sets="table-fn-style">
					<xsl:copy-of select="@id"/>
					<xsl:call-template name="refine_table-fn-style"/>

					<xsl:apply-templates select=".//mn:fmt-fn-label">
						<xsl:with-param name="process">true</xsl:with-param>
					</xsl:apply-templates>

					<!-- 1st element in fn ('p' usually) -->
					<fo:inline xsl:use-attribute-sets="table-fn-body-style">
						<xsl:call-template name="refine_table-fn-body-style"/>
						<!-- <xsl:copy-of select="./node()"/> -->
						<xsl:apply-templates select="node()[normalize-space() != '' or self::*][1]"/>
					</fo:inline>
					<!-- 2th, 3rd ... -->
					<xsl:if test="node()[position() &gt; 1][normalize-space() != '' or self::*]">
						<fo:block xsl:use-attribute-sets="table-fn-body-style">
							<xsl:call-template name="refine_table-fn-body-style"/>
							<xsl:apply-templates select="node()[position() &gt; 1]"/>
						</fo:block>
					</xsl:if>

				</fo:block>

			<!-- </xsl:if> -->
		</xsl:for-each>
	</xsl:template> <!-- table_fn_display -->

	<!-- fmt-fn-body/fmt-fn-label in text -->
	<xsl:template match="mn:fmt-fn-body//mn:fmt-fn-label"/>

	<!-- table//fmt-fn-body//fmt-fn-label -->
	<xsl:template match="mn:table//mn:fmt-fn-body//mn:fmt-fn-label"> <!-- mn:fmt-footnote-container/ -->
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<fo:inline xsl:use-attribute-sets="table-fn-number-style" role="SKIP">
				<xsl:call-template name="refine_table-fn-number-style"/>

				<!-- tab is padding-right -->
				<xsl:apply-templates select=".//mn:tab">
					<xsl:with-param name="process">true</xsl:with-param>
				</xsl:apply-templates>

				<!-- <xsl:if test="$namespace = 'bipm'">
					<fo:inline font-style="normal">(</fo:inline>
				</xsl:if> -->

				<!-- <xsl:if test="$namespace = 'plateau'">
					<xsl:text>※</xsl:text>
				</xsl:if> -->

				<!-- <xsl:value-of select="@reference"/> -->
				<!-- <xsl:value-of select="normalize-space()"/> -->
				<xsl:apply-templates/>

				<!-- <xsl:if test="$namespace = 'bipm'">
					<fo:inline font-style="normal">)</fo:inline>
				</xsl:if> -->

				<!-- commented https://github.com/metanorma/isodoc/issues/614 -->
				<!-- <xsl:if test="$namespace = 'itu'">
					<xsl:text>)</xsl:text>
				</xsl:if> -->

				<!-- <xsl:if test="$namespace = 'plateau'">
					<xsl:text>：</xsl:text>
				</xsl:if> -->

			</fo:inline>
		</xsl:if>
	</xsl:template> <!--  fmt-fn-body//fmt-fn-label -->

	<xsl:template match="mn:table//mn:fmt-fn-body//mn:fmt-fn-label//mn:tab" priority="5">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<xsl:attribute name="padding-right">5mm</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:table//mn:fmt-fn-body//mn:fmt-fn-label//mn:sup" priority="5">
		<fo:inline xsl:use-attribute-sets="table-fmt-fn-label-style" role="SKIP">
			<xsl:call-template name="refine_table-fmt-fn-label-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<!-- <xsl:template match="mn:fmt-footnote-container/mn:fmt-fn-body//mn:fmt-fn-label//mn:tab"/> -->
	<!-- 
	<xsl:template name="create_fn">
		<fn reference="{@reference}" id="{@reference}_{ancestor::*[@id][1]/@id}">
			<xsl:if test="ancestor::*[local-name()='table'][1]/@id">  - for footnotes in tables -
				<xsl:attribute name="id">
					<xsl:value-of select="concat(@reference, '_', ancestor::*[local-name()='table'][1]/@id)"/>
				</xsl:attribute>
			</xsl:if>
			<xsl:if test="$namespace = 'itu'">
				<xsl:if test="ancestor::mn:preface">
					<xsl:attribute name="preface">true</xsl:attribute>
				</xsl:if>
			</xsl:if>
			<xsl:if test="$namespace = 'ogc' or $namespace = 'ogc-white-paper'">
				<xsl:attribute name="id">
					<xsl:value-of select="@reference"/>
					<xsl:text>_</xsl:text>
					<xsl:value-of select="ancestor::*[local-name()='table'][1]/@id"/>
				</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates />
		</fn>
	</xsl:template> -->

	<!-- footnotes for table's name rendering -->
	<xsl:template name="table_name_fn_display">
		<xsl:for-each select="mn:fmt-name//mn:fn">
			<xsl:variable name="reference" select="@reference"/>
			<fo:block id="{@reference}_{ancestor::*[@id][1]/@id}"><xsl:value-of select="@reference"/></fo:block>
			<fo:block margin-bottom="12pt">
				<xsl:apply-templates/>
			</fo:block>
		</xsl:for-each>
	</xsl:template>
	<!-- ============================ -->
	<!-- EMD table's footnotes rendering -->
	<!-- ============================ -->

	<!-- fn reference in the table rendering (for instance, 'some text 1) some text' ) -->
	<!-- fn --> <!-- in table --> <!-- for figure see <xsl:template match="mn:figure/mn:fn" priority="2"/> -->
	<xsl:template match="mn:fn">
		<xsl:variable name="target" select="@target"/>
		<xsl:choose>
			<!-- case for footnotes in Requirement tables (https://github.com/metanorma/metanorma-ogc/issues/791) -->
			<xsl:when test="not(ancestor::mn:table[1]//mn:fmt-footnote-container/mn:fmt-fn-body[@id = $target]) and        $footnotes/mn:fmt-fn-body[@id = $target]">
				<xsl:call-template name="fn">
					<xsl:with-param name="footnote_body_from_table">true</xsl:with-param>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise>

				<fo:inline xsl:use-attribute-sets="fn-reference-style">

					<xsl:call-template name="refine_fn-reference-style"/>

					<!-- <fo:basic-link internal-destination="{@reference}_{ancestor::*[@id][1]/@id}" fox:alt-text="footnote {@reference}"> --> <!-- @reference   | ancestor::mn:clause[1]/@id-->
					<fo:basic-link internal-destination="{@target}" fox:alt-text="footnote {@reference}">
						<!-- <xsl:if test="ancestor::*[local-name()='table'][1]/@id"> --> <!-- for footnotes in tables -->
						<!-- 	<xsl:attribute name="internal-destination">
								<xsl:value-of select="concat(@reference, '_', ancestor::*[local-name()='table'][1]/@id)"/>
							</xsl:attribute>
						</xsl:if>
						<xsl:if test="$namespace = 'ogc' or $namespace = 'ogc-white-paper'">
							<xsl:attribute name="internal-destination">
								<xsl:value-of select="@reference"/><xsl:text>_</xsl:text>
								<xsl:value-of select="ancestor::*[local-name()='table'][1]/@id"/>
							</xsl:attribute>
						</xsl:if> -->
						<!-- <xsl:if test="$namespace = 'plateau'">
							<xsl:text>※</xsl:text>
						</xsl:if> -->
						<!-- <xsl:value-of select="@reference"/> -->
						<xsl:value-of select="normalize-space(mn:fmt-fn-label)"/>

						<!-- <xsl:if test="$namespace = 'bsi'">
							<xsl:text>)</xsl:text>
						</xsl:if> -->
						<!-- commented, https://github.com/metanorma/isodoc/issues/614 -->
						<!-- <xsl:if test="$namespace = 'jis'">
							<fo:inline font-weight="normal">)</fo:inline>
						</xsl:if> -->
					</fo:basic-link>
				</fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- fn -->

	<xsl:template match="mn:table//mn:fn//mn:p | mn:table//mn:fmt-fn-body//mn:p" priority="4">
		<xsl:choose>
			<xsl:when test="preceding-sibling::*">
				<fo:block xsl:use-attribute-sets="table-fn-p-style">
					<xsl:call-template name="refine_table-fn-p-style"/>
					<xsl:apply-templates/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline xsl:use-attribute-sets="table-fn-p-style">
					<xsl:call-template name="refine_table-fn-p-style"/>
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- split string 'text' by 'separator' -->
	<xsl:template name="tokenize">
		<xsl:param name="text"/>
		<xsl:param name="separator" select="' '"/>
		<xsl:choose>

			<xsl:when test="$isGenerateTableIF = 'true' and not(contains($text, $separator))">
				<word><xsl:value-of select="normalize-space($text)"/></word>
			</xsl:when>
			<xsl:when test="not(contains($text, $separator))">
				<word>
					<xsl:variable name="len_str_tmp" select="string-length(normalize-space($text))"/>
					<xsl:choose>
						<xsl:when test="normalize-space(translate($text, 'X', '')) = ''"> <!-- special case for keep-together.within-line -->
							<xsl:value-of select="$len_str_tmp"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:variable name="str_no_en_chars" select="normalize-space(translate($text, $en_chars, ''))"/>
							<xsl:variable name="len_str_no_en_chars" select="string-length($str_no_en_chars)"/>
							<xsl:variable name="len_str">
								<xsl:choose>
									<xsl:when test="normalize-space(translate($text, $upper, '')) = ''"> <!-- english word in CAPITAL letters -->
										<xsl:value-of select="$len_str_tmp * 1.5"/>
									</xsl:when>
									<xsl:otherwise>
										<xsl:value-of select="$len_str_tmp"/>
									</xsl:otherwise>
								</xsl:choose>
							</xsl:variable>

							<!-- <xsl:if test="$len_str_no_en_chars div $len_str &gt; 0.8">
								<xsl:message>
									div=<xsl:value-of select="$len_str_no_en_chars div $len_str"/>
									len_str=<xsl:value-of select="$len_str"/>
									len_str_no_en_chars=<xsl:value-of select="$len_str_no_en_chars"/>
								</xsl:message>
							</xsl:if> -->
							<!-- <len_str_no_en_chars><xsl:value-of select="$len_str_no_en_chars"/></len_str_no_en_chars>
							<len_str><xsl:value-of select="$len_str"/></len_str> -->
							<xsl:choose>
								<xsl:when test="$len_str_no_en_chars div $len_str &gt; 0.8"> <!-- means non-english string -->
									<xsl:value-of select="$len_str - $len_str_no_en_chars"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="$len_str"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:otherwise>
					</xsl:choose>
				</word>
			</xsl:when>
			<xsl:otherwise>
				<word>
					<xsl:variable name="word" select="normalize-space(substring-before($text, $separator))"/>
					<xsl:choose>
						<xsl:when test="$isGenerateTableIF = 'true'">
							<xsl:value-of select="$word"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:value-of select="string-length($word)"/>
						</xsl:otherwise>
					</xsl:choose>
				</word>
				<xsl:call-template name="tokenize">
					<xsl:with-param name="text" select="substring-after($text, $separator)"/>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- split string 'text' by 'separator', enclosing in formatting tags -->
	<xsl:template name="tokenize_with_tags">
		<xsl:param name="tags"/>
		<xsl:param name="text"/>
		<xsl:param name="separator" select="' '"/>
		<xsl:choose>

			<xsl:when test="not(contains($text, $separator))">
				<word>
					<xsl:if test="ancestor::mn:p[@from_dl = 'true']">
						<xsl:text>
 </xsl:text> <!-- to add distance between dt and dd -->
					</xsl:if>
					<xsl:call-template name="enclose_text_in_tags">
						<xsl:with-param name="text" select="normalize-space($text)"/>
						<xsl:with-param name="tags" select="$tags"/>
					</xsl:call-template>
				</word>
			</xsl:when>
			<xsl:otherwise>
				<word>
					<xsl:if test="ancestor::mn:p[@from_dl = 'true']">
						<xsl:text>
 </xsl:text> <!-- to add distance between dt and dd -->
					</xsl:if>
					<xsl:call-template name="enclose_text_in_tags">
						<xsl:with-param name="text" select="normalize-space(substring-before($text, $separator))"/>
						<xsl:with-param name="tags" select="$tags"/>
					</xsl:call-template>
				</word>
				<xsl:call-template name="tokenize_with_tags">
					<xsl:with-param name="text" select="substring-after($text, $separator)"/>
					<xsl:with-param name="tags" select="$tags"/>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="enclose_text_in_tags">
		<xsl:param name="text"/>
		<xsl:param name="tags"/>
		<xsl:param name="num">1</xsl:param> <!-- default (start) value -->

		<xsl:variable name="tag_name" select="normalize-space(xalan:nodeset($tags)//tag[$num])"/>

		<xsl:choose>
			<xsl:when test="$tag_name = ''"><xsl:value-of select="$text"/></xsl:when>
			<xsl:otherwise>
				<xsl:element name="{$tag_name}" namespace="{$namespace_full}">
					<xsl:call-template name="enclose_text_in_tags">
						<xsl:with-param name="text" select="$text"/>
						<xsl:with-param name="tags" select="$tags"/>
						<xsl:with-param name="num" select="$num + 1"/>
					</xsl:call-template>
				</xsl:element>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- get max value in array -->
	<xsl:template name="max_length">
		<xsl:param name="words"/>
		<xsl:for-each select="$words//word">
				<xsl:sort select="." data-type="number" order="descending"/>
				<xsl:if test="position()=1">
						<xsl:value-of select="."/>
				</xsl:if>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="add-zero-spaces-java">
		<xsl:param name="text" select="."/>

		<!-- add zero-width space (#x200B) after dot with next non-digit -->
		<xsl:variable name="text1" select="java:replaceAll(java:java.lang.String.new($text),'(\.)([^\d\s])','$1​$2')"/>
		<!-- add zero-width space (#x200B) after characters: dash, equal, underscore, em dash, thin space, arrow right, ;   -->
		<xsl:variable name="text2" select="java:replaceAll(java:java.lang.String.new($text1),'(-|=|_|—| |→|;)','$1​')"/>
		<!-- add zero-width space (#x200B) after characters: colon, if there aren't digits after -->
		<xsl:variable name="text3" select="java:replaceAll(java:java.lang.String.new($text2),'(:)(\D)','$1​$2')"/>
		<!-- add zero-width space (#x200B) after characters: 'great than' -->
		<xsl:variable name="text4" select="java:replaceAll(java:java.lang.String.new($text3), '(\u003e)(?!\u003e)', '$1​')"/><!-- negative lookahead: 'great than' not followed by 'great than' -->
		<!-- add zero-width space (#x200B) before characters: 'less than' -->
		<xsl:variable name="text5" select="java:replaceAll(java:java.lang.String.new($text4), '(?&lt;!\u003c)(\u003c)', '​$1')"/> <!-- (?<!\u003c)(\u003c) --> <!-- negative lookbehind: 'less than' not preceeded by 'less than' -->
		<!-- add zero-width space (#x200B) before character: { -->
		<xsl:variable name="text6" select="java:replaceAll(java:java.lang.String.new($text5), '(?&lt;!\W)(\{)', '​$1')"/> <!-- negative lookbehind: '{' not preceeded by 'punctuation char' -->
		<!-- add zero-width space (#x200B) after character: , -->
		<xsl:variable name="text7" select="java:replaceAll(java:java.lang.String.new($text6), '(\,)(?!\d)', '$1​')"/> <!-- negative lookahead: ',' not followed by digit -->
		<!-- add zero-width space (#x200B) after character: '/' -->
		<xsl:variable name="text8" select="java:replaceAll(java:java.lang.String.new($text7), '(\u002f)(?!\u002f)', '$1​')"/><!-- negative lookahead: '/' not followed by '/' -->

		<xsl:variable name="text9">
			<xsl:choose>
				<xsl:when test="$isGenerateTableIF = 'true'">
					<xsl:value-of select="java:replaceAll(java:java.lang.String.new($text8), '([\u3000-\u9FFF])', '$1​')"/> <!-- 3000 - CJK Symbols and Punctuation ... 9FFF CJK Unified Ideographs-->
				</xsl:when>
				<xsl:otherwise><xsl:value-of select="$text8"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<!-- replace sequence #x200B to one &#x200B -->
		<xsl:variable name="text10" select="java:replaceAll(java:java.lang.String.new($text9), '\u200b{2,}', '​')"/>

		<!-- replace sequence #x200B and space TO space -->
		<xsl:variable name="text11" select="java:replaceAll(java:java.lang.String.new($text10), '\u200b ', ' ')"/>

		<xsl:value-of select="$text11"/>
	</xsl:template> <!-- add-zero-spaces-java -->

	<xsl:template name="add-zero-spaces-link-java">
		<xsl:param name="text" select="."/>

		<xsl:value-of select="java:replaceAll(java:java.lang.String.new($text), $regex_url_start, '$1')"/> <!-- http://. https:// or www. -->
		<xsl:variable name="url_continue" select="java:replaceAll(java:java.lang.String.new($text), $regex_url_start, '$2')"/>
		<!-- add zero-width space (#x200B) after characters: dash, dot, colon, equal, underscore, em dash, thin space, comma, slash, @  -->
		<xsl:variable name="url" select="java:replaceAll(java:java.lang.String.new($url_continue),'(-|\.|:|=|_|—| |,|/|@)','$1​')"/>

		<!-- replace sequence #x200B to one &#x200B -->
		<xsl:variable name="url2" select="java:replaceAll(java:java.lang.String.new($url), '\u200b{2,}', '​')"/>

		<!-- remove zero-width space at the end -->
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new($url2), '​$', '')"/>
	</xsl:template> <!-- add-zero-spaces-link-java -->

	<!-- Table normalization (colspan,rowspan processing for adding TDs) for column width calculation -->
	<xsl:template name="getSimpleTable">
		<xsl:param name="id"/>

		<!-- <test0>
			<xsl:copy-of select="."/>
		</test0> -->

		<xsl:variable name="simple-table">

			<xsl:variable name="table_without_semantic_elements">
				<xsl:apply-templates mode="update_xml_step1"/>
			</xsl:variable>

			<!-- Step 0. replace <br/> to <p>...</p> -->
			<xsl:variable name="table_without_br">
				<!-- <xsl:apply-templates mode="table-without-br"/> -->
				<xsl:apply-templates select="xalan:nodeset($table_without_semantic_elements)" mode="table-without-br"/>
			</xsl:variable>
			<!-- <debug-table_without_br><xsl:copy-of select="$table_without_br"/></debug-table_without_br> -->

			<!-- Step 1. colspan processing -->
			<xsl:variable name="simple-table-colspan">
				<mn:tbody>
					<xsl:apply-templates select="xalan:nodeset($table_without_br)" mode="simple-table-colspan"/>
				</mn:tbody>
			</xsl:variable>
			<!-- <debug-simple-table-colspan><xsl:copy-of select="$simple-table-colspan"/></debug-simple-table-colspan> -->

			<!-- Step 2. rowspan processing -->
			<xsl:variable name="simple-table-rowspan">
				<xsl:apply-templates select="xalan:nodeset($simple-table-colspan)" mode="simple-table-rowspan"/>
			</xsl:variable>
			<!-- <debug-simple-table-rowspan><xsl:copy-of select="$simple-table-rowspan"/></debug-simple-table-rowspan> -->

			<!-- Step 3: add id to each cell -->
			<!-- add <word>...</word> for each word, image, math -->
			<xsl:variable name="simple-table-id">
				<xsl:apply-templates select="xalan:nodeset($simple-table-rowspan)" mode="simple-table-id">
					<xsl:with-param name="id" select="$id"/>
				</xsl:apply-templates>
			</xsl:variable>
			<!-- <debug-simple-table-id><xsl:copy-of select="$simple-table-id"/></debug-simple-table-id> -->

			<xsl:copy-of select="xalan:nodeset($simple-table-id)"/>

		</xsl:variable>
		<xsl:copy-of select="$simple-table"/>
	</xsl:template>

	<!-- ================================== -->
	<!-- Step 0. replace <br/> to <p>...</p> -->
	<!-- ================================== -->
	<xsl:template match="@*|node()" mode="table-without-br">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="table-without-br"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name() = 'td'][not(mn:br) and not(mn:p) and not(mn:sourcecode) and not(mn:ul) and not(mn:ol)]" mode="table-without-br">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<mn:p>
				<xsl:copy-of select="node()"/>
			</mn:p>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td'][mn:br]" mode="table-without-br">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:for-each select="mn:br">
				<xsl:variable name="current_id" select="generate-id()"/>
				<mn:p>
					<xsl:for-each select="preceding-sibling::node()[following-sibling::mn:br[1][generate-id() = $current_id]][not(local-name() = 'br')]">
						<xsl:copy-of select="."/>
					</xsl:for-each>
				</mn:p>
				<xsl:if test="not(following-sibling::mn:br)">
					<mn:p>
						<xsl:for-each select="following-sibling::node()">
							<xsl:copy-of select="."/>
						</xsl:for-each>
					</mn:p>
				</xsl:if>
			</xsl:for-each>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']/mn:p[mn:br]" mode="table-without-br">
		<xsl:for-each select="mn:br">
			<xsl:variable name="current_id" select="generate-id()"/>
			<mn:p>
				<xsl:for-each select="preceding-sibling::node()[following-sibling::mn:br[1][generate-id() = $current_id]][not(local-name() = 'br')]">
					<xsl:copy-of select="."/>
				</xsl:for-each>
			</mn:p>
			<xsl:if test="not(following-sibling::mn:br)">
				<mn:p>
					<xsl:for-each select="following-sibling::node()">
						<xsl:copy-of select="."/>
					</xsl:for-each>
				</mn:p>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']/mn:sourcecode" mode="table-without-br">
		<xsl:apply-templates mode="table-without-br"/>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']/mn:sourcecode/text()[contains(., '&#13;') or contains(., '&#10;')]" mode="table-without-br">

		<xsl:variable name="sep">###SOURCECODE_NEWLINE###</xsl:variable>
		<xsl:variable name="sourcecode_text" select="java:replaceAll(java:java.lang.String.new(.),'(&#13;&#10;|&#13;|&#10;)', $sep)"/>
		<xsl:variable name="items">
			<xsl:call-template name="split">
				<xsl:with-param name="pText" select="$sourcecode_text"/>
				<xsl:with-param name="sep" select="$sep"/>
				<xsl:with-param name="normalize-space">false</xsl:with-param>
			</xsl:call-template>
		</xsl:variable>
		<xsl:for-each select="xalan:nodeset($items)/*">
			<mn:p>
				<mn:sourcecode><xsl:copy-of select="node()"/></mn:sourcecode>
			</mn:p>
		</xsl:for-each>
	</xsl:template>

	<!-- remove redundant white spaces -->
	<xsl:template match="text()[not(ancestor::mn:sourcecode)]" mode="table-without-br">
		<xsl:variable name="text" select="translate(.,'&#9;&#10;&#13;','')"/>
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new($text),' {2,}',' ')"/>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']//*[local-name() = 'ol' or local-name() = 'ul']" mode="table-without-br">
		<xsl:apply-templates mode="table-without-br"/>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']//mn:li" mode="table-without-br">
		<xsl:apply-templates mode="table-without-br"/>
	</xsl:template>

	<!-- mode="table-without-br" -->
	<!-- ================================== -->
	<!-- END: Step 0. replace <br/> to <p>...</p> -->
	<!-- ================================== -->

	<!-- ===================== -->
	<!-- 1. mode "simple-table-colspan" 
			1.1. remove thead, tbody, fn
			1.2. rename th -> td
			1.3. repeating N td with colspan=N
			1.4. remove namespace
			1.5. remove @colspan attribute
			1.6. add @divide attribute for divide text width in further processing 
	-->
	<!-- ===================== -->
	<xsl:template match="*[local-name()='thead'] | *[local-name()='tbody']" mode="simple-table-colspan">
		<xsl:apply-templates mode="simple-table-colspan"/>
	</xsl:template>
	<xsl:template match="mn:fn" mode="simple-table-colspan"/>

	<xsl:template match="*[local-name()='th'] | *[local-name()='td']" mode="simple-table-colspan">
		<xsl:choose>
			<xsl:when test="@colspan">
				<xsl:variable name="td">
					<xsl:element name="{local-name()}" namespace="{$namespace_full}">
						<xsl:attribute name="divide"><xsl:value-of select="@colspan"/></xsl:attribute>
						<xsl:if test="local-name()='th'">
							<xsl:attribute name="font-weight">bold</xsl:attribute>
						</xsl:if>
						<xsl:apply-templates select="@*" mode="simple-table-colspan"/>
						<xsl:apply-templates mode="simple-table-colspan"/>
					</xsl:element>
				</xsl:variable>
				<xsl:call-template name="repeatNode">
					<xsl:with-param name="count" select="@colspan"/>
					<xsl:with-param name="node" select="$td"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise>
				<xsl:element name="{local-name()}" namespace="{$namespace_full}">
					<xsl:apply-templates select="@*" mode="simple-table-colspan"/>
					<xsl:if test="local-name()='th'">
						<xsl:attribute name="font-weight">bold</xsl:attribute>
					</xsl:if>
					<xsl:apply-templates mode="simple-table-colspan"/>
				</xsl:element>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="@colspan" mode="simple-table-colspan"/>

	<xsl:template match="*[local-name()='tr']" mode="simple-table-colspan">
		<mn:tr>
			<xsl:apply-templates select="@*" mode="simple-table-colspan"/>
			<xsl:apply-templates mode="simple-table-colspan"/>
		</mn:tr>
	</xsl:template>

	<xsl:template match="@*|node()" mode="simple-table-colspan">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="simple-table-colspan"/>
		</xsl:copy>
	</xsl:template>

	<!-- repeat node 'count' times -->
	<xsl:template name="repeatNode">
		<xsl:param name="count"/>
		<xsl:param name="node"/>

		<xsl:if test="$count &gt; 0">
			<xsl:call-template name="repeatNode">
				<xsl:with-param name="count" select="$count - 1"/>
				<xsl:with-param name="node" select="$node"/>
			</xsl:call-template>
			<xsl:copy-of select="$node"/>
		</xsl:if>
	</xsl:template>
	<!-- End mode simple-table-colspan  -->
	<!-- ===================== -->
	<!-- ===================== -->

	<!-- ===================== -->
	<!-- 2. mode "simple-table-rowspan" 
	Row span processing, more information http://andrewjwelch.com/code/xslt/table/table-normalization.html	-->
	<!-- ===================== -->
	<xsl:template match="@*|node()" mode="simple-table-rowspan">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="simple-table-rowspan"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:tbody" mode="simple-table-rowspan">
		<xsl:copy>
				<xsl:copy-of select="mn:tr[1]"/>
				<xsl:apply-templates select="mn:tr[2]" mode="simple-table-rowspan">
						<xsl:with-param name="previousRow" select="mn:tr[1]"/>
				</xsl:apply-templates>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:tr" mode="simple-table-rowspan">
		<xsl:param name="previousRow"/>
		<xsl:variable name="currentRow" select="."/>

		<xsl:variable name="normalizedTDs">
				<xsl:for-each select="xalan:nodeset($previousRow)//*[self::mn:td or self::mn:th]">
						<xsl:choose>
								<xsl:when test="@rowspan &gt; 1">
										<xsl:copy>
												<xsl:attribute name="rowspan">
														<xsl:value-of select="@rowspan - 1"/>
												</xsl:attribute>
												<xsl:copy-of select="@*[not(name() = 'rowspan')]"/>
												<xsl:copy-of select="node()"/>
										</xsl:copy>
								</xsl:when>
								<xsl:otherwise>
										<xsl:copy-of select="$currentRow/*[self::mn:td or self::mn:th][1 + count(current()/preceding-sibling::*[self::mn:td or self::mn:th][not(@rowspan) or (@rowspan = 1)])]"/>
								</xsl:otherwise>
						</xsl:choose>
				</xsl:for-each>
		</xsl:variable>

		<xsl:variable name="newRow">
				<xsl:copy>
						<xsl:copy-of select="$currentRow/@*"/>
						<xsl:copy-of select="xalan:nodeset($normalizedTDs)"/>
				</xsl:copy>
		</xsl:variable>
		<xsl:copy-of select="$newRow"/>

		<!-- optimize to prevent StackOverflowError, just copy next 'tr' -->
		<xsl:variable name="currrow_num" select="count(preceding-sibling::mn:tr) + 1"/>
		<xsl:variable name="nextrow_without_rowspan_" select="count(following-sibling::mn:tr[*[@rowspan and @rowspan != 1]][1]/preceding-sibling::mn:tr) + 1"/>
		<xsl:variable name="nextrow_without_rowspan" select="$nextrow_without_rowspan_ - $currrow_num"/>
		<xsl:choose>
			<xsl:when test="not(xalan:nodeset($newRow)/*/*[@rowspan and @rowspan != 1]) and $nextrow_without_rowspan &lt;= 0">
				<xsl:copy-of select="following-sibling::mn:tr"/>
			</xsl:when>
			<!-- <xsl:when test="xalan:nodeset($newRow)/*[not(@rowspan) or (@rowspan = 1)] and $nextrow_without_rowspan &gt; 0">
				<xsl:copy-of select="following-sibling::tr[position() &lt;= $nextrow_without_rowspan]"/>
				
				<xsl:copy-of select="following-sibling::tr[$nextrow_without_rowspan + 1]"/>
				<xsl:apply-templates select="following-sibling::tr[$nextrow_without_rowspan + 2]" mode="simple-table-rowspan">
						<xsl:with-param name="previousRow" select="following-sibling::tr[$nextrow_without_rowspan + 1]"/>
				</xsl:apply-templates>
			</xsl:when> -->
			<xsl:otherwise>
				<xsl:apply-templates select="following-sibling::mn:tr[1]" mode="simple-table-rowspan">
						<xsl:with-param name="previousRow" select="$newRow"/>
				</xsl:apply-templates>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<!-- End mode simple-table-rowspan  -->

	<!-- Step 3: add id for each cell -->
	<!-- mode: simple-table-id -->
	<xsl:template match="/" mode="simple-table-id">
		<xsl:param name="id"/>
		<xsl:variable name="id_prefixed" select="concat('table_if_',$id)"/> <!-- table id prefixed by 'table_if_' to simple search in IF  -->
		<xsl:apply-templates select="@*|node()" mode="simple-table-id">
			<xsl:with-param name="id" select="$id_prefixed"/>
		</xsl:apply-templates>
	</xsl:template>
	<xsl:template match="@*|node()" mode="simple-table-id">
		<xsl:param name="id"/>
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="simple-table-id">
					<xsl:with-param name="id" select="$id"/>
				</xsl:apply-templates>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name()='tbody']" mode="simple-table-id">
		<xsl:param name="id"/>
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:attribute name="id"><xsl:value-of select="$id"/></xsl:attribute>
			<xsl:apply-templates select="node()" mode="simple-table-id">
				<xsl:with-param name="id" select="$id"/>
			</xsl:apply-templates>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']" mode="simple-table-id">
		<xsl:param name="id"/>
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:variable name="row_number" select="count(../preceding-sibling::*) + 1"/>
			<xsl:variable name="col_number" select="count(preceding-sibling::*) + 1"/>
			<xsl:variable name="divide">
				<xsl:choose>
					<xsl:when test="@divide"><xsl:value-of select="@divide"/></xsl:when>
					<xsl:otherwise>1</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>
			<xsl:attribute name="id">
				<xsl:value-of select="concat($id,'@',$row_number,'_',$col_number,'_',$divide)"/>
			</xsl:attribute>

			<xsl:for-each select="*[local-name() = 'p']">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:variable name="p_num" select="count(preceding-sibling::*[local-name() = 'p']) + 1"/>
					<xsl:attribute name="id">
						<xsl:value-of select="concat($id,'@',$row_number,'_',$col_number,'_p_',$p_num,'_',$divide)"/>
					</xsl:attribute>

					<!-- <xsl:copy-of select="node()" /> -->
					<xsl:apply-templates mode="simple-table-noid"/>

				</xsl:copy>
			</xsl:for-each>

			<xsl:if test="$isGenerateTableIF = 'true'"> <!-- split each paragraph to words, image, math -->

				<xsl:variable name="td_text">
					<xsl:apply-templates select="." mode="td_text_with_formatting"/>
				</xsl:variable>

				<!-- td_text='<xsl:copy-of select="$td_text"/>' -->

				<xsl:variable name="words_with_width">
					<!-- calculate width for 'word' which contain text only (without formatting tags inside) -->
					<xsl:for-each select="xalan:nodeset($td_text)//*[local-name() = 'word'][normalize-space() != ''][not(*)]">
						<xsl:copy>
							<xsl:copy-of select="@*"/>
							<xsl:attribute name="width">
								<xsl:value-of select="java:org.metanorma.fop.Util.getStringWidth(., $font_main)"/> <!-- Example: 'Times New Roman' -->
							</xsl:attribute>
							<xsl:copy-of select="node()"/>
						</xsl:copy>
					</xsl:for-each>
				</xsl:variable>

				<xsl:variable name="words_with_width_sorted">
					<xsl:for-each select="xalan:nodeset($words_with_width)//*[local-name() = 'word']">
						<xsl:sort select="@width" data-type="number" order="descending"/>
						<!-- select word maximal width only -->
						<xsl:if test="position() = 1">
							<xsl:copy-of select="."/>
						</xsl:if>
					</xsl:for-each>
					<!-- add 'word' with formatting tags inside -->
					<xsl:for-each select="xalan:nodeset($td_text)//*[local-name() = 'word'][normalize-space() != ''][*]">
						<xsl:copy-of select="."/>
					</xsl:for-each>
				</xsl:variable>

				<!-- <xsl:if test="$debug = 'true'">
					<redirect:write file="{generate-id()}_words_with_width_sorted.xml">
						<td_text><xsl:copy-of select="$td_text"/></td_text>
						<words_with_width><xsl:copy-of select="$words_with_width"/></words_with_width>
						<xsl:copy-of select="$words_with_width_sorted"/>
					</redirect:write>
				</xsl:if> -->

				<xsl:variable name="words">
					<xsl:for-each select=".//*[local-name() = 'image' or local-name() = 'fmt-stem']">
						<word>
							<xsl:copy-of select="."/>
						</word>
					</xsl:for-each>

					<xsl:for-each select="xalan:nodeset($words_with_width_sorted)//*[local-name() = 'word'][normalize-space() != '']">
						<xsl:copy-of select="."/>
					</xsl:for-each>
					<!-- <xsl:for-each select="xalan:nodeset($td_text)//*[local-name() = 'word'][normalize-space() != '']">
						<xsl:copy-of select="."/>
					</xsl:for-each> -->

				</xsl:variable>

				<xsl:for-each select="xalan:nodeset($words)/word">
					<xsl:variable name="num" select="count(preceding-sibling::word) + 1"/>
					<xsl:copy>
						<xsl:attribute name="id">
							<xsl:value-of select="concat($id,'@',$row_number,'_',$col_number,'_word_',$num,'_',$divide)"/>
						</xsl:attribute>
						<xsl:copy-of select="node()"/>
					</xsl:copy>
				</xsl:for-each>
			</xsl:if>
		</xsl:copy>

	</xsl:template>

	<xsl:template match="*[local-name()='th' or local-name()='td']/*[local-name() = 'p']//*" mode="simple-table-noid">
		<xsl:copy>
			<xsl:choose>
				<xsl:when test="$isGenerateTableIF = 'true'">
					<xsl:copy-of select="@*[local-name() != 'id']"/> <!-- to prevent repeat id in colspan/rowspan cells -->
					<!-- <xsl:if test="local-name() = 'dl' or local-name() = 'table'">
						<xsl:copy-of select="@id"/>
					</xsl:if> -->
				</xsl:when>
				<xsl:otherwise>
					<xsl:copy-of select="@*"/>
				</xsl:otherwise>
			</xsl:choose>
			<xsl:apply-templates select="node()" mode="simple-table-noid"/>
		</xsl:copy>
	</xsl:template>

	<!-- End mode: simple-table-id -->
	<!-- ===================== -->
	<!-- ===================== -->

	<!-- =============================== -->
	<!-- mode="td_text_with_formatting" -->
	<!-- =============================== -->
	<xsl:template match="@*|node()" mode="td_text_with_formatting">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="td_text_with_formatting"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name() = 'fmt-stem' or local-name() = 'image']" mode="td_text_with_formatting"/>

	<xsl:template match="*[local-name() = 'keep-together_within-line']/text()" mode="td_text_with_formatting">
		<xsl:variable name="formatting_tags">
			<xsl:call-template name="getFormattingTags"/>
		</xsl:variable>
		<word>
			<xsl:call-template name="enclose_text_in_tags">
				<xsl:with-param name="text" select="normalize-space(.)"/>
				<xsl:with-param name="tags" select="$formatting_tags"/>
			</xsl:call-template>
		</word>
	</xsl:template>

	<xsl:template match="*[local-name() != 'keep-together_within-line']/text()" mode="td_text_with_formatting">

		<xsl:variable name="td_text" select="."/>

		<xsl:variable name="string_with_added_zerospaces">
			<xsl:call-template name="add-zero-spaces-java">
				<xsl:with-param name="text" select="$td_text"/>
			</xsl:call-template>
		</xsl:variable>

		<xsl:variable name="formatting_tags">
			<xsl:call-template name="getFormattingTags"/>
		</xsl:variable>

		<!-- <word>text</word> -->
		<xsl:call-template name="tokenize_with_tags">
			<xsl:with-param name="tags" select="$formatting_tags"/>
			<xsl:with-param name="text" select="normalize-space(translate($string_with_added_zerospaces, '​­', '  '))"/> <!-- replace zero-width-space and soft-hyphen to space -->
		</xsl:call-template>
	</xsl:template>

	<xsl:template match="mn:fmt-link[normalize-space() = '']" mode="td_text_with_formatting">
		<xsl:variable name="link">
			<link_updated>
				<xsl:variable name="target_text">
					<xsl:choose>
						<xsl:when test="starts-with(normalize-space(@target), 'mailto:')">
							<xsl:value-of select="normalize-space(substring-after(@target, 'mailto:'))"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:value-of select="normalize-space(@target)"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:value-of select="$target_text"/>
			</link_updated>
		</xsl:variable>
		<xsl:for-each select="xalan:nodeset($link)/*">
			<xsl:apply-templates mode="td_text_with_formatting"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="getFormattingTags">
		<tags>
			<xsl:if test="ancestor::mn:strong"><tag>strong</tag></xsl:if>
			<xsl:if test="ancestor::mn:em"><tag>em</tag></xsl:if>
			<xsl:if test="ancestor::mn:sub"><tag>sub</tag></xsl:if>
			<xsl:if test="ancestor::mn:sup"><tag>sup</tag></xsl:if>
			<xsl:if test="ancestor::mn:tt"><tag>tt</tag></xsl:if>
			<xsl:if test="ancestor::mn:sourcecode"><tag>sourcecode</tag></xsl:if>
			<xsl:if test="ancestor::*[local-name() = 'keep-together_within-line']"><tag>keep-together_within-line</tag></xsl:if>
			<xsl:if test="ancestor::*[local-name() = 'font_en_vertical']"><tag>font_en_vertical</tag></xsl:if>
		</tags>
	</xsl:template>
	<!-- =============================== -->
	<!-- END mode="td_text_with_formatting" -->
	<!-- =============================== -->

	<!-- ========================== -->
	<!-- Definition's list styles -->
	<!-- ========================== -->

	<xsl:attribute-set name="dl-block-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_dl-block-style">
		<xsl:if test="(@key = 'true' or ancestor::mn:key) and ancestor::mn:figure">
			<xsl:attribute name="keep-together.within-column">always</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="dt-row-style">
		<xsl:attribute name="role">LI</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_dt-row-style">
	</xsl:template>

	<xsl:attribute-set name="dt-cell-style">
		<xsl:attribute name="role">Lbl</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_dt-cell-style">
	</xsl:template> <!-- refine_dt-cell-style -->

	<xsl:attribute-set name="dt-block-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="margin-top">0pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_dt-block-style">
	<?extend?>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_guide_family">
				<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_dt-block-style -->

	<xsl:attribute-set name="dl-name-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="font-weight">normal</xsl:attribute>
	</xsl:attribute-set> <!-- dl-name-style -->

	<xsl:template name="refine_dl-name-style">
	</xsl:template>

	<xsl:attribute-set name="dd-cell-style">
		<xsl:attribute name="role">LBody</xsl:attribute>
		<xsl:attribute name="padding-left">2mm</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_dd-cell-style">
	</xsl:template> <!-- refine_dd-cell-style -->

	<!-- ========================== -->
	<!-- END Definition's list styles -->
	<!-- ========================== -->

	<!-- ===================== -->
	<!-- Definition List -->
	<!-- ===================== -->

	<!-- for table auto-layout algorithm -->
	<xsl:template match="mn:dl" priority="2">
		<xsl:choose>
			<xsl:when test="$table_only_with_id != '' and @id = $table_only_with_id">
				<xsl:call-template name="dl"/>
			</xsl:when>
			<xsl:when test="$table_only_with_id != ''"><fo:block/><!-- to prevent empty fo:block-container --></xsl:when>
			<xsl:when test="$table_only_with_ids != '' and contains($table_only_with_ids, concat(@id, ' '))">
				<xsl:call-template name="dl"/>
			</xsl:when>
			<xsl:when test="$table_only_with_ids != ''"><fo:block/><!-- to prevent empty fo:block-container --></xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="dl"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- dl -->

	<xsl:template match="mn:dl" name="dl">
		<xsl:variable name="isAdded" select="@added"/>
		<xsl:variable name="isDeleted" select="@deleted"/>
		<!-- <dl><xsl:copy-of select="."/></dl> -->
		<fo:block-container xsl:use-attribute-sets="dl-block-style">

			<xsl:call-template name="refine_dl-block-style"/>

			<xsl:call-template name="setBlockSpanAll"/>
			<xsl:if test="not(ancestor::mn:quote)">
				<xsl:attribute name="margin-left">0mm</xsl:attribute>
			</xsl:if>

			<xsl:if test="ancestor::mn:sourcecode">
				<!-- set font-size as sourcecode font-size -->
				<xsl:variable name="sourcecode_attributes">
					<xsl:call-template name="get_sourcecode_attributes"/>
				</xsl:variable>
				<xsl:for-each select="xalan:nodeset($sourcecode_attributes)/sourcecode_attributes/@font-size">
					<xsl:attribute name="{local-name()}">
						<xsl:value-of select="."/>
					</xsl:attribute>
				</xsl:for-each>
			</xsl:if>

			<xsl:if test="parent::mn:note">
				<xsl:attribute name="margin-left">
					<xsl:choose>
						<xsl:when test="not(ancestor::mn:table)"><xsl:value-of select="$note-body-indent"/></xsl:when>
						<xsl:otherwise><xsl:value-of select="$note-body-indent-table"/></xsl:otherwise>
					</xsl:choose>
				</xsl:attribute>
			</xsl:if>

			<xsl:call-template name="setTrackChangesStyles">
				<xsl:with-param name="isAdded" select="$isAdded"/>
				<xsl:with-param name="isDeleted" select="$isDeleted"/>
			</xsl:call-template>

			<fo:block-container margin-left="0mm" role="SKIP">
				<xsl:attribute name="margin-right">0mm</xsl:attribute>

				<xsl:variable name="parent" select="local-name(../..)"/>

				<xsl:variable name="key_iso"> <!-- and  (not(../@class) or ../@class !='pseudocode') -->
				</xsl:variable>

				<xsl:variable name="onlyOneFormulaKeyItem" select="normalize-space($parent = 'formula' and count(mn:dt) = 1)"/>

				<xsl:choose>
					<xsl:when test="$onlyOneFormulaKeyItem = 'true'"> <!-- only one component -->
						<fo:block margin-bottom="12pt" text-align="left">
							<!-- <xsl:variable name="title-where">
										<xsl:call-template name="getLocalizedString">
											<xsl:with-param name="key">where</xsl:with-param>
										</xsl:call-template>
									</xsl:variable>
									<xsl:value-of select="$title-where"/> -->
							<xsl:apply-templates select="ancestor::mn:key/preceding-sibling::*[1][self::mn:p and @keep-with-next = 'true']/node()"/>
							<xsl:text> </xsl:text>
							<xsl:apply-templates select="mn:dt/*"/>
							<xsl:if test="mn:dd/node()[normalize-space() != ''][1][self::text()]">
								<xsl:text> </xsl:text>
							</xsl:if>
							<xsl:apply-templates select="mn:dd/node()" mode="inline"/>
						</fo:block>
					</xsl:when> <!-- END: only one component -->
					<xsl:when test="$parent = 'formula'"> <!-- a few components -->
						<fo:block margin-bottom="12pt" text-align="left">

							<xsl:call-template name="refine_dl_formula_where_style"/>

							<!-- <xsl:variable name="title-where">
								<xsl:call-template name="getLocalizedString">
									<xsl:with-param name="key">where</xsl:with-param>
								</xsl:call-template>
							</xsl:variable>
							<xsl:value-of select="$title-where"/><xsl:if test="$namespace = 'bsi' or $namespace = 'itu'">:</xsl:if> -->
							<!-- preceding 'p' with word 'where' -->
							<!-- <xsl:apply-templates select="preceding-sibling::*[1][self::mn:p and @keep-with-next = 'true']/node()"/> -->
							<xsl:apply-templates select="ancestor::mn:key/preceding-sibling::*[1][self::mn:p and @keep-with-next = 'true']/node()"/>
						</fo:block>
					</xsl:when>  <!-- END: a few components -->
					<xsl:when test="$parent = 'figure' and  (not(../@class) or ../@class !='pseudocode')"> <!-- definition list in a figure -->
						<!-- Presentation XML contains 'Key' caption, https://github.com/metanorma/isodoc/issues/607 -->
						<xsl:if test="not(preceding-sibling::*[1][self::mn:p and @keep-with-next]) and 1 = 2"> <!-- for old Presentation XML -->
							<fo:block font-weight="bold" text-align="left" margin-bottom="12pt" keep-with-next="always">

								<xsl:call-template name="refine_figure-key-name-style"/>

								<xsl:variable name="title-key">
									<xsl:call-template name="getLocalizedString">
										<xsl:with-param name="key">key</xsl:with-param>
									</xsl:call-template>
								</xsl:variable>
								<xsl:value-of select="$title-key"/>
							</fo:block>
						</xsl:if>
					</xsl:when>  <!-- END: definition list in a figure -->
				</xsl:choose>

				<!-- a few components -->
				<xsl:if test="$onlyOneFormulaKeyItem = 'false'">
					<fo:block role="SKIP">

						<xsl:call-template name="refine_multicomponent_style"/>

						<xsl:if test="ancestor::*[self::mn:dd or self::mn:td]">
							<xsl:attribute name="margin-top">0</xsl:attribute>
						</xsl:if>

						<fo:block role="SKIP">

							<xsl:call-template name="refine_multicomponent_block_style"/>

							<xsl:apply-templates select="mn:fmt-name | parent::mn:key[parent::mn:table]/mn:name">
								<xsl:with-param name="process">true</xsl:with-param>
							</xsl:apply-templates>

							<xsl:if test="$isGenerateTableIF = 'true'">
								<!-- to determine start of table -->
								<fo:block id="{concat('table_if_start_',@id)}" keep-with-next="always" font-size="1pt">Start table '<xsl:value-of select="@id"/>'.</fo:block>
							</xsl:if>

							<fo:table width="95%" table-layout="fixed" role="L">

								<xsl:if test="$isGenerateTableIF = 'true'">
									<xsl:attribute name="wrap-option">no-wrap</xsl:attribute>
								</xsl:if>
								<xsl:choose>
									<xsl:when test="normalize-space($key_iso) = 'true' and $parent = 'formula'"/>
									<xsl:when test="normalize-space($key_iso) = 'true'">
										<xsl:attribute name="font-size">10pt</xsl:attribute>
									</xsl:when>
								</xsl:choose>
								<xsl:attribute name="width">100%</xsl:attribute>

								<xsl:choose>
									<xsl:when test="$isGenerateTableIF = 'true'">
										<!-- generate IF for table widths -->
										<!-- example:
											<tr>
												<td valign="top" align="left" id="tab-symdu_1_1">
													<p>Symbol</p>
													<word id="tab-symdu_1_1_word_1">Symbol</word>
												</td>
												<td valign="top" align="left" id="tab-symdu_1_2">
													<p>Description</p>
													<word id="tab-symdu_1_2_word_1">Description</word>
												</td>
											</tr>
										-->

										<!-- create virtual html table for dl/[dt and dd] -->
										<xsl:variable name="simple-table">
											<!-- initial='<xsl:copy-of select="."/>' -->
											<xsl:variable name="dl_table">
												<mn:tbody>
													<xsl:apply-templates mode="dl_if">
														<xsl:with-param name="id" select="@id"/>
													</xsl:apply-templates>
												</mn:tbody>
											</xsl:variable>

											<!-- dl_table='<xsl:copy-of select="$dl_table"/>' -->

											<!-- Step: replace <br/> to <p>...</p> -->
											<xsl:variable name="table_without_br">
												<xsl:apply-templates select="xalan:nodeset($dl_table)" mode="table-without-br"/>
											</xsl:variable>

											<!-- table_without_br='<xsl:copy-of select="$table_without_br"/>' -->

											<!-- Step: add id to each cell -->
											<!-- add <word>...</word> for each word, image, math -->
											<xsl:variable name="simple-table-id">
												<xsl:apply-templates select="xalan:nodeset($table_without_br)" mode="simple-table-id">
													<xsl:with-param name="id" select="@id"/>
												</xsl:apply-templates>
											</xsl:variable>

											<!-- simple-table-id='<xsl:copy-of select="$simple-table-id"/>' -->

											<xsl:copy-of select="xalan:nodeset($simple-table-id)"/>

										</xsl:variable>

										<!-- DEBUG: simple-table<xsl:copy-of select="$simple-table"/> -->

										<xsl:apply-templates select="xalan:nodeset($simple-table)" mode="process_table-if">
											<xsl:with-param name="table_or_dl">dl</xsl:with-param>
										</xsl:apply-templates>

									</xsl:when> <!-- $isGenerateTableIF = 'true' -->
									<xsl:otherwise>

										<xsl:variable name="simple-table">

											<xsl:variable name="dl_table">
												<mn:tbody>
													<xsl:apply-templates mode="dl">
														<xsl:with-param name="id" select="@id"/>
													</xsl:apply-templates>
												</mn:tbody>
											</xsl:variable>

											<xsl:copy-of select="$dl_table"/>
										</xsl:variable>

										<xsl:variable name="colwidths">
											<xsl:choose>
												<!-- dl from table[@class='dl'] -->
												<xsl:when test="mn:colgroup">
													<autolayout/>
													<xsl:for-each select="mn:colgroup/mn:col">
														<column><xsl:value-of select="translate(@width,'%m','')"/></column>
													</xsl:for-each>
												</xsl:when>
												<xsl:otherwise>
													<xsl:call-template name="calculate-column-widths">
														<xsl:with-param name="cols-count" select="2"/>
														<xsl:with-param name="table" select="$simple-table"/>
													</xsl:call-template>
												</xsl:otherwise>
											</xsl:choose>
										</xsl:variable>

										<!-- <xsl:text disable-output-escaping="yes">&lt;!- -</xsl:text>
											DEBUG
											colwidths=<xsl:copy-of select="$colwidths"/>
										<xsl:text disable-output-escaping="yes">- -&gt;</xsl:text> -->

										<!-- colwidths=<xsl:copy-of select="$colwidths"/> -->

										<xsl:variable name="maxlength_dt">
											<xsl:call-template name="getMaxLength_dt"/>
										</xsl:variable>

										<xsl:variable name="isContainsKeepTogetherTag_">false
										</xsl:variable>
										<xsl:variable name="isContainsKeepTogetherTag" select="normalize-space($isContainsKeepTogetherTag_)"/>
										<!-- isContainsExpressReference=<xsl:value-of select="$isContainsExpressReference"/> -->
										<xsl:call-template name="setColumnWidth_dl">
											<xsl:with-param name="colwidths" select="$colwidths"/>
											<xsl:with-param name="maxlength_dt" select="$maxlength_dt"/>
											<xsl:with-param name="isContainsKeepTogetherTag" select="$isContainsKeepTogetherTag"/>
										</xsl:call-template>

										<fo:table-body role="SKIP">

											<!-- DEBUG -->
											<xsl:if test="$table_if_debug = 'true'">
												<fo:table-row>
													<fo:table-cell number-columns-spanned="2" font-size="60%">
														<xsl:apply-templates select="xalan:nodeset($colwidths)" mode="print_as_xml"/>
													</fo:table-cell>
												</fo:table-row>
											</xsl:if>

											<xsl:apply-templates>
												<xsl:with-param name="key_iso" select="normalize-space($key_iso)"/>
												<xsl:with-param name="split_keep-within-line" select="xalan:nodeset($colwidths)/split_keep-within-line"/>
											</xsl:apply-templates>

										</fo:table-body>
									</xsl:otherwise>
								</xsl:choose>
							</fo:table>
						</fo:block>
					</fo:block>
				</xsl:if> <!-- END: a few components -->
			</fo:block-container>
		</fo:block-container>

		<xsl:if test="$isGenerateTableIF = 'true'"> <!-- process nested 'dl' -->
			<xsl:apply-templates select="mn:dd/mn:dl"/>
		</xsl:if>

	</xsl:template> <!-- END: dl -->

	<xsl:template match="@*|node()" mode="dt_clean">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="dt_clean"/>
		</xsl:copy>
	</xsl:template>
	<xsl:template match="mn:asciimath" mode="dt_clean"/>

	<xsl:template name="refine_dl_formula_where_style">
	</xsl:template> <!-- refine_dl_formula_where_style -->

	<xsl:template name="refine_multicomponent_style">
		<xsl:variable name="parent" select="local-name(../..)"/>
		<!-- <xsl:attribute name="margin-left">7mm</xsl:attribute> -->
	</xsl:template> <!-- refine_multicomponent_style -->

	<xsl:template name="refine_multicomponent_block_style">
		<xsl:variable name="parent" select="local-name(../..)"/>
		<!-- <xsl:attribute name="margin-left">-3.5mm</xsl:attribute> -->
	</xsl:template> <!-- refine_multicomponent_block_style -->

	<!-- dl/name -->
	<xsl:template match="mn:dl/mn:fmt-name">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<fo:block xsl:use-attribute-sets="dl-name-style">

				<xsl:call-template name="refine_dl-name-style"/>

				<xsl:apply-templates/>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setColumnWidth_dl">
		<xsl:param name="colwidths"/>
		<xsl:param name="maxlength_dt"/>
		<xsl:param name="isContainsKeepTogetherTag"/>

		<!-- <colwidths><xsl:copy-of select="$colwidths"/></colwidths> -->

		<xsl:choose>
			<!-- <xsl:when test="@class = 'formula_dl' and local-name(..) = 'figure'">
				<fo:table-column column-width="10%"/>
				<fo:table-column column-width="90%"/>
			</xsl:when> -->
			<xsl:when test="xalan:nodeset($colwidths)/autolayout">
				<xsl:call-template name="insertTableColumnWidth">
					<xsl:with-param name="colwidths" select="$colwidths"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:when test="ancestor::mn:dl"><!-- second level, i.e. inlined table -->
				<fo:table-column column-width="50%"/>
				<fo:table-column column-width="50%"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:choose>
					<xsl:when test="xalan:nodeset($colwidths)/autolayout">
						<xsl:call-template name="insertTableColumnWidth">
							<xsl:with-param name="colwidths" select="$colwidths"/>
						</xsl:call-template>
					</xsl:when>
					<xsl:when test="$isContainsKeepTogetherTag">
						<xsl:call-template name="insertTableColumnWidth">
							<xsl:with-param name="colwidths" select="$colwidths"/>
						</xsl:call-template>
					</xsl:when>
					<!-- to set width check most wide chars like `W` -->
					<xsl:when test="normalize-space($maxlength_dt) != '' and number($maxlength_dt) &lt;= 2"> <!-- if dt contains short text like t90, a, etc -->
						<fo:table-column column-width="7%"/>
						<fo:table-column column-width="93%"/>
					</xsl:when>
					<xsl:when test="normalize-space($maxlength_dt) != '' and number($maxlength_dt) &lt;= 5"> <!-- if dt contains short text like ABC, etc -->
						<fo:table-column column-width="15%"/>
						<fo:table-column column-width="85%"/>
					</xsl:when>
					<xsl:when test="normalize-space($maxlength_dt) != '' and number($maxlength_dt) &lt;= 7"> <!-- if dt contains short text like ABCDEF, etc -->
						<fo:table-column column-width="20%"/>
						<fo:table-column column-width="80%"/>
					</xsl:when>
					<xsl:when test="normalize-space($maxlength_dt) != '' and number($maxlength_dt) &lt;= 10"> <!-- if dt contains short text like ABCDEFEF, etc -->
						<fo:table-column column-width="25%"/>
						<fo:table-column column-width="75%"/>
					</xsl:when>
					<!-- <xsl:when test="xalan:nodeset($colwidths)/column[1] div xalan:nodeset($colwidths)/column[2] &gt; 1.7">
						<fo:table-column column-width="60%"/>
						<fo:table-column column-width="40%"/>
					</xsl:when> -->
					<xsl:when test="xalan:nodeset($colwidths)/column[1] div xalan:nodeset($colwidths)/column[2] &gt; 1.3">
						<fo:table-column column-width="50%"/>
						<fo:table-column column-width="50%"/>
					</xsl:when>
					<xsl:when test="xalan:nodeset($colwidths)/column[1] div xalan:nodeset($colwidths)/column[2] &gt; 0.5">
						<fo:table-column column-width="40%"/>
						<fo:table-column column-width="60%"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:call-template name="insertTableColumnWidth">
							<xsl:with-param name="colwidths" select="$colwidths"/>
						</xsl:call-template>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertTableColumnWidth">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="colwidths"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="is_landscape_table" select="boolean(self::mn:table[@landscape = 'true'] or ancestor-or-self::mn:table[@landscape = 'true'])"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="n_cols" select="count(xalan:nodeset($colwidths)//column)"/>
		<xsl:for-each xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" select="xalan:nodeset($colwidths)//column">
			<xsl:choose>
				<!-- the letter membership tables print the label column at
						double weight over three equal rate columns -->
				<xsl:when test="$iala_is_letter">
					<xsl:choose>
						<xsl:when test="position() = 1">
							<fo:table-column column-width="proportional-column-width(2.4)"/>
						</xsl:when>
						<xsl:otherwise>
							<fo:table-column column-width="proportional-column-width(1)"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:when>
				<!-- on the manuals' many-column landscape tables the precomputed
						portrait proportions starve the leading column; equal
						shares reproduce the published layout. Tables with fewer
						columns (the four-column ITU recommendations matrix) print
						pronounced unequal columns and keep the computed
						proportions -->
				<xsl:when test="$is_landscape_table and $iala_is_manual and $n_cols &gt;= 8">
					<fo:table-column column-width="proportional-column-width(20)"/>
				</xsl:when>
				<xsl:when test=". = 1 or . = 0">
					<fo:table-column column-width="proportional-column-width(2)"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:variable name="divider">
						<xsl:value-of select="@divider"/>
						<xsl:if test="not(@divider)">1</xsl:if>
					</xsl:variable>
					<xsl:variable name="w" select="round(. div $divider)"/>
					<fo:table-column column-width="proportional-column-width({$w})"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="getMaxLength_dt">
		<xsl:variable name="lengths">
			<xsl:for-each select="mn:dt">
				<xsl:variable name="maintext_length" select="string-length(normalize-space(.))"/>
				<xsl:variable name="attributes">
					<xsl:for-each select=".//@open"><xsl:value-of select="."/></xsl:for-each>
					<xsl:for-each select=".//@close"><xsl:value-of select="."/></xsl:for-each>
				</xsl:variable>
				<length><xsl:value-of select="string-length(normalize-space(.)) + string-length($attributes)"/></length>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="maxLength">
			<xsl:for-each select="xalan:nodeset($lengths)/length">
				<xsl:sort select="." data-type="number" order="descending"/>
				<xsl:if test="position() = 1">
					<xsl:value-of select="."/>
				</xsl:if>
			</xsl:for-each>
		</xsl:variable>
		<!-- <xsl:message>DEBUG:<xsl:value-of select="$maxLength"/></xsl:message> -->
		<xsl:value-of select="$maxLength"/>
	</xsl:template>

	<!-- note in definition list: dl/note -->
	<!-- renders in the 2-column spanned table row -->
	<xsl:template match="mn:dl/mn:note" priority="2">
		<xsl:param name="key_iso"/>
		<!-- <tr>
			<td>NOTE</td>
			<td>
				<xsl:apply-templates />
			</td>
		</tr>
		 -->
		<!-- OLD Variant -->
		<!-- <fo:table-row>
			<fo:table-cell>
				<fo:block margin-top="6pt">
					<xsl:if test="normalize-space($key_iso) = 'true'">
						<xsl:attribute name="margin-top">0</xsl:attribute>
					</xsl:if>
					<xsl:apply-templates select="mn:name" />
				</fo:block>
			</fo:table-cell>
			<fo:table-cell>
				<fo:block>
					<xsl:apply-templates select="node()[not(local-name() = 'name')]" />
				</fo:block>
			</fo:table-cell>
		</fo:table-row> -->
		<!-- <tr>
			<td number-columns-spanned="2">NOTE <xsl:apply-templates /> </td>
		</tr> 
		-->
		<fo:table-row role="SKIP">
			<fo:table-cell number-columns-spanned="2" role="SKIP">
				<fo:block role="SKIP">
					<xsl:call-template name="note"/>
				</fo:block>
			</fo:table-cell>
		</fo:table-row>
	</xsl:template> <!-- END: dl/note -->

	<!-- virtual html table for dl/[dt and dd]  -->
	<xsl:template match="mn:dt" mode="dl">
		<xsl:param name="id"/>
		<xsl:variable name="row_number" select="count(preceding-sibling::mn:dt) + 1"/>
		<mn:tr>
			<mn:td>
				<xsl:attribute name="id">
					<xsl:value-of select="concat($id,'@',$row_number,'_1')"/>
				</xsl:attribute>
				<xsl:apply-templates/>
			</mn:td>
			<mn:td>
				<xsl:attribute name="id">
					<xsl:value-of select="concat($id,'@',$row_number,'_2')"/>
				</xsl:attribute>
				<xsl:apply-templates select="following-sibling::mn:dd[1]">
					<xsl:with-param name="process">true</xsl:with-param>
				</xsl:apply-templates>
			</mn:td>
		</mn:tr>
	</xsl:template>

	<!-- Definition's term -->
	<xsl:template match="mn:dt">
		<xsl:param name="key_iso"/>
		<xsl:param name="split_keep-within-line"/>

		<fo:table-row xsl:use-attribute-sets="dt-row-style">
			<xsl:call-template name="refine_dt-row-style"/>

			<xsl:call-template name="insert_dt_cell">
				<xsl:with-param name="key_iso" select="$key_iso"/>
				<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
			</xsl:call-template>
			<xsl:for-each select="following-sibling::mn:dd[1]">
				<xsl:call-template name="insert_dd_cell">
					<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
				</xsl:call-template>
			</xsl:for-each>
		</fo:table-row>
	</xsl:template> <!-- END: dt -->

	<xsl:template name="insert_dt_cell">
		<xsl:param name="key_iso"/>
		<xsl:param name="split_keep-within-line"/>
		<fo:table-cell xsl:use-attribute-sets="dt-cell-style">

			<xsl:if test="$isGenerateTableIF = 'true'">
				<!-- border is mandatory, to calculate real width -->
				<xsl:attribute name="border">0.1pt solid black</xsl:attribute>
				<xsl:attribute name="text-align">left</xsl:attribute>
			</xsl:if>

			<xsl:call-template name="refine_dt-cell-style"/>

			<xsl:call-template name="setNamedDestination"/>
			<fo:block xsl:use-attribute-sets="dt-block-style">

				<xsl:choose>
					<xsl:when test="$isGenerateTableIF = 'true'">
					<xsl:copy-of select="@id"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:copy-of select="@id"/>
					</xsl:otherwise>
				</xsl:choose>

				<xsl:if test="normalize-space($key_iso) = 'true'">
					<xsl:attribute name="margin-top">0</xsl:attribute>
				</xsl:if>

				<xsl:call-template name="refine_dt-block-style"/>

				<xsl:apply-templates>
					<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
				</xsl:apply-templates>

				<xsl:if test="$isGenerateTableIF = 'true'"><fo:inline id="{@id}_end">end</fo:inline></xsl:if> <!-- to determine width of text --> <!-- <xsl:value-of select="$hair_space"/> -->

			</fo:block>
		</fo:table-cell>
	</xsl:template> <!-- insert_dt_cell -->

	<xsl:template name="insert_dd_cell">
		<xsl:param name="split_keep-within-line"/>
		<fo:table-cell xsl:use-attribute-sets="dd-cell-style">

			<xsl:if test="$isGenerateTableIF = 'true'">
				<!-- border is mandatory, to calculate real width -->
				<xsl:attribute name="border">0.1pt solid black</xsl:attribute>
			</xsl:if>

			<xsl:call-template name="refine_dd-cell-style"/>

			<fo:block role="SKIP">

				<xsl:if test="$isGenerateTableIF = 'true'">
					<xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute>
				</xsl:if>

				<xsl:choose>
					<xsl:when test="$isGenerateTableIF = 'true'">
						<xsl:apply-templates> <!-- following-sibling::mn:dd[1] -->
							<xsl:with-param name="process">true</xsl:with-param>
						</xsl:apply-templates>
					</xsl:when>
					<xsl:otherwise>
						<xsl:apply-templates select="."> <!-- following-sibling::mn:dd[1] -->
							<xsl:with-param name="process">true</xsl:with-param>
							<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
						</xsl:apply-templates>
					</xsl:otherwise>

				</xsl:choose>

				<xsl:if test="$isGenerateTableIF = 'true'"><fo:inline id="{@id}_end">end</fo:inline></xsl:if> <!-- to determine width of text --> <!-- <xsl:value-of select="$hair_space"/> -->

			</fo:block>
		</fo:table-cell>
	</xsl:template> <!-- insert_dd_cell -->

	<!-- END Definition's term -->

	<xsl:template match="mn:dd" mode="dl"/>
	<xsl:template match="mn:dd" mode="dl_process">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:dd">
		<xsl:param name="process">false</xsl:param>
		<xsl:param name="split_keep-within-line"/>
		<xsl:if test="$process = 'true'">
			<xsl:apply-templates select="@language"/>
			<xsl:apply-templates>
				<xsl:with-param name="split_keep-within-line" select="$split_keep-within-line"/>
			</xsl:apply-templates>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:dd/*" mode="inline">
		<xsl:variable name="is_inline_element_after_where">
			<xsl:if test="self::mn:p and not(preceding-sibling::node()[normalize-space() != ''])">true</xsl:if>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="$is_inline_element_after_where = 'true'">
				<fo:inline role="SKIP"><xsl:text> </xsl:text><xsl:apply-templates/></fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates select="."/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- =============================== -->
	<!-- mode="dl_if" -->
	<!-- =============================== -->
	<!-- virtual html table for dl/[dt and dd] for IF (Intermediate Format) -->
	<xsl:template match="mn:dt" mode="dl_if">
		<xsl:param name="id"/>
		<mn:tr>
			<mn:td>
				<xsl:copy-of select="node()"/>
			</mn:td>
			<mn:td>
				<!-- <xsl:copy-of select="following-sibling::mn:dd[1]/node()[not(local-name() = 'dl')]"/> -->
				<xsl:apply-templates select="following-sibling::mn:dd[1]/node()[not(local-name() = 'dl')]" mode="dl_if"/>
				<!-- get paragraphs from nested 'dl' -->
				<xsl:apply-templates select="following-sibling::mn:dd[1]/mn:dl" mode="dl_if_nested"/>
			</mn:td>
		</mn:tr>
	</xsl:template>
	<xsl:template match="mn:dd" mode="dl_if"/>

	<xsl:template match="*" mode="dl_if">
		<xsl:copy-of select="."/>
	</xsl:template>

	<xsl:template match="mn:p" mode="dl_if">
		<xsl:param name="indent"/>
		<mn:p>
			<xsl:copy-of select="@*"/>
			<xsl:value-of select="$indent"/>
			<xsl:copy-of select="node()"/>
		</mn:p>
	</xsl:template>

	<xsl:template match="*[local-name() = 'ul' or local-name() = 'ol']" mode="dl_if">
		<xsl:variable name="list_rendered_">
			<xsl:apply-templates select="."/>
		</xsl:variable>
		<xsl:variable name="list_rendered" select="xalan:nodeset($list_rendered_)"/>

		<xsl:variable name="indent">
			<xsl:for-each select="($list_rendered//fo:block[not(.//fo:block)])[1]">
				<xsl:apply-templates select="ancestor::*[@provisional-distance-between-starts]/@provisional-distance-between-starts" mode="dl_if"/>
			</xsl:for-each>
		</xsl:variable>

		<xsl:apply-templates mode="dl_if">
			<xsl:with-param name="indent" select="$indent"/>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template match="mn:li" mode="dl_if">
		<xsl:param name="indent"/>
		<xsl:apply-templates mode="dl_if">
			<xsl:with-param name="indent" select="$indent"/>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template match="@provisional-distance-between-starts" mode="dl_if">
		<xsl:variable name="value" select="round(substring-before(.,'mm'))"/>
		<!-- emulate left indent for list item -->
		<xsl:call-template name="repeat">
			<xsl:with-param name="char" select="'x'"/>
			<xsl:with-param name="count" select="$value"/>
		</xsl:call-template>
	</xsl:template>

	<xsl:template match="mn:dl" mode="dl_if_nested">
		<xsl:for-each select="mn:dt">
			<mn:p>
				<xsl:copy-of select="node()"/>
				<xsl:text> </xsl:text>
				<xsl:copy-of select="following-sibling::mn:dd[1]/mn:p/node()"/>
			</mn:p>
		</xsl:for-each>
	</xsl:template>
	<xsl:template match="mn:dd" mode="dl_if_nested"/>
	<!-- =============================== -->
	<!-- END mode="dl_if" -->
	<!-- =============================== -->
	<!-- ===================== -->
	<!-- END Definition List -->
	<!-- ===================== -->

	<xsl:attribute-set name="appendix-style">
	</xsl:attribute-set>

	<xsl:template name="refine_appendix-style">
	</xsl:template>

	<xsl:attribute-set name="appendix-example-style">
	</xsl:attribute-set>

	<xsl:template name="refine_appendix-example-style">
	</xsl:template>

	<!-- ======================== -->
	<!-- Appendix processing -->
	<!-- ======================== -->
	<xsl:template match="mn:appendix">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="appendix-style">
			<xsl:call-template name="refine_appendix-style"/>
			<xsl:apply-templates select="mn:fmt-title"/>
		</fo:block>
		<xsl:apply-templates select="node()[not(self::mn:fmt-title)]"/>
	</xsl:template>

	<xsl:template match="mn:appendix/mn:fmt-title" priority="2">
		<xsl:variable name="level">
			<xsl:call-template name="getLevel"/>
		</xsl:variable>
		<fo:inline role="H{$level}"><xsl:call-template name="setIDforNamedDestination"/><xsl:apply-templates/></fo:inline>
	</xsl:template>
	<!-- ======================== -->
	<!-- END Appendix processing -->
	<!-- ======================== -->

	<xsl:template match="mn:appendix//mn:example" priority="2">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="appendix-example-style">
			<xsl:call-template name="refine_appendix-example-style"/>
			<xsl:apply-templates select="mn:fmt-name"/>
		</fo:block>
		<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
	</xsl:template>

	<xsl:attribute-set name="xref-style">
		<xsl:attribute name="color">blue</xsl:attribute>
		<xsl:attribute name="text-decoration">underline</xsl:attribute>
	</xsl:attribute-set> <!-- xref-style -->

	<xsl:template name="refine_xref-style">
		<xsl:if test="string-length(normalize-space()) &lt; 30 and not(contains(normalize-space(), 'http://')) and not(contains(normalize-space(), 'https://')) and not(ancestor::*[self::mn:table or self::mn:dl])">
			<xsl:attribute name="keep-together.within-line">always</xsl:attribute>
		</xsl:if>
		<xsl:if test="parent::mn:add">
			<xsl:call-template name="append_add-style"/>
		</xsl:if>
	</xsl:template> <!-- refine_xref-style -->

	<xsl:template match="mn:fmt-xref">
		<xsl:call-template name="insert_basic_link">
			<xsl:with-param name="element">
				<xsl:variable name="alt_text">
					<xsl:call-template name="getAltText"/>
				</xsl:variable>
				<fo:basic-link internal-destination="{@target}" fox:alt-text="{$alt_text}" xsl:use-attribute-sets="xref-style">
					<xsl:call-template name="refine_xref-style"/>

					<xsl:apply-templates/>
				</fo:basic-link>
			</xsl:with-param>
		</xsl:call-template>
	</xsl:template> <!-- xref -->
<xsl:template match="mn:indexsect//mn:fmt-xref[@pagenumber = 'true']" priority="2">
	<xsl:call-template name="insert_basic_link">
		<xsl:with-param name="element">
			<fo:basic-link internal-destination="{@target}" fox:alt-text="{@target}" xsl:use-attribute-sets="xref-style">
				<fo:inline>
					<xsl:copy-of select="@id"/>
					<fo:page-number-citation ref-id="{@target}"/>
				</fo:inline>
			</fo:basic-link>
		</xsl:with-param>
	</xsl:call-template>
</xsl:template>

	<!-- command between two xref points to non-standard bibitem -->
	<xsl:template match="text()[. = ','][preceding-sibling::node()[1][self::mn:sup][mn:fmt-xref[@type = 'footnote']] and    following-sibling::node()[1][self::mn:sup][mn:fmt-xref[@type = 'footnote']]]"><xsl:value-of select="."/>
	</xsl:template>

	<xsl:attribute-set name="eref-style">
	</xsl:attribute-set>

	<xsl:template name="refine_eref-style">
		<xsl:variable name="citeas" select="java:replaceAll(java:java.lang.String.new(@citeas),'^\[?(.+?)\]?$','$1')"/> <!-- remove leading and trailing brackets -->
		<xsl:variable name="text" select="normalize-space()"/>
	</xsl:template> <!-- refine_eref-style -->

	<xsl:variable name="bibitems_">
		<xsl:for-each select="//mn:bibitem">
			<xsl:copy-of select="."/>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="bibitems" select="xalan:nodeset($bibitems_)"/>

	<!-- get all hidden bibitems to exclude them from eref/origin processing -->
	<xsl:variable name="bibitems_hidden_">
		<xsl:for-each select="//mn:bibitem[@hidden='true']">
			<xsl:copy-of select="."/>
		</xsl:for-each>
		<xsl:for-each select="//mn:references[@hidden='true']//mn:bibitem">
			<xsl:copy-of select="."/>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="bibitems_hidden" select="xalan:nodeset($bibitems_hidden_)"/>
	<!-- ====== -->
	<!-- eref -->
	<!-- ====== -->
	<xsl:template match="mn:fmt-eref" name="eref">
		<xsl:variable name="current_bibitemid" select="@bibitemid"/>
		<!-- <xsl:variable name="external-destination" select="normalize-space(key('bibitems', $current_bibitemid)/mn:uri[@type = 'citation'])"/> -->
		<xsl:variable name="external-destination" select="normalize-space($bibitems/mn:bibitem[@id = $current_bibitemid]/mn:uri[@type = 'citation'])"/>
		<xsl:choose>
			<!-- <xsl:when test="$external-destination != '' or not(key('bibitems_hidden', $current_bibitemid))"> --> <!-- if in the bibliography there is the item with @bibitemid (and not hidden), then create link (internal to the bibitem or external) -->
			<xsl:when test="$external-destination != '' or not($bibitems_hidden/mn:bibitem[@id = $current_bibitemid])"> <!-- if in the bibliography there is the item with @bibitemid (and not hidden), then create link (internal to the bibitem or external) -->
				<fo:inline xsl:use-attribute-sets="eref-style">
					<xsl:if test="@type = 'footnote'">
						<xsl:attribute name="keep-together.within-line">always</xsl:attribute>
						<xsl:attribute name="keep-with-previous.within-line">always</xsl:attribute>
						<xsl:attribute name="vertical-align">super</xsl:attribute>
						<xsl:attribute name="font-size">80%</xsl:attribute>
					</xsl:if>

					<xsl:call-template name="refine_eref-style"/>

					<xsl:call-template name="insert_basic_link">
						<xsl:with-param name="element">
							<fo:basic-link fox:alt-text="{@citeas}">
								<xsl:if test="normalize-space(@citeas) = ''">
									<xsl:attribute name="fox:alt-text"><xsl:value-of select="."/></xsl:attribute>
								</xsl:if>
								<xsl:if test="@type = 'inline'">

									<xsl:call-template name="refine_basic_link_style"/>

								</xsl:if>

								<xsl:choose>
									<xsl:when test="$external-destination != ''"> <!-- external hyperlink -->
										<xsl:attribute name="external-destination"><xsl:value-of select="$external-destination"/></xsl:attribute>
									</xsl:when>
									<xsl:otherwise>
										<xsl:attribute name="internal-destination"><xsl:value-of select="@bibitemid"/></xsl:attribute>
									</xsl:otherwise>
								</xsl:choose>

								<xsl:apply-templates/>
							</fo:basic-link>
						</xsl:with-param>
					</xsl:call-template>

				</fo:inline>
			</xsl:when>
			<xsl:otherwise> <!-- if there is key('bibitems_hidden', $current_bibitemid) -->

				<!-- if in bibitem[@hidden='true'] there is url[@type='src'], then create hyperlink  -->
				<xsl:variable name="uri_src" select="normalize-space($bibitems_hidden/mn:bibitem[@id = $current_bibitemid]/mn:uri[@type = 'src'])"/>
				<xsl:choose>
					<xsl:when test="$uri_src != ''">
						<fo:basic-link external-destination="{$uri_src}" fox:alt-text="{$uri_src}"><xsl:apply-templates/></fo:basic-link>
					</xsl:when>
					<xsl:otherwise><fo:inline><xsl:apply-templates/></fo:inline></xsl:otherwise>
				</xsl:choose>

			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="refine_basic_link_style">
		<xsl:attribute name="color">blue</xsl:attribute>
		<xsl:attribute name="text-decoration">underline</xsl:attribute>
	</xsl:template> <!-- refine_basic_link_style -->

	<!-- ====== -->
	<!-- END eref -->
	<!-- ====== -->

	<xsl:attribute-set name="note-style">
		<xsl:attribute name="role">Note</xsl:attribute>
		<!-- <xsl:attribute name="font-size">11pt</xsl:attribute> -->
		<xsl:attribute name="margin-top">4pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="text-align">justify</xsl:attribute>
	</xsl:attribute-set> <!-- note-style -->

	<xsl:template name="refine_note-style">
	</xsl:template> <!-- refine_note-style -->

	<xsl:attribute-set name="note-block-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set> <!-- note-block-style -->

	<xsl:template name="refine_note-block-style">
	</xsl:template> <!-- refine_note-block-style -->

	<xsl:variable name="note-body-indent">10mm</xsl:variable>
	<xsl:variable name="note-body-indent-table">5mm</xsl:variable>

	<xsl:attribute-set name="note-name-style">
		<xsl:attribute name="role">Lbl</xsl:attribute>
		<!-- <xsl:attribute name="font-size">11pt</xsl:attribute> -->
		<xsl:attribute name="padding-right">2mm</xsl:attribute>
	</xsl:attribute-set> <!-- note-name-style -->

	<xsl:template name="refine_note-name-style">
	</xsl:template> <!-- refine_note-name-style -->

	<xsl:attribute-set name="table-note-name-style">
		<xsl:attribute name="padding-right">2mm</xsl:attribute>
		<!-- <xsl:attribute name="font-size">11pt</xsl:attribute> -->
	</xsl:attribute-set>

	<xsl:template name="refine_table-note-name-style">
		<xsl:if test="self::mn:note">
			<xsl:attribute name="role">Lbl</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_table-note-name-style -->

	<xsl:attribute-set name="note-p-style">
		<xsl:attribute name="role">P</xsl:attribute>
		<xsl:attribute name="margin-top">8pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">8pt</xsl:attribute>
	</xsl:attribute-set> <!-- note-p-style -->

	<xsl:template name="refine_note-p-style">
	</xsl:template>

	<xsl:attribute-set name="termnote-style">
		<xsl:attribute name="role">Note</xsl:attribute>
		<xsl:attribute name="font-size">10pt</xsl:attribute>
		<xsl:attribute name="margin-top">8pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">8pt</xsl:attribute>
		<xsl:attribute name="text-align">justify</xsl:attribute>
	</xsl:attribute-set> <!-- termnote-style -->

	<xsl:template name="refine_termnote-style">
	</xsl:template> <!-- refine_termnote-style -->

	<xsl:attribute-set name="termnote-name-style">
		<xsl:attribute name="role">Lbl</xsl:attribute>
	</xsl:attribute-set> <!-- termnote-name-style -->

	<xsl:template name="refine_termnote-name-style">
	</xsl:template>

	<xsl:attribute-set name="termnote-p-style">
		<xsl:attribute name="role">P</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_termnote-p-style">
	</xsl:template>

	<!-- ====== -->
	<!-- note      -->
	<!-- termnote -->
	<!-- ====== -->

	<xsl:template match="mn:note" name="note">

		<xsl:call-template name="setNamedDestination"/>

		<fo:block-container xsl:use-attribute-sets="note-style">
			<xsl:if test="not(parent::mn:references)">
				<xsl:copy-of select="@id"/>
			</xsl:if>

			<xsl:call-template name="setBlockSpanAll"/>

			<xsl:call-template name="refine_note-style"/>

			<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">
						<fo:block xsl:use-attribute-sets="note-block-style">

							<xsl:call-template name="refine_note-block-style"/>

							<fo:inline xsl:use-attribute-sets="note-name-style">

								<xsl:apply-templates select="mn:fmt-name/mn:tab" mode="tab"/>

								<xsl:call-template name="refine_note-name-style"/>

								<!-- if 'p' contains all text in 'add' first and last elements in first p are 'add' -->
								<!-- <xsl:if test="*[not(local-name()='name')][1][node()[normalize-space() != ''][1][local-name() = 'add'] and node()[normalize-space() != ''][last()][local-name() = 'add']]"> -->
								<xsl:if test="*[not(self::mn:fmt-name)][1][count(node()[normalize-space() != '']) = 1 and mn:add]">
									<xsl:call-template name="append_add-style"/>
								</xsl:if>

								<!-- if note contains only one element and first and last childs are `add` ace-tag, then move start ace-tag before NOTE's name-->
								<xsl:if test="count(*[not(self::mn:fmt-name)]) = 1 and *[not(self::mn:fmt-name)]/node()[last()][self::mn:add][starts-with(text(), $ace_tag)]">
									<xsl:apply-templates select="*[not(self::mn:fmt-name)]/node()[1][self::mn:add][starts-with(text(), $ace_tag)]">
										<xsl:with-param name="skip">false</xsl:with-param>
									</xsl:apply-templates>
								</xsl:if>

								<xsl:apply-templates select="mn:fmt-name"/>

							</fo:inline>

							<xsl:choose>
								<xsl:when test="parent::mn:formattedref and ancestor::mn:bibitem">
									<fo:inline role="P"><xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/></fo:inline>
								</xsl:when>
								<xsl:otherwise>
									<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
								</xsl:otherwise>
							</xsl:choose>

						</fo:block>
			</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<xsl:template match="mn:note/mn:p">
		<xsl:variable name="num"><xsl:number/></xsl:variable>
		<xsl:choose>
			<xsl:when test="$num = 1"> <!-- display first NOTE's paragraph in the same line with label NOTE -->
				<fo:inline xsl:use-attribute-sets="note-p-style">
					<xsl:call-template name="refine_note-p-style"/>
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<fo:block xsl:use-attribute-sets="note-p-style">
					<xsl:call-template name="refine_note-p-style"/>
					<xsl:apply-templates/>
				</fo:block>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:termnote">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" xsl:use-attribute-sets="termnote-style">

			<xsl:call-template name="setBlockSpanAll"/>

			<xsl:call-template name="refine_termnote-style"/>

			<fo:inline xsl:use-attribute-sets="termnote-name-style">

				<xsl:call-template name="refine_termnote-name-style"/>

				<!-- if 'p' contains all text in 'add' first and last elements in first p are 'add' -->
				<!-- <xsl:if test="*[not(local-name()='name')][1][node()[normalize-space() != ''][1][local-name() = 'add'] and node()[normalize-space() != ''][last()][local-name() = 'add']]"> -->
				<xsl:if test="*[not(self::mn:fmt-name)][1][count(node()[normalize-space() != '']) = 1 and mn:add]">
					<xsl:call-template name="append_add-style"/>
				</xsl:if>

				<xsl:apply-templates select="mn:fmt-name"/>

			</fo:inline>

			<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:note/mn:fmt-name">
		<xsl:param name="sfx"/>
		<xsl:variable name="suffix">
			<xsl:choose>
				<xsl:when test="$sfx != ''">
					<xsl:value-of select="$sfx"/>
				</xsl:when>
				<xsl:otherwise>
					<!-- https://github.com/metanorma/isodoc/issues/607 -->
					<!-- <xsl:if test="$namespace = 'ieee'">
						<xsl:text>—</xsl:text> em dash &#x2014;
					</xsl:if> -->
					<!-- <xsl:if test="$namespace = 'iho' or $namespace = 'gb' or $namespace = 'm3d' or $namespace = 'unece-rec' or $namespace = 'unece'  or $namespace = 'rsd'">
						<xsl:text>:</xsl:text>
					</xsl:if> -->
					<!-- <xsl:if test="$namespace = 'itu' or $namespace = 'nist-cswp'  or $namespace = 'nist-sp'">				
						<xsl:text> – </xsl:text> en dash &#x2013;
					</xsl:if> -->
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:if test="normalize-space() != ''">
			<xsl:apply-templates/>
			<xsl:value-of select="$suffix"/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:termnote/mn:fmt-name">
		<xsl:param name="sfx"/>
		<xsl:variable name="suffix">
			<xsl:choose>
				<xsl:when test="$sfx != ''">
					<xsl:value-of select="$sfx"/>
				</xsl:when>
				<xsl:otherwise>
					<!-- https://github.com/metanorma/isodoc/issues/607 -->
					<!-- <xsl:if test="$namespace = 'ieee'">
						<xsl:text>—</xsl:text> em dash &#x2014;
					</xsl:if> -->
					<!-- <xsl:if test="$namespace = 'gb' or $namespace = 'iso' or $namespace = 'iec' or $namespace = 'ogc' or $namespace = 'ogc-white-paper' or $namespace = 'rsd' or $namespace = 'jcgm'">
						<xsl:text>:</xsl:text>
					</xsl:if> -->
					<!-- <xsl:if test="$namespace = 'itu' or $namespace = 'nist-cswp'  or $namespace = 'nist-sp' or $namespace = 'unece-rec' or $namespace = 'unece'">				
						<xsl:text> – </xsl:text> en dash &#x2013;
					</xsl:if> -->
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:if test="normalize-space() != ''">
			<xsl:apply-templates/>
			<xsl:value-of select="$suffix"/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:termnote/mn:p">
		<xsl:variable name="num"><xsl:number/></xsl:variable>
		<xsl:choose>
			<xsl:when test="$num = 1"> <!-- first paragraph renders in the same line as titlenote name -->
				<fo:inline xsl:use-attribute-sets="termnote-p-style">
					<xsl:call-template name="refine_termnote-p-style"/>
					<xsl:apply-templates/>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<fo:block xsl:use-attribute-sets="termnote-p-style">
					<xsl:call-template name="refine_termnote-p-style"/>
					<xsl:apply-templates/>
				</fo:block>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- ====== -->
	<!-- ====== -->

	

	<xsl:template name="refine_quote-container-style">
		<xsl:if test="parent::mn:note">
			<xsl:if test="not(ancestor::mn:table)">
				<xsl:attribute name="margin-left">5mm</xsl:attribute>
			</xsl:if>
		</xsl:if>
	<?extend?>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="count_ancestor_lists" select="count(ancestor::mn:ul) + count(ancestor::mn:ol)"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="provisional_distance_between_starts_">
			<attributes xsl:use-attribute-sets="list-style">
				<xsl:call-template name="refine_list-style_provisional-distance-between-starts"/>
			</attributes>
		</xsl:variable>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="provisional_distance_between_starts__" select="substring-before(normalize-space(xalan:nodeset($provisional_distance_between_starts_)/attributes/@provisional-distance-between-starts), 'mm')"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="provisional_distance_between_starts">
			<xsl:value-of select="$provisional_distance_between_starts__"/>
			<xsl:if test="$provisional_distance_between_starts__ = ''">0</xsl:if>
		</xsl:variable>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="provisional_distance_between_starts_value" select="number(normalize-space($provisional_distance_between_starts))"/>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin_left" select="$provisional_distance_between_starts_value + 6 * $count_ancestor_lists"/>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-left"><xsl:value-of select="$margin_left"/>mm</xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:attribute name="margin-left">0mm</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="quote-style">
		<xsl:attribute name="margin-left">0mm</xsl:attribute>
		<xsl:attribute name="margin-right">0mm</xsl:attribute>
		<xsl:attribute name="font-family">Calibri</xsl:attribute>

	</xsl:attribute-set> <!-- quote-style -->

	<xsl:template name="refine_quote-style">
	</xsl:template> <!-- refine_quote-style -->

	<xsl:attribute-set name="quote-source-style">
		<xsl:attribute name="role">Caption</xsl:attribute>
		<xsl:attribute name="text-align">right</xsl:attribute>
		<xsl:attribute name="margin-right">-12mm</xsl:attribute>
	</xsl:attribute-set> <!-- quote-source-style -->

	<xsl:template name="refine_quote-source-style">
	</xsl:template>

	<xsl:attribute-set name="source-style">
	</xsl:attribute-set> <!-- source-style -->

	<xsl:template name="refine_source-style">

	</xsl:template> <!-- refine_source-style -->

	<!-- ====== -->
	<!-- quote -->
	<!-- source -->
	<!-- author  -->
	<!-- ====== -->
	<xsl:template match="mn:quote">
		<fo:block-container margin-left="0mm" role="SKIP">

			<xsl:call-template name="setBlockSpanAll"/>

			<fo:block-container xsl:use-attribute-sets="quote-container-style">
				<xsl:call-template name="refine_quote-container-style"/>

				<fo:block-container xsl:use-attribute-sets="quote-style" role="SKIP">

					<xsl:call-template name="refine_quote-style"/>

					<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">
						<fo:block role="SKIP"> <!-- BlockQuote -->
							<xsl:apply-templates select="./node()[not(self::mn:author) and         not(self::mn:fmt-source) and         not(self::mn:attribution)]"/> <!-- process all nested nodes, except author and source -->
						</fo:block>
					</fo:block-container>
				</fo:block-container>
				<xsl:if test="mn:author or mn:fmt-source or mn:attribution">
					<fo:block-container margin-left="0mm" margin-right="0mm" role="SKIP">
						<fo:block xsl:use-attribute-sets="quote-source-style">
							<xsl:call-template name="refine_quote-source-style"/>

							<!-- <Caption><P> tags, see https://github.com/metanorma/metanorma-pdfa/issues/81 -->
							<fo:block role="P">
								<!-- — ISO, ISO 7301:2011, Clause 1 -->
								<xsl:apply-templates select="mn:author"/>
								<xsl:apply-templates select="mn:fmt-source"/>
								<!-- added for https://github.com/metanorma/isodoc/issues/607 -->
								<xsl:apply-templates select="mn:attribution/mn:p/node()"/>
							</fo:block>
						</fo:block>
					</fo:block-container>
				</xsl:if>

			</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<xsl:template match="mn:fmt-source">
		<xsl:if test="../mn:author">
			<xsl:text>, </xsl:text>
		</xsl:if>
		<xsl:choose>
			<xsl:when test="not(parent::quote)">
				<fo:block xsl:use-attribute-sets="source-style">
					<xsl:call-template name="refine_source-style"/>

					<xsl:call-template name="insert_basic_link">
						<xsl:with-param name="element">
							<fo:basic-link internal-destination="{@bibitemid}" fox:alt-text="{@citeas}">
								<xsl:apply-templates/>
							</fo:basic-link>
						</xsl:with-param>
					</xsl:call-template>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="insert_basic_link">
					<xsl:with-param name="element">
						<fo:basic-link internal-destination="{@bibitemid}" fox:alt-text="{@citeas}">
							<xsl:apply-templates/>
						</fo:basic-link>
					</xsl:with-param>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:author">
		<xsl:if test="local-name(..) = 'quote'"> <!-- for old Presentation XML, https://github.com/metanorma/isodoc/issues/607 -->
			<xsl:text>— </xsl:text>
		</xsl:if>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:quote//mn:referenceFrom"/>
	<!-- ====== -->
	<!-- ====== -->

	<xsl:attribute-set name="figure-block-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_figure-block-style">
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
			<xsl:attribute name="margin-top">0pt</xsl:attribute>
			<!-- the signature graphic rides the closing block on the last page -->
			<xsl:attribute name="keep-with-previous">always</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="figure-style">
	</xsl:attribute-set>

	<xsl:template name="refine_figure-style">
	</xsl:template>

	<xsl:attribute-set name="figure-number-style">
	</xsl:attribute-set>

	<xsl:template name="refine_figure-number-style">
	</xsl:template>

	<xsl:attribute-set name="figure-name-style">
		<xsl:attribute name="role">Caption</xsl:attribute>
		<!-- <xsl:attribute name="font-size">11pt</xsl:attribute> -->
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="margin-top">2pt</xsl:attribute>
		<xsl:attribute name="space-after">6pt</xsl:attribute>
		<xsl:attribute name="keep-with-previous">always</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-weight">normal</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-style">italic</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_secondary_gray"/></xsl:attribute>
	</xsl:attribute-set> <!-- figure-name-style -->

	<xsl:template name="refine_figure-name-style">
	</xsl:template> <!-- refine_figure-name-style -->

	<xsl:attribute-set name="image-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
	</xsl:attribute-set> <!-- image-style -->

	<xsl:template name="refine_image-style">
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter and parent::mn:figure">
			<xsl:attribute name="text-align">left</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="image-graphic-style">
		<xsl:attribute name="width">100%</xsl:attribute>
		<xsl:attribute name="content-height">100%</xsl:attribute>
		<xsl:attribute name="scaling">uniform</xsl:attribute>
		<xsl:attribute name="content-height">scale-to-fit</xsl:attribute>
	</xsl:attribute-set> <!-- image-graphic-style -->

	<xsl:template name="refine_image-graphic-style">
	</xsl:template>

	<xsl:attribute-set name="figure-source-style">
	</xsl:attribute-set>

	<xsl:template name="refine_figure-source-style">
	</xsl:template>

	<xsl:attribute-set name="figure-pseudocode-p-style">
	</xsl:attribute-set>

	<xsl:template name="refine_figure-pseudocode-p-style">
	</xsl:template>

	<xsl:attribute-set name="figure-fn-number-style">
		<xsl:attribute name="padding-right">5mm</xsl:attribute>
	</xsl:attribute-set> <!-- figure-fn-number-style -->

	<xsl:template name="refine_figure-fn-number-style">
	</xsl:template>

	<xsl:attribute-set name="figure-fmt-fn-label-style">
		<xsl:attribute name="font-size">80%</xsl:attribute>
		<xsl:attribute name="vertical-align">super</xsl:attribute>
	</xsl:attribute-set> <!-- figure-fmt-fn-label-style -->

	<xsl:template name="refine_figure-fmt-fn-label-style">
	</xsl:template>

	<xsl:attribute-set name="figure-fn-body-style">
		<xsl:attribute name="text-align">justify</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_figure-fn-body-style">
		<xsl:variable name="key_iso">
		</xsl:variable>
		<xsl:if test="normalize-space($key_iso) = 'true'">
			<xsl:attribute name="margin-bottom">0</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="figure-key-name-style">
		<xsl:attribute name="text-align">left</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="keep-with-previous">always</xsl:attribute>
	</xsl:attribute-set> <!-- figure-key-name-style -->

	<xsl:template name="refine_figure-key-name-style">

	</xsl:template> <!-- refine_figure-key-name-style -->

	<!-- ============================ -->
	<!-- figure's footnotes rendering -->
	<!-- ============================ -->

	<!-- figure/fmt-footnote-container -->
	<xsl:template match="mn:figure//mn:fmt-footnote-container"/>

	<!-- TO DO: remove, now the figure fn in figure/dl/... https://github.com/metanorma/isodoc/issues/658 -->
	<xsl:template name="figure_fn_display">

		<xsl:variable name="references">
			<xsl:for-each select="./mn:fmt-footnote-container/mn:fmt-fn-body">
				<xsl:variable name="curr_id" select="@id"/>
				<!-- <curr_id><xsl:value-of select="$curr_id"/></curr_id>
				<curr><xsl:copy-of select="."/></curr>
				<ancestor><xsl:copy-of select="ancestor::mn:figure[.//mn:name[.//mn:fn]]"/></ancestor> -->
				<xsl:choose>
					<!-- skip figure/name/fn -->
					<xsl:when test="ancestor::mn:figure[.//mn:fmt-name[.//mn:fn[@target = $curr_id]]]"><!-- skip --></xsl:when>
					<xsl:otherwise>
						<xsl:element name="figure" namespace="{$namespace_full}">
							<xsl:element name="fmt-footnote-container" namespace="{$namespace_full}">
								<xsl:copy-of select="."/>
							</xsl:element>
						</xsl:element>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:for-each>
		</xsl:variable>
		<!-- <references><xsl:copy-of select="$references"/></references> -->

		<xsl:if test="xalan:nodeset($references)//mn:fmt-fn-body">

			<xsl:variable name="key_iso">
			</xsl:variable>

			<fo:block>
				<!-- current hierarchy is 'figure' element -->
				<xsl:variable name="following_dl_colwidths">
					<xsl:if test="mn:dl"><!-- if there is a 'dl', then set the same columns width as for 'dl' -->
						<xsl:variable name="simple-table">
							<!-- <xsl:variable name="doc_ns">
								<xsl:if test="$namespace = 'bipm'">bipm</xsl:if>
							</xsl:variable>
							<xsl:variable name="ns">
								<xsl:choose>
									<xsl:when test="normalize-space($doc_ns)  != ''">
										<xsl:value-of select="normalize-space($doc_ns)"/>
									</xsl:when>
									<xsl:otherwise>
										<xsl:value-of select="substring-before(name(/*), '-')"/>
									</xsl:otherwise>
								</xsl:choose>
							</xsl:variable> -->

							<xsl:for-each select="mn:dl[1]">
								<mn:tbody>
									<xsl:apply-templates mode="dl"/>
								</mn:tbody>
							</xsl:for-each>
						</xsl:variable>

						<xsl:call-template name="calculate-column-widths">
							<xsl:with-param name="cols-count" select="2"/>
							<xsl:with-param name="table" select="$simple-table"/>
						</xsl:call-template>

					</xsl:if>
				</xsl:variable>

				<xsl:variable name="maxlength_dt">
					<xsl:for-each select="mn:dl[1]">
						<xsl:call-template name="getMaxLength_dt"/>
					</xsl:for-each>
				</xsl:variable>

				<fo:table width="95%" table-layout="fixed">
					<xsl:if test="normalize-space($key_iso) = 'true'">
						<xsl:attribute name="font-size">10pt</xsl:attribute>
					</xsl:if>
					<xsl:choose>
						<!-- if there 'dl', then set same columns width -->
						<xsl:when test="xalan:nodeset($following_dl_colwidths)//column">
							<xsl:call-template name="setColumnWidth_dl">
								<xsl:with-param name="colwidths" select="$following_dl_colwidths"/>
								<xsl:with-param name="maxlength_dt" select="$maxlength_dt"/>
							</xsl:call-template>
						</xsl:when>
						<xsl:otherwise>
							<fo:table-column column-width="5%"/>
							<fo:table-column column-width="95%"/>
						</xsl:otherwise>
					</xsl:choose>
					<fo:table-body>
						<!-- <xsl:for-each select="xalan:nodeset($references)//fn"> -->
						<xsl:for-each select="xalan:nodeset($references)//mn:fmt-fn-body">

							<xsl:variable name="reference" select="@reference"/>
							<!-- <xsl:if test="not(preceding-sibling::*[@reference = $reference])"> --> <!-- only unique reference puts in note-->
								<fo:table-row>
									<fo:table-cell>
										<fo:block>
											<fo:inline id="{@id}" xsl:use-attribute-sets="figure-fmt-fn-label-style">
												<!-- <xsl:attribute name="padding-right">0mm</xsl:attribute> -->
												<!-- <xsl:value-of select="@reference"/> -->
												<xsl:value-of select="normalize-space(.//mn:fmt-fn-label)"/>
											</fo:inline>

										</fo:block>
									</fo:table-cell>
									<fo:table-cell>
										<fo:block xsl:use-attribute-sets="figure-fn-body-style">
											<xsl:call-template name="refine_figure-fn-body-style"/>

											<!-- <xsl:copy-of select="./node()"/> -->
											<xsl:apply-templates/>
										</fo:block>
									</fo:table-cell>
								</fo:table-row>
							<!-- </xsl:if> -->
						</xsl:for-each>
					</fo:table-body>
				</fo:table>
			</fo:block>
		</xsl:if>
	</xsl:template> <!-- figure_fn_display -->

	<xsl:template match="mn:figure//mn:fmt-fn-body//mn:fmt-fn-label"> <!-- mn:fmt-footnote-container/ -->
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<fo:inline xsl:use-attribute-sets="figure-fn-number-style" role="SKIP">
				<xsl:call-template name="refine_figure-fn-number-style"/>
				<xsl:attribute name="padding-right">0mm</xsl:attribute>

				<!-- tab is padding-right -->
				<xsl:apply-templates select=".//mn:tab">
					<xsl:with-param name="process">true</xsl:with-param>
				</xsl:apply-templates>

				<xsl:apply-templates/>

			</fo:inline>
		</xsl:if>
	</xsl:template> <!--  figure//fmt-fn-body//fmt-fn-label -->

	<xsl:template match="mn:figure//mn:fmt-fn-body//mn:fmt-fn-label//mn:tab" priority="5">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">

		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:figure//mn:fmt-fn-body//mn:fmt-fn-label//mn:sup" priority="5">
		<fo:inline xsl:use-attribute-sets="figure-fmt-fn-label-style" role="SKIP">
			<xsl:call-template name="refine_figure-fmt-fn-label-style"/>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<!-- added for https://github.com/metanorma/isodoc/issues/607 -->
	<!-- figure's footnote label -->
	<!-- figure/dl[@key = 'true']/dt/p/sup -->
	<xsl:template match="mn:figure/mn:dl[@key = 'true']/mn:dt/     mn:p[count(node()[normalize-space() != '']) = 1]/mn:sup |     mn:figure/mn:key/mn:dl/mn:dt/     mn:p[count(node()[normalize-space() != '']) = 1]/mn:sup" priority="3">
		<xsl:variable name="key_iso">
		</xsl:variable>
		<xsl:if test="normalize-space($key_iso) = 'true'">
			<xsl:attribute name="font-size">10pt</xsl:attribute>
		</xsl:if>
		<fo:inline xsl:use-attribute-sets="figure-fn-number-style figure-fmt-fn-label-style"> <!-- id="{@id}"  -->
			<xsl:call-template name="refine_figure-fn-number-style"/>
			<!-- <xsl:value-of select="@reference"/> -->
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<!-- ============================ -->
	<!-- END: figure's footnotes rendering -->
	<!-- ============================ -->

	<!-- caption for figure key and another caption, https://github.com/metanorma/isodoc/issues/607 -->
	<xsl:template match="mn:figure/mn:p[@keep-with-next = 'true' and mn:strong] | mn:figure/mn:key/mn:name" priority="3">
		<fo:block xsl:use-attribute-sets="figure-key-name-style">
			<xsl:call-template name="refine_figure-key-name-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- ====== -->
	<!-- figure    -->
	<!-- image    -->
	<!-- ====== -->

	<!-- show figure's name 'before' or 'after' image -->
	<xsl:variable name="figure-name-position"><xsl:text>after</xsl:text>
	</xsl:variable>

	<xsl:template match="mn:figure" name="figure">
		<xsl:variable name="isAdded" select="@added"/>
		<xsl:variable name="isDeleted" select="@deleted"/>
		<xsl:call-template name="setNamedDestination"/>
		<fo:block-container id="{@id}" xsl:use-attribute-sets="figure-block-style">
			<xsl:call-template name="refine_figure-block-style"/>

			<xsl:call-template name="setTrackChangesStyles">
				<xsl:with-param name="isAdded" select="$isAdded"/>
				<xsl:with-param name="isDeleted" select="$isDeleted"/>
			</xsl:call-template>

			<xsl:if test="$figure-name-position = 'before'"> <!-- show figure's name BEFORE image -->
				<xsl:apply-templates select="mn:fmt-name"/>
			</xsl:if>

			<!-- Example: Dimensions in millimeters -->
			<xsl:apply-templates select="mn:note[@type = 'units']"/>

			<xsl:variable name="show_figure_key_in_block_container">true
			</xsl:variable>

			<fo:block xsl:use-attribute-sets="figure-style" role="SKIP">

				<xsl:call-template name="refine_figure-style"/>

				<xsl:for-each select="mn:fmt-name"> <!-- set context -->
					<xsl:call-template name="setIDforNamedDestination"/>
				</xsl:for-each>

				<xsl:apply-templates select="node()[not(self::mn:fmt-name) and not(self::mn:note and @type = 'units')]"/>
			</fo:block>

			<xsl:if test="normalize-space($show_figure_key_in_block_container) = 'true'">
				<xsl:call-template name="showFigureKey"/>
			</xsl:if>

			<!-- <xsl:choose>
				<xsl:when test="$namespace = 'bsi' or $namespace = 'pas' or $namespace = 'rsd'"></xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates select="mn:fmt-name" /> --> <!-- show figure's name AFTER image -->
				<!-- </xsl:otherwise>
			</xsl:choose> -->
			<xsl:if test="$figure-name-position = 'after'">
				<xsl:apply-templates select="mn:fmt-name"/> <!-- show figure's name AFTER image -->
			</xsl:if>

		</fo:block-container>
	</xsl:template>

	<xsl:template name="showFigureKey">
		<xsl:for-each select="*[(self::mn:note and not(@type = 'units')) or self::mn:example]">
			<xsl:choose>
				<xsl:when test="self::mn:note">
					<xsl:call-template name="note"/>
				</xsl:when>
				<xsl:when test="self::mn:example">
					<xsl:call-template name="example"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates select="."/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:for-each>
		<!-- TO DO: remove, now the figure fn in figure/dl/... https://github.com/metanorma/isodoc/issues/658 -->
		<xsl:call-template name="figure_fn_display"/>
	</xsl:template>

	<xsl:template match="mn:figure[@class = 'pseudocode']">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}">
			<fo:block role="SKIP">
				<xsl:for-each select="mn:fmt-name"> <!-- set context -->
					<xsl:call-template name="setIDforNamedDestination"/>
				</xsl:for-each>
				<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
			</fo:block>
		</fo:block>
		<xsl:apply-templates select="mn:fmt-name"/>
	</xsl:template>

	<xsl:template match="mn:figure[@class = 'pseudocode']//mn:p">
		<fo:block xsl:use-attribute-sets="figure-pseudocode-p-style">
			<xsl:call-template name="refine_figure-pseudocode-p-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- SOURCE: ... -->
	<!-- figure/source -->
	<xsl:template match="mn:figure/mn:fmt-source" priority="2">
		<xsl:call-template name="termsource"/>
	</xsl:template>

	<xsl:template match="mn:image">
		<xsl:param name="indent">0</xsl:param>
		<xsl:param name="logo_width"/>
		<xsl:variable name="isAdded" select="../@added"/>
		<xsl:variable name="isDeleted" select="../@deleted"/>
		<xsl:choose>
			<xsl:when test="ancestor::mn:fmt-title or not(parent::mn:figure) or parent::mn:p"> <!-- inline image ( 'image:path' in adoc, with one colon after image) -->
				<fo:inline padding-left="1mm" padding-right="1mm">
					<xsl:if test="not(parent::mn:figure) or parent::mn:p">
						<xsl:attribute name="padding-left">0mm</xsl:attribute>
						<xsl:attribute name="padding-right">0mm</xsl:attribute>
					</xsl:if>
					<xsl:variable name="src">
						<xsl:call-template name="image_src"/>
					</xsl:variable>

					<xsl:variable name="scale">
						<xsl:call-template name="getImageScale">
							<xsl:with-param name="indent" select="$indent"/>
						</xsl:call-template>
					</xsl:variable>

					<!-- debug scale='<xsl:value-of select="$scale"/>', indent='<xsl:value-of select="$indent"/>' -->

					<fo:external-graphic src="{$src}" vertical-align="middle" fox:placement="Inline">
						<xsl:call-template name="addAltText"/>

						<xsl:if test="parent::mn:logo"> <!-- publisher's logo -->
							<xsl:attribute name="scaling">uniform</xsl:attribute>
							<xsl:choose>
								<xsl:when test="@width and not(@height)">
									<xsl:attribute name="width">100%</xsl:attribute>
									<xsl:attribute name="content-height">100%</xsl:attribute>
								</xsl:when>
								<xsl:when test="@height and not(@width)">
									<xsl:attribute name="height">100%</xsl:attribute>
									<xsl:attribute name="content-height"><xsl:value-of select="@height"/></xsl:attribute>
								</xsl:when>
								<xsl:when test="not(@width) and not(@height)">
									<xsl:attribute name="content-height">100%</xsl:attribute>
								</xsl:when>
							</xsl:choose>

							<xsl:if test="normalize-space($logo_width) != ''">
								<xsl:attribute name="width"><xsl:value-of select="$logo_width"/></xsl:attribute>
							</xsl:if>
							<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
							<xsl:attribute name="vertical-align">top</xsl:attribute>
						</xsl:if>

						<xsl:variable name="width">
							<xsl:call-template name="setImageWidth"/>
						</xsl:variable>
						<xsl:if test="$width != ''">
							<xsl:attribute name="width"><xsl:value-of select="$width"/></xsl:attribute>
						</xsl:if>
						<xsl:variable name="height">
							<xsl:call-template name="setImageHeight"/>
						</xsl:variable>
						<xsl:if test="$height != ''">
							<xsl:attribute name="height"><xsl:value-of select="$height"/></xsl:attribute>
						</xsl:if>

						<xsl:if test="$width = '' and $height = ''">
							<xsl:if test="number($scale) &lt; 100">
								<xsl:attribute name="content-width"><xsl:value-of select="number($scale)"/>%</xsl:attribute>
								<!-- <xsl:attribute name="content-width">scale-to-fit</xsl:attribute>
								<xsl:attribute name="content-height">100%</xsl:attribute>
								<xsl:attribute name="width">100%</xsl:attribute>
								<xsl:attribute name="scaling">uniform</xsl:attribute> -->
							</xsl:if>
						</xsl:if>

					</fo:external-graphic>

				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<fo:block xsl:use-attribute-sets="image-style">

					<xsl:call-template name="refine_image-style"/>

					<xsl:variable name="src">
						<xsl:call-template name="image_src"/>
					</xsl:variable>

					<xsl:choose>
						<xsl:when test="$isDeleted = 'true'">
							<!-- enclose in svg -->
							<fo:instream-foreign-object fox:placement="Block">
								<xsl:attribute name="width">100%</xsl:attribute>
								<xsl:attribute name="content-height">100%</xsl:attribute>
								<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
								<xsl:attribute name="scaling">uniform</xsl:attribute>
								<xsl:call-template name="addAltText"/>

								<xsl:apply-templates select="." mode="cross_image"/>

							</fo:instream-foreign-object>
						</xsl:when>
						<xsl:otherwise>
							<!-- <fo:block>debug block image:
							<xsl:variable name="scale">
								<xsl:call-template name="getImageScale">
									<xsl:with-param name="indent" select="$indent"/>
								</xsl:call-template>
							</xsl:variable>
							<xsl:value-of select="concat('scale=', $scale,', indent=', $indent)"/>
							</fo:block> -->

							<fo:external-graphic src="{$src}" fox:placement="Block">
								<xsl:call-template name="addAltText"/>

								<xsl:choose>
									<!-- default -->
									<xsl:when test="((@width = 'auto' or @width = 'text-width' or @width = 'full-page-width' or @width = 'narrow') and @height = 'auto') or            (normalize-space(@width) = '' and normalize-space(@height) = '') ">
										<!-- add attribute for automatic scaling -->
										<xsl:variable name="image-graphic-style_attributes">
											<attributes xsl:use-attribute-sets="image-graphic-style"/>
										</xsl:variable>
										<xsl:copy-of select="xalan:nodeset($image-graphic-style_attributes)/attributes/@*"/>

										<xsl:call-template name="refine_image-graphic-style"/>

										<xsl:if test="not(@mimetype = 'image/svg+xml') and not(ancestor::mn:table)">
											<xsl:variable name="scale">
												<xsl:call-template name="getImageScale">
													<xsl:with-param name="indent" select="$indent"/>
												</xsl:call-template>
											</xsl:variable>

											<xsl:variable name="scaleRatio">1
											</xsl:variable>

											<xsl:if test="number($scale) &lt; 100">
												<xsl:attribute name="content-width"><xsl:value-of select="number($scale) * number($scaleRatio)"/>%</xsl:attribute>
											</xsl:if>
										</xsl:if>

									</xsl:when> <!-- default -->
									<xsl:otherwise>

										<xsl:variable name="width_height_">
											<attributes>
												<xsl:call-template name="setImageWidthHeight"/>
											</attributes>
										</xsl:variable>
										<xsl:variable name="width_height" select="xalan:nodeset($width_height_)"/>

										<xsl:copy-of select="$width_height/attributes/@*"/>

										<xsl:if test="$width_height/attributes/@content-width != '' and             $width_height/attributes/@content-height != ''">
											<xsl:attribute name="scaling">non-uniform</xsl:attribute>
										</xsl:if>

									</xsl:otherwise>
								</xsl:choose>

								<!-- 
								<xsl:if test="not(@mimetype = 'image/svg+xml') and (../mn:name or parent::mn:figure[@unnumbered = 'true']) and not(ancestor::mn:table)">
								-->

							</fo:external-graphic>
						</xsl:otherwise>
					</xsl:choose>

				</fo:block>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="addAltText">
		<xsl:param name="name">Image</xsl:param>
		<xsl:variable name="alt-text">
			<xsl:choose>
				<xsl:when test="self::mn:image and normalize-space(@alt) != ''">
					<xsl:value-of select="@alt"/>
				</xsl:when>
				<xsl:when test="normalize-space(../@alt) != ''">
					<xsl:value-of select="../@alt"/>
				</xsl:when>
				<xsl:when test="normalize-space(../mn:fmt-name) != ''">
					<xsl:value-of select="../mn:fmt-name"/>
				</xsl:when>
				<xsl:otherwise><xsl:value-of select="$name"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:attribute name="fox:alt-text"><xsl:value-of select="$alt-text"/></xsl:attribute>
	</xsl:template>

	<xsl:template name="setImageWidth">
		<xsl:if test="@width != '' and @width != 'auto' and @width != 'text-width' and @width != 'full-page-width' and @width != 'narrow'">
			<xsl:value-of select="@width"/>
		</xsl:if>
	</xsl:template>
	<xsl:template name="setImageHeight">
		<xsl:if test="@height != '' and @height != 'auto'">
			<xsl:value-of select="@height"/>
		</xsl:if>
	</xsl:template>
	<xsl:template name="setImageWidthHeight">
		<xsl:variable name="width">
			<xsl:call-template name="setImageWidth"/>
		</xsl:variable>
		<xsl:if test="$width != ''">
			<xsl:attribute name="content-width">
				<xsl:value-of select="$width"/>
			</xsl:attribute>
		</xsl:if>
		<xsl:variable name="height">
			<xsl:call-template name="setImageHeight"/>
		</xsl:variable>
		<xsl:if test="$height != ''">
			<xsl:attribute name="content-height">
				<xsl:value-of select="$height"/>
			</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template name="getImageSrc">
		<xsl:choose>
			<xsl:when test="not(starts-with(@src, 'data:'))">
				<xsl:call-template name="getImageSrcExternal"/>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="@src"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getImageSrcExternal">
		<xsl:choose>
			<xsl:when test="@extracted = 'true'"> <!-- added in mn2pdf v1.97 -->
				<xsl:value-of select="@src"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="src_with_basepath" select="concat($basepath, @src)"/>
				<xsl:variable name="file_exists" select="normalize-space(java:exists(java:java.io.File.new($src_with_basepath)))"/>
				<xsl:variable name="src_with_mn2pdfpath" select="concat($mn2pdfpath, @src)"/>
				<xsl:variable name="file_exists_in_mn2pdf_path" select="normalize-space(java:exists(java:java.io.File.new($src_with_mn2pdfpath)))"/>
				<xsl:choose>
					<xsl:when test="$file_exists = 'true'">
						<xsl:value-of select="java:org.metanorma.fop.Util.getURIFromPath($src_with_basepath)"/>
					</xsl:when>
					<xsl:when test="$file_exists_in_mn2pdf_path = 'true'">
						<!-- <xsl:value-of select="$src_with_mn2pdfpath"/> -->
						<xsl:value-of select="java:org.metanorma.fop.Util.getURIFromPath($src_with_mn2pdfpath)"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:value-of select="@src"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getImageScale">
		<xsl:param name="indent"/>
		<xsl:variable name="indent_left">
			<xsl:choose>
				<xsl:when test="$indent != ''"><xsl:value-of select="$indent"/></xsl:when>
				<xsl:otherwise>0</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="img_src">
			<xsl:call-template name="getImageSrc"/>
		</xsl:variable>

		<xsl:variable name="image_width_effective">
			<xsl:value-of select="$width_effective - number($indent_left)"/>
		</xsl:variable>
		<xsl:variable name="image_height_effective" select="$height_effective - number($indent_left)"/>
		<!-- <xsl:message>width_effective=<xsl:value-of select="$width_effective"/></xsl:message>
		<xsl:message>indent_left=<xsl:value-of select="$indent_left"/></xsl:message>
		<xsl:message>image_width_effective=<xsl:value-of select="$image_width_effective"/></xsl:message> --> <!--  for <xsl:value-of select="ancestor::mn:p[1]/@id"/> -->
		<xsl:variable name="scale">
			<xsl:value-of select="java:org.metanorma.fop.utils.ImageUtils.getImageScale($img_src, $image_width_effective, $height_effective)"/>
		</xsl:variable>
		<!-- <xsl:message>scale=<xsl:value-of select="$scale"/></xsl:message> -->
		<xsl:value-of select="$scale"/>
	</xsl:template>

	<xsl:template name="image_src">
		<xsl:choose>
			<xsl:when test="@mimetype = 'image/svg+xml' and $images/images/image[@id = current()/@id]">
				<xsl:value-of select="$images/images/image[@id = current()/@id]/@src"/>
			</xsl:when>
			<!-- in WebP format, then convert image into PNG -->
			<xsl:when test="starts-with(@src, 'data:image/webp')">
				<xsl:variable name="src_png" select="java:org.metanorma.fop.utils.ImageUtils.convertWebPtoPNG(@src)"/>
				<xsl:value-of select="$src_png"/>
			</xsl:when>
			<xsl:when test="not(starts-with(@src, 'data:')) and        (java:endsWith(java:java.lang.String.new(@src), '.webp') or       java:endsWith(java:java.lang.String.new(@src), '.WEBP'))">
				<xsl:variable name="src_png" select="java:org.metanorma.fop.utils.ImageUtils.convertWebPtoPNG(@src)"/>
				<xsl:value-of select="concat('url(file:///',$basepath, $src_png, ')')"/>
			</xsl:when>
			<xsl:when test="not(starts-with(@src, 'data:'))">
				<xsl:variable name="src_external"><xsl:call-template name="getImageSrcExternal"/></xsl:variable>
				<xsl:variable name="file_protocol"><xsl:if test="not(starts-with($src_external, 'http:')) and not(starts-with($src_external, 'https:')) and not(starts-with($src_external, 'www.'))">file:///</xsl:if></xsl:variable>
				<xsl:value-of select="concat('url(', $file_protocol, $src_external, ')')"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="@src"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:image" mode="cross_image">
		<xsl:choose>
			<xsl:when test="@mimetype = 'image/svg+xml' and $images/images/image[@id = current()/@id]">
				<xsl:variable name="src">
					<xsl:value-of select="$images/images/image[@id = current()/@id]/@src"/>
				</xsl:variable>
				<xsl:variable name="width" select="document($src)/@width"/>
				<xsl:variable name="height" select="document($src)/@height"/>
				<svg xmlns="http://www.w3.org/2000/svg" xml:space="preserve" style="enable-background:new 0 0 595.28 841.89;" height="{$height}" width="{$width}" viewBox="0 0 {$width} {$height}" y="0px" x="0px" id="Layer_1" version="1.1">
					<image xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="{$src}" style="overflow:visible;"/>
				</svg>
			</xsl:when>
			<xsl:when test="not(starts-with(@src, 'data:'))">
				<xsl:variable name="src_external"><xsl:call-template name="getImageSrcExternal"/></xsl:variable>
				<xsl:variable name="src" select="concat('url(file:///', $src_external, ')')"/>
				<xsl:variable name="file" select="java:java.io.File.new(@src)"/>
				<xsl:variable name="bufferedImage" select="java:javax.imageio.ImageIO.read($file)"/>
				<xsl:variable name="width" select="java:getWidth($bufferedImage)"/>
				<xsl:variable name="height" select="java:getHeight($bufferedImage)"/>
				<svg xmlns="http://www.w3.org/2000/svg" xml:space="preserve" style="enable-background:new 0 0 595.28 841.89;" height="{$height}" width="{$width}" viewBox="0 0 {$width} {$height}" y="0px" x="0px" id="Layer_1" version="1.1">
					<image xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="{$src}" style="overflow:visible;"/>
				</svg>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="base64String" select="substring-after(@src, 'base64,')"/>
				<xsl:variable name="decoder" select="java:java.util.Base64.getDecoder()"/>
				<xsl:variable name="fileContent" select="java:decode($decoder, $base64String)"/>
				<xsl:variable name="bis" select="java:java.io.ByteArrayInputStream.new($fileContent)"/>
				<xsl:variable name="bufferedImage" select="java:javax.imageio.ImageIO.read($bis)"/>
				<xsl:variable name="width" select="java:getWidth($bufferedImage)"/>
				<xsl:variable name="height" select="java:getHeight($bufferedImage)"/>
				<svg xmlns="http://www.w3.org/2000/svg" xml:space="preserve" style="enable-background:new 0 0 595.28 841.89;" height="{$height}" width="{$width}" viewBox="0 0 {$width} {$height}" y="0px" x="0px" id="Layer_1" version="1.1">
					<image xmlns:xlink="http://www.w3.org/1999/xlink" xlink:href="{@src}" height="{$height}" width="{$width}" style="overflow:visible;"/>
					<xsl:call-template name="svg_cross">
						<xsl:with-param name="width" select="$width"/>
						<xsl:with-param name="height" select="$height"/>
					</xsl:call-template>
				</svg>
			</xsl:otherwise>
		</xsl:choose>

	</xsl:template>

	<xsl:template name="svg_cross">
		<xsl:param name="width"/>
		<xsl:param name="height"/>
		<line xmlns="http://www.w3.org/2000/svg" x1="0" y1="0" x2="{$width}" y2="{$height}" style="stroke: rgb(255, 0, 0); stroke-width:4px; "/>
		<line xmlns="http://www.w3.org/2000/svg" x1="0" y1="{$height}" x2="{$width}" y2="0" style="stroke: rgb(255, 0, 0); stroke-width:4px; "/>
	</xsl:template>

	<!-- =================== -->
	<!-- SVG images processing -->
	<!-- =================== -->
	<xsl:variable name="figure_name_height_">14
	</xsl:variable>
	<xsl:variable name="figure_name_height" select="number(normalize-space($figure_name_height_))"/>
	<xsl:variable name="width_effective" select="$pageWidth - $marginLeftRight1 - $marginLeftRight2"/><!-- paper width minus margins -->
	<xsl:variable name="height_effective" select="$pageHeight - $marginTop - $marginBottom - $figure_name_height"/><!-- paper height minus margins and title height -->
	<xsl:variable name="image_dpi" select="96"/>
	<xsl:variable name="width_effective_px" select="$width_effective div 25.4 * $image_dpi"/>
	<xsl:variable name="height_effective_px" select="$height_effective div 25.4 * $image_dpi"/>

	<xsl:template match="mn:figure[not(mn:image) and *[local-name() = 'svg']]/mn:fmt-name/mn:bookmark" priority="2"/>
	<xsl:template match="mn:figure[not(mn:image)]/*[local-name() = 'svg']" priority="2" name="image_svg">
		<xsl:param name="name"/>
		<xsl:param name="inline_image">false</xsl:param>

		<xsl:variable name="svg_content">
			<xsl:apply-templates select="." mode="svg_update"/>
		</xsl:variable>
		<!-- <svg_content><xsl:copy-of select="$svg_content"/></svg_content> -->

		<xsl:variable name="alt-text">
			<xsl:choose>
				<xsl:when test="normalize-space(../@alt) != ''">
					<xsl:value-of select="../@alt"/>
				</xsl:when>
				<xsl:when test="normalize-space(../mn:fmt-name) != ''">
					<xsl:value-of select="../mn:fmt-name"/>
				</xsl:when>
				<xsl:when test="normalize-space($name) != ''">
					<xsl:value-of select="$name"/>
				</xsl:when>
				<xsl:otherwise>Figure</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="isPrecedingTitle" select="normalize-space(ancestor::mn:figure/preceding-sibling::*[1][self::mn:fmt-title] and 1 = 1)"/>

		<xsl:choose>
			<xsl:when test=".//*[local-name() = 'a'][*[local-name() = 'rect'] or *[local-name() = 'polygon'] or *[local-name() = 'circle'] or *[local-name() = 'ellipse']]">
				<fo:block>
					<xsl:variable name="width" select="@width"/>
					<xsl:variable name="height" select="@height"/>

					<xsl:variable name="scale_x">
						<xsl:choose>
							<xsl:when test="$width &gt; $width_effective_px">
								<xsl:value-of select="$width_effective_px div $width"/>
							</xsl:when>
							<xsl:otherwise>1</xsl:otherwise>
						</xsl:choose>
					</xsl:variable>

					<xsl:variable name="scale_y">
						<xsl:choose>
							<xsl:when test="$height * $scale_x &gt; $height_effective_px">
								<xsl:value-of select="$height_effective_px div ($height * $scale_x)"/>
							</xsl:when>
							<xsl:otherwise>1</xsl:otherwise>
						</xsl:choose>
					</xsl:variable>

					<xsl:variable name="scale">
						<xsl:choose>
							<xsl:when test="$scale_y != 1">
								<xsl:value-of select="$scale_x * $scale_y"/>
							</xsl:when>
							<xsl:otherwise>
								<xsl:value-of select="$scale_x"/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:variable>

					<xsl:variable name="width_scale" select="round($width * $scale)"/>
					<xsl:variable name="height_scale" select="round($height * $scale)"/>

					<fo:table table-layout="fixed" width="100%">
						<fo:table-column column-width="proportional-column-width(1)"/>
						<fo:table-column column-width="{$width_scale}px"/>
						<fo:table-column column-width="proportional-column-width(1)"/>
						<fo:table-body>
							<fo:table-row>
								<fo:table-cell column-number="2">
									<fo:block>
										<fo:block-container width="{$width_scale}px" height="{$height_scale}px">
											<xsl:if test="../mn:fmt-name/mn:bookmark">
												<fo:block line-height="0" font-size="0">
													<xsl:for-each select="../mn:fmt-name/mn:bookmark">
														<xsl:call-template name="bookmark"/>
													</xsl:for-each>
												</fo:block>
											</xsl:if>
											<fo:block text-depth="0" line-height="0" font-size="0">

												<fo:instream-foreign-object fox:alt-text="{$alt-text}" fox:placement="Block">
													<xsl:attribute name="width">100%</xsl:attribute>
													<xsl:attribute name="content-height">100%</xsl:attribute>
													<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
													<xsl:attribute name="scaling">uniform</xsl:attribute>

													<xsl:apply-templates select="xalan:nodeset($svg_content)" mode="svg_remove_a"/>
												</fo:instream-foreign-object>
											</fo:block>

											<xsl:apply-templates select=".//*[local-name() = 'a'][*[local-name() = 'rect'] or *[local-name() = 'polygon'] or *[local-name() = 'circle'] or *[local-name() = 'ellipse']]" mode="svg_imagemap_links">
												<xsl:with-param name="scale" select="$scale"/>
											</xsl:apply-templates>
										</fo:block-container>
									</fo:block>
								</fo:table-cell>
							</fo:table-row>
						</fo:table-body>
					</fo:table>
				</fo:block>

			</xsl:when>
			<xsl:otherwise>

				<xsl:variable name="image_class" select="ancestor::mn:image/@class"/>
				<xsl:variable name="ancestor_table_cell" select="normalize-space(ancestor::*[local-name() = 'td'] or ancestor::*[local-name() = 'th'])"/>

				<xsl:variable name="element">
					<xsl:choose>
						<xsl:when test="ancestor::*[local-name() = 'tr'] and $isGenerateTableIF = 'true'">
							<fo:inline xsl:use-attribute-sets="image-style" text-align="left"/>
						</xsl:when>
						<xsl:when test="not(ancestor::mn:figure) or ancestor::mn:fmt-name">
							<fo:inline xsl:use-attribute-sets="image-style" text-align="left"/>
						</xsl:when>
						<xsl:otherwise>
							<fo:block xsl:use-attribute-sets="image-style">
								<xsl:if test="ancestor::mn:dt">
									<xsl:attribute name="text-align">left</xsl:attribute>
								</xsl:if>
							</fo:block>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>

				<xsl:for-each select="xalan:nodeset($element)/*">
					<xsl:copy>
						<xsl:copy-of select="@*"/>
					<!-- <fo:block xsl:use-attribute-sets="image-style"> -->
						<fo:instream-foreign-object fox:alt-text="{$alt-text}" fox:placement="Block">

							<xsl:choose>
								<xsl:when test="$image_class = 'corrigenda-tag'">
									<xsl:attribute name="fox:alt-text">CorrigendaTag</xsl:attribute>
									<xsl:attribute name="baseline-shift">-10%</xsl:attribute>
									<xsl:if test="$ancestor_table_cell = 'true'">
										<xsl:attribute name="baseline-shift">-25%</xsl:attribute>
									</xsl:if>
									<xsl:attribute name="height">3.5mm</xsl:attribute>
								</xsl:when>
								<xsl:otherwise>
									<xsl:if test="$isGenerateTableIF = 'false' and normalize-space($inline_image) = 'false'">
										<xsl:attribute name="width">100%</xsl:attribute>
									</xsl:if>
									<xsl:attribute name="content-height">100%</xsl:attribute>
								</xsl:otherwise>
							</xsl:choose>

							<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
							<xsl:variable name="svg_width_" select="xalan:nodeset($svg_content)/*/@width"/>
							<xsl:variable name="svg_width" select="number(translate($svg_width_, 'px', ''))"/>
							<xsl:variable name="svg_height_" select="xalan:nodeset($svg_content)/*/@height"/>
							<xsl:variable name="svg_height" select="number(translate($svg_height_, 'px', ''))"/>

							<!-- Example: -->
							<!-- effective height 297 - 27.4 - 13 =  256.6 -->
							<!-- effective width 210 - 12.5 - 25 = 172.5 -->
							<!-- effective height / width = 1.48, 1.4 - with title -->

							<xsl:variable name="scale_x">
								<xsl:choose>
									<xsl:when test="$svg_width &gt; $width_effective_px">
										<xsl:value-of select="$width_effective_px div $svg_width"/>
									</xsl:when>
									<xsl:otherwise>1</xsl:otherwise>
								</xsl:choose>
							</xsl:variable>
							<xsl:variable name="scale_y">
								<xsl:choose>
									<xsl:when test="$svg_height * $scale_x &gt; $height_effective_px">
										<xsl:variable name="height_effective_px_">
											<xsl:choose>
												<!-- title is 'keep-with-next' with following figure -->
												<xsl:when test="$isPrecedingTitle = 'true'"><xsl:value-of select="$height_effective_px - 80"/></xsl:when>
												<xsl:otherwise><xsl:value-of select="$height_effective_px"/></xsl:otherwise>
											</xsl:choose>
										</xsl:variable>
										<xsl:value-of select="$height_effective_px_ div ($svg_height * $scale_x)"/>
									</xsl:when>
									<xsl:otherwise>1</xsl:otherwise>
								</xsl:choose>
							</xsl:variable>

							 <!-- for images with big height -->
							<!-- <xsl:if test="$svg_height &gt; ($svg_width * 1.4)">
								<xsl:variable name="width" select="(($svg_width * 1.4) div $svg_height) * 100"/>
								<xsl:attribute name="width"><xsl:value-of select="$width"/>%</xsl:attribute>
							</xsl:if> -->
							<xsl:attribute name="scaling">uniform</xsl:attribute>

							<xsl:if test="$scale_y != 1">
								<xsl:attribute name="content-height"><xsl:value-of select="round($scale_x * $scale_y * 100)"/>%</xsl:attribute>
							</xsl:if>

							<xsl:if test="self::fo:inline">
								<xsl:attribute name="fox:placement">Inline</xsl:attribute>
							</xsl:if>

							<xsl:copy-of select="$svg_content"/>

							<!-- <debug>
								<svg_width><xsl:value-of select="$svg_width"/></svg_width>
								<width_effective_px><xsl:value-of select="$width_effective_px"/></width_effective_px>
								<scale_x><xsl:value-of select="$scale_x"/></scale_x>
								<svg_height><xsl:value-of select="$svg_height"/></svg_height>
								<height_effective_px><xsl:value-of select="$height_effective_px"/></height_effective_px>
								<isPrecedingTitle><xsl:value-of select="$isPrecedingTitle"/></isPrecedingTitle>
								<scale_y><xsl:value-of select="$scale_y"/></scale_y>
							</debug> -->

						</fo:instream-foreign-object>
					<!-- </fo:block> -->
					</xsl:copy>
				</xsl:for-each>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- ============== -->
	<!-- svg_update     -->
	<!-- ============== -->
	<xsl:template match="@*|node()" mode="svg_update">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="svg_update"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name() = 'image']/@href" mode="svg_update">
		<xsl:attribute name="href" namespace="http://www.w3.org/1999/xlink">
			<xsl:value-of select="."/>
		</xsl:attribute>
	</xsl:template>

	<xsl:variable name="regex_starts_with_digit">^[0-9].*</xsl:variable>

	<xsl:template match="*[local-name() = 'svg'][not(@width and @height)]" mode="svg_update">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="svg_update"/>
			<xsl:variable name="viewbox_">
				<xsl:call-template name="split">
					<xsl:with-param name="pText" select="@viewBox"/>
					<xsl:with-param name="sep" select="' '"/>
				</xsl:call-template>
			</xsl:variable>
			<xsl:variable name="viewbox" select="xalan:nodeset($viewbox_)"/>
			<xsl:variable name="width" select="normalize-space($viewbox//mnx:item[3])"/>
			<xsl:variable name="height" select="normalize-space($viewbox//mnx:item[4])"/>

			<xsl:variable name="parent_image_width" select="normalize-space(ancestor::*[1][self::mn:image]/@width)"/>
			<xsl:variable name="parent_image_height" select="normalize-space(ancestor::*[1][self::mn:image]/@height)"/>

			<xsl:attribute name="width">
				<xsl:choose>
					<!-- width is non 'auto', 'text-width', 'full-page-width' or 'narrow' -->
					<xsl:when test="$parent_image_width != '' and normalize-space(java:matches(java:java.lang.String.new($parent_image_width), $regex_starts_with_digit)) = 'true'"><xsl:value-of select="$parent_image_width"/></xsl:when>
					<xsl:when test="$width != ''">
						<xsl:value-of select="round($width)"/>
					</xsl:when>
					<xsl:otherwise>400</xsl:otherwise> <!-- default width -->
				</xsl:choose>
			</xsl:attribute>
			<xsl:attribute name="height">
				<xsl:choose>
					<!-- height non 'auto', 'text-width', 'full-page-width' or 'narrow' -->
					<xsl:when test="$parent_image_height != '' and normalize-space(java:matches(java:java.lang.String.new($parent_image_height), $regex_starts_with_digit)) = 'true'"><xsl:value-of select="$parent_image_height"/></xsl:when>
					<xsl:when test="$height != ''">
						<xsl:value-of select="round($height)"/>
					</xsl:when>
					<xsl:otherwise>400</xsl:otherwise> <!-- default height -->
				</xsl:choose>
			</xsl:attribute>

			<xsl:apply-templates mode="svg_update"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name() = 'svg']/@width" mode="svg_update">
		<!-- image[@width]/svg -->
		<xsl:variable name="parent_image_width" select="normalize-space(ancestor::*[2][self::mn:image]/@width)"/>
		<xsl:attribute name="width">
			<xsl:choose>
				<xsl:when test="$parent_image_width != '' and normalize-space(java:matches(java:java.lang.String.new($parent_image_width), $regex_starts_with_digit)) = 'true'"><xsl:value-of select="$parent_image_width"/></xsl:when>
				<xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:template>

	<xsl:template match="*[local-name() = 'svg']/@height" mode="svg_update">
		<!-- image[@height]/svg -->
		<xsl:variable name="parent_image_height" select="normalize-space(ancestor::*[2][self::mn:image]/@height)"/>
		<xsl:attribute name="height">
			<xsl:choose>
				<xsl:when test="$parent_image_height != '' and normalize-space(java:matches(java:java.lang.String.new($parent_image_height), $regex_starts_with_digit)) = 'true'"><xsl:value-of select="$parent_image_height"/></xsl:when>
				<xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:template>

	<!-- regex for 'display: inline-block;' -->
	<xsl:variable name="regex_svg_style_notsupported">display(\s|\h)*:(\s|\h)*inline-block(\s|\h)*;</xsl:variable>
	<xsl:template match="*[local-name() = 'svg']//*[local-name() = 'style']/text()" mode="svg_update">
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.), $regex_svg_style_notsupported, '')"/>
	</xsl:template>

	<!-- replace
			stroke="rgba(r, g, b, alpha)" to 
			stroke="rgb(r,g,b)" stroke-opacity="alpha", and
			fill="rgba(r, g, b, alpha)" to 
			fill="rgb(r,g,b)" fill-opacity="alpha" -->
	<xsl:template match="@*[local-name() = 'stroke' or local-name() = 'fill'][starts-with(normalize-space(.), 'rgba')]" mode="svg_update">
		<xsl:variable name="components_">
			<xsl:call-template name="split">
				<xsl:with-param name="pText" select="substring-before(substring-after(., '('), ')')"/>
				<xsl:with-param name="sep" select="','"/>
			</xsl:call-template>
		</xsl:variable>
		<xsl:variable name="components" select="xalan:nodeset($components_)"/>
		<xsl:variable name="att_name" select="local-name()"/>
		<xsl:attribute name="{$att_name}"><xsl:value-of select="concat('rgb(', $components/mnx:item[1], ',', $components/mnx:item[2], ',', $components/mnx:item[3], ')')"/></xsl:attribute>
		<xsl:attribute name="{$att_name}-opacity"><xsl:value-of select="$components/mnx:item[4]"/></xsl:attribute>
	</xsl:template>

	<xsl:template match="*[local-name() = 'text' or local-name() = 'g']/@font-family[. = 'sans-serif']" mode="svg_update">
		<xsl:attribute name="font-family">Arial
		</xsl:attribute>
	</xsl:template>
	<xsl:template match="*[local-name() = 'text' or local-name() = 'g']/@font-family[. = 'serif']" mode="svg_update">
		<xsl:attribute name="font-family">Times New Roman</xsl:attribute>
	</xsl:template>
	<xsl:template match="*[local-name() = 'text' or local-name() = 'g']/@font-family[. = 'monospace']" mode="svg_update">
		<xsl:attribute name="font-family">Courier New</xsl:attribute>
	</xsl:template>

	<!-- ============== -->
	<!-- END: svg_update -->
	<!-- ============== -->

	<!-- image with svg and emf -->
	<xsl:template match="mn:figure/mn:image[*[local-name() = 'svg']]" priority="3">
		<xsl:variable name="name" select="ancestor::mn:figure/mn:fmt-name"/>
		<xsl:for-each select="*[local-name() = 'svg']">
			<xsl:call-template name="image_svg">
				<xsl:with-param name="name" select="$name"/>
			</xsl:call-template>
		</xsl:for-each>
	</xsl:template>

	<!-- For the structures like: <dt><image src="" mimetype="image/svg+xml" height="" width=""><svg xmlns="http://www.w3.org/2000/svg" ... -->
	<!-- Note: count(ancestor::*) = 0 for image in mnx:figures/mnx:figure/fmt-name, when fmt-name is context/root node in template insertListOf_Item -->
	<xsl:template match="*[not(self::mn:figure)]/mn:image[*[local-name() = 'svg']] | mn:image[count(ancestor::*) = 0][*[local-name() = 'svg']]" priority="3">
		<xsl:for-each select="*[local-name() = 'svg']">
			<xsl:call-template name="image_svg">
				<xsl:with-param name="inline_image" select="not(ancestor::mn:bibdata)"/>
			</xsl:call-template>
		</xsl:for-each>
	</xsl:template>

	<!-- <p id="."><image id="" src="..." mimetype="image/svg+xml" height="auto" width="auto"/></p> -->
	<xsl:template match="mn:figure/mn:image[@mimetype = 'image/svg+xml' and @src[not(starts-with(., 'data:image/'))]] |    *[not(self::mn:figure)]/mn:image[@mimetype = 'image/svg+xml' and @src[not(starts-with(., 'data:image/'))] and count(node()) = 0]" priority="2">
		<xsl:variable name="src"><xsl:call-template name="getImageSrcExternal"/></xsl:variable>
		<xsl:variable name="svg_content" select="document($src)"/>
		<xsl:variable name="name" select="ancestor::mn:figure/mn:fmt-name"/>
		<xsl:for-each select="xalan:nodeset($svg_content)/*"> <!-- node() -->
			<xsl:call-template name="image_svg">
				<xsl:with-param name="name" select="$name"/>
			</xsl:call-template>
		</xsl:for-each>
	</xsl:template>

	<xsl:template match="@*|node()" mode="svg_remove_a">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="svg_remove_a"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name() = 'a']" mode="svg_remove_a">
		<xsl:apply-templates mode="svg_remove_a"/>
	</xsl:template>

	<xsl:template match="*[local-name() = 'a']" mode="svg_imagemap_links">
		<xsl:param name="scale"/>
		<xsl:variable name="dest">
			<xsl:choose>
				<xsl:when test="starts-with(@href, '#')">
					<xsl:value-of select="substring-after(@href, '#')"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="@href"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:for-each select="./*[local-name() = 'rect']">
			<xsl:call-template name="insertSVGMapLink">
				<xsl:with-param name="left" select="floor(@x * $scale)"/>
				<xsl:with-param name="top" select="floor(@y * $scale)"/>
				<xsl:with-param name="width" select="floor(@width * $scale)"/>
				<xsl:with-param name="height" select="floor(@height * $scale)"/>
				<xsl:with-param name="dest" select="$dest"/>
			</xsl:call-template>
		</xsl:for-each>

		<xsl:for-each select="./*[local-name() = 'polygon']">
			<xsl:variable name="points">
				<xsl:call-template name="split">
					<xsl:with-param name="pText" select="@points"/>
				</xsl:call-template>
			</xsl:variable>
			<xsl:variable name="x_coords">
				<xsl:for-each select="xalan:nodeset($points)//mnx:item[position() mod 2 = 1]">
					<xsl:sort select="." data-type="number"/>
					<x><xsl:value-of select="."/></x>
				</xsl:for-each>
			</xsl:variable>
			<xsl:variable name="y_coords">
				<xsl:for-each select="xalan:nodeset($points)//mnx:item[position() mod 2 = 0]">
					<xsl:sort select="." data-type="number"/>
					<y><xsl:value-of select="."/></y>
				</xsl:for-each>
			</xsl:variable>
			<xsl:variable name="x" select="xalan:nodeset($x_coords)//x[1]"/>
			<xsl:variable name="y" select="xalan:nodeset($y_coords)//y[1]"/>
			<xsl:variable name="width" select="xalan:nodeset($x_coords)//x[last()] - $x"/>
			<xsl:variable name="height" select="xalan:nodeset($y_coords)//y[last()] - $y"/>
			<xsl:call-template name="insertSVGMapLink">
				<xsl:with-param name="left" select="floor($x * $scale)"/>
				<xsl:with-param name="top" select="floor($y * $scale)"/>
				<xsl:with-param name="width" select="floor($width * $scale)"/>
				<xsl:with-param name="height" select="floor($height * $scale)"/>
				<xsl:with-param name="dest" select="$dest"/>
			</xsl:call-template>
		</xsl:for-each>

		<xsl:for-each select="./*[local-name() = 'circle']">
			<xsl:call-template name="insertSVGMapLink">
				<xsl:with-param name="left" select="floor((@cx - @r) * $scale)"/>
				<xsl:with-param name="top" select="floor((@cy - @r) * $scale)"/>
				<xsl:with-param name="width" select="floor(@r * 2 * $scale)"/>
				<xsl:with-param name="height" select="floor(@r * 2 * $scale)"/>
				<xsl:with-param name="dest" select="$dest"/>
			</xsl:call-template>
		</xsl:for-each>
		<xsl:for-each select="./*[local-name() = 'ellipse']">
			<xsl:call-template name="insertSVGMapLink">
				<xsl:with-param name="left" select="floor((@cx - @rx) * $scale)"/>
				<xsl:with-param name="top" select="floor((@cy - @ry) * $scale)"/>
				<xsl:with-param name="width" select="floor(@rx * 2 * $scale)"/>
				<xsl:with-param name="height" select="floor(@ry * 2 * $scale)"/>
				<xsl:with-param name="dest" select="$dest"/>
			</xsl:call-template>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="insertSVGMapLink">
		<xsl:param name="left"/>
		<xsl:param name="top"/>
		<xsl:param name="width"/>
		<xsl:param name="height"/>
		<xsl:param name="dest"/>
		<fo:block-container position="absolute" left="{$left}px" top="{$top}px" width="{$width}px" height="{$height}px">
		 <fo:block font-size="1pt">
			<xsl:call-template name="insert_basic_link">
				<xsl:with-param name="element">
					<fo:basic-link internal-destination="{$dest}" fox:alt-text="svg link">
						<fo:inline-container inline-progression-dimension="100%">
							<fo:block-container height="{$height - 1}px" width="100%">
								<!-- DEBUG <xsl:if test="local-name()='polygon'">
									<xsl:attribute name="background-color">magenta</xsl:attribute>
								</xsl:if> -->
							<fo:block> </fo:block></fo:block-container>
						</fo:inline-container>
					</fo:basic-link>
				</xsl:with-param>
			</xsl:call-template>
		 </fo:block>
	  </fo:block-container>
	</xsl:template>
	<!-- =================== -->
	<!-- End SVG images processing -->
	<!-- =================== -->

	<!-- ignore emf processing (Apache FOP doesn't support EMF) -->
	<xsl:template match="mn:emf"/>

	<!-- figure/name -->
	<xsl:template match="mn:figure/mn:fmt-name |         mn:image/mn:fmt-name">
		<xsl:if test="normalize-space() != ''">
			<fo:block xsl:use-attribute-sets="figure-name-style">
				<xsl:call-template name="refine_figure-name-style"/>

				<!-- <Caption><P> tags, see https://github.com/metanorma/metanorma-pdfa/issues/81 -->
				<fo:block role="P">
					<xsl:apply-templates/>
				</fo:block>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<!-- figure/fn -->
	<xsl:template match="mn:figure[not(@class = 'pseudocode')]/mn:fn" priority="2"/>
	<!-- figure/note -->
	<xsl:template match="mn:figure[not(@class = 'pseudocode')]/mn:note" priority="2"/>
	<!-- figure/example -->
	<xsl:template match="mn:figure[not(@class = 'pseudocode')]/mn:example" priority="2"/>

	<!-- figure/note[@type = 'units'] -->
	<!-- image/note[@type = 'units'] -->
	<xsl:template match="mn:figure/mn:note[@type = 'units'] |         mn:image/mn:note[@type = 'units']" priority="2">
		<fo:block text-align="right" keep-with-next="always">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- Formula's styles -->
	<xsl:attribute-set name="formula-style">
		<xsl:attribute name="role">P</xsl:attribute>
		<xsl:attribute name="margin-top">6pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set> <!-- formula-style -->

	<xsl:template name="refine_formula-style">
	</xsl:template>

	<xsl:attribute-set name="formula-stem-block-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
	</xsl:attribute-set> <!-- formula-stem-block-style -->

	<xsl:template name="refine_formula-stem-block-style">
	</xsl:template> <!-- refine_formula-stem-block-style -->

	<xsl:attribute-set name="formula-stem-number-style">
		<xsl:attribute name="role">Span</xsl:attribute>
		<xsl:attribute name="text-align">right</xsl:attribute>
	</xsl:attribute-set> <!-- formula-stem-number-style -->
	<!-- End Formula's styles -->

	<xsl:template name="refine_formula-stem-number-style">
	</xsl:template>

	<xsl:attribute-set name="mathml-style">
		<xsl:attribute name="role">Formula</xsl:attribute>
		<xsl:attribute name="font-family">STIX Two Math</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_mathml-style">
	</xsl:template>

	<xsl:attribute-set name="mathml-instream-foreign-object-style">
		<xsl:attribute name="fox:alt-text">Math</xsl:attribute>
		<xsl:attribute name="fox:actual-text">Math</xsl:attribute>
		<xsl:attribute name="fox:placement">Inline</xsl:attribute>
	</xsl:attribute-set> <!-- mathml-instream-foreign-object-style -->

	<xsl:template name="refine_mathml-instream-foreign-object-style">
		<xsl:if test="ancestor::mn:formula">
			<xsl:attribute name="fox:placement">Block</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_mathml-instream-foreign-object-style -->

	<!-- ====== -->
	<!-- formula  -->
	<!-- ====== -->
	<xsl:template match="mn:formula" name="formula">
		<fo:block-container margin-left="0mm" role="SKIP">
			<xsl:if test="parent::mn:note">
				<xsl:attribute name="margin-left">
					<xsl:choose>
						<xsl:when test="not(ancestor::mn:table)"><xsl:value-of select="$note-body-indent"/></xsl:when>
						<xsl:otherwise><xsl:value-of select="$note-body-indent-table"/></xsl:otherwise>
					</xsl:choose>
				</xsl:attribute>
			</xsl:if>
			<fo:block-container margin-left="0mm" role="SKIP">
				<xsl:call-template name="setNamedDestination"/>
				<fo:block id="{@id}" role="SKIP">
					<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/> <!-- formula's number will be process in 'stem' template -->
				</fo:block>
			</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<xsl:template match="mn:formula/mn:dt/mn:fmt-stem">
		<fo:inline>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:fmt-admitted/mn:fmt-stem">
		<fo:inline>
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:formula/mn:fmt-name"> <!-- show in 'stem' template -->
		<!-- https://github.com/metanorma/isodoc/issues/607 
		<xsl:if test="normalize-space() != ''">
			<xsl:text>(</xsl:text><xsl:apply-templates /><xsl:text>)</xsl:text>
		</xsl:if> -->
		<xsl:apply-templates/>
	</xsl:template>

	<!-- stem inside formula with name (with formula's number) -->
	<xsl:template match="mn:formula[mn:fmt-name]/mn:fmt-stem">
		<fo:block xsl:use-attribute-sets="formula-style">

			<xsl:call-template name="refine_formula-style"/>

			<fo:table table-layout="fixed" width="100%" role="SKIP">
				<fo:table-column column-width="95%"/>
				<fo:table-column column-width="5%"/>
				<fo:table-body role="SKIP">
					<fo:table-row role="SKIP">
						<fo:table-cell display-align="center" role="SKIP">
							<fo:block xsl:use-attribute-sets="formula-stem-block-style">

								<xsl:call-template name="refine_formula-stem-block-style"/>

								<xsl:apply-templates/>
							</fo:block>
						</fo:table-cell>
						<fo:table-cell display-align="center" role="SKIP">

							<fo:block xsl:use-attribute-sets="formula-stem-number-style">

								<xsl:for-each select="../mn:fmt-name">
									<xsl:call-template name="setIDforNamedDestination"/>
								</xsl:for-each>

								<xsl:call-template name="refine_formula-stem-number-style"/>

								<xsl:apply-templates select="../mn:fmt-name"/>
							</fo:block>
						</fo:table-cell>
					</fo:table-row>
				</fo:table-body>
			</fo:table>
		</fo:block>
	</xsl:template>

	<!-- stem inside formula without name (without formula's number) -->
	<xsl:template match="mn:formula[not(mn:fmt-name)]/mn:fmt-stem">
		<fo:block xsl:use-attribute-sets="formula-style">
			<fo:block xsl:use-attribute-sets="formula-stem-block-style">
				<xsl:apply-templates/>
			</fo:block>
		</fo:block>
	</xsl:template>

	<!-- ====== -->
	<!-- ====== -->

	<!-- ignore 'p' with 'where' in formula, before 'dl' -->
	<xsl:template match="mn:formula/*[self::mn:p and @keep-with-next = 'true' and following-sibling::*[1][self::mn:dl or self::mn:key]]"/>

	<!-- ======================================= -->
	<!-- math -->
	<!-- ======================================= -->
	<xsl:template match="mn:stem[following-sibling::*[1][self::mn:fmt-stem]]"/> <!-- for tablesonly.xml generated by mn2pdf -->

	<xsl:template match="mathml:math">
		<xsl:variable name="isAdded" select="@added"/>
		<xsl:variable name="isDeleted" select="@deleted"/>

		<fo:inline xsl:use-attribute-sets="mathml-style">

			<!-- DEBUG -->
			<!-- <xsl:copy-of select="ancestor::mn:stem/@font-family"/> -->

			<xsl:call-template name="refine_mathml-style"/>

			<xsl:if test="$isGenerateTableIF = 'true' and ancestor::*[local-name() = 'td' or local-name() = 'th' or local-name() = 'dl'] and not(following-sibling::node()[not(self::comment())][normalize-space() != ''])"> <!-- math in table cell, and math is last element -->
				<!-- <xsl:attribute name="padding-right">1mm</xsl:attribute> -->
			</xsl:if>

			<xsl:call-template name="setTrackChangesStyles">
				<xsl:with-param name="isAdded" select="$isAdded"/>
				<xsl:with-param name="isDeleted" select="$isDeleted"/>
			</xsl:call-template>

			<xsl:if test="$add_math_as_text = 'true'">
				<!-- insert helper tag -->
				<!-- set unique font-size (fiction) -->
				<xsl:variable name="font-size_sfx"><xsl:number level="any"/></xsl:variable>
				<fo:inline color="white" font-size="1.{$font-size_sfx}pt" font-style="normal" font-weight="normal"><xsl:value-of select="$zero_width_space"/></fo:inline> <!-- zero width space -->
			</xsl:if>

			<xsl:variable name="mathml_content">
				<xsl:apply-templates select="." mode="mathml_actual_text"/>
			</xsl:variable>
			<xsl:call-template name="mathml_instream_object">
				<xsl:with-param name="mathml_content" select="$mathml_content"/>
			</xsl:call-template>

		</fo:inline>
	</xsl:template>

	<xsl:template name="getMathml_comment_text">
		<xsl:variable name="comment_text_following" select="following-sibling::node()[1][self::comment()]"/>
		<xsl:variable name="comment_text_">
			<xsl:choose>
				<xsl:when test="normalize-space($comment_text_following) != ''">
					<xsl:value-of select="$comment_text_following"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="normalize-space(translate(.,' ⁢','  '))"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="comment_text_2" select="java:org.metanorma.fop.Util.unescape($comment_text_)"/>
		<xsl:variable name="comment_text" select="java:trim(java:java.lang.String.new($comment_text_2))"/>
		<xsl:value-of select="$comment_text"/>
	</xsl:template>

	<xsl:template match="mn:asciimath">
		<xsl:param name="process" select="'false'"/>
		<xsl:if test="$process = 'true'">
			<xsl:apply-templates/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:latexmath"/>

	<xsl:template name="getMathml_asciimath_text">
		<xsl:variable name="asciimath" select="../mn:asciimath"/>
		<xsl:variable name="latexmath">
		</xsl:variable>
		<xsl:variable name="asciimath_text_following">
			<xsl:choose>
				<xsl:when test="normalize-space($latexmath) != ''">
					<xsl:value-of select="$latexmath"/>
				</xsl:when>
				<xsl:when test="normalize-space($asciimath) != ''">
					<xsl:value-of select="$asciimath"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="following-sibling::node()[1][self::comment()]"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="asciimath_text_">
			<xsl:choose>
				<xsl:when test="normalize-space($asciimath_text_following) != ''">
					<xsl:value-of select="$asciimath_text_following"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="normalize-space(translate(.,' ⁢','  '))"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="asciimath_text_2" select="java:org.metanorma.fop.Util.unescape($asciimath_text_)"/>
		<xsl:variable name="asciimath_text" select="java:trim(java:java.lang.String.new($asciimath_text_2))"/>
		<xsl:value-of select="$asciimath_text"/>
	</xsl:template>

	<xsl:template name="mathml_instream_object">
		<xsl:param name="asciimath_text"/>
		<xsl:param name="mathml_content"/>

		<xsl:variable name="asciimath_text_">
			<xsl:choose>
				<xsl:when test="normalize-space($asciimath_text) != ''"><xsl:value-of select="$asciimath_text"/></xsl:when>
				<!-- <xsl:otherwise><xsl:call-template name="getMathml_comment_text"/></xsl:otherwise> -->
				<xsl:otherwise><xsl:call-template name="getMathml_asciimath_text"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="mathml">
			<xsl:apply-templates select="." mode="mathml"/>
		</xsl:variable>

		<fo:instream-foreign-object xsl:use-attribute-sets="mathml-instream-foreign-object-style">

			<xsl:call-template name="refine_mathml-instream-foreign-object-style"/>

			<xsl:if test="$isGenerateTableIF = 'false'">
				<!-- put MathML in Actual Text -->
				<!-- DEBUG: mathml_content=<xsl:value-of select="$mathml_content"/> -->
				<xsl:attribute name="fox:actual-text">
					<xsl:value-of select="$mathml_content"/>
				</xsl:attribute>

				<!-- <xsl:if test="$add_math_as_text = 'true'"> -->
				<xsl:if test="normalize-space($asciimath_text_) != ''">
				<!-- put Mathin Alternate Text -->
					<xsl:attribute name="fox:alt-text">
						<xsl:value-of select="$asciimath_text_"/>
					</xsl:attribute>
				</xsl:if>
				<!-- </xsl:if> -->
			</xsl:if>

			<xsl:copy-of select="xalan:nodeset($mathml)"/>

		</fo:instream-foreign-object>
	</xsl:template>

	<xsl:template match="mathml:*" mode="mathml_actual_text">
		<!-- <xsl:text>a+b</xsl:text> -->
		<xsl:text>&lt;</xsl:text>
		<xsl:value-of select="local-name()"/>
		<xsl:if test="local-name() = 'math'">
			<xsl:text> xmlns="http://www.w3.org/1998/Math/MathML"</xsl:text>
		</xsl:if>
		<xsl:for-each select="@*">
			<xsl:text> </xsl:text>
			<xsl:value-of select="local-name()"/>
			<xsl:text>="</xsl:text>
			<xsl:value-of select="."/>
			<xsl:text>"</xsl:text>
		</xsl:for-each>
		<xsl:text>&gt;</xsl:text>
		<xsl:apply-templates mode="mathml_actual_text"/>
		<xsl:text>&lt;/</xsl:text>
		<xsl:value-of select="local-name()"/>
		<xsl:text>&gt;</xsl:text>
	</xsl:template>

	<xsl:template match="text()" mode="mathml_actual_text">
		<xsl:value-of select="normalize-space()"/>
	</xsl:template>

	<xsl:template match="@*|node()" mode="mathml">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="mathml"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mathml:mtext" mode="mathml">
		<xsl:copy>
			<!-- replace start and end spaces to non-break space -->
			<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),'(^ )|( $)',' ')"/>
		</xsl:copy>
	</xsl:template>

	<!-- <xsl:template match="mathml:mi[. = ',' and not(following-sibling::*[1][local-name() = 'mtext' and text() = '&#xa0;'])]" mode="mathml">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="mathml"/>
		</xsl:copy>
		<xsl:choose>
			if in msub, then don't add space
			<xsl:when test="ancestor::mathml:mrow[parent::mathml:msub and preceding-sibling::*[1][self::mathml:mrow]]"></xsl:when>
			if next char in digit,  don't add space
			<xsl:when test="translate(substring(following-sibling::*[1]/text(),1,1),'0123456789','') = ''"></xsl:when>
			<xsl:otherwise>
				<mathml:mspace width="0.5ex"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> -->

	<xsl:template match="mathml:math/*[local-name()='unit']" mode="mathml"/>
	<xsl:template match="mathml:math/*[local-name()='prefix']" mode="mathml"/>
	<xsl:template match="mathml:math/*[local-name()='dimension']" mode="mathml"/>
	<xsl:template match="mathml:math/*[local-name()='quantity']" mode="mathml"/>

	<!-- patch: slash in the mtd wrong rendering -->
	<xsl:template match="mathml:mtd/mathml:mo/text()[. = '/']" mode="mathml">
		<xsl:value-of select="."/><xsl:value-of select="$zero_width_space"/>
	</xsl:template>

	<!-- special case for:
		<math xmlns="http://www.w3.org/1998/Math/MathML">
			<mstyle displaystyle="true">
				<msup>
					<mi color="#00000000">C</mi>
					<mtext>R</mtext>
				</msup>
				<msubsup>
					<mtext>C</mtext>
					<mi>n</mi>
					<mi>k</mi>
				</msubsup>
			</mstyle>
		</math>
	-->
	<xsl:template match="mathml:msup/mathml:mi[. = '‌' or . = ''][not(preceding-sibling::*)][following-sibling::mathml:mtext]" mode="mathml">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:variable name="next_mtext" select="ancestor::mathml:msup/following-sibling::*[1][self::mathml:msubsup or self::mathml:msub or self::mathml:msup]/mathml:mtext"/>
			<xsl:if test="string-length($next_mtext) != ''">
				<xsl:attribute name="color">#00000000</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates/>
			<xsl:value-of select="$next_mtext"/>
		</xsl:copy>
	</xsl:template>

	<!-- special case for:
				<msup>
					<mtext/>
					<mn>1</mn>
				</msup>
		convert to (add mspace after mtext and enclose them into mrow):
			<msup>
				<mrow>
					<mtext/>
					<mspace height="1.47ex"/>
				</mrow>
				<mn>1</mn>
			</msup>
	-->
	<xsl:template match="mathml:msup/mathml:mtext[not(preceding-sibling::*)]" mode="mathml">
		<mathml:mrow>
			<xsl:copy-of select="."/>
			<mathml:mspace height="1.47ex"/>
		</mathml:mrow>
	</xsl:template>

	<!-- add space around vertical line -->
	<xsl:template match="mathml:mo[normalize-space(text()) = '|']" mode="mathml">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="mathml"/>
			<xsl:if test="not(@lspace)">
				<xsl:attribute name="lspace">0.2em</xsl:attribute>
			</xsl:if>
			<xsl:if test="not(@rspace) and not(following-sibling::*[1][self::mathml:mo and normalize-space(text()) = '|'])">
				<xsl:attribute name="rspace">0.2em</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates mode="mathml"/>
		</xsl:copy>
	</xsl:template>

	<!-- decrease fontsize for 'Circled Times' char -->
	<xsl:template match="mathml:mo[normalize-space(text()) = '⊗']" mode="mathml">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="mathml"/>
			<xsl:if test="not(@fontsize)">
				<xsl:attribute name="fontsize">55%</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates mode="mathml"/>
		</xsl:copy>
	</xsl:template>

	<!-- increase space before '(' -->
	<xsl:template match="mathml:mo[normalize-space(text()) = '(']" mode="mathml">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="mathml"/>
			<xsl:if test="(preceding-sibling::* and not(preceding-sibling::*[1][self::mathml:mo])) or (../preceding-sibling::* and not(../preceding-sibling::*[1][self::mathml:mo]))">
				<xsl:if test="not(@lspace)">
					<xsl:attribute name="lspace">0.4em</xsl:attribute>
					<xsl:choose>
						<xsl:when test="preceding-sibling::*[1][self::mathml:mi or self::mathml:mstyle]">
							<xsl:attribute name="lspace">0.2em</xsl:attribute>
						</xsl:when>
						<xsl:when test="../preceding-sibling::*[1][self::mathml:mi or self::mathml:mstyle]">
							<xsl:attribute name="lspace">0.2em</xsl:attribute>
						</xsl:when>
					</xsl:choose>
				</xsl:if>
			</xsl:if>
			<xsl:apply-templates mode="mathml"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="@*|node()" mode="mathml_linebreak">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="mathml_linebreak"/>
		</xsl:copy>
	</xsl:template>

	<!-- split math into two math -->
	<xsl:template match="mathml:mo[@linebreak] | mathml:mspace[@linebreak]" mode="mathml_linebreak">
		<xsl:variable name="math_elements_tree_">
			<xsl:for-each select="ancestor::*[ancestor-or-self::mathml:math]">
				<element pos="{position()}">
					<xsl:copy-of select="@*[local-name() != 'id']"/>
					<xsl:value-of select="name()"/>
				</element>
			</xsl:for-each>
		</xsl:variable>

		<xsl:variable name="math_elements_tree" select="xalan:nodeset($math_elements_tree_)"/>

		<xsl:call-template name="insertClosingElements">
			<xsl:with-param name="tree" select="$math_elements_tree"/>
		</xsl:call-template>

		<xsl:element name="br" namespace="{$namespace_full}"/>

		<xsl:call-template name="insertOpeningElements">
			<xsl:with-param name="tree" select="$math_elements_tree"/>
			<xsl:with-param name="xmlns">http://www.w3.org/1998/Math/MathML</xsl:with-param>
			<xsl:with-param name="add_continue">false</xsl:with-param>
		</xsl:call-template>

	</xsl:template>

	<!-- Examples: 
		<stem type="AsciiMath">x = 1</stem> 
		<stem type="AsciiMath"><asciimath>x = 1</asciimath></stem>
		<stem type="AsciiMath"><asciimath>x = 1</asciimath><latexmath>x = 1</latexmath></stem>
	-->
	<xsl:template match="mn:fmt-stem[@type = 'AsciiMath'][count(*) = 0]/text() | mn:fmt-stem[@type = 'AsciiMath'][mn:asciimath]" priority="3">
		<fo:inline xsl:use-attribute-sets="mathml-style">

			<xsl:call-template name="refine_mathml-style"/>

			<xsl:choose>
				<xsl:when test="self::text()"><xsl:value-of select="."/></xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates>
						<xsl:with-param name="process">true</xsl:with-param>
					</xsl:apply-templates>
				</xsl:otherwise>
			</xsl:choose>

		</fo:inline>
	</xsl:template>

	<!-- remove whitespace from PDF structure tree (https://github.com/metanorma/mn-native-pdf/issues/1071) -->
	<xsl:template match="mn:fmt-stem/mn:semx/text()[normalize-space() = ''] |    mn:fmt-stem/text()[normalize-space() = ''] |    text()[preceding-sibling::*[1][self::mn:fmt-stem]][following-sibling::*[1][self::mn:bookmark]][normalize-space() = '']" priority="3"/>

	<!-- ======================================= -->
	<!-- END: math -->
	<!-- ======================================= -->

	<xsl:attribute-set name="list-style">
		<xsl:attribute name="provisional-distance-between-starts">6mm</xsl:attribute>
	</xsl:attribute-set> <!-- list-style -->

	<xsl:template name="refine_list-style">
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_legacy and self::mn:ol">
			<xsl:attribute name="margin-left">6.35mm</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="($iala_guide_family or $iala_is_recommendation) and self::mn:ul">
			<xsl:attribute name="provisional-distance-between-starts">7mm</xsl:attribute>
			<xsl:if test="not(ancestor::mn:ol)">
				<xsl:attribute name="margin-left">6.35mm</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_recommendation and     ancestor::mn:clause[mn:fmt-title[normalize-space(.) = 'The Council']]">
			<xsl:attribute name="provisional-distance-between-starts">9.5mm</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="following-sibling::*[1][self::mn:p]">
			<xsl:attribute name="space-after">12pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:attribute name="margin-left">6mm</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_manual and ancestor::mn:clause/mn:fmt-title[normalize-space() = 'Abstract']">
			<xsl:attribute name="margin-left">12mm</xsl:attribute>
			<xsl:attribute name="space-after">6pt</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_list-style -->

	<xsl:attribute-set name="list-name-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="font-weight">normal</xsl:attribute>
	</xsl:attribute-set> <!-- list-name-style -->

	<xsl:template name="refine_list-name-style">
	</xsl:template>

	<xsl:attribute-set name="list-item-style">
		<xsl:attribute name="margin-bottom">3pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_list-item-style">
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_guide_family and parent::mn:ol">
			<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="($iala_guide_family or $iala_is_recommendation) and parent::mn:ul">
			<xsl:if test="not(preceding-sibling::mn:li)">
				<xsl:attribute name="margin-top">7pt</xsl:attribute>
			</xsl:if>
			<xsl:attribute name="margin-bottom">7pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:table">
			<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:clause[mn:fmt-title[normalize-space(.) = 'The Council']][$iala_is_recommendation]">
			<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_legacy and parent::mn:ol">
			<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter and parent::mn:ul">
			<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
			<!-- the printed page break falls inside the closing membership
					list: bind its last two items so the list splits after its
					first item, as printed -->
			<xsl:if test="count(following-sibling::mn:li) &lt;= 1">
				<xsl:attribute name="keep-with-previous">always</xsl:attribute>
			</xsl:if>
		</xsl:if>
	</xsl:template> <!-- refine_list-item-style -->

	<xsl:attribute-set name="list-item-label-style">
		<xsl:attribute name="line-height">115%</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_list-item-label-style">
	<?extend?>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="parent::mn:ul">
			<xsl:attribute name="color">
				<xsl:choose>
					<xsl:when test="@label = '○'">black</xsl:when>
					<xsl:when test="$iala_is_manual and ancestor::mn:clause/mn:fmt-title[normalize-space() = 'Abstract']">
						<xsl:value-of select="$color_primary_recommendation"/>
					</xsl:when>
					<xsl:when test="parent::mn:ul/parent::mn:li/@label = '•'">
						<xsl:value-of select="$color_primary_guideline_50"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:value-of select="$color_corporate_blue"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:attribute>
			<!-- the printed letter bullets sit on the text line: the 120%
			     bullet keeps its size but stops inflating the line pitch -->
			<xsl:if test="$iala_is_letter">
				<xsl:attribute name="line-height">100%</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="parent::mn:ol">
			<xsl:if test="$iala_is_model_course and not(ancestor::mn:clause[@type = 'revision']) and not(ancestor::mn:table)">
				<xsl:attribute name="line-height">1.5</xsl:attribute>
			</xsl:if>
		</xsl:if>
	</xsl:template> <!-- refine_list-item-label-style -->

	<xsl:attribute-set name="list-item-body-style">
	</xsl:attribute-set>

	<xsl:template name="refine_list-item-body-style">
	</xsl:template> <!-- refine_list-item-body-style -->

	<!-- ===================================== -->
	<!-- Lists processing -->
	<!-- ===================================== -->
	
	<xsl:variable name="ul_labels" select="xalan:nodeset($ul_labels_)"/>

	<xsl:template name="setULLabel">
		<xsl:variable name="list_level__"><xsl:value-of select="count(ancestor::mn:ul) + count(ancestor::mn:ol)"/>
		</xsl:variable>
		<xsl:variable name="list_level_" select="number($list_level__)"/>
		<xsl:variable name="list_level">
			<xsl:choose>
				<xsl:when test="$list_level_ &lt;= 3"><xsl:value-of select="$list_level_"/></xsl:when>
				<xsl:when test="$ul_labels/label[@level = 3]"><xsl:value-of select="$list_level_ mod 3"/></xsl:when>
				<xsl:when test="$list_level_ mod 2 = 0">2</xsl:when>
				<xsl:otherwise><xsl:value-of select="$list_level_ mod 2"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="$ul_labels/label[not(@level)]"> <!-- one label for all levels -->
				<xsl:apply-templates select="$ul_labels/label[not(@level)]" mode="ul_labels"/>
			</xsl:when>
			<xsl:when test="$list_level mod 3 = 0 and $ul_labels/label[@level = 3]">
				<xsl:apply-templates select="$ul_labels/label[@level = 3]" mode="ul_labels"/>
			</xsl:when>
			<xsl:when test="$list_level mod 3 = 0">
				<xsl:apply-templates select="$ul_labels/label[@level = 1]" mode="ul_labels"/>
			</xsl:when>
			<xsl:when test="$list_level mod 2 = 0">
				<xsl:apply-templates select="$ul_labels/label[@level = 2]" mode="ul_labels"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates select="$ul_labels/label[@level = 1]" mode="ul_labels"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	<xsl:template match="label" mode="ul_labels">
		<xsl:copy-of select="@*[not(local-name() = 'level')]"/>
		<xsl:value-of select="."/>
	</xsl:template>

	<xsl:template name="getListItemFormat">
		<!-- Example: for BSI <?list-type loweralpha?> -->
		<xsl:variable name="processing_instruction_type" select="normalize-space(../preceding-sibling::*[1]/processing-instruction('list-type'))"/>
		<xsl:choose>
			<xsl:when test="local-name(..) = 'ul'">
				<xsl:choose>
					<xsl:when test="normalize-space($processing_instruction_type) = 'simple'"/>
					<!-- https://github.com/metanorma/isodoc/issues/675 -->
					<xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
					<xsl:otherwise><xsl:call-template name="setULLabel"/></xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<!-- https://github.com/metanorma/isodoc/issues/675 -->
			<xsl:when test="local-name(..) = 'ol' and @label and @full = 'true'"> <!-- @full added in the template li/fmt-name -->
				<xsl:value-of select="@label"/>
			</xsl:when>
			<xsl:when test="local-name(..) = 'ol' and @label"> <!-- for ordered lists 'ol', and if there is @label, for instance label="1.1.2" -->

				<xsl:variable name="type" select="../@type"/>

				<xsl:variable name="label">

					<xsl:variable name="style_prefix_">
						<xsl:if test="$type = 'roman'"> <!-- Example: (i) -->
						</xsl:if>
						<xsl:if test="$type = 'alphabet'">
						</xsl:if>
					</xsl:variable>
					<xsl:variable name="style_prefix" select="normalize-space($style_prefix_)"/>

					<xsl:variable name="style_suffix_">
						<xsl:choose>
							<xsl:when test="$type = 'arabic'">)
							</xsl:when>
							<xsl:when test="$type = 'alphabet' or $type = 'alphabetic'">)
							</xsl:when>
							<xsl:when test="$type = 'alphabet_upper' or $type = 'alphabetic_upper'">.
							</xsl:when>
							<xsl:when test="$type = 'roman'">)
							</xsl:when>
							<xsl:when test="$type = 'roman_upper'">.</xsl:when> <!-- Example: I. -->
						</xsl:choose>
					</xsl:variable>
					<xsl:variable name="style_suffix" select="normalize-space($style_suffix_)"/>

					<xsl:if test="$style_prefix != '' and not(starts-with(@label, $style_prefix))">
						<xsl:value-of select="$style_prefix"/>
					</xsl:if>

					<xsl:value-of select="@label"/>

					<xsl:if test="not(java:endsWith(java:java.lang.String.new(@label),$style_suffix))">
						<xsl:value-of select="$style_suffix"/>
					</xsl:if>
				</xsl:variable>
				<xsl:value-of select="normalize-space($label)"/>

			</xsl:when>
			<xsl:otherwise> <!-- for ordered lists 'ol' -->

				<!-- Example: for BSI <?list-start 2?> -->
				<xsl:variable name="processing_instruction_start" select="normalize-space(../preceding-sibling::*[1]/processing-instruction('list-start'))"/>

				<xsl:variable name="start_value">
					<xsl:choose>
						<xsl:when test="normalize-space($processing_instruction_start) != ''">
							<xsl:value-of select="number($processing_instruction_start) - 1"/><!-- if start="3" then start_value=2 + xsl:number(1) = 3 -->
						</xsl:when>
						<xsl:when test="normalize-space(../@start) != ''">
							<xsl:value-of select="number(../@start) - 1"/><!-- if start="3" then start_value=2 + xsl:number(1) = 3 -->
						</xsl:when>
						<xsl:otherwise>0</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>

				<xsl:variable name="curr_value"><xsl:number/></xsl:variable>

				<xsl:variable name="type">
					<xsl:choose>
						<xsl:when test="normalize-space($processing_instruction_type) != ''"><xsl:value-of select="$processing_instruction_type"/></xsl:when>
						<xsl:when test="normalize-space(../@type) != ''"><xsl:value-of select="../@type"/></xsl:when>

						<xsl:otherwise> <!-- if no @type or @class = 'steps' -->

							<xsl:variable name="list_level_" select="count(ancestor::mn:ul) + count(ancestor::mn:ol)"/>
							<xsl:variable name="list_level">
								<xsl:choose>
									<xsl:when test="$list_level_ &lt;= 5"><xsl:value-of select="$list_level_"/></xsl:when>
									<xsl:otherwise><xsl:value-of select="$list_level_ mod 5"/></xsl:otherwise>
								</xsl:choose>
							</xsl:variable>

							<xsl:choose>
								<xsl:when test="$list_level mod 5 = 0">roman_upper</xsl:when> <!-- level 5 -->
								<xsl:when test="$list_level mod 4 = 0">alphabet_upper</xsl:when> <!-- level 4 -->
								<xsl:when test="$list_level mod 3 = 0">roman</xsl:when> <!-- level 3 -->
								<xsl:when test="$list_level mod 2 = 0 and ancestor::*/@class = 'steps'">alphabet</xsl:when> <!-- level 2 and @class = 'steps'-->
								<xsl:when test="$list_level mod 2 = 0">arabic</xsl:when> <!-- level 2 -->
								<xsl:otherwise> <!-- level 1 -->
									<xsl:choose>
										<xsl:when test="ancestor::*/@class = 'steps'">arabic</xsl:when>
										<xsl:otherwise>alphabet</xsl:otherwise>
									</xsl:choose>
								</xsl:otherwise>
							</xsl:choose>

						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>

				<xsl:variable name="format">
					<xsl:choose>
						<xsl:when test="$type = 'arabic'">1)
						</xsl:when>
						<xsl:when test="$type = 'alphabet' or $type = 'alphabetic'">a)
						</xsl:when>
						<xsl:when test="$type = 'alphabet_upper' or $type = 'alphabetic_upper'">A.
						</xsl:when>
						<xsl:when test="$type = 'roman'">i)
						</xsl:when>
						<xsl:when test="$type = 'roman_upper'">I.</xsl:when>
						<xsl:otherwise>1.</xsl:otherwise> <!-- for any case, if $type has non-determined value, not using -->
					</xsl:choose>
				</xsl:variable>

				<xsl:number value="$start_value + $curr_value" format="{normalize-space($format)}" lang="en"/>

			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- getListItemFormat -->

	<xsl:template match="mn:ul | mn:ol">
		<xsl:param name="indent">0</xsl:param>
		<xsl:choose>
			<xsl:when test="parent::mn:note or parent::mn:termnote">
				<fo:block-container role="SKIP">
					<xsl:attribute name="margin-left">
						<xsl:choose>
							<xsl:when test="not(ancestor::mn:table)"><xsl:value-of select="$note-body-indent"/></xsl:when>
							<xsl:otherwise><xsl:value-of select="$note-body-indent-table"/></xsl:otherwise>
						</xsl:choose>
					</xsl:attribute>

					<xsl:call-template name="refine_list_container_style"/>

					<fo:block-container margin-left="0mm" role="SKIP">
						<fo:block>
							<xsl:apply-templates select="." mode="list">
								<xsl:with-param name="indent" select="$indent"/>
							</xsl:apply-templates>
						</fo:block>
					</fo:block-container>
				</fo:block-container>
			</xsl:when>
			<xsl:otherwise>
				<fo:block role="SKIP">
					<xsl:apply-templates select="." mode="list">
						<xsl:with-param name="indent" select="$indent"/>
					</xsl:apply-templates>
				</fo:block>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="refine_list_container_style">
	</xsl:template> <!-- refine_list_container_style -->

	<xsl:template match="mn:ul | mn:ol" mode="list" name="list">

		<xsl:apply-templates select="mn:fmt-name">
			<xsl:with-param name="process">true</xsl:with-param>
		</xsl:apply-templates>

		<fo:list-block xsl:use-attribute-sets="list-style">

			<xsl:variable name="provisional_distance_between_starts_">
				<attributes xsl:use-attribute-sets="list-style">
					<xsl:call-template name="refine_list-style_provisional-distance-between-starts"/>
				</attributes>
			</xsl:variable>
			<xsl:variable name="provisional_distance_between_starts" select="normalize-space(xalan:nodeset($provisional_distance_between_starts_)/attributes/@provisional-distance-between-starts)"/>
			<xsl:if test="$provisional_distance_between_starts != ''">
				<xsl:attribute name="provisional-distance-between-starts"><xsl:value-of select="$provisional_distance_between_starts"/></xsl:attribute>
			</xsl:if>
			<xsl:variable name="provisional_distance_between_starts_value" select="substring-before($provisional_distance_between_starts, 'mm')"/>

			<!-- increase provisional-distance-between-starts for long lists -->
			<xsl:if test="self::mn:ol">
				<!-- Examples: xiii), xviii), xxviii) -->
				<xsl:variable name="item_numbers">
					<xsl:for-each select="mn:li">
						<item><xsl:call-template name="getListItemFormat"/></item>
					</xsl:for-each>
				</xsl:variable>

				<xsl:variable name="max_length">
					<xsl:for-each select="xalan:nodeset($item_numbers)/item">
						<xsl:sort select="string-length(.)" data-type="number" order="descending"/>
						<xsl:if test="position() = 1"><xsl:value-of select="string-length(.)"/></xsl:if>
					</xsl:for-each>
				</xsl:variable>

				<!-- base width (provisional-distance-between-starts) for 4 chars -->
				<xsl:variable name="addon" select="$max_length - 4"/>
				<xsl:if test="$addon &gt; 0">
					<xsl:attribute name="provisional-distance-between-starts"><xsl:value-of select="$provisional_distance_between_starts_value + $addon * 2"/>mm</xsl:attribute>
				</xsl:if>
				<!-- DEBUG -->
				<!-- <xsl:copy-of select="$item_numbers"/>
				<max_length><xsl:value-of select="$max_length"/></max_length>
				<addon><xsl:value-of select="$addon"/></addon> -->
			</xsl:if>

			<xsl:call-template name="refine_list-style"/>

			<xsl:if test="mn:fmt-name">
				<xsl:attribute name="margin-top">0pt</xsl:attribute>
			</xsl:if>

			<xsl:apply-templates select="node()[not(self::mn:note)]"/>
		</fo:list-block>
		<!-- <xsl:for-each select="./iho:note">
			<xsl:call-template name="note"/>
		</xsl:for-each> -->
		<xsl:apply-templates select="./mn:note"/>
	</xsl:template>

	<xsl:template name="refine_list-style_provisional-distance-between-starts">
	</xsl:template> <!-- refine_list-style_provisional-distance-between-starts -->

	<xsl:template match="*[self::mn:ol or self::mn:ul]/mn:fmt-name">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<fo:block xsl:use-attribute-sets="list-name-style">
				<xsl:call-template name="refine_list-name-style"/>
				<xsl:apply-templates/>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:li">
		<xsl:param name="indent">0</xsl:param>
		<!-- <fo:list-item xsl:use-attribute-sets="list-item-style">
			<fo:list-item-label end-indent="label-end()"><fo:block>x</fo:block></fo:list-item-label>
			<fo:list-item-body start-indent="body-start()" xsl:use-attribute-sets="list-item-body-style">
				<fo:block>debug li indent=<xsl:value-of select="$indent"/></fo:block>
			</fo:list-item-body>
		</fo:list-item> -->
		<fo:list-item xsl:use-attribute-sets="list-item-style">
			<xsl:copy-of select="@id"/>

			<xsl:call-template name="refine_list-item-style"/>

			<fo:list-item-label end-indent="label-end()">
				<fo:block xsl:use-attribute-sets="list-item-label-style" role="SKIP">

					<xsl:call-template name="refine_list-item-label-style"/>

					<xsl:if test="local-name(..) = 'ul'">
						<xsl:variable name="li_label" select="@label"/>
						<xsl:copy-of select="$ul_labels//label[. = $li_label]/@*[not(local-name() = 'level')]"/>
					</xsl:if>

					<!-- if 'p' contains all text in 'add' first and last elements in first p are 'add' -->
					<xsl:if test="*[1][count(node()[normalize-space() != '']) = 1 and mn:add]">
						<xsl:call-template name="append_add-style"/>
					</xsl:if>

					<xsl:call-template name="getListItemFormat"/>

				</fo:block>
			</fo:list-item-label>
			<fo:list-item-body start-indent="body-start()" xsl:use-attribute-sets="list-item-body-style">
				<fo:block role="SKIP">

					<xsl:call-template name="refine_list-item-body-style"/>

					<xsl:apply-templates>
						<xsl:with-param name="indent" select="$indent"/>
					</xsl:apply-templates>

					<!-- <xsl:apply-templates select="node()[not(local-name() = 'note')]" />
					
					<xsl:for-each select="./mn:note">
						<xsl:call-template name="note"/>
					</xsl:for-each> -->
				</fo:block>
			</fo:list-item-body>
		</fo:list-item>
	</xsl:template>

	<xsl:template match="mn:fmt-ol | mn:fmt-ul">
		<xsl:apply-templates/>
	</xsl:template>

	<!-- ===================================== -->
	<!-- END Lists processing -->
	<!-- ===================================== -->

	<xsl:attribute-set name="footnote-separator-block-style">
	</xsl:attribute-set>

	<xsl:template name="refine_footnote-separator-block-style">
	</xsl:template>

	<xsl:attribute-set name="footnote-separator-leader-style">
	</xsl:attribute-set>

	<xsl:template name="refine_footnote-separator-leader-style">
	</xsl:template>

	<xsl:attribute-set name="fn-container-body-style">
		<xsl:attribute name="text-indent">0</xsl:attribute>
		<xsl:attribute name="start-indent">0</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_fn-container-body-style">
	</xsl:template>

	<xsl:attribute-set name="fn-reference-style">
		<xsl:attribute name="font-size">80%</xsl:attribute>
		<xsl:attribute name="keep-with-previous.within-line">always</xsl:attribute>
	</xsl:attribute-set> <!-- fn-reference-style -->

	<xsl:template name="refine_fn-reference-style">
		<!-- https://github.com/metanorma/metanorma-ieee/issues/595 -->
		<xsl:if test="preceding-sibling::node()[normalize-space() != ''][1][self::mn:fn]">, </xsl:if><!-- <xsl:if test="$namespace = 'bsi' or $namespace = 'pas'"></xsl:if> -->
	</xsl:template> <!-- refine_fn-reference-style -->

	<xsl:attribute-set name="fn-style">
		<xsl:attribute name="keep-with-previous.within-line">always</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_fn-style">
	</xsl:template>

	<xsl:attribute-set name="fn-num-style">
		<xsl:attribute name="role">Reference</xsl:attribute>
		<xsl:attribute name="keep-with-previous.within-line">always</xsl:attribute>
		<xsl:attribute name="font-size">65%</xsl:attribute>
		<xsl:attribute name="font-size">70%</xsl:attribute>
		<xsl:attribute name="vertical-align">super</xsl:attribute>
	</xsl:attribute-set> <!-- fn-num-style -->

	<xsl:template name="refine_fn-num-style">
	</xsl:template>

	<xsl:attribute-set name="fn-body-style">
		<xsl:attribute name="font-weight">normal</xsl:attribute>
		<xsl:attribute name="font-style">normal</xsl:attribute>
		<xsl:attribute name="text-indent">0</xsl:attribute>
		<xsl:attribute name="start-indent">0</xsl:attribute>
		<xsl:attribute name="font-size">10pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set> <!-- fn-body-style" -->

	<xsl:template name="refine_fn-body-style">
	</xsl:template> <!-- refine_fn-body-style -->

	<xsl:attribute-set name="fn-body-num-style">
		<xsl:attribute name="keep-with-next.within-line">always</xsl:attribute>
		<xsl:attribute name="font-size">60%</xsl:attribute>
		<xsl:attribute name="vertical-align">super</xsl:attribute>
		<xsl:attribute name="padding-right">1mm</xsl:attribute>
	</xsl:attribute-set> <!-- fn-body-num-style -->

	<xsl:template name="refine_fn-body-num-style">
	</xsl:template> <!-- refine_fn-body-num-style -->

	<!-- ===================== -->
	<!-- Footnotes processing  -->
	<!-- ===================== -->

	<!-- document text (not figures, or tables) footnotes -->
	<xsl:variable name="footnotes_">
		<xsl:for-each select="//mn:fmt-footnote-container/mn:fmt-fn-body"> <!-- commented mn:metanorma/, because there are fn in figure or table name -->
			<!-- <xsl:copy-of select="."/> -->
			<xsl:variable name="update_xml_step1">
				<xsl:apply-templates select="." mode="update_xml_step1"/>
			</xsl:variable>
			<xsl:apply-templates select="xalan:nodeset($update_xml_step1)" mode="update_xml_enclose_keep-together_within-line"/>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="footnotes" select="xalan:nodeset($footnotes_)"/>

	<!--
	<fn reference="1">
			<p id="_8e5cf917-f75a-4a49-b0aa-1714cb6cf954">Formerly denoted as 15 % (m/m).</p>
		</fn>
	-->
	<!-- footnotes in text (title, bibliography, main body), not for tables, figures and names --> <!-- table's, figure's names -->
	<!-- fn in text -->
	<xsl:template match="mn:fn[not(ancestor::*[(self::mn:table or self::mn:figure)] and not(ancestor::mn:fmt-name))]" priority="2" name="fn">
		<xsl:param name="footnote_body_from_table">false</xsl:param>

		<!-- list of unique footnotes -->
		<xsl:variable name="p_fn_">
			<xsl:call-template name="get_fn_list"/>
		</xsl:variable>
		<xsl:variable name="p_fn" select="xalan:nodeset($p_fn_)"/>

		<xsl:variable name="gen_id" select="generate-id(.)"/>

		<!-- fn sequence number in document -->
		<xsl:variable name="current_fn_number" select="@reference"/>

		<xsl:variable name="current_fn_number_text">
			<xsl:value-of select="$current_fn_number"/>
		</xsl:variable>

		<xsl:variable name="ref_id" select="@target"/>

		<xsl:variable name="footnote_inline">
			<fo:inline xsl:use-attribute-sets="fn-num-style">

				<xsl:call-template name="refine_fn-num-style"/>

				<!-- https://github.com/metanorma/metanorma-ieee/issues/595 -->
				<!-- <xsl:if test="following-sibling::node()[normalize-space() != ''][1][self::mn:fn]">
					<xsl:attribute name="padding-right">0.5mm</xsl:attribute>
				</xsl:if> -->

				<xsl:if test="preceding-sibling::node()[normalize-space() != ''][1][self::mn:fn]">, </xsl:if>

				<xsl:call-template name="insert_basic_link">
					<xsl:with-param name="element">
						<fo:basic-link internal-destination="{$ref_id}" fox:alt-text="footnote {$current_fn_number}"> <!-- note: role="Lbl" removed in https://github.com/metanorma/mn2pdf/issues/291 -->
							<fo:inline role="Lbl"> <!-- need for https://github.com/metanorma/metanorma-iso/issues/1003 -->
								<xsl:copy-of select="$current_fn_number_text"/>

							</fo:inline>
						</fo:basic-link>
					</xsl:with-param>
				</xsl:call-template>
			</fo:inline>
		</xsl:variable>

		<xsl:choose>
			<xsl:when test="normalize-space(@skip_footnote_body) = 'true'">
				<xsl:copy-of select="$footnote_inline"/>
			</xsl:when>
			<!-- <xsl:when test="$footnotes//mn:fmt-fn-body[@id = $ref_id] or normalize-space(@skip_footnote_body) = 'false'"> -->
			<xsl:when test="$p_fn//fn[@gen_id = $gen_id] or normalize-space(@skip_footnote_body) = 'false' or $footnote_body_from_table = 'true'">

				<fo:footnote xsl:use-attribute-sets="fn-style" role="SKIP">
					<xsl:call-template name="refine_fn-style"/>
					<xsl:copy-of select="$footnote_inline"/>
					<fo:footnote-body role="Note">

						<fo:block-container xsl:use-attribute-sets="fn-container-body-style" role="SKIP">
							<xsl:call-template name="refine_fn-container-body-style"/>

							<xsl:variable name="fn_block">
								<xsl:call-template name="refine_fn-body-style"/>

								<fo:inline id="{$ref_id}" xsl:use-attribute-sets="fn-body-num-style" role="Lbl">

									<xsl:call-template name="refine_fn-body-num-style"/>

									<xsl:value-of select="$current_fn_number_text"/>

								</fo:inline>
								<!-- <xsl:apply-templates /> -->
								<!-- <ref_id><xsl:value-of select="$ref_id"/></ref_id>
								<here><xsl:copy-of select="$footnotes"/></here> -->
								<xsl:apply-templates select="$footnotes/mn:fmt-fn-body[@id = $ref_id]"/>
							</xsl:variable>
							<fo:block xsl:use-attribute-sets="fn-body-style" role="SKIP">
								<xsl:copy-of select="$fn_block"/>
							</fo:block>

						</fo:block-container>
					</fo:footnote-body>
				</fo:footnote>
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy-of select="$footnote_inline"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- fn in text -->

	<xsl:template name="get_fn_list">
		<xsl:choose>
			<xsl:when test="@current_fn_number"> <!-- for BSI, footnote reference number calculated already -->
				<fn gen_id="{generate-id(.)}">
					<xsl:copy-of select="@*"/>
					<xsl:copy-of select="node()"/>
				</fn>
			</xsl:when>
			<xsl:otherwise>
				<!-- itetation for:
				footnotes in bibdata/title
				footnotes in bibliography
				footnotes in document's body (except table's head/body/foot and figure text) 
				-->
				<xsl:for-each select="ancestor::mn:metanorma/mn:bibdata/mn:note[@type='title-footnote']">
					<fn gen_id="{generate-id(.)}">
						<xsl:copy-of select="@*"/>
						<xsl:copy-of select="node()"/>
					</fn>
				</xsl:for-each>
				<xsl:for-each select="ancestor::mn:metanorma/mn:boilerplate/* |       ancestor::mn:metanorma//mn:preface/* |      ancestor::mn:metanorma//mn:sections/* |       ancestor::mn:metanorma//mn:annex |      ancestor::mn:metanorma//mn:bibliography/*">
					<xsl:sort select="@displayorder" data-type="number"/>
					<!-- commented:
					 .//mn:bibitem[ancestor::mn:references]/mn:note |
					 because 'fn' there is in biblio-tag -->
					<xsl:for-each select=".//mn:fn[not(ancestor::*[(self::mn:table or self::mn:figure)] and not(ancestor::mn:fmt-name))][generate-id(.)=generate-id(key('kfn',@reference)[1])]">
						<!-- copy unique fn -->
						<fn gen_id="{generate-id(.)}">
							<xsl:copy-of select="@*"/>
							<xsl:copy-of select="node()"/>
						</fn>
					</xsl:for-each>
				</xsl:for-each>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- fn/text() -->
	<xsl:template match="mn:fn/text()[normalize-space() != '']">
		<fo:inline role="SKIP"><xsl:value-of select="."/></fo:inline>
	</xsl:template>

	<!-- fn//p fmt-fn-body//p -->
	<xsl:template match="mn:fn//mn:p | mn:fmt-fn-body//mn:p">
		<fo:inline role="P">
			<xsl:apply-templates/>
		</fo:inline>
	</xsl:template>

	<xsl:template name="insertFootnoteSeparatorCommon">
		<xsl:param name="leader_length">30%</xsl:param>
		<fo:static-content flow-name="xsl-footnote-separator" role="artifact">
			<fo:block>
				<fo:leader leader-pattern="rule" leader-length="{$leader_length}"/>
			</fo:block>
		</fo:static-content>
	</xsl:template>

	<!-- ===================== -->
	<!-- END Footnotes processing  -->
	<!-- ===================== -->

	<!-- admonition -->
	<xsl:attribute-set name="admonition-style">
		<xsl:attribute name="role">Note</xsl:attribute>
		<xsl:attribute name="border">0.5pt solid rgb(79, 129, 189)</xsl:attribute>
		<xsl:attribute name="color">rgb(79, 129, 189)</xsl:attribute>
		<xsl:attribute name="margin-left">16mm</xsl:attribute>
		<xsl:attribute name="margin-right">16mm</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set> <!-- admonition-style -->

	<xsl:template name="refine_admonition-style">
	</xsl:template>

	<xsl:attribute-set name="admonition-container-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="margin-left">0mm</xsl:attribute>
		<xsl:attribute name="margin-right">0mm</xsl:attribute>
		<xsl:attribute name="padding">2mm</xsl:attribute>
		<xsl:attribute name="padding-top">3mm</xsl:attribute>
	</xsl:attribute-set> <!-- admonition-container-style -->

	<xsl:template name="refine_admonition-container-style">
	</xsl:template>

	<xsl:attribute-set name="admonition-name-style">
		<xsl:attribute name="role">Lbl</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="font-size">11pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="font-style">italic</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
	</xsl:attribute-set> <!-- admonition-name-style -->

	<xsl:template name="refine_admonition-name-style">
	</xsl:template>

	<xsl:attribute-set name="admonition-p-style">
		<xsl:attribute name="font-style">italic</xsl:attribute>
	</xsl:attribute-set> <!-- admonition-p-style -->

	<xsl:template name="refine_admonition-p-style">
	</xsl:template>

	<!-- end admonition -->

	<!-- ================ -->
	<!-- Admonition -->
	<!-- ================ -->
	<xsl:template match="mn:admonition"> <!-- text in the box -->
		<xsl:call-template name="setNamedDestination"/>
		<fo:block-container id="{@id}" xsl:use-attribute-sets="admonition-style">

			<xsl:call-template name="refine_admonition-style"/>

			<xsl:call-template name="setBlockSpanAll"/>
					<fo:block-container xsl:use-attribute-sets="admonition-container-style">

						<xsl:call-template name="refine_admonition-container-style"/>
								<fo:block xsl:use-attribute-sets="admonition-name-style">
									<xsl:call-template name="refine_admonition-name-style"/>
									<xsl:call-template name="displayAdmonitionName"/>
								</fo:block>
								<fo:block xsl:use-attribute-sets="admonition-p-style">
									<xsl:call-template name="refine_admonition-p-style"/>
									<xsl:apply-templates select="node()[not(self::mn:fmt-name)]"/>
								</fo:block>

					</fo:block-container>
		</fo:block-container>
	</xsl:template>

	<xsl:template name="displayAdmonitionName">
		<xsl:param name="sep"/> <!-- Example: ' - ' -->
		<!-- <xsl:choose>
			<xsl:when test="$namespace = 'nist-cswp' or $namespace = 'nist-sp'">
				<xsl:choose>
					<xsl:when test="@type='important'"><xsl:apply-templates select="@type"/></xsl:when>
					<xsl:otherwise>
						<xsl:apply-templates select="mn:name"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates select="mn:name"/>
				<xsl:if test="not(mn:name)">
					<xsl:apply-templates select="@type"/>
				</xsl:if>
			</xsl:otherwise>
		</xsl:choose> -->
		<xsl:variable name="name">
			<xsl:apply-templates select="mn:fmt-name"/>
		</xsl:variable>
		<xsl:copy-of select="$name"/>
		<xsl:if test="normalize-space($name) != ''">
			<xsl:value-of select="$sep"/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:admonition/mn:fmt-name">
		<xsl:apply-templates/>
	</xsl:template>

	<!-- <xsl:template match="mn:admonition/@type">
		<xsl:variable name="admonition_type_">
			<xsl:call-template name="getLocalizedString">
				<xsl:with-param name="key">admonition.<xsl:value-of select="."/></xsl:with-param>
			</xsl:call-template>
		</xsl:variable>
		<xsl:variable name="admonition_type" select="normalize-space(java:toUpperCase(java:java.lang.String.new($admonition_type_)))"/>
		<xsl:value-of select="$admonition_type"/>
		<xsl:if test="$admonition_type = ''">
			<xsl:value-of select="java:toUpperCase(java:java.lang.String.new(.))"/>
		</xsl:if>
	</xsl:template> -->

	<xsl:template match="mn:admonition/mn:p"> <!-- processing for admonition/p found in the template for 'p' -->
		<xsl:call-template name="paragraph"/>

	</xsl:template>

	<!-- ================ -->
	<!-- END Admonition -->
	<!-- ================ -->

	<xsl:attribute-set name="bibliography-title-style">
		<xsl:attribute name="font-size">16pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="margin-top">6pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">36pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="role">H1</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_bibliography-title-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-align">left</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-bottom">10pt</xsl:attribute>
	</xsl:template>

	<!-- bibitem in Normative References (references/@normative="true") -->
	<xsl:attribute-set name="bibitem-normative-style">
	</xsl:attribute-set> <!-- bibitem-normative-style -->

	<xsl:template name="refine_bibitem-normative-style">
	</xsl:template>

	<!-- bibitem in Normative References (references/@normative="true"), renders as list -->
	<xsl:attribute-set name="bibitem-normative-list-style">
		<xsl:attribute name="provisional-distance-between-starts">12mm</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<!-- <xsl:attribute name="line-height">115%</xsl:attribute> -->
		<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
	</xsl:attribute-set> <!-- bibitem-normative-list-style -->

	<xsl:template name="refine_bibitem-normative-list-style">
		<xsl:if test="ancestor::mn:references[@normative = 'true']">
			<xsl:attribute name="role">SKIP</xsl:attribute>
		</xsl:if>
		<xsl:variable name="docidentifier">
			<xsl:apply-templates select="mn:biblio-tag">
				<xsl:with-param name="biblio_tag_part">first</xsl:with-param>
			</xsl:apply-templates>
		</xsl:variable>
		<xsl:attribute name="provisional-distance-between-starts">
			<xsl:choose>
				<xsl:when test="string-length($docidentifier) = 0">0mm</xsl:when>
				<xsl:when test="string-length($docidentifier) &gt; 19">46.5mm</xsl:when>
				<xsl:when test="string-length($docidentifier) &gt; 10">37mm</xsl:when>
				<xsl:otherwise>24.5mm</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="provisional-distance-between-starts">
			<xsl:choose>
				<xsl:when test="ancestor::mn:references[contains(normalize-space(mn:fmt-title), 'Further reading')]">6mm</xsl:when>
				<xsl:when test="string-length($docidentifier) = 0">0mm</xsl:when>
				<xsl:when test="string-length($docidentifier) &gt; 19">46.5mm</xsl:when>
				<xsl:when test="string-length($docidentifier) &gt; 10">37mm</xsl:when>
				<xsl:otherwise>9.5mm</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:template>

	<xsl:attribute-set name="bibitem-non-normative-style">
	</xsl:attribute-set> <!-- bibitem-non-normative-style -->

	<xsl:template name="refine_bibitem-non-normative-style">
	</xsl:template>

	<!-- bibitem in bibliography section (references/@normative="false"), renders as list -->
	<xsl:attribute-set name="bibitem-non-normative-list-style">
		<xsl:attribute name="provisional-distance-between-starts">12mm</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<xsl:attribute name="line-height">115%</xsl:attribute>
	</xsl:attribute-set> <!-- bibitem-non-normative-list-style -->

	<xsl:template name="refine_bibitem-non-normative-list-style">
	</xsl:template>

	<xsl:attribute-set name="bibitem-non-normative-list-item-style">
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_bibitem-non-normative-list-item-style">
	</xsl:template>

	<!-- bibitem in bibliography section (references/@normative="false"), list body -->
	<xsl:attribute-set name="bibitem-normative-list-body-style">
	</xsl:attribute-set>

	<xsl:template name="refine_bibitem-normative-list-body-style">
	</xsl:template>

	<xsl:attribute-set name="bibitem-non-normative-list-body-style">
	</xsl:attribute-set> <!-- bibitem-non-normative-list-body-style -->

	<xsl:template name="refine_bibitem-non-normative-list-body-style">
	</xsl:template>

	<xsl:attribute-set name="references-non-normative-style">
		<xsl:attribute name="role">Sect</xsl:attribute>
	</xsl:attribute-set> <!-- references-non-normative-style -->

	<xsl:template name="refine_references-non-normative-style">
	</xsl:template>

	<!-- ======================= -->
	<!-- Bibliography rendering -->
	<!-- ======================= -->

	<!-- ========================================================== -->
	<!-- Reference sections (Normative References and Bibliography) -->
	<!-- ========================================================== -->
	<xsl:template match="mn:references[@hidden='true']" priority="3"/>
	<xsl:template match="mn:bibitem[@hidden='true']" priority="3">
		<xsl:param name="skip" select="normalize-space(preceding-sibling::*[1][self::mn:bibitem] and 1 = 1)"/>
	</xsl:template>
	<!-- don't display bibitem with @id starts with '_hidden', that was introduced for references integrity -->
	<xsl:template match="mn:bibitem[starts-with(@id, 'hidden_bibitem_')]" priority="3"/>

	<!-- Normative references -->
	<xsl:template match="mn:references[@normative='true']" priority="2">

		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}" role="Sect">
			<xsl:copy-of select="@role"/>
			<xsl:call-template name="addTagElementT"/>
			<xsl:apply-templates select="mn:fmt-title"/>
			<fo:block role="L">
				<xsl:apply-templates select="node()[not(self::mn:fmt-title)]"/>
			</fo:block>

		</fo:block>
	</xsl:template>

	<!-- Bibliography (non-normative references) -->
	<xsl:template match="mn:references">
		<xsl:if test="not(ancestor::mn:annex)">
		</xsl:if>

		<!-- <xsl:if test="ancestor::mn:annex">
			<xsl:if test="$namespace = 'csa' or $namespace = 'csd' or $namespace = 'gb' or $namespace = 'iec' or $namespace = 'iso' or $namespace = 'itu'">
				<fo:block break-after="page"/>
			</xsl:if>
		</xsl:if> -->

		<xsl:call-template name="setNamedDestination"/>
		<fo:block id="{@id}"/>

		<xsl:apply-templates select="mn:fmt-title[@columns = 1]"/>

		<fo:block xsl:use-attribute-sets="references-non-normative-style">
			<xsl:call-template name="refine_references-non-normative-style"/>
			<xsl:copy-of select="@role"/>
			<xsl:call-template name="addTagElementT"/>

			<xsl:apply-templates select="node()[not(self::mn:fmt-title and @columns = 1)]"/>
		</fo:block>
	</xsl:template> <!-- references -->

	<xsl:template match="mn:bibitem">
		<xsl:call-template name="bibitem"/>
	</xsl:template>

	<!-- Normative references -->
	<xsl:template match="mn:references[@normative='true']/mn:bibitem" name="bibitem" priority="2">
		<xsl:param name="skip" select="normalize-space(preceding-sibling::*[1][self::mn:bibitem] and 1 = 1)"/> <!-- current bibiitem is non-first -->
		<xsl:call-template name="setNamedDestination"/>
		<fo:list-block id="{@id}" xsl:use-attribute-sets="bibitem-normative-list-style">

			<xsl:call-template name="refine_bibitem-normative-list-style"/>

			<xsl:variable name="docidentifier">
				<xsl:apply-templates select="mn:biblio-tag">
					<xsl:with-param name="biblio_tag_part">first</xsl:with-param>
				</xsl:apply-templates>
			</xsl:variable>

			<fo:list-item>
				<fo:list-item-label end-indent="label-end()">
					<fo:block role="SKIP">
						<fo:inline role="SKIP">
							<xsl:copy-of select="$docidentifier"/>
						</fo:inline>
					</fo:block>
				</fo:list-item-label>
				<fo:list-item-body start-indent="body-start()">
					<fo:block xsl:use-attribute-sets="bibitem-normative-list-body-style">
						<xsl:call-template name="refine_bibitem-normative-list-body-style"/>
						<xsl:call-template name="processBibitem">
							<xsl:with-param name="biblio_tag_part">last</xsl:with-param>
						</xsl:call-template>
					</fo:block>
				</fo:list-item-body>
			</fo:list-item>
		</fo:list-block>

	</xsl:template> <!-- bibitem -->

	<!-- Bibliography (non-normative references) -->
	<xsl:template match="mn:references[not(@normative='true')]/mn:bibitem" name="bibitem_non_normative" priority="2">
		<xsl:param name="skip" select="normalize-space(preceding-sibling::*[not(self::mn:note)][1][self::mn:bibitem] and 1 = 1)"/> <!-- current bibiitem is non-first -->
		<xsl:call-template name="bibitem"/>

	</xsl:template> <!-- references[not(@normative='true')]/bibitem -->

	<!-- commented 2026-08-06: from https://github.com/metanorma/metanorma-standoc/issues/1140:
			Presentation XML will no longer contain notes following bibitem, those notes will have been moved in Presentation XML to inside bibitem, and then duplicated to inside formattedref. -->
	<!-- bibitem's notes will be processing in 'processBibitemFollowingNotes' -->
	<!-- <xsl:template match="mn:references/mn:note" priority="2"/>--> <!-- [not(@normative='true')] -->

	<xsl:template name="insertListItem_Bibitem">
		<xsl:choose>
			<xsl:when test="@hidden = 'true'"><!-- skip --></xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="setNamedDestination"/>
				<fo:list-item id="{@id}" xsl:use-attribute-sets="bibitem-non-normative-list-item-style">
					<xsl:call-template name="refine_bibitem-non-normative-list-item-style"/>

					<fo:list-item-label end-indent="label-end()">
						<fo:block role="SKIP">
							<fo:inline role="SKIP">
								<xsl:apply-templates select="mn:biblio-tag">
									<xsl:with-param name="biblio_tag_part">first</xsl:with-param>
								</xsl:apply-templates>
							</fo:inline>
						</fo:block>
					</fo:list-item-label>
					<fo:list-item-body start-indent="body-start()">
						<fo:block xsl:use-attribute-sets="bibitem-non-normative-list-body-style"> <!-- role="SKIP" -->
							<xsl:call-template name="refine_bibitem-non-normative-list-body-style"/>
							<xsl:call-template name="processBibitem">
								<xsl:with-param name="biblio_tag_part">last</xsl:with-param>
							</xsl:call-template>
						</fo:block>
						<xsl:call-template name="processFormattedrefNotes"/>
					</fo:list-item-body>
				</fo:list-item>
			</xsl:otherwise>
		</xsl:choose>
		<xsl:apply-templates select="following-sibling::*[self::mn:bibitem][1]">
			<xsl:with-param name="skip">false</xsl:with-param>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template name="processBibitem">
		<xsl:param name="biblio_tag_part">both</xsl:param>
		<!-- start bibitem processing -->
		<xsl:if test=".//mn:fn">
			<xsl:attribute name="line-height-shift-adjustment">disregard-shifts</xsl:attribute>
		</xsl:if>

		<xsl:apply-templates select="mn:biblio-tag">
			<xsl:with-param name="biblio_tag_part" select="$biblio_tag_part"/>
		</xsl:apply-templates>
		<xsl:apply-templates select="mn:formattedref"/>
				<xsl:call-template name="processFormattedrefNotes"/>
		<!-- end bibitem processing -->
	</xsl:template> <!-- processBibitem (bibitem) -->

	<!-- note at the end of formattedref, will be processed in processFormattedrefNotes -->
	<xsl:template match="mn:formattedref/mn:note[not(following-sibling::node()[normalize-space() != '' and not(self::mn:note)])]"/>

	<xsl:template name="processFormattedrefNotes">
		<xsl:for-each select="mn:formattedref/mn:note[not(following-sibling::node()[normalize-space() != '' and not(self::mn:note)])]">
			<xsl:call-template name="note"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="processBibitemFollowingNotes">
		<!-- current context is bibitem element -->
		<xsl:variable name="bibitem_id" select="@id"/>
		<xsl:for-each select="following-sibling::mn:note[preceding-sibling::mn:bibitem[1][@id = $bibitem_id] and     preceding-sibling::*[1][self::mn:note or self::mn:bibitem]]">
			<xsl:call-template name="note"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template match="mn:title" mode="title">
		<fo:inline><xsl:apply-templates/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:bibitem/mn:docidentifier"/>

	<xsl:template match="mn:formattedref">
		<!-- <xsl:if test="$namespace = 'unece' or $namespace = 'unece-rec'">
			<xsl:text>, </xsl:text>
		</xsl:if> -->
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:biblio-tag">
		<xsl:param name="biblio_tag_part">both</xsl:param>
		<xsl:choose>
			<xsl:when test="$biblio_tag_part = 'first' and mn:tab">
				<xsl:apply-templates select="./mn:tab[1]/preceding-sibling::node()"/>
			</xsl:when>
			<xsl:when test="$biblio_tag_part = 'last'">
				<xsl:apply-templates select="./mn:tab[1]/following-sibling::node()"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:biblio-tag/mn:tab" priority="2">
		<xsl:text> </xsl:text>
	</xsl:template>

	<!-- ======================= -->
	<!-- END Bibliography rendering -->
	<!-- ======================= -->

	<!-- ========================================================== -->
	<!-- END Reference sections (Normative References and Bibliography) -->
	<!-- ========================================================== -->

	<!-- Highlight.js syntax GitHub styles -->
	<xsl:attribute-set name="hljs-doctag">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-keyword">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-meta_hljs-keyword">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-template-tag">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-template-variable">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-type">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-variable_and_language_">
		<xsl:attribute name="color">#d73a49</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-title">
		<xsl:attribute name="color">#6f42c1</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-title_and_class_">
		<xsl:attribute name="color">#6f42c1</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-title_and_class__and_inherited__">
		<xsl:attribute name="color">#6f42c1</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-title_and_function_">
		<xsl:attribute name="color">#6f42c1</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-attr">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-attribute">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-literal">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-meta">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-number">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-operator">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-variable">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-selector-attr">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-selector-class">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-selector-id">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-regexp">
		<xsl:attribute name="color">#032f62</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-string">
		<xsl:attribute name="color">#032f62</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-meta_hljs-string">
		<xsl:attribute name="color">#032f62</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-built_in">
		<xsl:attribute name="color">#e36209</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-symbol">
		<xsl:attribute name="color">#e36209</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-comment">
		<xsl:attribute name="color">#6a737d</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-code">
		<xsl:attribute name="color">#6a737d</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-formula">
		<xsl:attribute name="color">#6a737d</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-name">
		<xsl:attribute name="color">#22863a</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-quote">
		<xsl:attribute name="color">#22863a</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-selector-tag">
		<xsl:attribute name="color">#22863a</xsl:attribute>
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-selector-pseudo">
		<xsl:attribute name="color">#22863a</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-subst">
		<xsl:attribute name="color">#24292e</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-section">
		<xsl:attribute name="color">#005cc5</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-bullet">
		<xsl:attribute name="color">#735c0f</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-emphasis">
		<xsl:attribute name="color">#24292e</xsl:attribute>
		<xsl:attribute name="font-style">italic</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-strong">
		<xsl:attribute name="color">#24292e</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-addition">
		<xsl:attribute name="color">#22863a</xsl:attribute>
		<xsl:attribute name="background-color">#f0fff4</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-deletion">
		<xsl:attribute name="color">#b31d28</xsl:attribute>
		<xsl:attribute name="background-color">#ffeef0</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="hljs-char_and_escape_">
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-link">
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-params">
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-property">
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-punctuation">
	</xsl:attribute-set>
	<xsl:attribute-set name="hljs-tag">
	</xsl:attribute-set>
	<!-- End Highlight syntax styles -->

	<!-- Index section styles -->

	<xsl:attribute-set name="indexsect-region-body-style">
		<xsl:attribute name="column-count">2</xsl:attribute>
		<xsl:attribute name="column-gap">10mm</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="indexsect-title-block-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="span">all</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="indexsect-title-style">
		<xsl:attribute name="role">H1</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="margin-bottom">24pt</xsl:attribute>
		<xsl:attribute name="font-size">12pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">10pt</xsl:attribute>
	</xsl:attribute-set> <!-- indexsect-title-style -->

	<xsl:template name="refine_indexsect-title-style">
	</xsl:template>

	<xsl:attribute-set name="indexsect-clause-title-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set> <!-- indexsect-clause-title-style -->

	<xsl:template name="refine_indexsect-clause-title-style">
	</xsl:template>
	<!-- End Index section styles -->

	<!-- =================== -->
	<!-- Index section processing -->
	<!-- =================== -->

	<xsl:variable name="index" select="document($external_index)"/>

	<xsl:variable name="bookmark_in_fn">
		<xsl:for-each select="//mn:bookmark[ancestor::mn:fn]">
			<bookmark><xsl:value-of select="@id"/></bookmark>
		</xsl:for-each>
	</xsl:variable>

	<xsl:template name="index-pages">
		<xsl:param name="num"/>

		<xsl:variable name="docid">
			<xsl:call-template name="getDocumentId"/>
		</xsl:variable>

		<xsl:variable name="current_document_index_id">
			<xsl:apply-templates select="//mn:indexsect" mode="index_add_id">
				<xsl:with-param name="docid" select="$docid"/>
			</xsl:apply-templates>
		</xsl:variable>
		<xsl:variable name="current_document_index">
			<xsl:apply-templates select="xalan:nodeset($current_document_index_id)" mode="index_update"/>
		</xsl:variable>

		<xsl:apply-templates select="xalan:nodeset($current_document_index)" mode="index">
			<xsl:with-param name="num" select="$num"/>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template match="@*|node()" mode="index_add_id">
		<xsl:param name="docid"/>
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="index_add_id">
				<xsl:with-param name="docid" select="$docid"/>
			</xsl:apply-templates>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:xref" mode="index_add_id"/>
	<xsl:template match="mn:fmt-xref" mode="index_add_id">
		<xsl:param name="docid"/>
		<xsl:variable name="id">
			<xsl:call-template name="generateIndexXrefId">
				<xsl:with-param name="docid" select="$docid"/>
			</xsl:call-template>
		</xsl:variable>
		<xsl:copy> <!-- add id to xref -->
			<xsl:apply-templates select="@*" mode="index_add_id"/>
			<xsl:attribute name="id">
				<xsl:value-of select="$id"/>
			</xsl:attribute>
			<xsl:apply-templates mode="index_add_id">
				<xsl:with-param name="docid" select="$docid"/>
			</xsl:apply-templates>
		</xsl:copy>
		<!-- split <xref target="bm1" to="End" pagenumber="true"> to two xref:
		<xref target="bm1" pagenumber="true"> and <xref target="End" pagenumber="true"> -->
		<xsl:if test="@to">
			<xsl:value-of select="$en_dash"/>
			<xsl:copy>
				<xsl:copy-of select="@*"/>
				<xsl:attribute name="target"><xsl:value-of select="@to"/></xsl:attribute>
				<xsl:attribute name="id">
					<xsl:value-of select="$id"/><xsl:text>_to</xsl:text>
				</xsl:attribute>
				<xsl:apply-templates mode="index_add_id">
					<xsl:with-param name="docid" select="$docid"/>
				</xsl:apply-templates>
			</xsl:copy>
		</xsl:if>
	</xsl:template>

	<xsl:template match="@*|node()" mode="index_update">
		<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="index_update"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:indexsect//mn:li" mode="index_update">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="index_update"/>
			<xsl:apply-templates select="node()[not(self::mn:fmt-name)][1]" mode="process_li_element"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:indexsect//mn:li/node()" mode="process_li_element" priority="2">
		<xsl:param name="element"/>
		<xsl:param name="remove" select="'false'"/>
		<xsl:param name="target"/>
		<!-- <node></node> -->
		<xsl:choose>
			<xsl:when test="self::text()  and (normalize-space(.) = ',' or normalize-space(.) = $en_dash) and $remove = 'true'">
				<!-- skip text (i.e. remove it) and process next element -->
				<!-- [removed_<xsl:value-of select="."/>] -->
				<xsl:apply-templates select="following-sibling::node()[1]" mode="process_li_element">
					<xsl:with-param name="target"><xsl:value-of select="$target"/></xsl:with-param>
				</xsl:apply-templates>
			</xsl:when>
			<xsl:when test="self::text()">
				<xsl:value-of select="."/>
				<xsl:apply-templates select="following-sibling::node()[1]" mode="process_li_element"/>
			</xsl:when>
			<xsl:when test="self::* and local-name(.) = 'fmt-xref'">
				<xsl:variable name="id" select="@id"/>

				<xsl:variable name="id_next" select="following-sibling::mn:fmt-xref[1]/@id"/>
				<xsl:variable name="id_prev" select="preceding-sibling::mn:fmt-xref[1]/@id"/>

				<xsl:variable name="pages_">
					<xsl:for-each select="$index/index/item[@id = $id or @id = $id_next or @id = $id_prev]">
						<xsl:choose>
							<xsl:when test="@id = $id">
								<page><xsl:value-of select="."/></page>
							</xsl:when>
							<xsl:when test="@id = $id_next">
								<page_next><xsl:value-of select="."/></page_next>
							</xsl:when>
							<xsl:when test="@id = $id_prev">
								<page_prev><xsl:value-of select="."/></page_prev>
							</xsl:when>
						</xsl:choose>
					</xsl:for-each>
				</xsl:variable>
				<xsl:variable name="pages" select="xalan:nodeset($pages_)"/>

				<!-- <xsl:variable name="page" select="$index/index/item[@id = $id]"/> -->
				<xsl:variable name="page" select="$pages/page"/>
				<!-- <xsl:variable name="page_next" select="$index/index/item[@id = $id_next]"/> -->
				<xsl:variable name="page_next" select="$pages/page_next"/>
				<!-- <xsl:variable name="page_prev" select="$index/index/item[@id = $id_prev]"/> -->
				<xsl:variable name="page_prev" select="$pages/page_prev"/>

				<xsl:choose>
					<!-- 2nd pass -->
					<!-- if page is equal to page for next and page is not the end of range -->
					<xsl:when test="$page != '' and $page_next != '' and $page = $page_next and not(contains($page, '_to'))">  <!-- case: 12, 12-14 -->
						<!-- skip element (i.e. remove it) and remove next text ',' -->
						<!-- [removed_xref] -->

						<xsl:apply-templates select="following-sibling::node()[1]" mode="process_li_element">
							<xsl:with-param name="remove">true</xsl:with-param>
							<xsl:with-param name="target">
								<xsl:choose>
									<xsl:when test="$target != ''"><xsl:value-of select="$target"/></xsl:when>
									<xsl:otherwise><xsl:value-of select="@target"/></xsl:otherwise>
								</xsl:choose>
							</xsl:with-param>
						</xsl:apply-templates>
					</xsl:when>

					<xsl:when test="$page != '' and $page_prev != '' and $page = $page_prev and contains($page_prev, '_to')"> <!-- case: 12-14, 14, ... -->
						<!-- remove xref -->
						<xsl:apply-templates select="following-sibling::node()[1]" mode="process_li_element">
							<xsl:with-param name="remove">true</xsl:with-param>
						</xsl:apply-templates>
					</xsl:when>

					<xsl:otherwise>
						<xsl:apply-templates select="." mode="xref_copy">
							<xsl:with-param name="target" select="$target"/>
						</xsl:apply-templates>
						<xsl:apply-templates select="following-sibling::node()[1]" mode="process_li_element"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:when test="self::* and local-name(.) = 'ul'">
				<!-- ul -->
				<xsl:apply-templates select="." mode="index_update"/>
			</xsl:when>
			<xsl:otherwise>
			 <xsl:apply-templates select="." mode="xref_copy">
					<xsl:with-param name="target" select="$target"/>
				</xsl:apply-templates>
				<xsl:apply-templates select="following-sibling::node()[1]" mode="process_li_element"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="@*|node()" mode="xref_copy">
		<xsl:param name="target"/>
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="xref_copy"/>
			<xsl:if test="$target != '' and not(xalan:nodeset($bookmark_in_fn)//bookmark[. = $target])">
				<xsl:attribute name="target"><xsl:value-of select="$target"/></xsl:attribute>
			</xsl:if>
			<xsl:apply-templates select="node()" mode="xref_copy"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template name="generateIndexXrefId">
		<xsl:param name="docid"/>

		<xsl:variable name="level" select="count(ancestor::mn:ul)"/>

		<xsl:variable name="docid_curr">
			<xsl:value-of select="$docid"/>
			<xsl:if test="normalize-space($docid) = ''"><xsl:call-template name="getDocumentId"/></xsl:if>
		</xsl:variable>

		<xsl:variable name="item_number">
			<xsl:number count="mn:li[ancestor::mn:indexsect]" level="any"/>
		</xsl:variable>
		<xsl:variable name="xref_number"><xsl:number count="mn:fmt-xref"/></xsl:variable>
		<xsl:value-of select="concat($docid_curr, '_', $item_number, '_', $xref_number)"/> <!-- $level, '_',  -->
	</xsl:template>

	<xsl:template match="mn:indexsect/mn:fmt-title | mn:indexsect/mn:title" priority="4">
		<fo:block xsl:use-attribute-sets="indexsect-title-style">
			<xsl:call-template name="refine_indexsect-title-style"/>
			<!-- Index -->
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:indexsect/mn:clause/mn:fmt-title | mn:indexsect/mn:clause/mn:title" priority="4">
		<!-- Letter A, B, C, ... -->
		<fo:block xsl:use-attribute-sets="indexsect-clause-title-style">
			<xsl:call-template name="refine_indexsect-clause-title-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:indexsect/mn:clause" priority="4">
		<xsl:apply-templates/>
		<fo:block>
			<xsl:if test="following-sibling::mn:clause">
				<fo:block> </fo:block>
			</xsl:if>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:indexsect//mn:ul" priority="4">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:indexsect//mn:li" priority="4">
		<xsl:variable name="level" select="count(ancestor::mn:ul)"/>
		<fo:block start-indent="{5 * $level}mm" text-indent="-5mm">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:indexsect//mn:li/text()">
		<!-- to split by '_' and other chars -->
		<xsl:call-template name="add-zero-spaces-java"/>
	</xsl:template>

	<xsl:template match="mn:table/mn:bookmark" priority="2"/>

	<xsl:template match="mn:bookmark" name="bookmark">
		<xsl:variable name="bookmark_id" select="@id"/>
		<xsl:choose>
			<!-- Example:
				<fmt-review-start id="_7ef81cf7-3f6c-4ed4-9c1f-1ba092052bbd" source="_dda23915-8574-ef1e-29a1-822d465a5b97" target="_ecfb2210-3b1b-46a2-b63a-8b8505be6686" end="_dda23915-8574-ef1e-29a1-822d465a5b97" author="" date="2025-03-24T00:00:00Z"/>
				<bookmark id="_dda23915-8574-ef1e-29a1-822d465a5b97"/>
				<fmt-review-end id="_f336a8d0-08a8-4b7f-a1aa-b04688ed40c1" source="_dda23915-8574-ef1e-29a1-822d465a5b97" target="_ecfb2210-3b1b-46a2-b63a-8b8505be6686" start="_dda23915-8574-ef1e-29a1-822d465a5b97" author="" date="2025-03-24T00:00:00Z"/> -->
			<xsl:when test="1 = 2 and preceding-sibling::node()[self::mn:fmt-annotation-start][@source = $bookmark_id] and        following-sibling::node()[self::mn:fmt-annotation-end][@source = $bookmark_id]">
				<!-- skip here, see the template 'fmt-review-start' -->
			</xsl:when>
			<xsl:otherwise>
				<xsl:choose>
					<xsl:when test="parent::mn:example or parent::mn:termexample or parent::mn:note or parent::mn:termnote">
						<fo:block font-size="1pt" line-height="0.1">
							<xsl:call-template name="fo_inline_bookmark">
								<xsl:with-param name="bookmark_id" select="$bookmark_id"/>
							</xsl:call-template>
						</fo:block>
					</xsl:when>
					<xsl:otherwise>
						<xsl:call-template name="fo_inline_bookmark">
							<xsl:with-param name="bookmark_id" select="$bookmark_id"/>
						</xsl:call-template>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="fo_inline_bookmark">
		<xsl:param name="bookmark_id"/>
		<!-- <fo:inline id="{@id}" font-size="1pt"/> -->
		<fo:inline id="{@id}" font-size="1pt" role="SKIP"><xsl:if test="preceding-sibling::node()[self::mn:fmt-annotation-start][@source = $bookmark_id] and      following-sibling::node()[self::mn:fmt-annotation-end][@source = $bookmark_id]"><xsl:attribute name="line-height">0.1</xsl:attribute></xsl:if><fo:wrapper role="artifact"><xsl:value-of select="$hair_space"/></fo:wrapper></fo:inline>
		<!-- we need to add zero-width space, otherwise this fo:inline is missing in IF xml -->
		<xsl:if test="not(following-sibling::node()[normalize-space() != ''])"><fo:inline font-size="1pt" role="SKIP"><fo:wrapper role="artifact"> </fo:wrapper></fo:inline></xsl:if>
	</xsl:template>
	<!-- =================== -->
	<!-- End of Index processing -->
	<!-- =================== -->

	<xsl:attribute-set name="form-checkbox-style">
		<xsl:attribute name="border">0.5pt solid black</xsl:attribute>
		<xsl:attribute name="background-color">yellow</xsl:attribute>
	</xsl:attribute-set>

	<xsl:variable name="METANORMA_FORM_START_PREFIX">_metanorma_form_start</xsl:variable>
	<xsl:variable name="METANORMA_FORM_ITEM_PREFIX">_metanorma_form_item_</xsl:variable>
	<xsl:variable name="METANORMA_FORM_ITEM_BORDER">1pt solid black</xsl:variable>

	<!-- =================== -->
	<!-- Form's elements processing -->
	<!-- =================== -->
	<xsl:template match="mn:form">
		<fo:block>
			<fo:inline>
				<xsl:attribute name="id"><xsl:value-of select="concat($METANORMA_FORM_START_PREFIX, '___', @id, '___', @name)"/></xsl:attribute>
				<xsl:value-of select="$hair_space"/>
			</fo:inline>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:form//mn:label">
		<fo:inline><xsl:apply-templates/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:form//mn:input[@type = 'text']">
		<!-- add helper id for mn2pdf class FOPIFFormsHandler  (_metanorma_form_item_border_) -->
		<fo:inline>
			<xsl:call-template name="set_id_metanorma_form_item">
				<xsl:with-param name="add_border_prefix">true</xsl:with-param>
			</xsl:call-template>
			<xsl:value-of select="$hair_space"/>
		</fo:inline>
		<fo:inline border="{$METANORMA_FORM_ITEM_BORDER}"><!-- don't remove, this border needs for mn2pdf FOPIFFormsHandler -->
			<fo:inline>
				<xsl:call-template name="set_id_metanorma_form_item"/>
				<xsl:call-template name="text_input"/>
			</fo:inline>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:form//mn:input[@type = 'date' or @type = 'file' or @type = 'password']">
		<fo:inline>
			<xsl:call-template name="text_input"/>
		</fo:inline>
	</xsl:template>

	<xsl:template name="text_input">
		<xsl:variable name="count">
			<xsl:choose>
				<xsl:when test="normalize-space(@maxlength) != ''"><xsl:value-of select="@maxlength"/></xsl:when>
				<xsl:when test="normalize-space(@size) != ''"><xsl:value-of select="@size"/></xsl:when>
				<xsl:otherwise>10</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:call-template name="repeat">
			<xsl:with-param name="char" select="'_'"/>
			<xsl:with-param name="count" select="$count"/>
		</xsl:call-template>
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="mn:form//mn:input[@type = 'button']">
		<xsl:variable name="caption">
			<xsl:choose>
				<xsl:when test="normalize-space(@value) != ''"><xsl:value-of select="@value"/></xsl:when>
				<xsl:otherwise>BUTTON</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<fo:inline>[<xsl:value-of select="$caption"/>]</fo:inline>
	</xsl:template>

	<xsl:template match="mn:form//mn:input[@type = 'checkbox']">
		<xsl:variable name="form_item_type">checkbox</xsl:variable>
		<!-- add helper id for mn2pdf class FOPIFFormsHandler  (_metanorma_form_item_border_) -->
		<fo:inline>
			<xsl:call-template name="set_id_metanorma_form_item">
				<xsl:with-param name="form_item_type" select="$form_item_type"/>
				<xsl:with-param name="add_border_prefix">true</xsl:with-param>
			</xsl:call-template>
			<xsl:value-of select="$hair_space"/>
		</fo:inline>

		<fo:inline border="{$METANORMA_FORM_ITEM_BORDER}"><!-- don't remove 'border', this border needs for mn2pdf FOPIFFormsHandler -->
			<xsl:call-template name="set_id_metanorma_form_item">
				<xsl:with-param name="form_item_type" select="$form_item_type"/>
			</xsl:call-template>
			<fo:instream-foreign-object fox:alt-text="Box" baseline-shift="-10%" fox:placement="Inline">
				<xsl:attribute name="height">3.5mm</xsl:attribute>
				<xsl:attribute name="content-width">100%</xsl:attribute>
				<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
				<xsl:attribute name="scaling">uniform</xsl:attribute>
				<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80">
					<polyline points="0,0 80,0 80,80 0,80 0,0" stroke="black" stroke-width="5" fill="white"/>
				</svg>
			</fo:instream-foreign-object>
		</fo:inline><fo:inline padding-right="1mm"><xsl:value-of select="$zero_width_space"/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:form//mn:input[@type = 'radio']">
		<xsl:variable name="form_item_type">radiobutton</xsl:variable>
		<!-- add helper id for mn2pdf class FOPIFFormsHandler  (_metanorma_form_item_border_) -->
		<fo:inline>
			<xsl:call-template name="set_id_metanorma_form_item">
				<xsl:with-param name="form_item_type" select="$form_item_type"/>
				<xsl:with-param name="add_border_prefix">true</xsl:with-param>
			</xsl:call-template>
			<xsl:value-of select="$hair_space"/>
		</fo:inline>

		<fo:inline border="{$METANORMA_FORM_ITEM_BORDER}"><!-- don't remove 'border', this border needs for mn2pdf FOPIFFormsHandler -->
			<xsl:call-template name="set_id_metanorma_form_item">
				<xsl:with-param name="form_item_type" select="$form_item_type"/>
			</xsl:call-template>
			<fo:instream-foreign-object fox:alt-text="Box" baseline-shift="-10%" fox:placement="Inline">
				<xsl:attribute name="height">3.5mm</xsl:attribute>
				<xsl:attribute name="content-width">100%</xsl:attribute>
				<xsl:attribute name="content-width">scale-down-to-fit</xsl:attribute>
				<xsl:attribute name="scaling">uniform</xsl:attribute>
				<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80">
					<circle cx="40" cy="40" r="30" stroke="black" stroke-width="5" fill="white"/>
					<circle cx="40" cy="40" r="15" stroke="black" stroke-width="5" fill="white"/>
				</svg>
			</fo:instream-foreign-object>
		</fo:inline>
		<fo:inline padding-right="1mm"><xsl:value-of select="$zero_width_space"/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:form//mn:select">
		<fo:inline>
			<xsl:call-template name="text_input"/>
		</fo:inline>
	</xsl:template>

	<xsl:template match="mn:form//mn:textarea">
		<fo:block-container border="{$METANORMA_FORM_ITEM_BORDER}" width="50%">
			<fo:block> </fo:block>
		</fo:block-container>
	</xsl:template>

	<xsl:template name="set_id_metanorma_form_item">
		<xsl:param name="form_item_type">textfield</xsl:param>
		<xsl:param name="add_border_prefix">false</xsl:param>
		<xsl:variable name="border_prefix"><xsl:if test="normalize-space($add_border_prefix) = 'true'">border_</xsl:if></xsl:variable>
		<xsl:if test="@id">
			<!-- _metanorma_form_item_border____form_item_type___id___name___value -->
			<!-- split by '___': [2] - form_item_type, [3] - id, [4] - name, [5] - value -->
			<xsl:variable name="value">
				<xsl:choose>
					<xsl:when test="@type = 'checkbox'"><xsl:value-of select="normalize-space(@checked = 'true')"/><!-- true or false --></xsl:when>
					<xsl:otherwise><xsl:value-of select="@value"/></xsl:otherwise>
				</xsl:choose>
			</xsl:variable>
			<xsl:attribute name="id"><xsl:value-of select="concat($METANORMA_FORM_ITEM_PREFIX, $border_prefix, '___', $form_item_type, '___', @id, '___', @name, '___', $value)"/></xsl:attribute>
		</xsl:if>
	</xsl:template>

	<!-- =================== -->
	<!-- End Form's elements processing -->
	<!-- =================== -->

	<xsl:attribute-set name="toc-container-style">
		<xsl:attribute name="role">Sect</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-container-style">
	</xsl:template>

	<xsl:attribute-set name="toc-style">
		<xsl:attribute name="line-height">115%</xsl:attribute>
		<xsl:attribute name="role">SKIP</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_corporate_blue"/></xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-top">6mm</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-style">
		<xsl:copy-of select="@id"/>
	<?extend?>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_information_paper">
			<xsl:attribute name="color">black</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="toc-title-style">
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="font-size">12pt</xsl:attribute>
		<xsl:attribute name="margin-top">4pt</xsl:attribute>
		<xsl:attribute name="margin-bottom">7.5pt</xsl:attribute>
		<xsl:attribute name="role">H1</xsl:attribute>
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-size">28pt</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_toc_title"/></xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-bottom">0</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-transform">uppercase</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-title-style">
	</xsl:template>

	<xsl:attribute-set name="toc-title-page-style">
	</xsl:attribute-set> <!-- toc-title-page-style -->

	<xsl:template name="refine_toc-title-page-style">
	</xsl:template>

	<xsl:attribute-set name="toc-item-block-style">
		<xsl:attribute name="provisional-distance-between-starts">10mm</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-item-block-style">
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-transform">
			<xsl:choose>
				<!-- the guide-family ToCs print entries in caps; the manual and
					report ToCs keep the authored title case; the leaflet prints
					its deeper levels in source case -->
				<xsl:when test="$iala_is_information_paper and @level &gt; 1">none</xsl:when>
				<xsl:when test="$iala_is_model_course and @level &gt; 2">none</xsl:when>
				<xsl:when test="$iala_is_report or $iala_is_manual">none</xsl:when>
				<xsl:when test="@level &lt;= 2">uppercase</xsl:when>
				<xsl:otherwise>none</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="line-height">
			<xsl:choose>
				<!-- the published model-course contents run at generous
					leading with a margin per entry, spreading over two pages -->
				<xsl:when test="$iala_is_model_course">1.9</xsl:when>
				<xsl:otherwise>1.4</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_model_course">
			<xsl:attribute name="margin-top">12pt</xsl:attribute>
		</xsl:if>
		
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="provisional-distance-between-starts">
			<xsl:choose>
				<xsl:when test="@root = 'preface'">0mm</xsl:when>
				<xsl:when test="@root = 'annex' and @level = 1">0mm</xsl:when>
				<xsl:when test="@section = ''">0mm</xsl:when>
				<xsl:when test="@level = 1">7mm</xsl:when>
				<xsl:when test="@level = 2">12mm</xsl:when>
				<xsl:when test="@level = 3">13mm</xsl:when>
				<xsl:otherwise>15mm</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
		
		<!-- <xsl:if test="@level = 2">-->
			<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-top">2pt</xsl:attribute>
		<!-- </xsl:if> -->
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level = 1">
			<xsl:attribute name="font-weight">bold</xsl:attribute>
			<xsl:if test="$iala_is_model_course">
				<xsl:attribute name="font-size">9pt</xsl:attribute>
				<xsl:if test="starts-with(mnx:title, 'Part ')">
					<xsl:attribute name="font-size">16pt</xsl:attribute>
					<xsl:attribute name="color"><xsl:value-of select="$color_toc_title"/></xsl:attribute>
					<xsl:attribute name="margin-top">12pt</xsl:attribute>
					<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
					<xsl:attribute name="keep-with-next">always</xsl:attribute>
				</xsl:if>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level = 2">
			<xsl:if test="$iala_is_model_course">
				<xsl:attribute name="font-size">9pt</xsl:attribute>
				<xsl:attribute name="font-weight">bold</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level &gt;= 3">
			<xsl:attribute name="font-size">9pt</xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level &gt;= 3">
			<xsl:attribute name="margin-top">1.5pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level &gt;= 3 and not(preceding-sibling::mnx:item)">
			<xsl:attribute name="margin-top">0pt</xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level &gt;= 3">
			<xsl:attribute name="margin-left">7mm</xsl:attribute>
			
			<xsl:if test="$iala_is_model_course">
				<xsl:attribute name="margin-left">0mm</xsl:attribute>
				<xsl:if test="@level &gt;= 4">
					<xsl:attribute name="margin-left">7mm</xsl:attribute>
				</xsl:if>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_information_paper">
			<xsl:attribute name="space-after">12pt</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="toc-item-style">
		<xsl:attribute name="role">TOCI</xsl:attribute>
		<xsl:attribute name="role">SKIP</xsl:attribute>
		<xsl:attribute name="text-align-last">justify</xsl:attribute>
		<xsl:attribute name="margin-left">12mm</xsl:attribute>
		<xsl:attribute name="text-indent">-12mm</xsl:attribute>
	</xsl:attribute-set> <!-- END: toc-item-style -->

	<xsl:template name="refine_toc-item-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-left">0mm</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-indent">0mm</xsl:attribute>
	</xsl:template> <!-- END: refine_toc-item-style -->

	<xsl:attribute-set name="toc-leader-style">
		<xsl:attribute name="font-size">9pt</xsl:attribute>
		<xsl:attribute name="font-weight">normal</xsl:attribute>
		<xsl:attribute name="leader-pattern">dots</xsl:attribute>
	</xsl:attribute-set> <!-- END: toc-leader-style -->

	<xsl:template name="refine_toc-leader-style">
	<?extend?>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_information_paper">
			<xsl:attribute name="leader-pattern">space</xsl:attribute>
		</xsl:if>
	<?extend?>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level = 1">
			<xsl:attribute name="font-weight">bold</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="@level &lt;= 2">
			<xsl:attribute name="font-size">11pt</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="toc-pagenumber-style">
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-pagenumber-style">
	</xsl:template>

	<!-- List of Figures, Tables, Examples -->
	<xsl:attribute-set name="toc-listof-title-style">
		<xsl:attribute name="role">H2</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="margin-top">6pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-listof-title-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-size">20pt</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-weight">bold</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-top">9mm</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-bottom">6mm</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_toc_title"/></xsl:attribute>
		<!-- the manual's combined LIST OF TABLES AND FIGURES prints in the
				Contents tail at the heading size of the section lists; the
				report's page placement is handled by insertListsOf -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_manual">
			<xsl:attribute name="font-size">14pt</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:attribute-set name="toc-listof-item-block-style">
	</xsl:attribute-set>

	<xsl:template name="refine_toc-listof-item-block-style">
	</xsl:template>

	<xsl:attribute-set name="toc-listof-item-style">
		<xsl:attribute name="role">TOCI</xsl:attribute>
		<xsl:attribute name="text-align-last">justify</xsl:attribute>
		<xsl:attribute name="margin-left">12mm</xsl:attribute>
		<xsl:attribute name="text-indent">-12mm</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_toc-listof-item-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin-left">0mm</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-indent">0mm</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="line-height">1.4</xsl:attribute>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="font-style">italic</xsl:attribute>
	</xsl:template>

	<xsl:template name="processPrefaceSectionsDefault_Contents">
		<xsl:variable name="nodes_preface_">
			<xsl:for-each select="/*/mn:preface/*[not(self::mn:note or self::mn:admonition)]"> <!--  or @type = 'toc' -->
				<node id="{@id}"/>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable name="nodes_preface" select="xalan:nodeset($nodes_preface_)"/>

		<xsl:for-each select="/*/mn:preface/*[not(self::mn:note or self::mn:admonition)]"> <!--  or @type = 'toc' -->
			<xsl:sort select="@displayorder" data-type="number"/>

			<!-- process Section's title -->
			<xsl:variable name="preceding-sibling_id" select="$nodes_preface/node[@id = current()/@id]/preceding-sibling::node[1]/@id"/>
			<xsl:if test="$preceding-sibling_id != ''">
				<xsl:apply-templates select="parent::*/*[@type = 'section-title' and @id = $preceding-sibling_id and not(@displayorder)]" mode="contents_no_displayorder"/>
			</xsl:if>

			<xsl:apply-templates select="." mode="contents"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template match="*[@type = 'toc'][mn:title or mn:fmt-title]" mode="contents" priority="2">
		<xsl:variable name="title">
			<xsl:call-template name="getName"/>
		</xsl:variable>
		<xsl:variable name="root">
			<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
			<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
		</xsl:variable>
		<mnx:item id="{@id}" level="1" section="" type="toc" root="{$root}" display="false">
			<mnx:title>
				<xsl:apply-templates select="xalan:nodeset($title)" mode="contents_item">
					<xsl:with-param name="element" select="$root"/>
				</xsl:apply-templates>
			</mnx:title>
		</mnx:item>
	</xsl:template>

	<xsl:template name="processMainSectionsDefault_Contents">
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="nodes_sections_">
			<xsl:for-each select="/*/mn:sections/*">
				<node id="{@id}"/>
			</xsl:for-each>
		</xsl:variable>
		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="nodes_sections" select="xalan:nodeset($nodes_sections_)"/>
		
		<xsl:for-each xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" select="/*/mn:sections/* | /*/mn:bibliography/mn:references[@normative='true'] |    /*/mn:bibliography/mn:clause[mn:references[@normative='true']]">
			<xsl:sort select="@displayorder" data-type="number"/>
			<!-- process Section's title -->
			<xsl:variable name="preceding-sibling_id" select="$nodes_sections/node[@id = current()/@id]/preceding-sibling::node[1]/@id"/>
			<xsl:if test="$preceding-sibling_id != ''">
				<xsl:apply-templates select="parent::*/*[@type = 'section-title' and @id = $preceding-sibling_id and not(@displayorder)]" mode="contents_no_displayorder"/>
			</xsl:if>
			<xsl:apply-templates select="." mode="contents"/>
		</xsl:for-each>
		
		<xsl:for-each xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" select="/*/mn:bibliography/*[not(@normative='true') and not(mn:references[@normative='true'])][count(.//mn:bibitem[not(@hidden) = 'true']) &gt; 0] |          /*/mn:bibliography/mn:clause[mn:references[not(@normative='true')]][count(.//mn:bibitem[not(@hidden) = 'true']) &gt; 0]">
			<xsl:apply-templates select="." mode="contents"/>
		</xsl:for-each>
		
		<xsl:for-each xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" select="/*/mn:annex">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:apply-templates select="." mode="contents"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="processTablesFigures_Contents">
		<xsl:param name="always"/>
		<xsl:if test="(//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='table']/mn:title) or normalize-space($always) = 'true'">
			<xsl:call-template name="processTables_Contents"/>
		</xsl:if>
		<xsl:if test="(//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='figure']/mn:title) or normalize-space($always) = 'true'">
			<xsl:call-template name="processFigures_Contents"/>
		</xsl:if>
		<xsl:if test="(//mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:toc[@type='example']/mn:title)">
			<xsl:call-template name="processExamples_Contents"/>
		</xsl:if>
	</xsl:template>

	<xsl:template name="processTables_Contents">
		<!-- List of Tables in the contents: suppressed for standards -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="not($iala_is_standard)">
			<mnx:tables>
				<xsl:for-each select="//mn:table[not(ancestor::mn:metanorma-extension)][@id and mn:fmt-name and normalize-space(@id) != ''][not($iala_guide_family) or mn:fmt-name/mn:semx[@element = 'name' or @element = 'title']]">
					<xsl:variable name="root">
						<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
						<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
					</xsl:variable>
					<xsl:variable name="fmt_name">
						<xsl:apply-templates select="mn:fmt-name" mode="update_xml_step1"/>
					</xsl:variable>
					<xsl:variable name="alt_text_">
						<xsl:apply-templates select="xalan:nodeset($fmt_name)/node()" mode="bookmarks"/>
					</xsl:variable>
					<xsl:variable name="alt_text" select="normalize-space(translate(normalize-space($alt_text_), concat($nbsp,$zero_width_space,$hair_space), ' '))"/>
					<mnx:table id="{@id}" alt-text="{$alt_text}" root="{$root}">
						<xsl:copy-of select="$fmt_name"/>
					</mnx:table>
				</xsl:for-each>
			</mnx:tables>
		</xsl:if>
	</xsl:template>

	<xsl:template name="processFigures_Contents">
		<!-- List of Figures in the contents: suppressed for standards -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="not($iala_is_standard)">
			<mnx:figures>
				<xsl:for-each select="(//mn:figure[@id and mn:fmt-name and not(@unnumbered = 'true') and normalize-space(@id) != ''] | //*[@id and starts-with(mn:name, 'Figure ') and normalize-space(@id) != ''])[not($iala_guide_family) or mn:fmt-name/mn:semx[@element = 'name' or @element = 'title']]">
					<xsl:variable name="root">
						<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
						<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
					</xsl:variable>
					<xsl:variable name="fmt_name">
						<xsl:apply-templates select="mn:fmt-name" mode="update_xml_step1"/>
					</xsl:variable>
					<xsl:variable name="alt_text_">
						<xsl:apply-templates select="xalan:nodeset($fmt_name)/node()" mode="bookmarks"/>
					</xsl:variable>
					<xsl:variable name="alt_text" select="normalize-space(translate(normalize-space($alt_text_), concat($nbsp,$zero_width_space,$hair_space), ' '))"/>
					<mnx:figure id="{@id}" alt-text="{$alt_text}" root="{$root}">
						<xsl:copy-of select="$fmt_name"/>
					</mnx:figure>
				</xsl:for-each>
			</mnx:figures>
		</xsl:if>
	</xsl:template>

	<xsl:template name="processExamples_Contents">
		<mnx:examples>
			<xsl:for-each select="//mn:example[@id and mn:fmt-name and normalize-space(@id) != '']">
				<xsl:choose>
					<!-- https://github.com/metanorma/mn-native-pdf/issues/1116 -->
					<!-- example's will be processed from fmt-footnote-container -->
					<xsl:when test="ancestor::mn:fn and ancestor::mn:tr"><!--skip--></xsl:when>
					<xsl:otherwise>
						<!-- https://github.com/metanorma/metanorma-pdfa/issues/32#issuecomment-4929133938:
						//example/fmt-xref-label[@container] + //example/fmt-name/span[@class = 'fmt-caption-delim'] + //example/name, 
						with the last two elements dropped if //example/name does not exist. -->
						<xsl:variable name="example_name">
							<!-- <xsl:apply-templates select="mn:name/node()" mode="update_xml_step1"/> -->
							<xsl:apply-templates select="mn:fmt-name/mn:semx[@element = 'name']/node()" mode="update_xml_step1"/>
						</xsl:variable>
						<xsl:variable name="alt_text_">
							<xsl:apply-templates select="xalan:nodeset($example_name)/node()" mode="bookmarks"/>
						</xsl:variable>
						<xsl:variable name="alt_text" select="normalize-space(translate(normalize-space($alt_text_), concat($nbsp,$zero_width_space,$hair_space), ' '))"/>
						<xsl:variable name="root">
							<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
							<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
						</xsl:variable>

						<mnx:example id="{@id}" alt-text="{$alt_text_}" root="{$root}">
							<xsl:element name="fmt-name" namespace="{$namespace_full}">
								<xsl:call-template name="capitalize"><!-- https://github.com/metanorma/metanorma-pdfa/issues/72 -->
									<xsl:with-param name="str" select="mn:fmt-xref-label[@container]"/>
								</xsl:call-template>
								<xsl:if test="normalize-space($example_name) != ''">
									<xsl:value-of select="mn:fmt-name/mn:span[@class = 'fmt-caption-delim']"/>
									<xsl:copy-of select="$example_name"/>
								</xsl:if>
							</xsl:element>
						</mnx:example>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:for-each>
		</mnx:examples>
	</xsl:template>

	<xsl:template match="mn:figure/mn:name | mnx:figure/mn:name |                mn:table/mn:name | mnx:table/mn:name |               mn:example/mn:name | mnx:example/mn:name |               mn:permission/mn:name | mnx:permission/mn:name |               mn:recommendation/mn:name | mnx:recommendation/mn:name |               mn:requirement/mn:name | mnx:requirement/mn:name" mode="contents">
		<xsl:if test="not(following-sibling::*[1][self::mn:fmt-name])">
			<xsl:apply-templates mode="contents"/>
			<xsl:text> </xsl:text>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:title[following-sibling::*[1][self::mn:fmt-title]]" mode="contents"/>

	<xsl:template match="mn:figure/mn:fmt-name | mnx:figure/mn:fmt-name |               mn:table/mn:fmt-name | mnx:table/mn:fmt-name |               mn:example/mn:fmt-name | mnx:example/mn:fmt-name |               mn:permission/mn:fmt-name | mnx:permission/mn:fmt-name |               mn:recommendation/mn:fmt-name | mnx:recommendation/mn:fmt-name |               mn:requirement/mn:fmt-name | mnx:requirement/mn:fmt-name" mode="contents">
		<xsl:apply-templates mode="contents"/>
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="mn:figure/mn:name | mnx:figure/mn:name |                mn:table/mn:name | mnx:table/mn:name |               mn:example/mn:name | mnx:example/mn:name |               mn:permission/mn:name | mnx:permission/mn:name |               mn:recommendation/mn:name | mnx:recommendation/mn:name |               mn:requirement/mn:name | mnx:requirement/mn:name |               mn:sourcecode/mn:name" mode="bookmarks">
		<xsl:if test="not(following-sibling::*[1][self::mn:fmt-name])">
			<xsl:apply-templates mode="bookmarks"/>
			<xsl:text> </xsl:text>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:figure/mn:fmt-name | mnx:figure/mn:fmt-name |                mn:table/mn:fmt-name | mnx:table/mn:fmt-name |                mn:example/mn:fmt-name | mnx:example/mn:fmt-name |                mn:permission/mn:fmt-name | mnx:permission/mn:fmt-name |                mn:recommendation/mn:fmt-name | mnx:recommendation/mn:fmt-name |                mn:requirement/mn:fmt-name | mnx:requirement/mn:fmt-name |                mn:sourcecode/mn:fmt-name | mnx:sourcecode/mn:fmt-name" mode="bookmarks">
		<xsl:apply-templates mode="bookmarks"/>
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="*[self::mn:figure or self::mn:table or self::mn:example or self::mn:permission or self::mn:recommendation or self::mn:requirement]/mn:name/text() |    *[self::mnx:figure or self::mnx:table or self::mnx:example or self::mnx:permission or self::mnx:recommendation or self::mnx:requirement]/mn:name/text()" mode="contents" priority="2">
		<xsl:if test="not(../following-sibling::*[1][self::mn:fmt-name])">
			<xsl:value-of select="."/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="*[self::mn:figure or self::mn:table or self::mn:example or self::mn:permission or self::mn:recommendation or self::mn:requirement]/mn:fmt-name/text() |   *[self::mnx:figure or self::mnx:table or self::mnx:example or self::mnx:permission or self::mnx:recommendation or self::mnx:requirement]/mn:fmt-name/text()" mode="contents" priority="2">
		<xsl:value-of select="."/>
	</xsl:template>

	<xsl:template match="*[self::mn:figure or self::mn:table or self::mn:example or self::mn:permission or self::mn:recommendation or self::mn:requirement or self::mn:sourcecode]/mn:name//text() |    *[self::mnx:figure or self::mnx:table or self::mnx:example or self::mnx:permission or self::mnx:recommendation or self::mnx:requirement or self::mnx:sourcecode]/mn:name//text()" mode="bookmarks" priority="2">
		<xsl:if test="not(../following-sibling::*[1][self::mn:fmt-name])">
			<xsl:value-of select="."/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="*[self::mn:figure or self::mn:table or self::mn:example or self::mn:permission or self::mn:recommendation or self::mn:requirement or self::mn:sourcecode]/mn:fmt-name//text() |    *[self::mnx:figure or self::mnx:table or self::mnx:example or self::mnx:permission or self::mnx:recommendation or self::mnx:requirement or self::mnx:sourcecode]/mn:fmt-name//text()" mode="bookmarks" priority="2">
		<xsl:value-of select="."/>
	</xsl:template>

	<xsl:template match="mn:add/text()" mode="bookmarks" priority="3"> <!-- mn:add[starts-with(., $ace_tag)] -->
		<xsl:choose>
			<xsl:when test="starts-with(normalize-space(..), $ace_tag)"><!-- skip --></xsl:when>
			<xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="node()" mode="contents">
		<xsl:apply-templates mode="contents"/>
	</xsl:template>

	<!-- special case: ignore preface/section-title and sections/section-title without @displayorder  -->
	<xsl:template match="*[self::mn:preface or self::mn:sections]/mn:p[@type = 'section-title' and not(@displayorder)]" priority="3" mode="contents"/>
	<!-- process them by demand (mode="contents_no_displayorder") -->
	<xsl:template match="mn:p[@type = 'section-title' and not(@displayorder)]" mode="contents_no_displayorder">
		<xsl:call-template name="contents_section-title"/>
	</xsl:template>
	<xsl:template match="mn:p[@type = 'section-title']" mode="contents_in_clause">
		<xsl:call-template name="contents_section-title"/>
	</xsl:template>

	<!-- special case: ignore section-title if @depth different than @depth of parent clause, or @depth of parent clause = 1 -->
	<xsl:template match="mn:clause/mn:p[@type = 'section-title' and (@depth != ../*[self::mn:title or self::mn:fmt-title]/@depth or ../*[self::mn:title or self::mn:fmt-title]/@depth = 1)]" priority="3" mode="contents"/>

	<xsl:template match="mn:p[@type = 'floating-title' or @type = 'section-title']" priority="2" name="contents_section-title" mode="contents">
		<xsl:variable name="level">
			<xsl:call-template name="getLevel">
				<xsl:with-param name="depth" select="@depth"/>
			</xsl:call-template>
		</xsl:variable>

		<xsl:variable name="section">
			<xsl:choose>
				<xsl:when test="@type = 'section-title'"/>
				<xsl:when test="mn:span[@class = 'fmt-caption-delim']">
					<xsl:value-of select="mn:span[@class = 'fmt-caption-delim'][1]/preceding-sibling::node()"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="mn:tab[1]/preceding-sibling::node()"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="type"><xsl:value-of select="@type"/></xsl:variable>

		<xsl:variable name="display">
			<xsl:choose>
				<xsl:when test="normalize-space(@id) = ''">false</xsl:when>
				<xsl:when test="$level &lt;= $toc_level">true</xsl:when>
				<xsl:otherwise>false</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="skip">false</xsl:variable>

		<xsl:if test="$skip = 'false'">

			<xsl:variable name="title">
				<xsl:choose>
					<!-- https://github.com/metanorma/mn-native-pdf/issues/770 -->
					<xsl:when test="mn:span[@class = 'fmt-caption-delim']">
						<xsl:choose>
							<xsl:when test="@type = 'section-title'">
								<xsl:value-of select="mn:span[@class = 'fmt-caption-delim'][1]/preceding-sibling::node()"/>
								<xsl:text>: </xsl:text>
								<xsl:copy-of select="mn:span[@class = 'fmt-caption-delim'][1]/following-sibling::node()[not(self::mn:fmt-xref-label)]"/>
							</xsl:when>
							<xsl:otherwise>
								<xsl:copy-of select="mn:span[@class = 'fmt-caption-delim'][1]/following-sibling::node()[not(self::mn:fmt-xref-label)]"/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:when>
					<xsl:when test="mn:tab">
						<xsl:choose>
							<xsl:when test="@type = 'section-title'">
								<xsl:value-of select="mn:tab[1]/preceding-sibling::node()"/>
								<xsl:text>: </xsl:text>
								<xsl:copy-of select="mn:tab[1]/following-sibling::node()"/>
							</xsl:when>
							<xsl:otherwise>
								<xsl:copy-of select="mn:tab[1]/following-sibling::node()"/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:when>
					<xsl:otherwise>
						<xsl:copy-of select="node()"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>

			<xsl:variable name="root">
				<xsl:if test="ancestor-or-self::mn:preface">preface</xsl:if>
				<xsl:if test="ancestor-or-self::mn:annex">annex</xsl:if>
			</xsl:variable>

			<mnx:item id="{@id}" level="{$level}" section="{$section}" type="{$type}" root="{$root}" display="{$display}">
				<mnx:title>
					<xsl:apply-templates select="xalan:nodeset($title)" mode="contents_item"/>
				</mnx:title>
			</mnx:item>
		</xsl:if>
	</xsl:template>

	<xsl:template match="node()" mode="bookmarks">
		<xsl:apply-templates mode="bookmarks"/>
	</xsl:template>

	<xsl:template match="mn:stem" mode="contents"/>

	<xsl:template match="*[self::mn:title or self::mn:name or self::mn:fmt-title or self::mn:fmt-name]//mn:fmt-stem" mode="contents">
		<xsl:apply-templates select="."/>
	</xsl:template>

	<!-- prevent missing stem for table and figures in ToC -->
	<xsl:template match="*[self::mn:name or self::mn:fmt-name]//mn:stem" mode="contents">
		<xsl:if test="not(following-sibling::*[1][self::mn:fmt-stem])">
			<xsl:apply-templates select="."/>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:references[@hidden='true']" mode="contents" priority="3"/>

	<xsl:template match="mn:references/mn:bibitem" mode="contents"/>

	<!-- Note: to enable the addition of character span markup with semantic styling for DIS Word output -->
	<xsl:template match="mn:span" mode="contents">
		<xsl:apply-templates mode="contents"/>
	</xsl:template>

	<xsl:template match="mn:semx" mode="contents">
		<xsl:apply-templates mode="contents"/>
	</xsl:template>

	<xsl:template match="mn:concept" mode="contents"/>
	<xsl:template match="mn:eref" mode="contents"/>
	<xsl:template match="mn:xref" mode="contents"/>
	<xsl:template match="mn:link" mode="contents"/>
	<xsl:template match="mn:origin" mode="contents"/>
	<xsl:template match="mn:erefstack" mode="contents"/>

	<xsl:template match="mn:requirement |             mn:recommendation |              mn:permission" mode="contents" priority="3"/>

	<xsl:template match="mn:stem" mode="bookmarks"/>
	<xsl:template match="mn:fmt-stem" mode="bookmarks">
		<xsl:apply-templates mode="bookmarks"/>
	</xsl:template>

	<xsl:template match="*[local-name() = 'math']" mode="bookmarks">
		<xsl:value-of select="normalize-space(.)"/>
	</xsl:template>
	<xsl:template match="mn:asciimath" mode="bookmarks"/>

	<!-- Note: to enable the addition of character span markup with semantic styling for DIS Word output -->
	<xsl:template match="mn:span" mode="bookmarks">
		<xsl:apply-templates mode="bookmarks"/>
	</xsl:template>

	<xsl:template match="mn:semx" mode="bookmarks">
		<xsl:apply-templates mode="bookmarks"/>
	</xsl:template>

	<xsl:template match="mn:concept" mode="bookmarks"/>
	<xsl:template match="mn:eref" mode="bookmarks"/>
	<xsl:template match="mn:xref" mode="bookmarks"/>
	<xsl:template match="mn:link" mode="bookmarks"/>
	<xsl:template match="mn:origin" mode="bookmarks"/>
	<xsl:template match="mn:erefstack" mode="bookmarks"/>

	<xsl:template match="mn:requirement |             mn:recommendation |              mn:permission" mode="bookmarks" priority="3"/>

	<xsl:template match="mn:fmt-link" mode="bookmarks">
		<!-- apply template from common.link.xsl -->
		<xsl:variable name="link"><xsl:apply-templates select="."/></xsl:variable>
		<xsl:value-of select="normalize-space($link)"/>
	</xsl:template>

	<xsl:template match="mn:image" mode="bookmarks"/>

	<xsl:template match="mn:image[normalize-space(@alt) != '']" mode="bookmarks">
		<xsl:value-of select="concat('[', normalize-space(@alt), ']')"/>
	</xsl:template>

	<xsl:template match="mnx:item" mode="bookmarks">
		<xsl:apply-templates mode="bookmarks"/>
	</xsl:template>

	<xsl:template match="mnx:item[@id != '']" mode="bookmarks">
		<fo:bookmark internal-destination="{@id}" starting-state="hide">
			<fo:bookmark-title>
				<xsl:if test="@section != ''">
					<xsl:value-of select="@section"/>
					<xsl:text> </xsl:text>
				</xsl:if>
				<xsl:variable name="title">
					<xsl:if test="1 = 2">
					<xsl:for-each select="mnx:title/node()">
						<xsl:choose>
							<xsl:when test="local-name() = 'add' and starts-with(., $ace_tag)"><!-- skip --></xsl:when>
							<xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
					</xsl:if>
					<xsl:apply-templates select="mnx:title/node()" mode="bookmarks"/>
				</xsl:variable>
				<xsl:value-of select="normalize-space($title)"/>
			</fo:bookmark-title>
			<xsl:apply-templates select="mnx:item" mode="bookmarks"/>
		</fo:bookmark>
	</xsl:template>

	<xsl:template match="text()" mode="bookmarks">
		<xsl:value-of select="."/>
	</xsl:template>

	<xsl:template match="mnx:item/text()" mode="bookmarks"/>

	<!-- <xsl:template match="*[local-name() = 'add'][starts-with(., $ace_tag)]" mode="bookmarks"/> -->
	<xsl:template match="*[local-name() = 'add'][starts-with(., 'ace-tag_')]" mode="bookmarks"/>

	<!-- Bookmarks -->
	<xsl:template name="addBookmarks">
		<xsl:param name="contents"/>
		<xsl:param name="contents_addon"/>
		<xsl:variable name="contents_nodes" select="xalan:nodeset($contents)"/>
		<xsl:if test="$contents_nodes//mnx:item">
			<fo:bookmark-tree>
				<xsl:choose>
					<xsl:when test="$contents_nodes/mnx:doc">
						<xsl:choose>
							<xsl:when test="count($contents_nodes/mnx:doc) &gt; 1">

								<xsl:if test="$contents_nodes/collection">
									<fo:bookmark internal-destination="{$contents/collection/@firstpage_id}">
										<fo:bookmark-title>collection.pdf</fo:bookmark-title>
									</fo:bookmark>
								</xsl:if>

								<xsl:for-each select="$contents_nodes/mnx:doc">
									<fo:bookmark internal-destination="{mnx:contents/mnx:item[@display = 'true'][1]/@id}" starting-state="hide">
										<xsl:if test="@bundle = 'true'">
											<xsl:attribute name="internal-destination"><xsl:value-of select="@firstpage_id"/></xsl:attribute>
										</xsl:if>
										<fo:bookmark-title>
											<xsl:choose>
												<xsl:when test="not(normalize-space(@bundle) = 'true')"> <!-- 'bundle' means several different documents (not language versions) in one xml -->
													<xsl:variable name="bookmark-title_">
														<xsl:call-template name="getLangVersion">
															<xsl:with-param name="lang" select="@lang"/>
															<xsl:with-param name="doctype" select="@doctype"/>
															<xsl:with-param name="title" select="@title-part"/>
														</xsl:call-template>
													</xsl:variable>
													<xsl:choose>
														<xsl:when test="normalize-space($bookmark-title_) != ''">
															<xsl:value-of select="normalize-space($bookmark-title_)"/>
														</xsl:when>
														<xsl:otherwise>
															<xsl:choose>
																<xsl:when test="@lang = 'en'">English</xsl:when>
																<xsl:when test="@lang = 'fr'">Français</xsl:when>
																<xsl:when test="@lang = 'de'">Deutsche</xsl:when>
																<xsl:otherwise><xsl:value-of select="@lang"/> version</xsl:otherwise>
															</xsl:choose>
														</xsl:otherwise>
													</xsl:choose>
												</xsl:when>
												<xsl:otherwise>
													<xsl:value-of select="@title-part"/>
												</xsl:otherwise>
											</xsl:choose>
										</fo:bookmark-title>

										<xsl:apply-templates select="mnx:contents/mnx:item" mode="bookmarks"/>

										<xsl:call-template name="insertFigureBookmarks">
											<xsl:with-param name="contents" select="mnx:contents"/>
											<xsl:with-param name="num" select="@num"/>
										</xsl:call-template>

										<xsl:call-template name="insertTableBookmarks">
											<xsl:with-param name="contents" select="mnx:contents"/>
											<xsl:with-param name="num" select="@num"/>
											<xsl:with-param name="lang" select="@lang"/>
										</xsl:call-template>

										<xsl:call-template name="insertExampleBookmarks">
											<xsl:with-param name="contents" select="mnx:contents"/>
											<xsl:with-param name="num" select="@num"/>
											<xsl:with-param name="lang" select="@lang"/>
										</xsl:call-template>

									</fo:bookmark>

								</xsl:for-each>
							</xsl:when>
							<xsl:otherwise>
								<xsl:for-each select="$contents_nodes/mnx:doc">

									<xsl:apply-templates select="mnx:contents/mnx:item" mode="bookmarks"/>

									<xsl:call-template name="insertFigureBookmarks">
										<xsl:with-param name="contents" select="mnx:contents"/>
										<xsl:with-param name="num" select="@num"/>
									</xsl:call-template>

									<xsl:call-template name="insertTableBookmarks">
										<xsl:with-param name="contents" select="mnx:contents"/>
										<xsl:with-param name="num" select="@num"/>
										<xsl:with-param name="lang" select="@lang"/>
									</xsl:call-template>

									<xsl:call-template name="insertExampleBookmarks">
										<xsl:with-param name="contents" select="mnx:contents"/>
										<xsl:with-param name="num" select="@num"/>
										<xsl:with-param name="lang" select="@lang"/>
									</xsl:call-template>

								</xsl:for-each>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:when>
					<xsl:otherwise>
						<xsl:apply-templates select="$contents_nodes/mnx:contents/mnx:item" mode="bookmarks"/>

						<xsl:call-template name="insertFigureBookmarks">
							<xsl:with-param name="contents" select="$contents_nodes/mnx:contents"/>
							<xsl:with-param name="num" select="@num"/>
						</xsl:call-template>

						<xsl:call-template name="insertTableBookmarks">
							<xsl:with-param name="contents" select="$contents_nodes/mnx:contents"/>
							<xsl:with-param name="num" select="@num"/>
							<xsl:with-param name="lang" select="@lang"/>
						</xsl:call-template>

						<xsl:call-template name="insertExampleBookmarks">
							<xsl:with-param name="contents" select="$contents_nodes/mnx:contents"/>
							<xsl:with-param name="num" select="@num"/>
							<xsl:with-param name="lang" select="@lang"/>
						</xsl:call-template>

					</xsl:otherwise>
				</xsl:choose>

				<!-- for $namespace = 'nist-sp' $namespace = 'ogc' $namespace = 'ogc-white-paper' -->
				<xsl:copy-of select="$contents_addon"/>

			</fo:bookmark-tree>
		</xsl:if>
	</xsl:template>

	<xsl:template name="insertFigureBookmarks">
		<xsl:param name="contents"/>
		<xsl:param name="num"/>
		<xsl:variable name="contents_nodes" select="xalan:nodeset($contents)"/>
		<xsl:if test="$contents_nodes/mnx:figure">
			<fo:bookmark internal-destination="{$contents_nodes/mnx:figure[1]/@id}" starting-state="hide">
				<fo:bookmark-title>Figures</fo:bookmark-title>
				<xsl:for-each select="$contents_nodes/mnx:figure">
					<fo:bookmark internal-destination="{@id}">
						<fo:bookmark-title>
							<xsl:value-of select="normalize-space(mnx:title)"/>
						</fo:bookmark-title>
					</fo:bookmark>
				</xsl:for-each>
			</fo:bookmark>
		</xsl:if>
		<xsl:if test="$contents_nodes//mnx:figures/mnx:figure">
			<fo:bookmark internal-destination="empty_bookmark" starting-state="hide">

				<xsl:variable name="bookmark-title">
							<xsl:value-of select="$toc_title_lists/mnx:doc[@num = $num]/mnx:title-list-figures"/>
				</xsl:variable>
				<fo:bookmark-title><xsl:value-of select="normalize-space($bookmark-title)"/></fo:bookmark-title>
				<xsl:for-each select="$contents_nodes//mnx:figures/mnx:figure">
					<fo:bookmark internal-destination="{@id}">
						<!-- <fo:bookmark-title><xsl:value-of select="normalize-space(.)"/></fo:bookmark-title> -->
						<xsl:variable name="title"><xsl:apply-templates mode="bookmarks"/></xsl:variable>
						<fo:bookmark-title><xsl:value-of select="normalize-space($title)"/></fo:bookmark-title>
					</fo:bookmark>
				</xsl:for-each>
			</fo:bookmark>
		</xsl:if>
	</xsl:template> <!-- insertFigureBookmarks -->

	<xsl:template name="insertTableBookmarks">
		<xsl:param name="contents"/>
		<xsl:param name="num"/>
		<xsl:param name="lang"/>
		<xsl:variable name="contents_nodes" select="xalan:nodeset($contents)"/>
		<xsl:if test="$contents_nodes/mnx:table">
			<fo:bookmark internal-destination="{$contents_nodes/mnx:table[1]/@id}" starting-state="hide">
				<fo:bookmark-title>
					<xsl:choose>
						<xsl:when test="$lang = 'fr'">Tableaux</xsl:when>
						<xsl:otherwise>Tables</xsl:otherwise>
					</xsl:choose>
				</fo:bookmark-title>
				<xsl:for-each select="$contents_nodes/mnx:table">
					<fo:bookmark internal-destination="{@id}">
						<fo:bookmark-title>
							<xsl:value-of select="normalize-space(mnx:title)"/>
						</fo:bookmark-title>
					</fo:bookmark>
				</xsl:for-each>
			</fo:bookmark>
		</xsl:if>
		<xsl:if test="$contents_nodes//mnx:tables/mnx:table">
			<fo:bookmark internal-destination="empty_bookmark" starting-state="hide">

				<xsl:variable name="bookmark-title">
							<xsl:value-of select="$toc_title_lists/mnx:doc[@num = $num]/mnx:title-list-tables"/>
				</xsl:variable>

				<fo:bookmark-title><xsl:value-of select="$bookmark-title"/></fo:bookmark-title>

				<xsl:for-each select="$contents_nodes//mnx:tables/mnx:table">
					<fo:bookmark internal-destination="{@id}">
						<!-- <fo:bookmark-title><xsl:value-of select="normalize-space(.)"/></fo:bookmark-title> -->
						<!-- <fo:bookmark-title><xsl:apply-templates mode="bookmark_clean"/></fo:bookmark-title> -->
						<xsl:variable name="title"><xsl:apply-templates mode="bookmarks"/></xsl:variable>
						<fo:bookmark-title><xsl:value-of select="normalize-space($title)"/></fo:bookmark-title>
					</fo:bookmark>
				</xsl:for-each>
			</fo:bookmark>
		</xsl:if>
	</xsl:template> <!-- insertTableBookmarks -->

	<xsl:template name="insertExampleBookmarks">
		<xsl:param name="contents"/>
		<xsl:param name="num"/>
		<xsl:param name="lang"/>
		<xsl:variable name="contents_nodes" select="xalan:nodeset($contents)"/>
		<xsl:if test="$contents_nodes/mnx:example">
			<fo:bookmark internal-destination="{$contents_nodes/mnx:example[1]/@id}" starting-state="hide">
				<fo:bookmark-title>
					<xsl:choose>
						<xsl:when test="$lang = 'fr'">Exemples</xsl:when>
						<xsl:otherwise>Examples</xsl:otherwise>
					</xsl:choose>
				</fo:bookmark-title>
				<xsl:for-each select="$contents_nodes/mnx:example">
					<fo:bookmark internal-destination="{@id}">
						<fo:bookmark-title>
							<xsl:value-of select="normalize-space(mnx:title)"/>
						</fo:bookmark-title>
					</fo:bookmark>
				</xsl:for-each>
			</fo:bookmark>
		</xsl:if>
		<xsl:if test="$contents_nodes//mnx:examples/mnx:example">
			<fo:bookmark internal-destination="empty_bookmark" starting-state="hide">

				<xsl:variable name="bookmark-title">
							<xsl:value-of select="$toc_title_lists/mnx:doc[@num = $num]/mnx:title-list-examples"/>
				</xsl:variable>

				<fo:bookmark-title><xsl:value-of select="$bookmark-title"/></fo:bookmark-title>

				<xsl:for-each select="$contents_nodes//mnx:examples/mnx:example">
					<fo:bookmark internal-destination="{@id}">
						<!-- <fo:bookmark-title><xsl:value-of select="normalize-space(.)"/></fo:bookmark-title> -->
						<!-- <fo:bookmark-title><xsl:apply-templates mode="bookmark_clean"/></fo:bookmark-title> -->
						<xsl:variable name="title"><xsl:apply-templates mode="bookmarks"/></xsl:variable>
						<fo:bookmark-title><xsl:value-of select="normalize-space($title)"/></fo:bookmark-title>
					</fo:bookmark>
				</xsl:for-each>
			</fo:bookmark>
		</xsl:if>
	</xsl:template> <!-- insertExampleBookmarks -->
	<!-- End Bookmarks -->

	<xsl:template name="getLangVersion">
		<xsl:param name="lang"/>
		<xsl:param name="doctype" select="''"/>
		<xsl:param name="title" select="''"/>
		<xsl:choose>
			<xsl:when test="$lang = 'en'">
				</xsl:when>
			<xsl:when test="$lang = 'fr'">
			</xsl:when>
			<xsl:when test="$lang = 'de'">Deutsche</xsl:when>
			<xsl:otherwise><xsl:value-of select="$lang"/> version</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- ====== -->
	<!-- ====== -->
	<xsl:template match="mn:title" mode="contents_item">
		<xsl:param name="mode">bookmarks</xsl:param>
		<xsl:if test="not(following-sibling::*[1][self::mn:fmt-title])">
			<xsl:apply-templates mode="contents_item">
				<xsl:with-param name="mode" select="$mode"/>
			</xsl:apply-templates>
			<!-- <xsl:text> </xsl:text> -->
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:fmt-title" mode="contents_item">
		<xsl:param name="mode">bookmarks</xsl:param>
		<xsl:apply-templates mode="contents_item">
			<xsl:with-param name="mode" select="$mode"/>
		</xsl:apply-templates>
		<!-- <xsl:text> </xsl:text> -->
	</xsl:template>

	<xsl:template match="mn:span[                @class = 'fmt-caption-label' or                 @class = 'fmt-element-name' or                @class = 'fmt-caption-delim']" mode="contents_item" priority="3">
		<xsl:apply-templates mode="contents_item"/>
	</xsl:template>

	<xsl:template match="mn:semx" mode="contents_item">
		<xsl:apply-templates mode="contents_item"/>
	</xsl:template>

	<xsl:template match="mn:fmt-xref-label" mode="contents_item"/>

	<xsl:template match="mn:concept" mode="contents_item"/>
	<xsl:template match="mn:eref" mode="contents_item"/>
	<xsl:template match="mn:xref" mode="contents_item"/>
	<xsl:template match="mn:link" mode="contents_item"/>
	<xsl:template match="mn:origin" mode="contents_item"/>
	<xsl:template match="mn:erefstack" mode="contents_item"/>

	<!-- fn -->
	<xsl:template match="mn:fn" mode="contents"/>
	<xsl:template match="mn:fn" mode="bookmarks"/>

	<xsl:template match="mn:fn" mode="contents_item"/>

	<xsl:template match="mn:xref | mn:eref" mode="contents">
		<xsl:value-of select="."/>
	</xsl:template>

	<xsl:template match="mn:annotation" mode="contents_item"/>

	<xsl:template match="mn:tab" mode="contents_item">
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="mn:br | mn:tab" mode="bookmarks">
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="mn:strong" mode="contents_item">
		<xsl:param name="element"/>
		<xsl:copy>
			<xsl:apply-templates mode="contents_item">
				<xsl:with-param name="element" select="$element"/>
			</xsl:apply-templates>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:em | mn:sub | mn:sup | mn:tt | mn:underline | mn:hi | mn:strike | mn:span[@class] | mn:smallcap" mode="contents_item">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="contents_item"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[local-name() = 'keep-together_within-line']" mode="contents_item">
		<xsl:copy>
			<xsl:apply-templates mode="contents_item"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="mn:stem" mode="contents_item"/>
	<xsl:template match="mn:fmt-stem" mode="contents_item">
		<xsl:copy-of select="."/>
	</xsl:template>

	<xsl:template match="mn:br" mode="contents_item">
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="mn:name" mode="contents_item">
		<xsl:param name="mode">bookmarks</xsl:param>
		<xsl:if test="not(following-sibling::*[1][self::mn:fmt-name])">
			<xsl:apply-templates mode="contents_item">
				<xsl:with-param name="mode" select="$mode"/>
			</xsl:apply-templates>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:fmt-name" mode="contents_item">
		<xsl:param name="mode">bookmarks</xsl:param>
		<xsl:apply-templates mode="contents_item">
			<xsl:with-param name="mode" select="$mode"/>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template match="mn:add" mode="contents_item">
		<xsl:param name="mode">bookmarks</xsl:param>
		<xsl:choose>
			<xsl:when test="starts-with(text(), $ace_tag)">
				<xsl:if test="$mode = 'contents'">
					<xsl:copy>
						<xsl:apply-templates mode="contents_item"/>
					</xsl:copy>
				</xsl:if>
			</xsl:when>
			<xsl:otherwise><xsl:apply-templates mode="contents_item"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="text()" mode="contents_item">
		<xsl:variable name="text">
			<!-- to split by '_' and other chars -->
			<mnx:text><xsl:call-template name="add-zero-spaces-java"/></mnx:text>
		</xsl:variable>
		<xsl:for-each select="xalan:nodeset($text)/mnx:text/text()">
			<xsl:call-template name="keep_together_standard_number"/>
		</xsl:for-each>
	</xsl:template>

	<xsl:template match="mn:add/text()" mode="contents_item" priority="2"> <!-- mn:add[starts-with(., $ace_tag)]/text() -->
		<xsl:if test="starts-with(normalize-space(..), $ace_tag)"><xsl:value-of select="."/></xsl:if>
	</xsl:template>

	<!-- Note: to enable the addition of character span markup with semantic styling for DIS Word output -->
	<xsl:template match="mn:span" mode="contents_item">
		<xsl:param name="element"/>
		<xsl:apply-templates mode="contents_item">
			<xsl:with-param name="element" select="$element"/>
		</xsl:apply-templates>
	</xsl:template>

	<xsl:template match="mn:fmt-link" mode="contents_item">
		<!-- apply template from common.link.xsl -->
		<xsl:variable name="link"><xsl:apply-templates select="."/></xsl:variable>
		<xsl:value-of select="normalize-space($link)"/>
	</xsl:template>

	<xsl:template match="mn:image" mode="contents_item">
		<xsl:copy-of select="."/>
	</xsl:template>

	<xsl:template match="*[local-name() = 'padding']" mode="contents_item">
		<xsl:text> </xsl:text>
	</xsl:template>

	<xsl:template match="*[local-name() = 'padding']" mode="bookmarks">
		<xsl:text> </xsl:text>
	</xsl:template>

	<!-- =================== -->
	<!-- Table of Contents (ToC) processing -->
	<!-- =================== -->

	

	<xsl:template match="mn:toc">
		<xsl:param name="colwidths"/>
		<xsl:variable name="colwidths_">
			<xsl:choose>
				<xsl:when test="not($colwidths)">
					<xsl:variable name="toc_table_simple">
						<mn:tbody>
							<xsl:apply-templates mode="toc_table_width"/>
						</mn:tbody>
					</xsl:variable>
					<!-- <debug_toc_table_simple><xsl:copy-of select="$toc_table_simple"/></debug_toc_table_simple> -->
					<xsl:variable name="cols-count" select="count(xalan:nodeset($toc_table_simple)/*/mn:tr[1]/mn:td)"/>
					<xsl:call-template name="calculate-column-widths-proportional">
						<xsl:with-param name="cols-count" select="$cols-count"/>
						<xsl:with-param name="table" select="$toc_table_simple"/>
					</xsl:call-template>
				</xsl:when>
				<xsl:otherwise>
					<xsl:copy-of select="$colwidths"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<!-- <debug_colwidth><xsl:copy-of select="$colwidths_"/></debug_colwidth> -->
		<fo:block role="TOCI" space-after="16pt">
			<fo:table width="100%" table-layout="fixed">
				<xsl:for-each select="xalan:nodeset($colwidths_)/column">
					<fo:table-column column-width="proportional-column-width({.})"/>
				</xsl:for-each>
				<fo:table-body>
					<xsl:apply-templates/>
				</fo:table-body>
			</fo:table>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:toc//mn:li" priority="2">
		<fo:table-row min-height="5mm">
			<xsl:apply-templates/>
		</fo:table-row>
	</xsl:template>

	<xsl:template match="mn:toc//mn:li/mn:p">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:toc//mn:xref | mn:toc//mn:fmt-xref" priority="3">
		<!-- <xref target="cgpm9th1948r6">1.6.3<tab/>&#8220;9th CGPM, 1948:<tab/>decision to establish the SI&#8221;</xref> -->
		<!-- New format: one tab <xref target="cgpm9th1948r6">&#8220;9th CGPM, 1948:<tab/>decision to establish the SI&#8221;</xref> -->
		<!-- <test><xsl:copy-of select="."/></test> -->

		<xsl:variable name="target" select="@target"/>

		<xsl:for-each select="mn:tab">

			<xsl:if test="position() = 1">
				<!-- first column (data before first `tab`) -->
				<fo:table-cell>
					<fo:block line-height-shift-adjustment="disregard-shifts" role="SKIP">
						<xsl:call-template name="insert_basic_link">
							<xsl:with-param name="element">
								<fo:basic-link internal-destination="{$target}" fox:alt-text="{.}">
									<xsl:for-each select="preceding-sibling::node()">
										<xsl:choose>
											<xsl:when test="self::text()"><xsl:value-of select="."/></xsl:when>
											<xsl:otherwise><xsl:apply-templates select="."/></xsl:otherwise>
										</xsl:choose>
									</xsl:for-each>
								</fo:basic-link>
							</xsl:with-param>
						</xsl:call-template>
					</fo:block>
				</fo:table-cell>
			</xsl:if>

			<xsl:variable name="current_id" select="generate-id()"/>
			<fo:table-cell>
				<fo:block line-height-shift-adjustment="disregard-shifts" role="SKIP">
					<xsl:call-template name="insert_basic_link">
						<xsl:with-param name="element">
							<fo:basic-link internal-destination="{$target}" fox:alt-text="{.}">
								<xsl:for-each select="following-sibling::node()[not(self::mn:tab) and preceding-sibling::mn:tab[1][generate-id() = $current_id]]">
									<xsl:choose>
										<xsl:when test="self::text()"><xsl:value-of select="."/></xsl:when>
										<xsl:otherwise><xsl:apply-templates select="."/></xsl:otherwise>
									</xsl:choose>
								</xsl:for-each>
							</fo:basic-link>
						</xsl:with-param>
					</xsl:call-template>
				</fo:block>
			</fo:table-cell>
		</xsl:for-each>
		<!-- last column - for page numbers -->
		<fo:table-cell text-align="right" font-size="10pt" font-weight="bold" font-family="Arial">
			<fo:block role="SKIP">
				<xsl:call-template name="insert_basic_link">
					<xsl:with-param name="element">
						<fo:basic-link internal-destination="{$target}" fox:alt-text="{.}">
							<fo:page-number-citation ref-id="{$target}"/>
						</fo:basic-link>
					</xsl:with-param>
				</xsl:call-template>
			</fo:block>
		</fo:table-cell>
	</xsl:template>

	<!-- ================================== -->
	<!-- calculate ToC table columns widths -->
	<!-- ================================== -->
	<xsl:template match="*" mode="toc_table_width">
		<xsl:apply-templates mode="toc_table_width"/>
	</xsl:template>

	<xsl:template match="mn:clause[@type = 'toc']/mn:fmt-title" mode="toc_table_width"/>
	<xsl:template match="mn:clause[not(@type = 'toc')]/mn:fmt-title" mode="toc_table_width"/>

	<xsl:template match="mn:li" mode="toc_table_width">
		<mn:tr>
			<xsl:apply-templates mode="toc_table_width"/>
		</mn:tr>
	</xsl:template>

	<xsl:template match="mn:fmt-xref" mode="toc_table_width">
		<!-- <xref target="cgpm9th1948r6">1.6.3<tab/>&#8220;9th CGPM, 1948:<tab/>decision to establish the SI&#8221;</xref> -->
		<!-- New format - one tab <xref target="cgpm9th1948r6">&#8220;9th CGPM, 1948:<tab/>decision to establish the SI&#8221;</xref> -->
		<xsl:for-each select="mn:tab">
			<xsl:if test="position() = 1">
				<mn:td>
					<xsl:for-each select="preceding-sibling::node()">
						<xsl:choose>
							<xsl:when test="self::text()"><xsl:value-of select="."/></xsl:when>
							<xsl:otherwise><xsl:copy-of select="."/></xsl:otherwise>
						</xsl:choose>
					</xsl:for-each>
				</mn:td>
			</xsl:if>
			<xsl:variable name="current_id" select="generate-id()"/>
			<mn:td>
				<xsl:for-each select="following-sibling::node()[not(self::mn:tab) and preceding-sibling::mn:tab[1][generate-id() = $current_id]]">
					<xsl:choose>
						<xsl:when test="self::text()"><xsl:value-of select="."/></xsl:when>
						<xsl:otherwise><xsl:copy-of select="."/></xsl:otherwise>
					</xsl:choose>
				</xsl:for-each>
			</mn:td>
		</xsl:for-each>
		<mn:td>333</mn:td> <!-- page number, just for fill -->
	</xsl:template>

	<!-- ================================== -->
	<!-- END: calculate ToC table columns widths -->
	<!-- ================================== -->

	<!-- =================== -->
	<!-- End Table of Contents (ToC) processing -->
	<!-- =================== -->

	<!-- Tabulation processing -->
	<xsl:template match="mn:tab">
		<!-- zero-space char -->
		<xsl:variable name="depth">
			<xsl:call-template name="getLevel">
				<xsl:with-param name="depth" select="../@depth"/>
			</xsl:call-template>
		</xsl:variable>

		<xsl:variable name="padding">
			<xsl:choose>
				<xsl:when test="$depth = 2">3</xsl:when>
				<xsl:when test="$depth = 3">3</xsl:when>
				<xsl:otherwise>4</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="padding-right">
			<xsl:choose>
				<xsl:when test="normalize-space($padding) = ''">0</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="normalize-space($padding)"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="$lang = 'zh'">
				<fo:inline role="SKIP"><xsl:value-of select="$tab_zh"/></fo:inline>
			</xsl:when>
			<xsl:when test="../../@inline-header = 'true'">
				<fo:inline font-size="90%" role="SKIP">
					<xsl:call-template name="insertNonBreakSpaces">
						<xsl:with-param name="count" select="$padding-right"/>
					</xsl:call-template>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="direction"><xsl:if test="$lang = 'ar'"><xsl:value-of select="$RLM"/></xsl:if></xsl:variable>
				<fo:inline padding-right="{$padding-right}mm" role="SKIP"><xsl:value-of select="$direction"/>​</fo:inline>
			</xsl:otherwise>
		</xsl:choose>

	</xsl:template> <!-- tab -->

	<xsl:template match="mn:note/mn:fmt-name/mn:tab" priority="2"/>
	<xsl:template match="mn:termnote/mn:fmt-name/mn:tab" priority="2"/>

	<xsl:template match="mn:note/mn:fmt-name/mn:tab" mode="tab">
		<xsl:attribute name="padding-right">2mm</xsl:attribute>
	</xsl:template>

	<xsl:template name="insertNonBreakSpaces">
		<xsl:param name="count"/>
		<xsl:if test="$count &gt; 0">
			<xsl:text> </xsl:text>
			<xsl:call-template name="insertNonBreakSpaces">
				<xsl:with-param name="count" select="$count - 1"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>

	<xsl:variable name="reviews_">
		<xsl:for-each select="//mn:annotation[not(parent::mn:annotation-container)][@from]">
			<xsl:copy>
				<xsl:copy-of select="@from"/>
				<xsl:copy-of select="@id"/>
			</xsl:copy>
		</xsl:for-each>
		<xsl:for-each select="//mn:fmt-annotation-start[@source]">
			<xsl:copy>
				<xsl:copy-of select="@source"/>
				<xsl:copy-of select="@id"/>
			</xsl:copy>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="reviews" select="xalan:nodeset($reviews_)"/>

	<xsl:template name="addReviewHelper">
		<xsl:if test="$isGenerateTableIF = 'false'">
			<!-- if there is review with from="...", then add small helper block for Annot tag adding, see 'review' template -->
			<xsl:variable name="curr_id" select="@id"/>
			<!-- <xsl:variable name="review_id" select="normalize-space(/@id)"/> -->
			<xsl:for-each select="$reviews//mn:annotation[@from = $curr_id]"> <!-- $reviews//mn:fmt-review-start[@source = $curr_id] -->
				<xsl:variable name="review_id" select="normalize-space(@id)"/>
				<xsl:if test="$review_id != ''"> <!-- i.e. if review found -->
					<fo:block keep-with-next="always" line-height="0.1" id="{$review_id}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{$review_id}" fox:alt-text="Annot___{$review_id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
				</xsl:if>
			</xsl:for-each>
		</xsl:if>
		<!-- <fo:block>
			<curr_id><xsl:value-of select="$curr_id"/></curr_id>
			<xsl:copy-of select="$reviews"/>
		</fo:block> -->
	</xsl:template>

	<!-- document text (not figures, or tables) footnotes -->
	<xsl:variable name="reviews_container_">
		<xsl:for-each select="//mn:annotation-container/mn:fmt-annotation-body">
			<xsl:variable name="update_xml_step1">
				<xsl:apply-templates select="." mode="update_xml_step1"/>
			</xsl:variable>
			<xsl:apply-templates select="xalan:nodeset($update_xml_step1)" mode="update_xml_enclose_keep-together_within-line"/>
		</xsl:for-each>
	</xsl:variable>
	<xsl:variable name="reviews_container" select="xalan:nodeset($reviews_container_)"/>

	<xsl:template match="mn:annotation-container"/>

	<!-- for old Presentation XML (before https://github.com/metanorma/isodoc/issues/670) -->
	<xsl:template match="mn:annotation[not(parent::mn:annotation-container)]">  <!-- 'review' will be processed in mn2pdf/review.xsl -->
		<xsl:variable name="id_from" select="normalize-space(current()/@from)"/>
		<xsl:if test="$isGenerateTableIF = 'false'">
		<xsl:choose>
			<!-- if there isn't the attribute '@from', then -->
			<xsl:when test="$id_from = ''">
				<fo:block id="{@id}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{@id}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
			</xsl:when>
			<!-- if there isn't element with id 'from', then create 'bookmark' here -->
			<xsl:when test="ancestor::mn:metanorma and not(ancestor::mn:metanorma//*[@id = $id_from])">
				<fo:block id="{@from}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{@from}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
			</xsl:when>
			<xsl:when test="not(/*[@id = $id_from]) and not(/*//*[@id = $id_from]) and not(preceding-sibling::*[@id = $id_from])">
				<fo:block id="{@from}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{@from}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
			</xsl:when>
		</xsl:choose>
		</xsl:if>
	</xsl:template>

	<!-- for new Presentation XML (https://github.com/metanorma/isodoc/issues/670) -->
	<xsl:template match="mn:fmt-annotation-start" name="fmt-annotation-start"> <!-- 'review' will be processed in mn2pdf/review.xsl -->
		<!-- comment 2019-11-29 -->
		<!-- <fo:block font-weight="bold">Review:</fo:block>
		<xsl:apply-templates /> -->

		<xsl:variable name="id_from" select="normalize-space(current()/@source)"/>

		<xsl:variable name="source" select="normalize-space(@source)"/>

		<xsl:if test="$isGenerateTableIF = 'false'">
		<!-- <xsl:variable name="id_from" select="normalize-space(current()/@from)"/> -->

		<!-- <xsl:if test="@source = @end"> -->
		<!-- following-sibling::node()[1][local-name() = 'bookmark'][@id = $source] and
				following-sibling::node()[2][local-name() = 'fmt-review-end'][@source = $source] -->
			<!-- <fo:block id="{$source}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{$source}" fox:alt-text="Annot___{$source}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block> -->
			<xsl:call-template name="setNamedDestination"/>
			<fo:block id="{@id}" font-size="1pt" role="SKIP" keep-with-next="always" line-height="0.1"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{@id}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
		<!-- </xsl:if> -->
		</xsl:if>

		<xsl:if test="1 = 2">
		<xsl:choose>
			<!-- if there isn't the attribute '@from', then -->
			<xsl:when test="$id_from = ''">
				<fo:block id="{@id}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{@id}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
			</xsl:when>
			<!-- if there isn't element with id 'from', then create 'bookmark' here -->
			<xsl:when test="ancestor::mn:metanorma and not(ancestor::mn:metanorma//*[@id = $id_from])">
				<fo:block id="{$id_from}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{$id_from}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
			</xsl:when>
			<xsl:when test="not(/*[@id = $id_from]) and not(/*//*[@id = $id_from]) and not(preceding-sibling::*[@id = $id_from])">
				<fo:block id="{$id_from}" font-size="1pt" role="SKIP"><xsl:value-of select="$hair_space"/><fo:basic-link internal-destination="{$id_from}" fox:alt-text="Annot___{@id}" role="Annot"><xsl:value-of select="$hair_space"/></fo:basic-link></fo:block>
			</xsl:when>
		</xsl:choose>
		</xsl:if>

    <xsl:if test="1 = 2">
		<xsl:choose>
			<!-- if there isn't the attribute '@from', then -->
			<xsl:when test="$id_from = ''">
				<fo:block id="{@id}" font-size="1pt" role="SKIP"><fo:wrapper role="artifact"><xsl:value-of select="$hair_space"/></fo:wrapper></fo:block>
			</xsl:when>
			<!-- if there isn't element with id 'from', then create 'bookmark' here -->
			<xsl:when test="ancestor::mn:metanorma and not(ancestor::mn:metanorma//*[@id = $id_from])">
				<fo:block id="{@from}" font-size="1pt" role="SKIP"><fo:wrapper role="artifact"><xsl:value-of select="$hair_space"/></fo:wrapper></fo:block>
			</xsl:when>
			<xsl:when test="not(/*[@id = $id_from]) and not(/*//*[@id = $id_from]) and not(preceding-sibling::*[@id = $id_from])">
				<fo:block id="{@from}" font-size="1pt" role="SKIP"><fo:wrapper role="artifact"><xsl:value-of select="$hair_space"/></fo:wrapper></fo:block>
			</xsl:when>
		</xsl:choose>
    </xsl:if>

	</xsl:template>

	<!-- https://github.com/metanorma/mn-samples-bsi/issues/312 -->
	<xsl:template match="mn:annotation[@type = 'other']"/>

	<!-- ============ -->
	<!-- errata -->
	<!-- ============ -->
	<xsl:template match="mn:errata">
		<!-- <row>
					<date>05-07-2013</date>
					<type>Editorial</type>
					<change>Changed CA-9 Priority Code from P1 to P2 in <xref target="tabled2"/>.</change>
					<pages>D-3</pages>
				</row>
		-->
		<fo:table table-layout="fixed" width="100%" font-size="10pt" border="1pt solid black">
			<fo:table-column column-width="20mm"/>
			<fo:table-column column-width="23mm"/>
			<fo:table-column column-width="107mm"/>
			<fo:table-column column-width="15mm"/>
			<fo:table-body>
				<fo:table-row text-align="center" font-weight="bold" background-color="black" color="white">
					<fo:table-cell border="1pt solid black"><fo:block role="SKIP">Date</fo:block></fo:table-cell>
					<fo:table-cell border="1pt solid black"><fo:block role="SKIP">Type</fo:block></fo:table-cell>
					<fo:table-cell border="1pt solid black"><fo:block role="SKIP">Change</fo:block></fo:table-cell>
					<fo:table-cell border="1pt solid black"><fo:block role="SKIP">Pages</fo:block></fo:table-cell>
				</fo:table-row>
				<xsl:apply-templates/>
			</fo:table-body>
		</fo:table>
	</xsl:template>

	<xsl:template match="mn:errata/mn:row">
		<fo:table-row>
			<xsl:apply-templates/>
		</fo:table-row>
	</xsl:template>

	<xsl:template match="mn:errata/mn:row/*">
		<fo:table-cell border="1pt solid black" padding-left="1mm" padding-top="0.5mm">
			<fo:block role="SKIP"><xsl:apply-templates/></fo:block>
		</fo:table-cell>
	</xsl:template>
	<!-- ============ -->
	<!-- END errata -->
	<!-- ============ -->

	<!-- ===================================== -->
	<!-- ===================================== -->
	<!-- Ruby text (CJK languages) rendering -->
	<!-- ===================================== -->
	<!-- ===================================== -->

	<xsl:attribute-set name="ruby-style">
		<xsl:attribute name="text-indent">0mm</xsl:attribute>
		<xsl:attribute name="last-line-end-indent">0mm</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_ruby-style">
		<xsl:if test="not(ancestor::mn:ruby)">
			<xsl:attribute name="alignment-baseline">central</xsl:attribute>
		</xsl:if>
		<xsl:variable name="rt_text" select="mn:rt"/>
		<xsl:variable name="rb_text" select=".//mn:rb[not(mn:ruby)]"/>
		<!-- Example: width="2em"  -->
		<xsl:variable name="text_rt_width" select="java:org.metanorma.fop.Util.getStringWidthByFontSize($rt_text, $font_main, 6)"/>
		<xsl:variable name="text_rb_width" select="java:org.metanorma.fop.Util.getStringWidthByFontSize($rb_text, $font_main, 10)"/>
		<xsl:variable name="text_width">
			<xsl:choose>
				<xsl:when test="$text_rt_width &gt;= $text_rb_width"><xsl:value-of select="$text_rt_width"/></xsl:when>
				<xsl:otherwise><xsl:value-of select="$text_rb_width"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:attribute name="width"><xsl:value-of select="$text_width div 10"/>em</xsl:attribute>
	</xsl:template> <!-- refine_ruby-style -->

	<xsl:attribute-set name="rb-style">
		<xsl:attribute name="line-height">1em</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_rb-style">
	</xsl:template>

	<xsl:attribute-set name="rt-style">
		<xsl:attribute name="font-size">0.5em</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="line-height">1.2em</xsl:attribute>
		<xsl:attribute name="space-before">-1.4em</xsl:attribute>
		<xsl:attribute name="space-before.conditionality">retain</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_rt-style">
		<xsl:if test="ancestor::mn:ruby[last()]//mn:ruby or     ancestor::mn:rb">
			<xsl:attribute name="space-before">0em</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:ruby">
		<fo:inline-container xsl:use-attribute-sets="ruby-style">
			<xsl:call-template name="refine_ruby-style"/>

			<xsl:choose>
				<xsl:when test="ancestor::mn:ruby">
					<xsl:apply-templates select="mn:rb"/>
					<xsl:apply-templates select="mn:rt"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates select="mn:rt"/>
					<xsl:apply-templates select="mn:rb"/>
				</xsl:otherwise>
			</xsl:choose>

			<xsl:apply-templates select="node()[not(self::mn:rt) and not(self::mn:rb)]"/>
		</fo:inline-container>
	</xsl:template>

	<xsl:template match="mn:rb">
		<fo:block xsl:use-attribute-sets="rb-style"><xsl:call-template name="refine_rb-style"/><xsl:apply-templates/></fo:block>
	</xsl:template>

	<xsl:template match="mn:rt">
		<fo:block xsl:use-attribute-sets="rt-style"> <!--  -->
			<xsl:call-template name="refine_rt-style"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- ===================================== -->
	<!-- ===================================== -->
	<!-- END: Ruby text (CJK languages) rendering -->
	<!-- ===================================== -->
	<!-- ===================================== -->

	<xsl:attribute-set name="annex-style">
		<xsl:attribute name="role">Sect</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_annex-style">
	</xsl:template>

	<xsl:attribute-set name="annex-title-style">
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
		<xsl:attribute name="font-size">12pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="text-align">center</xsl:attribute>
		<xsl:attribute name="space-before">0</xsl:attribute>
		<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
		<xsl:attribute name="role">H1</xsl:attribute>
	</xsl:attribute-set> <!-- annex-title-style -->

	<xsl:template name="refine_annex-title-style">
	<?extend?>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-align">left</xsl:attribute>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">
			<xsl:attribute name="text-align">center</xsl:attribute>
			<xsl:attribute name="line-height">2</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_manual">
			<xsl:attribute name="font-size">20pt</xsl:attribute>
			<xsl:attribute name="font-weight">normal</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template match="mn:annex[normalize-space() != '']">
		<xsl:choose>
			<xsl:when test="@continue = 'true'"> <!-- it's using for figure/table on top level for block span -->
				<fo:block role="SKIP">
					<xsl:apply-templates/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>

				<fo:block break-after="page"/>
				<xsl:call-template name="setNamedDestination"/>

				<fo:block xsl:use-attribute-sets="annex-style">

					<xsl:call-template name="setId"/>

					<!-- <xsl:if test="$namespace = 'iso'"> -->
					<xsl:call-template name="addTagElementT"/>
					<!-- </xsl:if> -->

					<xsl:call-template name="setBlockSpanAll"/>

					<xsl:call-template name="refine_annex-style"/>

					<xsl:apply-templates select="mn:fmt-title[@columns = 1]"/>

					<fo:block role="SKIP">
						<xsl:apply-templates select="node()[not(self::mn:fmt-title and @columns = 1)]"/>
					</fo:block>
				</fo:block>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:attribute-set name="p-zzSTDTitle1-style">
	</xsl:attribute-set>

	<xsl:template name="refine_p-zzSTDTitle1-style">
	</xsl:template>

	<xsl:attribute-set name="p-style">
		<xsl:attribute name="space-after">6pt</xsl:attribute>
		<xsl:attribute name="line-height">115%</xsl:attribute>
	</xsl:attribute-set> <!-- p-style -->

	<xsl:template name="refine_p-style">
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="element-name"/>
		<xsl:param xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="margin"/>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_guide_family and $iala_era_old and not(ancestor::mn:clause[@type = 'revision']) and not(ancestor::mn:table)">
			<!-- the published legacy guidelines and model courses run looser
				body paragraphs than the generated ones (table content stays
				tight, as printed) -->
			<xsl:attribute name="line-height">1.32</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_model_course and not(ancestor::mn:clause[@type = 'revision']) and not(ancestor::mn:table)">
			<!-- the published model courses run looser body paragraphs still -->
			<xsl:attribute name="line-height">1.5</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_rescirc and ancestor::mn:annex">
			<xsl:attribute name="line-height">150%</xsl:attribute>
			<xsl:attribute name="space-after">10pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="($iala_is_report or $iala_is_manual) and not(ancestor::mn:table) and not(ancestor::mn:boilerplate)">
			<!-- the published manual and report print Word single spacing
					for Calibri 11 (13.4pt pitch); the FOP default packs 6%
					tighter and the body drifts ahead of the published
					pagination -->
			<xsl:attribute name="line-height">122%</xsl:attribute>
		</xsl:if>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="text-align">
			<xsl:choose>
				<xsl:when test="ancestor::mn:quote">justify</xsl:when>
				<xsl:when test="ancestor::mn:feedback-statement">right</xsl:when>
				<xsl:when test="ancestor::mn:boilerplate and not(@align)">justify</xsl:when>
				<xsl:when test="@align = 'justified'">justify</xsl:when>
				<xsl:when test="@align"><xsl:value-of select="@align"/></xsl:when>
				<xsl:when test="ancestor::mn:td/@align"><xsl:value-of select="ancestor::mn:td/@align"/></xsl:when>
				<xsl:when test="ancestor::mn:th/@align"><xsl:value-of select="ancestor::mn:th/@align"/></xsl:when>
				<xsl:otherwise>justify</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
		<xsl:call-template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="setKeepAttributes"/>

		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="parent::mn:dd">
			<xsl:attribute name="margin-bottom">6pt</xsl:attribute>
			<xsl:if test="$iala_guide_family">
				<xsl:attribute name="margin-bottom">0pt</xsl:attribute>
				<xsl:attribute name="space-after">0pt</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::*[2][self::mn:license-statement] and not(following-sibling::mn:p)">
			<xsl:attribute name="space-after">0pt</xsl:attribute>
		</xsl:if>

		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:boilerplate and not(ancestor::mn:feedback-statement)">
			<xsl:attribute name="line-height">125%</xsl:attribute>
			<xsl:attribute name="space-after">14pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="following-sibling::*[1][self::mn:ol or self::mn:ul or self::mn:note or self::mn:termnote or self::mn:example or self::mn:dl]">
			<xsl:attribute name="space-after">3pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="following-sibling::*[1][self::mn:dl]">
			<xsl:attribute name="space-after">6pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:quote">
			<xsl:attribute name="line-height">130%</xsl:attribute>
		</xsl:if>

		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::*[self::mn:recommendation or self::mn:requirement or self::mn:permission] and    not(following-sibling::*)">
			<xsl:attribute name="space-after">0pt</xsl:attribute>
		</xsl:if>

		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:li and ancestor::mn:table">
			<xsl:attribute name="space-after">0pt</xsl:attribute>
		</xsl:if>

		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test=".//mn:fn">
			<xsl:attribute name="line-height-shift-adjustment">disregard-shifts</xsl:attribute>
		</xsl:if>

		<!-- Resolutions and circular letters carry the printed paragraph
		     rhythm. Set after the base rules so the printed gaps survive
		     the generic pre-list tightening. -->
		<!-- legacy assembly resolutions (A12 era): the recital flow prints
		     at 122% leading with a full blank line between paragraphs; the
		     operative list items print looser, set solid inside the item -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_legacy">
			<xsl:choose>
				<xsl:when test="ancestor::mn:li">
					<xsl:attribute name="line-height">155%</xsl:attribute>
					<xsl:attribute name="space-after">0pt</xsl:attribute>
				</xsl:when>
				<xsl:otherwise>
					<xsl:attribute name="line-height">122%</xsl:attribute>
					<xsl:attribute name="space-after">13.4pt</xsl:attribute>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<!-- circular letters: the correspondence flow prints at 140% leading;
		     the bullet lists print set solid at 128%; the correspondence head
		     carries the printed extra spacing after the Subject line, after
		     the To line, and after the salutation (the base rules keep the
		     body paragraph gap) -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_letter">
			<xsl:choose>
				<xsl:when test="ancestor::mn:li">
					<xsl:attribute name="line-height">128%</xsl:attribute>
					<xsl:attribute name="space-after">0pt</xsl:attribute>
				</xsl:when>
				<xsl:when test="not(ancestor::mn:td)">
					<!-- <xsl:attribute name="line-height">140%</xsl:attribute> -->
					<xsl:attribute name="line-height">1.22</xsl:attribute>
					<xsl:variable name="letter_p" select="normalize-space()"/>
					<!-- the correspondence body prints the paragraph gap a shade
					     looser than the base default (pre-list paragraphs keep
					     the base tightening) -->
					<xsl:if test="not(following-sibling::*[1][self::mn:ol or self::mn:ul or self::mn:note or self::mn:termnote or self::mn:example or self::mn:dl])">
						<!-- <xsl:attribute name="space-after">7.5pt</xsl:attribute> -->
						<xsl:attribute name="space-after">13.5pt</xsl:attribute>
					</xsl:if>
					<xsl:if test="starts-with($letter_p, 'Subject:')">
						<xsl:attribute name="space-after">11.5pt</xsl:attribute>
					</xsl:if>
					<xsl:if test="starts-with($letter_p, 'To:')">
						<xsl:attribute name="space-after">24.9pt</xsl:attribute>
					</xsl:if>
					<xsl:if test="starts-with($letter_p, 'Dear ')">
						<xsl:attribute name="space-after">12pt</xsl:attribute>
					</xsl:if>
					<!-- the printed page break falls inside the final membership
					     list, with the closing paragraph and the signature block
					     opening the last page: keep the letter tail bound so the
					     printed break reproduces wherever the list splits -->
					<xsl:if test="following-sibling::*[1][self::mn:figure]">
						<xsl:attribute name="keep-with-previous">always</xsl:attribute>
					</xsl:if>
					<xsl:if test="following-sibling::mn:p[1][starts-with(normalize-space(), 'Yours sincerely')]">
						<xsl:attribute name="keep-with-previous">always</xsl:attribute>
					</xsl:if>
					<xsl:if test="preceding-sibling::mn:figure">
						<xsl:attribute name="keep-with-previous">always</xsl:attribute>
					</xsl:if>
				</xsl:when>
			</xsl:choose>
		</xsl:if>
		<!-- A1x bilingual resolutions (A13): the table text prints at 120%
		     leading; the constitution-title cell drops its second line to
		     the printed 12pt, and the resolution body cells keep the
		     printed paragraph gap -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_rescirc_a1x and ancestor::mn:td">
			<xsl:attribute name="line-height">120%</xsl:attribute>
			<xsl:variable name="a13_row" select="count(ancestor::mn:td[1]/parent::mn:tr[1]/preceding-sibling::mn:tr) + 1 + count(ancestor::mn:tbody[1]/preceding-sibling::mn:thead[1]/mn:tr)"/>
			<xsl:choose>
				<xsl:when test="$a13_row = 6 and count(preceding-sibling::mn:p) = 1">
					<xsl:attribute name="font-size">12pt</xsl:attribute>
					<xsl:attribute name="space-after">0pt</xsl:attribute>
				</xsl:when>
				<xsl:when test="$a13_row &gt;= 6">
					<xsl:attribute name="space-after">6pt</xsl:attribute>
				</xsl:when>
				<xsl:otherwise>
					<xsl:attribute name="space-after">0pt</xsl:attribute>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:clause[@type = 'recitals']">
			<xsl:attribute name="line-height">1.22</xsl:attribute>
			<xsl:attribute name="space-after">12pt</xsl:attribute>
			<xsl:attribute name="text-align">left</xsl:attribute>
		</xsl:if>
		
		<!-- Council recital paragraphs and list items run at 12pt with the
			published line pitch (the base p style is tighter) -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_recommendation and     ancestor::mn:clause[mn:fmt-title[normalize-space(.) = 'The Council']]">
			<xsl:if test="not(ancestor::mn:li)">
				<xsl:attribute name="line-height">1.23</xsl:attribute>
				<xsl:attribute name="text-align">justify</xsl:attribute>
				<xsl:attribute name="margin-bottom">12pt</xsl:attribute>
			</xsl:if>
			<xsl:if test="ancestor::mn:li">
				<xsl:attribute name="text-align">left</xsl:attribute>
			</xsl:if>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">
			<xsl:attribute name="font-size">12pt</xsl:attribute>
			<xsl:attribute name="line-height">1.22</xsl:attribute>
			<xsl:attribute name="space-after">15pt</xsl:attribute>
			<xsl:if test="ancestor::mn:annex">
				<xsl:attribute name="font-size">11pt</xsl:attribute>
				<xsl:attribute name="space-after">6pt</xsl:attribute>
			</xsl:if>
			<xsl:if test="not(preceding-sibling::mn:p)"><!-- starts-with(normalize-space(), 'THE ASSEMBLY,') -->
				<xsl:attribute name="space-after">30pt</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_manual and ancestor::mn:clause/mn:fmt-title[normalize-space() = 'Abstract']">
			<xsl:attribute name="text-align">left</xsl:attribute>
		</xsl:if>
		
		<xsl:copy-of xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" select="@id"/>
	</xsl:template> <!-- refine_p-style -->

	<xsl:attribute-set name="title-style">
		<!-- Note: font-size for level 1 title -->
		<xsl:attribute name="font-size">12pt</xsl:attribute>
		<xsl:attribute name="font-weight">bold</xsl:attribute>
		<xsl:attribute name="space-before">24pt</xsl:attribute>
		<xsl:attribute name="space-after">10pt</xsl:attribute>
		<xsl:attribute name="keep-with-next">always</xsl:attribute>
	</xsl:attribute-set> <!-- title-style -->

	<xsl:template name="refine_title-style">
		<xsl:param name="element-name"/>
		<xsl:variable name="level">
			<xsl:call-template name="getLevel"/>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="@type = 'floating-title' or @type = 'section-title'">
				<xsl:copy-of select="@id"/>
			</xsl:when>
			<xsl:otherwise>
				<!-- <xsl:for-each select="parent::mn:clause">
						<xsl:call-template name="setId"/>
					</xsl:for-each> -->
			</xsl:otherwise>
		</xsl:choose>

		<xsl:if test="$level = 2">
			<xsl:attribute name="font-size">11pt</xsl:attribute>
			<xsl:attribute name="space-before">24pt</xsl:attribute>
			<xsl:if test="../preceding-sibling::*[1][self::mn:fmt-title]">
				<xsl:attribute name="space-before">10pt</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if test="$level &gt;= 3">
			<xsl:attribute name="font-size">10pt</xsl:attribute>
			<xsl:attribute name="space-before">6pt</xsl:attribute>
			<xsl:attribute name="space-after">6pt</xsl:attribute>
		</xsl:if>

		<xsl:if test="../@id = '_document_history' or . = 'Document History'">
			<xsl:attribute name="text-align">center</xsl:attribute>
		</xsl:if>

		<xsl:if test="parent::mn:annex"><!-- Annex title -->
			<xsl:variable name="annex_title_styles">
				<styles xsl:use-attribute-sets="annex-title-style"><xsl:call-template name="refine_annex-title-style"/></styles>
			</xsl:variable>
			<xsl:copy-of select="xalan:nodeset($annex_title_styles)/styles/@*"/>
		</xsl:if>

		<xsl:if test="parent::mn:references[not(@normative='true')] and ancestor::mn:bibliography">
			<xsl:variable name="bibliography_title_styles">
				<styles xsl:use-attribute-sets="bibliography-title-style"><xsl:call-template name="refine_bibliography-title-style"/></styles>
			</xsl:variable>
			<xsl:copy-of select="xalan:nodeset($bibliography_title_styles)/styles/@*"/>
		</xsl:if>
		<!-- $namespace = 'iho' -->
		<xsl:attribute name="role">H<xsl:value-of select="$level"/></xsl:attribute>
	<?extend?>
		<!-- the standards/guideline/resolution families print headings in
				caps; the published manuals and reports keep the authored
				title case ("Scope and Objectives", "Session 1 - Opening of
				the Workshop") -->
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="not($iala_is_report) and not($iala_is_manual) and not($iala_is_information_paper)">
			<xsl:attribute name="text-transform">uppercase</xsl:attribute>
		</xsl:if>
		<xsl:attribute xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color"><xsl:value-of select="$color_corporate_blue"/></xsl:attribute>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_annex">
			<xsl:attribute name="color"><xsl:value-of select="$color_toc_title"/></xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_information_paper">
			<xsl:attribute name="color">black</xsl:attribute>
			<xsl:attribute name="space-before">12pt</xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_model_course">
			<xsl:attribute name="color"><xsl:value-of select="$color_primary_model_course"/></xsl:attribute>
			<xsl:attribute name="space-after">4pt</xsl:attribute>
			<xsl:if test="$level &gt;= 3">
				<xsl:attribute name="text-transform">none</xsl:attribute>
			</xsl:if>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$level = 1">
			<xsl:attribute name="font-size">14pt</xsl:attribute>
			
			<xsl:if test="$iala_is_annex">
				<xsl:attribute name="space-after">6pt</xsl:attribute>
			</xsl:if>
			
			<xsl:if test="$iala_is_recommendation">
				<xsl:if test="not(ancestor::mn:annex)">
					<xsl:attribute name="font-size">24pt</xsl:attribute>
					<xsl:attribute name="color"><xsl:value-of select="$color_toc_title"/></xsl:attribute>
				</xsl:if>
				<xsl:attribute name="margin-bottom">20pt</xsl:attribute>
			</xsl:if>
			
			<xsl:if test="$iala_is_standard">
				<xsl:if test="not(../preceding-sibling::*)">
					<!-- space before Introduction, first page -->
					<xsl:attribute name="margin-top">8mm</xsl:attribute>
				</xsl:if>
				<!-- rule after title, no need big space -->
				<xsl:attribute name="space-after">4pt</xsl:attribute>
			</xsl:if>
			
			<xsl:if test="$iala_is_letter">
				<xsl:attribute name="font-size">11pt</xsl:attribute>
				<xsl:attribute name="font-weight">normal</xsl:attribute>
				<xsl:attribute name="color">black</xsl:attribute>
				<xsl:attribute name="text-decoration">underline</xsl:attribute>
				<xsl:attribute name="text-transform">none</xsl:attribute>
				<xsl:attribute name="space-before">12pt</xsl:attribute>
				<xsl:attribute name="space-after">12pt</xsl:attribute>
			</xsl:if>
			
			<xsl:if test="$iala_is_information_paper">
				<xsl:attribute name="text-transform">uppercase</xsl:attribute>
				<xsl:attribute name="margin-top">12pt</xsl:attribute>
				<xsl:if test="not(preceding-sibling::mn:clause)">
					<xsl:attribute name="margin-top">18pt</xsl:attribute>
				</xsl:if>
			</xsl:if>
			<xsl:if test="$iala_is_manual">
				<xsl:attribute name="font-size">20pt</xsl:attribute>
				<xsl:attribute name="font-weight">normal</xsl:attribute>
			</xsl:if>
			
			<xsl:if test="$iala_is_model_course">
				<xsl:attribute name="color"><xsl:value-of select="$color_primary_recommendation"/></xsl:attribute>
				<xsl:attribute name="font-size">16pt</xsl:attribute>
				<xsl:if test="starts-with(normalize-space(), 'Part ')">
					<xsl:attribute name="break-before">page</xsl:attribute>
				</xsl:if>
				<xsl:if test="ancestor::mn:foreword">
					<xsl:attribute name="text-align">center</xsl:attribute>
					<xsl:attribute name="space-after">18pt</xsl:attribute>
				</xsl:if>
			</xsl:if>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$level = 2">
			<xsl:attribute name="font-size">12pt</xsl:attribute>
			
			<xsl:if test="$iala_is_annex">
				<xsl:attribute name="space-before">12pt</xsl:attribute>
				<xsl:attribute name="space-after">6pt</xsl:attribute>
			</xsl:if>
			
			<xsl:if test="$iala_is_recommendation">
				<xsl:if test="ancestor::mn:annex">
					<xsl:attribute name="font-size">14pt</xsl:attribute>
				</xsl:if>
			</xsl:if>
			<xsl:if test="$iala_is_information_paper">
				<xsl:attribute name="space-before">6pt</xsl:attribute>
				<xsl:attribute name="space-after">6pt</xsl:attribute>
			</xsl:if>
			<xsl:if test="$iala_is_manual">
				<xsl:attribute name="font-size">14pt</xsl:attribute>
			</xsl:if>
			<xsl:if test="$iala_is_model_course">
				<xsl:attribute name="font-size">14pt</xsl:attribute>
				<xsl:if test="contains(normalize-space(), 'Module')">
					<xsl:attribute name="font-size">16pt</xsl:attribute>
					<xsl:attribute name="text-transform">uppercase</xsl:attribute>
					<xsl:attribute name="color"><xsl:value-of select="$color_primary_recommendation"/></xsl:attribute>
				</xsl:if>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$level = 3">
			<xsl:attribute name="font-size">12pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$level = 4">
			<xsl:attribute name="font-size">11pt</xsl:attribute>
			<xsl:if test="$iala_is_manual">
				<xsl:attribute name="font-weight">normal</xsl:attribute>
			</xsl:if>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="ancestor::mn:annex and $level = 2">
			<xsl:attribute name="space-before">20pt</xsl:attribute>
		</xsl:if>
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="../@type = 'recitals'">
			<xsl:attribute name="font-family">Arial</xsl:attribute>
			<xsl:attribute name="font-size">20pt</xsl:attribute>
			<xsl:attribute name="font-weight">normal</xsl:attribute>
			<xsl:attribute name="margin-top">6mm</xsl:attribute>
			<xsl:attribute name="margin-bottom">14.5mm</xsl:attribute>
			<xsl:attribute name="color">rgb(0, 32, 96)</xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">
			<xsl:attribute name="font-size">12pt</xsl:attribute>
			<xsl:attribute name="color"><xsl:value-of select="$color_primary_resolution"/></xsl:attribute>
		</xsl:if>
		
		<xsl:if xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" test="$iala_is_report">
			<xsl:attribute name="color"><xsl:value-of select="$color_primary_resolution"/></xsl:attribute>
			<xsl:if test="ancestor::mn:executivesummary">
				<xsl:attribute name="font-size">16pt</xsl:attribute>
				<xsl:attribute name="text-align">center</xsl:attribute>
				<xsl:attribute name="space-before">12pt</xsl:attribute>
			</xsl:if>
		</xsl:if>
		
	</xsl:template> <!-- refine_title-style -->

	<xsl:attribute-set name="key-style">

	</xsl:attribute-set>

	<xsl:template name="refine_key-style">

	</xsl:template>

	<xsl:attribute-set name="key-name-style" use-attribute-sets="dl-name-style">

	</xsl:attribute-set>

	<xsl:template name="refine_key-name-style">
	</xsl:template>

	<xsl:template match="mn:key">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:key/mn:name">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<fo:block xsl:use-attribute-sets="key-name-style">
				<xsl:call-template name="refine_key-name-style"/>
				<xsl:apply-templates/>
			</fo:block>
		</xsl:if>
	</xsl:template>

	<!-- debug templates -->
	<xsl:template name="debug_contents">
		<xsl:if test="$debug = 'true'">
			<redirect:write file="contents_.xml"> <!-- {java:getTime(java:java.util.Date.new())} -->
				<xsl:copy-of select="$contents"/>
			</redirect:write>
		</xsl:if>
	</xsl:template>

	<xsl:template name="processPrefaceSectionsDefault">
		<xsl:param name="num"/>
		<xsl:for-each select="/*/mn:preface/*[not(self::mn:note or self::mn:admonition)]">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:apply-templates select=".">
				<xsl:with-param name="num" select="$num"/>
			</xsl:apply-templates>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="copyCommonElements">
		<!-- copy bibdata, localized-strings, metanorma-extension and boilerplate -->
		<xsl:copy-of select="/*/*[not(self::mn:preface) and not(self::mn:sections) and not(self::mn:annex) and not(self::mn:bibliography) and not(self::mn:indexsect)]"/>
	</xsl:template>

	<xsl:template name="processMainSectionsDefault">
		<xsl:for-each select="/*/mn:sections/* | /*/mn:bibliography/mn:references[@normative='true']">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:apply-templates select="."/>
		</xsl:for-each>

		<xsl:for-each select="/*/mn:annex">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:apply-templates select="."/>
		</xsl:for-each>

		<xsl:for-each select="/*/mn:bibliography/*[not(@normative='true')] |          /*/mn:bibliography/mn:clause[mn:references[not(@normative='true')]]">
			<xsl:sort select="@displayorder" data-type="number"/>
			<xsl:apply-templates select="."/>
		</xsl:for-each>
	</xsl:template><!-- END: processMainSectionsDefault -->

	<xsl:template name="deleteFile">
		<xsl:param name="filepath"/>
		<xsl:variable name="xml_file" select="java:java.io.File.new($filepath)"/>
		<xsl:variable name="xml_file_path" select="java:toPath($xml_file)"/>
		<xsl:variable name="deletefile" select="java:java.nio.file.Files.deleteIfExists($xml_file_path)"/>
	</xsl:template>

	<xsl:template name="getPageSequenceOrientation">
		<xsl:variable name="previous_orientation" select="preceding-sibling::mn:page_sequence[@orientation][1]/@orientation"/>
		<xsl:choose>
			<xsl:when test="@orientation = 'landscape'">-<xsl:value-of select="@orientation"/></xsl:when>
			<xsl:when test="$previous_orientation = 'landscape' and not(@orientation = 'portrait')">-<xsl:value-of select="$previous_orientation"/></xsl:when>
		</xsl:choose>
	</xsl:template>

	<xsl:variable name="regex_standard_reference">([A-Z]{2,}(/[A-Z]{2,})* \d+(-\d+)*(:\d{4})?)</xsl:variable> <!-- example: ISO 1234:2000 -->
	<xsl:variable name="tag_fo_inline_keep-together_within-line_open">###fo:inline keep-together_within-line###</xsl:variable>
	<xsl:variable name="tag_fo_inline_keep-together_within-line_close">###/fo:inline keep-together_within-line###</xsl:variable>
	<xsl:template match="text()" name="text">
		<xsl:choose>
			<xsl:when test="ancestor::mn:table"><xsl:value-of select="."/></xsl:when>
			<xsl:otherwise>
				<xsl:variable name="text" select="java:replaceAll(java:java.lang.String.new(.),$regex_standard_reference,concat($tag_fo_inline_keep-together_within-line_open,'$1',$tag_fo_inline_keep-together_within-line_close))"/>
				<xsl:call-template name="replace_fo_inline_tags">
					<xsl:with-param name="tag_open" select="$tag_fo_inline_keep-together_within-line_open"/>
					<xsl:with-param name="tag_close" select="$tag_fo_inline_keep-together_within-line_close"/>
					<xsl:with-param name="text" select="$text"/>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="replace_fo_inline_tags">
		<xsl:param name="tag_open"/>
		<xsl:param name="tag_close"/>
		<xsl:param name="text"/>
		<xsl:choose>
			<xsl:when test="contains($text, $tag_open)">
				<xsl:value-of select="substring-before($text, $tag_open)"/>
				<!-- <xsl:text disable-output-escaping="yes">&lt;fo:inline keep-together.within-line="always"&gt;</xsl:text> -->
				<xsl:variable name="text_after" select="substring-after($text, $tag_open)"/>
				<xsl:choose>
					<xsl:when test="local-name(..) = 'keep-together_within-line'"> <!-- prevent two nested <fo:inline keep-together.within-line="always"><fo:inline keep-together.within-line="always" -->
						<xsl:value-of select="substring-before($text_after, $tag_close)"/>
					</xsl:when>
					<xsl:otherwise>
						<fo:inline keep-together.within-line="always" role="SKIP">
							<xsl:value-of select="substring-before($text_after, $tag_close)"/>
						</fo:inline>
					</xsl:otherwise>
				</xsl:choose>
				<!-- <xsl:text disable-output-escaping="yes">&lt;/fo:inline&gt;</xsl:text> -->
				<xsl:call-template name="replace_fo_inline_tags">
					<xsl:with-param name="tag_open" select="$tag_open"/>
					<xsl:with-param name="tag_close" select="$tag_close"/>
					<xsl:with-param name="text" select="substring-after($text_after, $tag_close)"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="$text"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- keep-together for standard's name (ISO 12345:2020), added in mode="update_xml_enclose_keep-together_within-line" -->
	<xsl:template match="*[local-name() = 'keep-together_within-line']">
		<xsl:param name="split_keep-within-line"/>

		<!-- <fo:inline>split_keep-within-line='<xsl:value-of select="$split_keep-within-line"/>'</fo:inline> -->
		<xsl:choose>

			<xsl:when test="normalize-space($split_keep-within-line) = 'true'">
				<xsl:variable name="sep">_</xsl:variable>
				<xsl:variable name="items">
					<xsl:call-template name="split">
						<xsl:with-param name="pText" select="."/>
						<xsl:with-param name="sep" select="$sep"/>
						<xsl:with-param name="normalize-space">false</xsl:with-param>
						<xsl:with-param name="keep_sep">true</xsl:with-param>
					</xsl:call-template>
				</xsl:variable>
				<xsl:for-each select="xalan:nodeset($items)/mnx:item">
					<xsl:choose>
						<xsl:when test=". = $sep">
							<xsl:value-of select="$sep"/><xsl:value-of select="$zero_width_space"/>
						</xsl:when>
						<xsl:otherwise>
							<fo:inline keep-together.within-line="always" role="SKIP"><xsl:apply-templates/></fo:inline>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:for-each>
			</xsl:when>

			<xsl:otherwise>
				<fo:inline keep-together.within-line="always" role="SKIP"><xsl:apply-templates/></fo:inline>
			</xsl:otherwise>

		</xsl:choose>
	</xsl:template>

	<!-- add zero spaces into table cells text -->
	<xsl:template match="*[local-name() = 'td']//text() | *[local-name() = 'th']//text() | *[local-name() = 'dt']//text() | *[local-name() = 'dd']//text()" priority="1">
		<xsl:choose>
			<xsl:when test="parent::*[local-name() = 'keep-together_within-line']">
				<xsl:value-of select="."/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="addZeroWidthSpacesToTextNodes"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="addZeroWidthSpacesToTextNodes">
		<xsl:variable name="text"><text><xsl:call-template name="text"/></text></xsl:variable>
		<!-- <xsl:copy-of select="$text"/> -->
		<xsl:for-each select="xalan:nodeset($text)/text/node()">
			<xsl:choose>
				<xsl:when test="self::text()"><xsl:call-template name="add-zero-spaces-java"/></xsl:when>
				<xsl:otherwise><xsl:copy-of select="."/></xsl:otherwise> <!-- copy 'as-is' for <fo:inline keep-together.within-line="always" ...  -->
			</xsl:choose>
		</xsl:for-each>
	</xsl:template>

	<!-- default: ignore title in sections/p -->
	<xsl:template match="mn:sections/mn:p[starts-with(@class, 'zzSTDTitle')]" priority="3"/>

	<xsl:template match="mn:pagebreak">
		<fo:block break-after="page"/>
		<fo:block> </fo:block>
		<fo:block break-after="page"/>
	</xsl:template>

	<xsl:template match="mn:pagebreak[ancestor::mn:table]" priority="2">
		<fo:block break-after="page"/>
	</xsl:template>

	<xsl:variable name="font_main_root_style">
		<root-style xsl:use-attribute-sets="root-style">
		</root-style>
	</xsl:variable>
	<xsl:variable name="font_main_root_style_font_family" select="xalan:nodeset($font_main_root_style)/root-style/@font-family"/>
	<xsl:variable name="font_main">
		<xsl:choose>
			<xsl:when test="contains($font_main_root_style_font_family, ',')"><xsl:value-of select="substring-before($font_main_root_style_font_family, ',')"/></xsl:when>
			<xsl:otherwise><xsl:value-of select="$font_main_root_style_font_family"/></xsl:otherwise>
		</xsl:choose>
	</xsl:variable>

	<xsl:template name="getLang">
		<xsl:variable name="language_current" select="normalize-space(//mn:bibdata//mn:language[@current = 'true'])"/>
		<xsl:variable name="language">
			<xsl:choose>
				<xsl:when test="$language_current != ''">
					<xsl:value-of select="$language_current"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:variable name="language_current_2" select="normalize-space(xalan:nodeset($bibdata)//mn:bibdata//mn:language[@current = 'true'])"/>
					<xsl:choose>
						<xsl:when test="$language_current_2 != ''">
							<xsl:value-of select="$language_current_2"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:variable name="language_current_3" select="normalize-space(//mn:bibdata//mn:language)"/>
							<xsl:choose>
								<xsl:when test="$language_current_3 != ''">
									<xsl:value-of select="$language_current_3"/>
								</xsl:when>
								<xsl:otherwise>en</xsl:otherwise>
							</xsl:choose>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:choose>
			<xsl:when test="$language = 'English'">en</xsl:when>
			<xsl:otherwise><xsl:value-of select="$language"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getLang_fromCurrentNode">
		<xsl:variable name="language_current" select="normalize-space(.//mn:bibdata//mn:language[@current = 'true'])"/>
		<xsl:variable name="language">
			<xsl:choose>
				<xsl:when test="$language_current != ''">
					<xsl:value-of select="$language_current"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:variable name="language_current_2" select="normalize-space(xalan:nodeset($bibdata)//mn:bibdata//mn:language[@current = 'true'])"/>
					<xsl:choose>
						<xsl:when test="$language_current_2 != ''">
							<xsl:value-of select="$language_current_2"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:value-of select=".//mn:bibdata//mn:language"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:choose>
			<xsl:when test="$language = 'English'">en</xsl:when>
			<xsl:otherwise><xsl:value-of select="$language"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="capitalizeWords">
		<xsl:param name="str"/>
		<xsl:variable name="str2" select="translate($str, '-', ' ')"/>
		<xsl:choose>
			<xsl:when test="contains($str2, ' ')">
				<xsl:variable name="substr" select="substring-before($str2, ' ')"/>
				<xsl:call-template name="capitalize">
					<xsl:with-param name="str" select="$substr"/>
				</xsl:call-template>
				<xsl:text> </xsl:text>
				<xsl:call-template name="capitalizeWords">
					<xsl:with-param name="str" select="substring-after($str2, ' ')"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="capitalize">
					<xsl:with-param name="str" select="$str2"/>
				</xsl:call-template>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="capitalize">
		<xsl:param name="str"/>
		<xsl:value-of select="java:toUpperCase(java:java.lang.String.new(substring($str, 1, 1)))"/>
		<xsl:value-of select="substring($str, 2)"/>
	</xsl:template>

	<xsl:template match="mn:localityStack"/>

	<xsl:variable name="pdfAttachmentsList_">
		<xsl:for-each select="//mn:metanorma/mn:metanorma-extension/mn:attachment">
			<attachment filename="{@name}"/>
		</xsl:for-each>
		<xsl:if test="not(//mn:metanorma/mn:metanorma-extension/mn:attachment)">
			<xsl:for-each select="//mn:bibitem[@hidden = 'true'][mn:uri[@type = 'attachment']]">
				<xsl:variable name="attachment_path" select="mn:uri[@type = 'attachment']"/>
				<attachment filename="{$attachment_path}"/>
			</xsl:for-each>
		</xsl:if>
	</xsl:variable>
	<xsl:variable name="pdfAttachmentsList" select="xalan:nodeset($pdfAttachmentsList_)"/>

	<xsl:template name="getAltText">
		<xsl:choose>
			<xsl:when test="normalize-space(.) = ''"><xsl:value-of select="@target"/></xsl:when>
			<xsl:otherwise><xsl:value-of select="normalize-space(translate(normalize-space(), ' —', ' -'))"/></xsl:otherwise>
			<!-- <xsl:otherwise><xsl:value-of select="@target"/></xsl:otherwise> -->
		</xsl:choose>
	</xsl:template>

	<xsl:template name="setBlockSpanAll">
		<xsl:if test="@columns = 1 or     (local-name() = 'p' and *[@columns = 1])"><xsl:attribute name="span">all</xsl:attribute></xsl:if>
	</xsl:template>

	<xsl:template name="getSection">
		<xsl:choose xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns">
			<xsl:when test="($iala_guide_family or $iala_is_standard) and self::mn:references[@normative = 'false']">
				<xsl:call-template name="getReferencesNumber"/>
				<xsl:text>.</xsl:text>
			</xsl:when>
			<xsl:when test="$iala_is_model_course and self::mn:clause[starts-with(normalize-space(mn:title), 'Part') or starts-with(normalize-space(mn:title), 'Module ')]">
				<!-- the published model courses print their part dividers unnumbered -->
			</xsl:when>
			<xsl:when test="$iala_is_model_course and self::*[self::mn:clause or self::mn:definitions][ancestor::mn:clause[starts-with(normalize-space(mn:title), 'Part')]]">
				<!-- descendants of a part divider drop the part segment of
						their number: "2.1" under PART 2 prints as "1" -->
				<xsl:variable name="label">
					<xsl:value-of select="normalize-space(mn:fmt-title//mn:span[@class = 'fmt-caption-delim'][mn:tab][1]/preceding-sibling::node()[not(self::mn:annotation)])"/>
				</xsl:variable>
				<xsl:value-of select="substring-after($label, '.')"/>
				<xsl:if test="mn:fmt-title[@depth &gt;= 2]">
					<xsl:text>.</xsl:text>
				</xsl:if>
			</xsl:when>
			<xsl:when test="$iala_is_recommendation and self::mn:clause[mn:fmt-title[normalize-space(mn:semx[@element = 'title']) = 'The Council']]">
				<!-- omit number 1 for The Council section -->
			</xsl:when>
			<xsl:when test="$iala_is_recommendation and ancestor::mn:annex and        self::mn:clause[mn:fmt-title[@depth &gt;= 2]/mn:span[@class = 'fmt-caption-label']]">
				<xsl:copy-of select="mn:fmt-title/mn:span[@class = 'fmt-caption-label']/node()[position() &gt; 2]"/>
				<xsl:text>.</xsl:text>
			</xsl:when>
			
			<xsl:when test="mn:fmt-title">
				<xsl:variable name="fmt_title_section">
					<xsl:choose>
						<xsl:when test="$iala_is_manual and ancestor-or-self::mn:annex">
							<xsl:apply-templates select="mn:fmt-title//mn:span[@class = 'fmt-caption-delim'][mn:tab][1]/preceding-sibling::node()[not(self::mn:annotation)]" mode="update_xml_step1"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:copy-of select="mn:fmt-title//mn:span[@class = 'fmt-caption-delim'][mn:tab][1]/preceding-sibling::node()[not(self::mn:annotation)]"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:variable name="title_value">
					<xsl:value-of select="normalize-space($fmt_title_section)"/>
					<xsl:if test="normalize-space($fmt_title_section) = ''">
						<xsl:value-of select="mn:fmt-title/mn:tab[1]/preceding-sibling::node()"/>
					</xsl:if>
				</xsl:variable>
				<xsl:value-of select="$title_value"/>
				<xsl:if test="($iala_guide_family or $iala_is_standard) and normalize-space($title_value) != ''">
					<xsl:text>.</xsl:text>
				</xsl:if>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="mn:title/mn:tab[1]/preceding-sibling::node()"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getName">
		<xsl:choose>
			<xsl:when test="mn:fmt-title//mn:span[@class = 'fmt-caption-delim'][mn:tab]">
				<xsl:copy-of select="mn:fmt-title//mn:span[@class = 'fmt-caption-delim'][mn:tab][1]/following-sibling::node()"/>
			</xsl:when>
			<xsl:when test="mn:fmt-title/mn:tab">
				<xsl:copy-of select="mn:fmt-title/mn:tab[1]/following-sibling::node()"/>
			</xsl:when>
			<xsl:when test="mn:fmt-title">
				<xsl:copy-of select="mn:fmt-title/node()"/>
			</xsl:when>
			<xsl:when test="mn:title/mn:tab">
				<xsl:copy-of select="mn:title/mn:tab[1]/following-sibling::node()"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy-of select="mn:title/node()"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="extractSection">
		<xsl:value-of select="mn:tab[1]/preceding-sibling::node()"/>
	</xsl:template>

	<xsl:template name="extractTitle">
		<xsl:choose>
				<xsl:when test="mn:tab">
					<xsl:apply-templates select="mn:tab[1]/following-sibling::node()"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:apply-templates/>
				</xsl:otherwise>
			</xsl:choose>
	</xsl:template>

	<xsl:attribute-set name="reset-margins-style">
		<xsl:attribute name="margin-left">0mm</xsl:attribute>
		<xsl:attribute name="margin-right">0mm</xsl:attribute>
		<xsl:attribute name="role">SKIP</xsl:attribute>
	</xsl:attribute-set>

	<xsl:attribute-set name="clause-style">
		<xsl:attribute name="role">Sect</xsl:attribute>
	</xsl:attribute-set>

	<xsl:template name="refine_clause-style">
		<xsl:if test="parent::mn:copyright-statement">
			<xsl:attribute name="role">SKIP</xsl:attribute>
		</xsl:if>
	</xsl:template> <!-- refine_clause-style -->

	<!-- main sections -->
	<xsl:template match="/*/mn:sections/*" name="sections_node" priority="2">
		<xsl:call-template name="setNamedDestination"/>
		<fo:block role="Sect">
			<xsl:call-template name="setId"/>

			<xsl:call-template name="sections_element_style"/>
			<xsl:copy-of select="@role"/>

			<!-- <xsl:if test="$namespace = 'rsd'"> -->
			<xsl:call-template name="addTagElementT"/>
			<!-- </xsl:if> -->

			<xsl:call-template name="addReviewHelper"/>

			<xsl:apply-templates/>
		</fo:block>

	</xsl:template>

	<!-- note: @top-level added in mode=" update_xml_step_move_pagebreak" -->
	<xsl:template match="mn:sections/mn:page_sequence/*[not(@top-level)]" priority="2">
		<xsl:choose>
			<xsl:when test="self::mn:clause and normalize-space() = '' and count(*) = 0"/>
			<xsl:otherwise>
				<xsl:call-template name="sections_node"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- page_sequence/sections/clause -->
	<xsl:template match="mn:page_sequence/mn:sections/*[not(@top-level)]" priority="2">
		<xsl:choose>
			<xsl:when test="self::mn:clause and normalize-space() = '' and count(*) = 0"/>
			<xsl:otherwise>
				<xsl:call-template name="sections_node"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="sections_element_style">
		<xsl:attribute name="role">Sect</xsl:attribute>
		<xsl:if test="ancestor::mn:sections or ancestor::mn:annex">
			<xsl:variable name="title_styles">
				<xsl:for-each select="mn:fmt-title">
					<styles xsl:use-attribute-sets="title-style"><xsl:call-template name="refine_title-style"/></styles>
				</xsl:for-each>
			</xsl:variable>
			<xsl:copy-of select="xalan:nodeset($title_styles)//styles/@*[local-name() = 'space-before' or local-name() = 'margin-top']"/>
		</xsl:if>
	</xsl:template> <!-- sections_element_style -->

	<xsl:template match="//mn:metanorma/mn:preface/*" priority="2" name="preface_node"> <!-- /*/mn:preface/* -->
		<fo:block break-after="page"/>
		<xsl:call-template name="setNamedDestination"/>
		<fo:block role="Sect">
			<xsl:copy-of select="@role"/>
			<xsl:call-template name="addTagElementT"/>
			<xsl:call-template name="setId"/>
			<xsl:call-template name="addReviewHelper"/>
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<!-- preface/ page_sequence/clause -->
	<xsl:template match="mn:preface/mn:page_sequence/*[not(@top-level)]" priority="2"> <!-- /*/mn:preface/* -->
		<xsl:choose>
			<xsl:when test="self::mn:clause and normalize-space() = '' and count(*) = 0"/>
			<xsl:otherwise>
				<xsl:call-template name="preface_node"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- page_sequence/preface/clause -->
	<xsl:template match="mn:page_sequence/mn:preface/*[not(@top-level)]" priority="2"> <!-- /*/mn:preface/* -->
		<xsl:choose>
			<xsl:when test="self::mn:clause and normalize-space() = '' and count(*) = 0"/>
			<xsl:otherwise>
				<xsl:call-template name="preface_node"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:clause[normalize-space() != '' or mn:figure or @id]" name="template_clause"> <!-- if clause isn't empty -->
		<xsl:call-template name="setNamedDestination"/>
		<fo:block role="Sect">

			<xsl:call-template name="setId"/>

			<xsl:call-template name="addTagElementT"/>

			<xsl:call-template name="setBlockSpanAll"/>

			<xsl:call-template name="refine_clause-style"/>
			<xsl:copy-of select="@role"/>

			<xsl:call-template name="addReviewHelper"/>

			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template match="mn:name/text() | mn:fmt-name/text()">
		<!-- 0xA0 to space replacement -->
		<xsl:value-of select="java:replaceAll(java:java.lang.String.new(.),' ',' ')"/>
	</xsl:template>

	<!-- for case when update_xml_step1 (common.updatexml.xsl) doesn't apply when $table_if = 'true' -->
	<xsl:template match="mn:title[following-sibling::*[1][self::mn:fmt-title]]"/>
	<xsl:template match="mn:name[following-sibling::*[1][self::mn:fmt-name]]"/>

	<!-- insert fo:basic-link, if external-destination or internal-destination is non-empty, otherwise insert fo:inline -->
	<xsl:template name="insert_basic_link">
		<xsl:param name="element"/>
		<xsl:param name="wrapper">true</xsl:param>
		<xsl:variable name="element_node" select="xalan:nodeset($element)"/>
		<xsl:variable name="external-destination" select="normalize-space(count($element_node/fo:basic-link/@external-destination[. != '']) = 1)"/>
		<xsl:variable name="internal-destination" select="normalize-space(count($element_node/fo:basic-link/@internal-destination[. != '']) = 1)"/>
		<xsl:choose>
			<xsl:when test="$internal-destination = 'true' and $wrapper = 'true'">
				<fo:wrapper role="Reference">
					<xsl:copy-of select="$element_node"/>
				</fo:wrapper>
			</xsl:when>
			<xsl:when test="$internal-destination = 'true' or $external-destination = 'true'">
				<xsl:copy-of select="$element_node"/>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline>
					<xsl:for-each select="$element_node/fo:basic-link/@*[local-name() != 'external-destination' and local-name() != 'internal-destination' and local-name() != 'alt-text']">
						<xsl:attribute name="{local-name()}"><xsl:value-of select="."/></xsl:attribute>
					</xsl:for-each>
					<xsl:copy-of select="$element_node/fo:basic-link/node()"/>
				</fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template match="mn:variant-title"/> <!-- [@type = 'sub'] -->
	<xsl:template match="mn:variant-title[@type = 'sub']" mode="subtitle">
		<fo:inline padding-right="5mm"> </fo:inline>
		<fo:inline><xsl:apply-templates/></fo:inline>
	</xsl:template>

	<xsl:template match="mn:blacksquare" name="blacksquare">
		<fo:inline padding-right="2.5mm" baseline-shift="5%">
			<fo:instream-foreign-object content-height="2mm" content-width="2mm" fox:alt-text="Quad" fox:placement="Inline">
					<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xml:space="preserve" viewBox="0 0 2 2">
						<rect x="0" y="0" width="2" height="2" fill="black"/>
					</svg>
				</fo:instream-foreign-object>
		</fo:inline>
	</xsl:template>

	<xsl:template match="@language">
		<xsl:copy-of select="."/>
	</xsl:template>

	<xsl:template match="mn:p[@type = 'floating-title' or @type = 'section-title']" priority="4">
		<xsl:call-template name="title"/>
	</xsl:template>

	<!-- https://github.com/metanorma/isodoc/issues/652 -->
	<xsl:template match="mn:quote/mn:source"/>
	<xsl:template match="mn:quote/mn:author"/>
	<xsl:template match="mn:amend"/>

	<!-- fmt-title renamed to title in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-title" /> -->

	<!-- fmt-name renamed to name in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-name" /> -->

	<!-- fmt-preferred renamed to preferred in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-preferred" /> -->

	<!-- fmt-admitted renamed to admitted in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-admitted" /> -->

	<!-- fmt-deprecates renamed to deprecates in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-deprecates" /> -->

	<!-- fmt-definition renamed to definition in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-definition" /> -->

	<!-- fmt-termsource renamed to termsource in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-termsource" /> -->

	<!-- fmt-source renamed to source in update_xml_step1 -->
	<!-- <xsl:template match="mn:fmt-source" /> -->

	<xsl:template match="mn:semx">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:fmt-xref-label"/>

	<xsl:template match="mn:concept"/>

	<xsl:template match="mn:fmt-concept">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="mn:erefstack"/>

	<xsl:template match="mn:svgmap"/>

	<xsl:template match="mn:name[following-sibling::*[1][self::mn:fmt-name]]"/>

	<!-- for correct rendering combining chars, added in mode="update_xml_step2" -->
	<xsl:template match="*[local-name() = 'lang_none']">
		<fo:inline xml:lang="none"><xsl:value-of select="."/></fo:inline>
	</xsl:template>

	<xsl:template name="addTagElementT">
		<xsl:variable name="title_">
			<xsl:apply-templates select="mn:fmt-title" mode="bookmarks"/>
			<xsl:if test="not(mn:fmt-title) and self::mn:term">
				<name>
					<xsl:apply-templates select="mn:fmt-name" mode="bookmarks"/>
					<xsl:text> </xsl:text>
					<xsl:apply-templates select="mn:fmt-preferred/node()[1]"/>
				</name>
			</xsl:if>
		</xsl:variable>
		<xsl:variable name="title" select="normalize-space(translate($title_, concat($em_space,'  '), '   '))"/>
		<xsl:if test="$title != ''">
			<xsl:attribute name="fox:title">
				<xsl:if test="ancestor::mn:sections">
					<xsl:text>Section </xsl:text>
				</xsl:if>
				<xsl:value-of select="$title"/></xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template name="replaceChar">
		<xsl:param name="text"/>
		<xsl:param name="replace"/>
		<xsl:param name="by"/>
		<xsl:choose>
			<xsl:when test="$text = '' or $replace = '' or not($replace)">
				<xsl:value-of select="$text"/>
			</xsl:when>
			<xsl:when test="contains($text, $replace)">
				<xsl:value-of select="substring-before($text,$replace)"/>
				<xsl:element name="inlineChar" namespace="{$namespace_full}"><xsl:value-of select="$by"/></xsl:element>
				<xsl:call-template name="replaceChar">
						<xsl:with-param name="text" select="substring-after($text,$replace)"/>
						<xsl:with-param name="replace" select="$replace"/>
						<xsl:with-param name="by" select="$by"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$text"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- inlineChar added in the template replaceChar -->
	<xsl:template match="mn:inlineChar">
		<fo:inline><xsl:value-of select="."/></fo:inline>
	</xsl:template>

	<xsl:template name="printEdition">
		<xsl:variable name="edition_i18n" select="normalize-space((//mn:metanorma)[1]/mn:bibdata/mn:edition[normalize-space(@language) != ''])"/>
		<xsl:choose>
			<xsl:when test="$edition_i18n != ''">
				<!-- Example: <edition language="fr">deuxième édition</edition> -->
				<xsl:call-template name="capitalize">
					<xsl:with-param name="str" select="$edition_i18n"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="edition" select="normalize-space((//mn:metanorma)[1]/mn:bibdata/mn:edition)"/>
				<xsl:if test="$edition != ''"> <!-- Example: 1.3 -->
					<xsl:call-template name="capitalize">
						<xsl:with-param name="str">
							<xsl:call-template name="getLocalizedString">
								<xsl:with-param name="key">edition</xsl:with-param>
							</xsl:call-template>
						</xsl:with-param>
					</xsl:call-template>
					<xsl:text> </xsl:text>
					<xsl:value-of select="$edition"/>
				</xsl:if>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- convert YYYY-MM-DD to 'Month YYYY' or 'Month DD, YYYY' or DD Month YYYY -->
	<xsl:template name="convertDate">
		<xsl:param name="date"/>
		<xsl:param name="format" select="'short'"/>
		<xsl:variable name="year" select="substring($date, 1, 4)"/>
		<xsl:variable name="month" select="substring($date, 6, 2)"/>
		<xsl:variable name="day" select="substring($date, 9, 2)"/>
		<xsl:variable name="monthStr">
			<xsl:call-template name="getMonthByNum">
				<xsl:with-param name="num" select="$month"/>
				<xsl:with-param name="lowercase" select="'true'"/>
			</xsl:call-template>
		</xsl:variable>
		<xsl:variable name="monthStr_localized">
			<xsl:if test="normalize-space($monthStr) != ''"><xsl:call-template name="getLocalizedString"><xsl:with-param name="key">month_<xsl:value-of select="$monthStr"/></xsl:with-param></xsl:call-template></xsl:if>
		</xsl:variable>
		<xsl:variable name="result">
			<xsl:choose>
				<xsl:when test="$format = 'ddMMyyyy'"> <!-- convert date from format 2007-04-01 to 1 April 2007 -->
					<xsl:if test="$day != ''"><xsl:value-of select="number($day)"/></xsl:if>
					<xsl:text> </xsl:text>
					<xsl:value-of select="normalize-space(concat($monthStr_localized, ' ' , $year))"/>
				</xsl:when>
				<xsl:when test="$format = 'ddMM'">
					<xsl:if test="$day != ''"><xsl:value-of select="number($day)"/></xsl:if>
					<xsl:text> </xsl:text><xsl:value-of select="$monthStr_localized"/>
				</xsl:when>
				<xsl:when test="$format = 'short' or $day = ''">
					<xsl:value-of select="normalize-space(concat($monthStr_localized, ' ', $year))"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="normalize-space(concat($monthStr_localized, ' ', $day, ', ' , $year))"/> <!-- January 01, 2022 -->
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:value-of select="$result"/>
	</xsl:template> <!-- convertDate -->

	<!-- return Month's name by number -->
	<xsl:template name="getMonthByNum">
		<xsl:param name="num"/>
		<xsl:param name="lang">en</xsl:param>
		<xsl:param name="lowercase">false</xsl:param> <!-- return 'january' instead of 'January' -->
		<xsl:variable name="monthStr_">
			<xsl:choose>
				<xsl:when test="$lang = 'fr'">
					<xsl:choose>
						<xsl:when test="$num = '01'">Janvier</xsl:when>
						<xsl:when test="$num = '02'">Février</xsl:when>
						<xsl:when test="$num = '03'">Mars</xsl:when>
						<xsl:when test="$num = '04'">Avril</xsl:when>
						<xsl:when test="$num = '05'">Mai</xsl:when>
						<xsl:when test="$num = '06'">Juin</xsl:when>
						<xsl:when test="$num = '07'">Juillet</xsl:when>
						<xsl:when test="$num = '08'">Août</xsl:when>
						<xsl:when test="$num = '09'">Septembre</xsl:when>
						<xsl:when test="$num = '10'">Octobre</xsl:when>
						<xsl:when test="$num = '11'">Novembre</xsl:when>
						<xsl:when test="$num = '12'">Décembre</xsl:when>
					</xsl:choose>
				</xsl:when>
				<xsl:otherwise>
					<xsl:choose>
						<xsl:when test="$num = '01'">January</xsl:when>
						<xsl:when test="$num = '02'">February</xsl:when>
						<xsl:when test="$num = '03'">March</xsl:when>
						<xsl:when test="$num = '04'">April</xsl:when>
						<xsl:when test="$num = '05'">May</xsl:when>
						<xsl:when test="$num = '06'">June</xsl:when>
						<xsl:when test="$num = '07'">July</xsl:when>
						<xsl:when test="$num = '08'">August</xsl:when>
						<xsl:when test="$num = '09'">September</xsl:when>
						<xsl:when test="$num = '10'">October</xsl:when>
						<xsl:when test="$num = '11'">November</xsl:when>
						<xsl:when test="$num = '12'">December</xsl:when>
					</xsl:choose>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="normalize-space($lowercase) = 'true'">
				<xsl:value-of select="java:toLowerCase(java:java.lang.String.new($monthStr_))"/>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="$monthStr_"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- getMonthByNum -->

	<!-- return Month's name by number from localized strings -->
	<xsl:template name="getMonthLocalizedByNum">
		<xsl:param name="num"/>
		<xsl:variable name="monthStr">
			<xsl:choose>
				<xsl:when test="$num = '01'">january</xsl:when>
				<xsl:when test="$num = '02'">february</xsl:when>
				<xsl:when test="$num = '03'">march</xsl:when>
				<xsl:when test="$num = '04'">april</xsl:when>
				<xsl:when test="$num = '05'">may</xsl:when>
				<xsl:when test="$num = '06'">june</xsl:when>
				<xsl:when test="$num = '07'">july</xsl:when>
				<xsl:when test="$num = '08'">august</xsl:when>
				<xsl:when test="$num = '09'">september</xsl:when>
				<xsl:when test="$num = '10'">october</xsl:when>
				<xsl:when test="$num = '11'">november</xsl:when>
				<xsl:when test="$num = '12'">december</xsl:when>
			</xsl:choose>
		</xsl:variable>
		<xsl:call-template name="getLocalizedString">
			<xsl:with-param name="key">month_<xsl:value-of select="$monthStr"/></xsl:with-param>
		</xsl:call-template>
	</xsl:template> <!-- getMonthLocalizedByNum -->

	<xsl:template name="insertKeywords">
		<xsl:param name="sorting" select="'true'"/>
		<xsl:param name="meta" select="'false'"/>
		<xsl:param name="charAtEnd" select="'.'"/>
		<xsl:param name="charDelim" select="', '"/>
		<xsl:choose>
			<xsl:when test="$sorting = 'true' or $sorting = 'yes'">
				<xsl:for-each select="//mn:metanorma/mn:bibdata//mn:keyword">
					<xsl:sort data-type="text" order="ascending"/>
					<xsl:call-template name="insertKeyword">
						<xsl:with-param name="meta" select="$meta"/>
						<xsl:with-param name="charAtEnd" select="$charAtEnd"/>
						<xsl:with-param name="charDelim" select="$charDelim"/>
					</xsl:call-template>
				</xsl:for-each>
			</xsl:when>
			<xsl:otherwise>
				<xsl:for-each select="//mn:metanorma/mn:bibdata//mn:keyword">
					<xsl:call-template name="insertKeyword">
						<xsl:with-param name="meta" select="$meta"/>
						<xsl:with-param name="charAtEnd" select="$charAtEnd"/>
						<xsl:with-param name="charDelim" select="$charDelim"/>
					</xsl:call-template>
				</xsl:for-each>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertKeyword">
		<xsl:param name="charAtEnd"/>
		<xsl:param name="charDelim"/>
		<xsl:param name="meta"/>
		<xsl:choose>
			<xsl:when test="$meta = 'true'">
				<xsl:value-of select="."/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:apply-templates/>
			</xsl:otherwise>
		</xsl:choose>
		<xsl:choose>
			<xsl:when test="position() != last()"><xsl:value-of select="$charDelim"/></xsl:when>
			<xsl:otherwise><xsl:value-of select="$charAtEnd"/></xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="addPDFUAmeta">
		<pdf:catalog xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf">
			<pdf:dictionary type="normal" key="ViewerPreferences">
				<pdf:boolean key="DisplayDocTitle">true</pdf:boolean>
			</pdf:dictionary>
		</pdf:catalog>
		<x:xmpmeta xmlns:x="adobe:ns:meta/">
			<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
				<!-- Commented after upgrade to Apache FOP 2.10
				<rdf:Description xmlns:pdfaExtension="http://www.aiim.org/pdfa/ns/extension/" xmlns:pdfaProperty="http://www.aiim.org/pdfa/ns/property#" xmlns:pdfaSchema="http://www.aiim.org/pdfa/ns/schema#" rdf:about="">
					<pdfaExtension:schemas>
						<rdf:Bag>
							<rdf:li rdf:parseType="Resource">
								<pdfaSchema:namespaceURI>http://www.aiim.org/pdfua/ns/id/</pdfaSchema:namespaceURI>
								<pdfaSchema:prefix>pdfuaid</pdfaSchema:prefix>
								<pdfaSchema:schema>PDF/UA identification schema</pdfaSchema:schema>
								<pdfaSchema:property>
									<rdf:Seq>
										<rdf:li rdf:parseType="Resource">
											<pdfaProperty:category>internal</pdfaProperty:category>
											<pdfaProperty:description>PDF/UA version identifier</pdfaProperty:description>
											<pdfaProperty:name>part</pdfaProperty:name>
											<pdfaProperty:valueType>Integer</pdfaProperty:valueType>
										</rdf:li>
										<rdf:li rdf:parseType="Resource">
											<pdfaProperty:category>internal</pdfaProperty:category>
											<pdfaProperty:description>PDF/UA amendment identifier</pdfaProperty:description>
											<pdfaProperty:name>amd</pdfaProperty:name>
											<pdfaProperty:valueType>Text</pdfaProperty:valueType>
										</rdf:li>
										<rdf:li rdf:parseType="Resource">
											<pdfaProperty:category>internal</pdfaProperty:category>
											<pdfaProperty:description>PDF/UA corrigenda identifier</pdfaProperty:description>
											<pdfaProperty:name>corr</pdfaProperty:name>
											<pdfaProperty:valueType>Text</pdfaProperty:valueType>
										</rdf:li>
									</rdf:Seq>
								</pdfaSchema:property>
							</rdf:li>
						</rdf:Bag>
					</pdfaExtension:schemas>
				</rdf:Description> -->
				<rdf:Description xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:pdf="http://ns.adobe.com/pdf/1.3/" rdf:about="">
				<!-- Dublin Core properties go here -->
					<dc:title>
						<xsl:variable name="title">
							<xsl:for-each select="(//mn:metanorma)[1]/mn:bibdata">
								<xsl:value-of select="mn:title[@language = $lang]"/>

							</xsl:for-each>
						</xsl:variable>
						<rdf:Alt>
							<rdf:li xml:lang="x-default">
								<xsl:choose>
									<xsl:when test="normalize-space($title) != ''">
										<xsl:value-of select="$title"/>
									</xsl:when>
									<xsl:otherwise>
										<xsl:text> </xsl:text>
									</xsl:otherwise>
								</xsl:choose>
							</rdf:li>
						</rdf:Alt>
					</dc:title>
					<xsl:variable name="dc_creator">
						<xsl:for-each select="(//mn:metanorma)[1]/mn:bibdata">
							<rdf:Seq>
								<xsl:for-each select="mn:contributor[mn:role[not(mn:description)]/@type='author']">
									<rdf:li>
										<xsl:value-of select="mn:organization/mn:name"/>
									</rdf:li>
									<!-- <xsl:if test="position() != last()">; </xsl:if> -->
								</xsl:for-each>
							</rdf:Seq>
						</xsl:for-each>
					</xsl:variable>
					<xsl:if test="normalize-space($dc_creator) != ''">
						<dc:creator>
							<xsl:copy-of select="$dc_creator"/>
						</dc:creator>
					</xsl:if>

					<xsl:variable name="dc_description">
						<xsl:variable name="abstract">
							<xsl:copy-of select="//mn:metanorma/mn:preface/mn:abstract//text()[not(ancestor::mn:fmt-title) and not(ancestor::mn:title) and not(ancestor::mn:fmt-xref-label)]"/>
						</xsl:variable>
						<rdf:Alt>
							<rdf:li xml:lang="x-default">
								<xsl:value-of select="normalize-space($abstract)"/>
							</rdf:li>
						</rdf:Alt>
					</xsl:variable>
					<xsl:if test="normalize-space($dc_description)">
						<dc:description>
							<xsl:copy-of select="$dc_description"/>
						</dc:description>
					</xsl:if>

					<pdf:Keywords>
						<xsl:call-template name="insertKeywords">
							<xsl:with-param name="meta">true</xsl:with-param>
						</xsl:call-template>
					</pdf:Keywords>
				</rdf:Description>
				<rdf:Description xmlns:xmp="http://ns.adobe.com/xap/1.0/" rdf:about="">
					<!-- XMP properties go here -->
					<xmp:CreatorTool/>
				</rdf:Description>
			</rdf:RDF>
		</x:xmpmeta>
		<!-- add attachments -->
		<xsl:for-each select="//mn:metanorma/mn:metanorma-extension/mn:attachment">
			<xsl:variable name="bibitem_attachment_" select="//mn:bibitem[@hidden = 'true'][mn:uri[@type = 'attachment'] = current()/@name]"/>
			<xsl:variable name="bibitem_attachment" select="xalan:nodeset($bibitem_attachment_)"/>
			<xsl:variable name="description" select="normalize-space($bibitem_attachment/mn:formattedref)"/>
			<xsl:variable name="filename" select="java:org.metanorma.fop.Util.getFilenameFromPath(@name)"/>
			<!-- Todo: need update -->
			<xsl:variable name="afrelationship" select="normalize-space($bibitem_attachment//mn:classification[@type = 'pdf-AFRelationship'])"/>
			<xsl:variable name="volatile" select="normalize-space($bibitem_attachment//mn:classification[@type = 'pdf-volatile'])"/>

			<pdf:embedded-file xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" filename="{$filename}" link-as-file-annotation="true">
				<xsl:attribute name="src">
					<xsl:choose>
						<xsl:when test="normalize-space() != ''">
							<xsl:variable name="src_attachment" select="java:replaceAll(java:java.lang.String.new(.),'(&#13;&#10;|&#13;|&#10;)', '')"/> <!-- remove line breaks -->
							<xsl:value-of select="$src_attachment"/>
						</xsl:when>
						<xsl:otherwise>
							<xsl:variable name="url" select="concat('url(file:///',$inputxml_basepath , @name, ')')"/>
							<xsl:value-of select="$url"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:attribute>
				<xsl:if test="$description != ''">
					<xsl:attribute name="description"><xsl:value-of select="$description"/></xsl:attribute>
				</xsl:if>
				<xsl:if test="$afrelationship != ''">
					<xsl:attribute name="afrelationship"><xsl:value-of select="$afrelationship"/></xsl:attribute>
				</xsl:if>
				<xsl:if test="$volatile != ''">
					<xsl:attribute name="volatile"><xsl:value-of select="$volatile"/></xsl:attribute>
				</xsl:if>
			</pdf:embedded-file>
		</xsl:for-each>
		<!-- references to external attachments (no binary-encoded within the Metanorma XML file) -->
		<xsl:if test="not(//mn:metanorma/mn:metanorma-extension/mn:attachment)">
			<xsl:for-each select="//mn:bibitem[@hidden = 'true'][mn:uri[@type = 'attachment']]">
				<xsl:variable name="attachment_path" select="mn:uri[@type = 'attachment']"/>
				<xsl:variable name="attachment_name" select="java:org.metanorma.fop.Util.getFilenameFromPath($attachment_path)"/>
				<!-- <xsl:variable name="url" select="concat('url(file:///',$basepath, $attachment_path, ')')"/> -->
				<!-- See https://github.com/metanorma/metanorma-iso/issues/1369 -->
				<xsl:variable name="url" select="concat('url(file:///',$outputpdf_basepath, $attachment_path, ')')"/>
				<xsl:variable name="description" select="normalize-space(mn:formattedref)"/>
				<!-- Todo: need update -->
				<xsl:variable name="afrelationship" select="normalize-space(.//mn:classification[@type = 'pdf-AFRelationship'])"/>
				<xsl:variable name="volatile" select="normalize-space(.//mn:classification[@type = 'pdf-volatile'])"/>
				<pdf:embedded-file xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" src="{$url}" filename="{$attachment_name}" link-as-file-annotation="true">
					<xsl:if test="$description != ''">
						<xsl:attribute name="description"><xsl:value-of select="$description"/></xsl:attribute>
					</xsl:if>
					<xsl:if test="$afrelationship != ''">
						<xsl:attribute name="afrelationship"><xsl:value-of select="$afrelationship"/></xsl:attribute>
					</xsl:if>
					<xsl:if test="$volatile != ''">
						<xsl:attribute name="volatile"><xsl:value-of select="$volatile"/></xsl:attribute>
					</xsl:if>
				</pdf:embedded-file>
			</xsl:for-each>
		</xsl:if>
	</xsl:template> <!-- addPDFUAmeta -->

	<xsl:template name="getId">
		<xsl:choose>
			<xsl:when test="../@id">
				<xsl:value-of select="../@id"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="concat(generate-id(..), '_', text())"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- Get or calculate depth of the element -->
	<xsl:template name="getLevel">
		<xsl:param name="depth"/>
		<!-- <xsl:message>
			<xsl:choose>
				<xsl:when test="local-name() = 'title'">title=<xsl:value-of select="."/></xsl:when>
				<xsl:when test="local-name() = 'clause'">clause/title=<xsl:value-of select="mn:title"/></xsl:when>
			</xsl:choose>
		</xsl:message> -->
		<xsl:choose>
			<xsl:when test="normalize-space(@depth) != ''">
				<xsl:value-of select="@depth"/>
			</xsl:when>
			<xsl:when test="normalize-space($depth) != ''">
				<xsl:value-of select="$depth"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="level_total" select="count(ancestor::*[local-name() != 'page_sequence'])"/>
				<xsl:variable name="level">
					<xsl:choose>
						<xsl:when test="parent::mn:preface">
							<xsl:value-of select="$level_total - 1"/>
						</xsl:when>
						<xsl:when test="ancestor::mn:preface and not(ancestor::mn:foreword) and not(ancestor::mn:introduction)"> <!-- for preface/clause -->
							<xsl:value-of select="$level_total - 1"/>
						</xsl:when>
						<xsl:when test="ancestor::mn:preface">
							<xsl:value-of select="$level_total - 2"/>
						</xsl:when>
						<xsl:when test="ancestor::mn:sections and self::mn:fmt-title">
							<!-- determine 'depth' depends on upper clause with title/@depth -->
							<!-- <xsl:message>title=<xsl:value-of select="."/></xsl:message> -->
							<xsl:variable name="clause_with_depth_depth" select="ancestor::mn:clause[mn:fmt-title/@depth][1]/mn:fmt-title/@depth"/>
							<!-- <xsl:message>clause_with_depth_depth=<xsl:value-of select="$clause_with_depth_depth"/></xsl:message> -->
							<xsl:variable name="clause_with_depth_level" select="count(ancestor::mn:clause[mn:fmt-title/@depth][1]/ancestor::*)"/>
							<!-- <xsl:message>clause_with_depth_level=<xsl:value-of select="$clause_with_depth_level"/></xsl:message> -->
							<xsl:variable name="curr_level" select="count(ancestor::*) - 1"/>
							<!-- <xsl:message>curr_level=<xsl:value-of select="$curr_level"/></xsl:message> -->
							<!-- <xsl:variable name="upper_clause_depth" select="normalize-space(ancestor::mn:clause[2]/mn:title/@depth)"/> -->
							<xsl:variable name="curr_clause_depth" select="number($clause_with_depth_depth) + (number($curr_level) - number($clause_with_depth_level)) "/>
							<!-- <xsl:message>curr_clause_depth=<xsl:value-of select="$curr_clause_depth"/></xsl:message> -->
							<xsl:choose>
								<xsl:when test="string(number($curr_clause_depth)) != 'NaN'">
									<xsl:value-of select="number($curr_clause_depth)"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="$level_total - 2"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:when>
						<xsl:when test="ancestor::mn:sections and self::mn:fmt-name and parent::mn:term">
							<xsl:variable name="upper_terms_depth" select="normalize-space(ancestor::mn:terms[1]/mn:fmt-title/@depth)"/>
							<xsl:choose>
								<xsl:when test="string(number($upper_terms_depth)) != 'NaN'">
									<xsl:value-of select="number($upper_terms_depth + 1)"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="$level_total - 2"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:when>
						<xsl:when test="ancestor::mn:sections">
							<xsl:variable name="upper_clause_depth" select="normalize-space(ancestor::*[self::mn:clause or self::mn:terms][1]/mn:fmt-title/@depth)"/>
							<xsl:choose>
								<xsl:when test="string(number($upper_clause_depth)) != 'NaN'">
									<xsl:value-of select="number($upper_clause_depth + 1)"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="$level_total - 1"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:when>
						<xsl:when test="ancestor::mn:bibliography">
							<xsl:value-of select="$level_total - 1"/>
						</xsl:when>
						<xsl:when test="parent::mn:annex">
							<xsl:value-of select="$level_total - 1"/>
						</xsl:when>
						<xsl:when test="ancestor::mn:annex and self::mn:fmt-title">
							<xsl:variable name="upper_clause_depth" select="normalize-space(ancestor::mn:clause[2]/mn:fmt-title/@depth)"/>
							<xsl:choose>
								<xsl:when test="string(number($upper_clause_depth)) != 'NaN'">
									<xsl:value-of select="number($upper_clause_depth + 1)"/>
								</xsl:when>
								<xsl:otherwise>
									<xsl:value-of select="$level_total - 1"/>
								</xsl:otherwise>
							</xsl:choose>
						</xsl:when>
						<xsl:when test="ancestor::mn:annex">
							<xsl:value-of select="$level_total"/>
						</xsl:when>
						<xsl:when test="self::mn:annex">1</xsl:when>
						<xsl:when test="local-name(ancestor::*[1]) = 'annex'">1</xsl:when>
						<xsl:otherwise>
							<xsl:value-of select="$level_total - 1"/>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:variable>
				<xsl:value-of select="$level"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- getLevel -->

	<!-- Get or calculate depth of term's name -->
	<xsl:template name="getLevelTermName">
		<xsl:choose>
			<xsl:when test="self::mn:term">
				<xsl:choose>
					<xsl:when test="normalize-space(@depth) != ''">
						<xsl:value-of select="@depth"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:variable name="title_level_">
							<xsl:for-each select="preceding-sibling::mn:fmt-title[1]">
								<xsl:call-template name="getLevel"/>
							</xsl:for-each>
						</xsl:variable>
						<xsl:variable name="title_level" select="normalize-space($title_level_)"/>
						<xsl:choose>
							<xsl:when test="$title_level != ''"><xsl:value-of select="$title_level + 1"/></xsl:when>
							<xsl:otherwise>
								<xsl:call-template name="getLevel"/>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:when><!-- end: self::mn:term -->
			<xsl:when test="normalize-space(../@depth) != ''">
				<xsl:value-of select="../@depth"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:variable name="title_level_">
					<xsl:for-each select="../preceding-sibling::mn:fmt-title[1]">
						<xsl:call-template name="getLevel"/>
					</xsl:for-each>
				</xsl:variable>
				<xsl:variable name="title_level" select="normalize-space($title_level_)"/>
				<xsl:choose>
					<xsl:when test="$title_level != ''"><xsl:value-of select="$title_level + 1"/></xsl:when>
					<xsl:otherwise>
						<xsl:call-template name="getLevel"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- getLevelTermName -->

	<!-- split string by separator -->
	<xsl:template name="split">
		<xsl:param name="pText" select="."/>
		<xsl:param name="sep" select="','"/>
		<xsl:param name="normalize-space" select="'true'"/>
		<xsl:param name="keep_sep" select="'false'"/>
		<xsl:if test="string-length($pText) &gt;0">
			<xsl:element name="item" namespace="{$namespace_mn_xsl}">
				<xsl:choose>
					<xsl:when test="$normalize-space = 'true'">
						<xsl:value-of select="normalize-space(substring-before(concat($pText, $sep), $sep))"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:value-of select="substring-before(concat($pText, $sep), $sep)"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:element>
			<xsl:if test="$keep_sep = 'true' and contains($pText, $sep)"><xsl:element name="item" namespace="{$namespace_mn_xsl}"><xsl:value-of select="$sep"/></xsl:element></xsl:if>
			<xsl:call-template name="split">
				<xsl:with-param name="pText" select="substring-after($pText, $sep)"/>
				<xsl:with-param name="sep" select="$sep"/>
				<xsl:with-param name="normalize-space" select="$normalize-space"/>
				<xsl:with-param name="keep_sep" select="$keep_sep"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template> <!-- split -->

	<xsl:template name="getDocumentId">
		<xsl:call-template name="getLang"/><xsl:value-of select="//mn:p[1]/@id"/>
	</xsl:template>

	<xsl:template name="getDocumentId_fromCurrentNode">
		<xsl:call-template name="getLang_fromCurrentNode"/><xsl:value-of select=".//mn:p[1]/@id"/>
	</xsl:template>

	<xsl:template name="getDoctype">
		<xsl:variable name="contextNode" select="xalan:evaluate($bibdataContextNode)"/>
		<xsl:variable name="doctype_alias" select="normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:doctype-alias)"/>
		<xsl:value-of select="$doctype_alias"/>
		<xsl:if test="$doctype_alias = ''"><xsl:value-of select="$contextNode/mn:ext/mn:doctype[not(@language) or @language = '']"/></xsl:if>
	</xsl:template>

	<xsl:template name="getDoctypeTitle">
		<xsl:variable name="doctype_i18n" select="normalize-space(/mn:metanorma/mn:bibdata/mn:ext/mn:doctype[@language = $lang])"/>
		<xsl:value-of select="$doctype_i18n"/>
		<xsl:if test="$doctype_i18n = ''">
			<xsl:variable name="doctype"><xsl:call-template name="getDoctype"/></xsl:variable>
			<xsl:call-template name="capitalizeWords">
				<xsl:with-param name="str" select="$doctype"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setId">
		<xsl:param name="prefix"/>
		<xsl:attribute name="id">
			<xsl:choose>
				<xsl:when test="@id">
					<xsl:value-of select="concat($prefix, @id)"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="concat($prefix, generate-id())"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:template>

	<xsl:template name="setIDforNamedDestination">
		<xsl:if test="$isGenerateTableIF = 'false'">
			<xsl:if test="@named_dest">
				<xsl:attribute name="id"><xsl:value-of select="@named_dest"/></xsl:attribute>
			</xsl:if>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setIDforNamedDestinationInline">
		<xsl:if test="$isGenerateTableIF = 'false'">
			<xsl:if test="@named_dest">
				<fo:inline><xsl:call-template name="setIDforNamedDestination"/></fo:inline>
			</xsl:if>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setNamedDestination">
		<xsl:if test="$isGenerateTableIF = 'false'">
			<!-- skip GUID, e.g. _33eac3cb-9663-4291-ae26-1d4b6f4635fc -->
			<xsl:if test="@id and       normalize-space(java:matches(java:java.lang.String.new(@id), '_[0-9a-z]{8}-[0-9a-z]{4}-[0-9a-z]{4}-[0-9a-z]{4}-[0-9a-z]{12}.*')) = 'false'">
				<fox:destination internal-destination="{@id}"/>
			</xsl:if>
			<xsl:for-each select=". | mn:fmt-title[1] | mn:fmt-name[1]">
				<xsl:if test="@named_dest">
					<fox:destination internal-destination="{@named_dest}"/>
				</xsl:if>
			</xsl:for-each>
		</xsl:if>
	</xsl:template>

	<xsl:template name="copyParagraphId">
		<xsl:if test="normalize-space(java:matches(java:java.lang.String.new(@id), '_[0-9a-z]{8}-[0-9a-z]{4}-[0-9a-z]{4}-[0-9a-z]{4}-[0-9a-z]{12}.*')) = 'false'">
			<xsl:copy-of select="@id"/>
		</xsl:if>
	</xsl:template>

	<xsl:template name="add-letter-spacing">
		<xsl:param name="text"/>
		<xsl:param name="letter-spacing" select="'0.15'"/>
		<xsl:if test="string-length($text) &gt; 0">
			<xsl:variable name="char" select="substring($text, 1, 1)"/>
			<fo:inline padding-right="{$letter-spacing}mm">
				<xsl:if test="$char = '®'">
					<xsl:attribute name="font-size">58%</xsl:attribute>
					<xsl:attribute name="baseline-shift">30%</xsl:attribute>
				</xsl:if>
				<xsl:value-of select="$char"/>
			</fo:inline>
			<xsl:call-template name="add-letter-spacing">
				<xsl:with-param name="text" select="substring($text, 2)"/>
				<xsl:with-param name="letter-spacing" select="$letter-spacing"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>

	<xsl:template name="repeat">
		<xsl:param name="char" select="'*'"/>
		<xsl:param name="count"/>
		<xsl:if test="$count &gt; 0">
			<xsl:value-of select="$char"/>
			<xsl:call-template name="repeat">
				<xsl:with-param name="char" select="$char"/>
				<xsl:with-param name="count" select="$count - 1"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>

	<xsl:template name="getLocalizedString">
		<xsl:param name="key"/>
		<xsl:param name="formatted">false</xsl:param>
		<xsl:param name="lang"/>
		<xsl:param name="returnEmptyIfNotFound">false</xsl:param>
		<xsl:param name="bibdata_updated"/>

		<xsl:variable name="curr_lang">
			<xsl:choose>
				<xsl:when test="$lang != ''"><xsl:value-of select="$lang"/></xsl:when>
				<xsl:when test="$returnEmptyIfNotFound = 'true'"/>
				<xsl:otherwise>
					<xsl:call-template name="getLang"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:variable name="data_value">
			<xsl:choose>
				<xsl:when test="$formatted = 'true' and string-length($bibdata_updated) != 0">
					<xsl:apply-templates select="xalan:nodeset($bibdata_updated)//mn:localized-string[@key = $key and @language = $curr_lang]"/>
				</xsl:when>
				<xsl:when test="string-length($bibdata_updated) != 0">
					<xsl:value-of select="xalan:nodeset($bibdata_updated)//mn:localized-string[@key = $key and @language = $curr_lang]"/>
				</xsl:when>
				<xsl:when test="$formatted = 'true'">
					<xsl:apply-templates select="xalan:nodeset($bibdata)//mn:localized-string[@key = $key and @language = $curr_lang]"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="normalize-space(xalan:nodeset($bibdata)//mn:localized-string[@key = $key and @language = $curr_lang])"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>

		<xsl:choose>
			<xsl:when test="normalize-space($data_value) != ''">
				<xsl:choose>
					<xsl:when test="$formatted = 'true'"><xsl:copy-of select="$data_value"/></xsl:when>
					<xsl:otherwise><xsl:value-of select="$data_value"/></xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:when test="/*/mn:localized-strings/mn:localized-string[@key = $key and @language = $curr_lang]">
				<xsl:choose>
					<xsl:when test="$formatted = 'true'">
						<xsl:apply-templates select="/*/mn:localized-strings/mn:localized-string[@key = $key and @language = $curr_lang]"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:value-of select="/*/mn:localized-strings/mn:localized-string[@key = $key and @language = $curr_lang]"/>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:when test="$returnEmptyIfNotFound = 'true'"/>
			<xsl:otherwise>
				<xsl:variable name="key_">
					<xsl:call-template name="capitalize">
						<xsl:with-param name="str" select="translate($key, '_', ' ')"/>
					</xsl:call-template>
				</xsl:variable>
				<xsl:value-of select="$key_"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- getLocalizedString -->

	<xsl:template name="setTrackChangesStyles">
		<xsl:param name="isAdded"/>
		<xsl:param name="isDeleted"/>

		<xsl:variable name="border-block-added">2.5pt solid rgb(0, 176, 80)</xsl:variable>
		<xsl:variable name="border-block-deleted">2.5pt solid rgb(255, 0, 0)</xsl:variable>

		<xsl:choose>
			<xsl:when test="local-name() = 'math'">
				<xsl:if test="$isAdded = 'true'">
					<xsl:attribute name="background-color"><xsl:value-of select="$color-added-text"/></xsl:attribute>
				</xsl:if>
				<xsl:if test="$isDeleted = 'true'">
					<xsl:attribute name="background-color"><xsl:value-of select="$color-deleted-text"/></xsl:attribute>
				</xsl:if>
			</xsl:when>
			<xsl:otherwise>
				<xsl:if test="$isAdded = 'true'">
					<xsl:attribute name="border"><xsl:value-of select="$border-block-added"/></xsl:attribute>
					<xsl:attribute name="padding">2mm</xsl:attribute>
				</xsl:if>
				<xsl:if test="$isDeleted = 'true'">
					<xsl:attribute name="border"><xsl:value-of select="$border-block-deleted"/></xsl:attribute>
					<xsl:if test="local-name() = 'table'">
						<xsl:attribute name="background-color">rgb(255, 185, 185)</xsl:attribute>
					</xsl:if>
					<xsl:attribute name="padding">2mm</xsl:attribute>
				</xsl:if>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- setTrackChangesStyles -->

	<!--  see https://xmlgraphics.apache.org/fop/2.5/complexscripts.html#bidi_controls-->
	<xsl:variable name="LRM" select="'‎'"/> <!-- U+200E - LEFT-TO-RIGHT MARK (LRM) -->
	<xsl:variable name="RLM" select="'‏'"/> <!-- U+200F - RIGHT-TO-LEFT MARK (RLM) -->
	<xsl:template name="setWritingMode">
		<xsl:if test="$lang = 'ar'">
			<xsl:attribute name="writing-mode">rl-tb</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setAlignment">
		<xsl:param name="align" select="normalize-space(@align)"/>
		<xsl:choose>
			<xsl:when test="$lang = 'ar' and $align = 'left'">start</xsl:when>
			<xsl:when test="$lang = 'ar' and $align = 'right'">end</xsl:when>
			<xsl:when test="$align != ''">
				<xsl:value-of select="$align"/>
			</xsl:when>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="setTextAlignment">
		<xsl:param name="default">left</xsl:param>
		<xsl:param name="skip_default">false</xsl:param>
		<xsl:variable name="align" select="normalize-space(@align)"/>
		<xsl:variable name="text_align">
			<xsl:choose>
				<xsl:when test="$lang = 'ar' and $align = 'left'">start</xsl:when>
				<xsl:when test="$lang = 'ar' and $align = 'right'">end</xsl:when>
				<xsl:when test="$align = 'justified'">justify</xsl:when>
				<xsl:when test="$align != '' and not($align = 'indent')"><xsl:value-of select="$align"/></xsl:when>
				<xsl:when test="ancestor::mn:td/@align"><xsl:value-of select="ancestor::mn:td/@align"/></xsl:when>
				<xsl:when test="ancestor::mn:th/@align"><xsl:value-of select="ancestor::mn:th/@align"/></xsl:when>
				<xsl:when test="$skip_default = 'true'"/>
				<xsl:otherwise><xsl:value-of select="$default"/></xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:if test="normalize-space($text_align) != ''">
			<xsl:attribute name="text-align"><xsl:value-of select="$text_align"/></xsl:attribute>
		</xsl:if>
		<xsl:if test="$align = 'indent'">
			<xsl:attribute name="margin-left">7mm</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setBlockAttributes">
		<xsl:param name="text_align_default">left</xsl:param>
		<xsl:param name="skip_text_align_default">false</xsl:param>
		<xsl:call-template name="setTextAlignment">
			<xsl:with-param name="default" select="$text_align_default"/>
			<xsl:with-param name="skip_default" select="$skip_text_align_default"/>
		</xsl:call-template>
		<xsl:call-template name="setKeepAttributes"/>
		<xsl:if test="node()[1][self::mn:span][contains(@style, 'line-height')]">
			<xsl:variable name="styles">
				<xsl:apply-templates select="*[1]"/>
			</xsl:variable>
			<!-- move attribute line-height from inline to block -->
			<xsl:attribute name="line-height"><xsl:value-of select="xalan:nodeset($styles)//*/@line-height"/></xsl:attribute>
		</xsl:if>
	</xsl:template>

	<xsl:template name="setKeepAttributes">
		<!-- https://www.metanorma.org/author/topics/document-format/text/#avoiding-page-breaks -->
		<!-- Example: keep-lines-together="true" -->
		<xsl:if test="@keep-lines-together = 'true'">
			<xsl:attribute name="keep-together.within-column">always</xsl:attribute>
		</xsl:if>
		<!-- Example: keep-with-next="true" -->
		<xsl:if test="@keep-with-next =  'true'">
			<xsl:attribute name="keep-with-next">always</xsl:attribute>
		</xsl:if>
	</xsl:template>

	<!-- https://github.com/metanorma/docs/blob/main/109.adoc -->
	<xsl:variable name="regex_ja_spec_half_width_">
		\u0028  <!-- U+0028 LEFT PARENTHESIS (() -->
		\u0029 <!-- U+0029 RIGHT PARENTHESIS ()) -->
		\u007B <!-- U+007B LEFT CURLY BRACKET ({) -->
		\u007D <!-- U+007D RIGHT CURLY BRACKET (}) -->
		\uFF62 <!-- U+FF62 HALFWIDTH LEFT CORNER BRACKET (｢) -->
		\uFF63 <!-- U+FF63 HALFWIDTH RIGHT CORNER BRACKET (｣) -->
		\u005B <!-- U+005B LEFT SQUARE BRACKET ([) -->
		\u005D <!-- U+005D RIGHT SQUARE BRACKET (]) -->
	</xsl:variable>
	<xsl:variable name="regex_ja_spec_half_width" select="translate(normalize-space($regex_ja_spec_half_width_), ' ', '')"/>
	<xsl:variable name="regex_ja_spec_">[
		<!-- Rotate 90° clockwise -->
		<xsl:value-of select="$regex_ja_spec_half_width"/>
		\uFF08 <!-- U+FF08 FULLWIDTH LEFT PARENTHESIS (（) -->
		\uFF09 <!-- U+FF09 FULLWIDTH RIGHT PARENTHESIS (）) -->
		\uFF5B <!-- U+FF5B FULLWIDTH LEFT CURLY BRACKET (｛) -->
		\uFF5D <!-- U+FF5D FULLWIDTH RIGHT CURLY BRACKET (｝) -->
		\u3014 <!-- U+3014 LEFT TORTOISE SHELL BRACKET (〔) -->
		\u3015 <!-- U+3015 RIGHT TORTOISE SHELL BRACKET (〕) -->
		\u3010 <!-- U+3010 LEFT BLACK LENTICULAR BRACKET (【) -->
		\u3011 <!-- U+3011 RIGHT BLACK LENTICULAR BRACKET (】) -->
		\u300A <!-- U+300A LEFT DOUBLE ANGLE BRACKET (《) -->
		\u300B <!-- U+300B RIGHT DOUBLE ANGLE BRACKET (》) -->
		\u300C <!-- U+300C LEFT CORNER BRACKET (「) -->
		\u300D <!-- U+300D RIGHT CORNER BRACKET (」) -->
		\u300E <!-- U+300E LEFT WHITE CORNER BRACKET (『) -->
		\u300F <!-- U+300F RIGHT WHITE CORNER BRACKET (』) -->
		\uFF3B <!-- U+FF3B FULLWIDTH LEFT SQUARE BRACKET (［) -->
		\uFF3D <!-- U+FF3D FULLWIDTH RIGHT SQUARE BRACKET (］) -->
		\u3008 <!-- U+3008 LEFT ANGLE BRACKET (〈) -->
		\u3009 <!-- U+3009 RIGHT ANGLE BRACKET (〉) -->
		\u3016 <!-- U+3016 LEFT WHITE LENTICULAR BRACKET (〖) -->
		\u3017 <!-- U+3017 RIGHT WHITE LENTICULAR BRACKET (〗) -->
		\u301A <!-- U+301A LEFT WHITE SQUARE BRACKET (〚) -->
		\u301B <!-- U+301B RIGHT WHITE SQUARE BRACKET (〛) -->
		\u301C <!-- U+301C WAVE DASH (〜) -->
		\u3030 <!-- U+3030 WAVY DASH (〰 )-->
		\u30FC <!-- U+30FC KATAKANA-HIRAGANA PROLONGED SOUND MARK (ー) -->
		\u2329 <!-- U+2329 LEFT-POINTING ANGLE BRACKET (〈) -->
		\u232A <!-- U+232A RIGHT-POINTING ANGLE BRACKET (〉) -->
		\u3018 <!-- U+3018 LEFT WHITE TORTOISE SHELL BRACKET (〘) -->
		\u3019 <!-- U+3019 RIGHT WHITE TORTOISE SHELL BRACKET (〙) -->
		\u30A0 <!-- U+30A0 KATAKANA-HIRAGANA DOUBLE HYPHEN (゠) -->
		\uFE59 <!-- U+FE59 SMALL LEFT PARENTHESIS (﹙) -->
		\uFE5A <!-- U+FE5A SMALL RIGHT PARENTHESIS (﹚) -->
		\uFE5B <!-- U+FE5B SMALL LEFT CURLY BRACKET (﹛) -->
		\uFE5C <!-- U+FE5C SMALL RIGHT CURLY BRACKET (﹜) -->
		\uFE5D <!-- U+FE5D SMALL LEFT TORTOISE SHELL BRACKET (﹝) -->
		\uFE5E <!-- U+FE5E SMALL RIGHT TORTOISE SHELL BRACKET (﹞) -->
		\uFF5C <!-- U+FF5C FULLWIDTH VERTICAL LINE (｜) -->
		\uFF5F <!-- U+FF5F FULLWIDTH LEFT WHITE PARENTHESIS (｟) -->
		\uFF60 <!-- U+FF60 FULLWIDTH RIGHT WHITE PARENTHESIS (｠) -->
		\uFFE3 <!-- U+FFE3 FULLWIDTH MACRON (￣) -->
		\uFF3F <!-- U+FF3F FULLWIDTH LOW LINE (＿) -->
		\uFF5E <!-- U+FF5E FULLWIDTH TILDE (～) -->
		<!-- Rotate 180° -->
		\u309C <!-- U+309C KATAKANA-HIRAGANA SEMI-VOICED SOUND MARK (゜) -->
		\u3002 <!-- U+3002 IDEOGRAPHIC FULL STOP (。) -->
		\uFE52 <!-- U+FE52 SMALL FULL STOP (﹒) -->
		\uFF0E <!-- U+FF0E FULLWIDTH FULL STOP (．) -->
		]</xsl:variable>
	<xsl:variable name="regex_ja_spec"><xsl:value-of select="translate(normalize-space($regex_ja_spec_), ' ', '')"/></xsl:variable>
	<xsl:template name="insertVerticalChar">
		<xsl:param name="str"/>
		<xsl:param name="char_prev"/>
		<xsl:param name="writing-mode">lr-tb</xsl:param>
		<xsl:param name="reference-orientation">90</xsl:param>
		<xsl:param name="add_zero_width_space">false</xsl:param>
		<xsl:choose>
			<xsl:when test="ancestor::mn:span[@class = 'norotate']">
				<xsl:value-of select="$str"/>
			</xsl:when>
			<xsl:otherwise>
				<xsl:if test="string-length($str) &gt; 0">

					<!-- <xsl:variable name="horizontal_mode" select="normalize-space(ancestor::mn:span[@class = 'horizontal'] and 1 = 1)"/> -->
					<xsl:variable name="char" select="substring($str,1,1)"/>
					<xsl:variable name="char_next" select="substring($str,2,1)"/>

					<xsl:variable name="char_half_width" select="normalize-space(java:matches(java:java.lang.String.new($char), concat('([', $regex_ja_spec_half_width, ']{1,})')))"/>

					<xsl:choose>
						<xsl:when test="$char_half_width = 'true'">
							<fo:inline>
								<xsl:attribute name="baseline-shift">7%</xsl:attribute>
								<xsl:value-of select="$char"/>
							</fo:inline>
						</xsl:when>
						<xsl:otherwise>
							<!--  namespace-uri(ancestor::mn:title) != '' to skip title from $contents  -->
							<xsl:if test="namespace-uri(ancestor::mn:fmt-title) != '' and ($char_prev = '' and ../preceding-sibling::node())">
								<fo:inline padding-left="1mm"><xsl:value-of select="$zero_width_space"/></fo:inline>
							</xsl:if>
							<fo:inline-container text-align="center" alignment-baseline="central" width="1em" margin="0" padding="0" text-indent="0mm" last-line-end-indent="0mm" start-indent="0mm" end-indent="0mm" role="SKIP" text-align-last="center">
								<xsl:if test="normalize-space($writing-mode) != ''">
									<xsl:attribute name="writing-mode"><xsl:value-of select="$writing-mode"/></xsl:attribute>
									<xsl:attribute name="reference-orientation">90</xsl:attribute>
								</xsl:if>
								<xsl:if test="normalize-space(java:matches(java:java.lang.String.new($char), concat('(', $regex_ja_spec, '{1,})'))) = 'true'">
									<xsl:attribute name="reference-orientation">0</xsl:attribute>
								</xsl:if>
								<xsl:if test="$char = '゜' or $char = '。' or $char = '﹒' or $char = '．'">
									<!-- Rotate 180°: 
										U+309C KATAKANA-HIRAGANA SEMI-VOICED SOUND MARK (゜)
										U+3002 IDEOGRAPHIC FULL STOP (。)
										U+FE52 SMALL FULL STOP (﹒)
										U+FF0E FULLWIDTH FULL STOP (．)
									-->
									<xsl:attribute name="reference-orientation">-90</xsl:attribute>
								</xsl:if>
								<fo:block-container width="1em" role="SKIP"><!-- border="0.5pt solid blue" -->
									<fo:block line-height="1em" role="SKIP">
										<!-- <xsl:choose>
											<xsl:when test="$horizontal_mode = 'true'">
												<xsl:value-of select="$str"/>
											</xsl:when>
											<xsl:otherwise>
												<xsl:value-of select="$char"/>
											</xsl:otherwise>
										</xsl:choose> -->
										<xsl:value-of select="$char"/>
									</fo:block>
								</fo:block-container>
							</fo:inline-container>
							<xsl:if test="namespace-uri(ancestor::mn:fmt-title) != '' and ($char_next != '' or ../following-sibling::node())">
								<fo:inline padding-left="1mm"><xsl:value-of select="$zero_width_space"/></fo:inline>
							</xsl:if>
						</xsl:otherwise>
					</xsl:choose>

					<xsl:if test="$add_zero_width_space = 'true' and ($char = ',' or $char = '.' or $char = ' ' or $char = '·' or $char = ')' or $char = ']' or $char = '}' or $char = '/')"><xsl:value-of select="$zero_width_space"/></xsl:if>
						<!-- <xsl:if test="$horizontal_mode = 'false'"> -->
							<xsl:call-template name="insertVerticalChar">
								<xsl:with-param name="str" select="substring($str, 2)"/>
								<xsl:with-param name="char_prev" select="$char"/>
								<xsl:with-param name="writing-mode" select="$writing-mode"/>
								<xsl:with-param name="reference-orientation" select="$reference-orientation"/>
								<xsl:with-param name="add_zero_width_space" select="$add_zero_width_space"/>
							</xsl:call-template>
						<!-- </xsl:if> -->
				</xsl:if>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="insertHorizontalChars">
		<xsl:param name="str"/>
		<xsl:param name="writing-mode">lr-tb</xsl:param>
		<xsl:param name="reference-orientation">90</xsl:param>
		<xsl:param name="add_zero_width_space">false</xsl:param>
		<fo:inline-container text-align="center" alignment-baseline="central" width="1em" margin="0" padding="0" text-indent="0mm" last-line-end-indent="0mm" start-indent="0mm" end-indent="0mm" role="SKIP">
			<xsl:if test="normalize-space($writing-mode) != ''">
				<xsl:attribute name="writing-mode"><xsl:value-of select="$writing-mode"/></xsl:attribute>
				<xsl:attribute name="reference-orientation">90</xsl:attribute>
			</xsl:if>
			<fo:block-container width="1em" role="SKIP"> <!-- border="0.5pt solid green" -->
				<fo:block line-height="1em" role="SKIP">
					<xsl:value-of select="$str"/>
				</fo:block>
			</fo:block-container>
		</fo:inline-container>
	</xsl:template>

	<xsl:template name="number-to-words">
		<xsl:param name="number"/>
		<xsl:param name="first"/>
		<xsl:if test="$number != ''">
			<xsl:variable name="words">
				<words>
					<xsl:choose>
						<xsl:when test="$lang = 'fr'"> <!-- https://en.wiktionary.org/wiki/Appendix:French_numbers -->
							<word cardinal="1">Une-</word>
							<word ordinal="1">Première </word>
							<word cardinal="2">Deux-</word>
							<word ordinal="2">Seconde </word>
							<word cardinal="3">Trois-</word>
							<word ordinal="3">Tierce </word>
							<word cardinal="4">Quatre-</word>
							<word ordinal="4">Quatrième </word>
							<word cardinal="5">Cinq-</word>
							<word ordinal="5">Cinquième </word>
							<word cardinal="6">Six-</word>
							<word ordinal="6">Sixième </word>
							<word cardinal="7">Sept-</word>
							<word ordinal="7">Septième </word>
							<word cardinal="8">Huit-</word>
							<word ordinal="8">Huitième </word>
							<word cardinal="9">Neuf-</word>
							<word ordinal="9">Neuvième </word>
							<word ordinal="10">Dixième </word>
							<word ordinal="11">Onzième </word>
							<word ordinal="12">Douzième </word>
							<word ordinal="13">Treizième </word>
							<word ordinal="14">Quatorzième </word>
							<word ordinal="15">Quinzième </word>
							<word ordinal="16">Seizième </word>
							<word ordinal="17">Dix-septième </word>
							<word ordinal="18">Dix-huitième </word>
							<word ordinal="19">Dix-neuvième </word>
							<word cardinal="20">Vingt-</word>
							<word ordinal="20">Vingtième </word>
							<word cardinal="30">Trente-</word>
							<word ordinal="30">Trentième </word>
							<word cardinal="40">Quarante-</word>
							<word ordinal="40">Quarantième </word>
							<word cardinal="50">Cinquante-</word>
							<word ordinal="50">Cinquantième </word>
							<word cardinal="60">Soixante-</word>
							<word ordinal="60">Soixantième </word>
							<word cardinal="70">Septante-</word>
							<word ordinal="70">Septantième </word>
							<word cardinal="80">Huitante-</word>
							<word ordinal="80">Huitantième </word>
							<word cardinal="90">Nonante-</word>
							<word ordinal="90">Nonantième </word>
							<word cardinal="100">Cent-</word>
							<word ordinal="100">Centième </word>
						</xsl:when>
						<xsl:when test="$lang = 'ru'">
							<word cardinal="1">Одна-</word>
							<word ordinal="1">Первое </word>
							<word cardinal="2">Две-</word>
							<word ordinal="2">Второе </word>
							<word cardinal="3">Три-</word>
							<word ordinal="3">Третье </word>
							<word cardinal="4">Четыре-</word>
							<word ordinal="4">Четвертое </word>
							<word cardinal="5">Пять-</word>
							<word ordinal="5">Пятое </word>
							<word cardinal="6">Шесть-</word>
							<word ordinal="6">Шестое </word>
							<word cardinal="7">Семь-</word>
							<word ordinal="7">Седьмое </word>
							<word cardinal="8">Восемь-</word>
							<word ordinal="8">Восьмое </word>
							<word cardinal="9">Девять-</word>
							<word ordinal="9">Девятое </word>
							<word ordinal="10">Десятое </word>
							<word ordinal="11">Одиннадцатое </word>
							<word ordinal="12">Двенадцатое </word>
							<word ordinal="13">Тринадцатое </word>
							<word ordinal="14">Четырнадцатое </word>
							<word ordinal="15">Пятнадцатое </word>
							<word ordinal="16">Шестнадцатое </word>
							<word ordinal="17">Семнадцатое </word>
							<word ordinal="18">Восемнадцатое </word>
							<word ordinal="19">Девятнадцатое </word>
							<word cardinal="20">Двадцать-</word>
							<word ordinal="20">Двадцатое </word>
							<word cardinal="30">Тридцать-</word>
							<word ordinal="30">Тридцатое </word>
							<word cardinal="40">Сорок-</word>
							<word ordinal="40">Сороковое </word>
							<word cardinal="50">Пятьдесят-</word>
							<word ordinal="50">Пятидесятое </word>
							<word cardinal="60">Шестьдесят-</word>
							<word ordinal="60">Шестидесятое </word>
							<word cardinal="70">Семьдесят-</word>
							<word ordinal="70">Семидесятое </word>
							<word cardinal="80">Восемьдесят-</word>
							<word ordinal="80">Восьмидесятое </word>
							<word cardinal="90">Девяносто-</word>
							<word ordinal="90">Девяностое </word>
							<word cardinal="100">Сто-</word>
							<word ordinal="100">Сотое </word>
						</xsl:when>
						<xsl:otherwise> <!-- default english -->
							<word cardinal="1">One-</word>
							<word ordinal="1">First </word>
							<word cardinal="2">Two-</word>
							<word ordinal="2">Second </word>
							<word cardinal="3">Three-</word>
							<word ordinal="3">Third </word>
							<word cardinal="4">Four-</word>
							<word ordinal="4">Fourth </word>
							<word cardinal="5">Five-</word>
							<word ordinal="5">Fifth </word>
							<word cardinal="6">Six-</word>
							<word ordinal="6">Sixth </word>
							<word cardinal="7">Seven-</word>
							<word ordinal="7">Seventh </word>
							<word cardinal="8">Eight-</word>
							<word ordinal="8">Eighth </word>
							<word cardinal="9">Nine-</word>
							<word ordinal="9">Ninth </word>
							<word ordinal="10">Tenth </word>
							<word ordinal="11">Eleventh </word>
							<word ordinal="12">Twelfth </word>
							<word ordinal="13">Thirteenth </word>
							<word ordinal="14">Fourteenth </word>
							<word ordinal="15">Fifteenth </word>
							<word ordinal="16">Sixteenth </word>
							<word ordinal="17">Seventeenth </word>
							<word ordinal="18">Eighteenth </word>
							<word ordinal="19">Nineteenth </word>
							<word cardinal="20">Twenty-</word>
							<word ordinal="20">Twentieth </word>
							<word cardinal="30">Thirty-</word>
							<word ordinal="30">Thirtieth </word>
							<word cardinal="40">Forty-</word>
							<word ordinal="40">Fortieth </word>
							<word cardinal="50">Fifty-</word>
							<word ordinal="50">Fiftieth </word>
							<word cardinal="60">Sixty-</word>
							<word ordinal="60">Sixtieth </word>
							<word cardinal="70">Seventy-</word>
							<word ordinal="70">Seventieth </word>
							<word cardinal="80">Eighty-</word>
							<word ordinal="80">Eightieth </word>
							<word cardinal="90">Ninety-</word>
							<word ordinal="90">Ninetieth </word>
							<word cardinal="100">Hundred-</word>
							<word ordinal="100">Hundredth </word>
						</xsl:otherwise>
					</xsl:choose>
				</words>
			</xsl:variable>

			<xsl:variable name="ordinal" select="xalan:nodeset($words)//word[@ordinal = $number]/text()"/>

			<xsl:variable name="value">
				<xsl:choose>
					<xsl:when test="$ordinal != ''">
						<xsl:value-of select="$ordinal"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:choose>
							<xsl:when test="$number &lt; 100">
								<xsl:variable name="decade" select="concat(substring($number,1,1), '0')"/>
								<xsl:variable name="digit" select="substring($number,2)"/>
								<xsl:value-of select="xalan:nodeset($words)//word[@cardinal = $decade]/text()"/>
								<xsl:value-of select="xalan:nodeset($words)//word[@ordinal = $digit]/text()"/>
							</xsl:when>
							<xsl:otherwise>
								<!-- more 100 -->
								<xsl:variable name="hundred" select="substring($number,1,1)"/>
								<xsl:variable name="digits" select="number(substring($number,2))"/>
								<xsl:value-of select="xalan:nodeset($words)//word[@cardinal = $hundred]/text()"/>
								<xsl:value-of select="xalan:nodeset($words)//word[@cardinal = '100']/text()"/>
								<xsl:call-template name="number-to-words">
									<xsl:with-param name="number" select="$digits"/>
								</xsl:call-template>
							</xsl:otherwise>
						</xsl:choose>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:variable>
			<xsl:choose>
				<xsl:when test="$first = 'true'">
					<xsl:variable name="value_lc" select="java:toLowerCase(java:java.lang.String.new($value))"/>
					<xsl:call-template name="capitalize">
						<xsl:with-param name="str" select="$value_lc"/>
					</xsl:call-template>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="$value"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:if>
	</xsl:template> <!-- number-to-words -->

	<!-- st for 1, nd for 2, rd for 3, th for 4, 5, 6, ... -->
	<xsl:template name="number-to-ordinal">
		<xsl:param name="number"/>
		<xsl:param name="curr_lang"/>
		<xsl:choose>
			<xsl:when test="$curr_lang = 'fr'">
				<xsl:choose>
					<xsl:when test="$number = '1'">re</xsl:when>
					<xsl:otherwise>e</xsl:otherwise>
				</xsl:choose>
			</xsl:when>
			<xsl:otherwise>
				<xsl:choose>
					<xsl:when test="$number = 1">st</xsl:when>
					<xsl:when test="$number = 2">nd</xsl:when>
					<xsl:when test="$number = 3">rd</xsl:when>
					<xsl:otherwise>th</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- number-to-ordinal -->

	<!-- add the attribute fox:alt-text, required for PDF/UA -->
	<xsl:template name="setAltText">
		<xsl:param name="value"/>
		<xsl:attribute name="fox:alt-text">
			<xsl:choose>
				<xsl:when test="normalize-space($value) != ''">
					<xsl:value-of select="$value"/>
				</xsl:when>
				<xsl:otherwise>_</xsl:otherwise>
			</xsl:choose>
		</xsl:attribute>
	</xsl:template>

	<xsl:template name="insert_firstpage_id">
		<xsl:param name="num"/>
		<fo:wrapper role="artifact">
			<fo:block-container absolute-position="fixed" top="1mm">
				<xsl:if test="$num = 1">
					<xsl:attribute name="id">firstpage_id_0</xsl:attribute>
				</xsl:if>
				<fo:block id="firstpage_id_{$num}" role="SKIP"> </fo:block>
			</fo:block-container>
		</fo:wrapper>
	</xsl:template>

	<xsl:template name="getCharByCodePoint">
		<xsl:param name="codepoint"/>
		<xsl:param name="radix">16</xsl:param>
		<xsl:variable name="codepointInt" select="java:java.lang.Integer.parseInt($codepoint,$radix)"/>
		<xsl:variable name="chars" select="java:java.lang.Character.toChars($codepointInt)"/>
		<xsl:value-of select="java:java.lang.String.new($chars)"/>
	</xsl:template>

	<xsl:template name="substring-after-last">
		<xsl:param name="value"/>
		<xsl:param name="delimiter"/>
		<xsl:choose>
			<xsl:when test="contains($value, $delimiter)">
				<xsl:call-template name="substring-after-last">
					<xsl:with-param name="value" select="substring-after($value, $delimiter)"/>
					<xsl:with-param name="delimiter" select="$delimiter"/>
				</xsl:call-template>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$value"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template name="getVariable">
		<xsl:param name="variable"/>
		<!-- Note: need insert <xsl:variable name="setVariable" select="java:org.metanorma.fop.global.Variables.setVariable('num', $num)"/> before
			in the iteration <xsl:for-each select="xalan:nodeset($updated_xml)//mn:metanorma"> -->
		<xsl:variable name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
		<xsl:value-of select="$variables/mnx:doc[@num = $num]/*[local-name() = $variable]"/>
	</xsl:template>

	<!-- get variable value with the internal elements(nodes), e.g. formatting -->
	<xsl:template name="getVariableCopyOf">
		<xsl:param name="variable"/>
		<!-- Note: need insert <xsl:variable name="setVariable" select="java:org.metanorma.fop.global.Variables.setVariable('num', $num)"/> before
			in the iteration <xsl:for-each select="xalan:nodeset($updated_xml)//mn:metanorma"> -->
		<xsl:variable name="num" select="number(java:org.metanorma.fop.global.Variables.getVariable('num'))"/>
		<xsl:copy-of select="$variables/mnx:doc[@num = $num]/*[local-name() = $variable]/node()"/>
	</xsl:template>

	<!-- ============================================= -->
	<!--  mode="print_as_xml", for debug purposes -->
	<!-- ============================================= -->
	<xsl:template match="*" mode="print_as_xml">
		<xsl:param name="level">0</xsl:param>

		<fo:block margin-left="{2*$level}mm">
			<xsl:text>
&lt;</xsl:text>
			<xsl:value-of select="local-name()"/>
			<xsl:for-each select="@*">
				<xsl:text> </xsl:text>
				<xsl:value-of select="local-name()"/>
				<xsl:text>="</xsl:text>
				<xsl:value-of select="."/>
				<xsl:text>"</xsl:text>
			</xsl:for-each>
			<xsl:text>&gt;</xsl:text>

			<xsl:if test="not(*)">
				<fo:inline font-weight="bold"><xsl:value-of select="."/></fo:inline>
				<xsl:text>&lt;/</xsl:text>
					<xsl:value-of select="local-name()"/>
					<xsl:text>&gt;</xsl:text>
			</xsl:if>
		</fo:block>

		<xsl:if test="*">
			<fo:block>
				<xsl:apply-templates mode="print_as_xml">
					<xsl:with-param name="level" select="$level + 1"/>
				</xsl:apply-templates>
			</fo:block>
			<fo:block margin-left="{2*$level}mm">
				<xsl:text>&lt;/</xsl:text>
				<xsl:value-of select="local-name()"/>
				<xsl:text>&gt;</xsl:text>
			</fo:block>
		</xsl:if>
	</xsl:template>
	<!-- ============================================= -->
	<!-- END: mode="print_as_xml", for debug purposes -->
	<!-- ============================================= -->

	<!-- ============================================= -->
	<!-- mode="set_table_role_skip" -->
	<!-- ============================================= -->
	<xsl:template match="@*|node()" mode="set_table_role_skip">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="set_table_role_skip"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template match="*[starts-with(local-name(), 'table')]" mode="set_table_role_skip">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="set_table_role_skip"/>
			<xsl:attribute name="role">SKIP</xsl:attribute>
			<xsl:apply-templates select="node()" mode="set_table_role_skip"/>
		</xsl:copy>
	</xsl:template>
	<!-- ============================================= -->
	<!-- END: mode="set_table_role_skip" -->
	<!-- ============================================= -->

	<xsl:variable name="svg_empty">
		<!-- empty -->
		<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" xml:space="preserve" viewBox="0 0 2 2">
			<rect x="0" y="0" width="2" height="2" style="fill:#fff;fill-opacity:0;stroke:none"/>
		</svg>
	</xsl:variable>



	<!-- Page margins. The base values serve every doctype; the published
	     resolutions and circular letters print their own geometry, so the
	     variables are computed per document class:
	     - legacy assembly resolutions (A12 era): the body starts at the
	       19mm flow top on page 1 and at 30.5mm on continuation pages,
	       with 25mm side margins and the footer block reserved below;
	     - A1x assembly resolutions (A13): the bilingual page opens near
	       the sheet top (11.9mm) on 14.6mm side margins;
	     - circular letters: the letterhead rides page 1 at 19mm and the
	       body continues at 28.5mm, with the printed footer zone kept
	       free at the bottom. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_rescirc_legacy" select="$iala_is_rescirc and number(substring($iala_docdate, 1, 4)) &lt; 2016"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_rescirc_a1x" select="$iala_is_resolution and not(starts-with($iala_docidentifier, 'GA')) and not($iala_rescirc_legacy)"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="marginTop">
		<xsl:choose>
			<xsl:when test="$iala_is_resolution and number($iala_year) &lt; 2016 and not(starts-with($iala_docidentifier, 'GA')) and not($iala_is_letter)">30.5</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">35</xsl:when>
			<xsl:when test="$iala_rescirc_legacy">30.5</xsl:when>
			<xsl:when test="$iala_rescirc_a1x">11.9</xsl:when>
			<xsl:when test="$iala_is_letter">28.5</xsl:when>
			<xsl:when test="$iala_is_information_paper">26</xsl:when>
			<xsl:when test="$iala_is_standard">27.5</xsl:when>
			<xsl:when test="$iala_is_annex">29.5</xsl:when>
			<xsl:otherwise>19</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<!-- the flow top of page 1: circular letters open with the letterhead
	     block riding a tall first-page header zone; the A1x bilingual
	     resolutions open the whole page near the sheet top -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="marginTopFirst">
		<xsl:choose>
			<xsl:when test="$iala_is_resolution and number($iala_year) &lt; 2016 and not(starts-with($iala_docidentifier, 'GA')) and not($iala_is_letter)">24.5</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">13.5</xsl:when>
			<xsl:when test="$iala_is_letter">52</xsl:when>
			<xsl:when test="$iala_is_information_paper">31</xsl:when>
			<xsl:when test="$iala_rescirc_a1x">11.9</xsl:when>
			<xsl:when test="$iala_is_annex">29.5</xsl:when>
			<xsl:otherwise>19</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="marginBottom">
		<xsl:choose>
			<xsl:when test="$iala_is_resolution and number($iala_year) &lt; 2016 and not(starts-with($iala_docidentifier, 'GA')) and not($iala_is_letter)">36</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">36</xsl:when>
			<xsl:when test="$iala_rescirc_legacy">34.4</xsl:when>
			<xsl:when test="$iala_rescirc_a1x">27.5</xsl:when>
			<xsl:when test="$iala_is_information_paper">21</xsl:when>
			<xsl:when test="$iala_is_letter">31.75</xsl:when>
			<xsl:when test="$iala_is_standard">30</xsl:when>
			<xsl:when test="$iala_is_manual">27.5</xsl:when>
			<xsl:when test="$iala_is_annex">25</xsl:when>
			<xsl:otherwise>26</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="marginLeftRight1">
		<xsl:choose>
			<xsl:when test="$iala_is_resolution and number($iala_year) &lt; 2016 and not(starts-with($iala_docidentifier, 'GA')) and not($iala_is_letter)">25</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">25</xsl:when>
			<xsl:when test="$iala_is_information_paper">20</xsl:when>
			<xsl:when test="$iala_rescirc_legacy">25</xsl:when>
			<xsl:when test="$iala_rescirc_a1x">14.6</xsl:when>
			<xsl:when test="$iala_is_annex">24.5</xsl:when>
			<xsl:otherwise>16</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="marginLeftRight2">
		<xsl:choose>
			<xsl:when test="$iala_is_resolution and number($iala_year) &lt; 2016 and not(starts-with($iala_docidentifier, 'GA')) and not($iala_is_letter)">35</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">25</xsl:when>
			<xsl:when test="$iala_rescirc_legacy">25</xsl:when>
			<xsl:when test="$iala_rescirc_a1x">14.6</xsl:when>
			<xsl:when test="$iala_is_information_paper">20</xsl:when>
			<xsl:when test="$iala_is_letter">9.5</xsl:when>
			<xsl:when test="$iala_is_annex">24.5</xsl:when>
			<xsl:otherwise>13.2</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>

	<!-- CORPORATE COLOURS -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_corporate_blue">rgb(0, 85, 140)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_corporate_light_blue">rgb(103, 135, 196)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_corporate_yellow">rgb(254, 219, 0)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_corporate_gradient_blue_start">rgb(0, 109, 158)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_corporate_gradient_blue_end">rgb(0, 169, 207)</xsl:variable>

	<!-- PRIMARY COLOURS -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_recommendation">rgb(0, 159, 223)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_recommendation_50">rgb(131, 208, 245)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_recommendation_20">rgb(212, 237, 252)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_model_course">rgb(0, 175, 170)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_model_course_50">rgb(148, 217, 213)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_model_course_20">rgb(213, 240, 237)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary">rgb(0, 181, 208)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_50">rgb(171, 219, 233)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_20">rgb(216, 238, 245)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_guideline">rgb(64, 126, 201)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_guideline_50">rgb(178, 193, 237)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_guideline_20">rgb(218, 223, 246)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_resolution">rgb(54, 95, 145)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_primary_report">rgb(54, 95, 145)</xsl:variable>
	
	<!-- SECONDARY COLOURS -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_purple">rgb(153, 80, 159)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_purple_50">rgb(201, 169, 208)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_purple_20">rgb(232, 221, 233)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_green">rgb(82, 174, 50)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_green_50">rgb(183, 214, 155)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_green_20">rgb(226, 238, 217)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_red">rgb(230, 56, 17)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_red_50">rgb(246, 174, 135)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_red_20">rgb(253, 224, 208)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_gray">rgb(87, 87, 86)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_gray_50">rgb(157, 157, 156)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_gray_20">rgb(218, 218, 218)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_secondary_gray_10">rgb(237, 237, 237)</xsl:variable>

	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_toc_title">rgb(0, 159, 227)</xsl:variable>

	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_1_footer">rgb(70, 120, 134)</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="color_2_footer">rgb(21, 96, 130)</xsl:variable>

	<!-- ============================================================ -->
	<!-- Document kind switches                                       -->
	<!-- ============================================================ -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_doctype_alias" select="normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:doctype-alias)"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_annex" select="$iala_doctype_alias = 'annex'"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_report" select="$iala_doctype_alias = 'report'"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_manual" select="$iala_doctype_alias = 'manual'"/>
	<!-- The information-paper leaflet family (the 2008 "Definitions
			relating to ..." form): routed per document through the
			presentation-metadata doctype alias; the registered base doctype
			stays whatever the catalogue carries. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_information_paper" select="$iala_doctype_alias = 'information-paper'"/>

	<!-- ============================================================ -->
	<!-- RESOLUTIONS + CIRCULAR LETTERS (published-PDF parity)        -->
	<!-- Resolutions (doctype general-assembly) and circular letters  -->
	<!-- (doctype letter) carry no standard-style cover: the published -->
	<!-- PDFs open with a letterhead block that shares page 1 with the -->
	<!-- body, and carry no Contents page and no Foreword.             -->
	<!-- ============================================================ -->
	<!-- The language-tagged ext/doctype carries the full name: resolutions
	     are "General Assembly Resolution" (base doctype "standard"),
	     letters are "Circular Letter" / "Letter" (base doctype "letter") -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_doctype_full_lc" select="translate(normalize-space(/mn:metanorma/mn:bibdata/mn:ext/mn:doctype[normalize-space(@language) != '']), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz')"/>
	<!-- The model course doctype: the base doctype is "standard" for them,
			so key the model-course form on the language-tagged full name. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_model_course" select="$iala_doctype_full_lc = 'model course'"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_letter" select="contains($iala_doctype_full_lc, 'letter')"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_resolution" select="not($iala_is_letter) and (contains($iala_doctype_full_lc, 'assembly') or contains($iala_doctype_full_lc, 'resolution'))"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_rescirc" select="$iala_is_letter or $iala_is_resolution"/>
	<!-- the first-page header region carries the printed letterhead logo on
	     circular letters; every other document keeps the running header -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_first_header_region">
		<xsl:choose>
			<xsl:when test="$iala_is_letter">header-first</xsl:when>
			<xsl:when test="$iala_is_resolution and starts-with($iala_docidentifier, 'GA')">header-first</xsl:when>
			<xsl:otherwise>header</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<!-- Example: GA01.01 - GA resolutions print the docidentifier in the
	     slash form GA01/Res.01; A1x assembly resolutions (A12-01) print
	     "Resolution " + docidentifier verbatim -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_docidentifier" select="normalize-space(/mn:metanorma/mn:bibdata/mn:docidentifier[@primary = 'true'])"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_docid_slash">
		<xsl:choose>
			<xsl:when test="contains($iala_docidentifier, '.') and starts-with($iala_docidentifier, 'GA')">
				<xsl:value-of select="concat(substring-before($iala_docidentifier, '.'), '/Res.', substring-after($iala_docidentifier, '.'))"/>
			</xsl:when>
			<xsl:otherwise><xsl:value-of select="$iala_docidentifier"/></xsl:otherwise>
		</xsl:choose>
	</xsl:variable>
	<!-- the GA series ordinal: GA01.01 - "1st General Assembly" (the
	     ordinal comes from the series part, before the dot) -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_ga_series" select="substring-before(concat($iala_docidentifier, '.'), '.')"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_ga_ordinal" select="number(substring-after($iala_ga_series, 'GA'))"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_ga_ordinal_suffix">
		<xsl:call-template name="number-to-ordinal">
			<xsl:with-param name="number" select="$iala_ga_ordinal"/>
		</xsl:call-template>
	</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_adopted_date" select="normalize-space(/mn:metanorma/mn:bibdata/mn:date[@type = 'adopted']/mn:on)"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_docdate_">
		<xsl:variable name="date" select="normalize-space(/mn:metanorma/mn:bibdata/mn:date[@type = 'published']/mn:on)"/>
		<xsl:value-of select="$date"/>
		<xsl:if test="$date = ''">
			<xsl:value-of select="$iala_adopted_date"/>
		</xsl:if>
	</xsl:variable>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_docdate" select="normalize-space($iala_docdate_)"/>
	
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_lang" select="normalize-space(/mn:metanorma/mn:bibdata/mn:language[@current = 'true'])"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_title_en" select="normalize-space(/mn:metanorma/mn:bibdata/mn:title[@type = 'main' and (@language = 'en' or normalize-space(@language) = '')])"/>

	<!-- The standards family (guidelines, model courses, recommendations,
			standards) carries the published clause numbering model and the
			base-size landscape tables; the reports, manuals and rescirc
			doctypes were tuned without them. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_std_numbering" select="not($iala_is_report) and not($iala_is_manual) and not($iala_is_rescirc)"/>
	<!-- the guide sub-family (guidelines, model courses) carries the
			published numbering model and the standards-family landscape
			rules; the standards and recommendations were verified without
			them (their published form is the stdrec brand-era layout) -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_guide_family" select="not($iala_is_report) and not($iala_is_manual) and not($iala_is_rescirc) and not($iala_is_standard) and not($iala_is_recommendation) and not($iala_is_information_paper)"/>

	<!-- ============================================================ -->
	<!-- BRAND ERA HELPERS (published-PDF parity)                     -->
	<!-- The published IALA corpus spans three brand eras, driven by  -->
	<!-- the publication year on bibdata/date[@type='published']:     -->
	<!--   legacy (<= 2023): "IALA ..." banner, iala-aism address     -->
	<!--   transitional (2024-2025): same banner, iala.int address    -->
	<!--   current (>= 2026): plain doctype banner, iala.int          -->
	<!-- Recommendations keep the light-blue banner in every era; the -->
	<!-- base doctype is 'standard' for them, so decisions key on the -->
	<!-- language-tagged ext/doctype (Standard / Recommendation).     -->
	<!-- ============================================================ -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_doctype_full" select="normalize-space(/mn:metanorma/mn:bibdata/mn:ext/mn:doctype[normalize-space(@language) != ''])"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_year" select="substring($iala_docdate, 1, 4)"/>
	<!-- NaN comparisons are false, so unknown years stay out of every era -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_era_legacy" select="number($iala_year) &lt; 2024"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_era_transitional" select="number($iala_year) &gt;= 2024 and number($iala_year) &lt; 2026"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_era_old" select="number($iala_year) &lt; 2026"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_standard" select="$iala_doctype_full = 'Standard'"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_is_recommendation" select="$iala_doctype_full = 'Recommendation'"/>
	<!-- Published documents dated before 2026 carry the "IALA" association
			prefix on the doctype banner and in the running footer (the
			December 2025 guidelines print "IALA GUIDELINE", the model
			courses "IALA MODEL COURSE"); the 2026 editions print the bare
			doctype. Reports, manuals, leaflets and rescirc documents are
			not keyed on it. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_iala_prefix" select="$iala_era_old and ($iala_is_standard or $iala_is_recommendation or $iala_guide_family)"/>

	<!-- Recital qualifier printed under the doctype banner on recommendation
			covers ("(NORMATIVE)" / "(INFORMATIVE)" / "(Normative)", as printed
			per document), carried by the typed normativity clause; the running
			footer prints it sentence-cased. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_normativity" select="normalize-space((//mn:clause[@type = 'normativity'])[1]/mn:p[1])"/>
	<!-- The running footer title as printed, carried by the typed
			running-title clause (R1026 "Marine AtoN", R1027 lower-case
			"payload"); absent, the footer prints the main title. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_running_title" select="normalize-space((//mn:clause[@type = 'running-title'])[1]/mn:p[1])"/>

	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_lower" select="'abcdefghijklmnopqrstuvwxyz'"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_upper" select="'ABCDEFGHIJKLMNOPQRSTUVWXYZ'"/>

	<!-- "(NORMATIVE)" as encoded on the cover prints "(Normative)" in the
			running footer: sentence-case the string inside the parentheses. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_sentence_case">
		<xsl:param name="str"/>
		<xsl:variable name="paren" select="normalize-space(substring-after($str, '('))"/>
		<xsl:variable name="word" select="normalize-space(substring-before($paren, ')'))"/>
		<xsl:choose>
			<xsl:when test="$word != ''">
				<xsl:text>(</xsl:text>
				<xsl:value-of select="translate(substring($word, 1, 1), $iala_lower, $iala_upper)"/>
				<xsl:value-of select="translate(substring($word, 2), $iala_upper, $iala_lower)"/>
				<xsl:text>)</xsl:text>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="$str"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:attribute-set xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="root-style">
		<xsl:attribute name="font-family">Calibri, Cambria Math, <xsl:value-of select="$font_noto_sans"/></xsl:attribute>
		<xsl:attribute name="font-family-generic">Sans</xsl:attribute>
		<xsl:attribute name="font-size">11pt</xsl:attribute>
	</xsl:attribute-set>
	
	
	<!-- The taste declares Source Code Pro as its monospace face, but
	     the base pre/tt styles hardcode Courier New first and never
	     consult the monospace-font attribute; lead with the declared
	     face so the provisioned font is actually used. -->
	

	

		<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="variables_">
		<xsl:for-each select="//mn:metanorma">
			<xsl:variable name="num"><xsl:number level="any" count="mn:metanorma"/></xsl:variable>

			<xsl:variable name="current_document">
				<xsl:copy-of select="."/>
			</xsl:variable>
			
			<xsl:for-each select="xalan:nodeset($current_document)">
				<mnx:doc num="{$num}">
					<!-- Example: guideline -->
					<doctype><xsl:value-of select="/mn:metanorma/mn:bibdata/mn:ext/mn:doctype[normalize-space(@language) = '']"/></doctype>
					<doctype_full><xsl:value-of select="/mn:metanorma/mn:bibdata/mn:ext/mn:doctype[@language != '']"/></doctype_full>
					
					<!-- Example: G1199 -->
					<docidentifier><xsl:value-of select="/mn:metanorma/mn:bibdata/mn:docidentifier[@primary = 'true']"/></docidentifier>

					<!-- Example: VTS DIGITAL COMMUNICATIONS -->
					<!-- The main title only: the recommendation recital
						qualifier and the running footer title ride their own
						typed clauses and print in their own slots. -->
					<title>
						<xsl:for-each select="/mn:metanorma/mn:bibdata/mn:title[@type = 'main']">
							<item>
								<xsl:apply-templates/>
							</item>
						</xsl:for-each>
					</title>

					<!-- Example: Edition 1.0 -->
					<edition>
						<xsl:call-template name="capitalize">
							<xsl:with-param name="str" select="/mn:metanorma/mn:bibdata/mn:edition[@language != '']"/>
						</xsl:call-template>
					</edition>
					
					<!-- Example: June 2026 -->
					<date>
						<xsl:call-template name="convertDate">
							<xsl:with-param name="date" select="/mn:metanorma/mn:bibdata/mn:date[@type = 'published']/mn:on"/>
						</xsl:call-template>
					</date>

					<!-- Example: urn:mrn:iala:pub:g1199:ed1.0 -->
					<!-- IALA bibdata carries the URN in uri[@type='urn']; the
						docidentifier[@type='urn'] slot is the fallback and lacks
						the 'urn:' scheme prefix -->
					<urn>
						<xsl:choose>
							<xsl:when test="normalize-space(/mn:metanorma/mn:bibdata/mn:uri[@type = 'urn']) != ''">
								<xsl:value-of select="normalize-space(/mn:metanorma/mn:bibdata/mn:uri[@type = 'urn'])"/>
							</xsl:when>
							<xsl:otherwise>urn:<xsl:value-of select="normalize-space(/mn:metanorma/mn:bibdata/mn:docidentifier[@type = 'urn'])"/></xsl:otherwise>
						</xsl:choose>
					</urn>

				</mnx:doc>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:variable>

	<!-- END layout-master-set -->

	 <!-- END cover-page -->

	

	<!-- (the list-item refinement lives with the rescirc list geometry
			below; it merges the published recital gap of the recommendations) -->

	

	<!-- Abstract renders on Manual cover page -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[mn:fmt-title[normalize-space() = 'Abstract']][$iala_is_manual]" priority="3"/>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[mn:fmt-title[normalize-space() = 'Abstract']][$iala_is_manual]" mode="contents"/>

	<!-- ANNEX CONTENTS page (R1024): the published recommendation prints a
			contents page for its annex ahead of the annex itself. The source
			encodes the page as a typed clause; the entry list renders from the
			annex headings with dot leaders and live page references, in the
			case the printed entries carry (top-level clause titles upper
			case, sub-clause titles as typed). -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'annex-contents']" mode="contents"/>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'annex-contents']" priority="3">
		<fo:block role="Sect" break-before="page">
			<xsl:apply-templates select="mn:fmt-title"/>
			<fo:block font-size="11pt" line-height="1.6" margin-top="3mm">
				<xsl:apply-templates select="//mn:annex" mode="iala_annex_contents"/>
			</fo:block>
		</fo:block>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'annex-contents']/mn:fmt-title" priority="3">
		<!-- the printed annex contents title is 20pt, one step below the
			section-title style -->
		<fo:block xsl:use-attribute-sets="toc-title-style" font-size="20pt"><!-- margin-top="13mm" margin-bottom="8mm" -->
			<xsl:call-template name="refine_toc-title-style"/>
			<xsl:call-template name="insertTitleWithLine"/>
		</fo:block>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex" mode="iala_annex_contents">
		<fo:block-container margin-right="11mm" role="SKIP">
			<fo:block-container margin-right="0mm" role="SKIP">
				<fo:block role="TOC" color="{$color_corporate_blue}">
					<xsl:apply-templates select="mn:clause" mode="iala_annex_contents"/>
				</fo:block>
			</fo:block-container>
		</fo:block-container>
	</xsl:template>
	<!-- Annex clause entry: the caption label as rewritten for print
			("1." / "2.1.") plus the clause title; depth-2 titles upper case,
			sub-clause titles as typed. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex//mn:clause" mode="iala_annex_contents"><!-- | mn:annex/mn:clause/mn:clause-->
		<xsl:variable name="level">
			<xsl:call-template name="getLevel"/>
		</xsl:variable>
		<xsl:if test="mn:fmt-title[@depth &lt;= 3]">
			<fo:block role="TOCI">
				<fo:list-block provisional-distance-between-starts="10mm" role="SKIP" line-height="1.2" margin-top="4pt">
					<xsl:if test="mn:fmt-title[@depth = 2]">
						<xsl:attribute name="text-transform">uppercase</xsl:attribute>
						<xsl:attribute name="font-weight">bold</xsl:attribute>
					</xsl:if>
					<xsl:if test="mn:fmt-title[@depth = 3]">
						<xsl:attribute name="font-size">11pt</xsl:attribute>
						<xsl:attribute name="provisional-distance-between-starts">12.5mm</xsl:attribute>
					</xsl:if>
					<fo:list-item role="SKIP">
						<fo:list-item-label end-indent="label-end()">
							<fo:block role="SKIP">
								<xsl:apply-templates select="mn:fmt-title/mn:span[@class = 'fmt-caption-label']/node()"/>
							</fo:block>
						</fo:list-item-label>
						<fo:list-item-body role="SKIP" start-indent="body-start()">
							<fo:block role="Reference" text-align-last="justify" margin-left="0mm" text-indent="0mm">
								<xsl:variable name="alt_text" select="normalize-space(mn:fmt-title/node()[not(self::mn:span[@class = 'fmt-caption-label'] or self::mn:span[@class = 'fmt-caption-delim'] or self::mn:tab)])"/>
								<fo:basic-link fox:alt-text="{$alt_text}" internal-destination="{@id}">
									<xsl:apply-templates select="mn:fmt-title/node()[not(self::mn:span[@class = 'fmt-caption-label'] or self::mn:span[@class = 'fmt-caption-delim'] or self::mn:tab)]"/>
									<fo:inline role="SKIP" keep-together.within-line="always">
										<fo:leader leader-pattern="dots"/>
										<fo:page-number-citation role="SKIP" ref-id="{@id}"/>
									</fo:inline>
								</fo:basic-link>
							</fo:block>
						</fo:list-item-body>
					</fo:list-item>
				</fo:list-block>
			</fo:block>
		</xsl:if>
		<xsl:apply-templates select="mn:clause" mode="iala_annex_contents"/>
	</xsl:template>
	
	
	<!-- render 'Annex' in black, normal for General Assembly -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex/mn:fmt-title/text()[$iala_is_resolution and starts-with($iala_docidentifier, 'GA')]" priority="3">
		<fo:inline font-weight="normal" text-transform="none" color="black">
			<xsl:value-of select="."/>
		</fo:inline>
		<xsl:value-of select="$linebreak"/>
	</xsl:template>
	
	

	

	<!-- DOCUMENT REVISION -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'revision']" mode="contents"/>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'revision']" priority="3">
		<fo:block role="Sect" break-after="page">
			<xsl:apply-templates/>
		</fo:block>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'revision']/mn:fmt-title" priority="3">
		<fo:block xsl:use-attribute-sets="toc-title-style" margin-top="13mm" margin-bottom="5mm">
			<xsl:call-template name="refine_toc-title-style"/>
			<xsl:call-template name="insertTitleWithLine"/>
		</fo:block>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertTitleWithLine">
		<xsl:param name="text"/>
		<fo:block-container width="100%" border-bottom="1.25pt solid {$color_corporate_blue}" role="SKIP">
			<fo:block margin-bottom="2.5mm" role="SKIP">
				<xsl:value-of select="$text"/>
				<xsl:if test="normalize-space($text) = ''">
					<xsl:apply-templates/>
				</xsl:if>
			</fo:block>
		</fo:block-container>
	</xsl:template>
	
	<!-- The normativity qualifier and the running footer title print from
			their typed clauses on the cover and in the footer; the clauses
			themselves are suppressed from every flow and the contents. The
			update-stage rewrite leaves a whitespace-only paragraph so the
			preface page_sequence they sit in tests empty and is skipped
			outright - suppressing at render time alone would leave an empty
			fo:flow, which FOP rejects. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'normativity'] | mn:clause[@type = 'running-title']" mode="update_xml_step1" priority="4">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<mn:p> </mn:p>
		</xsl:copy>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'normativity'] | mn:clause[@type = 'running-title']" mode="contents"/>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'normativity'] | mn:clause[@type = 'running-title']" priority="3"/>

	<!-- THE GENERAL ASSEMBLY recitals page (legacy-era standards): when the
			source encodes it as a real recitals clause, the clause is printed
			on the furniture-less page after the cover (see inner-cover-page)
			and suppressed from every other flow, the contents included. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'recitals']" mode="contents"/>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'recitals']" priority="3"/>
	

	

	

	

	<!-- the published leaflet contents join entry and page number with
			space, not dots -->
	

	
	
	

	

	

	
	
	
	
	
	
	
	
	
	
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:preface//mn:clause[@type = 'toc']/mn:fmt-title" priority="3">
		<fo:block xsl:use-attribute-sets="toc-title-style">
			<xsl:call-template name="refine_toc-title-style"/>
			<xsl:call-template name="insertTitleWithLine"/>
		</fo:block>
	</xsl:template>

	

	<!-- ============================================ -->
	<!-- Print Report of the ... before Executive summary and Introduction-->
	<!-- ============================================ -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:executivesummary/mn:fmt-title[$iala_is_report]" priority="4">
		<fo:block xsl:use-attribute-sets="title-style">
			<xsl:call-template name="refine_title-style"/>
			<xsl:attribute name="font-size">14pt</xsl:attribute>
			<xsl:call-template name="insert_title">
				<xsl:with-param name="prefix">Report of the </xsl:with-param>
			</xsl:call-template>
		</fo:block>
		<xsl:call-template name="title"/>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:sections/mn:page_sequence[1]/mn:clause[1][$iala_is_report]/mn:fmt-title" priority="4">
		<fo:block xsl:use-attribute-sets="title-style">
			<xsl:call-template name="refine_title-style"/>
			<xsl:attribute name="font-size">16pt</xsl:attribute>
			<xsl:attribute name="text-align">center</xsl:attribute>
			<xsl:call-template name="insert_title">
				<xsl:with-param name="prefix">Report of the </xsl:with-param>
			</xsl:call-template>
		</fo:block>
		<xsl:call-template name="title"/>
	</xsl:template>
	<!-- ============================================ -->
	<!-- ============================================ -->
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insert_title">
		<xsl:param name="prefix"/>
		<xsl:variable name="title">
			<xsl:call-template name="getVariableCopyOf"><xsl:with-param name="variable">title</xsl:with-param></xsl:call-template>
		</xsl:variable>
		<xsl:for-each select="xalan:nodeset($title)/item">
			<xsl:if test="position() = 1">
				<xsl:value-of select="$prefix"/>
			</xsl:if>
			<xsl:copy-of select="node()"/>
		</xsl:for-each>
	</xsl:template>
	

	<!-- the information-paper leaflet prints its definition entries as
			run-in lines: "TERM - definition", not as a two-column list -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:dl[$iala_is_information_paper]" priority="3">
		<fo:block>
			<xsl:for-each select="mn:dt">
				<fo:block margin-bottom="1.5mm">
					<fo:inline font-weight="bold"><xsl:apply-templates/></fo:inline>
					<xsl:text> - </xsl:text>
					<xsl:apply-templates select="following-sibling::mn:dd[1]/node()"/>
				</fo:block>
			</xsl:for-each>
		</fo:block>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:dd[$iala_is_information_paper]/mn:p[not(preceding-sibling::*)]" priority="3">
		<fo:inline><xsl:apply-templates/></fo:inline>
	</xsl:template>
	
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:dl[$iala_is_letter][count(mn:dt) = 2][mn:dt[1][normalize-space() = 'Subject:']][mn:dt[2][normalize-space() = 'To:']]" priority="3">
		<fo:list-block provisional-distance-between-starts="25mm" line-height="1.2" role="SKIP" margin-bottom="6mm">
			<xsl:for-each select="mn:dt">
				<fo:list-item role="P">
					<fo:list-item-label end-indent="label-end()" role="SKIP">
						<fo:block role="SKIP">
							<xsl:apply-templates/>
						</fo:block>
					</fo:list-item-label>
					<fo:list-item-body start-indent="body-start()" role="SKIP">
						<fo:block role="SKIP" margin-bottom="14pt">
							<xsl:apply-templates select="following-sibling::mn:dd[1]/node()"/>
						</fo:block>
					</fo:list-item-body>
				</fo:list-item>
			</xsl:for-each>
		</fo:list-block>
	</xsl:template>
	

	<!-- the leaflet contents heading prints as "Table of Contents" -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:preface//mn:clause[@type = 'toc']/mn:fmt-title[$iala_is_information_paper]" priority="4">
		<fo:block xsl:use-attribute-sets="toc-title-style">
			<xsl:call-template name="refine_toc-title-style"/>
			<fo:block-container width="100%" role="SKIP">
				<fo:block role="SKIP">
					<xsl:attribute name="color">black</xsl:attribute>
					<xsl:attribute name="text-transform">none</xsl:attribute>
					<xsl:attribute name="font-size">17pt</xsl:attribute>
					<xsl:attribute name="font-weight">bold</xsl:attribute>
					<xsl:attribute name="text-align">center</xsl:attribute>
					<xsl:text>Table of Contents</xsl:text>
				</fo:block>
			</fo:block-container>
		</fo:block>
	</xsl:template>

	<!-- Tabulation processing -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:tab">
		<xsl:variable name="padding-right">8</xsl:variable>
		<xsl:choose>
			<xsl:when test="../../@inline-header = 'true'">
				<fo:inline font-size="90%" role="SKIP">
					<xsl:call-template name="insertNonBreakSpaces">
						<xsl:with-param name="count" select="$padding-right"/>
					</xsl:call-template>
				</fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<fo:inline padding-right="{$padding-right}mm" role="SKIP"><xsl:value-of select="$zero_width_space"/></fo:inline>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template> <!-- tab -->

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth = '3']/text()[1][following-sibling::*[1][self::mn:tab]][translate(substring(., 1, 1), '0123456789.', '') = '']">
		<fo:inline font-size="11pt"><xsl:value-of select="."/></fo:inline>
	</xsl:template>


	<!-- Add rule after Section title, for Standard -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth = '1' or (@depth = '2' and $iala_is_annex)][ancestor::mn:sections][$iala_is_standard or $iala_is_annex]" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
		<mn:title-rule/>
	</xsl:template>
	
	<!-- Add rule after 2th and 3rd level clause Annex title, for Recommendation -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth = '2' or @depth = '3'][ancestor::mn:annex and not(ancestor::mn:appendix)][$iala_is_recommendation]" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
		<mn:title-rule/>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:title-rule">
		<!-- small horizontal line -->
		<fo:block keep-with-next="always" space-after="2.5mm" margin-left="-0.5mm" font-size="1pt" role="SKIP">
			<xsl:if test="$iala_is_recommendation">
				<xsl:attribute name="space-before">5mm</xsl:attribute>
			</xsl:if>
			<xsl:if test="$iala_is_model_course">
				<xsl:attribute name="space-after">2mm</xsl:attribute>
			</xsl:if>
			<fo:leader leader-pattern="rule" leader-length="26mm" color="{$color_corporate_blue}" rule-thickness="1pt">
				<xsl:if test="$iala_is_annex">
					<xsl:attribute name="leader-length">5mm</xsl:attribute>
				</xsl:if>
				<xsl:if test="$iala_is_model_course">
					<xsl:attribute name="leader-length">26mm</xsl:attribute>
				</xsl:if>
				<xsl:if test="$iala_is_recommendation and preceding-sibling::*[1][self::mn:fmt-title][@depth = '3']">
					<xsl:attribute name="color">black</xsl:attribute>
					<xsl:attribute name="rule-thickness">0.75</xsl:attribute>
				</xsl:if>
			</fo:leader>
		</fo:block>
	</xsl:template>


	<!-- ============================================================ -->
	<!-- Published-PDF parity for clause numbering:                   -->
	<!--   standards print clause numbers with a trailing dot         -->
	<!--   ("1. INTRODUCTION") in headings and contents;              -->
	<!--   recommendations number only annex clauses (the Council      -->
	<!--   recital page heading prints unnumbered).                   -->
	<!-- ============================================================ -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth = '1']/mn:span[@class = 'fmt-caption-label']" mode="update_xml_step1" priority="3">
		<xsl:choose>
			<xsl:when test="$iala_is_recommendation and not(ancestor::mn:annex)"/>
			<xsl:otherwise>
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:apply-templates mode="update_xml_step1"/>
					<xsl:if test="$iala_is_standard">
						<xsl:text>.</xsl:text>
					</xsl:if>
				</xsl:copy>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>
	
	<!-- Add trailing dot for clause numbers for Guideline and Standard -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[$iala_guide_family or $iala_is_standard]/mn:span[@class = 'fmt-caption-label']" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates mode="update_xml_step1"/>
			<xsl:if test="not(../parent::mn:annex)"> <!-- ancestor::mn:annex/mn:fmt-title[@depth = '1'] -->
				<xsl:text>.</xsl:text>
			</xsl:if>
		</xsl:copy>
	</xsl:template>
	
	
	<!-- Published recommendations number their annex clauses without the
			annex letter and with a trailing dot ("1.", "2.", "2.1."): the
			"A." prefix computed by Metanorma is dropped here. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth &gt;= 2]/mn:span[@class = 'fmt-caption-label'][$iala_is_recommendation][ancestor::mn:annex]" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:choose>
				<xsl:when test="ancestor::mn:appendix and ../@depth = 2">
					<xsl:apply-templates select="node()" mode="update_xml_step1"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:copy-of select="node()[position() &gt; 2]"/>
					<xsl:text>.</xsl:text>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:copy>
	</xsl:template>

	<!-- THE COUNCIL recital page: the published recommendations print the
			recitals indented off the left margin at 12pt under a 24pt
			heading (indent and body size are the printed deltas between
			the house eras; the lead-in words are bold in the source). -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_council_clause" select="/mn:metanorma/mn:sections/mn:clause[mn:fmt-title[normalize-space(.) = 'The Council']][$iala_is_recommendation]"/>
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_council_indent">
		<xsl:choose>
			<xsl:when test="number($iala_year) &gt;= 2026">0mm</xsl:when>
			<xsl:when test="number($iala_year) = 2024">17.6mm</xsl:when>
			<xsl:otherwise>10mm</xsl:otherwise>
		</xsl:choose>
	</xsl:variable>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:sections//mn:clause[mn:fmt-title[@depth = 1][normalize-space(.) = 'The Council']][$iala_is_recommendation]" priority="3">
		<fo:block role="Sect">
			<xsl:copy-of select="@id"/>
			<fo:block font-size="24pt" font-weight="bold" color="{$color_toc_title}" text-transform="uppercase" margin-bottom="20pt" role="H1">
				<!-- <xsl:copy-of select="mn:fmt-title/node()[not(self::mn:span[@class = 'fmt-caption-label'] or self::mn:span[@class = 'fmt-caption-delim'])]"/> -->
				<xsl:apply-templates select="mn:fmt-title/node()[not(self::mn:span[@class = 'fmt-caption-label'] or self::mn:span[@class = 'fmt-caption-delim'] or self::mn:tab)]"/>
			</fo:block>
			<fo:block-container margin-left="{$iala_council_indent}">
				<fo:block-container margin-left="0">
					<fo:block font-size="12pt"><!-- margin-right="10mm" -->
						<xsl:apply-templates select="*[not(self::mn:fmt-title)]"/>
					</fo:block>
				</fo:block-container>
			</fo:block-container>
		</fo:block>
	</xsl:template>


	<!-- move References and Further Reading before Annexes -->
	<!-- END: processMainSectionsDefault_Contents -->

	
	

	

	<!-- ============================================================ -->
	<!-- ============================================================ -->
	<!-- mode="update_xml_step1" -->
	<!-- ============================================================ -->
	<!-- ============================================================ -->
	<!-- change the order ToC and DOCUMENT REVISION -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:preface/mn:clause[@type = 'toc']" mode="update_xml_step1" priority="4">
		<xsl:choose>
			<xsl:when test="$iala_is_report">
				<!-- Published IALA reports open with the Executive summary,
						then the Contents; they carry no Document Revision page
						and a blank verso follows the cover. -->
				<xsl:apply-templates select="../mn:executivesummary" mode="update_xml_step1">
					<xsl:with-param name="process">true</xsl:with-param>
				</xsl:apply-templates>
			</xsl:when>
			<xsl:when test="../mn:clause[@type = 'revision']">
				<xsl:apply-templates select="../mn:clause[@type = 'revision']" mode="update_xml_step1">
					<xsl:with-param name="process">true</xsl:with-param>
				</xsl:apply-templates>
			</xsl:when>
			<xsl:when test="$iala_is_manual">
				<!-- Published IALA manuals print a DOCUMENT HISTORY page
						before the contents; synthesise it from the bibdata
						edition when the source carries no revision clause. -->
				<xsl:variable name="synth_revision">
					<xsl:call-template name="make_document_history_clause"/>
				</xsl:variable>
				<xsl:apply-templates select="xalan:nodeset($synth_revision)/mn:clause" mode="update_xml_step1"/>
			</xsl:when>
			<xsl:when test="not($iala_is_annex) and not($iala_is_rescirc) and not($iala_is_recommendation) and not($iala_is_standard) and not($iala_is_information_paper)">
				<!-- The guide family (guidelines, model courses) prints a
						DOCUMENT REVISION page before the contents; synthesise
						it when the source carries no revision clause (the
						table is padded to the house height by the
						document_revision mode below). Recommendations render
						their DOCUMENT REVISION page from inner-cover-page
						instead; the standards carry no revision page at all. -->
				<xsl:variable name="synth_revision">
					<xsl:call-template name="make_document_revision_clause"/>
				</xsl:variable>
				<xsl:apply-templates select="xalan:nodeset($synth_revision)/mn:clause" mode="update_xml_step1"/>
			</xsl:when>
		</xsl:choose>
		<!-- resolutions, circular letters and recommendations carry no
				Contents clause here (the recommendation DOCUMENT REVISION
				page takes its slot), so the contents clause is dropped
				rather than blanked at render time, to keep the preface
				page_sequence away. The standards keep their Contents. -->
		<xsl:if test="not($iala_is_rescirc) and not($iala_is_recommendation)">
			<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="update_xml_step1"/>
			</xsl:copy>
		</xsl:if>
	</xsl:template>

	<!-- Reports: the Executive summary moves ahead of the Contents -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:preface/mn:executivesummary" mode="update_xml_step1" priority="4">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<xsl:copy>
				<xsl:apply-templates select="@*" mode="update_xml_step1"/>
				<xsl:attribute name="displayorder">-1</xsl:attribute>
				<xsl:apply-templates select="node()" mode="update_xml_step1"/>
			</xsl:copy>
		</xsl:if>
	</xsl:template>

	<!-- Synthesised DOCUMENT HISTORY clause for manuals: the published
			manuals print the title above a Date / Details / Approval table. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="make_document_history_clause">
		<mn:clause type="revision" id="__iala_synth_document_revision" displayorder="-1">
			<mn:title>Document history</mn:title>
			<mn:fmt-title>Document history</mn:fmt-title>
			<mn:table id="__iala_synth_document_revision_table" unnumbered="true">
				<mn:thead>
					<mn:tr>
						<mn:td>Date</mn:td>
						<mn:td>Details</mn:td>
						<mn:td>Approval</mn:td>
					</mn:tr>
				</mn:thead>
				<mn:tbody>
					<mn:tr>
						<mn:td>
							<xsl:call-template name="convertDate">
								<xsl:with-param name="date" select="/mn:metanorma/mn:bibdata/mn:date[@type = 'published']/mn:on"/>
							</xsl:call-template>
						</mn:td>
						<mn:td>
							<xsl:text>Edition </xsl:text>
							<xsl:value-of select="/mn:metanorma/mn:bibdata/mn:edition[normalize-space(@language) != '' or not(@language)][1]"/>
						</mn:td>
						<mn:td>Council</mn:td>
					</mn:tr>
				</mn:tbody>
			</mn:table>
		</mn:clause>
	</xsl:template>

	<!-- Synthesised DOCUMENT REVISION clause: Date / Revision details / Approval
			with the current edition as the only populated row. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="make_document_revision_clause">
		<xsl:param name="populate_row">true</xsl:param>
		<mn:clause type="revision" id="__iala_synth_document_revision" displayorder="-1">
			<mn:title>Document revision</mn:title>
			<mn:fmt-title>Document revision</mn:fmt-title>
			<mn:p>
				<xsl:choose>
					<xsl:when test="$iala_is_model_course and $iala_era_old">
						<xsl:text>Revisions to this IALA document are to be noted in the table prior to the issue of a revised document.</xsl:text>
					</xsl:when>
					<xsl:otherwise>
						<xsl:text>Revisions to this document are to be noted in the table prior to the issue of a revised document.</xsl:text>
						<xsl:if test="not($iala_era_old)">
							<!-- Example:  The latest edition of the Recommendation is the only version in force unless the Recommendation is explicitly revoked by the Council. -->
							<xsl:text> The latest edition of the </xsl:text>
							<xsl:value-of select="$iala_doctype_full"/>
							<xsl:text> is the only version in force unless the </xsl:text>
							<xsl:value-of select="$iala_doctype_full"/>
							<xsl:text> is explicitly revoked by the Council.</xsl:text>
						</xsl:if>
					</xsl:otherwise>
				</xsl:choose>
			</mn:p>
			<mn:table id="__iala_synth_document_revision_table" unnumbered="true">
				<mn:thead>
					<mn:tr>
						<mn:td>Date</mn:td>
						<mn:td>Revision details</mn:td>
						<mn:td>Approval</mn:td>
					</mn:tr>
				</mn:thead>
				<mn:tbody>
					<mn:tr>
						<xsl:choose>
							<xsl:when test="$populate_row = 'true'">
								<mn:td>
									<xsl:call-template name="convertDate">
										<xsl:with-param name="date" select="/mn:metanorma/mn:bibdata/mn:date[@type = 'published']/mn:on"/>
									</xsl:call-template>
								</mn:td>
								<mn:td>
									<xsl:text>Edition </xsl:text>
									<xsl:value-of select="/mn:metanorma/mn:bibdata/mn:edition[normalize-space(@language) != '' or not(@language)][1]"/>
								</mn:td>
								<mn:td>Council</mn:td>
							</xsl:when>
							<xsl:otherwise>
								<mn:td> </mn:td>
								<mn:td> </mn:td>
								<mn:td> </mn:td>
							</xsl:otherwise>
						</xsl:choose>
					</mn:tr>
				</mn:tbody>
			</mn:table>
		</mn:clause>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:preface/mn:clause[@type = 'revision']" mode="update_xml_step1" priority="4">
		<xsl:param name="process">false</xsl:param>
		<xsl:if test="$process = 'true'">
			<xsl:copy>
				<xsl:apply-templates select="@*" mode="update_xml_step1"/>
				<xsl:attribute name="displayorder">-1</xsl:attribute>
				
				<xsl:apply-templates select="node()" mode="update_xml_step1"/>
			</xsl:copy>
		</xsl:if>
	</xsl:template>

	<!-- Resolutions and circular letters carry no "Foreword" heading in
	     the published PDFs - and in the GA resolutions the resolution body
	     itself rides the generated foreword. Keep the content, drop the
	     heading. -->
	<!-- Resolutions and circular letters carry no "Foreword" heading in
	     the published PDFs. In the GA resolutions the resolution body
	     itself rides the generated foreword: the sections update below
	     hoists that content into the body flow, so the whole foreword is
	     dropped here. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:preface/mn:foreword | mn:foreword" mode="update_xml_step1" priority="4">
		<xsl:if test="not($iala_is_rescirc)">
			<xsl:copy>
				<xsl:apply-templates select="@*|node()" mode="update_xml_step1"/>
			</xsl:copy>
		</xsl:if>
	</xsl:template>

	<!-- the published resolutions and standards print no table caption
			(standards therefore carry no List of Tables either); the other
			doctypes keep the base caption handling (including the named
			destination attribute for caption links) -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:table/mn:fmt-name" mode="update_xml_step1" priority="5">
		<xsl:choose>
			<xsl:when test="$iala_is_rescirc or $iala_is_standard"><!-- no caption, as published --></xsl:when>
			<xsl:when test="$iala_guide_family and not(mn:semx[@element = 'name' or @element = 'title'])">
				<!-- auto-numbered table: no caption, as published -->
			</xsl:when>
			<xsl:when test="$iala_guide_family">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:call-template name="addNamedDestinationAttribute"/>
					<!-- flat caption number: position among the named tables -->
					<xsl:variable name="flat" select="count(preceding::mn:table[mn:fmt-name/mn:semx[@element = 'name' or @element = 'title']][not(ancestor::mn:metanorma-extension)]) + 1"/>
					<span class="fmt-caption-label">
						<span class="fmt-element-name">Table</span>
						<xsl:text> </xsl:text>
						<mn:semx element="autonum"><xsl:value-of select="$flat"/></mn:semx>
					</span>
					<xsl:apply-templates select="mn:span[@class = 'fmt-caption-delim']" mode="update_xml_step1"/>
					<xsl:apply-templates select="mn:semx[@element = 'name' or @element = 'title']" mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:call-template name="addNamedDestinationAttribute"/>
					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- the published resolutions and circular letters print no figure
	     caption either: the Secretary-General signature graphic rides the
	     letter bare, without the generated "Figure N" line -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:figure/mn:fmt-name" mode="update_xml_step1" priority="5">
		<xsl:choose>
			<xsl:when test="$iala_is_rescirc"><!-- no caption, as published --></xsl:when>
			<xsl:otherwise>
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- the letter signature block prints flush left, not centred -->
	

	

	<!-- rescirc annexes set the leading the published resolutions print:
	     the declaration spreads over the page like the reference PDF.
	     The base paragraph refinement is preserved for every other
	     paragraph (justification, keeps, spacing rules). -->
	

	

	<!-- rescirc: hoist the foreword content into sections. These documents
	     have no bibliography, so a plain copy of the section children plus
	     the hoisted foreword content matches the base update for them. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:sections[$iala_is_rescirc]" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
			<xsl:apply-templates select="/mn:metanorma/mn:preface/mn:foreword/node()[not(self::mn:title or self::mn:fmt-title)] | /mn:metanorma/mn:preface/mn:foreword/mn:title/node() | /mn:metanorma/mn:preface/mn:foreword/mn:fmt-title/node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'revision']/mn:table[@unnumbered = 'true']" mode="update_xml_step1" priority="3">
		<xsl:apply-templates select="." mode="document_revision"/>
	</xsl:template>
	
	<!-- ============================================================ -->
	<!-- ============================================================ -->
	<!-- pre-processing for DOCUMENT REVISION table -->
	<!-- ============================================================ -->
	<!-- ============================================================ -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="@*|node()" mode="document_revision">
		<xsl:copy>
			<xsl:apply-templates select="@*|node()" mode="document_revision"/>
		</xsl:copy>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:table" mode="document_revision">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:copy-of select="ancestor::mn:clause[@type = 'revision']/@type"/>
			<xsl:if test="not(mn:colgroup) and count(mn:tbody/mn:tr[1]/*) = 3">
				<mn:colgroup>
					<mn:col width="18%"/>
					<mn:col width="58%"/>
					<mn:col width="24%"/>
				</mn:colgroup>
			</xsl:if>
			<xsl:apply-templates select="node()" mode="document_revision"/>
		</xsl:copy>
	</xsl:template>
	
	<!-- The published revision table height: guidelines pad to seven body
			rows (one data row over six spare rows), the model courses to six
			(two data rows over four spare rows). -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="iala_rev_pad_target" select="6 + number(not($iala_is_model_course))"/>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:tbody[count(mn:tr) &lt; number($iala_rev_pad_target)]" mode="document_revision">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates select="node()" mode="document_revision"/>
			<xsl:variable name="tr_count" select="count(mn:tr)"/>
			<xsl:variable name="td_count" select="count(mn:tr[last()]/*)"/>
			<xsl:call-template name="addDocumentRevisionTableRow">
				<xsl:with-param name="tr_count" select="number($iala_rev_pad_target) - $tr_count"/>
				<xsl:with-param name="td_count" select="$td_count"/>
			</xsl:call-template>
		</xsl:copy>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="addDocumentRevisionTableRow">
		<xsl:param name="tr_count"/>
		<xsl:param name="td_count"/>
		<xsl:if test="$tr_count &gt; 0">
			<mn:tr>
				<xsl:call-template name="addDocumentRevisionTableCell">
					<xsl:with-param name="td_count" select="$td_count"/>
				</xsl:call-template>
			</mn:tr>
			<xsl:call-template name="addDocumentRevisionTableRow">
				<xsl:with-param name="tr_count" select="$tr_count - 1"/>
				<xsl:with-param name="td_count" select="$td_count"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="addDocumentRevisionTableCell">
		<xsl:param name="td_count"/>
		<xsl:if test="$td_count &gt; 0">
			<mn:td/>
			<xsl:call-template name="addDocumentRevisionTableCell">
				<xsl:with-param name="td_count" select="$td_count - 1"/>
			</xsl:call-template>
		</xsl:if>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:tbody//mn:td" mode="document_revision">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:attribute name="valign">middle</xsl:attribute>
			<xsl:apply-templates select="node()" mode="document_revision"/>
		</xsl:copy>
	</xsl:template>

	

	<!-- replace bibitem number in Further Reading section to dash -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:references[contains(normalize-space(mn:fmt-title), 'Further reading')]/mn:bibitem/mn:biblio-tag/text()" mode="update_xml_step1" priority="3">
		<xsl:text>-</xsl:text>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:bibliography" mode="update_xml_step1">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<!-- copy all elements from bibliography except 'Normative references' (moved to 'sections') -->
			<xsl:for-each select="*[not(@normative='true') and not(*[@normative='true'])]">
				<!-- <xsl:sort select="@displayorder" data-type="number"/> --> <!-- no need sort, because 'Further reading' without displayorder -->
				<xsl:apply-templates select="." mode="update_xml_step1"/>
			</xsl:for-each>
		</xsl:copy>
	</xsl:template>

	<!-- Reference section: add number -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:references[@normative = 'false'][$iala_guide_family]/mn:fmt-title" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<mn:span class="fmt-caption-label">
				<xsl:for-each select="parent::mn:references"><!-- set context node -->
					<xsl:call-template name="getReferencesNumber"/>
				</xsl:for-each>
				<xsl:text>.</xsl:text>
			</mn:span>
			<mn:tab/>
			<xsl:apply-templates mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	

	

	<!-- The published contents never list deeper than three levels. -->
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="toc_level">
		<xsl:variable name="pdftoclevels" select="normalize-space(//mn:metanorma-extension/mn:presentation-metadata/mn:pdf-toc-heading-levels)"/>
		<xsl:variable name="toclevels" select="normalize-space(//mn:metanorma-extension/mn:presentation-metadata/mn:toc-heading-levels)"/>
		<xsl:variable name="lvl">
			<xsl:choose>
				<xsl:when test="$pdftoclevels != ''"><xsl:value-of select="number($pdftoclevels)"/></xsl:when>
				<xsl:when test="$toclevels != ''"><xsl:value-of select="number($toclevels)"/></xsl:when>
				<xsl:otherwise>2</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:choose>
			<xsl:when test="$iala_is_model_course"><xsl:value-of select="$lvl"/></xsl:when>
			<xsl:when test="number($lvl) &gt; 3">3</xsl:when>
			<xsl:otherwise><xsl:value-of select="$lvl"/></xsl:otherwise>
		</xsl:choose>
	</xsl:variable>

	<!-- ============================================================ -->
	<!-- getSection / getName overrides                               -->
	<!-- ============================================================ -->
	<!-- The contents listings are collected from the source tree, so
			the relocations done in update_xml_step1 do not reach them;
			teach the label resolution about the published numbering model. -->
	

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="getReferencesNumber">
		<xsl:value-of select="count(ancestor::mn:metanorma/mn:sections/*[not(self::mn:references)]) +        count(preceding-sibling::mn:references[@normative = 'false']) + 1"/>
	</xsl:template>


	<!-- Published documents print reference entries as
			"[n] <document identifier> <title>"; the formattedref built by the
			presentation step carries the title only, so prepend the identifier. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:bibitem/mn:formattedref[parent::mn:bibitem/mn:docidentifier[not(@scope)]][$iala_guide_family]" mode="update_xml_step1" priority="2">
		<mn:formattedref>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:variable name="docidentifier_bibliotag" select="../mn:docidentifier[@scope = 'biblio-tag']"/>
			<xsl:if test="not(starts-with(normalize-space(), $docidentifier_bibliotag)) and    not(ancestor::mn:references[contains(normalize-space(mn:fmt-title), 'Further reading')])">
				<xsl:value-of select="$docidentifier_bibliotag"/>
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</mn:formattedref>
	</xsl:template>

	<!-- ============================================================ -->
	<!-- ============================================================ -->

	<!-- keep ' — ' -->
		<!-- ============================================================ -->
	<!-- Model course part numbering model                            -->
	<!-- ============================================================ -->
	<!-- The published model courses print their "PART n - ..." dividers
			unnumbered and number the clauses beneath them restarting at 1
			(Part 1: 1..8; Part 2 modules: 1..5 with module-scoped 1.x
			sub-clauses). The clause below each part therefore drops the
			part segment of its number: "2.1" prints "1", "2.1.3.1" prints
			"1.3.1". Each part also starts its own page. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:sections/mn:clause[starts-with(normalize-space(mn:title), 'Part')][$iala_is_model_course]" mode="update_xml_step1" priority="4">
		<mn:pagebreak from_source_xml="true"/>
		<mn:clause>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:apply-templates select="node()[not(self::mn:title)]" mode="update_xml_step1">
				<xsl:with-param name="iala_part_divider">true</xsl:with-param>
			</xsl:apply-templates>
		</mn:clause>
	</xsl:template>

	<!-- the part divider heading prints unnumbered: the label and the
			number delimiter are dropped, the title text is kept -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[mn:span[@class = 'fmt-caption-label']][$iala_is_model_course][count(ancestor::mn:clause[starts-with(normalize-space(mn:title), 'Part')]) = 1]" mode="update_xml_step1" priority="4">
		<xsl:param name="iala_part_divider"/>
		<xsl:if test="normalize-space($iala_part_divider) = 'true' and mn:span[@class = 'fmt-caption-delim']">
			<mn:fmt-title>
				<xsl:copy-of select="@*"/>
				<xsl:apply-templates select="mn:span[@class = 'fmt-caption-delim'][1]/following-sibling::node()" mode="update_xml_step1"/>
			</mn:fmt-title>
		</xsl:if>
		<xsl:if test="not(normalize-space($iala_part_divider) = 'true' and mn:span[@class = 'fmt-caption-delim'])">
			<!-- titles outside the part-divider path keep their label -->
			<xsl:copy>
				<xsl:apply-templates select="@*" mode="update_xml_step1"/>
				<xsl:apply-templates mode="update_xml_step1"/>
			</xsl:copy>
		</xsl:if>
		<xsl:if test="@depth = '2' or @depth = '3'">
			<mn:title-rule/>
		</xsl:if>
	</xsl:template>

	<!-- omit number before Module ... -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth = 2 and mn:span[@class = 'fmt-caption-label'] and starts-with(normalize-space(mn:semx[@element = 'title']), 'Module ')][$iala_is_model_course]" mode="update_xml_step1" priority="4">
		<xsl:copy>
			<xsl:copy-of select="@*"/>
			<xsl:apply-templates select="mn:span[@class = 'fmt-caption-delim'][1]/following-sibling::node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-title[@depth and starts-with(normalize-space(), 'Module ')]/text()[$iala_is_model_course]" priority="4">
		<xsl:choose>
			<xsl:when test="contains(normalize-space(), ':')">
				<fo:inline text-decoration="underline"><xsl:value-of select="substring-before(., ':')"/></fo:inline>
				<fo:inline padding-right="7.2mm"> </fo:inline>
				<fo:inline text-decoration="underline"><xsl:value-of select="substring-after(., ':')"/></fo:inline>
			</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="."/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>


	<!-- descendants of a part divider: drop the first number segment;
			the number is rewritten from the label text (the autonum semx
			markers are resolved before this pass, and match-pattern
			predicates with nested steps do not resolve in this pipeline) -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:span[@class = 'fmt-caption-label'][$iala_is_model_course]" mode="update_xml_step1" priority="5">
		<xsl:variable name="under_part" select="count(ancestor::mn:clause[starts-with(normalize-space(mn:title), 'Part')]) = 1"/>
		<xsl:variable name="own_clause_is_part" select="count(ancestor::mn:clause[starts-with(normalize-space(mn:title), 'Part')]) = count(ancestor::mn:clause) + count(ancestor::mn:definitions)"/>
		<xsl:choose>
			<xsl:when test="ancestor::mn:fmt-title[@depth = 2] and $under_part and not($own_clause_is_part) and contains(normalize-space(.), '.') and starts-with(normalize-space(following-sibling::mn:semx[@element = 'title']), 'Module ')">
				<!-- skip number before Module ... -->
			</xsl:when>
			<xsl:when test="$under_part and not($own_clause_is_part) and contains(normalize-space(.), '.')">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:value-of select="substring-after(normalize-space(.), '.')"/>
					<xsl:if test="ancestor::mn:fmt-title[1]/@depth[. &gt;= 2]">
						 <!-- Add trailing dot for clause numbers -->
						<xsl:text>.</xsl:text>
					</xsl:if>
				</xsl:copy>
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- same for the cross-reference labels of part descendants -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:fmt-xref-label[$iala_is_model_course]" mode="update_xml_step1" priority="4">
		<xsl:variable name="under_part" select="count(ancestor::mn:clause[starts-with(normalize-space(mn:title), 'Part')]) = 1"/>
		<xsl:variable name="own_clause_is_part" select="count(ancestor::mn:clause[starts-with(normalize-space(mn:title), 'Part')]) = count(ancestor::mn:clause) + count(ancestor::mn:definitions)"/>
		<xsl:choose>
			<xsl:when test="$under_part and not($own_clause_is_part) and contains(normalize-space(.), '.')">
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:copy-of select="mn:span[@class = 'fmt-element-name']"/>
					<xsl:text> </xsl:text>
					<xsl:variable name="num" select="normalize-space(substring-after(normalize-space(.), normalize-space(mn:span[@class = 'fmt-element-name'])))"/>
					<xsl:value-of select="substring-after($num, '.')"/>
				</xsl:copy>
			</xsl:when>
			<xsl:otherwise>
				<xsl:copy>
					<xsl:copy-of select="@*"/>
					<xsl:apply-templates mode="update_xml_step1"/>
				</xsl:copy>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- no Contents in Recommendations, Circular Letters, General Assembly Resolutions -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'toc'][$iala_is_recommendation or $iala_is_letter or $iala_is_resolution]" mode="contents" priority="3"/>

	<!-- the published model-course contents carry no Foreword entry -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:foreword[$iala_is_model_course]" mode="contents" priority="3"/>
		
	<!-- Only level 1 headings (i.e. Annex title (Head 1) and Appendix title (Head 1) are included for an annex or appendix in the TOC. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex/*[$iala_guide_family]" mode="contents" priority="3"/>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'report-title'][$iala_is_report]" priority="3"/>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'report-title'][$iala_is_report]" mode="contents" priority="3"/>

	<!-- Landscape pages for wide tables                              -->
	<!-- ============================================================ -->
	<!-- Published IALA documents print wide tables on landscape pages.
			Inject source-level pagebreaks so the page-sequence splitting
			machinery of the base stylesheet rotates those tables onto
			their own landscape sequences.
			Each doctype family is tuned against its own published form:
			reports and manuals rotate 10+ column matrices, named
			Taxonomy / Competence tables, and 4+ column tables carrying at
			least two long-text cells (>= 120 chars) - unless in an annex,
			where only 6+ column tables rotate; the standards family
			(guidelines, model courses) rotates every 5+ column table and
			the named Summary / Taxonomy tables; the rescirc documents
			print no rotated tables. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="is_iala_wide_table">
		<xsl:param name="table"/>
		<xsl:variable name="cols">
			<xsl:choose>
				<xsl:when test="$table/mn:colgroup">
					<xsl:value-of select="count($table/mn:colgroup/mn:col)"/>
				</xsl:when>
				<xsl:otherwise>
					<!-- widest of the header row and the body rows -->
					<xsl:variable name="row_counts_">
						<r><xsl:value-of select="count($table/mn:thead/mn:tr[1]/*)"/></r>
						<xsl:for-each select="$table/mn:tbody/mn:tr">
							<r><xsl:value-of select="count(mn:th | mn:td)"/></r>
						</xsl:for-each>
					</xsl:variable>
					<xsl:for-each select="xalan:nodeset($row_counts_)/r">
						<xsl:sort select="." data-type="number" order="descending"/>
						<xsl:if test="position() = 1">
							<xsl:value-of select="."/>
						</xsl:if>
					</xsl:for-each>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:variable name="long_cells" select="count($table/mn:tbody//mn:td[string-length(normalize-space()) &gt;= 120] | $table/mn:tbody//mn:th[string-length(normalize-space()) &gt;= 120])"/>
		<xsl:variable name="name" select="normalize-space($table/mn:fmt-name)"/>
		<xsl:choose>
			<!-- rescirc documents and standards print no rotated tables -->
			<xsl:when test="$iala_is_rescirc or $iala_is_standard"/>
			<!-- reports and manuals: the published report/manual form -->
			<xsl:when test="$iala_is_report or $iala_is_manual">
				<xsl:if test="$cols &gt;= 10       or contains($name, 'Taxonomy') or contains($name, 'Competence Table')       or ($cols &gt;= 4 and $long_cells &gt;= 2 and (not($table/ancestor::mn:annex) or $cols &gt;= 6))">
					<xsl:text>true</xsl:text>
				</xsl:if>
			</xsl:when>
			<!-- the guide family (guidelines, model courses): the published
					guideline/model-course form. Recommendations were verified
					without rotation (the stdrec brand-era layout keeps every
					table portrait), and every other doctype defaults to none. -->
			<xsl:when test="$iala_guide_family">
				<xsl:if test="$cols &gt;= 5 or contains($name, 'Summary of') or contains($name, 'Taxonomy')">
					<xsl:text>true</xsl:text>
				</xsl:if>
			</xsl:when>
		</xsl:choose>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:table[not(ancestor::mn:table)][not(ancestor::mn:clause[@type = 'revision'])]" mode="update_xml_step1" priority="1">
		<xsl:variable name="wide">
			<xsl:call-template name="is_iala_wide_table">
				<xsl:with-param name="table" select="."/>
			</xsl:call-template>
		</xsl:variable>
		<!-- when the table opens its annex, the annex-level template
				below has already rotated the page before the title -->
		<xsl:variable name="skip_leading_break" select="parent::mn:annex and not(preceding-sibling::*[not(self::mn:fmt-title | self::mn:title | self::mn:fmt-xref-label | self::mn:variant-title)])"/>
		<xsl:if test="normalize-space($wide) = 'true' and not($skip_leading_break)">
			<mn:pagebreak from_source_xml="true" orientation="landscape"/>
		</xsl:if>
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:if test="normalize-space($wide) = 'true'">
				<xsl:attribute name="landscape">true</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</xsl:copy>
		<xsl:variable name="next_tbl" select="following-sibling::mn:table[1]"/>
		<xsl:variable name="next_wide">
			<xsl:if test="$next_tbl">
				<xsl:call-template name="is_iala_wide_table">
					<xsl:with-param name="table" select="$next_tbl"/>
				</xsl:call-template>
			</xsl:if>
		</xsl:variable>
		<!-- published layout keeps legend paragraphs and small companion
				tables of a table run on the same landscape spread -->
		<xsl:variable name="next_wide_id" select="generate-id($next_tbl)"/>
		<xsl:variable name="between" select="following-sibling::*[generate-id(following-sibling::mn:table[1]) = $next_wide_id]"/>
		<xsl:variable name="keep_landscape_run" select="normalize-space($next_wide) = 'true' and not($between[not(self::mn:p or self::mn:note)])"/>
		<xsl:if test="normalize-space($wide) = 'true' and not($keep_landscape_run)">
			<mn:pagebreak from_source_xml="true" orientation="portrait"/>
		</xsl:if>
	</xsl:template>
	<!-- Annexes that open with a wide table start on the landscape
			page itself (title and table share it, as published). -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex" mode="update_xml_step1" priority="1">
		<xsl:variable name="first_tbl" select="mn:table[not(preceding-sibling::*[not(self::mn:fmt-title | self::mn:title | self::mn:fmt-xref-label | self::mn:variant-title)])][1]"/>
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:if test="$first_tbl">
				<xsl:variable name="wide">
					<xsl:call-template name="is_iala_wide_table">
						<xsl:with-param name="table" select="$first_tbl"/>
					</xsl:call-template>
				</xsl:variable>
				<xsl:if test="normalize-space($wide) = 'true'">
					<!-- the break rides inside the annex: the annex title shares
						the first landscape page with the table, as published -->
					<mn:pagebreak from_source_xml="true" orientation="landscape"/>
				</xsl:if>
			</xsl:if>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>


	<!-- the published guide-family documents caption the named figures
			only; the auto-numbered figures (Annex C reference images) print
			no caption -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:figure/mn:fmt-name[$iala_guide_family and not(mn:semx[@element = 'name' or @element = 'title'])]" mode="update_xml_step1" priority="5">
		<!-- no caption, as published -->
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:figure/mn:fmt-name/mn:span[@class = 'fmt-caption-delim']" mode="update_xml_step1" priority="4">
		<padding value="5mm"/>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:table/mn:fmt-name/mn:span[@class = 'fmt-caption-delim']" mode="update_xml_step1" priority="4">
		<padding value="5mm"/>
	</xsl:template>
	
	<!-- omit tab after section number for Annex Contents -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:clause[@type = 'annex-contents']/mn:fmt-title/mn:span[@class = 'fmt-caption-delim'][$iala_is_recommendation]" mode="update_xml_step1" priority="4"/>
	
	
	
	<!-- li/fmt-name -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:ol/mn:li/mn:fmt-name" priority="2" mode="update_xml_step1">
		<!-- rescirc lists take the computed position label (see mn:ol/mn:li) -->
		<xsl:if test="not($iala_is_rescirc)">
		<xsl:variable name="label_" select="normalize-space()"/>
		<xsl:variable name="label_last_char" select="substring($label_, string-length($label_), 1)"/>
		<!-- label without . or ) at the end -->
		<xsl:variable name="label">
			<xsl:choose>
				<xsl:when test="$label_last_char = '.' or $label_last_char = ')'">
					<xsl:value-of select="substring($label_, 1, string-length($label_) - 1)"/>
				</xsl:when>
				<xsl:otherwise>
					<xsl:value-of select="$label_"/>
				</xsl:otherwise>
			</xsl:choose>
		</xsl:variable>
		<xsl:attribute name="label"><xsl:value-of select="$label"/></xsl:attribute>
		<xsl:attribute name="full">true</xsl:attribute>
			</xsl:if>
	</xsl:template>
	
	<!-- ============================================================ -->
	<!-- ============================================================ -->

	

	<!-- ============================================================ -->
	<!-- Top-level lists and tables in clause-less documents          -->
	<!-- (resolutions, circular letters)                              -->
	<!-- ============================================================ -->
	<!-- The base wildcards also hijack top-level mn:p elements: the
	     clause-less paragraphs render through sections_node without any
	     paragraph styling (no p-style attributes, no refine_p-style). The
	     legacy and A1x assembly resolutions print their recitals with the
	     published leading and paragraph gap, so route those paragraphs
	     through the real paragraph template inside the same Sect wrapper. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="/*/mn:sections/mn:p[$iala_rescirc_legacy or $iala_rescirc_a1x] |    mn:sections/mn:page_sequence/mn:p[$iala_rescirc_legacy or $iala_rescirc_a1x]" priority="3">
		<fo:block role="Sect">
			<xsl:call-template name="addTagElementT"/>
			<xsl:call-template name="paragraph"/>
		</fo:block>
	</xsl:template>

	<!-- ============================================================ -->
	<!-- Top-level lists and tables in clause-less documents (lists)  -->
	<!-- ============================================================ -->
	<!-- The base XSL's top-level wildcards (sections_node
	     match="/*/mn:sections/*", and match="mn:sections/mn:page_sequence/*[not(@top-level)]",
	     both priority 2) hijack top-level mn:ol / mn:ul / mn:table elements in
	     documents that carry no clauses (the FO pre-processing wraps each
	     sections child in a mn:page_sequence). Their children (fo:list-item,
	     fo:table-header) end up bare inside a fo:block, which FOP rejects
	     as a fatal validation error and the whole compile dies. Give them
	     priority-3 templates that render through the proper list / table
	     templates, wrapped in the same Sect block the wildcard would give.
	     Gated to the rescirc doctypes: the other families were verified
	     with the base wildcard rendering. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="/*/mn:sections/mn:ol[$iala_is_rescirc] | /*/mn:sections/mn:ul[$iala_is_rescirc] |    /*/mn:sections/mn:page_sequence/mn:ol[$iala_is_rescirc] | /*/mn:sections/mn:page_sequence/mn:ul[$iala_is_rescirc]" priority="3">
		<fo:block role="Sect">
			<xsl:call-template name="setId"/>
			<xsl:call-template name="addTagElementT"/>
			<fo:block role="SKIP">
				<xsl:apply-templates select="." mode="list"/>
			</fo:block>
		</fo:block>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="/*/mn:sections/mn:table[$iala_is_rescirc] |    /*/mn:sections/mn:page_sequence/mn:table[$iala_is_rescirc]" priority="3">
		<!-- no setId here: the rendered fo:table keeps the element's id,
		     and a duplicate on the wrapper breaks FOP -->
		<fo:block role="Sect">
			<xsl:call-template name="addTagElementT"/>
			<xsl:call-template name="table"/>
		</fo:block>
	</xsl:template>

	<!-- ============================================================ -->
	<!-- Resolutions + circular letters: letterhead on page 1         -->
	<!-- ============================================================ -->
	<!-- The published PDFs open the letterhead block at the top of the
	     FIRST body page and flow the document content right below it on
	     the same page (no cover page-sequence, no Contents, no Foreword).
	     The first sections element carries the letterhead ahead of its
	     normal rendering. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="/*/mn:sections/mn:page_sequence/*[1][$iala_is_rescirc]" priority="4">
		<xsl:call-template name="rescirc_letterhead"/>
		<xsl:choose>
			<xsl:when test="self::mn:ol or self::mn:ul">
				<fo:block role="Sect">
					<xsl:call-template name="setId"/>
					<xsl:call-template name="addTagElementT"/>
					<fo:block role="SKIP">
						<xsl:apply-templates select="." mode="list"/>
					</fo:block>
				</fo:block>
			</xsl:when>
			<xsl:when test="self::mn:table">
				<!-- no setId: the fo:table keeps the element's id -->
				<fo:block role="Sect">
					<xsl:call-template name="addTagElementT"/>
					<xsl:call-template name="table"/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<xsl:call-template name="sections_node"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<!-- date as printed: 08 January 2025 (or January 2025 when the
	     bibdata date carries no day) -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="rescirc_date">
		<xsl:if test="$iala_docdate != ''">
			<xsl:if test="substring($iala_docdate, 9, 2) != ''">
				<xsl:value-of select="substring($iala_docdate, 9, 2)"/>
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:call-template name="getMonthByNum">
				<xsl:with-param name="num" select="substring($iala_docdate, 6, 2)"/>
			</xsl:call-template>
			<xsl:text> </xsl:text>
			<xsl:value-of select="substring($iala_docdate, 1, 4)"/>
		</xsl:if>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="rescirc_adopted_date">
		<xsl:if test="$iala_adopted_date != ''">
			<xsl:if test="substring($iala_adopted_date, 9, 2) != ''">
				<xsl:value-of select="substring($iala_adopted_date, 9, 2)"/>
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:call-template name="getMonthByNum">
				<xsl:with-param name="num" select="substring($iala_adopted_date, 6, 2)"/>
			</xsl:call-template>
			<xsl:text> </xsl:text>
			<xsl:value-of select="substring($iala_adopted_date, 1, 4)"/>
		</xsl:if>
	</xsl:template>

	<!-- language as printed: Original: English -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="rescirc_lang_name">
		<xsl:choose>
			<xsl:when test="$iala_lang = 'en'">English</xsl:when>
			<xsl:when test="$iala_lang = 'fr'">French</xsl:when>
			<xsl:when test="$iala_lang = 'es'">Spanish</xsl:when>
			<xsl:otherwise>
				<xsl:value-of select="concat(translate(substring($iala_lang, 1, 1), 'abcdefghijklmnopqrstuvwxyz', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'), substring($iala_lang, 2))"/>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="rescirc_letterhead">
		<xsl:choose>
			<xsl:when test="$iala_is_letter">
				<!-- Circular letter: the letterhead logo rides the page-first
				     header region (see insertHeader); the flow opens with the
				     letter number (bold, right-aligned) and the date, as
				     printed -->
				<fo:block-container margin-left="114mm" role="SKIP">
					<fo:block-container margin-left="0mm" role="SKIP" text-align="center">
						<fo:block font-weight="bold" margin-top="6.5mm">
							<xsl:text>Circular Letter </xsl:text>
							<xsl:value-of select="$iala_docidentifier"/>
						</fo:block>
						<fo:block margin-top="4mm" margin-right="-2mm">
							<xsl:call-template name="rescirc_date"/>
						</fo:block>
					</fo:block-container>
				</fo:block-container>
				
				<fo:block font-size="0pt" margin-bottom="10mm"> </fo:block>
			</xsl:when>
			<xsl:when test="starts-with($iala_docidentifier, 'GA')">
				<!-- GA resolutions: docidentifier top left, language top
				     right, centered logo, assembly / document block, rule,
				     centered resolution line and title -->

				<!-- Example: GA01/Res.12 -->
				<fo:block font-size="11pt"><xsl:value-of select="$iala_docid_slash"/></fo:block>
				<!-- Example: EN -->
				<fo:block text-align="right" font-size="14pt" color="{$color_primary_resolution}" text-transform="uppercase"><xsl:value-of select="$iala_lang"/></fo:block>
				
				<fo:block text-align="center" margin-top="0mm">
					<fo:instream-foreign-object content-width="28.5mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
						<xsl:copy-of select="$IALA-Logo-full"/>
					</fo:instream-foreign-object>
				</fo:block>
				<!-- horizontal rule -->
				<fo:block margin-top="2mm" margin-bottom="3mm">
					<fo:leader leader-pattern="rule" leader-length="100%" color="{$color_corporate_blue}" rule-thickness="0.75pt"/>
				</fo:block>
				<xsl:variable name="color_header">rgb(36, 64, 97)</xsl:variable>
				<fo:table table-layout="fixed" width="100%" role="SKIP" font-size="12pt" line-height="1.23" color="{$color_header}">
					<fo:table-column column-width="50%"/>
					<fo:table-column column-width="50%"/>
					<fo:table-body role="SKIP">
						<fo:table-row role="SKIP">
							<fo:table-cell role="SKIP" padding-left="1mm">
								<fo:block><xsl:value-of select="$iala_ga_ordinal"/><fo:inline vertical-align="top" font-size="67%"><xsl:value-of select="$iala_ga_ordinal_suffix"/></fo:inline> General Assembly</fo:block>
								<fo:block>International Organization</fo:block>
								<fo:block>for Marine Aids to Navigation</fo:block>
							</fo:table-cell>
							<fo:table-cell role="SKIP" text-align="right" padding-right="1mm">
								<fo:block><xsl:value-of select="$iala_docid_slash"/></fo:block>
								<fo:block><xsl:call-template name="rescirc_date"/></fo:block>
								<fo:block>Original: <xsl:call-template name="rescirc_lang_name"/></fo:block>
							</fo:table-cell>
						</fo:table-row>
					</fo:table-body>
				</fo:table>
				
				<fo:block text-align="center" font-weight="bold" font-size="12pt" margin-top="15mm" color="{$color_header}" role="SKIP">
					<fo:block margin-bottom="12pt">
						<xsl:text>Resolution </xsl:text>
						<xsl:value-of select="$iala_docidentifier"/>
					</fo:block>
					<fo:block>
						<xsl:text>Adopted on </xsl:text>
						<xsl:call-template name="rescirc_adopted_date"/>
						<xsl:variable name="adopted_comment" select="normalize-space(/mn:metanorma/mn:metanorma-extension/mn:presentation-metadata/mn:adopted-comment)"/>
						<xsl:if test="$adopted_comment != ''">
							<xsl:value-of select="concat(' (', $adopted_comment, ')')"/>
						</xsl:if>
					</fo:block>
				</fo:block>
				<fo:block text-align="center" font-weight="bold" font-size="12pt" margin-top="12pt" margin-bottom="7mm" text-transform="uppercase" color="rgb(0, 112, 192)">
					<xsl:value-of select="$iala_title_en"/>
				</fo:block>
			</xsl:when>
			<xsl:otherwise>
				<xsl:choose>
					<xsl:when test="number($iala_year) &lt; 2016">
						<!-- Legacy assembly resolutions (A12 era): logo left,
						     association name block right, resolution and
						     adoption lines, then the title. FOP collapses a
						     leading table margin, so the printed offset rides
						     a spacer block -->
						<fo:block-container margin-right="-10mm">
							<fo:block-container margin-right="0mm">
								<fo:table table-layout="fixed" width="100%" role="SKIP">
									<fo:table-column column-width="proportional-column-width(72)"/>
									<fo:table-column column-width="proportional-column-width(90)"/>
									<fo:table-body role="SKIP">
										<fo:table-row role="SKIP">
											<fo:table-cell role="SKIP">
												<fo:block text-align="left">
													<fo:external-graphic src="{translate(normalize-space($IALA-AISM-Logo),' ', '')}" content-width="25mm" fox:placement="Block" fox:alt-text="IALA AISM Logo"/>
												</fo:block>
											</fo:table-cell>
											<fo:table-cell role="SKIP" color="{$color_primary_resolution}" font-size="11pt">
												<fo:block text-align="justify" text-align-last="justify" font-family="Century Gothic" font-size="10pt" margin-top="1mm">
													<fo:inline font-weight="bold" font-size="11pt">IALA — AISM</fo:inline><xsl:text> (International Association of Marine</xsl:text>
													<xsl:value-of select="$linebreak"/>
													<xsl:text>Aids to Navigation and Lighthouse Authorities</xsl:text>
													<xsl:value-of select="$linebreak"/>
													<fo:inline font-style="italic">Association Internationale de Signalisation Maritime</fo:inline><xsl:text>)</xsl:text>
												</fo:block>
											</fo:table-cell>
										</fo:table-row>
									</fo:table-body>
								</fo:table>
							</fo:block-container>
						</fo:block-container>
						
						
						<fo:block text-align="right" margin-top="5.5mm" font-size="12pt" role="SKIP">
							<fo:block font-weight="bold">
								<xsl:text>IALA General Assembly </xsl:text>
								<fo:inline font-size="14pt">
									<xsl:text>Resolution </xsl:text>
								<!-- the A12-era print sets the session-less resolution
										 index: A12-01 prints as A.01 -->
									<xsl:value-of select="concat(substring($iala_docidentifier, 1, 1), '.', substring-after($iala_docidentifier, '-'))"/>
								</fo:inline>
							</fo:block>
							<fo:block>
								<xsl:text>Adopted on </xsl:text>
								<xsl:call-template name="rescirc_adopted_date"/>
							</fo:block>
						</fo:block>
						
						<fo:block font-weight="bold" font-size="12pt" text-transform="uppercase" color="black" margin-top="14mm" margin-bottom="5mm">
							<xsl:value-of select="$iala_title_en"/>
						</fo:block>
					</xsl:when>
					<xsl:otherwise>
						<!-- A1x assembly resolutions (A13): docidentifier
						     top right, centered logo, then the body -->
						<fo:block text-align="right" font-size="11pt" margin-right="-2mm">
							<xsl:text>Resolution </xsl:text>
							<xsl:value-of select="$iala_docidentifier"/>
						</fo:block>
						<fo:block text-align="center" margin-top="1mm">
							<fo:instream-foreign-object content-width="45mm" fox:alt-text="Image Logo IALA" fox:placement="Block">
								<xsl:copy-of select="$IALA-Logo-full"/>
							</fo:instream-foreign-object>
						</fo:block>
						<fo:block font-size="0pt" margin-bottom="1mm"> </fo:block>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:otherwise>
		</xsl:choose>
	</xsl:template>

	
	
	
	
	
	
	

	<!-- Published table refinements: border arrays from the markup, plus
			the rescirc table widths -->
	
	
	

	<!-- Column widths: the base derives proportional widths from the
			longest word in each column, which starves the leading text
			column of wide tables. On landscape tables give the first
			column double weight, as in the published documents. -->
	

	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="ul_labels_">
		<!-- only styles are using -->
		<!-- labes render from XML -->
		<label level="1" font-size="120%" line-height="100%">•</label><!-- font-size="150%"   line-height="80%"-->
		<label level="2" font-size="120%" line-height="100%">•</label><!-- font-size="150%" line-height="80%" -->
		<label level="3" font-size="80%" line-height="130%">○</label><!-- white circle -->
	</xsl:variable>

	

	<!-- published resolutions and circular letters print the operative
	     lists with the period label ("1."), taken verbatim from the item
	     position (the base would append the parenthesis form) -->
	

	<!-- Published recital lists run a slightly wider item gap (the base
			list-item style is tighter); table cells keep the base zero. The
			resolutions and letters carry their own item rhythm (the legacy
			operative list keeps a full blank line between items; the letter
			bullet lists print set solid), and the final membership list of a
			letter keeps its last two items bound so the printed page break
			inside the list reproduces. -->
	

	<!-- rescirc operative items carry the computed period label on the li,
	     printed verbatim by the base getListItemFormat via @full -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:ol/mn:li" mode="update_xml_step1" priority="3">
		<xsl:copy>
			<xsl:copy-of select="@*[not(name() = 'label' or name() = 'full')]"/>
			<xsl:if test="$iala_is_rescirc">
				<xsl:attribute name="label">
					<xsl:value-of select="concat(string(count(preceding-sibling::mn:li) + 1), '.')"/>
				</xsl:attribute>
				<xsl:attribute name="full">true</xsl:attribute>
			</xsl:if>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>

	<xsl:attribute-set xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="quote-container-style">
		<xsl:attribute name="margin-right">0mm</xsl:attribute>
	</xsl:attribute-set>
	
	

	

	

	

	

	

	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertFooterText_var1">
		<xsl:param name="font-size">9</xsl:param>
		<xsl:param name="link_text-decoration">none</xsl:param>
		<fo:block font-family="Times New Roman" text-align="left" font-size="{$font-size}pt" role="SKIP">
			<fo:block>10, rue des Gaudines – 78100 Saint Germain en Laye, France</fo:block>
			<fo:block>Tél. +33 (0)1 34 51 70 01 – <fo:inline color="{$color_1_footer}" text-decoration="{$link_text-decoration}"><fo:basic-link external-destination="mailto:contact@iala.int" fox:alt-text="contact@iala.int">contact@iala.int</fo:basic-link></fo:inline></fo:block>
			<fo:block color="{$color_1_footer}" text-decoration="{$link_text-decoration}"><fo:basic-link external-destination="http://www.iala.int" fox:alt-text="www.iala.int">www.iala.int</fo:basic-link></fo:block>
			<fo:block font-size="{$font-size + 0.5}pt" color="{$color_2_footer}" margin-top="2mm">
				<xsl:value-of select="/mn:metanorma/mn:bibdata/mn:contributor[mn:role/@type = 'publisher']/mn:organization/mn:name"/>
			</fo:block>
		</fo:block>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertFooterText_var2">
		<fo:block color="rgb(128, 128, 128)" role="SKIP">
			<fo:block>10, rue des Gaudines – 78100 Saint Germain en Laye, France</fo:block>
			<fo:block>Tél. +33 (0)1 34 51 70 01 – <fo:basic-link external-destination="mailto:contact@iala-aism.org" fox:alt-text="contact@iala-aism.org">contact@iala-aism.org</fo:basic-link></fo:block>
		</fo:block>
		<fo:block font-size="9pt" font-weight="bold" color="{$color_corporate_blue}" margin-top="1mm" margin-bottom="1mm">www.iala-aism.org</fo:block>
		<fo:block color="{$color_corporate_blue}" role="SKIP">
			<fo:block>International Association of Marine Aids to Navigation and Lighthouse Authorities</fo:block>
			<fo:block color="{$color_corporate_blue}">Association Internationale de Signalisation Maritime</fo:block>
		</fo:block>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertFooterText_var3">
		<fo:block color="rgb(128, 128, 128)" role="SKIP">
			<fo:block>10, rue des Gaudines – 78100 Saint Germain en Laye, France</fo:block>
			<fo:block>Tél. +33 (0)1 34 51 70 01 – Fax: +33 (0)1 34 51 82 05 – <fo:basic-link external-destination="mailto:contact@iala-aism.org" fox:alt-text="contact@iala-aism.org">contact@iala-aism.org</fo:basic-link></fo:block>
		</fo:block>
		<fo:block font-size="11pt" font-weight="bold" color="{$color_corporate_blue}" margin-top="1mm" margin-bottom="1mm">www.iala-aism.org</fo:block>
		<fo:block font-family="Arial Narrow" color="{$color_corporate_blue}" role="SKIP">
			<fo:block>International Association of Marine Aids to Navigation and Lighthouse Authorities</fo:block>
			<fo:block>Association Internationale de Signalisation Maritime</fo:block>
		</fo:block>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertFooterText_var4">
		<fo:block>IALA-AISM</fo:block>
		<fo:block>10, rue des Gaudines – 78100 Saint-Germain-en-Laye – France</fo:block>
		<fo:block>Tel.: +33 1 34 51 70 01 – Fax: +33 1 34 51 82 05</fo:block>
		<fo:block>e-mail: contact@iala-aism.org – web: www.iala-aism.org</fo:block>
	</xsl:template>
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="insertFooterText_var5">
		<fo:block font-size="0pt" margin-bottom="22mm">
			<fo:external-graphic src="{translate(normalize-space($IALA-AISM-Logo),' ', '')}" content-width="25mm" fox:placement="Block" fox:alt-text="IALA AISM Logo"/>
		</fo:block>
		<fo:block>20ter, rue Schnapper, 78100</fo:block>
		<fo:block>Saint Germain en Laye, France</fo:block>
		<fo:block>Telephone +33 1 34 51 70 01 Telefax +33 1 34 51 82 05</fo:block>
		<fo:block>E-mail - <fo:basic-link color="blue" text-decoration="underline" external-destination="mailto:iala-aism@wanadoo.fr" fox:alt-text="iala-aism@wanadoo.fr">iala-aism@wanadoo.fr</fo:basic-link>     Internet -  <fo:basic-link color="blue" text-decoration="underline" external-destination="http://iala-aism.org" fox:alt-text="http://iala-aism.org">http://iala-aism.org</fo:basic-link></fo:block>
	</xsl:template>
	
	<!-- Reports and manuals carry the printed caption numbers inside the
			titles themselves ("Table 3 – Gap Analysis...", "Table 6 – System
			Description Table"); the generated autonum label and its dash
			delimiter are dropped so the captions print verbatim. The manual's
			annex subsection headings do the same (the printed "E3 AIS Today"
			carries its number in the title; the body clauses keep theirs). -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="    mn:table/mn:fmt-name/mn:span[@class = 'fmt-caption-delim'][$iala_is_report or $iala_is_manual] |    mn:figure/mn:fmt-name/mn:span[@class = 'fmt-caption-delim'][$iala_is_report or $iala_is_manual] |    mn:annex//mn:clause/mn:fmt-title//mn:span[@class = 'fmt-autonum-delim'][1][$iala_is_manual]" mode="update_xml_step1" priority="3"/>


	<!-- Manuals print annex headings on one line, "ANNEX A – System
			Description" (the caption-delim break becomes an en dash and
			the Annex label uppercases), and the printed Contents carries
			no annex entries at all. -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex/mn:fmt-title/mn:span[@class = 'fmt-caption-delim'][mn:br][$iala_is_manual]" mode="update_xml_step1" priority="4">
		<span class="fmt-caption-delim"> – </span>
	</xsl:template>
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex/mn:fmt-title/mn:span[@class = 'fmt-caption-label']//mn:span[@class = 'fmt-element-name'][normalize-space() = 'Annex'][$iala_is_manual]" mode="update_xml_step1" priority="4">
		<span class="fmt-element-name">ANNEX</span>
	</xsl:template>

	<!-- omit line break for Annex title -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex/mn:fmt-title/mn:span[@class = 'fmt-caption-delim']/mn:br[$iala_guide_family or $iala_is_recommendation]" mode="update_xml_step1" priority="4">
		<mn:tab/>
	</xsl:template>
	
	<!-- add page break before Appendix -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:appendix" mode="update_xml_step1" priority="4">
		<mn:pagebreak from_source_xml="true"/>
		<xsl:copy>
			<xsl:apply-templates select="@*" mode="update_xml_step1"/>
			<xsl:apply-templates select="node()" mode="update_xml_step1"/>
		</xsl:copy>
	</xsl:template>
	
	<!-- omit A after Annex for General Assembly Resolution -->
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" match="mn:annex/mn:fmt-title/mn:span[@class = 'fmt-caption-label'][$iala_is_resolution and starts-with($iala_docidentifier, 'GA')]" mode="update_xml_step1" priority="5">
		<xsl:value-of select=".//mn:span[@class = 'fmt-element-name']"/>
	</xsl:template>
	
	
	
	
	<xsl:template xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="refine_appendix-title-style"><?extend?>
		<xsl:attribute name="text-align">left</xsl:attribute>
		<xsl:call-template name="refine_annex-title-style"/>
		<xsl:call-template name="refine_title-style"/>
	</xsl:template>

	
	
	


	<!-- List-of sequences per published form:
			- the 2017 manual closes the Contents with a single combined
			  LIST OF TABLES AND FIGURES (tables first, then figures);
			- the 2021 report opens the List of Figures on its own page
			  with the List of Tables continuing below it;
			- every other family keeps the base order (tables, figures). -->
	
	
	<!-- ====================================================================== -->
	<!-- include 'References' / 'Further reading' section into main sections sequence, before Annexes, without new page -->
	<!-- ====================================================================== -->
	
	
	<!-- ====================================================================== -->
	<!-- ====================================================================== -->

	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="IALA-Logo">
		<xsl:copy-of select="//mn:metanorma/mn:bibdata/mn:contributor[mn:role/@type = 'publisher']/mn:organization/mn:logo/mn:image/*[local-name() = 'svg']"/>
	</xsl:variable>

	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="IALA-Logo-full">
		<svg xmlns="http://www.w3.org/2000/svg" width="1556" height="1520" viewBox="0 0 1556 1520">
			<path d="m838.09,607.21c5.44.52,10.89,1.04,16.33,1.57,9.09.88,18.17,2.04,27.29,2.61,15.93.99,31.88,1.85,47.83,2.35,15.14.47,30.3.86,45.43.45,15.78-.43,31.56-1.48,47.28-2.96,20.51-1.92,40.94-4.62,61.21-8.43,8-1.5,16.02-2.86,24.03-4.25.78-.13,1.6-.02,2.4-.02-.36,85.65-41.27,200.04-151.92,271.81-106.28,68.93-243.29,71.22-351.78,5.74-112.73-68.03-164.26-185.59-161.32-291.44,1.8-.33,3.69-.83,5.61-1,9.6-.83,19.2-1.68,28.82-2.31,14.26-.94,28.52-2.12,42.8-2.46,20.31-.48,40.64-.42,60.97-.33,9.97.04,19.96.44,29.92,1.1,15.25,1.02,30.48,2.33,45.7,3.67,10.6.94,21.19,2.01,31.75,3.28,11.21,1.35,22.39,3.01,33.58,4.54,6.74.92,13.48,1.83,21.12,2.87-1.48,1.06-2.25,1.75-3.14,2.22-9.45,4.97-18.41,10.6-26.19,18.06-10.02,9.61-17.11,21.17-23.1,33.5-9.15,18.82-18.11,37.72-27.35,56.49-4.56,9.27-9.79,18.13-17.29,25.47-5.59,5.47-12.02,7.49-19.6,5.69-1.93-.46-3.79-1.2-5.67-1.85-7.69-2.64-15.32-5.47-23.08-7.9-8.59-2.69-17.37-2.07-26.15-.84-12.71,1.78-24.91,5.61-37.19,9.14-3.03.87-6.1,1.61-9.13,2.47-1.27.36-2.58.74-3.7,1.4-1.61.96-1.75,2.92-.43,4.27.46.47,1.07.78,1.63,1.14,10.25,6.5,20.5,13,30.77,19.48,7.62,4.8,15.52,8.93,24.45,10.88,8.24,1.8,16.48,1.74,24.71.35,5.51-.93,10.95-2.34,17.13-3.7-.92,1.86-1.55,3.28-2.29,4.63-7.22,13.26-11.28,27.25-10.14,42.52.5,6.7,2.21,13.08,4.71,19.27.68,1.69,1.47,3.34,2.2,5.01,3.5,8.04,7.96,15.7,9.39,24.59,2.68-.06,3.95-1.7,5.35-3,8.97-8.3,15.19-18.42,19.57-29.74,4.53-11.71,6.84-23.88,8.14-36.34,1.04-9.98.9-19.96.61-29.94-.49-17,5.18-31.98,14.67-45.7,10.57-15.28,24.38-27.15,39.8-37.33,14.07-9.29,29.2-16.45,44.79-22.74,15.11-6.1,29.85-12.94,43.64-21.74,12.47-7.96,23.26-17.75,32.76-29.02.96-1.14,1.95-2.24,3.12-3.58Z" style="fill:#00558c; stroke-width:0px;"/>
			<path d="m948.07,304.56c6.82-18.64,17.22-80.01,15.33-96.36-12.01-2.94-24.2-5.93-36.55-8.96v-13.77h41.05c-3.61-2.02-4.36-4.88-4.4-8.74-.1-11.38-10.27-20.87-22.33-21.27-8.01-.26-15.32,2.42-22.59,5.39-4.9,2.01-9.85,4-14.93,5.47-11.63,3.38-23.02,1.98-34.09-2.56-6.3-2.58-12.64-5.09-18.78-8-8.2-3.89-16.77-5.19-25.73-4.65-17.01,1.02-33.91-.14-50.75-2.51-6.42-.9-12.85-1.65-19.56-2.51,2-2.41,4.8-1.88,7.04-2.28,9.01-1.59,18.09-2.61,27.29-2.54,17.86.14,35.47-1.85,52.81-6.31,12.58-3.23,25.42-4.98,38.44-5.17,7.87-.11,15.49,1.8,23.2,3,4.43.69,8.88,1.22,13.34,1.65,4.13.4,8.29.9,12.43.78,7.3-.21,14.59-1.04,21.89-1.27,13.24-.41,25.83,1.93,36.72,10.11,5.93,4.45,8.89,10.45,7.45,17.86-1.42,7.3-6.3,11.88-13.16,14.41-1.68.62-3.43,1.03-5.29,1.58.33,4.06,3.79,5.06,6.09,7.49h35.92v13.8c-11.8,2.99-23.81,6.03-36.13,9.15-9.83,34.4-14.39,69.83-20.47,105.23,55.66,37.88,96.91,87.68,122.86,149.85,15.57,37.29,23.75,76.26,24.97,117.23-83.23,9.46-166.01,7.49-249.09-4.43.92-1.44,1.58-2.53,2.3-3.58,6.5-9.46,12.98-18.93,19.53-28.36,7.96-11.44,17.87-21,28.54-29.89,5.99-4.99,11.37-10.71,16.98-16.15.94-.92,1.66-2.07,2.44-3.15,4.27-5.91,5.01-12.22,1.81-18.81-1.81-3.72-3.71-7.43-5.93-10.93-3.56-5.62-7.41-11.05-11.15-16.56-.28-.41-.58-.82-.88-1.21-3.41-4.36-3.34-8.56-.16-13.2,8.01-11.65,15.14-23.84,21.93-36.25,11.11-20.3,18.94-41.66,22.21-64.64.91-6.41,2.14-12.77,3.29-19.58-4.36-2.8-8.65-5.56-13.23-8.5-1.84,5.76-3.55,11.29-5.38,16.78-5.6,16.76-12.14,33.11-22.66,47.49-5.7,7.79-11.93,15.18-17.83,22.81-8.96,11.58-18.08,23.05-26.7,34.88-11.23,15.41-16.5,32.76-15.88,51.92.32,9.98-.4,19.94-1.83,29.83-2.31,15.9-8.07,30.13-20.28,41.16-6.22,5.62-13.32,9.93-20.79,13.66-10.04,5.01-10.02,4.87-20.88,3.2-13.63-2.1-27.29-4-40.95-5.84-12.35-1.67-24.71-3.25-37.09-4.65-8.59-.97-17.21-1.65-25.83-2.32-12.59-.99-25.19-1.95-37.8-2.73-6.31-.39-12.65-.44-18.98-.53-14.64-.21-29.3-.75-43.93-.42-16.11.37-32.22,1.39-48.3,2.49-11.27.77-22.53,1.93-33.74,3.34-12.36,1.55-24.67,3.52-36.97,5.45-8.37,1.32-16.69,2.91-25.03,4.36-.62.11-1.26.09-1.91.13,3.29-77.35,44.26-183.38,144.94-251.68,102.97-69.85,241.66-78.38,357.15-10.24Zm-65.71,90.32c-2.16-9.19-7.99-14.58-16.39-17.49-8.45-2.92-16.99-2.66-25.55-.44-8.88,2.3-16.94,6.19-22.81,13.43-9.88,12.19-10.69,25.7-4.79,39.84,1.27,3.04,3.2,5.8,4.91,8.84-22.31,12.35-33.37,30.8-28.92,56.72,2.68,15.58,16.83,29.32,29.24,32.95-1.17-8.8-.93-17.52,1.13-26.2,4.71-19.79,14.9-36.52,28.8-51.06,5.03-5.26,10.75-9.86,16.22-14.82-5.78-8.85-12.25-17.71-14.71-29.16,4.98.39,9.52.74,14.12,1.1.44-1.26.83-2.01.95-2.8.66-4.28,3.07-6.65,7.33-7.62,3.51-.8,6.9-2.15,10.46-3.3Z" style="fill:#00558c; stroke-width:0px;"/>
			<path d="m514.63,1002.37h66.58c46.76,85.85,93.61,171.87,140.52,257.99-3.94.91-61.56,1.07-66.94.24-4.69-8.73-9.49-17.63-14.28-26.55-4.71-8.76-9.4-17.54-14.1-26.31h-156.99c-9.47,17.63-18.96,35.31-28.36,52.82-5.26.88-62.92.71-66.94-.26,46.85-86,93.63-171.89,140.5-257.93Zm33.56,57.86c-18.22,32-48.67,89.22-49.53,93.1h99.45c-16.71-31.16-33.17-61.86-49.92-93.1Z" style="fill:#00558c; stroke-width:0px;"/>
			<path d="m1268.26,1207.75h-156.96c-9.5,17.68-19,35.35-28.55,53.12h-65.92c-.14-.26-.23-.4-.28-.54-.05-.15-.13-.34-.08-.47.24-.62.47-1.24.79-1.82,46.38-85.17,92.76-170.34,139.16-255.55h66.72c46.68,85.7,93.52,171.7,140.38,257.74-3.85,1.16-51.1,1.58-66.73.63-4.67-8.69-9.46-17.59-14.24-26.49-4.78-8.9-9.56-17.81-14.3-26.62Zm-28.29-54.45c-16.74-31.2-33.24-61.95-49.98-93.16-16.93,31.33-33.66,62.08-50.31,93.16h100.29Z" style="fill:#00558c; stroke-width:0px;"/>
			<path d="m833.62,1206.79h167.58c-10.12,18.63-20.27,36.27-30.21,54.12h-197.19c-.31-.31-.45-.42-.54-.55-.09-.13-.2-.28-.22-.43-.08-.99-.18-1.98-.18-2.97,0-84.47.03-168.93.06-253.4,0-.29.29-.58.54-1.05h60.17v204.29Z" style="fill:#00558c; stroke-width:0px;"/>
			<path d="m318.27,1260.84h-60.35v-257.88c3.73-.81,53.48-1.01,60.35-.23v258.11Z" style="fill:#00558c; stroke-width:0px;"/>
		</svg>
	</xsl:variable>
	
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="image-cover-page-bottom-text">
		<xsl:text>data:application/pdf;base64,JVBERi0xLjcNJeLjz9MNCjQgMCBvYmoNPDwvTGluZWFyaXplZCAxL0wgMjA2ODYvTyA2L0Ug
			MTY1OTQvTiAxL1QgMjA0ODcvSCBbIDU1NiAxNTFdPj4NZW5kb2JqDSAgICAgICAgICAgICAg
			ICAgICAgDQp4cmVmDQo0IDEzDQowMDAwMDAwMDE2IDAwMDAwIG4NCjAwMDAwMDA3MDcgMDAw
			MDAgbg0KMDAwMDAwMDg1MCAwMDAwMCBuDQowMDAwMDAxMTQzIDAwMDAwIG4NCjAwMDAwMDEz
			MjMgMDAwMDAgbg0KMDAwMDAwMTg1NCAwMDAwMCBuDQowMDAwMDAyMDI5IDAwMDAwIG4NCjAw
			MDAwMDk3MzYgMDAwMDAgbg0KMDAwMDAwOTk5MyAwMDAwMCBuDQowMDAwMDEwMjMzIDAwMDAw
			IG4NCjAwMDAwMTYxNjMgMDAwMDAgbg0KMDAwMDAxNjQxNCAwMDAwMCBuDQowMDAwMDAwNTU2
			IDAwMDAwIG4NCnRyYWlsZXINCjw8L1NpemUgMTcvUm9vdCA1IDAgUi9JbmZvIDMgMCBSL0lE
			WzxENjU2OTA3REFDNTUyMjQ2QUM2Q0U1NTUwQTAxQUE1OT48QzJFQjExNDkyOEM0RDI0NEJF
			NzMwMzMyMjA5RDJFMTE+XS9QcmV2IDIwNDc3Pj4NCnN0YXJ0eHJlZg0KMA0KJSVFT0YNCiAg
			ICAgICAgICAgICAgICANCjE2IDAgb2JqDTw8L0ZpbHRlci9GbGF0ZURlY29kZS9JIDgxL0xl
			bmd0aCA3Mi9TIDM4Pj5zdHJlYW0NCmjeYmBg4GJgYNrNAAS2DQyogAmIWRg4GpiQxLigmIFh
			PQMv8wZGpxMMfNsYPTjMqpkSGB3AEswMDH5zgDQjEJ8CCDAAQzUIxA0KZW5kc3RyZWFtDWVu
			ZG9iag01IDAgb2JqDTw8L0V4dGVuc2lvbnM8PC9BREJFPDwvQmFzZVZlcnNpb24vMS43L0V4
			dGVuc2lvbkxldmVsIDg+Pj4+L01hcmtJbmZvPDwvTWFya2VkIGZhbHNlPj4vTWV0YWRhdGEg
			MiAwIFIvUGFnZXMgMSAwIFIvVHlwZS9DYXRhbG9nPj4NZW5kb2JqDTYgMCBvYmoNPDwvQ29u
			dGVudHMgOCAwIFIvQ3JvcEJveFsxNDkuMTYxIDM2LjE2NDcgNDMzLjM0NyA2Mi4xOTddL0dy
			b3VwPDwvQ1MvRGV2aWNlUkdCL1MvVHJhbnNwYXJlbmN5L1R5cGUvR3JvdXA+Pi9NZWRpYUJv
			eFswIDAgNTk1LjMyIDg0MS45Ml0vUGFyZW50IDEgMCBSL1Jlc291cmNlczw8L0ZvbnQ8PC9U
			VDAgNyAwIFIvVFQxIDkgMCBSPj4vUHJvY1NldFsvUERGL1RleHRdPj4vUm90YXRlIDAvVGFi
			cy9TL1RyaW1Cb3hbMTQ5LjE2MSAzNi4xNjQ3IDQzMy4zNDcgNjIuMTk3XS9UeXBlL1BhZ2U+
			Pg1lbmRvYmoNNyAwIG9iag08PC9CYXNlRm9udC9CQ0RGRUUrQXZlbmlyIzIwTmV4dCMyMExU
			IzIwUHJvLEJvbGQvRW5jb2RpbmcvV2luQW5zaUVuY29kaW5nL0ZpcnN0Q2hhciAzMi9Gb250
			RGVzY3JpcHRvciAxMSAwIFIvTGFzdENoYXIgMTIyL1N1YnR5cGUvVHJ1ZVR5cGUvVHlwZS9G
			b250L1dpZHRocyAxMiAwIFI+Pg1lbmRvYmoNOCAwIG9iag08PC9GaWx0ZXIvRmxhdGVEZWNv
			ZGUvTGVuZ3RoIDQ2Mj4+c3RyZWFtDQpIieyUUWvbMBDHv8o9WgPLtiTLFpRC3GVbx7K1VGMP
			pRQ1UVyPTko8ddn26Xd2UyeDpC9t34JBks//+/3P4rhk1IZmbqYBjo6SUQhmemtncJlov4Cr
			5OL+JvxZWEg+WDOzLSS6fzszdeNMaLyD4+Pq7QnAeIJLsodV+RD8j23cO+/DU7glpPjkKqec
			QSkyqhi0Fr69AQeV7j5SzjmuuVDQ1gjSKSiqJOg5ZDmjCnDhQoDGAqJTkkPkgiUx7m1nRWJJ
			01RA5DFGlcKTM3dAYoFhCdEXEiMEXaO27rOMwxyOHzH09yGymwJzTySeS0xFXrZWTMg62bSb
			NGc7psKyo076kDXq6c1QymzQ/ITgHzEb/edBaX41g7beRLs619X5/iLIlf4IYw3nz7tnwQpa
			5FsXjUXp7x0Yu+d+evt1ca3t7zCeNQEmZ+i2h5gNRFaklCkQ6UBcrVa0MXeGNi6s4X2rLSEr
			u6Qc3dMCN0UFg0wUNB9+ILlYGNe14ifjaoisi99X5L9+fbbgfKvnq8nLcQ+Cg+AgeA3BEiSn
			pRQ4KzgtShCyoIwDK7sJ+HKTY/dg2JgzSSV7NM8Kmsl95k2IT/VT5q8h2F3+PwEGANqfFXEN
			CmVuZHN0cmVhbQ1lbmRvYmoNOSAwIG9iag08PC9CYXNlRm9udC9CQ0RHRUUrQXZlbmlyIzIw
			TmV4dCMyMExUIzIwUHJvL0VuY29kaW5nL1dpbkFuc2lFbmNvZGluZy9GaXJzdENoYXIgNDYv
			Rm9udERlc2NyaXB0b3IgMTQgMCBSL0xhc3RDaGFyIDExOS9TdWJ0eXBlL1RydWVUeXBlL1R5
			cGUvRm9udC9XaWR0aHMgMTUgMCBSPj4NZW5kb2JqDTEwIDAgb2JqDTw8L0ZpbHRlci9GbGF0
			ZURlY29kZS9MZW5ndGggNzYyMi9MZW5ndGgxIDE1MTc2Pj5zdHJlYW0NCnic7XsLUFtHlmj3
			/UjiL/5ggbniAjIjCwwCY/wBAQILjLGMZUpgmyCQANmAsCRMSMYvdnm9jnEcNj9nx55N8rJ+
			Xi+TZeTESRxXdj67+Yw340mlvK68VF42yTipbDLJjDc1Sc3YcHmn+16BwNjrydarfVW73Vzd
			7tOnz7/7dMsywgihePjgkGXLtuLSv3x6518jhPsB2tUz6BqOTec/QShqGvo3evYFhTRHwisI
			JZ2H/kO9w32DaTOvZyEU/QeE1AV9A2O9XZtDEwglWxBKyer3uNyZuR1awP0SntX9AEgo0gwD
			/Tzo5/UPBu/Ff0g+DP1fIKQpG/D1uI7zjzYhZNgJAnUNuu4dZhPUT8K4DfCFQU/QNXzqjRKE
			1hJ6q4Zcg56PuqrrEDK+ilBCwrAvEJz1ol4Y/yXBH/Z7hrPXWx4HeQXoP46Irmz0hrq/Wf7j
			exLWf4NiNIiU93TLfk3fg1/UzFySUNSU+jzgqhGD5ALz1OclaER9C+MPR01RShEF/4ZAmGJU
			CXNKEUvHOQRaoO+rCwCGEcc9ybyKeKThzRyR7gfym/kl6mUr4B2j4RhSuAMI/c6OhKYw7c1b
			WrZgkP8mo9JKWnxSfZ5B0H2MjLHT/CTRFKifRKcJhFEeUvirs9fQXRZVCTpB3tz78juycD9E
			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
			Ed2FepeUlXiHUN4LcA+lGt4nZb5Dyi47tMiDfrQ4Z4ZpBwBCWgNUd8J/H927Rm+7Lu5sV3lV
			e5R9zr3AimF6S2kctmYP1VGgse+imhAL+5RoIavIR2241D7Rr3hxLeVKahGdu9BzPXSfqQHZ
			/HTvJhwaoD1CrdlHaZBoroGs56UrQkCb6L5H/OyiFvNSOwaB4lpUDPXf4wa3MlpmSdJYumDl
			Tf5XAeMeGOpT2lxAbq8k7WZXcIg8yv+MCP/Oj8XbsAMxTAwTg1gmiUkK8yPl/wIdtdDADQpl
			bmRzdHJlYW0NZW5kb2JqDTExIDAgb2JqDTw8L0FzY2VudCA5NjMvQXZnV2lkdGggNTc0L0Nh
			cEhlaWdodCA3NTgvRGVzY2VudCAtMjQyL0ZsYWdzIDMyL0ZvbnRCQm94Wy0yNzcgLTI0MiAx
			MjEwIDc1OF0vRm9udEZpbGUyIDEwIDAgUi9Gb250TmFtZS9CQ0RGRUUrQXZlbmlyIzIwTmV4
			dCMyMExUIzIwUHJvLEJvbGQvRm9udFdlaWdodCA3MDAvSXRhbGljQW5nbGUgMC9NYXhXaWR0
			aCAxNDg3L1N0ZW1WIDU3L1R5cGUvRm9udERlc2NyaXB0b3IvWEhlaWdodCAyNTA+Pg1lbmRv
			YmoNMTIgMCBvYmoNWzI1MCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAw
			IDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgNzI5IDAgMCAwIDAgMCAwIDAgMzE4IDAgMCAw
			IDk1NSA3OTAgODUxIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCA1NjYgMCAw
			IDY1OCA1OTYgMzY0IDY1OCAwIDI5NiAwIDAgMjk4IDAgNjE2IDYzMiAwIDAgMzk2IDQ3MiAz
			NzIgMCA1NjcgMCAwIDAgNTEyXQ1lbmRvYmoNMTMgMCBvYmoNPDwvRmlsdGVyL0ZsYXRlRGVj
			b2RlL0xlbmd0aCA1ODQ1L0xlbmd0aDEgMTMwNTI+PnN0cmVhbQ0KeJztW3t0E9eZv/OSZFu2
			JD8BYRh5/MD1C1sGBxuw/ARjYoRfKxM30cgaWwJZMpJs4tI0UA5raqDQkL5omqZZTk7KZrvj
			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
			xonnR+HpIqN3s91HRsLAr/QDqjc45r2AZZDIuYmFsIplCHzsBC4Fk34yhv0MERzwX1uIxEoM
			tVh8QwTXIdXi6F1wW6oiiolMkHz6CaeiwatWm6ii4YNbQRBHquDoJbdE+NaBtgCpV0mNC+fa
			B/aLF/GnMA7ZmKVhUtUYYRzHKHAPz8aLdY/EIT1MZBVMY1gomRgk/EoMuLZ8aib9qnaMAdaC
			M65EgaujR7XmgfkRFQXXbA4Vm+Fl5Uci8cTy7Sa1riDiI3H1k4wNLpqjgBpPAHyU4rQcUHUu
			Zs+tViGuKhfEEMuQS62G+JzGkJqPiRSH2EKfSskaicW9VDVinEfg0wf2RbDsU5EOEf3hu2rv
			ghEf8SEUl/W5PCg5mr/GMEKK1RDR04e86opdTr55MiKqFayshphdvBe41brGvop37L/Fs9zB
			uJqdw/fuSGHvBon++CwtXcGxGZFU0LDqz3Ji/DBIztXXYhmKrY3YDqjMK2tySK2yWK0vrMS7
			YVJKdqH+RX3F2cGa98O4RLTG9knFrl/dZf0LMhhEC9+WMd0hGAmQN5lb3b9HyN51YMl1cXdc
			lVUtqfucex6KMX2LRRxDs4/EyJPaF0kkGOGAWi14FQUIhovtEx41i9XEKm6lRHZ+5vrIPlMH
			vgXJ3o0tNAM9TNAcIDpwNdfBW89LVgSPWsm+h/MsEsS8BMcwaKxGZdA+yBpS/78EiuK3xuIX
			pT7xXwLSbp9/QKXZkEIXY3qnGPbjW/1rxti/1zNUB9WJaDqJTkIMnUqnxuzh638A/YNbxA0K
			ZW5kc3RyZWFtDWVuZG9iag0xNCAwIG9iag08PC9Bc2NlbnQgOTYzL0F2Z1dpZHRoIDUyNS9D
			YXBIZWlnaHQgNzU4L0Rlc2NlbnQgLTI0Mi9GbGFncyAzMi9Gb250QkJveFstMjA1IC0yNDIg
			OTc1IDc1OF0vRm9udEZpbGUyIDEzIDAgUi9Gb250TmFtZS9CQ0RHRUUrQXZlbmlyIzIwTmV4
			dCMyMExUIzIwUHJvL0ZvbnRXZWlnaHQgNDAwL0l0YWxpY0FuZ2xlIDAvTWF4V2lkdGggMTE4
			MC9TdGVtViA1Mi9UeXBlL0ZvbnREZXNjcmlwdG9yL1hIZWlnaHQgMjUwPj4NZW5kb2JqDTE1
			IDAgb2JqDVsyNjAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAg
			MCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAg
			MCAwIDUzNCAwIDAgMCAwIDAgMCAwIDI1MCAwIDAgMjUyIDAgNTgxIDAgMCAwIDAgMCAzMTcg
			MCAwIDc0Nl0NZW5kb2JqDTEgMCBvYmoNPDwvQ291bnQgMS9LaWRzWzYgMCBSXS9UeXBlL1Bh
			Z2VzPj4NZW5kb2JqDTIgMCBvYmoNPDwvTGVuZ3RoIDM1NTMvU3VidHlwZS9YTUwvVHlwZS9N
			ZXRhZGF0YT4+c3RyZWFtDQo8P3hwYWNrZXQgYmVnaW49Iu+7vyIgaWQ9Ilc1TTBNcENlaGlI
			enJlU3pOVGN6a2M5ZCI/Pgo8eDp4bXBtZXRhIHhtbG5zOng9ImFkb2JlOm5zOm1ldGEvIiB4
			OnhtcHRrPSJBZG9iZSBYTVAgQ29yZSA1LjYtYzAxNyA5MS4xNjQ0NjQsIDIwMjAvMDYvMTUt
			MTA6MjA6MDUgICAgICAgICI+CiAgIDxyZGY6UkRGIHhtbG5zOnJkZj0iaHR0cDovL3d3dy53
			My5vcmcvMTk5OS8wMi8yMi1yZGYtc3ludGF4LW5zIyI+CiAgICAgIDxyZGY6RGVzY3JpcHRp
			b24gcmRmOmFib3V0PSIiCiAgICAgICAgICAgIHhtbG5zOnhtcD0iaHR0cDovL25zLmFkb2Jl
			LmNvbS94YXAvMS4wLyIKICAgICAgICAgICAgeG1sbnM6ZGM9Imh0dHA6Ly9wdXJsLm9yZy9k
			Yy9lbGVtZW50cy8xLjEvIgogICAgICAgICAgICB4bWxuczp4bXBNTT0iaHR0cDovL25zLmFk
			b2JlLmNvbS94YXAvMS4wL21tLyIKICAgICAgICAgICAgeG1sbnM6cGRmPSJodHRwOi8vbnMu
			YWRvYmUuY29tL3BkZi8xLjMvIj4KICAgICAgICAgPHhtcDpNb2RpZnlEYXRlPjIwMjYtMTIt
			MjhUMDA6MDU6MDQrMDM6MDA8L3htcDpNb2RpZnlEYXRlPgogICAgICAgICA8eG1wOkNyZWF0
			ZURhdGU+MjAyNi0xMi0wOFQxNTo0NDozNSswMzowMDwveG1wOkNyZWF0ZURhdGU+CiAgICAg
			ICAgIDx4bXA6TWV0YWRhdGFEYXRlPjIwMjYtMTItMjhUMDA6MDU6MDQrMDM6MDA8L3htcDpN
			ZXRhZGF0YURhdGU+CiAgICAgICAgIDx4bXA6Q3JlYXRvclRvb2w+TWljcm9zb2Z0wq4gV29y
			ZCBwb3VyIE1pY3Jvc29mdMKgMzY1PC94bXA6Q3JlYXRvclRvb2w+CiAgICAgICAgIDxkYzpm
			b3JtYXQ+YXBwbGljYXRpb24vcGRmPC9kYzpmb3JtYXQ+CiAgICAgICAgIDxkYzp0aXRsZT4K
			ICAgICAgICAgICAgPHJkZjpBbHQ+CiAgICAgICAgICAgICAgIDxyZGY6bGkgeG1sOmxhbmc9
			IngtZGVmYXVsdCIvPgogICAgICAgICAgICA8L3JkZjpBbHQ+CiAgICAgICAgIDwvZGM6dGl0
			bGU+CiAgICAgICAgIDxkYzpkZXNjcmlwdGlvbj4KICAgICAgICAgICAgPHJkZjpBbHQ+CiAg
			ICAgICAgICAgICAgIDxyZGY6bGkgeG1sOmxhbmc9IngtZGVmYXVsdCI+SUFMQTwvcmRmOmxp
			PgogICAgICAgICAgICA8L3JkZjpBbHQ+CiAgICAgICAgIDwvZGM6ZGVzY3JpcHRpb24+CiAg
			ICAgICAgIDxkYzpjcmVhdG9yPgogICAgICAgICAgICA8cmRmOlNlcS8+CiAgICAgICAgIDwv
			ZGM6Y3JlYXRvcj4KICAgICAgICAgPHhtcE1NOkRvY3VtZW50SUQ+dXVpZDowNTg1MTg5MS1j
			YWNiLTQxYmEtOTNmZi01NWRkMWFiNmU5OWE8L3htcE1NOkRvY3VtZW50SUQ+CiAgICAgICAg
			IDx4bXBNTTpJbnN0YW5jZUlEPnV1aWQ6M2IxMWRjYjgtMGVjZi00MmEzLTliOWMtMGI3OWU4
			ODQ0M2Q2PC94bXBNTTpJbnN0YW5jZUlEPgogICAgICAgICA8cGRmOlByb2R1Y2VyPk1pY3Jv
			c29mdMKuIFdvcmQgcG91ciBNaWNyb3NvZnTCoDM2NTwvcGRmOlByb2R1Y2VyPgogICAgICA8
			L3JkZjpEZXNjcmlwdGlvbj4KICAgPC9yZGY6UkRGPgo8L3g6eG1wbWV0YT4KICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAKICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgIAogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg
			ICAgICAgICAgICAgCiAgICAgICAgICAgICAgICAgICAgICAgICAgIAo8P3hwYWNrZXQgZW5k
			PSJ3Ij8+DQplbmRzdHJlYW0NZW5kb2JqDTMgMCBvYmoNPDwvQ3JlYXRpb25EYXRlKEQ6MjAy
			NjEyMDgxNTQ0MzUrMDMnMDAnKS9DcmVhdG9yKE1pY3Jvc29mdK4gV29yZCBwb3VyIE1pY3Jv
			c29mdCAzNjUpL01vZERhdGUoRDoyMDI2MTIyODAwMDUwNCswMycwMCcpL1Byb2R1Y2VyKE1p
			Y3Jvc29mdK4gV29yZCBwb3VyIE1pY3Jvc29mdCAzNjUpL1N1YmplY3QoSUFMQSkvVGl0bGUo
			KT4+DWVuZG9iag14cmVmDQowIDQNCjAwMDAwMDAwMDAgNjU1MzUgZg0KMDAwMDAxNjU5NCAw
			MDAwMCBuDQowMDAwMDE2NjQ1IDAwMDAwIG4NCjAwMDAwMjAyNzUgMDAwMDAgbg0KdHJhaWxl
			cg0KPDwvU2l6ZSA0L0lEWzxENjU2OTA3REFDNTUyMjQ2QUM2Q0U1NTUwQTAxQUE1OT48QzJF
			QjExNDkyOEM0RDI0NEJFNzMwMzMyMjA5RDJFMTE+XT4+DQpzdGFydHhyZWYNCjExNg0KJSVF
			T0YNCg==
			</xsl:text>
	</xsl:variable>
	
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="IALA-AISM-Logo">
		<xsl:text>data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAJQAAADLCAIAAAAHhi2hAAAAAXNSR0IArs4c6QAAAARnQU1B
			AACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAFpGSURBVHhe7Z0FnJTV9/+HkC5FQEkB
			AUFEDFAxMDAAFRVUFLH9KooKgoqiYIGEimIgKhiUotKxPd2z3d1Nd+//PXPWy+MQu4srLL+/
			h/N6Xve5z83zuaeemR10PR6aXyW++JGv/1X2m65C9uteIft1r5D9ulc793i4aqztqxv9SUSV
			+NHP3P8q+01XIft1r5D9ulfIft2rnUd/6qoSa/vq9J6tVeKw8E3/KvtNVyH7da+Q/bpXyH7d
			q531ni1VYm1fXZh7S5U41FP6r7LfdBWyX/cK2a97hezXvdo5zL25Sqztq7M4MqvEVkf6v8p+
			01XIft0rZL/uFbJf92pniyO7SqztqzNa06rEJmvKv8p+01XIft0rZL/uFbJf92pnozWjSqzt
			qwt25laJw+w5/yr7TVch+3WvkP26V8h+3audgx0FVWJtX12IM69KrHfk/qvsN12F7Ne9Qvbr
			XiH7da92DnEWVom1fXVhzszjcrAtLdCSYonM32hMDLKmWiLypN5orx62uHKs7jwf58ImR5Ye
			s2DPXBMaa48pCnNmhNjTWQAzsoZAc7LMfixrx6wMhzky2FqAKckcnmuOyNtgSDB5ckJsaabw
			HIMrS+/M1HOVgq/s173a2cARsWUZ3cg5Ve/MdURvohBiyw5z5ByXtX1PCJ4rvpTVG9zZbFXv
			ymSroY4Mo+dvnf8hg1+oJS3YmEzZ7MwxObO5AhjS5LgwtXdSe7oI0W95irUDVoatkfmAxGlg
			TFN4LkfEGpUPM50XPC8zneJ/HTyTuyDUzrnJM4cXUgg0p4faWEmeH2aKtX1PCN5GU3KIPUPv
			zAqxpW80JXENtWcYXNl6R/VwiCXD5M4PNKYGGFKMzlwDzMqcaEN+mDNro9E7oz26iDUAp9Gd
			47c8xX7DVsgB7MuWzhRGTy7DUl4XFh/M7hxAlQ2EbNk7rBdFb9mve7VzGDFkRKHRnWfy5Oud
			ORsMLC+TGuqPy9q+JzGb6Z7ELY6YYntMcbA1zbsNV3YQhb/3P2UOsWZYPAWh1kyzp8AeWQyW
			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
			</xsl:text>
	</xsl:variable>
	
	<xsl:variable xmlns:pdf="http://xmlgraphics.apache.org/fop/extensions/pdf" xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:barcode="http://barcode4j.krysalis.org/ns" name="Image-Blank-Page-Watermark">
		<xsl:text>data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAyYAAABECAYAAAB04yH+AAAACXBIWXMAAB78AAAe/AERZQie
			AAAIEWlUWHRYTUw6Y29tLmFkb2JlLnhtcAAAAAAAPD94cGFja2V0IGJlZ2luPSLvu78iIGlk
			PSJXNU0wTXBDZWhpSHpyZVN6TlRjemtjOWQiPz4gPHg6eG1wbWV0YSB4bWxuczp4PSJhZG9i
			ZTpuczptZXRhLyIgeDp4bXB0az0iQWRvYmUgWE1QIENvcmUgNi4wLWMwMDIgNzkuMTY0MzYw
			LCAyMDIwLzAyLzEzLTAxOjA3OjIyICAgICAgICAiPiA8cmRmOlJERiB4bWxuczpyZGY9Imh0
			dHA6Ly93d3cudzMub3JnLzE5OTkvMDIvMjItcmRmLXN5bnRheC1ucyMiPiA8cmRmOkRlc2Ny
			aXB0aW9uIHJkZjphYm91dD0iIiB4bWxuczpwZGY9Imh0dHA6Ly9ucy5hZG9iZS5jb20vcGRm
			LzEuMy8iIHhtbG5zOnhtcD0iaHR0cDovL25zLmFkb2JlLmNvbS94YXAvMS4wLyIgeG1sbnM6
			eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0RXZ0PSJo
			dHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VFdmVudCMiIHhtbG5z
			OnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYj
			IiB4bWxuczpkYz0iaHR0cDovL3B1cmwub3JnL2RjL2VsZW1lbnRzLzEuMS8iIHhtbG5zOnBo
			b3Rvc2hvcD0iaHR0cDovL25zLmFkb2JlLmNvbS9waG90b3Nob3AvMS4wLyIgcGRmOlByb2R1
			Y2VyPSJNaWNyb3NvZnTCriBXb3JkIHBvdXIgTWljcm9zb2Z0wqAzNjUiIHhtcDpDcmVhdG9y
			VG9vbD0iTWljcm9zb2Z0wq4gV29yZCBwb3VyIE1pY3Jvc29mdMKgMzY1IiB4bXA6Q3JlYXRl
			RGF0ZT0iMjAyMS0xMS0yNFQxNTo1MzozNSswMTowMCIgeG1wOk1vZGlmeURhdGU9IjIwMjYt
			MTItMThUMTA6MTA6MzQrMDM6MDAiIHhtcDpNZXRhZGF0YURhdGU9IjIwMjYtMTItMThUMTA6
			MTA6MzQrMDM6MDAiIHhtcE1NOkRvY3VtZW50SUQ9ImFkb2JlOmRvY2lkOnBob3Rvc2hvcDph
			YzViMmU1Yy1hMGU1LTgzNGQtYTVhMy03ODgwY2EzMTI3OGIiIHhtcE1NOkluc3RhbmNlSUQ9
			InhtcC5paWQ6ZmIyMjI1NzYtODc1MC0yMTQwLWEzOTktN2IzMThkMWJmMDUyIiB4bXBNTTpP
			cmlnaW5hbERvY3VtZW50SUQ9InV1aWQ6NjQ3QzQ0OUUtNTNFNC00RDFFLTlDNDctNzBEOUIw
			Mzk1MzUzIiBkYzpmb3JtYXQ9ImltYWdlL3BuZyIgcGhvdG9zaG9wOkNvbG9yTW9kZT0iMyI+
			IDx4bXBNTTpIaXN0b3J5PiA8cmRmOlNlcT4gPHJkZjpsaSBzdEV2dDphY3Rpb249InNhdmVk
			IiBzdEV2dDppbnN0YW5jZUlEPSJ4bXAuaWlkOmI0ZmY3YmYwLTM1ZjAtMDk0ZS05NzhmLTc2
			MjgyMTE5ZDU4MyIgc3RFdnQ6d2hlbj0iMjAyNi0xMi0xOFQxMDoxMDozNCswMzowMCIgc3RF
			dnQ6c29mdHdhcmVBZ2VudD0iQWRvYmUgUGhvdG9zaG9wIDIxLjEgKFdpbmRvd3MpIiBzdEV2
			dDpjaGFuZ2VkPSIvIi8+IDxyZGY6bGkgc3RFdnQ6YWN0aW9uPSJkZXJpdmVkIiBzdEV2dDpw
			YXJhbWV0ZXJzPSJjb252ZXJ0ZWQgZnJvbSBhcHBsaWNhdGlvbi92bmQuYWRvYmUucGhvdG9z
			aG9wIHRvIGltYWdlL3BuZyIvPiA8cmRmOmxpIHN0RXZ0OmFjdGlvbj0ic2F2ZWQiIHN0RXZ0
			Omluc3RhbmNlSUQ9InhtcC5paWQ6ZmIyMjI1NzYtODc1MC0yMTQwLWEzOTktN2IzMThkMWJm
			MDUyIiBzdEV2dDp3aGVuPSIyMDI2LTEyLTE4VDEwOjEwOjM0KzAzOjAwIiBzdEV2dDpzb2Z0
			d2FyZUFnZW50PSJBZG9iZSBQaG90b3Nob3AgMjEuMSAoV2luZG93cykiIHN0RXZ0OmNoYW5n
			ZWQ9Ii8iLz4gPC9yZGY6U2VxPiA8L3htcE1NOkhpc3Rvcnk+IDx4bXBNTTpEZXJpdmVkRnJv
			bSBzdFJlZjppbnN0YW5jZUlEPSJ4bXAuaWlkOmI0ZmY3YmYwLTM1ZjAtMDk0ZS05NzhmLTc2
			MjgyMTE5ZDU4MyIgc3RSZWY6ZG9jdW1lbnRJRD0idXVpZDo2NDdDNDQ5RS01M0U0LTREMUUt
			OUM0Ny03MEQ5QjAzOTUzNTMiIHN0UmVmOm9yaWdpbmFsRG9jdW1lbnRJRD0idXVpZDo2NDdD
			NDQ5RS01M0U0LTREMUUtOUM0Ny03MEQ5QjAzOTUzNTMiLz4gPGRjOmNyZWF0b3I+IDxyZGY6
			U2VxPiA8cmRmOmxpPldpbSB2YW4gZGVyIEhlaWpkZW48L3JkZjpsaT4gPC9yZGY6U2VxPiA8
			L2RjOmNyZWF0b3I+IDwvcmRmOkRlc2NyaXB0aW9uPiA8L3JkZjpSREY+IDwveDp4bXBtZXRh
			PiA8P3hwYWNrZXQgZW5kPSJyIj8+a4h9UAAAQ45JREFUeNrtnel248iOhMFFm1097/+c02Vr
			JTk/Whh9DCFJylos2Znn+FT1vWWJzExsASBQdF1neeWVV1555ZVXXnnllVde37lqM7OiKF7p
			maOHzdFVXnnllVdeeeX1KF/iN/siKaexe9GzzOtJ9rTruv8CkxfZIP8pg43Sn7zyyiuvvPLK
			K69b+hJF8MPV/mBfpMCfZfDu3fH97UHv/5vP4kfvaf0im1Qdn7U6/pQiCI2ZHY5/Ng8UCP69
			k4gyC0NeeV0uOypHeeX1XYbZEvcz383XXCV8iHrAl3B/ooWjTYe8lt8v4LQ14o/8lPviMlGL
			L1bI/h3w7u0d371InKWehfqFWXbH97TGn6UEJQ/Z01cITGozW5jZ6vhnLVGcb9TGzNZmtrtj
			cEKkpQqEQZWbKra88vrtDt+Q7DQiO9mI5PXI+1nC8SwTRjk7Oa8dlNCXmIkv0ZrZ3sy28CX8
			nP1+zI+/vzz+fhXcEf/97dE3+SmByfz43svj36tAf+/hi+3vpMfdgdazKH/JWdwzKHmKPa0n
			IkaPWoqWuiL4Y2b/HP9eBr/XHDeqQDBwr8CkhoBGwnk4KrTN8U/LwUleefVAhkUgOy1kZwuA
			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
			AElFTkSuQmCC
			</xsl:text>
	</xsl:variable>
	
</xsl:stylesheet>