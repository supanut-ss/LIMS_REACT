/* =====================================================================================
   lab.usp_lab_spec_crud - specification versions through the BS-Platform enhanced SP contract (BSDataGrid SP mode)

   Contract (BS-API-Core DynamicCrudService.ExecuteEnhancedStoredProcedureAsync):
     @in_vchOperation SELECT / INSERT / UPDATE / DELETE, @in_intPage, @in_intPageSize, @in_vchUserId,
     @in_vchSortModel (MUI sort model JSON), @in_vchFilterModel (MUI filter model JSON), @Data (row JSON),
     outputs @out_intRowCount, @out_vchMessage, @out_intErrorCode (0 = success).
   Custom parameters: @in_intItemId, @in_vchStageCode, @in_bitCurrentOnly (default 1 = current versions only).

   Versioning (design section 7 / BR-11 - a test keeps the spec version it was created with):
     key        = item_id + test_method_id + stage_code + partner_id (NULL partner = every partner)
     current    = is_active = 1 AND effective_to IS NULL (at most one per key: UX_t_lab_spec_current)
     INSERT     = first version of a key (or a new one after DELETE): version_no = last + 1
     UPDATE     = never changes a version: closes the current one (effective_to = new effective_from, the only column
                  written on the old row besides update_by / update_date) and inserts version_no + 1.
                  No business column changed -> no new version. Key columns cannot change (that is another spec).
     DELETE     = deactivate the current version (is_active = 0, effective_to = today); history stays
   Writes are static SQL so they work through ownership chaining while lims_app has no direct INSERT / UPDATE /
   DELETE on lab.t_lab_spec (security/010_app_role.sql). SELECT builds dynamic SQL only from the column names of
   lab.v_lab_spec (QUOTENAME) and passes every value as a parameter.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE lab.usp_lab_spec_crud
    @in_vchOperation    nvarchar(10)   = N'SELECT',
    @in_intPage         int            = 1,
    @in_intPageSize     int            = 25,
    @in_vchUserId       nvarchar(40)   = NULL,
    @in_vchSortModel    nvarchar(max)  = NULL,
    @in_vchFilterModel  nvarchar(max)  = NULL,
    @in_intItemId       int            = NULL,
    @in_vchStageCode    varchar(10)    = NULL,
    @in_bitCurrentOnly  bit            = 1,
    @Data               nvarchar(max)  = NULL,
    @out_intRowCount    int            = 0  OUTPUT,
    @out_vchMessage     nvarchar(4000) = N'' OUTPUT,
    @out_intErrorCode   int            = 0  OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @out_intRowCount = 0; SET @out_vchMessage = N''; SET @out_intErrorCode = 0;

    DECLARE @tc int = @@TRANCOUNT;      -- the caller's transactions; CATCH undoes only this call's
    DECLARE @op nvarchar(10) = UPPER(LTRIM(RTRIM(ISNULL(@in_vchOperation, N'SELECT'))));
    DECLARE @user nvarchar(40) = ISNULL(NULLIF(@in_vchUserId, N''), N'system');
    DECLARE @today date = CAST(GETDATE() AS date);

    BEGIN TRY
        /* =============================== SELECT =============================== */
        IF @op = N'SELECT'
        BEGIN
            DECLARE @page int = CASE WHEN ISNULL(@in_intPage, 1) < 1 THEN 1 ELSE @in_intPage END;
            DECLARE @size int = CASE WHEN ISNULL(@in_intPageSize, 25) < 1 THEN 25 WHEN @in_intPageSize > 1000 THEN 1000 ELSE @in_intPageSize END;
            DECLARE @cols TABLE (name sysname PRIMARY KEY);
            INSERT @cols SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'lab.v_lab_spec');

            DECLARE @where nvarchar(max) = N' WHERE 1 = 1';
            IF @in_bitCurrentOnly = 1      SET @where += N' AND is_current = 1';
            IF @in_intItemId IS NOT NULL   SET @where += N' AND item_id = @item';
            IF @in_vchStageCode IS NOT NULL SET @where += N' AND stage_code = @stage';

            /* Filter model, normalized to {"items":[{"field","operator","value","values"}],"quickFilterValues":[...]}.
               It arrives in two shapes: MUI camelCase (items / field / value, quickFilterValues array) when called directly,
               and PascalCase from BS-API-Core, which re-serializes its DataGridFilterModel (Items / Field / Value,
               QuickFilterValues or QuickFilter as one string). JSON paths are case-sensitive, so both are read. */
            DECLARE @filter nvarchar(max) = NULL;
            IF ISJSON(@in_vchFilterModel) = 1
            BEGIN
                DECLARE @items nvarchar(max) = (
                    SELECT COALESCE(JSON_VALUE(i.value, '$.field'), JSON_VALUE(i.value, '$.Field')) AS field,
                           COALESCE(JSON_VALUE(i.value, '$.operator'), JSON_VALUE(i.value, '$.Operator')) AS operator,
                           COALESCE(JSON_VALUE(i.value, '$.value'), JSON_VALUE(i.value, '$.Value')) AS value,
                           JSON_QUERY(COALESCE(JSON_QUERY(i.value, '$.value'), JSON_QUERY(i.value, '$.Value'))) AS [values]
                    FROM OPENJSON(COALESCE(JSON_QUERY(@in_vchFilterModel, '$.items'), JSON_QUERY(@in_vchFilterModel, '$.Items'), N'[]')) i
                    ORDER BY CAST(i.[key] AS int)
                    FOR JSON PATH, INCLUDE_NULL_VALUES);
                DECLARE @quick nvarchar(max) = COALESCE(JSON_QUERY(@in_vchFilterModel, '$.quickFilterValues'),
                                                        JSON_QUERY(@in_vchFilterModel, '$.QuickFilterValues'));
                IF @quick IS NULL
                    SET @quick = (SELECT N'[' + STRING_AGG(N'"' + STRING_ESCAPE(w.value, 'json') + N'"', N',') + N']'
                                  FROM STRING_SPLIT(COALESCE(JSON_VALUE(@in_vchFilterModel, '$.QuickFilterValues'),
                                                             JSON_VALUE(@in_vchFilterModel, '$.QuickFilter'),
                                                             JSON_VALUE(@in_vchFilterModel, '$.quickFilter')), N' ') w
                                  WHERE LTRIM(w.value) <> N'');
                SET @filter = CONCAT(N'{"items":', ISNULL(@items, N'[]'), N',"quickFilterValues":', ISNULL(@quick, N'[]'), N'}');
            END

            /* filter items: the column must be a column of the view, the value is read from the JSON parameter */
            IF @filter IS NOT NULL
            BEGIN
                DECLARE @i int, @field sysname, @opr nvarchar(30), @col nvarchar(300), @v nvarchar(200), @esc nvarchar(400);
                DECLARE f CURSOR LOCAL FAST_FORWARD FOR
                    SELECT CAST([key] AS int), JSON_VALUE(value, '$.field'), JSON_VALUE(value, '$.operator')
                    FROM OPENJSON(@filter, '$.items')
                    WHERE JSON_VALUE(value, '$.value') IS NOT NULL OR JSON_QUERY(value, '$.values') IS NOT NULL
                       OR JSON_VALUE(value, '$.operator') IN (N'isEmpty', N'isNotEmpty');   -- MUI sends empty items while typing
                OPEN f; FETCH NEXT FROM f INTO @i, @field, @opr;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    IF EXISTS (SELECT 1 FROM @cols WHERE name = @field)
                    BEGIN
                        SET @col = QUOTENAME(@field);
                        SET @v = N'JSON_VALUE(@filter, ''$.items[' + CAST(@i AS nvarchar(10)) + N'].value'')';
                        SET @esc = N'REPLACE(REPLACE(REPLACE(' + @v + N', ''['', ''[[]''), ''%'', ''[%]''), ''_'', ''[_]'')';
                        SET @where += CASE @opr
                            WHEN N'contains'   THEN N' AND ' + @col + N' LIKE N''%'' + ' + @esc + N' + N''%'''
                            WHEN N'startsWith' THEN N' AND ' + @col + N' LIKE ' + @esc + N' + N''%'''
                            WHEN N'endsWith'   THEN N' AND ' + @col + N' LIKE N''%'' + ' + @esc
                            WHEN N'equals'     THEN N' AND ' + @col + N' = ' + @v
                            WHEN N'is'         THEN N' AND ' + @col + N' = ' + @v
                            WHEN N'='          THEN N' AND ' + @col + N' = ' + @v
                            WHEN N'!='         THEN N' AND ' + @col + N' <> ' + @v
                            WHEN N'not'        THEN N' AND ' + @col + N' <> ' + @v
                            WHEN N'>'          THEN N' AND ' + @col + N' > ' + @v
                            WHEN N'after'      THEN N' AND ' + @col + N' > ' + @v
                            WHEN N'>='         THEN N' AND ' + @col + N' >= ' + @v
                            WHEN N'onOrAfter'  THEN N' AND ' + @col + N' >= ' + @v
                            WHEN N'<'          THEN N' AND ' + @col + N' < ' + @v
                            WHEN N'before'     THEN N' AND ' + @col + N' < ' + @v
                            WHEN N'<='         THEN N' AND ' + @col + N' <= ' + @v
                            WHEN N'onOrBefore' THEN N' AND ' + @col + N' <= ' + @v
                            WHEN N'isEmpty'    THEN N' AND ' + @col + N' IS NULL'
                            WHEN N'isNotEmpty' THEN N' AND ' + @col + N' IS NOT NULL'
                            WHEN N'isAnyOf'    THEN N' AND ' + @col + N' IN (SELECT value FROM OPENJSON(@filter, ''$.items['
                                                    + CAST(@i AS nvarchar(10)) + N'].values''))'
                            ELSE N'' END;
                    END
                    FETCH NEXT FROM f INTO @i, @field, @opr;
                END
                CLOSE f; DEALLOCATE f;

                -- quick filter: every word must match one of the text columns
                DECLARE @q int;
                DECLARE qf CURSOR LOCAL FAST_FORWARD FOR SELECT CAST([key] AS int) FROM OPENJSON(@filter, '$.quickFilterValues');
                OPEN qf; FETCH NEXT FROM qf INTO @q;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    SET @esc = N'N''%'' + REPLACE(REPLACE(REPLACE(JSON_VALUE(@filter, ''$.quickFilterValues[' + CAST(@q AS nvarchar(10))
                             + N']''), ''['', ''[[]''), ''%'', ''[%]''), ''_'', ''[_]'') + N''%''';
                    SET @where += N' AND (item_number LIKE ' + @esc + N' OR item_name LIKE ' + @esc + N' OR method_code LIKE ' + @esc
                                + N' OR test_item_name LIKE ' + @esc + N' OR partner_name LIKE ' + @esc + N')';
                    FETCH NEXT FROM qf INTO @q;
                END
                CLOSE qf; DEALLOCATE qf;
            END

            /* MUI sort model (columns of the view only, each once), then the default order for the columns not sorted yet */
            DECLARE @sort TABLE (seq int IDENTITY PRIMARY KEY, field sysname, dir nvarchar(5));
            INSERT @sort (field, dir)
            SELECT s.field, CASE WHEN s.sort = 'desc' THEN N' DESC' ELSE N' ASC' END
            FROM (SELECT COALESCE(x.field, x.field_p) AS field, LOWER(COALESCE(x.sort, x.sort_p)) AS sort, CAST(j.[key] AS int) AS k
                  FROM OPENJSON(CASE WHEN ISJSON(@in_vchSortModel) = 1 THEN @in_vchSortModel ELSE N'[]' END) j
                  CROSS APPLY OPENJSON(j.value) WITH (field sysname '$.field', sort varchar(4) '$.sort',      -- MUI
                                                      field_p sysname '$.Field', sort_p varchar(4) '$.Sort') x  -- BS-API-Core
                 ) s
            WHERE EXISTS (SELECT 1 FROM @cols c WHERE c.name = s.field)
            ORDER BY s.k;
            INSERT @sort (field, dir)
            SELECT d.field, d.dir
            FROM (VALUES (1, N'item_number', N' ASC'), (2, N'stage_code', N' ASC'), (3, N'sequence_no', N' ASC'), (4, N'method_code', N' ASC'),
                         (5, N'version_no', N' DESC'), (6, N'spec_id', N' ASC')) d (n, field, dir)
            WHERE NOT EXISTS (SELECT 1 FROM @sort s WHERE s.field = d.field)
            ORDER BY d.n;
            DELETE s FROM @sort s WHERE EXISTS (SELECT 1 FROM @sort x WHERE x.field = s.field AND x.seq < s.seq);
            DECLARE @order nvarchar(max) = (SELECT STRING_AGG(QUOTENAME(field) + dir, N', ') WITHIN GROUP (ORDER BY seq) FROM @sort);

            DECLARE @sql nvarchar(max) = N'SELECT @n = COUNT(*) FROM lab.v_lab_spec' + @where;
            DECLARE @params nvarchar(200) = N'@item int, @stage varchar(10), @filter nvarchar(max), @n int OUTPUT';
            EXEC sys.sp_executesql @sql, @params, @item = @in_intItemId, @stage = @in_vchStageCode,
                                   @filter = @filter, @n = @out_intRowCount OUTPUT;

            SET @sql = N'SELECT spec_id, item_id, item_number, item_name, item_type, test_method_id, method_code, test_item_name,
       analysis_group, result_type, stage_code, partner_id, partner_code, partner_name, version_no, prefix_limit,
       limit_min, limit_max, limit_text, uom_id, uom_code, frequency_code, sampling_type, auto_result_text, test_days,
       coa_display, coa_sequence, coa_limit_text, test_report_active, sequence_no, effective_from, effective_to,
       is_active, is_current, remark, create_by, create_date, update_by, update_date
