/* 053_sec_combobox_intg.sql - registry of the outbox event types (intg.t_intg_outbox.event_type), idempotent.
   intg.usp_intg_outbox_enqueue accepts only registered types; the API's OutboxDispatcher maps each type to a receiver.
     LOT_RELEASED / LOT_QUARANTINED - QMR decision of a lot (design section 6.4) -> WMS stock status
     FG_TO_WMS                      - released FG lot for WMS (legacy t_lims_interface_fg_to_wms) */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

MERGE sec.t_com_combobox_item AS t
USING (VALUES
    ('OUTBOX_EVENT', 'LOT_RELEASED',    N'Lot released',        N'ปล่อยล็อต',              1),
    ('OUTBOX_EVENT', 'LOT_QUARANTINED', N'Lot quarantined N/C', N'กักกันล็อต N/C',          2),
    ('OUTBOX_EVENT', 'FG_TO_WMS',       N'FG lot to WMS',       N'ส่งข้อมูล FG ไป WMS',      3)
) AS s (group_name, value_member, display_member, description, seq)
   ON t.app_id = @app_id AND t.group_name = s.group_name AND t.value_member = s.value_member
WHEN MATCHED AND (ISNULL(t.display_member, N'') <> s.display_member OR ISNULL(t.description, N'') <> s.description
                  OR ISNULL(t.display_sequence, -1) <> s.seq OR t.is_active = 0) THEN
    UPDATE SET display_member = s.display_member, description = s.description, display_sequence = s.seq, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (app_id, group_name, value_member, display_member, description, display_sequence, is_active, micro_service_name, create_by)
    VALUES (@app_id, s.group_name, s.value_member, s.display_member, s.description, s.seq, 1, 'LIMS', N'seed');
