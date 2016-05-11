SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[rp_stt_billings_ftv_cpas] @IdeOr                    VARCHAR(50),
                                                  @IdInvoice_Group_From     VARCHAR(50),
                                                  @IdInvoice_Group_To       VARCHAR(50),
                                                  @IdInvoice_From           VARCHAR(50),
                                                  @IdInvoice_To             VARCHAR(50),
                                                  @Invoice_Number_From      VARCHAR(50),
                                                  @Invoice_Number_To        VARCHAR(50),
                                                  @IdBatch_From             VARCHAR(50),
                                                  @IdBatch_To               VARCHAR(50),
                                                  @IdOffice_From            VARCHAR(50),
                                                  @IdOffice_To              VARCHAR(50),
                                                  @Process_Center_Name_From VARCHAR(50),
                                                  @Process_Center_Name_To   VARCHAR(50),
                                                  @IdClient_From            VARCHAR(50),
                                                  @IdClient_To              VARCHAR(50),
                                                  @Client_Name_From         VARCHAR(50),
                                                  @Client_Name_To           VARCHAR(50),
                                                  @IdProject_From           VARCHAR(50),
                                                  @IdProject_To             VARCHAR(50),
                                                  @Proj_Name_From           VARCHAR(50),
                                                  @Proj_Name_To             VARCHAR(50),
                                                  @IdUnionLocal_From        VARCHAR(50),
                                                  @IdUnionLocal_To          VARCHAR(50),
                                                  @Union_Id_From            VARCHAR(50),
                                                  @Union_Id_To              VARCHAR(50),
                                                  @IdContract_From          VARCHAR(50),
                                                  @IdContract_To            VARCHAR(50),
                                                  @Contract_Name_From       VARCHAR(50),
                                                  @Contract_Name_To         VARCHAR(50),
                                                  @InvoiceDate_From         VARCHAR(50),
                                                  @InvoiceDate_To           VARCHAR(50),
                                                  @CheckDate_From           VARCHAR(50),
                                                  @CheckDate_To             VARCHAR(50)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Testing
      /*
       rp_stt_billings_v2
      1, -- ideor                  
      NULL, -- idinvoice_group_from
      NULL, -- idinvoice_group_to  
      NULL, -- idinvoice_from      
      NULL, -- idinvoice_to        
      '1000499689', -- invoice_number_from  
      '1000499689', -- invoice_number_to    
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
      SELECT     Tc_timecard_billing.idtimecard_billing,
                 Tc_timecard_header.idtimecard_header,
                 Ps_pay_sheet.idpay_sheet,
                 Ps_pay_sheet.pay_date AS pay_sheet_pay_date,
                 Pr_invoice_group.idinvoice_group,
                 Pc_pay_card.idpay_card,
                 Pa_batch.idbatch,
                 Pr_invoice.idinvoice,
                 Pr_invoice.invoice_num,
                 Pr_invoice_group.pay_date AS invoice_date,
                 LTRIM(RTRIM(Tc_timecard_billing.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(Tc_timecard_billing.tk10_val)) AS tk10_val,
                 CASE
                   WHEN Tc_timecard_billing.line_code = 'D' THEN
                     COALESCE(LTRIM(RTRIM(Tc_timecard_billing.tk1_val)), LTRIM(RTRIM(Tc_timecard_billing.tk1_val_fringe)))
                   ELSE
                     LTRIM(RTRIM(Tc_timecard_billing.tk1_val_fringe))
                 END AS tk1_val_fringe,
                 -- 	tc_timecard_header.occ_code,
                 -- 	tc_timecard_header.occ_description,
                 Hg_schedule_occupation.occ_code,
                 Hg_schedule_occupation.description AS occ_description,
                 Tc_timecard_billing.idfee_type,
                 Cf_fee_type.fee_type,
                 Cf_fee_type.description AS fee_description,
                 Cf_fee_type.idoverhead_type AS idoverhead_type,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     Tc_timecard_billing.idtax_type
                 END AS idTax_type,
                 Pr_tax_type.tax_type,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_tax_type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_tax_type.mastertax_code AS tax_type_mastertax_code,
                 Pr_tax_type.description AS tax_type_description,
                 Pr_tax_type.state AS tax_type_state,
                 Pr_tax_type.is_employer AS tax_type_is_employer,
                 Pr_tax_type.is_fed AS tax_type_is_fed,
                 Pr_tax_type.is_state AS tax_type_is_state,
                 Pr_tax_type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     Tc_timecard_billing.idwc_code
                 END AS idwc_code,
                 Tc_timecard_billing.iddeduction_type,
                 Pr_deduction_type.deduction_type,
                 Pr_deduction_type.description AS deduction_type_description,
                 --	tc_timecard_billing.work_date,
                 COALESCE(Tc_timecard_billing.work_date, Pa_batch.work_start_date) AS work_date,
                 Tc_timecard_billing.work_state AS work_state,
                 CASE
                   WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     Tc_timecard_billing.line_type
                 END AS line_type,
                 Tc_timecard_billing.description AS billing_description,
                 Tc_timecard_billing.amount AS amount,
                 (CASE
                    WHEN Tc_timecard_billing.idfee_type IS NOT NULL THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND isnull(Pr_tax_type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 (CASE
                    WHEN Tc_timecard_billing.idwc_code IS NOT NULL THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    --		ELSE 0 END) AS wc_amount,
                    WHEN Pr_tax_type.mastertax_code LIKE '%WA II%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS wc_amount,
                 (CASE
                    WHEN Tc_timecard_billing.iddeduction_type IS NOT NULL THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS deduction_amount,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%FICA%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%MEDI%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%FICA%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%MEDI%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%FUTA%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND Pr_tax_type.is_employer = 1
                         AND Pr_tax_type.tax_type LIKE '%SUTA%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%FUTA%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN Tc_timecard_billing.idtax_type IS NOT NULL
                         AND isnull(Pr_tax_type.is_employer, 0) <> 1
                         AND Pr_tax_type.tax_type LIKE '%SUTA%' THEN
                      isnull(Tc_timecard_billing.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_union_local.idunionlocal AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_union_local.union_id,
                 Ax_union_local.description AS union_description,
                 --	tc_timecard_header.idContract,
                 Hg_contract.idcontract,
                 Hg_contract.contract_name,
                 Hg_contract.description AS contract_description,
                 Hg_contract.contract_type,
                 Ps_pay_sheet.idproject_employee AS idproject_employee,
                 Ps_pay_sheet.ideor_employee AS ideor_employee,
                 Pc_pay_card.is_corp AS pay_card_is_corp,
                 Eo_eor_employee.last_name AS eor_employee_last_name,
                 Eo_eor_employee.first_name AS eor_employee_first_name,
                 Eo_eor_employee.middle_initial AS eor_employee_middle_initial,
                 Eo_eor_employee.ssn AS eor_employee_ssn,
                 Eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
                 Eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_employee.am_employee_num AS am_employee_num,
                 Pr_invoice_group.ideor,
                 Aa_eor.corp_code AS eor_corp_code,
                 Aa_eor.corp_name AS eor_corp_name,
                 Pr_invoice_group.idoffice,
                 Ax_office.process_center_name,
                 Ax_office.process_center_name AS office_process_center_name,
                 Ax_office.addr_line_1 AS office_addr_line_1,
                 Ax_office.addr_line_2 AS office_addr_line_2,
                 Ax_office.addr_city AS office_addr_city,
                 Ax_office.addr_state AS office_addr_state,
                 Ax_office.addr_zip AS office_addr_zip,
                 Ax_office.addr_country AS office_addr_country,
                 Ax_office.phone AS office_phone,
                 Pr_invoice_group.idclient,
                 Cl_client.client_name,
                 Pr_invoice_group.idproject,
                 Cl_project.proj_name,
                 Cl_project.job_number,
                 Tc_timecard_billing.idclient_prod_job_num,
                 Pr_invoice_group.is_checks_printed,
                 Pr_invoice_group.is_sent_to_accounting
      FROM       Pc_pay_card
      INNER JOIN Pa_batch ON Pc_pay_card.idbatch = Pa_batch.idbatch
                             AND Pc_pay_card.deleted = 0
                             AND Pa_batch.deleted = 0
      INNER JOIN Cl_project ON Pa_batch.idproject = Cl_project.idproject
      INNER JOIN Cl_client ON Cl_project.idclient = Cl_client.idclient
      INNER JOIN Pr_invoice ON Pa_batch.idinvoice = Pr_invoice.idinvoice
                               AND Pr_invoice.deleted = 0
      INNER JOIN Pr_invoice_group ON Pr_invoice.idinvoice_group = Pr_invoice_group.idinvoice_group
                                     AND Pr_invoice_group.deleted = 0
      INNER JOIN Tc_timecard_header ON Pc_pay_card.idtimecard_header = Tc_timecard_header.idtimecard_header
                                       AND Tc_timecard_header.deleted = 0
      INNER JOIN Ps_pay_sheet ON Tc_timecard_header.idpay_sheet = Ps_pay_sheet.idpay_sheet
                                 AND Ps_pay_sheet.deleted = 0
      INNER JOIN Tc_timecard_billing ON Tc_timecard_header.idtimecard_header = Tc_timecard_billing.idtimecard_header
                                        AND Tc_timecard_billing.deleted = 0
      INNER JOIN Aa_eor ON Pr_invoice_group.ideor = Aa_eor.ideor
      LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.idscheduleoccupation = Tc_timecard_billing.idscheduleoccupation
      LEFT JOIN  Hg_schedule ON Hg_schedule.idschedule = Hg_schedule_occupation.idschedule
      LEFT JOIN  Hg_union_contract ON Hg_union_contract.idunioncontract = Hg_schedule.idunioncontract
      LEFT JOIN  Ax_union_local ON Ax_union_local.idunionlocal = Hg_union_contract.idunionlocal
      LEFT JOIN  Cf_fee_type ON Cf_fee_type.idfee_type = Tc_timecard_billing.idfee_type
      LEFT JOIN  Pr_tax_type ON Pr_tax_type.idtax_type = Tc_timecard_billing.idtax_type
      LEFT JOIN  Pr_deduction_type ON Pr_deduction_type.iddeduction_type = Tc_timecard_billing.iddeduction_type
      LEFT JOIN  Hg_contract ON Hg_contract.idcontract = Hg_union_contract.idcontract
      LEFT JOIN  Ax_office ON Pr_invoice_group.idoffice = Ax_office.idoffice
      LEFT JOIN  Eo_eor_employee ON Ps_pay_sheet.ideor_employee = Eo_eor_employee.ideor_employee
      LEFT JOIN  Eo_eor_loan_out_corp ON Ps_pay_sheet.ideor_loan_out_corp = Eo_eor_loan_out_corp.ideor_loan_out_corp
      LEFT JOIN  Em_project_employee ON Ps_pay_sheet.idproject_employee = Em_project_employee.idproject_employee
      LEFT JOIN  Em_employee ON Em_employee.idemployee = Em_project_employee.idemployee
      WHERE      (Aa_eor.ideor = @IdeOr)
                 AND (@IdInvoice_Group_From IS NULL
                       OR (Pr_invoice_group.idinvoice_group >= @IdInvoice_Group_From
                           AND Pr_invoice_group.idinvoice_group <= @IdInvoice_Group_To))
                 AND (@IdInvoice_From IS NULL
                       OR (Pr_invoice.idinvoice >= @IdInvoice_From
                           AND Pr_invoice.idinvoice <= @IdInvoice_To))
                 AND (@Invoice_Number_From IS NULL
                       OR (Pr_invoice.invoice_num >= @Invoice_Number_From
                           AND Pr_invoice.invoice_num <= @Invoice_Number_To))
                 AND (@IdBatch_From IS NULL
                       OR (Pa_batch.idbatch >= @IdBatch_From
                           AND Pa_batch.idbatch <= @IdBatch_To))
                 AND (@Client_Name_From IS NULL
                       OR (Cl_client.am_customer_num >= @Client_Name_From
                           AND Cl_client.am_customer_num <= @Client_Name_To))
                 AND (@Proj_Name_From IS NULL
                       OR (Cl_project.proj_name >= @Proj_Name_From
                           AND Cl_project.proj_name <= @Proj_Name_To))
                 AND (@InvoiceDate_From IS NULL
                       OR (Pr_invoice_group.pay_date >= @InvoiceDate_From
                           AND Pr_invoice_group.pay_date <= @InvoiceDate_To))
                 AND (@IdOffice_From IS NULL
                       OR (Pr_invoice_group.idoffice_invoice >= @IdOffice_From
                           AND Pr_invoice_group.idoffice_invoice <= @IdOffice_To))
                 AND (@Process_Center_Name_From IS NULL
                       OR (Ax_office.process_center_name >= @Process_Center_Name_From
                           AND Ax_office.process_center_name <= @Process_Center_Name_To))
                 AND (@IdClient_From IS NULL
                       OR (Pr_invoice_group.idclient >= @IdClient_From
                           AND Pr_invoice_group.idclient <= @IdClient_To))
                 AND (@IdProject_From IS NULL
                       OR (Pr_invoice_group.idproject >= @IdProject_From
                           AND Pr_invoice_group.idproject <= @IdProject_To))
                 AND (@IdUnionLocal_From IS NULL
                       OR (Ax_union_local.idunionlocal >= @IdUnionLocal_From
                           AND Ax_union_local.idunionlocal <= @IdUnionLocal_To))
                 AND (@Union_Id_From IS NULL
                       OR (Ax_union_local.union_id >= @Union_Id_From
                           AND Ax_union_local.union_id <= @Union_Id_To))
                 AND (@IdContract_From IS NULL
                       OR (Hg_contract.idcontract >= @IdContract_From
                           AND Hg_contract.idcontract <= @IdContract_To))
                 AND (@Contract_Name_From IS NULL
                       OR (Hg_contract.contract_name >= @Contract_Name_From
                           AND Hg_contract.contract_name <= @Contract_Name_To))
                 AND (@CheckDate_From IS NULL
                       OR (Ps_pay_sheet.pay_date >= @CheckDate_From
                           AND Ps_pay_sheet.pay_date <= @CheckDate_To))
                 AND (Pr_invoice_group.is_sent_to_accounting = 1
                       OR ((@IdInvoice_Group_From IS NOT NULL
                            AND @IdInvoice_Group_From = @IdInvoice_Group_To)
                            OR (@Invoice_Number_From IS NOT NULL
                                AND @Invoice_Number_From = @Invoice_Number_To)
                            OR (@IdBatch_From IS NOT NULL
                                AND @IdBatch_From = @IdBatch_To)))

      -- -----------------------------------------------------------------------------
      -- Ticket: --3415
      -- 2014-09-14: patch to back-fill missing tk1_val_fringe on negative adjustments
      -- -----------------------------------------------------------------------------
      /* 1.)  fix fee lines */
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

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_billings.idbatch = #tmpbillingtaxescostcodes.idbatch
                                               AND #stt_billings.idtax_type = #tmpbillingtaxescostcodes.idtax_type
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idtax_type IS NOT NULL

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
GRANT EXECUTE ON  [dbo].[rp_stt_billings_ftv_cpas] TO [db_executor]
GO
