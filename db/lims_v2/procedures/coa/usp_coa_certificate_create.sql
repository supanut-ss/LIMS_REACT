/* =====================================================================================
   coa.usp_coa_certificate_create - new customer COA for a released lot (legacy CoaReport save), header + lines.
   The LIMS API calls it and then runs the CUSTOMER_COA transition CREATE (step COA_CREATE, action log); this
   procedure only writes the data.
     lot       : stage RM / PM / JP / BULK / FG, RELEASED (QMR approved) - legacy did not check the release
     template  : @in_intTemplateId, else the item default mst.t_mst_item_qc_profile.coa_format_code (= template_code);
                 must be active and list the item (PRODUCT line, legacy t_lims_coa_mapping_item)
     number    : mst.usp_mst_running_next 'CERTIFICATE' in the same transaction (no gap on rollback)
     header    : product_name from the PRODUCT line (else the item name), packing / expiry date from the lot,
                 uom from the lot unless given; everything printed stays editable while DRAFT / RECHECK
     lines     : coa.usp_coa_certificate_build
   Errors: 50702 lot not released, 50710 lot not found / not a lot stage, 50711 no template, 50712 template not active
           or not for this item.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE coa.usp_coa_certificate_create
    @in_bigReceiptId          bigint,
    @in_intTemplateId         int            = NULL,
    @in_dtIssueDate          date           = NULL,
    @in_vchInvoiceNo          nvarchar(50)   = NULL,
    @in_vchPackingSize        nvarchar(50)   = NULL,
    @in_decQty                decimal(18, 4) = NULL,
    @in_intUomId              smallint       = NULL,
    @in_vchRemark             nvarchar(500)  = NULL,
    @in_vchUserId             nvarchar(40),
    @out_bigCertificateId     bigint         = NULL OUTPUT,
    @out_vchCertificateNumber nvarchar(30)   = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @item int, @stage varchar(10), @status varchar(12), @mfg date, @exp date, @uom smallint, @item_name nvarchar(200);
    SELECT @item = r.item_id, @stage = r.stage_code, @status = r.receipt_status, @mfg = r.mfg_date, @exp = r.expiry_date,
           @uom = r.uom_id, @item_name = i.item_name
    FROM lab.t_lab_receipt r
    JOIN mst.t_mst_item i ON i.item_id = r.item_id
    WHERE r.receipt_id = @in_bigReceiptId;

    IF @item IS NULL OR @stage NOT IN ('RM', 'PM', 'JP', 'BULK', 'FG')
        THROW 50710, N'usp_coa_certificate_create: lot not found or not a lot stage (RM, PM, JP, BULK, FG)', 1;
    IF @status <> 'RELEASED'
        THROW 50702, N'usp_coa_certificate_create: the lot is not released', 1;

    DECLARE @template int = @in_intTemplateId;
    IF @template IS NULL
        SELECT @template = t.template_id
        FROM mst.t_mst_item_qc_profile p
        JOIN coa.t_coa_template t ON t.template_code = p.coa_format_code
        WHERE p.item_id = @item;
    IF @template IS NULL
        THROW 50711, N'usp_coa_certificate_create: no COA template given and the item has no default (coa_format_code)', 1;

    DECLARE @product nvarchar(200), @listed bit = 0;
    SELECT @listed = 1, @product = ti.line_label
    FROM coa.t_coa_template t
    JOIN coa.t_coa_template_item ti ON ti.template_id = t.template_id AND ti.line_type = 'PRODUCT' AND ti.item_id = @item
    WHERE t.template_id = @template AND t.is_active = 1;
    IF @listed = 0
        THROW 50712, N'usp_coa_certificate_create: the template is not active or does not list the item', 1;

    BEGIN TRAN;

    DECLARE @number nvarchar(50);
    EXEC mst.usp_mst_running_next @in_vchRunningType = 'CERTIFICATE', @out_vchNumber = @number OUTPUT;

    DECLARE @id bigint = NEXT VALUE FOR coa.seq_certificate_id;
    INSERT coa.t_coa_certificate (certificate_id, certificate_number, receipt_id, template_id, issue_date, invoice_no, packing_size,
                                  qty, uom_id, product_name, mfg_date, expiry_date, certificate_status, remark, create_by)
    VALUES (@id, @number, @in_bigReceiptId, @template, ISNULL(@in_dtIssueDate, CAST(GETDATE() AS date)), @in_vchInvoiceNo,
            @in_vchPackingSize, @in_decQty, ISNULL(@in_intUomId, @uom), COALESCE(@product, @item_name), @mfg, @exp, 'DRAFT',
            @in_vchRemark, @in_vchUserId);

    EXEC coa.usp_coa_certificate_build @in_bigCertificateId = @id, @in_vchUserId = @in_vchUserId;

    COMMIT;

    SET @out_bigCertificateId = @id;
    SET @out_vchCertificateNumber = @number;
END
GO
