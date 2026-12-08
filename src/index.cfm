<cfset variables.datasource = "webauthor">
<cfset request.site.site_id = 1 />

<cfset variables.baseURL = "/carddav">
<cfset variables.realm = "Your CRM Contacts">
<cfset variables.davNS = "DAV:">
<cfset variables.cardNS = "urn:ietf:params:xml:ns:carddav">
<cfset variables.csNS = "http://calendarserver.org/ns/">

<cfset path = "">
<cfif structKeyExists(cgi, "path_info") AND len(cgi.path_info)>
	<cfset path = cgi.path_info>
<cfelse>
	<cfset path = "/">
</cfif>

<cfset method = cgi.REQUEST_METHOD>
<cfset requestBody = toString(getHttpRequestData().content)>

<cfinclude template="lib.cfm">

<cfif method NEQ "OPTIONS">
    <cfset authenticated = authenticate()>
    <cfif NOT authenticated.success>
        <cfset sendUnauthorized()>
    </cfif>
    <cfset variables.currentUser = authenticated.username>
    <cfset variables.currentUserId = authenticated.userId>
<cfelse>
    <cfset variables.currentUser = "">
    <cfset variables.currentUserId = 0>
</cfif>

<cfif method EQ "OPTIONS">
	<cfinclude template="options.cfm">
<cfelseif method EQ "PROPFIND">
	<cfinclude template="propfind.cfm">
<cfelseif method EQ "REPORT">
	<cfinclude template="report.cfm">
<cfelseif method EQ "GET">
	<cfinclude template="get.cfm">
<cfelseif method EQ "PUT">
	<cfinclude template="put.cfm">
<cfelseif method EQ "DELETE">
	<cfinclude template="delete.cfm">
<cfelse>
	<cfheader statuscode="405" statustext="Method Not Allowed">
	<cfabort>
</cfif>
