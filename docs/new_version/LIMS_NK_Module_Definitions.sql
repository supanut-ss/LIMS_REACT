-- LIMS_NK module definitions extracted read-only from 10.10.60.117 on 2026-11-25.
-- Reference only. DO NOT execute against the production database.

-- ===== SQL_SCALAR_FUNCTION: dbo.CalProductivity (modified 2023-03-10 12:44:01)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CalProductivity]
(
	-- Add the parameters for the function here
	@in_intValue float,
	@in_nvchLab NVARCHAR(20),
	@in_nvchDate NVARCHAR(10)
)
RETURNS float
AS
BEGIN
	-- Declare the return variable here
	DECLARE @Result float = null,
			@Total float = null
			

	SELECT @Total = total_worker FROM t_lims_worker_per_day WHERE work_date = @in_nvchDate AND lab = @in_nvchLab
	IF(ISNULL(@Total,'') = '')
	BEGIN
			SELECT @Total = total_worker FROM t_lims_worker_per_day WHERE  lab = @in_nvchLab
			AND work_date = (SELECT MAX(work_date) FROM t_lims_worker_per_day WHERE work_date < @in_nvchDate AND lab = @in_nvchLab)

			IF(ISNULL(@Total,'') = '')
			BEGIN
				SELECT @Total = total_worker FROM t_lims_worker_per_day WHERE  lab = @in_nvchLab
				AND work_date = (SELECT MIN(work_date) FROM t_lims_worker_per_day WHERE lab = @in_nvchLab)
			END

			SET @Result = CONVERT(float,(@in_intValue/@Total))
	END
	ELSE
	BEGIN
			SET @Result = CONVERT(float,(@in_intValue/@Total))
	END

	-- Return the result of the function
	RETURN ROUND(@Result,2)

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.ConvertCodeProduction (modified 2024-09-27 15:44:10)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[ConvertCodeProduction]
(
	-- Add the parameters for the function here
	@paramExpiryDate NVARCHAR(8),
	@paramMfgDate date
)
RETURNS NVARCHAR(10)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @Result NVARCHAR(10) = null,
			@Code NVARCHAR(2) = null,
			@ExpiryDate datetime = null,
			@CodeDate datetime = null

	IF MONTH(@paramExpiryDate) = 2 AND DAY(@paramExpiryDate) = 28
	BEGIN
		
		SET @CodeDate = CONVERT(date, @paramMfgDate)
	END
	ELSE
	BEGIN
		SET @CodeDate = CONVERT(date, @paramExpiryDate)
	END

	SET @ExpiryDate = CONVERT(date, @paramExpiryDate)

	-- Add the T-SQL statements to compute the return value here
	SELECT @Code = code from t_lims_code_day where day = DAY(@CodeDate)

	SET @Result = FORMAT(@ExpiryDate,'yyyy.MM.') + @Code

	-- Return the result of the function
	RETURN @Result

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.ConvertSuperScript (modified 2023-03-27 11:23:53)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[ConvertSuperScript]
(
	-- Add the parameters for the function here
	@paramValue NVARCHAR(20)
)
RETURNS NVARCHAR(10)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @Result NVARCHAR(10) = null,
			@Code NVARCHAR(2) = null,
			@ExpiryDate datetime = null,
			@Prefix NVARCHAR(1) = null

	SET @Prefix = LEFT(@paramValue,1)
	SET @paramValue = STUFF(@paramValue, 1, 1, '1')

	SELECT @Result = CASE 
				WHEN @paramValue='100' THEN @Prefix + N' x 10 ²'
				WHEN @paramValue='1000' THEN @Prefix + N' x 10 ³'
				WHEN @paramValue='10000' THEN @Prefix + N' x 10 ⁴'
				WHEN @paramValue='100000' THEN @Prefix + N' x 10 ⁵'
				WHEN @paramValue='1000000' THEN @Prefix + N' x 10 ⁶'
				WHEN @paramValue='10000000' THEN @Prefix + N' x 10 ⁷'
				WHEN @paramValue='100000000' THEN @Prefix + N' x 10 ⁸'
				WHEN @paramValue='1000000000' THEN @Prefix + N' x 10 ⁹'
				ELSE @paramValue
			END

	-- Add the T-SQL statements to compute the return value here

	-- Return the result of the function
	RETURN @Result

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.ConvertToFloat (modified 2023-03-09 16:08:20)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[ConvertToFloat]
(
	-- Add the parameters for the function here
	@in_nvchValue NVARCHAR(20) = null,
	@in_nvchPrefix NVARCHAR(8) = null
)
RETURNS float
AS
BEGIN
	-- Declare the return variable here
	DECLARE @Result NVARCHAR(20) = null,
			@Code NVARCHAR(2) = null,
			@ExpiryDate datetime = null

	SET @in_nvchValue = REPLACE(@in_nvchValue, ',','')
	
	IF TRY_CONVERT(float,@in_nvchValue) IS NULL
	BEGIN
		SET @in_nvchValue = REPLACE(@in_nvchValue, @in_nvchPrefix,'')
		IF(@in_nvchPrefix = N'≤')
		BEGIN
			SET @in_nvchValue = REPLACE(@in_nvchValue, '<','')
		END
		ELSE IF(@in_nvchPrefix = N'≥')
		BEGIN
			SET @in_nvchValue = REPLACE(@in_nvchValue, '>','')
		END
		SET @Result = CONVERT(float,@in_nvchValue) - 1
	END
	ELSE
	BEGIN
		SET @Result = CONVERT(float,@in_nvchValue)
	END

	-- Return the result of the function
	RETURN @Result

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.IsInteger (modified 2021-08-03 23:55:03)
CREATE Function [dbo].[IsInteger](@Value VarChar(18))
Returns Bit
As 
Begin
  
  Return IsNull(
     (Select Case When CharIndex('.', @Value) > 0 
                  Then Case When Convert(int, ParseName(@Value, 1)) <> 0
                            Then 0
                            Else 1
                            End
                  Else 1
                  End
      Where IsNumeric(@Value + 'e0') = 1), 0)

End
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.fnNumberToWords (modified 2021-08-03 23:55:03)
CREATE FUNCTION fnNumberToWords
(
    @Number AS BIGINT
) RETURNS VARCHAR(MAX)
AS
BEGIN
    DECLARE @Below20 TABLE (ID INT IDENTITY(0,1), Word VARCHAR(32))
    DECLARE @Below100 TABLE (ID INT IDENTITY(2,1), Word VARCHAR(32))
    DECLARE @BelowHundred AS VARCHAR(126) 
    
    INSERT @Below20 (Word) VALUES ('ZERO')
    INSERT @Below20 (Word) VALUES ('ONE')
    INSERT @Below20 (Word) VALUES ( 'TWO' )
    INSERT @Below20 (Word) VALUES ( 'THREE')
    INSERT @Below20 (Word) VALUES ( 'FOUR' )
    INSERT @Below20 (Word) VALUES ( 'FIVE' )
    INSERT @Below20 (Word) VALUES ( 'SIX' )
    INSERT @Below20 (Word) VALUES ( 'SEVEN' )
    INSERT @Below20 (Word) VALUES ( 'EIGHT')
    INSERT @Below20 (Word) VALUES ( 'NINE')
    INSERT @Below20 (Word) VALUES ( 'TEN')
    INSERT @Below20 (Word) VALUES ( 'ELEVEN' )
    INSERT @Below20 (Word) VALUES ( 'TWELVE' )
    INSERT @Below20 (Word) VALUES ( 'THIRTEEN' )
    INSERT @Below20 (Word) VALUES ( 'FOURTEEN')
    INSERT @Below20 (Word) VALUES ( 'FIFTEEN' )
    INSERT @Below20 (Word) VALUES ( 'SIXTEEN' )
    INSERT @Below20 (Word) VALUES ( 'SEVENTEEN')
    INSERT @Below20 (Word) VALUES ( 'EIGHTEEN' )
    INSERT @Below20 (Word) VALUES ( 'NINETEEN' )
 
    INSERT @Below100 VALUES ('TWENTY')
    INSERT @Below100 VALUES ('THIRTY')
    INSERT @Below100 VALUES ('FORTY')
    INSERT @Below100 VALUES ('FIFTY')
    INSERT @Below100 VALUES ('SIXTY')
    INSERT @Below100 VALUES ('SEVENTY')
    INSERT @Below100 VALUES ('EIGHTY')
    INSERT @Below100 VALUES ('NINETY')
 
    IF @Number > 99
    BEGIN
        SELECT @belowHundred = dbo.fnNumberToWords( @Number % 100)
    END
 
    DECLARE @NumberInWords VARCHAR(MAX)
    SET @NumberInWords  = 
    (
      SELECT
        CASE 
            WHEN @Number = 0 THEN  ''
 
            WHEN @Number BETWEEN 1 AND 19 
                THEN (SELECT Word FROM @Below20 WHERE ID=@Number)
 
            WHEN @Number BETWEEN 20 AND 99
                THEN (SELECT Word FROM @Below100 WHERE ID=@Number/10)+ '-' + dbo.fnNumberToWords( @Number % 10) 
 
            WHEN @Number BETWEEN 100 AND 999 
                THEN (dbo.fnNumberToWords( @Number / 100)) + ' HUNDRED '+ 
                        CASE
                            WHEN @belowHundred <> '' 
                                THEN 'AND ' + @belowHundred else @belowHundred
                        END
 
            WHEN @Number BETWEEN 1000 AND 999999 
                THEN (dbo.fnNumberToWords( @Number / 1000))+ ' THOUSAND '+ dbo.fnNumberToWords( @Number % 1000)  
 
            WHEN @Number BETWEEN 1000000 AND 999999999 
                THEN (dbo.fnNumberToWords( @Number / 1000000)) + ' MILLION '+ dbo.fnNumberToWords( @Number % 1000000) 
 
            WHEN @Number BETWEEN 1000000000 AND 999999999999 
                THEN (dbo.fnNumberToWords( @Number / 1000000000))+' BILLION '+ dbo.fnNumberToWords( @Number % 1000000000) 
            
            ELSE ' INVALID INPUT'
        END
    )
 
    SELECT @NumberInWords = RTRIM(@NumberInWords)
 
    SELECT @NumberInWords = RTRIM(LEFT(@NumberInWords,LEN(@NumberInWords)-1)) WHERE RIGHT(@NumberInWords,1)='-'
 
    RETURN (@NumberInWords)
 
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.fn_diagramobjects (modified 2021-08-03 23:55:03)
CREATE FUNCTION dbo.fn_diagramobjects() 
	RETURNS int
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		declare @id_upgraddiagrams		int
		declare @id_sysdiagrams			int
		declare @id_helpdiagrams		int
		declare @id_helpdiagramdefinition	int
		declare @id_creatediagram	int
		declare @id_renamediagram	int
		declare @id_alterdiagram 	int 
		declare @id_dropdiagram		int
		declare @InstalledObjects	int

		select @InstalledObjects = 0

		select 	@id_upgraddiagrams = object_id(N'dbo.sp_upgraddiagrams'),
			@id_sysdiagrams = object_id(N'dbo.sysdiagrams'),
			@id_helpdiagrams = object_id(N'dbo.sp_helpdiagrams'),
			@id_helpdiagramdefinition = object_id(N'dbo.sp_helpdiagramdefinition'),
			@id_creatediagram = object_id(N'dbo.sp_creatediagram'),
			@id_renamediagram = object_id(N'dbo.sp_renamediagram'),
			@id_alterdiagram = object_id(N'dbo.sp_alterdiagram'), 
			@id_dropdiagram = object_id(N'dbo.sp_dropdiagram')

		if @id_upgraddiagrams is not null
			select @InstalledObjects = @InstalledObjects + 1
		if @id_sysdiagrams is not null
			select @InstalledObjects = @InstalledObjects + 2
		if @id_helpdiagrams is not null
			select @InstalledObjects = @InstalledObjects + 4
		if @id_helpdiagramdefinition is not null
			select @InstalledObjects = @InstalledObjects + 8
		if @id_creatediagram is not null
			select @InstalledObjects = @InstalledObjects + 16
		if @id_renamediagram is not null
			select @InstalledObjects = @InstalledObjects + 32
		if @id_alterdiagram  is not null
			select @InstalledObjects = @InstalledObjects + 64
		if @id_dropdiagram is not null
			select @InstalledObjects = @InstalledObjects + 128
		
		return @InstalledObjects 
	END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_GetRuleValue (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_GetRuleValue]
(
    @in_vchRuleCode NVARCHAR(40),
    @in_vchWarehouseID NVARCHAR(50),
    @in_vchRuleType NVARCHAR(40) = 'WH_CONTROL'
    )
RETURNS NVARCHAR(30)
AS
BEGIN
    DECLARE
    -- Local Variables
    @v_vchRuleID	varchar(40),
    @v_vchValue NVARCHAR(30)
    
    
    IF @in_vchWarehouseID IS NULL
    BEGIN
		SELECT  @v_vchValue = value, @v_vchRuleID = rule_id 
		FROM t_wms_rule
		WHERE rule_code = @in_vchRuleCode
		AND type = @in_vchRuleType
	END
	ELSE		
		BEGIN
			SELECT  @v_vchValue = value, @v_vchRuleID = rule_id 
			FROM v_wms_wh_rule
			WHERE rule_code = @in_vchRuleCode
			AND wh_id = @in_vchWarehouseID
			AND type = @in_vchRuleType
		END		
	
	IF @v_vchValue IS NULL SET @v_vchValue = 'NO VALUE IN TABLE'

-----------------------------------------------------------------------------------
--                            Exit the Process
-----------------------------------------------------------------------------------
EXIT_LABEL:
    -- Always leave from here.
    RETURN @v_vchValue 
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_check_inventory (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-04-27
-- Description:	Check inventory
-- =============================================
CREATE FUNCTION [dbo].[usf_check_inventory]
(
	@v_vchWarehouseMasterID		NVARCHAR(40),
	@v_vchWarehouseItemMasterID NVARCHAR(40),
	@v_vchLocationID			NVARCHAR(40),
	@v_vchStatusID				NVARCHAR(40),
	@v_vchLPN					NVARCHAR(25)
	--@v_dtReceiveDate			DATE					
)
RETURNS Int
AS
BEGIN

	Declare @v_intCount INT
	
	select		@v_intCount = count(inventory_id) from t_wms_inventory
	where		wh_master_id = @v_vchWarehouseMasterID
				and wh_item_master_id = @v_vchWarehouseItemMasterID and location_id = @v_vchLocationID
				and inventory_status_id = @v_vchStatusID and isnull(lpn,'') = isnull(@v_vchLPN,'')
				--and isnull(convert(nvarchar,receive_date,112),'') = isnull(convert(nvarchar,@v_dtReceiveDate,112),'')
	
	-- Return the result of the function
	RETURN @v_intCount;

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_check_inventory_attribute (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-04-27
-- Description:	Check exists in t_wms_inventory_attribute
-- =============================================
CREATE FUNCTION [dbo].[usf_check_inventory_attribute]
(
	@v_vchItemControl	NVARCHAR(100),
	@v_vchInventoryID	NVARCHAR(40),
	@v_vchAttributeGroupID	NVARCHAR(40)
)
RETURNS Int
AS
BEGIN
	-- Declare the return variable here
	DECLARE @v_intCount INT

	-- Add the T-SQL statements to compute the return value here
	SELECT	@v_intCount = COUNT(*) 
	FROM	t_wms_inventory_attribute 
	WHERE	(attribute_value = @v_vchItemControl) and
			inventory_id = @v_vchInventoryID and 
			attribute_group_id = @v_vchAttributeGroupID

	-- Return the result of the function
	RETURN @v_intCount;

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_check_inventory_attribute_by_allcontrol (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-05-14
-- Description:	Check exists in t_wms_inventory_attribute
-- =============================================
CREATE FUNCTION [dbo].[usf_check_inventory_attribute_by_allcontrol]
(
	@v_vchSerialNo		NVARCHAR(100),
	@v_vchLot			NVARCHAR(100),
	@v_vchExpiryDate	NVARCHAR(100),
	@v_vchInventoryID	NVARCHAR(40),
	@v_vchAttributeGroupID	NVARCHAR(40)
)
RETURNS Int
AS
BEGIN
	-- Declare the return variable here
	DECLARE @v_intCount INT

	-- Add the T-SQL statements to compute the return value here
	SELECT	@v_intCount = COUNT(*) 
	FROM	t_wms_inventory_attribute 
	WHERE	(attribute_value = @v_vchSerialNo or
			attribute_value = @v_vchLot or
			attribute_value = @v_vchExpiryDate) and
			inventory_id = @v_vchInventoryID and 
			attribute_group_id = @v_vchAttributeGroupID

	-- Return the result of the function
	RETURN @v_intCount;

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_check_quantity_value (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-06-24
-- Description: Check quantity value
-- =============================================
CREATE FUNCTION [dbo].[usf_check_quantity_value]
(
	@in_fltSerialValue	FLOAT = null,
	@in_fltLotValue		FLOAT = null,
	@in_fltExpiryDateValue	FLOAT = null
)
RETURNS FLOAT
AS
BEGIN
	declare @v_fltReturnValue FLOAT
	
	If (@in_fltSerialValue is not null and @in_fltLotValue is not null and @in_fltExpiryDateValue is not null)
		Begin
			set @v_fltReturnValue = @in_fltSerialValue;
		End
	Else If (@in_fltSerialValue is not null and @in_fltLotValue is not null)
		Begin
			set @v_fltReturnValue = @in_fltSerialValue;
		End
	Else If (@in_fltSerialValue is not null and @in_fltExpiryDateValue is not null)
		Begin
			set @v_fltReturnValue = @in_fltSerialValue;
		End
	Else If (@in_fltLotValue is not null and @in_fltExpiryDateValue is not null)
		Begin
			If (@in_fltLotValue < @in_fltExpiryDateValue)
				Begin
					set @v_fltReturnValue = @in_fltLotValue;
				End
			Else
				Begin
					set @v_fltReturnValue = @in_fltExpiryDateValue;
				End
		End
	Else
		Begin
			return @v_fltReturnValue;
		End
	
	return @v_fltReturnValue;
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_count_external_generate_running_order (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_count_external_generate_running_order]
()
RETURNS NVARCHAR(50)
AS
BEGIN
	DECLARE @v_vchFormatDate	VARCHAR(40),
			@v_vchFormatRule	NVARCHAR(10),
			@v_intRunning		INT,
			@v_vchRunningID		VARCHAR(40),
			@v_vchCountID		NVARCHAR(50)


		SELECT @v_vchFormatDate = CONVERT(VARCHAR,GETDATE(),112)
		SELECT @v_vchFormatRule = ISNULL(value,'0') FROM t_wms_rule WHERE rule_code = 'FORMAT_COUNT_EXTERNAL_ID_FOR_RUNNING'


		SELECT @v_intRunning = CONVERT(INT,SUBSTRING(MAX(count_id),9,LEN(MAX(count_id))-8))
		FROM t_wms_count_plan_master_external
		WHERE LEFT(CONVERT(VARCHAR,count_id,112),8) = @v_vchFormatDate

	 	SET @v_vchRunningID = RIGHT(@v_vchFormatRule+CONVERT(VARCHAR,ISNULL(@v_intRunning,0) + 1),LEN(@v_vchFormatRule));
		SET @v_vchCountID = @v_vchFormatDate + @v_vchRunningID;
	
		RETURN @v_vchCountID
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_count_total_box (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_count_total_box]
(
	@v_vchCustomerCode		NVARCHAR(40),
	@v_vchShipDateActual	DATETIME,
	@v_vchOrderType			NVARCHAR(30)
)
RETURNS int
AS 
BEGIN
	DECLARE @v_intCountTotal INT
	SET @v_intCountTotal = 0
	
	SELECT @v_intCountTotal = SUM(outPack.MaxPack)
	FROM (SELECT DISTINCT
				 mas.outbound_order_number
				,CONVERT(VARCHAR, mas.ship_date_actual, 105) as ship_date_actual
				,mas.customer_code
				,MAX(CONVERT(INT,RIGHT(pack.lpn_pack,4))) MaxPack
			FROM t_wms_outbound_master mas
			LEFT JOIN t_wms_outbound_pack_detail pack ON mas.outbound_order_master_id = pack.outbound_order_master_id
			WHERE customer_code = @v_vchCustomerCode
			AND CONVERT(VARCHAR, mas.ship_date_actual, 112) = @v_vchShipDateActual
			AND mas.order_type = @v_vchOrderType
			GROUP BY mas.outbound_order_number
					,mas.customer_code
					, CONVERT(VARCHAR, mas.ship_date_actual, 105)
		  ) AS outPack
		  
	RETURN @v_intCountTotal
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_find_get_serial_receipt (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_find_get_serial_receipt] 
(
	@in_vchReceiptHeaderID	UNIQUEIDENTIFIER, 
	@in_vchWhItemMasterID   UNIQUEIDENTIFIER = NULL,
	@in_vchLotNumber	    NVARCHAR(50)  = NULL,
	@in_vchExpiryDate	    NVARCHAR(20)  = NULL,	--Expiry Date ที่ Scan ต้องส่งมา Format yyyyMMdddd
	@in_vchAttribute1		NVARCHAR(100) = NULL,
	@in_vchAttribute2		NVARCHAR(100) = NULL,
	@in_vchAttribute3		NVARCHAR(100) = NULL,
	@in_vchAttribute4		NVARCHAR(100) = NULL,
	@in_vchAttribute5		NVARCHAR(100) = NULL
)
RETURNS NVARCHAR(2000)
AS
BEGIN

	DECLARE @v_vchSerialDetail NVARCHAR(2000) 
	
	SELECT @v_vchSerialDetail = ISNULL(@v_vchSerialDetail,'') +', ' + ISNULL(serial_number,'') FROM t_wms_receipt_detail
	WHERE receipt_header_id = @in_vchReceiptHeaderID
	AND wh_item_master_id = @in_vchWhItemMasterID   
	AND ISNULL(lot_number,'') = ISNULL(@in_vchLotNumber,'')  
	AND ISNULL(expiry_date,'')= ISNULL(@in_vchExpiryDate,'')    
	AND ISNULL(attribute1,'') = ISNULL(@in_vchAttribute1,'')
	AND ISNULL(attribute2,'') = ISNULL(@in_vchAttribute2,'')
	AND ISNULL(attribute3,'') = ISNULL(@in_vchAttribute3,'')
	AND ISNULL(attribute4,'') = ISNULL(@in_vchAttribute4,'')
	AND ISNULL(attribute5,'') = ISNULL(@in_vchAttribute5,'')
	AND ISNULL(serial_number,'') <> ''

	RETURN RIGHT(@v_vchSerialDetail,len(@v_vchSerialDetail)-1)
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_find_judgement_by_document (modified 2024-01-24 16:36:40)
CREATE FUNCTION [dbo].[usf_find_judgement_by_document] 
(
	@in_vchDocumentID		UNIQUEIDENTIFIER
)
RETURNS VARCHAR(8000)
AS
BEGIN
	DECLARE @v_vchJudgementDetail	VARCHAR(8000) = '' 

	SELECT @v_vchJudgementDetail = @v_vchJudgementDetail+ ', ' + ISNULL(judgement_name,'')
	FROM
	(
		SELECT DISTINCT judgement_name
		FROM t_nc_document_item_judgement judgement
		WHERE judgement.document_id = @in_vchDocumentID
	) t
	ORDER BY t.judgement_name

	--ถ้ามีบาง item เลือก Special Concession ให้ Dashboard แสดง Special Concession ด้วย
	IF EXISTS (SELECT 1 FROM t_nc_document_item item WHERE item.document_id = @in_vchDocumentID AND is_request_special_concession = 1)
		BEGIN
			SET @v_vchJudgementDetail = @v_vchJudgementDetail + ', Special Concession'
		END

	IF ISNULL(@v_vchJudgementDetail,'') <> ''
		SET @v_vchJudgementDetail = RIGHT(@v_vchJudgementDetail,LEN(@v_vchJudgementDetail) - 1)
	ELSE 
		SET @v_vchJudgementDetail = ''

	RETURN @v_vchJudgementDetail
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_find_outbound_order_allocate (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_find_outbound_order_allocate] 
(
	@in_vchWhMasterID	VARCHAR(40),
	@in_vchLocationID	VARCHAR(40),
	@in_vchLPN			VARCHAR(40),
	@in_vchWhItemMasterID VARCHAR(40),
	@in_vchLotNumber	NVARCHAR(50),
	@in_vchExpiryDate	NVARCHAR(50),
	@in_dtReceiveDate	DATE,
	@in_vchInvStatus	VARCHAR(40)
)
RETURNS VARCHAR(500)
AS
BEGIN

	DECLARE @v_vchOrderDesc	NVARCHAR(2000) = ''
	DECLARE @v_vchOrderNumber NVARCHAR(50) = ''

	SELECT @v_vchOrderDesc = @v_vchOrderDesc + ', ' + obMS.outbound_order_number 
	FROM t_wms_outbound_master obMS
	INNER JOIN t_wms_outbound_detail obDT on obMS.outbound_order_master_id = obDT.outbound_order_master_id
	INNER JOIN t_wms_outbound_pick_master pickMS ON obMS.outbound_order_master_id = pickMS.outbound_order_master_id
	INNER JOIN t_wms_outbound_pick_detail pickDT ON pickMS.outbound_pick_master_id = pickDT.outbound_pick_master_id AND obDT.outbound_order_detail_id = pickDT.outbound_order_detail_id
	WHERE ISNULL(pickDT.quantity_pick,0) < ISNULL(pickDT.quantity_plan,0)
	AND obMS.order_status NOT IN ('OPEN','SHIP')
	AND obMS.wh_master_id = @in_vchWhMasterID
	AND pickDT.location_id = @in_vchLocationID
	AND ISNULL(pickDT.LPN,'') = ISNULL(@in_vchLPN,'')
	AND pickDT.wh_item_master_id = @in_vchWhItemMasterID
	AND ISNULL(pickDT.lot_number,'') = ISNULL(@in_vchLotNumber,'')
	AND ISNULL(pickDT.expiry_date,'') = ISNULL(@in_vchExpiryDate,'')
	AND pickDT.receive_date = @in_dtReceiveDate
	AND obDT.default_item_status = @in_vchInvStatus
	ORDER BY obMS.outbound_order_number
	
	IF ISNULL(@v_vchOrderDesc,'') <> ''
		SET @v_vchOrderDesc =  RIGHT(@v_vchOrderDesc, LEN(@v_vchOrderDesc)-2)

	RETURN @v_vchOrderDesc
	
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_find_outbound_order_number (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_find_outbound_order_number] 
(
	@v_vchCustomerCode		NVARCHAR(40),
	@v_vchShipDateActual	DATETIME,
	@v_vchOrderType			NVARCHAR(30)
)
RETURNS VARCHAR(500)
AS
BEGIN

	DECLARE @v_vchOrderDesc			NVARCHAR(500)
	DECLARE @v_vchOrderNumber		NVARCHAR(40)
	
	DECLARE OrderNumberDesc_Cursor CURSOR FOR
	
	SELECT vOut.delivery_number
	FROM t_wms_outbound_master outMas
	LEFT JOIN v_wms_outbound_comment vOut ON (outMas.outbound_order_master_id = vOut.outbound_order_master_id AND vOut.result_status = 'COMPLETED')
	WHERE outMas.customer_code = @v_vchCustomerCode
		AND CONVERT(VARCHAR, outMas.ship_date_actual, 112) = @v_vchShipDateActual
		AND outMas.order_type = @v_vchOrderType
	ORDER BY outMas.outbound_order_number, vOut.sequence

/*--Comment เนื่องจากแสดงด้วยเลข Delivery Number
	--SELECT outbound_order_number
	--FROM t_wms_outbound_master 
	--WHERE customer_code = @v_vchCustomerCode
	--AND CONVERT(VARCHAR, ship_date_actual, 112) = @v_vchShipDateActual
	--AND order_type = @v_vchOrderType
	--ORDER BY outbound_order_number*/
	
	OPEN OrderNumberDesc_Cursor
	
	FETCH FROM OrderNumberDesc_Cursor INTO @v_vchOrderNumber
	
	set @v_vchOrderDesc = '';
	WHILE @@FETCH_STATUS = 0
	BEGIN
		If (@v_vchOrderDesc = '')
			Begin
				SET @v_vchOrderDesc = isnull(@v_vchOrderNumber,'')
			End
		Else
			Begin
				SET @v_vchOrderDesc = @v_vchOrderDesc + ', ' + isnull(@v_vchOrderNumber,'')
			End
		FETCH NEXT FROM OrderNumberDesc_Cursor INTO @v_vchOrderNumber
	END	  

	CLOSE OrderNumberDesc_Cursor                  	
	DEALLOCATE OrderNumberDesc_Cursor

	RETURN @v_vchOrderDesc
	
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_find_quantity_by_document (modified 2024-01-24 16:36:38)
CREATE FUNCTION [dbo].[usf_find_quantity_by_document] 
(
	@in_vchDocumentID		UNIQUEIDENTIFIER
)
RETURNS VARCHAR(8000)
AS
BEGIN
	DECLARE @v_vchJudgementDetail	VARCHAR(8000) = '' 

	SELECT @v_vchJudgementDetail =  @v_vchJudgementDetail + ', ' + ISNULL(CONVERT(VARCHAR(20),ROUND(ISNULL(t.summary_quantity,0),3)),'')
	FROM
	(
		SELECT SUM(quantity) summary_quantity, judgement_name
		FROM t_nc_document_item_judgement judgement
		WHERE judgement.document_id = @in_vchDocumentID
		GROUP BY judgement_name
	) t
	ORDER BY t.judgement_name

	--ถ้ามีบาง item เลือก Special Concession ให้ Dashboard แสดง Special Concession ด้วย
	IF EXISTS (SELECT 1 FROM t_nc_document_item item WHERE item.document_id = @in_vchDocumentID AND is_request_special_concession = 1)
		BEGIN
			DECLARE @v_fltSpecialQty FLOAT = 0
			SELECT @v_fltSpecialQty = SUM(special_concession_qty) FROM t_nc_document_item item WHERE item.document_id = @in_vchDocumentID AND is_request_special_concession = 1
			SET @v_vchJudgementDetail = @v_vchJudgementDetail + ', ' + ISNULL(CONVERT(VARCHAR(20),ROUND(ISNULL(@v_fltSpecialQty,0),3)),'')
		END

	IF ISNULL(@v_vchJudgementDetail,'') <> ''
		SET @v_vchJudgementDetail = RIGHT(@v_vchJudgementDetail,LEN(@v_vchJudgementDetail) - 1)
	ELSE 
		SET @v_vchJudgementDetail = ''

	RETURN @v_vchJudgementDetail
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_generate_running_number (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_generate_running_number]
(
	@in_vchLastRunning		VARCHAR(30),
	@in_intLength			INT,
	@in_vchFormatDate		NVARCHAR(15)
)
RETURNS NVARCHAR(50)
AS
BEGIN
	DECLARE	@v_fltLastNumber		FLOAT,
			@v_fltNextNumber		FLOAT,
			@out_vchRunningNumber	NVARCHAR(50) = '',
			@v_vchNumber			NVARCHAR(50) = '',
			@i						INT = 0
			
			SET @v_fltLastNumber = CONVERT(FLOAT,RIGHT(@in_vchLastRunning,@in_intLength))

			IF(ISNULL(@v_fltLastNumber,'') = '')
				BEGIN
					SET @v_fltLastNumber = 0
				END

			WHILE @i < @in_intLength
			BEGIN
			   SET @v_vchNumber = @v_vchNumber + '0'
			   SET @i = @i+1
			END

			SET @v_fltNextNumber = @v_fltLastNumber + 1;
			SET	@out_vchRunningNumber = @in_vchFormatDate + '-' +  RIGHT(@v_vchNumber + CONVERT(VARCHAR(20),@v_fltNextNumber),@in_intLength)
		RETURN @out_vchRunningNumber;
END


/*
--select dbo.usf_generate_running_number('',3,'20151201')

select '0'
select  RIGHT('000000' + CONVERT(VARCHAR(20),1),3)
*/
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_HostInterfaceID (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-09-19
-- Description:	Get Hostinterface id
-- =============================================
CREATE FUNCTION [dbo].[usf_get_HostInterfaceID]
(

)
RETURNS NVARCHAR(20)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @v_vchHostInterfaceID	NVARCHAR(20),
			@v_intRunningID			INT

	-- Add the T-SQL statements to compute the return value here
	select @v_vchHostInterfaceID = max(CONVERT(decimal,working_date)),@v_intRunningID = last_running from t_com_interface_running
	where working_date = convert(nvarchar,GETDATE(),112) group by working_date,last_running
	
	If (@v_vchHostInterfaceID is null)
		Begin
			set @v_vchHostInterfaceID = convert(nvarchar,GETDATE(),112) + '0000001';
		End
	Else
		Begin
			set @v_vchHostInterfaceID = @v_vchHostInterfaceID + convert(nvarchar,RIGHT('000000' + convert(nvarchar,@v_intRunningID + 1),7))
		End
	-- Return the result of the function
	RETURN @v_vchHostInterfaceID;

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_app_locale_text_value (modified 2021-08-03 23:55:03)
create FUNCTION [dbo].[usf_get_app_locale_text_value]
(
	@in_vchApplicationID VARCHAR(40),
    @in_vchResourceName  NVARCHAR(50),
    @in_intLocaleID   INTEGER
)
RETURNS NVARCHAR(100)
AS
BEGIN
    DECLARE
    -- Local Variables
    @v_vchTextValue             NVARCHAR(100)
    
    -------------------------------------------------------------------------
	--  Set Resource based on detail in the Resource Detail table
	-------------------------------------------------------------------------
    SELECT @v_vchTextValue = RSD.value
	FROM t_com_resource_detail RSD, t_com_resource_master RSM
	WHERE RSM.resource_master_id = RSD.resource_master_id
	AND RSM.resource_name = @in_vchResourceName
	AND RSD.locale_id = @in_intLocaleID
	AND RSM.app_id = @in_vchApplicationID
	
	-------------------------------------------------------------------------
	--  No Detail Records so set by Default in Master Record
	-------------------------------------------------------------------------
	IF @v_vchTextValue IS NULL
	BEGIN
		 SELECT @v_vchTextValue = default_value
		FROM t_com_resource_master RSM
		WHERE RSM.resource_name = @in_vchResourceName
	END
	
	-------------------------------------------------------------------------
	--  No Value in Master Record or No Master so Set a Default 
	-------------------------------------------------------------------------
	IF @v_vchTextValue IS NULL
	BEGIN
		SELECT @v_vchTextValue = 'NO RESOURCE CONFIGURED'
	END

-----------------------------------------------------------------------------------
--                            Exit the Process
-----------------------------------------------------------------------------------
EXIT_LABEL:

    -- Always leave from here.
    RETURN @v_vchTextValue 
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_locale_id (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_get_locale_id]
(
	@in_vchUserID	NVARCHAR(10)
)
RETURNS nvarchar(40)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @LocaleID NVARCHAR(40)
	
	select @LocaleID = locale from WM3_Security.dbo.t_com_user tUser
	INNER JOIN WM3_Security.dbo.t_com_locale tLocal on tUser.locale_id = tLocal.locale_id
	WHERE tUser.[user_id] = @in_vchUserID
	
	return @LocaleID;

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_locale_text_value (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_get_locale_text_value]
(
    @in_vchResourceName  NVARCHAR(50),
    @in_intLocaleID   INTEGER
)
RETURNS NVARCHAR(100)
AS
BEGIN
    DECLARE
    -- Local Variables
    @v_vchTextValue             NVARCHAR(100)
    
    -------------------------------------------------------------------------
	--  Set Resource based on detail in the Resource Detail table
	-------------------------------------------------------------------------
    SELECT @v_vchTextValue = RSD.value
	FROM t_com_resource_detail RSD, t_com_resource_master RSM
	WHERE RSM.resource_master_id = RSD.resource_master_id
	AND RSM.resource_name = @in_vchResourceName
	AND RSD.locale_id = @in_intLocaleID
	
	-------------------------------------------------------------------------
	--  No Detail Records so set by Default in Master Record
	-------------------------------------------------------------------------
	IF @v_vchTextValue IS NULL
	BEGIN
		 SELECT @v_vchTextValue = default_value
		FROM t_com_resource_master RSM
		WHERE RSM.resource_name = @in_vchResourceName
	END
	
	-------------------------------------------------------------------------
	--  No Value in Master Record or No Master so Set a Default 
	-------------------------------------------------------------------------
	IF @v_vchTextValue IS NULL
	BEGIN
		SELECT @v_vchTextValue = 'NO RESOURCE CONFIGURED'
	END

-----------------------------------------------------------------------------------
--                            Exit the Process
-----------------------------------------------------------------------------------
EXIT_LABEL:

    -- Always leave from here.
    RETURN @v_vchTextValue 
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_month_name (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_get_month_name]
(
	@v_intMonth		int,
	@v_vchLocal		NVARCHAR(10)  --1052 = Thai, 1033 = Eng
)
RETURNS VARCHAR(500)
AS
BEGIN
	DECLARE @v_vchMonthName varchar(50)
	SET @v_vchMonthName = ''
	
	IF @v_vchLocal = '1054' 
		BEGIN
			--Thai
			IF @v_intMonth = 1
				SET @v_vchMonthName = 'มกราคม'
			ELSE IF @v_intMonth = 2
				SET @v_vchMonthName = 'กุมภาพันธ์'
			ELSE IF @v_intMonth = 3
				SET @v_vchMonthName = 'มีนาคม'
			ELSE IF @v_intMonth = 4
				SET @v_vchMonthName = 'เมษายน'
			ELSE IF @v_intMonth = 5
				SET @v_vchMonthName = 'พฤษภาคม'
			ELSE IF @v_intMonth = 6
				SET @v_vchMonthName = 'มิถุนายน'
			ELSE IF @v_intMonth = 7
				SET @v_vchMonthName = 'กรกฎาคม'
			ELSE IF @v_intMonth = 8
				SET @v_vchMonthName = 'สิงหาคม'
			ELSE IF @v_intMonth = 9
				SET @v_vchMonthName = 'กันยายน'
			ELSE IF @v_intMonth = 10
				SET @v_vchMonthName = 'ตุลาคม'
			ELSE IF @v_intMonth = 11
				SET @v_vchMonthName = 'พฤศจิกายน'
			ELSE IF @v_intMonth = 12
				SET @v_vchMonthName = 'ธันวาคม'
		END
	ELSE IF @v_vchLocal = '1033'
		BEGIN
			--Eng
			IF @v_intMonth = 1
				SET @v_vchMonthName = 'January'
			ELSE IF @v_intMonth = 2
				SET @v_vchMonthName = 'February'
			ELSE IF @v_intMonth = 3
				SET @v_vchMonthName = 'March'
			ELSE IF @v_intMonth = 4
				SET @v_vchMonthName = 'April'
			ELSE IF @v_intMonth = 5
				SET @v_vchMonthName = 'May'
			ELSE IF @v_intMonth = 6
				SET @v_vchMonthName = 'June'
			ELSE IF @v_intMonth = 7
				SET @v_vchMonthName = 'July'
			ELSE IF @v_intMonth = 8
				SET @v_vchMonthName = 'August'
			ELSE IF @v_intMonth = 9
				SET @v_vchMonthName = 'September'
			ELSE IF @v_intMonth = 10
				SET @v_vchMonthName = 'October'
			ELSE IF @v_intMonth = 11
				SET @v_vchMonthName = 'November'
			ELSE IF @v_intMonth = 12
				SET @v_vchMonthName = 'December'
		END
		
		RETURN @v_vchMonthName
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_resouce_value (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-08-24
-- Description:	Get resource
-- =============================================
CREATE FUNCTION [dbo].[usf_get_resouce_value]
(
	@in_vchApplicationID	NVARCHAR(40),
	@in_vchResourceName		NVARCHAR(50),
	@in_intLocaleID			INT,
	@in_vchParam1			NVARCHAR(50),
	@in_vchParam2			NVARCHAR(50),
	@in_vchParam3			NVARCHAR(50) = null,
	@in_vchParam4			NVARCHAR(50) = null,
	@in_vchParam5			NVARCHAR(50) = null
)
RETURNS nvarchar(250)
AS
BEGIN

	Declare @v_vchTextValue NVARCHAR(250)
		
		-------------------------------------------------------------------------  
	 --  Set Resource based on detail in the Resource Detail table  
	 -------------------------------------------------------------------------  
		SELECT @v_vchTextValue = RSD.value  
		 FROM t_com_resource_detail RSD, t_com_resource_master RSM  
		 WHERE RSM.resource_master_id = RSD.resource_master_id  
		 AND RSM.resource_name = @in_vchResourceName  
		 AND RSD.locale_id = @in_intLocaleID  
		 AND RSM.app_id = @in_vchApplicationID  
	   
	 -------------------------------------------------------------------------  
	 --  No Detail Records so set by Default in Master Record  
	 -------------------------------------------------------------------------  
	 IF @v_vchTextValue IS NULL  
	 BEGIN  
		SELECT @v_vchTextValue = default_value  
		FROM t_com_resource_master RSM  
		WHERE RSM.resource_name = @in_vchResourceName  
	 END  
	   
	 -------------------------------------------------------------------------  
	 --  No Value in Master Record or No Master so Set a Default   
	 -------------------------------------------------------------------------  
	 IF @v_vchTextValue IS NULL  
	 BEGIN  
		SELECT @v_vchTextValue = @in_vchResourceName --'NO RESOURCE CONFIGURED'  
	 END  
	  
	-----------------------------------------------------------------------------------  
	--                            Exit the Process  
	-----------------------------------------------------------------------------------  
	EXIT_LABEL:  
		
		set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param1',isnull(@in_vchParam1,''));
		set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param2',isnull(@in_vchParam2,''));
		set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param3',isnull(@in_vchParam3,''));
		set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param4',isnull(@in_vchParam4,''));
		set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param5',isnull(@in_vchParam5,''));
		
		-- Always leave from here.  
		return @v_vchTextValue

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_get_wms_inventory_attribute_type (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-04-26
-- Description:	Get inventory attribute type
-- =============================================
CREATE FUNCTION [dbo].[usf_get_wms_inventory_attribute_type]
(
	@attribute_type NVARCHAR(25)
)
RETURNS NVARCHAR(40)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @inv_attribute_type_id NVARCHAR(40)

	-- Add the T-SQL statements to compute the return value here
	SELECT @inv_attribute_type_id = inv_attribute_type_id
	FROM t_wms_inventory_attribute_type
	WHERE inv_attribute_type = @attribute_type

	-- Return the result of the function
	RETURN @inv_attribute_type_id;

END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_lims_bulk_analysis_all_method (modified 2025-10-22 13:12:22)
CREATE FUNCTION [dbo].[usf_lims_bulk_analysis_all_method]
(
    @qaqc_id UNIQUEIDENTIFIER
)
RETURNS BIT
AS
BEGIN
    DECLARE 
        @id UNIQUEIDENTIFIER,
        @prefix NVARCHAR(10),
        @standard_result NVARCHAR(50),
        @standard_result_between NVARCHAR(50),
        @result NVARCHAR(50),
        @dbResult FLOAT,
        @dbStandardResult FLOAT,
        @dbStandardResultBetween FLOAT,
        @final BIT = 1;  -- ✅ เริ่มต้นถือว่าผ่านทั้งหมด

    DECLARE @tmp TABLE (
        id UNIQUEIDENTIFIER,
        prefix_limit NVARCHAR(10),
        standard_result NVARCHAR(50),
        standard_result_between NVARCHAR(50),
        result NVARCHAR(50)
    );

    INSERT INTO @tmp
    SELECT 
        analysis_test_bulk_id,
        prefix_limit,
        standard_result,
        standard_result_between,
        result
    FROM t_lims_qaqc_analysis_test_bulk
    WHERE qaqc_scan_bulk_id = @qaqc_id;

    IF NOT EXISTS (SELECT 1 FROM @tmp)
        RETURN 1;

    WHILE EXISTS (SELECT 1 FROM @tmp)
    BEGIN
        SELECT TOP 1 
            @id = id,
            @prefix = prefix_limit,
            @standard_result = standard_result,
            @standard_result_between = standard_result_between,
            @result = result
        FROM @tmp;

        IF @result IS NULL OR LTRIM(RTRIM(@result)) = ''
        BEGIN
            SET @final = 0;
            BREAK;
        END

        DECLARE @tmpResult NVARCHAR(50) = LTRIM(RTRIM(@result));

        -- 🔹 ลบสัญลักษณ์เพื่อแปลงเป็นตัวเลข
        SET @tmpResult = REPLACE(REPLACE(REPLACE(REPLACE(@tmpResult, '<', ''), '>', ''), N'≤', ''), N'≥', '');
        SET @dbResult = TRY_CAST(@tmpResult AS FLOAT);
        SET @dbStandardResult = TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(@standard_result, '<', ''), '>', ''), N'≤', ''), N'≥', '') AS FLOAT);
        SET @dbStandardResultBetween = TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(@standard_result_between, '<', ''), '>', ''), N'≤', ''), N'≥', '') AS FLOAT);

        DECLARE @pass BIT = 0;

        -- 🔸 ตรวจตาม prefix
        IF @prefix = 'NONE' AND UPPER(@result) = UPPER(@standard_result)
            SET @pass = 1;
        ELSE IF @prefix = N'≤≤' AND @dbStandardResult <= @dbResult AND @dbResult <= @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<≤' AND @dbStandardResult < @dbResult AND @dbResult <= @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<<' AND @dbStandardResult < @dbResult AND @dbResult < @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'≤<' AND @dbStandardResult <= @dbResult AND @dbResult < @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<' AND @dbResult < @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'≤' AND @dbResult <= @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'>' AND @dbResult > @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'≥' AND @dbResult >= @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'=' AND @dbResult = @dbStandardResult
            SET @pass = 1;

        -- 🔸 ตรวจกรณี result เองมีสัญลักษณ์ เช่น <3 หรือ >5
        IF @pass = 0
        BEGIN
            IF CHARINDEX('<', @result) > 0 
               AND (@dbResult IS NULL OR @dbStandardResult IS NULL OR @dbResult < @dbStandardResult OR ABS(@dbResult - @dbStandardResult) < 0.000001)
                SET @pass = 1;
            ELSE IF CHARINDEX('>', @result) > 0 
               AND (@dbResult IS NULL OR @dbStandardResult IS NULL OR @dbResult > @dbStandardResult OR ABS(@dbResult - @dbStandardResult) < 0.000001)
                SET @pass = 1;
            ELSE IF CHARINDEX(N'≤', @result) > 0 AND @dbResult <= @dbStandardResult
                SET @pass = 1;
            ELSE IF CHARINDEX(N'≥', @result) > 0 AND @dbResult >= @dbStandardResult
                SET @pass = 1;
        END

        -- 🔹 ถ้ายังไม่ผ่าน → mark fail
        IF @pass = 0
        BEGIN
            SET @final = 0;
            BREAK;
        END

        DELETE FROM @tmp WHERE id = @id;
    END

    RETURN @final;
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_lims_fg_analysis_all_method (modified 2025-10-22 13:11:07)
CREATE FUNCTION [dbo].[usf_lims_fg_analysis_all_method]
(
    @qaqc_id UNIQUEIDENTIFIER
)
RETURNS BIT
AS
BEGIN
    DECLARE 
        @id UNIQUEIDENTIFIER,
        @prefix NVARCHAR(10),
        @standard_result NVARCHAR(50),
        @standard_result_between NVARCHAR(50),
        @result NVARCHAR(50),
        @dbResult FLOAT,
        @dbStandardResult FLOAT,
        @dbStandardResultBetween FLOAT,
        @final BIT = 1;  -- ✅ เริ่มต้นถือว่าผ่านทั้งหมด

    DECLARE @tmp TABLE (
        id UNIQUEIDENTIFIER,
        prefix_limit NVARCHAR(10),
        standard_result NVARCHAR(50),
        standard_result_between NVARCHAR(50),
        result NVARCHAR(50)
    );

    INSERT INTO @tmp
    SELECT 
        analysis_test_fg_id,
        prefix_limit,
        standard_result,
        standard_result_between,
        result
    FROM t_lims_qaqc_analysis_test_fg
    WHERE qaqc_scan_fg_id = @qaqc_id;

    IF NOT EXISTS (SELECT 1 FROM @tmp)
        RETURN 1;

    WHILE EXISTS (SELECT 1 FROM @tmp)
    BEGIN
        SELECT TOP 1 
            @id = id,
            @prefix = prefix_limit,
            @standard_result = standard_result,
            @standard_result_between = standard_result_between,
            @result = result
        FROM @tmp;

        IF @result IS NULL OR LTRIM(RTRIM(@result)) = ''
        BEGIN
            SET @final = 0;
            BREAK;
        END

        DECLARE @tmpResult NVARCHAR(50) = LTRIM(RTRIM(@result));

        -- 🔹 ลบสัญลักษณ์เพื่อแปลงเป็นตัวเลข
        SET @tmpResult = REPLACE(REPLACE(REPLACE(REPLACE(@tmpResult, '<', ''), '>', ''), N'≤', ''), N'≥', '');
        SET @dbResult = TRY_CAST(@tmpResult AS FLOAT);
        SET @dbStandardResult = TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(@standard_result, '<', ''), '>', ''), N'≤', ''), N'≥', '') AS FLOAT);
        SET @dbStandardResultBetween = TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(@standard_result_between, '<', ''), '>', ''), N'≤', ''), N'≥', '') AS FLOAT);

        DECLARE @pass BIT = 0;

        -- 🔸 ตรวจตาม prefix
        IF @prefix = 'NONE' AND UPPER(@result) = UPPER(@standard_result)
            SET @pass = 1;
        ELSE IF @prefix = N'≤≤' AND @dbStandardResult <= @dbResult AND @dbResult <= @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<≤' AND @dbStandardResult < @dbResult AND @dbResult <= @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<<' AND @dbStandardResult < @dbResult AND @dbResult < @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'≤<' AND @dbStandardResult <= @dbResult AND @dbResult < @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<' AND @dbResult < @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'≤' AND @dbResult <= @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'>' AND @dbResult > @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'≥' AND @dbResult >= @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'=' AND @dbResult = @dbStandardResult
            SET @pass = 1;

        -- 🔸 ตรวจกรณี result เองมีสัญลักษณ์ เช่น <3 หรือ >5
        IF @pass = 0
        BEGIN
            IF CHARINDEX('<', @result) > 0 
               AND (@dbResult IS NULL OR @dbStandardResult IS NULL OR @dbResult < @dbStandardResult OR ABS(@dbResult - @dbStandardResult) < 0.000001)
                SET @pass = 1;
            ELSE IF CHARINDEX('>', @result) > 0 
               AND (@dbResult IS NULL OR @dbStandardResult IS NULL OR @dbResult > @dbStandardResult OR ABS(@dbResult - @dbStandardResult) < 0.000001)
                SET @pass = 1;
            ELSE IF CHARINDEX(N'≤', @result) > 0 AND @dbResult <= @dbStandardResult
                SET @pass = 1;
            ELSE IF CHARINDEX(N'≥', @result) > 0 AND @dbResult >= @dbStandardResult
                SET @pass = 1;
        END

        -- 🔹 ถ้ายังไม่ผ่าน → mark fail
        IF @pass = 0
        BEGIN
            SET @final = 0;
            BREAK;
        END

        DELETE FROM @tmp WHERE id = @id;
    END

    RETURN @final;
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_lims_rm_analysis_all_method (modified 2025-10-22 13:12:51)
CREATE FUNCTION [dbo].[usf_lims_rm_analysis_all_method]
(
    @qaqc_id UNIQUEIDENTIFIER
)
RETURNS BIT
AS
BEGIN
    DECLARE 
        @id UNIQUEIDENTIFIER,
        @prefix NVARCHAR(10),
        @standard_result NVARCHAR(50),
        @standard_result_between NVARCHAR(50),
        @result NVARCHAR(50),
        @dbResult FLOAT,
        @dbStandardResult FLOAT,
        @dbStandardResultBetween FLOAT,
        @final BIT = 1;  -- ✅ เริ่มต้นถือว่าผ่านทั้งหมด

    DECLARE @tmp TABLE (
        id UNIQUEIDENTIFIER,
        prefix_limit NVARCHAR(10),
        standard_result NVARCHAR(50),
        standard_result_between NVARCHAR(50),
        result NVARCHAR(50)
    );

    INSERT INTO @tmp
    SELECT 
        analysis_test_id,
        prefix_limit,
        standard_result,
        standard_result_between,
        result
    FROM t_lims_qaqc_analysis_test
    WHERE qaqc_scan_id = @qaqc_id;

    IF NOT EXISTS (SELECT 1 FROM @tmp)
        RETURN 1;

    WHILE EXISTS (SELECT 1 FROM @tmp)
    BEGIN
        SELECT TOP 1 
            @id = id,
            @prefix = prefix_limit,
            @standard_result = standard_result,
            @standard_result_between = standard_result_between,
            @result = result
        FROM @tmp;

        IF @result IS NULL OR LTRIM(RTRIM(@result)) = ''
        BEGIN
            SET @final = 0;
            BREAK;
        END

        DECLARE @tmpResult NVARCHAR(50) = LTRIM(RTRIM(@result));

        -- 🔹 ลบสัญลักษณ์เพื่อแปลงเป็นตัวเลข
        SET @tmpResult = REPLACE(REPLACE(REPLACE(REPLACE(@tmpResult, '<', ''), '>', ''), N'≤', ''), N'≥', '');
        SET @dbResult = TRY_CAST(@tmpResult AS FLOAT);
        SET @dbStandardResult = TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(@standard_result, '<', ''), '>', ''), N'≤', ''), N'≥', '') AS FLOAT);
        SET @dbStandardResultBetween = TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(@standard_result_between, '<', ''), '>', ''), N'≤', ''), N'≥', '') AS FLOAT);

        DECLARE @pass BIT = 0;

        -- 🔸 ตรวจตาม prefix
        IF @prefix = 'NONE' AND UPPER(@result) = UPPER(@standard_result)
            SET @pass = 1;
        ELSE IF @prefix = N'≤≤' AND @dbStandardResult <= @dbResult AND @dbResult <= @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<≤' AND @dbStandardResult < @dbResult AND @dbResult <= @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<<' AND @dbStandardResult < @dbResult AND @dbResult < @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'≤<' AND @dbStandardResult <= @dbResult AND @dbResult < @dbStandardResultBetween
            SET @pass = 1;
        ELSE IF @prefix = N'<' AND @dbResult < @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'≤' AND @dbResult <= @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'>' AND @dbResult > @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'≥' AND @dbResult >= @dbStandardResult
            SET @pass = 1;
        ELSE IF @prefix = N'=' AND @dbResult = @dbStandardResult
            SET @pass = 1;

        -- 🔸 ตรวจกรณี result เองมีสัญลักษณ์ เช่น <3 หรือ >5
        IF @pass = 0
        BEGIN
            IF CHARINDEX('<', @result) > 0 
               AND (@dbResult IS NULL OR @dbStandardResult IS NULL OR @dbResult < @dbStandardResult OR ABS(@dbResult - @dbStandardResult) < 0.000001)
                SET @pass = 1;
            ELSE IF CHARINDEX('>', @result) > 0 
               AND (@dbResult IS NULL OR @dbStandardResult IS NULL OR @dbResult > @dbStandardResult OR ABS(@dbResult - @dbStandardResult) < 0.000001)
                SET @pass = 1;
            ELSE IF CHARINDEX(N'≤', @result) > 0 AND @dbResult <= @dbStandardResult
                SET @pass = 1;
            ELSE IF CHARINDEX(N'≥', @result) > 0 AND @dbResult >= @dbStandardResult
                SET @pass = 1;
        END

        -- 🔹 ถ้ายังไม่ผ่าน → mark fail
        IF @pass = 0
        BEGIN
            SET @final = 0;
            BREAK;
        END

        DELETE FROM @tmp WHERE id = @id;
    END

    RETURN @final;
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_nc_find_conclusion_approve (modified 2024-01-24 16:36:36)
CREATE FUNCTION [dbo].[usf_nc_find_conclusion_approve] 
(
	@in_vchItemJudgementID			UNIQUEIDENTIFIER,
	@in_vchItemJudgementBuildingID	UNIQUEIDENTIFIER
)
RETURNS VARCHAR(8000)
AS
BEGIN 
		DECLARE @v_vchListApprover		NVARCHAR(MAX) = '',
				@v_vchApproveBy			NVARCHAR(50),
				@v_vchApproveDate		NVARCHAR(15),
				@v_vchApproveDivision	NVARCHAR(50),
				@v_vchApprovePosition	NVARCHAR(50)
		
		DECLARE data_cursor CURSOR FOR
			SELECT approve_by 
				,approve_date
				,approve_division
				,approve_position
			FROM ( SELECT approve_by
				  	  ,CONVERT(VARCHAR,FORMAT(approve_date,'dd-MM-yyyy')) as approve_date
				  	  ,approve_division
				  	  ,approve_position
				  	  ,ROW_NUMBER() OVER(PARTITION BY approve_by ORDER BY approve_date, rowversion) AS is_last_approve
				  FROM [t_nc_document_item_judgement_building_approve]
				  WHERE document_item_judgement_id = @in_vchItemJudgementID
				  AND document_item_judgement_building_id = @in_vchItemJudgementBuildingID
				  AND approve_part_type = 'CONCLUSION'
				  ) t
			WHERE is_last_approve = 1
			ORDER BY approve_date 
		OPEN data_cursor
		FETCH NEXT FROM data_cursor INTO @v_vchApproveBy,@v_vchApproveDate,@v_vchApproveDivision,@v_vchApprovePosition
 			WHILE @@FETCH_STATUS = 0
				BEGIN
					SET @v_vchListApprover = @v_vchListApprover + '<br>' + isnull(@v_vchApproveBy,'') + ' / ' + ISNULL(@v_vchApprovePosition,'') + ' / ' + @v_vchApproveDate

					FETCH NEXT FROM data_cursor INTO @v_vchApproveBy,@v_vchApproveDate,@v_vchApproveDivision,@v_vchApprovePosition
				END
		CLOSE data_cursor                  	
		DEALLOCATE data_cursor 

		IF ISNULL(@v_vchListApprover,'') <> ''
			SET @v_vchListApprover = RIGHT(@v_vchListApprover,LEN(@v_vchListApprover) - 4)
		ELSE 
			SET @v_vchListApprover = ''

		RETURN @v_vchListApprover
	
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_nc_find_location_by_document (modified 2024-01-24 16:36:34)
CREATE FUNCTION [dbo].[usf_nc_find_location_by_document] 
(
	@in_vchDocumentID		UNIQUEIDENTIFIER
)
RETURNS VARCHAR(8000)
AS
BEGIN
	DECLARE @v_vchLocationDetail	VARCHAR(8000) = '' 

	SELECT @v_vchLocationDetail = @v_vchLocationDetail+ ', ' + ISNULL(other,'')
	FROM
	(
		SELECT DISTINCT other
		FROM t_nc_document_item docItem
		WHERE docItem.document_id = @in_vchDocumentID
	) t
	ORDER BY t.other

	 

	IF ISNULL(@v_vchLocationDetail,'') <> ''
		SET @v_vchLocationDetail = RIGHT(@v_vchLocationDetail,LEN(@v_vchLocationDetail) - 1)
	ELSE 
		SET @v_vchLocationDetail = ''

	RETURN @v_vchLocationDetail
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_nc_find_nc_verification_approve (modified 2024-01-24 16:36:31)
CREATE FUNCTION [dbo].[usf_nc_find_nc_verification_approve] 
(
	@in_vchItemJudgementID			UNIQUEIDENTIFIER,
	@in_vchItemJudgementBuildingID	UNIQUEIDENTIFIER
)
RETURNS VARCHAR(8000)
AS
BEGIN 
		DECLARE @v_vchListApprover		NVARCHAR(MAX) = '',
				@v_vchApproveBy			NVARCHAR(50),
				@v_vchApproveDate		NVARCHAR(15),
				@v_vchApproveDivision	NVARCHAR(50),
				@v_vchApprovePosition	NVARCHAR(50)
		
		DECLARE data_cursor CURSOR FOR
			SELECT approve_by 
				,approve_date
				,approve_division
				,approve_position 
			FROM (SELECT approve_by
				  	  ,CONVERT(VARCHAR,FORMAT(approve_date,'dd-MM-yyyy')) AS approve_date
				  	  ,approve_division
				  	  ,approve_position
				  	  ,ROW_NUMBER() OVER(PARTITION BY approve_by ORDER BY approve_date, rowversion) AS is_last_approve
				  FROM [t_nc_document_item_judgement_building_approve]
				  WHERE document_item_judgement_id = @in_vchItemJudgementID
				  AND document_item_judgement_building_id = @in_vchItemJudgementBuildingID
				  AND approve_part_type = 'NC VERIFICATION' 
				  )t 
			WHERE is_last_approve = 1
			ORDER BY approve_date  
		OPEN data_cursor
		FETCH NEXT FROM data_cursor INTO @v_vchApproveBy,@v_vchApproveDate,@v_vchApproveDivision,@v_vchApprovePosition
 			WHILE @@FETCH_STATUS = 0
				BEGIN
					SET @v_vchListApprover = @v_vchListApprover + '<br>' + isnull(@v_vchApproveBy,'') + ' / ' + ISNULL(@v_vchApprovePosition,'') + ' / ' + @v_vchApproveDate

					FETCH NEXT FROM data_cursor INTO @v_vchApproveBy,@v_vchApproveDate,@v_vchApproveDivision,@v_vchApprovePosition
				END
		CLOSE data_cursor                  	
		DEALLOCATE data_cursor 

		IF ISNULL(@v_vchListApprover,'') <> ''
			SET @v_vchListApprover = RIGHT(@v_vchListApprover,LEN(@v_vchListApprover) - 4)
		ELSE 
			SET @v_vchListApprover = ''

		RETURN @v_vchListApprover
	
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_number_to_thai_baht (modified 2021-08-03 23:55:03)
CREATE FUNCTION [dbo].[usf_number_to_thai_baht]
(
	@in_fltNumber FLOAT 
)
RETURNS VARCHAR(8000)
AS 
BEGIN
	DECLARE @number Numeric(38 , 0)
	DECLARE @decimal INT
	DECLARE @loops INT
	DECLARE @bigLoops INT
	DECLARE @counter INT
	DECLARE @bigCount INT
	DECLARE @mod INT
	DECLARE @numbersTable TABLE (number CHAR(1), word VARCHAR(10))
	DECLARE @numbersDigit TABLE (number CHAR(1), word VARCHAR(10))
	DECLARE @inputNumber VARCHAR(38)
	DECLARE @inputNumber1 VARCHAR(38)
	DECLARE @inputDecimal VARCHAR(2)
	DECLARE @charNumber CHAR(1)
	DECLARE @outputString VARCHAR(8000)
	DECLARE @outputString1 VARCHAR(8000)
	DECLARE @outputChar VARCHAR(10)
	DECLARE @outputChar1 VARCHAR(10)
	DECLARE @nextNumber CHAR(1)

	IF @in_fltNumber = 0 
		RETURN 'ศูนย์บาท'

	-- insert data for the numbers and words
	INSERT INTO @NumbersTable
	SELECT ' ', '' UNION ALL SELECT '0', ''
	UNION ALL SELECT '1', 'หนึ่ง' UNION ALL SELECT '2', 'สอง'
	UNION ALL SELECT '3', 'สาม' UNION ALL SELECT '4', 'สี่'
	UNION ALL SELECT '5', 'ห้า' UNION ALL SELECT '6', 'หก'
	UNION ALL SELECT '7', 'เจ็ด' UNION ALL SELECT '8', 'แปด'
	UNION ALL SELECT '9', 'เก้า'

	INSERT INTO @NumbersDigit
	SELECT '1', '' UNION ALL SELECT '2', 'สิบ'
	UNION ALL SELECT '3', 'ร้อย' UNION ALL SELECT '4', 'พัน'
	UNION ALL SELECT '5', 'หมื่น' UNION ALL SELECT '6', 'แสน'

	SET @number = FLOOR(@in_fltNumber)
	SET @decimal = FLOOR((ROUND(@in_fltNumber - FLOOR(@in_fltNumber),2)) * 100)
	SET @inputNumber1 = CONVERT(VARCHAR(38), @number)
	SET @inputDecimal = CONVERT(VARCHAR(2), @decimal)
	SET @bigLoops = FLOOR(LEN(@inputNumber1) / 6) + 1
	SET @mod = LEN(@inputNumber1) % 6
	SET @bigCount = 1
	SET @outputString = ''

	WHILE @bigCount <= @bigLoops 
		BEGIN
			IF @bigCount = 1 
				BEGIN
					SET @inputNumber = LEFT(@inputNumber1,@mod)
					SET @inputNumber1 = RIGHT(@inputNumber1,LEN(@inputNumber1)-@mod)
				END
			ELSE 
				BEGIN
					SET @inputNumber = LEFT(@inputNumber1,6) 
					IF @bigCount < @bigLoops
						SET @inputNumber1 = RIGHT(@inputNumber1,LEN(@inputNumber1)-6)
				END

			SET @outputString1 = ''
			SET @counter = 1
			SET @loops = LEN(@inputNumber)
			SET @nextNumber = ''
	
			WHILE 1 <= @loops 
				BEGIN
					SET @charNumber = SUBSTRING(@inputNumber,@loops,1)
					SET @nextNumber = SUBSTRING(@inputNumber,@loops-1,1)
					
					SELECT @outputChar = word FROM @NumbersTable WHERE @charNumber = number
					
					SELECT @outputChar1 = word FROM @NumbersDigit WHERE CONVERT(CHAR(1),@counter) = number
					
					IF @charNumber = '1' AND LEN(@inputNumber) > 1 AND @counter = 1 AND @nextNumber > '0'
						SET @outputChar = 'เอ็ด'
					IF @charNumber = '1' AND LEN(@inputNumber) >= 2 AND @counter = 2 
						SET @outputChar = ''
					IF @charNumber = '2' AND LEN(@inputNumber) >= 2 AND @counter = 2 
						SET @outputChar = 'ยี่'
					IF @charNumber = '0' SET @outputChar1 = ''
					
					SELECT @outputString1 = @outputChar + @outputChar1 + @outputString1
						,@counter = @counter + 1
						,@loops = @loops - 1
				END

			IF @bigCount < @bigLoops
				IF @outputString1 <> '' 
					SET @outputString = @outputString + @outputString1 + 'ล้าน'
				IF @bigCount >= @bigLoops 
					SET @outputString = @outputString + @outputString1 + 'บาท'
				SET @bigCount = @bigCount + 1
		END

	-- Decimal
	IF LEN(@inputDecimal)= 1 
		SET @inputDecimal = '0' + @inputDecimal
	SET @inputNumber = @inputDecimal
	SET @counter = 1
	SET @loops = LEN(@inputNumber)
	SET @outputString1 = ''
	SET @nextNumber = SUBSTRING(@inputNumber,@loops-1,1)

	WHILE 1 <= @loops 
		BEGIN
			SET @charNumber = SUBSTRING(@inputNumber,@loops,1)

			SELECT @outputChar = word FROM @NumbersTable WHERE @charNumber = number
			SELECT @outputChar1 = word FROM @NumbersDigit WHERE CONVERT(CHAR(1),@counter) = number

			IF @charNumber = '1' AND LEN(@inputNumber) > 1 AND @counter = 1 AND @nextNumber > '0'
				SET @outputChar = 'เอ็ด'
			IF @charNumber = '1' AND LEN(@inputNumber) >= 2 AND @counter = 2 
				SET @outputChar = ''
			IF @charNumber = '2' AND LEN(@inputNumber) >= 2 AND @counter = 2 
				SET @outputChar = 'ยี่'
			IF @charNumber = '0'
				SET @outputChar1 = ''
			SELECT @outputString1 = @outputChar + @outputChar1 + @outputString1,
				@counter = @counter + 1,
				@loops = @loops - 1
		END

	IF @inputDecimal = '00'
		SET @outputString = @outPutString + 'ถ้วน'
	ELSE 
		SET @outputString = @outputString + @outputString1 + 'สตางค์'

	RETURN @outputString -- return the result
	 
END
GO

-- ===== SQL_SCALAR_FUNCTION: dbo.usf_pick_qty_more_order_qty (modified 2021-08-03 23:55:03)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[usf_pick_qty_more_order_qty]
(
	-- Add the parameters for the function here
	@wh_id						NVARCHAR(50),
	@outbound_order_number		NVARCHAR(50),
	@item_number				NVARCHAR(50),
	@qty_issue					INT,
	@uom_prompt					NVARCHAR(50)
)
RETURNS bit
AS
BEGIN

	-- Declare Variable.
	DECLARE @qty_remain_pick					INT,
			@order_uom_prompt					NVARCHAR(50),
			@primary_uom						NVARCHAR(50),
			@issue_conversion_factor			FLOAT,
			@order_conversion_factor			FLOAT,
			@Result								BIT
	
	-- Get remain quantity
	SELECT	@qty_remain_pick = quantity_remain_pick,
			@order_uom_prompt = uom_prompt
	FROM	v_wms_outbound_pick_detail
	WHERE	wh_id = @wh_id
	AND		outbound_order_number = @outbound_order_number
	AND		item_number = @item_number
	
	
	IF (@uom_prompt = @order_uom_prompt)
	BEGIN
		IF (@qty_remain_pick >= @qty_issue)
		BEGIN
			Set @Result = 0;
		END
		ELSE
		BEGIN
			Set @result = 1;
		END
	END
	ELSE
	BEGIN
		
		-- Convert issue qty.
		SELECT	@issue_conversion_factor = conversion_factor
		FROM	v_wms_item_uom
		WHERE	item_number = @item_number
		AND		uom = @uom_prompt
				
		-- Convert order plan qty.
		SELECT	@order_conversion_factor = conversion_factor 
		FROM	v_wms_item_uom
		WHERE	item_number = @item_number
		AND		uom = @order_uom_prompt
		
		IF ((@issue_conversion_factor * @qty_issue) > = (@order_conversion_factor * @qty_remain_pick))
		BEGIN
			Set @Result = 0;
		END
		ELSE
		BEGIN
			Set @result = 1;
		END
		
	END
	
	RETURN @Result;
	
END
GO

-- ===== SQL_INLINE_TABLE_VALUED_FUNCTION: dbo.usf_lims_rm_analysis_all_method_inline (modified 2026-02-12 11:16:20)
CREATE FUNCTION dbo.usf_lims_rm_analysis_all_method_inline
(
    @qaqc_id UNIQUEIDENTIFIER
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        CAST(
            CASE 
                WHEN COUNT(*) = 0 THEN 1
                WHEN SUM(CASE WHEN pass_flag = 0 THEN 1 ELSE 0 END) > 0 THEN 0
                ELSE 1
            END AS BIT
        ) AS in_spec
    FROM
    (
        SELECT
            CASE 
                WHEN result IS NULL OR LTRIM(RTRIM(result)) = '' THEN 0

                -- NONE
                WHEN prefix_limit = 'NONE' 
                     AND UPPER(result) = UPPER(standard_result) THEN 1

                -- BETWEEN
                WHEN prefix_limit = N'≤≤' 
                     AND dbStandardResult <= dbResult 
                     AND dbResult <= dbStandardResultBetween THEN 1

                WHEN prefix_limit = N'<≤' 
                     AND dbStandardResult < dbResult 
                     AND dbResult <= dbStandardResultBetween THEN 1

                WHEN prefix_limit = N'<<' 
                     AND dbStandardResult < dbResult 
                     AND dbResult < dbStandardResultBetween THEN 1

                WHEN prefix_limit = N'≤<' 
                     AND dbStandardResult <= dbResult 
                     AND dbResult < dbStandardResultBetween THEN 1

                -- SINGLE
                WHEN prefix_limit = N'<'  AND dbResult <  dbStandardResult THEN 1
                WHEN prefix_limit = N'≤' AND dbResult <= dbStandardResult THEN 1
                WHEN prefix_limit = N'>'  AND dbResult >  dbStandardResult THEN 1
                WHEN prefix_limit = N'≥' AND dbResult >= dbStandardResult THEN 1
                WHEN prefix_limit = N'='  AND dbResult =  dbStandardResult THEN 1

                ELSE 0
            END AS pass_flag
        FROM
        (
            SELECT
                prefix_limit,
                standard_result,
                standard_result_between,
                result,

                TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(result)), '<',''), '>',''), N'≤',''), N'≥','') AS FLOAT) AS dbResult,

                TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(standard_result, '<',''), '>',''), N'≤',''), N'≥','') AS FLOAT) AS dbStandardResult,

                TRY_CAST(REPLACE(REPLACE(REPLACE(REPLACE(standard_result_between, '<',''), '>',''), N'≤',''), N'≥','') AS FLOAT) AS dbStandardResultBetween

            FROM t_lims_qaqc_analysis_test
            WHERE qaqc_scan_id = @qaqc_id
        ) x
    ) y
);
GO

-- ===== SQL_STORED_PROCEDURE: dbo.GetDateServer (modified 2020-07-30 17:33:03)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[GetDateServer]
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT GETDATE()
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.Rebuild_All_index (modified 2024-09-25 10:16:58)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[Rebuild_All_index]
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

   -- Rebuild all indexes in the current database
DECLARE @TableName NVARCHAR(255);

DECLARE TableCursor CURSOR FOR
SELECT QUOTENAME(SCHEMA_NAME(schema_id)) + '.' + QUOTENAME(name)
FROM sys.tables;

OPEN TableCursor;

FETCH NEXT FROM TableCursor INTO @TableName;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT 'Rebuilding indexes for table: ' + @TableName;
    EXEC('ALTER INDEX ALL ON ' + @TableName + ' REBUILD');
    FETCH NEXT FROM TableCursor INTO @TableName;
END;

CLOSE TableCursor;
DEALLOCATE TableCursor;
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo._usp_string_query_paging (modified 2020-07-30 17:33:03)
CREATE PROCEDURE [dbo].[_usp_string_query_paging]
(
	@in_startRowIndex	int,
	@in_maximumRows		int,
	@in_vchQuery		NVARCHAR(MAX) = '',
	@in_vchSort			NVARCHAR(2000) = '',
	@in_switchType		NVARCHAR(10),
	@out_rowCount		INT = 0 OUTPUT
)
AS
BEGIN
	DECLARE @DynamicSQL				NVARCHAR(MAX) = '',
			@ParameterDefinition	NVARCHAR(30)= ''

	IF(@in_switchType = '_view')
		BEGIN
			--Execute for count all row
			SET @ParameterDefinition = ' @out_rowCount INT OUTPUT '
			SET @DynamicSQL =  'SELECT @out_rowCount = COUNT(*) FROM ' + @in_vchQuery
			EXEC sp_executesql @DynamicSQL, @ParameterDefinition, @out_rowCount OUTPUT

			IF (ISNULL(@in_vchSort,'') <> '')
			BEGIN
				SET @in_vchSort = ' ORDER BY ' + @in_vchSort;
			END

			--Execute for select data
			SET @DynamicSQL = ' SELECT 0 AS RowNum, * FROM '+ @in_vchQuery + @in_vchSort
							 +' OFFSET '+CONVERT(VARCHAR(15),@in_startRowIndex)+' ROWS FETCH NEXT '+CONVERT(VARCHAR(15),@in_maximumRows)+' ROWS ONLY'

			--PRINT @DynamicSQL
			-- Execute for query view
			EXEC sp_executesql @DynamicSQL
		END
	ELSE IF(@in_switchType = '_export')
		BEGIN

			SET @DynamicSQL = ' SELECT * FROM '+ @in_vchQuery

			--print @DynamicSQL
			-- Execute for query export
			EXEC sp_executesql @DynamicSQL
		END
		ELSE IF(@in_switchType = '_schema')
		BEGIN

			SET @DynamicSQL = ' SELECT TOP(0) * FROM '+ @in_vchQuery

			--print @DynamicSQL
			-- Execute for query export
			EXEC sp_executesql @DynamicSQL
		END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_alterdiagram (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_alterdiagram
	(
		@diagramname 	sysname,
		@owner_id	int	= null,
		@version 	int,
		@definition 	varbinary(max)
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
	
		declare @theId 			int
		declare @retval 		int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
		declare @ShouldChangeUID	int
	
		if(@diagramname is null)
		begin
			RAISERROR ('Invalid ARG', 16, 1)
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID();	 
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		revert;
	
		select @ShouldChangeUID = 0
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		
		if(@DiagId IS NULL or (@IsDbo = 0 and @theId <> @UIDFound))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1);
			return -3
		end
	
		if(@IsDbo <> 0)
		begin
			if(@UIDFound is null or USER_NAME(@UIDFound) is null) -- invalid principal_id
			begin
				select @ShouldChangeUID = 1 ;
			end
		end

		-- update dds data			
		update dbo.sysdiagrams set definition = @definition where diagram_id = @DiagId ;

		-- change owner
		if(@ShouldChangeUID = 1)
			update dbo.sysdiagrams set principal_id = @theId where diagram_id = @DiagId ;

		-- update dds version
		if(@version is not null)
			update dbo.sysdiagrams set version = @version where diagram_id = @DiagId ;

		return 0
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_create_text (modified 2020-07-30 17:33:03)
CREATE PROCEDURE [dbo].[sp_create_text]	
	@File        VARCHAR(2000),
	@Text        NTEXT
AS
BEGIN
	DECLARE @OLE            INT 
	EXECUTE sp_OACreate 'ADODB.Stream',  @OLE OUTPUT

	EXECUTE sp_OASetProperty             @OLE,    'Type',             2							--1 = binary, 2 = text
	EXECUTE sp_OASetProperty             @OLE,    'Mode',             3							--0 = not set, 1 read, 2 write, 3 read/write
	EXECUTE sp_OASetProperty             @OLE,    'Charset',          'UTF-8'					--'ISO-8859-1'
	EXECUTE sp_OASetProperty             @OLE,    'LineSeparator',    'adLF'
	EXECUTE sp_OAMethod                  @OLE,    'Open'  
	--EXECUTE sp_OAMethod                @OLE,    'WriteText',        NULL,       @Converted	--text method
	EXECUTE sp_OAMethod                  @OLE,    'WriteText',        NULL,       @Text 		--text method

	--Commit data and close text stream
	EXECUTE sp_OAMethod                  @OLE,    'SaveToFile',       NULL,       @File, 2		--1 = notexist 2 = overwrite
	EXECUTE sp_OAMethod                  @OLE,    'Close'
	EXECUTE sp_OADestroy                 @OLE

	EXECUTE sp_OADestroy @OLE 
	--select @OLE
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_creatediagram (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_creatediagram
	(
		@diagramname 	sysname,
		@owner_id		int	= null, 	
		@version 		int,
		@definition 	varbinary(max)
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
	
		declare @theId int
		declare @retval int
		declare @IsDbo	int
		declare @userName sysname
		if(@version is null or @diagramname is null)
		begin
			RAISERROR (N'E_INVALIDARG', 16, 1);
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID(); 
		select @IsDbo = IS_MEMBER(N'db_owner');
		revert; 
		
		if @owner_id is null
		begin
			select @owner_id = @theId;
		end
		else
		begin
			if @theId <> @owner_id
			begin
				if @IsDbo = 0
				begin
					RAISERROR (N'E_INVALIDARG', 16, 1);
					return -1
				end
				select @theId = @owner_id
			end
		end
		-- next 2 line only for test, will be removed after define name unique
		if EXISTS(select diagram_id from dbo.sysdiagrams where principal_id = @theId and name = @diagramname)
		begin
			RAISERROR ('The name is already used.', 16, 1);
			return -2
		end
	
		insert into dbo.sysdiagrams(name, principal_id , version, definition)
				VALUES(@diagramname, @theId, @version, @definition) ;
		
		select @retval = @@IDENTITY 
		return @retval
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_dropdiagram (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_dropdiagram
	(
		@diagramname 	sysname,
		@owner_id	int	= null
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
		declare @theId 			int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
	
		if(@diagramname is null)
		begin
			RAISERROR ('Invalid value', 16, 1);
			return -1
		end
	
		EXECUTE AS CALLER;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		REVERT; 
		
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1)
			return -3
		end
	
		delete from dbo.sysdiagrams where diagram_id = @DiagId;
	
		return 0;
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_helpdiagramdefinition (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_helpdiagramdefinition
	(
		@diagramname 	sysname,
		@owner_id	int	= null 		
	)
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		set nocount on

		declare @theId 		int
		declare @IsDbo 		int
		declare @DiagId		int
		declare @UIDFound	int
	
		if(@diagramname is null)
		begin
			RAISERROR (N'E_INVALIDARG', 16, 1);
			return -1
		end
	
		execute as caller;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner');
		if(@owner_id is null)
			select @owner_id = @theId;
		revert; 
	
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname;
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId ))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1);
			return -3
		end

		select version, definition FROM dbo.sysdiagrams where diagram_id = @DiagId ; 
		return 0
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_helpdiagrams (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_helpdiagrams
	(
		@diagramname sysname = NULL,
		@owner_id int = NULL
	)
	WITH EXECUTE AS N'dbo'
	AS
	BEGIN
		DECLARE @user sysname
		DECLARE @dboLogin bit
		EXECUTE AS CALLER;
			SET @user = USER_NAME();
			SET @dboLogin = CONVERT(bit,IS_MEMBER('db_owner'));
		REVERT;
		SELECT
			[Database] = DB_NAME(),
			[Name] = name,
			[ID] = diagram_id,
			[Owner] = USER_NAME(principal_id),
			[OwnerID] = principal_id
		FROM
			sysdiagrams
		WHERE
			(@dboLogin = 1 OR USER_NAME(principal_id) = @user) AND
			(@diagramname IS NULL OR name = @diagramname) AND
			(@owner_id IS NULL OR principal_id = @owner_id)
		ORDER BY
			4, 5, 1
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_renamediagram (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_renamediagram
	(
		@diagramname 		sysname,
		@owner_id		int	= null,
		@new_diagramname	sysname
	
	)
	WITH EXECUTE AS 'dbo'
	AS
	BEGIN
		set nocount on
		declare @theId 			int
		declare @IsDbo 			int
		
		declare @UIDFound 		int
		declare @DiagId			int
		declare @DiagIdTarg		int
		declare @u_name			sysname
		if((@diagramname is null) or (@new_diagramname is null))
		begin
			RAISERROR ('Invalid value', 16, 1);
			return -1
		end
	
		EXECUTE AS CALLER;
		select @theId = DATABASE_PRINCIPAL_ID();
		select @IsDbo = IS_MEMBER(N'db_owner'); 
		if(@owner_id is null)
			select @owner_id = @theId;
		REVERT;
	
		select @u_name = USER_NAME(@owner_id)
	
		select @DiagId = diagram_id, @UIDFound = principal_id from dbo.sysdiagrams where principal_id = @owner_id and name = @diagramname 
		if(@DiagId IS NULL or (@IsDbo = 0 and @UIDFound <> @theId))
		begin
			RAISERROR ('Diagram does not exist or you do not have permission.', 16, 1)
			return -3
		end
	
		-- if((@u_name is not null) and (@new_diagramname = @diagramname))	-- nothing will change
		--	return 0;
	
		if(@u_name is null)
			select @DiagIdTarg = diagram_id from dbo.sysdiagrams where principal_id = @theId and name = @new_diagramname
		else
			select @DiagIdTarg = diagram_id from dbo.sysdiagrams where principal_id = @owner_id and name = @new_diagramname
	
		if((@DiagIdTarg is not null) and  @DiagId <> @DiagIdTarg)
		begin
			RAISERROR ('The name is already used.', 16, 1);
			return -2
		end		
	
		if(@u_name is null)
			update dbo.sysdiagrams set [name] = @new_diagramname, principal_id = @theId where diagram_id = @DiagId
		else
			update dbo.sysdiagrams set [name] = @new_diagramname where diagram_id = @DiagId
		return 0
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.sp_upgraddiagrams (modified 2020-10-28 14:29:55)
CREATE PROCEDURE dbo.sp_upgraddiagrams
	AS
	BEGIN
		IF OBJECT_ID(N'dbo.sysdiagrams') IS NOT NULL
			return 0;
	
		CREATE TABLE dbo.sysdiagrams
		(
			name sysname NOT NULL,
			principal_id int NOT NULL,	-- we may change it to varbinary(85)
			diagram_id int PRIMARY KEY IDENTITY,
			version int,
	
			definition varbinary(max)
			CONSTRAINT UK_principal_name UNIQUE
			(
				principal_id,
				name
			)
		);


		/* Add this if we need to have some form of extended properties for diagrams */
		/*
		IF OBJECT_ID(N'dbo.sysdiagram_properties') IS NULL
		BEGIN
			CREATE TABLE dbo.sysdiagram_properties
			(
				diagram_id int,
				name sysname,
				value varbinary(max) NOT NULL
			)
		END
		*/

		IF OBJECT_ID(N'dbo.dtproperties') IS NOT NULL
		begin
			insert into dbo.sysdiagrams
			(
				[name],
				[principal_id],
				[version],
				[definition]
			)
			select	 
				convert(sysname, dgnm.[uvalue]),
				DATABASE_PRINCIPAL_ID(N'dbo'),			-- will change to the sid of sa
				0,							-- zero for old format, dgdef.[version],
				dgdef.[lvalue]
			from dbo.[dtproperties] dgnm
				inner join dbo.[dtproperties] dggd on dggd.[property] = 'DtgSchemaGUID' and dggd.[objectid] = dgnm.[objectid]	
				inner join dbo.[dtproperties] dgdef on dgdef.[property] = 'DtgSchemaDATA' and dgdef.[objectid] = dgnm.[objectid]
				
			where dgnm.[property] = 'DtgSchemaNAME' and dggd.[uvalue] like N'_EA3E6268-D998-11CE-9454-00AA00A3F36E_' 
			return 2;
		end
		return 1;
	END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_HostInterfaceManager (modified 2021-06-21 17:46:54)
--2021-01-06 : ปรับเพิ่ม Parameter Department (SHIP)
 
CREATE PROCEDURE [dbo].[usp_HostInterfaceManager]
	@in_vchApplicationID			VARCHAR(40),			--Required
	@in_vchAppName					NVARCHAR(100) = NULL,
	@in_vchDevice					NVARCHAR(50),			--Required
	@in_vchUserID					NVARCHAR(25),			--Required
	@in_vchTranType					NVARCHAR(20)  = NULL,	--Required
	@in_vchSubTranType				NVARCHAR(20)  = NULL,
	@in_vchDescription				NVARCHAR(100) = NULL,
	@in_dtStartTranDate				DATETIME = NULL,		--Required
	@in_dtEndTranDate				DATETIME = NULL, 
	@in_vchWhID 					NVARCHAR(25),			--Required
	@in_vchToWhID 					NVARCHAR(25) = NULL,	--Required
	@in_vchLocation					NVARCHAR(50) = NULL,	--Required
	@in_vchToLocation				NVARCHAR(50) = NULL,
	@in_vchOwner					NVARCHAR(50) = NULL,
	@in_vchToOwner					NVARCHAR(50) = NULL,
	@in_vchItemNumber				NVARCHAR(50) = NULL,
	@in_fltQuantity					FLOAT = NULL,			--Required
	@in_vchUOM						NVARCHAR(20) = NULL,
	@in_fltAfterQuantity			FLOAT = NULL,
	@in_vchAfterUOM					NVARCHAR(20) = NULL,
	@in_vchLotNumber				NVARCHAR(50) = NULL,
	@in_vchAfterLotNumber			NVARCHAR(50) = NULL,
	@in_dtExpiryDate				DATETIME = NULL,
	@in_dtAfterExpiryDate			DATETIME = NULL,
	@in_vchSerialNumber				NVARCHAR(50) = NULL,
	@in_vchAttribute1				NVARCHAR(100) = NULL,
	@in_vchAfterAttribute1			NVARCHAR(100) = NULL,
	@in_vchAttribute2				NVARCHAR(100) = NULL,
	@in_vchAfterAttribute2			NVARCHAR(100) = NULL,
	@in_vchAttribute3				NVARCHAR(100) = NULL,
	@in_vchAfterAttribute3			NVARCHAR(100) = NULL,
	@in_vchAttribute4				NVARCHAR(100) = NULL,
	@in_vchAfterAttribute4			NVARCHAR(100) = NULL,
	@in_vchAttribute5				NVARCHAR(100) = NULL,
	@in_vchAfterAttribute5			NVARCHAR(100) = NULL,
	@in_vchReferenceNumber			NVARCHAR(50) = NULL,
	@in_vchControlNumber			NVARCHAR(50) = NULL,
	@in_vchParentLPN				NVARCHAR(25) = NULL,
	@in_vchToParentLPN				NVARCHAR(25) = NULL,
	@in_vchLPN						NVARCHAR(25) = NULL,
	@in_vchAfterLPN					NVARCHAR(25) = NULL,
	@in_vchStatus					NVARCHAR(10) = NULL,
	@in_vchAfterStatus				NVARCHAR(10) = NULL,
	@in_vchZone						NVARCHAR(50) = NULL,
	@in_vchOrderNumber				NVARCHAR(40) = NULL,
	@in_vchOrderStatus				NVARCHAR(25) = NULL,
	@in_vchOrderType				NVARCHAR(25) = NULL,
	@in_vchLineNumber				NVARCHAR(10) = NULL,
	@in_vchControlValue1			NVARCHAR(100) = NULL,		--ARC : erp_location
	@in_vchControlValue2			NVARCHAR(100) = NULL,		--ARC : erp_location_to
	@in_vchReasonCode				NVARCHAR(20) = NULL, 
	@in_vchTrackingNumber			NVARCHAR(50) = NULL,
	@in_vchSealNumber				NVARCHAR(50) = NULL,
	@in_vchContainerNo				NVARCHAR(50) = NULL,
	@in_vchTrailerNumber			NVARCHAR(50) = NULL,
	@in_vchCarrierCode				NVARCHAR(50) = NULL,
	@in_vchEquipmentType			NVARCHAR(50) = NULL,
	@in_vchCDLLicense				NVARCHAR(50) = NULL,
	@in_vchHUDF1					NVARCHAR(255) = NULL,
	@in_vchHUDF2					NVARCHAR(2000) = NULL,
	@in_vchHUDF3					NVARCHAR(2000)= NULL,
	@in_vchHUDF4					NVARCHAR(255) = NULL,
	@in_vchHUDF5					NVARCHAR(255) = NULL,
	@in_vchHUDF6					NVARCHAR(255) = NULL,
	@in_fltHUDF7					FLOAT = NULL,
	@in_fltHUDF8					FLOAT = NULL,
	@in_dtpHUDF9					DATETIME = NULL,
	@in_dtpHUDF10					DATETIME = NULL,
	@in_vchDUDF1					NVARCHAR(100) = NULL,
	@in_vchDUDF2					NVARCHAR(100) = NULL,
	@in_vchDUDF3					NVARCHAR(100) = NULL,
	@in_vchDUDF4					NVARCHAR(100) = NULL,
	@in_vchDUDF5					NVARCHAR(100) = NULL,
	@in_vchDUDF6					NVARCHAR(100) = NULL,
	@in_fltDUDF7					FLOAT = NULL,
	@in_fltDUDF8					FLOAT = NULL,
	@in_dtpDUDF9					DATETIME = NULL,
	@in_dtpDUDF10					DATETIME = NULL,
	@in_vchUDFdatetime1				DATETIME = NULL,
	@in_vchUDFdatetime2				DATETIME = NULL,
	@in_vchUDFdatetime3				DATETIME = NULL,
	@in_fltOrderQuantity			FLOAT = NULL,
	@in_fltShortQuantity			FLOAT = NULL,
	@in_vchHostRecordID				NVARCHAR(40)= NULL,		--Required
	@in_dtPostingDate				DATE = NULL,			--Blind Receipt = Close Date, Blind Pick = Ship Date
	@in_dtReceiveDate				DATE = NULL,
	@in_dtProductionDate			DATE = NULL,
	@in_vchCustomerCode				NVARCHAR(50) = NULL,
	@in_vchSupplierCode				NVARCHAR(50) = NULL,
	
	--Mai[12/09/2013] เพิ่ม Field  สำหรับ Host ship confirm [ship_date_actual,delivery_date_plan,price]
	@in_dtShipDateActual			DATE = NULL,
	@in_dtDeliveryDatePlan			DATE = NULL,
	@in_fltPrice					FLOAT = NULL,

	--Add new 2014-03-13 add ship to and bill to for ship confirm
	@in_vchDepartment				NVARCHAR(50)	= NULL,
	@in_vchShipToCode				NVARCHAR(40)	= NULL,  
	@in_vchShipToName				NVARCHAR(200)	= NULL,  
	@in_vchShipToAddr1				NVARCHAR(300)	= NULL,  
	@in_vchShipToAddr2				NVARCHAR(300)	= NULL,  
	@in_vchShipToAddr3				NVARCHAR(300)	= NULL,  
	@in_vchShipToCity				NVARCHAR(50)	= NULL,  
	@in_vchShipToProvince			NVARCHAR(50)	= NULL,  
	@in_vchShipToPostalCode			NVARCHAR(50)	= NULL,  
	@in_vchShipToCountry			NVARCHAR(5)		= NULL,  
	@in_vchShipToCountryName 		NVARCHAR(50)	= NULL,  
	@in_vchShipToContactName 		NVARCHAR(50)	= NULL,  
	@in_vchShipToPhoneNumber 		NVARCHAR(50)	= NULL,  
	@in_vchBillToCode				NVARCHAR(40)	= NULL,  
	@in_vchBillToName				NVARCHAR(200)	= NULL,  
	@in_vchBillToAddr1				NVARCHAR(300)	= NULL,  
	@in_vchBillToAddr2				NVARCHAR(300)	= NULL,  
	@in_vchBillToAddr3				NVARCHAR(300)	= NULL,  
	@in_vchBillToCity				NVARCHAR(50)	= NULL,  
	@in_vchBillToProvince			NVARCHAR(50)	= NULL,  
	@in_vchBillToPostalCode			NVARCHAR(50)	= NULL,  
	@in_vchBillToCountry			NVARCHAR(5)		= NULL,  
	@in_vchBillToCountryName 		NVARCHAR(50)	= NULL,  
	@in_vchBillToContactName 		NVARCHAR(50)	= NULL,  
	@in_vchBillToPhoneNumber		NVARCHAR(50)	= NULL,
	
	@in_vchComment					NVARCHAR(40)	= NULL, -- ใช้แทน Outbound Detail DT เพื่อ get uom plan from interface
	@in_dtCloseDate					DATETIME		= NULL, -- ใช้สำหรับ Partial Receipt Close Date
	@out_vchErrorCode				NVARCHAR(200) = NULL OUTPUT,
	@out_vchErrorMessage			NVARCHAR(500) = NULL OUTPUT

AS
BEGIN
	DECLARE 
    --Error handling variables
    @c_vchObjName           NVARCHAR(30), -- The name that uniquely tags this object.
    @v_intSqlErrorNumber    INTEGER,
    @v_intSqlErrorLine		INTEGER,
    @v_intSqlErrorState		INTEGER,
    @v_intSqlErrorSeverity	INTEGER,
    @v_vchSqlErrorMessage	NVARCHAR(2048),
    @v_vchSqlErrorProcedure NVARCHAR(200),  
    @v_vchProcessData1		NVARCHAR(1000),
    @v_vchProcessData2		NVARCHAR(1000),
    @v_vchProcessData3		NVARCHAR(1000),
    @v_vchProcessData4		NVARCHAR(1000),
	--  Log Handling Variables
	@v_intLocale			INTEGER = 1033, 
    @v_intLogLevel          INTEGER = 0,  -- 0, - No Extra Logging, 3 Processing Steps, 4 More detail, 5 - Massive Detail
    @v_vchLogAction			NVARCHAR(25) = 'PRINT', --- PRINT, LOG,
	@v_vchLogType			NVARCHAR(50),
	@v_vchErrorCode			NVARCHAR(200),
	@v_vchMessage           NVARCHAR(250),
	-- Local Variables
    @v_vchProcessingCode    NVARCHAR(40) = 'ADD', -- Required
    @v_vchProcessingStatus  NVARCHAR(40) = 'OPEN' , -- Required
	@v_intNextValue			INTEGER,
	@v_fltBeforeQuantity	FLOAT,
	@out_vchDBName			NVARCHAR(100)
    
    SET NOCOUNT ON;

    -- Set Constants
    SET @c_vchObjName = 'usp_HostInterfaceManager'; 
	SET @v_vchLogType = 'EXPORT ERROR';
	IF (@in_fltAfterQuantity IS NULL)
		SET @in_fltAfterQuantity = 0;

    
    BEGIN TRY
   		------------------------------------------------------------
		--  Check Required Field and Set Defaults
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Checking Initial Required Fields'
		-- Future, Add a Log action for inserting into the Process Log	
		
		IF @in_vchWhID IS NULL
			BEGIN
				SET @in_vchWhID = @in_vchToWhID
			END

		------------------------------------------------------------
		--  Warehouse cannot be NULL.  Set to a Default WH ID
		------------------------------------------------------------
	    IF @in_vchWhID IS NULL AND @in_vchToWhID IS NULL
			BEGIN
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Missing required Fields
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				SET @v_vchProcessData1 = @in_vchOrderNumber
				GOTO WRITE_PROCESS_LOG
			END
			
		------------------------------------------------------------
		--  User ID cannot be NULL.  Set to a Default to 'OGA'
		------------------------------------------------------------
		IF @in_vchUserID IS NULL
			BEGIN
				SET @in_vchUserID = 'SYSTEM'
			END
		
		------------------------------------------------------------
		--  Quantity cannot be NULL.  Set to a Zero (0)
		------------------------------------------------------------
		IF @in_fltQuantity IS NULL 
			SET @in_fltQuantity = 0
		
   		------------------------------------------------------------
		--  Insert into Transaction Export Log
		------------------------------------------------------------
		if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Insert Into Transaction Log'
		-- Future, Add a Log action for inserting into the Process Log	
		
		----------------------------------------------------------
		--  Check for Required Fields for Transaction Log Export
		------------------------------------------------------------
		IF	@in_vchHostRecordID IS NULL 
			OR @in_vchApplicationID IS NULL 
			OR @v_vchProcessingCode IS NULL 
			OR @v_vchProcessingStatus IS NULL
			OR @in_vchTranType IS NULL
			OR @in_vchUserID IS NULL 
			OR @in_vchDevice IS NULL 
			OR @in_dtStartTranDate IS NULL
			OR (@in_vchWhID IS NULL AND @in_vchToWhID IS NULL)
		BEGIN
			------------------------------------------------------------
			--  Missing required Fields so Log into the Process Log
			------------------------------------------------------------
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Missing Required Data in Transaction Export'
			-- Future, Add a Log action for inserting into the Process Log
			
			IF @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
				BEGIN
					select 'Field List1 :' + 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '') +']'
										 + 'App ID: ['+ISNULL(@in_vchApplicationID, '') +']'
										 + 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '') +']'
										 + 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '') +']'
										 + 'Transaction Type: ['+ISNULL(@in_vchTranType, '')  +']'
										 + 'Device ID: ['+ISNULL(@in_vchDevice, '') +']'
									 
									 
					select 'Field List 2 :' +'Location: ['+ISNULL(@in_vchLocation, '')  +']'
										 + 'Warehouse ID: ['+ISNULL(@in_vchWhID, '')  +']'
										 + 'Item Number: ['+ISNULL(@in_vchItemNumber, '')  +']'
										 + 'Start Tran Date: ['+ISNULL(convert(varchar(12), @in_dtStartTranDate), '') +']'
										 + 'Quantity: ['+ISNULL(str(@in_fltQuantity, 12), '') +']'
										 + 'User ID: ['+ISNULL(@in_vchUserID, '') + ']' 
				END
			
			SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Missing required Fields
			SET @v_vchLogType =  'LOG MANAGER ERROR'
			SET @v_vchProcessData1 = 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
									+ 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '''')+ ']'
									+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
									+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
									+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
									+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
									+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
			SET @v_vchProcessData2 = 'Warehouse ID: ['+ISNULL(@in_vchWhID, '')+ ']'
									+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
									+ 'Tran Type: ['+ISNULL(@in_vchTranType, '')+ ']'
									+ 'Location: ['+ISNULL(@in_vchLocation, '')+ ']'
									+ 'Item Number: ['+ISNULL(@in_vchItemNumber, '')+ ']'
									+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltQuantity), '''')+ ']'
			SET @v_vchProcessData3 = 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '''') + ']'
			SET @v_vchProcessData4 = NULL
			SET @out_vchErrorCode = '003';
			SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + ']. Record ID:['+ isnull(@in_vchHostRecordID,'') + ']'
			SET @out_vchErrorMessage = @v_vchMessage;
			GOTO WRITE_PROCESS_LOG
		END
			
		------------------------------------------------------------
		--  Insert into t_host_wms_trans_export
		--  Champ Add 18-10-2017
		------------------------------------------------------------ 
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check for Inserting Record into Trans Confirmation'
		-- Future, Add a Log action for inserting into the Process Log
		
		IF @in_vchTranType IN ('BLIND_RECEIPT','BLIND_PICK') AND @in_vchSubTranType in ('CLOSE_RECEIPT','CONFIRM_TO_ERP')
		BEGIN
			----------------------------------------------------------
			--  Check for Required Fields for Receipt Confirmation
			------------------------------------------------------------
			IF	@in_vchHostRecordID IS NULL 
				OR @in_vchApplicationID IS NULL 
				OR @v_vchProcessingCode IS NULL 
				OR @v_vchProcessingStatus IS NULL
				OR @in_vchTranType IS NULL 
				OR @in_vchToWhID IS NULL
				OR @in_vchToOwner IS NULL 
				OR @in_vchOrderNumber IS NULL	
				OR @in_dtStartTranDate IS NULL
				OR @in_vchUserID IS NULL 
				OR @in_vchDevice IS NULL
			BEGIN
				------------------------------------------------------------
				--  Missing required Fields so Log into the Process Log
				------------------------------------------------------------
				IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Missing Required Data in Transaction Trans Export'
				-- Future, Add a Log action for inserting into the Process Log
				
				IF @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
					BEGIN
						select 'Field List1 :' + 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
											+ 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '''')+ ']'
											+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
											+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
											+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
											+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
											+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
										 
						select 'Field List 2 :'+ 'To Warehouse ID: ['+ISNULL(@in_vchToWhID, '')+ ']'
											+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
											+ 'Order Number: ['+ISNULL(@in_vchOrderNumber, '')+ ']'
											+ 'Order Status: ['+ISNULL(@in_vchAfterStatus, '')+ ']'
											+ 'Item Number: ['+ISNULL(@in_vchTranType, '')+ ']'
											+ 'Line Number: ['+ISNULL(@in_vchLineNumber, '')+ ']'
											+ 'UOM: ['+ISNULL(@in_vchAfterUOM, '')+ ']'
											+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltAfterQuantity), '')+ ']'
										
						select 'Field List 3 :' + 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '') + ']'
					END
				
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Required Fields Missing
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				
				SET @v_vchProcessData1 = 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
										+ 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '''')+ ']'
										+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
										+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
										+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
										+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
										+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
				SET @v_vchProcessData2 = 'To Warehouse ID: ['+ISNULL(@in_vchToWhID, '')+ ']'
										+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
										+ 'Order Number: ['+ISNULL(@in_vchOrderNumber, '')+ ']'
										+ 'Order Status: ['+ISNULL(@in_vchAfterStatus, '')+ ']'
										+ 'Item Number: ['+ISNULL(@in_vchItemNumber, '')+ ']'
										+ 'Line Number: ['+ISNULL(@in_vchLineNumber, '')+ ']'
										+ 'UOM: ['+ISNULL(@in_vchAfterUOM, '')+ ']'
										+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltAfterQuantity), '')+ ']'
				SET @v_vchProcessData3 = 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '') + ']'
				SET @v_vchProcessData4 = NULL
				SET @out_vchErrorCode = '003';
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + ']. Record ID:['+@in_vchHostRecordID+ ']'
				SET @out_vchErrorMessage = @v_vchMessage;
				GOTO WRITE_PROCESS_LOG
			END


			--if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Insert Record into t_host_wms_receipt_export completed'
			-- Future, Add a Log action for inserting into the Process Log

			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Inserting Record  t_host_wms_trans_export '
				
			INSERT INTO [dbo].[t_host_wms_trans_export]
                        ([record_id]
                        ,[host_record_id]
                        ,[processing_code]
                        ,[processing_status]
                        ,[app_id]
                        ,[app_name]
                        ,[tran_type]
                        ,[sub_tran_type]
                        ,[description]
                        ,[start_tran_datetime]
                        ,[end_tran_datetime]
                        ,[warehouse]
                        ,[to_warehouse]
                        ,[location]
                        ,[to_location]
                        ,[owner]
                        ,[to_owner]
                        ,[item_number]
                        ,[quantity]
                        ,[quantity_uom]
                        ,[after_quantity]
                        ,[after_quantity_uom]
                        ,[lot_number]
                        ,[after_lot_number]
                        ,[expiry_date]
                        ,[after_expiry_date]
                        ,[serial_number]
                        ,[attribute1]
                        ,[after_attribute1]
                        ,[attribute2]
                        ,[after_attribute2]
                        ,[attribute3]
                        ,[after_attribute3]
                        ,[attribute4]
                        ,[after_attribute4]
                        ,[attribute5]
                        ,[after_attribute5]
                        ,[user_id]
                        ,[reference_number]
                        ,[control_number]
                        ,[lpn]
                        ,[after_lpn]
                        ,[status]
                        ,[after_status]
                        ,[zone]
                        ,[order_number]
                        ,[line_number]
                        ,[control_value_1]
                        ,[control_value_2]
                        ,[reason_code]
                        ,[user_def1]
                        ,[user_def2]
                        ,[user_def3]
                        ,[user_def4]
                        ,[user_def5]
                        ,[user_def6]
                        ,[user_def7]
                        ,[user_def8]
                        ,[user_def9]
                        ,[user_def10]
                        ,[device]
                        ,[create_date]
                        ,[create_by]
						,[posting_date])
                VALUES
                        (NEWID()						
                        ,@in_vchHostRecordID			
                        ,@v_vchProcessingCode			
                        ,@v_vchProcessingStatus			
                        ,@in_vchApplicationID			
                        ,@in_vchAppName					
                        ,@in_vchTranType				
                        ,@in_vchSubTranType				
                        ,@in_vchDescription				
                        ,@in_dtStartTranDate			
                        ,@in_dtEndTranDate				
                        ,@in_vchWhID					
                        ,@in_vchToWhID					
                        ,@in_vchLocation				
                        ,@in_vchToLocation				
                        ,@in_vchOwner					
                        ,@in_vchToOwner					
                        ,@in_vchItemNumber				
                        ,@in_fltQuantity				
                        ,@in_vchUOM						
                        ,@in_fltAfterQuantity			
                        ,@in_vchUOM						
                        ,@in_vchLotNumber				
                        ,@in_vchAfterLotNumber			
                        ,@in_dtExpiryDate				
                        ,@in_dtAfterExpiryDate			
                        ,@in_vchSerialNumber			
                        ,@in_vchAttribute1				
                        ,@in_vchAfterAttribute1			
                        ,@in_vchAttribute2				
                        ,@in_vchAfterAttribute2			
                        ,@in_vchAttribute3				
                        ,@in_vchAfterAttribute3			
                        ,@in_vchAttribute4				
                        ,@in_vchAfterAttribute4			
                        ,@in_vchAttribute5				
                        ,@in_vchAfterAttribute5			
                        ,@in_vchUserID					
                        ,@in_vchReferenceNumber			
                        ,@in_vchControlNumber			
                        ,@in_vchLPN						
                        ,@in_vchAfterLPN				
                        ,@in_vchStatus					
                        ,@in_vchAfterStatus				
                        ,@in_vchZone					
                        ,@in_vchOrderNumber				
                        ,@in_vchLineNumber				
                        ,@in_vchControlValue1			
                        ,@in_vchControlValue2			
                        ,@in_vchReasonCode				
                        ,@in_vchHUDF1					
                        ,@in_vchHUDF2					
                        ,@in_vchDUDF3					
                        ,@in_vchDUDF4					
                        ,@in_vchDUDF5					
                        ,@in_vchDUDF6					
                        ,@in_fltDUDF7					
                        ,@in_fltDUDF8					
                        ,@in_dtpDUDF9					
                        ,@in_dtpDUDF10					
                        ,@in_vchDevice					
                        ,GETDATE()						
                        ,@in_vchUserID
						,@in_dtPostingDate)					
				
		    IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  SELECT 'Insert Record into t_host_wms_trans_export completed'
			
			SET @out_vchErrorCode = '0';        
			GOTO EXIT_LABEL
		END

		------------------------------------------------------------
		--  Insert into t_host_wms_receipt_export
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check for Inserting Record into Receipt Confirmation'
		-- Future, Add a Log action for inserting into the Process Log
		
		IF (@in_vchTranType = 'IO_RECEIPT')
		BEGIN
			----------------------------------------------------------
			--  Check for Required Fields for Receipt Confirmation
			------------------------------------------------------------
			IF	@in_vchHostRecordID IS NULL 
				OR @in_vchApplicationID IS NULL 
				OR @v_vchProcessingCode IS NULL 
				OR @v_vchProcessingStatus IS NULL
				OR @in_vchTranType IS NULL 
				OR @in_vchToWhID IS NULL
				OR @in_vchToOwner IS NULL 
				OR @in_vchOrderNumber IS NULL
				OR @in_vchAfterStatus IS NULL 
				OR @in_vchItemNumber IS NULL
				OR @in_vchLineNumber IS NULL 
				OR @in_vchAfterUOM IS NULL
				OR @in_fltAfterQuantity IS NULL 
				OR @in_dtStartTranDate IS NULL
				OR @in_vchUserID IS NULL 
				OR @in_vchDevice IS NULL
			BEGIN
				------------------------------------------------------------
				--  Missing required Fields so Log into the Process Log
				------------------------------------------------------------
				if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Missing Required Data in Transaction Export'
				-- Future, Add a Log action for inserting into the Process Log
				
				if @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
					BEGIN
						select 'Field List1 :' + 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
											+ 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '''')+ ']'
											+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
											+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
											+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
											+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
											+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
										 
						select 'Field List 2 :'+ 'To Warehouse ID: ['+ISNULL(@in_vchToWhID, '')+ ']'
											+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
											+ 'Order Number: ['+ISNULL(@in_vchOrderNumber, '')+ ']'
											+ 'Order Status: ['+ISNULL(@in_vchAfterStatus, '')+ ']'
											+ 'Item Number: ['+ISNULL(@in_vchTranType, '')+ ']'
											+ 'Line Number: ['+ISNULL(@in_vchLineNumber, '')+ ']'
											+ 'UOM: ['+ISNULL(@in_vchAfterUOM, '')+ ']'
											+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltAfterQuantity), '')+ ']'
										
						select 'Field List 3 :' + 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '') + ']'
					END
				
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Required Fields Missing
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				
				SET @v_vchProcessData1 = 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
										+ 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '''')+ ']'
										+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
										+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
										+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
										+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
										+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
				SET @v_vchProcessData2 = 'To Warehouse ID: ['+ISNULL(@in_vchToWhID, '')+ ']'
										+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
										+ 'Order Number: ['+ISNULL(@in_vchOrderNumber, '')+ ']'
										+ 'Order Status: ['+ISNULL(@in_vchAfterStatus, '')+ ']'
										+ 'Item Number: ['+ISNULL(@in_vchItemNumber, '')+ ']'
										+ 'Line Number: ['+ISNULL(@in_vchLineNumber, '')+ ']'
										+ 'UOM: ['+ISNULL(@in_vchAfterUOM, '')+ ']'
										+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltAfterQuantity), '')+ ']'
				SET @v_vchProcessData3 = 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '') + ']'
				SET @v_vchProcessData4 = NULL
				SET @out_vchErrorCode = '003';
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + ']. Record ID:['+@in_vchHostRecordID+ ']'
				SET @out_vchErrorMessage = @v_vchMessage;
				GOTO WRITE_PROCESS_LOG
			END

			--if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Insert Record into t_host_wms_receipt_export completed'
			-- Future, Add a Log action for inserting into the Process Log

			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Inserting Record  t_host_wms_receipt_conf_header_export '
			
			IF NOT EXISTS(SELECT receipt_id FROM t_host_wms_receipt_conf_header_export WHERE receipt_id = @in_vchHostRecordID)
				BEGIN
					INSERT INTO [dbo].[t_host_wms_receipt_conf_header_export]
						   ([receipt_id]
						   ,[processing_status]
						   ,[wh_id]
						   ,[owner_id]
						   ,[order_type]
						   ,[supplier_code]
						   ,[inbound_order_number]
						   ,[reference_number]
						   ,[close_date]
						   ,[order_status]
						   ,[user_def1]
						   ,[user_def2]
						   ,[user_def3]
						   ,[user_def4]
						   ,[user_def5]
						   ,[user_def6]
						   ,[user_def7]
						   ,[user_def8]
						   ,[user_def9]
						   ,[user_def10]
						   ,[create_by]
						   ,[create_date])
					 VALUES
						   (@in_vchHostRecordID
						   ,@v_vchProcessingStatus
						   ,@in_vchToWhID
						   ,@in_vchToOwner
						   ,@in_vchOrderType
						   ,(CASE WHEN ISNULL(@in_vchSupplierCode,'') = '' THEN @in_vchCustomerCode ELSE @in_vchSupplierCode END)
						   ,@in_vchOrderNumber
						   ,@in_vchReferenceNumber
						   ,@in_dtCloseDate
						   ,@in_vchOrderStatus
						   ,@in_vchHUDF1
						   ,@in_vchHUDF2
						   ,@in_vchHUDF3
						   ,@in_vchHUDF4
						   ,@in_vchHUDF5
						   ,@in_vchHUDF6
						   ,@in_fltHUDF7
						   ,@in_fltHUDF8
						   ,@in_dtpHUDF9
						   ,@in_dtpHUDF10
						   ,@in_vchUserID
						   ,GETDATE())
				END
		    IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  SELECT 'Insert Record into t_host_wms_receipt_conf_header_export completed'
			
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  SELECT 'Inserting Record  t_host_wms_receipt_conf_detail_export '

			INSERT INTO [dbo].[t_host_wms_receipt_conf_detail_export]
				   ([receipt_detail_id]
				   ,[receipt_id]
				   ,[processing_status]
				   ,[wh_id]
				   ,[owner_id]
				   ,[inbound_order_number]
				   ,[line_number]
				   ,[item_number]
				   ,[lot_number]
				   ,[expiry_date]
				   ,[serial_number]
				   ,[uom]
				   ,[qty_received]
				   ,[receipt_item_status]
				   ,[receipt_date]
				   ,[lpn]
				   ,[parent_lpn]
				   ,[location]
				   ,[user_def1]
				   ,[user_def2]
				   ,[user_def3]
				   ,[user_def4]
				   ,[user_def5]
				   ,[user_def6]
				   ,[user_def7]
				   ,[user_def8]
				   ,[user_def9]
				   ,[user_def10]
				   ,[attribute1]
				   ,[attribute2]
				   ,[attribute3]
				   ,[attribute4]
				   ,[attribute5]
				   ,[create_by])
			 VALUES
				   (NEWID()
				   ,@in_vchHostRecordID
				   ,@v_vchProcessingStatus
				   ,@in_vchToWhID
				   ,@in_vchToOwner
				   ,@in_vchOrderNumber
				   ,@in_vchLineNumber
				   ,@in_vchItemNumber
				   ,@in_vchAfterLotNumber
				   ,CONVERT(NVARCHAR,@in_dtAfterExpiryDate,112)
				   ,@in_vchSerialNumber
				   ,@in_vchUOM
				   ,@in_fltQuantity
				   ,@in_vchAfterStatus
				   ,@in_dtPostingDate
				   ,@in_vchAfterLPN
				   ,@in_vchToParentLPN
				   ,@in_vchControlValue2 --@in_vchToLocation
				   ,@in_vchDUDF1
				   ,@in_vchDUDF2
				   ,@in_vchDUDF3
				   ,@in_vchDUDF4
				   ,@in_vchDUDF5
				   ,@in_vchDUDF6
				   ,@in_fltDUDF7
				   ,@in_fltDUDF8
				   ,@in_dtpDUDF9
				   ,@in_dtpDUDF10
				   ,@in_vchAfterAttribute1
				   ,@in_vchAfterAttribute2
				   ,@in_vchAfterAttribute3
				   ,@in_vchAfterAttribute4
				   ,@in_vchAfterAttribute5
				   ,@in_vchUserID)
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  SELECT 'Insert Record into t_host_wms_receipt_conf_detail_export completed'
			
		   SET @out_vchErrorCode = '0';        
		   GOTO EXIT_LABEL
		END
		
		------------------------------------------------------------
		--  Insert into t_host_wms_iventory_adjust_export
		------------------------------------------------------------
		if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check for Inserting Record into Inventory Adjustment'
		-- Future, Add a Log action for inserting into the Process Log

		
		IF (@in_vchTranType IN ('INV_ADJUST','INV_CHANGE','INV_MOVE'))
		BEGIN
			SET @v_vchProcessingStatus = 'PENDING'
			----------------------------------------------------------
			--  Check for Required Fields for Inventory Adjustment
			------------------------------------------------------------
			IF	@in_vchItemNumber IS NULL
				OR (@in_vchLocation IS NULL AND @in_vchToLocation IS NULL)
				OR @in_fltQuantity IS NULL
				OR @in_vchAfterUOM IS NULL
			BEGIN
				------------------------------------------------------------
				--  Missing required Fields so Log into the Process Log
				------------------------------------------------------------
				if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Missing Required Data in Inventory Adjustment Transaction'
				-- Future, Add a Log action for inserting into the Process Log
				
				if @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
				BEGIN
					select 'Field List1 :' + 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '')
										 + '] App ID: ['+ISNULL(@in_vchApplicationID, '')
										 + '] Processing Code: ['+ISNULL(@v_vchProcessingCode, '')
										 + '] Processing Status: ['+ISNULL(@v_vchProcessingStatus, '')
										 + '] Transaction Type: ['+ISNULL(@in_vchTranType, '') 
										 + '] Device ID: ['+ISNULL(@in_vchDevice, '') 
										 
										 
					select 'Field List 2 :' +'Location: ['+ISNULL(@in_vchLocation, '') 
										 + '] Warehouse ID: ['+ISNULL(@in_vchWhID, '') 
										 + '] Item Number: ['+ISNULL(@in_vchItemNumber, '') 
										 + '] Start Tran Date: ['+ISNULL(convert(varchar(12), @in_dtStartTranDate), '')
										 + '] Quantity: ['+ISNULL(str(@in_fltQuantity, 12), '')
										 + '] User ID: ['+ISNULL(@in_vchUserID, '') + ']' 
				END
				
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Invalid Record Type
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				SET @v_vchProcessData1 = 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
										+ 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '''')+ ']'
										+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
										+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
										+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
										+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
										+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
				SET @v_vchProcessData2 = 'Warehouse ID: ['+ISNULL(@in_vchWhID, '')+ ']'
										+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
										+ 'Location: ['+ISNULL(@in_vchLocation, '')+ ']'
										+ 'Item Number: ['+ISNULL(@in_vchItemNumber, '')+ ']'
										+ 'Location: ['+ISNULL(left(@in_vchLocation,50), '') + ']'
										+ 'UOM: ['+ISNULL(@in_vchAfterUOM, '')+ ']'
										+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltQuantity), '')+ ']'
				SET @v_vchProcessData3 = 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '') + ']'
				SET @v_vchProcessData4 = NULL
				SET @out_vchErrorCode = '003';
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + ']. Record ID:['+@in_vchHostRecordID+ ']'
				SET @out_vchErrorMessage = @v_vchMessage;
				GOTO WRITE_PROCESS_LOG
			END
			
			------------------------------------------------------------
			--  No Missing required Fields so now Insert into the [t_host_wms_iventory_adjust_export] Table
			------------------------------------------------------------		
			if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Inserting Record  t_host_wms_iventory_adjust_export'
			-- Future, Add a Log action for inserting into the Process Log
			SET @v_fltBeforeQuantity = 0
			IF @in_vchTranType in ('INV_ADJUST')
				BEGIN 
					SET @v_fltBeforeQuantity = @in_fltAfterQuantity - @in_fltQuantity 
				END
			ELSE IF @in_vchTranType in ('INV_MOVE','INV_STATUS_CHANGE','INV_CHANGE_LOT')
				BEGIN 
					SET @v_fltBeforeQuantity = @in_fltAfterQuantity + @in_fltQuantity 
				END

			IF @in_vchTranType in ('INV_MOVE','INV_ADJUST') AND @in_vchSubTranType IN ('MOVE_LPN','MOVE_ON_PC','MOVE_PUTAWAY','MOVE_SN_DEST','ADJUST_IN_TO_ERP','ADJUST_OUT_TO_ERP')
				BEGIN
					INSERT INTO [dbo].[t_host_wms_trans_export]
							   ([record_id]
							   ,[host_record_id]
							   ,[processing_code]
							   ,[processing_status]
							   ,[app_id]
							   ,[app_name]
							   ,[tran_type]
							   ,[sub_tran_type]
							   ,[description]
							   ,[start_tran_datetime]
							   ,[end_tran_datetime]
							   ,[warehouse]
							   ,[to_warehouse]
							   ,[location]
							   ,[to_location]
							   ,[owner]
							   ,[to_owner]
							   ,[item_number]
							   ,[quantity]
							   ,[quantity_uom]
							   ,[after_quantity]
							   ,[after_quantity_uom]
							   ,[lot_number]
							   ,[after_lot_number]
							   ,[expiry_date]
							   ,[after_expiry_date]
							   ,[serial_number]
							   ,[attribute1]
							   ,[after_attribute1]
							   ,[attribute2]
							   ,[after_attribute2]
							   ,[attribute3]
							   ,[after_attribute3]
							   ,[attribute4]
							   ,[after_attribute4]
							   ,[attribute5]
							   ,[after_attribute5]
							   ,[user_id]
							   ,[reference_number]
							   ,[control_number]
							   ,[lpn]
							   ,[after_lpn]
							   ,[status]
							   ,[after_status]
							   ,[zone]
							   ,[order_number]
							   ,[line_number]
							   ,[control_value_1]
							   ,[control_value_2]
							   ,[reason_code]
							   ,[user_def1]
							   ,[user_def2]
							   ,[user_def3]
							   ,[user_def4]
							   ,[user_def5]
							   ,[user_def6]
							   ,[user_def7]
							   ,[user_def8]
							   ,[user_def9]
							   ,[user_def10]
							   ,[device]
							   ,[create_date]
							   ,[create_by]
							   ,[interface_plan_uom]
							   ,[interface_quantity])
						 VALUES
							   (NEWID()
							   ,@in_vchHostRecordID
							   ,@v_vchProcessingCode  
							   ,@v_vchProcessingStatus
							   ,@in_vchApplicationID
							   ,@in_vchAppName
							   ,@in_vchTranType
							   ,@in_vchSubTranType
							   ,@in_vchDescription
							   ,@in_dtStartTranDate
							   ,@in_dtEndTranDate
							   ,@in_vchWhID
							   ,(CASE ISNULL(@in_vchToWhID,'') WHEN '' THEN @in_vchWhID ELSE @in_vchToWhID END)		
							   ,@in_vchLocation
							   ,@in_vchToLocation
							   ,@in_vchOwner
							   ,(CASE ISNULL(@in_vchToOwner,'') WHEN '' THEN @in_vchOwner ELSE @in_vchToOwner END)		
							   ,@in_vchItemNumber
							   ,@in_fltQuantity
							   ,@in_vchUOM
							   ,@in_fltAfterQuantity
							   ,(CASE ISNULL(@in_vchAfterUOM,'') WHEN '' THEN @in_vchUOM ELSE @in_vchAfterUOM END)
							   ,@in_vchLotNumber
							   ,(CASE ISNULL(@in_vchAfterLotNumber,'') WHEN '' THEN @in_vchLotNumber ELSE @in_vchAfterLotNumber END)
							   ,(CASE @in_dtExpiryDate WHEN NULL THEN NULL ELSE @in_dtExpiryDate END)
							   ,(CASE @in_dtAfterExpiryDate WHEN NULL THEN NULL ELSE @in_dtAfterExpiryDate END)
							   ,@in_vchSerialNumber
							   ,(CASE ISNULL(@in_vchAttribute1,'') WHEN '' THEN NULL ELSE @in_vchAttribute1 END)
							   ,(CASE ISNULL(@in_vchAfterAttribute1,'') WHEN '' THEN NULL ELSE @in_vchAfterAttribute1 END)
							   ,(CASE ISNULL(@in_vchAttribute2,'') WHEN '' THEN NULL ELSE @in_vchAttribute2 END)
							   ,(CASE ISNULL(@in_vchAfterAttribute2,'') WHEN '' THEN NULL ELSE @in_vchAfterAttribute2 END)
							   ,(CASE ISNULL(@in_vchAttribute3,'') WHEN '' THEN NULL ELSE @in_vchAttribute3 END)
							   ,(CASE ISNULL(@in_vchAfterAttribute3,'') WHEN '' THEN NULL ELSE @in_vchAfterAttribute3 END)
							   ,(CASE ISNULL(@in_vchAttribute4,'') WHEN '' THEN NULL ELSE @in_vchAttribute4 END)
							   ,(CASE ISNULL(@in_vchAfterAttribute4,'') WHEN '' THEN NULL ELSE @in_vchAfterAttribute4 END)
							   ,(CASE ISNULL(@in_vchAttribute5,'') WHEN '' THEN NULL ELSE @in_vchAttribute5 END)
							   ,(CASE ISNULL(@in_vchAfterAttribute5,'') WHEN '' THEN NULL ELSE @in_vchAfterAttribute5 END)
							   ,@in_vchUserID
							   ,@in_vchReferenceNumber
							   ,@in_vchControlNumber
							   ,(CASE ISNULL(@in_vchLPN,'') WHEN '' THEN NULL ELSE @in_vchLPN END)
							   ,(CASE ISNULL(@in_vchAfterLPN,'') WHEN '' THEN NULL ELSE @in_vchAfterLPN END)
							   ,(CASE ISNULL(@in_vchStatus,'') WHEN '' THEN NULL ELSE @in_vchStatus END)
							   ,(CASE ISNULL(@in_vchAfterStatus,'') WHEN '' THEN NULL ELSE @in_vchAfterStatus END)
							   ,@in_vchZone
							   ,@in_vchOrderNumber
							   ,@in_vchLineNumber
							   ,@in_vchControlValue1
							   ,@in_vchControlValue2
							   ,@in_vchReasonCode
							   ,@in_vchDUDF1
							   ,@in_vchDUDF2
							   ,@in_vchDUDF3
							   ,@in_vchDUDF4
							   ,@in_vchDUDF5
							   ,@in_vchDUDF6
							   ,@in_fltDUDF7
							   ,@in_fltDUDF8
							   ,@in_dtpDUDF9
							   ,@in_dtpDUDF10
							   ,@in_vchDevice
							   ,GETDATE()
							   ,@in_vchUserID
							   ,@in_vchDUDF6
							   ,@in_fltDUDF7)
				END
			/*
			ELSE IF @in_vchTranType = 'INV_ADJUST' AND @in_vchSubTranType IN ('ADJUST_IN_TO_ERP','ADJUST_OUT_TO_ERP')
				BEGIN
					INSERT INTO [t_host_wms_inventory_adjust_export]
						([host_record_id]
					   ,[tran_code]
					   ,[processing_code]
					   ,[processing_status]
					   ,[wh_id]
					   ,[after_wh_id]
					   ,[owner_id]
					   ,[item_number]
					   ,[uom]
					   ,[lot_number]
					   ,[expiry_date]
					   ,[serial_number]
					   ,[attribute1]
					   ,[attribute2]
					   ,[attribute3]
					   ,[attribute4]
					   ,[attribute5]
					   ,[quantity_before]
					   ,[quantity_after]
					   ,[quantity_change]
					   ,[location_before]
					   ,[location_after]
					   ,[inventory_status_before]
					   ,[inventory_status_after]
					   ,[lpn_before]
					   ,[lpn_after]
					   ,[reason_code]
					   ,[create_date]
					   ,[create_by])
					VALUES
					   (@in_vchHostRecordID		
					   ,@in_vchTranType			
					   ,@v_vchProcessingCode	
					   ,@v_vchProcessingStatus	
					   ,@in_vchWhID				
					   ,(CASE ISNULL(@in_vchToWhID,'') WHEN '' THEN @in_vchWhID ELSE @in_vchToWhID END)		
					   ,(CASE ISNULL(@in_vchToOwner,'') WHEN '' THEN @in_vchOwner ELSE @in_vchToOwner END)		
					   ,@in_vchItemNumber		
					   ,(CASE ISNULL(@in_vchAfterUOM,'') WHEN '' THEN @in_vchUOM ELSE @in_vchAfterUOM END)
					   ,(CASE ISNULL(@in_vchAfterLotNumber,'') WHEN '' THEN @in_vchLotNumber ELSE @in_vchAfterLotNumber END)
					   ,(CASE ISNULL(@in_dtAfterExpiryDate,'') WHEN '' THEN @in_dtExpiryDate ELSE @in_dtAfterExpiryDate END)
					   ,@in_vchSerialNumber		
					   ,(CASE ISNULL(@in_vchAfterAttribute1,'') WHEN '' THEN @in_vchAttribute1 ELSE @in_vchAfterAttribute1 END)
					   ,(CASE ISNULL(@in_vchAfterAttribute2,'') WHEN '' THEN @in_vchAttribute2 ELSE @in_vchAfterAttribute2 END)
					   ,(CASE ISNULL(@in_vchAfterAttribute3,'') WHEN '' THEN @in_vchAttribute3 ELSE @in_vchAfterAttribute3 END)
					   ,(CASE ISNULL(@in_vchAfterAttribute4,'') WHEN '' THEN @in_vchAttribute4 ELSE @in_vchAfterAttribute4 END)
					   ,(CASE ISNULL(@in_vchAfterAttribute5,'') WHEN '' THEN @in_vchAttribute5 ELSE @in_vchAfterAttribute5 END)
					   ,@v_fltBeforeQuantity
					   ,@in_fltAfterQuantity	
					   ,@in_fltQuantity			
					   ,@in_vchControlValue1	--@in_vchLocation			
					   ,@in_vchControlValue2	--@in_vchToLocation		
					   ,@in_vchStatus			
					   ,@in_vchAfterStatus
					   ,@in_vchLPN				
					   ,@in_vchAfterLPN			
					   ,@in_vchReasonCode		
					   ,@in_dtStartTranDate		
					   ,@in_vchUserID			
					   )
				END
			*/
			SET @out_vchErrorCode = '0';
			GOTO EXIT_LABEL
		END
		
		------------------------------------------------------------
		--  Insert into dbo.t_host_wms_ship_conf_header_export
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check for Inserting Record into Shipment Master Confirmation'
		-- Future, Add a Log action for inserting into the Process Log

		-- Header
		IF (@in_vchTranType IN ('OO_SHIP','OO_SHIP_CONSIGNMENT','OO_PARTIAL_SHIP') AND @in_vchSubTranType IN ('CONFIRM_TO_ERP','CLOSE_ORDER_ERP')) 
			OR (@in_vchTranType = 'BLIND_PICK' AND @in_vchSubTranType = 'CLOSE_ORDER_ERP')
		BEGIN
			----------------------------------------------------------
			--  Check for Required Fields for Ship Confirmation Master/Header
			------------------------------------------------------------
			IF	@in_vchSubTranType IS NULL
				OR @in_vchWhID IS NULL
				OR @in_vchOwner IS NULL 
				OR @in_vchOrderNumber IS NULL
				OR @in_vchStatus IS NULL 
			BEGIN
				------------------------------------------------------------
				--  Missing required Fields so Log into the Process Log
				------------------------------------------------------------
				if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Missing Required Data in Transaction Export'
				-- Future, Add a Log action for inserting into the Process Log
				
				IF @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
					BEGIN
						SELECT 'Field List1 :' + 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '')
											 + '] App ID: ['+ISNULL(@in_vchApplicationID, '')
											 + '] Processing Code: ['+ISNULL(@v_vchProcessingCode, '')
											 + '] Processing Status: ['+ISNULL(@v_vchProcessingStatus, '')
											 + '] Transaction Type: ['+ISNULL(@in_vchSubTranType, '') 
											 + '] Sub Transaction Type: ['+ISNULL(@in_vchTranType, '') 
											 + '] Device ID: ['+ISNULL(@in_vchDevice, '') 
											 + ']'
										 
						SELECT 'Field List 2 :' +'] Warehouse ID: ['+ISNULL(@in_vchWhID, '') 
											 + '] Owner ID: ['+ISNULL(@in_vchToOwner, '') 
											 + '] Order Number: ['+ISNULL(@in_vchOrderNumber, '') 
											 + '] Order Status: ['+ISNULL(@in_vchStatus, '') 
											 + ']' 
										 
						SELECT 'Field List 3 :' + 'UOM: ['+ISNULL(@in_vchUOM, '')
											 +'] Start Tran Date: ['+ISNULL(convert(varchar(12), @in_dtStartTranDate), '')
											 + '] User ID: ['+ISNULL(@in_vchUserID, '') 
											 + ']'
	
					END
				
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Required Fields Missing
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				SET @v_vchProcessData1 = 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
										+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
										+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
										+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
										+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
										+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
				SET @v_vchProcessData2 = 'Warehouse ID: ['+ISNULL(@in_vchWhID, '')+ ']'
										+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
										+ 'Tran Type: ['+ISNULL(@in_vchTranType, '')+ ']'
										+ 'Sub Tran Type: ['+ISNULL(@in_vchSubTranType, '')+ ']'
										+ 'Order Number: ['+ISNULL(@in_vchLocation, '')+ ']'
										+ 'Order Status: ['+ISNULL(@in_vchLocation, '')+ ']'

				SET @v_vchProcessData3 = 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '''') + ']'

				SET @v_vchProcessData4 = NULL
				SET @out_vchErrorCode = '003';
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + ']. Record ID:['+@in_vchHostRecordID+ ']'
				SET @out_vchErrorMessage = @v_vchMessage;
				GOTO WRITE_PROCESS_LOG
			END

			----------------------------------------------------------
			--  Perform Insert into t_host_wms_ship_conf_header_export
			------------------------------------------------------------
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Inserting Record t_host_wms_ship_conf_header_export'
			-- Future, Add a Log action for inserting into the Process Log
			IF NOT EXISTS(SELECT host_shipment_id FROM t_host_wms_ship_conf_header_export WHERE host_shipment_id = @in_vchHostRecordID)
				BEGIN
					INSERT INTO [t_host_wms_ship_conf_header_export]
						([host_shipment_id]
						,[processing_code]
						,[processing_status]
						,[wh_id]
						,[owner_id]
						,[order_number]
						,[order_status]
						,[order_type]
						,[department]
						,[customer_id]
						,[tracking_number]
						,[container_number]
						,[seal_number]
						,[trailer_number]
						,[carrier_code]
						,[equipment_type]
						,[cdl_license]
						,[ship_date_actual]
						,[delivery_date_plan]
						,ship_to_code
						,ship_to_name
						,ship_to_address_line_1
						,ship_to_address_line_2
						,ship_to_address_line_3
						,ship_to_city
						,ship_to_province
						,ship_to_postal_code
						,ship_to_country
						,ship_to_country_name
						,ship_to_contact_name
						,ship_to_phone_number
						,bill_to_code
						,bill_to_name
						,bill_to_address_line_1
						,bill_to_address_line_2
						,bill_to_address_line_3
						,bill_to_city
						,bill_to_province
						,bill_to_postal_code
						,bill_to_country
						,bill_to_country_name
						,bill_to_contact_name
						,bill_to_phone_number
						,user_def1
						,user_def2
						,user_def3
						,user_def4
						,user_def5
						,user_def6
						,user_def7
						,user_def8
						,user_def9
						,user_def10
						,[user_id]
						,[create_date]
						,[create_by])
					 VALUES
					   (@in_vchHostRecordID		
					   ,@v_vchProcessingCode	
					   ,@v_vchProcessingStatus	
					   ,@in_vchWhID				
					   ,@in_vchOwner			
					   ,@in_vchOrderNumber		
					   ,@in_vchOrderStatus		
					   ,@in_vchOrderType
					   ,@in_vchDepartment
					   ,@in_vchCustomerCode		
					   ,@in_vchTrackingNumber	
					   ,@in_vchContainerNo
					   ,@in_vchSealNumber		
					   ,@in_vchTrailerNumber	
					   ,@in_vchCarrierCode		
					   ,@in_vchEquipmentType	
					   ,@in_vchCDLLicense		
					   ,@in_dtShipDateActual
					   ,@in_dtDeliveryDatePlan
					   ,@in_vchShipToCode		
					   ,@in_vchShipToName		
					   ,@in_vchShipToAddr1		
					   ,@in_vchShipToAddr2		
					   ,@in_vchShipToAddr3		
					   ,@in_vchShipToCity		
					   ,@in_vchShipToProvince	
					   ,@in_vchShipToPostalCode	
					   ,@in_vchShipToCountry		
					   ,@in_vchShipToCountryName 
					   ,@in_vchShipToContactName 
					   ,@in_vchShipToPhoneNumber 
					   ,@in_vchBillToCode		
					   ,@in_vchBillToName		
					   ,@in_vchBillToAddr1		
					   ,@in_vchBillToAddr2		
					   ,@in_vchBillToAddr3		
					   ,@in_vchBillToCity		
					   ,@in_vchBillToProvince	
					   ,@in_vchBillToPostalCode	
					   ,@in_vchBillToCountry		
					   ,@in_vchBillToCountryName 
					   ,@in_vchBillToContactName 
					   ,@in_vchBillToPhoneNumber 
					   ,@in_vchHUDF1
					   ,@in_vchHUDF2
					   ,@in_vchHUDF3
					   ,@in_vchHUDF4
					   ,@in_vchHUDF5
					   ,@in_vchHUDF6
					   ,@in_fltHUDF7
					   ,@in_fltHUDF8
					   ,@in_dtpHUDF9
					   ,@in_dtpHUDF10
					   ,@in_vchUserID	
					   ,GETDATE()		
					   ,@in_vchUserID	
					   )
				END
		END
				
		------------------------------------------------------------
		--  Insert into dbo.t_host_wms_ship_conf_detail_export
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check for Inserting Record into Shipment Detail Confirmation'
		-- Future, Add a Log action for inserting into the Process Log

		-- Detail
		IF (@in_vchTranType IN ('OO_SHIP','OO_SHIP_CONSIGNMENT','OO_PARTIAL_SHIP') AND @in_vchSubTranType IN ('CONFIRM_TO_ERP','CLOSE_ORDER_ERP')) 
			OR (@in_vchTranType = 'BLIND_PICK' AND @in_vchSubTranType = 'CLOSE_ORDER_ERP')
		BEGIN
			----------------------------------------------------------
			--  Check for Required Fields for Ship Confirmation Detail
			------------------------------------------------------------
			IF	@in_vchHostRecordID IS NULL 
				OR @in_vchWhID IS NULL
				OR @in_vchOwner IS NULL
				OR @in_vchOrderNumber IS NULL
				OR @in_vchItemNumber IS NULL
				OR @in_vchLineNumber IS NULL 
				OR @in_vchUOM IS NULL
				OR @in_fltAfterQuantity IS NULL 
				OR @in_fltOrderQuantity IS NULL
				OR @in_fltShortQuantity IS NULL
			BEGIN
				------------------------------------------------------------
				--  Missing required Fields so Log into the Process Log
				------------------------------------------------------------
				IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Missing Required Data in Transaction Export'
				-- Future, Add a Log action for inserting into the Process Log
				
				IF @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
					BEGIN
						SELECT 'Field List1 :' + 'Host Record ID: ['+ISNULL(@in_vchHostRecordID, '')
											 + '] App ID: ['+ISNULL(@in_vchApplicationID, '')
											 + '] Processing Code: ['+ISNULL(@v_vchProcessingCode, '')
											 + '] Processing Status: ['+ISNULL(@v_vchProcessingStatus, '')
											 + '] Transaction Type: ['+ISNULL(@in_vchTranType, '') 
											 + '] Sub Transaction Type: ['+ISNULL(@in_vchSubTranType, '') 
											 + '] Device ID: ['+ISNULL(@in_vchDevice, '') 
											 + ']'
										 
						SELECT 'Field List 2 :' +'] Warehouse ID: ['+ISNULL(@in_vchWhID, '') 
											 + '] Owner ID: ['+ISNULL(@in_vchToOwner, '') 
											 + '] Customer ID: ['+ISNULL(@in_vchReferenceNumber, '') 
											 + '] Order Number: ['+ISNULL(@in_vchToOwner, '') 
											 + '] Order Status: ['+ISNULL(@in_vchStatus, '') 
											 + ']' 
										 
						SELECT 'Field List 3 :' + 'UOM: ['+ISNULL(@in_vchAfterUOM, '')
											 +'] Start Tran Date: ['+ISNULL(convert(varchar(12), @in_dtStartTranDate), '')
											 + '] User ID: ['+ISNULL(@in_vchUserID, '') 
											 + ']'
	
					END
				
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Required Fields Missing
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				SET @v_vchProcessData1 = 'App ID: ['+ISNULL(@in_vchApplicationID, '''') + ']'
										+ 'Processing Code: ['+ISNULL(@v_vchProcessingCode, '''')+ ']'
										+ 'Processing Status: ['+ISNULL(@v_vchProcessingStatus, '''')+ ']'
										+ 'Transaction Type: ['+ISNULL(@in_vchTranType, '''')+ ']'
										+ 'User ID: ['+ISNULL(@in_vchUserID, '''')+ ']'
										+ 'Device ID: ['+ISNULL(@in_vchDevice, '''')+ ']'
										
				SET @v_vchProcessData2 = 'Warehouse ID: ['+ISNULL(@in_vchWhID, '')+ ']'
										+ 'To Owner ID: ['+ISNULL(@in_vchToOwner, '')+ ']'
										+ 'Customer Number: ['+ISNULL(@in_vchReferenceNumber, '')+ ']'
										+ 'Tran Type: ['+ISNULL(@in_vchTranType, '')+ ']'
										+ 'Sub Tran Type: ['+ISNULL(@in_vchSubTranType, '')+ ']'
										+ 'Order Number: ['+ISNULL(@in_vchLocation, '')+ ']'
										+ 'Order Status: ['+ISNULL(@in_vchLocation, '')+ ']'
										+ 'Item Number: ['+ISNULL(@in_vchItemNumber, '')+ ']'
										+ 'Line Number: ['+ISNULL(@in_vchLineNumber, '')+ ']'
										+ 'Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltQuantity), '''')+ ']'
										+ 'Order Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltOrderQuantity), '''')+ ']'
										+ 'Short Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltShortQuantity), '''')+ ']'
				SET @v_vchProcessData3 = 'Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '''') + ']'
										+ 'UOM: ['+ISNULL(@in_vchTranType, '')+ ']'
				SET @v_vchProcessData4 = NULL
				SET @out_vchErrorCode = '003';
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + ']. Record ID:['+@in_vchHostRecordID+ ']'
				SET @out_vchErrorMessage = @v_vchMessage;
				GOTO WRITE_PROCESS_LOG
			END
			----------------------------------------------------------
			--  Perform Insert into t_host_wms_ship_conf_detail_export
			------------------------------------------------------------
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Inserting Record t_host_wms_ship_conf_detail_export'
			-- Future, Add a Log action for inserting into the Process Log

			INSERT INTO [dbo].[t_host_wms_ship_conf_detail_export]
				   ([host_shipment_id]
				   ,[processing_code]
				   ,[processing_status]
				   ,[wh_id]
				   ,[owner_id]
				   ,[order_number]
				   ,[line_number]
				   ,[item_number]
				   ,[lot_number]
				   ,[expiry_date]
				   ,[serial_number]
				   ,[uom]
				   ,[order_quantity]
				   ,[quantity]
				   ,[short_quantity]
				   ,[status]
				   ,[reason_code]
				   ,[lpn]
				   ,[location]
				   ,[user_id]
				   ,[price]
				   ,[user_def1]
				   ,[user_def2]
				   ,[user_def3]
				   ,[user_def4]
				   ,[user_def5]
				   ,[user_def6]
				   ,[user_def7]
				   ,[user_def8]
				   ,[user_def9]
				   ,[user_def10]
				   ,[attribute1]
				   ,[attribute2]
				   ,[attribute3]
				   ,[attribute4]
				   ,[attribute5]
				   ,[create_date]
				   ,[create_by]
				   ,[interface_plan_uom]
				   ,[interface_quantity]
				   )
			 VALUES
				   (@in_vchHostRecordID
				   ,@v_vchProcessingCode	
				   ,@v_vchProcessingStatus	
				   ,@in_vchWhID	
				   ,@in_vchOwner	
				   ,@in_vchOrderNumber
				   ,@in_vchLineNumber
				   ,@in_vchItemNumber
				   ,@in_vchLotNumber
				   ,@in_dtExpiryDate
				   ,@in_vchSerialNumber
				   ,@in_vchUOM
				   ,@in_fltOrderQuantity
				   ,@in_fltQuantity
				   ,@in_fltShortQuantity
				   ,@in_vchStatus
				   ,@in_vchReasonCode
				   ,@in_vchLPN
				   ,@in_vchLocation	--@in_vchControlValue1 --EPR Location
				   ,@in_vchUserID
				   ,@in_fltPrice
				   ,@in_vchDUDF1		
				   ,@in_vchDUDF2
				   ,@in_vchDUDF3
				   ,@in_vchDUDF4		-- location สุดท้ายก่อน ship
				   ,@in_vchDUDF5
				   ,@in_vchDUDF6
				   ,@in_fltDUDF7
				   ,@in_fltDUDF8
				   ,@in_dtpDUDF9
				   ,@in_dtpDUDF10
				   ,@in_vchAttribute1
				   ,@in_vchAttribute2
				   ,@in_vchAttribute3
				   ,@in_vchAttribute4
				   ,@in_vchAttribute5
				   ,GETDATE()
				   ,@in_vchUserID
				   ,@in_vchDUDF6
				   ,@in_fltDUDF7 
				   )
		END
		
		SET @out_vchErrorCode = '0';
		GOTO EXIT_LABEL;
		
		-----------------------------------------------------------------------------------
		--  After setting the message variables now write to the Process Log
		-----------------------------------------------------------------------------------
		WRITE_PROCESS_LOG:
		
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Writing Error to Process Log'
		-- Future, Add a Log action for inserting into the Process Log
	
		IF @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
			BEGIN
				SELECT	'Field List 1 :' +'App ID: ['+ISNULL(@in_vchApplicationID, '')+']'
						+'Log Type: ['+ISNULL(@v_vchMessage, '')+']'
						+'Warehouse: ['+ISNULL(@in_vchWHID, '') +']'
						+'Device: ['+ISNULL(@in_vchDevice, '')+']'
						+'Object Name: ['+ISNULL(@c_vchObjName, '')+']'
						+'Data1: ['+ISNULL(@v_vchProcessData1, '')+']'
				SELECT	'Field List 2 :' 		+'Data2: ['+ISNULL(@v_vchProcessData2, '')+']'
						+'Data3: ['+ISNULL(@v_vchProcessData3, '')+']'
						+'Data4: ['+ISNULL(@v_vchProcessData4, '')+']'
						+'Message: ['+ISNULL(@v_vchMessage, '')+']'
						+'User ID: ['+ISNULL(@in_vchUserID, '') + ']' 
			END
		
		IF @v_intLogLevel >= 5 and @v_vchLogAction = 'PRINT'  
		BEGIN
			select	'Field Length: App ID: ['+str(len(@in_vchApplicationID),10) +']'
			select	'Field Length: Log Type: ['+STR(len(@v_vchLogType), 10) +']'
			select	'Field Length: Warehouse: ['+ str( len(@in_vchWhID),10) +']'
			select	'Field Length: Device: ['+ str(len(@in_vchDevice) ,10) +']'
			select	'Field Length: Object Name: ['+ str(len(@c_vchObjName) ,10) +']'
			select	'Field Length: Data1: ['+ str(len (@v_vchProcessData1) ,10) +']'
			select	'Field Length: Data2: ['+ str(len (@v_vchProcessData2) ,10) +']'
			select	'Field Length: Data3: ['+ str(len (@v_vchProcessData3) ,10) +']'
			select	'Field Length: Data4: ['+ str(len (@v_vchProcessData4) ,10) +']'
			select	'Field Length: Message: ['+ str(len(@v_vchMessage) ,10) +']'
			select	'Field Length: User ID: ['+ str( len(@in_vchUserID),10) +']'
		END
		
		INSERT INTO [dbo].[t_com_process_log]
			([app_id],[log_type],[warehouse]
			,[device],[process]
			,[process_datetime],[data_1]
			,[data_2],[data_3],[data_4]
			,[message],[create_date],[create_by])
		VALUES
			(left(ISNULL(@in_vchApplicationID, 'NO APP ID'), 40), left(ISNULL(@v_vchLogType, 'NO LOG TYPE'), 50)
			, left(ISNULL(@in_vchWHID, 'NO WH DEFINED'), 25), left(ISNULL(@in_vchDevice, 'NO DEVICE'), 50)
			, left(ISNULL(@c_vchObjName, 'NO PROCESS/OBJECT'), 50)
			, getdate(),ISNULL(left(@v_vchProcessData1, 1000), 'NO DATA 1')
			, left(@v_vchProcessData2, 1000),left(@v_vchProcessData3, 1000),left(@v_vchProcessData4, 1000)
			, left(ISNULL(@v_vchMessage, 'NO MESSAGE'), 100), getdate(), ISNULL(left(@in_vchUserID, 10), 'OGA'))			
			
		--Print 'Done with Insert Error into Process Log'
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Finished with Writing to the Process Log Now goto Exit Label'
		-- Future, Add a Log action for inserting into the Process Log	

		GOTO EXIT_LABEL;
		
    END TRY
        
-----------------------------------------------------------------------------------
--                            Error Handling
-----------------------------------------------------------------------------------
    BEGIN CATCH    
	-- Insert a message into the Process log about the Error
	-- Use the following functions to gather as much information as possible and load into the Process Log
	--  ERROR_NUMBER: returns the error number, and is the same value of @@ERROR.
	--  ERROR_MESSAGE: returns the full message text of the error. The text includes the values supplied for any substitutable parameters, such as lengths, object names, or times.
	--  ERROR_SEVERITY: returns the severity level of the error that invoked the CATCH block.
	--  ERROR_STATE: returns the state number of the error.
	--  ERROR_LINE: returns the line number where the error occurred.
	--  ERROR_PROCEDURE: returns the name of the stored procedure or trigger for which the error occurred.
	
	if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Error Processing - Start the Begin Catch'	
		-- Future, Add a Log action for inserting into the Process Log
		
		SELECT 
			@v_intSqlErrorNumber = ERROR_NUMBER(),
			@v_vchSqlErrorMessage = ERROR_MESSAGE(),
			@v_intSqlErrorState = ERROR_STATE(),
			@v_intSqlErrorSeverity = ERROR_SEVERITY(),
			@v_intSqlErrorLine = ERROR_LINE(),
			@v_vchSqlErrorProcedure = ERROR_PROCEDURE()
		
		SET @out_vchErrorCode = ERROR_NUMBER();
		SET @out_vchErrorMessage = @v_vchSqlErrorMessage;
		SET @v_vchMessage = 'SQL Error Message: ['+ltrim(rtrim(ISNULL(@v_vchSqlErrorMessage, '')))+']'  
		SET @v_vchProcessData1 = 'SQL Error Number: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorNumber, 10), ''))) +']'  
							+'SQL Error Line: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorLine,10), '')))+']' 
							+'SQL Error State: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorState,10), '')))+']' 
							+'SQL Error Severity: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorSeverity,10), '')))+']' 
							+'SQL Error Procedure: ['+ltrim(rtrim(ISNULL(@v_vchSqlErrorProcedure, '')))+']' 
		SET  @v_vchProcessData2 = @v_vchSqlErrorMessage
		SET  @v_vchProcessData3 = ''
		SET  @v_vchProcessData4 = ''		
		SET @v_vchErrorCode = @v_intSqlErrorNumber
		
		---------------------------------------------------------------------------
		-- Print Error Message if the Logging is >= 4
		---------------------------------------------------------------------------
		if @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
		BEGIN
			select	'Field List:' +'Error Message: ['+ISNULL(@v_vchMessage, '')+']'  
			select 'SQL Error Message: ['+ISNULL(@v_vchSqlErrorMessage, '')+']'  
			select 'SQL Error Number: ['+ISNULL(STR(@v_intSqlErrorNumber, 10), '') +']'  
			select 'SQL Error Line: ['+ISNULL(STR(@v_intSqlErrorLine,10), '')+']' 
			select 'SQL Error State: ['+ISNULL(STR(@v_intSqlErrorState,10), '')+']' 
			select 'SQL Error Severity: ['+ISNULL(STR(@v_intSqlErrorSeverity,10), '')+']' 
			select 'SQL Error Procedure: ['+ISNULL(@v_vchSqlErrorProcedure, '')+']' 
		END	
		
			
		INSERT INTO [dbo].[t_com_process_log]
			   ([app_id],[log_type],[warehouse]
			   ,[device],[process]
			   ,[process_datetime],[data_1]
			   ,[data_2],[data_3],[data_4]
			   ,[message],[create_date],[create_by])
		 VALUES
		 		(left(ISNULL(@in_vchApplicationID, 'NO APP ID'), 40), left(ISNULL(@v_vchLogType, 'NO LOG TYPE'), 50)
				, left(ISNULL(@in_vchWHID, 'NO WH DEFINED'), 25), left(ISNULL(@in_vchDevice, 'NO DEVICE'), 50)
				, left(ISNULL(@c_vchObjName, 'NO PROCESS/OBJECT'), 50)
				, getdate(),ISNULL(left(@v_vchProcessData1, 1000), 'NO DATA')
				, left(@v_vchProcessData2, 1000),left(@v_vchProcessData3, 1000),left(@v_vchProcessData4, 1000)
				,left(ISNULL(@v_vchMessage, 'Part of the SQL Server Message is returning NULL' ), 100)
				, getdate(), ISNULL(@in_vchUserID,'OGA'))
	END CATCH
	
-----------------------------------------------------------------------------------
--                            Exit the Process
-----------------------------------------------------------------------------------
EXIT_LABEL:
	if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Exiting Sproc'
		-- Future, Add a Log action for inserting into the Process Log		
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_LogManager (modified 2021-06-21 17:46:53)
--2021-01-06 : ปรับเพิ่ม Parameter Department (SHIP)
CREATE PROCEDURE [dbo].[usp_LogManager]
	@in_vchApplicationID			VARCHAR(40),			--Required
	@in_vchAppName					NVARCHAR(100)	= NULL,
	@in_vchDevice					NVARCHAR(50),			--Required
	@in_vchUserID					NVARCHAR(25),			--Required
	@in_vchLogType					NVARCHAR(50),			--Required
	--  Process Log Variables
	@in_vchProcess					NVARCHAR(50)	= NULL,	--Required
	@in_dtProcessDateTime			DATETIME		= NULL,	--Required
	@in_vchData1					NVARCHAR(1000)	= NULL,	--Required
	@in_vchData2					NVARCHAR(1000)	= NULL,
	@in_vchData3					NVARCHAR(1000)	= NULL,
	@in_vchData4					NVARCHAR(1000)	= NULL,
	--  Tran Log Variables
	@in_vchTranType					NVARCHAR(20)	= NULL,	--Required
	@in_vchSubTranType				NVARCHAR(20)	= NULL,
	@in_vchDescription				NVARCHAR(100)	= NULL,
	@in_dtStartTranDate				DATETIME		= NULL,	--Required
	@in_dtEndTranDate				DATETIME		= NULL,
	@in_vchWhID 					NVARCHAR(25)	= NULL,	--Required
	@in_vchToWhID 					NVARCHAR(25)	= NULL,
	@in_vchLocation					NVARCHAR(50)	= NULL,	--Required
	@in_vchToLocation				NVARCHAR(50)	= NULL,
	@in_vchOwner					NVARCHAR(50)	= NULL,
	@in_vchToOwner					NVARCHAR(50)	= NULL,
	@in_vchItemNumber				NVARCHAR(50)	= NULL,
	@in_fltQuantity					FLOAT			= NULL,	--Required
	@in_vchUOM						NVARCHAR(40)	= NULL,
	@in_vchBaseUOM					NVARCHAR(40)	= NULL,
	@in_fltAfterQuantity			FLOAT			= NULL,
	@in_vchAfterUOM					NVARCHAR(40)	= NULL,
	@in_vchLotNumber				NVARCHAR(100)	= NULL,
	@in_vchAfterLotNumber			NVARCHAR(100)	= NULL,
	@in_dtExpiryDate				DATETIME		= NULL,
	@in_dtAfterExpiryDate			DATETIME		= NULL,

	@in_vchAttribute1				NVARCHAR(100)	= NULL,
	@in_vchAfterAttribute1			NVARCHAR(100)	= NULL,
	@in_vchAttribute2				NVARCHAR(100)	= NULL,
	@in_vchAfterAttribute2			NVARCHAR(100)	= NULL,
	@in_vchAttribute3				NVARCHAR(100)	= NULL,
	@in_vchAfterAttribute3			NVARCHAR(100)	= NULL,
	@in_vchAttribute4				NVARCHAR(100)	= NULL,
	@in_vchAfterAttribute4			NVARCHAR(100)	= NULL,
	@in_vchAttribute5				NVARCHAR(100)	= NULL,
	@in_vchAfterAttribute5			NVARCHAR(100)	= NULL,

	@in_vchSerialNumber				NVARCHAR(50)	= NULL,
	@in_vchReferenceNumber			NVARCHAR(50)	= NULL,
	@in_vchControlNumber			NVARCHAR(50)	= NULL,
	@in_vchLPN						NVARCHAR(25)	= NULL,
	@in_vchAfterLPN					NVARCHAR(25)	= NULL,
	@in_vchParentLPN				NVARCHAR(25)	= NULL,
	@in_vchAfterParentLPN			NVARCHAR(25)	= NULL,
	@in_vchStatus					NVARCHAR(15)	= NULL,
	@in_vchAfterStatus				NVARCHAR(15)	= NULL,
	@in_vchZone						NVARCHAR(50)	= NULL,
	@in_vchOrderNumber				NVARCHAR(40)	= NULL,
	@in_vchOrderStatus				NVARCHAR(25)	= NULL,
	@in_vchOrderType				NVARCHAR(25)	= NULL,
	@in_vchLineNumber				NVARCHAR(10)	= NULL,
	@in_vchControlValue1			NVARCHAR(100)	= NULL,
	@in_vchControlValue2			NVARCHAR(100)	= NULL,
	@in_vchReasonCode				NVARCHAR(20)	= NULL,
	-- Add for outbound ship confirm
	@in_vchTrackingNumber			NVARCHAR(50)	= NULL,
	@in_vchSealNumber				NVARCHAR(50)	= NULL,
	@in_vchContainerNo				NVARCHAR(50)	= NULL,
	@in_vchTrailerNumber			NVARCHAR(50)	= NULL,
	@in_vchCarrierCode				NVARCHAR(50)	= NULL,
	@in_vchEquipmentType			NVARCHAR(50)	= NULL,
	@in_vchCDLLicense				NVARCHAR(50)	= NULL,
	-- User define field for header
	@in_vchHUDF1					NVARCHAR(255)	= NULL,
	@in_vchHUDF2					NVARCHAR(2000)	= NULL,
	@in_vchHUDF3					NVARCHAR(2000)	= NULL,
	@in_vchHUDF4					NVARCHAR(255)	= NULL,
	@in_vchHUDF5					NVARCHAR(255)	= NULL,
	@in_vchHUDF6					NVARCHAR(255)	= NULL,
	@in_fltHUDF7					FLOAT			= NULL,
	@in_fltHUDF8					FLOAT			= NULL,
	@in_dtpHUDF9					DATETIME		= NULL,
	@in_dtpHUDF10					DATETIME		= NULL,
	-- User define field for detail
	@in_vchDUDF1					NVARCHAR(100)	= NULL,
	@in_vchDUDF2					NVARCHAR(100)	= NULL,
	@in_vchDUDF3					NVARCHAR(100)	= NULL,
	@in_vchDUDF4					NVARCHAR(100)	= NULL,
	@in_vchDUDF5					NVARCHAR(100)	= NULL,
	@in_vchDUDF6					NVARCHAR(100)	= NULL,
	@in_fltDUDF7					FLOAT			= NULL,
	@in_fltDUDF8					FLOAT			= NULL,
	@in_dtpDUDF9					DATETIME		= NULL,
	@in_dtpDUDF10					DATETIME		= NULL,
	
	-- User define field for Tran log
	@in_dtUDFdatetime1				DATETIME = NULL,
	@in_dtUDFdatetime2				DATETIME = NULL,
	@in_dtUDFdatetime3				DATETIME = NULL,

	@in_vchOrderQuantity			FLOAT = NULL,
	@in_vchShortQuantity			FLOAT = NULL,
	@in_vchHostRecordID				VARCHAR(40) = NULL,
	@in_dtPostingDate				DATE = NULL,
	@in_dtReceiveDate				DATE = NULL, 
	@in_dtProductionDate			DATE = NULL,	--For Mfg Date
	@in_vchCustomerCode				NVARCHAR(50) = NULL,
	@in_vchSupplierCode				NVARCHAR(50) = NULL,

	--Mai [12/09/2013] เพิ่มคอลัมน์ที่ Insert ลง Host Ship Confirm
	@in_dtShipDateActual			DATE = NULL,
	@in_dtDeliveryDatePlan			DATE = NULL,
	@in_fltPrice					FLOAT = NULL,

	--Add new 2014-03-13 add ship to and bill to for ship confirm
	@in_vchDepartment				NVARCHAR(50)	= NULL,  
	@in_vchShipToCode				NVARCHAR(40)	= NULL,  
	@in_vchShipToName				NVARCHAR(200)	= NULL,  
	@in_vchShipToAddr1				NVARCHAR(300)	= NULL,  
	@in_vchShipToAddr2				NVARCHAR(300)	= NULL,  
	@in_vchShipToAddr3				NVARCHAR(300)	= NULL,  
	@in_vchShipToCity				NVARCHAR(50)	= NULL,  
	@in_vchShipToProvince			NVARCHAR(50)	= NULL,  
	@in_vchShipToPostalCode			NVARCHAR(50)	= NULL,  
	@in_vchShipToCountry			NVARCHAR(5)		= NULL,  
	@in_vchShipToCountryName 		NVARCHAR(50)	= NULL,  
	@in_vchShipToContactName 		NVARCHAR(50)	= NULL,  
	@in_vchShipToPhoneNumber 		NVARCHAR(50)	= NULL,  
	@in_vchBillToCode				NVARCHAR(40)	= NULL,  
	@in_vchBillToName				NVARCHAR(200)	= NULL,  
	@in_vchBillToAddr1				NVARCHAR(300)	= NULL,  
	@in_vchBillToAddr2				NVARCHAR(300)	= NULL,  
	@in_vchBillToAddr3				NVARCHAR(300)	= NULL,  
	@in_vchBillToCity				NVARCHAR(50)	= NULL,  
	@in_vchBillToProvince			NVARCHAR(50)	= NULL,  
	@in_vchBillToPostalCode			NVARCHAR(50)	= NULL,  
	@in_vchBillToCountry			NVARCHAR(5)		= NULL,  
	@in_vchBillToCountryName 		NVARCHAR(50)	= NULL,  
	@in_vchBillToContactName 		NVARCHAR(50)	= NULL,  
	@in_vchBillToPhoneNumber 		NVARCHAR(50)	= NULL,
	@in_vchComment					NVARCHAR(40)	= NULL,
	@in_dtCloseDate					DATETIME		= NULL, -- ใช้สำหรับ Partial Receipt Close Date 
	@in_vchPickLocation				NVARCHAR(50)	= NULL,
	@in_vchInputQuantity			FLOAT = NULL,
	@in_vchInputUOM					NVARCHAR(40)	= NULL,
	@in_vchErrorCode				NVARCHAR(200) = NULL OUTPUT,	--Required
	@in_vchMessage					NVARCHAR(100) = NULL OUTPUT	--Required
AS

BEGIN
	DECLARE 
    -- Error handling variables
    @c_vchObjName				NVARCHAR(50) = '[usp_LogManager]', -- The name that uniquely tags this object.
    @v_intSqlErrorNumber		INTEGER,
    @v_intSqlErrorLine			INTEGER,
    @v_intSqlErrorState			INTEGER,
    @v_intSqlErrorSeverity		INTEGER,
    @v_vchSqlErrorMessage		NVARCHAR(2048),
    @v_vchSqlErrorProcedure		NVARCHAR(200),  
    @v_vchProcessData1			NVARCHAR(1000),
    @v_vchProcessData2			NVARCHAR(1000),
    @v_vchProcessData3			NVARCHAR(1000),
    @v_vchProcessData4			NVARCHAR(1000),
    --  Log Handling Variables
    @v_intLogLevel				INTEGER = 0,  -- 0, - No Extra Logging, 3 Processing Steps, 4 More detail, 5 - Massive Detail
    @v_vchLogAction				NVARCHAR(25) = 'PRINT', --- PRINT, LOG, 
	@v_vchLogType				NVARCHAR(50),
	@v_vchTranLog				NVARCHAR(3),
	@v_vchProcessLog			NVARCHAR(3),
	@v_vchWinEventViewer		NVARCHAR(3),
	@v_vchHostInterfaceManager	NVARCHAR(3),
	@v_vchIsActive				NVARCHAR(3),
	@v_intLocale				INTEGER = 1033,
    @v_vchErrorCode				NVARCHAR(200),
	@v_vchMessage				NVARCHAR(250),
	@v_vchHostRecordID			VARCHAR(40),
	@v_vchDescription			NVARCHAR(100)	= NULL,
	
	-- Check Move between warehouse for TUF,
	@v_vchMovePlant				BIT -- 0 = in warehouse,1 = between warehouse
    
    SET NOCOUNT ON;
	    
    -- Set Constants  @in_vchProcess
	IF ISNULL(@in_vchProcess,'') <> ''
		SET @c_vchObjName = @in_vchProcess;

    SET @v_vchLogType = 'ERROR';
    ------------------------------------------------------------
	--  User ID cannot be NULL.  Set to a Default to 'SYSTEM'
	------------------------------------------------------------
	IF ISNULL(@in_vchUserID,'') = ''
		BEGIN
			SET @in_vchUserID = 'SYSTEM'
		END
    
    BEGIN TRY
		------------------------------------------------------------
		--  Check if this is only for logging to the Process Log 
		------------------------------------------------------------
	    IF @in_vchLogType = 'PROCESS' OR @in_vchLogType = 'IMPORT ERROR'
			BEGIN
				SET @v_vchProcessLog = 'YES'
				GOTO PROCESS_LOG_LABEL;
			END
		
		IF @in_vchLogType = 'WINDOWS_EVENT'
			BEGIN
				SET @v_vchWinEventViewer = 'YES'
				GOTO WINDOWS_EVENT_LABEL;
			END
			
		------------------------------------------------------------
		--  Quantity cannot be NULL.  Set to a Zero (0)
		------------------------------------------------------------
		IF @in_fltQuantity IS NULL
			SET @in_fltQuantity = 0
			
   		------------------------------------------------------------
		--  Check the Transaction Table
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Checking Transaction Table Fields'
		-- Future, Add a Log action for inserting into the Process Log	
		
		------------------------------------------------------------
		--  Check with No Warehouse and No Sub Tran Type
		------------------------------------------------------------
		IF NOT EXISTS (SELECT transaction_id FROM [dbo].[t_com_transaction] 
						WHERE app_id = @in_vchApplicationID 
						AND tran_type = @in_vchTranType
						AND sub_tran_type = @in_vchSubTranType
						AND wh_id = (CASE WHEN ISNULL(@in_vchWhID,'') = '' THEN ISNULL(@in_vchToWhID,'') ELSE ISNULL(@in_vchWhID,'') END))
			BEGIN
				------------------------------------------------------------
				--  Write an Error to Process Log that no Transaction record Exists
				------------------------------------------------------------
				IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'No Transaction in t_transaction'
				-- Future, Add a Log action for inserting into the Process Log	
				
				SET @v_vchErrorCode = 'ERROR-LOGMAN-002'  -- Transaction Does Not Exist
				SET @v_vchLogType = 'LOG MANAGER ERROR'
				SELECT @v_vchProcessData1 = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale) + '. Error Code ['+@v_vchErrorCode + '].'
				SET @v_vchProcessData2 = 'In Tran Type: '+@in_vchTranType +']'
				SET @v_vchProcessData3 = @in_vchWhID
				SET @v_vchProcessData4 = 'User ID: '+@in_vchUserID + ' App ID: '+@in_vchApplicationID
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale) + '. Error Code ['+@v_vchErrorCode + '].'
				GOTO WRITE_PROCESS_LOG
			END
		ELSE
			BEGIN
				IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Get Transaction from Transaction Table'
				-- Future, Add a Log action for inserting into the Process Log	
		
				SELECT @v_vchDescription = [description]
					, @v_vchTranLog = tran_log
					, @v_vchProcessLog = process_log 
					, @v_vchWinEventViewer = win_event_viewer
					, @v_vchHostInterfaceManager = host_interface_manager
					, @v_vchIsActive = is_active
				FROM [dbo].[t_com_transaction]
				WHERE app_id = @in_vchApplicationID 
				AND tran_type = @in_vchTranType
				AND sub_tran_type = @in_vchSubTranType 
				AND wh_id = (CASE WHEN ISNULL(@in_vchWhID,'') = '' THEN ISNULL(@in_vchToWhID,'') ELSE ISNULL(@in_vchWhID,'') END)
						
				IF ISNULL(@in_vchDescription,'') = '' 
					SET @in_vchDescription = @v_vchDescription
			END
		
	   	------------------------------------------------------------
		--  Check for Active Transactions
		------------------------------------------------------------  
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check is Transaction Active.  Transaction is:'+ @in_vchTranType
			-- Future, Add a Log action for inserting into the Process Log	
			
		IF @v_vchIsActive = 'NO' -- Transaction is NOT Active
			BEGIN
				If @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Transaction is NOT Active.  Transaction is:'+ @in_vchTranType
					-- Future, Add a Log action for inserting into the Process Log	
			
		
				SET @v_vchErrorCode = 'ERROR-LOGMAN-001' -- Invalid Record Type
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				SELECT @v_vchProcessData1 = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
				SET @v_vchProcessData2 = 'Tran Type: '+ @in_vchTranType + ' Sub Tran Type: '+ @in_vchSubTranType
				SET @v_vchProcessData3 = 'Active: '+ @v_vchIsActive
				SET @v_vchProcessData4 = 'User ID: '+ @in_vchUserID + ' App ID: '+@in_vchApplicationID
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
			
				GOTO WRITE_PROCESS_LOG
			END  
		
	    IF @v_intLogLevel >= 3 AND @v_vchLogAction = 'PRINT'  SELECT 'Transaction Active.  Transaction is:' + @in_vchTranType
			-- Future, Add a Log action for inserting into the Process Log	
		
   		------------------------------------------------------------
		--  Insert into Tranaction Log
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Insert If Tran Log = YES.  Tran Log Variable is:' + ISNULL(@v_vchTranLog, 'NULL')
			-- Future, Add a Log action for inserting into the Process Log
			
		IF @v_vchTranLog = 'YES'
		BEGIN
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Insert Into Transaction Log'
			-- Future, Add a Log action for inserting into the Process Log
			
			----------------------------------------------------------
			--  Check for Required Fields
			--  log_type, warehouse, tran code, start tran date, location, quantity 
			-- 	app_id, device, user id, error_code
			------------------------------------------------------------
			IF @in_vchApplicationID IS NULL 
				OR @in_vchUserID IS NULL 
				OR @in_vchDevice IS NULL
				OR @in_vchTranType IS NULL 
				OR @in_vchSubTranType IS NULL
				OR @in_vchLogType IS NULL 
				OR @in_fltQuantity IS NULL
				BEGIN
					------------------------------------------------------------
					--  Missing required Fields so Log into the Process Log
					------------------------------------------------------------
					SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Invalid Record Type 
					SET @v_vchLogType =  'LOG MANAGER ERROR'
					SELECT @v_vchProcessData1 = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
					SET @v_vchProcessData2 = 'Tran Type: ['+ISNULL(@in_vchTranType, '')+ '] Log Type: ['+ISNULL(@in_vchLogType, '') + '] Warehouse ID: ['+ISNULL(@in_vchWhID, '') + '] Device ID: ['+ISNULL(@in_vchDevice, '') + ']' 
					SET @v_vchProcessData3 = 'Location: ['+ISNULL(left(@in_vchLocation,50), '''') + '] Message ['+ISNULL(left(@in_vchMessage,50), '''') + ']'
					SET @v_vchProcessData4 = 'User ID: ['+ISNULL(@in_vchUserID, '''') + '] App ID: ['+ISNULL(@in_vchApplicationID, '''') + '] Quantity ['+ISNULL(CONVERT(NVARCHAR(10), @in_fltQuantity), '''') + '] Start Tran Date ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtStartTranDate), '''') + ']'
					SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
			
					GOTO WRITE_PROCESS_LOG
				END
			ELSE
				BEGIN
					SET @v_vchHostRecordID = NEWID()

					INSERT INTO t_com_tran_log 
					  (tran_id
						,[app_id]
						,[tran_type]
						,[sub_tran_type]
						,[app_name]
						,[description]
						,[start_tran_datetime]
						,[end_tran_datetime]
						,[warehouse]
						,[to_warehouse]
						,[location]
						,[to_location]
						,[owner]
						,[to_owner]
						,[item_number]
						,[quantity]
						,[quantity_uom]
						,[after_quantity]
						,[after_quantity_uom]
						,[lot_number]
						,[after_lot_number]
						,[expiry_date]
						,[after_expiry_date]
						,[serial_number]
						,[attribute1]
						,[after_attribute1]
						,[attribute2]
						,[after_attribute2]
						,[attribute3]
						,[after_attribute3]
						,[attribute4]
						,[after_attribute4]
						,[attribute5]
						,[after_attribute5]
						,[user_id]
						,[reference_number]
						,[control_number]
						,[lpn]
						,[after_lpn]
						,[parent_lpn]
						,[after_parent_lpn]
						,[status]
						,[after_status]
						,[zone]
						,[order_number]
						,[line_number]
						,[control_value_1]
						,[control_value_2]
						,[reason_code]
						,[receive_date]
						,[mfg_date]
						,[pick_location]
						,[input_quantity]
						,[input_uom]
						,[udf_1]
						,[udf_2]
						,[udf_3]
						,[udf_4]
						,[udf_datetime_1]
						,[udf_datetime_2]
						,[udf_datetime_3]
						,[create_by]
						,[device]
						)
					VALUES(@v_vchHostRecordID
						,@in_vchApplicationID			
						,@in_vchTranType				
						,@in_vchSubTranType				
						,@in_vchAppName					
						,@in_vchDescription				
						,@in_dtStartTranDate			
						,@in_dtEndTranDate				
						,@in_vchWhID					
						,@in_vchToWhID					
						,@in_vchLocation				
						,@in_vchToLocation				
						,@in_vchOwner					
						,@in_vchToOwner					
						,@in_vchItemNumber				
						,@in_fltQuantity				
						,@in_vchUOM						
						,@in_fltAfterQuantity			
						,@in_vchAfterUOM				
						,@in_vchLotNumber				
						,@in_vchAfterLotNumber			
						,@in_dtExpiryDate				
						,@in_dtAfterExpiryDate			
						,@in_vchSerialNumber	
						,@in_vchAttribute1
						,@in_vchAfterAttribute1
						,@in_vchAttribute2
						,@in_vchAfterAttribute2
						,@in_vchAttribute3
						,@in_vchAfterAttribute3
						,@in_vchAttribute4
						,@in_vchAfterAttribute4
						,@in_vchAttribute5
						,@in_vchAfterAttribute5	
						,@in_vchUserID					
						,@in_vchReferenceNumber			
						,@in_vchControlNumber			
						,@in_vchLPN						
						,@in_vchAfterLPN				
						,@in_vchParentLPN				
						,@in_vchAfterParentLPN			
						,@in_vchStatus					
						,@in_vchAfterStatus				
						,@in_vchZone					
						,@in_vchOrderNumber				
						,@in_vchLineNumber				
						,@in_vchControlValue1			
						,@in_vchControlValue2			
						,@in_vchReasonCode
						,@in_dtReceiveDate	
						,@in_dtProductionDate
						,@in_vchPickLocation
						,@in_vchInputQuantity
						,@in_vchInputUOM			
						,@in_vchHUDF1					
						,@in_vchHUDF2					
						,@in_vchHUDF3					
						,@in_vchHUDF4					
						,@in_dtUDFdatetime1				
						,@in_dtUDFdatetime2				
						,@in_dtUDFdatetime3				
						,@in_vchUserID					
						,@in_vchDevice
						)
				END
		END
		
		------------------------------------------------------------
		--  Call Host Interface Manager
		------------------------------------------------------------
		if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check Host Interface Manager = ' + ISNULL(@v_vchHostInterfaceManager, 'NULL')
			-- Future, Add a Log action for inserting into the Process Log
			 
		IF @v_vchHostInterfaceManager = 'YES' OR @v_vchMovePlant = 1
		BEGIN
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Calling Host Interface Manager'
			-- Future, Add a Log action for inserting into the Process Log
			
				EXEC usp_HostInterfaceManager @in_vchApplicationID		= @in_vchApplicationID		
											 ,@in_vchAppName			= @in_vchAppName			
											 ,@in_vchDevice				= @in_vchDevice				
											 ,@in_vchUserID				= @in_vchUserID				
											 ,@in_vchTranType			= @in_vchTranType			
											 ,@in_vchSubTranType		= @in_vchSubTranType		
											 ,@in_vchDescription		= @in_vchDescription		
											 ,@in_dtStartTranDate		= @in_dtStartTranDate		
											 ,@in_dtEndTranDate			= @in_dtEndTranDate			
											 ,@in_vchWhID 				= @in_vchWhID 				
											 ,@in_vchToWhID 			= @in_vchToWhID 			
											 ,@in_vchLocation			= @in_vchLocation			
											 ,@in_vchToLocation			= @in_vchToLocation			
											 ,@in_vchOwner				= @in_vchOwner				
											 ,@in_vchToOwner			= @in_vchToOwner			
											 ,@in_vchItemNumber			= @in_vchItemNumber			
											 ,@in_fltQuantity			= @in_fltQuantity			
											 ,@in_vchUOM				= @in_vchUOM				
											 ,@in_fltAfterQuantity		= @in_fltAfterQuantity		
											 ,@in_vchAfterUOM			= @in_vchAfterUOM			
											 ,@in_vchLotNumber			= @in_vchLotNumber			
											 ,@in_vchAfterLotNumber		= @in_vchAfterLotNumber		
											 ,@in_dtExpiryDate			= @in_dtExpiryDate			
											 ,@in_dtAfterExpiryDate		= @in_dtAfterExpiryDate		
											 ,@in_vchSerialNumber		= @in_vchSerialNumber		
											 ,@in_vchAttribute1			= @in_vchAttribute1			
											 ,@in_vchAfterAttribute1	= @in_vchAfterAttribute1	
											 ,@in_vchAttribute2			= @in_vchAttribute2			
											 ,@in_vchAfterAttribute2	= @in_vchAfterAttribute2	
											 ,@in_vchAttribute3			= @in_vchAttribute3			
											 ,@in_vchAfterAttribute3	= @in_vchAfterAttribute3	
											 ,@in_vchAttribute4			= @in_vchAttribute4			
											 ,@in_vchAfterAttribute4	= @in_vchAfterAttribute4	
											 ,@in_vchAttribute5			= @in_vchAttribute5			
											 ,@in_vchAfterAttribute5	= @in_vchAfterAttribute5	
											 ,@in_vchReferenceNumber	= @in_vchReferenceNumber	
											 ,@in_vchControlNumber		= @in_vchControlNumber		
											 ,@in_vchParentLPN			= @in_vchParentLPN			
											 ,@in_vchToParentLPN		= @in_vchAfterParentLPN		
											 ,@in_vchLPN				= @in_vchLPN				
											 ,@in_vchAfterLPN			= @in_vchAfterLPN			
											 ,@in_vchStatus				= @in_vchStatus				
											 ,@in_vchAfterStatus		= @in_vchAfterStatus		
											 ,@in_vchZone				= @in_vchZone				
											 ,@in_vchOrderNumber		= @in_vchOrderNumber		
											 ,@in_vchOrderStatus		= @in_vchOrderStatus		
											 ,@in_vchOrderType			= @in_vchOrderType			
											 ,@in_vchLineNumber			= @in_vchLineNumber			
											 ,@in_vchControlValue1		= @in_vchControlValue1		
											 ,@in_vchControlValue2		= @in_vchControlValue2		
											 ,@in_vchReasonCode			= @in_vchReasonCode			
											 ,@in_vchTrackingNumber		= @in_vchTrackingNumber		
											 ,@in_vchSealNumber			= @in_vchSealNumber			
											 ,@in_vchContainerNo		= @in_vchContainerNo		
											 ,@in_vchTrailerNumber		= @in_vchTrailerNumber		
											 ,@in_vchCarrierCode		= @in_vchCarrierCode		
											 ,@in_vchEquipmentType		= @in_vchEquipmentType		
											 ,@in_vchCDLLicense			= @in_vchCDLLicense			
											 ,@in_vchHUDF1				= @in_vchHUDF1				
											 ,@in_vchHUDF2				= @in_vchHUDF2				
											 ,@in_vchHUDF3				= @in_vchHUDF3				
											 ,@in_vchHUDF4				= @in_vchHUDF4				
											 ,@in_vchHUDF5				= @in_vchHUDF5				
											 ,@in_vchHUDF6				= @in_vchHUDF6				
											 ,@in_fltHUDF7				= @in_fltHUDF7				
											 ,@in_fltHUDF8				= @in_fltHUDF8				
											 ,@in_dtpHUDF9				= @in_dtpHUDF9				
											 ,@in_dtpHUDF10				= @in_dtpHUDF10				
											 ,@in_vchDUDF1				= @in_vchDUDF1				
											 ,@in_vchDUDF2				= @in_vchDUDF2				
											 ,@in_vchDUDF3				= @in_vchDUDF3				
											 ,@in_vchDUDF4				= @in_vchDUDF4				
											 ,@in_vchDUDF5				= @in_vchDUDF5				
											 ,@in_vchDUDF6				= @in_vchDUDF6				
											 ,@in_fltDUDF7				= @in_fltDUDF7				
											 ,@in_fltDUDF8				= @in_fltDUDF8				
											 ,@in_dtpDUDF9				= @in_dtpDUDF9				
											 ,@in_dtpDUDF10				= @in_dtpDUDF10				
											 ,@in_vchUDFdatetime1		= @in_dtUDFdatetime1		
											 ,@in_vchUDFdatetime2		= @in_dtUDFdatetime2		
											 ,@in_vchUDFdatetime3		= @in_dtUDFdatetime3		
											 ,@in_fltOrderQuantity		= @in_vchOrderQuantity		
											 ,@in_fltShortQuantity		= @in_vchShortQuantity		
											 ,@in_vchHostRecordID		= @in_vchHostRecordID		
											 ,@in_dtPostingDate			= @in_dtPostingDate			
											 ,@in_dtReceiveDate			= @in_dtReceiveDate			
											 ,@in_dtProductionDate		= @in_dtProductionDate		
											 ,@in_vchCustomerCode		= @in_vchCustomerCode		
											 ,@in_vchSupplierCode		= @in_vchSupplierCode		
											 ,@in_dtShipDateActual		= @in_dtShipDateActual		
											 ,@in_dtDeliveryDatePlan	= @in_dtDeliveryDatePlan	
											 ,@in_fltPrice				= @in_fltPrice				
											 ,@in_vchShipToCode			= @in_vchShipToCode			
											 ,@in_vchShipToName			= @in_vchShipToName			
											 ,@in_vchShipToAddr1		= @in_vchShipToAddr1		
											 ,@in_vchShipToAddr2		= @in_vchShipToAddr2		
											 ,@in_vchShipToAddr3		= @in_vchShipToAddr3		
											 ,@in_vchShipToCity			= @in_vchShipToCity			
											 ,@in_vchShipToProvince		= @in_vchShipToProvince		
											 ,@in_vchShipToPostalCode	= @in_vchShipToPostalCode	
											 ,@in_vchShipToCountry		= @in_vchShipToCountry		
											 ,@in_vchShipToCountryName 	= @in_vchShipToCountryName 	
											 ,@in_vchShipToContactName 	= @in_vchShipToContactName 	
											 ,@in_vchShipToPhoneNumber 	= @in_vchShipToPhoneNumber 	
											 ,@in_vchBillToCode			= @in_vchBillToCode			
											 ,@in_vchBillToName			= @in_vchBillToName			
											 ,@in_vchBillToAddr1		= @in_vchBillToAddr1		
											 ,@in_vchBillToAddr2		= @in_vchBillToAddr2		
											 ,@in_vchBillToAddr3		= @in_vchBillToAddr3		
											 ,@in_vchBillToCity			= @in_vchBillToCity			
											 ,@in_vchBillToProvince		= @in_vchBillToProvince		
											 ,@in_vchBillToPostalCode	= @in_vchBillToPostalCode	
											 ,@in_vchBillToCountry		= @in_vchBillToCountry		
											 ,@in_vchBillToCountryName 	= @in_vchBillToCountryName 	
											 ,@in_vchBillToContactName 	= @in_vchBillToContactName 	
											 ,@in_vchBillToPhoneNumber	= @in_vchBillToPhoneNumber	
											 ,@in_vchComment			= @in_vchComment			
											 ,@in_dtCloseDate			= @in_dtCloseDate			
											 ,@out_vchErrorCode			= @in_vchErrorCode OUTPUT	
											 ,@out_vchErrorMessage		= @in_vchMessage OUTPUT
				IF (@in_vchErrorCode <> '0')
					RETURN;

			GOTO PROCESS_LOG_LABEL;
		END
		
		PROCESS_LOG_LABEL:
   		------------------------------------------------------------
		--  Insert into Process Log
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT' SELECT 'Check Process Log: Variable is:' + ISNULL(@v_vchProcessLog, 'NULL')
		-- Future, Add a Log action for inserting into the Process Log
		
		IF (@v_vchProcessLog = 'YES' AND (ISNULL(@in_vchErrorCode,'') NOT IN ('0','')))
		BEGIN
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT' SELECT 'Starting Process = YES'
			-- Future, Add a Log action for inserting into the Process Log
		 
			----------------------------------------------------------
			--  Check for Required Fields
			--  log_type, warehouse, tran code, start tran date, location, quantity 
			-- 	app_id, device, user id, error_code
			------------------------------------------------------------
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  SELECT 'Checking Required Fields for Process Log'
			-- Future, Add a Log action for inserting into the Process Log		
			IF ISNULL(@in_vchData1,'') = ''
				SET @in_vchData1 = @in_vchErrorCode
			IF @in_vchApplicationID IS NULL OR @in_vchUserID IS NULL OR @in_vchDevice IS NULL
				OR @in_vchErrorCode IS NULL OR @in_vchLogType IS NULL OR @in_vchData1 IS NULL
				OR @in_vchMessage IS NULL OR @in_vchProcess IS NULL OR @in_dtProcessDateTime IS NULL
			BEGIN
				------------------------------------------------------------
				--  Missing Required Fields 
				------------------------------------------------------------
				IF @v_intLogLevel >= 3 AND @v_vchLogAction = 'PRINT'  SELECT 'Missing Required Fields'
				
				IF @v_intLogLevel >= 4 AND @v_vchLogAction = 'PRINT'  SELECT 'Field List:' +'App ID: ['+ISNULL(@in_vchApplicationID, '')+ '] Device ID: ['+ISNULL(@in_vchDevice, '')
																	  + '] Error Code: ['+ISNULL(@in_vchErrorCode, '') + '] Log Type: ['+ISNULL(@in_vchLogType, '') 
																	  + '] Data 1: ['+ISNULL(@in_vchData1, '')+ '] User ID: ['+ISNULL(@in_vchUserID, '')+ '] Message: ['+ISNULL(@in_vchMessage, '') 
																	  + '] Process: ['+ISNULL(@in_vchProcess, '')+ '] Process Date: ['+ISNULL(CONVERT(varchar(10), @in_dtProcessDateTime), '')+ '] Message: ['+ISNULL(@in_vchMessage, '') + ']' 
				
				-- Future, Add a Log action for inserting into the Process Log
				SET @v_vchErrorCode = 'ERROR-LOGMAN-003' -- Missing Required Fields
				SET @v_vchLogType =  'LOG MANAGER ERROR'
				SELECT @v_vchProcessData1 = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
				SET @v_vchProcessData2 = 'Error Code: ['+ISNULL(@in_vchErrorCode, '')+ '] Log Type: ['+ISNULL(@in_vchLogType, '') + '] Warehouse ID: ['+ISNULL(@in_vchWhID, '') + '] Device ID: ['+ISNULL(@in_vchDevice, '') + ']' 
				SET @v_vchProcessData3 = 'Data1: ['+ISNULL(left(@in_vchData1,1000), '') + '] Message ['+ISNULL(left(@in_vchMessage,100), '') + ']'
				SET @v_vchProcessData4 = 'User ID: ['+ISNULL(@in_vchUserID, '') + '] App ID: ['+ISNULL(@in_vchApplicationID, '') + '] Process ['+ISNULL(@in_vchProcess, '') + '] Process Date Time ['+ISNULL(CONVERT(NVARCHAR(10), @in_dtProcessDateTime), '') + ']'
				SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
				GOTO WRITE_PROCESS_LOG;
			END
			
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Writing into Process Log'
			-- Future, Add a Log action for inserting into the Process Log		
		
			SET @v_vchErrorCode = @in_vchErrorCode
			SET @v_vchLogType =  @in_vchLogType
			
			SET @v_vchProcessData1 = ISNULL(@in_vchData1, dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].')
			SET @v_vchProcessData2 = ISNULL(@in_vchData2, 'Tran Type: '+ @in_vchTranType + ' Sub Tran Type: '+ @in_vchSubTranType)
			SET @v_vchProcessData3 = ISNULL(@in_vchData3, 'Active: ' + @v_vchIsActive)
			SET @v_vchProcessData4 = ISNULL(@in_vchData4, 'User ID: '+@in_vchUserID + ' App ID: ' + @in_vchApplicationID)
			SELECT @v_vchMessage = dbo.usf_get_locale_text_value(@v_vchErrorCode, @v_intLocale)+ '. Error Code ['+@v_vchErrorCode + '].'
			
			IF (@v_vchMessage LIKE '%NO RESOURCE CONFIGURED%')
				BEGIN
					SET @v_vchMessage = @in_vchMessage;
				END
				
			INSERT INTO [dbo].[t_com_process_log]
				   ([app_id]
				   ,[log_type]
				   ,[warehouse]
				   ,[device]
				   ,[process]
				   ,[process_datetime]
				   ,[data_1]
				   ,[data_2]
				   ,[data_3]
				   ,[data_4]
				   ,[message]
				   ,[create_date]
				   ,[create_by])
			 VALUES
				(LEFT(ISNULL(@in_vchApplicationID, 'NO APP ID'), 40)
				, LEFT(ISNULL(@v_vchLogType, 'NO LOG TYPE'), 50)
				, LEFT(ISNULL(@in_vchWhID, 'NO WH DEFINED'), 25)
				, LEFT(ISNULL(@in_vchDevice, 'NO DEVICE'), 50)
				, LEFT(ISNULL(@c_vchObjName, 'NO PROCESS/OBJECT'), 50)
				, GETDATE()
				, ISNULL(LEFT(@v_vchProcessData1, 1000), 'NO DATA')
				, LEFT(@v_vchProcessData2, 1000)
				, LEFT(@v_vchProcessData3, 1000)
				, LEFT(@v_vchProcessData4, 1000)
				, LEFT(ISNULL(@v_vchMessage, 'NO MESSAGE'), 100)
				, GETDATE()
				, ISNULL(LEFT(@in_vchUserID, 25), 'SYSTEM'))
		
			IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Writing into Process Log Complete'
			-- Future, Add a Log action for inserting into the Process Log		
		END
		
		------------------------------------------------------------
		-- Check to see if we should log to the Windows Event Viewer
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Check Event Viewer Variable'
			-- Future, Add a Log action for inserting into the Process Log		
			
		IF @v_vchWinEventViewer IS NULL OR @v_vchWinEventViewer = 'NO'
			GOTO EXIT_LABEL;


		WINDOWS_EVENT_LABEL:
   		------------------------------------------------------------
		--  Insert into Windows Event Viewer Log
		------------------------------------------------------------
		IF @v_vchWinEventViewer = 'YES'
			BEGIN
				IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Processing for Event Viewer'
				-- Future, Add a Log action for inserting into the Process Log		

				--  Insert into the Windows Event Viewer
				-- ???  
				SELECT ''
			END

		------------------------------------------------------------
		--  GOTO Exit becuase we are completed with SPROC
		------------------------------------------------------------
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Finished with Processing Now goto Exit Label'
		-- Future, Add a Log action for inserting into the Process Log		

   		GOTO EXIT_LABEL;
  
	-----------------------------------------------------------------------------------
	--  After setting the message variables now write to the Process Log
	--  To make this more generic, we should use the Log Manager Stored Procedure
	-----------------------------------------------------------------------------------
		WRITE_PROCESS_LOG:
		
		IF @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Writing Error to Process Log'
		-- Future, Add a Log action for inserting into the Process Log
		
		IF @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
		BEGIN
			SELECT	'Field List 1 :' +'App ID: ['+ISNULL(@in_vchApplicationID, '')+']'
					+'Log Type: ['+ISNULL(@v_vchMessage, '')+']'
					+'Warehouse: ['+ISNULL(@in_vchWhID, '') +']'
					+'Device: ['+ISNULL(@in_vchDevice, '')+']'
					+'Object Name: ['+ISNULL(@c_vchObjName, '')+']'
					+'Data1: ['+ISNULL(@v_vchProcessData1, '')+']'
			SELECT	'Field List 2 :' 		+'Data2: ['+ISNULL(@v_vchProcessData2, '')+']'
					+'Data3: ['+ISNULL(@v_vchProcessData3, '')+']'
					+'Data4: ['+ISNULL(@v_vchProcessData4, '')+']'
					+'Message: ['+ISNULL(@v_vchMessage, '')+']'
					+'User ID: ['+ISNULL(@in_vchUserID, '') + ']' 
		END
		
		IF @v_intLogLevel >= 5 and @v_vchLogAction = 'PRINT'  
		BEGIN
			SELECT	'Field Length: App ID: ['+str(len(@in_vchApplicationID),10) +']'
			SELECT	'Field Length: Log Type: ['+STR(len(@v_vchLogType), 10) +']'
			SELECT	'Field Length: Warehouse: ['+ str( len(@in_vchWhID),10) +']'
			SELECT	'Field Length: Device: ['+ str(len(@in_vchDevice) ,10) +']'
			SELECT	'Field Length: Object Name: ['+ str(len(@c_vchObjName) ,10) +']'
			SELECT	'Field Length: Data1: ['+ str(len (@v_vchProcessData1) ,10) +']'
			SELECT	'Field Length: Data2: ['+ str(len (@v_vchProcessData2) ,10) +']'
			SELECT	'Field Length: Data3: ['+ str(len (@v_vchProcessData3) ,10) +']'
			SELECT	'Field Length: Data4: ['+ str(len (@v_vchProcessData4) ,10) +']'
			SELECT	'Field Length: Message: ['+ str(len(@v_vchMessage) ,10) +']'
			SELECT	'Field Length: User ID: ['+ str( len(@in_vchUserID),10) +']'
		END
		
		INSERT INTO [dbo].[t_com_process_log]
			([app_id]
			,[log_type]
			,[warehouse]
			,[device]
			,[process]
			,[process_datetime]
			,[data_1]
			,[data_2]
			,[data_3]
			,[data_4]
			,[message]
			,[create_date]
			,[create_by])
		VALUES
			(LEFT(ISNULL(@in_vchApplicationID, 'NO APP ID'), 40)
			, LEFT(ISNULL(@v_vchLogType, 'NO LOG TYPE'), 50)
			, LEFT(ISNULL(@in_vchWhID, 'NO WH DEFINED'), 25)
			, LEFT(ISNULL(@in_vchDevice, 'NO DEVICE'), 50)
			, LEFT(ISNULL(@c_vchObjName, 'NO PROCESS/OBJECT'), 50)
			, GETDATE()
			, ISNULL(LEFT(@v_vchProcessData1, 1000), 'NO DATA')
			, LEFT(@v_vchProcessData2, 1000)
			, LEFT(@v_vchProcessData3, 1000)
			, LEFT(@v_vchProcessData4, 1000)
			, LEFT(ISNULL(@v_vchMessage, 'NO MESSAGE'), 100)
			, GETDATE()
			, ISNULL(LEFT(@in_vchUserID, 25), 'SYSTEM'))
			
		--Print 'Done with Insert Error into Process Log'
		if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  SELECT 'Finished with Writing to the Process Log Now goto Exit Label'
		-- Future, Add a Log action for inserting into the Process Log	

		SET @in_vchErrorCode = @v_vchErrorCode
		SET @in_vchMessage = @v_vchMessage
		GOTO EXIT_LABEL;
		
    END TRY
        
-----------------------------------------------------------------------------------
--                            Error Handling
-----------------------------------------------------------------------------------
    BEGIN CATCH 
		-- Insert a message into the Process log about the Error
		-- Use the following functions to gather as much information as possible and load into the Process Log
		-- ERROR_NUMBER: returns the error number, and is the same value of @@ERROR.
		-- ERROR_MESSAGE: returns the full message text of the error. The text includes the values supplied for any substitutable parameters, such as lengths, object names, or times.
		-- ERROR_SEVERITY: returns the severity level of the error that invoked the CATCH block.
		-- ERROR_STATE: returns the state number of the error.
		-- ERROR_LINE: returns the line number where the error occurred.
		-- ERROR_PROCEDURE: returns the name of the stored procedure or trigger for which the error occurred.
	
		if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Error Processing - Start the Begin Catch'	
			-- Future, Add a Log action for inserting into the Process Log
		
		SELECT 
			@v_intSqlErrorNumber = ERROR_NUMBER(),
			@v_vchSqlErrorMessage = ERROR_MESSAGE(),
			@v_intSqlErrorState = ERROR_STATE(),
			@v_intSqlErrorSeverity = ERROR_SEVERITY(),
			@v_intSqlErrorLine = ERROR_LINE(),
			@v_vchSqlErrorProcedure = ERROR_PROCEDURE()
		
		If (@in_vchErrorCode = '0' or @in_vchErrorCode = '')
			SET @in_vchErrorCode = ERROR_NUMBER();

		SET @v_vchMessage = 'SQL Error Message: ['+ltrim(rtrim(ISNULL(@v_vchSqlErrorMessage, '')))+']'  
		SET @v_vchProcessData1 = 'SQL Error Number: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorNumber, 10), ''))) +']'  
							+'SQL Error Line: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorLine,10), '')))+']' 
							+'SQL Error State: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorState,10), '')))+']' 
							+'SQL Error Severity: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorSeverity,10), '')))+']' 
							+'SQL Error Procedure: ['+ltrim(rtrim(ISNULL(@v_vchSqlErrorProcedure, '')))+']' 
		SET @v_vchProcessData2 = @v_vchSqlErrorMessage
		SET @v_vchProcessData3 = ''
		SET @v_vchProcessData4 = ''
		
		SET @v_vchErrorCode = @v_intSqlErrorNumber
		SET @in_vchErrorCode = @v_vchErrorCode
		SET @in_vchMessage = @v_vchMessage
		
		---------------------------------------------------------------------------
		-- Print Error Message if the Logging is >= 4
		---------------------------------------------------------------------------
		if @v_intLogLevel >= 4 and @v_vchLogAction = 'PRINT'  
		BEGIN
			select	'Field List:' +'Error Message: ['+ISNULL(@v_vchMessage, '')+']'  
			select 'SQL Error Message: ['+ISNULL(@v_vchSqlErrorMessage, '')+']'  
			select 'SQL Error Number: ['+ISNULL(STR(@v_intSqlErrorNumber, 10), '') +']'  
			select 'SQL Error Line: ['+ISNULL(STR(@v_intSqlErrorLine,10), '')+']' 
			select 'SQL Error State: ['+ISNULL(STR(@v_intSqlErrorState,10), '')+']' 
			select 'SQL Error Severity: ['+ISNULL(STR(@v_intSqlErrorSeverity,10), '')+']' 
			select 'SQL Error Procedure: ['+ISNULL(@v_vchSqlErrorProcedure, '')+']' 
		END	
			
		INSERT INTO [dbo].[t_com_process_log]
			   ([app_id]
			   ,[log_type]
			   ,[warehouse]
			   ,[device]
			   ,[process]
			   ,[process_datetime]
			   ,[data_1]
			   ,[data_2]
			   ,[data_3]
			   ,[data_4]
			   ,[message]
			   ,[create_date]
			   ,[create_by])
		 VALUES
		 		(LEFT(ISNULL(@in_vchApplicationID, 'NO APP ID'), 40)
				, LEFT(ISNULL(@v_vchLogType, 'NO LOG TYPE'), 50)
				, LEFT(ISNULL(@in_vchWhID, 'NO WH DEFINED'), 25)
				, LEFT(ISNULL(@in_vchDevice, 'NO DEVICE'), 50)
				, LEFT(ISNULL(@c_vchObjName, 'NO PROCESS/OBJECT'), 50)
				, GETDATE()
				, ISNULL(left(@v_vchProcessData1, 1000), 'NO DATA FOR DATA1')
				, LEFT(@v_vchProcessData2, 1000)
				, LEFT(@v_vchProcessData3, 1000)
				, LEFT(@v_vchProcessData4, 1000)
				, LEFT(ISNULL(@v_vchMessage, 'Part of the SQL Server Message is returning NULL' ), 100)
				, GETDATE()
				, ISNULL(@in_vchUserID,'SYSTEM'))		
	END CATCH
	
-----------------------------------------------------------------------------------
--                            Exit the Process
-----------------------------------------------------------------------------------
EXIT_LABEL:
	if @v_intLogLevel >= 3 and @v_vchLogAction = 'PRINT'  select 'Exiting Sproc'
		-- Future, Add a Log action for inserting into the Process Log		
    
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_bulk_receive_generate_running (modified 2021-12-21 10:13:39)
CREATE PROCEDURE [dbo].[usp_bulk_receive_generate_running]
	@in_dtpCreateDate			DATETIME,
	@out_ErrorMessage			NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	Begin Try
		Declare @v_vchYear			VARCHAR(40)
		Declare	@v_vchMonth			NVARCHAR(2)
		Declare	@v_vchDay			NVARCHAR(2) 
		Declare	@v_vchPrefix		NVARCHAR(5)
		Declare	@v_vchSuffix		NVARCHAR(5)
		Declare	@v_vchFormat		NVARCHAR(10)
		Declare	@v_intRunning		INT
		Declare	@v_vchRunningID		VARCHAR(40)
		Declare	@v_vchInboundOrderNumber	NVARCHAR(50)

		IF @in_dtpCreateDate is null
			set @in_dtpCreateDate = GETDATE()

		Select @v_vchYear = DATEPART(YYYY,@in_dtpCreateDate)
		Select @v_vchMonth = DATEPART(MM,@in_dtpCreateDate)
		Select @v_vchDay = DATEPART(DD,@in_dtpCreateDate)

		Select @v_vchPrefix = ISNULL(value,'') from t_wms_rule where rule_code =  'PREFIX_BULK_RECEIVE_FOR_RUNNING'
		Select @v_vchSuffix = ISNULL(value,'') from t_wms_rule where rule_code =  'SUFFIX_BULK_RECEIVE_FOR_RUNNING'
		Select @v_vchFormat = ISNULL(value,'0') from t_wms_rule where rule_code = 'FORMAT_BULK_RECEIVE_FOR_RUNNING'

		Select @v_vchRunningID = running_id,@v_intRunning = running from t_wms_running_bulk_receive where [year] = @v_vchYear and [month] = @v_vchMonth and [day] = @v_vchDay

		If (@v_intRunning is null)
			Begin
				Set @v_intRunning = 0;
			End

		Set @v_intRunning = @v_intRunning + 1;
		SET @v_vchInboundOrderNumber = ISNULL(@v_vchPrefix,'') + @v_vchYear + RIGHT('00' + @v_vchMonth,2) + RIGHT('00' + @v_vchDay,2) + RIGHT(@v_vchFormat + CONVERT(NVARCHAR,@v_intRunning),LEN(@v_vchFormat)) + @v_vchSuffix;
		
		If (@v_vchRunningID is null)
			Begin
				Set @v_vchRunningID = NEWID();
				Insert into t_wms_running_bulk_receive(year, month, day, running, prefix, sufix)
				Values(@v_vchYear,@v_vchMonth,@v_vchDay,@v_intRunning,@v_vchPrefix,@v_vchSuffix)
			End
		Else
			Begin
				Update t_wms_running_bulk_receive set running = @v_intRunning where running_id = @v_vchRunningID
			End

		Set @out_ErrorMessage = '0';
		Select @v_vchInboundOrderNumber AS inbound_order_number

	End Try
	Begin Catch
		SET @out_ErrorMessage = ERROR_MESSAGE();
	End Catch

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_com_control_ins (modified 2020-07-30 17:33:06)
CREATE PROCEDURE [dbo].[usp_com_control_ins]
(
	@v_vchFunctionID	varchar(40),
	@v_vchControlName	varchar(40),
	@v_vchControlCaption1	varchar(50),
	@v_vchControlCaption2	varchar(50),
	@v_vchControlCaption3	varchar(50),
	@v_vchControlType		varchar(40),
	@v_vchControlMessage	varchar(150),
	@v_vchControlSequence	int,
	@v_vchControlMexLength	int
)
AS
BEGIN

	INSERT INTO [dbo].[t_com_controls]
			   ([control_id]
			   ,[funtion_id]
			   ,[control_name]
			   ,[control_caption1]
			   ,[control_caption2]
			   ,[control_caption3]
			   ,[control_type]
			   ,[control_message]
			   ,[control_sequence]
			   ,[control_mexLength]
			   ,[is_active]
			   ,[create_by]
			   ,[create_date]
			   ,[update_by]
			   ,[update_date])
		 VALUES
			   (NEWID()
			   ,@v_vchFunctionID
			   ,@v_vchControlName
			   ,@v_vchControlCaption1
			   ,@v_vchControlCaption2
			   ,@v_vchControlCaption3
			   ,@v_vchControlType
			   ,@v_vchControlMessage
			   ,@v_vchControlSequence
			   ,@v_vchControlMexLength
			   ,'YES'
			   ,'OGA'
			   ,GETDATE()
			   ,'OGA'
			   ,GETDATE())
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_com_user (modified 2020-07-30 17:33:06)
-- =============================================
-- Author:		<Plyduang Pattaranon>
-- Create date: <2013-01-17 15:13>
-- Description:	<StoredProcedure get user of ConSOH Security>
-- =============================================
CREATE PROCEDURE [dbo].[usp_com_user] 
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT tran_id, user_id, name, first_name, last_name, [password], 
	locale_id, is_active, department, supervisor, email_address, domain_user_id, domain
	FROM ConSOH_Security.dbo.t_com_user
	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_convert_varchar_to_datetime (modified 2020-07-30 17:33:06)
CREATE PROCEDURE [dbo].[usp_convert_varchar_to_datetime]
(
	@in_vchApplicationID VARCHAR(40)	= NULL,
	@in_vchDate			NVARCHAR(20)	= NULL,
	@in_vchLocalID		VARCHAR(40)		= NULL,
	@out_dtValue		DATETIME		OUTPUT,
	@out_vchErrorCode	VARCHAR(50)		OUTPUT,
	@out_vchErrorMsg	NVARCHAR(500)	OUTPUT
)
AS
BEGIN

	DECLARE @v_vchFormatDate	VARCHAR(20)

	BEGIN TRY
		SELECT @v_vchFormatDate = value FROM t_wms_rule WHERE rule_code = 'RULE_FORMAT_SCAN_DATE'
		print @v_vchFormatDate
		IF @v_vchFormatDate = 'dd/MM/yy'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 3) 
			END
		ELSE IF @v_vchFormatDate = 'dd/MM/yyyy'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 103)
			END
		ELSE IF @v_vchFormatDate = 'dd.MM.yy'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 4)  
			END
		ELSE IF @v_vchFormatDate = 'dd.MM.yyyy'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 104)
			END
		ELSE IF @v_vchFormatDate = 'dd-MM-yy'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 5)  
			END
		ELSE IF @v_vchFormatDate = 'dd-MM-yyyy'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 105)
			END
		--ELSE IF @v_vchFormatDate = 'ddMMyyyy'
		--	BEGIN
		--		-- Convert Varchar to datetime
		--		SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 103)
		--	END
		--ELSE IF @v_vchFormatDate = 'ddMMyy'
		--	BEGIN
		--		-- Convert Varchar to datetime
		--		SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 3)  
		--	END
		ELSE IF @v_vchFormatDate = 'yy.MM.dd'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 2)  
			END
		ELSE IF @v_vchFormatDate = 'yyyy.MM.dd'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 102)
			END
		ELSE IF @v_vchFormatDate = 'yy/MM/dd'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 11) 
			END
		ELSE IF @v_vchFormatDate = 'yyyy/MM/dd'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 111)
			END
		ELSE IF @v_vchFormatDate = 'yyMMdd'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 12) 
			END
		ELSE IF @v_vchFormatDate = 'yyyyMMdd'
			BEGIN
				-- Convert Varchar to datetime
				SELECT @out_dtValue = CONVERT(DATETIME, @in_vchDate, 112)
			END
		ELSE
			BEGIN
				SET @out_vchErrorCode = 'NO-FORMAT'
				GOTO EXIT_LABEL
			END
	END TRY

	BEGIN CATCH
		SET @out_vchErrorCode = 'INVALID-FORMAT-DATE'
		GOTO EXIT_LABEL
	END CATCH

	-----------------------------------------------------------------------------------
	-- Exit the Process
	-----------------------------------------------------------------------------------	
	EXIT_LABEL:
		IF (@out_vchErrorCode IS NOT NULL)
			SELECT @out_vchErrorMsg = dbo.usf_get_resouce_value(@in_vchApplicationID,@out_vchErrorCode,@in_vchLocalID,@v_vchFormatDate,'@param2','@param3','@param4','@param5')
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_generate_receipt_number (modified 2020-07-30 17:33:06)
CREATE PROCEDURE [dbo].[usp_generate_receipt_number]
	@in_vchUserID			  NVARCHAR(40),
	@in_vchWhMasterID		  UNIQUEIDENTIFIER,
	@in_vchInboundMasterID	  UNIQUEIDENTIFIER,
	@out_vchReceiptHeaderID	  UNIQUEIDENTIFIER OUTPUT,
	@out_vchReceiptNumber	  NVARCHAR(50) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	DECLARE	@v_vchLastReceiptNumber	 NVARCHAR(50)
	DECLARE @v_vchInboundOrderNumber NVARCHAR(50)
	DECLARE @v_fltLastNumber		 FLOAT
	DECLARE @v_fltNextNumber		 FLOAT

	SELECT @in_vchInboundMasterID = inbound_order_master_id 
		,@v_vchInboundOrderNumber = inbound_order_number
	FROM t_wms_inbound_master 
	WHERE inbound_order_master_id = @in_vchInboundMasterID

    -- Insert statements for procedure here 
	IF (@in_vchInboundMasterID IS NOT NULL)
		BEGIN
			--GET LAST Receipt Number
			SELECT @v_fltLastNumber = CONVERT(FLOAT,RIGHT((MAX(receipt_number)),3)) 
			FROM t_wms_receipt_header 
			WHERE inbound_order_master_id = @in_vchInboundMasterID 
			IF(@v_fltLastNumber IS NULL)
				BEGIN
					SET @v_fltLastNumber = 0
				END

			SET @v_fltNextNumber = @v_fltLastNumber + 1;
			SET	@out_vchReceiptNumber = @v_vchInboundOrderNumber + '-' +  RIGHT('000'+CONVERT(VARCHAR(20),@v_fltNextNumber),3)

			BEGIN TRY
				BEGIN TRANSACTION
					SET @out_vchReceiptHeaderID = NEWID()
					INSERT INTO t_wms_receipt_header (receipt_header_id, inbound_order_master_id, receipt_number, receipt_status, create_by, create_date)
					VALUES (@out_vchReceiptHeaderID, @in_vchInboundMasterID, @out_vchReceiptNumber, 'OPEN', @in_vchUserID, GETDATE())
			
				COMMIT TRANSACTION
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION
				SET @out_vchReceiptNumber = ''
			END CATCH
		END
	ELSE
		BEGIN
			SET @out_vchReceiptNumber = ''
		END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_get_HostInterfaceID (modified 2020-07-30 17:33:06)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012-09-20
-- Description:	Get Hostinterface id
-- =============================================
CREATE PROCEDURE [dbo].[usp_get_HostInterfaceID]
	@v_vchHostInterfaceID	NVARCHAR(20) output
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
			@v_intRunningID			INT,
			@v_dtpDateNow			NVARCHAR(6)

	SET @v_dtpDateNow = LEFT(convert(nvarchar,GETDATE(),112),6);
	
	-- Add the T-SQL statements to compute the return value here
	select @v_vchHostInterfaceID = max(CONVERT(decimal,working_date)),@v_intRunningID = last_running from t_com_interface_running
	where working_date = @v_dtpDateNow group by working_date,last_running
	
	If (@v_vchHostInterfaceID is null)
		Begin
			set @v_vchHostInterfaceID = @v_dtpDateNow + '0000001';
			insert into t_com_interface_running(working_date, last_running) values(@v_dtpDateNow,1)
		End
	Else
		Begin
			set @v_vchHostInterfaceID = @v_vchHostInterfaceID + convert(nvarchar,RIGHT('0000000' + convert(nvarchar,@v_intRunningID + 1),7))
			update t_com_interface_running set last_running = last_running + 1 where working_date = @v_dtpDateNow
		End
		
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_get_application_name (modified 2020-07-30 17:33:06)
CREATE PROCEDURE [dbo].[usp_get_application_name]
	@in_vchApplication_ID	VARCHAR(40),
	@in_vchApplication_Name	NVARCHAR(255) output
AS
BEGIN
	SET NOCOUNT ON;
	
	select @in_vchApplication_Name = application_name from WM3_Security.dbo.t_com_application where app_id = @in_vchApplication_ID
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_get_resouce_value (modified 2020-07-30 17:33:06)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2012/08/21
-- Description:	Get resource
-- =============================================
CREATE PROCEDURE [dbo].[usp_get_resouce_value]
	@in_vchApplicationID	NVARCHAR(40),
	@in_vchResourceName		NVARCHAR(50),
	@in_intLocaleID			INT,
	@in_vchParam1			NVARCHAR(50),
	@in_vchParam2			NVARCHAR(50),
	@in_vchParam3			NVARCHAR(50) = null,
	@in_vchParam4			NVARCHAR(50) = null,
	@in_vchParam5			NVARCHAR(50) = null,
	@out_vchTextValue		NVARCHAR(250) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	Declare @v_vchTextValue NVARCHAR(250)
	
    -------------------------------------------------------------------------  
 --  Set Resource based on detail in the Resource Detail table  
 -------------------------------------------------------------------------  
    SELECT @v_vchTextValue = RSD.value  
	 FROM t_com_resource_detail RSD, t_com_resource_master RSM  
	 WHERE RSM.resource_master_id = RSD.resource_master_id  
	 AND RSM.resource_name = @in_vchResourceName  
	 AND RSD.locale_id = @in_intLocaleID  
	 AND RSM.app_id = @in_vchApplicationID  
   
 -------------------------------------------------------------------------  
 --  No Detail Records so set by Default in Master Record  
 -------------------------------------------------------------------------  
 IF @v_vchTextValue IS NULL  
 BEGIN  
	SELECT @v_vchTextValue = default_value  
	FROM t_com_resource_master RSM  
	WHERE RSM.resource_name = @in_vchResourceName  
 END  
   
 -------------------------------------------------------------------------  
 --  No Value in Master Record or No Master so Set a Default   
 -------------------------------------------------------------------------  
 IF @v_vchTextValue IS NULL  
 BEGIN  
	SELECT @v_vchTextValue = 'NO RESOURCE CONFIGURED'  
 END  
  
-----------------------------------------------------------------------------------  
--                            Exit the Process  
-----------------------------------------------------------------------------------  
EXIT_LABEL:  
	
	set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param1',@in_vchParam1);
	set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param2',@in_vchParam2);
	set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param3',@in_vchParam3);
	set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param4',@in_vchParam4);
	set @v_vchTextValue = REPLACE(@v_vchTextValue,'@param5',@in_vchParam5);
	
    -- Always leave from here.  
    select @v_vchTextValue AS value
	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_get_wh_rule (modified 2020-07-30 17:33:06)
CREATE PROCEDURE [dbo].[usp_get_wh_rule]
(
	@in_vchRule_code			NVARCHAR(40)	= null,
	@v_vchRule					NVARCHAR(3)		OUTPUT
)
AS
BEGIN
	------------------------------------------------------------------------------
	-- Check Rule 'Warehouse rule to scan parent LPN = YES?'
	------------------------------------------------------------------------------
	SELECT @v_vchRule = value FROM t_wms_rule where rule_code = @in_vchRule_code
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_inbound_generate_running_order (modified 2024-12-06 10:55:28)
CREATE PROCEDURE [dbo].[usp_inbound_generate_running_order]
	@in_dtpCreateDate			DATETIME,
	@out_ErrorMessage			NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	Begin Try
		Declare @v_vchYear			VARCHAR(40)
		Declare	@v_vchMonth			NVARCHAR(2)
		Declare	@v_vchDay			NVARCHAR(2) 
		Declare	@v_vchPrefix		NVARCHAR(5)
		Declare	@v_vchSuffix		NVARCHAR(5)
		Declare	@v_vchFormat		NVARCHAR(10)
		Declare	@v_intRunning		INT
		Declare	@v_vchRunningID		VARCHAR(40)
		Declare	@v_vchInboundOrderNumber	NVARCHAR(50)

		IF @in_dtpCreateDate is null
			set @in_dtpCreateDate = GETDATE()

		Select @v_vchYear = DATEPART(YYYY,@in_dtpCreateDate)
		Select @v_vchMonth = DATEPART(MM,@in_dtpCreateDate)
		Select @v_vchDay = DATEPART(DD,@in_dtpCreateDate)

		Select @v_vchPrefix = ISNULL(value,'') from t_wms_rule where rule_code = 'PREFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchSuffix = ISNULL(value,'') from t_wms_rule where rule_code = 'SUFFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchFormat = ISNULL(value,'0') from t_wms_rule where rule_code = 'FORMAT_INBOUND_ORDER_FOR_RUNNING'

		Select @v_vchRunningID = running_id,@v_intRunning = running from t_wms_running_inbound_order where [year] = @v_vchYear and [month] = @v_vchMonth and [day] = @v_vchDay

		If (@v_intRunning is null)
			Begin
				Set @v_intRunning = 0;
			End

		Set @v_intRunning = @v_intRunning + 1;
		SET @v_vchInboundOrderNumber = ISNULL(@v_vchPrefix,'') + @v_vchYear + RIGHT('00' + @v_vchMonth,2) + RIGHT('00' + @v_vchDay,2) + RIGHT(@v_vchFormat + CONVERT(NVARCHAR,@v_intRunning),LEN(@v_vchFormat)) + @v_vchSuffix;
		
		If (@v_vchRunningID is null)
			Begin
				Set @v_vchRunningID = NEWID();
				Insert into t_wms_running_inbound_order(year, month, day, running, prefix, sufix)
				Values(@v_vchYear,@v_vchMonth,@v_vchDay,@v_intRunning,@v_vchPrefix,@v_vchSuffix)
			End
		Else
			Begin
				Update t_wms_running_inbound_order set running = @v_intRunning where running_id = @v_vchRunningID
			End

		Set @out_ErrorMessage = '0';
		Select @v_vchInboundOrderNumber AS inbound_order_number

	End Try
	Begin Catch
		SET @out_ErrorMessage = ERROR_MESSAGE();
	End Catch

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_insert_transaction (modified 2021-03-15 19:13:47)
CREATE PROCEDURE [dbo].[usp_insert_transaction]
AS
	BEGIN
		DECLARE @v_vchWhID					NVARCHAR(50),
				@v_vchTranType				NVARCHAR(20),
				@v_vchSubTranType			NVARCHAR(20),
				@v_vchDesctiption			NVARCHAR(250),
				@v_vchTranLog				NVARCHAR(3),
				@v_vchProcessLog			NVARCHAR(3),
				@v_vchWinEventViewer		NVARCHAR(3),
				@v_vchHostInterfaceManager	NVARCHAR(3),
				@v_vchInterfaceImmediate	NVARCHAR(3),
				@in_vchApplication			VARCHAR(40)		= 'CC3D76CA-71B9-47CB-A933-4B1F1F489AF0'
		---------------------------------------------------------------
		--update ข้อมุลที่อยุ่ตอนนี้ทั้งหมด เพื่อเวลา Insert Recorde ใหม่จะได้ลบข้อมูลถูก
		UPDATE t_com_transaction SET create_by = 'delete'
		---------------------------------------------------------------
		declare @v_vchTranWh nvarchar(25) = ''
		select top 1 @v_vchTranWh = wh_id from t_com_transaction
		DECLARE WH_CURSOR CURSOR FOR
			SELECT wh_id FROM t_wms_wh WHERE is_active = 'YES' 
		OPEN WH_CURSOR
		FETCH NEXT FROM WH_CURSOR INTO @v_vchWhID
		WHILE @@FETCH_STATUS = 0 
			BEGIN
				--
				DECLARE TRANTYPE_CURSOR CURSOR FOR
					SELECT DISTINCT tran_type
						, sub_tran_type
						, description
						, tran_log
						, process_log
						, win_event_viewer
						, host_interface_manager
						, interface_immediate 
					FROM t_com_transaction 
					--WHERe wh_id = @v_vchTranWh
				OPEN TRANTYPE_CURSOR
				FETCH NEXT FROM TRANTYPE_CURSOR INTO @v_vchTranType,@v_vchSubTranType,@v_vchDesctiption,@v_vchTranLog,@v_vchProcessLog,@v_vchWinEventViewer,@v_vchHostInterfaceManager,@v_vchInterfaceImmediate	
				WHILE @@FETCH_STATUS = 0
					BEGIN 
						INSERT INTO [dbo].[t_com_transaction]
							   ([transaction_id]
							   ,[app_id]
							   ,[wh_id]
							   ,[tran_type]
							   ,[sub_tran_type]
							   ,[description]
							   ,[tran_log]
							   ,[process_log]
							   ,[win_event_viewer]
							   ,[host_interface_manager]
							   ,[interface_immediate]
							   ,[interface_when_tran]
							   ,[is_active]
							   ,[create_date]
							   ,[create_by])
						 VALUES
							   (NEWID()
							   ,@in_vchApplication
							   ,@v_vchWhID
							   ,@v_vchTranType
							   ,@v_vchSubTranType
							   ,@v_vchDesctiption
							   ,@v_vchTranLog
							   ,@v_vchProcessLog
							   ,@v_vchWinEventViewer
							   ,@v_vchHostInterfaceManager
							   ,@v_vchInterfaceImmediate
							   ,NULL
							   ,'YES'
							   ,GETDATE()
							   ,'SYSTEM')
						FETCH NEXT FROM TRANTYPE_CURSOR INTO @v_vchTranType,@v_vchSubTranType,@v_vchDesctiption,@v_vchTranLog,@v_vchProcessLog,@v_vchWinEventViewer,@v_vchHostInterfaceManager,@v_vchInterfaceImmediate	
					END
				CLOSE TRANTYPE_CURSOR
				DEALLOCATE TRANTYPE_CURSOR
				FETCH NEXT FROM WH_CURSOR INTO @v_vchWhID
			END
		CLOSE WH_CURSOR
		DEALLOCATE WH_CURSOR

		---------------------------------------------------------------
		--delete ข้อมูลเดิมออกทั้งหมด
		DELETE t_com_transaction WHERE create_by = 'delete'
		---------------------------------------------------------------
	END

	--select * from t_com_transaction
/*
EXEC usp_insert_transaction
*/
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_interface_process_log (modified 2020-07-30 17:33:07)
CREATE PROCEDURE [dbo].[usp_interface_process_log]
(
	@in_vchDevice		NVARCHAR(50) ='',
	@in_vchLogType		VARCHAR(25) = '',
	@in_vchProcessType	NVARCHAR(50) ='',
	@in_vchResultStatus	NVARCHAR(50) ='',
	@in_vchFileName		NVARCHAR(250)='',
	@in_vchPathFile		NVARCHAR(1000)='',
	@in_vchErrorCode	NVARCHAR(1000)='',
	@in_vchErrorMessage	NVARCHAR(1000)='',
	@in_vchRecordNumber NVARCHAR(50) = '', 
	@in_vchErrorType	NVARCHAR(50) = ''	--SP_ERROR,FILE_ERROR
)
AS
BEGIN
	INSERT INTO [dbo].[t_interface_process_log_result]
			([log_result_id]
			,[log_type]
			,[interface_process]
			,[result_status]
			,[error_code]
			,[error_msg]
			,[description]
			,[file_name]
			,[path_file]
			,[device]
			,[create_date])
		VALUES
			(NEWID()
			,@in_vchLogType
			,@in_vchProcessType
			,@in_vchResultStatus
			,@in_vchErrorCode
			,ISNULL(dbo.usf_get_locale_text_value(@in_vchErrorCode, '1033'), 'NO RESOURCE AVAILABLE FOR MESSAGE')
			,@in_vchErrorMessage 
			,@in_vchFileName
			,@in_vchPathFile
			,@in_vchDevice
			,GETDATE())
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_abnormal_result (modified 2023-03-20 09:55:14)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_abnormal_result]
(
	@in_vchCategory		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@in_vchCategory = 'RM' OR @in_vchCategory = 'PM')
	BEGIN
			SELECT analysis_group,COUNT(T.qaqc_scan_id) as abnormal FROM
			(
				SELECT DISTINCT test.qaqc_scan_id,
				ana.analysis_group,
				CASE 
					WHEN test.prefix_limit = N'NONE' THEN CASE WHEN result = test.standard_result THEN 1 ELSE 0 END 
					WHEN test.prefix_limit = N'='	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) = dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) < dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'>'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) < =dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≥'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > =dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat   (test.result,test.prefix_limit) < dbo.ConvertToFloat   (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) >= dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat  (test.result,test.prefix_limit) < dbo.ConvertToFloat  (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) >= dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat  (test.result,test.prefix_limit) <= dbo.ConvertToFloat (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat   (test.result,test.prefix_limit) <= dbo.ConvertToFloat  (test.standard_result_between,'') THEN 1 ELSE 0 END
				END AS total 
				FROM t_lims_qaqc_analysis_test test
				INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
				INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
				WHERE ref_analysis_test_id is null and test.is_tester_submit = 1
			) AS T 
			INNER JOIN t_lims_qaqc_scan qaqc ON T.qaqc_scan_id = qaqc.qaqc_scan_id
			INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
			INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
			INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
			WHERE qaqc.qc_center_scan_date is not null AND cat.item_category = @in_vchCategory
			AND total = 0 AND qc_center_scan_date >= @in_vchStartDate AND qc_center_scan_date <= @in_vchEndDate
			GROUP BY analysis_group
	END
	IF(@in_vchCategory = 'Bulk')
	BEGIN
			SELECT analysis_group,COUNT(T.qaqc_scan_bulk_id) as abnormal FROM
			(
				SELECT DISTINCT test.qaqc_scan_bulk_id,
				ana.analysis_group,
				CASE 
					WHEN test.prefix_limit = N'NONE' THEN CASE WHEN result = test.standard_result THEN 1 ELSE 0 END 
					WHEN test.prefix_limit = N'='	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) = dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) < dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'>'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) < =dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≥'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > =dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat   (test.result,test.prefix_limit) < dbo.ConvertToFloat   (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) >= dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat  (test.result,test.prefix_limit) < dbo.ConvertToFloat  (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) >= dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat  (test.result,test.prefix_limit) <= dbo.ConvertToFloat (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat   (test.result,test.prefix_limit) <= dbo.ConvertToFloat  (test.standard_result_between,'') THEN 1 ELSE 0 END
				END AS total 
				FROM t_lims_qaqc_analysis_test_bulk test
				INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
				INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
				WHERE ref_analysis_test_bulk_id is null and test.is_tester_submit = 1
		) AS T 
		INNER JOIN t_lims_qaqc_scan_bulk qaqc ON T.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
		WHERE qaqc.qc_center_scan_date is not null 
		AND total = 0 AND qc_center_scan_date >= @in_vchStartDate AND qc_center_scan_date <= @in_vchEndDate
		GROUP BY analysis_group	
	END
	IF(@in_vchCategory = 'FG')
	BEGIN
			SELECT analysis_group,COUNT(T.qaqc_scan_fg_id) as abnormal FROM
			(
				SELECT DISTINCT test.qaqc_scan_fg_id,
				ana.analysis_group,
				CASE 
					WHEN test.prefix_limit = N'NONE' THEN CASE WHEN result = test.standard_result THEN 1 ELSE 0 END 
					WHEN test.prefix_limit = N'='	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) = dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) < dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'>'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) < =dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≥'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > =dbo.ConvertToFloat(test.standard_result,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat   (test.result,test.prefix_limit) < dbo.ConvertToFloat   (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤<'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) >= dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat  (test.result,test.prefix_limit) < dbo.ConvertToFloat  (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'≤≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) >= dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat  (test.result,test.prefix_limit) <= dbo.ConvertToFloat (test.standard_result_between,'') THEN 1 ELSE 0 END
					WHEN test.prefix_limit = N'<≤'	THEN CASE WHEN dbo.ConvertToFloat(test.result,test.prefix_limit) > dbo.ConvertToFloat(test.standard_result,'') AND dbo.ConvertToFloat   (test.result,test.prefix_limit) <= dbo.ConvertToFloat  (test.standard_result_between,'') THEN 1 ELSE 0 END
				END AS total 
				FROM t_lims_qaqc_analysis_test_fg test
				INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
				INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
				WHERE ref_analysis_test_fg_id is null and test.is_tester_submit = 1
		) AS T 
		INNER JOIN t_lims_qaqc_scan_fg qaqc ON T.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
		WHERE qaqc.qc_center_scan_date is not null 
		AND total = 0 AND qc_center_scan_date >= @in_vchStartDate AND qc_center_scan_date <= @in_vchEndDate
		GROUP BY analysis_group
	END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance (modified 2023-03-21 18:00:27)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance]
(
	@in_vchCategory		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@in_vchCategory = 'RM' OR @in_vchCategory = 'PM')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC_Center]
		 ,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		 ,[QC_Approve]
		 ,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		 FROM
		 (
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
					FROM t_lims_qaqc_scan qaqc
					INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
					INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
					INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
					WHERE qaqc.qc_center_scan_date is not null AND cat.item_category = @in_vchCategory
					AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			  
			 UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								WHERE is_supervisor_submit_date is not null AND cat.item_category = @in_vchCategory
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
			 UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test  test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								WHERE cat.item_category = @in_vchCategory
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
								HAVING 
								(
								COUNT(test.qaqc_scan_id) = COUNT(test.is_tester_submit)
								)
							) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
			 
			) AS RM GROUP BY  [Days]
		) AS TR
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'Bulk')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_bulk_id) As total 
						FROM t_lims_qaqc_scan_bulk qaqc
						WHERE qc_center_scan_date is not null
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc

				UNION ALL
						SELECT CASE WHEN supervisor_submit_date > CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_bulk_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_bulk  test
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE is_supervisor_submit_date is not null
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date > CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_bulk_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
								HAVING 
								(
								COUNT(test.qaqc_scan_bulk_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS BLK  GROUP BY [Days]
		) AS TB
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'FG')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
						FROM t_lims_qaqc_scan_fg qaqc
						INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
						WHERE qc_center_scan_date is not null AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date > CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_fg_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_fg  test
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE is_supervisor_submit_date is not null AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup

				UNION ALL
						SELECT CASE WHEN is_tester_submit_date > CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_fg  test
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
								HAVING 
								(
								COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS FG  GROUP BY [Days]
		) AS TF
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_chemical (modified 2023-03-21 20:59:57)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_chemical]
(
	@in_vchCategory		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@in_vchCategory = 'RM' OR @in_vchCategory = 'PM')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC_Center]
		 ,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		 ,[QC_Approve]
		 ,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		 FROM
		 (
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
					FROM
					(
						SELECT DISTINCT qaqc.qaqc_scan_id,qc_center_scan_date
						FROM t_lims_qaqc_scan qaqc
						INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
						INNER JOIN t_lims_qaqc_analysis_test test ON qaqc.qaqc_scan_id = test.qaqc_scan_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						WHERE qaqc.qc_center_scan_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Chemical'
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			  
			 UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE is_supervisor_submit_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Chemical'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
			  UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test  test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE cat.item_category = @in_vchCategory AND ana.analysis_group = 'Chemical'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
								HAVING 
								(
								COUNT(test.qaqc_scan_id) = COUNT(test.is_tester_submit)
								)
							) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
			 
			) AS RM GROUP BY [Days]
		) AS TR
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'Bulk')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_bulk_id) As total 
						FROM
						(	
							SELECT DISTINCT qaqc.qaqc_scan_bulk_id,qc_center_scan_date
							FROM t_lims_qaqc_scan_bulk qaqc
							INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qaqc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Chemical'
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						) AS qc
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_bulk_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Chemical'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_bulk_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE ana.analysis_group = 'Chemical'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
								HAVING 
								(
								COUNT(test.qaqc_scan_bulk_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS BLK GROUP BY [Days]
		) AS TB
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'FG')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
						FROM
						(
							SELECT DISTINCT qc_center_scan_date,qaqc.qaqc_scan_fg_id
							FROM t_lims_qaqc_scan_fg qaqc
							INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Chemical'
							AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						) AS qc
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_fg_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_fg  test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Chemical'
								AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_fg test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE ana.analysis_group = 'Chemical'
								AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
								HAVING 
								(
								COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS FG GROUP BY [Days]
		) AS TF
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_chemical_fg_monitoring (modified 2023-03-21 21:17:21)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_chemical_fg_monitoring]
(
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	
	SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
	,[Days]
	,[QC_Center]
	,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
	,[Lab]
	,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
	,[QC_Approve]
	,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
	FROM
	(
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
					FROM
					(
						SELECT DISTINCT qc_center_scan_date,qaqc.qaqc_scan_fg_id
						FROM t_lims_qaqc_scan_fg qaqc
						INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
						WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Chemical'
						AND rm.is_result_only = 1
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			 UNION ALL
					SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
					FROM
					(
						SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
						COUNT(qaqc_scan_fg_id) AS submit_total 
						FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
							FROM t_lims_qaqc_analysis_test_fg  test
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Chemical'
							AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
						) AS t1
						GROUP BY CONVERT(date, is_supervisor_submit_date)
					) AS sup
			 UNION ALL
					SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
					FROM
					(
						SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
							FROM t_lims_qaqc_analysis_test_fg test
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE ana.analysis_group = 'Chemical'
							AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
							HAVING 
							(
							COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
							)
						) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
					) AS lab
			
			) AS FG GROUP BY [Days]
		) AS TF
	--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_fg_monitoring (modified 2023-03-21 21:17:17)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_fg_monitoring]
(
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
	,[Days]
	,[QC_Center]
	,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
	,[Lab]
	,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
	,[QC_Approve]
	,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
	FROM
	(
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
					FROM t_lims_qaqc_scan_fg qaqc
					INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
					INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
					INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
					WHERE qc_center_scan_date is not null AND  rm.is_result_only = 1
					AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			 UNION ALL
					SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
					FROM
					(
						SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
						COUNT(qaqc_scan_fg_id) AS submit_total 
						FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
							FROM t_lims_qaqc_analysis_test_fg  test
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE is_supervisor_submit_date is not null AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
						) AS t1
						GROUP BY CONVERT(date, is_supervisor_submit_date)
					) AS sup
			 UNION ALL
					SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
					FROM
					(
						SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
							FROM t_lims_qaqc_analysis_test_fg  test
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
							HAVING 
							(
							COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
							)
						) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
					) AS lab
			
			) AS FG  GROUP BY [Days]
		) AS TF
	--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_micro (modified 2023-03-21 21:00:08)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_micro]
(
	@in_vchCategory		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@in_vchCategory = 'RM' OR @in_vchCategory = 'PM')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC_Center]
		 ,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		 ,[QC_Approve]
		 ,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		 FROM
		 (
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
					FROM
					(
						SELECT DISTINCT qaqc.qaqc_scan_id,qc_center_scan_date
						FROM t_lims_qaqc_scan qaqc
						INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
						INNER JOIN t_lims_qaqc_analysis_test test ON qaqc.qaqc_scan_id = test.qaqc_scan_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						WHERE qaqc.qc_center_scan_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Micro'
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			  
			 UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE is_supervisor_submit_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Micro'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
			  UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test  test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE cat.item_category = @in_vchCategory AND ana.analysis_group = 'Micro'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
								HAVING 
								(
								COUNT(test.qaqc_scan_id) = COUNT(test.is_tester_submit)
								)
							) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
			 
			) AS RM GROUP BY [Days]
		) AS TR
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'Bulk')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_bulk_id) As total 
						FROM
						(	
							SELECT DISTINCT qaqc.qaqc_scan_bulk_id,qc_center_scan_date
							FROM t_lims_qaqc_scan_bulk qaqc
							INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qaqc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Micro'
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						) AS qc
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_bulk_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Micro'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_bulk_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE ana.analysis_group = 'Micro'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
								HAVING 
								(
								COUNT(test.qaqc_scan_bulk_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS BLK GROUP BY [Days]
		) AS TB
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'FG')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
						FROM
						(
							SELECT DISTINCT qc_center_scan_date,qaqc.qaqc_scan_fg_id
							FROM t_lims_qaqc_scan_fg qaqc
							INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Micro'
							AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						) AS qc
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_fg_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_fg  test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Micro'
								AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_fg test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE ana.analysis_group = 'Micro'
								AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
								HAVING 
								(
								COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS FG GROUP BY [Days]
		) AS TF
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_micro_fg_monitoring (modified 2023-03-21 21:17:15)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_micro_fg_monitoring]
(
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
	,[Days]
	,[QC_Center]
	,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
	,[Lab]
	,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
	,[QC_Approve]
	,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
	FROM
	(
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
					FROM
					(
						SELECT DISTINCT qc_center_scan_date,qaqc.qaqc_scan_fg_id
						FROM t_lims_qaqc_scan_fg qaqc
						INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
						WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Micro'
						AND rm.is_result_only = 1
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			 UNION ALL
					SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
					FROM
					(
						SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
						COUNT(qaqc_scan_fg_id) AS submit_total 
						FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
							FROM t_lims_qaqc_analysis_test_fg  test
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Micro'
							AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
						) AS t1
						GROUP BY CONVERT(date, is_supervisor_submit_date)
					) AS sup
			 UNION ALL
					SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
					FROM
					(
						SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
							FROM t_lims_qaqc_analysis_test_fg test
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE ana.analysis_group = 'Micro'
							AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
							HAVING 
							(
							COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
							)
						) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
					) AS lab
			
			) AS FG GROUP BY [Days]
		) AS TF
	--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_pm (modified 2023-03-21 21:04:54)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_pm]
(
	@in_vchCategory		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@in_vchCategory = 'PM')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC_Center]
		 ,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		 ,[QC_Approve]
		 ,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		 FROM
		 (
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
					FROM t_lims_qaqc_scan qaqc
					INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
					INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
					INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
					WHERE qaqc.qc_center_scan_date is not null AND cat.item_category = @in_vchCategory
					AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			  
			 UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE is_supervisor_submit_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Packaging inspection'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
			 UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test  test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE cat.item_category = @in_vchCategory AND ana.analysis_group = 'Packaging inspection'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
								HAVING 
								(
								COUNT(test.qaqc_scan_id) = COUNT(test.is_tester_submit)
								)
							) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
			
			) AS RM GROUP BY [Days]
		) AS TP
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_sensory (modified 2023-03-21 21:01:23)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_sensory]
(
	@in_vchCategory		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(@in_vchCategory = 'RM' OR @in_vchCategory = 'PM')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC_Center]
		 ,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		 ,[QC_Approve]
		 ,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		 FROM
		 (
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
					FROM
					(
						SELECT DISTINCT qaqc.qaqc_scan_id,qc_center_scan_date
						FROM t_lims_qaqc_scan qaqc
						INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
						INNER JOIN t_lims_qaqc_analysis_test test ON qaqc.qaqc_scan_id = test.qaqc_scan_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						WHERE qaqc.qc_center_scan_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Sensory'
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			  
			 UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE is_supervisor_submit_date is not null AND cat.item_category = @in_vchCategory AND ana.analysis_group = 'Sensory'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
			  UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test  test
								INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
								INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id 
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								WHERE cat.item_category = @in_vchCategory AND ana.analysis_group = 'Sensory'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_id
								HAVING 
								(
								COUNT(test.qaqc_scan_id) = COUNT(test.is_tester_submit)
								)
							) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
			 
			) AS RM GROUP BY [Days]
		) AS TR
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'Bulk')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_bulk_id) As total 
						FROM
						(	
							SELECT DISTINCT qaqc.qaqc_scan_bulk_id,qc_center_scan_date
							FROM t_lims_qaqc_scan_bulk qaqc
							INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qaqc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Sensory'
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						) AS qc
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_bulk_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Sensory'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_bulk_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_bulk_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_bulk test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
								WHERE ana.analysis_group = 'Sensory'
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_bulk_id
								HAVING 
								(
								COUNT(test.qaqc_scan_bulk_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS BLK GROUP BY [Days]
		) AS TB
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
	ELSE IF (@in_vchCategory = 'FG')
	BEGIN
		SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		,[Days]
		,[QC_Center]
		,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
		,[Lab]
		,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
		,[QC_Approve]
		,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
		FROM
		(
				SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
				FROM
				(
					SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
					FROM 
					(
						SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
						FROM
						(
							SELECT DISTINCT qc_center_scan_date,qaqc.qaqc_scan_fg_id
							FROM t_lims_qaqc_scan_fg qaqc
							INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Sensory'
							AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
						) AS qc
						GROUP BY CONVERT(date, qc_center_scan_date)
					) as qc
				UNION ALL
						SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total
						FROM
						(
							SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
							COUNT(qaqc_scan_fg_id) AS submit_total 
							FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
								FROM t_lims_qaqc_analysis_test_fg  test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Sensory'
								AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
							) AS t1
							GROUP BY CONVERT(date, is_supervisor_submit_date)
						) AS sup
				UNION ALL
						SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
						FROM
						(
							SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
							(
								SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
								FROM t_lims_qaqc_analysis_test_fg test
								INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
								INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
								INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
								INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
								INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
								INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
								WHERE ana.analysis_group = 'Sensory'
								AND (rm.is_qc_receive_only <> 1 and rm.is_result_only <> 1)
								AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
								GROUP BY test.qaqc_scan_fg_id
								HAVING 
								(
								COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
								)
							) as t2
							GROUP BY CONVERT(date, is_tester_submit_date)
						) AS lab
				
			) AS FG GROUP BY [Days]
		) AS TF
		--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate
	END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_performance_sensory_fg_monitoring (modified 2023-03-21 21:17:14)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_performance_sensory_fg_monitoring]
(
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
	,[Days]
	,[QC_Center]
	,ISNULL(SUM([QC_Center]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Center]
	,[Lab]
	,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum_Lab] 
	,[QC_Approve]
	,ISNULL(SUM([QC_Approve]) OVER (ORDER BY [Days]),0) AS [Accum_QC_Approve] 
	FROM
	(
			SELECT 
				[Days]
				,SUM(ISNULL(total,0)) AS [QC_Center]
				,SUM(ISNULL(submit_total,0)) AS [QC_Approve]
				,SUM(ISNULL(tester_total,0)) AS [Lab]
			FROM
			  (
				SELECT qc_center_scan_date AS [Days]
					,total
					,0 AS submit_total
					,0 AS tester_total
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
					FROM
					(
						SELECT DISTINCT qc_center_scan_date,qaqc.qaqc_scan_fg_id
						FROM t_lims_qaqc_scan_fg qaqc
						INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
						WHERE qc_center_scan_date is not null AND ana.analysis_group = 'Sensory'
						AND rm.is_result_only = 1
						AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
			 UNION ALL
					SELECT CASE WHEN supervisor_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE supervisor_submit_date END  AS [Days]
						,0 AS total
						,submit_total 
						,0 AS tester_total 
					FROM
					(
						SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
						COUNT(qaqc_scan_fg_id) AS submit_total 
						FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
							FROM t_lims_qaqc_analysis_test_fg  test
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE is_supervisor_submit_date is not null AND ana.analysis_group = 'Sensory'
							AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
						) AS t1
						GROUP BY CONVERT(date, is_supervisor_submit_date)
					) AS sup
			 UNION ALL
					SELECT CASE WHEN is_tester_submit_date >= CONVERT(date,@in_vchEndDate) THEN CONVERT(date,@in_vchEndDate) ELSE is_tester_submit_date END  AS [Days]
						,0 AS total
						,0 AS submit_total
						,tester_total
					FROM
					(
						SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
						(
							SELECT test.qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
							FROM t_lims_qaqc_analysis_test_fg test
							INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
							INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
							INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
							INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
							INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
							INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
							WHERE ana.analysis_group = 'Sensory'
							AND rm.is_result_only = 1
							AND qaqc.qc_center_scan_date >= @in_vchStartDate AND qaqc.qc_center_scan_date <= @in_vchEndDate
							GROUP BY test.qaqc_scan_fg_id
							HAVING 
							(
							COUNT(test.qaqc_scan_fg_id) = COUNT(is_tester_submit)
							)
						) as t2
						GROUP BY CONVERT(date, is_tester_submit_date)
					) AS lab
			
			) AS FG GROUP BY [Days]
		) AS TF
	--WHERE [Days] >= @in_vchStartDate AND  [Days] <= @in_vchEndDate

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_lab_result_monitoring (modified 2023-03-21 12:24:44)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_lab_result_monitoring]
(
	@in_vchProductType			NVARCHAR(10) = NULL,
	@in_vchItemRmID				uniqueidentifier = NULL,
	@in_vchSupplierID			uniqueidentifier = NULL,
	@in_vchWhID					NVARCHAR(20) = NULL,
	@in_vchAnalysisMethodID		uniqueidentifier = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

		IF(@in_vchProductType = 'RM' OR @in_vchProductType = 'PM')
			BEGIN
				SELECT	TOP(30)	inb.item_master_id
						,rm.item_rm_code
						,rm.item_rm_name
						,cat.item_category
						,ana.test_item_name
						,qaqc.lot_number
						,test.[result]
						,CASE WHEN CHARINDEX('<',  test.[result])  = 1 THEN 'NaN' ELSE REPLACE(test.[result],',','') END AS display_result
						,test.[standard_result]
						,test.[standard_result_between] 
						,test.create_date
				FROM t_lims_qaqc_analysis_test test
				INNER JOIN t_lims_qaqc_scan qaqc ON test.qaqc_scan_id = qaqc.qaqc_scan_id
				INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
				INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
				INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id AND inb.supplier_id = rm.supplier_id
				INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
				INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
				INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id
				WHERE ISNUMERIC(test.[standard_result]) = 1 AND ref_analysis_test_id IS NULL AND test.is_tester_submit = 1
				AND rm.item_rm_id = @in_vchItemRmID 
				AND cat.item_category = @in_vchProductType
				AND inb.supplier_id = @in_vchSupplierID
				AND ana.analysis_method_id = @in_vchAnalysisMethodID
				ORDER BY inb.item_master_id,ana.test_item_name,test.create_date desc
			END
		ELSE IF(@in_vchProductType = 'Bulk')
			BEGIN
				SELECT	TOP(30)	inb.item_master_id
						,rm.item_rm_code
						,rm.item_rm_name
						,cat.item_category
						,ana.test_item_name
						,qaqc.lot_number
						,test.[result]
						,CASE WHEN CHARINDEX('<',  test.[result])  = 1 THEN 'NaN' ELSE REPLACE(test.[result],',','') END AS display_result
						,test.[standard_result]
						,test.[standard_result_between] 
						,test.create_date
				FROM t_lims_qaqc_analysis_test_bulk test
				INNER JOIN t_lims_qaqc_scan_bulk qaqc ON test.qaqc_scan_bulk_id = qaqc.qaqc_scan_bulk_id
				INNER JOIN t_lims_inbound_receive_bulk inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
				INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
				INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
				INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
				INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
				INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id
				WHERE ISNUMERIC(test.[standard_result]) = 1 AND ref_analysis_test_bulk_id IS NULL AND test.is_tester_submit = 1
				AND rm.item_rm_id = @in_vchItemRmID 
				AND cat.item_category = @in_vchProductType
				AND inb.wh_id = @in_vchWhID
				AND ana.analysis_method_id = @in_vchAnalysisMethodID
				ORDER BY inb.item_master_id,ana.test_item_name,test.create_date desc
			END
		ELSE IF(@in_vchProductType = 'FG')
			BEGIN
				BEGIN
				SELECT	TOP(30)	inb.item_master_id
						,rm.item_rm_code
						,rm.item_rm_name
						,cat.item_category
						,ana.test_item_name
						,qaqc.lot_number
						,test.[result]
						,CASE WHEN CHARINDEX('<',  test.[result])  = 1 THEN 'NaN' ELSE REPLACE(test.[result],',','') END AS display_result
						,test.[standard_result]
						,test.[standard_result_between] 
						,test.create_date
				FROM t_lims_qaqc_analysis_test_fg test
				INNER JOIN t_lims_qaqc_scan_fg qaqc ON test.qaqc_scan_fg_id = qaqc.qaqc_scan_fg_id
				INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
				INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
				INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id 
				INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
				INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
				INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id
				WHERE ISNUMERIC(test.[standard_result]) = 1 AND ref_analysis_test_fg_id IS NULL AND test.is_tester_submit = 1
				AND rm.item_rm_id = @in_vchItemRmID 
				AND cat.item_category = @in_vchProductType
				AND inb.wh_id = @in_vchWhID
				AND ana.analysis_method_id = @in_vchAnalysisMethodID
				ORDER BY inb.item_master_id,ana.test_item_name,test.create_date desc
			END
			END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_dashboard_productivity (modified 2023-03-21 21:23:53)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_dashboard_productivity]
(
	@in_vchLab		NVARCHAR(20) = NULL,
	@in_vchStartDate	NVARCHAR(10) = NULL,
	@in_vchEndDate		NVARCHAR(10) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT   qc_center_scan_date
				,total
				,dbo.CalProductivity(total, @in_vchLab, qc_center_scan_date) AS avg_value
				FROM 
				(
					SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
					FROM
					(
						SELECT DISTINCT qaqc.qaqc_scan_id,qc_center_scan_date
						FROM t_lims_qaqc_scan qaqc
						INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
						INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
						INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
						INNER JOIN t_lims_qaqc_analysis_test test ON qaqc.qaqc_scan_id = test.qaqc_scan_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						WHERE qaqc.qc_center_scan_date is not null AND ana.analysis_group = @in_vchLab
						UNION ALL
						SELECT DISTINCT qaqc.qaqc_scan_bulk_id,qc_center_scan_date
						FROM t_lims_qaqc_scan_bulk qaqc
						INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qaqc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						WHERE qc_center_scan_date is not null AND ana.analysis_group = @in_vchLab
						UNION ALL
						SELECT DISTINCT qaqc.qaqc_scan_fg_id, qc_center_scan_date
						FROM t_lims_qaqc_scan_fg qaqc
						INNER JOIN t_lims_qaqc_analysis_test_fg test ON qaqc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
						INNER JOIN t_lims_manage_method_item method ON method.manage_method_item_id = test.manage_method_item_id
						INNER JOIN t_lims_analysis_method ana ON method.analysis_method_id = ana.analysis_method_id 
						WHERE qc_center_scan_date is not null AND ana.analysis_group = @in_vchLab
					) AS qc
					GROUP BY CONVERT(date, qc_center_scan_date)
				) as qc
				WHERE qc_center_scan_date >= @in_vchStartDate AND  qc_center_scan_date <= @in_vchEndDate
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_get_coa_list (modified 2024-12-02 09:09:55)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_get_coa_list]
(
	@in_vchCoaID		UNIQUEIDENTIFIER= NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @v_CoaType		NVARCHAR(5) = NULL
		   ,@v_QMRName		NVARCHAR(200) = NULL
		   ,@v_ImageUrl		NVARCHAR(1000) = NULL
		   ,@v_QaqcScanId	UNIQUEIDENTIFIER= NULL
		   ,@v_ItemRmId		UNIQUEIDENTIFIER= NULL


	SELECT @v_CoaType = item_category FROM t_lims_coa where coa_id = @in_vchCoaID
    -- Insert statements for procedure here

	SELECT TOP(1) @v_QMRName = qmr_signature_name,@v_ImageUrl = REPLACE(qmr_signature_url,'..' ,'http://localhost/LIMS') FROM t_lims_qmr_signature WHERE is_active = 'YES'

	IF ISNULL(@v_CoaType,'') = 'BULK' 
	BEGIN
				

				SELECT	 test.[analysis_test_bulk_id]
						,blk.item_number
						,CASE WHEN ISNULL(map.coa_display_name,'') = '' THEN scan.item_rm_name ELSE map.coa_display_name END AS item_rm_name
						,CASE WHEN ISNULL(coa.manual_packing_date,'') = '' THEN coa.mfg_date ELSE coa.manual_packing_date END AS mfg_date
						,CASE WHEN ISNULL(coa.manual_expiry_date,'') = '' THEN blk.expiry_date ELSE coa.manual_expiry_date END AS expiry_date
						,CASE WHEN ISNULL(coa.manual_expiry_date,'') = '' THEN CONVERT(date, blk.expiry_date) ELSE CONVERT(date, coa.manual_expiry_date) END AS expiry_date_convert
						--,blk.expiry_date
						--,CONVERT(date, blk.expiry_date) AS expiry_date_convert
						--,coa.qty_received
							,CASE	WHEN ISNULL(coa.qty_received,'') = '' THEN null 
								ELSE CASE	WHEN ISNULL(blk.bag_qty,0) != 0 THEN FORMAT(CAST(((blk.bag_qty*25)/1000.000) AS NUMERIC(18,3)), '###,##0.##0') + ' Tons'
											WHEN ISNULL(is_convert_quantity,0) = 0 THEN
												FORMAT(CAST(coa.qty_received AS NUMERIC(18,1)), '###,###') + ' ' + ISNULL(coa.uom,'') 
											ELSE
												FORMAT(CAST((coa.qty_received/1000) AS NUMERIC(18,3)), '###,##0.##0') + ' Tons'
											END
								END AS qty_received
						,blk.lot_number
						,test.[qaqc_scan_bulk_id]
						,test.[manage_method_item_id]
						,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_bulk_id is null THEN CASE WHEN test.[result] = 'PASS' THEN 'Pass' ELSE test.[result] END ELSE 
									CASE WHEN  test2.is_reviewer_submit = 1 THEN CASE WHEN test2.[result] = 'PASS' THEN 'Pass' ELSE test2.[result] END ELSE null END 
								END
						 ELSE null END AS [result]
						,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
						,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
						END AS [standard_result]
						--,test.standard_result_between
						,test.frequency_type
						,test.test_unit
						,method.test_days
						--,test.prefix_limit
						,analysis.analysis_group
						,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
						,method.microbio_lab
						,coa.packing_size
						,coa.issue_date
						,method.coa_display_sequence
						,coa.coa_id
						,coa.qmr_approve_status
						,coa.invoice_no
						,coa.remark
			INTO #tempcoabulk
			FROM t_lims_coa coa
			INNER JOIN t_wms_item_rm rm ON coa.item_master_id = rm.item_master_id
			INNER JOIN t_lims_qaqc_analysis_test_bulk test ON coa.ref_qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
			INNER JOIN t_lims_qaqc_scan_bulk scan ON test.qaqc_scan_bulk_id = scan.qaqc_scan_bulk_id
			INNER JOIN t_lims_inbound_receive_bulk blk ON scan.receipt_detail_id = blk.receipt_detail_id
			INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
			INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
			LEFT JOIN t_lims_qaqc_analysis_test_bulk test2 on test.ref_analysis_test_bulk_id = test2.analysis_test_bulk_id
			LEFT JOIN t_lims_coa_mapping_item map ON rm.item_rm_id = map.item_rm_id AND coa.coa_format = map.coa_format
			WHERE coa.coa_id = @in_vchCoaID AND method.coa_display_active = 1


			SELECT @v_QaqcScanId = qaqc_scan_bulk_id, @v_ItemRmId = item_rm_id FROM v_lims_qaqc_scan_bulk WHERE qaqc_scan_bulk_id IN (SELECT TOP(1) qaqc_scan_bulk_id FROM #tempcoabulk)

			SELECT 
					 analysis_test_bulk_id 
					,item_number
					,item_rm_name
					,mfg_date
					,expiry_date
					,expiry_date_convert
					,qty_received
					,lot_number
					,qaqc_scan_bulk_id
					,manage_method_item_id
					,result
					,result_between
					,standard_result
					,frequency_type
					,test_unit
					,test_days
					,analysis_group
					,test_item_name
					,microbio_lab
					,packing_size
					,issue_date
					,qmr_approve_status
					,invoice_no
					,@v_QMRName as qmr_name
					,@v_ImageUrl as qmr_signature_url
					,remark
			FROM
			(
					SELECT * FROM #tempcoabulk
					UNION
					SELECT 
							list.coa_additional_list_id 
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,list.manage_coa_additional_id
							,list.result
							,null AS result_between
							,CASE WHEN list.standard_result_between IS NULL THEN 
										CASE WHEN list.prefix_limit <> 'NONE' THEN list.prefix_limit +' '+ list.standard_result ELSE list.standard_result END  
									ELSE list.standard_result +' - '+ list.standard_result_between END AS [standard_result]
							,null AS frequency_type
							,list.test_unit
							,null AS test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,null AS microbio_lab
							,T1.packing_size
							,T1.issue_date
							,manage.coa_display_sequence
							,list.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM t_lims_coa_additional_list list 
					INNER JOIN t_lims_manage_coa_additional manage ON list.manage_coa_additional_id = manage.manage_coa_additional_id
					INNER JOIN t_lims_analysis_method analysis ON manage.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoabulk WHERE coa_id = @in_vchCoaID 
					) AS T1 ON list.coa_id = T1.coa_id
					WHERE manage.coa_display_active = 1 AND list.coa_id = @in_vchCoaID 
					/**************************************************************************************************/
					-- 1/10L 
					---------------------------------------------------------------------------------------------------
					UNION
					SELECT
							test.analysis_test_bulk_id
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,test.manage_method_item_id
							,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_bulk_id is null THEN 
									CASE WHEN test.[result] = 'PASS' THEN 'Pass' 
										ELSE test.[result] END 
									ELSE null END 
								ELSE null 
							END AS [result]
							,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
							,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
							END AS [standard_result]
							,test.frequency_type
							,test.test_unit
							,method.test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,method.microbio_lab
							,T1.packing_size
							,T1.issue_date
							,method.coa_display_sequence
							,T1.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM
					(
						SELECT TOP(1) scan.* FROM 

						v_lims_qaqc_scan_bulk scan 
						
						INNER JOIN 
						(
							SELECT * FROM v_lims_qaqc_scan_bulk where qaqc_scan_bulk_id = @v_QaqcScanId
						) AS t
						ON scan.wh_master_id = t.wh_master_id AND scan.item_master_id = t.item_master_id AND scan.line = t.line 
						AND scan.sequence_lot_year < t.sequence_lot_year
						AND (RIGHT(scan.lot_number,1) = 0 OR  scan.sequence_lot_year = 1)
						ORDER BY  scan.sequence_lot_year desc
						)
					AS qc
					INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
					INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
					INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoabulk WHERE coa_id = @in_vchCoaID 
					) AS T1 ON qc.item_number = T1.item_number
					WHERE method.coa_display_active = 1
					AND method.manage_method_item_id IN
					(
						SELECT method.manage_method_item_id FROM t_lims_manage_method_item method
						LEFT JOIN
							(
								SELECT * FROM t_lims_qaqc_analysis_test_bulk where qaqc_scan_bulk_id = @v_QaqcScanId
							) AS test 
						ON method.manage_method_item_id = test.manage_method_item_id 
						WHERE method.item_rm_id = @v_ItemRmId 
						AND analysis_test_bulk_id IS NULL
					)
					AND method.frequency_type = '1/10L'

					/**************************************************************************************************/
					-- 1/5L 
					---------------------------------------------------------------------------------------------------
					UNION
					SELECT
							test.analysis_test_bulk_id
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,test.manage_method_item_id
							,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_bulk_id is null THEN 
									CASE WHEN test.[result] = 'PASS' THEN 'Pass' 
										ELSE test.[result] END 
									ELSE null END 
								ELSE null 
							END AS [result]
							,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
							,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
							END AS [standard_result]
							,test.frequency_type
							,test.test_unit
							,method.test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,method.microbio_lab
							,T1.packing_size
							,T1.issue_date
							,method.coa_display_sequence
							,T1.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM
					(
						SELECT TOP(1) scan.* FROM 

						v_lims_qaqc_scan_bulk scan 
						
						INNER JOIN 
						(
							SELECT * FROM v_lims_qaqc_scan_bulk where qaqc_scan_bulk_id = @v_QaqcScanId
						) AS t
						ON scan.wh_master_id = t.wh_master_id AND scan.item_master_id = t.item_master_id AND scan.line = t.line 
						AND scan.sequence_lot_year < t.sequence_lot_year
						AND (RIGHT(scan.lot_number,1) = 0 OR  scan.sequence_lot_year = 1)
						ORDER BY  scan.sequence_lot_year desc
						)
					AS qc
					INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
					INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
					INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoabulk WHERE coa_id = @in_vchCoaID 
					) AS T1 ON qc.item_number = T1.item_number
					WHERE method.coa_display_active = 1
					AND method.manage_method_item_id IN
					(
						SELECT method.manage_method_item_id FROM t_lims_manage_method_item method
						LEFT JOIN
							(
								SELECT * FROM t_lims_qaqc_analysis_test_bulk where qaqc_scan_bulk_id = @v_QaqcScanId
							) AS test 
						ON method.manage_method_item_id = test.manage_method_item_id 
						WHERE method.item_rm_id = @v_ItemRmId 
						AND analysis_test_bulk_id IS NULL
					)
					AND method.frequency_type = '1/5L'


					/**************************************************************************************************/
					-- 1/30L 
					---------------------------------------------------------------------------------------------------
					UNION
					SELECT
							test.analysis_test_bulk_id
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,test.manage_method_item_id
							,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_bulk_id is null THEN 
									CASE WHEN test.[result] = 'PASS' THEN 'Pass' 
										ELSE test.[result] END 
									ELSE null END 
								ELSE null 
							END AS [result]
							,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
							,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
							END AS [standard_result]
							,test.frequency_type
							,test.test_unit
							,method.test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,method.microbio_lab
							,T1.packing_size
							,T1.issue_date
							,method.coa_display_sequence
							,T1.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM
					(
						SELECT TOP(1) scan.* FROM 

						v_lims_qaqc_scan_bulk scan 
						
						INNER JOIN 
						(
							SELECT * FROM v_lims_qaqc_scan_bulk where qaqc_scan_bulk_id = @v_QaqcScanId
						) AS t
						ON scan.wh_master_id = t.wh_master_id AND scan.item_master_id = t.item_master_id AND scan.line = t.line 
						AND scan.sequence_lot_year < t.sequence_lot_year
						AND (RIGHT(scan.lot_number,1) = 0 OR  scan.sequence_lot_year = 1)
						ORDER BY  scan.sequence_lot_year desc
						)
					AS qc
					INNER JOIN t_lims_qaqc_analysis_test_bulk test ON qc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
					INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
					INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoabulk WHERE coa_id = @in_vchCoaID 
					) AS T1 ON qc.item_number = T1.item_number
					WHERE method.coa_display_active = 1
					AND method.manage_method_item_id IN
					(
						SELECT method.manage_method_item_id FROM t_lims_manage_method_item method
						LEFT JOIN
							(
								SELECT * FROM t_lims_qaqc_analysis_test_bulk where qaqc_scan_bulk_id = @v_QaqcScanId
							) AS test 
						ON method.manage_method_item_id = test.manage_method_item_id 
						WHERE method.item_rm_id = @v_ItemRmId 
						AND analysis_test_bulk_id IS NULL
					)
					AND method.frequency_type = '1/30L'

					/**************************************************************************************************/

			) AS data
			ORDER BY coa_display_sequence
			
			DROP TABLE #tempcoabulk

	END
	ELSE IF ISNULL(@v_CoaType,'') = 'FG' 
	BEGIN
			
				SELECT	 test.[analysis_test_fg_id] AS analysis_test_bulk_id
						,fg.item_number
						,CASE WHEN ISNULL(map.coa_display_name,'') = '' THEN scan.item_rm_name ELSE map.coa_display_name END AS item_rm_name
						,CASE WHEN ISNULL(coa.manual_packing_date,'') = '' THEN coa.mfg_date ELSE coa.manual_packing_date END AS mfg_date
						,CASE WHEN ISNULL(coa.manual_expiry_date,'') = '' THEN fg.expiry_date ELSE coa.manual_expiry_date END AS expiry_date
						,CASE WHEN ISNULL(coa.manual_expiry_date,'') = '' THEN CONVERT(date, fg.expiry_date) ELSE CONVERT(date, coa.manual_expiry_date) END AS expiry_date_convert
						--,fg.expiry_date
						--,CONVERT(date, fg.expiry_date) AS expiry_date_convert
						--,fg.qty_received
						,CASE WHEN ISNULL(coa.qty_received,'') = '' THEN null ELSE FORMAT(CAST(fg.qty_received AS NUMERIC(18,1)), '###,###') + ' ' + coa.uom END AS qty_received
						,fg.lot_number
						,test.[qaqc_scan_fg_id] AS qaqc_scan_bulk_id
						,test.[manage_method_item_id]
						,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_fg_id is null THEN CASE WHEN test.[result] = 'PASS' THEN 'Pass' ELSE test.[result] END ELSE 
									CASE WHEN  test2.is_reviewer_submit = 1 THEN CASE WHEN test2.[result] = 'PASS' THEN 'Pass' ELSE test2.[result] END ELSE null END 
								END
						 ELSE null END AS [result]
						,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
						,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										ELSE ISNULL(method.coa_standard_result,test.standard_result) END  
									ELSE ISNULL(method.coa_standard_result,test.standard_result) +' - '+  ISNULL(method.coa_standard_result_between,test.standard_result_between)
						END AS [standard_result]
						--,test.standard_result_between
						,test.frequency_type
						,test.test_unit
						,method.test_days
						--,test.prefix_limit
						,analysis.analysis_group
						,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
						,method.microbio_lab
						,coa.packing_size
						,coa.issue_date
						,method.coa_display_sequence
						,coa.coa_id
						,coa.qmr_approve_status
						,coa.invoice_no
						,coa.remark
			INTO #tempcoafg
			FROM t_lims_coa coa
			INNER JOIN t_wms_item_rm rm ON coa.item_master_id = rm.item_master_id
			INNER JOIN t_lims_qaqc_analysis_test_fg test ON coa.ref_qaqc_scan_bulk_id = test.qaqc_scan_fg_id
			INNER JOIN t_lims_qaqc_scan_fg scan ON test.qaqc_scan_fg_id = scan.qaqc_scan_fg_id
			INNER JOIN t_lims_inbound_receive_fg fg ON scan.receipt_detail_id = fg.receipt_detail_id
			INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
			INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
			LEFT JOIN t_lims_qaqc_analysis_test_fg test2 on test.ref_analysis_test_fg_id = test2.analysis_test_fg_id
			LEFT JOIN t_lims_coa_mapping_item map ON rm.item_rm_id = map.item_rm_id AND coa.coa_format = map.coa_format
			WHERE coa.coa_id = @in_vchCoaID AND method.coa_display_active = 1

			SELECT @v_QaqcScanId = qaqc_scan_bulk_id, @v_ItemRmId = item_rm_id FROM v_lims_qaqc_scan_bulk WHERE qaqc_scan_bulk_id IN (SELECT TOP(1) qaqc_scan_bulk_id FROM #tempcoafg)

			SELECT 
					 analysis_test_bulk_id 
					,item_number
					,item_rm_name
					,mfg_date
					,expiry_date
					,expiry_date_convert
					,qty_received
					,lot_number
					,qaqc_scan_bulk_id
					,manage_method_item_id
					,result
					,result_between
					,standard_result
					,frequency_type
					,test_unit
					,test_days
					,analysis_group
					,test_item_name
					,microbio_lab
					,packing_size
					,issue_date
					,qmr_approve_status
					,invoice_no
					,@v_QMRName as qmr_name
					,@v_ImageUrl as qmr_signature_url
					,remark
			FROM
			(
					SELECT * FROM #tempcoafg
					UNION
					SELECT 
							list.coa_additional_list_id 
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,list.manage_coa_additional_id
							,list.result
							,null AS result_between
							,CASE WHEN list.standard_result_between IS NULL THEN 
											CASE WHEN list.prefix_limit <> 'NONE' THEN list.prefix_limit +' '+ list.standard_result ELSE list.standard_result END  
										ELSE list.standard_result +' - '+ list.standard_result_between END AS [standard_result]
							,null AS frequency_type
							,list.test_unit
							,null AS test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,null AS microbio_lab
							,T1.packing_size
							,T1.issue_date
							,manage.coa_display_sequence
							,list.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM t_lims_coa_additional_list list 
					INNER JOIN t_lims_manage_coa_additional manage ON list.manage_coa_additional_id = manage.manage_coa_additional_id
					INNER JOIN t_lims_analysis_method analysis ON manage.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoafg WHERE coa_id = @in_vchCoaID 
					) AS T1 ON list.coa_id = T1.coa_id
					WHERE manage.coa_display_active = 1 AND list.coa_id = @in_vchCoaID 
					/**************************************************************************************************/
					-- 1/10L
					---------------------------------------------------------------------------------------------------
					UNION
					SELECT
							test.analysis_test_fg_id
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,test.manage_method_item_id
							,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_fg_id is null THEN 
									CASE WHEN test.[result] = 'PASS' THEN 'Pass' 
										ELSE test.[result] END 
									ELSE null END 
								ELSE null 
							END AS [result]
							,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
							,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
							END AS [standard_result]
							,test.frequency_type
							,test.test_unit
							,method.test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,method.microbio_lab
							,T1.packing_size
							,T1.issue_date
							,method.coa_display_sequence
							,T1.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM
					(
						SELECT TOP(1) scan.* FROM 

						v_lims_qaqc_scan_fg scan 
						
						INNER JOIN 
						(
							SELECT * FROM v_lims_qaqc_scan_fg where qaqc_scan_fg_id = @v_QaqcScanId
						) AS t
						ON scan.wh_master_id = t.wh_master_id AND scan.item_master_id = t.item_master_id AND scan.line = t.line 
						AND scan.sequence_lot_year < t.sequence_lot_year
						AND (RIGHT(scan.lot_number,1) = 0 OR  scan.sequence_lot_year = 1)
						ORDER BY  scan.sequence_lot_year desc
						)
					AS qc
					INNER JOIN t_lims_qaqc_analysis_test_fg test ON qc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
					INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
					INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoafg WHERE coa_id = @in_vchCoaID 
					) AS T1 ON qc.item_number = T1.item_number
					WHERE method.coa_display_active = 1
					AND method.manage_method_item_id IN
					(
						SELECT method.manage_method_item_id FROM t_lims_manage_method_item method
						LEFT JOIN
							(
								SELECT * FROM t_lims_qaqc_analysis_test_fg where qaqc_scan_fg_id = @v_QaqcScanId
							) AS test 
						ON method.manage_method_item_id = test.manage_method_item_id 
						WHERE method.item_rm_id = @v_ItemRmId 
						AND analysis_test_fg_id IS NULL
					)
					AND method.frequency_type = '1/10L'

					/**************************************************************************************************/
					-- 1/5L
					---------------------------------------------------------------------------------------------------
					UNION
					SELECT
							test.analysis_test_fg_id
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,test.manage_method_item_id
							,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_fg_id is null THEN 
									CASE WHEN test.[result] = 'PASS' THEN 'Pass' 
										ELSE test.[result] END 
									ELSE null END 
								ELSE null 
							END AS [result]
							,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
							,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
							END AS [standard_result]
							,test.frequency_type
							,test.test_unit
							,method.test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,method.microbio_lab
							,T1.packing_size
							,T1.issue_date
							,method.coa_display_sequence
							,T1.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM
					(
						SELECT TOP(1) scan.* FROM 

						v_lims_qaqc_scan_fg scan 
						
						INNER JOIN 
						(
							SELECT * FROM v_lims_qaqc_scan_fg where qaqc_scan_fg_id = @v_QaqcScanId
						) AS t
						ON scan.wh_master_id = t.wh_master_id AND scan.item_master_id = t.item_master_id AND scan.line = t.line 
						AND scan.sequence_lot_year < t.sequence_lot_year
						AND (RIGHT(scan.lot_number,1) = 0 OR  scan.sequence_lot_year = 1)
						ORDER BY  scan.sequence_lot_year desc
						)
					AS qc
					INNER JOIN t_lims_qaqc_analysis_test_fg test ON qc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
					INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
					INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoafg WHERE coa_id = @in_vchCoaID 
					) AS T1 ON qc.item_number = T1.item_number
					WHERE method.coa_display_active = 1
					AND method.manage_method_item_id IN
					(
						SELECT method.manage_method_item_id FROM t_lims_manage_method_item method
						LEFT JOIN
							(
								SELECT * FROM t_lims_qaqc_analysis_test_fg where qaqc_scan_fg_id = @v_QaqcScanId
							) AS test 
						ON method.manage_method_item_id = test.manage_method_item_id 
						WHERE method.item_rm_id = @v_ItemRmId 
						AND analysis_test_fg_id IS NULL
					)
					AND method.frequency_type = '1/5L'

					/**************************************************************************************************/
					-- 1/30L
					---------------------------------------------------------------------------------------------------
					UNION
					SELECT
							test.analysis_test_fg_id
							,T1.item_number
							,T1.item_rm_name
							,T1.mfg_date
							,T1.expiry_date
							,T1.expiry_date_convert
							,T1.qty_received
							,T1.lot_number
							,T1.qaqc_scan_bulk_id
							,test.manage_method_item_id
							,CASE WHEN test.is_reviewer_submit = 1 THEN 
								CASE WHEN test.ref_analysis_test_fg_id is null THEN 
									CASE WHEN test.[result] = 'PASS' THEN 'Pass' 
										ELSE test.[result] END 
									ELSE null END 
								ELSE null 
							END AS [result]
							,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
							,CASE 
								WHEN test.standard_result_between IS NULL THEN 
									CASE 
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(method.coa_standard_result,test.standard_result))
										WHEN test.prefix_limit <> 'NONE' AND method.microbio_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result)
										WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(method.coa_standard_result,test.standard_result)
										ELSE test.prefix_limit +' '+ ISNULL(method.coa_standard_result,test.standard_result) END   
									ELSE FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,1)), '###,###.0')
							END AS [standard_result]
							,test.frequency_type
							,test.test_unit
							,method.test_days
							,analysis.analysis_group
							,ISNULL(analysis.test_item_coa_display_name,analysis.test_item_name) AS test_item_name
							,method.microbio_lab
							,T1.packing_size
							,T1.issue_date
							,method.coa_display_sequence
							,T1.coa_id
							,T1.qmr_approve_status
							,T1.invoice_no
							,T1.remark
					FROM
					(
						SELECT TOP(1) scan.* FROM 

						v_lims_qaqc_scan_fg scan 
						
						INNER JOIN 
						(
							SELECT * FROM v_lims_qaqc_scan_fg where qaqc_scan_fg_id = @v_QaqcScanId
						) AS t
						ON scan.wh_master_id = t.wh_master_id AND scan.item_master_id = t.item_master_id AND scan.line = t.line 
						AND scan.sequence_lot_year < t.sequence_lot_year
						AND (RIGHT(scan.lot_number,1) = 0 OR  scan.sequence_lot_year = 1)
						ORDER BY  scan.sequence_lot_year desc
						)
					AS qc
					INNER JOIN t_lims_qaqc_analysis_test_fg test ON qc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
					INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
					INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
					INNER JOIN 
					(
						SELECT TOP(1) * FROM #tempcoafg WHERE coa_id = @in_vchCoaID 
					) AS T1 ON qc.item_number = T1.item_number
					WHERE method.coa_display_active = 1
					AND method.manage_method_item_id IN
					(
						SELECT method.manage_method_item_id FROM t_lims_manage_method_item method
						LEFT JOIN
							(
								SELECT * FROM t_lims_qaqc_analysis_test_fg where qaqc_scan_fg_id = @v_QaqcScanId
							) AS test 
						ON method.manage_method_item_id = test.manage_method_item_id 
						WHERE method.item_rm_id = @v_ItemRmId 
						AND analysis_test_fg_id IS NULL
					)
					AND method.frequency_type = '1/30L'

					/**************************************************************************************************/


			) AS data
			ORDER BY coa_display_sequence

			DROP TABLE #tempcoafg
	END

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_get_coa_list_cook_do (modified 2024-09-25 14:01:09)
-- =============================================
-- Author:		Name
-- Create date: 
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_get_coa_list_cook_do]
(
	@in_vchCoaID		UNIQUEIDENTIFIER= NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE	@v_QMRName	NVARCHAR(200) = NULL
		   ,@v_ImageUrl	NVARCHAR(1000) = NULL

		    SELECT TOP(1) @v_QMRName = qmr_signature_name,@v_ImageUrl = REPLACE(qmr_signature_url,'..' ,'http://localhost/LIMS') FROM t_lims_qmr_signature WHERE is_active = 'YES'


			IF NOT EXISTS (SELECT coa_id FROM t_lims_coa coa WHERE coa_id = @in_vchCoaID AND ISNULL(line,'') ='')
			BEGIN
				SELECT	 
							fg.item_number
							,CASE WHEN ISNULL(map.coa_display_name,'') = '' THEN scan.item_rm_name ELSE map.coa_display_name END AS item_rm_name
							,fg.mfg_date
							,fg.expiry_date
							,CONVERT(date, fg.expiry_date) AS expiry_date_convert
							,fg.qty_received
							,RIGHT(fg.lot_number,3) AS lot_number
							,coa.packing_size
							,coa.issue_date
							,coa.coa_id
							,result_table.[Sensory Test]
							--,result_table.[pH]
							--,result_table.[Salt,% (as NaCl)]
							,FORMAT(CAST(result_table.[pH] AS NUMERIC(18,2)), '###,###.00') AS [pH]
							,FORMAT(CAST(result_table.[Salt,% (as NaCl)] AS NUMERIC(18,2)), '###,###.00') AS [Salt,% (as NaCl)]
							,result_table.[Sensory Std]
							,result_table.[pH Std]
							,result_table.[NaCl Std] 
							--,FORMAT(CAST(result_table.[pH Std] AS NUMERIC(18,2)), '###,###.00') AS [pH Std]
							--,FORMAT(CAST(result_table.[NaCl Std] AS NUMERIC(18,2)), '###,###.00') AS [NaCl Std]
							,dbo.ConvertCodeProduction(fg.expiry_date,fg.mfg_date) AS expiry_date_with_code
							,coa.qmr_approve_status
							,@v_QMRName as qmr_name
							,@v_ImageUrl as qmr_signature_url
			
				FROM t_lims_coa coa
				INNER JOIN t_wms_item_rm rm ON coa.item_master_id = rm.item_master_id
				INNER JOIN t_lims_inbound_receive_fg fg ON coa.wh_item_master_id = fg.wh_item_master_id 
							AND coa.mfg_date = fg.mfg_date
							AND coa.line = fg.line
				INNER JOIN t_lims_qaqc_scan_fg scan ON fg.receipt_detail_id = scan.receipt_detail_id
				LEFT JOIN t_lims_coa_mapping_item map ON rm.item_rm_id = map.item_rm_id AND coa.coa_format = map.coa_format
				INNER JOIN
				(
					SELECT 
							pvt_result.qaqc_scan_fg_id
							,pvt_result.[Sensory Test]
							,pvt_result.[pH]
							,pvt_result.[Salt,% (as NaCl)]
							,std.[Sensory Std]
							,std.[pH Std],std.[NaCl Std] 
					FROM  
					(
							SELECT 
							test.qaqc_scan_fg_id
							,CASE 
								WHEN method.sensory_lab = 'Cook Do' THEN 'Sensory Test' 
								WHEN method.chemical_nacl = 1 THEN 'Salt,% (as NaCl)'
								WHEN method.chemical_ph = 1 THEN 'pH'
							 END AS test_item_name
							,CASE WHEN test.result = 'PASS' THEN 'Pass' ELSE test.result END AS result
							FROM t_lims_qaqc_analysis_test_fg test
							INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
							INNER JOIN t_lims_analysis_method a ON method.analysis_method_id = a.analysis_method_id
							WHERE method.sensory_lab = 'Cook Do' OR method.chemical_nacl = 1 OR method.chemical_ph = 1
					) AS T1
					PIVOT (MAX(result) 
					FOR test_item_name IN ([Sensory Test],[pH],[Salt,% (as NaCl)])
					) AS pvt_result
					INNER JOIN (
						SELECT qaqc_scan_fg_id,[Sensory Std],[pH Std],[NaCl Std]
						FROM
						(
								SELECT 
								test.qaqc_scan_fg_id
								,CASE 
									WHEN method.sensory_lab = 'Cook Do' THEN 'Sensory Std' 
									WHEN method.chemical_nacl = 1 THEN 'NaCl Std'
									WHEN method.chemical_ph = 1 THEN 'pH Std'
								END AS test_item_name
								,CASE WHEN ISNULL(test.standard_result_between,'') = '' THEN ISNULL(method.coa_standard_result,test.standard_result) ELSE 
									FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,2)), '###,###.00') +' - ' + 
									FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,2)), '###,###.00') END AS result
								FROM t_lims_qaqc_analysis_test_fg test
								INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
								INNER JOIN t_lims_analysis_method a ON method.analysis_method_id = a.analysis_method_id
								WHERE method.sensory_lab = 'Cook Do' OR method.chemical_nacl = 1 OR method.chemical_ph = 1
						) AS  T2   
						PIVOT (MAX(result) 
						FOR test_item_name IN ([Sensory Std],[pH Std],[NaCl Std])
						) AS pvt_std
					) AS std ON pvt_result.qaqc_scan_fg_id = std.qaqc_scan_fg_id
				) AS result_table ON scan.qaqc_scan_fg_id = result_table.qaqc_scan_fg_id
				WHERE coa.coa_id = @in_vchCoaID AND fg.qmr_review_status ='APPROVE'
				ORDER BY fg.lot_number
			END
			ELSE
			BEGIN
				SELECT	 
						fg.item_number
						,CASE WHEN ISNULL(map.coa_display_name,'') = '' THEN scan.item_rm_name ELSE map.coa_display_name END AS item_rm_name
						,fg.mfg_date
						,fg.expiry_date
						,CONVERT(date, fg.expiry_date) AS expiry_date_convert
						,fg.qty_received
						,RIGHT(fg.lot_number,3) AS lot_number
						,coa.packing_size
						,coa.issue_date
						,coa.coa_id
						,result_table.[Sensory Test]
						--,result_table.[pH]
						--,result_table.[Salt,% (as NaCl)]
						,FORMAT(CAST(result_table.[pH] AS NUMERIC(18,2)), '###,###.00') AS [pH]
						,FORMAT(CAST(result_table.[Salt,% (as NaCl)] AS NUMERIC(18,2)), '###,###.00') AS [Salt,% (as NaCl)]
						,result_table.[Sensory Std]
						,result_table.[pH Std]
						,result_table.[NaCl Std] 
						--,FORMAT(CAST(result_table.[pH Std] AS NUMERIC(18,2)), '###,###.00') AS [pH Std]
						--,FORMAT(CAST(result_table.[NaCl Std] AS NUMERIC(18,2)), '###,###.00') AS [NaCl Std]
						,dbo.ConvertCodeProduction(fg.expiry_date,fg.mfg_date) AS expiry_date_with_code
						,coa.qmr_approve_status
						,@v_QMRName as qmr_name
						,@v_ImageUrl as qmr_signature_url
			
				FROM t_lims_coa coa
				INNER JOIN t_wms_item_rm rm ON coa.item_master_id = rm.item_master_id
				INNER JOIN t_lims_inbound_receive_fg fg ON coa.wh_item_master_id = fg.wh_item_master_id 
							AND coa.mfg_date = fg.mfg_date
							--AND coa.line = fg.line
				INNER JOIN t_lims_qaqc_scan_fg scan ON fg.receipt_detail_id = scan.receipt_detail_id
				LEFT JOIN t_lims_coa_mapping_item map ON rm.item_rm_id = map.item_rm_id AND coa.coa_format = map.coa_format
				INNER JOIN
				(
					SELECT 
							pvt_result.qaqc_scan_fg_id
							,pvt_result.[Sensory Test]
							,pvt_result.[pH]
							,pvt_result.[Salt,% (as NaCl)]
							,std.[Sensory Std]
							,std.[pH Std],std.[NaCl Std] 
					FROM  
					(
							SELECT 
							test.qaqc_scan_fg_id
							,CASE 
								WHEN method.sensory_lab = 'Cook Do' THEN 'Sensory Test' 
								WHEN method.chemical_nacl = 1 THEN 'Salt,% (as NaCl)'
								WHEN method.chemical_ph = 1 THEN 'pH'
							 END AS test_item_name
							,CASE WHEN test.result = 'PASS' THEN 'Pass' ELSE test.result END AS result
							FROM t_lims_qaqc_analysis_test_fg test
							INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
							INNER JOIN t_lims_analysis_method a ON method.analysis_method_id = a.analysis_method_id
							WHERE method.sensory_lab = 'Cook Do' OR method.chemical_nacl = 1 OR method.chemical_ph = 1
					) AS T1
					PIVOT (MAX(result) 
					FOR test_item_name IN ([Sensory Test],[pH],[Salt,% (as NaCl)])
					) AS pvt_result
					INNER JOIN (
						SELECT qaqc_scan_fg_id,[Sensory Std],[pH Std],[NaCl Std]
						FROM
						(
								SELECT 
								test.qaqc_scan_fg_id
								,CASE 
									WHEN method.sensory_lab = 'Cook Do' THEN 'Sensory Std' 
									WHEN method.chemical_nacl = 1 THEN 'NaCl Std'
									WHEN method.chemical_ph = 1 THEN 'pH Std'
								END AS test_item_name
								,CASE WHEN ISNULL(test.standard_result_between,'') = '' THEN ISNULL(method.coa_standard_result,test.standard_result) ELSE 
									FORMAT(CAST(ISNULL(method.coa_standard_result,test.standard_result) AS NUMERIC(18,2)), '###,###.00') +' - ' + 
									FORMAT(CAST(ISNULL(method.coa_standard_result_between,test.standard_result_between) AS NUMERIC(18,2)), '###,###.00') END AS result
								FROM t_lims_qaqc_analysis_test_fg test
								INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
								INNER JOIN t_lims_analysis_method a ON method.analysis_method_id = a.analysis_method_id
								WHERE method.sensory_lab = 'Cook Do' OR method.chemical_nacl = 1 OR method.chemical_ph = 1
						) AS  T2   
						PIVOT (MAX(result) 
						FOR test_item_name IN ([Sensory Std],[pH Std],[NaCl Std])
						) AS pvt_std
					) AS std ON pvt_result.qaqc_scan_fg_id = std.qaqc_scan_fg_id
				) AS result_table ON scan.qaqc_scan_fg_id = result_table.qaqc_scan_fg_id
				WHERE coa.coa_id = @in_vchCoaID AND fg.qmr_review_status ='APPROVE'
				ORDER BY fg.lot_number
			END
	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_get_supervisor_submit_status (modified 2023-01-27 12:34:35)
CREATE PROCEDURE usp_lims_get_supervisor_submit_status (@QaqcScanId uniqueidentifier)
AS
BEGIN
   SELECT 
       test.qaqc_scan_id
	  ,test.is_supervisor_submit_status
      
	  ,COUNT(test.qaqc_scan_id) as total
      ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test  test
  WHERE qaqc_scan_id = @QaqcScanId
  GROUP BY test.qaqc_scan_id,test.is_supervisor_submit_status
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_interface_bulk_to_wms_dynamic (modified 2023-03-08 09:49:35)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_interface_bulk_to_wms_dynamic]
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT trans.[tran_id]
	  ,trans.submit_date
	  ,rm.item_rm_code
	  ,rm.item_rm_name
	  ,CASE WHEN wh.wh_id ='EX1' OR wh.wh_id ='EX2' THEN 'IP' ELSE 'BP' END AS product_type
	  , CASE 
			WHEN wh.wh_id = 'EX1' THEN 'D'
			WHEN wh.wh_id = 'EX2' THEN 'E'
			WHEN wh.wh_id = 'SP1' THEN 'A'
			WHEN wh.wh_id = 'SP2' THEN 'B'
			WHEN wh.wh_id = 'SP3' THEN 'SP3'
		END AS building
	  ,trans.mfg_date
      ,REPLACE(trans.lot_number,'-','') AS lot_number
	  ,trans.quantity
	  ,uom.uom_code
	  ,CASE 
			WHEN qmr.process_control_status = 'PASS' THEN 'Normal' 
			WHEN qmr.process_control_status ='N/A'THEN 'Normal' 
			ELSE 'Abnormal' 
	   END  AS process_control_status
	  ,CASE 
			WHEN qmr.analysis_status = 'PASS' THEN 'Pass' 
			WHEN qmr.analysis_status ='N/A'THEN 'Pass' 
			ELSE 'Not Pass' 
	   END  AS analysis_status
	  ,CASE 
			WHEN qmr.analysis_status = 'PASS' AND qmr.process_control_status = 'PASS' THEN 'Pass' 
			WHEN qmr.analysis_status = 'NOT PASS' AND qmr.process_control_status = 'NOT PASS' THEN 'Not Pass'
			WHEN qmr.analysis_status = 'PASS' AND qmr.process_control_status = 'N/A' THEN 'Pass'
			WHEN qmr.analysis_status = 'N/A' AND qmr.process_control_status = 'PASS' THEN 'Pass'
			WHEN qmr.analysis_status = 'N/A' AND qmr.process_control_status = 'N/A' THEN 'Pass'
			ELSE 'Not Pass' END AS final_conclusion
	  ,CASE 
			WHEN trans.status_submit = 'APPROVE' THEN 'Approve' 
			WHEN trans.status_submit ='REJECT'THEN 'Reject' 
			WHEN trans.status_submit ='QUARANTINE'THEN 'Quarantine'  
	   END  AS qmr_status
	  ,'-,-' AS remark
      ,'R' AS release_type
	  ,trans.submit_by
	  ,trans.submit_date AS create_date
	  ,trans.submit_date AS create_time
	  ,trans.submit_by AS update_by
	  ,trans.submit_date AS update_date
	  ,trans.submit_date AS update_time
      ,trans.[expiry_date]
  INTO #TempInterfaceBulk
  FROM [t_lims_transaction] AS trans 
  INNER JOIN t_wms_wh_item wh_itm ON trans.wh_item_master_id = wh_itm.wh_item_master_id
  INNER JOIN t_wms_item_rm rm ON wh_itm.item_master_id = rm.item_master_id
  INNER JOIN t_wms_wh wh ON trans.wh_master_id = wh.wh_master_id
  INNER JOIN t_lims_uom uom ON trans.uom_id = uom.uom_id
  INNER JOIN v_lims_qmr_review_bulk qmr 
  ON trans.wh_master_id = qmr.wh_master_id 
  AND wh_itm.item_master_id = qmr.item_master_id
  AND trans.lot_number = qmr.lot_number
  AND trans.mfg_date = qmr.mfg_date
  AND trans.uom_id = qmr.uom_id
  AND trans.quantity = qmr.qty_received
  AND trans.expiry_date = qmr.expiry_date
  AND trans.receive_date = qmr.receive_date
  WHERE trans.transaction_type = 'Bulk/IP - QMR Review' 
  AND trans.log_type ='Bulk/IP - QMR Approve' 
  AND trans.status_submit IN ('APPROVE','REJECT','QUARANTINE')
  AND ISNULL(trans.is_interface,'NO') = 'NO'
  AND trans.transaction_date > '2023-02-10'
  AND wh.wh_id NOT IN ('EX1','EX2')

  INSERT INTO [dbo].[t_lims_interface_fg_to_wms]
           ([MTPRL_dReleasing_Date]
           ,[MTPD_cCode]
           ,[MTPD_cName]
           ,[MTPD_cType]
           ,[BTP1_cCode]
           ,[MTPSR_dProduct_Date]
           ,[MTPSR_cLotNo]
           ,[MTPSR_iQTY]
           ,[MTPSR_cUnit]
           ,[MTPA_cFinalCon]
           ,[MTPTR_cConclusion]
           ,[MTPRL_cStatus]
           ,[MTPRL_cFinalConclusion]
           ,[MTPRL_cRemark]
           ,[MTPSR_cTypeRelease]
           ,[MTPRL_cCreate_By]
           ,[MTPRL_dCreate_Date]
           ,[MTPRL_dCreate_Time]
           ,[MTPRL_cLastUpdate_By]
           ,[MTPRL_dLastUpdate_Date]
           ,[MTPRL_dLastUpdate_Time])
  
  SELECT submit_date
		,item_rm_code
		,item_rm_name
		,product_type
		,building
		,mfg_date
		,lot_number
		,quantity
		,uom_code
		,process_control_status
		,analysis_status
		,final_conclusion
		,qmr_status
		,remark
		,release_type
		,submit_by
		,create_date
		,create_time
		,update_by
		,update_date
		,update_time
  FROM #TempInterfaceBulk
 

  UPDATE [t_lims_transaction]
  SET is_interface = 'YES'
  WHERE tran_id IN (SELECT tran_id FROM #TempInterfaceBulk)

  DROP TABLE #TempInterfaceBulk 


END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_item_rm_to_wms_item_qa (modified 2022-08-22 18:22:55)
CREATE PROCEDURE usp_lims_item_rm_to_wms_item_qa  
AS
	SET NOCOUNT ON; 
	DECLARE @v_vchLastTime		DATETIME,
		 @v_vchInterfaceStatus	VARCHAR(10),
		 @v_vchInterfaceTimeID	UNIQUEIDENTIFIER
	SELECT @v_vchInterfaceTimeID = interface_time_id, @v_vchLastTime = last_interface_time, @v_vchInterfaceStatus = interface_status FROM t_com_interface WHERE interface_type = 'LIMS_RM_TO_WMS_QA'

	IF @v_vchInterfaceStatus <> 'IN PROCESS'
		BEGIN
			UPDATE t_com_interface SET last_interface_time = GETDATE(), interface_status = 'IN PROCESS' WHERE interface_time_id = @v_vchInterfaceTimeID

			SELECT itemQA.item_number		AS qa_item_number
				, itemQA.item_qa_code		AS qa_item_qa_code
				, itemQA.supplier_code		AS qa_supplier_code 
				, itemRM.item_number 
				, itemRM.item_rm_code
				, itemRM.supplier_code 
				, itemRM.item_rm_name  
				, itemRM.is_sensory
				, itemRM.sensory_name
				, itemRM.sensory_unit
				, itemRM.is_chemical
				, itemRM.chemical_name
				, itemRM.chemical_unit
				, itemRM.is_physical
				, itemRM.physical_name
				, itemRM.physical_unit
				, itemRM.is_microbio
				, itemRM.microbio_name
				, itemRM.microbio_unit
				, itemRM.is_reserve
				, itemRM.reserve_name
				, itemRM.reserve_unit
				--, (case when itemQA.item_qa_id is not null then 'update' else 'insert' end) as process_code 
			INTO #tItemInsert
			FROM (SELECT rm.item_rm_code
						,rm.item_rm_name
						,rm.is_sensory
						,rm.sensory_name
						,rm.sensory_unit
						,rm.is_chemical
						,rm.chemical_name
						,rm.chemical_unit
						,rm.is_physical
						,rm.physical_name
						,rm.physical_unit
						,rm.is_microbio
						,rm.microbio_name
						,rm.microbio_unit
						,rm.is_reserve
						,rm.reserve_name
						,rm.reserve_unit 
						,item.item_number
						,supp.supplier_code 
					FROM t_wms_item_rm rm
					INNER JOIN LIMS_NK.dbo.t_wms_supplier supp on rm.supplier_id = supp.supplier_id
					INNER JOIN LIMS_NK.dbo.t_wms_item item ON rm.item_master_id = item.item_master_id 
					WHERE (rm.create_date >= @v_vchLastTime OR rm.update_date >= @v_vchLastTime)
					) itemRM
			LEFT JOIN (SELECT qa.item_qa_code
							,s.supplier_code
							,it.item_number
							,qa.item_qa_id
					FROM [10.232.50.55].[WM3].dbo.t_wms_item_qa qa
					INNER JOIN [10.232.50.55].WM3.dbo.t_wms_supplier s on qa.supplier_id = s.supplier_id
					INNER JOIN [10.232.50.55].WM3.dbo.t_wms_item it on qa.item_master_id = it.item_master_id
				 ) itemQA ON itemRM.item_number = itemQA.item_number AND itemRM.supplier_code = itemQA.supplier_code
			WHERE itemQA.item_qa_id IS NULL

			IF EXISTS (SELECT * FROM #tItemInsert)
				BEGIN
					INSERT INTO [10.232.50.55].[WM3].[dbo].[t_wms_item_qa]
						   ([item_master_id]
						   ,[supplier_id]
						   ,[item_qa_id]
						   ,[item_qa_code]
						   ,[item_qa_name] 
						   ,[is_sensory]
						   ,[sensory_name]
						   ,[sensory_unit]
						   ,[is_chemical]
						   ,[chemical_name]
						   ,[chemical_unit]
						   ,[is_physical]
						   ,[physical_name]
						   ,[physical_unit]
						   ,[is_microbio]
						   ,[microbio_name]
						   ,[microbio_unit]
						   ,[is_reserve]
						   ,[reserve_name]
						   ,[reserve_unit]
						   ,[is_active]
						   ,[create_date]
						   ,[create_by] )
					 SELECT item.item_master_id
						,sup.supplier_id
						,NEWID() 
						,#tItem.item_rm_code
						,#tItem.item_rm_name 
						,#tItem.[is_sensory]
						,#tItem.[sensory_name]
						,#tItem.[sensory_unit]
						,#tItem.[is_chemical]
						,#tItem.[chemical_name]
						,#tItem.[chemical_unit]
						,#tItem.[is_physical]
						,#tItem.[physical_name]
						,#tItem.[physical_unit]
						,#tItem.[is_microbio]
						,#tItem.[microbio_name]
						,#tItem.[microbio_unit]
						,#tItem.[is_reserve]
						,#tItem.[reserve_name]
						,#tItem.[reserve_unit]
						,'YES'
						,GETDATE()
						,'INF_LIMs' 
					 FROM #tItemInsert #tItem
					 INNER JOIN [10.232.50.55].WM3.dbo.t_wms_item item   ON item.item_number = #tItem.item_number
					 INNER JOIN [10.232.50.55].WM3.dbo.t_wms_supplier sup on sup.supplier_code = #tItem.supplier_code 
					 where item.item_master_id is not null
					 and sup.supplier_id is not null
				END

			SELECT itemQA.item_number		AS qa_item_number
				, itemQA.item_qa_code		AS qa_item_qa_code
				, itemQA.supplier_code		AS qa_supplier_code 
				, itemRM.item_number 
				, itemRM.item_rm_code
				, itemRM.supplier_code 
				, itemRM.item_rm_name  
				, itemRM.is_sensory
				, itemRM.sensory_name
				, itemRM.sensory_unit
				, itemRM.is_chemical
				, itemRM.chemical_name
				, itemRM.chemical_unit
				, itemRM.is_physical
				, itemRM.physical_name
				, itemRM.physical_unit
				, itemRM.is_microbio
				, itemRM.microbio_name
				, itemRM.microbio_unit
				, itemRM.is_reserve
				, itemRM.reserve_name
				, itemRM.reserve_unit
			INTO #tItemUpdate
			FROM (SELECT rm.item_rm_code
						,rm.item_rm_name
						,rm.is_sensory
						,rm.sensory_name
						,rm.sensory_unit
						,rm.is_chemical
						,rm.chemical_name
						,rm.chemical_unit
						,rm.is_physical
						,rm.physical_name
						,rm.physical_unit
						,rm.is_microbio
						,rm.microbio_name
						,rm.microbio_unit
						,rm.is_reserve
						,rm.reserve_name
						,rm.reserve_unit 
						,item.item_number
						,supp.supplier_code 
					FROM t_wms_item_rm rm
					INNER JOIN LIMS_NK.dbo.t_wms_supplier supp on rm.supplier_id = supp.supplier_id
					INNER JOIN LIMS_NK.dbo.t_wms_item item ON rm.item_master_id = item.item_master_id 
					WHERE (rm.create_date >= @v_vchLastTime OR rm.update_date >= @v_vchLastTime)
					) itemRM
			LEFT JOIN (SELECT qa.item_qa_code
							,s.supplier_code
							,it.item_number
							,qa.item_qa_id
					FROM [10.232.50.55].[WM3].dbo.t_wms_item_qa qa
					INNER JOIN [10.232.50.55].WM3.dbo.t_wms_supplier s on qa.supplier_id = s.supplier_id
					INNER JOIN [10.232.50.55].WM3.dbo.t_wms_item it on qa.item_master_id = it.item_master_id
				 ) itemQA ON itemRM.item_number = itemQA.item_number AND itemRM.supplier_code = itemQA.supplier_code
			WHERE itemQA.item_qa_id IS NOT NULL

			IF EXISTS (SELECT * FROM #tItemUpdate)
				BEGIN
					UPDATE [10.232.50.55].[WM3].[dbo].[t_wms_item_qa] set
						 [is_sensory]= #tItem.[is_sensory]
						,[sensory_name]= #tItem.[sensory_name]
						,[sensory_unit]= #tItem.[sensory_unit]
						,[is_chemical]= #tItem.[is_chemical]
						,[chemical_name]= #tItem.[chemical_name]
						,[chemical_unit]= #tItem.[chemical_unit]
						,[is_physical]= #tItem.[is_physical]
						,[physical_name]= #tItem.[physical_name]
						,[physical_unit]= #tItem.[physical_unit]
						,[is_microbio]= #tItem.[is_microbio]
						,[microbio_name]= #tItem.[microbio_name]
						,[microbio_unit]= #tItem.[microbio_unit]
						,[is_reserve]= #tItem.[is_reserve]
						,[reserve_name]= #tItem.[reserve_name]
						,[reserve_unit]= #tItem.[reserve_unit]
						,update_by = 'INF_LIMs'
						,update_date = GETDATE() 
					FROM [10.232.50.55].[WM3].[dbo].[t_wms_item_qa] qa
					INNER JOIN [10.232.50.55].WM3.dbo.t_wms_item item ON item.item_master_id = qa.item_master_id
					INNER JOIN [10.232.50.55].WM3.dbo.t_wms_supplier sup on sup.supplier_id = qa.supplier_id
					INNER JOIN #tItemUpdate #tItem ON #tItem.item_rm_code = qa.item_qa_code AND #tItem.supplier_code = sup.supplier_code AND #tItem.item_number = item.item_number
				END


			DROP TABLE #tItemInsert
			DROP TABLE #tItemUpdate

			UPDATE t_com_interface SET interface_status = 'COMPLETE' WHERE interface_time_id = @v_vchInterfaceTimeID
		END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_receive_interface (modified 2025-10-07 13:27:50)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_receive_interface]
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT DT.[receipt_detail_id]
      ,DT.[receipt_id]
	  --,wh.wh_master_id
	  ,HD.wh_id
	  -- supplier_id
	  ,HD.supplier_code
      ,DT.[inbound_order_number]
	  -- item master id
      ,DT.[item_number]
	  ,DT.[qty_received]
	  -- uom_id
      ,DT.[uom]
	  ,DT.[lot_number]
      ,DT.[expiry_date]
      ,DT.[receive_date]   
	  ,DT.[mfg_date]
      ,DT.[user_def1]
	  ,DT.[create_by]
	  ,DT.[create_date]
	  ,ROW_NUMBER() OVER(Partition by 
	   HD.[wh_id]
	  ,HD.[supplier_code]
      ,DT.[inbound_order_number]
      ,DT.[item_number] 
	  ,DT.[uom]
	  ,DT.[lot_number]
      ,DT.[expiry_date]
      ,DT.[receive_date]   
	  ,DT.[mfg_date]
	  ORDER BY DT.[inbound_order_number]) AS row_no
  INTO #TempInterface
  FROM [10.232.50.55].[WM3].[dbo].[t_host_wms_receipt_conf_header_export] HD 
  INNER JOIN  [10.232.50.55].[WM3].[dbo].[t_host_wms_receipt_conf_detail_export] DT
  ON HD.receipt_id = DT.receipt_id
  WHERE HD.[lims_processing_status] = 'PENDING' AND DT.[lims_processing_status] = 'PENDING'
  AND HD.create_date >= '2022-05-25' 
  ORDER BY  DT.[item_number],DT.[lot_number]


  INSERT INTO [dbo].[t_lims_inbound_receive]
           ([receipt_detail_id]
           ,[wh_master_id]
           ,[wh_id]
           ,[supplier_id]
           ,[supplier_code]
           ,[inbound_order_number]
           ,[item_master_id]
           ,[item_number]
           ,[qty_received]
           ,[uom_id]
           ,[uom_code]
           ,[lot_number]
           ,[expiry_date]
           ,[receive_date]
           ,[mfg_date]
           ,[external_lot]
		   ,[create_by]
		   ,[create_date])
  SELECT    temp.[receipt_detail_id]
           ,wh.[wh_master_id]
           ,temp.[wh_id]
           ,sup.[supplier_id]
           ,temp.[supplier_code]
           ,temp.[inbound_order_number]
           ,item.[item_master_id]
           ,temp.[item_number]
           ,T1.[qty_received]
           ,uom.[uom_id]
           ,temp.[uom]
           ,temp.[lot_number]
           ,temp.[expiry_date]
           ,temp.[receive_date]
           ,temp.[mfg_date]
           ,temp.[user_def1] 
		   ,temp.[create_by]
		   ,temp.[create_date]
  FROM #TempInterface temp
  INNER JOIN t_wms_wh wh ON temp.wh_id = wh.wh_id
  INNER JOIN t_wms_supplier sup on temp.supplier_code = sup.supplier_code
  INNER JOIN t_lims_uom uom on temp.uom = uom.uom_code
  INNER JOIN t_wms_item item on temp.item_number = item.item_number
  INNER JOIN t_wms_item_rm rm on item.item_master_id = rm.item_master_id AND sup.supplier_id = rm.supplier_id 
  INNER JOIN
  (
  	  SELECT 
	   [wh_id]
	  ,[supplier_code]
	  ,[inbound_order_number]
	  ,[item_number] 
	  ,[uom]
	  ,[lot_number]
	  ,[expiry_date]
	  ,[receive_date]   
	  ,[mfg_date]
	  ,SUM([qty_received]) AS [qty_received]
	  FROM #TempInterface
	  GROUP BY 

   [wh_id]
  ,[supplier_code]
  ,[inbound_order_number]
  ,[item_number] 
  ,[uom]
  ,[lot_number]
  ,[expiry_date]
  ,[receive_date]   
  ,[mfg_date]

  ) T1 ON 
  
     temp.[wh_id]						= T1.[wh_id]				
 AND temp.[supplier_code]				= T1.[supplier_code]		
 AND temp.[inbound_order_number]		= T1.[inbound_order_number]
 AND temp.[item_number] 				= T1.[item_number] 		
 AND temp.[uom]							= T1.[uom]				
 AND temp.[lot_number]					= T1.[lot_number]			
 AND temp.[expiry_date]					= T1.[expiry_date]		
 AND temp.[receive_date]   				= T1.[receive_date]   	
 AND temp.[mfg_date]					= T1.[mfg_date]			

  WHERE temp.row_no=1 AND rm.is_active = 'YES'
  ORDER BY  temp.[item_number],temp.[lot_number]

  UPDATE [10.232.50.55].[WM3].[dbo].[t_host_wms_receipt_conf_header_export]
  SET lims_processing_status = 'COMPLETE'
  WHERE receipt_id IN (SELECT receipt_id FROM #TempInterface)

  UPDATE [10.232.50.55].[WM3].[dbo].[t_host_wms_receipt_conf_detail_export]
  SET lims_processing_status = 'COMPLETE'
  WHERE receipt_detail_id IN (SELECT receipt_detail_id FROM #TempInterface)

  DROP TABLE #TempInterface 


END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_lims_to_lims_receive_interface (modified 2022-08-09 17:25:50)
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[usp_lims_to_lims_receive_interface]
	-- Add the parameters for the stored procedure here
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT DT.[receipt_detail_id]
      ,DT.[receipt_id]
	  --,wh.wh_master_id
	  ,HD.wh_id
	  -- supplier_id
	  ,HD.supplier_code
      ,DT.[inbound_order_number]
	  -- item master id
      ,DT.[item_number]
	  ,DT.[qty_received]
	  -- uom_id
      ,DT.[uom]
	  ,DT.[lot_number]
      ,DT.[expiry_date]
      ,DT.[receive_date]   
	  ,DT.[mfg_date]
      ,DT.[user_def1]
	  ,DT.[create_by]
	  ,DT.[create_date]
	  ,ROW_NUMBER() OVER(Partition by 
	   HD.[wh_id]
	  ,HD.[supplier_code]
      ,DT.[inbound_order_number]
      ,DT.[item_number] 
	  ,DT.[uom]
	  ,DT.[lot_number]
      ,DT.[expiry_date]
      ,DT.[receive_date]   
	  ,DT.[mfg_date]
	  ORDER BY DT.[inbound_order_number]) AS row_no
  INTO #TempInterface
  FROM [t_host_wms_receipt_conf_header_export] HD 
  INNER JOIN  [t_host_wms_receipt_conf_detail_export] DT
  ON HD.receipt_id = DT.receipt_id
  WHERE HD.[lims_processing_status] = 'PENDING' AND DT.[lims_processing_status] = 'PENDING'
  AND HD.create_date >= '2022-05-25'


  INSERT INTO [dbo].[t_lims_inbound_receive]
           ([receipt_detail_id]
           ,[wh_master_id]
           ,[wh_id]
           ,[supplier_id]
           ,[supplier_code]
           ,[inbound_order_number]
           ,[item_master_id]
           ,[item_number]
           ,[qty_received]
           ,[uom_id]
           ,[uom_code]
           ,[lot_number]
           ,[expiry_date]
           ,[receive_date]
           ,[mfg_date]
           ,[external_lot]
		   ,[create_by]
		   ,[create_date])
  SELECT    temp.[receipt_detail_id]
           ,wh.[wh_master_id]
           ,temp.[wh_id]
           ,sup.[supplier_id]
           ,temp.[supplier_code]
           ,temp.[inbound_order_number]
           ,item.[item_master_id]
           ,temp.[item_number]
           ,T1.[qty_received]
           ,uom.[uom_id]
           ,temp.[uom]
           ,temp.[lot_number]
           ,temp.[expiry_date]
           ,temp.[receive_date]
           ,temp.[mfg_date]
           ,temp.[user_def1] 
		   ,temp.[create_by]
		   ,temp.[create_date]
  FROM #TempInterface temp
  INNER JOIN t_wms_wh wh ON temp.wh_id = wh.wh_id
  INNER JOIN t_wms_supplier sup on temp.supplier_code = sup.supplier_code
  INNER JOIN t_lims_uom uom on temp.uom = uom.uom_code
  INNER JOIN t_wms_item item on temp.item_number = item.item_number
  INNER JOIN t_wms_item_rm rm on item.item_master_id = rm.item_master_id AND sup.supplier_id = rm.supplier_id 
  INNER JOIN
  (
  	  SELECT 
	   [wh_id]
	  ,[supplier_code]
	  ,[inbound_order_number]
	  ,[item_number] 
	  ,[uom]
	  ,[lot_number]
	  ,[expiry_date]
	  ,[receive_date]   
	  ,[mfg_date]
	  ,SUM([qty_received]) AS [qty_received]
	  FROM #TempInterface
	  GROUP BY 

   [wh_id]
  ,[supplier_code]
  ,[inbound_order_number]
  ,[item_number] 
  ,[uom]
  ,[lot_number]
  ,[expiry_date]
  ,[receive_date]   
  ,[mfg_date]

  ) T1 ON 
  
     temp.[wh_id]						= T1.[wh_id]				
 AND temp.[supplier_code]				= T1.[supplier_code]		
 AND temp.[inbound_order_number]		= T1.[inbound_order_number]
 AND temp.[item_number] 				= T1.[item_number] 		
 AND temp.[uom]							= T1.[uom]				
 AND temp.[lot_number]					= T1.[lot_number]			
 AND temp.[expiry_date]					= T1.[expiry_date]		
 AND temp.[receive_date]   				= T1.[receive_date]   	
 AND temp.[mfg_date]					= T1.[mfg_date]			

  WHERE temp.row_no=1 AND rm.is_active = 'YES'

  UPDATE [t_host_wms_receipt_conf_header_export]
  SET lims_processing_status = 'COMPLETE'
  WHERE receipt_id IN (SELECT receipt_id FROM #TempInterface)

  UPDATE [t_host_wms_receipt_conf_detail_export]
  SET lims_processing_status = 'COMPLETE'
  WHERE receipt_detail_id IN (SELECT receipt_detail_id FROM #TempInterface)

  DROP TABLE #TempInterface 


END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_mapping_customer_location (modified 2020-07-30 17:33:07)
CREATE PROCEDURE [dbo].[usp_mapping_customer_location]
	@in_startRowIndex			INT,
	@in_maximumRows				INT,
	@in_vchCondition			NVARCHAR(1000) = '',
	@in_vchSort					NVARCHAR(1000) = '',
	@in_switchType				NVARCHAR(10),
	@out_rowCount				INT = 0 OUTPUT,

	@customer_id				uniqueidentifier,
	@wh_master_id				uniqueidentifier

-----------------------------------------------------
AS
BEGIN

DECLARE @str_query			NVARCHAR(MAX);
DECLARE @v_Condition		NVARCHAR(1000)	=	'';
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
SET NOCOUNT ON;

--select @v_cur_date
IF @in_vchCondition != ''
BEGIN
	SET @v_Condition = 'WHERE ' + @in_vchCondition
END
-----------------------------------------------------

Declare @str_customer_id  NVARCHAR(50) = convert(nvarchar(50),@customer_id);
Declare @str_wh_master_id  NVARCHAR(50) = convert(nvarchar(50),@wh_master_id);

SET		@str_query = '(select convert(nvarchar(50),l.location_id) as key_id,
l.location_id,
l.location,
wh.wh_id,
wh.wh_master_id,
case when c_loc.customer_location_id  is not null then ''YES'' else ''NO'' end  as map_status,
cast(case when c_loc.customer_location_id  is not null then 1 else 0 end as bit) as is_active
from t_wms_location as l
inner join t_wms_wh as wh on l.wh_master_id = wh.wh_master_id
left join t_wms_customer_location as c_loc on c_loc.location_id = l.location_id
where l.is_active = ''YES'' and l.loc_type = ''STORE'' and l.wh_master_id = '''+ @str_wh_master_id +'''
and l.location_id not in (select cus_loc.location_id from t_wms_customer_location as cus_loc where cus_loc.customer_id  <> '''+@str_customer_id+''')) as qry '+ @v_Condition 
--print @str_query

EXEC [dbo].[_usp_string_query_paging] @in_startRowIndex,@in_maximumRows,@str_query,@in_vchSort,@in_switchType, @out_rowCount OUTPUT


END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_mapping_customer_location_save (modified 2020-07-30 17:33:07)
CREATE PROCEDURE [dbo].[usp_mapping_customer_location_save]
	@in_vchApplicationID	VARCHAR(40),
	@in_vchDeviceID			NVARCHAR(50),
	@in_vchUserID			NVARCHAR(25),
	@in_xmlLocationItemInsert XML,
	@in_xmlLocationItemDelete XML,
	@out_ErrorCode			NVARCHAR(200) OUTPUT,
	@out_ErrorMessage		NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @v_vchBeginTrans	BIT = 0
	DECLARE @c_vchObjName		VARCHAR(50) = 'usp_wms_mapping_customer_location'
	DECLARE @v_dtProcessDateTime DATETIME = GETDATE()
	DECLARE @v_vchWarehouse		VARCHAR(40)
	DECLARE @DocHandle			INT = NULL
	
BEGIN TRY
	BEGIN TRANSACTION
	SET @v_vchBeginTrans = 1
 	
	IF @in_xmlLocationItemDelete IS NOT NULL
	BEGIN --DELETE 
		EXEC sp_xml_preparedocument @DocHandle OUTPUT, @in_xmlLocationItemDelete
		DECLARE @tDelLocItem AS TABLE
		( 
			customer_key_id	VARCHAR(100)
		)
		INSERT INTO @tDelLocItem
		SELECT customer_key_id
		FROM OpenXML(@DocHandle,'UnSelect/key_id',2)
		WITH 
		( 
			customer_key_id	 [varchar](100) 
		)
		EXEC sp_xml_removedocument @DocHandle

		DELETE t_wms_customer_location WHERE CONVERT(VARCHAR(36),location_id)+'_' +CONVERT(VARCHAR(36),customer_id) IN (SELECT customer_key_id FROM @tDelLocItem)
	END
 
 	IF @in_xmlLocationItemInsert IS NOT NULL
	BEGIN --INSERT 
		SET @DocHandle = NULL;
		EXEC sp_xml_preparedocument @DocHandle OUTPUT, @in_xmlLocationItemInsert
		DECLARE @tInsLocItem AS TABLE
		( 
			location_id		VARCHAR(40),			
			customer_id	VARCHAR(40)
		)

		INSERT INTO @tInsLocItem
		SELECT [location_id], [customer_id]
		FROM OpenXML(@DocHandle,'Select/key_id',2)
		WITH 
		( 
			[location_id]	 [varchar](40),
			[customer_id] [varchar](40) 
		)
		EXEC sp_xml_removedocument @DocHandle
	
		INSERT INTO [dbo].[t_wms_customer_location]
			([customer_location_id]
			,[customer_id]
			,[location_id]
			,[is_active]
			,[create_date]
			,[create_by])
		SELECT NEWID()
			,customer_id
			,location_id
			,'YES'
			,GETDATE()
			,@in_vchUserID
		FROM @tInsLocItem
	END
	
	COMMIT TRANSACTION;

	SET @out_ErrorCode = '0';
	SELECT @out_ErrorMessage =  dbo.usf_get_resouce_value(@in_vchApplicationID,'SAVE_SUCCESS',(select dbo.usf_get_locale_id(@in_vchUserID)),'@param1','@param2','@param3','@param4','@param5')
	RETURN;
		
	-------------------------------------------------
	-- Write process log
	-------------------------------------------------
	BEGIN
		WRITE_PROC:							
	-----------------------------------------------------------------------------------
		IF (@@TRANCOUNT > 0 and @v_vchBeginTrans = 1)
			ROLLBACK TRANSACTION;

		SET @v_dtProcessDateTime = GETDATE(); 
		EXEC usp_LogManager
			@in_vchApplicationID = @in_vchApplicationID,
			@in_vchWhID = @v_vchWarehouse,
			@in_vchDevice = @in_vchDeviceID,
			@in_vchUserID = @in_vchUserID,
			@in_vchLogType = 'PROCESS',
			@in_vchProcess = @c_vchObjName,
			@in_dtProcessDateTime = @v_dtProcessDateTime,
			@in_vchData1 = 'Location Item Mapping',
			@in_vchData2 = NULL,
			@in_vchData3 = NULL,
			@in_vchData4 = NULL,
			@in_vchErrorCode = @out_ErrorCode,
			@in_vchMessage = @out_ErrorMessage
	END
		
END TRY
BEGIN CATCH
	IF (@@TRANCOUNT > 0 and @v_vchBeginTrans <> 0)
		ROLLBACK TRANSACTION;
 
	IF (ISNULL(@out_ErrorCode,'') = '' OR @out_ErrorCode = '0')
		BEGIN
			SET @out_ErrorCode = ERROR_NUMBER();
			SET @out_ErrorMessage = ERROR_MESSAGE();
		END

	SET @v_dtProcessDateTime = GETDATE(); 
	EXEC usp_LogManager
		@in_vchApplicationID = @in_vchApplicationID,
		@in_vchWhID = @v_vchWarehouse,
		@in_vchDevice = @in_vchDeviceID,
		@in_vchUserID = @in_vchUserID,
		@in_vchLogType = 'PROCESS',
		@in_vchProcess = @c_vchObjName,
		@in_dtProcessDateTime = @v_dtProcessDateTime,
		@in_vchData1 = @out_ErrorCode,
		@in_vchData2 = @out_ErrorMessage,
		@in_vchData3 = NULL,
		@in_vchData4 = NULL,
		@in_vchErrorCode = @out_ErrorCode,
		@in_vchMessage = @out_ErrorMessage
			
END CATCH	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_mapping_location_item (modified 2021-07-02 10:44:40)
CREATE PROCEDURE [dbo].[usp_mapping_location_item]
	@in_startRowIndex			INT,
	@in_maximumRows				INT,
	@in_vchCondition			NVARCHAR(1000) = '',
	@in_vchSort					NVARCHAR(1000) = '',
	@in_switchType				NVARCHAR(10),
	@out_rowCount				INT = 0 OUTPUT,

	@location_id				uniqueidentifier

-----------------------------------------------------
AS
BEGIN

DECLARE @str_query			NVARCHAR(MAX);
DECLARE @v_Condition		NVARCHAR(1000)	=	'';
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
SET NOCOUNT ON;

--select @v_cur_date
IF @in_vchCondition != ''
BEGIN
	SET @v_Condition = 'WHERE ' + @in_vchCondition
END
-----------------------------------------------------

Declare @str_location_id  NVARCHAR(50) = convert(nvarchar(50),@location_id);

SET		@str_query = '(SELECT tmp2.*,
case when tmp2.is_active = 1 then ''YES'' else ''NO'' end as map_status
 FROM
(
	SELECT 
	convert(nvarchar(50),tmp.location_id) + ''_'' + convert(nvarchar(50),tmp.item_master_id) as key_id
	,tmp.wh_id
	,tmp.wh_master_id
	,tmp.location
	,tmp.location_id
	,tmp.item_number
	,tmp.item_master_id
	,cast(case when loc_i.item_location_id  is not null then 1 else 0 end as bit) as is_active
	,loc_i.create_by
	,loc_i.create_date
	,tmp.loc_type
	FROM
	(
		SELECT loc.location
			,loc.location_id
			,itm.item_number
			,itm.item_master_id
			,loc.wh_id
			,loc.wh_master_id
			,loc.loc_type
		FROM t_wms_item as itm
		, (SELECT l.location_id,l.location,l.loc_type,l.wh_master_id, wh.wh_id FROM t_wms_location as l
		   INNER JOIN t_wms_wh as wh on l.wh_master_id = wh.wh_master_id
		   WHERE l.location_id = '''+ @str_location_id +'''
		   ) as loc
	) as tmp
	INNER JOIN t_wms_wh_item as wh_itm ON wh_itm.wh_master_id = tmp.wh_master_id AND wh_itm.item_master_id = tmp.item_master_id
	LEFT JOIN t_wms_location_item as loc_i ON loc_i.item_master_id = tmp.item_master_id AND loc_i.location_id = tmp.location_id
) as tmp2
) as qry '+ @v_Condition 
--print @str_query

EXEC [dbo].[_usp_string_query_paging] @in_startRowIndex,@in_maximumRows,@str_query,@in_vchSort,@in_switchType, @out_rowCount OUTPUT


END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_mapping_location_item_save (modified 2020-07-30 17:33:07)
CREATE PROCEDURE [dbo].[usp_mapping_location_item_save]
	@in_vchApplicationID	VARCHAR(40),
	@in_vchDeviceID			NVARCHAR(50),
	@in_vchUserID			NVARCHAR(25),
	@in_xmlLocationItemInsert XML,
	@in_xmlLocationItemDelete XML,
	@out_ErrorCode			NVARCHAR(200) OUTPUT,
	@out_ErrorMessage		NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @v_vchBeginTrans	BIT = 0
	DECLARE @c_vchObjName		VARCHAR(50) = 'usp_wms_mapping_location_item'
	DECLARE @v_dtProcessDateTime DATETIME = GETDATE()
	DECLARE @v_vchWarehouse		VARCHAR(40)
	DECLARE @DocHandle			INT = NULL
	
BEGIN TRY
	BEGIN TRANSACTION
	SET @v_vchBeginTrans = 1
 	
	IF @in_xmlLocationItemDelete IS NOT NULL
	BEGIN --DELETE 
		EXEC sp_xml_preparedocument @DocHandle OUTPUT, @in_xmlLocationItemDelete
		DECLARE @tDelLocItem AS TABLE
		( 
			item_key_id	VARCHAR(100)
		)
		INSERT INTO @tDelLocItem
		SELECT item_key_id
		FROM OpenXML(@DocHandle,'UnSelect/key_id',2)
		WITH 
		( 
			item_key_id	 [varchar](100) 
		)
		EXEC sp_xml_removedocument @DocHandle

		DELETE t_wms_location_item WHERE CONVERT(VARCHAR(36),location_id)+'_' +CONVERT(VARCHAR(36),item_master_id) IN (SELECT item_key_id FROM @tDelLocItem)
	END
 
 	IF @in_xmlLocationItemInsert IS NOT NULL
	BEGIN --INSERT 
		SET @DocHandle = NULL;
		EXEC sp_xml_preparedocument @DocHandle OUTPUT, @in_xmlLocationItemInsert
		DECLARE @tInsLocItem AS TABLE
		( 
			location_id		VARCHAR(40),			
			item_master_id	VARCHAR(40)
		)

		INSERT INTO @tInsLocItem
		SELECT [location_id], [item_master_id]
		FROM OpenXML(@DocHandle,'Select/key_id',2)
		WITH 
		( 
			[location_id]	 [varchar](40),
			[item_master_id] [varchar](40) 
		)
		EXEC sp_xml_removedocument @DocHandle
	
		INSERT INTO [dbo].[t_wms_location_item]
			([item_location_id]
			,[item_master_id]
			,[location_id]
			,[is_active]
			,[create_date]
			,[create_by])
		SELECT NEWID()
			,item_master_id
			,location_id
			,'YES'
			,GETDATE()
			,@in_vchUserID
		FROM @tInsLocItem
	END
	
	COMMIT TRANSACTION;

	SET @out_ErrorCode = '0';
	SELECT @out_ErrorMessage =  dbo.usf_get_resouce_value(@in_vchApplicationID,'SAVE_SUCCESS',(select dbo.usf_get_locale_id(@in_vchUserID)),'@param1','@param2','@param3','@param4','@param5')
	RETURN;
		
	-------------------------------------------------
	-- Write process log
	-------------------------------------------------
	BEGIN
		WRITE_PROC:							
	-----------------------------------------------------------------------------------
		IF (@@TRANCOUNT > 0 and @v_vchBeginTrans = 1)
			ROLLBACK TRANSACTION;

		SET @v_dtProcessDateTime = GETDATE(); 
		EXEC usp_LogManager
			@in_vchApplicationID = @in_vchApplicationID,
			@in_vchWhID = @v_vchWarehouse,
			@in_vchDevice = @in_vchDeviceID,
			@in_vchUserID = @in_vchUserID,
			@in_vchLogType = 'PROCESS',
			@in_vchProcess = @c_vchObjName,
			@in_dtProcessDateTime = @v_dtProcessDateTime,
			@in_vchData1 = 'Location Item Mapping',
			@in_vchData2 = NULL,
			@in_vchData3 = NULL,
			@in_vchData4 = NULL,
			@in_vchErrorCode = @out_ErrorCode,
			@in_vchMessage = @out_ErrorMessage
	END
		
END TRY
BEGIN CATCH
	IF (@@TRANCOUNT > 0 and @v_vchBeginTrans <> 0)
		ROLLBACK TRANSACTION;
 
	IF (ISNULL(@out_ErrorCode,'') = '' OR @out_ErrorCode = '0')
		BEGIN
			SET @out_ErrorCode = ERROR_NUMBER();
			SET @out_ErrorMessage = ERROR_MESSAGE();
		END

	SET @v_dtProcessDateTime = GETDATE(); 
	EXEC usp_LogManager
		@in_vchApplicationID = @in_vchApplicationID,
		@in_vchWhID = @v_vchWarehouse,
		@in_vchDevice = @in_vchDeviceID,
		@in_vchUserID = @in_vchUserID,
		@in_vchLogType = 'PROCESS',
		@in_vchProcess = @c_vchObjName,
		@in_dtProcessDateTime = @v_dtProcessDateTime,
		@in_vchData1 = @out_ErrorCode,
		@in_vchData2 = @out_ErrorMessage,
		@in_vchData3 = NULL,
		@in_vchData4 = NULL,
		@in_vchErrorCode = @out_ErrorCode,
		@in_vchMessage = @out_ErrorMessage
			
END CATCH	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_dashboard_financial_part (modified 2024-05-17 15:45:53)
CREATE PROCEDURE [dbo].[usp_nc_dashboard_financial_part]
	@in_vchIsPhysicalYear	VARCHAR(3),	--YES/NO
	@in_vchPhysicalYear		INT = NULL,		--Format : YYYY (ค.ศ.)
	@in_dtStartDate			DATE = NULL,	--Format : YYYY-MM-DD
	@in_dtEndDate			DATE = NULL,		--Format : YYYY-MM-DD
	@in_vchType				NVARCHAR(100),
	@in_startRowIndex		INT,
	@in_maximumRows			INT,
	@in_vchCondition		NVARCHAR(2000) = '',
	@in_vchSort				NVARCHAR(1000) = '',
	@in_vchSwitchType		NVARCHAR(10),
	@out_rowCount			INT = 0 OUTPUT
AS
BEGIN
	DECLARE @v_vchStrQuery		NVARCHAR(MAX) = '';
	DECLARE @v_vchCondition		NVARCHAR(2000) = '';
	 
	IF @in_vchCondition != ''
		BEGIN
			SET @v_vchCondition = 'WHERE ' + @in_vchCondition
		END 

	--Physical Year ของ AJT เริ่มต้นวันที่ 1 เมษา - 31 มีนาคม ของปีถัดไป
	IF @in_vchIsPhysicalYear = 'YES'
		BEGIN
			DECLARE @v_vchStartDate VARCHAR(10),
					@v_vchEndDate	VARCHAR(10)
			
			SET @v_vchStartDate = CONVERT(VARCHAR(4),@in_vchPhysicalYear) + '-04-01'
			SET @v_vchEndDate = CONVERT(VARCHAR(4),(@in_vchPhysicalYear + 1)) + '-03-31'

			SET @in_dtStartDate = CONVERT(DATE, @v_vchStartDate)
			SET @in_dtEndDate	= CONVERT(DATE, @v_vchEndDate) 
		END
	 ELSE
		BEGIN
			IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NOT NULL
				BEGIN
					SET @in_dtStartDate = @in_dtEndDate
				END
			ELSE IF @in_dtStartDate IS NOT NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END 
			ELSE IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtStartDate = CONVERT(DATE,GETDATE())
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END
		END


	SET	 @v_vchStrQuery = '(
	SELECT docItem.item_number
		,docItem.item_description
		,docItem.lot_number
		,ncDoc.trouble_id
		,ncDoc.trouble_code
		,ncDoc.trouble_name
		,ncDoc.trouble_description
		,docItem.issue_quantity				--Qty PartI
		,docJdm.cost  as cost_quantity		--Qty Cost PartIII (display only to destroy)
	FROM (SELECT doc.document_id
				,doc.trouble_id
				,trb.trouble_code
				,trb.trouble_name
				,trb.trouble_description
		  FROM t_nc_document doc WITH (NOLOCK) 
		  INNER JOIN t_nc_trouble trb WITH (NOLOCK)  ON doc.trouble_id = trb.trouble_id
		  WHERE (CONVERT(DATE,doc.issue_date) >= ''' + CONVERT(VARCHAR(10),CONVERT(DATE,@in_dtStartDate)) + ''' AND CONVERT(DATE,doc.issue_date) <= ''' +  CONVERT(VARCHAR(10),CONVERT(DATE,@in_dtEndDate)) + ''')
		  AND (CASE WHEN ''' + ISNULL(@in_vchType,'') + ''' = ''Raw Material''			THEN is_raw_material 
				    WHEN ''' + ISNULL(@in_vchType,'') + ''' = ''Packaging Material''	THEN is_packing_material
					WHEN ''' + ISNULL(@in_vchType,'') + ''' = ''Finished Product''		THEN is_finished_product
					WHEN ''' + ISNULL(@in_vchType,'') + ''' = ''Returned Product''		THEN is_returned_product
					WHEN ''' + ISNULL(@in_vchType,'') + ''' = ''Co-roduct''				THEN is_co_product
					WHEN ''' + ISNULL(@in_vchType,'') + ''' = ''Other''					THEN is_other
					ELSE 1 END) = 1
		  AND doc.progress_status <> ''CANCEL''
		  ) ncDoc 
	INNER JOIN t_nc_document_item docItem WITH (NOLOCK) ON ncDoc.document_id = docItem.document_id
	LEFT JOIN (SELECT document_item_id
					,SUM(cost) AS cost
				FROM t_nc_document_item_judgement 
				WHERE judgement_name = ''Destroy''
				GROUP BY document_item_id
			  ) docJdm ON docJdm.document_item_id = docItem.document_item_id

	) t ' + @v_vchCondition
	 
	EXEC [dbo].[_usp_string_query_paging] @in_startRowIndex,@in_maximumRows,@v_vchStrQuery,@in_vchSort,@in_vchSwitchType, @out_rowCount OUTPUT
END

 

/*
DBCC DROPCLEANBUFFERS
DBCC FREEPROCCACHE

declare @out_rowCount int
EXEC usp_nc_dashboard_financial_part @in_vchIsPhysicalYear	= 'YES'	
									,@in_vchPhysicalYear	= '2023'	
									,@in_dtStartDate		= ''	
									,@in_dtEndDate		 	= ''
									,@in_vchType			= 'Packaging Material'	 
									,@in_startRowIndex		= '0'
								    ,@in_maximumRows		= '25'
								    ,@in_vchCondition		= ''
								    ,@in_vchSort			= 'item_number'
								    ,@in_vchSwitchType		= '_view'
								    ,@out_rowCount			= @out_rowCount output 

*/
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_dashboard_operation_part (modified 2024-05-17 15:45:51)
CREATE PROCEDURE [dbo].[usp_nc_dashboard_operation_part]
	@in_startRowIndex		INT,
	@in_maximumRows			INT,
	@in_vchCondition		NVARCHAR(2000) = '',
	@in_vchSort				NVARCHAR(1000) = '',
	@in_vchSwitchType		NVARCHAR(10),
	@out_rowCount			INT = 0 OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @v_vchStrQuery		NVARCHAR(MAX) = '';
	DECLARE @v_vchCondition		NVARCHAR(2000) = '';
	 
	IF @in_vchCondition != ''
		BEGIN
			SET @v_vchCondition = 'WHERE ' + @in_vchCondition
		END 

	SET	 @v_vchStrQuery = '(
	SELECT ncDoc.document_id
		, ncDoc.document_number
		, ncDoc.document_status
		, FORMAT (ncDoc.issue_date, ''dd/MM/yyyy'') as issue_date  
		, ncDoc.trouble_id
		, trouble.trouble_code
		, trouble.trouble_name
		, ncDoc.last_action_date
		, (SELECT TOP 1 other FROM t_nc_document_item it WITH (NOLOCK) WHERE it.document_id = ncDoc.document_id) AS keeping_place_qty --+ CONVERT(VARCHAR(10),(SELECT COUNT(import_file_id) FROM t_nc_document_import_file imgFile WITH (NOLOCK) WHERE import_file_type = ''image'' AND imgFile.document_id = ncDoc.document_id)) AS keeping_place_qty
		, dbo.usf_find_judgement_by_document(ncDoc.document_id)	AS list_judgement
		, dbo.usf_find_quantity_by_document(ncDoc.document_id)	AS list_quantity
	FROM (SELECT document_id 
			,document_number
			,document_status
			,issue_date
			,trouble_id
			,last_action_date
		  FROM t_nc_document WITH (NOLOCK)
	      WHERE progress_status <> ''CANCEL'') ncDoc 
	INNER JOIN t_nc_trouble trouble WITH (NOLOCK) ON ncDoc.trouble_id = trouble.trouble_id
	) t ' + @v_vchCondition
	 
	EXEC [dbo].[_usp_string_query_paging] @in_startRowIndex,@in_maximumRows,@v_vchStrQuery,@in_vchSort,@in_vchSwitchType, @out_rowCount OUTPUT

END


/*
DBCC DROPCLEANBUFFERS
DBCC FREEPROCCACHE

declare @out_rowCount int
EXEC usp_nc_dashboard_operation_part @in_startRowIndex	= '0'
								    ,@in_maximumRows	= '25'
								    ,@in_vchCondition	= ''
								    ,@in_vchSort		= 'document_number'
								    ,@in_vchSwitchType	= '_view'
								    ,@out_rowCount		= @out_rowCount output 

*/
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_dashboard_specific_trouble (modified 2024-05-17 15:45:49)
CREATE PROCEDURE [dbo].[usp_nc_dashboard_specific_trouble]  
	@in_vchIsPhysicalYear	VARCHAR(3),	--YES/NO
	@in_vchPhysicalYear		INT = NULL,		--Format : YYYY (ค.ศ.)
	@in_dtStartDate			DATE = NULL,	--Format : YYYY-MM-DD
	@in_dtEndDate			DATE = NULL,	--Format : YYYY-MM-DD
	@in_vchListTrouble		NVARCHAR(MAX),
	@in_startRowIndex		INT,
	@in_maximumRows			INT,
	@in_vchCondition		NVARCHAR(2000) = '',
	@in_vchSort				NVARCHAR(1000) = '',
	@in_vchSwitchType		NVARCHAR(10),
	@out_rowCount			INT = 0 OUTPUT
AS
BEGIN
	DECLARE @v_vchStrQuery	NVARCHAR(MAX) = '';
	DECLARE @v_Condition	NVARCHAR(3000) = '';

	IF @in_vchCondition != ''
		BEGIN
			SET @v_Condition = 'WHERE ' + @in_vchCondition
		END
	
	--Physical Year ของ AJT เริ่มต้นวันที่ 1 เมษา - 31 มีนาคม ของปีถัดไป
	IF @in_vchIsPhysicalYear = 'YES'
		BEGIN
			DECLARE @v_vchStartDate VARCHAR(10),
					@v_vchEndDate	VARCHAR(10)
			
			SET @v_vchStartDate = CONVERT(VARCHAR(4),@in_vchPhysicalYear) + '-04-01'
			SET @v_vchEndDate = CONVERT(VARCHAR(4),(@in_vchPhysicalYear + 1)) + '-03-31'

			SET @in_dtStartDate = CONVERT(DATE, @v_vchStartDate)
			SET @in_dtEndDate	  = CONVERT(DATE, @v_vchEndDate) 
		END
	 ELSE
		BEGIN
			IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NOT NULL
				BEGIN
					SET @in_dtStartDate = @in_dtEndDate
				END
			ELSE IF @in_dtStartDate IS NOT NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END 
			ELSE IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtStartDate = CONVERT(DATE,GETDATE())
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END
		END

	DECLARE @v_vchPivotColumn	AS VARCHAR(2000) = '' 
	DECLARE @v_vchColumn		AS VARCHAR(2000) = ''

	SELECT c.value_member as other_name
		,c.display_sequence
	INTO #tOther
	FROM t_nc_com_combobox_item c
	WHERE c.group_name = 'other_category' 
	AND c.is_active = 'YES'
	ORDER BY display_sequence
	 
	SET @v_vchPivotColumn = STUFF((SELECT ',' + QUOTENAME(other_name) FROM #tOther ORDER BY ','+ QUOTENAME(display_sequence) FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')
	SET @v_vchColumn = STUFF((SELECT ', ISNULL(' + QUOTENAME(other_name) +',0) AS ' + QUOTENAME(other_name) FROM #tOther ORDER BY ','+ QUOTENAME(display_sequence) FOR XML PATH(''), TYPE ).value('.', 'NVARCHAR(MAX)') ,1,1,'')  
	
	--เนื่องจากของ AJT Physical Year กำหนดเป็น 1 เมษายน - 31 มีนาคม 
	SELECT trouble.trouble_code
		,trouble_name
		,nc.nCount
		,nc.other
	INTO #tTrouble
	FROM t_nc_trouble trouble
	LEFT JOIN (SELECT COUNT(ncDoc.document_id) nCount 
					,ncDoc.trouble_id
					,ncItem.other
				FROM t_nc_document ncDoc WITH (NOLOCK)
				LEFT JOIN t_nc_document_item ncItem ON ncDoc.document_id = ncItem.document_id 
				WHERE (CONVERT(DATE,ncDoc.issue_date) >= @in_dtStartDate AND CONVERT(DATE,ncDoc.issue_date) <= @in_dtEndDate)
				AND ncDoc.progress_status <> 'CANCEL'
				GROUP BY ncDoc.trouble_id, ncItem.other
			   ) nc ON trouble.trouble_id = nc.trouble_id
	WHERE CONVERT(VARCHAR(36),trouble.trouble_id) IN (SELECT part FROM dbo.SplitString(@in_vchListTrouble,','))

	SET @v_vchStrQuery =    
	   ' (SELECT [trouble_code]
				, [trouble_name]
				, ' + @v_vchPivotColumn + ' 
			FROM (SELECT trouble_code, trouble_name, nCount, other  FROM #tTrouble) SourceTable
					PIVOT
					(
						SUM(nCount) FOR other IN (' + @v_vchPivotColumn + ' )
					) AS PivotTable
		) AS qry ' + @v_Condition

		EXEC [dbo].[_usp_string_query_paging] @in_startRowIndex,@in_maximumRows,@v_vchStrQuery,@in_vchSort,@in_vchSwitchType, @out_rowCount OUTPUT
		DROP TABLE #tOther
		DROP TABLE #tTrouble
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_dashboard_trouble_classification (modified 2024-05-17 15:45:48)
CREATE PROCEDURE [dbo].[usp_nc_dashboard_trouble_classification]  
	@in_vchIsPhysicalYear	VARCHAR(3),	--YES/NO
	@in_vchPhysicalYear		INT = NULL,		--Format : YYYY (ค.ศ.)
	@in_dtStartDate			DATE = NULL,	--Format : YYYY-MM-DD
	@in_dtEndDate			DATE = NULL		--Format : YYYY-MM-DD
AS
BEGIN
	--Physical Year ของ AJT เริ่มต้นวันที่ 1 เมษา - 31 มีนาคม ของปีถัดไป
	IF @in_vchIsPhysicalYear = 'YES'
		BEGIN
			DECLARE @v_vchStartDate VARCHAR(10),
					@v_vchEndDate	VARCHAR(10)
			
			SET @v_vchStartDate = CONVERT(VARCHAR(4),@in_vchPhysicalYear) + '-04-01'
			SET @v_vchEndDate = CONVERT(VARCHAR(4),(@in_vchPhysicalYear + 1)) + '-03-31'

			SET @in_dtStartDate = CONVERT(DATE, @v_vchStartDate)
			SET @in_dtEndDate	  = CONVERT(DATE, @v_vchEndDate) 
		END
	 ELSE
		BEGIN
			IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NOT NULL
				BEGIN
					SET @in_dtStartDate = @in_dtEndDate
				END
			ELSE IF @in_dtStartDate IS NOT NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END 
			ELSE IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtStartDate = CONVERT(DATE,GETDATE())
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END
		END


	SELECT ncDoc.trouble_id
		,trb.trouble_code
		,trb.trouble_name
		,trb.trouble_description
		,ncDoc.count_doc
	FROM t_nc_trouble trb WITH (NOLOCK)
	LEFT JOIN (SELECT COUNT(document_id) AS count_doc
					,trouble_id
				FROM t_nc_document ncDoc WITH (NOLOCK)
				WHERE (CONVERT(DATE,issue_date) >= CONVERT(DATE,@in_dtStartDate) AND CONVERT(DATE,issue_date) <= CONVERT(DATE,@in_dtEndDate))
				AND ncDoc.progress_status <> 'CANCEL'
				GROUP BY trouble_id
				) ncDoc ON ncDoc.trouble_id = trb.trouble_id
	ORDER BY trb.trouble_code
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_dashboard_trouble_location (modified 2024-05-17 15:45:45)
CREATE PROCEDURE [dbo].[usp_nc_dashboard_trouble_location]  
	@in_vchIsPhysicalYear	VARCHAR(3),		--YES/NO
	@in_vchPhysicalYear		INT = NULL,		--Format : YYYY (ค.ศ.)
	@in_dtStartDate			DATE = NULL,	--Format : YYYY-MM-DD
	@in_dtEndDate			DATE = NULL		--Format : YYYY-MM-DD
AS
BEGIN
	--เนื่องจากของ AJT Physical Year กำหนดเป็น 1 เมษายน - 31 มีนาคม ของปีถัดไป
	IF @in_vchIsPhysicalYear = 'YES'
		BEGIN 
			DECLARE @v_vchStartDate VARCHAR(10),
					@v_vchEndDate	VARCHAR(10)
			
			SET @v_vchStartDate = CONVERT(VARCHAR(4),@in_vchPhysicalYear) + '-04-01'
			SET @v_vchEndDate = CONVERT(VARCHAR(4),(@in_vchPhysicalYear + 1)) + '-03-31'

			SET @in_dtStartDate = CONVERT(DATE, @v_vchStartDate)
			SET @in_dtEndDate	  = CONVERT(DATE, @v_vchEndDate) 
		END
	 ELSE
		BEGIN
			IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NOT NULL
				BEGIN
					SET @in_dtStartDate = @in_dtEndDate
				END
			ELSE IF @in_dtStartDate IS NOT NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END 
			ELSE IF @in_dtStartDate IS NULL AND @in_dtEndDate IS NULL
				BEGIN
					SET @in_dtStartDate = CONVERT(DATE,GETDATE())
					SET @in_dtEndDate = CONVERT(DATE,GETDATE())
				END
		END

	SELECT  COUNT(DISTINCT ncDoc.document_id) AS count_doc
		,ncItem.other 
	FROM t_nc_document ncDoc WITH (NOLOCK)
	INNER JOIN t_nc_document_item ncItem  WITH (NOLOCK) ON ncDoc.document_id = ncItem.document_id
	WHERE (CONVERT(DATE,ncDoc.issue_date) >= CONVERT(DATE,@in_dtStartDate) AND CONVERT(DATE,ncDoc.issue_date) <= CONVERT(DATE,@in_dtEndDate))
	AND ncDoc.progress_status <> 'CANCEL'
	GROUP BY ncItem.other 
END


/*
EXEC usp_nc_dashboard_trouble_location @in_vchIsPhysicalYear = 'YES'	
									  ,@in_vchPhysicalYear	 = 2023		
									  ,@in_dtStartDate		 = NULL	
									  ,@in_dtEndDate		 = NULL

*/
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_job_send_mail (modified 2024-01-24 16:38:04)
CREATE PROCEDURE usp_nc_job_send_mail
AS
BEGIN 
	DECLARE @v_outMailItemID		INT,
			@v_vchMailStatus		INT,

			@v_vchProfileName		NVARCHAR(50) = 'Gmail_NCR_Management',
			@v_vchID				INT = NULL, 
			@v_vchMailRecipients	NVARCHAR(2000),
			@v_vchMailCC			NVARCHAR(2000),
			@v_vchMailSubject		NVARCHAR(2000),
			@v_vchMailTitle			NVARCHAR(MAX),
			@v_vchMailBody1			NVARCHAR(MAX), 
			@v_vchMailBody2 		NVARCHAR(MAX), 
			@v_vchMailDetail		NVARCHAR(MAX)

NEXT_MAIL:
	SET @v_vchID				= NULL
	SET @v_vchMailRecipients	= NULL
	SET @v_vchMailCC			= NULL
	SET @v_vchMailSubject		= NULL
	SET @v_vchMailTitle			= NULL
	SET @v_vchMailBody1			= NULL
	SET @v_vchMailBody2 		= NULL
	SET @v_vchMailDetail		= NULL 
	 
	SELECT TOP 1 @v_vchID		= id	
		  ,@v_vchMailRecipients = email_to
		  ,@v_vchMailCC			= email_cc
		  ,@v_vchMailSubject	= email_subject 
		  ,@v_vchMailTitle		= email_title
		  ,@v_vchMailBody1		= email_body_1
		  ,@v_vchMailBody2		= email_body_2
	FROM t_nc_email_sending_repository WITH (NOLOCK)
	WHERE send_status = 'PENDING'

	IF @v_vchID IS NOT NULL
		BEGIN
			IF ISNULL(@v_vchMailTitle,'') <> ''
				SET @v_vchMailDetail = ISNULL(@v_vchMailDetail,'') + '<b>' + ISNULL(@v_vchMailTitle,'') + '</b> <BR><BR>'
			IF ISNULL(@v_vchMailBody1,'') <> ''
				SET @v_vchMailDetail = ISNULL(@v_vchMailDetail,'') + ISNULL(@v_vchMailBody1,'') + '<BR><BR>'
			IF ISNULL(@v_vchMailBody2,'') <> ''
				SET @v_vchMailDetail = ISNULL(@v_vchMailDetail,'') + ISNULL(@v_vchMailBody2,'') + '<BR><BR>'

			EXEC @v_vchMailStatus = msdb.dbo.sp_send_dbmail @profile_name		= 'Gmail_NCR_Management'
														  , @recipients			= @v_vchMailRecipients
														  , @copy_recipients	= @v_vchMailCC
														  , @subject			= @v_vchMailSubject
														  , @body				= @v_vchMailDetail
														  , @body_format		= 'HTML'
														  , @mailitem_id		= @v_outMailItemID OUTPUT
			
			UPDATE t_nc_email_sending_repository SET 
				send_status		= (CASE WHEN @v_vchMailStatus = 0 THEN 'SUCCESS' ELSE 'ERROR' END)
				,result_message = (CASE WHEN @v_vchMailStatus = 0 THEN 'The procedure executed successfully.'
										WHEN @v_vchMailStatus = 1 THEN 'The mail queued for sending.'
										WHEN @v_vchMailStatus = 2 THEN 'The mail sent.'
										WHEN @v_vchMailStatus = 3 THEN 'The mail was not sent due to an issue.' END)
				,mailitem_id	= @v_outMailItemID
				,send_date		= GETDATE()
			WHERE id = @v_vchID


			IF EXISTS (SELECT TOP 1 id FROM t_nc_email_sending_repository where send_status = 'PENDING')
				BEGIN	
					GOTO NEXT_MAIL
				END
		END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_nonconforming_report (modified 2026-11-02 21:33:19)
CREATE  PROCEDURE [dbo].[usp_nc_nonconforming_report] 
	@in_vchDocumentID	UNIQUEIDENTIFIER	--1DCF8566-FD11-4EA8-88EB-1160C202E126
AS
BEGIN
	--DECLARE  @in_vchDocumentID	UNIQUEIDENTIFIER = '08917F04-D291-4226-B723-38E42AA2EDF2'
	SELECT jdm.document_item_id 
		,jdm.document_item_judgement_id
		,jdm.judgement_name 
		,(CASE WHEN jdm.judgement_name = 'Return to supplier' THEN 1 ELSE 0 END)	AS is_judgement_return
		,(CASE WHEN jdm.judgement_name = 'Destroy' THEN 1 ELSE 0 END)			AS is_judgement_destroy
		,(CASE WHEN jdm.judgement_name = 'Reprocess' THEN 1 ELSE 0 END)				AS is_judgement_reprocess
		,(CASE WHEN jdm.judgement_name = 'General concession' THEN 1 ELSE 0 END)	AS is_judgement_general_concession 
		,jdm.judgement_remark		--For Destroy
		,jdm.quantity			AS judgement_quantity
		,jdm.cost				AS judgement_cost
		,jdm.judgement_reason
	INTO #tJudgement
	FROM t_nc_document_item_judgement jdm
	WHERE document_id = @in_vchDocumentID

 	SELECT tApprove.document_item_id
		,tApprove.approve_by
		,tApprove.approve_date 
		,u.department
		,u.signature  AS approve_signature
	INTO #tApproveByDepartment
	FROM (SELECT approve.document_id 
			,dt.document_item_id
			,dt.approve_by
			,dt.approve_date
			,dt.approve_signature 
			,dt.approval_route_level_id
			,dt.approval_route_level_condition_id
			,ROW_NUMBER() OVER(PARTITION BY approve.document_id, dt.document_item_id, dt.approval_route_level_id,dt.approval_route_level_condition_id ORDER BY dt.approve_date DESC) AS is_max
		  FROM t_nc_document_apporve_detail dt 
		  INNER JOIN t_nc_document_apporve approve ON dt.approve_id = approve.approve_id
		  WHERE approve.document_id = @in_vchDocumentID
		  AND dt.approve_status = 'Approved'
		  AND ISNULL(dt.approve_division,'') = ''
		  AND ISNULL(dt.approve_position,'') = ''
		) tApprove
	LEFT JOIN t_nc_user_department u on tApprove.approve_by = u.user_id
	LEFT JOIN t_nc_approval_route_level_condition routeCon on tApprove.approval_route_level_condition_id = routeCon.approval_route_level_condition_id
	WHERE routeCon.is_approve_department IN ('YES', 'NO')
	AND tApprove.is_max = 1
	
	--SectionMgr TFTC
	SELECT tApprove.document_id
		,tApprove.document_item_id
		,tApprove.approve_by
		,tApprove.approve_date  
		,tApprove.approve_signature  AS approve_signature
	INTO #tApproveTFTC
	FROM (SELECT approve.document_id 
			,dt.document_item_id
			,dt.approve_by
			,dt.approve_date
			,dt.approve_signature 
			,dt.approval_route_level_id
			,dt.approval_route_level_condition_id
			,dt.approve_division
			,dt.approve_position
			,ROW_NUMBER() OVER(PARTITION BY approve.document_id, dt.document_item_id, dt.approval_route_level_id,dt.approval_route_level_condition_id ORDER BY dt.approve_date DESC) AS is_max
		  FROM t_nc_document_apporve_detail dt 
		  INNER JOIN t_nc_document_apporve approve ON dt.approve_id = approve.approve_id
		  WHERE approve.document_id = @in_vchDocumentID
		  AND dt.approve_status = 'Approved' 
		  AND ISNULL(dt.approve_division,'') <> ''
		  AND ISNULL(dt.approve_position,'') like '%Section%'
		) tApprove
 	LEFT JOIN t_nc_approval_route_level_condition routeCon on tApprove.approval_route_level_condition_id = routeCon.approval_route_level_condition_id
	WHERE tApprove.is_max = 1
	and routeCon.condition_code = 'C-002'

	--SectionMgr BU
	SELECT tApprove.document_id
		,tApprove.document_item_id
		,tApprove.approve_by
		,tApprove.approve_date  
		,tApprove.approve_signature  AS approve_signature
	INTO #tApproveBU
	FROM (SELECT approve.document_id 
			,dt.document_item_id
			,dt.approve_by
			,dt.approve_date
			,dt.approve_signature 
			,dt.approval_route_level_id
			,dt.approval_route_level_condition_id
			,dt.approve_division
			,dt.approve_position
			,ROW_NUMBER() OVER(PARTITION BY approve.document_id, dt.document_item_id, dt.approval_route_level_id,dt.approval_route_level_condition_id ORDER BY dt.approve_date DESC) AS is_max
		  FROM t_nc_document_apporve_detail dt 
		  INNER JOIN t_nc_document_apporve approve ON dt.approve_id = approve.approve_id
		  WHERE approve.document_id = @in_vchDocumentID
		  AND dt.approve_status = 'Approved' 
		 AND ISNULL(dt.approve_division,'') <> ''
		 AND ISNULL(dt.approve_position,'') like '%Section%'
		) tApprove
 	LEFT JOIN t_nc_approval_route_level_condition routeCon on tApprove.approval_route_level_condition_id = routeCon.approval_route_level_condition_id
	WHERE tApprove.is_max = 1
	and routeCon.condition_code = 'C-003'

	SELECT tApprove.document_id
		,tApprove.document_item_id
		,tApprove.approve_by
		,tApprove.approve_date
		,tApprove.approve_signature
		,tApprove.approve_by_division
		,tApprove.approve_by_position
		,rLevelDT.mapping_signature_field
	INTO #tApprove
	FROM (SELECT approve.document_id 
			,dt.document_item_id
			,dt.approve_by
			,dt.approve_date
			,dt.approve_signature
			,dt.approve_by_division
			,dt.approve_by_position 
			,dt.approval_route_level_id
			,dt.approval_route_level_detail_id
			,ROW_NUMBER() OVER(PARTITION BY approve.document_id, dt.document_item_id, dt.approval_route_level_id,dt.approval_route_level_detail_id ORDER BY dt.approve_date DESC) AS is_max
		  FROM t_nc_document_apporve_detail dt 
		  INNER JOIN t_nc_document_apporve approve ON dt.approve_id = approve.approve_id
		  WHERE approve.document_id = @in_vchDocumentID
		  AND dt.approve_status = 'Approved' 
		  AND dt.document_item_id IS NULL
		) tApprove
	LEFT JOIN t_nc_approval_route_level rLevel on tApprove.approval_route_level_id = rLevel.approval_route_level_id
	LEFT JOIN t_nc_approval_route_level_detail rLevelDT ON tApprove.approval_route_level_detail_id = rLevelDT.approval_route_level_detail_id
	WHERE ISNULL(rLevelDT.mapping_signature_field,'') <> ''
	AND tApprove.is_max = 1

	SELECT doc.document_id
		,doc.document_number
		,doc.document_status
		,doc.issue_date
		,doc.is_raw_material
		,doc.is_packing_material
		,doc.is_finished_product
		,doc.is_returned_product
		,doc.is_co_product
		,doc.is_other
		,doc.is_expire
		,trb.trouble_id
		,trb.trouble_code
		,trb.trouble_name
		,trb.trouble_description
		,docItem.document_item_id
		,docItem.item_master_id
		,docItem.item_number
		,docItem.item_description
		,docItem.issue_quantity
		,docItem.uom
		,docItem.lot_number
		,docItem.size
		,docItem.supplier_name
		,docItem.receiving_date
		,docItem.production_date
		,docItem.packing_date
		,docItem.mfg_date
		,docItem.returned_by
		,docItem.keeping_place
		,docItem.reference_no
		,docItem.other
		,docItem.detail

		,ISNULL(docItem.is_handle_by_factory,0)					AS is_handle_by_factory
		,docItem.handle_by_factory_remark						AS handle_by_factory_remark
		,tHandle.approve_by										AS handle_by_factory_approve_by
		,tHandle.approve_signature								AS handle_by_factory_approve_signature
		,(CASE WHEN tHandle.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_handle_by_factory_approve_signature
		,tHandle.approve_date									AS handle_by_factory_approve_date 

		--TFTC
		,tSecMgrTFTC.approve_by									AS tftc_section_mgr_approve_by
		,(CASE WHEN tSecMgrTFTC.approve_signature IS NULL THEN 0 ELSE 1 END)	AS is_tftc_section_mgr_approve_signature
		,tSecMgrTFTC.approve_signature							AS tftc_section_mgr_approve_signature
 		,tSecMgrTFTC.approve_date								AS tftc_section_mgr_approve_date 

		,ISNULL(docItem.is_consider_by_technical_unit,0)		AS is_consider_by_technical_unit
		,docItem.consider_by_technical_unit_remark				AS consider_by_technical_unit_remark
		,tTFTC.approve_by										AS consider_by_technical_unit_approve_by
		,(CASE WHEN tTFTC.approve_signature IS NULL THEN 0 ELSE 1 END)	AS is_consider_by_technical_unit_approve_signature
		,tTFTC.approve_signature								AS consider_by_technical_unit_approve_signature
		,tTFTC.approve_date										AS consider_by_technical_unit_approve_date
		
		--BU 
		,tSecMgrBU.approve_by									AS bu_section_mgr_approve_by
		,(CASE WHEN tSecMgrBU.approve_signature IS NULL THEN 0 ELSE 1 END)	AS is_bu_section_mgr_approve_signature
		,tSecMgrBU.approve_signature							AS bu_section_mgr_approve_signature
 		,tSecMgrBU.approve_date									AS bu_section_mgr_approve_date  

		,ISNULL(docItem.is_consider_by_business_unit,0)			AS is_consider_by_business_unit
		,docItem.consider_by_business_unit_remark				AS consider_by_business_unit_remark
		,tBU.approve_by											AS consider_by_business_unit_approve_by
		,(CASE WHEN tBU.approve_signature IS NULL THEN 0 ELSE 1 END)	AS is_consider_by_business_unit_approve_signature
		,tBU.approve_signature									AS consider_by_business_unit_approve_signature
		,tBU.approve_date										AS consider_by_business_unit_approve_date 

		--PART III: CONCLUSION
		,ISNULL(j1.judgement_name,'')							AS return_judgement_name		
		,ISNULL(j1.is_judgement_return,0)						AS is_judgement_return	
		,ISNULL(j1.judgement_quantity,0)						AS return_judgement_quantity	
		,ISNULL(j1.judgement_reason,'')							AS return_judgement_reason	

		,ISNULL(j2.judgement_name,'')							AS destroy_judgement_name		
		,ISNULL(j2.is_judgement_destroy,0)						AS is_judgement_destroy
		,ISNULL(j2.judgement_cost,0)							AS destroy_judgement_cost
		,ISNULL(j2.judgement_quantity,0)						AS destroy_judgement_quantity	
		,ISNULL(j2.judgement_reason,'')							AS destroy_judgement_reason	

		,ISNULL(j3.judgement_name,'')							AS reprocess_judgement_name				
		,ISNULL(j3.is_judgement_reprocess,0)					AS is_judgement_reprocess	
		,ISNULL(j3.judgement_quantity,0)						AS reprocess_judgement_quantity		
		,ISNULL(j3.judgement_reason,'')							AS reprocess_judgement_reason		
		
		,ISNULL(j4.judgement_name,'')							AS general_judgement_name				
		,ISNULL(j4.is_judgement_general_concession,0)			AS is_judgement_general_concession	
		,ISNULL(j4.judgement_quantity,0)						AS general_judgement_quantity		
		,ISNULL(j4.judgement_reason,'')							AS general_judgement_reason

		,ISNULL(docItem.is_internal_judgement,0)				AS is_internal_judgement
		,ISNULL(docItem.is_request_special_concession,0)		AS is_request_special_concession

		,docItem.special_concession_qty							AS special_concession_qty
		,ISNULL(docItem.is_request_special_concession_opt1,0)	AS is_request_special_concession_opt1
		,ISNULL(docItem.is_request_special_concession_opt2,0)	AS is_request_special_concession_opt2
		,ISNULL(docItem.is_request_special_concession_opt3,0)	AS is_request_special_concession_opt3
		,ISNULL(docItem.is_request_special_concession_opt4,0)	AS is_request_special_concession_opt4
		,docItem.request_special_concession_remark				AS request_special_concession_remark

		,tConclusionSV.approve_by								AS conclusion_sv_approve_by
		,tConclusionSV.approve_signature						AS conclusion_sv_approve_signature
		,(CASE WHEN tConclusionSV.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_conclusion_sv_approve_signature
		,tConclusionSV.approve_date								AS conclusion_sv_approve_date

		,tConclusionSecMgr.approve_by							AS conclusion_mgr_approve_by
		,tConclusionSecMgr.approve_signature					AS conclusion_mgr_approve_signature
		,(CASE WHEN tConclusionSecMgr.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_conclusion_mgr_approve_signature
		,tConclusionSecMgr.approve_date							AS conclusion_mgr_approve_date


		,tConclusionQmr.approve_by								AS conclusion_qmr_approve_by
		,tConclusionQmr.approve_signature						AS conclusion_qmr_approve_signature
		,(CASE WHEN tConclusionQmr.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_conclusion_qmr_approve_signature
		,tConclusionQmr.approve_date							AS conclusion_qmr_approve_date

		,tConclusionDFM.approve_by								AS conclusion_dfm_approve_by
		,tConclusionDFM.approve_signature						AS conclusion_dfm_approve_signature
		,(CASE WHEN tConclusionDFM.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_conclusion_dfm_approve_signature
		,tConclusionDFM.approve_date							AS conclusion_dfm_approve_date

		,tConclusionFM.approve_by 								AS conclusion_top_management_by
		,tConclusionFM.approve_signature 						AS conclusion_top_management_signature
		,(CASE WHEN tConclusionFM.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_conclusion_top_management_signature
		,tConclusionFM.approve_date								AS conclusion_top_management_date
		
		,tNCQmr.approve_by										AS nc_qmr_approve_by
		,tNCQmr.approve_signature								AS nc_qmr_approve_signature
		,(CASE WHEN tNCQmr.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_nc_qmr_approve_signature
		,tNCQmr.approve_date									AS nc_qmr_approve_date
		,docItem.create_date
	FROM t_nc_document doc
	LEFT JOIN t_nc_trouble trb ON doc.trouble_id = trb.trouble_id
	LEFT JOIN t_nc_document_item docItem ON doc.document_id = docItem.document_id
	LEFT JOIN (SELECT document_item_id
				, judgement_name
				, is_judgement_return
				, judgement_quantity
				, judgement_reason
			   FROM #tJudgement
			   WHERE is_judgement_return = 1) j1 ON docItem.document_item_id = j1.document_item_id
	LEFT JOIN (SELECT document_item_id
				, judgement_name
				, is_judgement_destroy
				, judgement_quantity
				, judgement_cost
				, judgement_reason
			   FROM #tJudgement
			   WHERE is_judgement_destroy = 1) j2 ON docItem.document_item_id = j2.document_item_id
	LEFT JOIN (SELECT document_item_id
				, judgement_name
				, is_judgement_reprocess
				, judgement_quantity
				, judgement_reason
			   FROM #tJudgement
			   WHERE is_judgement_reprocess = 1) j3 ON docItem.document_item_id = j3.document_item_id
	LEFT JOIN (SELECT document_item_id
				, judgement_name
				, is_judgement_general_concession
				, judgement_quantity
				, judgement_reason
			   FROM #tJudgement
			   WHERE is_judgement_general_concession = 1) j4 ON docItem.document_item_id = j4.document_item_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature 
			   FROM #tApproveTFTC
			  ) tSecMgrTFTC ON tSecMgrTFTC.document_item_id = docItem.document_item_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,department
			   FROM #tApproveByDepartment
			  ) tTFTC ON tTFTC.document_item_id = docItem.document_item_id 
					  AND tTFTC.department = docItem.consider_by_technical_unit_assign_to_department
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature 
			   FROM #tApproveBU
			  ) tSecMgrBU ON tSecMgrBU.document_item_id = docItem.document_item_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,department
			   FROM #tApproveByDepartment
			  ) tBU ON tBU.document_item_id = docItem.document_item_id 
						AND tBU.department = docItem.consider_by_business_unit_assign_to_department
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'Handle_by_Factory'
			   ) tHandle ON tHandle.document_id = doc.document_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'CONCLUSION_Supervisor'
			   ) tConclusionSV ON tConclusionSV.document_id = doc.document_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'CONCLUSION_SectionManager'
			   ) tConclusionSecMgr ON tConclusionSecMgr.document_id = doc.document_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'CONCLUSION_QMR'
			   ) tConclusionQmr ON tConclusionQmr.document_id = doc.document_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'CONCLUSION_FM'
			   ) tConclusionFM ON tConclusionFM.document_id = doc.document_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'CONCLUSION_DFM'
			   ) tConclusionDFM ON tConclusionDFM.document_id = doc.document_id
	LEFT JOIN (SELECT approve_by
					,approve_date
					,document_item_id
					,approve_signature
					,document_id
			   FROM #tApprove
			   WHERE mapping_signature_field = 'NC VERIFICATION_QMR'
			   ) tNCQmr ON tNCQmr.document_id = doc.document_id
	WHERE doc.document_id = @in_vchDocumentID
	ORDER BY docItem.create_date, docItem.rowversion

	drop table #tJudgement
	drop table #tApprove
	drop table #tApproveByDepartment
	 
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_nonconforming_report_sub_conclusion_sec (modified 2024-01-24 16:38:00)
CREATE PROCEDURE [dbo].[usp_nc_nonconforming_report_sub_conclusion_sec] 
	@in_vchDocumentID				UNIQUEIDENTIFIER,
	@in_vchDocumentItemID			UNIQUEIDENTIFIER
AS
BEGIN
	SELECT document_id
		,document_item_id 
		,nc_building
		,is_approve_signature
		,judgement_approve_by 
		,judgement_approve_signature 
		,judgement_approve_date
	FROM (SELECT jdm.document_id
			,jdm.document_item_id 
			,jdmBuilding.nc_building
			,(CASE WHEN jdmApprove.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_approve_signature
 			,jdmApprove.approve_by			AS judgement_approve_by 
			,jdmApprove.approve_signature	AS judgement_approve_signature 
			,jdmApprove.approve_date		AS judgement_approve_date 
			,ROW_NUMBER() OVER(PARTITION BY jdm.document_id,jdm.document_item_id,jdmBuilding.nc_building ORDER BY jdmApprove.approve_date DESC) AS is_last_approve
		FROM t_nc_document_item_judgement jdm
		LEFT JOIN t_nc_document_item_judgement_building jdmBuilding ON jdm.document_item_judgement_id = jdmBuilding.document_item_judgement_id
		LEFT JOIN t_nc_document_item_judgement_building_approve jdmApprove ON jdmBuilding.document_item_judgement_building_id = jdmApprove.document_item_judgement_building_id
		WHERE jdm.document_id = @in_vchDocumentID
		AND jdm.document_item_id = @in_vchDocumentItemID
		AND jdmApprove.approve_part_type = 'CONCLUSION'
		AND jdmApprove.approve_position like '%Section%'
		) t
	WHERE is_last_approve = 1
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_nonconforming_report_sub_conclusion_sv (modified 2024-01-24 16:37:58)
CREATE PROCEDURE [dbo].[usp_nc_nonconforming_report_sub_conclusion_sv] 
	@in_vchDocumentID				UNIQUEIDENTIFIER,
	@in_vchDocumentItemID			UNIQUEIDENTIFIER
AS
BEGIN
	SELECT document_id
		,document_item_id 
		,nc_building
		,is_approve_signature
		,judgement_approve_by 
		,judgement_approve_signature 
		,judgement_approve_date
	FROM (SELECT jdm.document_id
			   ,jdm.document_item_id 
			   ,jdmBuilding.nc_building
			   ,(CASE WHEN jdmApprove.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_approve_signature
 			   ,jdmApprove.approve_by			AS judgement_approve_by 
			   ,jdmApprove.approve_signature	AS judgement_approve_signature 
			   ,jdmApprove.approve_date		AS judgement_approve_date
			   ,ROW_NUMBER() OVER(PARTITION BY jdm.document_id,jdm.document_item_id,jdmBuilding.nc_building ORDER BY jdmApprove.approve_date DESC) AS is_last_approve
		  FROM t_nc_document_item_judgement jdm
		  LEFT JOIN t_nc_document_item_judgement_building jdmBuilding ON jdm.document_item_judgement_id = jdmBuilding.document_item_judgement_id
		  INNER JOIN t_nc_document_item_judgement_building_approve jdmApprove ON jdmBuilding.document_item_judgement_building_id = jdmApprove.document_item_judgement_building_id
		  WHERE jdm.document_id = @in_vchDocumentID
		  AND jdm.document_item_id = @in_vchDocumentItemID
		  AND jdmApprove.approve_part_type = 'CONCLUSION'
		  AND jdmApprove.approve_position like '%Supervisor%'
		) t
		WHERE is_last_approve = 1
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_nonconforming_report_sub_nc (modified 2024-01-30 16:41:26)
CREATE PROCEDURE [dbo].[usp_nc_nonconforming_report_sub_nc] 
	@in_vchDocumentID		UNIQUEIDENTIFIER,
	@in_vchDocumentItemID	UNIQUEIDENTIFIER
AS
BEGIN
	DECLARE @v_vchUOM	NVARCHAR(50) = ''
	SELECT TOP 1 @v_vchUOM = uom FROM t_nc_document_item 
	WHERE document_item_id = @in_vchDocumentItemID

	SELECT tCon.condition_name
		,jdmBuilding.nc_building
		,jdmBuilding.quantity 
		,@v_vchUOM AS uom
		,jdmBuilding.start_date
		,jdmBuilding.finish_date
		,jdmBuilding.judgement_reason 
		,(CASE WHEN tCon.condition_name = 'Return to supplier' THEN 1
			  WHEN tCon.condition_name = 'Destroy' THEN 2
			  WHEN tCon.condition_name = 'Reprocess' THEN 3
			  WHEN tCon.condition_name = 'Special concession' THEN 4
			  ELSE 5 END) AS condition_seq
	FROM (SELECT DISTINCT condition_name 
		  FROM t_nc_condition
		  WHERE condition_name in ('Return to supplier','Destroy','Reprocess','Special concession')
		  ) tCon
	LEFT JOIN (SELECT document_id
					, document_item_id
					, document_item_judgement_id
					, judgement_name
				FROM t_nc_document_item_judgement
				WHERE document_id = @in_vchDocumentID 
				AND document_item_id = @in_vchDocumentItemID
			    ) jdm ON tCon.condition_name = jdm.judgement_name
	LEFT JOIN t_nc_document_item_judgement_building jdmBuilding ON jdm.document_item_judgement_id = jdmBuilding.document_item_judgement_id
	 
 	ORDER BY jdm.document_id,jdm.document_item_id
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_nc_nonconforming_report_sub_nc_approve (modified 2024-01-24 16:37:52)
CREATE PROCEDURE [dbo].[usp_nc_nonconforming_report_sub_nc_approve] 
	@in_vchDocumentID		UNIQUEIDENTIFIER,
	@in_vchDocumentItemID	UNIQUEIDENTIFIER 
AS
BEGIN
	 
	SELECT tApprove.document_id
		,tApprove.document_item_id
		,tApprove.approve_by
		,tApprove.approve_date
		,tApprove.approve_signature
	INTO #tApprove
	FROM (SELECT approve.document_id 
			,dt.document_item_id
			,dt.approve_by
			,dt.approve_date
			,dt.approve_signature
			,dt.approve_by_division
			,dt.approve_by_position 
			,dt.approval_route_level_id
			,dt.approval_route_level_detail_id
			,ROW_NUMBER() OVER(PARTITION BY approve.document_id, dt.document_item_id, dt.approval_route_level_id,dt.approval_route_level_detail_id ORDER BY dt.approve_date DESC) AS is_max
		  FROM t_nc_document_apporve_detail dt 
		  INNER JOIN t_nc_document_apporve approve ON dt.approve_id = approve.approve_id
		  WHERE approve.document_id = @in_vchDocumentID
		  AND dt.approve_status = 'Approved' 
		  AND dt.document_item_id IS NULL
		) tApprove
	LEFT JOIN t_nc_approval_route_level rLevel on tApprove.approval_route_level_id = rLevel.approval_route_level_id
	LEFT JOIN t_nc_approval_route_level_detail rLevelDT ON tApprove.approval_route_level_detail_id = rLevelDT.approval_route_level_detail_id
	WHERE ISNULL(rLevelDT.mapping_signature_field,'') = 'NC VERIFICATION_QMR'
	AND tApprove.is_max = 1 


	SELECT document_id
		,document_item_id 
		,nc_building
		,is_approve_signature
		,judgement_approve_by 
		,judgement_approve_signature 
		,judgement_approve_date
		,is_nc_qmr_approve_signature
		,nc_qmr_approve_by
		,nc_qmr_approve_signature
		,nc_qmr_approve_date
	FROM (SELECT jdm.document_id
				,jdm.document_item_id 
				,jdmBuilding.nc_building
				,(CASE WHEN jdmApprove.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_approve_signature
 				,jdmApprove.approve_by			AS judgement_approve_by 
				,jdmApprove.approve_signature	AS judgement_approve_signature 
				,jdmApprove.approve_date		AS judgement_approve_date
				,ROW_NUMBER() OVER(PARTITION BY jdm.document_id,jdm.document_item_id,jdmBuilding.nc_building ORDER BY jdmApprove.approve_date DESC) AS is_last_approve

				,(CASE WHEN tNCQmr.approve_signature IS NULL THEN 0 ELSE 1 END) AS is_nc_qmr_approve_signature
				,tNCQmr.approve_by				AS nc_qmr_approve_by
				,tNCQmr.approve_signature		AS nc_qmr_approve_signature
				,tNCQmr.approve_date			AS nc_qmr_approve_date
			FROM t_nc_document_item_judgement jdm
			LEFT JOIN t_nc_document_item_judgement_building jdmBuilding ON jdm.document_item_judgement_id = jdmBuilding.document_item_judgement_id
			LEFT JOIN t_nc_document_item_judgement_building_approve jdmApprove ON jdmBuilding.document_item_judgement_building_id = jdmApprove.document_item_judgement_building_id
			LEFT JOIN (SELECT approve_by
							,approve_date
							,document_item_id
							,approve_signature
							,document_id
					   FROM #tApprove
					   ) tNCQmr ON tNCQmr.document_id = jdm.document_id
			WHERE jdm.document_id = @in_vchDocumentID
			AND jdm.document_item_id = @in_vchDocumentItemID
			AND jdmApprove.approve_part_type = 'NC VERIFICATION' 
			AND jdmApprove.approve_position like '%Section%'
		) t
		WHERE is_last_approve = 1
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_ocr_callback_remap (modified 2026-11-17 13:48:48)
-- Ports the matching/interface logic from OcrCallbackInterfaceService (C#) into a
-- stored procedure so WMS_NEW (Web) and LIMS_AJT_NK_CallbackWorker (Worker) can
-- remap an OCR callback directly against the shared DB, without an HTTP call
-- into LIMS_AJT_NK_API. The API's POST /api/call_back still calls this same
-- procedure, then (only there) performs filesystem document storage, which SQL
-- Server cannot do.
--
-- Behavior mirrors OcrCallbackInterfaceService.ProcessAsync 1:1, except document
-- fields (document_status/document_id/document_path) are never populated here;
-- the API fills those in and rewrites interface_summary_json after this proc
-- returns, exactly as it did when the matching ran in C#.
CREATE   PROCEDURE [dbo].[usp_ocr_callback_remap]
    @callback_id UNIQUEIDENTIFIER,
    @force_reprocess BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @started_tran BIT = 0;
    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @started_tran = 1;
    END

    BEGIN TRY
        DECLARE @existing_status VARCHAR(25);
        DECLARE @existing_summary NVARCHAR(MAX);

        SELECT
            @existing_status = [interface_status],
            @existing_summary = [interface_summary_json]
        FROM [dbo].[t_interface_lims_ocr_callback] WITH (UPDLOCK, HOLDLOCK)
        WHERE [callback_id] = @callback_id;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('OCR callback was not found.', 16, 1);
        END

        -- Replay: same short-circuit as IsTerminal(...) && summary present in C#.
        IF @force_reprocess = 0
            AND @existing_status IN ('completed', 'partial', 'not_matched')
            AND @existing_summary IS NOT NULL
            AND LEN(@existing_summary) > 0
        BEGIN
            IF @started_tran = 1 COMMIT TRANSACTION;

            SELECT @existing_summary AS summary_json, CAST(1 AS BIT) AS is_replay;
            RETURN;
        END

        DECLARE @pages TABLE
        (
            page_id INT PRIMARY KEY,
            result_id UNIQUEIDENTIFIER NOT NULL,
            receipt_detail_id UNIQUEIDENTIFIER NULL,
            status VARCHAR(20) NOT NULL,
            reason VARCHAR(50) NULL,
            updated_item_count INT NOT NULL DEFAULT 0,
            skipped_item_count INT NOT NULL DEFAULT 0,
            already_processed_item_count INT NOT NULL DEFAULT 0
        );

        DECLARE @items TABLE
        (
            page_id INT NOT NULL,
            seq INT NOT NULL,
            parameter_name NVARCHAR(255) NOT NULL,
            status VARCHAR(20) NOT NULL,
            reason VARCHAR(50) NULL
        );

        DECLARE @has_eligible BIT = 0;
        IF EXISTS
        (
            SELECT 1
            FROM [dbo].[t_interface_lims_ocr_result]
            WHERE [callback_id] = @callback_id
              AND LTRIM(RTRIM([tracking_status])) = 'ReadyToCheck'
        )
            SET @has_eligible = 1;

        -- Pages that are not ReadyToCheck are ignored, same as IsReadyToCheck(...) in C#.
        INSERT INTO @pages (page_id, result_id, status, reason)
        SELECT [page_id], [result_id], 'ignored', 'tracking_status_not_ready'
        FROM [dbo].[t_interface_lims_ocr_result]
        WHERE [callback_id] = @callback_id
          AND LTRIM(RTRIM([tracking_status])) <> 'ReadyToCheck';

        DECLARE @result_id UNIQUEIDENTIFIER;
        DECLARE @page_id INT;
        DECLARE @product_name NVARCHAR(255);
        DECLARE @supplier_name NVARCHAR(255);
        DECLARE @internal_lot NVARCHAR(50);
        DECLARE @mfg_date DATE;

        DECLARE result_cursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT [result_id], [page_id], [product_name], [supplier_name], [internal_lot], [mfg_date]
            FROM [dbo].[t_interface_lims_ocr_result]
            WHERE [callback_id] = @callback_id
              AND LTRIM(RTRIM([tracking_status])) = 'ReadyToCheck'
            ORDER BY [page_id];

        OPEN result_cursor;
        FETCH NEXT FROM result_cursor INTO @result_id, @page_id, @product_name, @supplier_name, @internal_lot, @mfg_date;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            DECLARE @match_error VARCHAR(50) = NULL;
            DECLARE @receipt_detail_id UNIQUEIDENTIFIER = NULL;
            DECLARE @page_fail_reason VARCHAR(50) = NULL;

            IF @product_name IS NULL OR LTRIM(RTRIM(@product_name)) = ''
                SET @match_error = 'product_name_missing';
            ELSE IF @supplier_name IS NULL OR LTRIM(RTRIM(@supplier_name)) = ''
                SET @match_error = 'supplier_name_missing';
            ELSE IF @internal_lot IS NULL OR LTRIM(RTRIM(@internal_lot)) = ''
                SET @match_error = 'internal_lot_missing';
            ELSE IF @mfg_date IS NULL
                SET @match_error = 'mfg_date_missing';

            IF @match_error IS NOT NULL
            BEGIN
                INSERT INTO @pages (page_id, result_id, status, reason)
                VALUES (@page_id, @result_id, 'not_matched', @match_error);

                INSERT INTO @items (page_id, seq, parameter_name, status, reason)
                SELECT @page_id, [seq], [parameter_name], 'skipped', @match_error
                FROM [dbo].[t_interface_lims_ocr_result_item]
                WHERE [result_id] = @result_id;

                UPDATE @pages
                SET skipped_item_count = (SELECT COUNT(*) FROM @items WHERE page_id = @page_id)
                WHERE page_id = @page_id;

                UPDATE [dbo].[t_interface_lims_ocr_result]
                SET [is_interface] = 0
                WHERE [result_id] = @result_id;
            END
            ELSE
            BEGIN
                DECLARE @trimmed_product NVARCHAR(255) = LTRIM(RTRIM(@product_name));
                DECLARE @trimmed_supplier NVARCHAR(255) = LTRIM(RTRIM(@supplier_name));
                DECLARE @trimmed_lot NVARCHAR(50) = LTRIM(RTRIM(@internal_lot));
                DECLARE @inbound_count INT;

                SELECT @inbound_count = COUNT(*)
                FROM
                (
                    SELECT TOP (2) [receipt_detail_id]
                    FROM [dbo].[t_lims_inbound_receive]
                    WHERE [item_rm_name] IS NOT NULL
                      AND [supplier_name] IS NOT NULL
                      AND [lot_number] IS NOT NULL
                      AND LTRIM(RTRIM([item_rm_name])) = @trimmed_product
                      AND LTRIM(RTRIM([supplier_name])) = @trimmed_supplier
                      AND LTRIM(RTRIM([lot_number])) = @trimmed_lot
                      AND [mfg_date] = @mfg_date
                ) AS candidates;

                IF @inbound_count = 0
                    SET @page_fail_reason = 'inbound_not_found';
                ELSE IF @inbound_count > 1
                    SET @page_fail_reason = 'inbound_ambiguous';
                ELSE
                BEGIN
                    SELECT TOP (1) @receipt_detail_id = [receipt_detail_id]
                    FROM [dbo].[t_lims_inbound_receive]
                    WHERE [item_rm_name] IS NOT NULL
                      AND [supplier_name] IS NOT NULL
                      AND [lot_number] IS NOT NULL
                      AND LTRIM(RTRIM([item_rm_name])) = @trimmed_product
                      AND LTRIM(RTRIM([supplier_name])) = @trimmed_supplier
                      AND LTRIM(RTRIM([lot_number])) = @trimmed_lot
                      AND [mfg_date] = @mfg_date;

                    DECLARE @scan_count INT;
                    SELECT @scan_count = COUNT(*)
                    FROM
                    (
                        SELECT TOP (2) [qaqc_scan_id]
                        FROM [dbo].[t_lims_qaqc_scan]
                        WHERE [receipt_detail_id] = @receipt_detail_id
                    ) AS scans;

                    -- Mirror QAQCPostFileToServer.ashx.cs: when a COA document is
                    -- attached for a receipt with no QAQC scan yet, it creates one
                    -- from the inbound receive + the active t_wms_item_rm row for
                    -- that item/supplier. Remapping should be able to do the same,
                    -- instead of failing with qaqc_scan_not_found, so a callback
                    -- that arrives before any manual attachment can still match.
                    IF @scan_count = 0
                    BEGIN
                        DECLARE @rm_found BIT = 0;
                        DECLARE @new_scan_item_rm_code VARCHAR(50) = NULL;
                        DECLARE @new_scan_item_rm_name VARCHAR(50) = NULL;
                        DECLARE @inbound_item_master_id UNIQUEIDENTIFIER;
                        DECLARE @inbound_supplier_id UNIQUEIDENTIFIER;
                        DECLARE @inbound_item_number VARCHAR(50);
                        DECLARE @inbound_lot_number VARCHAR(50);
                        DECLARE @inbound_expiry_date VARCHAR(8);
                        DECLARE @inbound_scan_mfg_date DATE;

                        SELECT
                            @inbound_item_master_id = [item_master_id],
                            @inbound_supplier_id = [supplier_id],
                            @inbound_item_number = [item_number],
                            @inbound_lot_number = [lot_number],
                            @inbound_expiry_date = [expiry_date],
                            @inbound_scan_mfg_date = [mfg_date]
                        FROM [dbo].[t_lims_inbound_receive]
                        WHERE [receipt_detail_id] = @receipt_detail_id;

                        SELECT TOP (1)
                            @new_scan_item_rm_code = [item_rm_code],
                            @new_scan_item_rm_name = [item_rm_name],
                            @rm_found = 1
                        FROM [dbo].[t_wms_item_rm]
                        WHERE [item_master_id] = @inbound_item_master_id
                          AND [supplier_id] = @inbound_supplier_id
                          AND [is_active] = 'YES';

                        IF @rm_found = 1
                        BEGIN
                            INSERT INTO [dbo].[t_lims_qaqc_scan]
                                ([qaqc_scan_id], [receipt_detail_id], [item_number], [item_rm_code], [item_rm_name], [lot_number], [expiry_date], [mfg_date])
                            VALUES
                                (NEWID(), @receipt_detail_id, @inbound_item_number, @new_scan_item_rm_code, @new_scan_item_rm_name, @inbound_lot_number, @inbound_expiry_date, @inbound_scan_mfg_date);

                            SET @scan_count = 1;
                        END
                    END

                    IF @scan_count = 0
                        SET @page_fail_reason = 'qaqc_scan_not_found';
                    ELSE IF @scan_count > 1
                        SET @page_fail_reason = 'qaqc_scan_ambiguous';
                END

                IF @page_fail_reason IS NOT NULL
                BEGIN
                    INSERT INTO @pages (page_id, result_id, receipt_detail_id, status, reason)
                    VALUES (@page_id, @result_id, @receipt_detail_id, 'not_matched', @page_fail_reason);

                    INSERT INTO @items (page_id, seq, parameter_name, status, reason)
                    SELECT @page_id, [seq], [parameter_name], 'skipped', @page_fail_reason
                    FROM [dbo].[t_interface_lims_ocr_result_item]
                    WHERE [result_id] = @result_id;

                    UPDATE @pages
                    SET skipped_item_count = (SELECT COUNT(*) FROM @items WHERE page_id = @page_id)
                    WHERE page_id = @page_id;

                    UPDATE [dbo].[t_interface_lims_ocr_result]
                    SET [is_interface] = 0
                    WHERE [result_id] = @result_id;
                END
                ELSE
                BEGIN
                    DECLARE @item_total INT;
                    SELECT @item_total = COUNT(*)
                    FROM [dbo].[t_interface_lims_ocr_result_item]
                    WHERE [result_id] = @result_id;

                    IF @item_total = 0
                    BEGIN
                        INSERT INTO @pages (page_id, result_id, receipt_detail_id, status, reason)
                        VALUES (@page_id, @result_id, @receipt_detail_id, 'not_matched', 'parameter_items_missing');

                        UPDATE [dbo].[t_interface_lims_ocr_result]
                        SET [is_interface] = 0
                        WHERE [result_id] = @result_id;
                    END
                    ELSE
                    BEGIN
                        INSERT INTO @pages (page_id, result_id, receipt_detail_id, status, reason)
                        VALUES (@page_id, @result_id, @receipt_detail_id, 'pending', NULL);

                        DECLARE @item_id UNIQUEIDENTIFIER;
                        DECLARE @seq INT;
                        DECLARE @parameter_name NVARCHAR(255);
                        DECLARE @result_value NVARCHAR(255);
                        DECLARE @item_is_interface BIT;

                        DECLARE item_cursor CURSOR LOCAL FAST_FORWARD FOR
                            SELECT [item_id], [seq], [parameter_name], [result], [is_interface]
                            FROM [dbo].[t_interface_lims_ocr_result_item]
                            WHERE [result_id] = @result_id
                            ORDER BY [seq];

                        OPEN item_cursor;
                        FETCH NEXT FROM item_cursor INTO @item_id, @seq, @parameter_name, @result_value, @item_is_interface;

                        WHILE @@FETCH_STATUS = 0
                        BEGIN
                            DECLARE @item_status VARCHAR(20) = 'skipped';
                            DECLARE @item_reason VARCHAR(50) = NULL;

                            IF @item_is_interface = 1
                                OR EXISTS (SELECT 1 FROM [dbo].[t_lims_qaqc_coa_parameter_transaction] WHERE [tran_id] = @item_id)
                            BEGIN
                                SET @item_status = 'already_processed';

                                UPDATE [dbo].[t_interface_lims_ocr_result_item]
                                SET [is_interface] = 1
                                WHERE [item_id] = @item_id;
                            END
                            ELSE IF @result_value IS NULL OR LTRIM(RTRIM(@result_value)) = ''
                            BEGIN
                                SET @item_reason = 'result_missing';
                            END
                            ELSE
                            BEGIN
                                DECLARE @normalized_result NVARCHAR(255) = LTRIM(RTRIM(@result_value));

                                IF LEN(@normalized_result) > 50
                                BEGIN
                                    SET @item_reason = 'result_too_long';
                                END
                                ELSE
                                BEGIN
                                    DECLARE @normalized_param NVARCHAR(255) = LTRIM(RTRIM(@parameter_name));
                                    DECLARE @mapping_count INT;

                                    SELECT @mapping_count = COUNT(*)
                                    FROM
                                    (
                                        SELECT TOP (2) [coa_mapping_parameter_id]
                                        FROM [dbo].[t_lims_coa_parameter_mapping]
                                        WHERE LTRIM(RTRIM([is_active])) = 'YES'
                                          AND [ocr_parameter_name] IS NOT NULL
                                          AND [coa_parameter_name] IS NOT NULL
                                          AND LTRIM(RTRIM([ocr_parameter_name])) = @normalized_param
                                    ) AS mappings;

                                    IF @mapping_count = 0
                                        SET @item_reason = 'mapping_not_found';
                                    ELSE IF @mapping_count > 1
                                        SET @item_reason = 'mapping_ambiguous';
                                    ELSE
                                    BEGIN
                                        DECLARE @coa_parameter_name NVARCHAR(100);
                                        SELECT TOP (1) @coa_parameter_name = LTRIM(RTRIM([coa_parameter_name]))
                                        FROM [dbo].[t_lims_coa_parameter_mapping]
                                        WHERE LTRIM(RTRIM([is_active])) = 'YES'
                                          AND [ocr_parameter_name] IS NOT NULL
                                          AND [coa_parameter_name] IS NOT NULL
                                          AND LTRIM(RTRIM([ocr_parameter_name])) = @normalized_param;

                                        DECLARE @coa_parameter_count INT;
                                        SELECT @coa_parameter_count = COUNT(*)
                                        FROM
                                        (
                                            SELECT TOP (2) [coa_parameter_id]
                                            FROM [dbo].[t_lims_coa_parameter]
                                            WHERE LTRIM(RTRIM([is_active])) = 'YES'
                                              AND [coa_parameter_name] IS NOT NULL
                                              AND LTRIM(RTRIM([coa_parameter_name])) = @coa_parameter_name
                                        ) AS coa_parameters;

                                        IF @coa_parameter_count = 0
                                            SET @item_reason = 'coa_parameter_not_found';
                                        ELSE IF @coa_parameter_count > 1
                                            SET @item_reason = 'coa_parameter_ambiguous';
                                        ELSE
                                        BEGIN
                                            DECLARE @coa_parameter_id UNIQUEIDENTIFIER;
                                            SELECT TOP (1) @coa_parameter_id = [coa_parameter_id]
                                            FROM [dbo].[t_lims_coa_parameter]
                                            WHERE LTRIM(RTRIM([is_active])) = 'YES'
                                              AND [coa_parameter_name] IS NOT NULL
                                              AND LTRIM(RTRIM([coa_parameter_name])) = @coa_parameter_name;

                                            DECLARE @target_count INT;
                                            SELECT @target_count = COUNT(*)
                                            FROM
                                            (
                                                SELECT TOP (2) manage.[manage_coa_parameter_id]
                                                FROM [dbo].[t_lims_manage_coa_parameter] AS manage
                                                INNER JOIN [dbo].[t_lims_qaqc_coa_parameter_test] AS test
                                                    ON manage.[manage_coa_parameter_id] = test.[manage_coa_parameter_id]
                                                WHERE manage.[coa_parameter_id] = @coa_parameter_id
                                                  AND LTRIM(RTRIM(manage.[is_active])) = 'YES'
                                                  AND test.[receipt_detail_id] = @receipt_detail_id
                                            ) AS targets;

                                            IF @target_count = 0
                                                SET @item_reason = 'parameter_test_not_found';
                                            ELSE IF @target_count > 1
                                                SET @item_reason = 'parameter_test_ambiguous';
                                            ELSE
                                            BEGIN
                                                DECLARE @manage_coa_parameter_id UNIQUEIDENTIFIER;
                                                DECLARE @coa_parameter_test_id UNIQUEIDENTIFIER;
                                                DECLARE @result_between NVARCHAR(50);

                                                SELECT TOP (1)
                                                    @manage_coa_parameter_id = manage.[manage_coa_parameter_id],
                                                    @coa_parameter_test_id = test.[coa_parameter_test_id],
                                                    @result_between = test.[result_between]
                                                FROM [dbo].[t_lims_manage_coa_parameter] AS manage
                                                INNER JOIN [dbo].[t_lims_qaqc_coa_parameter_test] AS test
                                                    ON manage.[manage_coa_parameter_id] = test.[manage_coa_parameter_id]
                                                WHERE manage.[coa_parameter_id] = @coa_parameter_id
                                                  AND LTRIM(RTRIM(manage.[is_active])) = 'YES'
                                                  AND test.[receipt_detail_id] = @receipt_detail_id;

                                                DECLARE @inbound_receive_date DATE;
                                                DECLARE @inbound_uom_id UNIQUEIDENTIFIER;
                                                SELECT
                                                    @inbound_receive_date = [receive_date],
                                                    @inbound_uom_id = [uom_id]
                                                FROM [dbo].[t_lims_inbound_receive]
                                                WHERE [receipt_detail_id] = @receipt_detail_id;

                                                UPDATE [dbo].[t_lims_qaqc_coa_parameter_test]
                                                SET [result] = @normalized_result,
                                                    [update_by] = 'api',
                                                    [update_date] = GETDATE()
                                                WHERE [coa_parameter_test_id] = @coa_parameter_test_id;

                                                INSERT INTO [dbo].[t_lims_qaqc_coa_parameter_transaction]
                                                (
                                                    [tran_id], [log_type], [receipt_detail_id], [manage_coa_parameter_id],
                                                    [result], [result_between], [receive_date], [uom_id],
                                                    [transation_by], [transaction_date]
                                                )
                                                VALUES
                                                (
                                                    @item_id, 'OCR Callback', @receipt_detail_id, @manage_coa_parameter_id,
                                                    @normalized_result, @result_between, @inbound_receive_date, @inbound_uom_id,
                                                    'api', GETDATE()
                                                );

                                                UPDATE [dbo].[t_interface_lims_ocr_result_item]
                                                SET [is_interface] = 1
                                                WHERE [item_id] = @item_id;

                                                SET @item_status = 'updated';
                                            END
                                        END
                                    END
                                END
                            END

                            INSERT INTO @items (page_id, seq, parameter_name, status, reason)
                            VALUES (@page_id, @seq, @parameter_name, @item_status, @item_reason);

                            FETCH NEXT FROM item_cursor INTO @item_id, @seq, @parameter_name, @result_value, @item_is_interface;
                        END

                        CLOSE item_cursor;
                        DEALLOCATE item_cursor;

                        UPDATE @pages
                        SET updated_item_count = (SELECT COUNT(*) FROM @items WHERE page_id = @page_id AND status = 'updated'),
                            skipped_item_count = (SELECT COUNT(*) FROM @items WHERE page_id = @page_id AND status = 'skipped'),
                            already_processed_item_count = (SELECT COUNT(*) FROM @items WHERE page_id = @page_id AND status = 'already_processed')
                        WHERE page_id = @page_id;

                        DECLARE @processed_count INT;
                        DECLARE @page_skipped_count INT;
                        SELECT
                            @processed_count = updated_item_count + already_processed_item_count,
                            @page_skipped_count = skipped_item_count
                        FROM @pages
                        WHERE page_id = @page_id;

                        UPDATE @pages
                        SET status = CASE
                                WHEN @processed_count > 0 AND @page_skipped_count = 0 THEN 'completed'
                                WHEN @processed_count = 0 THEN 'not_matched'
                                ELSE 'partial'
                            END
                        WHERE page_id = @page_id;

                        UPDATE [dbo].[t_interface_lims_ocr_result]
                        SET [is_interface] = CASE WHEN @processed_count > 0 AND @page_skipped_count = 0 THEN 1 ELSE 0 END
                        WHERE [result_id] = @result_id;
                    END
                END
            END

            FETCH NEXT FROM result_cursor INTO @result_id, @page_id, @product_name, @supplier_name, @internal_lot, @mfg_date;
        END

        CLOSE result_cursor;
        DEALLOCATE result_cursor;

        DECLARE @updated_total INT, @skipped_total INT, @already_total INT;
        SELECT
            @updated_total = SUM(updated_item_count),
            @skipped_total = SUM(skipped_item_count),
            @already_total = SUM(already_processed_item_count)
        FROM @pages;

        DECLARE @all_non_ignored_completed BIT = 1;
        IF EXISTS (SELECT 1 FROM @pages WHERE status <> 'ignored' AND status <> 'completed')
            SET @all_non_ignored_completed = 0;

        DECLARE @completed BIT = CASE WHEN @has_eligible = 1 AND @all_non_ignored_completed = 1 THEN 1 ELSE 0 END;

        DECLARE @interface_status VARCHAR(25) =
            CASE
                WHEN @completed = 1 THEN 'completed'
                WHEN ISNULL(@updated_total, 0) + ISNULL(@already_total, 0) = 0 THEN 'not_matched'
                ELSE 'partial'
            END;

        -- JSON_QUERY wraps each nested FOR JSON subquery so [pages]/[items] stay
        -- real nested arrays instead of escaped strings, matching the C#
        -- OcrCallbackInterfaceSummary shape exactly.
        DECLARE @summary_json NVARCHAR(MAX) = (
            SELECT @interface_status AS [interface_status],
                   ISNULL(@updated_total, 0) AS [updated_item_count],
                   ISNULL(@skipped_total, 0) AS [skipped_item_count],
                   ISNULL(@already_total, 0) AS [already_processed_item_count],
                   JSON_QUERY((
                       SELECT
                           p.page_id AS [page_id],
                           p.receipt_detail_id AS [receipt_detail_id],
                           p.status AS [status],
                           p.reason AS [reason],
                           p.updated_item_count AS [updated_item_count],
                           p.skipped_item_count AS [skipped_item_count],
                           p.already_processed_item_count AS [already_processed_item_count],
                           JSON_QUERY((
                               SELECT i.seq AS [seq], i.parameter_name AS [parameter_name], i.status AS [status], i.reason AS [reason]
                               FROM @items AS i
                               WHERE i.page_id = p.page_id
                               ORDER BY i.seq
                               FOR JSON PATH
                           )) AS [items]
                       FROM @pages AS p
                       ORDER BY p.page_id
                       FOR JSON PATH
                   )) AS [pages]
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        );

        UPDATE [dbo].[t_interface_lims_ocr_callback]
        SET [is_interface] = @completed,
            [interface_status] = @interface_status,
            [interface_summary_json] = @summary_json
        WHERE [callback_id] = @callback_id;

        IF @started_tran = 1 COMMIT TRANSACTION;

        SELECT @summary_json AS summary_json, CAST(0 AS BIT) AS is_replay;
    END TRY
    BEGIN CATCH
        IF @started_tran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_processLog_Insert (modified 2020-07-30 17:33:10)
CREATE PROCEDURE [dbo].[usp_processLog_Insert]
(
	@in_vchDevice			NVARCHAR(50)='',
	@in_vchProcess			NVARCHAR(50)='',
	@in_vchFileName			NVARCHAR(1000)='',
	@in_vchErrorCode		NVARCHAR(1000)='',
	@in_vchMessageCode		NVARCHAR(1000)='',
	@in_vchData4			NVARCHAR(1000)='',
	@in_vchErrorType		NVARCHAR(50) = ''	--SP_ERROR,FILE_ERROR
)
AS
BEGIN
	DECLARE @v_vchMessage NVARCHAR(1000) = '',
			@v_vchSubject NVARCHAR(50) = '',
			@v_vchWh      nvarchar(25) = ''
			
	SELECT TOP 1 @v_vchWh = wh_id FROM t_wms_wh WHERE is_active = 'YES'
	SELECT @v_vchMessage = value FROM t_com_resource_detail 
	WHERE locale_id = '1033'
	AND resource_master_id = (SELECT top 1 resource_master_id FROM t_com_resource_master 
							  WHERE resource_name = @in_vchErrorCode)	
	
	IF @in_vchErrorCode <> 'NOT_WRITE_LOG'
		BEGIN
			INSERT INTO t_com_process_log
				(  process_id
				  ,app_id
				  ,log_type
				  ,warehouse
				  ,device
				  ,process
				  ,process_datetime
				  ,data_1
				  ,data_2
				  ,data_3
				  ,data_4
				  ,message
				  ,create_date
				  ,create_by
				)
			VALUES
				( NEWID()
				  ,'2A14C878-2292-44B0-9CE6-F791C7E9870A'	
				  ,'ERROR-INTERFACE'	
				  ,@v_vchWh
				  ,@in_vchDevice	
				  ,@in_vchProcess	
				  ,GETDATE()
				  ,@in_vchFileName
				  ,@in_vchErrorCode	
				  ,@in_vchMessageCode
				  ,@in_vchData4	
				  ,@v_vchMessage	
				  ,GETDATE()
				  ,'INTERFACE'	
				)
		END

	---------------------------------------------------	
	-- SEND EMAIL ERROR
	---------------------------------------------------		
	SET @v_vchSubject = 'Read text file error'
	SET @v_vchMessage =  CASE @in_vchErrorCode WHEN 'NOT_WRITE_LOG' THEN 'IMPORT DATA NOT SUCCESS' ELSE @in_vchErrorCode + '-' + @v_vchMessage END
						+ CASE ISNULL(@in_vchFileName,'') WHEN '' THEN '' ELSE '<BR>' + @in_vchFileName END 
						+ CASE ISNULL(@in_vchMessageCode,'') WHEN '' THEN '' ELSE '<BR>' + @in_vchMessageCode END
						+ CASE ISNULL(@in_vchData4,'') WHEN '' THEN '' ELSE '<BR>' + @in_vchData4 END
						+ '<BR>'

	EXEC usp_send_mail_error_interface @in_vchSubject	= @v_vchSubject
									 , @in_vchMessage	= @v_vchMessage
									 , @in_vchEmailType	= @in_vchErrorType

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_resource_ins (modified 2020-07-30 17:33:10)
CREATE PROCEDURE [dbo].[usp_resource_ins]    
(    
	 @resourceName	    varchar(500),    
	 @valueEng		    varchar(500),    
	 @valueThai		    varchar(250),
	 @resourceGroup     varchar(50),
	 @resourceFormID	varchar(50),
	 @description	    nvarchar(100),
	 @default		    nvarchar(100)
)    
AS    
BEGIN
    
DECLARE @resourceMasterID UNIQUEIDENTIFIER 

SET @resourceMasterID = NEWID()    
    
--IF EXISTS (SELECT * FROM t_com_resource_master WHERE resource_name = @resourceName and resource_group = @resourceGroup)
--BEGIN      
--	 DELETE FROM t_com_resource_detail WHERE resource_master_id in (SELECT resource_master_id FROM t_com_resource_master where resource_name = @resourceName and resource_group = @resourceGroup)        
--	 DELETE FROM t_com_resource_master WHERE resource_name = @resourceName and resource_group = @resourceGroup        
--END    
IF EXISTS (SELECT * FROM t_com_resource_master WHERE resource_name = @resourceName)
BEGIN      
	 DELETE FROM t_com_resource_detail WHERE resource_master_id in (SELECT resource_master_id FROM t_com_resource_master where resource_name = @resourceName)        
	 DELETE FROM t_com_resource_master WHERE resource_name = @resourceName     
END  
    
INSERT INTO [t_com_resource_master]    
           ([resource_master_id]    
           ,[app_id]
		   ,[resource_group]  
		   ,[resource_form_id]
           ,[resource_name]    
           ,[description]    
           ,[default_value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (@resourceMasterID    
           ,'CC3D76CA-71B9-47CB-A933-4B1F1F489AF0'
		   ,@resourceGroup  
		   ,@resourceFormID  
           ,@resourceName    
           ,@description    
           ,@default    
           ,getdate()    
           ,'SYSTEM')    
    
    
--ENG    
INSERT INTO [t_com_resource_detail]    
           ([resource_detail_id]    
           ,[resource_master_id]    
           ,[locale_id]    
           ,[value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (NEWID()    
           ,@resourceMasterID    
           ,'1033'    
           ,@valueEng    
           ,getdate()    
           ,'SYSTEM')    
    
      
--THAI    
INSERT INTO [t_com_resource_detail]    
           ([resource_detail_id]    
           ,[resource_master_id]    
           ,[locale_id]    
           ,[value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (NEWID()    
           ,@resourceMasterID    
           ,'1054'    
           ,@valueThai    
           ,getdate()    
           ,'SYSTEM')      
    
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_resource_ins_group (modified 2020-07-30 17:33:10)
CREATE PROCEDURE [dbo].[usp_resource_ins_group]    
(    
	 @resourceName	    varchar(500),    
	 @valueEng		    varchar(500),    
	 @valueThai		    varchar(250),
	 @resourceGroup     varchar(50),
	 @resourceFormID	varchar(50),
	 @description	    nvarchar(100),
	 @default		    nvarchar(100)
)    
AS    
BEGIN
    
DECLARE @resourceMasterID UNIQUEIDENTIFIER 

SET @resourceMasterID = NEWID()    
    
IF EXISTS (SELECT * FROM t_com_resource_master WHERE resource_name = @resourceName and resource_group = @resourceGroup)
BEGIN      
	 DELETE FROM t_com_resource_detail WHERE resource_master_id in (SELECT resource_master_id FROM t_com_resource_master where resource_name = @resourceName  and resource_group = @resourceGroup)        
	 DELETE FROM t_com_resource_master WHERE resource_name = @resourceName and resource_group = @resourceGroup        
END    
    
INSERT INTO [t_com_resource_master]    
           ([resource_master_id]    
           ,[app_id]
		   ,[resource_group]  
		   ,[resource_form_id]
           ,[resource_name]    
           ,[description]    
           ,[default_value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (@resourceMasterID    
           ,'CC3D76CA-71B9-47CB-A933-4B1F1F489AF0'
		   ,@resourceGroup  
		   ,@resourceFormID  
           ,@resourceName    
           ,@description    
           ,@default    
           ,getdate()    
           ,'SYSTEM')    
    
    
--ENG    
INSERT INTO [t_com_resource_detail]    
           ([resource_detail_id]    
           ,[resource_master_id]    
           ,[locale_id]    
           ,[value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (NEWID()    
           ,@resourceMasterID    
           ,'1033'    
           ,@valueEng    
           ,getdate()    
           ,'SYSTEM')    
    
      
--THAI    
INSERT INTO [t_com_resource_detail]    
           ([resource_detail_id]    
           ,[resource_master_id]    
           ,[locale_id]    
           ,[value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (NEWID()    
           ,@resourceMasterID    
           ,'1054'    
           ,@valueThai    
           ,getdate()    
           ,'SYSTEM')      
    
END    




EXEC usp_resource_ins  @resourceName	  = 'CAP_IB_NEW'
					  , @valueEng		  =	'New Partial Receipt No'
					  , @valueThai		  = 'สร้างหมายเลขใบทยอยรับ'
					  , @resourceGroup    = 'STORE'
					  , @resourceFormID	  = NULL
					  , @description	  = NULL
					  , @default		  = 'New Partial Receipt No'
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_resource_interface_ins (modified 2020-07-30 17:33:10)
CREATE PROCEDURE [dbo].[usp_resource_interface_ins]    
(    
 @resourceName varchar(500),    
 @valueEng varchar(500),    
 @valueThai varchar(250)    
)    
AS    
BEGIN    
    
DECLARE @resourceMasterID VARCHAR(40)    
SET @resourceMasterID = NEWID()    
    
IF((SELECT COUNT(*) FROM t_com_resource_master WHERE resource_name = @resourceName) > 0)          
BEGIN           
 DELETE FROM t_com_resource_detail WHERE resource_master_id in (SELECT resource_master_id FROM t_com_resource_master where resource_name = @resourceName)        
 DELETE FROM t_com_resource_master WHERE resource_name = @resourceName 
END    
    
INSERT INTO [t_com_resource_master]    
           ([resource_master_id]    
		   ,[resource_group]
           ,[app_id]    
           ,[resource_name]    
           ,[description]    
           ,[default_value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (@resourceMasterID    
           ,'HIM'
		   ,'2A14C878-2292-44B0-9CE6-F791C7E9870A'   
           ,@resourceName    
           ,@valueEng    
           ,@valueEng    
           ,getdate()    
           ,'OGA')    
    
    
--ENG    
INSERT INTO [t_com_resource_detail]    
           ([resource_detail_id]    
           ,[resource_master_id]    
           ,[locale_id]    
           ,[value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (NEWID()    
           ,@resourceMasterID    
           ,'1033'    
           ,@valueEng    
           ,getdate()    
           ,'OGA')    
    
      
--THAI    
INSERT INTO [t_com_resource_detail]    
           ([resource_detail_id]    
           ,[resource_master_id]    
           ,[locale_id]    
           ,[value]    
           ,[create_date]    
           ,[create_by])    
     VALUES    
           (NEWID()    
           ,@resourceMasterID    
           ,'1054'    
           ,@valueThai    
           ,getdate()    
           ,'OGA')      
    
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_resource_pda_ins (modified 2020-07-30 17:33:10)
CREATE PROCEDURE [dbo].[usp_resource_pda_ins]  
(  
 @resourceName varchar(500),  
 @valueEng varchar(500),  
 @valueThai varchar(250)  
)  
AS  
BEGIN  
  
DECLARE @resourceMasterID varchar(40)  
SET @resourceMasterID = NEWID()  
  
IF((select COUNT(*) from t_com_resource_master where resource_name = @resourceName) > 0)        
 BEGIN         
  DELETE FROM t_com_resource_detail where resource_master_id in (SELECT resource_master_id FROM t_com_resource_master where resource_name = @resourceName)      
  DELETE FROM t_com_resource_master where resource_name = @resourceName      
 END  
  
INSERT INTO [t_com_resource_master]  
           ([resource_master_id]  
           ,[app_id]  
           ,[resource_name]  
           ,[description]  
           ,[default_value]  
           ,[create_date]  
           ,[create_by])  
     VALUES  
           (@resourceMasterID  
           ,'b9b2d679-122c-4e92-a6c6-08fed04e7c70'  
           ,@resourceName  
           ,@valueEng  
           ,@valueEng  
           ,getdate()  
           ,'OGA')  
  
  
--ENG  
INSERT INTO [t_com_resource_detail]  
           ([resource_detail_id]  
           ,[resource_master_id]  
           ,[locale_id]  
           ,[value]  
           ,[create_date]  
           ,[create_by])  
     VALUES  
           (NEWID()  
           ,@resourceMasterID  
           ,'1033'  
           ,@valueEng  
           ,getdate()  
           ,'OGA')  
  
    
--THAI  
INSERT INTO [t_com_resource_detail]  
           ([resource_detail_id]  
           ,[resource_master_id]  
           ,[locale_id]  
           ,[value]  
           ,[create_date]  
           ,[create_by])  
     VALUES  
           (NEWID()  
           ,@resourceMasterID  
           ,'1054'  
           ,@valueThai  
           ,getdate()  
           ,'OGA')    
  
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_st_request_generate_running (modified 2025-07-01 09:20:21)
CREATE PROCEDURE [dbo].[usp_st_request_generate_running]
	@in_dtpCreateDate			DATETIME,
	@out_ErrorMessage			NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	Begin Try
		Declare @v_vchYear			VARCHAR(40)
		Declare	@v_vchMonth			NVARCHAR(2)
		Declare	@v_vchDay			NVARCHAR(2) 
		Declare	@v_vchPrefix		NVARCHAR(5)
		Declare	@v_vchSuffix		NVARCHAR(5)
		Declare	@v_vchFormat		NVARCHAR(10)
		Declare	@v_intRunning		INT
		Declare	@v_vchRunningID		VARCHAR(40)
		Declare	@v_vchInboundOrderNumber	NVARCHAR(50)

		IF @in_dtpCreateDate is null
			set @in_dtpCreateDate = GETDATE()

		Select @v_vchYear = DATEPART(YYYY,@in_dtpCreateDate)
		Select @v_vchMonth = DATEPART(MM,@in_dtpCreateDate)
		Select @v_vchDay = DATEPART(DD,@in_dtpCreateDate)

		Select @v_vchPrefix = ISNULL(value,'') from t_wms_rule where rule_code = 'PREFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchSuffix = ISNULL(value,'') from t_wms_rule where rule_code = 'SUFFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchFormat = ISNULL(value,'0') from t_wms_rule where rule_code = 'FORMAT_INBOUND_ORDER_FOR_RUNNING'

		Select @v_vchRunningID = running_id,@v_intRunning = running from t_st_running_special_test where [year] = @v_vchYear 
		--and [month] = @v_vchMonth and [day] = @v_vchDay

		If (@v_intRunning is null)
			Begin
				Set @v_intRunning = 0;
			End

		Set @v_intRunning = @v_intRunning + 1;
		--SET @v_vchInboundOrderNumber = ISNULL(@v_vchPrefix,'') + @v_vchYear + RIGHT('00' + @v_vchMonth,2) + RIGHT('00' + @v_vchDay,2) + RIGHT(@v_vchFormat + CONVERT(NVARCHAR,@v_intRunning),LEN(@v_vchFormat)) + @v_vchSuffix;
		SET @v_vchInboundOrderNumber = ISNULL(@v_vchPrefix,'') + @v_vchYear + '-' + RIGHT(@v_vchFormat + CONVERT(NVARCHAR,@v_intRunning),LEN(@v_vchFormat)) + @v_vchSuffix;
		If (@v_vchRunningID is null)
			Begin
				Set @v_vchRunningID = NEWID();
				Insert into t_st_running_special_test(year, month, day, running, prefix, sufix)
				Values(@v_vchYear,@v_vchMonth,@v_vchDay,@v_intRunning,@v_vchPrefix,@v_vchSuffix)
			End
		Else
			Begin
				Update t_st_running_special_test set running = @v_intRunning where running_id = @v_vchRunningID
			End

		Set @out_ErrorMessage = '0';
		Select @v_vchInboundOrderNumber AS inbound_order_number

	End Try
	Begin Catch
		SET @out_ErrorMessage = ERROR_MESSAGE();
	End Catch

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_st_special_test_report_1 (modified 2026-08-11 14:21:24)
CREATE PROCEDURE [dbo].[usp_st_special_test_report_1]
(
    @in_QaqcScanID NVARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* ==============================
       Variable Declaration
    ============================== */
    DECLARE
        @v_SupervisorName       NVARCHAR(200),
        @v_SupervisorImageUrl   NVARCHAR(1000),
        @v_ManagerName          NVARCHAR(200),
        @v_ManagerImageUrl      NVARCHAR(1000),
        @v_RootUrl              NVARCHAR(200) = 'http://localhost/LIMS';

    /* ==============================
       Get Supervisor / Manager
    ============================== */
    SELECT
        @v_SupervisorName      = staff_signature_name_th,
        @v_SupervisorImageUrl = REPLACE(staff_signature_url, '..', @v_RootUrl)
    FROM dbo.t_lims_staff_signature
    WHERE is_supervisor = 1;

    SELECT
        @v_ManagerName      = staff_signature_name_th,
        @v_ManagerImageUrl = REPLACE(staff_signature_url, '..', @v_RootUrl)
    FROM dbo.t_lims_staff_signature
    WHERE is_section_manager = 1;

    /* ==============================
       Main Query
    ============================== */
    SELECT
        test.analysis_test_special_test_id,
        hd.special_request_number,
        hd.factory,
        hd.division,
        dt.sample_description,
        obj.objective_list,
        dt.sample_temperature,
        CONVERT(DATE, hd.create_date) AS sample_date,
        CONVERT(DATE, re.create_date) AS sample_receive_date,
        re.sample_code,
        re.sample_name,

        test.qaqc_scan_special_test_id,
        test.analysis_method_id,

        ana.analysis_group,
        CASE
            /* ================= pH ================= */
            WHEN ana.test_item_name = 'pH'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 2.5 AND 9.5
                THEN '* ' + ana.test_item_name

            /* ================= NaCl ================= */
            WHEN ana.test_item_name LIKE '%NaCl%'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 4.20 AND 48.90
                THEN '* ' + ana.test_item_name

            /* ========== Moisture (Hot Air Oven) ========== */
            WHEN ana.test_item_name LIKE '%Moisture%'
                 AND ana.test_item_name NOT LIKE '%Vacuum%'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 0.26 AND 8.73
                THEN '* ' + ana.test_item_name

            /* ========== Moisture (Vacuum Oven) ========== */
            WHEN ana.test_item_name LIKE '%Moisture%'
                 AND ana.test_item_name LIKE '%Vacuum%'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 0.64 AND 7.06
                THEN '* ' + ana.test_item_name

            ELSE ana.test_item_name
        END AS test_item_name,

        ana.test_method_name,
        ana.test_unit,

        test.manage_method_item_id,

        /* ==============================
           Sensory Result
           Priority: 2 > 1 > 0
        ============================== */
        CASE
            WHEN ana.test_item_name LIKE '%Sensory%'
                THEN
                    CASE ISNULL(sensory.sensory_result, 0)
                        WHEN 2 THEN N'แตกต่างจากตัวอย่างมาตรฐานมาก, ยอมรับไม่ได้'
                        WHEN 1 THEN N'แตกต่างจากตัวอย่างมาตรฐานแต่ยอมรับได้'
                        ELSE N'ไม่ต่างจากตัวอย่างมาตรฐาน'
                    END
            ELSE test.result
        END AS result,

        test.create_by,
        test.create_date,

        test.is_supervisor_submit,
        test.is_supervisor_submit_by,
        test.is_supervisor_submit_date,
        test.is_supervisor_submit_remark,
        test.is_supervisor_submit_status,

        test.is_manager_submit,
        test.is_manager_submit_remark,
        test.is_manager_submit_status,
        test.is_manager_submit_by,
        CONVERT(DATE, test.is_manager_submit_date) AS is_manager_submit_date,

        /* ==============================
           Standard Result Formatting
        ============================== */
        CASE
            WHEN test.standard_result_between IS NULL THEN
                CASE
                    WHEN test.prefix_limit <> 'NONE' AND ana.analysis_lab = 'TPC'
                        THEN test.prefix_limit + ' ' + dbo.ConvertSuperScript(ISNULL(test.standard_result, ''))
                    WHEN test.prefix_limit <> 'NONE'
                        THEN test.prefix_limit + ' ' + ISNULL(test.standard_result, '')
                    ELSE ISNULL(test.standard_result, '')
                END
            ELSE
                FORMAT(CAST(test.standard_result AS NUMERIC(18,1)), '###,###.0')
                + ' - ' +
                FORMAT(CAST(test.standard_result_between AS NUMERIC(18,1)), '###,###.0')
        END AS standard_result,

        ISNULL(@v_SupervisorName, '')      AS supervisor_name,
        ISNULL(@v_SupervisorImageUrl, '') AS supervisor_image,
        ISNULL(@v_ManagerName, '')         AS manager_name,
        ISNULL(@v_ManagerImageUrl, '')     AS manager_image,

        '' AS staff_name,
        '' AS staff_image,

        re.requisition_no,
        hd.applicant,
        hd.email

    FROM dbo.t_st_qaqc_analysis_test test
    INNER JOIN dbo.t_st_qaqc_scan qc
        ON test.qaqc_scan_special_test_id = qc.qaqc_scan_special_test_id
    INNER JOIN dbo.t_st_special_test_receive re
        ON qc.special_test_receive_id = re.special_test_receive_id
    INNER JOIN dbo.t_st_request_header hd
        ON re.special_request_header_id = hd.special_request_header_id
    INNER JOIN dbo.t_st_request_detail dt
        ON hd.special_request_header_id = dt.special_request_header_id
    LEFT JOIN
    (
        SELECT
            special_request_detail_id,
            STRING_AGG(objective_name, ', ') AS objective_list
        FROM dbo.t_st_request_detail_objective
        GROUP BY special_request_detail_id
    ) obj
        ON dt.special_request_detail_id = obj.special_request_detail_id
    INNER JOIN dbo.t_st_analysis_method ana
        ON test.analysis_method_id = ana.analysis_method_id

    /*
       Calculate one Sensory result for the matching QA/QC scan ID.
       MAX is taken after mapping valid values so that:
       - any 2 returns 2
       - otherwise any 1 returns 1
       - otherwise returns 0
    */
    OUTER APPLY
    (
        SELECT
            MAX
            (
                CASE
                    WHEN TRY_CONVERT(INT, sensory_value.value) = 2 THEN 2
                    WHEN TRY_CONVERT(INT, sensory_value.value) = 1 THEN 1
                    ELSE 0
                END
            ) AS sensory_result
        FROM dbo.t_st_lab_sensory sensory_lab
        CROSS APPLY
        (
            VALUES
                (TRY_CONVERT(INT, sensory_lab.inspection_appearance_dry)),
                (TRY_CONVERT(INT, sensory_lab.inspection_appearance_moist)),
                (TRY_CONVERT(INT, sensory_lab.inspection_color_weaker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_color_darker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_odour_weaker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_odour_darker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_taste_weaker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_taste_darker)),
                (TRY_CONVERT(INT, sensory_lab.solution_appearance_liquid)),
                (TRY_CONVERT(INT, sensory_lab.solution_appearance_concentrated)),
                (TRY_CONVERT(INT, sensory_lab.solution_color_weaker)),
                (TRY_CONVERT(INT, sensory_lab.solution_color_darker)),
                (TRY_CONVERT(INT, sensory_lab.solution_odour_weaker)),
                (TRY_CONVERT(INT, sensory_lab.solution_odour_darker)),
                (TRY_CONVERT(INT, sensory_lab.solution_taste_weaker)),
                (TRY_CONVERT(INT, sensory_lab.solution_taste_darker))
        ) sensory_value(value)
        WHERE sensory_lab.qaqc_scan_special_test_id = test.qaqc_scan_special_test_id
    ) sensory

    WHERE qc.qaqc_scan_special_test_id = @in_QaqcScanID;
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_st_special_test_report_2 (modified 2025-12-24 16:13:20)
CREATE PROCEDURE [dbo].[usp_st_special_test_report_2]
(
    @in_QaqcScanID NVARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* ==============================
       Variable Declaration
    ============================== */
    DECLARE 
        @v_SupervisorName        NVARCHAR(200),
        @v_SupervisorImageUrl   NVARCHAR(1000),
        @v_ManagerName          NVARCHAR(200),
        @v_ManagerImageUrl      NVARCHAR(1000),
        @v_RootUrl              NVARCHAR(200) = 'http://localhost/LIMS';

    /* ==============================
       Get Supervisor / Manager
    ============================== */
    SELECT 
        @v_SupervisorName      = staff_signature_name,
        @v_SupervisorImageUrl = REPLACE(staff_signature_url, '..', @v_RootUrl)
    FROM t_lims_staff_signature
    WHERE is_supervisor = 1;

    SELECT 
        @v_ManagerName      = staff_signature_name,
        @v_ManagerImageUrl = REPLACE(staff_signature_url, '..', @v_RootUrl)
    FROM t_lims_staff_signature
    WHERE is_section_manager = 1;

    /* ==============================
       Main Query
    ============================== */
    SELECT
        qc.qaqc_scan_special_test_id,
        hd.special_request_number,
        hd.factory,
        hd.division,
        dt.sample_description,
        obj.objective_list,
        dt.sample_temperature,
        CONVERT(DATE, hd.create_date) AS sample_date,
        CONVERT(DATE, re.create_date) AS sample_receive_date,
        re.sample_code,
        re.sample_name,

        /* ===== Submit Status ===== */
        test.is_supervisor_submit,
        test.is_supervisor_submit_by,
        CONVERT(DATE, test.is_supervisor_submit_date) AS is_supervisor_submit_date,
        test.is_supervisor_submit_remark,
        test.is_supervisor_submit_status,

        test.is_manager_submit,
        test.is_manager_submit_remark,
        test.is_manager_submit_status,
        test.is_manager_submit_by,
        CONVERT(DATE, test.is_manager_submit_date) AS is_manager_submit_date,

        /* ===== Applicant ===== */
        hd.applicant,
        hd.email,

        /* ===== Signature ===== */
        ISNULL(@v_SupervisorName, '')      AS supervisor_name,
        ISNULL(@v_SupervisorImageUrl, '') AS supervisor_image,
        ISNULL(@v_ManagerName, '')        AS manager_name,
        ISNULL(@v_ManagerImageUrl, '')    AS manager_image,

        /* ===== Staff ===== */
        ISNULL(stf.staff_name, '')  AS staff_name,
        ISNULL(stf.staff_image, '') AS staff_image,

        /* ===== Document ===== */
        doc.document_group,
        REPLACE(
            REPLACE(doc.document_path, '.pdf', '.png'),
            '..',
            @v_RootUrl
        ) AS document_path,

        re.requisition_no

    FROM dbo.t_st_qaqc_scan qc
    INNER JOIN dbo.t_st_special_test_receive re
        ON qc.special_test_receive_id = re.special_test_receive_id
    INNER JOIN dbo.t_st_request_header hd
        ON re.special_request_header_id = hd.special_request_header_id
    INNER JOIN dbo.t_st_request_detail dt
        ON hd.special_request_header_id = dt.special_request_header_id

    /* ===== Analysis Test (Top 1) ===== */
    LEFT JOIN (
        SELECT TOP (1) *
        FROM dbo.t_st_qaqc_analysis_test
        WHERE qaqc_scan_special_test_id = @in_QaqcScanID
    ) test
        ON qc.qaqc_scan_special_test_id = test.qaqc_scan_special_test_id

    /* ===== Objective ===== */
    LEFT JOIN (
        SELECT 
            special_request_detail_id,
            STRING_AGG(objective_name, ', ') AS objective_list
        FROM dbo.t_st_request_detail_objective
        GROUP BY special_request_detail_id
    ) obj
        ON dt.special_request_detail_id = obj.special_request_detail_id

    /* ===== Staff Signature ===== */
    LEFT JOIN (
        SELECT DISTINCT
            s.staff_signature_name AS staff_name,
            REPLACE(s.staff_signature_url, '..', @v_RootUrl) AS staff_image,
            t.qaqc_scan_special_test_id
        FROM t_lims_staff_signature s
        LEFT JOIN dbo.t_st_qaqc_analysis_test t
            ON s.staff_name = t.is_tester_submit_by
    ) stf
        ON qc.qaqc_scan_special_test_id = stf.qaqc_scan_special_test_id
        AND stf.qaqc_scan_special_test_id IS NOT NULL

    /* ===== Document ===== */
    INNER JOIN t_lims_documents doc
        ON qc.qaqc_scan_special_test_id = doc.pk_id

    WHERE qc.qaqc_scan_special_test_id = @in_QaqcScanID;
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_st_special_test_report_3 (modified 2026-08-19 10:20:45)
CREATE PROCEDURE [dbo].[usp_st_special_test_report_3]
(
    @in_RequisitionNo NVARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* ==============================
       Variable Declaration
    ============================== */
    DECLARE 
        @v_SupervisorName        NVARCHAR(200),
        @v_SupervisorImageUrl   NVARCHAR(1000),
        @v_ManagerName          NVARCHAR(200),
        @v_ManagerImageUrl      NVARCHAR(1000),
        @v_RootUrl              NVARCHAR(200) = 'http://localhost/LIMS';

    /* ==============================
       Get Supervisor / Manager
    ============================== */
    SELECT 
        @v_SupervisorName      = staff_signature_name_th,
        @v_SupervisorImageUrl = REPLACE(staff_signature_url, '..', @v_RootUrl)
    FROM t_lims_staff_signature
    WHERE is_supervisor = 1;

    SELECT 
        @v_ManagerName      = staff_signature_name_th,
        @v_ManagerImageUrl = REPLACE(staff_signature_url, '..', @v_RootUrl)
    FROM t_lims_staff_signature
    WHERE is_section_manager = 1;

    /* ==============================
       Main Query
    ============================== */
    SELECT
        test.analysis_test_special_test_id,
        hd.special_request_number,
        hd.factory,
        hd.division,
        dt.sample_description,
        obj.objective_list,
        dt.sample_temperature,
        CONVERT(DATE, hd.create_date) AS sample_date,
        CONVERT(DATE, re.create_date) AS sample_receive_date,
        re.sample_code,
        re.sample_name,

        test.qaqc_scan_special_test_id,
        test.analysis_method_id,
        ana.analysis_group,

        /* ==============================
           Test Item Name (Add *)
        ============================== */
        CASE
            -- pH
            WHEN ana.test_item_name = 'pH'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 2.5 AND 9.5
                THEN '* ' + ana.test_item_name

            -- NaCl
            WHEN ana.test_item_name LIKE '%NaCl%'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 4.20 AND 48.90
                THEN '* ' + ana.test_item_name

            -- Moisture (Hot Air Oven)
            WHEN ana.test_item_name LIKE '%Moisture%'
                 AND ana.test_item_name NOT LIKE '%Vacuum%'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 0.26 AND 8.73
                THEN '* ' + ana.test_item_name

            -- Moisture (Vacuum Oven)
            WHEN ana.test_item_name LIKE '%Moisture%'
                 AND ana.test_item_name LIKE '%Vacuum%'
                 AND TRY_CAST(test.result AS FLOAT) NOT BETWEEN 0.64 AND 7.06
                THEN '* ' + ana.test_item_name

            ELSE ana.test_item_name
        END AS test_item_name,

        ana.test_method_name,
        ana.test_unit,

        test.manage_method_item_id,

        /* ==============================
           Sensory Result
           Priority: 2 > 1 > 0
        ============================== */
        CASE
            WHEN ana.test_item_name LIKE '%Sensory%'
                THEN
                    CASE ISNULL(sensory.sensory_result, 0)
                        WHEN 2 THEN N'แตกต่างจากตัวอย่างมาตรฐานมาก, ยอมรับไม่ได้'
                        WHEN 1 THEN N'แตกต่างจากตัวอย่างมาตรฐานแต่ยอมรับได้'
                        ELSE N'ไม่ต่างจากตัวอย่างมาตรฐาน'
                    END
            ELSE test.result
        END AS result,

        test.create_by,
        test.create_date,

        test.is_supervisor_submit,
        test.is_supervisor_submit_by,
        test.is_supervisor_submit_date,
        test.is_supervisor_submit_remark,
        test.is_supervisor_submit_status,

        test.is_manager_submit,
        test.is_manager_submit_remark,
        test.is_manager_submit_status,
        test.is_manager_submit_by,
        CONVERT(DATE, test.is_manager_submit_date) AS is_manager_submit_date,

        /* ==============================
           Standard Result
        ============================== */
        CASE 
            WHEN test.standard_result_between IS NULL THEN 
                CASE 
                    WHEN test.prefix_limit <> 'NONE' 
                         AND ana.analysis_lab = 'TPC'
                        THEN test.prefix_limit + ' ' + dbo.ConvertSuperScript(ISNULL(test.standard_result, ''))
                    WHEN test.prefix_limit <> 'NONE'
                        THEN test.prefix_limit + ' ' + ISNULL(test.standard_result, '')
                    ELSE ISNULL(test.standard_result, '')
                END
            ELSE
                FORMAT(CAST(test.standard_result AS NUMERIC(18,1)), '###,###.0')
                + ' - ' +
                FORMAT(CAST(test.standard_result_between AS NUMERIC(18,1)), '###,###.0')
        END AS standard_result,

        ISNULL(@v_SupervisorName, '')      AS supervisor_name,
        ISNULL(@v_SupervisorImageUrl, '') AS supervisor_image,
        ISNULL(@v_ManagerName, '')        AS manager_name,
        ISNULL(@v_ManagerImageUrl, '')    AS manager_image,

        '' AS staff_name,
        '' AS staff_image,

        re.requisition_no,
		hd.applicant,
        hd.email

    FROM dbo.t_st_qaqc_analysis_test test
    INNER JOIN dbo.t_st_qaqc_scan qc
        ON test.qaqc_scan_special_test_id = qc.qaqc_scan_special_test_id
    INNER JOIN dbo.t_st_special_test_receive re
        ON qc.special_test_receive_id = re.special_test_receive_id
    INNER JOIN dbo.t_st_request_header hd
        ON re.special_request_header_id = hd.special_request_header_id
    INNER JOIN dbo.t_st_request_detail dt
        ON hd.special_request_header_id = dt.special_request_header_id
    LEFT JOIN (
        SELECT 
            special_request_detail_id,
            STRING_AGG(objective_name, ', ') AS objective_list
        FROM dbo.t_st_request_detail_objective
        GROUP BY special_request_detail_id
    ) obj
        ON dt.special_request_detail_id = obj.special_request_detail_id
    INNER JOIN dbo.t_st_analysis_method ana
        ON test.analysis_method_id = ana.analysis_method_id

    /*
       Calculate one Sensory result for the matching QA/QC scan ID.
       MAX is taken after mapping valid values so that:
       - any 2 returns 2
       - otherwise any 1 returns 1
       - otherwise returns 0
    */
    OUTER APPLY
    (
        SELECT
            MAX
            (
                CASE
                    WHEN TRY_CONVERT(INT, sensory_value.value) = 2 THEN 2
                    WHEN TRY_CONVERT(INT, sensory_value.value) = 1 THEN 1
                    ELSE 0
                END
            ) AS sensory_result
        FROM dbo.t_st_lab_sensory sensory_lab
        CROSS APPLY
        (
            VALUES
                (TRY_CONVERT(INT, sensory_lab.inspection_appearance_dry)),
                (TRY_CONVERT(INT, sensory_lab.inspection_appearance_moist)),
                (TRY_CONVERT(INT, sensory_lab.inspection_color_weaker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_color_darker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_odour_weaker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_odour_darker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_taste_weaker)),
                (TRY_CONVERT(INT, sensory_lab.inspection_taste_darker)),
                (TRY_CONVERT(INT, sensory_lab.solution_appearance_liquid)),
                (TRY_CONVERT(INT, sensory_lab.solution_appearance_concentrated)),
                (TRY_CONVERT(INT, sensory_lab.solution_color_weaker)),
                (TRY_CONVERT(INT, sensory_lab.solution_color_darker)),
                (TRY_CONVERT(INT, sensory_lab.solution_odour_weaker)),
                (TRY_CONVERT(INT, sensory_lab.solution_odour_darker)),
                (TRY_CONVERT(INT, sensory_lab.solution_taste_weaker)),
                (TRY_CONVERT(INT, sensory_lab.solution_taste_darker))
        ) sensory_value(value)
        WHERE sensory_lab.qaqc_scan_special_test_id = test.qaqc_scan_special_test_id
    ) sensory

    WHERE re.requisition_no = @in_RequisitionNo;
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_string_query_paging (modified 2021-04-08 17:10:26)
CREATE PROCEDURE [dbo].[usp_string_query_paging]
(
	@in_startRowIndex	int = NULL,
	@in_maximumRows		int = NULL,
	@in_vchWithQuery	NVARCHAR(MAX) = '',
	@in_vchQuery		NVARCHAR(MAX) = '',
	@in_vchSort			NVARCHAR(2000) = '',
	@in_switchType		NVARCHAR(10) = '',
	@out_rowCount		INT = 0 OUTPUT
)
AS
BEGIN
	DECLARE @DynamicSQL				NVARCHAR(MAX) = '',
			@ParameterDefinition	NVARCHAR(30)= ''

	IF(@in_switchType = '_view')
		BEGIN
			--Execute for count all row
			SET @ParameterDefinition = ' @out_rowCount INT OUTPUT '
			SET @DynamicSQL =  ISNULL(@in_vchWithQuery,'') + ' SELECT @out_rowCount = COUNT(*) FROM ' + @in_vchQuery
			EXEC sp_executesql @DynamicSQL, @ParameterDefinition, @out_rowCount OUTPUT

			IF (ISNULL(@in_vchSort,'') <> '')
			BEGIN
				SET @in_vchSort = ' ORDER BY ' + @in_vchSort;
			END

			--Execute for select data
			SET @DynamicSQL = ISNULL(@in_vchWithQuery,'') + ' SELECT 0 AS RowNum, * FROM '+ @in_vchQuery + @in_vchSort
							 +' OFFSET '+CONVERT(VARCHAR(15),@in_startRowIndex)+' ROWS FETCH NEXT '+ CONVERT(VARCHAR(15),@in_maximumRows)+' ROWS ONLY'

			--PRINT @DynamicSQL
			-- Execute for query view
			EXEC sp_executesql @DynamicSQL
		END
	ELSE IF(@in_switchType = '_export')
		BEGIN

			SET @DynamicSQL = ISNULL(@in_vchWithQuery,'') + ' SELECT * FROM '+ @in_vchQuery

			--print @DynamicSQL
			-- Execute for query export
			EXEC sp_executesql @DynamicSQL
		END
		ELSE IF(@in_switchType = '_schema')
		BEGIN

			SET @DynamicSQL = ISNULL(@in_vchWithQuery,'') + ' SELECT TOP(0) * FROM '+ @in_vchQuery

			--print @DynamicSQL
			-- Execute for query export
			EXEC sp_executesql @DynamicSQL
		END
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_sw_swab_analysis_report (modified 2026-01-06 09:35:28)
CREATE PROCEDURE [dbo].[usp_sw_swab_analysis_report]
(    
 @in_building nvarchar(20) = null,  
 @in_startDate nvarchar(10) = null,    
 @in_endDate nvarchar(10) = null,
 @in_workType nvarchar(20) = null
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @columns					NVARCHAR(MAX),
			@sql						NVARCHAR(MAX), 
			@paramList					NVARCHAR(MAX),
			@v_SupervisorName			NVARCHAR(200) = NULL,
			@v_SupervisorImageUrl		NVARCHAR(1000) = NULL,
			@v_ManagerName				NVARCHAR(200) = NULL,
			@v_ManagerImageUrl			NVARCHAR(1000) = NULL


	SELECT @v_SupervisorName = staff_signature_name,@v_SupervisorImageUrl = REPLACE(staff_signature_url,'..' ,'http://localhost/LIMS') FROM t_lims_staff_signature WHERE is_supervisor = 1;
	SELECT @v_ManagerName = staff_signature_name,@v_ManagerImageUrl = REPLACE(staff_signature_url,'..' ,'http://localhost/LIMS') FROM t_lims_staff_signature WHERE is_section_manager = 1;

	SET @columns = N'';
	SELECT @columns += N', ' + QUOTENAME(test_item_name)
	FROM (SELECT DISTINCT test_item_name
	  FROM v_sw_swab_qaqc_analysis_test where supervisor_status = 'SUBMIT') AS analysis;
	
	  print @columns
	
	SET @sql = N'
	SELECT pv.*,q.item_description ,r.building_code,r.request_date,r.work_type,r.product_group,q.name operation_name,
	CASE 
		WHEN q.item_number = ''S153'' THEN 1
		ELSE ISNULL(out.out_spec, 0)
		END AS out_spec,
	'''+ISNULL(@v_SupervisorName,'')+'''		AS supervisor_name,
	'''+ISNULL(@v_SupervisorImageUrl,'')+'''	AS supervisor_image,
	'''+ISNULL(@v_ManagerName,'')+'''			AS manger_name,
	'''+ISNULL(@v_ManagerImageUrl,'')+'''		AS manager_image,
	ISNULL(stf.staff_name,'''')					AS staff_name,
	ISNULL(stf.staff_image,'''')				AS staff_image
	FROM 
	(SELECT swab_qaqc_scan_id,zoning' + @columns + '
	FROM 
	(
	    SELECT swab_qaqc_scan_id, zoning, test_item_name, result_full AS result
	    FROM v_sw_swab_qaqc_analysis_test  where supervisor_status = ''SUBMIT'' 
	) AS SourceTable
	PIVOT
	(
	    MAX(result)
	    FOR test_item_name IN (' + STUFF(@columns, 1, 2, '') + ')
	) AS PivotTable) AS pv 
	INNER JOIN t_sw_swab_qaqc_scan q ON pv.swab_qaqc_scan_id = q.swab_qaqc_scan_id
	INNER JOIN t_sw_swab_receive r ON q.swab_receive_id = r.swab_receive_id
	LEFT JOIN (
					SELECT swab_qaqc_scan_id,COUNT(swab_analysis_test_id) AS out_spec
					FROM t_sw_swab_qaqc_analysis_test where is_supervisor_submit_status = ''NOT PASS'' GROUP BY swab_qaqc_scan_id
	           ) AS out ON q.swab_qaqc_scan_id = out.swab_qaqc_scan_id
	LEFT JOIN (
					
					SELECT DISTINCT s.staff_signature_name as staff_name,REPLACE(staff_signature_url,''..'' ,''http://localhost/LIMS'') as  staff_image,t.swab_qaqc_scan_id 
					from t_lims_staff_signature s LEFT JOIN t_sw_swab_qaqc_analysis_test t ON s.staff_name = t.is_tester_submit_by 
			  ) AS stf ON q.swab_qaqc_scan_id = stf.swab_qaqc_scan_id AND stf.swab_qaqc_scan_id IS NOT NULL
	  WHERE r.building_code = @building AND r.work_type = @workType  AND (r.request_date >= @startDate AND r.request_date <= @endDate)
	';

	SET @paramList = N'@building NVARCHAR(20), @startDate NVARCHAR(10), @endDate NVARCHAR(10),@workType NVARCHAR(20)';
	print @sql
	
	EXEC sp_executesql @sql, @paramList, @building = @in_building, @workType = @in_workType, @startDate = @in_startDate, @endDate = @in_endDate;

	
END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_sw_swab_receive_generate_running (modified 2024-07-02 09:48:13)
CREATE PROCEDURE [dbo].[usp_sw_swab_receive_generate_running]
	@in_dtpCreateDate			DATETIME,
	@out_ErrorMessage			NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	Begin Try
		Declare @v_vchYear			VARCHAR(40)
		Declare	@v_vchMonth			NVARCHAR(2)
		Declare	@v_vchDay			NVARCHAR(2) 
		Declare	@v_vchPrefix		NVARCHAR(5)
		Declare	@v_vchSuffix		NVARCHAR(5)
		Declare	@v_vchFormat		NVARCHAR(10)
		Declare	@v_intRunning		INT
		Declare	@v_vchRunningID		VARCHAR(40)
		Declare	@v_vchInboundOrderNumber	NVARCHAR(50)

		IF @in_dtpCreateDate is null
			set @in_dtpCreateDate = GETDATE()

		Select @v_vchYear = DATEPART(YYYY,@in_dtpCreateDate)
		Select @v_vchMonth = DATEPART(MM,@in_dtpCreateDate)
		Select @v_vchDay = DATEPART(DD,@in_dtpCreateDate)

		Select @v_vchPrefix = ISNULL(value,'') from t_wms_rule where rule_code = 'PREFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchSuffix = ISNULL(value,'') from t_wms_rule where rule_code = 'SUFFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchFormat = ISNULL(value,'0') from t_wms_rule where rule_code = 'FORMAT_INBOUND_ORDER_FOR_RUNNING'

		Select @v_vchRunningID = running_id,@v_intRunning = running from t_sw_running_swab_plan where [year] = @v_vchYear and [month] = @v_vchMonth and [day] = @v_vchDay

		If (@v_intRunning is null)
			Begin
				Set @v_intRunning = 0;
			End

		Set @v_intRunning = @v_intRunning + 1;
		SET @v_vchInboundOrderNumber = ISNULL(@v_vchPrefix,'') + @v_vchYear + RIGHT('00' + @v_vchMonth,2) + RIGHT('00' + @v_vchDay,2) + RIGHT(@v_vchFormat + CONVERT(NVARCHAR,@v_intRunning),LEN(@v_vchFormat)) + @v_vchSuffix;
		
		If (@v_vchRunningID is null)
			Begin
				Set @v_vchRunningID = NEWID();
				Insert into t_sw_running_swab_plan(year, month, day, running, prefix, sufix)
				Values(@v_vchYear,@v_vchMonth,@v_vchDay,@v_intRunning,@v_vchPrefix,@v_vchSuffix)
			End
		Else
			Begin
				Update t_sw_running_swab_plan set running = @v_intRunning where running_id = @v_vchRunningID
			End

		Set @out_ErrorMessage = '0';
		Select @v_vchInboundOrderNumber AS inbound_order_number

	End Try
	Begin Catch
		SET @out_ErrorMessage = ERROR_MESSAGE();
	End Catch

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_sw_waste_water_analysis_report (modified 2024-11-08 13:34:17)
CREATE PROCEDURE [dbo].[usp_sw_waste_water_analysis_report]
(
 @in_itemNumber nvarchar(50) = null, 
 @in_requestDate nvarchar(10) = null
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @v_SupervisorName			NVARCHAR(200) = NULL,
			@v_SupervisorImageUrl		NVARCHAR(1000) = NULL,
			@v_ManagerName				NVARCHAR(200) = NULL,
			@v_ManagerImageUrl			NVARCHAR(1000) = NULL


	SELECT @v_SupervisorName = staff_signature_name,@v_SupervisorImageUrl = REPLACE(staff_signature_url,'..' ,'http://localhost/LIMS') FROM t_lims_staff_signature WHERE is_supervisor = 1;
	SELECT @v_ManagerName = staff_signature_name,@v_ManagerImageUrl = REPLACE(staff_signature_url,'..' ,'http://localhost/LIMS') FROM t_lims_staff_signature WHERE is_section_manager = 1;

	SELECT a.[waste_water_analysis_test_id]
      ,a.[waste_water_qaqc_scan_id]
      ,a.[manage_method_item_id]
      ,a.[result]
      ,a.[result_between]
      ,a.[remark]
      ,a.[create_by]
      ,a.[create_date]
      ,a.[update_by]
      ,a.[update_date]
      ,a.[rowversion]
      ,CASE WHEN ISNULL(a.[standard_result_between],'') = '' THEN a.[standard_result] ELSE ISNULL(a.[standard_result],'')+'-'+ISNULL(a.[standard_result_between],'') END AS [standard_result]
      ,a.[standard_result_between]
      ,a.[frequency_type]
      ,CASE WHEN ISNULL(a.[test_unit],'') = '' OR ISNULL(a.[test_unit],'') = 'None' THEN '' ELSE a.[test_unit] END AS [test_unit]
      ,a.[test_days]
	  ,CASE WHEN ISNULL(a.[prefix_limit],'') = '' OR ISNULL(a.[prefix_limit],'') = 'None' THEN '' ELSE a.[prefix_limit] END AS [prefix_limit]
      ,a.[analysis_group]
      ,a.[test_item_name]
      ,a.[tester_status]
      ,a.[reviewer_status]
      ,a.[supervisor_status]
      ,a.[is_tester_submit_remark]
      ,a.[is_reviewer_submit_remark]
      ,a.[is_supervisor_submit_remark]
      ,a.[report_sequence]
	  ,q.item_number
	  ,r.request_date
	  ,ISNULL(@v_SupervisorName,'')			AS supervisor_name
	  ,ISNULL(@v_SupervisorImageUrl,'')		AS supervisor_image
	  ,ISNULL(@v_ManagerName,'')			AS manger_name
	  ,ISNULL(@v_ManagerImageUrl,'')		AS manager_image
	  ,ISNULL(stf.staff_name,'')			AS staff_name
	  ,ISNULL(stf.staff_image,'')			AS staff_image
  FROM v_sw_waste_water_qaqc_analysis_test a
  INNER JOIN t_sw_waste_water_qaqc_scan q ON a.waste_water_qaqc_scan_id = q.waste_water_qaqc_scan_id
  INNER JOIN t_sw_waste_water_receive r ON q.waste_water_receive_id = r.waste_water_receive_id
  LEFT JOIN (
					SELECT DISTINCT s.staff_signature_name as staff_name,REPLACE(staff_signature_url,'..' ,'http://localhost/LIMS') as  staff_image,t.waste_water_qaqc_scan_id 
					from t_lims_staff_signature s LEFT JOIN t_sw_waste_water_qaqc_analysis_test t ON s.staff_name = t.is_tester_submit_by 
			  ) AS stf ON q.waste_water_qaqc_scan_id = stf.waste_water_qaqc_scan_id AND stf.waste_water_qaqc_scan_id IS NOT NULL
  WHERE q.item_number = @in_itemNumber AND r.request_date = @in_requestDate

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_sw_waste_water_receive_generate_running (modified 2024-07-02 09:48:13)
CREATE PROCEDURE [dbo].[usp_sw_waste_water_receive_generate_running]
	@in_dtpCreateDate			DATETIME,
	@out_ErrorMessage			NVARCHAR(500) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	Begin Try
		Declare @v_vchYear			VARCHAR(40)
		Declare	@v_vchMonth			NVARCHAR(2)
		Declare	@v_vchDay			NVARCHAR(2) 
		Declare	@v_vchPrefix		NVARCHAR(5)
		Declare	@v_vchSuffix		NVARCHAR(5)
		Declare	@v_vchFormat		NVARCHAR(10)
		Declare	@v_intRunning		INT
		Declare	@v_vchRunningID		VARCHAR(40)
		Declare	@v_vchInboundOrderNumber	NVARCHAR(50)

		IF @in_dtpCreateDate is null
			set @in_dtpCreateDate = GETDATE()

		Select @v_vchYear = DATEPART(YYYY,@in_dtpCreateDate)
		Select @v_vchMonth = DATEPART(MM,@in_dtpCreateDate)
		Select @v_vchDay = DATEPART(DD,@in_dtpCreateDate)

		Select @v_vchPrefix = ISNULL(value,'') from t_wms_rule where rule_code = 'PREFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchSuffix = ISNULL(value,'') from t_wms_rule where rule_code = 'SUFFIX_INBOUND_ORDER_FOR_RUNNING'
		Select @v_vchFormat = ISNULL(value,'0') from t_wms_rule where rule_code = 'FORMAT_INBOUND_ORDER_FOR_RUNNING'

		Select @v_vchRunningID = running_id,@v_intRunning = running from t_sw_running_waste_water_receive where [year] = @v_vchYear and [month] = @v_vchMonth and [day] = @v_vchDay

		If (@v_intRunning is null)
			Begin
				Set @v_intRunning = 0;
			End

		Set @v_intRunning = @v_intRunning + 1;
		SET @v_vchInboundOrderNumber = ISNULL(@v_vchPrefix,'') + @v_vchYear + RIGHT('00' + @v_vchMonth,2) + RIGHT('00' + @v_vchDay,2) + RIGHT(@v_vchFormat + CONVERT(NVARCHAR,@v_intRunning),LEN(@v_vchFormat)) + @v_vchSuffix;
		
		If (@v_vchRunningID is null)
			Begin
				Set @v_vchRunningID = NEWID();
				Insert into t_sw_running_waste_water_receive(year, month, day, running, prefix, sufix)
				Values(@v_vchYear,@v_vchMonth,@v_vchDay,@v_intRunning,@v_vchPrefix,@v_vchSuffix)
			End
		Else
			Begin
				Update t_sw_running_waste_water_receive set running = @v_intRunning where running_id = @v_vchRunningID
			End

		Set @out_ErrorMessage = '0';
		Select @v_vchInboundOrderNumber AS inbound_order_number

	End Try
	Begin Catch
		SET @out_ErrorMessage = ERROR_MESSAGE();
	End Catch

END
GO

-- ===== SQL_STORED_PROCEDURE: dbo.usp_transaction_log_master (modified 2020-07-30 17:33:10)
CREATE PROCEDURE [dbo].[usp_transaction_log_master]
(
	@in_vchApplicationID	VARCHAR(40),
	@in_vchTranType			NVARCHAR(20),
	@in_vchSubTranType		NVARCHAR(20),
	@in_vchUdf1				NVARCHAR(100),
	@in_vchUdf2				NVARCHAR(100),
	@in_vchUdf3				NVARCHAR(100),
	@in_vchUdf4				NVARCHAR(100),
	@in_vchUserID			NVARCHAR(25)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @v_vchStartTime			DATETIME,
			@v_vchLogDescription	NVARCHAR(100),
			@v_vchApplicationName	NVARCHAR(100)

	SET @v_vchStartTime = GETDATE()
	EXEC usp_get_application_name @in_vchApplicationID,@v_vchApplicationName OUTPUT
	SELECT @v_vchLogDescription = description FROM t_com_transaction WHERE tran_type = @in_vchTranType AND sub_tran_type = @in_vchSubTranType AND is_active = 'YES'
	
	IF (@in_vchUdf1 = '')
		SET @in_vchUdf1 = NULL
	IF (@in_vchUdf2 = '')
		SET @in_vchUdf2 = NULL
	IF (@in_vchUdf3 = '')
		SET @in_vchUdf3 = NULL
	IF (@in_vchUdf4 = '')
		SET @in_vchUdf4 = NULL

	INSERT INTO [dbo].[t_com_tran_log]
           ([tran_id]
           ,[app_id]
           ,[tran_type]
           ,[sub_tran_type]
           ,[app_name]
           ,[description]
           ,[start_tran_datetime]
           ,[end_tran_datetime]
           ,[quantity]
           ,[user_id]
           ,[udf_1]
           ,[udf_2]
		   ,[udf_3]
		   ,[udf_4]
           ,[device]
           ,[create_date]
           ,[create_by])
     VALUES ( NEWID()
			 ,@in_vchApplicationID
			 ,@in_vchTranType
			 ,@in_vchSubTranType
			 ,@v_vchApplicationName
			 ,@v_vchLogDescription
			 ,@v_vchStartTime
			 ,GETDATE()
			 ,0
			 ,@in_vchUserID
			 ,@in_vchUdf1	
			 ,@in_vchUdf2	
			 ,@in_vchUdf3	
			 ,@in_vchUdf4
			 ,NULL
			 ,GETDATE()
			 ,@in_vchUserID
		   )
END
GO

-- ===== SQL_TABLE_VALUED_FUNCTION: dbo.SplitString (modified 2019-11-28 10:29:30)
CREATE FUNCTION [dbo].[SplitString] 
(
    -- Add the parameters for the function here
    @myString	 NVARCHAR(MAX),
    @deliminator NVARCHAR(MAX)
)
RETURNS 
@ReturnTable TABLE 
(
    -- Add the column definitions for the TABLE variable here
    [id] [int] IDENTITY(1,1) NOT NULL,
    [part] [nvarchar](MAX) NULL
)
AS
BEGIN
        DECLARE @iSpaces	INT
        DECLARE @part		NVARCHAR(MAX)

        --initialize spaces
        SELECT @iSpaces = CHARINDEX(@deliminator,@myString,0)
        WHILE @iSpaces > 0

        BEGIN
            SELECT @part = SUBSTRING(@myString,0,CHARINDEX(@deliminator,@myString,0))

            INSERT INTO @ReturnTable(part)
            SELECT @part

			SELECT @myString = SUBSTRING(@mystring,CHARINDEX(@deliminator,@myString,0)+ LEN(@deliminator),LEN(@myString) - CHARINDEX('',@myString,0))


            SELECT @iSpaces = CHARINDEX(@deliminator,@myString,0)
        END

        --IF LEN(@myString) > 0
            INSERT INTO @ReturnTable
            SELECT @myString

    RETURN 
END
GO

-- ===== SQL_TABLE_VALUED_FUNCTION: dbo.fn_calculator_volume (modified 2019-11-28 10:29:30)
CREATE FUNCTION [dbo].[fn_calculator_volume]
(		
	@in_vchItemMasterID	VARCHAR(40), 
	@in_fltQuantity		FLOAT,
	@in_vchUOMPrompt	NVARCHAR(40)
)

RETURNS @calculatorTable TABLE
(
    volume	INT,
    weight	INT 
)
AS
BEGIN
	DECLARE
		@v_intQuantityForCalculator	INT,
		@v_fltSumVolume				FLOAT = 0,
		@v_fltSumWeight				FLOAT = 0,

		@v_fltWidth					FLOAT = 0,
		@v_fltHeight				FLOAT = 0,
		@v_fltLength				FLOAT = 0,
		@v_fltWeight				FLOAT = 0

	
		--กำหนดให้เป็นจำนวนเต็มปัดเศษขึ้น
		SET @v_intQuantityForCalculator = CAST(CEILING(@in_fltQuantity) AS INT)	
		SELECT TOP 1 @v_fltWidth = ISNULL(width,0)
			,@v_fltHeight = ISNULL(height,0)
			,@v_fltLength = ISNULL([length],0)
			,@v_fltWeight = ISNULL([weight],0)
		FROM t_wms_item_uom
		WHERE item_master_id = @in_vchItemMasterID
		AND uom_prompt = @in_vchUOMPrompt
		AND is_active = 'YES'

		IF (@@ROWCOUNT > 0)
		BEGIN
			SET @v_fltSumVolume = (@v_fltHeight * @v_fltLength * @v_fltWeight) * @v_intQuantityForCalculator -- (กว้าง * ยาว * สูง) * จำนวน
			SET @v_fltSumWeight = @v_fltWeight * @v_intQuantityForCalculator
		END

		INSERT INTO @calculatorTable (volume,weight) VALUES (@v_fltSumVolume,@v_fltSumWeight)
		RETURN;
END
GO

-- ===== SQL_TRIGGER: dbo.tr_create_transaction_for_warehouse (modified 2021-05-25 15:38:07)
-- =============================================
-- Author:		Wuttichai K.
-- Create date: 2013-05-23
-- Description:	Insert Transaction Rule
-- =============================================
CREATE TRIGGER [dbo].[tr_create_transaction_for_warehouse]
   ON  [dbo].[t_wms_wh]
   AFTER INSERT
AS 
BEGIN
	SET NOCOUNT ON;

	declare @v_vchWarehouse			NVARCHAR(25),
			@v_vchApplicationID		NVARCHAR(40),
			@v_vchTranType			NVARCHAR(20),
			@v_vchSubTranType		NVARCHAR(20),
			@v_vchDescription		NVARCHAR(100),
			@v_vchTranLog			NVARCHAR(50),
			@v_vchProcessLog		NVARCHAR(50),
			@v_vchWinEventViewer	NVARCHAR(50),
			@v_vchHostInterfaceManager	NVARCHAR(50),
			@v_vchTnterfaceImmediate	NVARCHAR(3),
			@v_vchInterfaceWhenTran		NVARCHAR(10),
			@v_vchIsActive			NVARCHAR(3),
	 
			-- Error handling variables
			@v_intSqlErrorNumber    INTEGER,
			@v_intSqlErrorLine		INTEGER,
			@v_intSqlErrorState		INTEGER,
			@v_intSqlErrorSeverity	INTEGER,
			@v_vchSqlErrorMessage	NVARCHAR(2048),
			@v_vchSqlErrorProcedure NVARCHAR(200),  
			@v_vchProcessData1		NVARCHAR(1000),
			@v_vchProcessData2		NVARCHAR(1000),
			@v_vchProcessData3		NVARCHAR(1000),
			@v_vchProcessData4		NVARCHAR(1000),
			@v_nRowCount            INTEGER,
			@v_nErrorNumber			INTEGER,
			@v_vchMessage           NVARCHAR(500),
			@v_vchErrorNumber       NVARCHAR(25)
    	
	select @v_vchWarehouse = wh_id from inserted;
	
	Begin Try
		Begin Transaction;
			declare cursorWHTransaction cursor for
				select distinct app_id, tran_type, sub_tran_type, [description], tran_log, process_log, win_event_viewer, host_interface_manager, interface_immediate, interface_when_tran, is_active
				from t_com_transaction 
			open cursorWHTransaction;
			fetch cursorWHTransaction into @v_vchApplicationID,@v_vchTranType,@v_vchSubTranType,@v_vchDescription,@v_vchTranLog,@v_vchProcessLog,@v_vchWinEventViewer,@v_vchHostInterfaceManager,@v_vchTnterfaceImmediate,@v_vchInterfaceWhenTran,@v_vchIsActive
			
			While @@FETCH_STATUS = 0
				Begin
					insert into t_com_transaction(app_id, wh_id, tran_type, sub_tran_type, [description], tran_log, process_log, win_event_viewer, host_interface_manager, interface_immediate, interface_when_tran, is_active, create_by)
					values(@v_vchApplicationID,@v_vchWarehouse,@v_vchTranType,@v_vchSubTranType,@v_vchDescription,@v_vchTranLog,@v_vchProcessLog,@v_vchWinEventViewer,@v_vchHostInterfaceManager,@v_vchTnterfaceImmediate,@v_vchInterfaceWhenTran,@v_vchIsActive,'TRIGER')
					
					fetch next from cursorWHTransaction into @v_vchApplicationID,@v_vchTranType,@v_vchSubTranType,@v_vchDescription,@v_vchTranLog,@v_vchProcessLog,@v_vchWinEventViewer,@v_vchHostInterfaceManager,@v_vchTnterfaceImmediate,@v_vchInterfaceWhenTran,@v_vchIsActive
				End
		Commit Transaction;
		close cursorWHTransaction;
		deallocate cursorWHTransaction;
	End Try
	Begin Catch
		close cursorWHTransaction;
		deallocate cursorWHTransaction;
		Rollback Transaction;
		
		SELECT
			@v_intSqlErrorNumber = ERROR_NUMBER(),
			@v_vchSqlErrorMessage = ERROR_MESSAGE(),
			@v_intSqlErrorState = ERROR_STATE(),
			@v_intSqlErrorSeverity = ERROR_SEVERITY(),
			@v_intSqlErrorLine = ERROR_LINE(),
			@v_vchSqlErrorProcedure = ERROR_PROCEDURE()
			
		SET @v_vchMessage = 'SQL Error Message: ['+ltrim(rtrim(ISNULL(@v_vchSqlErrorMessage, '')))+']'  
		SET @v_vchProcessData1 = 'SQL Error Number: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorNumber, 10), ''))) +']'  
							+'SQL Error Line: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorLine,10), '')))+']' 
							+'SQL Error State: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorState,10), '')))+']' 
							+'SQL Error Severity: ['+ltrim(rtrim(ISNULL(STR(@v_intSqlErrorSeverity,10), '')))+']' 
							+'SQL Error Procedure: ['+ltrim(rtrim(ISNULL(@v_vchSqlErrorProcedure, '')))+']' 
		SET  @v_vchProcessData2 = @v_vchSqlErrorMessage
		SET  @v_vchProcessData3 = ''
		SET  @v_vchProcessData4 = ''

		INSERT INTO [dbo].[t_com_process_log]
			   ([app_id],[log_type],[warehouse],[device],[process]
			   ,[process_datetime],[data_1],[data_2],[data_3],[data_4]
			   ,[message],[create_date],[create_by])
		 VALUES
		 		(left(ISNULL(@v_vchApplicationID, 'NO APP ID'), 40),  'NO LOG TYPE'
				, left(ISNULL(@v_vchWarehouse, 'NO WH DEFINED'), 25), 'NO DEVICE'
				, left(ISNULL('tr_create_transaction_for_warehouse', 'NO PROCESS/OBJECT'), 50)
				, getdate(),ISNULL(left(@v_vchProcessData1, 1000), 'NO DATA FOR DATA1')
				, left(@v_vchProcessData2, 1000),left(@v_vchProcessData3, 1000),left(@v_vchProcessData4, 1000)
				,left(ISNULL(@v_vchMessage, 'Part of the SQL Server Message is returning NULL' ), 100)
				, getdate(),'TRIGER')
						
	End Catch
END
GO

-- ===== SQL_TRIGGER: dbo.trg_t_sw_lab_chemical_bod_Insert (modified 2026-04-07 15:27:08)
-- Created by GitHub Copilot in SSMS - review carefully before executing
-- Combined triggers for BOD, COD, and Oil with daily insert restriction
-- Using CREATE OR ALTER for reusability

-- ============================================
-- Trigger 1: BOD - Insert once per day
-- ============================================
CREATE   TRIGGER trg_t_sw_lab_chemical_bod_Insert
ON dbo.t_sw_lab_chemical_bod
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.t_iqc_standard_bod (
        receive_date,
        bod_do_meter_no,
        bod_incubator_no,
        bod_standard_bottle_in,
        bod_standard_bottle_out,
        bod_standard_bottle_no,
        bod_standard_volume,
        bod_standard_dilution,
        bod_standard_do0_value,
        bod_standard_do0_temp,
        bod_standard_do5_value,
        bod_standard_do5_temp,
        bod_standard_do_diff,
        bod_standard_calculate_value,
        bod_blank_bottle_no,
        bod_blank_volume,
        bod_blank_dilution,
        bod_blank_do0_value,
        bod_blank_do0_temp,
        bod_blank_do5_value,
        bod_blank_do5_temp,
        bod_blank_do_diff,
        test_by,
        test_date,
        remark
    )
    SELECT 
        i.receive_date,
        i.bod_do_meter_no,
        i.bod_incubator_no,
        i.bod_standard_bottle_in,
        i.bod_standard_bottle_out,
        i.bod_standard_bottle_no,
        i.bod_standard_volume,
        i.bod_standard_dilution,
        i.bod_standard_do0_value,
        i.bod_standard_do0_temp,
        i.bod_standard_do5_value,
        i.bod_standard_do5_temp,
        i.bod_standard_do_diff,
        i.bod_standard_calculate_value,
        i.bod_blank_bottle_no,
        i.bod_blank_volume,
        i.bod_blank_dilution,
        i.bod_blank_do0_value,
        i.bod_blank_do0_temp,
        i.bod_blank_do5_value,
        i.bod_blank_do5_temp,
        i.bod_blank_do_diff,
        i.test_by,
        i.test_date,
        i.remark
    FROM inserted i
    WHERE NOT EXISTS (
        SELECT 1 
        FROM dbo.t_iqc_standard_bod t
        WHERE t.receive_date = i.receive_date
    );
END;
GO

-- ===== SQL_TRIGGER: dbo.trg_t_sw_lab_chemical_cod_Insert (modified 2026-04-07 15:27:08)
-- ============================================
-- Trigger 2: COD - Insert once per day
-- ============================================
CREATE   TRIGGER trg_t_sw_lab_chemical_cod_Insert
ON dbo.t_sw_lab_chemical_cod
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.t_iqc_standard_cod (
        receive_date,
        cod_curve_0,
        cod_curve_15,
        cod_curve_30,
        cod_curve_45,
        cod_curve_60,
        cod_curve_90,
        cod_curve_r2,
        cod_standard_volume,
        cod_standard_dilution,
        cod_standard_ml_tested,
        cod_standard_1,
        cod_standard_2,
        cod_standard_3,
        cod_standard_avg,
        test_by,
        test_date,
        remark
    )
    SELECT 
        i.receive_date,
        i.cod_curve_0,
        i.cod_curve_15,
        i.cod_curve_30,
        i.cod_curve_45,
        i.cod_curve_60,
        i.cod_curve_90,
        i.cod_curve_r2,
        i.cod_standard_volume,
        i.cod_standard_dilution,
        i.cod_standard_ml_tested,
        i.cod_standard_1,
        i.cod_standard_2,
        i.cod_standard_3,
        i.cod_standard_avg,
        i.test_by,
        i.test_date,
        i.remark
    FROM inserted i
    WHERE NOT EXISTS (
        SELECT 1 
        FROM dbo.t_iqc_standard_cod t
        WHERE t.receive_date = i.receive_date
    );
END;
GO

-- ===== SQL_TRIGGER: dbo.trg_t_sw_lab_chemical_oil_Insert (modified 2026-04-07 15:27:08)
-- ============================================
-- Trigger 3: Oil - Insert once per day
-- ============================================
CREATE   TRIGGER trg_t_sw_lab_chemical_oil_Insert
ON dbo.t_sw_lab_chemical_oil
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.t_iqc_standard_oil (
        receive_date,
        oil_analyzer_no,
        oil_standard_value,
        oil_standard_ppm_value,
        test_by,
        test_date,
        remark
    )
    SELECT 
        i.receive_date,
        i.oil_analyzer_no,
        i.oil_standard_value,
        i.oil_standard_ppm_value,
        i.test_by,
        i.test_date,
        i.remark
    FROM inserted i
    WHERE NOT EXISTS (
        SELECT 1 
        FROM dbo.t_iqc_standard_oil t
        WHERE t.receive_date = i.receive_date
    );
END;
GO

-- ===== VIEW: dbo.V_lims_item_analysis_method (modified 2022-06-10 12:09:51)
CREATE VIEW dbo.V_lims_item_analysis_method
AS
SELECT dbo.t_wms_wh.wh_name, dbo.t_wms_item.item_number, dbo.t_wms_supplier.supplier_code, dbo.t_wms_item_rm.item_rm_code, dbo.t_wms_item_rm.item_rm_name, dbo.t_lims_analysis_method.analysis_group, 
                  dbo.t_lims_analysis_method.test_item_name, dbo.t_lims_analysis_method.test_method_name, dbo.t_lims_manage_method_item.frequency_type, dbo.t_lims_prefix_limit.prefix_limit, dbo.t_lims_manage_method_item.standard_result, 
                  dbo.t_lims_manage_method_item.standard_result_between, dbo.t_lims_manage_method_item.test_unit, dbo.t_lims_manage_method_item.test_days
FROM     dbo.t_wms_item INNER JOIN
                  dbo.t_wms_item_rm ON dbo.t_wms_item.item_master_id = dbo.t_wms_item_rm.item_master_id INNER JOIN
                  dbo.t_wms_wh_item ON dbo.t_wms_item.item_master_id = dbo.t_wms_wh_item.item_master_id INNER JOIN
                  dbo.t_wms_wh ON dbo.t_wms_wh_item.wh_master_id = dbo.t_wms_wh.wh_master_id INNER JOIN
                  dbo.t_lims_manage_method_item ON dbo.t_wms_item_rm.item_rm_id = dbo.t_lims_manage_method_item.item_rm_id INNER JOIN
                  dbo.t_lims_analysis_method ON dbo.t_lims_manage_method_item.analysis_method_id = dbo.t_lims_analysis_method.analysis_method_id INNER JOIN
                  dbo.t_lims_prefix_limit ON dbo.t_lims_manage_method_item.prefix_limit_id = dbo.t_lims_prefix_limit.prefix_limit_id INNER JOIN
                  dbo.t_wms_supplier ON dbo.t_wms_item_rm.supplier_id = dbo.t_wms_supplier.supplier_id AND dbo.t_lims_manage_method_item.supplier_id = dbo.t_wms_supplier.supplier_id
GO

-- ===== VIEW: dbo.v_Excel_OutboundStatus (modified 2019-11-27 18:29:05)
CREATE VIEW [dbo].[v_Excel_OutboundStatus]
AS
SELECT        wh_id, outbound_order_number, owner_code, order_type, order_status, order_date, create_date, create_by, loading_date_actual, ship_date_actual, close_date, close_by, cancel_date, cancel_by, 
                         customer_order_number, customer_purchase_order, customer_code, customer_name
FROM            dbo.v_wms_outbound_master
WHERE        (create_date >= { fn NOW() } - 2)
GO

-- ===== VIEW: dbo.v_inv_reserve_sample_label (modified 2026-09-02 22:30:41)
/* One row per sample, carrying its pack. The report groups by pack_id: the QR
   and the header come from the pack, the body lists these rows. */
CREATE VIEW dbo.v_inv_reserve_sample_label
AS
SELECT
    p.pack_id,
    p.pack_no,
    /* what the QR encodes - the pack, so one scan tells you the whole bag */
    CAST(p.pack_id AS varchar(50))              AS qr_code,
    p.location_code,
    p.location_group_code,
    g.location_group_name,
    p.receive_date                              AS pack_receive_date,
    p.item_count,
    p.pack_status,

    s.reserve_sample_id,
    s.module_code,
    s.item_code,
    s.item_name,
    s.item_number,
    s.lot_number,
    s.receive_date,
    s.expiry_date,
    s.expiry_date_text,
    s.mfg_date,
    /* the amount actually in the bag now, not the amount received (R2.4) */
    s.qty_balance                               AS qty,
    s.reserve_unit                              AS uom,
    s.sample_status,
    s.supplier_name,
    s.wh_id
FROM dbo.t_inv_reserve_pack p
JOIN dbo.t_inv_reserve_sample s ON s.pack_id = p.pack_id
LEFT JOIN dbo.t_inv_location_group g ON g.location_group_id = p.location_group_id
WHERE p.is_active = 'YES' AND s.is_active = 'YES';
GO

-- ===== VIEW: dbo.v_lims_bulk_excel_sensory_appearance_summary (modified 2022-11-25 11:52:13)
CREATE VIEW [dbo].[v_lims_bulk_excel_sensory_appearance_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_bulk_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_bulk_lab_id]
       sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_bulk_lab_sensory_appearance sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as normal
  FROM t_lims_bulk_lab_sensory_appearance
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_bulk_id = N.qaqc_scan_bulk_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as abnormal
  FROM t_lims_bulk_lab_sensory_appearance
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_bulk_id = A.qaqc_scan_bulk_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_bulk_excel_sensory_flavor_summary (modified 2022-11-25 11:56:51)
CREATE VIEW [dbo].[v_lims_bulk_excel_sensory_flavor_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_bulk_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_bulk_lab_id]
       sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_bulk_lab_sensory_flavor sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as normal
  FROM t_lims_bulk_lab_sensory_flavor
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_bulk_id = N.qaqc_scan_bulk_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as abnormal
  FROM t_lims_bulk_lab_sensory_flavor
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_bulk_id = A.qaqc_scan_bulk_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_bulk_excel_sensory_odour_summary (modified 2022-11-25 11:56:52)
CREATE VIEW [dbo].[v_lims_bulk_excel_sensory_odour_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_bulk_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_bulk_lab_id]
       sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_bulk_lab_sensory_odour sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as normal
  FROM t_lims_bulk_lab_sensory_odour
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_bulk_id = N.qaqc_scan_bulk_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as abnormal
  FROM t_lims_bulk_lab_sensory_odour
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_bulk_id = A.qaqc_scan_bulk_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_bulk_excel_sensory_summary (modified 2022-11-25 11:56:54)
CREATE VIEW [dbo].[v_lims_bulk_excel_sensory_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_bulk_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_bulk_lab_id]
       sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_bulk_lab_sensory sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as normal
  FROM t_lims_bulk_lab_sensory
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_bulk_id = N.qaqc_scan_bulk_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_bulk_id]
      ,[status]
	  ,COUNT(sensory_bulk_lab_id) as abnormal
  FROM t_lims_bulk_lab_sensory
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_bulk_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_bulk_id = A.qaqc_scan_bulk_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_bulk_inbound_qr_code (modified 2023-02-03 11:55:03)
CREATE VIEW [dbo].[v_lims_bulk_inbound_qr_code]
AS
SELECT T.* 
,analysis.analysis_item
,analysis.amount
,T.inbound_order_number+'|'+T.wh_id+'|'+ISNULL(T.line,'')+'|'+T.item_number+'|'+T.lot_number+'|'+CONVERT(NVARCHAR,T.mfg_date,103)+'|'+ CONVERT(NVARCHAR,CONVERT(date,T.expiry_date),103)+'|'+analysis.amount+'|'+analysis.analysis_item AS QR

FROM
(
SELECT 

rb.receipt_detail_id
,rb.inbound_order_number
,rb.receive_date
,rb.wh_id
,rb.item_master_id
,rb.item_number
,rb.line
,rb.lot_number
,rb.qty_received
,CONVERT(date,rb.expiry_date) as expiry_date
,rb.mfg_date
,itm.description
,rm.is_chemical
,rm.is_microbio
,rm.is_physical
,rm.is_reserve
,rm.is_sensory
,rm.chemical_name
,rm.microbio_name
,rm.physical_name
,rm.reserve_name
,rm.sensory_name
,rm.chemical_unit
,rm.microbio_unit
,rm.physical_unit
,rm.reserve_unit
,rm.sensory_unit
,rb.shift

,CASE WHEN rb.line IS NULL THEN ROW_NUMBER() OVER(Partition by rb.item_master_id,rb.supplier_id, CAST(rb.mfg_date AS VARCHAR(10)) ORDER BY rb.mfg_date,rb.lot_number ) ELSE  ROW_NUMBER() OVER(Partition by rb.item_master_id,rb.supplier_id,rb.line, CAST(rb.mfg_date AS VARCHAR(10)) ORDER BY rb.mfg_date,rb.lot_number ) END AS sequence_lot_day
FROM t_lims_inbound_receive_bulk rb 
INNER JOIN t_wms_item itm ON rb.item_master_id = itm.item_master_id
INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
) AS T 
INNER JOIN 
(
SELECT item_master_id ,'Chemical' AS analysis_item ,chemical_name + ' ' + chemical_unit AS amount FROM t_wms_item_rm WHERE is_chemical = 1 
UNION
SELECT item_master_id ,'Microbio' AS analysis_item ,microbio_name + ' ' + microbio_unit AS amount FROM t_wms_item_rm WHERE is_microbio = 1 
UNION
SELECT item_master_id ,'Physical' AS analysis_item ,physical_name + ' ' + physical_unit AS amount FROM t_wms_item_rm WHERE is_physical = 1 
UNION
SELECT item_master_id ,'Reserve' AS analysis_item ,reserve_name + ' ' + reserve_unit AS amount FROM t_wms_item_rm WHERE is_reserve = 1 
UNION
SELECT item_master_id ,'Sensory' AS analysis_item ,sensory_name + ' ' + sensory_unit AS amount FROM t_wms_item_rm WHERE is_sensory = 1
UNION 
SELECT DISTINCT rm.item_master_id as item_master_id,'Chemical_Mix' AS analysis_item ,'-' AS amount
  FROM t_wms_item_rm rm 
  INNER JOIN t_lims_manage_method_item method ON rm.item_rm_id = method.item_rm_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  WHERE method.frequency_type = '1/D' and analysis.analysis_group = 'Chemical'
  UNION 
SELECT DISTINCT rm.item_master_id as item_master_id,'Microbio_Mix' AS analysis_item ,'-' AS amount
  FROM t_wms_item_rm rm 
  INNER JOIN t_lims_manage_method_item method ON rm.item_rm_id = method.item_rm_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  WHERE method.frequency_type = '1/D' and analysis.analysis_group = 'Micro'

) analysis ON T.item_master_id = analysis.item_master_id

Where (analysis_item not like '%_Mix') OR (analysis_item like '%_Mix' and sequence_lot_day = 1 and wh_id IN ('SP1','SP2'))
GO

-- ===== VIEW: dbo.v_lims_bulk_inbound_qr_code_with_header (modified 2022-12-08 11:00:04)
CREATE VIEW [dbo].[v_lims_bulk_inbound_qr_code_with_header]
AS
SELECT 

rb.receipt_detail_id
,rb.inbound_order_number
,rb.receive_date
,rb.wh_id
,rb.item_master_id
,rb.item_number
,rb.line
,rb.lot_number
,rb.qty_received
,CONVERT(date,rb.expiry_date) as expiry_date
,rb.mfg_date
,itm.description
,rm.is_chemical
,rm.is_microbio
,rm.is_physical
,rm.is_reserve
,rm.is_sensory
,rm.chemical_name
,rm.microbio_name
,rm.physical_name
,rm.reserve_name
,rm.sensory_name
,rm.chemical_unit
,rm.microbio_unit
,rm.physical_unit
,rm.reserve_unit
,rm.sensory_unit
,analysis.analysis_item
,analysis.amount
,rb.shift
,rb.inbound_order_number+'|'+rb.wh_id+'|'+ISNULL(rb.line,'')+'|'+itm.item_number+'|'+rb.lot_number+'|'+CONVERT(NVARCHAR,rb.mfg_date,103)+'|'+ CONVERT(NVARCHAR,CONVERT(date,rb.expiry_date),103)+'|'+analysis.amount+'|'+ISNULL(analysis.analysis_item,'-') AS QR
FROM t_lims_inbound_receive_bulk rb 
INNER JOIN t_wms_item itm ON rb.item_master_id = itm.item_master_id
INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
INNER JOIN 
(
SELECT item_master_id, CASE WHEN ISNULL(analysis_item,'') <> '' THEN substring(analysis_item, 1, len(analysis_item)-1) ELSE '' END AS analysis_item, '-' as amount
FROM
(
SELECT item_master_id ,

CASE WHEN is_Chemical = 1 THEN 'Chemical,'  ELSE '' END + 
CASE WHEN is_Microbio = 1 THEN 'Microbio,'  ELSE '' END +
CASE WHEN is_Physical = 1 THEN 'Physical,'  ELSE '' END +
CASE WHEN is_Reserve = 1 THEN 'Reserve,'	ELSE '' END +
CASE WHEN is_Sensory = 1 THEN 'Sensory,'    ELSE '' END

AS analysis_item ,chemical_name + ' ' + chemical_unit AS amount FROM t_wms_item_rm 
) AS T
UNION
SELECT item_master_id ,'Chemical' AS analysis_item ,chemical_name + ' ' + chemical_unit AS amount FROM t_wms_item_rm WHERE is_chemical = 1 
UNION
SELECT item_master_id ,'Microbio' AS analysis_item ,microbio_name + ' ' + microbio_unit AS amount FROM t_wms_item_rm WHERE is_microbio = 1 
UNION
SELECT item_master_id ,'Physical' AS analysis_item ,physical_name + ' ' + physical_unit AS amount FROM t_wms_item_rm WHERE is_physical = 1 
UNION
SELECT item_master_id ,'Reserve' AS analysis_item ,reserve_name + ' ' + reserve_unit AS amount FROM t_wms_item_rm WHERE is_reserve = 1 
UNION
SELECT item_master_id ,'Sensory' AS analysis_item ,sensory_name + ' ' + sensory_unit AS amount FROM t_wms_item_rm WHERE is_sensory = 1 
) analysis ON rb.item_master_id = analysis.item_master_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_analysis (modified 2022-12-01 13:21:30)
CREATE VIEW [dbo].[v_lims_bulk_lab_analysis]
AS
SELECT DISTINCT qaqc.qaqc_scan_bulk_id
      ,qaqc.receipt_detail_id
      ,qaqc.item_number
      ,qaqc.item_rm_code
      ,qaqc.item_rm_name
      ,qaqc.lot_number
      ,qaqc.expiry_date
      ,qaqc.mfg_date
	  ,qaqc.microbio_plate_no
	  ,inb.receive_date
	  ,inb.item_master_id
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,ISNULL(lab.status,'PENDING') AS status
	  ,cat.item_category
	  --,submit.analysis_group
	  --,submit.tester_remain
	  --,submit.reviewer_remain
	  --,submit.supervisor_remain
	  --,lab.test_by
   --   ,lab.test_date
   --   ,lab.remark
   --   ,lab.inspection_appearance_dry
   --   ,lab.inspection_appearance_moist
   --   ,lab.inspection_color_weaker
   --   ,lab.inspection_color_darker
   --   ,lab.inspection_odour_weaker
   --   ,lab.inspection_odour_darker
   --   ,lab.inspection_taste_weaker
   --   ,lab.inspection_taste_darker
   --   ,lab.solution_appearance_liquid
   --   ,lab.solution_appearance_concentrated
   --   ,lab.solution_color_weaker
   --   ,lab.solution_color_darker
   --   ,lab.solution_odour_weaker
   --   ,lab.solution_odour_darker
   --   ,lab.solution_taste_weaker
   --   ,lab.solution_taste_darker
  FROM t_lims_qaqc_scan_bulk qaqc
  INNER JOIN t_lims_inbound_receive_bulk inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN  ( SELECT *,ROW_NUMBER() OVER (PARTITION BY qaqc_scan_bulk_id ORDER BY test_date desc) AS row_use FROM t_lims_bulk_lab_sensory 
  ) AS lab ON qaqc.qaqc_scan_bulk_id = lab.qaqc_scan_bulk_id AND lab.row_use = 1
  --LEFT JOIN
  --(
  --SELECT 
  --     test.qaqc_scan_id
  --    ,analysis.analysis_group
	 -- ,COUNT(test.qaqc_scan_id) as total
  --    ,COUNT(test.qaqc_scan_id) - COUNT(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE NULL END) as tester_remain
	 -- ,COUNT(test.qaqc_scan_id) - COUNT(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE NULL END) as reviewer_remain
	 -- ,COUNT(test.qaqc_scan_id) - COUNT(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE NULL END) as supervisor_remain
  --FROM t_lims_qaqc_analysis_test  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  --INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  --GROUP BY test.qaqc_scan_id,analysis.analysis_group
  --)
  --AS submit ON qaqc.qaqc_scan_id = submit.qaqc_scan_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_analysis_chemical (modified 2022-11-24 14:58:30)
CREATE VIEW [dbo].[v_lims_bulk_lab_analysis_chemical]
AS
SELECT lab.[qaqc_scan_bulk_id]
      ,lab.[receipt_detail_id]
      ,lab.[item_number]
      ,lab.[item_rm_code]
      ,lab.[item_rm_name]
      ,lab.[lot_number]
      ,lab.[expiry_date]
      ,lab.[mfg_date]
      ,lab.[receive_date]
      ,lab.[item_master_id]
      ,lab.[is_chemical]
      ,lab.[is_microbio]
      ,lab.[is_packaging_inspection]
      ,lab.[is_physical]
      ,lab.[is_reserve]
      ,lab.[is_sensory]
      ,lab.[status]
	  ,lab.[item_category]
	  --,chemical.receiver_no
	  --,chemical.beaker_no
	  --,chemical.test_by
	  --,chemical.test_date
	  --,lab.analysis_group
	  --,lab.tester_remain
	  --,lab.reviewer_remain
	  --,lab.supervisor_remain
  FROM v_lims_bulk_lab_analysis lab
--  LEFT JOIN
--  (
--	SELECT qaqc_scan_id,fat_receiver_no AS receiver_no,fat_beaker_no as beaker_no, test_by, test_date FROM t_lims_lab_chemical_fat
--	UNION
--	SELECT qaqc_scan_id,islb_crusible_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_islb
--	UNION
--	SELECT qaqc_scan_id,lod_receiver_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_lod
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_brix
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_kf
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_msg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_nacl
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ntg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ph
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_pt
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_sd
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_tsugar
--) AS chemical ON lab.qaqc_scan_id = chemical.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_analysis_chemical_with_submit (modified 2022-11-24 15:08:07)
CREATE VIEW [dbo].[v_lims_bulk_lab_analysis_chemical_with_submit]
AS
SELECT lab.[qaqc_scan_bulk_id]
      ,lab.[receipt_detail_id]
      ,lab.[item_number]
      ,lab.[item_rm_code]
      ,lab.[item_rm_name]
      ,lab.[lot_number]
      ,lab.[expiry_date]
      ,lab.[mfg_date]
      ,lab.[receive_date]
      ,lab.[item_master_id]
      ,lab.[is_chemical]
      ,lab.[is_microbio]
      ,lab.[is_packaging_inspection]
      ,lab.[is_physical]
      ,lab.[is_reserve]
      ,lab.[is_sensory]
      ,lab.[status]
	  ,lab.[item_category]
	  --,chemical.receiver_no
	  --,chemical.beaker_no
	  --,chemical.test_by
	  --,chemical.test_date
	  ,lab.analysis_group
	  ,lab.tester_submit
	  ,lab.reviewer_submit
	  ,lab.supervisor_submit
	  ,lab.qc_center_scan_by
	  ,lab.qc_center_scan_date
	  ,lab.qc_center_status
	  ,lab.ref_ex_lot
  FROM v_lims_bulk_lab_analysis_with_submit lab
--  LEFT JOIN
--  (
--	SELECT qaqc_scan_id,fat_receiver_no AS receiver_no,fat_beaker_no as beaker_no, test_by, test_date FROM t_lims_lab_chemical_fat
--	UNION
--	SELECT qaqc_scan_id,islb_crusible_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_islb
--	UNION
--	SELECT qaqc_scan_id,lod_receiver_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_lod
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_brix
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_kf
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_msg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_nacl
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ntg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ph
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_pt
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_sd
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_tsugar
--) AS chemical ON lab.qaqc_scan_id = chemical.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_analysis_with_submit (modified 2023-02-01 15:58:07)
CREATE VIEW [dbo].[v_lims_bulk_lab_analysis_with_submit]
AS
SELECT DISTINCT qaqc.qaqc_scan_bulk_id
      ,qaqc.receipt_detail_id
      ,qaqc.item_number
      ,qaqc.item_rm_code
      ,qaqc.item_rm_name
      ,qaqc.lot_number
      ,qaqc.expiry_date
      ,qaqc.mfg_date
	  ,qaqc.microbio_plate_no
	  ,inb.receive_date
	  ,inb.item_master_id
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,ISNULL(lab.status,'PENDING') AS status
	  ,cat.item_category
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,qaqc.qc_center_scan_by
	  ,qaqc.qc_center_scan_date
	  ,qaqc.qc_center_status
	  ,inb.ref_ex_lot
	  --,lab.test_by
   --   ,lab.test_date
   --   ,lab.remark
   --   ,lab.inspection_appearance_dry
   --   ,lab.inspection_appearance_moist
   --   ,lab.inspection_color_weaker
   --   ,lab.inspection_color_darker
   --   ,lab.inspection_odour_weaker
   --   ,lab.inspection_odour_darker
   --   ,lab.inspection_taste_weaker
   --   ,lab.inspection_taste_darker
   --   ,lab.solution_appearance_liquid
   --   ,lab.solution_appearance_concentrated
   --   ,lab.solution_color_weaker
   --   ,lab.solution_color_darker
   --   ,lab.solution_odour_weaker
   --   ,lab.solution_odour_darker
   --   ,lab.solution_taste_weaker
   --   ,lab.solution_taste_darker
  FROM t_lims_qaqc_scan_bulk qaqc
  INNER JOIN t_lims_inbound_receive_bulk inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN  ( SELECT *,ROW_NUMBER() OVER (PARTITION BY qaqc_scan_bulk_id ORDER BY test_date desc) AS row_use FROM t_lims_bulk_lab_sensory 
  ) AS lab ON qaqc.qaqc_scan_bulk_id = lab.qaqc_scan_bulk_id AND lab.row_use = 1
  LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_bulk_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_bulk_id) as total
      ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test_bulk  test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_bulk_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_bulk_id = submit.qaqc_scan_bulk_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_sensory (modified 2022-11-24 15:22:26)
CREATE VIEW [dbo].[v_lims_bulk_lab_sensory]
AS
SELECT sensory.[sensory_bulk_lab_id]
      ,sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_bulk_lab_sensory  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_bulk_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_bulk_id,count(sensory_bulk_lab_id) as total  FROM t_lims_bulk_lab_sensory  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_bulk_id) T
  ) TC ON sensory.qaqc_scan_bulk_id = TC.qaqc_scan_bulk_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_sensory_appearance (modified 2022-11-24 15:27:55)
CREATE VIEW [dbo].[v_lims_bulk_lab_sensory_appearance]
AS
SELECT sensory.[sensory_bulk_lab_id]
      ,sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_bulk_lab_sensory_appearance  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_bulk_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_bulk_id,count(sensory_bulk_lab_id) as total  FROM t_lims_bulk_lab_sensory_appearance  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_bulk_id) T
  ) TC ON sensory.qaqc_scan_bulk_id = TC.qaqc_scan_bulk_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_sensory_color_abl (modified 2022-11-24 15:28:49)
CREATE VIEW [dbo].[v_lims_bulk_lab_sensory_color_abl]
AS
SELECT a.[sensory_bulk_lab_id]
      ,a.[qaqc_scan_bulk_id]
      ,a.[item_rm_code]
      ,a.[item_rm_name]
      ,a.[lot_number]
      ,a.[status]
      ,a.[receive_date]
      ,a.[test_by]
      ,a.[test_date]
      ,a.[remark] + ' ' + b.[remark] +' ' + l.[remark] as [remark]
      ,a.[color_a_value_1]
      ,a.[color_a_value_2]
      ,a.[color_a_value_avg]
	  ,b.[color_b_value_1]
      ,b.[color_b_value_2]
      ,b.[color_b_value_avg]
	  ,l.[color_l_value_1]
      ,l.[color_l_value_2]
      ,l.[color_l_value_avg]
  FROM t_lims_bulk_lab_sensory_color_a a 
  LEFT JOIN t_lims_bulk_lab_sensory_color_b b on a.qaqc_scan_bulk_id = b.qaqc_scan_bulk_id
  LEFT JOIN t_lims_bulk_lab_sensory_color_l l on a.qaqc_scan_bulk_id = l.qaqc_scan_bulk_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_sensory_flavor (modified 2022-11-24 15:30:17)
CREATE VIEW [dbo].[v_lims_bulk_lab_sensory_flavor]
AS
SELECT sensory.[sensory_bulk_lab_id]
      ,sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_bulk_lab_sensory_flavor  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_bulk_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_bulk_id,count(sensory_bulk_lab_id) as total  FROM t_lims_bulk_lab_sensory_flavor  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_bulk_id) T
  ) TC ON sensory.qaqc_scan_bulk_id = TC.qaqc_scan_bulk_id
GO

-- ===== VIEW: dbo.v_lims_bulk_lab_sensory_odour (modified 2022-11-24 15:31:42)
CREATE VIEW [dbo].[v_lims_bulk_lab_sensory_odour]
AS
SELECT sensory.[sensory_bulk_lab_id]
      ,sensory.[qaqc_scan_bulk_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_bulk_lab_sensory_odour  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_bulk_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_bulk_id,count(sensory_bulk_lab_id) as total  FROM t_lims_bulk_lab_sensory_odour  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_bulk_id) T
  ) TC ON sensory.qaqc_scan_bulk_id = TC.qaqc_scan_bulk_id
GO

-- ===== VIEW: dbo.v_lims_bulk_process_control (modified 2022-04-21 12:09:59)
CREATE VIEW [dbo].[v_lims_bulk_process_control]
AS
SELECT ISNULL(row_number() OVER (ORDER BY[item_master_id]),0) auto_id, [item_master_id], [item_bulk_id] as bulk_control, is_control from 

( SELECT      
       [item_master_id]
      ,[accuracy_of_weight_scale]					AS [Accuracy of weight scale]
      ,[accuracy_of_metal_detector]					AS [Accuracy of metal detector]
      ,[raw_material_charging_sequence]				AS [Raw material charging sequence]
      ,[good_condition_of_screen]					AS [Good condition of screen]
      ,[result_from_magnet_catcher]					AS [Result from magnet catcher]
      ,[result_from_metal_detector]					AS [Result from metal detector]
      ,[product_labelling_correctness]				AS [Product labelling correctness]
      ,[good_packing_condition_of_bulk_product]		AS [Good packing condition of bulk product]
      ,[abnormality_process_check]					AS [Abnormality process check]
  FROM t_wms_item_bulk) PM

UNPIVOT

(is_control FOR [item_bulk_id] IN (
	    [Accuracy of weight scale]
	   ,[Accuracy of metal detector]
	   ,[Raw material charging sequence]
	   ,[Good condition of screen]
	   ,[Result from magnet catcher]
	   ,[Result from metal detector]
	   ,[Product labelling correctness]
	   ,[Good packing condition of bulk product]
	   ,[Abnormality process check]
	   )

) as UNPIVT_PM
GO

-- ===== VIEW: dbo.v_lims_bulk_process_qr_code (modified 2022-01-11 13:54:06)
CREATE VIEW [dbo].[v_lims_bulk_process_qr_code]
AS
SELECT br.[bulk_receive_id]
      ,br.[bulk_receive_number]
      ,br.[bulk_receive_date]
      ,br.[wh_item_master_id]
      ,br.[item_uom_id]
      ,br.[lot_bulk]
      ,CONVERT(date,br.expiry_date) as expiry_date
      ,br.[mfg_date]
      ,br.[bulk_qty]
      ,CONVERT(NVARCHAR,br.[total_batch]) as total_batch
      ,br.[building]
      ,br.[line]
	  ,itm.item_number
	  ,itm.description as item_description
	  ,br.[bulk_receive_number]+'|'+br.[building]+'|'+br.[line]+'|'+itm.item_number+'|'+br.[lot_bulk]+'|'+CONVERT(NVARCHAR,br.[mfg_date],103)+'|'+ CONVERT(NVARCHAR,CONVERT(date,br.expiry_date),103) +'|'+CONVERT(NVARCHAR,br.[total_batch]) AS QR

  FROM t_lims_bulk_receive br 
  INNER JOIN t_wms_wh_item wh_item  ON br.wh_item_master_id = wh_item.wh_item_master_id 
  INNER JOIN t_wms_item itm ON wh_item.item_master_id = itm.item_master_id
GO

-- ===== VIEW: dbo.v_lims_dashboard_lab_performance_bulk (modified 2023-03-07 16:21:09)
CREATE VIEW [dbo].[v_lims_dashboard_lab_performance_bulk]
AS
/****** Script for SelectTopNRows command from SSMS  ******/


SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC Center]
		 ,ISNULL(SUM([QC Center]) OVER (ORDER BY [Days]),0) AS [Accum QC Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum Lab] 
		 ,[QC Approve]
		 ,ISNULL(SUM([QC Approve]) OVER (ORDER BY [Days]),0) AS [Accum QC Approve] 
		 FROM
		 (
SELECT 
		qc_center_scan_date AS [Days]
		,ISNULL(total,0) AS [QC Center]
		,ISNULL(submit_total,0) AS [QC Approve]
		,ISNULL(tester_total,0) AS [Lab]
FROM
  (
  SELECT qc_center_scan_date
		,total
  FROM 
  (
  SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_bulk_id) As total 
  FROM t_lims_qaqc_scan_bulk qaqc
  WHERE qc_center_scan_date is not null
  GROUP BY CONVERT(date, qc_center_scan_date)
  ) as qc
  
  ) AS A
  LEFT JOIN
  (
			SELECT	 supervisor_submit_date
			,submit_total 
			FROM
			(
				SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
				COUNT(qaqc_scan_bulk_id) AS submit_total 
				FROM 
				(
					SELECT qaqc_scan_bulk_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
					FROM t_lims_qaqc_analysis_test_bulk  
					WHERE is_supervisor_submit_date is not null
					GROUP BY qaqc_scan_bulk_id
				) AS t1
				GROUP BY CONVERT(date, is_supervisor_submit_date)
			) AS sup
  ) AS B ON A.qc_center_scan_date = B.supervisor_submit_date
  LEFT JOIN
  (
			SELECT	 is_tester_submit_date
			,tester_total
			FROM
			(
			SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_bulk_id) AS tester_total  FROM 
			(
				SELECT qaqc_scan_bulk_id, MAX(is_tester_submit_date) AS is_tester_submit_date
				FROM t_lims_qaqc_analysis_test_bulk  GROUP BY qaqc_scan_bulk_id
				HAVING 
				(
				COUNT(qaqc_scan_bulk_id) = COUNT(is_tester_submit)
				)
			) as t2
			GROUP BY CONVERT(date, is_tester_submit_date)
			) AS lab
  ) AS C
  ON A.qc_center_scan_date = C.is_tester_submit_date
  ) AS FT
  --WHERE [Days] >= '2023-01-01' and [Days] <= '2023-01-31' 
  --ORDER BY [Days]
GO

-- ===== VIEW: dbo.v_lims_dashboard_lab_performance_fg (modified 2023-03-07 16:21:24)
CREATE VIEW [dbo].[v_lims_dashboard_lab_performance_fg]
AS
/****** Script for SelectTopNRows command from SSMS  ******/


SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC Center]
		 ,ISNULL(SUM([QC Center]) OVER (ORDER BY [Days]),0) AS [Accum QC Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum Lab] 
		 ,[QC Approve]
		 ,ISNULL(SUM([QC Approve]) OVER (ORDER BY [Days]),0) AS [Accum QC Approve] 
		 FROM
		 (
SELECT 
		qc_center_scan_date AS [Days]
		,ISNULL(total,0) AS [QC Center]
		,ISNULL(submit_total,0) AS [QC Approve]
		,ISNULL(tester_total,0) AS [Lab]
FROM
  (
  SELECT qc_center_scan_date
		,total
  FROM 
  (
  SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_fg_id) As total 
  FROM t_lims_qaqc_scan_fg qaqc
  WHERE qc_center_scan_date is not null
  GROUP BY CONVERT(date, qc_center_scan_date)
  ) as qc
  
  ) AS A
  LEFT JOIN
  (
			SELECT	 supervisor_submit_date
			,submit_total 
			FROM
			(
				SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
				COUNT(qaqc_scan_fg_id) AS submit_total 
				FROM 
				(
					SELECT qaqc_scan_fg_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
					FROM t_lims_qaqc_analysis_test_fg  
					WHERE is_supervisor_submit_date is not null
					GROUP BY qaqc_scan_fg_id
				) AS t1
				GROUP BY CONVERT(date, is_supervisor_submit_date)
			) AS sup
  ) AS B ON A.qc_center_scan_date = B.supervisor_submit_date
  LEFT JOIN
  (
			SELECT	 is_tester_submit_date
			,tester_total
			FROM
			(
			SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_fg_id) AS tester_total  FROM 
			(
				SELECT qaqc_scan_fg_id, MAX(is_tester_submit_date) AS is_tester_submit_date
				FROM t_lims_qaqc_analysis_test_fg  GROUP BY qaqc_scan_fg_id
				HAVING 
				(
				COUNT(qaqc_scan_fg_id) = COUNT(is_tester_submit)
				)
			) as t2
			GROUP BY CONVERT(date, is_tester_submit_date)
			) AS lab
  ) AS C
  ON A.qc_center_scan_date = C.is_tester_submit_date
  ) AS FT
  --WHERE [Days] >= '2023-01-01' and [Days] <= '2023-01-31' 
  --ORDER BY [Days]
GO

-- ===== VIEW: dbo.v_lims_dashboard_lab_performance_rm (modified 2023-03-07 16:18:30)
CREATE VIEW [dbo].[v_lims_dashboard_lab_performance_rm]
AS
/****** Script for SelectTopNRows command from SSMS  ******/


SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Days])) AS int), 0) AS ID
		 ,[Days]
		 ,[QC Center]
		 ,ISNULL(SUM([QC Center]) OVER (ORDER BY [Days]),0) AS [Accum QC Center]
		 ,[Lab]
		 ,ISNULL(SUM([Lab]) OVER (ORDER BY [Days]),0) as [Accum Lab] 
		 ,[QC Approve]
		 ,ISNULL(SUM([QC Approve]) OVER (ORDER BY [Days]),0) AS [Accum QC Approve] 
		 FROM
		 (
SELECT 
		qc_center_scan_date AS [Days]
		,ISNULL(total,0) AS [QC Center]
		,ISNULL(submit_total,0) AS [QC Approve]
		,ISNULL(tester_total,0) AS [Lab]
FROM
  (
  SELECT qc_center_scan_date
		,total
  FROM 
  (
  SELECT CONVERT(date, qc_center_scan_date) AS qc_center_scan_date ,COUNT(qaqc_scan_id) As total 
  FROM t_lims_qaqc_scan qaqc
  WHERE qc_center_scan_date is not null
  GROUP BY CONVERT(date, qc_center_scan_date)
  ) as qc
  
  ) AS A
  LEFT JOIN
  (
			SELECT	 supervisor_submit_date
			,submit_total 
			FROM
			(
				SELECT  CONVERT(date, is_supervisor_submit_date) AS supervisor_submit_date,
				COUNT(qaqc_scan_id) AS submit_total 
				FROM 
				(
					SELECT qaqc_scan_id, MAX(is_supervisor_submit_date) AS is_supervisor_submit_date
					FROM t_lims_qaqc_analysis_test  
					WHERE is_supervisor_submit_date is not null
					GROUP BY qaqc_scan_id
				) AS t1
				GROUP BY CONVERT(date, is_supervisor_submit_date)
			) AS sup
  ) AS B ON A.qc_center_scan_date = B.supervisor_submit_date
  LEFT JOIN
  (
			SELECT	 is_tester_submit_date
			,tester_total
			FROM
			(
			SELECT  CONVERT(date, is_tester_submit_date) AS is_tester_submit_date,COUNT(qaqc_scan_id) AS tester_total  FROM 
			(
				SELECT qaqc_scan_id, MAX(is_tester_submit_date) AS is_tester_submit_date
				FROM t_lims_qaqc_analysis_test  GROUP BY qaqc_scan_id
				HAVING 
				(
				COUNT(qaqc_scan_id) = COUNT(is_tester_submit)
				)
			) as t2
			GROUP BY CONVERT(date, is_tester_submit_date)
			) AS lab
  ) AS C
  ON A.qc_center_scan_date = C.is_tester_submit_date
  ) AS FT
  --WHERE [Days] >= '2023-01-01' and [Days] <= '2023-01-31' 
  --ORDER BY [Days]
GO

-- ===== VIEW: dbo.v_lims_dashboard_table_view (modified 2023-03-20 11:41:39)
CREATE VIEW [dbo].[v_lims_dashboard_table_view]
AS
/****** Script for SelectTopNRows command from SSMS  ******/


SELECT    ISNULL(CAST((row_number() OVER (ORDER BY [Category],[Item Code],[Lot Number])) AS int), 0) AS ID, *

FROM
(
		SELECT DISTINCT cate.item_category AS [Category], 
		rm.item_rm_code AS [Item Code],
		rm.item_rm_name AS [Item Name],
		inb.lot_number AS [Lot Number],
		FORMAT(inb.receive_date, 'yyyy-MM-dd HH:mm') AS [Inbound Receive],
		FORMAT(inb.approve_date, 'yyyy-MM-dd HH:mm') AS [Inbound Receive Approve],
		FORMAT(inb.supervisor_submit_date, 'yyyy-MM-dd HH:mm') AS [WH Supervisor Submit],
		'-' AS [Production Receive],
		'-' AS [Production Receive Approve],
		FORMAT(qc.qc_center_scan_date, 'yyyy-MM-dd HH:mm') AS [QC Center Receive],
		FORMAT(qc.qc_coa_date, 'yyyy-MM-dd HH:mm') AS [QC COA Accept],
		FORMAT(qc.qa_coa_date, 'yyyy-MM-dd HH:mm') AS [QA COA Accept],
		FORMAT(qc.qc_supervisor_date, 'yyyy-MM-dd HH:mm') AS [QC COA Supervisor Accept],
		FORMAT(qc.qa_supervisor_date, 'yyyy-MM-dd HH:mm') AS [QA COA Supervisor Accept],
		'-' AS [Process Control Submit],
		'-' AS [Process Control Approve],
		FORMAT(test.is_supervisor_submit_date, 'yyyy-MM-dd HH:mm') AS [Analysis Test Supervisor Submit],
		FORMAT(inb.qmr_review_date, 'yyyy-MM-dd HH:mm') AS [QMR Review],
		CASE WHEN inb.qmr_review_date IS NOT NULL AND inb.receive_date IS NOT NULL THEN DATEDIFF(day, inb.receive_date,inb.qmr_review_date ) ELSE NULL END AS [Lead Time (Day)],
		CASE WHEN inb.qmr_review_date IS NOT NULL AND qc.qc_center_scan_date IS NOT NULL THEN DATEDIFF(day, qc.qc_center_scan_date,inb.qmr_review_date ) ELSE NULL END AS [QC Lead Time (Day)]
		FROM t_lims_inbound_receive inb 
		LEFT JOIN t_lims_qaqc_scan qc ON inb.receipt_detail_id = qc.receipt_detail_id
		LEFT JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id 
		LEFT JOIN t_wms_item_rm rm on itm.item_master_id = rm.item_master_id and inb.supplier_id = rm.supplier_id
		LEFT JOIN t_wms_category cate ON cate.category_id = itm.category_id
		LEFT JOIN t_lims_qaqc_analysis_test test ON qc.qaqc_scan_id = test.qaqc_scan_id
		WHERE   cate.item_category IN ( 'RM','PM') 
		UNION
		SELECT DISTINCT cate.item_category AS [Category], 
		rm.item_rm_code AS [Item Code],
		rm.item_rm_name AS [Item Name],
		inb.lot_number AS [Lot Number],
		'-' AS [Inbound Receive],
		'-' AS [Inbound Receive Approve],
		'-' AS [WH Supervisor Submit],
		FORMAT(inb.receive_date, 'yyyy-MM-dd HH:mm') AS [Production Receive],
		FORMAT(inb.approve_date, 'yyyy-MM-dd HH:mm') AS [Production Receive Approve],
		
		FORMAT(qc.qc_center_scan_date, 'yyyy-MM-dd HH:mm') AS [QC Center Receive],
		'-' AS [QC COA Accept],
		'-' AS [QA COA Accept],
		'-' AS [QC COA Supervisor Accept],
		'-' AS [QA COA Supervisor Accept],
		FORMAT(pc.submit_date, 'yyyy-MM-dd HH:mm')  AS [Process Control Submit],
		FORMAT(pc.approve_date, 'yyyy-MM-dd HH:mm') AS [Process Control Approve],
		FORMAT(test.is_supervisor_submit_date, 'yyyy-MM-dd HH:mm') AS [Analysis Test Supervisor Submit],
		FORMAT(inb.qmr_review_date, 'yyyy-MM-dd HH:mm') AS [QMR Review],
		CASE WHEN inb.qmr_review_date IS NOT NULL AND inb.receive_date IS NOT NULL THEN DATEDIFF(day, inb.receive_date,inb.qmr_review_date ) ELSE NULL END AS [Lead Time (Day)],
		CASE WHEN inb.qmr_review_date IS NOT NULL AND qc.qc_center_scan_date IS NOT NULL THEN DATEDIFF(day, qc.qc_center_scan_date,inb.qmr_review_date ) ELSE NULL END AS [QC Lead Time (Day)]
		FROM t_lims_inbound_receive_bulk inb 
		LEFT JOIN t_lims_qaqc_scan_bulk qc ON inb.receipt_detail_id = qc.receipt_detail_id
		LEFT JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id 
		LEFT JOIN t_wms_item_rm rm on itm.item_master_id = rm.item_master_id
		LEFT JOIN t_wms_category cate ON cate.category_id = itm.category_id
		LEFT JOIN t_lims_qaqc_analysis_test_bulk test ON qc.qaqc_scan_bulk_id = test.qaqc_scan_bulk_id
		LEFT JOIN t_lims_qaqc_process_control_bulk_test pc ON inb.receipt_detail_id = pc.receipt_detail_id
		WHERE   cate.item_category = 'Bulk'
		UNION
		SELECT DISTINCT cate.item_category AS [Category], 
		rm.item_rm_code AS [Item Code],
		rm.item_rm_name AS [Item Name],
		inb.lot_number AS [Lot Number],
		'-' AS [Inbound Receive],
		'-' AS [Inbound Receive Approve],
		'-' AS [WH Supervisor Submit],
		FORMAT(inb.receive_date, 'yyyy-MM-dd HH:mm') AS [Production Receive],
		FORMAT(inb.approve_date, 'yyyy-MM-dd HH:mm') AS [Production Receive Approve],
		
		FORMAT(qc.qc_center_scan_date, 'yyyy-MM-dd HH:mm') AS [QC Center Receive],
		FORMAT(pc.submit_date, 'yyyy-MM-dd HH:mm') AS [Process Control Submit],
		FORMAT(pc.approve_date, 'yyyy-MM-dd HH:mm') AS [Process Control Approve],
		'-' AS [QC COA Accept],
		'-' AS [QA COA Accept],
		'-' AS [QC COA Supervisor Accept],
		'-' AS [QA COA Supervisor Accept],
		FORMAT(test.is_supervisor_submit_date, 'yyyy-MM-dd HH:mm') AS [Analysis Test Supervisor Submit],
		FORMAT(inb.qmr_review_date, 'yyyy-MM-dd HH:mm') AS [QMR Review],
		CASE WHEN inb.qmr_review_date IS NOT NULL AND inb.receive_date IS NOT NULL THEN DATEDIFF(day, inb.receive_date,inb.qmr_review_date ) ELSE NULL END AS [Lead Time (Day)],
		CASE WHEN inb.qmr_review_date IS NOT NULL AND qc.qc_center_scan_date IS NOT NULL THEN DATEDIFF(day, qc.qc_center_scan_date,inb.qmr_review_date ) ELSE NULL END AS [QC Lead Time (Day)]
		FROM t_lims_inbound_receive_fg inb 
		LEFT JOIN t_lims_qaqc_scan_fg qc ON inb.receipt_detail_id = qc.receipt_detail_id
		LEFT JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id 
		LEFT JOIN t_wms_item_rm rm on itm.item_master_id = rm.item_master_id
		LEFT JOIN t_wms_category cate ON cate.category_id = itm.category_id
		LEFT JOIN t_lims_qaqc_analysis_test_fg test ON qc.qaqc_scan_fg_id = test.qaqc_scan_fg_id
		LEFT JOIN t_lims_qaqc_process_control_fg_test pc ON inb.receipt_detail_id = pc.receipt_detail_id
		WHERE   cate.item_category = 'FG' 
) AS T
WHERE [Item Code] IS NOT NULL
GO

-- ===== VIEW: dbo.v_lims_excel_sensory_appearance_summary (modified 2024-10-17 14:16:16)
CREATE VIEW [dbo].[v_lims_excel_sensory_appearance_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_lab_id]
       sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
	  ,S.remark
  FROM t_lims_lab_sensory_appearance sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as normal

  FROM t_lims_lab_sensory_appearance
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_id = N.qaqc_scan_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as abnormal

  FROM t_lims_lab_sensory_appearance
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_id = A.qaqc_scan_id AND sensory.status = A.status
   LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
	  ,STRING_AGG(remark, ',') AS remark
  FROM t_lims_lab_sensory GROUP BY [qaqc_scan_id] 
    
  ) AS S ON sensory.qaqc_scan_id = S.qaqc_scan_id
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_excel_sensory_flavor_summary (modified 2024-10-17 14:16:16)
CREATE VIEW [dbo].[v_lims_excel_sensory_flavor_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_lab_id]
       sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
      ,S.remark
  FROM t_lims_lab_sensory_flavor sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as normal

  FROM t_lims_lab_sensory_flavor
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_id = N.qaqc_scan_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as abnormal

  FROM t_lims_lab_sensory_flavor
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_id = A.qaqc_scan_id AND sensory.status = A.status
   LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
	  ,STRING_AGG(remark, ',') AS remark
  FROM t_lims_lab_sensory GROUP BY [qaqc_scan_id] 
    
  ) AS S ON sensory.qaqc_scan_id = S.qaqc_scan_id
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_excel_sensory_odour_summary (modified 2024-10-17 14:16:16)
CREATE VIEW [dbo].[v_lims_excel_sensory_odour_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_lab_id]
       sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
	  ,S.remark
  FROM t_lims_lab_sensory_odour sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as normal

  FROM t_lims_lab_sensory_odour
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_id = N.qaqc_scan_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as abnormal

  FROM t_lims_lab_sensory_odour
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_id = A.qaqc_scan_id AND sensory.status = A.status
   LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
	  ,STRING_AGG(remark, ',') AS remark
  FROM t_lims_lab_sensory GROUP BY [qaqc_scan_id] 
    
  ) AS S ON sensory.qaqc_scan_id = S.qaqc_scan_id
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_excel_sensory_summary (modified 2024-10-17 14:16:16)
CREATE VIEW [dbo].[v_lims_excel_sensory_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_lab_id]
       sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
	  ,S.remark
  FROM t_lims_lab_sensory sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as normal
  FROM t_lims_lab_sensory
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_id = N.qaqc_scan_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as abnormal
  FROM t_lims_lab_sensory
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_id = A.qaqc_scan_id AND sensory.status = A.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_id]
	  ,STRING_AGG(remark, ',') AS remark
  FROM t_lims_lab_sensory GROUP BY [qaqc_scan_id] 
    
  ) AS S ON sensory.qaqc_scan_id = S.qaqc_scan_id
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_excel_sensory_appearance_summary (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_excel_sensory_appearance_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_fg_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_fg_lab_id]
       sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_fg_lab_sensory_appearance sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as normal
  FROM t_lims_fg_lab_sensory_appearance
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_fg_id = N.qaqc_scan_fg_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as abnormal
  FROM t_lims_fg_lab_sensory_appearance
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_fg_id = A.qaqc_scan_fg_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_excel_sensory_cook_do_summary (modified 2023-02-01 10:06:59)
CREATE VIEW [dbo].[v_lims_fg_excel_sensory_cook_do_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_fg_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_fg_lab_id]
       sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_fg_lab_sensory_cook_do sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as normal
  FROM t_lims_fg_lab_sensory_cook_do
  WHERE 
		  [inspection_appearance]				>= 4
      AND [inspection_smell]					>= 4
      AND [inspection_flavour]					>= 4
      AND [inspection_taste]					>= 4
      AND [inspection_saltiness]				>= 4
      AND [inspection_texture]					>= 4
     

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_fg_id = N.qaqc_scan_fg_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as abnormal
  FROM t_lims_fg_lab_sensory_cook_do
  WHERE 
          [inspection_appearance]				< 4
      AND [inspection_smell]					< 4
      AND [inspection_flavour]					< 4
      AND [inspection_taste]					< 4
      AND [inspection_saltiness]				< 4
      AND [inspection_texture]					< 4

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_fg_id = A.qaqc_scan_fg_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_excel_sensory_flavor_summary (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_excel_sensory_flavor_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_fg_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_fg_lab_id]
       sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_fg_lab_sensory_flavor sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as normal
  FROM t_lims_fg_lab_sensory_flavor
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_fg_id = N.qaqc_scan_fg_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as abnormal
  FROM t_lims_fg_lab_sensory_flavor
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_fg_id = A.qaqc_scan_fg_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_excel_sensory_odour_summary (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_excel_sensory_odour_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_fg_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_fg_lab_id]
       sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_fg_lab_sensory_odour sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as normal
  FROM t_lims_fg_lab_sensory_odour
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_fg_id = N.qaqc_scan_fg_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as abnormal
  FROM t_lims_fg_lab_sensory_odour
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_fg_id = A.qaqc_scan_fg_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_excel_sensory_quick_meal_summary (modified 2025-05-23 17:11:59)
CREATE VIEW [dbo].[v_lims_fg_excel_sensory_quick_meal_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_fg_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_fg_lab_id]
       sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_fg_lab_sensory_quick_meal sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as normal
  FROM t_lims_fg_lab_sensory_quick_meal
  WHERE 
		  [qm_appearance_homogeneous]    = 2
      AND [qm_appearance_heterogeneous]	 = 2
      AND [qm_color_lighter]			 = 2
      AND [qm_color_darker]				 = 2
      AND [qm_taste_milder]				 = 2
      AND [qm_taste_richer]				 = 2
      AND [qm_flavour_weaker]			 = 2
      AND [qm_flavour_stronger]			 = 2
      AND [qm_texture_thicker]			 = 2
      AND [qm_texture_thinner]			 = 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_fg_id = N.qaqc_scan_fg_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as abnormal
  FROM t_lims_fg_lab_sensory_quick_meal
  WHERE 
          [qm_appearance_homogeneous]    < 2
      AND [qm_appearance_heterogeneous]	 < 2
      AND [qm_color_lighter]			 < 2
      AND [qm_color_darker]				 < 2
      AND [qm_taste_milder]				 < 2
      AND [qm_taste_richer]				 < 2
      AND [qm_flavour_weaker]			 < 2
      AND [qm_flavour_stronger]			 < 2
      AND [qm_texture_thicker]			 < 2
      AND [qm_texture_thinner]			 < 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_fg_id = A.qaqc_scan_fg_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_excel_sensory_summary (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_excel_sensory_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_fg_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_fg_lab_id]
       sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_lims_fg_lab_sensory sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as normal
  FROM t_lims_fg_lab_sensory
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_fg_id = N.qaqc_scan_fg_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_fg_id]
      ,[status]
	  ,COUNT(sensory_fg_lab_id) as abnormal
  FROM t_lims_fg_lab_sensory
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_fg_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_fg_id = A.qaqc_scan_fg_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_lims_fg_inbound_qr_code (modified 2023-03-29 16:41:15)
CREATE VIEW [dbo].[v_lims_fg_inbound_qr_code]
AS
SELECT 

rb.receipt_detail_id
,rb.inbound_order_number
,rb.receive_date
,rb.wh_id
,rb.item_master_id
,rb.item_number
,rb.line
,rb.lot_number
,rb.qty_received
,CONVERT(date,rb.expiry_date) as expiry_date
,rb.mfg_date
,rb.packing_machine_code
,rb.bulk_lot_number
,rb.shift
,rb.keep_time
,itm.description
,rm.is_chemical
,rm.is_microbio
,rm.is_physical
,rm.is_reserve
,rm.is_sensory
,rm.chemical_name
,rm.microbio_name
,rm.physical_name
,rm.reserve_name
,rm.sensory_name
,rm.chemical_unit
,rm.microbio_unit
,rm.physical_unit
,rm.reserve_unit
,rm.sensory_unit
,analysis.analysis_item
,analysis.amount
,rb.inbound_order_number+'|'+rb.wh_id+'|'+ISNULL(rb.line,'')+'|'+itm.item_number+'|'+rb.lot_number+'|'+CONVERT(NVARCHAR,rb.mfg_date,103)+'|'+ CONVERT(NVARCHAR,CONVERT(date,rb.expiry_date),103)+'|'+analysis.amount+'|'+analysis.analysis_item+'|'+ISNULL(rb.packing_machine_code,'')+'|'+ISNULL(rb.bulk_lot_number,'')+'|'+ISNULL(rb.shift,'') AS QR
FROM t_lims_inbound_receive_fg rb 
INNER JOIN t_wms_item itm ON rb.item_master_id = itm.item_master_id
INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id
INNER JOIN 
(
	SELECT item_master_id ,'Chemical' AS analysis_item ,chemical_name + ' ' + chemical_unit AS amount FROM t_wms_item_rm WHERE is_chemical = 1 
	UNION 
	--SELECT rm.item_master_id ,'Chemical' AS analysis_item ,chemical_name + ' ' + chemical_unit AS amount FROM t_wms_item_rm rm
	--INNER JOIN t_wms_wh_item wh_item ON rm.item_master_id = wh_item.item_master_id 
	--INNER JOIN t_wms_wh wh ON wh_item.wh_master_id = wh.wh_master_id WHERE wh.wh_id = 'JP(FG)' AND is_chemical = 1  
	--UNION ALL
	SELECT item_master_id ,'Microbio' AS analysis_item ,microbio_name + ' ' + microbio_unit AS amount FROM t_wms_item_rm WHERE is_microbio = 1 
	UNION
	SELECT item_master_id ,'Physical' AS analysis_item ,physical_name + ' ' + physical_unit AS amount FROM t_wms_item_rm WHERE is_physical = 1 
	UNION
	SELECT item_master_id ,'Reserve' AS analysis_item ,reserve_name + ' ' + reserve_unit AS amount FROM t_wms_item_rm WHERE is_reserve = 1 
	UNION
	SELECT item_master_id ,'Sensory' AS analysis_item ,sensory_name + ' ' + sensory_unit AS amount FROM t_wms_item_rm WHERE is_sensory = 1 
) analysis ON rb.item_master_id = analysis.item_master_id
GO

-- ===== VIEW: dbo.v_lims_fg_inbound_qr_code_add_chemical (modified 2025-03-27 14:20:29)
CREATE VIEW [dbo].[v_lims_fg_inbound_qr_code_add_chemical]
AS
WITH analysis AS (
    SELECT 
        item_master_id, 
        'Chemical' AS analysis_item, 
        chemical_name + ' ' + chemical_unit AS amount 
    FROM t_wms_item_rm 
    WHERE is_chemical = 1 AND is_active ='YES'
    
    UNION ALL
    
    SELECT 
        item_master_id, 
        'Microbio' AS analysis_item, 
        microbio_name + ' ' + microbio_unit AS amount 
    FROM t_wms_item_rm 
    WHERE is_microbio = 1 AND is_active ='YES'
    
    UNION ALL
    
    SELECT 
        item_master_id, 
        'Physical' AS analysis_item, 
        physical_name + ' ' + physical_unit AS amount 
    FROM t_wms_item_rm 
    WHERE is_physical = 1 AND is_active ='YES'
    
    UNION ALL
    
    SELECT 
        item_master_id, 
        'Reserve' AS analysis_item, 
        reserve_name + ' ' + reserve_unit AS amount 
    FROM t_wms_item_rm 
    WHERE is_reserve = 1 AND is_active ='YES'
    
    UNION ALL
    
    SELECT 
        item_master_id, 
        'Sensory' AS analysis_item, 
        sensory_name + ' ' + sensory_unit AS amount 
    FROM t_wms_item_rm 
    WHERE is_sensory = 1 AND is_active ='YES'
)

SELECT 

rb.receipt_detail_id
,rb.inbound_order_number
,rb.receive_date
,rb.wh_id
,rb.item_master_id
,rb.item_number
,rb.line
,rb.lot_number
,rb.qty_received
,CONVERT(date,rb.expiry_date) as expiry_date
,rb.mfg_date
,rb.packing_machine_code
,rb.bulk_lot_number
,rb.shift
,rb.keep_time
,itm.description
,rm.is_chemical
,rm.is_microbio
,rm.is_physical
,rm.is_reserve
,rm.is_sensory
,rm.chemical_name
,rm.microbio_name
,rm.physical_name
,rm.reserve_name
,rm.sensory_name
,rm.chemical_unit
,rm.microbio_unit
,rm.physical_unit
,rm.reserve_unit
,rm.sensory_unit
,analysis.analysis_item
,analysis.amount
,rb.inbound_order_number+'|'+rb.wh_id+'|'+ISNULL(rb.line,'')+'|'+itm.item_number+'|'+rb.lot_number+'|'+CONVERT(NVARCHAR,rb.mfg_date,103)+'|'+ CONVERT(NVARCHAR,CONVERT(date,rb.expiry_date),103)+'|'+analysis.amount+'|'+analysis.analysis_item+'|'+ISNULL(rb.packing_machine_code,'')+'|'+ISNULL(rb.bulk_lot_number,'')+'|'+ISNULL(rb.shift,'') AS QR
FROM t_lims_inbound_receive_fg rb 
INNER JOIN t_wms_item itm ON rb.item_master_id = itm.item_master_id AND itm.is_active ='YES'
INNER JOIN t_wms_item_rm rm ON itm.item_master_id = rm.item_master_id AND rm.is_active ='YES'
INNER JOIN analysis ON rb.item_master_id = analysis.item_master_id
--(
--	SELECT item_master_id ,'Chemical' AS analysis_item ,chemical_name + ' ' + chemical_unit AS amount FROM t_wms_item_rm WHERE is_chemical = 1 AND is_active ='YES'  
--	UNION ALL
--	SELECT item_master_id ,'Microbio' AS analysis_item ,microbio_name + ' ' + microbio_unit AS amount FROM t_wms_item_rm WHERE is_microbio = 1 AND is_active ='YES'
--	UNION ALL
--	SELECT item_master_id ,'Physical' AS analysis_item ,physical_name + ' ' + physical_unit AS amount FROM t_wms_item_rm WHERE is_physical = 1 AND is_active ='YES'
--	UNION ALL
--	SELECT item_master_id ,'Reserve' AS analysis_item ,reserve_name + ' ' + reserve_unit AS amount FROM t_wms_item_rm WHERE is_reserve = 1 AND is_active ='YES'
--	UNION ALL
--	SELECT item_master_id ,'Sensory' AS analysis_item ,sensory_name + ' ' + sensory_unit AS amount FROM t_wms_item_rm WHERE is_sensory = 1 AND is_active ='YES'

--) analysis ON rb.item_master_id = analysis.item_master_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_analysis (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_lab_analysis]
AS
SELECT DISTINCT qaqc.qaqc_scan_fg_id
      ,qaqc.receipt_detail_id
      ,qaqc.item_number
      ,qaqc.item_rm_code
      ,qaqc.item_rm_name
      ,qaqc.lot_number
      ,qaqc.expiry_date
      ,qaqc.mfg_date
	  ,qaqc.microbio_plate_no
	  ,inb.receive_date
	  ,inb.item_master_id
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,ISNULL(lab.status,'PENDING') AS status
	  ,cat.item_category
	
  FROM t_lims_qaqc_scan_fg qaqc
  INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN  ( SELECT *,ROW_NUMBER() OVER (PARTITION BY qaqc_scan_fg_id ORDER BY test_date desc) AS row_use FROM t_lims_fg_lab_sensory 
  ) AS lab ON qaqc.qaqc_scan_fg_id = lab.qaqc_scan_fg_id AND lab.row_use = 1
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_lims_fg_lab_analysis_chemical (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_lab_analysis_chemical]
AS
SELECT lab.[qaqc_scan_fg_id]
      ,lab.[receipt_detail_id]
      ,lab.[item_number]
      ,lab.[item_rm_code]
      ,lab.[item_rm_name]
      ,lab.[lot_number]
      ,lab.[expiry_date]
      ,lab.[mfg_date]
      ,lab.[receive_date]
      ,lab.[item_master_id]
      ,lab.[is_chemical]
      ,lab.[is_microbio]
      ,lab.[is_packaging_inspection]
      ,lab.[is_physical]
      ,lab.[is_reserve]
      ,lab.[is_sensory]
      ,lab.[status]
	  ,lab.[item_category]
	
  FROM v_lims_fg_lab_analysis lab
GO

-- ===== VIEW: dbo.v_lims_fg_lab_analysis_chemical_with_submit (modified 2024-10-17 12:49:56)
CREATE VIEW [dbo].[v_lims_fg_lab_analysis_chemical_with_submit]
AS
SELECT lab.[qaqc_scan_fg_id]
      ,lab.[receipt_detail_id]
      ,lab.[item_number]
      ,lab.[item_rm_code]
      ,lab.[item_rm_name]
      ,lab.[lot_number]
      ,lab.[expiry_date]
      ,lab.[mfg_date]
      ,lab.[receive_date]
      ,lab.[item_master_id]
      ,lab.[is_chemical]
      ,lab.[is_microbio]
      ,lab.[is_packaging_inspection]
      ,lab.[is_physical]
      ,lab.[is_reserve]
      ,lab.[is_sensory]
      ,lab.[status]
	  ,lab.[item_category]
	  ,lab.analysis_group
	  ,lab.tester_submit
	  ,lab.reviewer_submit
	  ,lab.supervisor_submit
	  ,lab.qc_center_scan_by
	  ,lab.qc_center_scan_date
	  ,lab.qc_center_status
	  ,lab.ref_ex_lot
	  ,lab.is_result_only
	  ,lab.is_qc_receive_only
	  ,lab.shift
  FROM v_lims_fg_lab_analysis_with_submit lab
GO

-- ===== VIEW: dbo.v_lims_fg_lab_analysis_with_submit (modified 2024-10-17 12:49:56)
CREATE VIEW [dbo].[v_lims_fg_lab_analysis_with_submit]
AS
SELECT DISTINCT qaqc.qaqc_scan_fg_id
      ,qaqc.receipt_detail_id
      ,qaqc.item_number
      ,qaqc.item_rm_code
      ,qaqc.item_rm_name
      ,qaqc.lot_number
      ,qaqc.expiry_date
      ,qaqc.mfg_date
	  ,qaqc.microbio_plate_no
	  ,inb.receive_date
	  ,inb.item_master_id
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,ISNULL(lab.status,'PENDING') AS status
	  ,cat.item_category
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,qaqc.qc_center_scan_by
	  ,qaqc.qc_center_scan_date
	  ,qaqc.qc_center_status
	  ,inb.ref_ex_lot
	  ,ISNULL(rm.is_result_only,0) AS is_result_only
	  ,ISNULL(rm.is_qc_receive_only,0) AS is_qc_receive_only
	  ,inb.shift
  FROM t_lims_qaqc_scan_fg qaqc
  INNER JOIN t_lims_inbound_receive_fg inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN  ( SELECT *,ROW_NUMBER() OVER (PARTITION BY qaqc_scan_fg_id ORDER BY test_date desc) AS row_use FROM t_lims_fg_lab_sensory 
  ) AS lab ON qaqc.qaqc_scan_fg_id = lab.qaqc_scan_fg_id AND lab.row_use = 1
  LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_fg_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_fg_id) as total
      ,COUNT(test.qaqc_scan_fg_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_fg_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_fg_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test_fg  test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_fg_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_fg_id = submit.qaqc_scan_fg_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory]
AS
SELECT sensory.[sensory_fg_lab_id]
      ,sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_fg_lab_sensory  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_fg_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_fg_id,count(sensory_fg_lab_id) as total  FROM t_lims_fg_lab_sensory  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_fg_id) T
  ) TC ON sensory.qaqc_scan_fg_id = TC.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory_appearance (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory_appearance]
AS
SELECT sensory.[sensory_fg_lab_id]
      ,sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_fg_lab_sensory_appearance  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_fg_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_fg_id,count(sensory_fg_lab_id) as total  FROM t_lims_fg_lab_sensory_appearance  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_fg_id) T
  ) TC ON sensory.qaqc_scan_fg_id = TC.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory_color_abl (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory_color_abl]
AS
SELECT a.[sensory_fg_lab_id]
      ,a.[qaqc_scan_fg_id]
      ,a.[item_rm_code]
      ,a.[item_rm_name]
      ,a.[lot_number]
      ,a.[status]
      ,a.[receive_date]
      ,a.[test_by]
      ,a.[test_date]
      ,a.[remark] + ' ' + b.[remark] +' ' + l.[remark] as [remark]
      ,a.[color_a_value_1]
      ,a.[color_a_value_2]
      ,a.[color_a_value_avg]
	  ,b.[color_b_value_1]
      ,b.[color_b_value_2]
      ,b.[color_b_value_avg]
	  ,l.[color_l_value_1]
      ,l.[color_l_value_2]
      ,l.[color_l_value_avg]
  FROM t_lims_fg_lab_sensory_color_a a 
  LEFT JOIN t_lims_fg_lab_sensory_color_b b on a.qaqc_scan_fg_id = b.qaqc_scan_fg_id
  LEFT JOIN t_lims_fg_lab_sensory_color_l l on a.qaqc_scan_fg_id = l.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory_cook_do (modified 2023-01-19 17:22:27)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory_cook_do]
AS
SELECT sensory.[sensory_fg_lab_id]
      ,sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance]
      ,sensory.[inspection_smell]
      ,sensory.[inspection_flavour]
      ,sensory.[inspection_taste]
      ,sensory.[inspection_saltiness]
      ,sensory.[inspection_texture]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_fg_lab_sensory_cook_do  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_fg_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_fg_id,count(sensory_fg_lab_id) as total  FROM t_lims_fg_lab_sensory_cook_do  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_fg_id) T
  ) TC ON sensory.qaqc_scan_fg_id = TC.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory_flavor (modified 2022-12-13 13:41:39)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory_flavor]
AS
SELECT sensory.[sensory_fg_lab_id]
      ,sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_fg_lab_sensory_flavor  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_fg_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_fg_id,count(sensory_fg_lab_id) as total  FROM t_lims_fg_lab_sensory_flavor  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_fg_id) T
  ) TC ON sensory.qaqc_scan_fg_id = TC.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory_odour (modified 2022-12-13 13:41:40)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory_odour]
AS
SELECT sensory.[sensory_fg_lab_id]
      ,sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_fg_lab_sensory_odour  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_fg_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_fg_id,count(sensory_fg_lab_id) as total  FROM t_lims_fg_lab_sensory_odour  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_fg_id) T
  ) TC ON sensory.qaqc_scan_fg_id = TC.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_fg_lab_sensory_quick_meal (modified 2025-05-16 13:55:06)
CREATE VIEW [dbo].[v_lims_fg_lab_sensory_quick_meal]
AS
SELECT sensory.[sensory_fg_lab_id]
      ,sensory.[qaqc_scan_fg_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[qm_appearance_homogeneous]
      ,sensory.[qm_appearance_heterogeneous]
      ,sensory.[qm_color_lighter]
      ,sensory.[qm_color_darker]
      ,sensory.[qm_taste_milder]
      ,sensory.[qm_taste_richer]
      ,sensory.[qm_flavour_weaker]
      ,sensory.[qm_flavour_stronger]
      ,sensory.[qm_texture_thicker]
      ,sensory.[qm_texture_thinner]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_fg_lab_sensory_quick_meal  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_fg_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_fg_id,count(sensory_fg_lab_id) as total  FROM t_lims_fg_lab_sensory_quick_meal  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_fg_id) T
  ) TC ON sensory.qaqc_scan_fg_id = TC.qaqc_scan_fg_id
GO

-- ===== VIEW: dbo.v_lims_inbound_receive_bulk (modified 2024-11-21 15:13:50)
CREATE VIEW [dbo].[v_lims_inbound_receive_bulk]
AS
SELECT blk.[receipt_detail_id]
      ,blk.[wh_master_id]
      ,blk.[wh_id]
      ,blk.[supplier_id]
      ,blk.[supplier_code]
      ,blk.[inbound_order_number]
      ,blk.[wh_item_master_id]
      ,blk.[item_master_id]
      ,blk.[item_number]
      ,blk.[qty_received]
      ,blk.[uom_id]
      ,blk.[uom_code]
      ,blk.[lot_number]
      ,blk.[expiry_date]
      ,blk.[receive_date]
      ,blk.[mfg_date]
      ,blk.[external_lot]
      ,blk.[appearance]
      ,blk.[contaminant]
      ,blk.[metal]
      ,blk.[remark]
      ,blk.[create_date]
      ,blk.[create_by]
      ,blk.[update_date]
      ,blk.[update_by]
      ,ISNULL(blk.[approve_status],'PENDING') AS approve_status
      ,blk.[approve_by]
      ,blk.[approve_date]
      ,blk.[approve_remark]
      ,blk.[supervisor_submit_status]
      ,blk.[supervisor_submit_by]
      ,blk.[supervisor_submit_date]
      ,blk.[supervisor_submit_remark]
      ,blk.[qmr_review_status]
      ,blk.[qmr_review_by]
      ,blk.[qmr_review_date]
      ,blk.[qmr_review_remark]
      ,blk.[ref_ex_lot]
      ,blk.[line]
      ,blk.[qr_scan_check]
      ,blk.[shift]
	  ,wh_user.user_id
	  ,rm.item_rm_id
      ,rm.item_rm_code
      ,rm.item_rm_name
	  ,itm.description AS item_description
	  ,cat.item_category
	  ,ISNULL(scan.[qc_center_status],'CHECKING') AS [qc_center_status]
	  ,scan.lims_scaned
	  ,blk.bag_qty
  FROM [t_lims_inbound_receive_bulk] blk
  INNER JOIN t_wms_item itm ON blk.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  INNER JOIN t_wms_wh_user wh_user ON blk.wh_master_id = wh_user.wh_master_id
  INNER JOIN t_wms_item_rm rm ON blk.item_master_id = rm.item_master_id 
  LEFT JOIN t_lims_qaqc_scan_bulk scan ON blk.receipt_detail_id = scan.receipt_detail_id
  WHERE rm.is_active = 'YES'
GO

-- ===== VIEW: dbo.v_lims_inbound_receive_fg (modified 2024-11-22 13:08:24)
CREATE VIEW [dbo].[v_lims_inbound_receive_fg]
AS
SELECT fg.[receipt_detail_id]
      ,fg.[wh_master_id]
      ,fg.[wh_id]
      ,fg.[supplier_id]
      ,fg.[supplier_code]
      ,fg.[inbound_order_number]
      ,fg.[wh_item_master_id]
      ,fg.[item_master_id]
      ,fg.[item_number]
      ,fg.[qty_received]
      ,fg.[uom_id]
      ,fg.[uom_code]
      ,fg.[lot_number]
      ,fg.[expiry_date]
      ,fg.[receive_date]
      ,fg.[mfg_date]
      ,fg.[external_lot]
      ,fg.[appearance]
      ,fg.[contaminant]
      ,fg.[metal]
      ,fg.[remark]
      ,fg.[create_date]
      ,fg.[create_by]
      ,fg.[update_date]
      ,fg.[update_by]
      ,ISNULL(fg.[approve_status],'PENDING') AS approve_status
      ,fg.[approve_by]
      ,fg.[approve_date]
      ,fg.[approve_remark]
      ,fg.[supervisor_submit_status]
      ,fg.[supervisor_submit_by]
      ,fg.[supervisor_submit_date]
      ,fg.[supervisor_submit_remark]
      ,fg.[qmr_review_status]
      ,fg.[qmr_review_by]
      ,fg.[qmr_review_date]
      ,fg.[qmr_review_remark]
      ,fg.[ref_ex_lot]
      ,fg.[line]
      ,fg.[qr_scan_check]
      ,fg.[shift]
	  ,fg.bulk_wh_item_master_id
      ,fg.bulk_item_master_id
      ,fg.bulk_item_number
      ,fg.bulk_item_description
      ,fg.bulk_lot_number
      ,fg.bulk_receipt_detail_id
      ,fg.packing_machine_id
      ,fg.packing_machine_code
      ,fg.keep_time
	  ,wh_user.user_id
	  ,rm.item_rm_id
      ,rm.item_rm_code
      ,rm.item_rm_name
	  ,itm.description AS item_description
	  ,cat.item_category
	  ,ISNULL(scan.[qc_center_status],'CHECKING') AS [qc_center_status]
	  ,scan.lims_scaned
	  ,fg.special_date_remark
  FROM [t_lims_inbound_receive_fg] fg
  INNER JOIN t_wms_item itm ON fg.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  INNER JOIN t_wms_wh_user wh_user ON fg.wh_master_id = wh_user.wh_master_id
  INNER JOIN t_wms_item_rm rm ON fg.item_master_id = rm.item_master_id 
  LEFT JOIN t_lims_qaqc_scan_fg scan ON fg.receipt_detail_id = scan.receipt_detail_id
  WHERE rm.is_active = 'YES'
GO

-- ===== VIEW: dbo.v_lims_lab_analysis (modified 2022-04-25 17:42:55)
CREATE VIEW [dbo].[v_lims_lab_analysis]
AS
SELECT DISTINCT qaqc.qaqc_scan_id
      ,qaqc.receipt_detail_id
      ,qaqc.item_number
      ,qaqc.item_rm_code
      ,qaqc.item_rm_name
      ,qaqc.lot_number
      ,qaqc.expiry_date
      ,qaqc.mfg_date
	  ,qaqc.microbio_plate_no
	  ,inb.receive_date
	  ,inb.item_master_id
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,ISNULL(lab.status,'PENDING') AS status
	  ,cat.item_category
	  --,submit.analysis_group
	  --,submit.tester_remain
	  --,submit.reviewer_remain
	  --,submit.supervisor_remain
	  --,lab.test_by
   --   ,lab.test_date
   --   ,lab.remark
   --   ,lab.inspection_appearance_dry
   --   ,lab.inspection_appearance_moist
   --   ,lab.inspection_color_weaker
   --   ,lab.inspection_color_darker
   --   ,lab.inspection_odour_weaker
   --   ,lab.inspection_odour_darker
   --   ,lab.inspection_taste_weaker
   --   ,lab.inspection_taste_darker
   --   ,lab.solution_appearance_liquid
   --   ,lab.solution_appearance_concentrated
   --   ,lab.solution_color_weaker
   --   ,lab.solution_color_darker
   --   ,lab.solution_odour_weaker
   --   ,lab.solution_odour_darker
   --   ,lab.solution_taste_weaker
   --   ,lab.solution_taste_darker
  FROM t_lims_qaqc_scan qaqc
  INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id AND inb.supplier_id = rm.supplier_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN  ( SELECT *,ROW_NUMBER() OVER (PARTITION BY qaqc_scan_id ORDER BY test_date desc) AS row_use FROM t_lims_lab_sensory 
  ) AS lab ON qaqc.qaqc_scan_id = lab.qaqc_scan_id AND lab.row_use = 1
  --LEFT JOIN
  --(
  --SELECT 
  --     test.qaqc_scan_id
  --    ,analysis.analysis_group
	 -- ,COUNT(test.qaqc_scan_id) as total
  --    ,COUNT(test.qaqc_scan_id) - COUNT(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE NULL END) as tester_remain
	 -- ,COUNT(test.qaqc_scan_id) - COUNT(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE NULL END) as reviewer_remain
	 -- ,COUNT(test.qaqc_scan_id) - COUNT(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE NULL END) as supervisor_remain
  --FROM t_lims_qaqc_analysis_test  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  --INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  --GROUP BY test.qaqc_scan_id,analysis.analysis_group
  --)
  --AS submit ON qaqc.qaqc_scan_id = submit.qaqc_scan_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_lims_lab_analysis_chemical (modified 2022-04-26 17:35:25)
CREATE VIEW [dbo].[v_lims_lab_analysis_chemical]
AS
SELECT lab.[qaqc_scan_id]
      ,lab.[receipt_detail_id]
      ,lab.[item_number]
      ,lab.[item_rm_code]
      ,lab.[item_rm_name]
      ,lab.[lot_number]
      ,lab.[expiry_date]
      ,lab.[mfg_date]
      ,lab.[receive_date]
      ,lab.[item_master_id]
      ,lab.[is_chemical]
      ,lab.[is_microbio]
      ,lab.[is_packaging_inspection]
      ,lab.[is_physical]
      ,lab.[is_reserve]
      ,lab.[is_sensory]
      ,lab.[status]
	  ,lab.[item_category]
	  --,chemical.receiver_no
	  --,chemical.beaker_no
	  --,chemical.test_by
	  --,chemical.test_date
	  --,lab.analysis_group
	  --,lab.tester_remain
	  --,lab.reviewer_remain
	  --,lab.supervisor_remain
  FROM v_lims_lab_analysis lab
--  LEFT JOIN
--  (
--	SELECT qaqc_scan_id,fat_receiver_no AS receiver_no,fat_beaker_no as beaker_no, test_by, test_date FROM t_lims_lab_chemical_fat
--	UNION
--	SELECT qaqc_scan_id,islb_crusible_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_islb
--	UNION
--	SELECT qaqc_scan_id,lod_receiver_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_lod
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_brix
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_kf
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_msg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_nacl
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ntg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ph
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_pt
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_sd
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_tsugar
--) AS chemical ON lab.qaqc_scan_id = chemical.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_lab_analysis_chemical_with_submit (modified 2022-05-16 16:11:14)
CREATE VIEW [dbo].[v_lims_lab_analysis_chemical_with_submit]
AS
SELECT lab.[qaqc_scan_id]
      ,lab.[receipt_detail_id]
      ,lab.[item_number]
      ,lab.[item_rm_code]
      ,lab.[item_rm_name]
      ,lab.[lot_number]
      ,lab.[expiry_date]
      ,lab.[mfg_date]
      ,lab.[receive_date]
      ,lab.[item_master_id]
      ,lab.[is_chemical]
      ,lab.[is_microbio]
      ,lab.[is_packaging_inspection]
      ,lab.[is_physical]
      ,lab.[is_reserve]
      ,lab.[is_sensory]
      ,lab.[status]
	  ,lab.[item_category]
	  --,chemical.receiver_no
	  --,chemical.beaker_no
	  --,chemical.test_by
	  --,chemical.test_date
	  ,lab.analysis_group
	  ,lab.tester_submit
	  ,lab.reviewer_submit
	  ,lab.supervisor_submit
	  ,lab.qc_center_scan_by
	  ,lab.qc_center_scan_date
	  ,lab.qc_center_status
	  ,lab.ref_ex_lot
  FROM v_lims_lab_analysis_with_submit lab
--  LEFT JOIN
--  (
--	SELECT qaqc_scan_id,fat_receiver_no AS receiver_no,fat_beaker_no as beaker_no, test_by, test_date FROM t_lims_lab_chemical_fat
--	UNION
--	SELECT qaqc_scan_id,islb_crusible_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_islb
--	UNION
--	SELECT qaqc_scan_id,lod_receiver_no AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_lod
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_brix
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_kf
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_msg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_nacl
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ntg
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_ph
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_pt
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_sd
--	UNION
--	SELECT qaqc_scan_id, null AS receiver_no, null as beaker_no, test_by, test_date FROM t_lims_lab_chemical_tsugar
--) AS chemical ON lab.qaqc_scan_id = chemical.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_lab_analysis_with_submit (modified 2023-02-01 15:59:17)
CREATE VIEW [dbo].[v_lims_lab_analysis_with_submit]
AS
SELECT DISTINCT qaqc.qaqc_scan_id
      ,qaqc.receipt_detail_id
      ,qaqc.item_number
      ,qaqc.item_rm_code
      ,qaqc.item_rm_name
      ,qaqc.lot_number
      ,qaqc.expiry_date
      ,qaqc.mfg_date
	  ,qaqc.microbio_plate_no
	  ,inb.receive_date
	  ,inb.item_master_id
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,ISNULL(lab.status,'PENDING') AS status
	  ,cat.item_category
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,qaqc.qc_center_scan_by
	  ,qaqc.qc_center_scan_date
	  ,qaqc.qc_center_status
	  ,inb.ref_ex_lot
	  --,lab.test_by
   --   ,lab.test_date
   --   ,lab.remark
   --   ,lab.inspection_appearance_dry
   --   ,lab.inspection_appearance_moist
   --   ,lab.inspection_color_weaker
   --   ,lab.inspection_color_darker
   --   ,lab.inspection_odour_weaker
   --   ,lab.inspection_odour_darker
   --   ,lab.inspection_taste_weaker
   --   ,lab.inspection_taste_darker
   --   ,lab.solution_appearance_liquid
   --   ,lab.solution_appearance_concentrated
   --   ,lab.solution_color_weaker
   --   ,lab.solution_color_darker
   --   ,lab.solution_odour_weaker
   --   ,lab.solution_odour_darker
   --   ,lab.solution_taste_weaker
   --   ,lab.solution_taste_darker
  FROM t_lims_qaqc_scan qaqc
  INNER JOIN t_lims_inbound_receive inb ON qaqc.receipt_detail_id = inb.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id AND inb.supplier_id = rm.supplier_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN  ( SELECT *,ROW_NUMBER() OVER (PARTITION BY qaqc_scan_id ORDER BY test_date desc) AS row_use FROM t_lims_lab_sensory 
  ) AS lab ON qaqc.qaqc_scan_id = lab.qaqc_scan_id AND lab.row_use = 1
  LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_id) as total
      ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test  test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_id = submit.qaqc_scan_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_lims_lab_packing_result_detail (modified 2025-05-19 08:44:49)
CREATE VIEW [dbo].[v_lims_lab_packing_result_detail]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY item_rm_code,lot_number)) AS int), 0) AS ID, *

FROM
(
	  SELECT DISTINCT
       [item_rm_code]
      ,[lot_number]
      ,[dimension_conclusion]
      ,[art_work]
      ,[printing_quality]
      ,[joint]
      ,[conformity_box]
      ,[thinkness_roll_average]
      ,[thinkness_bag_back_average]
      ,[shade_of_paper_color]
      ,[appearance]
      ,[lamination]
      ,[seal]
      ,[die_cut_style]
      ,[paper_quality]
      ,[score_line]
      ,[assembled_bag]
      ,[sealing_strength_left_min]
      ,[sealing_strength_right_min]
      ,[sealing_strength_bottom_min]
	  ,[dimension_long_ts]
      ,[dimension_long_ts_cal]
      ,[dimension_wide_ts]
      ,[dimension_wide_ts_cal]
      ,[dimension_high_ts]
      ,[dimension_high_ts_cal]
      ,[dimension_long_up]
      ,[dimension_wide_up]
      ,[dimension_high_up]
      ,[dimension_high_up_cal]
      ,[dimension_long_cube]
      ,[dimension_long_cube_cal]
      ,[dimension_wide_cube]
      ,[dimension_wide_cube_cal]
      ,[dimension_high_cube]
      ,[dimension_high_cube_cal]
	  ,[dimension_left]
      ,[dimension_right]
      ,[dimension_gusset_left]
      ,[dimension_gusset_right]
      ,[dimension_long_mm]
      ,[dimension_wide_mm]
      ,[dimension_high_mm]
      ,[dimension_long_cm]
      ,[dimension_wide_cm]
      ,[dimension_wide_inch]
      ,[dimension_high_inch]
	  ,[dimension_pitch_range]
      ,[dimension_wide_paper_bag]
      ,[dimension_long_paper_bag]
      ,[dimension_wide_pe_bag]
      ,[dimension_long_pe_bag]
      ,[dimension_wide_quick_meal]
      ,[dimension_long_quick_meal]
      ,[dimension_high_quick_meal]
      ,[dimension_high_quick_meal_cal]
      ,[sealing_strength_side_left]
      ,[sealing_strength_side_right]
      ,[sealing_strength_side_min]
      ,[sealing_strength_bottom_front]
      ,[sealing_strength_bottom_back]
      ,[sealing_strength_bottom_fb_min]
      ,[sealing_strength_venting_seal_right]
      ,[sealing_strength_venting_seal_min]
      ,[sealing_strength_heat_seal_strength_no_2]
  FROM t_lims_lab_packing_inspection_detail
) AS T
GO

-- ===== VIEW: dbo.v_lims_lab_sensory (modified 2022-04-26 16:03:22)
CREATE VIEW [dbo].[v_lims_lab_sensory]
AS
SELECT sensory.[sensory_lab_id]
      ,sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_lab_sensory  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_id,count(sensory_lab_id) as total  FROM t_lims_lab_sensory  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_id) T
  ) TC ON sensory.qaqc_scan_id = TC.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_lab_sensory_appearance (modified 2022-06-10 14:29:07)
CREATE VIEW [dbo].[v_lims_lab_sensory_appearance]
AS
SELECT sensory.[sensory_lab_id]
      ,sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_lab_sensory_appearance  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_id,count(sensory_lab_id) as total  FROM t_lims_lab_sensory_appearance  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_id) T
  ) TC ON sensory.qaqc_scan_id = TC.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_lab_sensory_color_abl (modified 2022-05-17 16:27:34)
CREATE VIEW [dbo].[v_lims_lab_sensory_color_abl]
AS
SELECT a.[sensory_lab_id]
      ,a.[qaqc_scan_id]
      ,a.[item_rm_code]
      ,a.[item_rm_name]
      ,a.[lot_number]
      ,a.[status]
      ,a.[receive_date]
      ,a.[test_by]
      ,a.[test_date]
      ,a.[remark] + ' ' + b.[remark] +' ' + l.[remark] as [remark]
      ,a.[color_a_value_1]
      ,a.[color_a_value_2]
      ,a.[color_a_value_avg]
	  ,b.[color_b_value_1]
      ,b.[color_b_value_2]
      ,b.[color_b_value_avg]
	  ,l.[color_l_value_1]
      ,l.[color_l_value_2]
      ,l.[color_l_value_avg]
  FROM t_lims_lab_sensory_color_a a 
  LEFT JOIN t_lims_lab_sensory_color_b b on a.qaqc_scan_id = b.qaqc_scan_id
  LEFT JOIN t_lims_lab_sensory_color_l l on a.qaqc_scan_id = l.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_lab_sensory_flavor (modified 2022-06-10 14:28:16)
CREATE VIEW [dbo].[v_lims_lab_sensory_flavor]
AS
SELECT sensory.[sensory_lab_id]
      ,sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_lab_sensory_flavor  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_id,count(sensory_lab_id) as total  FROM t_lims_lab_sensory_flavor  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_id) T
  ) TC ON sensory.qaqc_scan_id = TC.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_lab_sensory_odour (modified 2022-06-10 14:29:28)
CREATE VIEW [dbo].[v_lims_lab_sensory_odour]
AS
SELECT sensory.[sensory_lab_id]
      ,sensory.[qaqc_scan_id]
      ,sensory.[item_rm_code]
      ,sensory.[item_rm_name]
      ,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
  FROM t_lims_lab_sensory_odour  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_id,count(sensory_lab_id) as total  FROM t_lims_lab_sensory_odour  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_id) T
  ) TC ON sensory.qaqc_scan_id = TC.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_pm_checking_list (modified 2022-04-21 12:11:15)
CREATE VIEW [dbo].[v_lims_pm_checking_list]
AS
SELECT ISNULL(row_number() OVER (ORDER BY [supplier_id],[item_master_id]),0) auto_id, [item_master_id], [supplier_id], [item_pm_id] as pm_checking_list, pack_mat from 

( SELECT      
       [item_master_id]
      ,[supplier_id]						
      ,[wrong_thickness]				AS [Wrong thickness]
      ,[wrong_size_dimension]			AS [Wrong size/dimension]
      ,[wrong_shape_appearance]			AS [Wrong shape/appearance]
      ,[heat_seal_strength]				AS [Heat seal strength]
      ,[roll_damage]					AS [Roll damage]
      ,[wrong_artwork]					AS [Wrong artwork]
      ,[shade_of_color]					AS [Shade of color]
      ,[delamination]					AS [Delamination]
      ,[physical_contamination]			AS [Physical contamination]
      ,[smell_contamination]			AS [Smell contamination]
      ,[easy_cut_area_position]			AS [Easy cut area position]
      ,[tear_ability]					AS [Tear ability]
      ,[over_film_joint_per_roll]		AS [Over film joint per roll]
      ,[bad_packaging]					AS [Bad packaging]
      ,[loop_color]						AS [Loop color]
      ,[leakage_tearing]				AS [Leakage/Tearing]
      ,[leakage_of_seal]				AS [Leakage of seal]
      ,[poor_artwork]					AS [Poor artwork]
      ,[un_strong_joint]				AS [Un-strong joint]
      ,[wet_box]						AS [Wet box]
      ,[wrong_color_of_paper]			AS [Wrong color of paper]
      ,[more_tulcum]					AS [More tulcum]
      ,[unsmooth_air_hole]				AS [Unsmooth air hole]
      ,[cannot_open]					AS [Cannot open]
      ,[wrinkle_leakage_of_box]			AS [Wrinkle/Leakage of box]
      ,[wrong_fda_no]					AS [Wrong FDA No.]
      ,[wet_partition]					AS [Wet partition]
  FROM t_wms_item_pm) PM

UNPIVOT

(pack_mat FOR [item_pm_id] IN (
       [Wrong thickness]
      ,[Wrong size/dimension]
      ,[Wrong shape/appearance]
      ,[Heat seal strength]
      ,[Roll damage]
      ,[Wrong artwork]
      ,[Shade of color]
      ,[Delamination]
      ,[Physical contamination]
      ,[Smell contamination]
      ,[Easy cut area position]
      ,[Tear ability]
      ,[Over film joint per roll]
      ,[Bad packaging]
      ,[Loop color]
      ,[Leakage/Tearing]
      ,[Leakage of seal]
      ,[Poor artwork]
      ,[Un-strong joint]
      ,[Wet box]
      ,[Wrong color of paper]
      ,[More tulcum]
      ,[Unsmooth air hole]
      ,[Cannot open]
      ,[Wrinkle/Leakage of box]
      ,[Wrong FDA No.]
      ,[Wet partition])

) as UNPIVT_PM
GO

-- ===== VIEW: dbo.v_lims_process_control_test_bulk_with_submit (modified 2026-09-08 13:34:39)
-- ============================================================================
-- 3) v_lims_process_control_test_bulk_with_submit: add result_status
--    ALTER VIEW must be the only statement in its batch, hence the GO above.
-- ============================================================================

CREATE VIEW [dbo].[v_lims_process_control_test_bulk_with_submit]
AS
select

 inb.receipt_detail_id
,wh_user.user_id
,inb.wh_master_id
,inb.wh_id
,inb.inbound_order_number
,cat.item_category
,inb.item_master_id
,inb.item_number
,itm.description
,inb.qty_received
,inb.uom_id
,inb.uom_code
,inb.lot_number
,inb.expiry_date
,inb.receive_date
,inb.mfg_date
,inb.external_lot
,inb.remark
,inb.create_by
,inb.create_date
,inb.update_date
,inb.update_by
,inb.approve_status
,inb.approve_by
,inb.approve_date
,inb.approve_remark
,inb.supervisor_submit_status
,inb.supervisor_submit_by
,inb.supervisor_submit_date
,inb.supervisor_submit_remark
,inb.qmr_review_status
,inb.qmr_review_by
,inb.qmr_review_date
,inb.qmr_review_remark
,inb.ref_ex_lot
,inb.line
,inb.shift
,inb.qr_scan_check
,rm.item_rm_id
,rm.item_rm_code
,rm.item_rm_name
,CASE WHEN submit.submit = 0 THEN 'YES' ELSE 'NO' END AS submit
,CASE WHEN submit.approve = 0 THEN 'YES' ELSE 'NO' END AS approve
,submit.approve_status as supervisor_approval_status
,submit.submit_by
,submit.result_status
from t_lims_inbound_receive_bulk inb
inner join t_wms_wh_user wh_user on inb.wh_master_id = wh_user.wh_master_id
and wh_user.is_active = 'YES'
AND wh_user.wh_master_id IN
(
'3BFC7DE7-2F87-4BCB-B468-F81F380FE2D2',
'BE1633AC-04F6-4896-A9CD-85C7F614DC7B',
'6999ED84-D863-48CB-BD2F-2B7BBA887430',
'91881008-AB1D-4792-93D9-F1B21BA37368',
'F0CF3548-D684-4FF2-9FF2-491C980BB877'
)
inner join t_wms_item_rm rm on inb.item_master_id = rm.item_master_id
and rm.is_active = 'YES' AND rm.supplier_id IS NULL
inner join t_wms_item itm on inb.item_master_id  = itm.item_master_id
and itm.is_active = 'YES' and itm.category_id = '907B6D90-8DE2-48DA-AC96-6221907D24A2'
inner join t_wms_category cat on itm.category_id = cat.category_id
and cat.category_id = '907B6D90-8DE2-48DA-AC96-6221907D24A2'
left join
(
  SELECT receipt_detail_id
	  ,approve_status
	  ,submit_by
      ,COUNT(receipt_detail_id) as total
      ,COUNT(receipt_detail_id) - COUNT(CASE WHEN submit = 1 THEN 1 ELSE NULL END) as submit
	  ,COUNT(receipt_detail_id) - COUNT(CASE WHEN approve = 1 THEN 1 ELSE NULL END) as approve
	  ,CASE WHEN COUNT(CASE WHEN result_status = 0 THEN 1 ELSE NULL END) = 0 THEN 'PASS' ELSE 'NOT PASS' END as result_status
 FROM
 (
	  SELECT
       test.receipt_detail_id
	  ,CASE WHEN test.approve_status = '' or test.approve_status = 'RECHECK' or test.approve_status is null THEN 'PENDING' ELSE test.approve_status END AS approve_status
	  ,test.submit
	  ,test.approve
	  ,test.submit_by
	  ,CASE WHEN  test.prefix_limit = 'NONE' THEN CASE WHEN  test.result = test.standard_result THEN 1 ELSE 0 END ELSE CASE WHEN  test.result = 'PASS' THEN 1 ELSE 0 END END AS result_status

  FROM t_lims_qaqc_process_control_bulk_test  test
  INNER JOIN t_lims_manage_process_control method ON test.manage_process_control_id = method.manage_process_control_id
) AS T
GROUP BY receipt_detail_id,approve_status,submit_by
  ) AS submit ON inb.receipt_detail_id = submit.receipt_detail_id
  WHERE inb.approve_status = 'PASS' and rm.is_active = 'YES' and submit.total <> 0
GO

-- ===== VIEW: dbo.v_lims_process_control_test_fg_with_submit (modified 2024-09-19 11:02:29)
CREATE VIEW [dbo].[v_lims_process_control_test_fg_with_submit]
AS
 select
 inb.receipt_detail_id
,wh_user.user_id
,inb.wh_master_id
,inb.wh_id
,inb.inbound_order_number
,cat.item_category
,inb.item_master_id
,inb.item_number
,itm.description
,inb.qty_received
,inb.uom_id
,inb.uom_code
,inb.lot_number
,inb.expiry_date
,inb.receive_date
,inb.mfg_date
,inb.external_lot
,inb.remark
,inb.create_by
,inb.create_date
,inb.update_date
,inb.update_by
,inb.approve_status
,inb.approve_by
,inb.approve_date
,inb.approve_remark
,inb.supervisor_submit_status
,inb.supervisor_submit_by
,inb.supervisor_submit_date
,inb.supervisor_submit_remark
,inb.qmr_review_status
,inb.qmr_review_by
,inb.qmr_review_date
,inb.qmr_review_remark
,inb.ref_ex_lot
,inb.line
,inb.qr_scan_check
,rm.item_rm_id
,rm.item_rm_code
,rm.item_rm_name
,bulk_wh_item_master_id
,bulk_item_master_id
,bulk_item_number
,bulk_item_description
,bulk_lot_number
,bulk_receipt_detail_id
,packing_machine_id
,packing_machine_code
,inb.shift
,keep_time
,CASE WHEN submit.submit = 0 THEN 'YES' ELSE 'NO' END AS submit
,CASE WHEN submit.approve = 0 THEN 'YES' ELSE 'NO' END AS approve
,submit.approve_status as supervisor_approval_status
,submit.submit_by
,submit.result_status
from t_lims_inbound_receive_fg inb
inner join t_wms_wh_user wh_user on inb.wh_master_id = wh_user.wh_master_id
inner join t_wms_item_rm rm on inb.item_master_id = rm.item_master_id  
inner join t_wms_item itm on inb.item_master_id  = itm.item_master_id
inner join t_wms_category cat on itm.category_id = cat.category_id
left join
(
 SELECT receipt_detail_id
	  ,approve_status
	  ,submit_by
      ,COUNT(receipt_detail_id) as total
      ,COUNT(receipt_detail_id) - COUNT(CASE WHEN submit = 1 THEN 1 ELSE NULL END) as submit
	  ,COUNT(receipt_detail_id) - COUNT(CASE WHEN approve = 1 THEN 1 ELSE NULL END) as approve
	  ,CASE WHEN COUNT(CASE WHEN result_status = 0 THEN 1 ELSE NULL END) = 0 THEN 'PASS' ELSE 'NOT PASS' END as result_status
 FROM
 (
	  SELECT 
       test.receipt_detail_id
	  ,CASE WHEN test.approve_status = '' or test.approve_status = 'RECHECK' or test.approve_status is null THEN 'PENDING' ELSE test.approve_status END AS approve_status
	  ,test.submit
	  ,test.approve
	  ,test.submit_by
	  ,CASE WHEN  test.prefix_limit = 'NONE' THEN CASE WHEN  test.result = test.standard_result THEN 1 ELSE 0 END ELSE CASE WHEN  test.result = 'PASS' THEN 1 ELSE 0 END END AS result_status
	  
  FROM t_lims_qaqc_process_control_fg_test  test
  INNER JOIN t_lims_manage_process_control method ON test.manage_process_control_id = method.manage_process_control_id
) AS T
GROUP BY receipt_detail_id,approve_status,submit_by
  ) AS submit ON inb.receipt_detail_id = submit.receipt_detail_id
  WHERE inb.approve_status = 'PASS' and rm.is_active = 'YES' and submit.total <> 0
GO

-- ===== VIEW: dbo.v_lims_qaqc_analysis_test (modified 2022-08-23 08:31:32)
CREATE VIEW [dbo].[v_lims_qaqc_analysis_test]
AS
	SELECT test.[analysis_test_id]
      ,test.[qaqc_scan_id]
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_id is null THEN test.[result] ELSE 
				CASE WHEN  test2.is_tester_submit = 1 THEN test2.result ELSE null END 
			END
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_id is null THEN test.[update_by]  ELSE 
				CASE WHEN  test2.is_tester_submit = 1 THEN test2.[update_by] ELSE null END 
			END
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,method.frequency_type
	  ,method.test_unit
	  ,method.test_days
	  ,method.sensory_lab
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
  FROM t_lims_qaqc_analysis_test test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  LEFT JOIN t_lims_qaqc_analysis_test test2 on test.ref_analysis_test_id = test2.analysis_test_id
  --WHERE test.is_tester_submit = 1
GO

-- ===== VIEW: dbo.v_lims_qaqc_analysis_test_bulk (modified 2024-07-25 11:31:00)
CREATE VIEW [dbo].[v_lims_qaqc_analysis_test_bulk]
AS
	SELECT test.[analysis_test_bulk_id]
      ,test.[qaqc_scan_bulk_id]
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_bulk_id is null THEN test.[result] ELSE 
				CASE WHEN  test2.is_tester_submit = 1 THEN test2.result ELSE null END 
			END
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_bulk_id is null THEN test.[update_by]  ELSE 
				CASE WHEN  test2.is_tester_submit = 1 THEN test2.[update_by] ELSE null END 
			END
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,method.frequency_type
	  ,method.test_unit
	  ,method.test_days
	  ,method.sensory_lab
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
  FROM t_lims_qaqc_analysis_test_bulk test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id and method.item_rm_id IN (select item_rm_id from t_wms_item_rm where supplier_id IS NULL)
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  LEFT JOIN t_lims_qaqc_analysis_test_bulk test2 on test.ref_analysis_test_bulk_id = test2.analysis_test_bulk_id
  --WHERE test.is_tester_submit = 1
GO

-- ===== VIEW: dbo.v_lims_qaqc_analysis_test_bulk_supervisor (modified 2024-09-09 10:27:52)
CREATE VIEW [dbo].[v_lims_qaqc_analysis_test_bulk_supervisor]
AS
	SELECT test.[analysis_test_bulk_id]
      ,test.[qaqc_scan_bulk_id]
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_bulk_id is null THEN test.[result] ELSE 
				CASE WHEN  test2.is_reviewer_submit = 1 THEN test2.result ELSE null END 
			END
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_bulk_id is null THEN test.[update_by]  ELSE 
				CASE WHEN  test2.is_reviewer_submit = 1 THEN test2.[update_by] ELSE null END 
			END
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,test.frequency_type
	  ,test.test_unit
	  ,method.test_days
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN test.is_supervisor_submit_status WHEN test.is_supervisor_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
	  ,method.is_active
	  ,method.test_report_active
  FROM t_lims_qaqc_analysis_test_bulk test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  LEFT JOIN t_lims_qaqc_analysis_test_bulk test2 on test.ref_analysis_test_bulk_id = test2.analysis_test_bulk_id
GO

-- ===== VIEW: dbo.v_lims_qaqc_analysis_test_fg (modified 2022-12-13 13:41:40)
CREATE VIEW [dbo].[v_lims_qaqc_analysis_test_fg]
AS
	SELECT test.[analysis_test_fg_id]
      ,test.[qaqc_scan_fg_id]
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_fg_id is null THEN test.[result] ELSE 
				CASE WHEN  test2.is_tester_submit = 1 THEN test2.result ELSE null END 
			END
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_fg_id is null THEN test.[update_by]  ELSE 
				CASE WHEN  test2.is_tester_submit = 1 THEN test2.[update_by] ELSE null END 
			END
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,method.frequency_type
	  ,method.test_unit
	  ,method.test_days
	  ,method.sensory_lab
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
  FROM t_lims_qaqc_analysis_test_fg test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  LEFT JOIN t_lims_qaqc_analysis_test_fg test2 on test.ref_analysis_test_fg_id = test2.analysis_test_fg_id
  --WHERE test.is_tester_submit = 1
GO

-- ===== VIEW: dbo.v_lims_qaqc_analysis_test_fg_supervisor (modified 2024-09-09 10:27:52)
CREATE VIEW [dbo].[v_lims_qaqc_analysis_test_fg_supervisor]
AS
	SELECT test.[analysis_test_fg_id]
      ,test.[qaqc_scan_fg_id]
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_fg_id is null THEN test.[result] ELSE 
				CASE WHEN  test2.is_reviewer_submit = 1 THEN test2.result ELSE null END 
			END
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_fg_id is null THEN test.[update_by]  ELSE 
				CASE WHEN  test2.is_reviewer_submit = 1 THEN test2.[update_by] ELSE null END 
			END
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,test.frequency_type
	  ,test.test_unit
	  ,method.test_days
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN test.is_supervisor_submit_status WHEN test.is_supervisor_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
	  ,method.is_active
	  ,method.test_report_active
  FROM t_lims_qaqc_analysis_test_fg test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  LEFT JOIN t_lims_qaqc_analysis_test_fg test2 on test.ref_analysis_test_fg_id = test2.analysis_test_fg_id
  --WHERE test.is_tester_submit = 1
GO

-- ===== VIEW: dbo.v_lims_qaqc_analysis_test_supervisor (modified 2024-09-09 10:27:52)
CREATE VIEW [dbo].[v_lims_qaqc_analysis_test_supervisor]
AS
	SELECT test.[analysis_test_id]
      ,test.[qaqc_scan_id]
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_id is null THEN test.[result] ELSE 
				CASE WHEN  test2.is_reviewer_submit = 1 THEN test2.result ELSE null END 
			END
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 
			CASE WHEN test.ref_analysis_test_id is null THEN test.[update_by]  ELSE 
				CASE WHEN  test2.is_reviewer_submit = 1 THEN test2.[update_by] ELSE null END 
			END
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,test.frequency_type
	  ,test.test_unit
	  ,method.test_days
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN test.is_supervisor_submit_status WHEN test.is_supervisor_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
	  ,method.is_active
	  ,method.test_report_active
  FROM t_lims_qaqc_analysis_test test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  LEFT JOIN t_lims_qaqc_analysis_test test2 on test.ref_analysis_test_id = test2.analysis_test_id
  --WHERE test.is_tester_submit = 1
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan (modified 2026-02-12 08:57:00)
CREATE VIEW [dbo].[v_lims_qaqc_scan]
AS
SELECT * FROM
(
SELECT inb.[receipt_detail_id]
      ,inb.[wh_master_id]
      ,inb.[wh_id]
      ,inb.[supplier_id]
      ,inb.[supplier_code]
	  ,CASE WHEN ISNULL(inb.supplier_name,'') ='' THEN sup.supplier_name ELSE inb.supplier_name END AS [supplier_name]
      ,inb.[inbound_order_number]
      ,inb.[item_master_id]
      ,inb.[item_number]
      ,inb.[qty_received]
      ,inb.[uom_id]
      ,inb.[uom_code]
      ,inb.[lot_number]
      ,inb.[expiry_date]
      ,inb.[receive_date]
      ,inb.[mfg_date]
      ,inb.[external_lot]
      ,inb.[appearance]
      ,inb.[contaminant]
      ,inb.[metal]
      ,inb.[remark]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'PENDING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qmr_review_status,'QUARANTINE') AS [qmr_review_status]
      ,inb.[qmr_review_by]
      ,inb.[qmr_review_date]
	  ,inb.[qmr_review_remark]
	  ,inb.ref_ex_lot
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  ,ISNULL(qaqc.[qc_coa_status],'PENDING') AS [qc_coa_status]
      ,qaqc.[qc_coa_by]
      ,qaqc.[qc_coa_date]
	  ,qaqc.[qc_coa_remark]
	  ,CASE WHEN ISNULL(qaqc.qc_coa_status,'') <> '' THEN qaqc.qc_coa_status ELSE ISNULL(qaqc.[qa_coa_status],'PENDING') END  AS [qa_coa_status]
      ,CASE WHEN ISNULL(qaqc.qc_coa_status,'') <> '' THEN [qc_coa_by] ELSE qaqc.[qa_coa_by] END  AS [qa_coa_by]
      ,CASE WHEN ISNULL(qaqc.qc_coa_status,'') <> '' THEN [qc_coa_date] ELSE qaqc.[qa_coa_date] END  AS [qa_coa_date]
	  ,CASE WHEN ISNULL(qaqc.qc_coa_status,'') <> '' THEN [qc_coa_remark] ELSE qaqc.[qa_coa_remark]END  AS [qa_coa_remark]
	  ,rm.item_rm_id
	  ,CASE WHEN ISNULL(qaqc.item_rm_code,'') ='' THEN rm.item_rm_code ELSE qaqc.item_rm_code END AS [item_rm_code]
	  ,CASE WHEN ISNULL(qaqc.item_rm_name,'') ='' THEN rm.item_rm_name ELSE qaqc.item_rm_name END AS [item_rm_name]
	  ,rm.contaminate
	  ,rm.low_risk
	  ,rm.special_low_risk
	  ,rm.special_low_risk_fqt
	  ,rm.allergen
	  ,rm.analysis_result
	  ,rm.coa
	  ,rm.special_low_risk_qc
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  --,ISNULL(qaqc.[analysis_test_status],'CHECKING') AS [analysis_test_status]
   --   ,qaqc.[analysis_test_by]
   --   ,qaqc.[analysis_test_date]
	  ,qaqc.qaqc_scan_id
	  ,ISNULL(qaqc.[qc_supervisor_status],'PENDING') AS [qc_supervisor_status]
      ,qaqc.[qc_supervisor_by]
      ,qaqc.[qc_supervisor_date]
	  ,CASE WHEN inb.qmr_review_status = 'RECHECK' THEN 'QMR Recheck : ' + qmr_review_remark ELSE qaqc.[qc_supervisor_remark] END AS [qc_supervisor_remark]
	  ,CASE WHEN ISNULL(qaqc.[qc_supervisor_status],'') <> '' THEN qaqc.[qc_supervisor_status] ELSE ISNULL(qaqc.[qa_supervisor_status],'PENDING') END AS [qa_supervisor_status]
      ,CASE WHEN ISNULL(qaqc.[qc_supervisor_status],'') <> '' THEN qaqc.[qc_supervisor_by] ELSE qaqc.[qa_supervisor_by] END AS [qa_supervisor_by]
      ,CASE WHEN ISNULL(qaqc.[qc_supervisor_status],'') <> '' THEN qaqc.[qc_supervisor_date] ELSE qaqc.[qa_supervisor_date] END AS [qa_supervisor_date]
	  ,CASE WHEN ISNULL(qaqc.[qc_supervisor_status],'') <> '' THEN qaqc.[qc_supervisor_status] ELSE CASE WHEN inb.qmr_review_status = 'RECHECK' THEN 'QMR Recheck : ' + qmr_review_remark ELSE qaqc.[qa_supervisor_remark] END END AS [qa_supervisor_remark]
	  ,cat.item_category
	  --,analysis.is_reviewer_submit
	  --,analysis.is_supervisor_submit
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,CASE WHEN inb.qmr_review_status = 'RECHECK' THEN 'QMR Recheck : ' + qmr_review_remark ELSE submit.is_supervisor_submit_status END AS is_supervisor_submit_status
	  ,ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id, CAST(YEAR(inb.create_date) AS VARCHAR(4)),CAST(MONTH(inb.create_date) AS VARCHAR(2)) ORDER BY inb.create_date ) AS sequence_lot_month
	  ,qaqc.item_rm_code as qc_rm_code
	  ,inb.approve_remark
	  ,inb.supervisor_submit_remark
	  ,qaqc.is_hold
	  ,qaqc.is_unhold
	  ,dbo.usf_lims_fg_analysis_all_method(qaqc.qaqc_scan_id) AS in_spec
  FROM t_lims_inbound_receive inb
  LEFT JOIN t_lims_qaqc_scan qaqc on inb.receipt_detail_id = qaqc.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id AND inb.supplier_id = rm.supplier_id 
  --AND qaqc.item_rm_code = rm.item_rm_code
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  INNER JOIN t_wms_supplier sup ON inb.supplier_id = sup.supplier_id
 -- LEFT JOIN 
 -- (
	--SELECT DISTINCT [qaqc_scan_id],[is_reviewer_submit],[is_supervisor_submit]   
	--FROM t_lims_qaqc_analysis_test WHERE (is_reviewer_submit is not null or is_supervisor_submit is not null)
 -- ) analysis ON qaqc.qaqc_scan_id = analysis.qaqc_scan_id
  LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_id
	  ,test.is_supervisor_submit_status
      --,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_id) as total
      ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  --INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_id,test.is_supervisor_submit_status
  --,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_id = submit.qaqc_scan_id
  WHERE inb.supervisor_submit_status = 'PASS' and rm.is_active = 'YES'
  )

  AS T
  where item_rm_code = CASE WHEN qc_rm_code is not null THEN qc_rm_code ELSE item_rm_code END
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_bulk (modified 2025-10-22 13:18:32)
CREATE VIEW [dbo].[v_lims_qaqc_scan_bulk]
AS
SELECT * FROM
(
SELECT inb.[receipt_detail_id]
      ,inb.[wh_master_id]
      ,inb.[wh_id]
      ,inb.[supplier_id]
      ,inb.[supplier_code]
	  --,sup.supplier_name
      ,inb.[inbound_order_number]
      ,inb.[item_master_id]
      ,inb.[item_number]
      ,inb.[qty_received]
      ,inb.[uom_id]
      ,inb.[uom_code]
      ,inb.[lot_number]
      ,inb.[expiry_date]
      ,inb.[receive_date]
      ,inb.[mfg_date]
      ,inb.[external_lot]
      ,inb.[appearance]
      ,inb.[contaminant]
      ,inb.[metal]
      ,inb.[remark]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'PENDING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qmr_review_status,'QUARANTINE') AS [qmr_review_status]
      ,inb.[qmr_review_by]
      ,inb.[qmr_review_date]
	  ,inb.[qmr_review_remark]
	  ,inb.ref_ex_lot
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  ,rm.item_rm_id
	  ,rm.item_rm_code
	  ,rm.item_rm_name
	  ,rm.contaminate
	  ,rm.low_risk
	  ,rm.special_low_risk
	  ,rm.special_low_risk_fqt
	  ,rm.allergen
	  ,rm.analysis_result
	  ,rm.coa
	  ,rm.special_low_risk_qc
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,qaqc.qaqc_scan_bulk_id

	  ,cat.item_category
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,CASE WHEN inb.qmr_review_status = 'RECHECK' THEN 'QMR Recheck : ' + qmr_review_remark ELSE submit.is_supervisor_submit_status END AS is_supervisor_submit_status
	  ,ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id, CAST(YEAR(inb.create_date) AS VARCHAR(4)),CAST(MONTH(inb.create_date) AS VARCHAR(2)) ORDER BY inb.create_date ) AS sequence_lot_month
	  ,qaqc.item_rm_code as qc_rm_code
	  ,ISNULL(inb.line,'') AS line
	  ,inb.shift
	  ,rm.process_control
	  ,CASE WHEN inb.line IS NULL THEN ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id, CAST(YEAR(inb.create_date) AS VARCHAR(4)) ORDER BY inb.create_date ) ELSE  ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id,inb.line, CAST(YEAR(inb.create_date) AS VARCHAR(4)) ORDER BY inb.create_date ) END AS sequence_lot_year
	  ,qaqc.is_hold
	  ,qaqc.is_unhold
	  ,dbo.usf_lims_fg_analysis_all_method(qaqc.qaqc_scan_bulk_id) AS in_spec
  FROM t_lims_inbound_receive_bulk inb
  LEFT JOIN t_lims_qaqc_scan_bulk qaqc on inb.receipt_detail_id = qaqc.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id
  --AND inb.supplier_id = rm.supplier_id 
  --AND qaqc.item_rm_code = rm.item_rm_code
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  --INNER JOIN t_wms_supplier sup ON inb.supplier_id = sup.supplier_id
  LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_bulk_id
	  ,test.is_supervisor_submit_status
      --,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_bulk_id) as total
      ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test_bulk  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  --INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_bulk_id,test.is_supervisor_submit_status
  --,analysis.analysis_group
			
 
  )
  AS submit ON qaqc.qaqc_scan_bulk_id = submit.qaqc_scan_bulk_id
  WHERE inb.approve_status = 'PASS' and rm.is_active = 'YES'
  )

  AS T
  where item_rm_code = CASE WHEN qc_rm_code is not null THEN qc_rm_code ELSE item_rm_code END
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_bulk_item_rm (modified 2022-11-18 16:20:19)
CREATE VIEW [dbo].[v_lims_qaqc_scan_bulk_item_rm]
AS


SELECT	ISNULL(Convert(int,ROW_NUMBER() OVER(ORDER BY inb.receipt_detail_id)),0) as row_no 
	,inb.receipt_detail_id
	,inb.inbound_order_number
	,inb.receive_date
	,inb.item_number
	,lims.item_rm_code
	,lims.item_rm_name
	-- item lims
	,inb.lot_number
	,inb.mfg_date
	,Convert(date,inb.expiry_date) as expiry_date
	,lims.sampling_type
	,lims.sampling_status
	,lims.sampling_name
	,lims.sampling_unit

FROM t_lims_inbound_receive_bulk inb
INNER JOIN (SELECT temp.item_master_id , temp.item_rm_code, temp.item_rm_name,temp.supplier_id,  UnP.sampling_type, UnP.sampling_status, UnP.sampling_name, UnP.sampling_unit
FROM t_wms_item_rm temp
CROSS APPLY
( SELECT 'Sensory' as sampling_type , is_sensory AS sampling_status, sensory_name as sampling_name, sensory_unit as sampling_unit
  UNION ALL
  SELECT 'Chemical' as sampling_type , is_chemical AS sampling_status, chemical_name as sampling_name, chemical_unit as sampling_unit
  UNION ALL
  SELECT 'Microbio' as sampling_type ,is_microbio AS sampling_status, microbio_name as sampling_name, microbio_unit as sampling_unit
  UNION ALL
  SELECT 'Physical' as sampling_type , is_physical AS sampling_status, physical_name as sampling_name, physical_unit as sampling_unit
  UNION ALL
  SELECT 'Reserve' as sampling_type , is_reserve AS sampling_status, reserve_name as sampling_name, reserve_unit as sampling_unit
  --UNION ALL
  --SELECT 'Packaging Inspection' as sampling_type , is_packaging_inspection AS sampling_status, packaging_inspection_name as sampling_name, packaging_inspection_unit as sampling_unit
) UnP where temp.is_active = 'YES') lims on inb.item_master_id = lims.item_master_id 

where  lims.sampling_status = 1

group by inb.receipt_detail_id
	,inb.inbound_order_number
	,inb.receive_date
	,inb.item_number
	,lims.item_rm_code
	,lims.item_rm_name
	-- item lims
	,inb.lot_number
	,inb.mfg_date
	,inb.expiry_date
	,lims.sampling_type
	,lims.sampling_status
	,lims.sampling_name
	,lims.sampling_unit
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_bulk_with_submit (modified 2023-01-30 12:14:47)
CREATE VIEW [dbo].[v_lims_qaqc_scan_bulk_with_submit]
AS
SELECT inb.[receipt_detail_id]
      ,inb.[wh_master_id]
      ,inb.[wh_id]
      ,inb.[supplier_id]
      ,inb.[supplier_code]
      ,inb.[inbound_order_number]
      ,inb.[item_master_id]
      ,inb.[item_number]
      ,inb.[qty_received]
      ,inb.[uom_id]
      ,inb.[uom_code]
      ,inb.[lot_number]
      ,inb.[expiry_date]
      ,inb.[receive_date]
      ,inb.[mfg_date]
      ,inb.[external_lot]
      ,inb.[appearance]
      ,inb.[contaminant]
      ,inb.[metal]
      ,inb.[remark]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'CHECKING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qmr_review_status,'CHECKING') AS [qmr_review_status]
      ,inb.[qmr_review_by]
      ,inb.[qmr_review_date]
	  ,inb.[qmr_review_remark]
	  ,inb.ref_ex_lot
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  --,ISNULL(qaqc.[qc_coa_status],'PENDING') AS [qc_coa_status]
   --   ,qaqc.[qc_coa_by]
   --   ,qaqc.[qc_coa_date]
	  --,qaqc.[qc_coa_remark]
	  --,ISNULL(qaqc.[qa_coa_status],'PENDING') AS [qa_coa_status]
   --   ,qaqc.[qa_coa_by]
   --   ,qaqc.[qa_coa_date]
	  --,qaqc.[qa_coa_remark]
	  ,rm.item_rm_id
	  ,rm.item_rm_code
	  ,rm.item_rm_name
	  ,rm.contaminate
	  ,rm.low_risk
	  ,rm.special_low_risk
	  ,rm.special_low_risk_fqt
	  ,rm.allergen
	  ,rm.analysis_result
	  ,rm.coa
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  --,ISNULL(qaqc.[analysis_test_status],'CHECKING') AS [analysis_test_status]
   --   ,qaqc.[analysis_test_by]
   --   ,qaqc.[analysis_test_date]
	  ,qaqc.qaqc_scan_bulk_id
	  --,ISNULL(qaqc.[qc_supervisor_status],'PENDING') AS [qc_supervisor_status]
   --   ,qaqc.[qc_supervisor_by]
   --   ,qaqc.[qc_supervisor_date]
	  --,qaqc.[qc_supervisor_remark]
	  --,ISNULL(qaqc.[qa_supervisor_status],'PENDING') AS [qa_supervisor_status]
   --   ,qaqc.[qa_supervisor_by]
   --   ,qaqc.[qa_supervisor_date]
	  --,qaqc.[qa_supervisor_remark]
	  ,cat.item_category
	  --,analysis.is_reviewer_submit
	  --,analysis.is_supervisor_submit
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
  FROM t_lims_inbound_receive_bulk inb
  LEFT JOIN t_lims_qaqc_scan_bulk qaqc on inb.receipt_detail_id = qaqc.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id 
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
 -- LEFT JOIN 
 -- (
	--SELECT DISTINCT [qaqc_scan_bulk_id],[is_reviewer_submit],[is_supervisor_submit]   
	--FROM t_lims_qaqc_analysis_test WHERE (is_reviewer_submit is not null or is_supervisor_submit is not null)
 -- ) analysis ON qaqc.qaqc_scan_bulk_id = analysis.qaqc_scan_bulk_id
  LEFT JOIN
  (
   SELECT 
       test.qaqc_scan_bulk_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_bulk_id) as total
      ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_bulk_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test_bulk  test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_bulk_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_bulk_id = submit.qaqc_scan_bulk_id
  WHERE inb.approve_status = 'PASS' AND rm.is_active = 'YES'
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_fg (modified 2026-09-03 11:29:52)
CREATE VIEW [dbo].[v_lims_qaqc_scan_fg]
AS
SELECT * FROM
(
SELECT inb.[receipt_detail_id]
      ,inb.[wh_master_id]
      ,inb.[wh_id]
      ,inb.[supplier_id]
      ,inb.[supplier_code]
      ,inb.[inbound_order_number]
      ,inb.[item_master_id]
      ,inb.[item_number]
      ,inb.[qty_received]
      ,inb.[uom_id]
      ,inb.[uom_code]
      ,inb.[lot_number]
      ,inb.[expiry_date]
      ,inb.[receive_date]
      ,inb.[mfg_date]
      ,inb.[external_lot]
      ,inb.[appearance]
      ,inb.[contaminant]
      ,inb.[metal]
      ,inb.[remark]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'PENDING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qmr_review_status,'QUARANTINE') AS [qmr_review_status]
      ,inb.[qmr_review_by]
      ,inb.[qmr_review_date]
	  ,inb.[qmr_review_remark]
	  ,inb.ref_ex_lot
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  ,rm.item_rm_id
	  ,rm.item_rm_code
	  ,rm.item_rm_name
	  ,rm.contaminate
	  ,rm.low_risk
	  ,rm.special_low_risk
	  ,rm.special_low_risk_fqt
	  ,rm.allergen
	  ,rm.analysis_result
	  ,rm.coa
	  ,rm.special_low_risk_qc
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  ,qaqc.qaqc_scan_fg_id

	  ,cat.item_category
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,CASE WHEN inb.qmr_review_status = 'RECHECK' THEN 'QMR Recheck : ' + qmr_review_remark ELSE submit.is_supervisor_submit_status END AS is_supervisor_submit_status
	  ,ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id, CAST(YEAR(inb.create_date) AS VARCHAR(4)),CAST(MONTH(inb.create_date) AS VARCHAR(2)) ORDER BY inb.create_date ) AS sequence_lot_month
	  ,qaqc.item_rm_code as qc_rm_code
	  ,ISNULL(inb.line,'') AS line
	  ,inb.shift
	  ,inb.packing_machine_code
	  ,rm.process_control
	  ,ISNULL(rm.is_result_only,0) AS is_result_only
	  ,ISNULL(rm.is_qc_receive_only,0) AS is_qc_receive_only
	  ,CASE WHEN inb.line IS NULL THEN ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id, CAST(YEAR(inb.create_date) AS VARCHAR(4)) ORDER BY inb.create_date ) ELSE  ROW_NUMBER() OVER(Partition by inb.item_master_id,inb.supplier_id,inb.line, CAST(YEAR(inb.create_date) AS VARCHAR(4)) ORDER BY inb.create_date ) END AS sequence_lot_year
	  ,qaqc.is_hold
	  ,qaqc.is_unhold
	  ,dbo.usf_lims_fg_analysis_all_method(qaqc.qaqc_scan_fg_id) AS in_spec
	  ,inb.bulk_lot_number
  FROM t_lims_inbound_receive_fg inb
  LEFT JOIN t_lims_qaqc_scan_fg qaqc on inb.receipt_detail_id = qaqc.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN
  (
   SELECT 
       test.qaqc_scan_fg_id
	  ,test.is_supervisor_submit_status
      --,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_fg_id) as total
      ,COUNT(test.qaqc_scan_fg_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_fg_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_fg_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test_fg  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  --INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_fg_id,test.is_supervisor_submit_status
  --,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_fg_id = submit.qaqc_scan_fg_id
  WHERE inb.approve_status = 'PASS' and rm.is_active = 'YES' 
  )

  AS T
  where item_rm_code = CASE WHEN qc_rm_code is not null THEN qc_rm_code ELSE item_rm_code END
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_fg_item_rm (modified 2022-12-13 13:41:40)
CREATE VIEW [dbo].[v_lims_qaqc_scan_fg_item_rm]
AS


SELECT	ISNULL(Convert(int,ROW_NUMBER() OVER(ORDER BY inb.receipt_detail_id)),0) as row_no 
	,inb.receipt_detail_id
	,inb.inbound_order_number
	,inb.receive_date
	,inb.item_number
	,lims.item_rm_code
	,lims.item_rm_name
	-- item lims
	,inb.lot_number
	,inb.mfg_date
	,Convert(date,inb.expiry_date) as expiry_date
	,lims.sampling_type
	,lims.sampling_status
	,lims.sampling_name
	,lims.sampling_unit

FROM t_lims_inbound_receive_fg inb
INNER JOIN (SELECT temp.item_master_id , temp.item_rm_code, temp.item_rm_name,temp.supplier_id,  UnP.sampling_type, UnP.sampling_status, UnP.sampling_name, UnP.sampling_unit
FROM t_wms_item_rm temp
CROSS APPLY
( SELECT 'Sensory' as sampling_type , is_sensory AS sampling_status, sensory_name as sampling_name, sensory_unit as sampling_unit
  UNION ALL
  SELECT 'Chemical' as sampling_type , is_chemical AS sampling_status, chemical_name as sampling_name, chemical_unit as sampling_unit
  UNION ALL
  SELECT 'Microbio' as sampling_type ,is_microbio AS sampling_status, microbio_name as sampling_name, microbio_unit as sampling_unit
  UNION ALL
  SELECT 'Physical' as sampling_type , is_physical AS sampling_status, physical_name as sampling_name, physical_unit as sampling_unit
  UNION ALL
  SELECT 'Reserve' as sampling_type , is_reserve AS sampling_status, reserve_name as sampling_name, reserve_unit as sampling_unit
  --UNION ALL
  --SELECT 'Packaging Inspection' as sampling_type , is_packaging_inspection AS sampling_status, packaging_inspection_name as sampling_name, packaging_inspection_unit as sampling_unit
) UnP where temp.is_active = 'YES') lims on inb.item_master_id = lims.item_master_id 

where  lims.sampling_status = 1

group by inb.receipt_detail_id
	,inb.inbound_order_number
	,inb.receive_date
	,inb.item_number
	,lims.item_rm_code
	,lims.item_rm_name
	-- item lims
	,inb.lot_number
	,inb.mfg_date
	,inb.expiry_date
	,lims.sampling_type
	,lims.sampling_status
	,lims.sampling_name
	,lims.sampling_unit
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_fg_with_submit (modified 2023-01-29 21:57:44)
CREATE VIEW [dbo].[v_lims_qaqc_scan_fg_with_submit]
AS
SELECT inb.[receipt_detail_id]
      ,inb.[wh_master_id]
      ,inb.[wh_id]
      ,inb.[supplier_id]
      ,inb.[supplier_code]
      ,inb.[inbound_order_number]
      ,inb.[item_master_id]
      ,inb.[item_number]
      ,inb.[qty_received]
      ,inb.[uom_id]
      ,inb.[uom_code]
      ,inb.[lot_number]
      ,inb.[expiry_date]
      ,inb.[receive_date]
      ,inb.[mfg_date]
      ,inb.[external_lot]
      ,inb.[appearance]
      ,inb.[contaminant]
      ,inb.[metal]
      ,inb.[remark]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'CHECKING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qmr_review_status,'CHECKING') AS [qmr_review_status]
      ,inb.[qmr_review_by]
      ,inb.[qmr_review_date]
	  ,inb.[qmr_review_remark]
	  ,inb.ref_ex_lot
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  --,ISNULL(qaqc.[qc_coa_status],'PENDING') AS [qc_coa_status]
   --   ,qaqc.[qc_coa_by]
   --   ,qaqc.[qc_coa_date]
	  --,qaqc.[qc_coa_remark]
	  --,ISNULL(qaqc.[qa_coa_status],'PENDING') AS [qa_coa_status]
   --   ,qaqc.[qa_coa_by]
   --   ,qaqc.[qa_coa_date]
	  --,qaqc.[qa_coa_remark]
	  ,rm.item_rm_id
	  ,rm.item_rm_code
	  ,rm.item_rm_name
	  ,rm.contaminate
	  ,rm.low_risk
	  ,rm.special_low_risk
	  ,rm.special_low_risk_fqt
	  ,rm.allergen
	  ,rm.analysis_result
	  ,rm.coa
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  --,ISNULL(qaqc.[analysis_test_status],'CHECKING') AS [analysis_test_status]
   --   ,qaqc.[analysis_test_by]
   --   ,qaqc.[analysis_test_date]
	  ,qaqc.qaqc_scan_fg_id
	  --,ISNULL(qaqc.[qc_supervisor_status],'PENDING') AS [qc_supervisor_status]
   --   ,qaqc.[qc_supervisor_by]
   --   ,qaqc.[qc_supervisor_date]
	  --,qaqc.[qc_supervisor_remark]
	  --,ISNULL(qaqc.[qa_supervisor_status],'PENDING') AS [qa_supervisor_status]
   --   ,qaqc.[qa_supervisor_by]
   --   ,qaqc.[qa_supervisor_date]
	  --,qaqc.[qa_supervisor_remark]
	  ,cat.item_category
	  --,analysis.is_reviewer_submit
	  --,analysis.is_supervisor_submit
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,ISNULL(rm.is_result_only,0) AS is_result_only
	  ,ISNULL(rm.is_qc_receive_only,0) AS is_qc_receive_only
  FROM t_lims_inbound_receive_fg inb
  LEFT JOIN t_lims_qaqc_scan_fg qaqc on inb.receipt_detail_id = qaqc.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id 
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
 -- LEFT JOIN 
 -- (
	--SELECT DISTINCT [qaqc_scan_fg_id],[is_reviewer_submit],[is_supervisor_submit]   
	--FROM t_lims_qaqc_analysis_test WHERE (is_reviewer_submit is not null or is_supervisor_submit is not null)
 -- ) analysis ON qaqc.qaqc_scan_fg_id = analysis.qaqc_scan_fg_id
   LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_fg_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_fg_id) as total
      ,COUNT(test.qaqc_scan_fg_id) - COUNT(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE NULL END) as tester_submit
	  ,COUNT(test.qaqc_scan_fg_id) - COUNT(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE NULL END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_fg_id) - COUNT(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE NULL END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test_fg  test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_fg_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_fg_id = submit.qaqc_scan_fg_id
  WHERE inb.approve_status = 'PASS' AND rm.is_active = 'YES'
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_item_rm (modified 2023-01-26 16:39:37)
CREATE VIEW [dbo].[v_lims_qaqc_scan_item_rm]
AS


SELECT	ISNULL(Convert(int,ROW_NUMBER() OVER(ORDER BY inb.receipt_detail_id)),0) as row_no 
	,inb.receipt_detail_id
	,inb.inbound_order_number
	,inb.receive_date
	,inb.item_number
	,lims.item_rm_code
	,lims.item_rm_name
	-- item lims
	,inb.lot_number
	,inb.mfg_date
	,Convert(date,inb.expiry_date) as expiry_date
	,lims.sampling_type
	,lims.sampling_status
	,lims.sampling_name
	,lims.sampling_unit

FROM t_lims_inbound_receive inb
INNER JOIN (SELECT temp.item_master_id , temp.item_rm_code, temp.item_rm_name,temp.supplier_id,  UnP.sampling_type, UnP.sampling_status, UnP.sampling_name, UnP.sampling_unit
FROM t_wms_item_rm temp
CROSS APPLY
( SELECT 'Sensory' as sampling_type , is_sensory AS sampling_status, sensory_name as sampling_name, sensory_unit as sampling_unit
  UNION ALL
  SELECT 'Chemical' as sampling_type , is_chemical AS sampling_status, chemical_name as sampling_name, chemical_unit as sampling_unit
  UNION ALL
  SELECT 'Microbio' as sampling_type ,is_microbio AS sampling_status, microbio_name as sampling_name, microbio_unit as sampling_unit
  UNION ALL
  SELECT 'Physical' as sampling_type , is_physical AS sampling_status, physical_name as sampling_name, physical_unit as sampling_unit
  UNION ALL
  SELECT 'Reserve' as sampling_type , is_reserve AS sampling_status, reserve_name as sampling_name, reserve_unit as sampling_unit
  UNION ALL
  SELECT 'Packaging_Inspection' as sampling_type , is_packaging_inspection AS sampling_status, packaging_inspection_name as sampling_name, packaging_inspection_unit as sampling_unit
) UnP where temp.is_active = 'YES') lims on inb.item_master_id = lims.item_master_id and inb.supplier_id = lims.supplier_id 

where  lims.sampling_status = 1



group by inb.receipt_detail_id
	,inb.inbound_order_number
	,inb.receive_date
	,inb.item_number
	,lims.item_rm_code
	,lims.item_rm_name
	-- item lims
	,inb.lot_number
	,inb.mfg_date
	,inb.expiry_date
	,lims.sampling_type
	,lims.sampling_status
	,lims.sampling_name
	,lims.sampling_unit
GO

-- ===== VIEW: dbo.v_lims_qaqc_scan_with_submit (modified 2025-08-26 09:45:41)
CREATE VIEW [dbo].[v_lims_qaqc_scan_with_submit]
AS
SELECT inb.[receipt_detail_id]
      ,inb.[wh_master_id]
      ,inb.[wh_id]
      ,inb.[supplier_id]
      ,inb.[supplier_code]
      ,inb.[inbound_order_number]
      ,inb.[item_master_id]
      ,inb.[item_number]
      ,inb.[qty_received]
      ,inb.[uom_id]
      ,inb.[uom_code]
      ,inb.[lot_number]
      ,inb.[expiry_date]
      ,inb.[receive_date]
      ,inb.[mfg_date]
      ,inb.[external_lot]
      ,inb.[appearance]
      ,inb.[contaminant]
      ,inb.[metal]
      ,inb.[remark]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'CHECKING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qmr_review_status,'CHECKING') AS [qmr_review_status]
      ,inb.[qmr_review_by]
      ,inb.[qmr_review_date]
	  ,inb.[qmr_review_remark]
	  ,inb.ref_ex_lot
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  ,ISNULL(qaqc.[qc_coa_status],'PENDING') AS [qc_coa_status]
      ,qaqc.[qc_coa_by]
      ,qaqc.[qc_coa_date]
	  ,qaqc.[qc_coa_remark]
	  ,ISNULL(qaqc.[qa_coa_status],'PENDING') AS [qa_coa_status]
      ,qaqc.[qa_coa_by]
      ,qaqc.[qa_coa_date]
	  ,qaqc.[qa_coa_remark]
	  ,rm.item_rm_id
	  ,qaqc.item_rm_code
	  ,qaqc.item_rm_name
	  ,rm.contaminate
	  ,rm.low_risk
	  ,rm.special_low_risk
	  ,rm.special_low_risk_fqt
	  ,rm.allergen
	  ,rm.analysis_result
	  ,rm.coa
	  ,ISNULL(rm.is_chemical,0) AS is_chemical
	  ,ISNULL(rm.is_microbio,0) AS is_microbio
	  ,ISNULL(rm.is_packaging_inspection,0) AS is_packaging_inspection
	  ,ISNULL(rm.is_physical,0) AS is_physical
	  ,ISNULL(rm.is_reserve,0) AS is_reserve
	  ,ISNULL(rm.is_sensory,0) AS is_sensory
	  --,ISNULL(qaqc.[analysis_test_status],'CHECKING') AS [analysis_test_status]
   --   ,qaqc.[analysis_test_by]
   --   ,qaqc.[analysis_test_date]
	  ,qaqc.qaqc_scan_id
	  ,ISNULL(qaqc.[qc_supervisor_status],'PENDING') AS [qc_supervisor_status]
      ,qaqc.[qc_supervisor_by]
      ,qaqc.[qc_supervisor_date]
	  ,qaqc.[qc_supervisor_remark]
	  ,ISNULL(qaqc.[qa_supervisor_status],'PENDING') AS [qa_supervisor_status]
      ,qaqc.[qa_supervisor_by]
      ,qaqc.[qa_supervisor_date]
	  ,qaqc.[qa_supervisor_remark]
	  ,cat.item_category
	  --,analysis.is_reviewer_submit
	  --,analysis.is_supervisor_submit
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
  FROM t_lims_inbound_receive inb
  LEFT JOIN t_lims_qaqc_scan qaqc on inb.receipt_detail_id = qaqc.receipt_detail_id
  INNER JOIN t_wms_item_rm rm ON inb.item_master_id = rm.item_master_id AND inb.supplier_id = rm.supplier_id
  INNER JOIN t_wms_item itm ON inb.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
 -- LEFT JOIN 
 -- (
	--SELECT DISTINCT [qaqc_scan_id],[is_reviewer_submit],[is_supervisor_submit]   
	--FROM t_lims_qaqc_analysis_test WHERE (is_reviewer_submit is not null or is_supervisor_submit is not null)
 -- ) analysis ON qaqc.qaqc_scan_id = analysis.qaqc_scan_id
   LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_id) as total
      ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_lims_qaqc_analysis_test  test
  INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_id = submit.qaqc_scan_id
  WHERE inb.supervisor_submit_status = 'PASS' AND rm.is_active = 'YES'
GO

-- ===== VIEW: dbo.v_lims_qmr_review (modified 2024-12-25 15:47:29)
CREATE VIEW [dbo].[v_lims_qmr_review]
AS
/****** Script for SelectTopNRows command from SSMS  ******/
SELECT qaqc.[receipt_detail_id]
      ,qaqc.[wh_master_id]
      ,qaqc.[wh_id]
      ,qaqc.[supplier_id]
      ,qaqc.[supplier_code]
      ,qaqc.[inbound_order_number]
      ,qaqc.[item_master_id]
      ,qaqc.[item_number]
      ,qaqc.[qty_received]
      ,qaqc.[uom_id]
      ,qaqc.[uom_code]
      ,qaqc.[lot_number]
      ,qaqc.[expiry_date]
      ,qaqc.[receive_date]
      ,qaqc.[mfg_date]
      ,qaqc.[external_lot]
      ,qaqc.[appearance]
      --,CASE WHEN qaqc.[contaminant] = 0 THEN 'PASS' ELSE 'NOT PASS' END [contaminant]
	  ,qaqc.[contaminant]
      ,qaqc.[metal]
      ,qaqc.[remark]
      ,qaqc.[create_date]
      ,qaqc.[create_by]
      ,qaqc.[update_date]
      ,qaqc.[update_by]
      ,qaqc.[supervisor_submit_status]
      ,qaqc.[supervisor_submit_by]
      ,qaqc.[supervisor_submit_date]
	  ,qaqc.[qmr_review_status]
      ,qaqc.[qmr_review_by]
      ,qaqc.[qmr_review_date]
	  ,qaqc.[qmr_review_remark]
      ,qaqc.[lims_scaned]
      ,qaqc.[qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
      ,qaqc.[qc_coa_status]
      ,qaqc.[qc_coa_by]
      ,qaqc.[qc_coa_date]
      ,qaqc.[qc_coa_remark]
      ,qaqc.[qa_coa_status]
      ,qaqc.[qa_coa_by]
      ,qaqc.[qa_coa_date]
      ,qaqc.[qa_coa_remark]
      ,qaqc.[item_rm_id]
      ,qaqc.[item_rm_code]
      ,qaqc.[item_rm_name]
      ,qaqc.[contaminate]
      ,qaqc.[low_risk]
	  ,qaqc.[special_low_risk]
      ,qaqc.[allergen]
      ,qaqc.[analysis_result]
      ,qaqc.[coa]
	  ,qaqc.qc_supervisor_remark
	  ,qaqc.qa_supervisor_remark
      --,qaqc.[analysis_test_status]
      --,qaqc.[analysis_test_by]
      --,qaqc.[analysis_test_date]
      ,qaqc.[qaqc_scan_id]
	  ,qaqc.[item_category]
	  ,qaqc.ref_ex_lot
	  ,CASE WHEN qaqc.[coa] = 0 THEN 'N/A' ELSE ISNULL(coa.coa_status,'PENDING') END AS coa_status
	  ,CASE WHEN qaqc.[analysis_result] = 0 THEN 'N/A' ELSE 
			CASE WHEN analysis.total = analysis.test THEN analysis.is_supervisor_submit_status
				 WHEN analysis.total = analysis.remain THEN 'PENDING'
				 WHEN analysis.total IS NULL THEN 
					CASE WHEN (qaqc.[special_low_risk] = 1 OR qaqc.[special_low_risk_qc] = 1) THEN 'N/A' ELSE 'PENDING' END
				 ELSE 'PROCESSING'
			END
	  END AS analysis_status
	  ,sup.supplier_name
	  ,anls_reamark.is_supervisor_submit_remark
	  ,analysis.total AS total_analysis_item
	  ,coa.coa_supervisor_date
	  ,anls_reamark.is_supervisor_submit_date
	  ,qaqc.is_hold
	  ,qaqc.is_unhold
  FROM v_lims_qaqc_scan qaqc
  INNER JOIN t_wms_supplier sup ON qaqc.supplier_id = sup.supplier_id
  LEFT JOIN 
  (
		SELECT qaqc_scan_id,qa_supervisor_status AS coa_status , qa_supervisor_date AS coa_supervisor_date
		FROM t_lims_qaqc_scan where qa_supervisor_status IS NOT NULL
		UNION
		SELECT qaqc_scan_id,qc_supervisor_status AS coa_status , qc_supervisor_date AS coa_supervisor_date
		FROM t_lims_qaqc_scan where qc_supervisor_status IS NOT NULL
  ) 
  AS coa ON qaqc.qaqc_scan_id = coa.qaqc_scan_id
  LEFT JOIN
  (
		SELECT qaqc_scan_id
	    ,is_supervisor_submit_status
		,COUNT(analysis_test_id) AS total
		,COUNT(CASE WHEN is_supervisor_submit = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN is_supervisor_submit IS NULL OR is_supervisor_submit = 0 THEN 1 END) AS remain
		
		FROM t_lims_qaqc_analysis_test
		GROUP BY qaqc_scan_id ,is_supervisor_submit_status
  ) AS analysis ON qaqc.qaqc_scan_id = analysis.qaqc_scan_id
  LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  qaqc_scan_id,is_supervisor_submit_remark,is_supervisor_submit_date,
			ROW_NUMBER() OVER(Partition by qaqc_scan_id ORDER BY create_date ) 
			AS sequence 
			FROM t_lims_qaqc_analysis_test  
		) AS t 
		WHERE  sequence = 1
  ) 
  
  AS anls_reamark ON qaqc.qaqc_scan_id = anls_reamark.qaqc_scan_id
GO

-- ===== VIEW: dbo.v_lims_qmr_review_bulk (modified 2024-12-25 15:47:55)
CREATE VIEW [dbo].[v_lims_qmr_review_bulk]
AS
/****** Script for SelectTopNRows command from SSMS  ******/
SELECT qaqc.[receipt_detail_id]
      ,qaqc.[wh_master_id]
      ,qaqc.[wh_id]
      --,qaqc.[supplier_id]
      --,qaqc.[supplier_code]
      ,qaqc.[inbound_order_number]
      ,qaqc.[item_master_id]
      ,qaqc.[item_number]
      ,qaqc.[qty_received]
      ,qaqc.[uom_id]
      ,qaqc.[uom_code]
      ,qaqc.[lot_number]
      ,qaqc.[expiry_date]
      ,qaqc.[receive_date]
      ,qaqc.[mfg_date]
      ,qaqc.[external_lot]
      ,qaqc.[appearance]
      --,CASE WHEN qaqc.[contaminant] = 0 THEN 'PASS' ELSE 'NOT PASS' END [contaminant]
	  ,qaqc.[contaminant]
      ,qaqc.[metal]
      ,qaqc.[remark]
      ,qaqc.[create_date]
      ,qaqc.[create_by]
      ,qaqc.[update_date]
      ,qaqc.[update_by]
      ,qaqc.[supervisor_submit_status]
      ,qaqc.[supervisor_submit_by]
      ,qaqc.[supervisor_submit_date]
	  ,qaqc.[qmr_review_status]
      ,qaqc.[qmr_review_by]
      ,qaqc.[qmr_review_date]
	  ,qaqc.[qmr_review_remark]
      ,qaqc.[lims_scaned]
      ,qaqc.[qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
      --,qaqc.[qc_coa_status]
      --,qaqc.[qc_coa_by]
      --,qaqc.[qc_coa_date]
      --,qaqc.[qc_coa_remark]
      --,qaqc.[qa_coa_status]
      --,qaqc.[qa_coa_by]
      --,qaqc.[qa_coa_date]
      --,qaqc.[qa_coa_remark]
      ,qaqc.[item_rm_id]
      ,qaqc.[item_rm_code]
      ,qaqc.[item_rm_name]
      ,qaqc.[contaminate]
      ,qaqc.[low_risk]
	  ,qaqc.[special_low_risk]
      ,qaqc.[allergen]
      ,qaqc.[analysis_result]
      ,qaqc.[coa]
	  ,qaqc.process_control
	  --,qaqc.qc_supervisor_remark
	  --,qaqc.qa_supervisor_remark
      --,qaqc.[analysis_test_status]
      --,qaqc.[analysis_test_by]
      --,qaqc.[analysis_test_date]
      ,qaqc.[qaqc_scan_bulk_id]
	  ,qaqc.[item_category]
	  ,qaqc.ref_ex_lot
	  --,CASE WHEN qaqc.[coa] = 0 THEN 'N/A' ELSE ISNULL(coa.coa_status,'PENDING') END AS coa_status
	  ,CASE WHEN qaqc.[analysis_result] = 0 THEN 'N/A' ELSE 
			CASE WHEN analysis.total = analysis.test THEN analysis.is_supervisor_submit_status
				 WHEN analysis.total = analysis.remain THEN 'PENDING'
				 WHEN analysis.total IS NULL THEN 'PENDING' 
				 ELSE 'PROCESSING'
			END
	  END AS analysis_status
	  ,CASE WHEN qaqc.[process_control] = 0 THEN 'N/A' ELSE 
			CASE WHEN process_control.total = process_control.test THEN process_control.approve_status
				 WHEN process_control.total = process_control.remain THEN 'PENDING'
				 WHEN process_control.total IS NULL THEN 'PENDING'
				 ELSE 'PROCESSING'
			END
	  END AS process_control_status
	  --,sup.supplier_name
	  ,anls_reamark.is_supervisor_submit_remark
	  ,analysis.total AS total_analysis_item
	  ,anls_reamark.is_supervisor_submit_date
	  ,pcl_reamark.approve_remark
	  ,pcl_reamark.approve_date
	  ,qaqc.is_hold
	  ,qaqc.is_unhold
  FROM v_lims_qaqc_scan_bulk qaqc
  --INNER JOIN t_wms_supplier sup ON qaqc.supplier_id = sup.supplier_id
  LEFT JOIN 
  (
		SELECT receipt_detail_id
	    ,approve_status
		,COUNT(process_control_test_id) AS total
		,COUNT(CASE WHEN approve = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN approve IS NULL OR approve = 0 THEN 1 END) AS remain
		FROM t_lims_qaqc_process_control_bulk_test
		GROUP BY receipt_detail_id ,approve_status
  ) 
  AS process_control ON qaqc.receipt_detail_id = process_control.receipt_detail_id
  LEFT JOIN
  (
		SELECT qaqc_scan_bulk_id
	    ,is_supervisor_submit_status
		,COUNT(analysis_test_bulk_id) AS total
		,COUNT(CASE WHEN is_supervisor_submit = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN is_supervisor_submit IS NULL OR is_supervisor_submit = 0 THEN 1 END) AS remain
		FROM t_lims_qaqc_analysis_test_bulk
		GROUP BY qaqc_scan_bulk_id ,is_supervisor_submit_status
  ) AS analysis ON qaqc.qaqc_scan_bulk_id = analysis.qaqc_scan_bulk_id
  LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  qaqc_scan_bulk_id,is_supervisor_submit_remark,is_supervisor_submit_date,
			ROW_NUMBER() OVER(Partition by qaqc_scan_bulk_id ORDER BY create_date ) 
			AS sequence 
			FROM t_lims_qaqc_analysis_test_bulk  
		) AS t 
		WHERE  sequence = 1
  ) 
  
  AS anls_reamark ON qaqc.qaqc_scan_bulk_id = anls_reamark.qaqc_scan_bulk_id
   LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  receipt_detail_id,approve_remark,approve_date,
			ROW_NUMBER() OVER(Partition by receipt_detail_id ORDER BY create_date ) 
			AS sequence 
			FROM t_lims_qaqc_process_control_bulk_test  
		) AS t 
		WHERE  sequence = 1
  ) 
   AS pcl_reamark ON qaqc.receipt_detail_id = pcl_reamark.receipt_detail_id
GO

-- ===== VIEW: dbo.v_lims_qmr_review_fg (modified 2025-09-02 11:58:04)
CREATE VIEW [dbo].[v_lims_qmr_review_fg]
AS
/****** Script for SelectTopNRows command from SSMS  ******/
SELECT qaqc.[receipt_detail_id]
      ,qaqc.[wh_master_id]
      ,qaqc.[wh_id]
      ,qaqc.[inbound_order_number]
      ,qaqc.[item_master_id]
      ,qaqc.[item_number]
      ,qaqc.[qty_received]
      ,qaqc.[uom_id]
      ,qaqc.[uom_code]
      ,qaqc.[lot_number]
      ,qaqc.[expiry_date]
      ,qaqc.[receive_date]
      ,qaqc.[mfg_date]
      ,qaqc.[external_lot]
      ,qaqc.[appearance]
	  ,qaqc.[contaminant]
      ,qaqc.[metal]
      ,qaqc.[remark]
      ,qaqc.[create_date]
      ,qaqc.[create_by]
      ,qaqc.[update_date]
      ,qaqc.[update_by]
      ,qaqc.[supervisor_submit_status]
      ,qaqc.[supervisor_submit_by]
      ,qaqc.[supervisor_submit_date]
	  ,qaqc.[qmr_review_status]
      ,qaqc.[qmr_review_by]
      ,qaqc.[qmr_review_date]
	  ,qaqc.[qmr_review_remark]
      ,qaqc.[lims_scaned]
      ,qaqc.[qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
      ,qaqc.[item_rm_id]
      ,qaqc.[item_rm_code]
      ,qaqc.[item_rm_name]
      ,qaqc.[contaminate]
      ,qaqc.[low_risk]
	  ,qaqc.[special_low_risk]
      ,qaqc.[allergen]
      ,qaqc.[analysis_result]
      ,qaqc.[coa]
	  ,qaqc.process_control
      ,qaqc.[qaqc_scan_fg_id]
	  ,qaqc.[item_category]
	  ,qaqc.ref_ex_lot
	  
	  ,CASE WHEN qaqc.[analysis_result] = 0 THEN 'N/A'  
			WHEN qaqc.[is_result_only] = 1 THEN 'N/A' ELSE 
			CASE WHEN analysis.total = analysis.test THEN analysis.is_supervisor_submit_status
				 WHEN analysis.total = analysis.remain THEN 'PENDING'
				 WHEN analysis.total IS NULL THEN 'PENDING' 
				 ELSE 'PROCESSING'
			END
	  END AS analysis_status
	  ,CASE WHEN qaqc.[process_control] = 0 THEN 'N/A' ELSE 
			CASE WHEN process_control.total = process_control.test THEN process_control.approve_status
				 WHEN process_control.total = process_control.remain THEN 'PENDING'
				 WHEN process_control.total IS NULL THEN 'PENDING'
				 ELSE 'PROCESSING'
			END
	  END AS process_control_status
	  ,anls_reamark.is_supervisor_submit_remark
	  ,qaqc.is_result_only
	  ,qaqc.is_qc_receive_only
	  ,analysis.total as total_analysis_item
	  ,qaqc.shift
	  ,anls_reamark.is_supervisor_submit_date
	  ,pcl_reamark.approve_remark
	  ,pcl_reamark.approve_date
	  ,qaqc.is_hold
	  ,qaqc.is_unhold
  FROM v_lims_qaqc_scan_fg qaqc
  LEFT JOIN 
  (
		SELECT receipt_detail_id
	    ,approve_status
		,COUNT(process_control_test_id) AS total
		,COUNT(CASE WHEN approve = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN approve IS NULL OR approve = 0 THEN 1 END) AS remain
		FROM t_lims_qaqc_process_control_fg_test
		GROUP BY receipt_detail_id ,approve_status
  ) 
  AS process_control ON qaqc.receipt_detail_id = process_control.receipt_detail_id
  LEFT JOIN
  (
		SELECT qaqc_scan_fg_id
	    ,is_supervisor_submit_status
		,COUNT(analysis_test_fg_id) AS total
		,COUNT(CASE WHEN is_supervisor_submit = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN is_supervisor_submit IS NULL OR is_supervisor_submit = 0 THEN 1 END) AS remain
		FROM t_lims_qaqc_analysis_test_fg
		GROUP BY qaqc_scan_fg_id ,is_supervisor_submit_status
  ) AS analysis ON qaqc.qaqc_scan_fg_id = analysis.qaqc_scan_fg_id
  LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  qaqc_scan_fg_id,is_supervisor_submit_remark,is_supervisor_submit_date,
			ROW_NUMBER() OVER(Partition by qaqc_scan_fg_id ORDER BY create_date ) 
			AS sequence 
			FROM t_lims_qaqc_analysis_test_fg  
		) AS t 
		WHERE  sequence = 1
  ) 
  
  AS anls_reamark ON qaqc.qaqc_scan_fg_id = anls_reamark.qaqc_scan_fg_id
   LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  receipt_detail_id,approve_remark,approve_date,
			ROW_NUMBER() OVER(Partition by receipt_detail_id ORDER BY create_date ) 
			AS sequence 
			FROM t_lims_qaqc_process_control_fg_test  
		) AS t 
		WHERE  sequence = 1
  ) 
   AS pcl_reamark ON qaqc.receipt_detail_id = pcl_reamark.receipt_detail_id
GO

-- ===== VIEW: dbo.v_lims_upload_document (modified 2024-11-04 08:42:44)
CREATE VIEW [dbo].[v_lims_upload_document]
AS
SELECT        up.*
,'<a href="'+ document_file_path +'" target="_blank">Download [...] </a>' as Htmllink
FROM            t_lims_upload_document up
GO

-- ===== VIEW: dbo.v_lims_validation_data (modified 2024-07-01 15:22:13)
CREATE VIEW [dbo].[v_lims_validation_data]
AS
SELECT wh.[wh_master_id]
      ,wh.[wh_id]
      ,rm.[item_master_id]
      ,i.[item_number]
      ,i.[description]
      ,m.[manage_method_item_id]
      ,m.[analysis_method_id]
      ,a.[test_item_name]
      ,a.[test_method_name]
      ,a.[analysis_group]
      ,m.[prefix_limit_id]
      ,p.[prefix_limit]
      ,m.[frequency_type]
      ,m.[standard_result]
      ,m.[standard_result_between]
      ,m.[test_unit]
      ,m.[test_days]
	  ,i.category_id
	  ,cat.item_category

  FROM [t_lims_manage_method_item] m 
  INNER JOIN t_lims_analysis_method a ON m.analysis_method_id = a.analysis_method_id
  INNER JOIN t_wms_item_rm rm ON m.item_rm_id = rm.item_rm_id
  INNER JOIN t_wms_item i ON rm.item_master_id = i.item_master_id
  INNER JOIN t_wms_wh_item whi ON i.item_master_id = whi.item_master_id
  INNER JOIN t_wms_wh wh ON whi.wh_master_id = wh.wh_master_id
  INNER JOIN t_lims_prefix_limit p ON m.prefix_limit_id = p.prefix_limit_id
  INNER JOIN t_wms_category cat ON i.category_id = cat.category_id
  WHERE cat.item_category IN ('Bulk','FG') and m.is_active = 'YES'
GO

-- ===== VIEW: dbo.v_lims_validation_header (modified 2024-07-01 15:22:13)
CREATE VIEW [dbo].[v_lims_validation_header]
AS
SELECT DISTINCT
       [validation_header_id]
      ,[wh_master_id]
      ,[wh_id]
      ,[item_master_id]
      ,[item_number]
      ,[description]
      ,[create_by]
      ,CONVERT(nvarchar,[create_date],103) AS [create_date]
      
  FROM [t_lims_validation_data]
GO

-- ===== VIEW: dbo.v_nc_document (modified 2024-01-24 16:36:41)
CREATE VIEW v_nc_document
AS
	SELECT doc.document_id
		,doc.document_number
		,doc.issue_date
		,doc.document_status
		,doc.progress_status
		,doc.is_raw_material
		,doc.is_packing_material
		,doc.is_finished_product
		,doc.is_returned_product
		,doc.is_co_product
		,doc.is_other
		,doc.current_step
		,doc.request_division
		,doc.request_position
		,doc.trouble_id
		,trouble.trouble_code
		,trouble.trouble_name
		,dbo.usf_nc_find_location_by_document(doc.document_id) AS location
		,doc.create_by
		,doc.create_date
		,doc.update_by
		,doc.update_date
		,docApprove.approve_by
		,docApprove.approve_date
		,ISNULL(item.consider_by,'') AS consider_by
	FROM t_nc_document doc
	LEFT JOIN t_nc_document_apporve docApprove ON doc.document_id = docApprove.document_id
	LEFT JOIN t_nc_trouble trouble ON doc.trouble_id = trouble.trouble_id
	LEFT JOIN (SELECT document_id
					,CASE WHEN MAX(CAST(is_consider_by_technical_unit AS INT)) > 0 AND MAX(CAST(is_consider_by_business_unit AS INT)) > 0 THEN 'TFTC, BU'
						  WHEN MAX(CAST(is_consider_by_technical_unit AS INT)) > 0 THEN 'TFTC' 
						  WHEN MAX(CAST(is_consider_by_business_unit AS INT)) > 0 THEN 'BU' 
						  ELSE '' END AS consider_by
				FROM t_nc_document_item
				GROUP BY document_id
			   ) AS item ON doc.document_id = item.document_id
GO

-- ===== VIEW: dbo.v_nc_judgement_conclusion (modified 2024-01-24 16:37:19)
CREATE VIEW v_nc_judgement_conclusion
AS
SELECT document_item_judgement_building_id 
    ,document_item_judgement_id 
    ,nc_building
    ,quantity
    ,judgement_reason
    ,judgement_remark
    ,create_by
    ,create_date
	,dbo.usf_nc_find_conclusion_approve(document_item_judgement_id,document_item_judgement_building_id) AS list_approver
FROM [dbo].[t_nc_document_item_judgement_building]
GO

-- ===== VIEW: dbo.v_nc_judgement_nc_verification (modified 2024-01-24 16:37:18)
CREATE VIEW v_nc_judgement_nc_verification
AS
SELECT document_item_judgement_building_id 
    ,document_item_judgement_id 
    ,nc_building
    ,quantity
    ,judgement_reason
    ,judgement_remark
	,start_date
	,finish_date
    ,create_by
    ,create_date
	,dbo.usf_nc_find_nc_verification_approve(document_item_judgement_id,document_item_judgement_building_id) AS list_approver
FROM [dbo].[t_nc_document_item_judgement_building]
GO

-- ===== VIEW: dbo.v_st_excel_sensory_summary (modified 2025-08-06 16:29:15)
CREATE VIEW [dbo].[v_st_excel_sensory_summary]
AS
/****** Script for SelectTopNRows command from SSMS  ******/

SELECT ISNULL(CAST((row_number() OVER (ORDER BY qaqc_scan_special_test_id)) AS int), 0) AS ID, * 

FROM
(
SELECT DISTINCT
       --sensory.[sensory_lab_id]
       sensory.[qaqc_scan_special_test_id]
      ,sensory.sample_code
      --,sensory.[item_rm_name]
      --,sensory.[lot_number]
      ,sensory.[status]
      ,sensory.[receive_date]
      --,sensory.[test_by]
      ,CONVERT(NVARCHAR,sensory.[test_date],23) AS [test_date]
      --,sensory.[remark]
	  ,sensory.[is_repeat]
      ,sensory.[recheck_round]
      ,ISNULL(N.normal,0) AS normal
	  ,ISNULL(A.abnormal,0) AS abnormal
	  ,CASE WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 5 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REPEAT' END 
			WHEN (ISNULL(normal,0) + ISNULL(abnormal,0)) = 8 THEN CASE WHEN  ISNULL(abnormal,0) = 0 THEN 'ACCEPT' ELSE 'REJECT' END
			END AS result
  FROM t_st_lab_sensory sensory
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_special_test_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as normal
  FROM t_st_lab_sensory
  WHERE 
         [inspection_appearance_dry]				<> 2
      AND [inspection_appearance_moist]				<> 2
      AND [inspection_color_weaker]					<> 2
      AND [inspection_color_darker]					<> 2
      AND [inspection_odour_weaker]					<> 2
      AND [inspection_odour_darker]					<> 2
      AND [inspection_taste_weaker]					<> 2
      AND [inspection_taste_darker]					<> 2
      AND [solution_appearance_liquid]				<> 2
      AND [solution_appearance_concentrated]		    <> 2
      AND [solution_color_weaker]					<> 2
      AND [solution_color_darker]					<> 2
      AND [solution_odour_weaker]					<> 2
      AND [solution_odour_darker]					<> 2
      AND [solution_taste_weaker]					<> 2
      AND [solution_taste_darker]					<> 2

	  GROUP BY [qaqc_scan_special_test_id] ,[status]
    
  ) AS N ON sensory.qaqc_scan_special_test_id = N.qaqc_scan_special_test_id AND sensory.status = N.status
  LEFT JOIN
  (

  SELECT 
       [qaqc_scan_special_test_id]
      ,[status]
	  ,COUNT(sensory_lab_id) as abnormal
  FROM t_st_lab_sensory
  WHERE 
         [inspection_appearance_dry]				= 2
      OR [inspection_appearance_moist]				= 2
      OR [inspection_color_weaker]					= 2
      OR [inspection_color_darker]					= 2
      OR [inspection_odour_weaker]					= 2
      OR [inspection_odour_darker]					= 2
      OR [inspection_taste_weaker]					= 2
      OR [inspection_taste_darker]					= 2
      OR [solution_appearance_liquid]				= 2
      OR [solution_appearance_concentrated]		    = 2
      OR [solution_color_weaker]					= 2
      OR [solution_color_darker]					= 2
      OR [solution_odour_weaker]					= 2
      OR [solution_odour_darker]					= 2
      OR [solution_taste_weaker]					= 2
      OR [solution_taste_darker]					= 2

	  GROUP BY [qaqc_scan_special_test_id] ,[status]
    
  ) AS A ON sensory.qaqc_scan_special_test_id = A.qaqc_scan_special_test_id AND sensory.status = A.status
  ) AS T
GO

-- ===== VIEW: dbo.v_st_lab_analysis (modified 2025-06-18 09:33:56)
CREATE VIEW [dbo].[v_st_lab_analysis]
AS
	SELECT DISTINCT  qaqc.qaqc_scan_special_test_id
					,qaqc.special_test_receive_id
					,qaqc.sample_code
					,qaqc.sample_name
					,qaqc.amount
					,qaqc.quantity
					,qaqc.uom
					,qaqc.microbio_plate_no
					,inb.create_date as receive_date
					,inb.requisition_no
	FROM t_st_qaqc_scan qaqc
	INNER JOIN t_st_special_test_receive inb ON qaqc.special_test_receive_id = inb.special_test_receive_id
	WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_st_lab_analysis_with_submit (modified 2025-06-18 09:33:56)
CREATE VIEW [dbo].[v_st_lab_analysis_with_submit]
AS
SELECT DISTINCT
       qaqc.[qaqc_scan_special_test_id]
      ,qaqc.[special_test_receive_id]
      ,qaqc.[sample_code]
      ,qaqc.[sample_name]
	  ,qaqc.amount
      ,qaqc.[quantity]
      ,qaqc.[uom]
      ,qaqc.[lims_scaned]
      ,qaqc.[qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
      ,qaqc.[microbio_plate_no]
	  ,rec.requisition_no
	  ,rec.create_by
	  ,rec.create_date
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,dt.is_edx
	  ,dt.is_ftir
  FROM [dbo].[t_st_qaqc_scan] qaqc
  INNER JOIN [dbo].[t_st_special_test_receive] rec ON qaqc.special_test_receive_id = rec.special_test_receive_id
  INNER JOIN t_st_request_header hd ON rec.special_request_header_id = hd.special_request_header_id
  INNER JOIN t_st_request_detail dt ON hd.special_request_header_id = dt.special_request_header_id
  LEFT JOIN
  (
  SELECT 
       test.qaqc_scan_special_test_id
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_special_test_id) as total
      ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM [dbo].[t_st_qaqc_analysis_test]  test
  INNER JOIN t_st_analysis_method analysis ON test.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_special_test_id,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_special_test_id = submit.qaqc_scan_special_test_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_st_lab_sensory (modified 2025-05-13 14:52:19)
CREATE VIEW [dbo].[v_st_lab_sensory]
AS
SELECT sensory.[sensory_lab_id]
      ,sensory.[qaqc_scan_special_test_id]
      ,sensory.[sample_code]
      ,sensory.[status]
      ,sensory.[receive_date]
      ,sensory.[test_by]
      ,sensory.[test_date]
      ,sensory.[remark]
      ,sensory.[inspection_appearance_dry]
      ,sensory.[inspection_appearance_moist]
      ,sensory.[inspection_color_weaker]
      ,sensory.[inspection_color_darker]
      ,sensory.[inspection_odour_weaker]
      ,sensory.[inspection_odour_darker]
      ,sensory.[inspection_taste_weaker]
      ,sensory.[inspection_taste_darker]
      ,sensory.[solution_appearance_liquid]
      ,sensory.[solution_appearance_concentrated]
      ,sensory.[solution_color_weaker]
      ,sensory.[solution_color_darker]
      ,sensory.[solution_odour_weaker]
      ,sensory.[solution_odour_darker]
      ,sensory.[solution_taste_weaker]
      ,sensory.[solution_taste_darker]
      ,sensory.[manage_method_item_id]
	  ,TC.first_round
	  ,TC.second_round
	  ,sensory.analysis_method_id
  FROM t_st_lab_sensory  sensory
  LEFT JOIN
  (
  SELECT qaqc_scan_special_test_id, 
  CASE WHEN total > 5 THEN 5 ELSE total END AS first_round,
  CASE WHEN total > 5 THEN total-5 ELSE 0 END AS second_round 
  FROM (SELECT qaqc_scan_special_test_id,count(sensory_lab_id) as total  FROM t_st_lab_sensory  where status <> 'RECHECK' AND status <> 'RECHECK (REPEAT)'  group  by qaqc_scan_special_test_id) T
  ) TC ON sensory.qaqc_scan_special_test_id = TC.qaqc_scan_special_test_id
GO

-- ===== VIEW: dbo.v_st_lab_sensory_color_abl (modified 2025-08-06 16:39:14)
CREATE VIEW [dbo].[v_st_lab_sensory_color_abl]
AS
SELECT a.[sensory_lab_id]
      ,a.[qaqc_scan_special_test_id]
      ,a.[sample_code]
      --,a.[item_rm_name]
      --,a.[lot_number]
      ,a.[status]
      ,a.[receive_date]
      ,a.[test_by]
      ,a.[test_date]
      ,a.[remark] + ' ' + b.[remark] +' ' + l.[remark] as [remark]
      ,a.[color_a_value_1]
      ,a.[color_a_value_2]
      ,a.[color_a_value_avg]
	  ,b.[color_b_value_1]
      ,b.[color_b_value_2]
      ,b.[color_b_value_avg]
	  ,l.[color_l_value_1]
      ,l.[color_l_value_2]
      ,l.[color_l_value_avg]
  FROM t_st_lab_sensory_color_a a 
  LEFT JOIN t_st_lab_sensory_color_b b on a.qaqc_scan_special_test_id = b.qaqc_scan_special_test_id
  LEFT JOIN t_st_lab_sensory_color_l l on a.qaqc_scan_special_test_id = l.qaqc_scan_special_test_id
GO

-- ===== VIEW: dbo.v_st_mapping_building_user (modified 2025-07-15 09:58:35)
CREATE view [dbo].[v_st_mapping_building_user] as

SELECT 
 tmp.user_id + '_' + tmp.building_code as key_id
,tmp.user_id
,tmp.building_code
,tmp.building_id
,cast(case when bu.building_user_id is not null then 1 else 0 end as bit) as is_active
,bu.create_by
,bu.create_date
FROM
(
	select 
	u.user_id
	,wh.building_code
	,wh.building_id
	from t_st_building as wh,v_wms_user as u
) as tmp
LEFT JOIN t_st_building_user as bu on bu.building_code = tmp.building_code and bu.user_id = tmp.user_id
GO

-- ===== VIEW: dbo.v_st_qaqc_analysis_test (modified 2025-05-13 14:52:19)
CREATE VIEW [dbo].[v_st_qaqc_analysis_test]
AS
SELECT test.analysis_test_special_test_id
      ,test.qaqc_scan_special_test_id
      ,test.[manage_method_item_id]
      --,test.[result]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			 test.[result]
	   ELSE null END AS [result]
      --,test.[result_between]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[result_between] ELSE null END AS [result_between]
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      --,test.[update_by]
	  ,CASE WHEN test.is_tester_submit = 1 THEN 
			test.[update_by]
	  ELSE null END AS [update_by]
      --,test.[update_date]
	  ,CASE WHEN test.is_tester_submit = 1 THEN test.[update_date] ELSE null END AS [update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,method.frequency_type
	  ,method.test_unit
	  ,method.test_days
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN test.is_supervisor_submit_status WHEN test.is_supervisor_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
	  ,analysis.analysis_method_id
	  ,analysis.analysis_lab
  FROM t_st_qaqc_analysis_test test
  LEFT JOIN t_st_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  LEFT JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_st_analysis_method analysis ON test.analysis_method_id = analysis.analysis_method_id
GO

-- ===== VIEW: dbo.v_st_qaqc_scan (modified 2025-06-18 09:33:56)
CREATE VIEW [dbo].[v_st_qaqc_scan]
AS
SELECT * FROM
(
SELECT inb.[special_test_receive_id]

      ,inb.requisition_no
      ,inb.sample_code
      ,inb.sample_name
	  ,inb.amount
      ,inb.quantity
      ,inb.uom
      ,inb.[create_date] AS [receive_date]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'PENDING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qc_manager_status,'CHECKING') AS [qc_manager_status]
      ,inb.[qc_manager_by]
      ,inb.[qc_manager_date]
	  ,inb.[qc_manager_remark]
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  ,qaqc.qaqc_scan_special_test_id
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,CAST(CASE WHEN submit.manager_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_manager_submit
	  ,CASE WHEN inb.qc_manager_status = 'RECHECK' THEN 'Manager Recheck : ' + qc_manager_status ELSE submit.is_supervisor_submit_status END AS is_supervisor_submit_status
	  ,CASE WHEN inb.qc_manager_status = 'RECHECK' THEN 'Manager Recheck : ' + qc_manager_status ELSE submit.is_manager_submit_status END AS is_manager_submit_status
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,CASE WHEN submit.manager_submit = 0 THEN 'YES' ELSE 'NO' END AS manager_submit
	  ,dt.is_edx
	  ,dt.is_ftir
  FROM t_st_special_test_receive inb
  INNER JOIN t_st_request_header hd ON inb.special_request_header_id = hd.special_request_header_id
  INNER JOIN t_st_request_detail dt ON hd.special_request_header_id = dt.special_request_header_id
  LEFT JOIN t_st_qaqc_scan qaqc on inb.special_test_receive_id = qaqc.special_test_receive_id
  LEFT JOIN
  (
   SELECT 
       test.qaqc_scan_special_test_id
	  ,test.is_supervisor_submit_status
	  ,test.is_manager_submit_status
      ,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_special_test_id) as total
      ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_manager_submit = 1 THEN 1 ELSE 0 END) as manager_submit
  FROM t_st_qaqc_analysis_test  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_st_analysis_method analysis ON test.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_special_test_id,test.is_supervisor_submit_status,test.is_manager_submit_status,analysis.analysis_group
  )
  AS submit ON qaqc.qaqc_scan_special_test_id = submit.qaqc_scan_special_test_id
  WHERE inb.approve_status = 'APPROVE'
  )

  AS T
GO

-- ===== VIEW: dbo.v_st_qaqc_supervisor_review (modified 2025-06-25 11:37:43)
CREATE VIEW [dbo].[v_st_qaqc_supervisor_review]
AS
SELECT * FROM
(
SELECT inb.[special_test_receive_id]

      ,inb.requisition_no
      ,inb.sample_code
      ,inb.sample_name
	  ,inb.amount
      ,inb.quantity
      ,inb.uom
      ,inb.[create_date] AS [receive_date]
      ,inb.[create_date]
      ,inb.[create_by]
      ,inb.[update_date]
      ,inb.[update_by]
	  ,ISNULL(inb.supervisor_submit_status,'PENDING') AS [supervisor_submit_status]
      ,inb.[supervisor_submit_by]
      ,inb.[supervisor_submit_date]
	  ,ISNULL(inb.qc_manager_status,'CHECKING') AS [qc_manager_status]
      ,inb.[qc_manager_by]
      ,inb.[qc_manager_date]
	  ,inb.[qc_manager_remark]
	  ,qaqc.[lims_scaned]
      ,ISNULL(qaqc.[qc_center_status],'CHECKING') AS [qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]
	  ,qaqc.qaqc_scan_special_test_id
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,CAST(CASE WHEN submit.manager_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_manager_submit
	  ,CASE WHEN inb.qc_manager_status = 'RECHECK' THEN 'Manager Recheck : ' + qc_manager_status ELSE submit.is_supervisor_submit_status END AS is_supervisor_submit_status
	  ,CASE WHEN inb.qc_manager_status = 'RECHECK' THEN 'Manager Recheck : ' + qc_manager_status ELSE submit.is_manager_submit_status END AS is_manager_submit_status
	  --,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,CASE WHEN submit.manager_submit = 0 THEN 'YES' ELSE 'NO' END AS manager_submit
	  ,dt.is_edx
	  ,dt.is_ftir
  FROM t_st_special_test_receive inb
  INNER JOIN t_st_request_header hd ON inb.special_request_header_id = hd.special_request_header_id
  INNER JOIN t_st_request_detail dt ON hd.special_request_header_id = dt.special_request_header_id
  LEFT JOIN t_st_qaqc_scan qaqc on inb.special_test_receive_id = qaqc.special_test_receive_id
  LEFT JOIN
  (
   SELECT 
       test.qaqc_scan_special_test_id
	  ,test.is_supervisor_submit_status
	  ,test.is_manager_submit_status
      --,analysis.analysis_group
	  ,COUNT(test.qaqc_scan_special_test_id) as total
      ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
	  ,COUNT(test.qaqc_scan_special_test_id) - SUM(CASE WHEN test.is_manager_submit = 1 THEN 1 ELSE 0 END) as manager_submit
  FROM t_st_qaqc_analysis_test  test
  --INNER JOIN t_lims_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_st_analysis_method analysis ON test.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.qaqc_scan_special_test_id,test.is_supervisor_submit_status,test.is_manager_submit_status
  )
  AS submit ON qaqc.qaqc_scan_special_test_id = submit.qaqc_scan_special_test_id
  WHERE inb.approve_status = 'APPROVE'
  )

  AS T
GO

-- ===== VIEW: dbo.v_st_special_test_receive_item_method (modified 2025-05-13 14:52:19)
CREATE VIEW [dbo].[v_st_special_test_receive_item_method]
AS
SELECT rec.[special_test_receive_id]
      ,rec.[special_request_header_id]
      ,rec.[special_request_sample_id]
      ,rec.[requisition_no]
      ,rec.[sample_code]
      ,rec.[sample_name]
	  ,qaqc.[qaqc_scan_special_test_id]
      ,itm.[item_master_id]
	  ,itm.[item_number]
	  ,req.[special_request_method_id]
	  ,req.[analysis_method_id]
	  ,req.[analysis_group]
	  ,req.[test_item_name]
	  ,req.[test_method_name]
	  ,method.[manage_method_item_id]
	  ,method.[prefix_limit_id]
	  ,prefix.[prefix_limit]
	  ,method.[standard_result]
	  ,method.[standard_result_between]
	  ,method.[test_unit]
	  ,method.[chemical_lab]
	  ,method.[microbio_lab]
	  ,method.[frequency_type]
	  ,method.[is_active]	  
  FROM [dbo].[t_st_special_test_receive] rec
  INNER JOIN [dbo].[t_st_request_sample_item] itm ON rec.special_request_sample_id = itm.special_request_sample_id
  INNER JOIN [dbo].[t_st_request_method] req ON rec.special_request_header_id = req.special_request_header_id
  INNER JOIN [dbo].[t_st_qaqc_scan] qaqc ON rec.special_test_receive_id = qaqc.special_test_receive_id
  LEFT JOIN [dbo].[t_st_manage_method_item] method ON req.analysis_method_id = method.analysis_method_id AND itm.item_master_id = method.item_master_id
  LEFT JOIN [dbo].[t_lims_prefix_limit] prefix ON method.prefix_limit_id = prefix.prefix_limit_id
GO

-- ===== VIEW: dbo.v_st_special_test_receive_qr (modified 2025-07-30 10:23:53)
CREATE VIEW [dbo].[v_st_special_test_receive_qr]
AS
SELECT ROW_NUMBER() OVER(ORDER BY rec.[sample_code] ASC) AS RowNo
      ,rec.[special_test_receive_id]
      ,rec.[special_request_header_id]
      ,rec.[special_request_sample_id]
      ,rec.[requisition_no]
	  ,rec.[sample_container]
      ,rec.[sample_code]
      ,rec.[quantity]
	  ,rec.[amount]
      ,rec.[uom]
      ,rec.[create_by]
      ,CONVERT(NVARCHAR,rec.[create_date],120) AS [create_date]
      ,grp.analysis_group
	  ,grp.test_item_name
	  ,rec.[requisition_no] +'|'+ rec.[sample_code] +'|'+ grp.test_item_name +'|'+ CONVERT(NVARCHAR,rec.[create_date],120) AS QR
  FROM [dbo].[t_st_special_test_receive] as rec
  INNER JOIN (
		SELECT DISTINCT 
				[special_request_header_id]
			   ,[analysis_group]
               ,[test_item_name]
		FROM [dbo].[t_st_request_method]
  ) as grp ON rec.[special_request_header_id] = grp.[special_request_header_id]
GO

-- ===== VIEW: dbo.v_st_special_test_report_1 (modified 2025-05-13 14:52:19)
CREATE VIEW [dbo].[v_st_special_test_report_1]
AS
/****** Script for SelectTopNRows command from SSMS  ******/
SELECT test.[analysis_test_special_test_id]
	  ,hd.special_request_number
	  ,hd.factory
	  ,hd.division
	  ,dt.sample_description
	  ,obj.objective_list
	  ,dt.sample_temperature
	  ,hd.create_date as sample_date
	  ,re.create_date as sample_receive_date
	  ,re.sample_code
	  ,re.sample_name
      ,test.[qaqc_scan_special_test_id]
      ,test.[analysis_method_id]
	  ,ana.analysis_group
	  ,ana.test_item_name
	  ,ana.test_method_name
	  ,ana.test_unit
      ,test.[manage_method_item_id]
      ,test.[result]
      ,test.[create_by]
      ,test.[create_date]
      ,test.[is_supervisor_submit]
      ,test.[is_supervisor_submit_by]
      ,test.[is_supervisor_submit_date]
      ,test.[is_supervisor_submit_remark]
      ,test.[is_supervisor_submit_status]
      --,test.[standard_result]
      --,test.[standard_result_between]
      --,test.[prefix_limit]
      --,test.[test_unit]
      ,test.[is_manager_submit]
      ,test.[is_manager_submit_remark]
      ,test.[is_manager_submit_status]
      ,test.[is_manager_submit_by]
      ,test.[is_manager_submit_date]
	  ,CASE 
		WHEN test.standard_result_between IS NULL THEN 
			CASE 
				WHEN test.prefix_limit <> 'NONE' AND ana.analysis_lab = 'TPC' THEN test.prefix_limit +' '+ dbo.ConvertSuperScript(ISNULL(test.standard_result,''))
				WHEN test.prefix_limit <> 'NONE' AND ana.analysis_lab <> 'TPC'THEN test.prefix_limit +' '+ ISNULL(test.standard_result,'')
				WHEN test.prefix_limit = 'NONE' OR test.prefix_limit = '=' THEN ISNULL(test.standard_result,'')
			ELSE test.prefix_limit +' '+ ISNULL(test.standard_result,'') END   
		ELSE FORMAT(CAST(ISNULL(test.standard_result,'') AS NUMERIC(18,1)), '###,###.0') +' - '+  FORMAT(CAST(ISNULL(test.standard_result_between,'') AS NUMERIC(18,1)), '###,###.0')
	 END AS [standard_result]
  FROM [dbo].[t_st_qaqc_analysis_test] test
  INNER JOIN [dbo].t_st_qaqc_scan qc ON test.qaqc_scan_special_test_id = qc.qaqc_scan_special_test_id
  INNER JOIN [dbo].t_st_special_test_receive re ON qc.special_test_receive_id = re.special_test_receive_id
  INNER JOIN [dbo].t_st_request_header hd ON re.special_request_header_id = hd.special_request_header_id
  INNER JOIN [dbo].t_st_request_detail dt ON hd.special_request_header_id = dt.special_request_header_id 
  LEFT JOIN (
	SELECT special_request_detail_id, STRING_AGG([objective_name], ', ') AS objective_list FROM [dbo].[t_st_request_detail_objective] group by special_request_detail_id
  ) AS obj 
  ON dt.special_request_detail_id = obj.special_request_detail_id
  INNER JOIN t_st_analysis_method ana ON test.analysis_method_id = ana.analysis_method_id
GO

-- ===== VIEW: dbo.v_sw_mapping_building_item (modified 2024-07-02 09:48:12)
CREATE view [dbo].[v_sw_mapping_building_item] as

SELECT 
 CONVERT(VARCHAR(40),tmp.item_master_id) + '_' + tmp.building_code + '_' + tmp.product_group  as key_id
,tmp.item_master_id
,tmp.item_number
,tmp.item_description
,tmp.building_code
,tmp.building_id
,tmp.work_type
,tmp.product_group
,cast(case when bu.building_item_id is not null then 1 else 0 end as bit) as is_active
,bu.create_by
,bu.create_date
FROM
(
	select 
	itm.item_master_id
	,itm.item_number
	,itm.item_description
	,wh.building_code
	,wh.building_id
	,itm.work_type
	,pd.product_group_name AS product_group
	from t_sw_building as wh,t_sw_item as itm inner join t_sw_product_group pd ON itm.work_type = pd.work_type
	where itm.category_id = 'FC64EC15-9CFA-4638-A7CF-C3CF4C20FA40'
) as tmp
LEFT JOIN t_sw_building_item as bu on bu.building_code = tmp.building_code and bu.item_master_id = tmp.item_master_id 
and bu.product_group = tmp.product_group
GO

-- ===== VIEW: dbo.v_sw_mapping_building_user (modified 2024-07-02 09:48:12)
CREATE view [dbo].[v_sw_mapping_building_user] as

SELECT 
 tmp.user_id + '_' + tmp.building_code as key_id
,tmp.user_id
,tmp.building_code
,tmp.building_id
,cast(case when bu.building_user_id is not null then 1 else 0 end as bit) as is_active
,bu.create_by
,bu.create_date
FROM
(
	select 
	u.user_id
	,wh.building_code
	,wh.building_id
	from t_sw_building as wh,v_wms_user as u
) as tmp
LEFT JOIN t_sw_building_user as bu on bu.building_code = tmp.building_code and bu.user_id = tmp.user_id
GO

-- ===== VIEW: dbo.v_sw_swab_lab_analysis (modified 2024-07-02 09:48:12)
CREATE VIEW [dbo].[v_sw_swab_lab_analysis]
AS
SELECT DISTINCT qaqc.swab_qaqc_scan_id
      ,rc.swab_number
	  ,rc.building_code
      ,rc.work_type
      ,rc.product_group
      ,rc.item_master_id
      ,rc.request_date
      ,rc.remark
      ,qaqc.swab_receive_id
      ,qaqc.item_number
      ,qaqc.item_description
	  ,qaqc.hopper_name
	  ,qaqc.machine_name
	  ,qaqc.name
	  ,qaqc.number
	  ,qaqc.sub_name
	  ,cat.item_category

  FROM t_sw_swab_qaqc_scan qaqc
  INNER JOIN t_sw_swab_receive rc ON qaqc.swab_receive_id = rc.swab_receive_id
  INNER JOIN t_sw_item itm ON rc.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id

  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_sw_swab_lab_analysis_with_submit (modified 2024-07-02 09:48:12)
CREATE VIEW [dbo].[v_sw_swab_lab_analysis_with_submit]
AS
SELECT DISTINCT qaqc.swab_qaqc_scan_id
      ,qaqc.swab_receive_id
	  ,rc.swab_number
	  ,rc.building_code
      ,rc.work_type
      ,rc.product_group
      ,rc.item_master_id
      ,rc.item_number
      ,rc.request_date
      ,rc.remark
	  ,qaqc.hopper_name
	  ,qaqc.machine_name
	  ,qaqc.name
	  ,qaqc.number
	  ,qaqc.sub_name
	  ,itm.item_description
	  ,itm.is_hopper_name
	  ,itm.is_machine_name
	  ,itm.is_name
	  ,itm.is_number
	  ,itm.is_option_sub_name
	  ,cat.item_category
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,qaqc.qc_center_scan_by
	  ,qaqc.qc_center_scan_date
	  ,qaqc.qc_center_status
	  ,qaqc.microbio_plate_no
  FROM t_sw_swab_qaqc_scan qaqc
  INNER JOIN t_sw_swab_receive rc ON qaqc.swab_receive_id = rc.swab_receive_id
  INNER JOIN t_sw_item itm ON rc.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN
  (
  SELECT 
       test.swab_qaqc_scan_id
      ,analysis.analysis_group
	  ,COUNT(test.swab_qaqc_scan_id) as total
      ,COUNT(test.swab_qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.swab_qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.swab_qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_sw_swab_qaqc_analysis_test  test
  INNER JOIN t_sw_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_sw_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.swab_qaqc_scan_id,analysis.analysis_group
  )
  AS submit ON qaqc.swab_qaqc_scan_id = submit.swab_qaqc_scan_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_sw_swab_qaqc_analysis_test (modified 2024-11-21 09:51:52)
CREATE VIEW [dbo].[v_sw_swab_qaqc_analysis_test]
AS
	SELECT test.[swab_analysis_test_id]
      ,test.[swab_qaqc_scan_id]
      ,test.[manage_method_item_id]
      ,case WHEN test.is_tester_submit = 1 THEN test.result ELSE '' END AS result
	  ,case WHEN test.is_tester_submit = 1 THEN test.result_between ELSE '' END AS result_between
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      ,test.[update_by]
      ,test.[update_date]
      ,test.[rowversion]
	  ,test.standard_result
	  ,test.standard_result_between
	  ,method.frequency_type
	  ,method.test_unit
	  ,method.test_days
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
	  ,method.report_sequence
	  ,method.zoning
	  ,(result+'|'+(CASE WHEN ISNULL(test.prefix_limit,'') = '' OR ISNULL(test.prefix_limit,'') = 'None' THEN '' ELSE test.prefix_limit END) + 
	  CASE WHEN ISNULL(test.standard_result_between,'') = '' THEN test.standard_result ELSE ISNULL(test.standard_result,'')+'-'+ISNULL(test.standard_result_between,'') END)
	  +'|'+( CASE WHEN  ISNUMERIC(test.standard_result) = 0 THEN CASE WHEN ISNULL(test.result,'') = ISNULL(test.standard_result,'') THEN '1' ELSE '0' END
			ELSE CASE WHEN test.prefix_limit = N'<' THEN CASE WHEN test.result = 'TNTC' THEN '0' WHEN TRY_CONVERT(float,ISNULL(test.result,0)) < TRY_CONVERT(float,ISNULL(test.standard_result,0)) THEN '1' ELSE CASE WHEN ISNUMERIC(test.result) = 0 THEN '1' ELSE '0' END END
			          WHEN test.prefix_limit = N'≤' THEN CASE WHEN test.result = 'TNTC' THEN '0' WHEN TRY_CONVERT(float,ISNULL(test.result,0)) <= TRY_CONVERT(float,ISNULL(test.standard_result,0)) THEN '1' ELSE CASE WHEN ISNUMERIC(test.result) = 0 THEN '1' ELSE '0' END END
					  WHEN test.prefix_limit = N'>' THEN CASE WHEN test.result = 'TNTC' THEN '0' WHEN TRY_CONVERT(float,ISNULL(test.result,0)) > TRY_CONVERT(float,ISNULL(test.standard_result,0)) THEN '1' ELSE CASE WHEN ISNUMERIC(test.result) = 0 THEN '1' ELSE '0' END END
					  WHEN test.prefix_limit = N'≥' THEN CASE WHEN test.result = 'TNTC' THEN '0' WHEN TRY_CONVERT(float,ISNULL(test.result,0)) >= TRY_CONVERT(float,ISNULL(test.standard_result,0)) THEN '1' ELSE CASE WHEN ISNUMERIC(test.result) = 0 THEN '1' ELSE '0' END END
			END  END )
	  AS result_full
  FROM t_sw_swab_qaqc_analysis_test test
  INNER JOIN t_sw_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_sw_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
GO

-- ===== VIEW: dbo.v_sw_swab_qaqc_scan (modified 2024-07-02 09:48:12)
CREATE VIEW [dbo].[v_sw_swab_qaqc_scan]
AS

SELECT * FROM
(
SELECT rc.swab_receive_id
      ,rc.swab_number
	  ,rc.building_code
      ,rc.work_type
      ,rc.product_group
      ,rc.item_master_id
      ,rc.item_number
      ,rc.request_date
      ,rc.remark
      ,rc.create_date
      ,rc.create_by
      ,rc.update_date
      ,rc.update_by
	  ,ISNULL(rc.supervisor_submit_status,'PENDING') AS supervisor_submit_status
      ,rc.supervisor_submit_by
      ,rc.supervisor_submit_date
	  ,rc.supervisor_submit_remark
	  ,qaqc.swab_qaqc_scan_id
	  ,qaqc.hopper_name
	  ,qaqc.machine_name
	  ,qaqc.name
	  ,qaqc.number
	  ,qaqc.sub_name
	  ,itm.item_description
	  ,itm.is_hopper_name
	  ,itm.is_machine_name
	  ,itm.is_name
	  ,itm.is_number
	  ,itm.is_option_sub_name
	  ,cat.item_category
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,qaqc.qc_center_status
      ,qaqc.qc_center_scan_by
      ,qaqc.qc_center_scan_date
      ,qaqc.qc_supervisor_status
      ,qaqc.qc_supervisor_by
      ,qaqc.qc_supervisor_date
      ,qaqc.qc_supervisor_remark
	  ,submit.is_supervisor_submit_status
  FROM t_sw_swab_receive rc
  LEFT JOIN t_sw_swab_qaqc_scan qaqc on rc.swab_receive_id = qaqc.swab_receive_id
  INNER JOIN t_sw_item itm ON rc.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN
  (
  SELECT 
       test.swab_qaqc_scan_id
	  ,test.is_supervisor_submit_status
	  ,COUNT(test.swab_qaqc_scan_id) as total
      ,COUNT(test.swab_qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.swab_qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.swab_qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_sw_swab_qaqc_analysis_test  test
  GROUP BY test.swab_qaqc_scan_id,test.is_supervisor_submit_status
  )
  AS submit ON qaqc.swab_qaqc_scan_id = submit.swab_qaqc_scan_id
  WHERE rc.supervisor_submit_status = 'APPROVE' and itm.is_active = 'YES'
  )
  AS T
GO

-- ===== VIEW: dbo.v_sw_swab_qmr_review (modified 2024-07-02 09:48:12)
CREATE VIEW [dbo].[v_sw_swab_qmr_review]
AS
/****** Script for SelectTopNRows command from SSMS  ******/
SELECT qaqc.[swab_receive_id]
	  ,qaqc.work_type
	  ,qaqc.building_code
	  ,qaqc.product_group
      ,qaqc.[swab_number]
      ,qaqc.[item_master_id]
      ,qaqc.[item_number]
	  ,qaqc.item_description
	  ,qaqc.request_date
      ,qaqc.[remark]
      ,qaqc.[create_date]
      ,qaqc.[create_by]
      ,qaqc.[update_date]
      ,qaqc.[update_by]
      ,qaqc.[supervisor_submit_status]
      ,qaqc.[supervisor_submit_by]
      ,qaqc.[supervisor_submit_date]
      ,qaqc.[qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]

	  ,qaqc.qc_supervisor_remark

      --,qaqc.[analysis_test_date]
      ,qaqc.[swab_qaqc_scan_id]
	  ,qaqc.[item_category]
	  , 
			CASE WHEN analysis.total = analysis.test THEN analysis.is_supervisor_submit_status
				 WHEN analysis.total = analysis.remain THEN 'PENDING'
				 WHEN analysis.total IS NULL THEN 
					 'PENDING' 
				 ELSE 'PROCESSING'	
	  END AS analysis_status
	  ,anls_reamark.is_supervisor_submit_remark
	  ,analysis.total AS total_analysis_item
	  ,anls_reamark.is_supervisor_submit_date
	  ,qaqc.name
	  ,qaqc.machine_name
	  ,qaqc.number
	  ,qaqc.sub_name
  FROM v_sw_swab_qaqc_scan qaqc
  LEFT JOIN
  (
		SELECT swab_qaqc_scan_id
	    ,is_supervisor_submit_status
		,COUNT(swab_analysis_test_id) AS total
		,COUNT(CASE WHEN is_supervisor_submit = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN is_supervisor_submit IS NULL OR is_supervisor_submit = 0 THEN 1 END) AS remain
		
		FROM t_sw_swab_qaqc_analysis_test
		GROUP BY swab_qaqc_scan_id ,is_supervisor_submit_status
  ) AS analysis ON qaqc.swab_qaqc_scan_id = analysis.swab_qaqc_scan_id
  LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  swab_qaqc_scan_id,is_supervisor_submit_remark,is_supervisor_submit_date,
			ROW_NUMBER() OVER(Partition by swab_qaqc_scan_id ORDER BY create_date ) 
			AS sequence 
			FROM t_sw_swab_qaqc_analysis_test  
		) AS t 
		WHERE  sequence = 1
  ) 
  
  AS anls_reamark ON qaqc.swab_qaqc_scan_id = anls_reamark.swab_qaqc_scan_id
GO

-- ===== VIEW: dbo.v_sw_swab_qr (modified 2024-07-09 15:13:19)
CREATE VIEW [dbo].[v_sw_swab_qr]
AS
	SELECT rec.[swab_receive_id]
      ,rec.[swab_number]
      ,rec.[building_code]
      ,rec.[work_type]
      ,rec.[product_group]
      ,rec.[item_number]
	  ,rec.create_by
      ,CONVERT(nvarchar(10),rec.[request_date],103) AS [request_date]
      ,CASE 
		WHEN rec.[product_group] like '%BOI-1%' THEN itm.[item_description] + ' (BOI-1)'
		WHEN rec.[product_group] like '%BOI-2%' THEN itm.[item_description] + ' (BOI-2)'
		ELSE itm.[item_description]
	   END AS [item_description]
	  ,(rec.[swab_number] + '|' + rec.[building_code]  + '|' + rec.[work_type]  + '|' + rec.[product_group] + '|' + rec.[item_number] + '|' + CONVERT(nvarchar(10),rec.[request_date],103) + '|' + itm.[item_description]) AS QR
  FROM [t_sw_swab_receive] rec 
  INNER JOIN t_sw_item itm ON rec.item_master_id = itm.item_master_id
GO

-- ===== VIEW: dbo.v_sw_waste_water_lab_analysis (modified 2024-07-02 09:48:12)
create VIEW [dbo].[v_sw_waste_water_lab_analysis]
AS
SELECT DISTINCT qaqc.waste_water_qaqc_scan_id
      ,rc.waste_water_number
      ,rc.work_type
      ,rc.item_master_id
      ,rc.request_date
      ,rc.remark
      ,qaqc.waste_water_receive_id
      ,qaqc.item_number
      ,qaqc.item_description
	  ,cat.item_category
  FROM t_sw_waste_water_qaqc_scan qaqc
  INNER JOIN t_sw_waste_water_receive rc ON qaqc.waste_water_receive_id = rc.waste_water_receive_id
  INNER JOIN t_sw_item itm ON rc.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id

  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_sw_waste_water_lab_analysis_with_submit (modified 2024-07-02 09:48:12)
create VIEW [dbo].[v_sw_waste_water_lab_analysis_with_submit]
AS
SELECT DISTINCT qaqc.waste_water_qaqc_scan_id
      ,qaqc.waste_water_receive_id
	  ,rc.waste_water_number
      ,rc.work_type
      ,rc.item_master_id
      ,rc.item_number
      ,rc.request_date
      ,rc.remark
	  ,itm.item_description
	  ,itm.is_hopper_name
	  ,itm.is_machine_name
	  ,itm.is_name
	  ,itm.is_number
	  ,itm.is_option_sub_name
	  ,cat.item_category
	  ,submit.analysis_group
	  ,CASE WHEN submit.tester_submit = 0 THEN 'YES' ELSE 'NO' END AS tester_submit
	  ,CASE WHEN submit.reviewer_submit = 0 THEN 'YES' ELSE 'NO' END AS reviewer_submit
	  ,CASE WHEN submit.supervisor_submit = 0 THEN 'YES' ELSE 'NO' END AS supervisor_submit
	  ,qaqc.qc_center_scan_by
	  ,qaqc.qc_center_scan_date
	  ,qaqc.qc_center_status
  FROM t_sw_waste_water_qaqc_scan qaqc
  INNER JOIN t_sw_waste_water_receive rc ON qaqc.waste_water_receive_id = rc.waste_water_receive_id
  INNER JOIN t_sw_item itm ON rc.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN
  (
  SELECT 
       test.waste_water_qaqc_scan_id
      ,analysis.analysis_group
	  ,COUNT(test.waste_water_qaqc_scan_id) as total
      ,COUNT(test.waste_water_qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.waste_water_qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.waste_water_qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_sw_waste_water_qaqc_analysis_test  test
  INNER JOIN t_sw_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_sw_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
  GROUP BY test.waste_water_qaqc_scan_id,analysis.analysis_group
  )
  AS submit ON qaqc.waste_water_qaqc_scan_id = submit.waste_water_qaqc_scan_id
  WHERE qaqc.qc_center_status = 'COMPLETED'
GO

-- ===== VIEW: dbo.v_sw_waste_water_qaqc_analysis_test (modified 2024-07-02 09:48:13)
CREATE VIEW [dbo].[v_sw_waste_water_qaqc_analysis_test]
AS
	SELECT test.[waste_water_analysis_test_id]
      ,test.[waste_water_qaqc_scan_id]
      ,test.[manage_method_item_id]
	  ,case WHEN test.is_tester_submit = 1 THEN test.result ELSE '' END AS result
	  ,case WHEN test.is_tester_submit = 1 THEN test.result_between ELSE '' END AS result_between
      ,test.[remark]
      ,test.[create_by]
      ,test.[create_date]
      ,test.[update_by]
      ,test.[update_date]
      ,test.[rowversion]
	  ,test.standard_result 
	  ,test.standard_result_between 
	  ,method.frequency_type
	  ,method.test_unit
	  ,method.test_days
	  ,test.prefix_limit
	  ,analysis.analysis_group
	  ,analysis.test_item_name
	  ,CASE WHEN test.is_tester_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS tester_status
	  ,CASE WHEN test.is_reviewer_submit = 1 THEN 'ACCEPT' WHEN test.is_reviewer_submit = 0 THEN 'RECHECK' ELSE 'CHECKING' END AS reviewer_status
	  ,CASE WHEN test.is_supervisor_submit = 1 THEN 'SUBMIT' ELSE 'CHECKING' END AS supervisor_status 
	  ,test.is_tester_submit_remark
	  ,test.is_reviewer_submit_remark
	  ,test.is_supervisor_submit_remark
	  ,method.report_sequence
  FROM t_sw_waste_water_qaqc_analysis_test test
  INNER JOIN t_sw_manage_method_item method ON test.manage_method_item_id = method.manage_method_item_id
  INNER JOIN t_lims_prefix_limit prefix ON method.prefix_limit_id = prefix.prefix_limit_id
  INNER JOIN t_sw_analysis_method analysis ON method.analysis_method_id = analysis.analysis_method_id
GO

-- ===== VIEW: dbo.v_sw_waste_water_qaqc_scan (modified 2024-07-02 09:48:12)
CREATE VIEW [dbo].[v_sw_waste_water_qaqc_scan]
AS

SELECT * FROM
(
SELECT rc.waste_water_receive_id
      ,rc.waste_water_number
      ,rc.work_type
      ,rc.item_master_id
      ,rc.item_number
      ,rc.request_date
      ,rc.remark
      ,rc.create_date
      ,rc.create_by
      ,rc.update_date
      ,rc.update_by
	  ,ISNULL(rc.supervisor_submit_status,'PENDING') AS supervisor_submit_status
      ,rc.supervisor_submit_by
      ,rc.supervisor_submit_date
	  ,rc.supervisor_submit_remark
	  ,qaqc.waste_water_qaqc_scan_id
	  ,itm.item_description
	  ,cat.item_category
	  ,CAST(CASE WHEN submit.tester_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_tester_submit
	  ,CAST(CASE WHEN submit.reviewer_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_reviewer_submit
	  ,CAST(CASE WHEN submit.supervisor_submit = 0 THEN 1 ELSE 0 END AS BIT) AS is_supervisor_submit
	  ,qaqc.qc_center_status
      ,qaqc.qc_center_scan_by
      ,qaqc.qc_center_scan_date
      ,qaqc.qc_supervisor_status
      ,qaqc.qc_supervisor_by
      ,qaqc.qc_supervisor_date
      ,qaqc.qc_supervisor_remark
	  ,submit.is_supervisor_submit_status
  FROM t_sw_waste_water_receive rc
  LEFT JOIN t_sw_waste_water_qaqc_scan qaqc on rc.waste_water_receive_id = qaqc.waste_water_receive_id
  INNER JOIN t_sw_item itm ON rc.item_master_id = itm.item_master_id
  INNER JOIN t_wms_category cat ON itm.category_id = cat.category_id
  LEFT JOIN
  (
  SELECT 
       test.waste_water_qaqc_scan_id
	  ,test.is_supervisor_submit_status
	  ,COUNT(test.waste_water_qaqc_scan_id) as total
      ,COUNT(test.waste_water_qaqc_scan_id) - SUM(CASE WHEN test.is_tester_submit = 1 THEN 1 ELSE 0 END) as tester_submit
	  ,COUNT(test.waste_water_qaqc_scan_id) - SUM(CASE WHEN test.is_reviewer_submit = 1 THEN 1 ELSE 0 END) as reviewer_submit
	  ,COUNT(test.waste_water_qaqc_scan_id) - SUM(CASE WHEN test.is_supervisor_submit = 1 THEN 1 ELSE 0 END) as supervisor_submit
  FROM t_sw_waste_water_qaqc_analysis_test  test
  GROUP BY test.waste_water_qaqc_scan_id,test.is_supervisor_submit_status
  )
  AS submit ON qaqc.waste_water_qaqc_scan_id = submit.waste_water_qaqc_scan_id
  WHERE rc.approve_status = 'ACCEPT' and itm.is_active = 'YES'
  )
  AS T
GO

-- ===== VIEW: dbo.v_sw_waste_water_qmr_review (modified 2024-07-02 09:48:12)
CREATE VIEW [dbo].[v_sw_waste_water_qmr_review]
AS
/****** Script for SelectTopNRows command from SSMS  ******/
SELECT qaqc.[waste_water_receive_id]

      ,qaqc.[waste_water_number]
      ,qaqc.[item_master_id]
      ,qaqc.[item_number]
	  ,qaqc.item_description
	  ,qaqc.request_date
      ,qaqc.[remark]
      ,qaqc.[create_date]
      ,qaqc.[create_by]
      ,qaqc.[update_date]
      ,qaqc.[update_by]
      ,qaqc.[supervisor_submit_status]
      ,qaqc.[supervisor_submit_by]
      ,qaqc.[supervisor_submit_date]
      ,qaqc.[qc_center_status]
      ,qaqc.[qc_center_scan_by]
      ,qaqc.[qc_center_scan_date]

	  ,qaqc.qc_supervisor_remark

      --,qaqc.[analysis_test_date]
      ,qaqc.[waste_water_qaqc_scan_id]
	  ,qaqc.[item_category]
	  , 
			CASE WHEN analysis.total = analysis.test THEN analysis.is_supervisor_submit_status
				 WHEN analysis.total = analysis.remain THEN 'PENDING'
				 WHEN analysis.total IS NULL THEN 
					 'PENDING' 
				 ELSE 'PROCESSING'	
	  END AS analysis_status
	  ,anls_reamark.is_supervisor_submit_remark
	  ,analysis.total AS total_analysis_item
	  ,anls_reamark.is_supervisor_submit_date
  FROM v_sw_waste_water_qaqc_scan qaqc
  LEFT JOIN
  (
		SELECT waste_water_qaqc_scan_id
	    ,is_supervisor_submit_status
		,COUNT(waste_water_analysis_test_id) AS total
		,COUNT(CASE WHEN is_supervisor_submit = 1 THEN 1 END) AS test
		,COUNT(CASE WHEN is_supervisor_submit IS NULL OR is_supervisor_submit = 0 THEN 1 END) AS remain
		
		FROM t_sw_waste_water_qaqc_analysis_test
		GROUP BY waste_water_qaqc_scan_id ,is_supervisor_submit_status
  ) AS analysis ON qaqc.waste_water_qaqc_scan_id = analysis.waste_water_qaqc_scan_id
  LEFT JOIN
  (
		SELECT * 
		FROM
		(
			SELECT  waste_water_qaqc_scan_id,is_supervisor_submit_remark,is_supervisor_submit_date,
			ROW_NUMBER() OVER(Partition by waste_water_qaqc_scan_id ORDER BY create_date ) 
			AS sequence 
			FROM t_sw_waste_water_qaqc_analysis_test  
		) AS t 
		WHERE  sequence = 1
  ) 
  
  AS anls_reamark ON qaqc.waste_water_qaqc_scan_id = anls_reamark.waste_water_qaqc_scan_id
GO

-- ===== VIEW: dbo.v_sw_waste_water_qr (modified 2024-07-02 09:48:13)
CREATE VIEW [dbo].[v_sw_waste_water_qr]
AS
	SELECT waste_water_receive_id 
		,waste_water_number
		,work_type
		,item_master_id
		,item_number
		,request_date
		,CONVERT(nvarchar(10),request_date,103) AS request_date_display
		,bottle_type
		,seq
		,list_chmical
		,create_by
		,CASE 
			WHEN item_number = 'EQ' THEN CONVERT(nvarchar(10),DATEADD(day,15,T1.request_date),103)
			WHEN item_number = 'Release Water' OR item_number = 'Release Water NKIE' THEN CONVERT(nvarchar(10),DATEADD(day,30,T1.request_date),103)
			ELSE CONVERT(nvarchar(10),DATEADD(day,1,T1.request_date),103)
		END AS dispose_date,CONVERT(NVARCHAR(1), seq) AS req_text
		,(waste_water_number + '|' + work_type + '|' + item_number + '|' + CONVERT(nvarchar(10),[request_date],103) + '|' + ISNULL(bottle_type,'')+ '|' + CONVERT(nvarchar(1),seq)) AS QR
		,total
	FROM
	(
				SELECT rec.waste_water_receive_id
			      ,rec.waste_water_number
			      ,rec.work_type
			      ,rec.item_master_id
			      ,rec.item_number
			      ,rec.request_date
				  ,rec.create_by
				  ,manage.bottle_type 
				  ,row_number() OVER (PARTITION BY rec.waste_water_number ORDER BY manage.bottle_type) AS seq
				  ,list.list_chmical
				  ,CONVERT(NVARCHAR(2),tt.total) AS total
			  FROM t_sw_waste_water_receive rec
			  INNER JOIN (SELECT DISTINCT item_master_id,ISNULL(bottle_type,'') AS bottle_type FROM t_sw_manage_method_item) AS manage ON rec.item_master_id = manage.item_master_id
			  INNER JOIN 
			  (
			  SELECT item_master_id,COUNT(bottle_type) AS total 
			  FROM (SELECT DISTINCT item_master_id, ISNULL(bottle_type,'') AS bottle_type  FROM t_sw_manage_method_item) AS t1 GROUP BY item_master_id
			  ) AS tt ON rec.item_master_id = tt.item_master_id
			  INNER JOIN 
			  (
			    SELECT item_master_id,bottle_type, STRING_AGG(chemical_lab,', ') AS list_chmical FROM 
				(
					SELECT DISTINCT item_master_id, ISNULL(bottle_type,'') AS bottle_type ,chemical_lab FROM t_sw_manage_method_item
			    ) AS t
			    GROUP BY item_master_id,bottle_type
			  )
			
			  AS list ON manage.item_master_id = list.item_master_id AND manage.bottle_type = list.bottle_type
	)
	AS T1
GO

-- ===== VIEW: dbo.v_web_document (modified 2025-03-27 15:35:45)
CREATE VIEW [dbo].[v_web_document]
AS
SELECT        dbo.t_lims_documents.*
,CASE WHEN document_group = 'EDX' OR document_group = 'FTIR' THEN  '<a href="../'+document_path+'" target="_blank">Download [...] </a>' ELSE  '<a href="'+document_path+'" target="_blank">Download [...] </a>' END as Htmllink
FROM            dbo.t_lims_documents
GO

-- ===== VIEW: dbo.v_web_masterfile (modified 2024-12-06 10:33:02)
CREATE VIEW [dbo].[v_web_masterfile]
AS
SELECT        dbo.t_lims_master_file.*
,'<a href="'+ master_file_path +'" target="_blank">Download [...] </a>' as Htmllink
FROM            dbo.t_lims_master_file
GO

-- ===== VIEW: dbo.v_wms_mapping_item_bulk_fg (modified 2024-10-17 13:10:12)
CREATE view [dbo].[v_wms_mapping_item_bulk_fg] as

SELECT 
CONVERT(NVARCHAR(50),tmp.bulk_item_rm_id) + '_' + CONVERT(NVARCHAR(50),tmp.fg_item_rm_id) as key_id
,tmp.bulk_item_rm_id
,tmp.bulk_item_rm_code
,tmp.bulk_item_rm_name
,tmp.fg_item_rm_id
,tmp.fg_item_rm_code
,tmp.fg_item_rm_name
,cast(case when bf.bulk_fg_item_id is not null then 1 else 0 end as bit) as is_active
,bf.create_by
,bf.create_date
FROM
(
	select 
	 blk.item_rm_code AS bulk_item_rm_code,
	 blk.item_rm_id AS bulk_item_rm_id,
	 blk.item_rm_name AS bulk_item_rm_name,
	 fg.item_rm_code AS fg_item_rm_code,
	 fg.item_rm_id  AS fg_item_rm_id,
	 fg.item_rm_name  AS fg_item_rm_name
	from t_wms_item_rm as blk,t_wms_item_rm as fg
	where blk.item_master_id IN (SELECT item_master_id FROM t_wms_item where category_id = '907B6D90-8DE2-48DA-AC96-6221907D24A2')
	AND fg.item_master_id IN (SELECT item_master_id FROM t_wms_item where category_id = '3778CF96-A8B6-44CC-8B4D-D4CBB55D9111')
) as tmp
LEFT JOIN t_wms_item_bulk_fg as bf on bf.bulk_item_rm_id = tmp.bulk_item_rm_id and bf.fg_item_rm_id = tmp.fg_item_rm_id
GO

-- ===== VIEW: dbo.v_wms_mapping_location_category (modified 2020-03-05 01:50:36)
CREATE view [dbo].[v_wms_mapping_location_category] as

SELECT 
convert(nvarchar(50),tmp.location_id) + '_' + convert(nvarchar(50),tmp.category_id) as key_id
,tmp.location
,tmp.location_id
,tmp.item_category
,tmp.category_id
,cast(case when loc_c.category_location_id  is not null then 1 else 0 end as bit) as is_active

,loc_c.create_by
,loc_c.create_date
,tmp.wh_master_id
,wh.wh_id


FROM
(
	select 
	loc.location
	,loc.location_id
	,loc.wh_master_id
	,cat.item_category
	,cat.category_id
	from t_wms_category as cat,t_wms_location as loc
) as tmp
LEFT JOIN t_wms_location_category as loc_c on loc_c.category_id = tmp.category_id and loc_c.location_id = tmp.location_id
LEFT JOIN t_wms_wh as wh on wh.wh_master_id = tmp.wh_master_id

--ORDER BY tmp.location_id
GO

-- ===== VIEW: dbo.v_wms_mapping_location_customer (modified 2020-03-05 01:50:42)
CREATE view [dbo].[v_wms_mapping_location_customer] as

SELECT 
convert(nvarchar(50),tmp.location_id) + '_' + convert(nvarchar(50),tmp.customer_id) as key_id
,tmp.location
,tmp.location_id
,tmp.customer_code
,tmp.customer_id
,cast(case when loc_c.customer_location_id  is not null then 1 else 0 end as bit) as is_active

,loc_c.create_by
,loc_c.create_date
,tmp.wh_master_id
,wh.wh_id

FROM
(
	select 
	loc.location
	,loc.location_id
	,loc.wh_master_id
	,cus.customer_code
	,cus.customer_id
	from t_wms_customer as cus,t_wms_location as loc
) as tmp
LEFT JOIN t_wms_customer_location as loc_c on loc_c.customer_id = tmp.customer_id and loc_c.location_id = tmp.location_id
LEFT JOIN t_wms_wh as wh on wh.wh_master_id = tmp.wh_master_id

--ORDER BY tmp.location_id
GO

-- ===== VIEW: dbo.v_wms_mapping_location_item (modified 2020-06-15 11:52:38)
CREATE view [dbo].[v_wms_mapping_location_item] as

SELECT 
tmp.[location]+ '_' + tmp.item_number  as key_id
,tmp.item_master_id
,tmp.item_number
,tmp.description
,tmp.location
,tmp.location_id
,cast(case when loc_i.item_location_id is not null then 1 else 0 end as bit) as is_active
,loc_i.create_by
,loc_i.create_date
FROM
(
	select 
	itm.item_master_id
	,itm.item_number
	,itm.description
	,loc.location
	,loc.location_id
	from t_wms_location as loc,t_wms_item as itm
) as tmp
LEFT JOIN t_wms_location_item as loc_i on loc_i.location_id = tmp.location_id and loc_i.item_master_id = tmp.item_master_id
--ORDER BY tmp.item_master_id
GO

-- ===== VIEW: dbo.v_wms_mapping_user_customer (modified 2019-11-28 09:40:34)
CREATE view [dbo].[v_wms_mapping_user_customer] as

SELECT 
tmp.user_id + '_' + tmp.customer_code as key_id
,tmp.user_id
,tmp.customer_code
,tmp.customer_id
,cast(case when cus_u.user_customer_id  is not null then 1 else 0 end as bit) as is_active

,cus_u.create_by
,cus_u.create_date
FROM
(
	select 
	u.user_id
	,cus.customer_code
	,cus.customer_id
	from t_wms_customer as cus,v_wms_user as u
) as tmp
LEFT JOIN t_wms_customer_user as cus_u on cus_u.customer_id = tmp.customer_id and cus_u.user_id = tmp.user_id
--ORDER BY tmp.user_id
GO

-- ===== VIEW: dbo.v_wms_mapping_user_owner (modified 2019-11-28 09:40:34)
CREATE view [dbo].[v_wms_mapping_user_owner] as

SELECT 
tmp.user_id + '_' + tmp.owner_code as key_id
,tmp.user_id
,tmp.owner_code
,tmp.owner_id
,cast(case when own_u.owner_user_id is not null then 1 else 0 end as bit) as is_active
,own_u.create_by
,own_u.create_date
FROM
(
	select 
	u.user_id
	,wh.owner_code
	,wh.owner_id
	from t_wms_owner as wh,v_wms_user as u
) as tmp
LEFT JOIN t_wms_owner_user as own_u on own_u.owner_id = tmp.owner_id and own_u.user_id = tmp.user_id
--ORDER BY tmp.user_id
GO

-- ===== VIEW: dbo.v_wms_mapping_user_warehouse (modified 2019-11-28 09:40:34)
CREATE view [dbo].[v_wms_mapping_user_warehouse] as

SELECT 
tmp.user_id + '_' + tmp.wh_id as key_id
,tmp.user_id
,tmp.wh_id
,tmp.wh_master_id
,wh_u.pick_area_id
,cast(case when wh_u.wh_user_id is not null then 1 else 0 end as bit) as is_active
,pic_a.pick_area
,loc.location
,wh_u.create_by
,wh_u.create_date
FROM
(
	select 
	u.user_id
	,wh.wh_id
	,wh.wh_master_id
	from t_wms_wh as wh,v_wms_user as u
) as tmp
LEFT JOIN t_wms_wh_user as wh_u on wh_u.wh_master_id = tmp.wh_master_id and wh_u.user_id = tmp.user_id
LEFT JOIN t_wms_pick_area as pic_a on pic_a.pick_area_id = wh_u.pick_area_id
LEFT JOIN t_wms_location as loc on loc.location_id = wh_u.intransit_location_id
--ORDER BY tmp.user_id
GO

-- ===== VIEW: dbo.v_wms_mapping_warehouse_item (modified 2019-11-28 09:37:49)
CREATE view [dbo].[v_wms_mapping_warehouse_item] as

SELECT 
tmp.wh_id+ '_' + tmp.item_number  as key_id
,tmp.item_master_id
,tmp.item_number
,tmp.description
,tmp.wh_id
,tmp.wh_master_id
,cast(case when wh_i.wh_item_master_id is not null then 1 else 0 end as bit) as is_active
,wh_i.create_by
,wh_i.create_date
FROM
(
	select 
	itm.item_master_id
	,itm.item_number
	,itm.description
	,wh.wh_id
	,wh.wh_master_id
	from t_wms_wh as wh,t_wms_item as itm
) as tmp
LEFT JOIN t_wms_wh_item as wh_i on wh_i.wh_master_id = tmp.wh_master_id and wh_i.item_master_id = tmp.item_master_id
--ORDER BY tmp.item_master_id
GO

-- ===== VIEW: dbo.v_wms_mapping_warehouse_item_line (modified 2022-10-01 11:40:55)
CREATE view [dbo].[v_wms_mapping_warehouse_item_line] as

SELECT 
Convert(nvarchar(50),tmp.combobox_item_id ) + '_' + Convert(nvarchar(50),tmp.wh_item_master_id ) as key_id
,tmp.group_name
,tmp.combobox_item_id
,tmp.value_member
--,tmp.display_member
,tmp.wh_item_master_id
,tmp.item_master_id
,tmp.wh_master_id
,wh.wh_id
,item.item_number
,cast(case when line.combobox_item_id is not null then 1 else 0 end as bit) as is_active

,line.create_by
,line.create_date
FROM
(
	 select 
	 cb.group_name
	,cb.combobox_item_id
	,cb.value_member
	--,cb.display_member
	,wh_item.wh_item_master_id
	,wh_item.item_master_id
	,wh_item.wh_master_id
	from t_com_combobox_item as cb, t_wms_wh_item wh_item
	where cb.group_name IN ('line_sp1','line_sp2','line_jp_bulk')
	

) as tmp
LEFT JOIN t_wms_wh_item_line as line on line.wh_item_master_id = tmp.wh_item_master_id and line.combobox_item_id = tmp.combobox_item_id
LEFT JOIN t_wms_wh as wh on wh.wh_master_id = tmp.wh_master_id
LEFT JOIN t_wms_item as item on item.item_master_id = tmp.item_master_id
--ORDER BY tmp.location_id
GO

-- ===== VIEW: dbo.v_wms_mapping_warehouse_item_packing_machine (modified 2022-10-18 13:27:22)
CREATE view [dbo].[v_wms_mapping_warehouse_item_packing_machine] as

SELECT 
convert(nvarchar(50),tmp.packing_machine_id) + '_' + convert(nvarchar(50),tmp.wh_item_master_id) as key_id
,tmp.wh_item_master_id
,tmp.item_master_id
,tmp.packing_machine_code
,tmp.packing_machine_id
,cast(case when wh_pm.packing_machine_id  is not null then 1 else 0 end as bit) as is_active

,wh_pm.create_by
,wh_pm.create_date
,tmp.wh_master_id
,wh.wh_id
,itm.item_number

FROM
(
	select 
	wh_item.wh_item_master_id
	,wh_item.item_master_id
	,wh_item.wh_master_id
	,pm.packing_machine_code
	,pm.packing_machine_id
	from t_lims_packing_machine  as pm,t_wms_wh_item as wh_item
) as tmp
LEFT JOIN t_wms_wh_item_packing_machine as wh_pm on wh_pm.wh_item_master_id = tmp.wh_item_master_id and wh_pm.packing_machine_id = tmp.packing_machine_id
LEFT JOIN t_wms_wh as wh on wh.wh_master_id = tmp.wh_master_id
LEFT JOIN t_wms_item as itm on itm.item_master_id = tmp.item_master_id
where itm.category_id = '3778CF96-A8B6-44CC-8B4D-D4CBB55D9111'
GO

-- ===== VIEW: dbo.v_wms_user (modified 2022-04-08 13:11:43)
CREATE VIEW [dbo].[v_wms_user]
AS
SELECT        u.[user_id] ,u.[name], u.first_name, u.last_name,u_app.app_id
FROM            LIMS_NK_Security.dbo.t_com_user as u
INNER JOIN LIMS_NK_Security.dbo.t_com_user_application as u_app on u.[user_id] = u_app.[user_id]
WHERE        (is_active = 'YES')
GO

-- ===== VIEW: dbo.v_wms_user_group (modified 2020-03-20 20:03:34)
CREATE VIEW [dbo].[v_wms_user_group]
AS

select 
u.[user_id]
,u.name
,u.first_name
,u.last_name
,u.is_active
,CASE WHEN ug.name = 'IOS User' THEN 'IOS' 
	  WHEN ug.name = 'IOS' THEn 'OTHER'
	  ELSE ug.name end  as group_name
--,ug.name  as group_name
,app.application_name
from WM3_Security.dbo.t_com_user_application u_app
inner join WM3_Security.dbo.t_com_application app on u_app.app_id = app.app_id
inner join WM3_Security.dbo.t_com_user u on u_app.[user_id] = u.[user_id]
inner join WM3_Security.dbo.t_com_user_group ug on u_app.user_group_id = ug.user_group_id
where u.is_active = 'YES'
GO