FROM lab.v_lab_spec' + @where + N'
ORDER BY ' + @order + N'
OFFSET @skip ROWS FETCH NEXT @take ROWS ONLY;';
            DECLARE @skip int = (@page - 1) * @size;
            EXEC sys.sp_executesql @sql, N'@item int, @stage varchar(10), @filter nvarchar(max), @skip int, @take int',
                                   @item = @in_intItemId, @stage = @in_vchStageCode, @filter = @filter,
                                   @skip = @skip, @take = @size;
            SET @out_vchMessage = N'OK';
            RETURN;
        END

        IF @op NOT IN (N'INSERT', N'UPDATE', N'DELETE')
        BEGIN
            SET @out_intErrorCode = 50100; SET @out_vchMessage = CONCAT(N'Unknown operation ', @op); RETURN;
        END
        IF ISJSON(@Data) <> 1
        BEGIN
            SET @out_intErrorCode = 50101; SET @out_vchMessage = N'@Data must be the row as JSON'; RETURN;
        END

        /* ---- the row as sent; @sent = keys present in the JSON (absent key = keep the old value on UPDATE) */
        DECLARE @sent TABLE (k sysname PRIMARY KEY);
        INSERT @sent SELECT DISTINCT [key] FROM OPENJSON(@Data);
        DECLARE @r TABLE (spec_id int, item_id int, test_method_id int, stage_code varchar(10), partner_id int,
                          prefix_limit varchar(20), limit_min decimal(18,6), limit_max decimal(18,6), limit_text nvarchar(100),
                          uom_id smallint, frequency_code varchar(20), sampling_type varchar(30), auto_result_text nvarchar(100),
                          test_days smallint, coa_display bit, coa_sequence smallint, coa_limit_text nvarchar(100),
                          test_report_active bit, sequence_no smallint, effective_from date, remark nvarchar(500));
        INSERT @r
        SELECT spec_id, item_id, test_method_id, stage_code, partner_id, NULLIF(prefix_limit, ''), limit_min, limit_max,
               NULLIF(limit_text, N''), uom_id, NULLIF(frequency_code, ''), NULLIF(sampling_type, ''), NULLIF(auto_result_text, N''),
               test_days, coa_display, coa_sequence, NULLIF(coa_limit_text, N''), test_report_active, sequence_no,
               TRY_CONVERT(date, LEFT(effective_from, 10)), NULLIF(remark, N'')
        FROM OPENJSON(@Data) WITH (
            spec_id int, item_id int, test_method_id int, stage_code varchar(10), partner_id int, prefix_limit varchar(20),
            limit_min decimal(18,6), limit_max decimal(18,6), limit_text nvarchar(100), uom_id smallint,
            frequency_code varchar(20), sampling_type varchar(30), auto_result_text nvarchar(100), test_days smallint,
            coa_display bit, coa_sequence smallint, coa_limit_text nvarchar(100), test_report_active bit, sequence_no smallint,
            effective_from nvarchar(40), remark nvarchar(500));

        DECLARE @spec_id int = (SELECT spec_id FROM @r);
        DECLARE @new_id int;

        /* =============================== DELETE =============================== */
        IF @op = N'DELETE'
        BEGIN
            UPDATE lab.t_lab_spec WITH (UPDLOCK)
               SET is_active = 0,
                   effective_to = CASE WHEN effective_from > @today THEN effective_from ELSE @today END,
                   update_by = @user, update_date = GETDATE()
             WHERE spec_id = @spec_id AND is_active = 1 AND effective_to IS NULL;
            IF @@ROWCOUNT = 0
            BEGIN
                SET @out_intErrorCode = 50110; SET @out_vchMessage = N'Only the current version of a spec can be deleted'; RETURN;
            END
            SET @out_intRowCount = 1; SET @out_vchMessage = N'Spec deactivated';
            RETURN;
        END

        /* ---- the new version: INSERT = values sent; UPDATE = values sent over the current version */
        DECLARE @old TABLE (spec_id int, item_id int, test_method_id int, stage_code varchar(10), partner_id int, version_no smallint,
                            prefix_limit varchar(20), limit_min decimal(18,6), limit_max decimal(18,6), limit_text nvarchar(100),
                            uom_id smallint, frequency_code varchar(20), sampling_type varchar(30), auto_result_text nvarchar(100),
                            test_days smallint, coa_display bit, coa_sequence smallint, coa_limit_text nvarchar(100),
                            test_report_active bit, sequence_no smallint, effective_from date, remark nvarchar(500));
        IF @op = N'UPDATE'
        BEGIN
            INSERT @old
            SELECT spec_id, item_id, test_method_id, stage_code, partner_id, version_no, prefix_limit, limit_min, limit_max, limit_text,
                   uom_id, frequency_code, sampling_type, auto_result_text, test_days, coa_display, coa_sequence, coa_limit_text,
                   test_report_active, sequence_no, effective_from, remark
            FROM lab.t_lab_spec WHERE spec_id = @spec_id AND is_active = 1 AND effective_to IS NULL;
            IF NOT EXISTS (SELECT 1 FROM @old)
            BEGIN
                SET @out_intErrorCode = 50120; SET @out_vchMessage = N'Only the current version of a spec can be changed'; RETURN;
            END
            IF EXISTS (SELECT 1 FROM @old o CROSS JOIN @r r
                       WHERE (EXISTS (SELECT 1 FROM @sent WHERE k = 'item_id') AND r.item_id <> o.item_id)
                          OR (EXISTS (SELECT 1 FROM @sent WHERE k = 'test_method_id') AND r.test_method_id <> o.test_method_id)
                          OR (EXISTS (SELECT 1 FROM @sent WHERE k = 'stage_code') AND r.stage_code <> o.stage_code)
                          OR (EXISTS (SELECT 1 FROM @sent WHERE k = 'partner_id')
                              AND ISNULL(r.partner_id, -1) <> ISNULL(o.partner_id, -1)))
            BEGIN
                SET @out_intErrorCode = 50121; SET @out_vchMessage = N'Item, method, stage and partner identify a spec and cannot be changed - create a new spec'; RETURN;
            END
            -- keep the old value for every column that was not sent
            UPDATE r SET
                item_id = o.item_id, test_method_id = o.test_method_id, stage_code = o.stage_code, partner_id = o.partner_id,
                prefix_limit     = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'prefix_limit'),     r.prefix_limit,     o.prefix_limit),
                limit_min        = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'limit_min'),        r.limit_min,        o.limit_min),
                limit_max        = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'limit_max'),        r.limit_max,        o.limit_max),
                limit_text       = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'limit_text'),       r.limit_text,       o.limit_text),
                uom_id           = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'uom_id'),           r.uom_id,           o.uom_id),
                frequency_code   = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'frequency_code'),   r.frequency_code,   o.frequency_code),
                sampling_type    = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'sampling_type'),    r.sampling_type,    o.sampling_type),
                auto_result_text = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'auto_result_text'), r.auto_result_text, o.auto_result_text),
                test_days        = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'test_days'),        r.test_days,        o.test_days),
                coa_display      = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'coa_display'),      r.coa_display,      o.coa_display),
                coa_sequence     = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'coa_sequence'),     r.coa_sequence,     o.coa_sequence),
                coa_limit_text   = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'coa_limit_text'),   r.coa_limit_text,   o.coa_limit_text),
                test_report_active = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'test_report_active'), r.test_report_active, o.test_report_active),
                sequence_no      = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'sequence_no'),      r.sequence_no,      o.sequence_no),
                remark           = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'remark'),           r.remark,           o.remark),
                -- a new version starts today unless a later date is given; the old effective_from never carries over
                effective_from   = IIF(EXISTS (SELECT 1 FROM @sent WHERE k = 'effective_from') AND r.effective_from > o.effective_from,
                                       r.effective_from, IIF(@today > o.effective_from, @today, o.effective_from))
            FROM @r r CROSS JOIN @old o;

            IF NOT EXISTS (SELECT 1 FROM @old o CROSS JOIN @r r
                           WHERE EXISTS (SELECT o.prefix_limit, o.limit_min, o.limit_max, o.limit_text, o.uom_id, o.frequency_code,
                                                o.sampling_type, o.auto_result_text, o.test_days, o.coa_display, o.coa_sequence,
                                                o.coa_limit_text, o.test_report_active, o.sequence_no, o.remark
                                         EXCEPT
                                         SELECT r.prefix_limit, r.limit_min, r.limit_max, r.limit_text, r.uom_id, r.frequency_code,
                                                r.sampling_type, r.auto_result_text, r.test_days, r.coa_display, r.coa_sequence,
                                                r.coa_limit_text, r.test_report_active, r.sequence_no, r.remark))
            BEGIN
                SET @out_intRowCount = 0; SET @out_vchMessage = N'No change - no new version';
                SELECT spec_id, item_id, test_method_id, stage_code, partner_id, version_no, effective_from, is_current
                FROM lab.v_lab_spec WHERE spec_id = @spec_id;
                RETURN;
            END
        END
        ELSE   -- INSERT
            UPDATE @r SET effective_from = ISNULL(effective_from, @today),
                          test_days = ISNULL(test_days, 0), coa_display = ISNULL(coa_display, 0),
                          test_report_active = ISNULL(test_report_active, 1);

        /* ---- validation of the new version */
        DECLARE @err int = NULL, @msg nvarchar(400) = NULL;
        SELECT TOP (1) @err = e.code, @msg = e.msg
        FROM @r r
        CROSS APPLY (VALUES
            (50130, N'item_id, test_method_id and stage_code are required',
                    IIF(r.item_id IS NULL OR r.test_method_id IS NULL OR r.stage_code IS NULL, 1, 0)),
            (50131, N'Item does not exist',            IIF(NOT EXISTS (SELECT 1 FROM mst.t_mst_item WHERE item_id = r.item_id), 1, 0)),
            (50132, N'Test method does not exist or is inactive',
                    IIF(NOT EXISTS (SELECT 1 FROM lab.t_lab_test_method WHERE test_method_id = r.test_method_id AND is_active = 1), 1, 0)),
            (50133, N'Partner does not exist',
                    IIF(r.partner_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM mst.t_mst_partner WHERE partner_id = r.partner_id), 1, 0)),
            (50134, N'Frequency does not exist',
                    IIF(r.frequency_code IS NOT NULL AND NOT EXISTS (SELECT 1 FROM lab.t_lab_frequency_rule WHERE frequency_code = r.frequency_code), 1, 0)),
            (50135, N'This frequency is for Bulk / FG only',
                    IIF(EXISTS (SELECT 1 FROM lab.t_lab_frequency_rule fr WHERE fr.frequency_code = r.frequency_code AND fr.applies_to = 'PRODUCTION')
                        AND r.stage_code NOT IN ('BULK', 'FG', 'PC_BULK', 'PC_FG'), 1, 0)),
            (50136, N'limit_min must not be greater than limit_max',
                    IIF(r.limit_min > r.limit_max, 1, 0)),
            (50137, N'Prefix limit needs its limit: <, <= -> limit_max; >, >= -> limit_min; BETWEEN -> both; TEXT -> limit_text',
                    IIF((r.prefix_limit IN ('<', '<=') AND r.limit_max IS NULL) OR (r.prefix_limit IN ('>', '>=') AND r.limit_min IS NULL)
                        OR (r.prefix_limit = 'BETWEEN' AND (r.limit_min IS NULL OR r.limit_max IS NULL))
                        OR (r.prefix_limit = 'TEXT' AND r.limit_text IS NULL), 1, 0)),
            (50138, N'Unit does not exist',
                    IIF(r.uom_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM mst.t_mst_uom WHERE uom_id = r.uom_id), 1, 0))
        ) e (code, msg, failed)
        WHERE e.failed = 1
        ORDER BY e.code;
        IF @err IS NOT NULL
        BEGIN
            SET @out_intErrorCode = @err; SET @out_vchMessage = @msg; RETURN;
        END

        /* ---- write: close the current version (UPDATE) and insert the next one, in one transaction.
                A savepoint undoes only this call's work on a business refusal, also inside a caller's transaction. */
        BEGIN TRANSACTION;
        SAVE TRANSACTION spec_crud;
        DECLARE @item int, @method int, @stage varchar(10), @partner int, @from date, @version smallint;
        SELECT @item = item_id, @method = test_method_id, @stage = stage_code, @partner = partner_id, @from = effective_from FROM @r;

        IF @op = N'UPDATE'
        BEGIN
            UPDATE lab.t_lab_spec WITH (UPDLOCK)
               SET effective_to = @from, update_by = @user, update_date = GETDATE()
             WHERE spec_id = @spec_id AND is_active = 1 AND effective_to IS NULL;
            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION spec_crud; COMMIT TRANSACTION;
                SET @out_intErrorCode = 50122; SET @out_vchMessage = N'The spec was changed by someone else - reload'; RETURN;
            END
        END
        ELSE IF EXISTS (SELECT 1 FROM lab.t_lab_spec WITH (UPDLOCK, HOLDLOCK)
                        WHERE item_id = @item AND test_method_id = @method AND stage_code = @stage
                          AND (partner_id = @partner OR (partner_id IS NULL AND @partner IS NULL))
                          AND is_active = 1 AND effective_to IS NULL)
        BEGIN
            ROLLBACK TRANSACTION spec_crud; COMMIT TRANSACTION;
            SET @out_intErrorCode = 50139; SET @out_vchMessage = N'A current spec exists for this item, method, stage and partner - change it instead'; RETURN;
        END

        SET @version = 1 + ISNULL((SELECT MAX(version_no) FROM lab.t_lab_spec
                                   WHERE item_id = @item AND test_method_id = @method AND stage_code = @stage
                                     AND (partner_id = @partner OR (partner_id IS NULL AND @partner IS NULL))), 0);
        INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, partner_id, version_no, prefix_limit, limit_min, limit_max,
                               limit_text, uom_id, frequency_code, sampling_type, auto_result_text, test_days, coa_display,
                               coa_sequence, coa_limit_text, test_report_active, sequence_no, effective_from, effective_to,
                               is_active, remark, create_by)
        SELECT item_id, test_method_id, stage_code, partner_id, @version, prefix_limit, limit_min, limit_max,
               limit_text, uom_id, frequency_code, sampling_type, auto_result_text, test_days, coa_display,
               coa_sequence, coa_limit_text, test_report_active, sequence_no, effective_from, NULL,
               1, remark, @user
        FROM @r;
        SET @new_id = SCOPE_IDENTITY();
        COMMIT TRANSACTION;

        SET @out_intRowCount = 1;
        SET @out_vchMessage = CONCAT(N'Spec version ', @version, IIF(@op = N'UPDATE', N' created, previous version closed', N' created'));
        SELECT spec_id, item_id, test_method_id, stage_code, partner_id, version_no, effective_from, is_current
        FROM lab.v_lab_spec WHERE spec_id = @new_id;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() = -1 OR @@TRANCOUNT > @tc ROLLBACK TRANSACTION;   -- doomed, or opened by this call
        SET @out_intErrorCode = ERROR_NUMBER();
        SET @out_vchMessage = ERROR_MESSAGE();
    END CATCH
END
GO
