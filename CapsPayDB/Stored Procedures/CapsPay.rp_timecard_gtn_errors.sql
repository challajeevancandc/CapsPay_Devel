SET ANSI_NULLS ON
GO	
SET QUOTED_IDENTIFIER ON
GO	
CREATE PROCEDURE [CapsPay].[rp_timecard_gtn_errors] @P_Client_Id              VARCHAR(MAX),
                                                    @P_Project_Id             VARCHAR(MAX),
                                                    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                                    @P_Invoice_Group_Id_From  BIGINT,
                                                    @P_Invoice_Group_Id_To    BIGINT,
                                                    @P_Invoice_Num_From       BIGINT,
                                                    @P_Invoice_Num_To         BIGINT,
                                                    @P_Batch_Id_From          BIGINT,
                                                    @P_Batch_Id_To            BIGINT,
                                                    @P_Ssn_From               VARCHAR(10),
                                                    @P_Ssn_To                 VARCHAR(10),
                                                    @P_Invoice_Date_From      DATE,
                                                    @P_Invoice_Date_To        DATE,
                                                    @P_Eor_Id                 TINYINT,
                                                    @P_User_Id                INT,
                                                    @P_Is_Gtn_Process         BIT
AS
 BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @Sql NVARCHAR(MAX);

    SET @P_Is_Gtn_Process = ISNULL(@P_Is_Gtn_Process, 0);

    SET @P_Invoice_Num_To = ISNULL(@P_Invoice_Num_To, @P_Invoice_Num_From);
    SET @P_Invoice_Group_Id_To = ISNULL(@P_Invoice_Group_Id_To, @P_Invoice_Group_Id_From);
    SET @P_Batch_Id_To = ISNULL(@P_Batch_Id_To, @P_Batch_Id_From);
    SET @P_Ssn_To = ISNULL(@P_Ssn_To, @P_Ssn_From);
    SET @P_Invoice_Date_To = ISNULL(@P_Invoice_Date_To, @P_Invoice_Date_From);

    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;

    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_project_id
    (
        project_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_client_prod_job_num_id
    (
        client_prod_job_num_id VARCHAR(15)
    );

    SET @Sql
        = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
          + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    DROP TABLE IF EXISTS #tmp_results;
    CREATE TABLE #tmp_results
    (
        First_Name VARCHAR(50),
        Last_Name VARCHAR(50),
        SSN VARCHAR(20),
        Timecard_Header_Id BIGINT,
        [message] [VARCHAR](8000)
    );

    IF (@P_Is_Gtn_Process = 0)
    BEGIN
        DROP TABLE IF EXISTS #tmp_consolidated;
        SELECT DISTINCT
               em.First_Name AS first_name,
               em.Last_Name AS last_name,
               em.SSN AS ssn,
               tch.Timecard_Header_Id AS timecard_header_id,
               tch.Project_Employee_Id,
               pb.Invoice_Id,
               pb.Project_Id,
               ee.Eor_Employee_Master_Id,
               tch.Pay_Sheet_Id
        INTO #tmp_consolidated
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Eo_Eor_Employee ee
                ON ee.Eor_Employee_Id = tch.Eor_Employee_Id
                   AND ee.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master em
                ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                   AND em.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                ON tch.Client_Prod_Job_Num_Id = cpjn.Client_Prod_Job_Num_Id
                   AND cpjn.Is_Deleted = 0
        WHERE (
                  @P_Batch_Id_From IS NULL
                  OR (pb.Batch_Id
              BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
                     )
              )
              AND
              (
                  @P_Client_Id IS NULL
                  OR (cl.Client_Id IN
                      (
                          SELECT client_id FROM #tmp_client_id
                      )
                     )
              )
              AND
              (
                  @P_Project_Id IS NULL
                  OR (proj.Project_Id IN
                      (
                          SELECT project_id FROM #tmp_project_id
                      )
                     )
              )
              AND
              (
                  @P_Client_Prod_Job_Num_Id IS NULL
                  OR (cpjn.Prod_Job_Num IN
                      (
                          SELECT client_prod_job_num_id FROM #tmp_client_prod_job_num_id
                      )
                     )
              )
              AND cl.Eor_Id = @P_Eor_Id
              AND tch.Is_Deleted = 0;


        INSERT INTO #tmp_results
        (
            First_Name,
            Last_Name,
            SSN,
            Timecard_Header_Id,
            message
        )
        SELECT DISTINCT
               tch.first_name AS first_name,
               tch.last_name AS last_name,
               tch.ssn AS ssn,
               tch.timecard_header_id AS timecard_header_id,
               tc.Compute_Msg AS message
        FROM CapsPay.Tc_Timecard_Msgs tc
            JOIN #tmp_consolidated tch
                ON tch.timecard_header_id = tc.Timecard_Header_Id
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
                   AND proj_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Employee_Id = proj_emp.Employee_Id
                   AND cl_emp.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = tch.Invoice_Id
                   AND inv.Is_Deleted = 0
        WHERE (
                  @P_Ssn_From IS NULL
                  OR (cl_emp.Ssn
              BETWEEN @P_Ssn_From AND @P_Ssn_To
                     )
              )
              AND tc.Is_Deleted = 0
              AND
              (
                  @P_Batch_Id_From IS NOT NULL
                  OR @P_Ssn_From IS NOT NULL
                  OR @P_Client_Id IS NOT NULL
                  OR @P_Project_Id IS NOT NULL
                  OR @P_Client_Prod_Job_Num_Id IS NOT NULL
              )
              AND inv.Invoice_Id IS NULL
              --AND (pb.invoice_id IS NULL or inv.Invoice_Id is null)
              AND tc.Severity IN ( 'E', 'W' )
              AND tc.Process_Type != 'AutoImportDefaults'
              AND ISNULL(@P_Invoice_Group_Id_From, 0) = 0
              AND ISNULL(@P_Invoice_Num_From, 0) = 0
              AND ISNULL(@P_Invoice_Date_From, '') = '';

        INSERT INTO #tmp_results
        (
            First_Name,
            Last_Name,
            SSN,
            Timecard_Header_Id,
            message
        )
        SELECT DISTINCT
               tch.first_name AS first_name,
               tch.last_name AS last_name,
               tch.ssn AS ssn,
               tch.timecard_header_id AS timecard_header_id,
               tc.Compute_Msg AS message
        FROM CapsPay.Tc_Timecard_Msgs tc
            JOIN #tmp_consolidated tch
                ON tch.timecard_header_id = tc.Timecard_Header_Id
            JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = tch.Invoice_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice_Group invg
                ON invg.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND invg.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master em
                ON em.Eor_Employee_Master_Id = tch.Eor_Employee_Master_Id
                   AND em.Is_Deleted = 0
        WHERE (
                  @P_Ssn_From IS NULL
                  OR (em.SSN
              BETWEEN @P_Ssn_From AND @P_Ssn_To
                     )
              )
              AND
              (
                  @P_Invoice_Group_Id_From IS NULL
                  OR (invg.Invoice_Group_Id
              BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
                     )
              )
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR (inv.Invoice_Num
              BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
                     )
              )
              AND tc.Is_Deleted = 0
              AND tc.Severity IN ( 'E', 'W' )
              AND tc.Process_Type != 'AutoImportDefaults';

        INSERT INTO #tmp_results
        (
            First_Name,
            Last_Name,
            SSN,
            Timecard_Header_Id,
            message
        )
        SELECT first_name AS First_Name,
               last_name AS Last_Name,
               ssn AS SSN,
               timecard_header_id AS Timecard_Header_Id,
               message
        FROM
        (
            SELECT DISTINCT
                   gtn_msg.Invoice_Messages_Id,
                   '' AS first_name,
                   '' AS last_name,
                   '' AS ssn,
                   0 AS timecard_header_id,
                   gtn_msg.Message AS message
            FROM CapsPay.Pr_Invoice_Messages gtn_msg
                JOIN CapsPay.Pr_Invoice_Group invg
                    ON invg.Invoice_Group_Id = gtn_msg.Invoice_Group_Id
                       AND invg.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                       AND ps.Is_Deleted = 0
                JOIN #tmp_consolidated tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
            WHERE (
                      @P_Invoice_Group_Id_From IS NULL
                      OR (invg.Invoice_Group_Id
                  BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
                         )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR (inv.Invoice_Num
                  BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
                         )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR (ps.Ssn
                  BETWEEN @P_Ssn_From AND @P_Ssn_To
                         )
                  )
                  AND
                  (
                      @P_Invoice_Date_From IS NULL
                      OR
                      (
                          invg.Pay_Date >= @P_Invoice_Date_From
                          AND invg.Pay_Date <= @P_Invoice_Date_To
                      )
                  )
                  AND invg.Eor_Id = @P_Eor_Id
                  AND gtn_msg.Is_Deleted = 0
                  AND gtn_msg.Severity IN ( 'E', 'W' )
        ) a;

        SELECT DISTINCT
               First_Name,
               Last_Name,
               SSN,
               Timecard_Header_Id,
               message
        FROM #tmp_results 
		 ORDER BY first_name,last_name,ssn,Timecard_Header_Id,message
    END;

    ELSE
    BEGIN
        INSERT INTO #tmp_results
        (
            First_Name,
            Last_Name,
            SSN,
            Timecard_Header_Id,
            message
        )
        SELECT DISTINCT
               em.First_Name AS first_name,
               em.Last_Name AS last_name,
               em.SSN AS ssn,
               tch.Timecard_Header_Id AS timecard_header_id,
               tc.Compute_Msg AS message
        FROM CapsPay.Pr_Invoice_Group invg
            JOIN CapsPay.Pr_Invoice inv
                ON invg.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND pb.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee eor_emp
                ON eor_emp.Eor_Employee_Id = tch.Eor_Employee_Id
                   AND eor_emp.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master em
                ON em.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                   AND em.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Msgs tc
                ON tch.Timecard_Header_Id = tc.Timecard_Header_Id
                   AND tc.Is_Deleted = 0
        WHERE invg.Invoice_Group_Id = @P_Invoice_Group_Id_From
              AND invg.Eor_Id = @P_Eor_Id
              AND invg.Is_Deleted = 0
              AND tc.Severity IN ( 'E', 'W' )
              AND tc.Process_Type != 'AutoImportDefaults';

        INSERT INTO #tmp_results
        (
            First_Name,
            Last_Name,
            SSN,
            Timecard_Header_Id,
            message
        )
        SELECT DISTINCT
               '' AS first_name,
               '' AS last_name,
               '' AS ssn,
               0 AS timecard_header_id,
               gtn_msg1.Message AS message
        FROM CapsPay.Pr_Invoice_Messages gtn_msg1
            JOIN CapsPay.Pr_Invoice_Group invg
                ON invg.Invoice_Group_Id = gtn_msg1.Invoice_Group_Id
                   AND invg.Is_Deleted = 0
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND ps.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee eor_emp
                ON eor_emp.Eor_Employee_Id = tch.Eor_Employee_Id
                   AND eor_emp.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master em
                ON em.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id
                   AND em.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice_Sheet invps
                ON invps.Eor_Employee_Id = eor_emp.Eor_Employee_Id
                   AND invps.Invoice_Sheet_Id = gtn_msg1.Invoice_Sheet_Id
                   AND invps.Is_Deleted = 0
        WHERE invg.Invoice_Group_Id = @P_Invoice_Group_Id_From
              AND invg.Eor_Id = @P_Eor_Id
              AND gtn_msg1.Is_Deleted = 0
              AND gtn_msg1.Severity IN ( 'E', 'W' );

        SELECT DISTINCT
               First_Name,
               Last_Name,
               SSN,
               Timecard_Header_Id,
               message
        FROM #tmp_results;
    END;
END;
GO
