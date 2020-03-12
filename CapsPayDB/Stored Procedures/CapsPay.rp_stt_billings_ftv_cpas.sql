SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_billings_ftv_cpas] @P_Eor_Id                    INT,
                                          @P_Invoice_Group_Id_From     BIGINT,
                                          @P_Invoice_Group_Id_To       BIGINT,
                                          @P_Invoice_Id_From           BIGINT,
                                          @P_Invoice_Id_To             BIGINT,
                                          @P_Invoice_Number_From      BIGINT,
                                          @P_Invoice_Number_To        BIGINT,
                                          @P_Batch_Id_From             BIGINT,
                                          @P_Batch_Id_To               BIGINT,
                                          @P_Office_Id_From            BIGINT,
                                          @P_Office_Id_To              BIGINT,
                                          @P_Process_Center_Name_From VARCHAR(50),
                                          @P_Process_Center_Name_To   VARCHAR(50),
                                          @P_Client_Id_From            INT,
                                          @P_Client_Id_To              INT,
                                          @P_Client_Name_From         VARCHAR(100),
                                          @P_Client_Name_To           VARCHAR(100),
                                          @P_Project_Id_From           INT,
                                          @P_Project_Id_To             INT,
                                          @P_Proj_Name_From           VARCHAR(50),
                                          @P_Proj_Name_To             VARCHAR(50),
                                          @P_Union_Local_From        VARCHAR(50),
                                          @P_Union_Local_To          VARCHAR(50),
                                          @P_Union_Id_From            BIGINT,
                                          @P_Union_Id_To              BIGINT,
                                          @P_Contract_Id_From          BIGINT,
                                          @P_Contract_Id_To           BIGINT,
                                          @P_Contract_Name_From       VARCHAR(50),
                                          @P_Contract_Name_To         VARCHAR(50),
                                          @P_Invoice_Date_From         DATE,
                                          @P_Invoice_Date_To           DATE,
                                          @P_Check_Date_From           DATE,
                                          @P_Check_Date_To             DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Testing
      /*
    exec   capspay.[rp_stt_billings_ftv_cpas]
      1, -- ideor                  
      NULL, -- idinvoice_group_from
      NULL, -- idinvoice_group_to  
      NULL, -- idinvoice_from      
      NULL, -- idinvoice_to        
      '1000565531', -- invoice_number_from  
      '1000565531', -- invoice_number_to    
      NULL, -- idbatch_from             
      NULL, -- idbatch_to               
      NULL, -- idoffice_from            
      NULL, -- idoffice_to              
      NULL, -- process_center_name_from 
      NULL, -- process_center_name_to   
      NULL, -- idclient_from            
      NULL, -- idclient_to              
      NULL, -- client_name_from         
      NULL, -- client_name_to           
      NULL, -- idproject_from           
      NULL, -- idproject_to             
      NULL, -- proj_name_from           
      NULL, -- proj_name_to             
      NULL, -- idunionlocal_from        
      NULL, -- idunionlocal_to          
      NULL, -- union_id_from            
      NULL, -- union_id_to              
      NULL, -- idcontract_from          
      NULL, -- idcontract_to            
      NULL, -- contract_name_from       
      NULL, -- contract_name_to         
      NULL, -- invoicedate_from         
      NULL, -- invoicedate_to           
      NULL, -- checkdate_from           
      NULL -- checkdate_to             
      
      */
