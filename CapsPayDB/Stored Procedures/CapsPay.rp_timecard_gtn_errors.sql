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
      DECLARE @Sql NVARCHAR(MAX);

      SET @P_Is_Gtn_Process=isnull(@P_Is_Gtn_Process, 0);
	  
	  SET @P_Invoice_Num_To = ISNULL(@P_Invoice_Num_To,@P_Invoice_Num_From);
	  SET @P_Invoice_Group_Id_To = ISNULL(@P_Invoice_Group_Id_To, @P_Invoice_Group_Id_From);
	  SET @P_Batch_Id_To = ISNULL(@P_Batch_Id_To,@P_Batch_Id_From);
	  SET @P_Ssn_To = ISNULL(@P_Ssn_To,@P_Ssn_From);
	  SET @P_Invoice_Date_To = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From);

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF (@P_Is_Gtn_Process = 0)
        BEGIN
            SELECT DISTINCT
                   First_Name,
                   Last_Name,
                   SSN,
                   Timecard_Header_Id,
                   message
            FROM   (SELECT    DISTINCT
                              em.first_name AS first_name,
                              em.last_name AS last_name,
                              em.ssn AS ssn,
                              tch.timecard_header_id AS timecard_header_id,
                              tc.compute_msg AS message
                    FROM      CapsPay.Tc_Timecard_Msgs tc
                    JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc.timecard_header_id
                                                                AND tch.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                                 AND eor_emp.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                                   AND em.is_deleted = 0
                    JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
                    JOIN      CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                    JOIN      CapsPay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
                    JOIN      CapsPay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                            AND cl_emp.is_deleted = 0
                    JOIN      CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                    LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON tch.client_prod_job_num_id = cpjn.client_prod_job_num_id
                                                                     AND cpjn.is_deleted = 0
					LEFT JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id and inv.is_deleted=0
                    WHERE     (@P_Batch_Id_From IS NULL
                                OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                              AND (@P_Ssn_From IS NULL
                                    OR (cl_emp.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                              AND (@P_Client_Id IS NULL
                                    OR (Cl.client_id IN (SELECT *
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (Proj.project_id IN (SELECT *
                                                            FROM   #tmp_project_id)))
                              AND (@P_Client_Prod_Job_Num_Id IS NULL
                                    OR (cpjn.prod_job_num IN (SELECT *
                                                              FROM   #tmp_client_prod_job_num_id)))
                              AND cl.eor_id = @P_Eor_Id
                              AND tc.is_deleted = 0
							  and(@P_Batch_Id_From is not null OR
							      @P_Ssn_From is not null OR
								  @P_Client_Id is not null or
								  @P_Project_Id is not null or
								  @P_Client_Prod_Job_Num_Id is not null)
							  and inv.Invoice_Id is null
                              --AND (pb.invoice_id IS NULL or inv.Invoice_Id is null)
                              AND tc.severity IN ('E','W')
							  AND tc.process_type != 'AutoImportDefaults'
                              AND isnull(@P_Invoice_Group_Id_From, 0) = 0
							  AND ISNULL(@P_Invoice_Num_From,0)=0
							  AND ISNULL(@P_Invoice_Date_From,'')=''
                    UNION ALL
                    SELECT    DISTINCT
							  em.first_name AS first_name,
                              em.last_name AS last_name,
                              em.ssn AS ssn,
                              tch.timecard_header_id AS timecard_header_id,
                              tc.compute_msg AS message
                    FROM      CapsPay.Tc_Timecard_Msgs tc
                    JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc.timecard_header_id
                                                                AND tch.is_deleted = 0
                    JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
                    JOIN      CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                        AND inv.is_deleted = 0
                    JOIN      CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                                               AND invg.is_deleted = 0
                    JOIN      CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = tch.eor_employee_id
                                                            AND ee.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = ee.eor_employee_master_id
                                                                   AND em.is_deleted = 0
                    JOIN      CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
                    LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON tch.client_prod_job_num_id = cpjn.client_prod_job_num_id
                                                                     AND cpjn.is_deleted = 0
                    WHERE     (@P_Batch_Id_From IS NULL
                                OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                              AND (@P_Ssn_From IS NULL
                                    OR (em.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                              AND (@P_Client_Id IS NULL
                                    OR (Cl.client_id IN (SELECT *
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR (Proj.project_id IN (SELECT *
                                                            FROM   #tmp_project_id)))
                              AND (@P_Client_Prod_Job_Num_Id IS NULL
                                    OR (cpjn.prod_job_num IN (SELECT *
                                                              FROM   #tmp_client_prod_job_num_id)))
                              AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (invg.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                              AND (@P_Invoice_Num_From IS NULL
                                    OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                              AND cl.eor_id = @P_Eor_Id
                              AND tc.is_deleted = 0
                              AND tc.severity IN ('E','W')
							  AND tc.process_type != 'AutoImportDefaults'
                    UNION ALL
                    SELECT First_Name AS First_Name,
                           Last_Name AS Last_Name,
                           SSN AS SSN,
                           Timecard_Header_Id AS Timecard_Header_Id,
                           message
                    FROM   (SELECT    DISTINCT
                                      gtn_msg.invoice_messages_id,
                                      '' AS first_name,
                                      '' AS last_name,
                                      '' AS ssn,
                                      0 AS timecard_header_id,
                                      gtn_msg.message AS message
                            FROM      CapsPay.Pr_Invoice_Messages gtn_msg
                            JOIN      CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = gtn_msg.invoice_group_id
                                                                       AND invg.is_deleted = 0
                            JOIN      CapsPay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                                                AND inv.is_deleted = 0
                            JOIN      CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = invg.invoice_group_id
                                                                 AND ps.is_deleted = 0
                            JOIN      CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                        AND tch.is_deleted = 0
                            JOIN      CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                                         AND eor_emp.is_deleted = 0
                            JOIN      CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                                           AND em.is_deleted = 0
                            JOIN      CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                             AND pb.is_deleted = 0
                            JOIN      CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                 AND proj.is_deleted = 0
                            JOIN      CapsPay.Cl_Client cl ON cl.client_id = invg.client_id
                                                              AND cl.is_deleted = 0
                            LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON tch.client_prod_job_num_id = cpjn.client_prod_job_num_id
                                                                             AND cpjn.is_deleted = 0						
							WHERE     (@P_Batch_Id_From IS NULL
                                        OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                      AND (@P_Invoice_Group_Id_From IS NULL
                                            OR (invg.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                      AND (@P_Invoice_Num_From IS NULL
                                            OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                                      AND (@P_Ssn_From IS NULL
                                            OR (ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                                      AND (@P_Client_Id IS NULL
                                            OR (Cl.client_id IN (SELECT *
                                                                 FROM   #tmp_client_id)))
                                      AND (@P_Project_Id IS NULL
                                            OR (Proj.project_id IN (SELECT *
                                                                    FROM   #tmp_project_id)))
                                      AND (@P_Client_Prod_Job_Num_Id IS NULL
                                            OR (cpjn.prod_job_num IN (SELECT *
                                                                      FROM   #tmp_client_prod_job_num_id)))
                                      AND (@P_Invoice_Date_From IS NULL
                                            OR (invg.pay_date >= @P_Invoice_Date_From
                                                AND invg.pay_date <= @P_Invoice_Date_To))
                                      AND invg.eor_id = @P_Eor_Id
                                      AND gtn_msg.is_deleted = 0
                                      AND gtn_msg.severity IN ('E','W')) a)b
        END
      ELSE
        BEGIN
            SELECT b.first_name,b.last_name,b.ssn,b.timecard_header_id,b.message FROM (
			SELECT DISTINCT
                   em.first_name AS first_name,
                   em.last_name AS last_name,
                   em.ssn AS ssn,
                   tch.timecard_header_id AS timecard_header_id,
                   tc.compute_msg AS message
            FROM   CapsPay.Pr_Invoice_Group invg
            JOIN   CapsPay.Pr_Invoice inv ON invg.invoice_group_id = inv.invoice_group_id
                                             AND inv.is_deleted = 0
            JOIN   CapsPay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                          AND pb.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                     AND tch.is_deleted = 0
            JOIN   CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                      AND eor_emp.is_deleted = 0
            JOIN   CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                        AND em.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Msgs tc ON tch.timecard_header_id = tc.timecard_header_id
                                                  AND tc.is_deleted = 0
            WHERE  invg.invoice_group_id = @P_Invoice_Group_Id_From AND
             inv.Invoice_Num=@P_Invoice_Num_From
                   AND invg.eor_id = @P_Eor_Id
                   AND invg.is_deleted = 0
                   AND tc.severity IN ('E','W')
				   AND tc.process_type != 'AutoImportDefaults'
            UNION ALL
            SELECT DISTINCT
                   '' AS first_name,
                   '' AS last_name,
                   '' AS ssn,
                   0 AS timecard_header_id,
                   gtn_msg1.message AS message
            FROM   CapsPay.Pr_Invoice_Messages gtn_msg1
            JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = gtn_msg1.invoice_group_id
                                                    AND invg.is_deleted = 0
            JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.invoice_group_id = invg.invoice_group_id
                                              AND ps.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND tch.is_deleted = 0
            JOIN   CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                      AND eor_emp.is_deleted = 0
            JOIN   CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                        AND em.is_deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice_Sheet invps ON invps.Eor_Employee_Id = eor_emp.Eor_Employee_Id AND invps.Invoice_Sheet_Id = gtn_msg1.Invoice_Sheet_Id AND invps.Is_Deleted=0
			WHERE  invg.invoice_group_id = @P_Invoice_Group_Id_From
                   AND invg.eor_id = @P_Eor_Id
                   AND gtn_msg1.is_deleted = 0
                   AND gtn_msg1.severity IN ('E','W')) b
        END
  END;

GO 
