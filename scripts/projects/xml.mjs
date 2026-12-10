export default [
['Book catalog document', 'Create a well-formed catalog with stable identifiers, explicit language information and correctly escaped text. Keep repeated book records under one root element.', `<?xml version="1.0" encoding="UTF-8"?>
<catalog xml:lang="en">
  <book id="bk-001">
    <title>Programming &amp; Practice</title>
    <author>Ada</author>
    <price currency="USD">24.50</price>
    <tags><tag>programming</tag><tag>exercises</tag></tags>
  </book>
  <book id="bk-002">
    <title>Data Systems</title>
    <author>Grace</author>
    <price currency="USD">31.00</price>
    <tags><tag>databases</tag></tags>
  </book>
</catalog>`, ['encoding="UTF-8"', '<catalog xml:lang="en">', '<book id="bk-001">', 'Programming &amp; Practice', '<price currency="USD">']],
['Namespaced project feed', 'Use separate namespaces for feed structure and project metadata. Namespace prefixes are aliases; the URI determines the element identity. A default namespace applies to elements, not to unprefixed attributes.', `<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="urn:learning:feed" xmlns:project="urn:learning:project" xml:lang="en">
  <title>Developer projects</title>
  <updated>2026-01-01T12:00:00Z</updated>
  <entry id="task-board">
    <title>Task board</title>
    <project:language>JavaScript</project:language>
    <project:status>complete</project:status>
    <project:repository href="https://example.test/projects/task-board"/>
  </entry>
</feed>`, ['xmlns="urn:learning:feed"', 'xmlns:project="urn:learning:project"', '<updated>2026-01-01T12:00:00Z', '<project:language>', '<project:repository href=']],
['Invoice schema with constraints', 'Define an XSD invoice format with required identifiers, positive quantities and decimal unit prices. A sequence defines element order while attributes attach identifiers to records.', `<?xml version="1.0" encoding="UTF-8"?>
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" elementFormDefault="qualified">
  <xs:element name="invoice">
    <xs:complexType>
      <xs:sequence>
        <xs:element name="customer" type="xs:string"/>
        <xs:element name="line" minOccurs="1" maxOccurs="unbounded">
          <xs:complexType>
            <xs:sequence>
              <xs:element name="description" type="xs:string"/>
              <xs:element name="quantity" type="xs:positiveInteger"/>
              <xs:element name="unitPrice" type="xs:decimal"/>
            </xs:sequence>
            <xs:attribute name="sku" type="xs:string" use="required"/>
          </xs:complexType>
        </xs:element>
      </xs:sequence>
      <xs:attribute name="id" type="xs:ID" use="required"/>
    </xs:complexType>
  </xs:element>
</xs:schema>`, ['xmlns:xs="http://www.w3.org/2001/XMLSchema"', '<xs:sequence>', 'minOccurs="1" maxOccurs="unbounded"', 'type="xs:positiveInteger"', 'type="xs:ID" use="required"']],
['XPath report as an XSLT program', 'Use XPath to select completed tasks, count them, and sum their estimates. Place the XPath expressions inside a complete XSLT stylesheet that produces a text report.', `<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="text" encoding="UTF-8"/>
  <xsl:template match="/">
    <xsl:text>Completed tasks: </xsl:text>
    <xsl:value-of select="count(/project/tasks/task[@done='true'])"/>
    <xsl:text>&#10;Completed hours: </xsl:text>
    <xsl:value-of select="sum(/project/tasks/task[@done='true']/@hours)"/>
    <xsl:text>&#10;</xsl:text>
    <xsl:for-each select="/project/tasks/task[@done='true']">
      <xsl:value-of select="title"/><xsl:text>&#10;</xsl:text>
    </xsl:for-each>
  </xsl:template>
</xsl:stylesheet>`, ['<xsl:output method="text"', '<xsl:template match="/">', "count(/project/tasks/task[@done='true'])", "sum(/project/tasks/task[@done='true']/@hours)", '<xsl:for-each select=']],
['Catalog to HTML transformation', 'Render an XML catalog through XSLT. Use value-of for text rather than unescaped markup, sort titles explicitly, and output a table with semantic headers.', `<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="html" encoding="UTF-8"/>
  <xsl:template match="/catalog">
    <html lang="en"><head><title>Book catalog</title></head><body>
      <main><h1>Book catalog</h1><table><caption>Available books</caption>
        <thead><tr><th scope="col">Title</th><th scope="col">Price</th></tr></thead>
        <tbody><xsl:for-each select="book"><xsl:sort select="title"/>
          <tr><td><xsl:value-of select="title"/></td><td><xsl:value-of select="format-number(price, '0.00')"/></td></tr>
        </xsl:for-each></tbody>
      </table></main>
    </body></html>
  </xsl:template>
</xsl:stylesheet>`, ['<xsl:output method="html"', 'match="/catalog"', '<caption>Available books</caption>', '<xsl:sort select="title"/>', "format-number(price, '0.00')"]],
['RSS publication feed', 'Build an RSS 2.0 channel with stable GUIDs, absolute links and correctly escaped descriptions. Keep channel metadata separate from item metadata.', `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <title>Learning journal</title>
    <link>https://journal.example.test/</link>
    <description>Notes on programming and practice</description>
    <language>en</language>
    <item>
      <title>Build a task planner</title>
      <link>https://journal.example.test/task-planner</link>
      <guid isPermaLink="false">post-task-planner-1</guid>
      <pubDate>Thu, 01 Jan 2026 12:00:00 GMT</pubDate>
      <description>Learn state, validation &amp; persistence.</description>
    </item>
  </channel>
</rss>`, ['<rss version="2.0">', '<channel>', '<language>en</language>', '<guid isPermaLink="false">', 'validation &amp; persistence']],
['Environment configuration schema', 'Design a configuration schema that limits ports, enumerates environments and requires an HTTPS endpoint. Constraints make invalid configuration fail during validation rather than during a live request.', `<?xml version="1.0" encoding="UTF-8"?>
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:simpleType name="Port"><xs:restriction base="xs:integer"><xs:minInclusive value="1"/><xs:maxInclusive value="65535"/></xs:restriction></xs:simpleType>
  <xs:simpleType name="Environment"><xs:restriction base="xs:string"><xs:enumeration value="development"/><xs:enumeration value="production"/></xs:restriction></xs:simpleType>
  <xs:simpleType name="HttpsUrl"><xs:restriction base="xs:anyURI"><xs:pattern value="https://.+"/></xs:restriction></xs:simpleType>
  <xs:element name="config"><xs:complexType><xs:sequence>
    <xs:element name="port" type="Port"/>
    <xs:element name="environment" type="Environment"/>
    <xs:element name="endpoint" type="HttpsUrl"/>
  </xs:sequence></xs:complexType></xs:element>
</xs:schema>`, ['<xs:minInclusive value="1"/>', '<xs:maxInclusive value="65535"/>', '<xs:enumeration value="production"/>', '<xs:pattern value="https://.+"/>', '<xs:element name="endpoint" type="HttpsUrl"/>']],
['Versioned document converter', 'Use XSLT to transform an older task format into a new namespaced format. Copy identifier attributes deliberately and map numeric status flags into explicit state names.', `<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:v2="urn:tasks:v2">
  <xsl:output method="xml" indent="yes" encoding="UTF-8"/>
  <xsl:template match="/tasks">
    <v2:tasks version="2"><xsl:apply-templates select="task"/></v2:tasks>
  </xsl:template>
  <xsl:template match="task">
    <v2:task><xsl:attribute name="id"><xsl:value-of select="@id"/></xsl:attribute>
      <v2:title><xsl:value-of select="name"/></v2:title>
      <v2:state><xsl:choose><xsl:when test="@done='1'">done</xsl:when><xsl:otherwise>open</xsl:otherwise></xsl:choose></v2:state>
    </v2:task>
  </xsl:template>
</xsl:stylesheet>`, ['xmlns:v2="urn:tasks:v2"', '<xsl:apply-templates select="task"/>', '<xsl:attribute name="id">', '<v2:title>', '<xsl:when test="@done=\'1\'">']],
['Cross-reference validation schema', 'Use xs:key and xs:keyref to require unique user identifiers and valid task owners. Referential constraints prevent a well-formed document from silently pointing at a missing user.', `<?xml version="1.0" encoding="UTF-8"?>
<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <xs:element name="project"><xs:complexType><xs:sequence>
    <xs:element name="users"><xs:complexType><xs:sequence><xs:element name="user" maxOccurs="unbounded"><xs:complexType><xs:attribute name="id" type="xs:string" use="required"/></xs:complexType></xs:element></xs:sequence></xs:complexType></xs:element>
    <xs:element name="tasks"><xs:complexType><xs:sequence><xs:element name="task" minOccurs="0" maxOccurs="unbounded"><xs:complexType><xs:attribute name="owner" type="xs:string" use="required"/></xs:complexType></xs:element></xs:sequence></xs:complexType></xs:element>
  </xs:sequence></xs:complexType>
    <xs:key name="userIds"><xs:selector xpath="users/user"/><xs:field xpath="@id"/></xs:key>
    <xs:keyref name="taskOwners" refer="userIds"><xs:selector xpath="tasks/task"/><xs:field xpath="@owner"/></xs:keyref>
  </xs:element>
</xs:schema>`, ['<xs:key name="userIds">', '<xs:selector xpath="users/user"/>', '<xs:field xpath="@id"/>', 'refer="userIds"', '<xs:field xpath="@owner"/>']],
['Complete project exchange document', 'Combine metadata, members, task estimates and completion states in a portable project document. Use explicit namespaces and versioning so later schemas and transforms can evolve without ambiguous element names.', `<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="urn:learning:project:v1" xmlns:meta="urn:learning:metadata" id="portfolio" version="1">
  <meta:title>Developer portfolio</meta:title>
  <meta:updated>2026-01-01T12:00:00Z</meta:updated>
  <members><member id="ada"><name>Ada</name><role>developer</role></member></members>
  <tasks>
    <task id="structure" owner="ada" state="done" hours="2"><title>Semantic document</title><deliverable>index.html</deliverable></task>
    <task id="styles" owner="ada" state="done" hours="3"><title>Responsive stylesheet</title><deliverable>site.css</deliverable></task>
    <task id="checks" owner="ada" state="open" hours="1"><title>Keyboard and responsive checks</title><depends-on ref="structure"/><depends-on ref="styles"/></task>
  </tasks>
  <acceptance><check>All fragment links resolve</check><check>Every control has a visible label</check><check>No horizontal overflow at 320 pixels</check></acceptance>
</project>`, ['xmlns="urn:learning:project:v1"', '<meta:updated>', '<member id="ada">', '<depends-on ref="structure"/>', '<acceptance>']]
];
