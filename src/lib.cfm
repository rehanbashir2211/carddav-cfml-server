<cfset currentDir = ExpandPath("./")>

<cffunction name="sendXML">
	<cfargument name="xml">
	<cfheader statuscode="207" statustext="Multi-Status">
	<cfcontent type="application/xml" reset="true">
	<cfoutput>#arguments.xml#</cfoutput>
	<cfabort>
</cffunction>

<cffunction name="getContact" access="private" returntype="any">
	<cfargument name="contactId" type="string" required="true">
	<cfquery name="local.q" datasource="#variables.datasource#">
		SELECT id, first_name, last_name, email, phone, cell_phone,
			company, title, address, notes, date_modified
		FROM fx_crm
		WHERE id = <cfqueryparam value="#arguments.contactId#" cfsqltype="cf_sql_varchar">
	</cfquery>
	<cfreturn local.q>
</cffunction>

<cffunction name="extractContactIdFromHref" access="private" returntype="string">
	<cfargument name="hrefPath" type="string" required="true">
	<cfset var filename = listLast(replace(arguments.hrefPath, "\", "/"), "/")>
	<cfset var id = listFirst(filename, ".")>
	<cfreturn trim(id)>
</cffunction>

<cffunction name="contactToVCard" access="private" returntype="string">
	<cfargument name="contact" type="any" required="true">
	<cfset var vcard = "BEGIN:VCARD" & chr(10) & "VERSION:3.0" & chr(10)>
	<cfset var fn = trim(contact.first_name) & " " & trim(contact.last_name)>
	<cfset var n = trim(contact.last_name) & ";" & trim(contact.first_name) & ";;;">
	<cfset vcard &= "FN:" & trim(fn) & chr(10)>
	<cfset vcard &= "N:" & n & chr(10)>
	<cfif len(trim(contact.email))><cfset vcard &= "EMAIL:" & trim(contact.email) & chr(10)></cfif>
	<cfif len(trim(contact.phone))><cfset vcard &= "TEL:" & trim(contact.phone) & chr(10)></cfif>
	<cfif len(trim(contact.cell_phone))><cfset vcard &= "TEL;TYPE=CELL:" & trim(contact.cell_phone) & chr(10)></cfif>
	<cfif len(trim(contact.company))><cfset vcard &= "ORG:" & trim(contact.company) & chr(10)></cfif>
	<cfif len(trim(contact.title))><cfset vcard &= "TITLE:" & trim(contact.title) & chr(10)></cfif>
	<cfif len(trim(contact.address))><cfset vcard &= "ADR;TYPE=WORK:;;" & trim(contact.address) & chr(10)></cfif>
	<cfif len(trim(contact.notes))><cfset vcard &= "NOTE:" & trim(contact.notes) & chr(10)></cfif>
	<cfset vcard &= "UID:" & trim(contact.id) & chr(10)>
	<cfset vcard &= "END:VCARD" & chr(10)>
	<cfreturn vcard>
</cffunction>

<cffunction name="getContactIds" access="private" returntype="array">
	<cfset var ids = []>
	<cfquery name="local.q" datasource="#variables.datasource#">SELECT id FROM fx_crm ORDER BY id</cfquery>
	<cfloop query="local.q"><cfset arrayAppend(ids, local.q.id)></cfloop>
	<cfreturn ids>
</cffunction>

<cffunction name="getContactsList" access="private" returntype="any">
	<cfquery name="q" datasource="#variables.datasource#">
		SELECT id, date_modified FROM fx_crm
		WHERE id IS NOT NULL AND id <> '' ORDER BY id
	</cfquery>
	<cfreturn q>
</cffunction>

<cffunction name="parseVCard" access="private" returntype="struct">
	<cfargument name="vcardText" type="string" required="true">
	<cfset var data = { id = "", first_name = "", last_name = "", email = "", phone = "", cell_phone = "", company = "", title = "", address = "", notes = "" }>
	<cfset var lines = listToArray(arguments.vcardText, chr(10) & chr(13))>
	<cfset var line = ""><cfset var pos = 0><cfset var name = ""><cfset var value = ""><cfset var nParts = []><cfset var i = "">
	<cfloop array="#lines#" index="i">
		<cfset line = trim(i)>
		<cfif len(line) AND NOT findNoCase("BEGIN:VCARD", line) AND NOT findNoCase("END:VCARD", line)>
			<cfset pos = find(":", line)>
			<cfif pos GT 0>
				<cfset name = listFirst(trim(left(line, pos - 1)), ";")>
				<cfset value = trim(mid(line, pos + 1, len(line)))>
				<cfif name EQ "N"><cfset nParts = listToArray(value, ";")><cfif arrayLen(nParts) GTE 2><cfset data.last_name = trim(nParts[1])><cfset data.first_name = trim(nParts[2])></cfif></cfif>
				<cfif findNoCase("EMAIL", name)><cfset data.email = value></cfif>
				<cfif name EQ "TEL"><cfif findNoCase("CELL", line)><cfset data.cell_phone = value><cfelse><cfset data.phone = value></cfif></cfif>
				<cfif findNoCase("ORG", name)><cfset data.company = value></cfif>
				<cfif findNoCase("TITLE", name)><cfset data.title = value></cfif>
				<cfif findNoCase("ADR", name)><cfset data.address = value></cfif>
				<cfif findNoCase("NOTE", name)><cfset data.notes = value></cfif>
				<cfif findNoCase("UID", name)><cfset data.id = value></cfif>
			</cfif>
		</cfif>
	</cfloop>
	<cfreturn data>
</cffunction>

<cffunction name="saveContact" access="private" returntype="void">
	<cfargument name="data" type="struct" required="true"><cfargument name="isNew" type="boolean" required="true">
	<cfif arguments.isNew>
		<cfquery datasource="#variables.datasource#">
			INSERT INTO fx_crm (id, user_id, first_name, last_name, email, phone, cell_phone, company, title, address, notes, date_modified)
			VALUES (
				<cfqueryparam value="#arguments.data.id#" cfsqltype="cf_sql_varchar">,1,
				<cfqueryparam value="#arguments.data.first_name#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.last_name#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.email#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.phone#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.cell_phone#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.company#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.title#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.address#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#arguments.data.notes#" cfsqltype="cf_sql_varchar">,
				<cfqueryparam value="#now()#" cfsqltype="cf_sql_timestamp">)
		</cfquery>
	<cfelse>
		<cfquery datasource="#variables.datasource#">
			UPDATE fx_crm SET
				first_name = <cfqueryparam value="#arguments.data.first_name#" cfsqltype="cf_sql_varchar">,
				last_name = <cfqueryparam value="#arguments.data.last_name#" cfsqltype="cf_sql_varchar">,
				email = <cfqueryparam value="#arguments.data.email#" cfsqltype="cf_sql_varchar">,
				phone = <cfqueryparam value="#arguments.data.phone#" cfsqltype="cf_sql_varchar">,
				cell_phone = <cfqueryparam value="#arguments.data.cell_phone#" cfsqltype="cf_sql_varchar">,
				company = <cfqueryparam value="#arguments.data.company#" cfsqltype="cf_sql_varchar">,
				title = <cfqueryparam value="#arguments.data.title#" cfsqltype="cf_sql_varchar">,
				address = <cfqueryparam value="#arguments.data.address#" cfsqltype="cf_sql_varchar">,
				notes = <cfqueryparam value="#arguments.data.notes#" cfsqltype="cf_sql_varchar">,
				date_modified = <cfqueryparam value="#now()#" cfsqltype="cf_sql_timestamp">
			WHERE id = <cfqueryparam value="#arguments.data.id#" cfsqltype="cf_sql_varchar">
		</cfquery>
	</cfif>
</cffunction>

<cffunction name="authenticate" access="private" returntype="struct">
	<cfset var authHeader = getPageContext().getRequest().getHeader("Authorization")>
	<cfset var encoded = ""><cfset var decoded = ""><cfset var colonPos = 0><cfset var username = ""><cfset var password = ""><cfset var validated = {}>
	<cfif isNull(authHeader) OR NOT len(authHeader)><cfreturn {success: false}></cfif>
	<cfif left(authHeader, 6) EQ "Basic ">
		<cfset encoded = mid(authHeader, 7, len(authHeader))>
		<cfset decoded = toString(toBinary(encoded))>
		<cfset colonPos = find(":", decoded)>
		<cfif colonPos GT 0>
			<cfset username = left(decoded, colonPos - 1)>
			<cfset password = mid(decoded, colonPos + 1, len(decoded))>
			<cfset validated = validateCredentials(username, password)>
			<cfif validated.success><cfreturn {success: true, username: username, userId: validated.userId}></cfif>
		</cfif>
	</cfif>
	<cfreturn {success: false}>
</cffunction>

<cffunction name="validateCredentials" access="private" returntype="struct">
	<cfargument name="username" type="string" required="true"><cfargument name="password" type="string" required="true">
	<cfquery name="local.q" datasource="#variables.datasource#">
		SELECT id, password FROM person
		WHERE site_id = #request.site.site_id#
		AND is_user = 1
		AND email = <cfqueryparam value="#arguments.username#" cfsqltype="cf_sql_varchar">
		AND active = 1
	</cfquery>
	<cfif local.q.recordCount AND hash(arguments.password, "MD5") EQ local.q.password>
		<cfreturn {success: true, userId: local.q.id}>
	</cfif>
	<cfreturn {success: false, userId: -1}>
</cffunction>

<cffunction name="sendUnauthorized" access="private" returntype="void">
	<cfset var response = getPageContext().getResponse()>
	<cfset response.setStatus(401)>
	<cfset response.setHeader("WWW-Authenticate", 'Basic realm="#variables.realm#"')>
	<cfset response.setContentType("text/plain")>
	<cfoutput>Unauthorized</cfoutput>
	<cfabort>
</cffunction>

<cffunction name="sendResponse" access="private" returntype="void">
	<cfargument name="status" type="numeric" required="true"><cfargument name="contentType" type="string" required="true"><cfargument name="body" type="string" required="true">
	<cfset var response = getPageContext().getResponse()>
	<cfset response.setStatus(arguments.status)>
	<cfset response.setContentType(arguments.contentType)>
	<cfset response.setHeader("DAV", "1, 2, 3, addressbook")>
	<cfoutput>#arguments.body#</cfoutput>
	<cfabort>
</cffunction>
