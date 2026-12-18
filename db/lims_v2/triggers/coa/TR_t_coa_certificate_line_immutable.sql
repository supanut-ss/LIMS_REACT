/* TR_t_coa_certificate_line_immutable - the printed lines of a customer COA change only while its creator owns it
   (status DRAFT or RECHECK). From SUBMIT on (REVIEW, APPROVED, CANCELLED) every INSERT, UPDATE and DELETE is refused,
   for every writer (see TR_t_coa_certificate_immutable). Lines are written by coa.usp_coa_certificate_build and
   coa.usp_coa_certificate_line_set only (lims_app: DENY INSERT, UPDATE). */
CREATE OR ALTER TRIGGER coa.TR_t_coa_certificate_line_immutable
ON coa.t_coa_certificate_line
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM (SELECT certificate_id FROM inserted UNION SELECT certificate_id FROM deleted) x
               JOIN coa.t_coa_certificate c ON c.certificate_id = x.certificate_id
               WHERE c.certificate_status NOT IN ('DRAFT', 'RECHECK'))
        THROW 50733, N'Customer COA lines can only change while the certificate is DRAFT or RECHECK', 1;
END
GO
