/* lab.v_lab_pc_spec_missing - BR-09 master data check: active Bulk / FG items flagged has_process_control without a
   current process-control spec (stage PC_BULK for BULK / IP items, PC_FG for FG items). Such an item makes the
   PROCESS_CONTROL_READY guard fail at receive, so the list must be empty before go-live (bsKeyId = item_id). */
CREATE OR ALTER VIEW lab.v_lab_pc_spec_missing
AS
SELECT  i.item_id,
        i.item_number,
        i.item_name,
        i.item_type,
        CASE WHEN i.item_type = 'FG' THEN 'PC_FG' ELSE 'PC_BULK' END AS stage_code
FROM mst.t_mst_item i
JOIN mst.t_mst_item_qc_profile p ON p.item_id = i.item_id AND p.has_process_control = 1
WHERE i.is_active = 1
  AND i.item_type IN ('BULK', 'IP', 'FG')
  AND NOT EXISTS (SELECT 1 FROM lab.t_lab_spec s
                  WHERE s.item_id = i.item_id AND s.is_active = 1 AND s.effective_to IS NULL
                    AND s.stage_code = CASE WHEN i.item_type = 'FG' THEN 'PC_FG' ELSE 'PC_BULK' END);
GO
