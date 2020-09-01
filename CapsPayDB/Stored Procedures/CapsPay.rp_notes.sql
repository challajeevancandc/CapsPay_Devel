CREATE PROCEDURE [CapsPay].[rp_notes]     @P_Batch_Id        BIGINT       
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
	 

      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;


      CREATE TABLE #tmp
        (
           NAME        VARCHAR(1000),
		   [Start Of Week] VARCHAR(1000),
           Notes   VARCHAR(1000)
        )

      INSERT INTO #tmp
			  SELECT DISTINCT    concat(emas.last_name, ', ', emas.first_name) AS 'Name',
			             hed.Start_Of_Week AS 'Start Of Week',
                         txt.Comment  AS 'Notes'
              FROM       capspay.Pa_Batch bat
              INNER JOIN capspay.Tc_Timecard_Header hed ON bat.batch_id = hed.batch_id
                                                           AND bat.is_deleted = 0
                                                           AND hed.is_deleted = 0
              INNER JOIN CapsPay.Su_Text txt ON hed.Timecard_Header_Id = txt.Parent_Key
															AND txt.Is_Deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Type tctype ON tctype.Timecard_Type_Id = hed.Timecard_Type_Id
														   AND tctype.Is_Deleted = 0
              INNER JOIN capspay.Eo_Eor_Employee emp ON hed.eor_employee_id = emp.eor_employee_id
              INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
              WHERE      bat.batch_id = @P_Batch_Id AND 
						 tctype.Timecard_Type_Id NOT IN (5,6)

      DECLARE @sql NVARCHAR(MAX);
     
      SET @sql = ' SELECT * FROM #tmp  ';

      EXEC sp_executesql
        @sql;

      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

  END; 

