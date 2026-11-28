/* =====================================================================================
   tests/mst/020_running_number.sql - mst.usp_mst_running_next (single session)
   format tokens, period reset per mask, increment, rollback returns the number, error cases.
   Concurrency is covered by 021_running_concurrency.ps1. Leaves no data (every block is rolled back).
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @n nvarchar(50), @r int, @err int;

/* ---- formats and periods */
BEGIN TRANSACTION;
INSERT mst.t_com_config (config_key, config_value, create_by) VALUES
    ('RUNNING.ZT_DAY',   N'D{yyyy}{MM}{dd}-{0000}', N'test'),
    ('RUNNING.ZT_MONTH', N'M{yy}{MM}{000}',         N'test'),
    ('RUNNING.ZT_YEAR',  N'Y{yyyy}/{00000}',        N'test'),
    ('RUNNING.ZT_NONE',  N'N{000000}',              N'test'),
    ('RUNNING.ZT_SMALL', N'S{0}',                   N'test');

EXEC mst.usp_mst_running_next 'ZT_DAY', '2026-11-28T10:00:00', @n OUTPUT, @r OUTPUT;
IF @n <> N'D20261128-0001' OR @r <> 1 INSERT @fail (msg) VALUES (CONCAT(N'day #1: ', @n, N' / ', @r));
EXEC mst.usp_mst_running_next 'ZT_DAY', '2026-11-28T23:59:00', @n OUTPUT, @r OUTPUT;
IF @n <> N'D20261128-0002' INSERT @fail (msg) VALUES (CONCAT(N'day #2 same day: ', @n));
EXEC mst.usp_mst_running_next 'ZT_DAY', '2026-11-29T00:00:00', @n OUTPUT, @r OUTPUT;
IF @n <> N'D20261129-0001' INSERT @fail (msg) VALUES (CONCAT(N'day reset next day: ', @n));
EXEC mst.usp_mst_running_next 'ZT_DAY', '2026-11-28T12:00:00', @n OUTPUT, @r OUTPUT;   -- back-dated call continues its own day
IF @n <> N'D20261128-0003' INSERT @fail (msg) VALUES (CONCAT(N'day #3 back-dated: ', @n));

EXEC mst.usp_mst_running_next 'ZT_MONTH', '2026-11-01', @n OUTPUT;
EXEC mst.usp_mst_running_next 'ZT_MONTH', '2026-11-30', @n OUTPUT;
IF @n <> N'M2611002' INSERT @fail (msg) VALUES (CONCAT(N'month #2: ', @n));
EXEC mst.usp_mst_running_next 'ZT_MONTH', '2026-12-01', @n OUTPUT;
IF @n <> N'M2612001' INSERT @fail (msg) VALUES (CONCAT(N'month reset: ', @n));

EXEC mst.usp_mst_running_next 'ZT_YEAR', '2026-01-01', @n OUTPUT;
EXEC mst.usp_mst_running_next 'ZT_YEAR', '2026-12-31', @n OUTPUT;
IF @n <> N'Y2026/00002' INSERT @fail (msg) VALUES (CONCAT(N'year #2: ', @n));
EXEC mst.usp_mst_running_next 'ZT_YEAR', '2027-01-01', @n OUTPUT;
IF @n <> N'Y2027/00001' INSERT @fail (msg) VALUES (CONCAT(N'year reset: ', @n));

EXEC mst.usp_mst_running_next 'ZT_NONE', '2026-01-01', @n OUTPUT;
EXEC mst.usp_mst_running_next 'ZT_NONE', '2031-06-15', @n OUTPUT;
IF @n <> N'N000002' INSERT @fail (msg) VALUES (CONCAT(N'no reset: ', @n));

IF NOT EXISTS (SELECT 1 FROM mst.t_com_running WHERE running_type = 'ZT_DAY' AND working_date = '20261128' AND last_running = 3 AND format_mask = 'D{yyyy}{MM}{dd}-{0000}')
    INSERT @fail (msg) VALUES (N'counter row ZT_DAY/20261128 not 3 or mask not stored');
