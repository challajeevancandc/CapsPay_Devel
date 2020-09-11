
/* Creates a new empty partition for the first time to move data from PRIMARY , 
   When PRIMARY partition holds data greater than 3 years */

DECLARE @CurrentFileGroupMaxYear  INT,
        @NewBoundaryYear NVARCHAR(50),
		@Newfilegroup NVARCHAR(50) ,
		@Newfile NVARCHAR(50),
		@NoOfYears INT  = 5  -- Size of Partition by Years


SET @CurrentFileGroupMaxYear = (SELECT Top 1 RIGHT(dbfile.name,4) AS DatabaseFileName
								FROM sys.database_files AS dbfile
								INNER JOIN sys.filegroups AS sysFG ON dbfile.data_space_id = sysFG.data_space_id
								WHERE sysFG.Is_default = 0
								ORDER BY dbfile.data_space_id desc
								)
SET @NewBoundaryYear  = (SELECT CAST(@CurrentFileGroupMaxYear+@NoOfYears AS NVARCHAR(50)))
SET @Newfilegroup = (SELECT 'FG_'+@NewBoundaryYear)
SET @Newfile      = (SELECT 'FL_'+@NewBoundaryYear)

				
DECLARE @CurrentYear DATE= DATEADD(YEAR,1,DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0))
DECLARE @PrevMax DATE=(SELECT MAX(CONVERT(DATETIME,Value)) FROM sys.partition_functions f
                           INNER JOIN sys.partition_range_values r   
                           ON f.function_id = r.function_id 
                           WHERE f.name = 'Partition_By_Year_PF') 
DECLARE @NewLowerMax DATE = (SELECT DATEADD(YEAR,1,@PrevMax)) 


--SELECT @CurrentYear,@PrevMax,@NewLowerMax 

IF @PrevMax < @CurrentYear AND DATEDIFF(YEAR, @PrevMax, @CurrentYear)>= 3
BEGIN TRY
	BEGIN TRAN

		ALTER PARTITION SCHEME Partition_By_Year_PS
		NEXT USED [FG_2023]  -- [FG_2023] Newly Created FileGroup

		ALTER PARTITION FUNCTION Partition_By_Year_PF()
		SPLIT RANGE (@NewLowerMax)

	COMMIT TRAN
	PRINT 'COMITIING'
END TRY
BEGIN CATCH
	IF @@TRANCOUNT>0 
	ROLLBACK TRAN
END CATCH

