SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_billings_v2_newv] 
												@P_Eor_Id                   TINYINT,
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
                                                @P_Client_Id                VARCHAR(Max),
                                                @P_Project_Id               VARCHAR(Max),
                                                @P_Union_Local_Id_From      VARCHAR(Max),
                                                @P_Union_Local_Id_To        VARCHAR(Max),
                                                @P_Contract_Id_From         VARCHAR(Max),
                                                @P_Contract_Id_To           VARCHAR(Max),
                                                @P_Invoice_Date_From        DATE,
                                                @P_Invoice_Date_To          DATE,
                                                @P_Check_Date_From          DATE,
                                                @P_Check_Date_To            DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	   BEGIN TRY


		  SET @P_Invoice_Group_Id_From    = ISNULL(@P_Invoice_Group_Id_From,-1)      
		  SET @P_Invoice_Group_Id_To      = ISNULL(@P_Invoice_Group_Id_To,@P_Invoice_Group_Id_From)      
		  SET @P_Invoice_Id_From          = ISNULL(@P_Invoice_Id_From,-1)      
		  SET @P_Invoice_Id_To            = ISNULL(@P_Invoice_Id_To,@P_Invoice_Id_From)      
		  SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)      
		  SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)      
		  SET @P_Batch_Id_From            = ISNULL(@P_Batch_Id_From,-1)      
		  SET @P_Batch_Id_To              = ISNULL(@P_Batch_Id_To,@P_Batch_Id_From)      
		  SET @P_Office_Id_From           = ISNULL(@P_Office_Id_From,-1)      
		  SET @P_Office_Id_To			  = ISNULL(@P_Office_Id_To,@P_Office_Id_From)
          SET @P_Invoice_Date_From        = ISNULL(@P_Invoice_Date_From,'1900-01-01')      
		  SET @P_Invoice_Date_To		  = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)      
		  SET @P_Check_Date_From		  = ISNULL(@P_Check_Date_From,'1900-01-01')      
		  SET @P_Check_Date_To			  = ISNULL(@P_Check_Date_To,@P_Check_Date_From)

      DECLARE @Sql NVARCHAR(Max);

	  DROP TABLE IF EXISTS #tmpe_client_id
      CREATE TABLE #tmpe_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmpe_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql @Sql


	  DROP TABLE IF EXISTS #tmpe_project_id
      CREATE TABLE #tmpe_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmpe_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql @Sql


	  IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)    
	  BEGIN    
      INSERT INTO #tmpe_project_id    
         (    
             project_id    
         )    
      SELECT proj.Project_Id    
      FROM #tmpe_client_id cl    
      JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0    
      END


	  DROP TABLE IF EXISTS #tmpe_union_local_id
	  CREATE TABLE #tmpe_union_local_id 
	  (
	 	union_local_id INT
	  )

      SET @Sql='INSERT INTO #tmpe_union_local_id Select '
               + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql @Sql;


      DROP TABLE IF EXISTS #tmpe_contract_id 
      CREATE TABLE #tmpe_contract_id
      (
         contract_id INT
      )

      SET @Sql='INSERT INTO #tmpe_contract_id Select '
                + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql @Sql
            
	  
	  DROP TABLE IF EXISTS #tmpe_billingkeys    
	  CREATE TABLE #tmpe_billingkeys    
	  (    
	  Tcbillingkey_Id BIGINT,    
	  Line_Type VARCHAR(10)    
	  )    
    
      
      DECLARE @sqltext NVARCHAR(MAX)    
      DECLARE @where NVARCHAR(MAX)    


	   --1.taxes  
		DECLARE @sqltax NVARCHAR(MAX)  
		SET @sqltax = ''   
		    
		SET @sqltax='    
		SELECT distinct btax.timecard_billing_tax_id, ''T'' as Line_Type    
		FROM CapsPay.Pr_Invoice_Group ig    
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0    
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0    
		INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id    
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
		INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id    
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0    
		INNER JOIN Capspay.Tc_Timecard_Billing_Fee bfee ON tch.timecard_header_id = bfee.timecard_header_id AND bfee.is_deleted = 0'   
  
  
		--3.workers comp    
		DECLARE @sqlwc NVARCHAR(MAX)  
		SET @sqlwc = ''    
		 
		SET @sqlwc='     
		SELECT distinct bwc.timecard_billing_workers_comp_id, ''W'' as Line_Type    
		FROM CapsPay.Pr_Invoice_Group ig    
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0    
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0    
		INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id    
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0    
		INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp bwc ON tch.timecard_header_id = bwc.timecard_header_id AND bwc.is_deleted = 0'    
		 
  
		--4.Deductions    
		DECLARE @sqlded NVARCHAR(MAX)  
		SET @sqlded = ''   
		 
		SET @sqlded='   
		SELECT distinct bded.Timecard_Billing_Deduction_Id, ''D'' as Line_Type    
		FROM CapsPay.Pr_Invoice_Group ig    
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0    
		INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0    
		INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id   
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0    
		INNER JOIN Capspay.Tc_Timecard_Billing_Deduction bded ON tch.timecard_header_id = bded.timecard_header_id AND bded.is_deleted = 0'    
  
		--5.project and client tables  
		DECLARE @sqlproj NVARCHAR(MAX)  
		SET @sqlproj = ''  
  
		IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)    
		BEGIN    
		SET @sqlproj = '  
		INNER JOIN #tmpe_project_id p on p.project_id= pb.project_id     
		INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0    
		INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'      
		END 


		--6.unionlocal table
		DECLARE @sqlunLoc NVARCHAR(MAX)
		SET @sqlunLoc = ''

		IF(@P_Union_Local_Id_From IS NOT NULL)
		BEGIN
		SET @sqlunLoc = '
		INNER JOIN #tmpe_union_local_id tu ON tu.union_local_id = tch.union_local_id
		INNER JOIN Capspay.Ax_Union_Local unLoc ON tu.union_local_id = unLoc.union_local_id AND unLoc.Is_Deleted=0'
        END


		--7.contract table
		DECLARE @sqlcont NVARCHAR(MAX)
		SET @sqlcont = ''

		IF(@P_Contract_Id_From IS NOT NULL)
		BEGIN
		SET @sqlcont = '
		INNER JOIN #tmpe_contract_id tc ON tc.contract_id = tch.contract_id '
		END


		--8.where clause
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
                   OR (ig.Invoice_Office_Id >= '+CONVERT(VARCHAR,@P_Office_Id_From)+'  
                       AND ig.Invoice_Office_Id <= '+CONVERT(VARCHAR,@P_Office_Id_To)+'))  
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


			--8.set final sqltext
			SET @sqltext = ''

			
			SET @sqltext = 'INSERT INTO #tmpe_billingkeys (Tcbillingkey_Id, Line_Type)'
			+@sqltax +@sqlproj +@sqlunLoc +@sqlcont +@where+
			'UNION ALL'
			+@sqlfee +@sqlproj +@sqlunLoc +@sqlcont +@where+
			'UNION ALL'
			+@sqlwc +@sqlproj +@sqlunLoc +@sqlcont +@where+
			'UNION ALL'
			+@sqlded +@sqlproj +@sqlunLoc +@sqlcont +@where

			EXEC sp_executesql @sqltext 
			
			
			CREATE INDEX Tbillingid_idx  
			ON #tmpe_billingkeys(Tcbillingkey_Id)  


			--1.TAXES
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
                 ig.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 ig.pay_date AS invoice_date,
                 btax.tk1_val AS TK1_val,
                 btax.tk2_val AS tk2_val,
                 btax.tk3_val AS tk3_val,
                 btax.tk4_val AS tk4_val,
                 btax.tk5_val AS tk5_val,
                 btax.tk6_val AS tk6_val,
                 btax.tk7_val AS tk7_val,
                 btax.tk8_val AS tk8_val,
                 btax.tk9_val AS tk9_val,
                 btax.tk10_val AS tk10_val,
                 btax.tk1_val_fringe AS tk1_val_fringe,
                 schocc.occ_code,
                 schocc.description AS occ_description,
                 NULL AS idFeeType,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 CASE
                   WHEN pr.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 pr.tax_type,
                 CASE
                   WHEN pr.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     pr.overhead_type
                 END AS tax_type_overhead_type,
                 pr.mastertax_code AS tax_type_mastertax_code,
                 pr.description AS tax_type_description,
                 pr.state AS tax_type_state,
                 pr.is_employer AS tax_type_is_employer,
                 pr.is_fed AS tax_type_is_fed,
                 pr.is_state AS tax_type_is_state,
                 pr.is_local AS tax_type_is_local,
                 CASE
                   WHEN pr.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     0
                 END AS idwc_code,
                 0 AS deduction_type_id,
                 NULL AS deduction_type,
                 '' AS deduction_type_description,
                 btax.work_date AS work_date,
                 btax.work_state AS work_state,
                 CASE
                   WHEN pr.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                       ELSE
                         ''
                     END
                 END AS line_type,
                 btax.description AS billing_description,
                 btax.amount AS amount,
                 0 AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(pr.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND pr.is_employer = 1
                         AND pr.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND pr.is_employer = 1
                         AND pr.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(pr.is_employer, 0) <> 1
                         AND pr.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(pr.is_employer, 0) <> 1
                         AND pr.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND pr.is_employer = 1
                         AND pr.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND pr.is_employer = 1
                         AND pr.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(pr.is_employer, 0) <> 1
                         AND pr.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(pr.is_employer, 0) <> 1
                         AND pr.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 unlocal.union_local_id AS idUnionLocal,
                 unlocal.union_id,
                 unlocal.description AS union_description,
                 con.contract_id,
                 con.contract_name,
                 con.description AS contract_description,
                 contype.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_mas.last_name AS eor_employee_last_name,
                 emp_mas.first_name AS eor_employee_first_name,
                 emp_mas.middle_initial AS eor_employee_middle_initial,
                 emp_mas.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 ig.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 ig.office_id,
                 ofc.process_center_name,
                 ofc.process_center_name AS office_process_center_name,
                 ofc.addr_line_1 AS office_addr_line_1,
                 ofc.addr_line_2 AS office_addr_line_2,
                 ofc.addr_city AS office_addr_city,
                 ofc.addr_state AS office_addr_state,
                 ofc.addr_zip AS office_addr_zip,
                 ofc.addr_country AS office_addr_country,
                 ofc.phone AS office_phone,
                 ig.client_id,
                 cl.client_name,
                 ig.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting
      FROM #tmpe_billingkeys bkey
	  INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax ON bkey.Tcbillingkey_Id = btax.Timecard_Billing_Tax_Id AND btax.is_deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON btax.timecard_header_id = tch.timecard_header_id AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted = 0
	  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id AND cl.is_deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id AND ig.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule sch ON sch.schedule_id = schocc.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local unlocal ON unlocal.union_local_id = uncont.union_local_id
      LEFT JOIN  CapsPay.Pr_Tax_Type pr  ON pr.tax_type_id = btax.tax_type_id
      LEFT JOIN  CapsPay.Hg_Contract con ON con.contract_id = uncont.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type contype ON con.contract_type_id = contype.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofc ON ig.office_id = ofc.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_mas ON emp.eor_employee_master_id = emp_mas.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee projemp ON ps.project_employee_id = projemp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = projemp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = btax.client_prod_job_num_id
      WHERE bkey.Line_Type = 'T'  


			--2.FEES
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
                 ig.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 ig.pay_date AS invoice_date,
                 bfee.tk1_val AS TK1_val,
                 bfee.tk2_val AS tk2_val,
                 bfee.tk3_val AS tk3_val,
                 bfee.tk4_val AS tk4_val,
                 bfee.tk5_val AS tk5_val,
                 bfee.tk6_val AS tk6_val,
                 bfee.tk7_val AS tk7_val,
                 bfee.tk8_val AS tk8_val,
                 bfee.tk9_val AS tk9_val,
                 bfee.tk10_val AS tk10_val,
                 bfee.tk1_val_fringe AS tk1_val_fringe,
                 schocc.occ_code,
                 schocc.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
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
                 bfee.work_state AS work_state,
                 bfee.line_type AS line_type,
                 bfee.description AS billing_description,
                 bfee.amount AS amount,
                 (CASE
                    WHEN bfee.fee_type_id IS NOT NULL THEN
                      isnull(bfee.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica,
                 0 AS er_futa,
                 0 er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unlocal.union_local_id AS idUnionLocal,
                 unlocal.union_id,
                 unlocal.description AS union_description,
                 cont.contract_id,
                 cont.contract_name,
                 cont.description AS contract_description,
                 contype.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE isnull(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_mas.last_name AS eor_employee_last_name,
                 emp_mas.first_name AS eor_employee_first_name,
                 emp_mas.middle_initial AS eor_employee_middle_initial,
                 emp_mas.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 ig.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 ig.office_id,
                 ofc.process_center_name,
                 ofc.process_center_name AS office_process_center_name,
                 ofc.addr_line_1 AS office_addr_line_1,
                 ofc.addr_line_2 AS office_addr_line_2,
                 ofc.addr_city AS office_addr_city,
                 ofc.addr_state AS office_addr_state,
                 ofc.addr_zip AS office_addr_zip,
                 ofc.addr_country AS office_addr_country,
                 ofc.phone AS office_phone,
                 ig.client_id,
                 cl.client_name,
                 ig.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting
      FROM #tmpe_billingkeys bkey
	  INNER JOIN Capspay.Tc_Timecard_Billing_Fee bfee ON bkey.Tcbillingkey_Id = bfee.Timecard_Billing_Fee_Id AND bfee.is_deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON bfee.timecard_header_id = tch.timecard_header_id  AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted = 0
	  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id AND cl.is_deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id AND ig.is_deleted = 0
	  INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule sch ON sch.schedule_id = schocc.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local unlocal ON unlocal.union_local_id = uncont.union_local_id
      LEFT JOIN  CapsPay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT JOIN  CapsPay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type contype ON cont.contract_type_id = contype.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofc ON ig.office_id = ofc.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_mas ON emp.eor_employee_master_id = emp_mas.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = bfee.client_prod_job_num_id
      WHERE bkey.Line_Type = 'F'


			--3.WORKERS COMP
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
			SELECT bwc.Timecard_Billing_Workers_Comp_Id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 ig.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 ig.pay_date AS invoice_date,
                 bwc.tk1_val AS TK1_val,
                 bwc.tk2_val AS tk2_val,
                 bwc.tk3_val AS tk3_val,
                 bwc.tk4_val AS tk4_val,
                 bwc.tk5_val AS tk5_val,
                 bwc.tk6_val AS tk6_val,
                 bwc.tk7_val AS tk7_val,
                 bwc.tk8_val AS tk8_val,
                 bwc.tk9_val AS tk9_val,
                 bwc.tk10_val AS tk10_val,
                 bwc.tk1_val_fringe AS tk1_val_fringe,
                 schocc.occ_code,
                 schocc.description AS occ_description,
                 NULL AS idFeeType,			  
                 '' AS fee_type,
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
                 COALESCE(bwc.work_state, '') AS work_state,
                 'W' AS line_type,
                 IIF(LEN(RTRIM(LTRIM(ISNULL(bwc.description, '')))) = 0, 'WC', bwc.description) AS billing_description,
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
                 unlocal.union_local_id AS idUnionLocal,
                 --	tch.union_id,
                 unlocal.union_id,
                 unlocal.description AS union_description,
                 cont.contract_id,
                 cont.contract_name,
                 cont.description AS contract_description,
                 contype.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE ISNULL(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_mas.last_name AS eor_employee_last_name,
                 emp_mas.first_name AS eor_employee_first_name,
                 emp_mas.middle_initial AS eor_employee_middle_initial,
                 emp_mas.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 ig.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 ig.office_id,
                 ofc.process_center_name,
                 ofc.process_center_name AS office_process_center_name,
                 ofc.addr_line_1 AS office_addr_line_1,
                 ofc.addr_line_2 AS office_addr_line_2,
                 ofc.addr_city AS office_addr_city,
                 ofc.addr_state AS office_addr_state,
                 ofc.addr_zip AS office_addr_zip,
                 ofc.addr_country AS office_addr_country,
                 ofc.phone AS office_phone,
                 ig.client_id,
                 cl.client_name,
                 ig.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting
      FROM #tmpe_billingkeys bkey
	  INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp bwc ON bkey.Tcbillingkey_Id = bwc.Timecard_Billing_Workers_Comp_Id  AND bwc.is_deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = bwc.timecard_header_id AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id  AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted = 0
	  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id  AND cl.is_deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id AND ig.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = bwc.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule sch ON sch.schedule_id = schocc.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local unlocal ON unlocal.union_local_id = uncont.union_local_id
      LEFT JOIN  CapsPay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type contype ON cont.contract_type_id = contype.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofc ON ig.office_id = ofc.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_mas ON emp.eor_employee_master_id = emp_mas.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(bwc.client_prod_job_num_id, NULL)
      WHERE bkey.Line_Type = 'W' 


			--4.DEDUCTIONS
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
      SELECT     ded.timecard_billing_deduction_id AS timecard_billing_id,
                 tch.timecard_header_id,
                 ps.pay_sheet_id,
                 ps.pay_date AS pay_sheet_pay_date,
                 ig.invoice_group_id,
                 tch.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 ig.pay_date AS invoice_date,
                 ded.tk1_val AS TK1_val,
                 ded.tk2_val AS tk2_val,
                 ded.tk3_val AS tk3_val,
                 ded.tk4_val AS tk4_val,
                 ded.tk5_val AS tk5_val,
                 ded.tk6_val AS tk6_val,
                 ded.tk7_val AS tk7_val,
                 ded.tk8_val AS tk8_val,
                 ded.tk9_val AS tk9_val,
                 ded.tk10_val AS tk10_val,
                 COALESCE(ded.tk1_val, ded.tk1_val_fringe) AS tk1_val_fringe,
                 schocc.occ_code,
                 schocc.description AS occ_description,
                 NULL AS idFeeType,
                 '' AS fee_type,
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
                 NULL AS idwc_code,
                 Pr_Deduction_Type.deduction_type_id AS deduction_type_id,
                 Pr_Deduction_Type.deduction_type AS deduction_type,
                 Pr_Deduction_Type.description AS deduction_type_description,
                 COALESCE(ded.work_date, pb.work_start_date) AS work_date,
                 COALESCE(ded.work_state, '') AS work_state,
                 'D' AS line_type,
                 IIF(LEN(RTRIM(LTRIM(ISNULL(ded.description, '')))) = 0, 'DEDUCTION', ded.description) AS billing_description,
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
                 unlocal.union_local_id AS idUnionLocal,
                 unlocal.union_id,
                 unlocal.description AS union_description,
                 cont.contract_id,
                 cont.contract_name,
                 cont.description AS contract_description,
                 contype.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 CASE ISNULL(eor_corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 emp_mas.last_name AS eor_employee_last_name,
                 emp_mas.first_name AS eor_employee_first_name,
                 emp_mas.middle_initial AS eor_employee_middle_initial,
                 emp_mas.ssn AS eor_employee_ssn,
                 eor_corp.corp_name AS eor_loan_out_corp_name,
                 eor_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 ig.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 ig.office_id,
                 ofc.process_center_name,
                 ofc.process_center_name AS office_process_center_name,
                 ofc.addr_line_1 AS office_addr_line_1,
                 ofc.addr_line_2 AS office_addr_line_2,
                 ofc.addr_city AS office_addr_city,
                 ofc.addr_state AS office_addr_state,
                 ofc.addr_zip AS office_addr_zip,
                 ofc.addr_country AS office_addr_country,
                 ofc.phone AS office_phone,
                 ig.client_id,
                 cl.client_name,
                 ig.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting
      FROM #tmpe_billingkeys bkey
	  INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded ON bkey.Tcbillingkey_Id = ded.Timecard_Billing_Deduction_Id AND ded.Is_Deleted = 0
	  INNER JOIN CapsPay.Tc_Timecard_Header tch ON ded.timecard_header_id = tch.timecard_header_id  AND tch.is_deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted = 0
	  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id AND cl.is_deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id AND ig.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = ded.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule sch ON sch.schedule_id = schocc.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = sch.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local unlocal ON unlocal.union_local_id = uncont.union_local_id
      LEFT JOIN  CapsPay.Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = ded.deduction_type_id
      LEFT JOIN  CapsPay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
      LEFT JOIN  CapsPay.Hg_Contract_Type contype ON cont.contract_type_id = contype.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ofc ON ig.office_id = ofc.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master emp_mas ON emp.eor_employee_master_id = emp_mas.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp eor_corp ON ps.eor_loan_out_corp_id = eor_corp.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
      LEFT JOIN  CapsPay.Em_Employee em ON em.employee_id = proj_emp.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(ded.client_prod_job_num_id, NULL)
      WHERE bkey.Line_Type = 'D'


	  IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      SELECT DISTINCT
             idfee_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingfeescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingfeescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingfeescostcodes ON #stt_Billings.idbatch = #tmpbillingfeescostcodes.idbatch
                                              AND #stt_Billings.idfee_type = #tmpbillingfeescostcodes.idfee_type
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idfee_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      /* 2.)  fix tax lines */
      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      SELECT DISTINCT
             idtax_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingtaxescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idtax_type
	   ON [dbo].[#stt_billings] ([idtax_type])
	   INCLUDE ([idbatch],[tk1_val_fringe]);

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_Billings.idbatch = #tmpbillingtaxescostcodes.idbatch
                                               AND #stt_Billings.idtax_type = #tmpbillingtaxescostcodes.idtax_type
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idtax_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      /* 3.)  fix workers compensation lines */
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

      SELECT DISTINCT
             idwc_code,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingwccostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idwc_code
	   ON [dbo].[#stt_billings] ([idwc_code])
	   INCLUDE ([idbatch],[tk1_val_fringe]);

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingwccostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingwccostcodes ON #stt_Billings.idbatch = #tmpbillingwccostcodes.idbatch
                                            AND #stt_Billings.idwc_code = #tmpbillingwccostcodes.idwc_code
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idwc_code IS NOT NULL

	  CREATE NONCLUSTERED INDEX IX_#stt_billings_idfee_type
	   ON [dbo].[#stt_billings] ([idfee_type])
	   INCLUDE ([idbatch],[tk1_val_fringe]);



	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idbatch_idfee_type
	   ON [dbo].[#stt_billings] ([idbatch],[idfee_type])
	   INCLUDE ([tk1_val_fringe]);

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idbatch_idtax_type
	   ON [dbo].[#stt_billings] ([idbatch],[idtax_type])
	   INCLUDE ([tk1_val_fringe]);



      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes


		END TRY

      BEGIN CATCH
          SELECT ERROR_NUMBER() AS ErrorNumber,
                 ERROR_SEVERITY() AS ErrorSeverity,
                 ERROR_STATE() AS ErrorState,
                 ERROR_PROCEDURE() AS ErrorProcedure,
                 ERROR_LINE() AS ErrorLine,
                 ERROR_MESSAGE() AS ErrorMessage;
      END CATCH

  END

Go