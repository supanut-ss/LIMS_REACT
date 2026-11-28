/* mst.v_mst_item - item with its QC profile and base unit, for grids and lookups (bsKeyId = item_id).
   Items without a profile row show the profile defaults (requires_analysis = 1, requires_bulk_link = 1 ...),
   has_qc_profile tells whether the row exists. Category text comes from combobox group ITEM_CATEGORY. */
CREATE OR ALTER VIEW mst.v_mst_item
AS
SELECT  i.item_id,
        i.item_number,
        i.item_name,
        i.item_alias,
        i.item_type,
        i.category_code,
        cat.display_member                              AS category_name,
        i.base_uom_id,
        u.uom_code                                      AS base_uom_code,
        i.shelf_life_days,
        i.is_active,
        CAST(CASE WHEN p.item_id IS NULL THEN 0 ELSE 1 END AS bit) AS has_qc_profile,
        ISNULL(p.requires_coa, 0)                       AS requires_coa,
        ISNULL(p.requires_analysis, 1)                  AS requires_analysis,
        p.coa_format_code,
        ISNULL(p.is_allergen, 0)                        AS is_allergen,
        ISNULL(p.risk_level, 'NORMAL')                  AS risk_level,
        ISNULL(p.is_fresh_food, 0)                      AS is_fresh_food,
        ISNULL(p.is_qc_receive_only, 0)                 AS is_qc_receive_only,
        ISNULL(p.is_result_only, 0)                     AS is_result_only,
        ISNULL(p.has_process_control, 0)                AS has_process_control,
        ISNULL(p.requires_bulk_link, 1)                 AS requires_bulk_link,
        i.create_by,
        i.create_date,
        i.update_by,
        i.update_date
FROM mst.t_mst_item i
LEFT JOIN mst.t_mst_item_qc_profile p ON p.item_id = i.item_id
LEFT JOIN mst.t_mst_uom u             ON u.uom_id = i.base_uom_id
OUTER APPLY (SELECT TOP (1) c.display_member
             FROM sec.t_com_combobox_item c
             JOIN sec.t_com_application a ON a.app_id = c.app_id AND a.application_name = N'LIMS'
             WHERE c.group_name = 'ITEM_CATEGORY' AND c.value_member = i.category_code
             ORDER BY c.is_active DESC, c.combo_box_id) cat;
GO
