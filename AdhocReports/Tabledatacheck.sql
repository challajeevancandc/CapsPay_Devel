
----------Tablewithdata------------
SELECT 
    t.NAME AS  Tablewithdata,
    p.rows AS RowCounts
FROM 
    sys.tables t
INNER JOIN 
    sys.partitions p ON t.object_id = p.OBJECT_ID 
WHERE 
    t.NAME NOT LIKE 'dt%' 
    AND t.is_ms_shipped = 0
    AND p.rows > 0
GROUP BY 
    t.Name, p.Rows
ORDER BY 
    t.Name
	SELECT @@ROWCOUNT AS Tablewithdatacount

	
----------Tablewithoutdata------------
SELECT 
    t.NAME AS  Tablewithoutdata,
    p.rows AS RowCounts
FROM 
    sys.tables t
INNER JOIN 
    sys.partitions p ON t.object_id = p.OBJECT_ID 
WHERE 
    t.NAME NOT LIKE 'dt%' 
    AND t.is_ms_shipped = 0
    AND p.rows = 0
GROUP BY 
    t.Name, p.Rows
ORDER BY 
    t.Name

	SELECT @@ROWCOUNT AS Tablewithoutdatacount

	----query to check the table

	/*
	SELECT TOP 222
	       *
	FROM HIST.Ax_Work_Comp_Def
	*/


