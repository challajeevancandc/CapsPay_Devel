USE Caps_Pay_Payroll_Prod
GO
-- Missing Index Script
-- Original Author: Pinal Dave 
DROP TABLE IF EXISTS #tmp
SELECT TOP 100
dm_mid.database_id AS DatabaseID,
dm_migs.avg_user_impact*(dm_migs.user_seeks+dm_migs.user_scans) Avg_Estimated_Impact,
dm_migs.last_user_seek AS Last_User_Seek,
SCHEMA_NAME(t.schema_id) AS schemaName,
OBJECT_NAME(dm_mid.OBJECT_ID,dm_mid.database_id) AS [TableName],
 'IX_' + OBJECT_NAME(dm_mid.OBJECT_ID,dm_mid.database_id) + '_'
+ REPLACE(REPLACE(REPLACE(ISNULL(dm_mid.equality_columns,''),', ','_'),'[',''),']','') 
+ CASE
WHEN dm_mid.equality_columns IS NOT NULL 
AND dm_mid.inequality_columns IS NOT NULL THEN '_'
ELSE ''
END
+ REPLACE(REPLACE(REPLACE(ISNULL(dm_mid.inequality_columns,''),', ','_'),'[',''),']','') as indexname,
ISNULL (dm_mid.equality_columns,'')
+ CASE WHEN dm_mid.equality_columns IS NOT NULL AND dm_mid.inequality_columns 
IS NOT NULL THEN ',' ELSE
'' END
+ ISNULL (dm_mid.inequality_columns, '') AS key_columns,
dm_mid.included_columns AS include_columns,
0 AS inuse
INTO #tmp
FROM sys.dm_db_missing_index_groups dm_mig
INNER JOIN sys.dm_db_missing_index_group_stats dm_migs
ON dm_migs.group_handle = dm_mig.index_group_handle
INNER JOIN sys.dm_db_missing_index_details dm_mid
ON dm_mig.index_handle = dm_mid.index_handle
INNER JOIN sys.tables t ON t.object_id = dm_mid.object_id
WHERE dm_mid.database_ID = DB_ID()
AND OBJECT_NAME(dm_mid.OBJECT_ID,dm_mid.database_id) NOT IN ('zzz_ssnvs_results')
AND SCHEMA_NAME(t.schema_id) ! ='HIST'

/*
AND 'IX_' + OBJECT_NAME(dm_mid.OBJECT_ID,dm_mid.database_id) + '_'
+ REPLACE(REPLACE(REPLACE(ISNULL(dm_mid.equality_columns,''),', ','_'),'[',''),']','') 
+ CASE
WHEN dm_mid.equality_columns IS NOT NULL 
AND dm_mid.inequality_columns IS NOT NULL THEN '_'
ELSE ''
END
+ REPLACE(REPLACE(REPLACE(ISNULL(dm_mid.inequality_columns,''),', ','_'),'[',''),']','')='IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted'
*/
ORDER BY Avg_Estimated_Impact DESC

UPDATE t SET t.inuse=1
FROM #tmp t
JOIN sys.indexes i ON i.name=t.indexname


DROP TABLE IF EXISTS #index_names
CREATE TABLE #index_names
(index_id INT IDENTITY(1,1),
schema_name VARCHAR(100),
 table_name VARCHAR(1000),
 index_name VARCHAR(8000),
 inuse BIT NOT NULL DEFAULT((0)))

 INSERT INTO #index_names
     ( schema_name,
         table_name,
         index_name,
		 inuse
     )
SELECT DISTINCT schemaName,TableName,indexname,inuse
FROM #tmp

DROP TABLE IF EXISTS #index_key_columns
CREATE TABLE #index_key_columns
(index_key_column_id INT IDENTITY(1,1),
index_id INT,
key_column_name VARCHAR(1000))

INSERT INTO #index_key_columns
    (
        index_id,
        key_column_name
    )
SELECT DISTINCT i.index_id,TRIM(REPLACE(REPLACE(value,']',''),'[','')) AS key_column_name
FROM #tmp t
JOIN #index_names i ON t.indexname=i.index_name
AND t.TableName=i.table_name
CROSS APPLY STRING_SPLIT(t.key_columns,',')
ORDER BY 2

