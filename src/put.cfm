<cfset body = toString(getHttpRequestData().content)>
<cfset contactId = listFirst(listLast(path, "/"), ".")>

<cfset data = parseVCard(body)>
<cfset data.id = contactId>
<cfset existing = getContact(contactId)>
<cfset isNew = NOT (isQuery(existing) AND existing.recordCount GT 0)>
<cfset saveContact(data, isNew)>

<cfif isNew><cfheader statuscode="201" statustext="Created"><cfelse><cfheader statuscode="200" statustext="OK"></cfif>
<cfset contact = getContact(contactId)>
<cfif isQuery(contact) AND contact.recordCount GT 0>
	<cfset vcard = contactToVCard(contact)>
	<cfheader name="ETag" value='"#hash(vcard)#"'>
</cfif>
<cfabort>
