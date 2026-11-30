/* =====================================================================================
   mst.usp_mst_running_next - next document number of a running type (design section 6.8)

   Definition : mst.t_com_config key 'RUNNING.<running_type>' holds the format mask, e.g. 'RC{yyyy}{MM}{dd}{0000}'
                tokens  {yyyy} {yy} {MM} {dd}  date parts of @in_dtAsOf (default GETDATE())
                        {0...0}               the counter, zero padded to the number of zeros (exactly once)
   Period     : derived from the mask - {dd} -> daily (yyyyMMdd), {MM} -> monthly (yyyyMM),
                {yyyy}/{yy} -> yearly (yyyy), no date token -> never reset ('-').
                One row per (running_type, period) in mst.t_com_running, created on first use.
   Concurrency: UPDATE ... WITH (UPDLOCK, HOLDLOCK) ... OUTPUT inside a transaction - no MAX()+1, no race;
                concurrent callers of the same type + period are serialized. Call it inside the business
                transaction so a rollback also returns the number (no gap).
   Errors     : unknown type, bad mask, counter overflow (more numbers than the zeros allow) -> THROW.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE mst.usp_mst_running_next
    @in_vchRunningType varchar(25),
    @in_dtAsOf         datetime = NULL,
    @out_vchNumber     nvarchar(50) OUTPUT,
    @out_intRunning    int = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @mask varchar(50) =
        (SELECT CAST(config_value AS varchar(50)) FROM mst.t_com_config WHERE config_key = 'RUNNING.' + @in_vchRunningType);
    IF @mask IS NULL OR @mask = ''
        THROW 50001, N'usp_mst_running_next: running type is not defined (mst.t_com_config RUNNING.<type>)', 1;

    -- counter token {0...0}: exactly one, zeros only
    DECLARE @start int = CHARINDEX('{0', @mask);
    DECLARE @end int = CASE WHEN @start > 0 THEN CHARINDEX('}', @mask, @start) ELSE 0 END;
    DECLARE @width int = @end - @start - 1;
    IF @start = 0 OR @end = 0 OR @width < 1 OR @width > 9
       OR SUBSTRING(@mask, @start + 1, @width) LIKE '%[^0]%'
       OR CHARINDEX('{0', @mask, @end) > 0
        THROW 50002, N'usp_mst_running_next: format mask needs exactly one counter token {0...0} with 1-9 zeros', 1;

    DECLARE @ymd char(8) = CONVERT(char(8), ISNULL(@in_dtAsOf, GETDATE()), 112);   -- yyyyMMdd, Gregorian
    DECLARE @period varchar(10) =
        CASE WHEN @mask LIKE '%{dd}%' THEN @ymd
             WHEN @mask LIKE '%{MM}%' THEN LEFT(@ymd, 6)
             WHEN @mask LIKE '%{yyyy}%' OR @mask LIKE '%{yy}%' THEN LEFT(@ymd, 4)
             ELSE '-' END;

    DECLARE @n TABLE (last_running int NOT NULL);

    BEGIN TRANSACTION;   -- nested inside the caller's transaction when there is one
        UPDATE r WITH (UPDLOCK, HOLDLOCK)
           SET last_running = last_running + 1
        OUTPUT inserted.last_running INTO @n
          FROM mst.t_com_running r
         WHERE r.running_type = @in_vchRunningType AND r.working_date = @period;

        IF NOT EXISTS (SELECT 1 FROM @n)
            INSERT mst.t_com_running (running_type, working_date, last_running, format_mask)
            OUTPUT inserted.last_running INTO @n
            VALUES (@in_vchRunningType, @period, 1, @mask);

        SET @out_intRunning = (SELECT last_running FROM @n);
        IF @out_intRunning >= POWER(CAST(10 AS bigint), @width)
            THROW 50003, N'usp_mst_running_next: counter overflow for this period - widen the {0...0} token', 1;
    COMMIT TRANSACTION;

    DECLARE @text varchar(50) = @mask;
    SET @text = REPLACE(@text, '{yyyy}', LEFT(@ymd, 4));
    SET @text = REPLACE(@text, '{yy}', SUBSTRING(@ymd, 3, 2));
    SET @text = REPLACE(@text, '{MM}', SUBSTRING(@ymd, 5, 2));
    SET @text = REPLACE(@text, '{dd}', RIGHT(@ymd, 2));
    SET @start = CHARINDEX('{0', @text);
    SET @out_vchNumber = STUFF(@text, @start, @width + 2,
                               RIGHT(REPLICATE('0', @width) + CAST(@out_intRunning AS varchar(10)), @width));
END
GO
