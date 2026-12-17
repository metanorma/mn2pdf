<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">
  <xsl:param name="add_math_as_attachment">true</xsl:param>
  <xsl:attribute-set name="mathml-style">
    <?extend?>
    <xsl:attribute name="role">Formula</xsl:attribute>
  </xsl:attribute-set>
</xsl:stylesheet>
