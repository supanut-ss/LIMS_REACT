/* =====================================================================================
   intg.usp_intg_outbox_enqueue - add one outbound event to the transactional outbox (design section 6.7), idempotent.
   Call in the same transaction as the business change (e.g. the QMR decision). The idempotency key names the business
   fact (e.g. 'FG_TO_WMS:{receipt_id}:{action_log_id of the decision}'): a second call with the same key - an API retry,
   a double click - returns the existing row instead of a second event (UX_t_intg_outbox_idempotency).
   The event type must be registered (combobox OUTBOX_EVENT); the payload must be JSON. The OutboxDispatcher (API) sends
   rows with outbox_status NEW / ERROR whose next_attempt_date has come (IX_t_intg_outbox_due).
   ===================================================================================== */
CREATE OR ALTER PROCEDURE intg.usp_intg_outbox_enqueue
    @in_vchEventType       varchar(50),
    @in_bigAggregateId     bigint,
    @in_vchIdempotencyKey  varchar(100),
    @in_vchPayloadJson     nvarchar(max),
    @in_vchUserId          nvarchar(40) = NULL,
    @out_bigOutboxId       bigint = NULL OUTPUT,
    @out_bitCreated        bit = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM sec.t_com_combobox_item c JOIN sec.t_com_application a ON a.app_id = c.app_id AND a.application_name = N'LIMS'
                   WHERE c.group_name = 'OUTBOX_EVENT' AND c.value_member = @in_vchEventType AND c.is_active = 1)
        THROW 50501, N'usp_intg_outbox_enqueue: event type is not registered (combobox OUTBOX_EVENT)', 1;
    IF ISNULL(ISJSON(@in_vchPayloadJson), 0) <> 1
        THROW 50502, N'usp_intg_outbox_enqueue: payload must be JSON', 1;
    IF NULLIF(LTRIM(@in_vchIdempotencyKey), '') IS NULL
        THROW 50503, N'usp_intg_outbox_enqueue: idempotency key required', 1;

    SET @out_bitCreated = 0;
    SET @out_bigOutboxId = (SELECT outbox_id FROM intg.t_intg_outbox WHERE idempotency_key = @in_vchIdempotencyKey);
    IF @out_bigOutboxId IS NOT NULL RETURN;

    BEGIN TRY
        DECLARE @id bigint = NEXT VALUE FOR intg.seq_outbox_id;
        INSERT intg.t_intg_outbox (outbox_id, event_type, aggregate_id, idempotency_key, payload_json, create_by)
        VALUES (@id, @in_vchEventType, @in_bigAggregateId, @in_vchIdempotencyKey, @in_vchPayloadJson, ISNULL(@in_vchUserId, N'system'));
        SET @out_bigOutboxId = @id;
        SET @out_bitCreated = 1;
    END TRY
    BEGIN CATCH
        -- a concurrent call with the same key won the race: return its row
        IF ERROR_NUMBER() IN (2601, 2627) AND XACT_STATE() <> -1
            SET @out_bigOutboxId = (SELECT outbox_id FROM intg.t_intg_outbox WHERE idempotency_key = @in_vchIdempotencyKey);
        ELSE
            THROW;
    END CATCH
END
GO