IF NOT EXISTS (SELECT 1 FROM mst.t_com_running WHERE running_type = 'ZT_MONTH' AND working_date = '202611')
   OR NOT EXISTS (SELECT 1 FROM mst.t_com_running WHERE running_type = 'ZT_YEAR' AND working_date = '2026')
   OR NOT EXISTS (SELECT 1 FROM mst.t_com_running WHERE running_type = 'ZT_NONE' AND working_date = '-')
    INSERT @fail (msg) VALUES (N'period keys are not yyyyMM / yyyy / -');

/* ---- a rolled-back business transaction returns its number (no gap) */
SAVE TRANSACTION before_business;
EXEC mst.usp_mst_running_next 'ZT_NONE', NULL, @n OUTPUT;            -- N000003, then undone
ROLLBACK TRANSACTION before_business;
EXEC mst.usp_mst_running_next 'ZT_NONE', NULL, @n OUTPUT;
IF @n <> N'N000003' INSERT @fail (msg) VALUES (CONCAT(N'rollback must return the number, got ', @n));

/* ---- the last number that fits, then overflow is refused */
EXEC mst.usp_mst_running_next 'ZT_SMALL', NULL, @n OUTPUT;
UPDATE mst.t_com_running SET last_running = 8 WHERE running_type = 'ZT_SMALL';
EXEC mst.usp_mst_running_next 'ZT_SMALL', NULL, @n OUTPUT;
IF @n <> N'S9' INSERT @fail (msg) VALUES (CONCAT(N'last number that fits: ', @n));
ROLLBACK TRANSACTION;

/* ---- error cases: each in its own transaction (the error dooms it under XACT_ABORT) */
DECLARE @case TABLE (case_no int PRIMARY KEY, running_type varchar(25), mask nvarchar(50) NULL, preset int NULL, expected int);
INSERT @case VALUES
    (1, 'ZT_UNKNOWN', NULL,              NULL, 50001),   -- not defined
    (2, 'ZT_BAD1',    N'X{yyyy}{MM}',    NULL, 50002),   -- no counter token
    (3, 'ZT_BAD2',    N'X{0}{00}',       NULL, 50002),   -- two counter tokens
    (4, 'ZT_BAD3',    N'X{0a0}',         NULL, 50002),   -- not zeros only
    (5, 'ZT_OVER',    N'O{00}',          99,   50003);   -- 99 used, 100 does not fit

DECLARE @case_no int, @type varchar(25), @mask nvarchar(50), @preset int, @expected int;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT case_no, running_type, mask, preset, expected FROM @case ORDER BY case_no;
OPEN c; FETCH NEXT FROM c INTO @case_no, @type, @mask, @preset, @expected;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @err = NULL;
    BEGIN TRANSACTION;
    IF @mask IS NOT NULL
        INSERT mst.t_com_config (config_key, config_value, create_by) VALUES ('RUNNING.' + @type, @mask, N'test');
    IF @preset IS NOT NULL
        INSERT mst.t_com_running (running_type, working_date, last_running, format_mask) VALUES (@type, '-', @preset, @mask);
    BEGIN TRY
        EXEC mst.usp_mst_running_next @type, NULL, @n OUTPUT;
    END TRY
    BEGIN CATCH
        SET @err = ERROR_NUMBER();
    END CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF ISNULL(@err, 0) <> @expected
        INSERT @fail (msg) VALUES (CONCAT(N'error case ', @case_no, N' (', @type, N'): expected ', @expected, N', got ', ISNULL(@err, 0)));
    FETCH NEXT FROM c INTO @case_no, @type, @mask, @preset, @expected;
END
CLOSE c; DEALLOCATE c;

IF EXISTS (SELECT 1 FROM mst.t_com_running WHERE running_type LIKE 'ZT[_]%')
    INSERT @fail (msg) VALUES (N'test rows left behind in mst.t_com_running');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'mst/020_running_number: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS mst/020_running_number';
