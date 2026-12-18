/* =====================================================================================
   coa.usp_coa_certificate_line_set - enters the result of an EXTRA line of a customer COA (legacy CoaReport
   additional list: standard_result typed by the creator). Lines are written only by procedures (lims_app has no
   INSERT / UPDATE on coa.t_coa_certificate_line), so TEST / REFER results always come from the lab.
   Only while the certificate is DRAFT or RECHECK (the line trigger refuses the rest as well).
   Errors: 50701 certificate not found / not DRAFT or RECHECK, 50720 line not found or not an EXTRA line.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE coa.usp_coa_certificate_line_set
    @in_bigCertificateId bigint,
    @in_intLineNo        smallint,
    @in_vchResultText    nvarchar(200),
    @in_vchUserId        nvarchar(40)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;

    DECLARE @status varchar(10) =
        (SELECT certificate_status FROM coa.t_coa_certificate WITH (UPDLOCK, HOLDLOCK) WHERE certificate_id = @in_bigCertificateId);
    IF @status IS NULL OR @status NOT IN ('DRAFT', 'RECHECK')
        THROW 50701, N'usp_coa_certificate_line_set: certificate not found or not DRAFT / RECHECK', 1;

    UPDATE coa.t_coa_certificate_line
       SET result_text = NULLIF(LTRIM(RTRIM(@in_vchResultText)), N'')
     WHERE certificate_id = @in_bigCertificateId AND line_no = @in_intLineNo AND line_source = 'EXTRA';
    IF @@ROWCOUNT = 0
        THROW 50720, N'usp_coa_certificate_line_set: line not found or not an EXTRA line (test results come from the lab)', 1;

    UPDATE coa.t_coa_certificate
       SET update_by = @in_vchUserId, update_date = GETDATE()
     WHERE certificate_id = @in_bigCertificateId;

    COMMIT;
END
GO
