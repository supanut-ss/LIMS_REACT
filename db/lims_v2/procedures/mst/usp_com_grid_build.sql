/* =====================================================================================
   mst.usp_com_grid_build - safe WHERE / ORDER BY fragments from a BSDataGrid filter and sort model,
   shared by the enhanced SPs (lab.usp_lab_spec_crud, lab.usp_lab_queue_get ...).

   - Filter model shapes: MUI camelCase (items / field / operator / value, quickFilterValues array) and the PascalCase
     shape BS-API-Core forwards (Items / Field / Value, QuickFilterValues or QuickFilter as one string). It is
     normalized to {"items":[{"field","operator","value","values"}],"quickFilterValues":[...]} (@out_vchFilter).
   - Column names are accepted only when they are columns of @in_vchObject (QUOTENAME); values are never put into the
     SQL text: the fragments read them with JSON_VALUE(@filter, ...) - the caller passes @out_vchFilter as @filter.
   - Items without a value (MUI sends them while the user types) are ignored, except isEmpty / isNotEmpty.
   - Items on a column the object does not have are ignored (the grid's columns are the object's columns; anything else
     is a hand-made request). An operator not listed below is refused (THROW 50203): the grid offers it in its menu, and
     ignoring it would show the user unfiltered rows under an active filter.
   - @in_vchDefaultOrder (written by the calling SP, trusted) is appended for the columns the sort model did not sort.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE mst.usp_com_grid_build
    @in_vchObject        nvarchar(300),
    @in_vchFilterModel   nvarchar(max)  = NULL,
    @in_vchSortModel     nvarchar(max)  = NULL,
    @in_vchDefaultOrder  nvarchar(1000),
    @in_vchQuickColumns  nvarchar(1000) = NULL,
    @out_vchWhere        nvarchar(max)  OUTPUT,
    @out_vchOrder        nvarchar(max)  OUTPUT,
    @out_vchFilter       nvarchar(max)  OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @out_vchWhere = N''; SET @out_vchOrder = N''; SET @out_vchFilter = NULL;

    DECLARE @cols TABLE (name sysname PRIMARY KEY);
    INSERT @cols SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(@in_vchObject);
    IF NOT EXISTS (SELECT 1 FROM @cols)
        THROW 50201, N'usp_com_grid_build: unknown object', 1;

    /* ---- normalize the filter model */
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
        SET @out_vchFilter = CONCAT(N'{"items":', ISNULL(@items, N'[]'), N',"quickFilterValues":', ISNULL(@quick, N'[]'), N'}');
    END

    /* ---- filter items */
    IF @out_vchFilter IS NOT NULL
    BEGIN
        DECLARE @i int, @field sysname, @opr nvarchar(30), @col nvarchar(300), @v nvarchar(200), @esc nvarchar(400), @msg nvarchar(400);
        DECLARE f CURSOR LOCAL FAST_FORWARD FOR
            SELECT CAST([key] AS int), JSON_VALUE(value, '$.field'), JSON_VALUE(value, '$.operator')
            FROM OPENJSON(@out_vchFilter, '$.items')
            WHERE JSON_VALUE(value, '$.value') IS NOT NULL OR JSON_QUERY(value, '$.values') IS NOT NULL
               OR JSON_VALUE(value, '$.operator') IN (N'isEmpty', N'isNotEmpty');
        OPEN f; FETCH NEXT FROM f INTO @i, @field, @opr;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF EXISTS (SELECT 1 FROM @cols WHERE name = @field)
            BEGIN
                SET @col = QUOTENAME(@field);
                SET @v = N'JSON_VALUE(@filter, ''$.items[' + CAST(@i AS nvarchar(10)) + N'].value'')';
                SET @esc = N'REPLACE(REPLACE(REPLACE(' + @v + N', ''['', ''[[]''), ''%'', ''[%]''), ''_'', ''[_]'')';
                SET @out_vchWhere += CASE @opr
                    WHEN N'contains'   THEN N' AND ' + @col + N' LIKE N''%'' + ' + @esc + N' + N''%'''
                    WHEN N'doesNotContain' THEN N' AND (' + @col + N' IS NULL OR ' + @col + N' NOT LIKE N''%'' + ' + @esc + N' + N''%'')'
                    WHEN N'startsWith' THEN N' AND ' + @col + N' LIKE ' + @esc + N' + N''%'''
                    WHEN N'endsWith'   THEN N' AND ' + @col + N' LIKE N''%'' + ' + @esc
                    WHEN N'equals'     THEN N' AND ' + @col + N' = ' + @v
                    WHEN N'doesNotEqual' THEN N' AND (' + @col + N' IS NULL OR ' + @col + N' <> ' + @v + N')'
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
                    END;
                IF @out_vchWhere IS NULL
                BEGIN
                    SET @msg = CONCAT(N'usp_com_grid_build: unsupported filter operator ', @opr, N' on ', @field);
                    THROW 50203, @msg, 1;
                END
            END
            FETCH NEXT FROM f INTO @i, @field, @opr;
        END
        CLOSE f; DEALLOCATE f;

        -- quick filter: every word must match one of the quick columns
        DECLARE @qcols TABLE (seq int IDENTITY, name sysname);
        INSERT @qcols (name)
        SELECT LTRIM(RTRIM(s.value)) FROM STRING_SPLIT(ISNULL(@in_vchQuickColumns, N''), N',') s
        WHERE EXISTS (SELECT 1 FROM @cols c WHERE c.name = LTRIM(RTRIM(s.value)));
        IF EXISTS (SELECT 1 FROM @qcols)
        BEGIN
            DECLARE @q int;
            DECLARE qf CURSOR LOCAL FAST_FORWARD FOR SELECT CAST([key] AS int) FROM OPENJSON(@out_vchFilter, '$.quickFilterValues');
            OPEN qf; FETCH NEXT FROM qf INTO @q;
            WHILE @@FETCH_STATUS = 0
            BEGIN
                SET @esc = N'N''%'' + REPLACE(REPLACE(REPLACE(JSON_VALUE(@filter, ''$.quickFilterValues[' + CAST(@q AS nvarchar(10))
                         + N']''), ''['', ''[[]''), ''%'', ''[%]''), ''_'', ''[_]'') + N''%''';
                SET @out_vchWhere += N' AND (' + (SELECT STRING_AGG(QUOTENAME(name) + N' LIKE ' + @esc, N' OR ') WITHIN GROUP (ORDER BY seq)
                                                  FROM @qcols) + N')';
                FETCH NEXT FROM qf INTO @q;
            END
            CLOSE qf; DEALLOCATE qf;
        END
    END

    /* ---- sort model (columns of the object only, each once) + default order for the rest */
    DECLARE @sort TABLE (seq int IDENTITY PRIMARY KEY, field sysname, dir nvarchar(5));
    INSERT @sort (field, dir)
    SELECT s.field, CASE WHEN s.sort = 'desc' THEN N' DESC' ELSE N' ASC' END
    FROM (SELECT COALESCE(x.field, x.field_p) AS field, LOWER(COALESCE(x.sort, x.sort_p)) AS sort, CAST(j.[key] AS int) AS k
          FROM OPENJSON(CASE WHEN ISJSON(@in_vchSortModel) = 1 THEN @in_vchSortModel ELSE N'[]' END) j
          CROSS APPLY OPENJSON(j.value) WITH (field sysname '$.field', sort varchar(4) '$.sort',
                                              field_p sysname '$.Field', sort_p varchar(4) '$.Sort') x) s
    WHERE EXISTS (SELECT 1 FROM @cols c WHERE c.name = s.field)
    ORDER BY s.k;
    INSERT @sort (field, dir)
    SELECT d.field, d.dir
    FROM (SELECT ordinal = CAST(p.[key] AS int),          -- OPENJSON keeps the order (STRING_SPLIT does not on 2019)
                 field = LEFT(LTRIM(p.value), CHARINDEX(N' ', LTRIM(p.value) + N' ') - 1),
                 dir = CASE WHEN RTRIM(p.value) LIKE N'% DESC' THEN N' DESC' ELSE N' ASC' END
          FROM OPENJSON(N'["' + REPLACE(STRING_ESCAPE(@in_vchDefaultOrder, 'json'), N',', N'","') + N'"]') p) d
    WHERE EXISTS (SELECT 1 FROM @cols c WHERE c.name = d.field)
    ORDER BY d.ordinal;
    DELETE s FROM @sort s WHERE EXISTS (SELECT 1 FROM @sort x WHERE x.field = s.field AND x.seq < s.seq);
    SET @out_vchOrder = (SELECT STRING_AGG(QUOTENAME(field) + dir, N', ') WITHIN GROUP (ORDER BY seq) FROM @sort);
END
GO
