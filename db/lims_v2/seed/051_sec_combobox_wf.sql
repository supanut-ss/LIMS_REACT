/* 051_sec_combobox_wf.sql - registries of the workflow engine (idempotent, natural key app_id + group_name + value_member).
   WF_ACTION: action codes a transition may use (design section 5).
   WF_GUARD : named guard rules. A guard is code in the LIMS API; this list is the contract between the definitions in
              wf.t_wf_transition.guard_code and the API (tests/wf/010 fails on a guard that is not listed here).
              Module phases add their guards (e.g. ALL_TESTS_CLOSED, REFER_LOT_RECEIVED) with their workflows.
   Codes are at most 30 characters (sec.t_com_combobox_item.value_member is varchar(30) in the WCS copy). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

MERGE sec.t_com_combobox_item AS t
USING (VALUES
    ('WF_ACTION', 'CREATE',       N'Create',              N'สร้าง',                           1),
    ('WF_ACTION', 'CREATE_REFER', N'Create (refer)',      N'สร้างจากผลอ้างอิง',                 2),
    ('WF_ACTION', 'SUBMIT',       N'Submit',              N'ส่ง',                             3),
    ('WF_ACTION', 'RECEIVE',      N'Receive',             N'รับ',                             4),
    ('WF_ACTION', 'PASS',         N'Pass',                N'ผ่าน',                            5),
    ('WF_ACTION', 'NOT_PASS',     N'Not pass',            N'ไม่ผ่าน',                          6),
    ('WF_ACTION', 'RECHECK',      N'Recheck',             N'ส่งกลับแก้ไข',                       7),
    ('WF_ACTION', 'APPROVE',      N'Approve',             N'อนุมัติ',                           8),
    ('WF_ACTION', 'QUARANTINE',   N'Quarantine',          N'กักกัน',                           9),
    ('WF_ACTION', 'DELETE',       N'Delete',              N'ลบ',                              10),
    -- phase 5 (RM_RECEIPT)
    ('WF_ACTION', 'SUBMIT_DIRECT',    N'Submit to QMR (no QC)', N'ส่ง QMR โดยตรง (ไม่ต้องตรวจ QC)',  11),
    ('WF_ACTION', 'COMPLETE',         N'Complete (system)',     N'ครบถ้วน (ระบบ)',                12),
    ('WF_ACTION', 'RECHECK_ANALYSIS', N'Recheck analysis',      N'ส่งกลับตรวจวิเคราะห์ใหม่',          13),
    ('WF_ACTION', 'RECHECK_COA',      N'Recheck COA',           N'ส่งกลับตรวจ COA ใหม่',             14),
    -- phase 7 (CUSTOMER_COA)
    ('WF_ACTION', 'REJECT',           N'Reject',                N'ไม่อนุมัติ (ยกเลิก)',                 15),

    ('WF_GUARD', 'REMARK_REQUIRED',                   N'Remark required',                     N'ต้องระบุหมายเหตุ',                       1),
    ('WF_GUARD', 'DIFFERENT_USER_PREV_STEP', N'Different user from the previous step', N'ต้องเป็นผู้ใช้คนละคนกับขั้นตอนก่อนหน้า',      2),
    -- phase 5 (RM_RECEIPT)
    ('WF_GUARD', 'REMARK_IF_FLAGGED',  N'Remark if appearance / contaminant / metal flagged', N'ต้องระบุหมายเหตุเมื่อพบลักษณะผิดปกติ / สิ่งปนเปื้อน / โลหะ', 3),
    ('WF_GUARD', 'NO_QC_REQUIRED',     N'Item needs no QC (no analysis, no COA)',            N'สินค้าไม่ต้องตรวจ QC',                     4),
    ('WF_GUARD', 'REFER_LOT_RECEIVED', N'First lot of the period received (BR-03)',          N'ล็อตแรกของรอบได้รับแล้ว (BR-03)',           5),
    ('WF_GUARD', 'RESULTS_COMPLETE',   N'All tests closed and COA reviewed',                 N'ผลทดสอบและ COA ครบแล้ว',                  6),
    -- phase 6 (BULK_RECEIPT / FG_RECEIPT)
    ('WF_GUARD', 'FG_RECEIVE_VALID',      N'FG receive valid: bulk lot, no duplicate, QR (BR-08)', N'การรับ FG ถูกต้อง: ล็อต Bulk, ไม่ซ้ำ, QR (BR-08)', 7),
    ('WF_GUARD', 'PROCESS_CONTROL_READY', N'Process control tests created (BR-09)',           N'สร้างการทดสอบ Process Control แล้ว (BR-09)', 8),
    -- phase 7 (CUSTOMER_COA)
    ('WF_GUARD', 'COA_LINES_COMPLETE',    N'Certificate lines complete, lot released',        N'รายการใน COA ครบ และล็อตปล่อยแล้ว',          9)
) AS s (group_name, value_member, display_member, description, seq)
   ON t.app_id = @app_id AND t.group_name = s.group_name AND t.value_member = s.value_member
WHEN MATCHED AND (ISNULL(t.display_member, N'') <> s.display_member OR ISNULL(t.description, N'') <> s.description
                  OR ISNULL(t.display_sequence, -1) <> s.seq OR t.is_active = 0) THEN
    UPDATE SET display_member = s.display_member, description = s.description, display_sequence = s.seq, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (app_id, group_name, value_member, display_member, description, display_sequence, is_active, micro_service_name, create_by)
    VALUES (@app_id, s.group_name, s.value_member, s.display_member, s.description, s.seq, 1, 'LIMS', N'seed');
