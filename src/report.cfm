<cfset requestedHrefs = []>
<cfset reportRootName = "">

<cfif len(trim(requestBody))>
	<cftry>
		<cfset reportDoc = xmlParse(trim(requestBody))>
		<cfset reportRootName = reportDoc.xmlRoot.xmlName>
		<cfcatch>
			<cfheader statuscode="400" statustext="Bad Request">
			<cfcontent type="text/plain" reset="true">Invalid REPORT body</cfcontent>
			<cfabort>
		</cfcatch>
	</cftry>
<cfelse>
	<cfheader statuscode="400" statustext="Bad Request">
	<cfcontent type="text/plain" reset="true">REPORT body required</cfcontent>
	<cfabort>
</cfif>

<cfif findNoCase("addressbook-multiget", reportRootName)>
	<cfset hrefNodes = xmlSearch(reportDoc, "//*[local-name()='href']")>
	<cfloop array="#hrefNodes#" item="node">
		<cfset hrefText = trim(node.xmlText)>
		<cfif findNoCase(".vcf", hrefText) OR findNoCase("/addressbooks/", hrefText)>
			<cfset arrayAppend(requestedHrefs, hrefText)>
		</cfif>
	</cfloop>
<cfelseif findNoCase("addressbook-query", reportRootName)>
	<cfset contactIds = getContactIds()>
	<cfloop array="#contactIds#" index="cid">
		<cfset arrayAppend(requestedHrefs, "#variables.baseURL#/addressbooks/" & cid & ".vcf")>
	</cfloop>
<cfelse>
	<cfheader statuscode="400" statustext="Bad Request">
	<cfcontent type="text/plain" reset="true">Unsupported REPORT type</cfcontent>
	<cfabort>
</cfif>

<cfset xml = '<?xml version="1.0" encoding="UTF-8"?>' & chr(10) &
	'<D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav">' & chr(10)>
<cfloop array="#requestedHrefs#" item="hrefPath">
	<cfset contactId = extractContactIdFromHref(hrefPath)>
	<cfset contact = getContact(contactId)>
	<cfset xml &= '<D:response><D:href>' & xmlFormat(hrefPath) & '</D:href>'>
	<cfif isQuery(contact) AND contact.recordCount GT 0>
		<cfset vcard = contactToVCard(contact)>
		<cfset etag = hash(vcard)>
		<cfset xml &= '<D:propstat><D:prop><D:getetag>"' & xmlFormat(etag) & '"</D:getetag><C:address-data>' & xmlFormat(vcard) & '</C:address-data></D:prop><D:status>HTTP/1.1 200 OK</D:status></D:propstat>'>
	<cfelse>
		<cfset xml &= '<D:propstat><D:prop/><D:status>HTTP/1.1 404 Not Found</D:status></D:propstat>'>
	</cfif>
	<cfset xml &= '</D:response>'>
</cfloop>
<cfset xml &= '</D:multistatus>'>

<cfheader name="DAV" value="1, 2, addressbook">
<cfheader statuscode="207" statustext="Multi-Status">
<cfcontent type="text/xml" reset="true"><cfoutput>#xml#</cfoutput>
<cfabort>