--
--Taxes
--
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
      SELECT     tax.Timecard_Billing_Tax_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(tax.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(tax.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(tax.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(tax.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(tax.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(tax.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(tax.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(tax.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(tax.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(tax.tk10_val)) AS tk10_val,
				LTRIM(RTRIM(tax.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 NULL AS idfee_type,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 CASE
                   WHEN taxType.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     tax.Tax_Type_Id
                 END AS idTax_type,
                 taxType.Tax_Type,
                 CASE
                   WHEN taxType.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     taxType.overhead_type
                 END AS tax_type_overhead_type,
                 taxType.mastertax_code AS tax_type_mastertax_code,
                 taxType.description AS tax_type_description,
                 taxType.state AS tax_type_state,
                 taxType.is_employer AS tax_type_is_employer,
                 taxType.is_fed AS tax_type_is_fed,
                 taxType.is_state AS tax_type_is_state,
                 taxType.is_local AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS iddeduction_type,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 COALESCE(tax.work_date, batch.work_start_date) AS work_date,
                 tax.work_state AS work_state,
                 CASE	
					WHEN taxType.Mastertax_Code like '%WA II%' THEN
						'W'
					ELSE	
						'T' 
					END
				 AS line_type,
                 tax.description AS billing_description,
                 tax.amount AS amount,
                 0 AS fee_amount,
                 CASE	
					WHEN tax.Tax_Type_Id IS NOT NULL
						and isnull(taxType.Mastertax_Code,'') NOT LIKE '%WA II%' THEN
							isnull(tax.amount,0)
						ELSE	
							0
				 END as tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%FICA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%MEDI%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%FICA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%MEDI%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%FUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%SUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%FUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%SUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 Clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 tax.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting
      FROM       Capspay.Pa_batch batch 
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = TcHed.Batch_Id
                                       AND tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet paysht		on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
													and paysht.Is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tax	on tched.Timecard_Header_Id = tax.Timecard_Header_Id
														and tax.Is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on tax.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Pr_Tax_Type taxType ON taxType.Tax_Type_Id = tax.Tax_Type_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE      (aeor.Eor_Id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                           AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (pri.Invoice_Id >= @P_Invoice_Id_From
                           AND pri.Invoice_Id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (pri.Invoice_Num >= @P_Invoice_Number_From
                           AND pri.Invoice_Num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.Batch_Id >= @P_Batch_Id_From
                           AND batch.Batch_Id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (clc.am_customer_num >= @P_Client_Name_From
                           AND clc.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (proj.proj_name >= @P_Proj_Name_From
                           AND proj.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (prgroup.Invoice_Office_Id >= @P_Office_Id_From
                           AND prgroup.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (axo.process_center_name >= @P_Process_Center_Name_From
                           AND axo.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (prgroup.Client_Id >= @P_Client_Id_From
                           AND prgroup.Client_Id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (prgroup.Project_Id >= @P_Project_Id_From
                           AND prgroup.Project_Id <= @P_Project_Id_To))
                 AND (@P_Union_Local_From IS NULL
                       OR (unloc.Union_Local_Id >= @P_Union_Local_From
                           AND unloc.Union_Local_Id <= @P_Union_Local_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (unloc.Union_Id >= @P_Union_Id_From
                           AND unloc.Union_Id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.Contract_Id >= @P_Contract_Id_From
                           AND cont.Contract_Id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (hgc.contract_name >= @P_Contract_Name_From
                           AND hgc.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (paysht.pay_date >= @P_Check_Date_From
                           AND paysht.pay_date <= @P_Check_Date_To))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
--
--FEES
--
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
      SELECT     fee.Timecard_Billing_Fee_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(fee.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(fee.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(fee.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(fee.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(fee.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(fee.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(fee.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(fee.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(fee.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(fee.tk10_val)) AS tk10_val,
				 LTRIM(RTRIM(fee.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 fee.Fee_Type_Id AS idfee_type,
                 feeType.Fee_Type AS fee_type,
                 feeType.Description AS fee_description,
                 feeType.overhead_type_id AS idoverhead_type,
                 0 AS idTax_type,
                 NULL as Tax_Type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS iddeduction_type,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 COALESCE(fee.work_date, batch.work_start_date) AS work_date,
                 fee.work_state AS work_state,
                 'F' AS line_type,
                 fee.description AS billing_description,
                 fee.amount AS amount,
                 CASE
					WHEN fee.Fee_Type_Id IS NOT NULL THEN
						isnull(fee.Amount,0)
					ELSE
						0
					END AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica,
                 0 AS er_futa,
                 0 AS er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 Clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 fee.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting
      FROM       Capspay.Pa_batch batch 
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = TcHed.Batch_Id
                                       AND tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet paysht		on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
													and paysht.Is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee	on tched.Timecard_Header_Id = fee.Timecard_Header_Id
														and fee.Is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on fee.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Cf_Fee_Type feeType	on fee.Fee_Type_Id = feeType.Fee_Type_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE      (aeor.Eor_Id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                           AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (pri.Invoice_Id >= @P_Invoice_Id_From
                           AND pri.Invoice_Id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (pri.Invoice_Num >= @P_Invoice_Number_From
                           AND pri.Invoice_Num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.Batch_Id >= @P_Batch_Id_From
                           AND batch.Batch_Id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (clc.am_customer_num >= @P_Client_Name_From
                           AND clc.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (proj.proj_name >= @P_Proj_Name_From
                           AND proj.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (prgroup.Invoice_Office_Id >= @P_Office_Id_From
                           AND prgroup.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (axo.process_center_name >= @P_Process_Center_Name_From
                           AND axo.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (prgroup.Client_Id >= @P_Client_Id_From
                           AND prgroup.Client_Id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (prgroup.Project_Id >= @P_Project_Id_From
                           AND prgroup.Project_Id <= @P_Project_Id_To))
                 AND (@P_Union_Local_From IS NULL
                       OR (unloc.Union_Local_Id >= @P_Union_Local_From
                           AND unloc.Union_Local_Id <= @P_Union_Local_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (unloc.Union_Id >= @P_Union_Id_From
                           AND unloc.Union_Id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.Contract_Id >= @P_Contract_Id_From
                           AND cont.Contract_Id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (hgc.contract_name >= @P_Contract_Name_From
                           AND hgc.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (paysht.pay_date >= @P_Check_Date_From
                           AND paysht.pay_date <= @P_Check_Date_To))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
--
--Workers Comp
--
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
      SELECT     comp.Timecard_Billing_Workers_Comp_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(comp.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(comp.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(comp.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(comp.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(comp.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(comp.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(comp.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(comp.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(comp.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(comp.tk10_val)) AS tk10_val,
				 LTRIM(RTRIM(comp.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 NULL AS idfee_type,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 NULL AS idTax_type,
                 NULL as Tax_Type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 comp.Wc_Code_Id AS idwc_code,
                 NULL AS iddeduction_type,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 COALESCE(comp.work_date, batch.work_start_date) AS work_date,
                 comp.work_state AS work_state,
                 'W' AS line_type,
                 comp.description AS billing_description,
                 comp.amount AS amount,
                 0 AS fee_amount,
                 0 AS tax_amount,
                 comp.amount AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica,
                 0 AS er_futa,
                 0 AS er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 comp.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting
      FROM       Capspay.Pa_batch batch 
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = TcHed.Batch_Id
                                       AND tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet paysht		on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
													and paysht.Is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp comp	on tched.Timecard_Header_Id = comp.Timecard_Header_Id
														and comp.Is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on comp.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE      (aeor.Eor_Id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                           AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (pri.Invoice_Id >= @P_Invoice_Id_From
                           AND pri.Invoice_Id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (pri.Invoice_Num >= @P_Invoice_Number_From
                           AND pri.Invoice_Num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.Batch_Id >= @P_Batch_Id_From
                           AND batch.Batch_Id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (clc.am_customer_num >= @P_Client_Name_From
                           AND clc.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (proj.proj_name >= @P_Proj_Name_From
                           AND proj.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (prgroup.Invoice_Office_Id >= @P_Office_Id_From
                           AND prgroup.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (axo.process_center_name >= @P_Process_Center_Name_From
                           AND axo.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (prgroup.Client_Id >= @P_Client_Id_From
                           AND prgroup.Client_Id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (prgroup.Project_Id >= @P_Project_Id_From
                           AND prgroup.Project_Id <= @P_Project_Id_To))
                 AND (@P_Union_Local_From IS NULL
                       OR (unloc.Union_Local_Id >= @P_Union_Local_From
                           AND unloc.Union_Local_Id <= @P_Union_Local_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (unloc.Union_Id >= @P_Union_Id_From
                           AND unloc.Union_Id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.Contract_Id >= @P_Contract_Id_From
                           AND cont.Contract_Id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (hgc.contract_name >= @P_Contract_Name_From
                           AND hgc.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (paysht.pay_date >= @P_Check_Date_From
                           AND paysht.pay_date <= @P_Check_Date_To))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
--
--Billing Deductions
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
      SELECT     ded.Timecard_Billing_Deduction_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(ded.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(ded.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(ded.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(ded.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(ded.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(ded.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(ded.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(ded.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(ded.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(ded.tk10_val)) AS tk10_val,
				 LTRIM(RTRIM(ded.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 NULL AS idfee_type,
                 '' AS fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
                 null AS idTax_type,
                 NULL as Tax_Type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 ded.Deduction_Type_Id AS iddeduction_type,
                 dedType.Deduction_Type AS deduction_type,
                 dedType.Description AS deduction_type_description,
                 COALESCE(ded.work_date, batch.work_start_date) AS work_date,
                 ded.work_state AS work_state,
                 'D' AS line_type,
                 ded.description AS billing_description,
                 ded.amount AS amount,
                 0 AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 ISNULL(ded.amount,0) AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica,
                 0 AS er_futa,
                 0 AS er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 ded.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting
      FROM       Capspay.Pa_batch batch 
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = TcHed.Batch_Id
                                       AND tcHed.Is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet paysht		on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
													and paysht.Is_Deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded	on tched.Timecard_Header_Id = ded.Timecard_Header_Id
														and ded.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Deduction_Type dedType		on ded.Deduction_Type_Id = dedType.Deduction_type_Id
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on ded.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE      (aeor.Eor_Id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                           AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (pri.Invoice_Id >= @P_Invoice_Id_From
                           AND pri.Invoice_Id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (pri.Invoice_Num >= @P_Invoice_Number_From
                           AND pri.Invoice_Num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.Batch_Id >= @P_Batch_Id_From
                           AND batch.Batch_Id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (clc.am_customer_num >= @P_Client_Name_From
                           AND clc.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (proj.proj_name >= @P_Proj_Name_From
                           AND proj.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (prgroup.Invoice_Office_Id >= @P_Office_Id_From
                           AND prgroup.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (axo.process_center_name >= @P_Process_Center_Name_From
                           AND axo.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (prgroup.Client_Id >= @P_Client_Id_From
                           AND prgroup.Client_Id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (prgroup.Project_Id >= @P_Project_Id_From
                           AND prgroup.Project_Id <= @P_Project_Id_To))
                 AND (@P_Union_Local_From IS NULL
                       OR (unloc.Union_Local_Id >= @P_Union_Local_From
                           AND unloc.Union_Local_Id <= @P_Union_Local_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (unloc.Union_Id >= @P_Union_Id_From
                           AND unloc.Union_Id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.Contract_Id >= @P_Contract_Id_From
                           AND cont.Contract_Id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (hgc.contract_name >= @P_Contract_Name_From
                           AND hgc.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (paysht.pay_date >= @P_Check_Date_From
                           AND paysht.pay_date <= @P_Check_Date_To))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))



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
             JOIN #tmpbillingfeescostcodes ON #stt_billings.idbatch = #tmpbillingfeescostcodes.idbatch
                                              AND #stt_billings.idfee_type = #tmpbillingfeescostcodes.idfee_type
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idfee_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      
      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      SELECT DISTINCT
             idtax_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingtaxescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_billings.idbatch = #tmpbillingtaxescostcodes.idbatch
                                               AND #stt_billings.idtax_type = #tmpbillingtaxescostcodes.idtax_type
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idtax_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

      SELECT DISTINCT
             idwc_code,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingwccostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingwccostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingwccostcodes ON #stt_billings.idbatch = #tmpbillingwccostcodes.idbatch
                                            AND #stt_billings.idwc_code = #tmpbillingwccostcodes.idwc_code
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idwc_code IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes
  END

GO
