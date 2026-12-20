# Emplify database

Everything needed to take an empty SQL Server database to a running Emplify
instance seeded from the Total Rewards workbook.

## Run order

| # | File | What it does |
|---|------|--------------|
| 1 | `01_tables.sql` | Creates the 14 tables the server queries. Re-runnable. |
| 2 | `02_procedures.sql` | Creates the stored procedures the server calls with `.execute(...)`. Uses `CREATE OR ALTER`, so re-running is safe. Existing databases must re-apply this file before a functional leader is limited to assigned jobs: notification and completed-job procedures now take an optional `@reviewer`. |
| 3 | `03_seed_data.sql` | Inserts the job data. **Generated** — see below. Refuses to run if `dbo.jobs` already has rows. |
| — | `99_reviewers.sample.sql` | Optional, and you must edit it first. Bootstraps `job_reviewers` so reviewers can be assigned in the UI. |

```bash
for f in 01_tables 02_procedures 03_seed_data; do
  sqlcmd -S "$DB_SERVER" -d "$DB_NAME" -U "$DB_USER" -P "$DB_PASSWORD" \
         -f 65001 -b -i "database/$f.sql" || break
done
```

Or paste each file into SSMS in that order. The connection variables are the
same `DB_*` ones `server/dbSql.ts` reads.

Two flags worth keeping:

- **`-f 65001`** — the files are UTF-8 and the seed data contains curly quotes
  and en-dashes. Without it older `sqlcmd` reads the file in the machine's ANSI
  code page and mangles them. `03_seed_data.sql` is written with a UTF-8 BOM as
  a second line of defence, and `--apply` (below) sidesteps the question
  entirely.
- **`-b`** — exit non-zero on error, so a failing step stops the chain instead
  of running the next file against a half-built schema.

Requires **SQL Server 2016 SP1 or later** — that is where `CREATE OR ALTER`
arrived. Everything else (`OFFSET`/`FETCH`, `THROW`, `FOR JSON PATH`) is 2016 or
earlier.

One editing hazard worth knowing: SQL Server **nests** block comments, so a
stray `/*` inside a `/* ... */` header silently comments out the rest of the
file instead of erroring. Don't write glob paths in these comments. The seed
generator asserts the script it emits has balanced comments.

## November 2026 employee/labor relations import

These are standalone data scripts for an **existing database matching
`01_tables.sql`**. Do not run the initial schema or empty-database seed again.
Back up production and test both files on a restored copy first.

Run in this order, in the intended database with no open transaction and
`IMPLICIT_TRANSACTIONS OFF`:

1. [`20261114_seed_employee_labor_relations.sql`](./20261114_seed_employee_labor_relations.sql)
   inserts 20 jobs, 20 descriptions, 243 original duties, 237 AI duties and
   40 functional-leader assignments: 19 jobs from the full-data workbook plus
   **1559 - Director, Human Resources Operations** from `1559.numbers`. Existing
   codes **1349 and 1416 are excluded**, including their descriptions, duties
   and reviewer assignments. It
   reuses active job families by name or creates missing ones: `Human Resources`,
   `Food and Nutrition Services` and `Organizational Shared Services`.
   **If any source job code already exists, the entire seed aborts**; it does
   not update, skip, delete or overwrite existing jobs.
   The error lists the existing job codes, and the preceding result grid
   includes their IDs and titles.
2. [`20261114_update_job_titles.sql`](./20261114_update_job_titles.sql)
   applies the title workbook's 21 distinct code/title pairs, changing only
   `jobs.job_title`. All codes must match exactly one existing job or the
   transaction rolls back. Already-correct titles are left untouched.
   This still includes the existing jobs 1349 and 1416.

Both files embed their data, use a single transaction with error rethrow, and
return counts after committing. Use SSMS or `sqlcmd -f 65001 -b`; each file
must run in its entirety as one batch. The seed intentionally refuses reruns;
the title update can be rerun safely.

Source files were the attached Apple Numbers workbooks
`Emplify _EE  Labor Relations 11.10.26_Robert.numbers` (full data) and
`Emplify _EE  Labor Relations 11.13.26 Job Title Updates_Robert.numbers`
(titles), both on the `Data Load` sheet. Each has 22 data rows:
the identical title duplicate for code `1717` is collapsed; for the full
data, **spreadsheet row 17 is retained and row 18 is excluded**, as confirmed
for this import. The seed uses the full workbook's current titles, so the
title-update script must run second. Job 1559 uses its title from `1559.numbers`
and is not part of the title-update script.

