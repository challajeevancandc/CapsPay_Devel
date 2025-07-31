SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON

GO
CREATE PROCEDURE [CapsPay].[rp_stt_billings_v31] @P_Eor_Id                   TINYINT,
                                                @P_Invoice_Group_Id_From    INT,
                                                @P_Invoice_Group_Id_To      INT,
                                                @P_Invoice_Id_From          INT,
                                                @P_Invoice_Id_To            INT,
                                                @P_Invoice_Number_From      BIGINT,
                                                @P_Invoice_Number_To        BIGINT,
                                                @P_Batch_Id_From            INT,
                                                @P_Batch_Id_To              INT,
                                                @P_Office_Id_From           INT,
                                                @P_Office_Id_To             INT,
                                                @P_Process_Center_Name_From VARCHAR(45),
                                                @P_Process_Center_Name_To   VARCHAR(45),
                                                @P_Client_Id           VARCHAR(MAX),
                                                @P_Project_Id          VARCHAR(MAX),                                                
                                                @P_Invoice_Date_From        DATE,
                                                @P_Invoice_Date_To          DATE,
                                                @P_Check_Date_From          DATE,
                                                @P_Check_Date_To            DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  BEGIN TRY

	  SET @P_Invoice_Group_Id_From		= ISNULL(@P_Invoice_Group_Id_From,-1)  
	  SET @P_Invoice_Group_Id_To		= ISNULL(@P_Invoice_Group_Id_To,@P_Invoice_Group_Id_From)  
	  SET @P_Invoice_Id_From			= ISNULL(@P_Invoice_Id_From,-1)  
	  SET @P_Invoice_Id_To				= ISNULL(@P_Invoice_Id_To,@P_Invoice_Id_From)  
	  SET @P_Invoice_Number_From		= ISNULL(@P_Invoice_Number_From,-1)  
	  SET @P_Invoice_Number_To			= ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)  
	  SET @P_Batch_Id_From				= ISNULL(@P_Batch_Id_From,-1)  
	  SET @P_Batch_Id_To				= ISNULL(@P_Batch_Id_To,@P_Batch_Id_From)  
	  SET @P_Office_Id_From				= ISNULL(@P_Office_Id_From,-1)  
	  SET @P_Office_Id_To				= ISNULL(@P_Office_Id_To,@P_Office_Id_From)  
	  SET @P_Process_Center_Name_From	= ISNULL(@P_Process_Center_Name_From,-1)  
	  SET @P_Process_Center_Name_To		= ISNULL(@P_Process_Center_Name_To,@P_Process_Center_Name_From)  
	  SET @P_Invoice_Date_From			= ISNULL(@P_Invoice_Date_From,'1900-01-01')  
	  SET @P_Invoice_Date_To			= ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)  
	  SET @P_Check_Date_From			= ISNULL(@P_Check_Date_From,'1900-01-01')  
	  SET @P_Check_Date_To				= ISNULL(@P_Check_Date_To,@P_Check_Date_From)  

          DECLARE @Sql NVARCHAR(Max);
		  DECLARE @Report_name VARCHAR(20);
		   
		  IF OBJECT_ID('tempdb..#tmp_cost_code') IS NOT NULL
	      SET @Report_name = (SELECT * FROM #tmp_cost_code);

		  DROP TABLE IF EXISTS #tmp_client_id
          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql
		  
		  DROP TABLE IF EXISTS #tmp_project_id
          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql


		IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)  
			BEGIN  
				INSERT INTO #tmp_project_id  
				(  
					project_id  
				)  
			   SELECT proj.Project_Id  
			   FROM #tmp_client_id cl  
               JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0  
			END 

		DROP TABLE IF EXISTS #tmp_billingkeys  
		CREATE TABLE #tmp_billingkeys  
		(  
		Tcbillingkey_Id BIGINT,  
		Line_Type VARCHAR(10)  
		)  
  
    
		DECLARE @sqltext NVARCHAR(MAX)  
		DECLARE @where NVARCHAR(MAX)  
  
		--1.taxes
		DECLARE @sqltax NVARCHAR(max)
		SET @sqltax = '' 
     
		SET @sqltax='  
		SELECT distinct btax.timecard_billing_tax_id, ''T'' as Line_Type  
		FROM CapsPay.Pr_Invoice_Group ig  
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		INNER JOIN Capspay.Tc_Timecard_Billing_Tax btax ON tch.timecard_header_id = btax.timecard_header_id AND btax.is_deleted = 0'  


		--2.Fees  
		DECLARE @sqlfee NVARCHAR(MAX)
		SET @sqlfee = '' 
     
		SET @sqlfee='  
		SELECT distinct bfee.timecard_billing_fee_id, ''F'' as Line_Type  
		FROM CapsPay.Pr_Invoice_Group ig  
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		INNER JOIN Capspay.Tc_Timecard_Billing_Fee bfee ON tch.timecard_header_id = bfee.timecard_header_id AND bfee.is_deleted = 0' 


		--3.workers comp  
		DECLARE @sqlwc NVARCHAR(max)
		SET @sqlwc = ''  
  
		SET @sqlwc='   
		SELECT distinct bwc.timecard_billing_workers_comp_id, ''W'' as Line_Type  
		FROM CapsPay.Pr_Invoice_Group ig  
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp bwc ON tch.timecard_header_id = bwc.timecard_header_id AND bwc.is_deleted = 0'  
  

		--4.Deductions  
		DECLARE @sqlded NVARCHAR(max)
		SET @sqlded = '' 
  
		SET @sqlded=' 
		SELECT distinct bded.Timecard_Billing_Deduction_Id, ''D'' as Line_Type  
		FROM CapsPay.Pr_Invoice_Group ig  
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		INNER JOIN Capspay.Tc_Timecard_Billing_Deduction bded ON tch.timecard_header_id = bded.timecard_header_id AND bded.is_deleted = 0'  

		--5.project and client tables
		DECLARE @sqlproj NVARCHAR(max)
		SET @sqlproj = ''

		IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)  
		BEGIN  
		SET @sqlproj = '
		INNER JOIN #tmp_project_id p on p.project_id= pb.project_id   
		INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0  
		INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'    
		END  
          
		--6.where clause
		SET @where = ''

		SET @where=  
		'  
		WHERE ig.Is_deleted = 0  
		AND  (ig.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')  
					AND ('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'  =-1  
						OR (ig.invoice_group_id >= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'  
							AND ig.invoice_group_id <= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+'))  
					AND ('+CONVERT(VARCHAR,@P_Invoice_Id_From)+'  =-1  
						OR (inv.invoice_id >= '+CONVERT(VARCHAR,@P_Invoice_Id_From)+'  
							AND inv.invoice_id <= '+CONVERT(VARCHAR,@P_Invoice_Id_To)+'))  
					AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1  
						OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  
							AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))  
					AND ('+CONVERT(VARCHAR,@P_Batch_Id_From)+'  =-1  
						OR (pb.batch_id >= '+CONVERT(VARCHAR,@P_Batch_Id_From)+'  
							AND pb.batch_id <= '+CONVERT(VARCHAR,@P_Batch_Id_To)+'))  
					AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''  =''1900-01-01''  
						OR (ig.pay_date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''  
							AND ig.pay_date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+'''))  
					AND ('+CONVERT(VARCHAR,@P_Office_Id_From)+'  =-1  
						OR (ig.office_id >= '+CONVERT(VARCHAR,@P_Office_Id_From)+'  
							AND ig.office_id <= '+CONVERT(VARCHAR,@P_Office_Id_To)+'))  
					AND ('+CONVERT(VARCHAR,@P_Process_Center_Name_From)+'  = -1  
						OR (ofc.process_center_name >= CAST('+CONVERT(VARCHAR,@P_Process_Center_Name_From)+' AS VARCHAR)  
							AND ofc.process_center_name <= CAST('+CONVERT(VARCHAR,@P_Process_Center_Name_To)+' AS VARCHAR)))  
					AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+'''  =''1900-01-01''  
						OR (ps.pay_date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''  
							AND ps.pay_date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+'''))  
					AND (ig.is_sent_to_accounting = 1  
						OR (('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' != -1  
							AND '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = '+ CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+')  
							OR ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' != -1  
								AND '+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = '+ CONVERT(VARCHAR,@P_Invoice_Number_To)+')  
							OR ('+CONVERT(VARCHAR,@P_Batch_Id_From)+' != -1  
								AND '+CONVERT(VARCHAR,@P_Batch_Id_From)+' = '+CONVERT(VARCHAR,@P_Batch_Id_To)+')))'  
  
  
		--7.set final sqltext
		SET @sqltext = ''

		SET @sqltext = 'INSERT INTO #tmp_billingkeys (Tcbillingkey_Id, Line_Type)
		'+@sqltax
		+@sqlproj
		+@where+
		'
		UNION ALL'
		+@sqlfee
		+@sqlproj
		+@where+
		'
		UNION ALL'
		+@sqlwc
		+@sqlproj
		+@where+
		'
		UNION ALL'
		+@sqlded
		+@sqlproj
		+@where
 

		EXEC sp_executesql @sqltext 

		CREATE INDEX Tbillingid_idx  
		ON #tmp_billingkeys(Tcbillingkey_Id)  

		/* taxes  */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     btax.timecard_billing_tax_id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 TRIM(btax.tk1_val) AS TK1_val,
                 TRIM(btax.tk2_val) AS tk2_val,
                 TRIM(btax.tk3_val) AS tk3_val,
                 TRIM(btax.tk4_val) AS tk4_val,
                 TRIM(btax.tk5_val) AS tk5_val,
                 TRIM(btax.tk6_val) AS tk6_val,
                 TRIM(btax.tk7_val) AS tk7_val,
                 TRIM(btax.tk8_val) AS tk8_val,
                 TRIM(btax.tk9_val) AS tk9_val,
                 TRIM(btax.tk10_val) AS tk10_val,
				 TRIM(btax.tk1_val_fringe) AS tk1_val_fringe,
                 TRIM(hgsch_occ.occ_code),
                 TRIM(hgsch_occ.description) AS occ_description,
                 NULL AS idFeeType,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_Tax_Type.tax_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_Tax_Type.overhead_type
                 END AS tax_type_overhead_type,
                 TRIM(Pr_Tax_Type.mastertax_code) AS tax_type_mastertax_code,
                 TRIM(Pr_Tax_Type.description) AS tax_type_description,
                 TRIM(Pr_Tax_Type.state) AS tax_type_state,
                 Pr_Tax_Type.is_employer AS tax_type_is_employer,
                 Pr_Tax_Type.is_fed AS tax_type_is_fed,
                 Pr_Tax_Type.is_state AS tax_type_is_state,
                 Pr_Tax_Type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     0 
                 END AS idwc_code,
                 0 AS deduction_type_id,
                 NULL AS deduction_type,
                 '' AS deduction_type_description,
                 btax.work_date AS work_date,
                 TRIM(btax.work_state) AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                     END

                 END AS line_type,
                 TRIM(btax.description) AS billing_description,
                 btax.amount AS amount,

				  0 AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,

				  0 AS wc_amount,
				  0 AS deduction_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
  WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 TRIM(ulocal.description) AS union_description,
                 con.contract_id,
                 TRIM(con.contract_name),
                 TRIM(con.description) AS contract_description,
                 TRIM(cont_type.contract_type),
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 TRIM(emp_master.last_name) AS eor_employee_last_name,
                 TRIM(emp_master.first_name) AS eor_employee_first_name,
                 TRIM(emp_master.middle_initial) AS eor_employee_middle_initial,
                 TRIM(emp_master.ssn) AS eor_employee_ssn,
                 TRIM(eor_corp.corp_name) AS eor_loan_out_corp_name,
                 TRIM(eor_corp.fed_id) AS eor_loan_out_corp_fed_id,
                 TRIM(em.am_employee_num) AS am_employee_num,
                 invg.eor_id,
                 TRIM(eor.corp_code) AS eor_corp_code,
                 TRIM(eor.corp_name) AS eor_corp_name,
                 invg.office_id,
                 TRIM(ofce.process_center_name),
                 TRIM(ofce.process_center_name) AS office_process_center_name,
                 TRIM(ofce.addr_line_1) AS office_addr_line_1,
                 TRIM(ofce.addr_line_2) AS office_addr_line_2,
                 TRIM(ofce.addr_city) AS office_addr_city,
                 TRIM(ofce.addr_state) AS office_addr_state,
                 TRIM(ofce.addr_zip) AS office_addr_zip,
                 TRIM(ofce.addr_country) AS office_addr_country,
                 TRIM(ofce.phone) AS office_phone,
                 invg.client_id,
                 TRIM(cli.client_name),
                 invg.project_id,
                 TRIM(proj.proj_name),
                 TRIM(proj.job_number),
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       #tmp_billingkeys bkey
	  INNER JOIN  CapsPay.Tc_Timecard_Billing_Tax btax ON bkey.Tcbillingkey_Id = btax.Timecard_Billing_Tax_Id AND btax.is_deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = btax.timecard_header_id 
                                       AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                 AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0             
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = btax.client_prod_job_num_id
       WHERE bkey.Line_Type = 'T'  

      /* fees  */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     bfee.timecard_billing_fee_id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 TRIM(bfee.tk1_val) AS TK1_val,
                 TRIM(bfee.tk2_val) AS tk2_val,
                 TRIM(bfee.tk3_val) AS tk3_val,
                 TRIM(bfee.tk4_val) AS tk4_val,
                 TRIM(bfee.tk5_val) AS tk5_val,
                 TRIM(bfee.tk6_val) AS tk6_val,
                 TRIM(bfee.tk7_val) AS tk7_val,
                 TRIM(bfee.tk8_val) AS tk8_val,
                 TRIM(bfee.tk9_val) AS tk9_val,
                 TRIM(bfee.tk10_val) AS tk10_val,
				 TRIM(bfee.tk1_val_fringe) AS tk1_val_fringe,
                 TRIM(hgsch_occ.occ_code),
                 TRIM(hgsch_occ.description) AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 TRIM(Cf_Fee_Type.fee_type),
                 TRIM(Cf_Fee_Type.description) AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
				 0 AS idTax_type,
                 NULL AS tax_type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS deduction_type_id,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 bfee.work_date AS work_date,
                 TRIM(bfee.work_state) AS work_state,
				 'F' AS line_type,
                 TRIM(bfee.description) AS billing_description,
                 bfee.amount AS amount,
                 (CASE
                    WHEN bfee.fee_type_id IS NOT NULL THEN
                      isnull(bfee.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                      0
                   AS tax_amount,
                      0
                   AS wc_amount,
                      0
                   AS deduction_amount,

                      0
					 AS er_fica,
                      0
                   AS er_medicare,
                      0
                   AS ee_fica,
                      0
                   AS ee_fica,
                      0
                   AS er_futa,
                      0
                   er_suta,
                      0
                   AS ee_futa,
                      0
				 AS ee_suta,
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 TRIM(ulocal.description) AS union_description,
                 con.contract_id,
                 TRIM(con.contract_name),
                 TRIM(con.description) AS contract_description,
                 TRIM(cont_type.contract_type),
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 TRIM(emp_master.last_name) AS eor_employee_last_name,
                 TRIM(emp_master.first_name) AS eor_employee_first_name,
                 TRIM(emp_master.middle_initial) AS eor_employee_middle_initial,
                 TRIM(emp_master.ssn) AS eor_employee_ssn,
                 TRIM(eor_corp.corp_name) AS eor_loan_out_corp_name,
                 TRIM(eor_corp.fed_id) AS eor_loan_out_corp_fed_id,
                 TRIM(em.am_employee_num) AS am_employee_num,
                 invg.eor_id,
                 TRIM(eor.corp_code) AS eor_corp_code,
                 TRIM(eor.corp_name) AS eor_corp_name,
                 invg.office_id,
                 TRIM(ofce.process_center_name),
                 TRIM(ofce.process_center_name) AS office_process_center_name,
                 TRIM(ofce.addr_line_1) AS office_addr_line_1,
                 TRIM(ofce.addr_line_2) AS office_addr_line_2,
                 TRIM(ofce.addr_city) AS office_addr_city,
                 TRIM(ofce.addr_state) AS office_addr_state,
                 TRIM(ofce.addr_zip) AS office_addr_zip,
                 TRIM(ofce.addr_country) AS office_addr_country,
                 TRIM(ofce.phone) AS office_phone,
                 invg.client_id,
                 TRIM(cli.client_name),
                 invg.project_id,
                 TRIM(proj.proj_name),
                 TRIM(proj.job_number),
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       #tmp_billingkeys bkey
	  INNER JOIN CapsPay.Tc_Timecard_Billing_Fee bfee ON bkey.Tcbillingkey_Id = bfee.Timecard_Billing_Fee_Id AND bfee.is_deleted = 0  
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = bfee.timecard_header_id AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0                      
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id     
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = bfee.client_prod_job_num_id
      WHERE bkey.Line_Type = 'F'  

     /* workers comp */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     bwc.timecard_billing_workers_comp_id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 TRIM(bwc.tk1_val) AS TK1_val,
                 TRIM(bwc.tk2_val) AS tk2_val,
                 TRIM(bwc.tk3_val) AS tk3_val,
                 TRIM(bwc.tk4_val) AS tk4_val,
                 TRIM(bwc.tk5_val) AS tk5_val,
                 TRIM(bwc.tk6_val) AS tk6_val,
                 TRIM(bwc.tk7_val) AS tk7_val,
                 TRIM(bwc.tk8_val) AS tk8_val,
                 TRIM(bwc.tk9_val) AS tk9_val,
                 TRIM(bwc.tk10_val) AS tk10_val,
				 TRIM(bwc.tk1_val_fringe) AS tk1_val_fringe,
                 TRIM(hgsch_occ.occ_code),
                 TRIM(hgsch_occ.description) AS occ_description,
                 null AS idFeeType,
                 '' as fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
				 NULL AS idTax_type,
                 '' AS tax_type,
				 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
				 bwc.wc_code_id AS idwc_code,
                 NULL AS deduction_type_id,
                 '' AS deduction_type,
                 '' AS deduction_type_description,
                 COALESCE(bwc.work_date, pb.work_start_date) AS work_date,
                 TRIM(COALESCE(bwc.work_state, '')) AS work_state,
				 'W' AS line_type,
                 TRIM(IIF(LEN(RTRIM(LTRIM(ISNULL(bwc.description, ''))))=0, 'WC', bwc.description)) AS billing_description,
                 COALESCE(bwc.amount, 0) AS amount,
				  0.00 AS fee_amount,
				  0.00 AS tax_amount, 
				  COALESCE(bwc.amount, 0) AS wc_amount,
				  0.00 AS deduction_amount,
				  0.00 AS er_fica,
				  0.00 AS er_medicare,
				  0.00 AS ee_fica,
				  0.00 AS ee_fica,
				  0.00 AS er_futa,
				  0.00 AS er_suta,
				  0.00 AS ee_futa,
				  0.00 AS ee_suta,
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 TRIM(ulocal.description) AS union_description,
                 con.contract_id,
                 TRIM(con.contract_name),
                 TRIM(con.description) AS contract_description,
                 TRIM(cont_type.contract_type),
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 TRIM(emp_master.last_name) AS eor_employee_last_name,
                 TRIM(emp_master.first_name) AS eor_employee_first_name,
                 TRIM(emp_master.middle_initial) AS eor_employee_middle_initial,
                 TRIM(emp_master.ssn) AS eor_employee_ssn,
                 TRIM(eor_corp.corp_name) AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 TRIM(em.am_employee_num) AS am_employee_num,
                 invg.eor_id,
                 TRIM(eor.corp_code) AS eor_corp_code,
                 TRIM(eor.corp_name) AS eor_corp_name,
                 invg.office_id,
                 TRIM(ofce.process_center_name),
                 TRIM(ofce.process_center_name) AS office_process_center_name,
                 TRIM(ofce.addr_line_1) AS office_addr_line_1,
                 TRIM(ofce.addr_line_2) AS office_addr_line_2,
                 TRIM(ofce.addr_city) AS office_addr_city,
                 TRIM(ofce.addr_state) AS office_addr_state,
                 TRIM(ofce.addr_zip) AS office_addr_zip,
                 TRIM(ofce.addr_country) AS office_addr_country,
                 TRIM(ofce.phone) AS office_phone,
                 invg.client_id,
                 TRIM(cli.client_name),
                 invg.project_id,
                 TRIM(proj.proj_name),
                 TRIM(proj.job_number),
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       #tmp_billingkeys bkey
	  INNER JOIN  CapsPay.Tc_Timecard_Billing_Workers_Comp bwc ON bkey.Tcbillingkey_Id = bwc.Timecard_Billing_Workers_Comp_Id AND bwc.is_deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = bwc.timecard_header_id AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.is_deleted = 0 
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = bwc.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(bwc.client_prod_job_num_id, null)
     WHERE bkey.Line_Type = 'W' 

      /* billing deductions */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
               deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     ded.Timecard_Billing_Deduction_Id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 invg.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 TRIM(ded.tk1_val) AS TK1_val,
                 TRIM(ded.tk2_val) AS tk2_val,
                 TRIM(ded.tk3_val) AS tk3_val,
                 TRIM(ded.tk4_val) AS tk4_val,
                 TRIM(ded.tk5_val) AS tk5_val,
                 TRIM(ded.tk6_val) AS tk6_val,
                 TRIM(ded.tk7_val) AS tk7_val,
                 TRIM(ded.tk8_val) AS tk8_val,
                 TRIM(ded.tk9_val) AS tk9_val,
                 TRIM(ded.tk10_val) AS tk10_val, 
				 TRIM(COALESCE(ded.tk1_val, ded.tk1_val_fringe)) AS tk1_val_fringe,
                 TRIM(hgsch_occ.occ_code),
                 TRIM(hgsch_occ.description) AS occ_description,
                 null AS idFeeType,
                 '' as fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
				 NULL AS idTax_type,
                 '' AS tax_type,
				 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
				 null AS idwc_code,
                 ded_type.Deduction_Type_Id AS deduction_type_id,
                 TRIM(ded_type.Deduction_Type) AS deduction_type,
                 TRIM(ded_type.Description) AS deduction_type_description,
                 COALESCE(ded.work_date, pb.work_start_date) AS work_date,
                 TRIM(COALESCE(ded.work_state, '')) AS work_state, 
				 'D' AS line_type,
                 TRIM(IIF(LEN(RTRIM(LTRIM(ISNULL(ded.Description, ''))))=0, 'DEDUCTION', ded.Description))  AS billing_description,
                 COALESCE(ded.amount, 0) AS amount,
				  0.00 AS fee_amount,
				  0.00 AS tax_amount,
				  0.00 AS wc_amount,
				  COALESCE(ded.amount, 0) AS deduction_amount,
				  0.00 AS er_fica,
				  0.00 AS er_medicare,
				  0.00 AS ee_fica, 
				  0.00 AS ee_fica,
				  0.00 AS er_futa,
				  0.00 AS er_suta,
				  0.00 AS ee_futa,
				  0.00 AS ee_suta,
                 ulocal.union_local_id AS idUnionLocal,
                 ulocal.union_id,
                 TRIM(ulocal.description) AS union_description,
                 con.contract_id,
                 TRIM(con.contract_name),
                 TRIM(con.description) AS contract_description,
                 TRIM(cont_type.contract_type),
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 TRIM(emp_master.last_name) AS eor_employee_last_name,
                 TRIM(emp_master.first_name) AS eor_employee_first_name,
                 TRIM(emp_master.middle_initial) AS eor_employee_middle_initial,
                 TRIM(emp_master.ssn) AS eor_employee_ssn,
                 TRIM(eor_corp.corp_name) AS eor_loan_out_corp_name,
                 TRIM(eor_corp.fed_id) AS eor_loan_out_corp_fed_id,
                 TRIM(em.am_employee_num) AS am_employee_num,
                 invg.eor_id,
                 TRIM(eor.corp_code) AS eor_corp_code,
                 TRIM(eor.corp_name) AS eor_corp_name,
                 invg.office_id,
                 TRIM(ofce.process_center_name),
                 TRIM(ofce.process_center_name) AS office_process_center_name,
                 TRIM(ofce.addr_line_1) AS office_addr_line_1,
                 TRIM(ofce.addr_line_2) AS office_addr_line_2,
                 TRIM(ofce.addr_city) AS office_addr_city,
                 TRIM(ofce.addr_state) AS office_addr_state,
                 TRIM(ofce.addr_zip) AS office_addr_zip,
                 TRIM(ofce.addr_country) AS office_addr_country,
                 TRIM(ofce.phone) AS office_phone,
                 invg.client_id,
                 TRIM(cli.client_name),
                 invg.project_id,
                 TRIM(proj.proj_name),
                 TRIM(proj.job_number),
                 cpjn.client_prod_job_num_id AS client_prod_job_num,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       #tmp_billingkeys bkey 
	  INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded ON bkey.Tcbillingkey_Id = ded.Timecard_Billing_Deduction_Id  AND ded.is_deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = ded.timecard_header_id AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb on  pb.batch_id = tch.batch_id AND pb.is_deleted = 0  
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                               AND pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON invg.eor_id = eor.eor_id     
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgsch_occ ON hgsch_occ.schedule_occupation_id = ded.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule hg_sch ON hg_sch.schedule_id = hgsch_occ.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract hgUnCon ON hgUnCon.union_contract_id = hg_sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ulocal ON ulocal.union_local_id = hgUnCon.union_local_id
      LEFT JOIN  CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = ded.deduction_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = hgUnCon.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type cont_type ON con.contract_type_id = cont_type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofce ON invg.Invoice_Office_Id = ofce.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_master ON emp.eor_employee_master_id = emp_master.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(ded.client_prod_job_num_id, null)
      WHERE     bkey.Line_Type = 'D' 
	            AND  (@Report_name IS NULL OR (@Report_name = 'Cost_Code_Supply' AND ded_type.Is_Billable_Deduction = 0))
                 
       END TRY

      BEGIN CATCH
           SELECT ERROR_NUMBER() AS Errornumber,
                 ERROR_SEVERITY() AS Errorseverity,
                 ERROR_STATE() AS Errorstate,
                 ERROR_PROCEDURE() AS Errorprocedure,
                 ERROR_LINE() AS Errorline,
                 ERROR_MESSAGE() AS Errormessage;
      END CATCH
  END

  
