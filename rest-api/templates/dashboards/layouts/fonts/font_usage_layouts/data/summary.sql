-- One row: the tiles of the layout list and the counts of its chips.
--   layouts       layouts with a matching use (the list without "many fonts")
--   many_layouts  of these, layouts with more named fonts than font_max
--   uses / files  matching font uses and their files
--   chip_src_*    layouts per source under all other filters (source chips)
--   chip_*        layouts per object type under all other filters (type chips)
-- A chip counts the rows of the layout list a click on it yields: layouts with
-- at least one matching use, and with "many fonts" on only those above font_max.
WITH
--#include shared/rows.sql
matching AS (
    SELECT * FROM fr_m
    WHERE m_file AND m_theme AND m_font AND m_size AND m_face AND m_source
      AND m_otype AND m_layout AND m_search
),
per_layout AS (
    SELECT r.File_Name, r.layout_uuid,
           count(DISTINCT r.font_key) FILTER (WHERE r.source <> 'default') AS fonts
    FROM fr_m r
    SEMI JOIN matching h ON h.File_Name = r.File_Name AND h.layout_uuid = r.layout_uuid
    GROUP BY r.File_Name, r.layout_uuid
),
-- the layouts "many fonts" leaves in the list (named fonts over the whole layout)
in_list AS (
    SELECT f.File_Name, f.layout_uuid
    FROM (SELECT File_Name, layout_uuid,
                 count(DISTINCT font_key) FILTER (WHERE source <> 'default') AS fonts
          FROM fr_m GROUP BY File_Name, layout_uuid) f, fr_p
    WHERE fr_p.p_many IS NULL OR f.fonts > fr_p.p_font_max
),
src AS (
    SELECT r.source, r.File_Name || chr(31) || r.layout_uuid AS lk
    FROM fr_m r
    SEMI JOIN in_list i ON i.File_Name = r.File_Name AND i.layout_uuid = r.layout_uuid
    WHERE m_file AND m_theme AND m_font AND m_size AND m_face AND m_otype AND m_layout AND m_search
),
typ AS (
    SELECT r.otype, r.File_Name || chr(31) || r.layout_uuid AS lk
    FROM fr_m r
    SEMI JOIN in_list i ON i.File_Name = r.File_Name AND i.layout_uuid = r.layout_uuid
    WHERE m_file AND m_theme AND m_font AND m_size AND m_face AND m_source AND m_layout AND m_search
)
SELECT
    (SELECT count(*) FROM per_layout)                                    AS layouts,
    (SELECT count(*) FROM per_layout, fr_p WHERE fonts > fr_p.p_font_max) AS many_layouts,
    (SELECT p_font_max FROM fr_p)                                        AS font_max,
    (SELECT count(*) FROM matching)                                      AS uses,
    (SELECT count(DISTINCT File_Name) FROM matching)                     AS files,
    (SELECT count(DISTINCT lk) FILTER (WHERE source <> 'default') FROM src)        AS chip_src_named,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'local') FROM src)           AS chip_src_local,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'local_redundant') FROM src) AS chip_src_local_redundant,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'style') FROM src)           AS chip_src_style,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'theme') FROM src)           AS chip_src_theme,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'rich_text') FROM src)       AS chip_src_rich_text,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'chart') FROM src)           AS chip_src_chart,
    (SELECT count(DISTINCT lk) FILTER (WHERE source = 'default') FROM src)         AS chip_src_default,
    (SELECT count(DISTINCT lk) FROM src)                                           AS chip_src_all,
    (SELECT count(DISTINCT lk) FROM typ)                                           AS chip_all,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'text') FROM typ)             AS chip_text,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'field') FROM typ)            AS chip_field,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'dropdown') FROM typ)         AS chip_dropdown,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'popup') FROM typ)            AS chip_popup,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'checkbox') FROM typ)         AS chip_checkbox,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'radio') FROM typ)            AS chip_radio,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'calendar') FROM typ)         AS chip_calendar,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'button') FROM typ)           AS chip_button,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'tab') FROM typ)              AS chip_tab,
    (SELECT count(DISTINCT lk) FILTER (WHERE otype = 'chart') FROM typ)            AS chip_chart;
