BEGIN
    DECLARE @i INT = 1, @c INT;
    DECLARE @sql NVARCHAR(MAX);

    DROP TABLE IF EXISTS #tmp;

    CREATE TABLE #tmp
    (
        Id INT IDENTITY (1,1),
        Obj_Name VARCHAR(5000),
		Elapsed_Time INT
    );
	   INSERT INTO #tmp (Obj_Name,Elapsed_Time)
    SELECT DISTINCT
        CONCAT(SCHEMA_NAME(o.schema_id), '.', OBJECT_NAME(st.objectid)) AS Obj_Name,
     DATEDIFF(SECOND, (SELECT start_time FROM sys.dm_exec_requests WHERE spid = session_id), GETDATE()) AS Elapsed_Time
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
        SET @sql = (SELECT CONCAT('EXEC sp_recompile ', '''', Obj_Name, '''') FROM #tmp WHERE id = @i);
        
        INSERT INTO ADMINDB.dbo.Recompiled_Stored_Procedures (Obj_Name,Elapsed_Time_Seconds) 
        SELECT Obj_Name,Elapsed_Time FROM #tmp WHERE id = @i;
        EXEC sp_executesql @sql;
        SET @i = @i + 1;
    END;
END;