The combined seed includes all of job 1559's descriptions, duties and
functional-leader assignments from the standalone insert. **Do not also run
`20261116_insert_job_1559.sql`**. If 1559 or any other included job has already
been inserted, the combined seed aborts without overwriting existing data.

Only the Functional Leaders access column is imported into `job_reviewers`.
The HR Leaders and Admin columns are intentionally excluded; existing
Active Directory roles are unchanged. No legacy mappings are invented
because these workbooks contain no region or legacy-code columns. Description
sections use the existing seed's blank-value and bullet conventions.

Validation: both complete scripts passed T-SQL parsing, all rendered source
values were round-tripped, and the 320 included displayed description sections
were checked through the application's parser. Removing the two existing jobs
preserved every remaining seed tuple unchanged; the added 1559 tuples match
the standalone insert exactly. The revised 20-job seed has not been executed
against SQL Server.

## November 20 title updates

[`20261120_update_job_titles.sql`](./20261120_update_job_titles.sql) updates
only the titles for the 22 distinct codes in the November 20 workbook. Code
1717 appears twice with the same title and is included once. Missing codes are
printed and returned in a result grid; titles for matching jobs are still
updated. Codes matching multiple jobs abort the transaction and are reported.
Codes 2901, 4410 and 7346 were not in the previous full-data seed.

Run the entire file in SSMS or `sqlcmd -f 65001 -b`, with no open transaction
and `IMPLICIT_TRANSACTIONS OFF`. Back up production and test on a restored
copy first; this script has not been executed against SQL Server.

## December 1 employee/labor relations workbook

[`20261203_import_employee_labor_relations.sql`](./20261203_import_employee_labor_relations.sql)
imports the four jobs from `Emplify - EE  Labor Relations 12.1.26_Robert.xlsx`,
`Data Load`. It updates **2381** in place and inserts **2901, 7346 and 4410**.
It uses the workbook's current titles, including `HR Generalist` for 2381,
overriding the November 20 titles for these codes.

For 2381, only its title/family, original/AI summaries, description section
blobs and original/AI duties are replaced. Its ID, status, active/critical
flags, review edits, last-editor metadata, comments, notifications and legacy
mappings remain unchanged. Existing reviewer assignments are retained and
missing Functional Leaders are added. HR/Admin roles are not changed.
New jobs start as `Not Started`. The source's truncated final original duty
for 7346 (`5.5 Takes responsibility for identifying areas for`) is retained
without inventing missing text.

The entire import rolls back if 2381 or its description is missing, any new
code already exists, or the family is ambiguous/inactive. A successful import
cannot be rerun: the new-code check will abort it before any update. Run the
whole file as one batch in SSMS or `sqlcmd -f 65001 -b`, with no open transaction
and `IMPLICIT_TRANSACTIONS OFF`. Back up production and test on a restored copy.

Validation: the full script passed T-SQL parsing, staged values round-tripped,
and all 64 displayed description sections
matched the workbook through the application's parser, and duty text was checked
for loss. The script loads 81 original-duty rows (including source headings) and
51 AI-duty rows. It has not been executed against SQL Server.

## Single-job insert: 1559

[`20261116_insert_job_1559.sql`](./20261116_insert_job_1559.sql) imports only
**1559 - Director, Human Resources Operations** from `1559.numbers`, `Sheet 1`,
row 1 (identical to row 3 of `9.17.26 supplemental`). Other workbook jobs and
notes are excluded.

It inserts one job and description, seven original duties, 13 AI duties and two
functional-leader assignments, reusing or creating the `Human Resources`
family. HR/admin roles remain unchanged. The source wording is retained,
including duties embedded in the original summary; the redundant physical
requirements heading is removed when formatting the description sections.

Use the existing `01_tables.sql` schema and run the entire file in SSMS or
`sqlcmd -f 65001 -b`, with no open transaction and `IMPLICIT_TRANSACTIONS OFF`.
The transaction aborts without overwriting anything if code `1559` already
exists. This is now an **alternative** to the combined full-data seed, which
also includes 1559; do not run both for the same database.

Source-value round trips, all 16 displayed description sections and T-SQL
parsing passed. It has not been executed against SQL Server. Back up production
and test on a restored copy first.

## Regenerating the seed

`03_seed_data.sql` is generated from `source/Total_Rewards_sample_data_file.xlsx`
and should not be hand-edited:

```bash
node scripts/seed-from-excel.mjs          # rewrite database/03_seed_data.sql
node scripts/seed-from-excel.mjs --apply  # ...and insert straight into the DB
```

`--apply` uses parameterised inserts through `mssql`, so prefer it if any cell
ever grows past the 4000-character T-SQL literal limit — the generator prints a
warning when that happens.

