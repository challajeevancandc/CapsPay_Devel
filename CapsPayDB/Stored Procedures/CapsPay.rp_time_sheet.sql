CREATE PROCEDURE [CapsPay].[rp_time_sheet] @P_Client_Id             VARCHAR(MAX),
                                          @P_Project_Id            VARCHAR(MAX),
                                          @P_Invoice_Group_Id_From BIGINT,
                                          @P_Invoice_Group_Id_To   BIGINT,
                                          @P_Invoice_Number_From   INT,
                                          @P_Invoice_Number_To     INT,
                                          @P_Batch_Id_From         BIGINT,
                                          @P_Batch_Id_To           BIGINT,
                                          @P_Invoice_Date_From     DATE,
                                          @P_Invoice_Date_To       DATE,
                                          @P_Ssn_From              VARCHAR(10),
                                          @P_Ssn_To                VARCHAR(10),
                                          @P_Rpt_Fmt               VARCHAR(50),
                                          @P_Eor                   BIGINT,
                                          @P_User_Id               BIGINT
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
      DECLARE @Field_Delimiter VARCHAR(2);
      DECLARE @DataSql NVARCHAR(Max);

      SET @Field_Delimiter = ',';

	  /*test*/
      IF @P_Invoice_Group_Id_To IS NULL
        SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From

      IF @P_Invoice_Number_To IS NULL
        SET @P_Invoice_Number_To = @P_Invoice_Number_From

      IF @P_Batch_Id_To IS NULL
        SET @P_Batch_Id_To = @P_Batch_Id_From

	  IF @P_Ssn_To IS NULL
        SET @P_Ssn_To = @P_Ssn_From

      --PRINT @Field_Delimiter
      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

      IF OBJECT_ID('tempdb..##tmp_time_sheet_report') IS NOT NULL
        DROP TABLE ##tmp_time_sheet_report;

      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpExport;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      -- --------------------------------------
      -- Find Clients and projects
      -- --------------------------------------
      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @DataSql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @DataSql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @DataSql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      CREATE TABLE #tmp
        (
           NAME        VARCHAR(1000),
           proj_name   VARCHAR(1000),
           [work date] DATE,
           title       VARCHAR(1000),
           [time]      VARCHAR(8000)
        )

      EXEC sp_executesql
        @DataSql

      INSERT INTO #tmp
      SELECT DISTINCT
             *
      FROM   (SELECT     concat(emas.last_name, ', ', emas.first_name)
                         + @Field_Delimiter AS 'Name',
                         proj.proj_name + @Field_Delimiter AS Proj_Name,
                         tcd.g_date AS 'Work Date',
                         occ.description + @Field_Delimiter AS 'Title',
                         (CASE
                            WHEN tcd.g_time_m1_out = 0.00 THEN
                              concat(tcd.g_time_in, '-', tcd.g_time_out)
                            WHEN tcd.g_time_m1_out <> 0.00
                                 AND tcd.g_time_m2_out <> 0.00 THEN
                              concat(tcd.g_time_in, '-', tcd.g_time_m1_out, ' ', tcd.g_time_m1_in, '-', tcd.g_time_m2_out, '-', tcd.g_time_m2_in, '-', tcd.g_time_out)
                            ELSE
                              concat(tcd.g_time_in, '-', tcd.g_time_m1_out, ' ', tcd.g_time_m1_in, '-', tcd.g_time_out)
                          END) + @Field_Delimiter AS TIME
              FROM       CapsPay.Pr_Invoice_Group invg
              INNER JOIN capspay.Ps_Pay_Sheet ps ON ps.invoice_Group_id = invg.invoice_Group_id
                                                    AND ps.is_deleted = 0
              INNER JOIN capspay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                                 AND bat.is_deleted = 0
              INNER JOIN capspay.Tc_Timecard_Header hed ON bat.batch_id = hed.batch_id and ps.pay_sheet_id=hed.pay_sheet_id
                                                           AND bat.is_deleted = 0
                                                           AND hed.is_deleted = 0
              INNER JOIN capspay.Tc_Timecard_Day tcd ON hed.timecard_header_id = tcd.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN capspay.Eo_Eor_Employee emp ON hed.eor_employee_id = emp.eor_employee_id
              INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
              INNER JOIN capspay.Cl_Project proj ON bat.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
                                                    AND proj.is_active = 1
              INNER JOIN capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
                                                  AND cli.is_active = 1
              LEFT JOIN  capspay.Em_Employee eme ON cli.client_id = eme.client_id
                                                    AND hed.eor_employee_id = eme.eor_employee_id
              LEFT JOIN  capspay.Em_Project_Employee empe ON proj.project_id = empe.project_id
                                                             AND eme.employee_id = empe.employee_id
                                                             AND hed.project_employee_id = empe.project_employee_id
              LEFT JOIN  capspay.Em_Occupation emoc ON empe.project_employee_id = emoc.project_employee_id AND emoc.occupation_id = ISNULL(tcd.occupation_id, hed.occupation_id)              
                                                       AND emoc.is_deleted = 0

              LEFT JOIN  capspay.Hg_Schedule_Occupation occ ON emoc.schedule_occupation_id = occ.schedule_occupation_id 
                                                               AND occ.is_deleted = 0
              WHERE      (isnull(hed.timecard_type_id, 0) != 5 OR (isnull(hed.timecard_type_id, 0) = 5 AND hed.Timecard_Header_Overriden_From_Id is not null))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Batch_Id_From IS NULL
                               OR (bat.batch_id >= @P_Batch_Id_From
                                   AND bat.batch_id <= @P_Batch_Id_To))
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (invg.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND invg.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Number_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Number_From
                                   AND inv.invoice_num <= @P_Invoice_Number_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (invg.pay_date >= @P_Invoice_Date_From
                                   AND invg.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Ssn_From IS NULL OR  (ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                         AND occ.description IS NOT NULL

              UNION ALL
              SELECT     concat(emas.last_name, ', ', emas.first_name)
                         + @Field_Delimiter AS 'Name',
                         proj.proj_name + @Field_Delimiter AS Proj_Name,
                         tcd.g_date AS 'Work Date',
                         occ.description + @Field_Delimiter AS 'Title',
                         (CASE
                            WHEN tcd.g_time_m1_out = 0.00 THEN
                              concat(tcd.g_time_in, '-', tcd.g_time_out)
                            WHEN tcd.g_time_m1_out <> 0.00
                                 AND tcd.g_time_m2_out <> 0.00 THEN
                              concat(tcd.g_time_in, '-', tcd.g_time_m1_out, ' ', tcd.g_time_m1_in, '-', tcd.g_time_m2_out, '-', tcd.g_time_m2_in, '-', tcd.g_time_out)
                            ELSE
                              concat(tcd.g_time_in, '-', tcd.g_time_m1_out, ' ', tcd.g_time_m1_in, '-', tcd.g_time_out)
                          END) + @Field_Delimiter AS TIME
              FROM       capspay.Pa_Batch bat
              INNER JOIN capspay.Tc_Timecard_Header hed ON bat.batch_id = hed.batch_id
                                                           AND bat.is_deleted = 0
                                                           AND hed.is_deleted = 0
              INNER JOIN capspay.Tc_Timecard_Day tcd ON hed.timecard_header_id = tcd.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN capspay.Eo_Eor_Employee emp ON hed.eor_employee_id = emp.eor_employee_id
              INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
              INNER JOIN capspay.Cl_Project proj ON bat.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
                                                    AND proj.is_active = 1
              INNER JOIN capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
                                                  AND cli.is_active = 1
              LEFT JOIN  capspay.Em_Employee eme ON cli.client_id = eme.client_id
                                                    AND hed.eor_employee_id = eme.eor_employee_id
              LEFT JOIN  capspay.Em_Project_Employee empe ON proj.project_id = empe.project_id
                                                             AND eme.employee_id = empe.employee_id
                                                             AND hed.project_employee_id = empe.project_employee_id
              LEFT JOIN  capspay.Em_Occupation emoc ON empe.project_employee_id = emoc.project_employee_id AND emoc.occupation_id = ISNULL(tcd.occupation_id, hed.occupation_id)
                                                       AND emoc.is_deleted = 0
              LEFT JOIN  capspay.Hg_Schedule_Occupation occ ON emoc.schedule_occupation_id = occ.schedule_occupation_id
                                                               AND occ.is_deleted = 0
              WHERE      bat.batch_status = 'Open'
                         AND (isnull(hed.timecard_type_id, 0) != 5 OR (isnull(hed.timecard_type_id, 0) = 5 AND hed.Timecard_Header_Overriden_From_Id is not null))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (@P_Project_Id IS NULL
                                    OR (Proj.project_id IN (SELECT *
                                                            FROM   #tmp_project_id))))
                         AND (@P_Batch_Id_From IS NULL
                               OR (bat.batch_id >= @P_Batch_Id_From
                                   AND bat.batch_id <= @P_Batch_Id_To))
                         AND (@P_Ssn_From IS NULL
                               OR  (emas.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                         AND (@P_Invoice_Group_Id_From IS NULL
                              AND @P_Invoice_Number_From IS NULL
                              AND @P_Invoice_Date_From IS NULL)
                         AND occ.description IS NOT NULL
						 ) AS a

      DECLARE @cols VARCHAR(8000);
      DECLARE @cols2 VARCHAR(8000);
      DECLARE @sql NVARCHAR(MAX);

      SELECT @cols = STUFF((SELECT DISTINCT
                                   concat(',', '[' + CONVERT( VARCHAR(50), [work date] ) + ']')
                            FROM   #tmp
                            FOR XML PATH('')), 1, 1, '');

      SET @cols2 = REPLACE(@cols, ',', ' Varchar(100), ')
                   + ' Varchar(100)';
      SET @sql = 'create table #temppreresults(Name Varchar(500),Proj_Name Varchar(500),'
                 + @cols2 + ')';

      PRINT @sql;

      EXEC ( @sql );

      CREATE TABLE #tmpExport
        (
           rowe          INT NOT NULL,
           output_record VARCHAR(MAX) DEFAULT '' NOT NULL
        );

      SET @sql = 'SELECT Name,Proj_Name,Title,' + @cols
                 + ' into ##tmp_time_sheet_report  FROM ( SELECT Name,Proj_Name,Title,[Work Date],TIME FROM #tmp ) AS d PIVOT( MAX(TIME) FOR [Work Date] IN ('
                 + @cols + ')) piv;';

      EXEC sp_executesql
        @sql;

      INSERT INTO #tmpExport
                  (rowe,
                   output_record)
      SELECT 1,
             concat('Name', @Field_Delimiter, 'Project_Name', @Field_Delimiter, 'Title', @Field_Delimiter, @cols) AS data;

      SET @cols=REPLACE(@cols, ',', '+');
      SET @sql = 'INSERT INTO #tmpExport(rowe,output_record)
   SELECT 2,Replace(NAME,'','','''')+'',''+ proj_name+Title+'
                 + REPLACE(REPLACE(@cols, '[', ' isnull(['), ']', '], '','')')
                 + ' AS data    FROM   ##tmp_time_sheet_report';

      EXEC sp_executesql
        @sql;

      SELECT output_record
      FROM   #tmpExport
      ORDER  BY
        rowe;

      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

      IF OBJECT_ID('tempdb..##tmp_time_sheet_report') IS NOT NULL
        DROP TABLE ##tmp_time_sheet_report;

      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpExport;
  END; 
