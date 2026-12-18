/* TR_t_coa_certificate_immutable - a customer COA cannot change once it is decided, and not while it is reviewed.
   Triggers are used here (and not only role permissions) because the rule must hold for every writer, the database
   owner included (the services connect as dbo on LocalDB): Phase 7 DoD "certificate is immutable after approve".
     APPROVED / CANCELLED : no UPDATE and no DELETE at all (final states of CUSTOMER_COA)
     REVIEW               : the printed header cannot change (number, lot, template, dates, invoice, packing, qty, uom,
                            product name) - only workflow columns (status, step, remark, update_by / update_date);
                            RECHECK sends it back to the creator for changes
     DELETE               : never (GxP record; lims_app has no DELETE on coa either) - CANCEL through the workflow */
CREATE OR ALTER TRIGGER coa.TR_t_coa_certificate_immutable
ON coa.t_coa_certificate
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM deleted) RETURN;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        THROW 50730, N'Customer COA rows are never deleted - cancel the certificate through the workflow', 1;

    IF EXISTS (SELECT 1 FROM deleted WHERE certificate_status IN ('APPROVED', 'CANCELLED'))
        THROW 50731, N'The customer COA is APPROVED or CANCELLED and cannot be changed', 1;

    IF EXISTS (SELECT 1
               FROM deleted d
               JOIN inserted i ON i.certificate_id = d.certificate_id
               WHERE d.certificate_status = 'REVIEW'
                 AND EXISTS (SELECT d.certificate_number, d.receipt_id, d.template_id, d.issue_date, d.invoice_no, d.packing_size,
                                    d.qty, d.uom_id, d.product_name, d.mfg_date, d.expiry_date
                             EXCEPT
                             SELECT i.certificate_number, i.receipt_id, i.template_id, i.issue_date, i.invoice_no, i.packing_size,
                                    i.qty, i.uom_id, i.product_name, i.mfg_date, i.expiry_date))
        THROW 50732, N'The customer COA is under review - send it back (RECHECK) to change printed data', 1;
END
GO