## What gets seeded

From the workbook's **Summary Table** sheet (the per-job tabs are the same
content pivoted and are not read):

| Source | Destination | Rows |
|--------|-------------|------|
| Go Forward Code / Proposed Job Title | `jobs` | 27 |
| Final Job Family | `job_families` | 1 (`Human Resources`) |
| Region + legacy Job Code + Current Job Title | `job_code_mappings` | 41 |
| `POSITION SUMMARY:` (original / updated) | `job_descriptions.job_summary_original` / `job_summary_ai` | 27 |
| Education / Experience / Certification / Environmental / Physical / Core for Leaders | `job_descriptions.other_job_description` / `other_job_description_ai` | 27 |
| `ESSENTIAL JOB DUTIES` (original) | `essential_functions_original` | 294 |
| `ESSENTIAL JOB DUTIES` (updated) | `essential_functions_ai` | 288 |

Two jobs — `278` (Benefits Specialist Senior) and `2864` (Supervisor, Leave
Benefits Administrator) — are blank in the workbook beyond their title, code and
levelling, so they seed as jobs with no description content.

Every job seeds as **Not Started** with no reviewer and no comments: the
workbook carries no review state.

## Notes on the schema

A few things in here look odd but are load-bearing, so they are worth knowing
before you change them.

**`job_descriptions.id` always equals `job_descriptions.job_id`.** The app reads
this table by `job_id` but writes it by `id`:

```sql
UPDATE job_descriptions SET job_summary_changes = @jobSummaryChanges ... WHERE id = @jobId
```

Keeping the two columns equal is what makes both statements hit the same row. A
`CHECK` constraint enforces it, and the seed writes ids explicitly under
`IDENTITY_INSERT` rather than letting them be assigned.

**Two description blobs.** `other_job_description` holds the legacy job
description's Education/Experience/Certification/Environmental/Physical
elements; `other_job_description_ai` holds the updated ones. Both are the bullet
format `shared/job-description-fields.ts` parses. The `_ai` column is new: the
schema previously had one blob, which both panels of the editing page read, so
there was nowhere to put the updated elements the workbook supplies.

**Header spellings in the blob matter.** `parseJobDescriptionSections` treats a
non-bullet line it does not recognise as a header as a wrapped continuation of
the bullet above it. Emitting an unknown header therefore corrupts the element
before it. The generator only ever writes headers that appear in
`BUCKET_BY_HEADER`.

**`essential_functions` (no suffix) is a legacy table.** Nothing reads or writes
it; the only reference left is `DELETE /api/job/essentialfunction/:id`, which
would return a 500 rather than a 404 without it. Safe to drop once that route is
removed or repointed at `essential_functions_changes`.

**Reviewers are not a table of users.** The app has no local user store —
identities come from Active Directory at login and only the display name is
persisted, on `job_reviewers.reviewer` and `comments.author`. The dashboard's
Reviewers grid is derived from `job_reviewers`, which is why `email` there is
always `NULL`.

**`sp_GetDashboardSummary.total_users` is a count of jobs, not people.** The
"Total Jobs" card in `summary-cards.tsx` reads `data.totalUsers`. `revenue`,
`orders` and `growth_rate` are unused leftovers of the dashboard template and
are returned as `0`.

**"Reviewed" means "not `Not Started`"** everywhere it is counted.

## What has and has not been verified

Checked:

- All four `.sql` files parse cleanly as T-SQL, and none contains a nested
  block comment.
- Every blob the generator writes was round-tripped through the app's own
  `parseJobDescriptionSections` and compared element by element against the
  spreadsheet cells it came from: 71 blobs, zero mismatches.
- `tsc --noEmit` passes with the `other_job_description_ai` changes.

Not checked: none of this has been executed against a real SQL Server instance.
Run `01`/`02` against a scratch database before pointing them at anything that
matters.

## Active Directory config

Login needs one row in `configuration` with `title = 'active-directory'` and
`is_active = 1`. Create it through `POST /api/config` (admin only) so the
payload gets encrypted by `server/crypto.ts`. For local development the read
path also accepts plaintext JSON — anything starting with `{` is used as-is:

```sql
INSERT INTO dbo.configuration (title, json_text, is_active)
VALUES (N'active-directory', N'{"server":"ldap://your-dc","port":389,"baseDN":"dc=example,dc=com","bindDN":"cn=svc,dc=example,dc=com","bindPassword":"...","searchFilter":"(sAMAccountName={{username}})"}', 1);
```

Do not commit a row like that with a real bind password.
