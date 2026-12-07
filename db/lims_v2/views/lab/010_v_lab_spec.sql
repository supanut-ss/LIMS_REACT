/* lab.v_lab_spec - every spec version with item / method / partner / unit texts (bsKeyId = spec_id).
   is_current = the version a new test uses (active, not closed). Used by lab.usp_lab_spec_crud (SELECT) and reports.
   Key of a spec = item_id + test_method_id + stage_code + partner_id (NULL partner = all partners). */
CREATE OR ALTER VIEW lab.v_lab_spec
AS
SELECT  s.spec_id,
        s.item_id,
        i.item_number,
        i.item_name,
        i.item_type,
        s.test_method_id,
        m.method_code,
        m.test_item_name,
        m.analysis_group,
        m.result_type,
        s.stage_code,
        s.partner_id,
        p.partner_code,
        p.partner_name,
        s.version_no,
        s.prefix_limit,
        s.limit_min,
        s.limit_max,
        s.limit_text,
        s.uom_id,
        u.uom_code,
        s.frequency_code,
        s.sampling_type,
        s.auto_result_text,
        s.test_days,
        s.coa_display,
        s.coa_sequence,
        s.coa_limit_text,
        s.test_report_active,
        s.sequence_no,
        s.effective_from,
        s.effective_to,
        s.is_active,
        CAST(CASE WHEN s.is_active = 1 AND s.effective_to IS NULL THEN 1 ELSE 0 END AS bit) AS is_current,
        s.remark,
        s.create_by,
        s.create_date,
        s.update_by,
        s.update_date
FROM lab.t_lab_spec s
JOIN mst.t_mst_item i               ON i.item_id = s.item_id
JOIN lab.t_lab_test_method m        ON m.test_method_id = s.test_method_id
LEFT JOIN mst.t_mst_partner p       ON p.partner_id = s.partner_id
LEFT JOIN mst.t_mst_uom u           ON u.uom_id = s.uom_id;
GO
