SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_transaction_audit_fees] @P_Client_Id              VARCHAR(MAX),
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
                                                       @P_Aggregate_By           VARCHAR(50),
                                                       @P_Eor_Id                 TINYINT,
                                                       @P_User_Id                INT,
													   @P_Is_Gtn_Process         BIT,
													   @P_Is_Gtn				 BIT,
													   @P_ReportId				 INT
AS
 BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
      DECLARE @Sql NVARCHAR(Max);

	  SET @P_Is_Gtn_Process=ISNULL(@P_Is_Gtn_Process,0)
	  SET @P_Is_Gtn=ISNULL(@P_Is_Gtn,0)


      -- --------------------------------------------------------------------------------
      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from iReports/CR, not Application
        BEGIN
            SET @P_Eor_Id = '1'
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Batch_Id_From = 31170
            SET @P_Batch_Id_To = 31170
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Aggregate_By = 'Batch'
            SET @P_User_Id = 8
        END

		DECLARE @V_Client_Id              VARCHAR(MAX)=@P_Client_Id;
        DECLARE @V_Project_Id             VARCHAR(MAX)=@P_Project_Id;
        DECLARE @V_Client_Prod_Job_Num_Id VARCHAR(MAX)=@P_Client_Prod_Job_Num_Id;
        DECLARE @V_Invoice_Group_Id_From  BIGINT=@P_Invoice_Group_Id_From;
        DECLARE @V_Invoice_Group_Id_To    BIGINT=@P_Invoice_Group_Id_To;
        DECLARE @V_Invoice_Num_From       BIGINT=@P_Invoice_Num_From;
        DECLARE @V_Invoice_Num_To         BIGINT=@P_Invoice_Num_To;
        DECLARE @V_Batch_Id_From          BIGINT=@P_Batch_Id_From;
        DECLARE @V_Batch_Id_To            BIGINT=@P_Batch_Id_To;
        DECLARE @V_Ssn_From               VARCHAR(10)=@P_Ssn_From;
        DECLARE @V_Ssn_To                 VARCHAR(10)=@P_Ssn_To;
        DECLARE @V_Invoice_Date_From      DATE=@P_Invoice_Date_From;
        DECLARE @V_Invoice_Date_To        DATE=@P_Invoice_Date_To;
        DECLARE @V_Aggregate_By           VARCHAR(50)=@P_Aggregate_By;
        DECLARE @V_Eor_Id                 TINYINT=@P_Eor_Id;
        DECLARE @V_User_Id                INT=@P_User_Id;
		DECLARE @V_Is_Gtn_Process         BIT=@P_Is_Gtn_Process;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#BEA2Tx') IS NOT NULL
        DROP TABLE #bea2tx

      IF OBJECT_ID('tempdb..#BEA2Keys') IS NOT NULL
        DROP TABLE #bea2keys

      IF OBJECT_ID('tempdb..#BEA2Keys2') IS NOT NULL
        DROP TABLE #bea2keys

      IF OBJECT_ID('tempdb..#BEA2Keys3') IS NOT NULL
        DROP TABLE #bea2keys

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective

		DROP TABLE IF EXISTS #tmp_client_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@V_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

		DROP TABLE IF  EXISTS #tmp_project_id
      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@V_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

		DROP TABLE IF EXISTS #tmp_client_prod_job_num_id
      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      IF @V_Client_Prod_Job_Num_Id != ''
        BEGIN
            SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
                     + REPLACE(@V_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END
      ELSE
        BEGIN
            INSERT INTO #tmp_client_prod_job_num_id
            SELECT @V_Client_Prod_Job_Num_Id
        END

		IF OBJECT_ID('tempdb..#bea2keys') IS NOT NULL
		DROP TABLE #bea2keys;

		CREATE TABLE #bea2keys
		(Project_id INT,
         Invoice_group_id BIGINT,
         Client_id INT,
         Batch_id BIGINT,
         timecard_header_id BIGINT)

	  IF (@V_Is_Gtn_Process=0)
	  BEGIN
      --  Grab all the keys
	  INSERT INTO       #bea2keys
      SELECT     DISTINCT
                 proj.project_id AS Project_id,
                 ig.invoice_group_id AS Invoice_group_id,
                 ig.client_id AS Client_id,
                 pb.batch_id AS Batch_id,
                 tch.timecard_header_id      
      FROM       Capspay.Pa_Batch pb
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON tch.client_prod_job_num_id = cliProd.client_prod_job_num_id
      WHERE      cl.eor_id = @V_Eor_Id
                 AND (@V_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @V_Batch_Id_From
                           AND pb.batch_id <= @V_Batch_Id_To))
                 AND (@V_Ssn_From IS NULL
                       OR (emp_m.ssn >= @V_Ssn_From
                           AND emp_m.ssn <= @V_Ssn_To))
                 AND (@V_Client_Id IS NULL
                       OR (Cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@V_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@V_Client_Prod_Job_Num_Id IS NULL
                       OR (cliProd.prod_job_num IN (SELECT *
                                                    FROM   #tmp_client_prod_job_num_id)))
                 AND (@V_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= isnull(@V_Invoice_Num_From, inv.invoice_num)
                           AND inv.invoice_num <= isnull(@V_Invoice_Num_To, inv.invoice_num)))
                 AND (@V_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= isnull(@V_Invoice_Group_Id_From, ig.invoice_group_id)
                           AND ig.invoice_group_id <= isnull(@V_Invoice_Group_Id_To, ig.invoice_group_id)))
                 AND (@V_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= isnull(@V_Invoice_Date_From, ig.pay_date)
                           AND ig.pay_date <= isnull(@V_Invoice_Date_To, ig.pay_date)))
                 AND pb.is_deleted = 0
				 AND @V_Is_Gtn_Process=0
		END
		ELSE
		BEGIN
		  INSERT INTO       #bea2keys
		  SELECT     DISTINCT
					 ig.project_id AS Project_id,
					 ig.invoice_group_id AS Invoice_group_id,
					 ig.client_id AS Client_id,
					 pb.batch_id AS Batch_id,
					 tch.timecard_header_id      
		  FROM       CapsPay.Pr_Invoice_Group ig
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
		  INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
		  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
													   AND tch.is_deleted = 0
		  WHERE      ig.eor_id = @V_Eor_Id
					 AND ig.is_deleted = 0
					 AND ig.invoice_group_id >= @V_Invoice_Group_Id_From
					 AND ig.invoice_group_id <= @V_Invoice_Group_Id_To
					 AND @V_Is_Gtn_Process=1
		END

      --  corresponding transactions (Pay, Ded and Garn)
      --  Non-wage compensation
      SELECT     CAST('Miscellaneous & Advances' AS CHAR(50)) AS category,
                 1 AS category_order,
                 CAST(isnull(dedType.description, '') AS CHAR(255)) AS item_description,
                 CAST(billing.work_state AS CHAR(50)) AS state,
                 CAST(NULL AS CHAR(255)) AS union_id,
                 CAST(NULL AS CHAR(50)) AS schedule_code,
                 CAST(NULL AS CHAR(50)) AS contract_type,
                 CAST(NULL AS CHAR(128)) AS contract_name,
                 CAST(NULL AS CHAR(50)) AS wcomp_type_code,
                 --    dedType.sort_order,
			  COALESCE(dedType.deduction_type_id, NULL)  AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 CAST(0.0000 AS DECIMAL(20, 6)) AS calc_rate,
                 CAST(NULL AS CHAR(50)) AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount,
				 Invoice_group_id,
				 NULL AS effective_rate,
				 NULL AS is_single_pct_rate
      INTO       #bea2tx
      FROM       #bea2keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #bea2keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id

      GROUP      BY
        isnull(dedType.description, ''),
        billing.work_state,
        dedType.deduction_type_id,
		Invoice_group_id

	  
      --  Union Fringes
      INSERT #bea2tx
             (category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              bill_amount,
			  Invoice_group_id)
      SELECT     'Union Fringes' AS category,
                 2 AS category_order,
                 isnull(frType.fringe_sub_type, '') AS item_description,
                 --    billing.work_state,
                 '' AS state,
                 unLocal.description AS union_id,
                 NULL AS schedule_code,
                 cont_type.contract_type AS contract_type,
                 cont.contract_name AS contract_name,
                 NULL AS wcomp_type_code,
                 frType.print_order AS sort_order,
                 SUM(isnull(billing.fringe_quantity, 0)) AS billed_on,
                 isnull(billing.fringe_rate, CONVERT(DECIMAL(20, 6), 0.000000)) AS calc_rate,
                 billing.calc_by AS rate_type,
                 SUM(isnull(billing.fringe_amount, 0)) AS bill_amount,
				 Invoice_group_id
      FROM       #bea2keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #bea2keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1 AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON billing.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                       AND cont_type.is_deleted = 0
      WHERE      frType.is_holiday = 0
                 AND frType.is_vacation = 0
      GROUP      BY
        frType.print_order,
        isnull(frType.fringe_sub_type, ''),
        unLocal.description,
        cont_type.contract_type,
        cont.contract_name,
        billing.fringe_rate,
        billing.calc_by,
        billing.fringe_rate,
        billing.calc_by,
		Invoice_group_id
	    PRINT '01'
      --  Taxes
      INSERT #bea2tx
             (category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              bill_amount,
			  Invoice_group_id)
      SELECT     CAST('Employer Taxes' AS CHAR(50)) AS category,
                 3 AS category_order,
                 isnull(taxType.description, '') AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 taxType.sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 isnull(billing.tax_rate, CONVERT(DECIMAL(20, 6), 0.000000)) AS calc_rate,
                 COALESCE(billing.calc_by, '%') AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount,
				 Invoice_group_id
      FROM       #bea2keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #bea2keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Tax billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      GROUP      BY
        taxType.sort_order,
        isnull(taxType.description, ''),
        billing.work_state,
        billing.tax_rate,
        COALESCE(billing.calc_by, '%'),
		    Invoice_group_id

      -- -------------------------------------
      --  W/C
      -- -------------------------------------
      --
      --  effective rates
      --
      --SELECT     ws.wc_group_id,
      --           ws.wc_code_id,
      --           ws.state,
      --           MAX(ws.effective_date) AS effective_date,
			   --  MAX(ISNULL(ws.sub_wc_code,'')) AS sub_wc_code
      --INTO       #wc_state_effective
      --FROM       #bea2keys
      --INNER JOIN Capspay.Pr_Invoice_Group ig ON #bea2keys.invoice_group_id = ig.invoice_group_id
      --                                          AND ig.is_deleted = 0
      --INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
      --INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
      --INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
      --                                     AND inv.is_deleted = 0
      --INNER JOIN Capspay.Cf_Wc_State ws ON COALESCE(ig.wc_group_id, proj.wc_group_id, cl.wc_group_id) = ws.wc_group_id
      --                                     AND ISNULL(ws.is_employee_workers_comp,0) = 0
      --WHERE      CONVERT(DATE, ws.effective_date) <= ig.pay_date
      --GROUP      BY
      --  ws.wc_group_id,
      --  ws.wc_code_id,
      --  ws.state
		
      INSERT #bea2tx
             (category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              bill_amount,
			  Invoice_group_id)
      SELECT     CAST('Workers Compensation' AS CHAR(50)) AS category,
                 4 AS category_order,
				   CONCAT(
                     IIF(billing.Work_State = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation'),
                     ' ',
                     CONCAT(ISNULL(wcState.sub_wc_code, ''), '-', ISNULL(wcType.Description, ''))
                 ) AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 1 AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
                 max(wcState.rate) AS calc_rate,
				         billing.Calc_By AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount,
				 Invoice_group_id
      FROM       #bea2keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #bea2keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON #bea2keys.client_id = cl.client_id
      INNER JOIN Capspay.Cf_Wc_Code wcType ON billing.wc_code_id = wcType.wc_code_id AND wcType.Is_Deleted = 0
	  LEFT JOIN  Capspay.Cf_Wc_State wcState ON wcstate.wc_state_id = billing.wc_state_id
                                                AND isnull(wcState.is_employee_workers_comp, 0) = 0
												WHERE wcState.is_deleted = 0
      --LEFT JOIN  (SELECT     DISTINCT
      --                       #wc_State_Effective.wc_group_id,
      --                       #wc_State_Effective.wc_code_id,
      --                       #wc_State_Effective.state,
      --                       wcstate.rate
      --            FROM       #wc_state_effective
      --            INNER JOIN Capspay.Cf_Wc_State wcState ON #wc_State_Effective.wc_group_id = wcState.wc_group_id
      --                                                      AND #wc_State_Effective.wc_code_id = wcState.wc_code_id
      --                                                      AND #wc_State_Effective.state = wcState.state
      --                                                      AND #wc_State_Effective.effective_date = wcState.effective_date
						--						AND ISNULL(wcState.sub_wc_code,'') = #wc_state_effective.sub_wc_code
      --                                                      AND wcState.is_deleted = 0
      --                                                      AND ISNULL(wcState.is_employee_workers_comp,0) = 0) wc ON cl.wc_group_id = wc.wc_group_id
      --                                                                                                      AND billing.wc_code_id = wc.wc_code_id
      --                                                                                                      AND billing.work_state = wc.state

      GROUP      BY
		  CONCAT(
                     IIF(billing.Work_State = 'WA', 'Washington Industrial Insurance- Employer', 'Workers Compensation'),
                     ' ',
                     CONCAT(ISNULL(wcState.sub_wc_code, ''), '-', ISNULL(wcType.Description, ''))
                 ) ,
        billing.work_state,
        billing.calc_by,
		Invoice_group_id;

      -- -------------------------------------
      --  Handling Fees
      -- -------------------------------------
      INSERT #bea2tx
             (category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              bill_amount,
			  Invoice_group_id)
      SELECT     CAST('Handling Fees' AS CHAR(50)) AS category,
                 6 AS category_order,
                 isnull(feeType.description, '') AS item_description,
                 billing.work_state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 1 AS sort_order,
                 SUM(isnull(billing.amount_billed_on, 0)) AS billed_on,
				IIF(clientfee.rate != 0, ISNULL(clientfee.rate, feeType.rate), feeType.rate) AS calc_rate,
                 feeType.Rate_Type AS rate_type,
                 SUM(isnull(billing.amount, 0)) AS bill_amount,
				 Invoice_group_id
      FROM       #bea2keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #bea2keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Fee billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id AND feeType.Status = 'A'
	  INNER JOIN Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted = 0
	  INNER JOIN Capspay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted = 0
	  LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON billing.fee_type_id = clientfee.fee_type_id
                                                    AND cl.client_id = clientfee.client_id
                                                    AND clientfee.is_deleted = 0
      GROUP      BY
        ISNULL(feeType.description, ''),
        billing.work_state,
        feeType.Rate_Type,
		Invoice_group_id,
		 IIF(clientfee.rate != 0, ISNULL(clientfee.rate, feeType.rate), feeType.rate)

		DROP TABLE IF EXISTS #DISTINCTbatch
		SELECT DISTINCT Invoice_group_id,Batch_id
		INTO #DISTINCTbatch FROM #bea2keys

	
      --  Batch Fees
      INSERT #bea2tx
             (category,
              category_order,
              item_description,
              state,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              calc_rate,
              rate_type,
              bill_amount,
			  Invoice_group_id)
      SELECT     CAST('Handling Fees' AS CHAR(50)) AS category,
                 6 AS category_order,
                 COALESCE(billing.description, ISNULL(feeType.description, '')) AS item_description,
                 NULL AS state,
                 NULL AS union_id,
                 NULL AS schedule_code,
                 NULL AS contract_type,
                 NULL AS contract_name,
                 NULL AS wcomp_type_code,
                 2 AS sort_order,
                 0 AS billed_on,
				        COALESCE(clientFee.Rate, feeType.Rate) AS calc_rate,
				        COALESCE(feeType.Rate_Type, billing.Calc_By) AS rate_type,
                 SUM(ISNULL(billing.amount, 0)) AS bill_amount,
				 #bea2keys.Invoice_Group_Id AS Invoice_group_id
      FROM      #DISTINCTbatch AS  #bea2keys 
      INNER JOIN Capspay.Pa_Batch_Billing billing ON #bea2keys.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id -- PS 4/23/12
	    INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = #bea2keys.Batch_id AND pb.Is_Deleted = 0
	    INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted = 0
	    LEFT JOIN CapsPay.Cl_Client_Fee clientFee
            ON billing.Fee_Type_Id = clientFee.Fee_Type_Id
               AND proj.Client_Id = clientFee.Client_Id
               AND clientFee.Is_Deleted = 0
      GROUP      BY
        COALESCE(billing.description, ISNULL(feeType.description, '')),
         COALESCE(clientFee.Rate, feeType.Rate),
          COALESCE(feeType.Rate_Type, billing.Calc_By),
		#bea2keys.Invoice_Group_Id
      ORDER      BY
        category_order,
        sort_order,
        item_description,
        calc_rate
		--,
  --      rate_type

   UPDATE #bea2tx
    SET is_single_pct_rate = RC.Rate_Count
            FROM #bea2tx
        INNER JOIN
        (
            SELECT category,
                   item_description,
                   COUNT(DISTINCT ISNULL(sul.Description, '')) AS Rate_Count
            FROM #bea2tx
                LEFT JOIN CapsPay.Su_Lookup sul
                    ON sul.Lookup_Name = 'RATE_TYPE'
                       AND sul.Value = #bea2tx.rate_type
          WHERE category !='Union Fringes'
            GROUP BY category,
                     item_description
        ) RC
            ON #bea2tx.category = RC.category
               AND #bea2tx.item_description = RC.item_description;
	


    --  and special case for Union fringes  
    UPDATE #bea2tx
    SET is_single_pct_rate = RC.RATE_COUNT
    FROM #bea2tx
        INNER JOIN
        (
            SELECT category,
                   union_id,
                   COUNT(DISTINCT ISNULL(LU.Description, '')) AS RATE_COUNT,
                   STUFF(
                            (
                                SELECT DISTINCT
                                       CONCAT(',', sul.Description)
                                FROM CapsPay.Su_Lookup sul
                                WHERE sul.Lookup_Name = 'RATE_TYPE'
                                      AND sul.Value = MAX(#bea2tx.rate_type)
                                FOR XML PATH(''), TYPE
                            ).value('.', 'NVARCHAR(MAX)'),
                            1,
                            1,
                            ''
                        ) AS RATE_TYPES
            FROM #bea2tx
                LEFT JOIN CapsPay.Su_Lookup LU
                    ON LU.Lookup_Name = 'RATE_TYPE'
                       AND LU.Value = #bea2tx.rate_type
            WHERE category ='Union Fringes'
            GROUP BY category,
                     union_id
        ) RC
            ON #bea2tx.category = RC.category
               AND #bea2tx.union_id = RC.union_id
               AND RATE_TYPES = '%';


  DECLARE @ig_totals_sp_call BIT=0;
	   IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
	  BEGIN

	  SELECT @ig_totals_sp_call=1
	  WHERE EXISTS(SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals=1);

	  END;

		 IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1)
		 BEGIN
         SELECT 
            #bea2tx.Invoice_group_id AS Invoice_Group_Id,
            CASE when @P_ReportId=391 THEN 391
				WHEN @P_ReportId=1069 THEN 1069
		        when @P_ReportId=984 THEN 984
		        WHEN @P_ReportId=1055 THEN 1055
		        WHEN @P_ReportId=996 THEN 996
				WHEN @P_ReportId=670 THEN 670
		   ELSE  985
		   END AS Report_Id,
            'CapsPay.rp_transaction_audit_fees' AS SP_Name,
            SUM(ISNULL(#bea2tx.bill_amount,0)) AS Invoice_Total,
            2 AS Sub_Report_Id
         FROM #bea2tx
         GROUP BY #bea2tx.Invoice_group_id;
		 END;
		 ELSE
         BEGIN

      --  final resultset
	  	DROP TABLE IF EXISTS #final_result
        SELECT *
        INTO #final_result
        FROM
        (  SELECT category,
             category_order,
             item_description,
             state,
             union_id,
             schedule_code,
             contract_type,
             contract_name,
             wcomp_type_code,
             sort_order,
             billed_on,
           CASE
                           WHEN is_single_pct_rate = 1
                                AND MAX(category) != 'Workers Compensation' THEN
                               CASE
							    WHEN (SUM(calc_rate) = 0) THEN
                                       NULL
                                   ELSE
                                       SUM(calc_rate)
                               END
                           ELSE
                               CASE
                                   WHEN SUM(calc_rate) = 0 THEN
                                       NULL
                                   ELSE
                                       SUM(calc_rate)
                               END
                       END AS 
							   calc_rate,
             ISNULL((MAX(lu.Description)), '') AS rate_type,
             bill_amount,
             Invoice_group_id,
           
				   is_single_pct_rate,
				   COUNT(DISTINCT (calc_rate)) AS rate_count
      FROM   #bea2tx
	   LEFT JOIN CapsPay.Su_Lookup lu
                        ON lu.Lookup_Name = 'RATE_TYPE'
                           AND lu.Value = #bea2tx.rate_type
      WHERE  ISNULL(bill_amount,0) != 0
	 GROUP BY category,
              category_order,
              item_description,
              state,
			  CASE
                             WHEN #bea2tx.category = 'Workers Compensation' THEN
                                 calc_rate
                             ELSE
                                 0
                         END,
              union_id,
              schedule_code,
              contract_type,
              contract_name,
              wcomp_type_code,
              sort_order,
              billed_on,
              bill_amount,
              Invoice_group_id,
              is_single_pct_rate) AS a

			  SELECT DISTINCT
			              Invoice_group_id,
			               category,
                     category_order,
                     item_description,
                     state,
                     union_id,
                     schedule_code,
                     contract_type,
                     contract_name,
                     wcomp_type_code,
                     sort_order,
                     billed_on,
                     ISNULL(calc_rate,CASE
                       WHEN billed_on = 0 THEN
                           NULL
                       ELSE
                           CASE
                               WHEN rate_type = '%' THEN
                                   ROUND((bill_amount / billed_on * 100), 2)
                               ELSE
                   (bill_amount / billed_on)
                           END
                   END) AS calc_rate,
                     is_single_pct_rate,
                     rate_type,
                     rate_count,
                     bill_amount,
					   CASE
                       WHEN billed_on = 0 THEN
                           NULL
                       ELSE
                           CASE
                               WHEN rate_type = '%' THEN
                                   ROUND((bill_amount / billed_on * 100), 2)
                               ELSE
                   (bill_amount / billed_on)
                           END
                   END AS effective_rate
			  FROM #final_result
      ORDER  BY
        category_order,
        sort_order,
        item_description,
        state,
		calc_rate
         END;
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#BEA2Tx') IS NOT NULL
        DROP TABLE #bea2tx

      IF OBJECT_ID('tempdb..#BEA2Keys') IS NOT NULL
        DROP TABLE #bea2keys

      IF OBJECT_ID('tempdb..#BEA2Keys2') IS NOT NULL
        DROP TABLE #bea2keys

      IF OBJECT_ID('tempdb..#BEA2Keys3') IS NOT NULL
        DROP TABLE #bea2keys

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective
  ----------------------------------------------------------------------------------------------------
  END


GO


