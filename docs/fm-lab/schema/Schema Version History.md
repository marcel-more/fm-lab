# Schema Version History

The solution catalog carries an internal schema version, independent of the fm-lab release version. It is declared in the Phase-1 template of the conversion pipeline (`ingestion/sql/convert_xml_01_extract.sql`, marker `@SCHEMA_VERSION`) and stamped into every built database via the `SchemaInfo` table. On each import the pipeline compares the template version against the version persisted in the database — a mismatch triggers an **automatic rebuild**: the catalog is discarded and fully rebuilt, so it can never silently mix schema generations. (Not to be confused with [UUID healing](UUID%20Healing%20and%20Duplicate%20Census.md), which repairs duplicate object UUIDs *inside* a build.) An MD5 hash over the core SQL templates serves as a secondary drift indicator (hash drift alone warns; only a version bump forces the rebuild). That is why even pure content-semantic corrections get a version bump: the bump is what guarantees existing catalogs are rebuilt.

Two scope notes: this history covers the **solution catalog** (`db/fm_catalog.duckdb`) only — the [fm-spec](../Wiki/fm-spec.md) reference database has its own, independent `schema_version` in [reference_meta](fm-spec-tables/reference_meta.md). And versions up to 1.4.1 predate the fm-lab version manifest (introduced with v0.8.6), so no fm-lab release can be assigned to them; entries older than 1.4.0 are reconstructed from the git history.

## Versions

