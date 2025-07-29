CREATE PROCEDURE [CapsPay].[rp_register_state_summary] @P_Office                 TINYINT,
                                                       @P_Client_Id              VARCHAR(Max),
                                                       @P_Project_Id             VARCHAR(Max),
                                                       @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                                       @P_Invoice_Group_From     BIGINT,
                                                       @P_Invoice_Group_To       BIGINT,
                                                       @P_Invoice_From           BIGINT,
                                                       @P_Invoice_To             BIGINT,
                                                       @P_Batch_From             BIGINT,
                                                       @P_Batch_To               BIGINT,
                                                       @P_Ssn_From               VARCHAR(10),
                                                       @P_Ssn_To                 VARCHAR(10),
                                                       @P_Invoice_Date_From      DATE,
                                                       @P_Invoice_Date_To        DATE,
                                                       @P_Work_Date_From         DATE,
                                                       @P_Work_Date_To           DATE,
                                                       @P_Check_Date_From        DATE,
                                                       @P_Check_Date_To          DATE,
                                                       @P_Aggregate_By           VARCHAR(50),
                                                       @P_Eor                    TINYINT,
                                                       @P_Is_Gtn_Process         BIT,
													   @P_Union_Local_Id         VARCHAR(MAX),
										               @P_Contract_Id			  VARCHAR(MAX)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  IF @P_Client_Prod_Job_Num_Id=''
		SET @P_Client_Prod_Job_Num_Id=NULL

      DECLARE @Sql NVARCHAR(Max);

      -- Temp tables   
      DROP TABLE IF EXISTS #tmpkeys;

      DROP TABLE IF EXISTS #tmp_gross_lines;

      DROP TABLE IF EXISTS #tmp_tcg_work_date_pay_sheets;

      DROP TABLE IF EXISTS #tmp_tcg_cpjn_pay_sheets;
	  
      DROP TABLE IF EXISTS #tmp_client_id;

      DROP TABLE IF EXISTS #tmp_project_id;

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
		
	  DROP TABLE IF EXISTS #tmp_client_prod_job_num_id;
      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        );

      IF @P_Client_Prod_Job_Num_Id != ''
        BEGIN
            SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
                     + REPLACE(''''+@P_Client_Prod_Job_Num_Id+'''', ',', ' UNION ALL Select ');
        END
      ELSE
        BEGIN
            INSERT INTO #tmp_client_prod_job_num_id
            SELECT @P_Client_Prod_Job_Num_Id;
        END;

      EXEC sp_executesql
        @Sql;

	  DROP TABLE IF EXISTS #tmp_union_local_id;
      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        );
      
      SET @Sql = 'INSERT INTO #tmp_union_local_id Select '
                 + Replace( @P_Union_Local_Id, ',', ' UNION ALL Select ' );
      
      EXEC Sp_executesql
        @Sql;
	  
	  DROP TABLE IF EXISTS #tmp_contract_id;   
      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );
      
      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + Replace(@P_Contract_Id, ',', ' UNION ALL Select ');
      
      EXEC Sp_executesql
        @Sql;
	  
	  DROP TABLE IF EXISTS #tmpkeys;
      CREATE TABLE #tmpkeys
        (
           pay_sheet_id       BIGINT
        );
	  
	  DROP TABLE IF EXISTS #tmp_gross_lines;
      CREATE TABLE #tmp_gross_lines
        (
           timecard_header_id     BIGINT,
           eor_employee_id        INT,
           client_prod_job_num_id INT,
           work_start_date        DATE,
           work_state             VARCHAR(20),
           pay_units              DECIMAL(9, 2),
           pay_amount             DECIMAL(20, 6),
           pay_type_id            INT,
           is_taxable             BIT,
           pay_sheet_id           INT,
           location_id            INT,
           occ_description        VARCHAR(255),
           calc_rate              DECIMAL(16, 6),
           work_end_date          DATE,
           union_local_id         INT
        );

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(timecard_header_id);
				
	  DROP TABLE IF EXISTS #tmp_tcg_work_date_pay_sheets;
      CREATE TABLE #tmp_tcg_work_date_pay_sheets
        (
           pay_sheet_id INT
        );

      CREATE INDEX Ix_#tmp_tcg_work_date_pay_sheets_pay_sheet_id
        ON #tmp_tcg_work_date_pay_sheets(pay_sheet_id);

	  DROP TABLE IF EXISTS #tmp_tcg_cpjn_pay_sheets;
      CREATE TABLE #tmp_tcg_cpjn_pay_sheets
        (
           pay_sheet_id INT
        );

      CREATE INDEX Ix_#tmp_tcg_cpjn_pay_sheets_pay_sheet_id
        ON #tmp_tcg_cpjn_pay_sheets(pay_sheet_id);

      IF (@P_Is_Gtn_Process = 1)
        BEGIN
            --Gross INSERT
            INSERT INTO #tmp_gross_lines          
			SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                    tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    tcg.g_gross AS pay_amount,
                                    tcg.pay_type_id,
                                    tcg.is_taxable,
                                    ps.pay_sheet_id,
                                    loc.location_id,
                                    sched_occ.[description] AS occ_desc,
                                    tcg.g_calc_pay_rate AS calc_rate,
                                    isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                                    un.union_local_id									
                    FROM            Capspay.Tc_Timecard_Header tch (Nolock)
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd (Nolock) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                            AND tcd.is_deleted = 0
                    INNER JOIN      CapsPay.vw_tc_timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                              AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                              AND tcg.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project proj (Nolock) ON proj.project_id = pb.project_id
                                                                        AND proj.is_deleted = 0
                    LEFT JOIN       Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                    LEFT JOIN       Capspay.Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                            AND ig.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ (Nolock) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                          AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (Nolock) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                         AND sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched (Nolock) ON sched.schedule_id = sched_occ.schedule_id
                                                                          AND sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                                     AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc (Nolock) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                        AND loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                          AND un.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                        AND ps.is_deleted = 0
                    WHERE           tch.is_deleted = 0
					AND ps.invoice_group_id = @P_Invoice_Group_From;

                    --Expenses INSERT
                    INSERT INTO #tmp_gross_lines
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    tce.expense_date AS Work_Start_Date,
                                    loc.loc_state AS work_state,
                                    tce.expense_quantity AS pay_units,
                                    tce.expense_amount AS pay_amount,
                                    tce.pay_type_id,
                                    tce.is_taxable,
                                    ps.pay_sheet_id,
                                    loc.location_id,
                                    sched_occ.[description] AS occ_desc,
                                    tce.expense_rate AS calc_rate,
                                    tce.expense_date AS Work_End_Date,
                                    un.union_local_id
                    FROM            Capspay.Tc_Timecard_Header tch (Nolock)
                    INNER JOIN      CapsPay.vw_tc_expense tce (Nolock) ON tce.timecard_header_id = tch.timecard_header_id
                                                                       AND tce.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project proj (Nolock) ON proj.project_id = pb.project_id
                                                                        AND proj.is_deleted = 0
                    LEFT JOIN       Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                    LEFT JOIN       Capspay.Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                            AND ig.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ (Nolock) ON occ.occupation_id = tch.occupation_id
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (Nolock) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                         AND sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched (Nolock) ON sched.schedule_id = sched_occ.schedule_id
                                                                          AND sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                                     AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc (Nolock) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                        AND loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = tch.union_local_id
                                                                          AND un.is_deleted = 0
                    INNER JOIN      Capspay.As_Expense_Definition exp_def (Nolock) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                      AND exp_def.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                        AND ps.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND tch.timecard_type_id != 5
									AND ps.invoice_group_id = @P_Invoice_Group_From;

                    --Other Pay INSERT
                    INSERT INTO #tmp_gross_lines
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                    tco.other_pay_date AS Work_Start_Date,
                                    loc.loc_state AS work_state,
                                    tco.other_pay_quantity AS pay_units,
                                    tco.other_pay_total_gross AS pay_amount,
                                    tco.pay_type_id,
                                    is_taxable AS is_taxable,
                                    ps.pay_sheet_id,
                                    loc.location_id,
                                    sched_occ.[description] AS occ_desc,
                                    tco.other_pay_rate AS calc_rate,
                                    tco.other_pay_date AS Work_End_Date,
                                    un.union_local_id
                    FROM            Capspay.Tc_Timecard_Header tch (Nolock)
                    INNER JOIN      CapsPay.vw_Tc_Other_Pay tco (Nolock) ON tco.timecard_header_id = tch.timecard_header_id
                                                                         AND tco.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project proj (Nolock) ON proj.project_id = pb.project_id
                                                                        AND proj.is_deleted = 0
                    LEFT JOIN       Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                    LEFT JOIN       Capspay.Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = inv.invoice_group_id
                                                                            AND ig.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ (Nolock) ON occ.occupation_id = tch.occupation_id
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ (Nolock) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                         AND sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched (Nolock) ON sched.schedule_id = sched_occ.schedule_id
                                                                          AND sched.is_deleted = 0
                    LEFT JOIN       Capspay.Cl_Project_Location proj_loc (Nolock) ON proj_loc.project_location_id = tch.project_location_id
                                                                                     AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc (Nolock) ON loc.location_id = proj_loc.location_id
                                                                        AND loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = tch.union_local_id
                                                                          AND un.is_deleted = 0
                    INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def (Nolock) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                              AND other_pay_def.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                        AND ps.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND tch.timecard_type_id != 5
									AND ps.invoice_group_id = @P_Invoice_Group_From;

            INSERT INTO #tmpkeys
                        (pay_sheet_id)
            SELECT DISTINCT
                   pay_sheet_id
            FROM   #tmp_gross_lines;
        END
      ELSE IF (@P_Is_Gtn_Process = 0)
        BEGIN
			--pay sheets for given parameters
			DROP TABLE IF EXISTS #tmp_consolidated;
			SELECT DISTINCT
				   ps.Pay_Sheet_Id,
				   tch.Union_Local_Id,
				   pb.Client_Prod_Job_Num_Id,
				   tch.Contract_Id,
				   tch.Timecard_Header_Id,
				   pb.Client_Prod_Job_Num_Id AS batch_client_prod_job_num_id,
				   proj.Client_Prod_Job_Num_Id AS proj_client_prod_job_num_id,
				   tch.Client_Prod_Job_Num_Id AS tch_Client_Prod_Job_Num_Id
			INTO		#tmp_consolidated
			FROM		CapsPay.Pr_Invoice_Group ig
			INNER JOIN	CapsPay.Pr_Invoice inv ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
													AND inv.Is_Deleted = 0
			INNER JOIN	CapsPay.Pa_Batch pb ON inv.Invoice_Id = pb.Invoice_Id
												AND pb.Is_Deleted = 0
			INNER JOIN	CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
													AND ps.Is_Deleted = 0
			INNER JOIN	CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id
													AND proj.Is_Deleted = 0
			INNER JOIN	CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id
												AND cl.Is_Deleted = 0
			INNER JOIN	CapsPay.Ax_Office ofc ON pb.Office_Id = ofc.Office_Id
												AND ofc.Is_Deleted = 0
			INNER JOIN	CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
															AND tch.Is_Deleted = 0
			WHERE ig.Eor_Id = @P_Eor
				  AND
				  (
					  @P_Invoice_Group_From IS NULL
					  OR (
							ig.Invoice_Group_Id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To
						 )
				  )
				  AND
				  (
					  @P_Invoice_From IS NULL
					  OR (
							inv.Invoice_Num BETWEEN @P_Invoice_From AND @P_Invoice_To
						 )
				  )
				  AND
				  (
					  @P_Batch_From IS NULL
					  OR (
							pb.Batch_Id BETWEEN @P_Batch_From AND @P_Batch_To
						 )
				  )
				  AND
				  (
					  @P_Ssn_From IS NULL
					  OR (
							ps.Ssn BETWEEN @P_Ssn_From AND @P_Ssn_To
						 )
				  )
				  AND
				  (
					  @P_Office IS NULL
					  OR 
					  (
						ofc.Office_Id = @P_Office
					  )
				  )
				  AND
				  (
					  @P_Client_Id IS NULL
					  OR (
							cl.Client_Id IN
							  (
								  SELECT client_id FROM #tmp_client_id
							  )
						 )
				  )
				  AND
				  (
					  @P_Project_Id IS NULL
					  OR (
							proj.Project_Id IN
							  (
								  SELECT project_id FROM #tmp_project_id
							  )
						 )
				  )
				  AND
				  (
					  @P_Invoice_Date_From IS NULL
					  OR (
							ig.Pay_Date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
						 )
				  )
				  AND
				  (
					  @P_Check_Date_From IS NULL
					  OR (
							ps.Pay_Date BETWEEN @P_Check_Date_From AND @P_Check_Date_To
						 )
				  )
				  AND
				  (
					  ig.Is_Sent_To_Accounting = 1
					  OR
					  (
						  (
							  @P_Invoice_Group_From IS NOT NULL
							  AND @P_Invoice_Group_From = @P_Invoice_Group_To
						  )
						  OR
						  (
							  @P_Invoice_From IS NOT NULL
							  AND @P_Invoice_From = @P_Invoice_To
						  )
						  OR
						  (
							  @P_Batch_From IS NOT NULL
							  AND @P_Batch_From = @P_Batch_To
						  )
					  )
				  )
				  AND ig.Is_Deleted = 0;

			CREATE INDEX Ix_#tmp_consolidated_Timecard_Header_Id
					ON #tmp_consolidated (Timecard_Header_Id);
			   
            INSERT INTO #tmpkeys
            SELECT DISTINCT
                   pay_sheet_id
            FROM   (
						SELECT tmp.Pay_Sheet_Id
						FROM CapsPay.vw_Tc_Timecard_Gross tcg
							JOIN #tmp_consolidated tmp
								ON tmp.Timecard_Header_Id = tcg.Timecard_Header_Id	
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, tmp.batch_client_prod_job_num_id, tmp.proj_client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE	   tcg.Is_Deleted = 0  	
							   AND (@P_Union_Local_Id IS NULL
							        OR (tcg.Union_Local_Id IN (SELECT union_local_id
															FROM   #tmp_union_local_id)))
							   AND (@P_Contract_Id IS NULL
								    OR (tcg.Contract_Id IN (SELECT contract_id
                                							FROM   #tmp_contract_id)))
							   AND (@P_Work_Date_From IS NULL
                                     OR Tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                               AND (@P_Client_Prod_Job_Num_Id IS NULL
                                     OR Cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                                              FROM   #tmp_client_prod_job_num_id))								
                    UNION
                    SELECT     tmp.pay_sheet_id
					FROM CapsPay.vw_Tc_Expense tcg
						JOIN #tmp_consolidated tmp
							ON tmp.Timecard_Header_Id = tcg.Timecard_Header_Id
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, tmp.batch_client_prod_job_num_id, tmp.proj_client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE      tcg.Is_Deleted = 0				
							   AND (@P_Union_Local_Id IS NULL
							        OR (tmp.Union_Local_Id IN (SELECT union_local_id
															FROM   #tmp_union_local_id)))
							   AND (@P_Contract_Id IS NULL
								    OR (tmp.Contract_Id IN (SELECT contract_id
                                							FROM   #tmp_contract_id)))
                               AND (@P_Work_Date_From IS NULL
                                     OR Tcg.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                               AND (@P_Client_Prod_Job_Num_Id IS NULL
                                     OR Cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                                              FROM   #tmp_client_prod_job_num_id))
                    UNION
                    SELECT     tmp.pay_sheet_id
					FROM CapsPay.vw_Tc_Other_Pay tcg
						JOIN #tmp_consolidated tmp
							ON tmp.Timecard_Header_Id = tcg.Timecard_Header_Id
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(tmp.client_prod_job_num_id, tmp.batch_client_prod_job_num_id, tmp.proj_client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE      tcg.Is_Deleted = 0	
							   AND (@P_Union_Local_Id IS NULL
							        OR (tmp.Union_Local_Id IN (SELECT union_local_id
															FROM   #tmp_union_local_id)))
							   AND (@P_Contract_Id IS NULL
								    OR (tmp.Contract_Id IN (SELECT contract_id
                                							FROM   #tmp_contract_id)))
							   AND (@P_Work_Date_From IS NULL
                                     OR Tcg.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                               AND (@P_Client_Prod_Job_Num_Id IS NULL
                                     OR Cpjn.prod_job_num IN (SELECT *
                                                              FROM   #tmp_client_prod_job_num_id))
															
                   ) AS a;

            --Gross
            INSERT INTO #tmp_gross_lines           
					SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                    Tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    Tcg.g_gross AS Pay_amount,
                                    tcg.pay_type_id,
                                    Tcg.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                                    isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                                    un_local.union_local_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcd.is_deleted = 0
                    INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                                     AND Tcg.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
                                                                 AND Occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = COALESCE(Tcg.project_location_id, Tcd.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = COALESCE(Proj_loc.location_id, Tcd.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0;                   
					
            --Hour card expenses with no timecard day
			INSERT INTO #tmp_gross_lines
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tcg.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    tcg.work_start_date AS Work_Start_Date,
                                    Tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    Tcg.g_gross AS Pay_amount,
                                    tcg.pay_type_id,
                                    Tcg.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    COALESCE(tcg.pay_rate, tch.pay_rate) AS pay_rate,
                                    tcg.work_end_date AS Work_End_Date,
                                    un_local.union_local_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcg.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
                                                                 AND Occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Tcg.project_location_id
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = Proj_loc.location_id
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND Tcg.timecard_day_id IS NULL;

            --Expenses
            INSERT INTO #tmp_gross_lines
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tce.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    tce.expense_date AS Work_Start_Date,
                                    Loc.loc_state AS Work_state,
                                    tce.expense_quantity AS pay_units,
                                    Tce.expense_amount AS Pay_amount,
                                    tce.pay_type_id,
                                    Tce.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tce.expense_rate AS Pay_rate,
                                    Tce.expense_date AS Work_end_date,
                                    un_local.union_local_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      CapsPay.vw_tc_expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                              AND Tce.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                                 AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = isnull(Tce.project_location_id, Tch.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = COALESCE(Tce.location_id, Proj_loc.location_id, Tch.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = tch.union_local_id
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND isnull(Tch.timecard_type_id, 0) != 5;
            --Other Pay
            INSERT INTO #tmp_gross_lines
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    Tch.client_prod_job_num_id AS Client_prod_job_num_id,
                                    Tco.other_pay_date AS Work_start_date,
                                    Loc.loc_state AS Work_state,
                                    Tco.other_pay_quantity AS Pay_units,
                                    Tco.other_pay_total_gross AS Pay_amount,
                                    tco.pay_type_id,
                                    is_taxable AS Is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tco.other_pay_rate AS Pay_rate,
                                    Tco.other_pay_date AS Work_end_date,
                                    un_local.union_local_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmpkeys ON #tmpkeys.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                                AND Tco.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                                 AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Tch.project_location_id
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = Proj_loc.location_id
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = tch.union_local_id
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND isnull(Tch.timecard_type_id, 0) != 5;								
        END;

      --  taxable and non-taxable gross earnings by Work State
      SELECT     tcg.work_state,
                 SUM(CASE
                       WHEN iif(emp.employee_type_id = 2, 1, 0) = 0
                            AND isnull(tcg.is_taxable, 1) = 1 THEN
                         isnull(ROUND(tcg.pay_amount, 2), 0)
                       ELSE
                         0
                     END) AS taxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         isnull(ROUND(tcg.pay_amount, 2), 0)
                       ELSE
                         0
                     END) AS nontaxable_gross,
                 SUM(CASE
                       WHEN iif(emp.employee_type_id = 2, 1, 0) = 1
                            AND isnull(tcg.is_taxable, 1) = 1 THEN
                         isnull(ROUND(tcg.pay_amount, 2), 0)
                       ELSE
                         0
                     END) AS corporate_gross,
                 SUM(isnull(ROUND(tcg.pay_amount, 2), 0)) AS total_gross
      FROM       #tmpkeys
      INNER JOIN #tmp_gross_lines tcg ON #tmpkeys.pay_sheet_id = tcg.pay_sheet_id
      LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                AND emp.is_deleted = 0
      GROUP      BY
        tcg.work_state
      ORDER      BY
        tcg.work_state;
  END;
