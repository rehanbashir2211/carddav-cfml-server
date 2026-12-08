<cfset contactId = listFirst(listLast(path, "/"), ".")>
<cfquery datasource="#variables.datasource#">
	DELETE FROM fx_crm WHERE id = <cfqueryparam value="#contactId#" cfsqltype="cf_sql_varchar">
</cfquery>
<cfheader statuscode="204" statustext="No Content">
<cfabort>
