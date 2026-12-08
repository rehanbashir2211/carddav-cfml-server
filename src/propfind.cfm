<cfif path EQ "/">
	<cfset xml = '<?xml version="1.0" encoding="UTF-8"?>
<D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav">
<D:response><D:href>' & variables.baseURL & '/</D:href><D:propstat><D:prop>
<D:displayname>CardDAV</D:displayname><D:resourcetype><D:collection/></D:resourcetype>
<D:current-user-principal><D:href>' & variables.baseURL & '/principals/</D:href></D:current-user-principal>
<D:principal-URL><D:href>' & variables.baseURL & '/principals/</D:href></D:principal-URL>
</D:prop><D:status>HTTP/1.1 200 OK</D:status></D:propstat></D:response></D:multistatus>'>
	<cfset sendXML(xml)>
</cfif>

<cfif find("/principals", path)>
	<cfset xml = '<?xml version="1.0" encoding="UTF-8"?>
<D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav">
<D:response><D:href>' & variables.baseURL & '/principals/</D:href><D:propstat><D:prop>
<D:displayname>Mario</D:displayname><C:addressbook-home-set><D:href>' & variables.baseURL & '/addressbooks/</D:href></C:addressbook-home-set>
<D:resourcetype><D:collection/></D:resourcetype></D:prop>
<D:status>HTTP/1.1 200 OK</D:status></D:propstat></D:response></D:multistatus>'>
	<cfset sendXML(xml)>
</cfif>

<cfif find("/addressbooks/", path)>
	<cfset contactsList = getContactsList()>
	<cfset xml = '<?xml version="1.0" encoding="UTF-8"?>
<D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav">
<D:response><D:href>' & variables.baseURL & '/addressbooks/</D:href><D:propstat><D:prop>
<D:displayname>Contacts</D:displayname><D:resourcetype><D:collection/><C:addressbook/></D:resourcetype>
</D:prop><D:status>HTTP/1.1 200 OK</D:status></D:propstat></D:response>'>
	<cfif isQuery(contactsList) AND contactsList.recordCount GT 0>
		<cfloop query="contactsList">
			<cfset etag = hash(contactsList.id & contactsList.date_modified)>
			<cfset xml &= '<D:response><D:href>' & variables.baseURL & '/addressbooks/' & contactsList.id & '.vcf</D:href><D:propstat><D:prop><D:getetag>"' & etag & '"</D:getetag><D:resourcetype/></D:prop><D:status>HTTP/1.1 200 OK</D:status></D:propstat></D:response>'>
		</cfloop>
	</cfif>
	<cfset xml &= '</D:multistatus>'>
	<cfset sendXML(xml)>
</cfif>
