/* Create a New File and assign it to the FileGroup */
/* Check the last file group Year Ex : FG_2018 , add '5' years to the year 2018 as the new boundary */

DECLARE @CurrentFileGroupMaxYear  INT,
        @NewBoundaryYear NVARCHAR(50),
		@Newfilegroup NVARCHAR(50) ,
		@Newfile NVARCHAR(50),
		@DBNAME NVARCHAR(50),  
		@PScheme NVARCHAR(50),
		@PFunction NVARCHAR(50),
		@SQLTextFile NVARCHAR(MAX),		
		@SQLDBFile NVARCHAR(MAX),
		@CRLF	NCHAR(2) = CHAR(13) + CHAR(10),
        @NoOfYears INT  = 5 , -- Size of Partition by Years
		@FilePath NVARCHAR(500)

SET @CurrentFileGroupMaxYear = (SELECT Top 1 RIGHT(dbfile.name,4) AS DatabaseFileName
								FROM sys.database_files AS dbfile
								INNER JOIN sys.filegroups AS sysFG ON dbfile.data_space_id = sysFG.data_space_id
								WHERE sysFG.Is_default = 0
								ORDER BY dbfile.data_space_id desc
								)
SET @NewBoundaryYear  = (SELECT CAST(@CurrentFileGroupMaxYear+@NoOfYears AS NVARCHAR(50)))
SET @Newfilegroup = (SELECT 'FG_'+@NewBoundaryYear)
SET @Newfile      = (SELECT 'FL_'+@NewBoundaryYear)
SET @DBNAME       = (SELECT DB_NAME()) 
SET @PScheme	  = (SELECT [name] FROM sys.partition_functions )
SET @PFunction    = (SELECT [name] FROM.sys.partition_schemes )
SET @FilePath	  = (SELECT Top 1 LEFT([physical_name], LEN([physical_name]) - CHARINDEX('\',REVERSE([physical_name])))+'\'+@Newfile
								FROM sys.database_files AS dbfile
								INNER JOIN sys.filegroups AS sysFG ON dbfile.data_space_id = sysFG.data_space_id
								WHERE sysFG.Is_default = 0
								ORDER BY dbfile.data_space_id desc)

/* Creating New File Group */

SET @SQLDBFile = '' 
SET @SQLDBFile  = @SQLDBFile  + 'ALTER DATABASE '+@DBNAME + 'ADD FILEGROUP '+@Newfilegroup + @CRLF
							  + 'GO'

	PRINT   (@SQLDBFile)
	--EXEC  (@SQLDBFile) 

/* Assigning New File Path */
SET @SQLTextFile = '' 
SET @SQLTextFile  = @SQLTextFile  + 'ALTER DATABASE '+@DBNAME + @CRLF
								  +' ADD FILE' + @CRLF
								  +' ('+ @CRLF
								  +' NAME = ['+@Newfile+'],' + @CRLF
								  +' FILENAME = '+@FilePath+'.ndf,' + @CRLF
								  +' SIZE = 5080, '+ @CRLF
								  +' MAXSIZE = UNLIMITED,  '+ @CRLF 
								  +' FILEGROWTH = 2040 KB ' + @CRLF 
								  +' ) TO FILEGROUP '+@Newfilegroup+ @CRLF
								  +' GO'

	PRINT   (@SQLTextFile)
	--EXEC  (@SQLTextFile)