DROP TABLE IF EXISTS #index_include_columns
CREATE TABLE #index_include_columns
(index_include_column_id INT IDENTITY(1,1),
index_id INT,
include_column_name VARCHAR(1000))

INSERT INTO #index_include_columns
    (
        index_id,
        include_column_name
    )
SELECT DISTINCT i.index_id,TRIM(REPLACE(REPLACE(value,']',''),'[','')) AS key_column_name
FROM #tmp t
JOIN #index_names i ON t.indexname=i.index_name
AND t.TableName=i.table_name
CROSS APPLY STRING_SPLIT(t.include_columns,',')
ORDER BY 2

INSERT INTO #index_key_columns
    (
        index_id,
        key_column_name
    )
SELECT DISTINCT id.index_id,c.name
FROM #tmp t
JOIN sys.indexes i ON t.indexname=i.name
AND t.TableName=OBJECT_NAME(i.object_id)
JOIN #index_names id ON t.indexname=id.index_name
AND t.TableName=id.table_name
JOIN sys.index_columns ic ON i.index_id=ic.index_id
AND i.object_id=ic.object_id
JOIN sys.columns c ON c.column_id = ic.column_id
AND c.object_id = i.object_id
WHERE t.inuse=1 AND ic.is_included_column=0
AND NOT EXISTS(SELECT *
FROM #index_key_columns kc
WHERE kc.index_id=id.index_id
AND kc.key_column_name=c.name)
ORDER BY 2

INSERT INTO #index_include_columns
    (
        index_id,
        include_column_name
    )
SELECT DISTINCT id.index_id,c.name
FROM #tmp t
JOIN sys.indexes i ON t.indexname=i.name
AND t.TableName=OBJECT_NAME(i.object_id)
JOIN #index_names id ON t.indexname=id.index_name
AND t.TableName=id.table_name
JOIN sys.index_columns ic ON i.index_id=ic.index_id
AND i.object_id=ic.object_id
JOIN sys.columns c ON c.column_id = ic.column_id
AND c.object_id = i.object_id
WHERE t.inuse=1 AND ic.is_included_column=1
AND NOT EXISTS(SELECT *
FROM #index_include_columns kc
WHERE kc.index_id=id.index_id
AND kc.include_column_name=c.name)
ORDER BY c.name

DROP TABLE IF EXISTS #final_key_columns
SELECT i.schema_name,i.table_name,i.index_name,STRING_AGG(ik.key_column_name,', ') AS key_columns,i.inuse
INTO #final_key_columns
FROM #index_names i
JOIN #index_key_columns ik ON ik.index_id = i.index_id
--LEFT JOIN #index_include_columns ic ON ic.index_id = i.index_id
GROUP BY i.table_name,i.index_name,i.schema_name,i.inuse
--ORDER BY ik.key_column_name



DROP TABLE IF EXISTS #final_include_columns
SELECT i.schema_name,i.table_name,i.index_name,STRING_AGG(ic.include_column_name,', ') AS include_columns
INTO #final_include_columns
FROM #index_names i
LEFT JOIN #index_include_columns ic ON ic.index_id = i.index_id
GROUP BY i.table_name,i.index_name,i.schema_name
--ORDER BY ic.include_column_name

SELECT t.*,
'CREATE NONCLUSTERED INDEX '+'['+i.index_name+']'+' ON '+'['+i.schema_name+'].['+i.table_name+']'+' ('+'['+REPLACE(i.key_columns, ', ', '], [')+']'+')'+IIF(ic.include_columns IS NULL, '', ' INCLUDE (['+REPLACE(ic.include_columns, ', ', '], [')+'])')+' WITH(SORT_IN_TEMPDB=ON,ONLINE=ON'+IIF(i.inuse=1,', DROP_EXISTING=ON','')+') ON [PRIMARY]'+CHAR(10) AS CreateStatement
FROM #final_key_columns i
LEFT JOIN #final_include_columns ic ON ic.table_name = i.table_name
AND ic.index_name = i.index_name
JOIN #tmp t ON i.index_name=t.indexname
ORDER BY 2 DESC