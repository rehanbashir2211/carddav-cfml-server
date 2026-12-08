<cfset variables.datasource = "webauthor">
<cfinclude template="../src/lib.cfm">

<cfset sample = "BEGIN:VCARD#chr(10)#VERSION:3.0#chr(10)#N:Doe;John;;;#chr(10)#EMAIL:john@demo.com#chr(10)#UID:abc-1#chr(10)#END:VCARD">
<cfset parsed = parseVCard(sample)>

<cfif parsed.id NEQ "abc-1"><cfthrow message="UID parse failed"></cfif>
<cfif parsed.first_name NEQ "John"><cfthrow message="First name parse failed"></cfif>
<cfif parsed.last_name NEQ "Doe"><cfthrow message="Last name parse failed"></cfif>

<cfoutput>vcard_parse_test: PASS</cfoutput>
