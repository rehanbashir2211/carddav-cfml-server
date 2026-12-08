<cfset contactId = listFirst(listLast(path, "/"), ".")>
<cfset contact = getContact(contactId)>

<cfif isQuery(contact) AND contact.recordCount GT 0>
	<cfset vcard = contactToVCard(contact)>
	<cfheader name="ETag" value='"#hash(vcard)#"'>
	<cfheader statuscode="200" statustext="OK">
	<cfcontent type="text/vcard" reset="true">#trim(vcard)#</cfcontent>
	<cfabort>
<cfelse>
	<cfset sendResponse(404, "text/plain", "#contactId# - Not Found")>
	<cfabort>
</cfif>
