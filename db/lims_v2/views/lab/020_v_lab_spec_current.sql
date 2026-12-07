/* lab.v_lab_spec_current - the active version per item / method / stage / partner (bsKeyId = spec_id).
   This is the set the test plan (QC Center receive, BR-01) reads; served by UX_t_lab_spec_current. */
CREATE OR ALTER VIEW lab.v_lab_spec_current
AS
SELECT  spec_id, item_id, item_number, item_name, item_type, test_method_id, method_code, test_item_name, analysis_group,
        result_type, stage_code, partner_id, partner_code, partner_name, version_no, prefix_limit, limit_min, limit_max,
        limit_text, uom_id, uom_code, frequency_code, sampling_type, auto_result_text, test_days, coa_display, coa_sequence,
        coa_limit_text, test_report_active, sequence_no, effective_from, remark, create_by, create_date
FROM lab.v_lab_spec
WHERE is_current = 1;
GO
