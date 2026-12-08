# CardDAV CFML Server

Production-ready refactor of your existing `carddav/new` implementation.

## Included from your working code

- `PROPFIND`, `REPORT`, `GET`, `PUT`, `DELETE`, `OPTIONS` handlers
- vCard parse and serialize logic
- DB-backed contact storage (`fx_crm`)
- Basic authentication flow through `person` table

## Runtime requirements

- Adobe ColdFusion or Lucee
- DSN named `webauthor` (or update `src/index.cfm`)
- SQL tables: `fx_crm`, `person`

## Start

Mount `src/` as web root and call:

- `OPTIONS /carddav`
- `PROPFIND /carddav/addressbooks/`
- `REPORT /carddav/addressbooks/`

## Security hardening checklist

- Replace MD5 password check with strong hash verification
- Force HTTPS only
- Restrict DAV methods by role
- Move debug logging behind environment flag