| Schema version | fm-lab version | Date |
|---|---|---|
| [1.48.0](#1480) | 0.9.21 | 2026-11-30 |
| [1.47.0](#1470) | 0.9.21 | 2026-11-30 |
| [1.46.0](#1460) | 0.9.20 | 2026-11-22 |
| [1.45.0](#1450) | 0.9.20 | 2026-11-22 |
| [1.44.0](#1440) | 0.9.20 | 2026-11-21 |
| [1.43.0](#1430) | 0.9.20 | 2026-11-18 |
| [1.42.0](#1420) | 0.9.20 | 2026-11-17 |
| [1.41.0](#1410) | 0.9.20 | 2026-11-17 |
| [1.40.0](#1400) | 0.9.18 | 2026-11-08 |
| [1.39.0](#1390) | 0.9.18 | 2026-11-07 |
| [1.38.0](#1380) | 0.9.18 | 2026-11-05 |
| [1.37.0](#1370) | 0.9.15 | 2026-10-28 |
| [1.36.0](#1360) | 0.9.15 | 2026-10-23 |
| [1.35.0](#1350) | 0.9.15 | 2026-10-23 |
| [1.34.0](#1340) | 0.9.15 | 2026-10-21 |
| [1.33.0](#1330) | 0.9.14 | 2026-10-11 |
| [1.32.0](#1320) | 0.9.12 | 2026-09-12 |
| [1.31.0](#1310) | 0.9.12 | 2026-09-12 |
| [1.30.0](#1300) | 0.9.12 | 2026-09-10 |
| [1.29.0](#1290) | 0.9.12 | 2026-09-10 |
| [1.28.0](#1280) | 0.9.12 | 2026-09-10 |
| [1.27.0](#1270) | 0.9.9 | 2026-09-02 |
| [1.26.0](#1260) | 0.9.9 | 2026-09-01 |
| [1.25.0](#1250) | 0.9.9 | 2026-08-29 |
| [1.24.0](#1240) | 0.9.9 | 2026-08-29 |
| [1.23.0](#1230) | 0.9.8 | 2026-08-25 |
| [1.22.0](#1220) | 0.9.7 | 2026-08-23 |
| [1.21.0](#1210) | 0.9.7 | 2026-08-15 |
| [1.20.0](#1200) | 0.9.7 | 2026-08-11 |
| [1.19.0](#1190) | 0.9.6 | 2026-08-10 |
| [1.18.0](#1180) | 0.9.6 | 2026-08-09 |
| [1.17.0](#1170) | 0.9.6 | 2026-08-04 |
| [1.16.0](#1160) | 0.9.5 | 2026-07-31 |
| [1.15.0](#1150) | 0.9.5 | 2026-07-30 |
| [1.14.0](#1140) | 0.9.3 | 2026-07-16 |
| [1.13.0](#1130) | 0.9.0 | 2026-07-15 |
| [1.12.1](#1121) | 0.9.0 | 2026-07-15 |
| [1.12.0](#1120) | 0.9.0 | 2026-07-15 |
| [1.11.0](#1110) | 0.9.0 | 2026-07-15 |
| [1.10.0](#1100) | 0.9.0 | 2026-07-15 |
| [1.9.0](#190) | 0.9.0 | 2026-07-15 |
| [1.8.0](#180) | 0.9.0 | 2026-07-15 |
| [1.7.0](#170) | 0.8.9 | 2026-07-08 |
| [1.6.1](#161) | 0.8.6 | 2026-07-04 |
| [1.6.0](#160) | 0.8.6 | 2026-07-03 |
| [1.5.2](#152) | 0.8.6 | 2026-07-03 |
| [1.5.1](#151) | 0.8.6 | 2026-07-02 |
| [1.5.0](#150) | 0.8.6 | 2026-07-02 |
| [1.4.1](#141) | — | 2026-06-23 |
| [1.4.0](#140) | — | 2026-06-18 |
| [1.3.0](#130) | — | 2026-06-18 |
| [1.2.0](#120) | — | 2026-06-18 |
| [1.1.0](#110) | — | 2026-06-13 |
| [1.0.0](#100) | — | 2026-05-13 |

## Changes by version

### 1.48.0

Incremental imports per file and stable relationship sort fields (converter
2.56.0). No new columns; the content of existing columns and links is corrected.

**Incremental imports of several files.** An incremental import (`--changed-only`,
the default of the web import) re-parses only the catalogs of a file that changed.
Up to 1.47.0 the merge decided per run which catalogs were re-parsed, not per
file. When one file of the batch re-parsed its layouts and another file kept its
unchanged layouts, the second file lost its layout and layout-object script
triggers, its duplicate census for layout objects and script steps, and the
change stamp of its layout catalog. The import still ended without error; the
only sign was the post-check warning *Duplicate census incomplete*, and
re-importing the file did not help. Now every file keeps exactly the rows of the
catalogs it did not re-parse. Related corrections:

- A file whose name is the end of another file's name (for example `Settings`
  and `PIM Settings`) is no longer treated as unchanged because of the other file.
  Up to 1.47.0 rows of a table that became empty in the new export (for example
  the DDR tables of an export without DDR info) could stay in the catalog.
- After a converter update, an incremental import re-parses every catalog once,
  not only the changed ones.
- When the post-check finds an incomplete duplicate census, the next import
  re-parses the affected files completely.
- A file that fails during the import (for example out of memory) keeps its
  previous catalog completely. Up to 1.47.0 its healthy parts were already
  replaced and the catalog of the failed part was emptied until the next import.

**Relationship sort fields.** FileMaker does not write the UUID of every
sort-field reference in every export; for fields of external table occurrences
the UUID is sometimes empty. Up to 1.47.0 such a sort field dropped out of
`RelationshipCatalog.Left_Sort_Field_IDs` / `Right_Sort_Field_IDs` and lost its
`sort_field` link — permanently when the UUID was empty in every export, or
switching from one export to the next. In a large solution about one in ten
sorted relationships was affected. The lists are now built from the field id, which every export carries;
the UUID list keeps a `NULL` element where the UUID is empty, and the
`sort_field` link resolves the field through the table occurrence and the field
id.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change);
  clustering is rebuilt with it. For a single-file import, run a batch import
  first.
- The rebuild restores triggers, census rows and change stamps that earlier
  incremental imports lost; affected layouts and layout objects show their
  script triggers again.
- Relationships whose sort field lies in another file keep their sort field and
  `sort_field` link in every export.

### 1.47.0

Field mapping of *Import Records* (converter 2.55.0). The field mapping of an
import lists every target field with a mapping: *Import*, *Don't Import* or
*Match Field*. Up to 1.46.0 every listed field got an `imports_to_field` link,
also the fields the import leaves untouched. Most mappings are *Don't Import*,
so most of these links were wrong.

The catalog now follows what FileMaker executes:

- *Import* → `imports_to_field`: the import writes the field.
- *Match Field* → `finds_in_field`: an update import compares the field to find
  the matching record. With *Add remaining data as new records* the new records
  receive the match value, so the field also gets `imports_to_field`.
- *Don't Import* → no link, also when the per-field auto-enter option is set
  (that value comes from the field definition, not from the import source).

The curated table `ScriptStepParamRoleMap` gains the column `Ref_XPath`: an
explicit path to the field reference for parameters that the chain of parameter
types cannot describe.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change);
  clustering is rebuilt with it. For a single-file import, run a batch import
  first.
- Solutions with update or partial imports show far fewer `imports_to_field`
  links. "Who writes this field" and the data trace no longer list imports that
  do not touch the field.
- Fields that only appeared in the field order of an import now count as unused
  and show up in the unused-code findings.

### 1.46.0

Styles and header of themes (converter 2.54.0). Schema 1.45.0 shows only the
styles that objects use. The new table [ThemeNamedStyles](catalog-tables/ThemeNamedStyles.md) lists every named
style of a theme with its Inspector name, also the unused ones, and marks the
custom styles (`FM-<UUID>`). It is read once at import from the theme's
`<Metadata><namedstyles>` block; character references of older exports
(`Wei&#xDF;`) are decoded.

[ThemeCatalog](catalog-tables/ThemeCatalog.md) gains seven columns from the `<Theme>` attributes: group (custom
or built-in family), base theme and its version, theme version, language,
platform code and whether the theme is the file's default for new layouts.

Unused custom styles of a theme are now a query: named styles of
[ThemeNamedStyles](catalog-tables/ThemeNamedStyles.md) without a row in `v_layout_object_style` of the same file.

### 1.45.0

Style usage of layout objects (converter 2.53.0). Schema 1.44.0 records the
style of an object only as part of its local CSS. The new analysis view
`v_layout_object_style` lists every layout object once — also shapes, lines,
graphics and groups, and also objects without a style — together with its
layout, the layout's theme, the applied style (class and Inspector name), whether
it is a custom style, and whether the theme still has a rule for it.

Which styles a theme or a layout uses is a grouping of this view. The catalog
does not import the full style list of a theme, so a style no object uses does
not appear.

### 1.44.0

Fonts and styles of layout objects (converter 2.52.0). Until now the catalog
kept styles only as raw XML: which style an object uses, what it sets locally
and what the theme defines were readable only by parsing CSS by hand. Four new
tables hold this once per import:

- [ThemeStyleRules](catalog-tables/ThemeStyleRules.md) — the CSS of every theme, one row per declaration, with
  the selector split into layout part, object type, style, state and element.
  A custom style without any deviation stays visible as one empty row.
- [LayoutObjectStyles](catalog-tables/LayoutObjectStyles.md) — the own local CSS of every layout object: applied
  style (name, Inspector name, FileMaker 26 style type), the raw rule set and
  the local font family, size, weight and style. Read only at the object
  itself, so a group or portal never reports the CSS of its contents.
- [LayoutObjectFontRuns](catalog-tables/LayoutObjectFontRuns.md) — fonts stored as XML: formatted parts of a text
  and the font of every chart text area.
- [LayoutObjectCssType](catalog-tables/LayoutObjectCssType.md) — which theme rule name belongs to which object type,
  checked in FileMaker 22 and 26.

On top, the analysis view `v_layout_object_font` resolves the effective font
of every object that shows text: family, size, weight and style, each with
where it comes from — set locally, by the applied style, by a layout-part rule,
by the object type's default or by the general field rule. A family set
locally that equals the inherited one is marked as such, since FileMaker
writes it as a side effect of *bold*. Formatted text parts and fonts of
conditional formatting are listed next to the base font.

A FileMaker probe confirmed the rules behind the tables: a style holds only its
deviations from the type default; the type rule comes before the general field
rule; a field inside a portal inherits nothing from the portal; a format applied
to a whole text is stored as local CSS, not as a run. Themes without any font
declaration (Classic, Minimalist) leave the font to a default of the file that
the export does not contain — the catalog does not name a font for these objects.

The check view `v_check_layout_styles` joins the import quality gate. It warns
on duplicate style rows and reports theme selectors of an unknown form and
objects whose style no longer exists in their layout's theme.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change);
  clustering is rebuilt with it. For a single-file import, run a batch import
  first.
- The new tables add a few seconds to the import of a large solution and
  about 20 MB to its catalog.
- The dashboard *Fonts per layout* (area Layouts) reads the view: fonts per layout, objects with font, size and source, file default as its own group.

### 1.43.0

Value flow (converter 2.51.0). Until now the catalog answered *which* objects
use a field; it could not say where the field's **value** comes from or where
it goes. The new analysis table `v_dataflow_edges` holds every directed value
relation between fields, script steps, variables, script parameters and
results, field formulas and entries: a step writes a field, a step formula
reads it (directly or in `ExecuteSQL`), a step sets a variable and another
step reads it, `Perform Script` passes a parameter, `Exit Script` returns a
result to the calling step, a calculation, lookup or auto-enter fills a
field, a user types into a field on a layout, an import fills it. Besides
value flow (`Flow_Class` `data`) it records what only steers a step
(conditions, SQL filters, repetition numbers — `control`), how a flow starts
(buttons, script triggers, menu commands, manual input, import, auto-enter —
`entry`) and where a value ends (display, sort, export, find, relationship,
value list — `sink`).

Local variables connect only where a setter can actually reach the reader:
a later setter in the same block overwrites, loops reach backwards, a reader
without any reaching setter is marked *not initialized*. A script result is
paired with the call step it answers. Reads inside called custom functions
count as well, marked approximate. Targets that only exist at runtime — the
active field, *Set Field By Name* — become explicit placeholder nodes instead
of being dropped. Every relation carries its precision (`exact`, `approx`,
`dynamic`), and writes carry what they write (`value`, `constant`, `reset`
for an empty value, `input`, `import`).

The second new table `v_step_guards` lists, per step, its own branch of every
enclosing If chain and every enclosing loop — the condition a write or a call
sits under, without reconstructing the control flow by hand (since converter
2.51.3 also for script calls and navigation steps). The check view
`v_check_dataflow_edges` joins the import quality gate.

Both tables are the basis of the step-exact
[flow trace](../Wiki/Graph%20Explorer%20Trace%20Mode.md) and of the experimental
[data trace](../Wiki/Graph%20Explorer%20Data%20Trace.md) of fields and variables. Already with converter 2.50.0 (schema 1.42.0),
`v_script_step_links` carries one row per variable a step sets or reads, and
assignments in the head of a `Let` count as setters.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change);
  clustering is rebuilt with it. For a single-file import, run a batch import
  first.
- The data-flow phase adds a few seconds to the import of a large solution
  (about half a million relations). It is always built; if it fails, the
  import still completes, the failure is reported, and the traces ask for a
  re-import.
- Catalogs older than 1.43.0 have no step-exact trace: the Graph Explorer
  hides *Trace* until the solution is re-imported.
- Files exported without *Include details for analysis tools* carry no formula
  references: fields read in formulas, script parameters and results are
  missing there, and ways through such files can end early.

### 1.42.0

SQL references in formulas (converter 2.47.0). `ExecuteSQL` takes its query as
text, so table and field names inside it used to be invisible to the catalog.
The new table [CalculationSqlRefs](catalog-tables/CalculationSqlRefs.md) holds every reference of an `ExecuteSQL` /
`ExecuteSQLe` statement: clause (`select`, `from`, `join`, `on`, `where`,
`group`, `having`, `order`, `parameter`), position in the select list or the
argument list, and the resolved target — a table occurrence, a field, a system
table, or none. A reference is either a formula reference wrapped in a name
function (`GetFieldName ( TO::Field )` or a custom function doing the same), a
plain name in the SQL text, or dynamic. Name functions are recognised by their
position in the statement: in `FROM`/`JOIN` they stand for the table
occurrence, elsewhere for the field — no list of function names is needed. When
the SQL text sits in a Let variable of the same formula, the variable is
resolved.

Field names written as plain text in the SQL now count as usage: they get a
`reads_field` link like any other formula reference, so such fields no longer
appear unused. Table occurrences in `FROM`/`JOIN` count as usage of the table
occurrence (category `sql`). Names that point to nothing — a renamed table
occurrence, a deleted field — stay in the table without a target; the new
Analysis Test *SQL Reference Integrity* lists them together with all plain-text
names, the places a rename breaks silently. The former helper table
`sql_name_wrappers`, a fixed list of wrapper names of one solution, is gone.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Fields and table occurrences that are only named in SQL text leave the
  unused-code findings.
- Not covered: the MBS SQL functions and SQL text assembled in another script
  step.

### 1.41.0

Script links per step (converter 2.46.0). The new analysis table
`v_script_step_links` holds the links of a script per **step**: which step sets
or reads a field, calls a script, goes to a layout, sorts by a value list or
installs a menu set, with the same link roles as the object links and the
source — the step's own options (`Via = 'parameter'`) or one of its formulas
(`Via = 'calculation'`). Questions like *"which step writes this field?"* no
longer need a search in the step XML. Not included: variables (step-exact in
[VariableUsages](catalog-tables/VariableUsages.md)) and script calls from formulas via
`MBS("FM.RunScript")`. A new import check warns when a link from a step has no
row in the table.

Steps that read one field and write another — the AI steps *Fine-Tune Model*,
*Insert Embedding in Found Set*, *Perform Semantic Find*, *Generate Response
from Model*, *Configure Regression Model*, *Insert Image Captions in Found
Set*, plus *Print PDF* and *Append PDF* — now get the link role of each option
(`sets_field`, `reads_field`, `finds_in_field`) instead of the neutral
`references_field`. The roles come from the curated table
`ScriptStepParamRoleMap`; `StepFieldParamRoles` holds the result.

The new table [ImportStepSources](catalog-tables/ImportStepSources.md) holds the source of every *Import Records*
step: kind, path list or formula, the stylesheet of an XML import, and for a
FileMaker source the file of the solution it reads from.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Where-used results of the eight steps above change: their field links move
  from `references_field` to the role of the option.

### 1.40.0

Object usage (converter 2.45.0). The new analysis table `v_object_usage` holds
one row per field, script, layout, custom function, value list, base table,
external data source, privilege set, table occurrence and relationship: how
many layouts, scripts and other objects use it (`Usage_Owners` — an object on a
layout counts as its layout), how many sources and links (`Usage_Users`,
`Usage_Refs`), which link roles and how many files, plus the markers
`Entry_Point` (script or layout in its menu), `Key_Field` (match field of a
relationship) and `Low_Confidence` (file exported without DDR info). Its
`Usage_Class` reads `used`, `unused`, `entry_point` or `builtin` (the built-in
privilege sets); table occurrences keep the classes of
`v_table_occurrence_class`, and a relationship is dead when one of its
occurrences is.

It is the one definition of usage: the unused-code rules read it instead of
their own role lists (findings unchanged), and the usage dashboard and the
search build on it. Usage counts every link role [LinkRoleRegistry](object-catalog/LinkRoleRegistry.md) marks for
where-used, except for base tables, which count only their table occurrences.
No catalog table changes.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Until then the unused-code rules report no findings: they need the new table.

### 1.39.0

Layout parts (converter 2.44.0). [LayoutParts](catalog-tables/LayoutParts.md) gains `Part_Name` (the name
FileMaker generates for sub-summaries), `Part_Break_Every` (n of *page break after
every n occurrences*) and the part's local CSS: `Part_LocalCSS_Name` (part style),
`Part_LocalCSS_Type`, `Part_LocalCSS` raw, and `Part_Alt_Row_Local` /
`Part_Active_Row_Local`, the row-state options set on a body part. The new table
[ThemePartStyles](catalog-tables/ThemePartStyles.md) holds the row-state defaults of every theme (body rule and
named part styles), read once from the theme CSS.

[LayoutObjects](catalog-tables/LayoutObjects.md) gains `Part_Seq` / `Part_Kind`: the part of every object,
derived from the top edge of root objects and the parent chain of nested ones.
`LayoutObjects.Part_Type` now follows that part and is canonical English like
`LayoutParts.Part_Type`; before, it was the raw export type — localized, and
FileMaker 22 labels every trailing sub-summary *Trailing Grand Summary*. The P6
check `v_check_layoutobjects_without_part` counts objects without a part.

Break fields of sub-summaries whose UUID is in no catalog (seen in existing files
that reference the field through another table occurrence) are resolved through
`Break_TO_UUID` and `Break_Field_ID` — the `breaks_on_field` link now exists for
them as well, so such fields no longer appear unused.

### 1.38.0

Start occurrences of value lists and lookups, and the usage of table occurrences
(converter 2.43.0). Two options name a second table occurrence that was not read
before: a field-based value list with "Include only related values starting
from" and a lookup with "Starting with table". [OptionsForValueLists](catalog-tables/OptionsForValueLists.md) gains
`ShowRelated` and `ShowRelated_TO_ID`/`_Name`/`_UUID`, [FieldsForTables](catalog-tables/FieldsForTables.md) gains
`Lookup_Context_TO_ID`/`_Name`/`_UUID`, and the two new usage roles
`related_values_from` (ValueList → TableOccurrence) and `lookup_context`
(Field → TableOccurrence) link them in [ObjectLinks](object-catalog/ObjectLinks.md) — the registry grows from
61 to 63 roles. [UUID healing](UUID%20Healing%20and%20Duplicate%20Census.md) carries both
occurrence UUIDs along.

Two new analysis tables collect the full usage of every occurrence: a
`Table::Field` reference links only the field, so the links alone miss most uses.
`v_table_occurrence_usage` holds every usage — links, field references in
formulas, script steps and on layouts, break fields, table-view columns,
record-access formulas and evaluation contexts — and `v_table_occurrence_class`
one usage class per occurrence from the count and the relationship graph
(see [TableOccurrence](object-types/TableOccurrence.md#usage-through-fields)). They feed the
dashboard *Table Occurrence Usage*, the rule *Unused Table Occurrence* and the
references tab of an occurrence.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Until then the references tab of an occurrence shows only its links, with a
  note that the full usage appears after a re-import; the dashboard and the rule
  need the new tables.

### 1.37.0

Calculation instances of copied objects (converter 2.41.0). Layout objects pasted
in FileMaker and steps of duplicated scripts can share one UUID; the import keeps
both copies and gives the copy a replacement UUID
([UUID healing](UUID%20Healing%20and%20Duplicate%20Census.md)). Their formula anchors are still named after the original
UUID, so [CalculationsCatalog](catalog-tables/CalculationsCatalog.md) attached every formula of the group to the
original object: hide conditions, button actions, tooltips, step parameters and
conditional formatting appeared on the wrong object, and rules in
[LayoutObjectConditions](catalog-tables/LayoutObjectConditions.md) pointed to a foreign formula or to none. The owner is
now the copy whose own XML carries the anchor with its hash — the same
attribution [ObjectLinks](object-catalog/ObjectLinks.md) already used, so where-used results do not change.
The active-segment formula of a button bar ("Active Segment → Specify") gets the
calculation role `active_segment` instead of the unknown role `buttonbar`. New
import check `v_check_calc_owner_hash`; `v_check_cf_rules` gains
`empty_chunklist_n` and `fk_hash_mismatch_n`, and `hash_without_fk_n` no longer
counts empty chunk lists.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Only solutions with healed copies change (see `DuplicateAbsorptionDetails`,
  `Heal_Status = 'healed'`). The import warnings about `conditional_format`
  instances without a rule, and about the unknown role `buttonbar`, disappear.

Converter 2.42.0 (no DDL) completes the `active_segment` instances: they carry
the formula as written in `Formula_Text`, and a file exported without DDR info
gets the instance as well (no hash, no references), like the popover and panel
titles. The next import corrects the catalog.

### 1.36.0

Mass events and technical authors in the change metadata (converter 2.39.0).
[ObjectChangeMeta](catalog-tables/ObjectChangeMeta.md) gains three columns: `Burst_ID` groups the stamps of a file
that follow each other with gaps of at most 10 seconds, `Bulk_Event_ID` links a
stamp to its mass event, and `Author_Kind` marks authors that are not developers
(`tool` for the FileMaker Data Migration Tool, `runtime` for WebDirect sessions).
The new table [ChangeBulkEvents](catalog-tables/ChangeBulkEvents.md) lists every mass event — a burst of 25 objects
or more, or a burst written only by a tool — with scope (`file`, or `solution`
for events that span several files within 15 minutes) and kind (`mass_action`,
`tool`, `paste_import`). The detection parameters are in `ChangeBulkConfig`, the
author patterns in `ChangeTechnicalAuthors` (both described on the
[ChangeBulkEvents](catalog-tables/ChangeBulkEvents.md) page). The import check `v_check_change_meta` warns about
stamps without a burst and reports the number of mass events and the share of
stamps inside them. [ScriptCatalog](catalog-tables/ScriptCatalog.md) no longer has the columns
`Last_Modified_By` and `Last_Modified_At`.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Custom queries that still read `ScriptCatalog.Last_Modified_By` or
  `Last_Modified_At` fail with "Referenced column not found" — use
  `Modified_By` / `Modified_At`.
- `Burst_ID` and `Bulk_Event_ID` are renumbered on every import; do not store
  them in your own tables.

Converter 2.40.0 (no DDL) keeps the local variables of clone files apart. Files
created as copies of one another share their script UUIDs, and with them the
scope anchor and the UUID of every local variable. [VariablesCatalog](catalog-tables/VariablesCatalog.md) merged
such variables into one row, so the second file had no variable object of its
own, and the edges of its scripts pointed to the variable of the first file
while still marked as not cross-file. Local and Let-bound variables now get one
row per file; the UUID is unchanged, the identity is `(Object_UUID, File_Name)`
as for every clone object, and each variable edge in [ObjectLinks](object-catalog/ObjectLinks.md) points to
the variable of its own file. Catalogs without clone files are unchanged. New
P6 check `v_check_variable_identity`. The same release gives the steps
Configure Machine Learning Model (202, `reads_field`: the container with the
model file) and Insert Image Caption (241, `sets_field`: the field that receives
the caption) their field role instead of `references_field`, and stops the graph
views from dropping every `reads_field` edge without a subrole — field reads in
calculations, custom functions and script steps were missing from the graph and
the clustering input.

What this means for existing installations:

- The next import corrects the catalog. An incremental import keeps the current
  clustering, which was computed without the recovered edges; rebuild it
  ([fm-graph-cluster](../skills/Skill%20fm-graph-cluster.md) or the rebuild in the web client)
  to include them.
- Custom queries that join `VariablesCatalog` or `ObjectCatalog` to a variable
  UUID alone return one row per clone file — join on the file as well.

### 1.35.0

Change metadata for every object type that carries it (converter 2.38.0). The
`<UUID>` element of almost every object records when it was last changed, by
which user and account, and how often. Until now only scripts, layouts and
relationships kept these values. Fourteen more tables now carry them as raw
columns `Modified_At`, `Modified_By`, `Modified_Account` and `Modifications`:
[BaseTableCatalog](catalog-tables/BaseTableCatalog.md), [TableOccurrenceCatalog](catalog-tables/TableOccurrenceCatalog.md), [FieldsForTables](catalog-tables/FieldsForTables.md),
[ValueListCatalog](catalog-tables/ValueListCatalog.md), [CustomFunctionsCatalog](catalog-tables/CustomFunctionsCatalog.md), [ExternalDataSourceCatalog](catalog-tables/ExternalDataSourceCatalog.md),
[AccountsCatalog](catalog-tables/AccountsCatalog.md), [PrivilegeSetsCatalog](catalog-tables/PrivilegeSetsCatalog.md), [ExtendedPrivilegesCatalog](catalog-tables/ExtendedPrivilegesCatalog.md),
[FileAccessAuthorizations](catalog-tables/FileAccessAuthorizations.md), [CustomMenuCatalog](catalog-tables/CustomMenuCatalog.md), [CustomMenuSetCatalog](catalog-tables/CustomMenuSetCatalog.md),
[ThemeCatalog](catalog-tables/ThemeCatalog.md) and [BaseDirectoryCatalog](catalog-tables/BaseDirectoryCatalog.md). [ScriptCatalog](catalog-tables/ScriptCatalog.md) uses the same
names now (`Modified_By`, `Modified_At`, plus the new `Modified_Account`) and
keeps `Last_Modified_By` / `Last_Modified_At` as copies for one more schema
version; [Layouts](catalog-tables/Layouts.md) gains `Modified_Account`. The new table [ObjectChangeMeta](catalog-tables/ObjectChangeMeta.md)
collects the stamps across all types — one row per object, with a typed
timestamp and a case-insensitive author key — and [CatalogChangeMeta](catalog-tables/CatalogChangeMeta.md) holds
the stamps of the catalogs themselves (one per catalog and one per base table's
field catalog), including the newest object stamp below each catalog. New P6
check `v_check_change_meta`: objects without a stamp, unreadable timestamps and
duplicate keys are warnings; stamps far after the import and the share of stamps
in mass minutes are reported for information.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first.
- Custom queries that read `ScriptCatalog.Last_Modified_By` or
  `Last_Modified_At` keep working; switch them to `Modified_By` /
  `Modified_At` before the next schema version removes the copies.
- Custom queries and dashboards that join two of these tables and select
  `Modified_At`, `Modified_By`, `Modified_Account` or `Modifications` without a
  table alias now fail with "Ambiguous reference to column name" — qualify the
  column (`l.Modified_By`). The layout detail view of the web frontend needed
  this fix itself.

### 1.34.0

Relationships carry their native FileMaker UUID (converter 2.36.0).
[RelationshipCatalog](catalog-tables/RelationshipCatalog.md) reads `<Relationship>/<UUID>` into the new column
`Rel_UUID` — constant across all predicate rows of a relationship — and keeps
the change metadata of the same element as raw columns `Modified_At`,
`Modified_By`, `Modified_Account` and `Modifications`. [ObjectCatalog](object-catalog/ObjectCatalog.md) and all
relationship edges (`left_table`, `right_table`, `left_field`, `right_field`,
`sort_field`, `sorts_by_valuelist`) are keyed on that UUID instead of the
composite import key `rel_<Rel_ID>_<File_Name>`; the composite key remains only
as fallback for exports without `<UUID>`, which no supported SaXML version
produces. Identity is `(Object_UUID, File_Name)` as for every native type —
clone files may share a relationship UUID. Two relationships with the same UUID
inside one file are re-keyed like any other duplicate
([UUID healing](UUID%20Healing%20and%20Duplicate%20Census.md), discriminator `rel_id=<n>`).
The relationship detail view now shows the real UUID (it showed a key of the
form `<Rel_ID>_<File_Name>`), and searching a relationship's FileMaker UUID
finds it. New P6 check `v_check_relationship_uuid`.

What this means for existing installations:

- The first import after the update is a full rebuild (schema version change)
  and takes correspondingly longer; clustering is rebuilt with it. For a
  single-file import, run a batch import first — a single-file run against the
  old catalog stops and asks for it.
- Custom queries and dashboards that build `'rel_' || Rel_ID || '_' || File_Name`
  no longer match [ObjectCatalog](object-catalog/ObjectCatalog.md) or [ObjectLinks](object-catalog/ObjectLinks.md). Use
  `RelationshipCatalog.Rel_UUID`, or join `ObjectCatalog` on
  `Object_Type = 'Relationship' AND Object_ID = Rel_ID AND File_Name = …`.
- Saved links to relationships (`/object/rel_…`) no longer resolve. Open the
  relationship again through the search (by name or by its UUID).

Converter 2.37.0 (no DDL) makes every chunked import build the same catalog as
an unsplit run. Where the chunks of a file are written into one database one
after the other — `--split` on the classic path and the single-file import —
later chunks reset results of the main chunk: [FileOptionsCatalog](catalog-tables/FileOptionsCatalog.md) lost its
row (and with it the `auto_login_account` and `default_layout` edges), the
duplicate census counted no records, and the original ↔ replacement mapping of
[UUID healing](UUID%20Healing%20and%20Duplicate%20Census.md) stayed empty. Each chunk now
writes only the tables of its own catalog. A turbo batch without sub-chunking
(`FM_SUBCHUNK=0`) lost every layout; the turbo engine now always gives the
layout catalog a chunk of its own. An incremental import (`--changed-only`)
clears the census details of every catalog it reads again, not only those of
scripts. Two new P6 checks report catalogs that still carry such gaps, both as
warnings with a re-import hint: `v_check_census_integrity` (a catalog holds more
rows than the census counted, or has no census row) and
`v_check_file_options_coverage` (a file without a [FileOptionsCatalog](catalog-tables/FileOptionsCatalog.md) row).

What this means for existing installations:

- Catalogs built by the standard batch import (command line or web frontend)
  did not lose rows. The first import after the update converts every file
  again because the converter version changed; that also removes outdated
  census details an earlier incremental import may have left.
- Files last imported with `--split`, as a single file or with `FM_SUBCHUNK=0`
  are repaired by that full conversion. A single-file import repairs only its
  own file; the two new checks name every file that is still affected.

### 1.33.0

Button and popover-button labels (converter 2.33.0). [LayoutObjects](catalog-tables/LayoutObjects.md) reads
its text, label and title columns through exactly one XML path per `@kind`
instead of a fallback chain: `Text_Content` now carries the label of buttons
(kind 10) and popover buttons (kind 14) — it was NULL for them, although
FileMaker evaluates anchors typed into a label at runtime — and the new column
`Title_Calculation_Text` holds the title formula of popover panels and tab
panels (the popover-panel title used to stand in `Text_Content`). The typed
anchors now resolve like in a text object: merge fields from the label text
(`XMLLayoutReferences.Ref_Source = 'label_text'`, `displays_field` with subrole
`label_text`; FileMaker never writes a `FieldList` for buttons), merge
variables, and layout calculations `<<ƒ:…>>` — through the DDR anchor where
FileMaker wrote one, otherwise as a `display_calculation` instance with the
subrole `LabelText_<i>` whose references are matched from the formula text.
[LayoutObjectSymbols](catalog-tables/LayoutObjectSymbols.md) gains `Is_Evaluated`: a `{{symbol}}` in a label is
listed but never evaluated, so it gets no `displays_symbol` edge. Panel-title
instances carry their `Formula_Text`. New P6 check `v_check_layout_text_paths`.
The same release (converter 2.32.0, no DDL) stops FileMaker 26's padded
`DisplayCalculations` anchors from producing edges: the twelve anchors of a
layout calculation repeat the first slot's hash, and the hash-based resolution
gave every padding slot its own copy of the field and function edges.
Converter 2.34.0 (no DDL) completes the labels for external table occurrences:
a typed anchor whose table occurrence is external resolves into the file that
holds the base table, found through the base table's UUID, the file names in the
data source's path and its name. When that file is not part of the import, the
anchor stays unresolved without an edge and without a finding (new P6 check
`v_check_label_anchor_external`).
Converter 2.35.0 (no DDL) links custom-menu items to the scripts they run: an
item whose action performs a script gets the edge `triggers_script` with the
subrole `menu_action`, so a script started only from a custom menu no longer
looks unused. The target is found through the script ID in the file the data
source names, because a cross-file reference carries a proxy UUID. Items with
a constant overridden title are named after it. New P6 checks
`v_check_menu_action_unresolved` and `v_report_menu_action_unlinked`.

### 1.32.0

Built-in functions normalized against the standard reference (converter 2.29.0).
FileMaker writes `Get` parameters localized in DDR-Info and files the
sub-parameter as a `FunctionRef` chunk of its own, so a single `Get` parameter
fell apart into up to three catalog objects (`Get(PageNumber)` ·
`Get(Seitennummer)` · `Seitennummer`) with three separate where-used answers.
The identity of a built-in is no longer the token **as written in the formula**
but the canonical English name of the reference: `Object_Name` is now
language-independent (the localized display name stays a matter of
`?enrich=<lang>`), and symbol and formula usages meet on the same node. Three
additive structures carry it: [BuiltinFunctionIdentity](catalog-tables/BuiltinFunctionIdentity.md) (one row per resolved
node — reference ID, canonical name, namespace), [BuiltinTokenResolution](catalog-tables/BuiltinTokenResolution.md) (one
row per occurring token *form*, mapping the old identity string to the node) and
the lookup view `v_builtin_token_lookup`. The UUID formula is unchanged and
only gets a canonicalized input, so a node whose token was already canonical
English keeps its UUID; a token the reference does not know (`Get` itself,
`True`/`False`/`and`/`or`/`not`/`Bold`, the JSON type constants, functions newer
than the bundled reference) keeps its name-based identity and gets no identity
row.

### 1.31.0

Field entry behaviour and its formula (converter 2.27.0). [LayoutObjects](catalog-tables/LayoutObjects.md)
gains `Entry_Options_Raw` (the raw mask from `<Field><Options>`), the derived
per-mode columns `Entry_Browse` / `Entry_Find` with the vocabulary `allow` |
`select_only` | `view_only` | `by_calculation`, and `Entry_Calculation_Text`
from `<CanEntryCalc>` — only SaXML 2.3.0.0 writes that formula, v2.2.3.0 omits
it while keeping the state bits. New calculation role `field_entry`: FileMaker
files the chunk list of the entry formula under the **same** DDR key
`_<ObjectUUID>_Hide` as the hide condition and writes only one of the two, which
used to produce a "Hide Condition" without formula text that carried the entry
formula's edges while the real hide condition lost its evidence. The anchor is
now assigned by comparing the formula text; the anchorless formula keeps its
instance without edges. Since converter 2.30.0 those edges are re-tagged to
`field_entry` after the assignment (no DDL).

### 1.30.0

Table comment (converter 2.26.0): [BaseTableCatalog](catalog-tables/BaseTableCatalog.md) gains `BT_Comment` from
`<BaseTable comment="…">` — both SaXML profiles, empty becomes NULL. It backs
the `table_comment_inventory` custom query and the comment line of the base-table
detail view.

### 1.29.0

Dormant field definitions (SaXML 2.3.0.0, converter 2.25.0). FileMaker 26
exports **disabled** auto-enter calculations, lookups and validation
calculations (`<Calculated enable="False">`, `<Looked_up … enable="False">`);
FileMaker ≤ 22 omits them entirely. [FieldsForTables](catalog-tables/FieldsForTables.md) gains `AE_Calc_Enabled`,
`Lookup_Enabled`, `Validation_Calc_Enabled` and
`Validation_Message_Calc_Enabled` (NULL = attribute absent = active). A dormant
slot keeps its calculation instance ([CalculationsCatalog](catalog-tables/CalculationsCatalog.md) `Is_Enabled =
FALSE`, `has_calculation` stays) but produces **no** operational edges and no
[VariableUsages](catalog-tables/VariableUsages.md) — where-used without phantoms, and parity with the
FileMaker 22 export. New P3 table [FieldDisplayNames](catalog-tables/FieldDisplayNames.md) (the JSON elements of the
display-names formula: key → label or formula). In
[CalcsForCustomFunctions](catalog-tables/CalcsForCustomFunctions.md), a function without `<Calculation>` now gets a NULL
row under **both** profiles (previously `saxml22` only). [LayoutParts](catalog-tables/LayoutParts.md)
`Part_Type` for `kind=5` is canonicalized to `Trailing Sub-summary` — FileMaker
≤ 22 exports the Claris mislabel `Trailing Grand Summary`, and `Definition_Type`
keeps the raw value.

### 1.28.0

**SaXML profiles — the version-explicit import pipeline** (converter 2.24.0).
The driver reads the root attribute `FMSaveAsXML/@version` of every file and
derives a profile from it: `saxml22` for 2.1.0.0 – 2.2.x (FileMaker 19–22),
`saxml23` from 2.3.0.0 on (FileMaker 26). The profile is persisted in
[FilesCatalog](object-catalog/FilesCatalog.md) (`SaXML_Version`, `SaXML_Profile`) and [XMLMetadata](catalog-tables/XMLMetadata.md)
(`SaXML_Profile`). Extractions that exist in only **one** SaXML form live in
marker blocks of the Phase-1 template which the driver filters onto the file's
profile in every mode — no double read, no extract-then-discard. This replaces
the structure-tolerant dual extraction of [1.4.1](#141) with an explicit version
switch. Carried by the same bump: [OptionsForValueLists](catalog-tables/OptionsForValueLists.md) per profile (top-level
section vs. the embedded `<ValueList>` node), [CalcsForCustomFunctions](catalog-tables/CalcsForCustomFunctions.md) per
profile (folders and separators no longer get a row under either),
[FieldsForTables](catalog-tables/FieldsForTables.md) gains `Field_Annotation`, `Field_DisplayNames_Enabled`,
`DisplayNames_Calc_Text` and `DisplayNames_Calc_Hash` (SaXML 2.3.0.0; new
calculation role `display_names`, DDR suffix `_5`), the new table
[LayoutTableViewColumns](catalog-tables/LayoutTableViewColumns.md) (`saxml23` only; edge Layout → Field
`displays_field`/`table_view_column`), and the staging table
`DDR_DisplayCalcAnchors23` — FileMaker 26 always pads the
`DisplayCalculations` list to 12 anchors, and stage P1d promotes only the slots
below the object's `<<ƒ:…>>` token count. See [the SaXML version notes](../xml/XML.md#version-notes-saxml-v22-and-v23).

### 1.27.0

Display-calculation gaps of the merge family closed. New P1 table
[DDR_ChunkListContexts](catalog-tables/DDR_ChunkListContexts.md): the context table occurrence and chunk count of every
ChunkList anchor in DDR-Info — including **empty** ChunkLists, which appear
nowhere else in the export. New P3 table [LayoutObjectSymbols](catalog-tables/LayoutObjectSymbols.md): the `{{…}}`
symbol inventory per text layout object (deliberately without where-used
edges). [CalculationsCatalog](catalog-tables/CalculationsCatalog.md) gains `Result_Type` (the result type from the
`%X:` prefix of a layout formula, default Text); `display_calculation`
instances gain `Formula_Text` (the localized raw formula recovered from
`Text_Content`) and their context TO. Two documented FileMaker DDR defects are
compensated: `%X:` mis-chunks (a `VariableReference` chunk where a `FieldRef`
belongs) no longer produce phantom variables — the field reference is rescued
against the context TO; empty `DisplayCalculations` ChunkLists get a fallback
instance plus field edges derived from `Text_Content`.

### 1.26.0

`ScriptTriggers.Trigger_Parameter_Text`: the structural plain text of a
trigger's parameter calculation, extracted per trigger on all three owner
levels (file, layout, layout object). It fills `Formula_Text` of the
`script_trigger_parameter` calculation instances, provides per-trigger fallback
instances for files without DDR-Info (`Calc_Kind_Raw = 'ScriptTrigger_<id>'`),
and feeds the candidate edges `reads_field · transaction_parameter_field` for
the OnWindowTransaction parameter field (name candidates, file-local).

### 1.25.0

Conditional formatting as structured rules: new table
[LayoutObjectConditions](catalog-tables/LayoutObjectConditions.md) — one row per rule, extracted depth-anchored from
the object payload so container nesting can never double-count. Carries the
raw condition type (formula or value operator), the enable bit, the condition
formula (for value-based rules the equivalent self formula FileMaker
serializes alongside), the value operands, the applied format as raw CSS, and
a foreign key to the rule's calculation instance (role `conditional_format`,
matched via `Calc_Kind_Raw = 'Condition_<N>'`). New P6 guard view
`v_check_cf_rules` (membercount and FK coverage).

### 1.24.0

`ScriptTriggers` completion: three new columns. `Trigger_FindMode` and
`Trigger_PreviewMode` — SaXML writes only the *activated* modes per trigger,
so all three mode flags are needed to tell browse-only from browse+find
apart. `Trigger_ScriptParameter_FieldName` — the OnWindowTransaction
attribute naming the field whose content FileMaker includes in the JSON
script parameter (a late-bound name reference without table qualification).

### 1.23.0

int32 hardening of all XML-fed numeric columns. FileMaker serializes some
numeric slots as unsigned 32-bit values — most prominently `4294967295`
(UINT32_MAX), the unsigned representation of a `-1` sentinel — which overflow a
32-bit `INTEGER` column. The XML reader (webbed) hard-aborts the **entire file
scan** on the first such value (upstream issue #102; the abort also applies
when the column type is declared explicitly, in DOM and SAX mode alike), so a
single sentinel value could fail the import of a whole file. All `INTEGER`
declarations fed from XML values were therefore widened to `BIGINT`: the
`read_xml` column specifications and their target DDL in
[TableOccurrenceCatalog](catalog-tables/TableOccurrenceCatalog.md) (`Box_Height`, `Coord_*`, `Color_*`),
[FieldsForTables](catalog-tables/FieldsForTables.md) (`Max_Repetitions`, `Validation_MaxChars`),
[ScriptCatalog](catalog-tables/ScriptCatalog.md) (`Option_Bitmask`), [Layouts](catalog-tables/Layouts.md) (`L_Width`,
`Modifications`), [AccountsCatalog](catalog-tables/AccountsCatalog.md) (`Account_Kind`),
[PrivilegeSetsCatalog](catalog-tables/PrivilegeSetsCatalog.md) (`Other_Value`) and [CustomMenuItemCatalog](catalog-tables/CustomMenuItemCatalog.md)
(`Item_Index`), plus the extraction casts behind [StepsForScripts](catalog-tables/StepsForScripts.md)
(`Step_Index`, `Step_ID`), [LayoutParts](catalog-tables/LayoutParts.md) (`Part_*`), [LayoutObjects](catalog-tables/LayoutObjects.md)
(`Object_Kind`, `Bounds_*`, `Z_Order`), [StepCalculations](catalog-tables/StepCalculations.md) (`Step_Index`,
`Step_ID`, `Calc_Position`) and [VariableUsages](catalog-tables/VariableUsages.md) (`Step_Index`) — including
the SAX streamify overrides and the P2 reference tables. Sentinel values now
import verbatim (`4294967295` is stored as-is; raw = what the export said) —
with one documented semantic exception: [FieldsForTables](catalog-tables/FieldsForTables.md)
`Validation_MaxChars` normalizes the sentinel to `NULL` ("no character limit",
the same state as validation without a configured maximum), because the value
is FileMaker's encoding of "unlimited", not a real limit. Only this slot is
normalized; a new guard check (`v_check_numeric_sentinels`, phase 6) warns —
without changing data — if a future export ships an implausible value (> 10⁹)
that the normalization did not recognize.
Deliberately unchanged: the static curated maps (`ScriptStepRoleMap`,
`ScriptStepControlMap`), which are not XML-fed. Pure type widening plus the
one normalization above, no new columns or tables; the bump forces the rebuild
that renews the column types.

### 1.22.0

Calculations become first-class objects: the new [CalculationsCatalog](catalog-tables/CalculationsCatalog.md) holds one row per calculation **instance** (identity Owner × `Calc_Role` × `Calc_Index` — structural, never the content hash), as the union of the DDR calculation anchors and the structural slots the export carries even without DDR-Info. Every instance is registered in [ObjectCatalog](object-catalog/ObjectCatalog.md) as `Object_Type` [Calculation](object-types/Calculation.md) and anchored to its owner via the new containment role `has_calculation` (never counts as usage). The canonical usage layer is untouched: the owner-projected edges stay authoritative, *Calculation → target* exists only as the derived view `v_calculation_links` — no duplicate edges, no graph growth (structural links never enter the logical graph). Slot precision on the field edges: AutoEnter references now carry `Link_Subrole` `auto_enter`, the custom-message calc of a validation carries `validation_message` (both previously indistinguishable from their sibling slot). Gap closure: `ScriptTriggers` newly persists `Trigger_XML` for layout-/file-level triggers, and P2 harvests their parameter calcs — objects referenced only in a layout-/file-trigger parameter finally appear in where-used. The former analysis table `v_calc_anchors` continues as a materialized facade over the new catalog (same columns, DDR-anchored rows). New table + new column + content correction to [ObjectLinks](object-catalog/ObjectLinks.md) → version bump.

### 1.21.0

The Classic theme becomes visible: SaXML encodes it as an **empty** `<LayoutThemeReference/>` (no id/name/UUID), so `L_Theme_*` stayed NULL for every Classic layout and Classic appeared unused in every file. New resolved columns `Layouts.L_Theme_Resolved_Name`/`_UUID` (derived in P3: empty reference → `com.filemaker.theme.classic`, UUID resolved via the theme *name*, never the file-local id); the `uses_theme` link and the P6 expectation now build on the resolved UUID. Raw columns stay untouched ("raw = what the export said"). Content correction to [ObjectLinks](object-catalog/ObjectLinks.md) → version bump.

### 1.20.0

Perform Script on Server becomes visible on the graph edge: `calls_script` links created from a *Perform Script on Server* step now carry the [Link_Subrole](object-catalog/Link%20Roles%20and%20Subroles.md) `on_server` (step 164) or `on_server_callback` (step 210) — the callee runs server-side. Deliberately a **subrole, not a new role**: `calls_script` stays the one call role, so where-used queries, call chains and the graph are unaffected; the execution context is a qualifier, like the calc-slot subroles. Ordinary Perform Script calls keep `NULL`. "By name" callsites (the target script name is computed at runtime) have no static target and therefore no edge — their expression is available in `StepCalculations`. Content correction to [ObjectLinks](object-catalog/ObjectLinks.md) → version bump.

### 1.19.0

UUID healing: intra-file duplicate UUIDs — the same UUID on two different objects of one file, typically a copy-paste artifact — no longer collapse silently in the import upserts. Every duplicate twin survives with a **deterministic synthetic replacement UUID** (an md5 hash over the catalog, file, original UUID and the object's internal FileMaker ID); the twin with the smallest internal ID keeps the original UUID. The full mechanics, guarantees and limits are documented in [UUID Healing and Duplicate Census](UUID%20Healing%20and%20Duplicate%20Census.md).

Schema surface of the bump: the P2 reference tables (`XMLStepReferences`, `XMLLayoutReferences`, `XMLCalcReferences`) additionally extract `Ref_ID` — the internal `@id` of each reference element (SaXML references are `id`+`name`+`UUID` triples) — plus `TO_Ref_ID` for field references, whose `@id` is only table-local. [DuplicateAbsorptionDetails](UUID%20Healing%20and%20Duplicate%20Census.md) gains `Healed_UUID`, `Heal_Status` and `Discriminator`, turning the census into the persistent original↔replacement mapping. Healing runs in the upsert CTEs of the main catalogs and (intra-chunk plus a merge-point follow-up pass) in the sub-chunked heavy catalogs; a new cascade template `convert_xml_01b_heal_cascade.sql` propagates healed parent UUIDs into dependent extracts, and a P4 rewrite stage distributes incoming references onto the correct twin via `Ref_ID`. Replacement UUIDs are chunking-invariant; FileMaker's double-serialization and chunk-overlap duplicates still collapse (correctly); on duplicate-free corpora the build stays run-to-run bit-identical. The escape hatch `FM_UUID_HEAL=0` restores the old absorb-and-census behavior.

### 1.18.0

Clone scoping via declared data sources: importing a file *together with its clone* (same internal file name pattern, e.g. `_dev` copies) could produce phantom edges — a reference fanning out to every file that carries the target UUID. A new P4 table `DataSourceFileMap` resolves each declared external data source `(File_Name, DS_UUID)` to the imported target file (by data-source name, else by walking the declared path list in FileMaker's search order); the [ObjectLinks](object-catalog/ObjectLinks.md) build scopes base-table targets to the declared source file, and a generic *prefer-declared-source* post-pass removes edges that fan out over several files when exactly one of them is the declared data source. A new P6 check view `v_check_phantom_links` guards the result. Content correction to [ObjectLinks](object-catalog/ObjectLinks.md) → version bump; clone-free corpora stay bit-identical.

### 1.17.0

Duplicate census completed: [DuplicateAbsorptionDetails](UUID%20Healing%20and%20Duplicate%20Census.md) gains context and plain-text columns (`Parent_Name`, `Position`, `Display_Text`, `Payload_XML`) — at this stage absorbed objects were still missing from the catalog, and these columns were the only trace by which a developer could find them in the solution. Detail capture is extended to [StepsForScripts](catalog-tables/StepsForScripts.md), [Layouts](catalog-tables/Layouts.md) and [LayoutObjects](catalog-tables/LayoutObjects.md), where the census now counts genuine copy-paste duplicates (same UUID, different internal object IDs) separately from FileMaker's benign double serialization of the same object. New table `MergeAbsorptions` persists what the chunk-merge deduplicates. This monitoring layer is what [1.19.0](#1190) later builds the healing on.

### 1.16.0

Second hardening of `StepsForScripts.Calculation_Text` extraction: additionally excludes calculations inside `<Bounds>` — for window steps without a name calculation (New Window, Go to Related Record with the "New window" option) the first-calculation XPath previously grabbed a window *geometry* expression, reporting a window height as the supposed window name. The column semantics ("first calculation in document order, excluding repetition and geometry slots") are now explicit. Additionally (P3, additive): new table `StepCalculations` — *all* positioned calculations per step with their slot context (parent element: name, height, URL, typed parameters, …) and `Calc_Position` — and the derived column `StepsForScripts.Opens_Window` (New Window always, Go to Related Record when a `<WindowReference>` option is present).

### 1.15.0

[CustomFunctionsCatalog](catalog-tables/CustomFunctionsCatalog.md) gains `Folder_Type` (the raw `isFolder` value, `True` or `Marker`), `Is_Separator` and `Sequence_ID` — the same three columns [ScriptCatalog](catalog-tables/ScriptCatalog.md) and [Layouts](catalog-tables/Layouts.md) already carried. FileMaker stores the folders and separators of the Manage Custom Functions dialog as ordinary `<CustomFunction>` entries, so until now they were indistinguishable from real custom functions: they counted in every custom-function metric, and because a folder row has no parameter list it looked exactly like a parameterless function to any signature check. `Sequence_ID` is the position in XML order, not `CF_ID` (which is creation order) — the folder tree is encoded as a flat opening/closing sequence, so reconstructing it requires document order. The `FolderHierarchy` view gained its third branch accordingly, and [ObjectCatalog](object-catalog/ObjectCatalog.md) now keeps folder and separator rows out of the `CustomFunction` block and promotes the folders to `Object_Type = 'Folder'` with `Source_Table = 'CustomFunctionsCatalog'`, which gives custom functions inside a folder a `parent_folder` link like scripts and layouts have. In the reference corpus this moves 6 of 14 rows out of the `CustomFunction` count: 8 real functions remain, 3 folders become Folder objects, 3 end-of-folder markers stay bookkeeping rows.

The same bump curates 26 step types in the internal `ScriptStepRoleMap`, which assigns a [link role](object-catalog/Link%20Roles%20and%20Subroles.md) per step ID for script-to-field references: the Insert family, the data-file API, the AI steps and a handful of singles such as Cut, Check Selection and Install Plug-In File. Uncurated step types fall back to `references_field`, which preserves where-used but loses the differentiated role — a pipeline check reports the remainder, and it is now empty. Two things are worth knowing when reading that map. Five AI steps carry a source field *and* a target field in the same step (for example Insert Embedding in Found Set); the map holds one role per step ID and the reference extraction records field references without their originating option, so those five are deliberately mapped to `references_field` rather than to an invented dominant role. And the option type in the [fm-spec](../Wiki/fm-spec.md) reference describes the XML shape, not the data direction: Write to Data File carries its field as a `target` option although the field is *read* — its label is "Data source" — so its role is `reads_field`.

### 1.14.0

`ScriptStepType` entries in [ObjectCatalog](object-catalog/ObjectCatalog.md) are now also derived from `LayoutObjectSteps`, not only from [StepsForScripts](catalog-tables/StepsForScripts.md). A step type used *exclusively* by a button-embedded step previously had no catalog entry, so the step-name link in the button detail view resolved to "not found". Rows only, no new columns — the bump exists because only a version bump forces the rebuild that backfills the missing rows.

### 1.13.0

Extraction fix for `StepsForScripts.Calculation_Text`: the previous XPath took the *first* `<Calculation>` in document order, which for steps with a **calculated repetition** on the target field returned the repetition expression instead of the actual calculation. The path now excludes calculations inside `<repetition>` (affected Set Field, Replace Field Contents, Insert Calculated Result, Insert from URL and others). Content correction of an existing column.

### 1.12.1

The [ObjectCatalog](object-catalog/ObjectCatalog.md) display name for themes now uses `Theme_Display` (falling back to the internal name) — detail views, references and the graph show "Apex Blue" instead of `com.filemaker.theme.apex_blue`. Display semantics only; links are UUID-based and unaffected.

### 1.12.0

[ThemeCatalog](catalog-tables/ThemeCatalog.md) gains the `Theme_Display` column from `<Theme @Display>` — the localized display name of the theme as the FileMaker UI shows it, alongside the internal `name`.

### 1.11.0

[Layouts](catalog-tables/Layouts.md) gains five boolean columns decoded from the bit-packed `<Options>` integer: `Auto_Save_Changes`, `Show_Field_Frames`, `Frame_Current_Record_Only`, `Show_Current_Record_List`, `Quick_Find_Enabled` (the layout's "General" options). The bit decoder was verified against calibration layouts with exactly one option toggled each. Derived from `Options_Raw`; NULL for folders/separators.

### 1.10.0

Field-option coverage: [FieldsForTables](catalog-tables/FieldsForTables.md) gains 14 columns. Validation: `Validation_AlwaysValidate`, `_StrictType`, `_MaxChars`, `_Range_From/_To`, `_Calc_Text`/`_Calc_Hash` (validate by calculation), `_Message`, `_Message_Calc_Hash`. Storage: `Storage_IndexLanguage(_ID)` (default index language from `<Storage><LanguageReference>`). Summary: `Summary_RestartEachGroup`, `Summary_RepetitionMode`. New link role `validates_by_calc` (Field → Field/CustomFunction via the validation-calc chunks) — closes the where-used gap for objects referenced only inside a field validation.

### 1.9.0

Layout metadata: [Layouts](catalog-tables/Layouts.md) gains five columns — `Is_Hidden` (from `<Options @hidden>`, the inverted "Include in layout menus" switch), `L_Theme_Base` and the author metadata `Modified_By`, `Modified_At`, `Modifications` from the `<UUID>` element attributes.

### 1.8.0

Layout view options: [Layouts](catalog-tables/Layouts.md) gains `Options_Raw`, `View_Form/List/Table_Available` and `Default_View`. The available views and the default view are encoded in the bit-packed `<Options>` integer of the layout tail (no explicit XML element); the decoder was calibrated against reference layouts. `Options_Raw` is kept so later bit derivations need no re-import.

### 1.7.0

Button-embedded script steps become readable like regular steps: (a) [DDR_ScriptSteps](catalog-tables/DDR_ScriptSteps.md) no longer collapses UUID-less step-text records (button-embedded steps) onto an empty key — they fall back to a hash-based key, so the plain text resolves via the `DDRREF` hash; (b) new Phase-2 table `LayoutObjectSteps` materializes each button's embedded `action/Step` (step ID/name/enabled/text hash) so the read-only API can render it as tokens without XML parsing.

### 1.6.1

[RelationshipCatalog](catalog-tables/RelationshipCatalog.md) now captures relationships whose predicate fields live on **external** table-occurrence sides. The previous UUID-required filter discarded the *entire* relationship when a predicate field belonged to another file (empty `FieldReference/@UUID`) — 17 % of the reference corpus was missing. Resolution now runs structurally via `(Field_TO_UUID, Field_ID)`; a new P6 check view reports residuals. Extraction semantics only, no schema change — bumped to force the data-gaining rebuild.

### 1.6.0

Value-list reference coverage and import monitoring (reconstructed from the commit, no header changelog entry): custom sorts by value list are extracted from all four carriers (Sort Records step, portal sort, button-embedded sort step, relationship sort) into the new `sorts_by_valuelist` link role; external value lists (`<Source value="External">`) are resolved across files into `source_valuelist` / `data_source` links via the `External_*` columns of [OptionsForValueLists](catalog-tables/OptionsForValueLists.md). New census tables `DuplicateAbsorptions`/`DuplicateAbsorptionDetails` plus P6 checks detect silently absorbed duplicate-UUID source objects.

### 1.5.2

[FileOptionsCatalog](catalog-tables/FileOptionsCatalog.md) gains six columns from the Metadata branch: `Save_Password_Keychain`/`_RequireMobile` (stored-credentials policy — security-relevant, independent of the auto-login) and `PageSetup_Orientation`/`_Scale`/`_Width`/`_Height` (print defaults, extracted but not surfaced in the GUI).

### 1.5.1

Layout menu sets and sub-summary break fields: [Layouts](catalog-tables/Layouts.md) gains `L_MenuSet_ID/_Name/_UUID` (built-in default normalized to NULL), [LayoutParts](catalog-tables/LayoutParts.md) gains `Part_Seq` plus the `Break_Field_*`/`Break_TO_*` columns, with `Part_Seq` added to the primary key — multiple parts of the same kind no longer collapse. New link roles `uses_menuset` (Layout → CustomMenuSet) and `breaks_on_field` (LayoutPart → Field).

### 1.5.0

The first big coverage push: [FieldsForTables](catalog-tables/FieldsForTables.md) gains 18 columns (`Validation_*`, `Storage_*`, `Serial_*`, `Summary_*`), [Layouts](catalog-tables/Layouts.md) gains `L_TO_UUID`, `L_Width` and the `L_Theme_*` columns, and the new table [FileOptionsCatalog](catalog-tables/FileOptionsCatalog.md) lands (encryption, minimum version, login/auto-login, start layout, sharing visibility). New link roles: `grants_privilege`, `uses_theme`, `installs_menuset`, `parent_layout` (LayoutPart), `uses_valuelist` (validation subrole), `summarizes_field`, `default_layout`, `auto_login_account`.

### 1.4.1

[CalcsForCustomFunctions](catalog-tables/CalcsForCustomFunctions.md) extraction also handles SaXML v2.3.0.0 (FileMaker 26), where the `<Calculation>` is embedded inside each `<CustomFunction>` instead of a separate branch — a structure-tolerant dual extraction from a single parse, with no version switch (see [XML CustomFunctionsCatalog](../xml/catalogs/XML%20CustomFunctionsCatalog.md)).

### 1.4.0

Three new tables: [FileAccessAuthorizations](catalog-tables/FileAccessAuthorizations.md), [CustomMenuSetCatalog](catalog-tables/CustomMenuSetCatalog.md) and [LibraryReferences](catalog-tables/LibraryReferences.md) (additive; the existing 41 tables unchanged). Menu sets are registered in [ObjectCatalog](object-catalog/ObjectCatalog.md) and linked to their member menus (`contains_menu`).

### 1.3.0

Relationship sort definitions (reconstructed from git): [RelationshipCatalog](catalog-tables/RelationshipCatalog.md) gains the per-side `*_Sort_Enabled`/`*_Sort_Fields`/`*_Sort_Field_*` columns and the `sort_field` link role — a relationship's sort fields now appear in the field's where-used. Includes a fix for the join-predicate field resolution.

### 1.2.0

Multi-predicate relationships (reconstructed from git): relationships are stored **per join predicate** with the new `Predicate_Index` column — multi-field joins previously lost all but one predicate. [RelationshipCatalog](catalog-tables/RelationshipCatalog.md) and the `left_field`/`right_field` links have carried one pair per predicate since.

### 1.1.0

The conversion pipeline is split into six SQL phases (P1 Extract … P6 Validate) with one template per phase, together with the `--split` option for large exports (reconstructed from git; formerly a single `convert_xml.sql`). The phase architecture is what the [Katana engine](../Wiki/katana-engine.md) later builds on.

### 1.0.0

Schema versioning itself (reconstructed from git): the `SchemaInfo` table, the `@SCHEMA_VERSION` marker in the Phase-1 template and the automatic rebuild — on version mismatch the pipeline discards and rebuilds the catalog (force-rebuild), so schema drift can never produce silently inconsistent databases.
