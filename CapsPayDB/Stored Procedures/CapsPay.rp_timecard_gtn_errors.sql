SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
--CREATE PROCEDURE [CapsPay].[rp_timecard_gtn_errors] 
CREATE OR ALTER PROCEDURE [CapsPay].[rp_timecard_gtn_errors_CPY_215] 
	@P_Client_Id              VARCHAR(MAX),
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
      DECLARE @Is_Running_for_Invoice_Group_Id BIT = 0
      DECLARE @Is_TimecardHeader_Empty_By_SSN BIT = 0

      SET @P_Is_Gtn_Process=ISNULL(@P_Is_Gtn_Process, 0);
	  
	  SET @P_Invoice_Num_To = ISNULL(@P_Invoice_Num_To,@P_Invoice_Num_From);
	  SET @P_Invoice_Group_Id_To = ISNULL(@P_Invoice_Group_Id_To, @P_Invoice_Group_Id_From);
	  SET @P_Batch_Id_To = ISNULL(@P_Batch_Id_To,@P_Batch_Id_From);
	  SET @P_Ssn_To = ISNULL(@P_Ssn_To,@P_Ssn_From);
	  SET @P_Invoice_Date_To = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From);

	  IF(
	  		@P_Invoice_Group_Id_From		IS NOT NULL 
	  		AND @P_Client_Id				IS NULL 
	  		AND @P_Project_Id				IS NULL 
	  		AND @P_Client_Prod_Job_Num_Id	IS NULL 
	  		AND @P_Invoice_Num_From			IS NULL 
	  		AND @P_Invoice_Num_To			IS NULL 
	  		AND @P_Batch_Id_From			IS NULL 
	  		AND @P_Batch_Id_To				IS NULL 
	  		AND @P_Ssn_From					IS NULL 
	  		AND @P_Ssn_To					IS NULL 
	  		AND @P_Invoice_Date_From		IS NULL 
	  		AND @P_Invoice_Date_To			IS NULL
	  )
	  BEGIN
		SET @Is_Running_for_Invoice_Group_Id = 1
	  END

      DROP TABLE IF EXISTS #tmp_client_id;

      DROP TABLE IF EXISTS #tmp_project_id;

      DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;

      DROP TABLE IF EXISTS #tmp_consolidated;
	  
      DROP TABLE IF EXISTS #tmp_timecard_header_ids_by_ssn

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        );

    SET @Sql = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '''   
              + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ''' UNION ALL Select ''')   
              + '''';

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_consolidated
	  (
			Eor_Employee_Id		INT,
	  		timecard_header_id  BIGINT,
	  		Project_Employee_Id	INT,
			Invoice_Id			BIGINT,
			Project_Id			INT,
			Pay_Sheet_Id		BIGINT
	  );

	  CREATE TABLE #tmp_timecard_header_ids_by_ssn
	  (
	  		timecard_header_id  BIGINT
	  );

	  /* Find out if TimecardHeader has records linked to the given SSN numbers */
	  IF @P_Ssn_From IS NOT NULL
	  BEGIN
		INSERT INTO #tmp_timecard_header_ids_by_ssn
			(
				timecard_header_id
			)
		SELECT 
			timecard_header_id 
		FROM CapsPay.Tc_Timecard_Header tch	
		JOIN CapsPay.Em_Project_Employee proj_emp 
			ON proj_emp.project_employee_id = tch.project_employee_id
				AND proj_emp.is_deleted = 0
		JOIN CapsPay.Em_Employee cl_emp 
			ON cl_emp.employee_id = proj_emp.employee_id
				AND cl_emp.is_deleted = 0                  
		WHERE	
			cl_emp.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To
		UNION 
		SELECT 
			timecard_header_id 
		FROM CapsPay.Tc_Timecard_Header tch							
		JOIN CapsPay.Eo_Eor_Employee ee
			ON ee.Eor_Employee_Id = tch.Eor_Employee_Id
				AND ee.Is_Deleted = 0
		JOIN CapsPay.Eo_Eor_Employee_Master em
			ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
				AND em.Is_Deleted = 0							
		WHERE	
			em.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To;

		CREATE NONCLUSTERED INDEX IX_#tmp_timecard_header_ids_by_ssn ON #tmp_timecard_header_ids_by_ssn (timecard_header_id);

		IF NOT EXISTS(SELECT timecard_header_id FROM #tmp_timecard_header_ids_by_ssn)
		BEGIN
			SET @Is_TimecardHeader_Empty_By_SSN = 1;
		END;

	  END;

      IF (@P_Is_Gtn_Process = 0)
        BEGIN
			IF(@Is_TimecardHeader_Empty_By_SSN = 0)
			BEGIN
				IF @Is_Running_for_Invoice_Group_Id = 1 
					BEGIN	
						INSERT INTO #tmp_consolidated
						(
							Eor_Employee_Id,
							timecard_header_id,
							Project_Employee_Id,
							Invoice_Id,
							Project_Id,
							Pay_Sheet_Id
						)
						SELECT DISTINCT
							   tch.Eor_Employee_Id,
							   tch.Timecard_Header_Id AS timecard_header_id,
							   tch.Project_Employee_Id,
							   pb.Invoice_Id,
							   pb.Project_Id,              
							   tch.Pay_Sheet_Id					
							FROM CapsPay.Tc_Timecard_Header tch		
							JOIN CapsPay.Pa_Batch pb
								ON pb.Batch_Id = tch.Batch_Id
								   AND pb.Is_Deleted = 0
							JOIN CapsPay.Cl_Project proj
								ON proj.Project_Id = pb.Project_Id
									AND proj.Is_Deleted = 0
							JOIN CapsPay.Cl_Client cl
								ON cl.Client_Id = proj.Client_Id
									AND cl.Is_Deleted = 0
							JOIN CapsPay.Pr_Invoice inv 
								ON inv.invoice_id = pb.invoice_id
									AND inv.is_deleted = 0
							JOIN CapsPay.Pr_Invoice_Group invg 
								ON invg.invoice_group_id = inv.invoice_group_id
									AND invg.is_deleted = 0				
							WHERE 
								(
									@P_Invoice_Group_Id_From IS NULL
										OR (
												invg.invoice_group_id 
													BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
											)
								)
								AND cl.Eor_Id = @P_Eor_Id
								AND tch.Is_Deleted = 0;
					END
					ELSE
					BEGIN
						INSERT INTO #tmp_consolidated
						(
							Eor_Employee_Id,
							timecard_header_id,
							Project_Employee_Id,
							Invoice_Id,
							Project_Id,
							Pay_Sheet_Id
						)
						SELECT DISTINCT
							tch.Eor_Employee_Id,
							tch.Timecard_Header_Id AS timecard_header_id,
							tch.Project_Employee_Id,
							pb.Invoice_Id,
							pb.Project_Id,              
							tch.Pay_Sheet_Id				
						FROM CapsPay.Tc_Timecard_Header tch		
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
						WHERE 
							(
								@P_Batch_Id_From IS NULL
								OR 
									(
										pb.Batch_Id	BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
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
							AND
							(
									@P_Ssn_From IS NULL
									OR (tch.Timecard_Header_Id IN
											(
												SELECT timecard_header_id FROM #tmp_timecard_header_ids_by_ssn
											)
										)
							)
							AND cl.Eor_Id = @P_Eor_Id
							AND tch.Is_Deleted = 0;					
				END;

				CREATE NONCLUSTERED INDEX IX_#tmp_consolidated ON #tmp_consolidated (Pay_Sheet_Id, Invoice_id)
			END;


            SELECT DISTINCT
                   First_Name,
                   Last_Name,
                   SSN,
                   Timecard_Header_Id,
                   message
            FROM   (SELECT    
                              em.first_name AS first_name,
                              em.last_name AS last_name,
                              em.ssn AS ssn,
                              tch.timecard_header_id AS timecard_header_id,
                              tc.compute_msg AS message
                    FROM      CapsPay.Tc_Timecard_Msgs tc
                    JOIN      #tmp_consolidated tch ON tch.timecard_header_id = tc.Timecard_Header_Id
                    JOIN      CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                                 AND eor_emp.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                                   AND em.is_deleted = 0
                    JOIN      CapsPay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
                    JOIN      CapsPay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                            AND cl_emp.is_deleted = 0
					LEFT JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = tch.Invoice_Id and inv.is_deleted=0
                    WHERE     (@P_Ssn_From IS NULL
                                    OR (cl_emp.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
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
                    SELECT    
							  em.first_name AS first_name,
                              em.last_name AS last_name,
                              em.ssn AS ssn,
                              tch.timecard_header_id AS timecard_header_id,
                              tc.compute_msg AS message
                    FROM      CapsPay.Tc_Timecard_Msgs tc
                    JOIN      #tmp_consolidated tch ON tch.timecard_header_id = tc.Timecard_Header_Id
                    JOIN      CapsPay.Pr_Invoice inv ON inv.invoice_id = tch.invoice_id
                                                        AND inv.is_deleted = 0
                    JOIN      CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                                               AND invg.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = tch.eor_employee_id
                                                            AND ee.is_deleted = 0
                    JOIN      CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = ee.eor_employee_master_id
                                                                   AND em.is_deleted = 0
                    WHERE     (@P_Ssn_From IS NULL
                                    OR (em.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                              AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (invg.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                              AND (@P_Invoice_Num_From IS NULL
                                    OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                              AND tc.is_deleted = 0
                              AND tc.severity IN ('E','W')
							  AND tc.process_type != 'AutoImportDefaults'
                    UNION ALL
                    SELECT First_Name AS First_Name,
                           Last_Name AS Last_Name,
                           SSN AS SSN,
                           Timecard_Header_Id AS Timecard_Header_Id,
                           message
                    FROM   (SELECT    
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
                            JOIN      #tmp_consolidated	tch ON tch.pay_sheet_id = ps.pay_sheet_id 
							WHERE     (@P_Invoice_Group_Id_From IS NULL
                                            OR (invg.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                      AND (@P_Invoice_Num_From IS NULL
                                            OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                                      AND (@P_Ssn_From IS NULL
                                            OR (ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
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
            WHERE  invg.invoice_group_id = @P_Invoice_Group_Id_From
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
        END;
  END;

GO 
