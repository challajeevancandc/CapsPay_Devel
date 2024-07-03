BEGIN
    DECLARE @i INT = 1, @c INT;
    DECLARE @sql NVARCHAR(MAX);

    DROP TABLE IF EXISTS #tmp;

    CREATE TABLE #tmp
    (
        id INT IDENTITY (1,1),
        objname VARCHAR(5000)
    );
	   INSERT INTO #tmp (objname)
    SELECT DISTINCT
        CONCAT(SCHEMA_NAME(o.schema_id), '.', OBJECT_NAME(st.objectid)) AS objname
    FROM sys.sysprocesses qs
    CROSS APPLY sys.dm_exec_sql_text(sql_handle) st
    JOIN sys.objects o ON st.objectid = o.[object_id] AND o.type = 'p'
    WHERE DATEDIFF(SECOND, (SELECT start_time FROM sys.dm_exec_requests WHERE spid = session_id), GETDATE()) >= 10
        AND OBJECT_NAME(st.objectid) IS NOT NULL
        AND DB_NAME(st.dbid) LIKE 'caps_pay_payroll%';

SELECT @c = COUNT(*) FROM #tmp;
   WHILE (@i <= @c)
    BEGIN
        -- Construct dynamic SQL for recompilation
        SET @sql = (SELECT CONCAT('EXEC sp_recompile ', '''', objname, '''') FROM #tmp WHERE id = @i);
        
        INSERT INTO ADMINDB.dbo.Recompile_SP (objname) 
        SELECT objname FROM #tmp WHERE id = @i;
        
        EXEC sp_executesql @sql;
		PRINT @sql
        SET @i = @i + 1;
    END;
END;

