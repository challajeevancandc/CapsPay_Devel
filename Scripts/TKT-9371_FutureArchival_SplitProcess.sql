
/* Future Archiving Process */

/* Create File Group , check the previous file group and add 5 years to make the new year */

ALTER DATABASE Caps_Pay_Payroll_Dev_Redesign ADD FILEGROUP FG_2023
GO                              
   
/* Create Secondory files , Change path if needed */

ALTER DATABASE Caps_Pay_Payroll_Dev_Redesign
    ADD FILE 
    (
    NAME = [FL_2023],
    FILENAME = 'H:\Program Files\Microsoft SQL Server\CapsPay\FL_2023.ndf',
        SIZE = 5080 KB, 
        MAXSIZE = UNLIMITED, 
        FILEGROWTH = 2040 KB
    ) TO FILEGROUP FG_2023   
GO

/* Creating a Partition between PRIMARY and the last FILE GROUP for holding Intermediate data records */

--ALTER PARTITION SCHEME Partition_By_Year_PS  -- Will prepare FG_2023 for inserting the new split data range
--NEXT USED [FG_2023]

--ALTER PARTITION FUNCTION Partition_By_Year_PF() -- Will Insert a new partition for under the filegroup FG_2023
--SPLIT RANGE ('2019-12-31')					  -- In Year 2021 , 2019 data need to me moved from PRIMARY to FG_2023 so the split range will '2019-12-31'


/* To Archive 1 years worth of data from PRIMARY to its previous FILEGROUP */

--ALTER PARTITION SCHEME Partition_By_Year_PS 
--NEXT USED [FG_2023]

--ALTER PARTITION FUNCTION Partition_By_Year_PF() -- In year 2022 , move 2020 data from PRIMARY to FG_2023. Split it to make a new partition under FG_2023 file group.
--SPLIT RANGE ('2020-12-31')

--ALTER PARTITION FUNCTION Partition_By_Year_PF() -- This will merge the two partitions created under FG_2023 to be one under boundarys >'2018-12-31' and <='2020-12-31'
--MERGE RANGE ('2019-12-31')

/* HELP QUERY FOR RECORDS BY PARTITION */

SELECT
  OBJECT_SCHEMA_NAME(pstats.object_id) AS SchemaName
  ,OBJECT_NAME(pstats.object_id) AS TableName
  --,ps.name AS PartitionSchemeName
  ,ds.name AS PartitionFilegroupName
  --,pf.name AS PartitionFunctionName
  ,CASE pf.boundary_value_on_right WHEN 0 THEN 'Range Left' ELSE 'Range Right' END AS PartitionFunctionRange
  ,CASE pf.boundary_value_on_right WHEN 0 THEN 'Upper Boundary' ELSE 'Lower Boundary' END AS PartitionBoundary
  ,prv.value AS PartitionBoundaryValue
  ,c.name AS PartitionKey
  ,CASE 
    WHEN pf.boundary_value_on_right = 0 
    THEN c.name + ' > ' + CAST(ISNULL(LAG(prv.value) OVER(PARTITION BY pstats.object_id ORDER BY pstats.object_id, pstats.partition_number), 'Infinity') AS VARCHAR(100)) + ' and ' + c.name + ' <= ' + CAST(ISNULL(prv.value, 'Infinity') AS VARCHAR(100)) 
    ELSE c.name + ' >= ' + CAST(ISNULL(prv.value, 'Infinity') AS VARCHAR(100))  + ' and ' + c.name + ' < ' + CAST(ISNULL(LEAD(prv.value) OVER(PARTITION BY pstats.object_id ORDER BY pstats.object_id, pstats.partition_number), 'Infinity') AS VARCHAR(100))
  END AS PartitionRange
  ,pstats.partition_number AS PartitionNumber
  ,pstats.row_count AS PartitionRowCount
  ,p.data_compression_desc AS DataCompression
FROM sys.dm_db_partition_stats AS pstats
INNER JOIN sys.partitions AS p ON pstats.partition_id = p.partition_id
INNER JOIN sys.destination_data_spaces AS dds ON pstats.partition_number = dds.destination_id
INNER JOIN sys.data_spaces AS ds ON dds.data_space_id = ds.data_space_id
INNER JOIN sys.partition_schemes AS ps ON dds.partition_scheme_id = ps.data_space_id
INNER JOIN sys.partition_functions AS pf ON ps.function_id = pf.function_id
INNER JOIN sys.indexes AS i ON pstats.object_id = i.object_id AND pstats.index_id = i.index_id AND dds.partition_scheme_id = i.data_space_id AND i.type <= 1 /* Heap or Clustered Index */
INNER JOIN sys.index_columns AS ic ON i.index_id = ic.index_id AND i.object_id = ic.object_id AND ic.partition_ordinal > 0
INNER JOIN sys.columns AS c ON pstats.object_id = c.object_id AND ic.column_id = c.column_id
LEFT JOIN sys.partition_range_values AS prv ON pf.function_id = prv.function_id AND pstats.partition_number = (CASE pf.boundary_value_on_right WHEN 0 THEN prv.boundary_id ELSE (prv.boundary_id+1) END)
--WHERE pstats.object_id = OBJECT_ID('CapsPay.Tc_Timecard_Gross')
ORDER BY TableName, PartitionNumber;

------------------------------------------------
