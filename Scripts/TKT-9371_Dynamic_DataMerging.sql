
/* Creates a new partition for moving data from PRIMARY */
				
DECLARE @CurrentYear DATE= DATEADD(YEAR,2,DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0))
DECLARE @PrevMax DATE=(SELECT DATEADD(YEAR,1,MAX(CONVERT(DATETIME,Value))) FROM sys.partition_functions f
                           INNER JOIN sys.partition_range_values r   
                           ON f.function_id = r.function_id 
                           WHERE f.name = 'Partition_By_Year_PF') 
DECLARE @NewLowerMax DATE = (SELECT DATEADD(YEAR,1,@PrevMax)) 

--SELECT @CurrentYear,@PrevMax,@NewLowerMax ,DATEDIFF(YEAR, @PrevMax, @CurrentYear)

IF @PrevMax < @CurrentYear AND DATEDIFF(YEAR, @PrevMax, @CurrentYear)>= 3
BEGIN TRY
	BEGIN TRAN

		ALTER PARTITION SCHEME Partition_By_Year_PS
		NEXT USED [FG_2023]  -- [FG_2023] Newly Created FileGroup
		
		ALTER PARTITION FUNCTION Partition_By_Year_PF() -- In year 2021 , move 2019 data from PRIMARY to FG_2023. Split it to make a new partition under FG_2023 file group.
		SPLIT RANGE (@NewLowerMax)

		ALTER PARTITION FUNCTION Partition_By_Year_PF() -- This will merge the two partitions created under FG_2023 to be one under boundarys >'2018-12-31' and <='2020-12-31'
		MERGE RANGE (@PrevMax)

	COMMIT TRAN
	PRINT 'COMITIING'
END TRY
BEGIN CATCH
	IF @@TRANCOUNT>0 
	ROLLBACK TRAN
END CATCH


/* To Archive 1 years worth of data from PRIMARY to its previous FILEGROUP */

ALTER PARTITION SCHEME Partition_By_Year_PS 
NEXT USED [FG_2025]

ALTER PARTITION FUNCTION Partition_By_Year_PF() -- In year 2022 , move 2020 data from PRIMARY to FG_2025. Split it to make a new partition under FG_2025 file group.
SPLIT RANGE ('2020-12-31')

ALTER PARTITION FUNCTION Partition_By_Year_PF() -- This will merge the two partitions created under FG_2025 to be one under boundarys >'2018-12-31' and <='2020-12-31'
MERGE RANGE ('2019-12-31')