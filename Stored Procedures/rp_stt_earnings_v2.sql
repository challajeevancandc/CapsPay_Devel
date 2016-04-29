IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.ROUTINES WHERE ROUTINE_SCHEMA = 'CapsPay' AND ROUTINE_NAME = 'rp_stt_earnings_v2')
	DROP PROCEDURE [CapsPay].[rp_stt_earnings_v2];

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO

CREATE  PROCEDURE [CapsPay].[rp_stt_earnings_v2] @P_eor                    VARCHAR(50),
                                           @P_invoice_group_from     VARCHAR(50),
                                           @P_invoice_group_to       VARCHAR(50),
                                           @P_invoice_from           VARCHAR(50),
                                           @P_invoice_to             VARCHAR(50),
                                           @P_invoice_number_from      VARCHAR(50),
                                           @P_invoice_number_to        VARCHAR(50),
                                           @P_batch_from             VARCHAR(50),
                                           @P_batch_to               VARCHAR(50),
                                           @P_office_from            VARCHAR(50),
                                           @P_office_to              VARCHAR(50),
                                           @P_process_center_name_from VARCHAR(50),
                                           @P_process_center_name_to   VARCHAR(50),
                                           @P_client_from            VARCHAR(50),
                                           @P_client_to              VARCHAR(50),
                                           @P_client_name_from         VARCHAR(100),
                                           @P_client_name_to           VARCHAR(100),
                                           @P_project_from           VARCHAR(50),
                                           @P_project_to             VARCHAR(50),
                                           @P_proj_name_from           VARCHAR(50),
                                           @P_proj_name_to             VARCHAR(50),
                                           @P_unionlocal_from        VARCHAR(50),
                                           @P_unionlocal_to          VARCHAR(50),
                                           @P_union_id_from            VARCHAR(50),
                                           @P_union_id_to              VARCHAR(50),
                                           @P_contract_from          VARCHAR(50),
                                           @P_contract_to            VARCHAR(50),
                                           @P_contract_name_from       VARCHAR(50),
                                           @P_contract_name_to         VARCHAR(50),
                                           @P_invoicedate_from         VARCHAR(50),
                                           @P_invoicedate_to           VARCHAR(50),
                                           @P_checkdate_from           VARCHAR(50),
                                           @P_checkdate_to             VARCHAR(50),
                                           @P_workstartdate_from       VARCHAR(50),
                                           @P_workstartdate_to         VARCHAR(50),
                                           @P_workstate_from           VARCHAR(50),
                                           @P_workstate_to             VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

-- PRINT 'STARTED EARNINGS'
      -- --------------------------------------------------------------------------------
      -- Testing
  /*
  CALL rp_stt_earnings_v2(
  	1,NULL,NULL,NULL,NULL,
  	NULL, NULL, NULL, NULL,NULL,NULL,
  	NULL,NULL,NULL,NULL,'SUPPLY & DEMAND, INC.', 'SUPPLY & DEMAND, INC.',
  	NULL,NULL,'SPORTS AUTHORITY --14007','SPORTS AUTHORITY --14007',NULL,NULL,
  	NULL,NULL,NULL,NULL,NULL,NULL,
  	'2014-01-01','2014-03-20',NULL,NULL,NULL,NULL,
  	NULL,NULL);
  */
      -- History:
      --		5/9/13 - Jack Gaw - Remove field joins that is causing data issues on mutiple batch consolidation
      --		5/17/13 - Jack Gaw - Add fields is_checks_printed, is_sent_to_accounting
      --		5/28/13 - Jack Gaw - Issue-- 934; Use coalesce() to joing on idclient_prod_job_num; remove multikey join on cl_client;
      --		6/10/13 - Jack Gaw - Add field pr_invoice_group.finalized_date (invoice_group_finalized_date)
      --		8/7/13 - Jack Gaw - Add filter on invoice_date to speed up performance
      --		8/8/13 - Jack Gaw - Add filter and resultset field check_date using ps_pay_sheet.pay_date
      --		9/30/13 - Jack Gaw - Issue -- 1763 - COALESCE(cl_client.idcost_group, cl_project.idcost_group) AS idcost_group
      --		10/30/13 - Jack Gaw - Add field pr_invoice_group.idoffice_invoice in place of pr_invoice_group.idoffice
      --								and use coalesce(pr_invoice_group.idOffice_Invoice, pa_batch.idOffice_Invoice)
      --		10/28/13 - Jack Gaw - Remove deleted = 0 for Setup Items.  See email from Manus Dennisson dated 10/26/13
      --		12/13/13 - Manus - add pr_pay_type.is_session flag
      --		1/13/14 - Jack Gaw - aa_signatory number include field ideor in join ( aa_signatory.ideor = pr_invoice_group.ideor )
      --		2/28/2014 - Manus -	do not include work dates on negative pay cards
      --		3/6/2014 - Manus - add is_negative_adjustment
      --		3/20/2014 - Manus - change WHERE clauses to improve perf (running for a project)
      --		4/1/2014 - Manus - use Client and Proj on the batch, not Invoice Group
      --		4/10/2014 - Manus - fix WHERE clause (perf; add sent-to-am filter)
      --		5/12/2014 - Manus - ignore Deleted flag on signatory (2530)
      --		8/11/2014 - Manus - --3254 - performance of CC report when aggregated by Job
      -- --------------------------------------------------------------------------------
      -- SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED ;
      -- SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ ;
      -- CALL rp_stt_earnings_v2(1,12926,12926,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL);

      BEGIN TRY
          INSERT INTO #stt_earnings
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       Batch_Type,
                       invoice_num,
                       invoice_date,
                       idinvoice_group,
                       idtimecard_header,
                       idtimecard_day,
                       idpay_sheet,
                       pay_sheet_pay_date,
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
                       pay_multiplier,
                       calc_rate,
                       hourly_scale_rate,
                       pay_units,
                       pay_amount,
                       regular_hours,
                       regular_earnings,
                       overtime_hours,
                       overtime_earnings,
                       vacation_hours,
                       vacation_earnings,
                       holiday_hours,
                       holiday_earnings,
                       pension_hours,
                       invoice_group_pay_date,
                       work_start_date,
                       work_end_date,
                       work_state,
                       idscheduleoccupation,
                       occ_code,
                       occ_description,
                       idpay_type,
                       pay_type,
                       pay_type_description,
                       pay_type_scale,
                       pay_type_is_taxable,
                       pay_type_is_fringeable,
                       pay_type_is_regular_pay,
                       pay_type_is_overtime_pay,
                       pay_type_is_vacation,
                       pay_type_is_holiday,
                       pay_type_is_expense,
                       pay_type_is_session,
                       idunionlocal,
                       union_id,
                       union_description,
                       idcontract,
                       contract_name,
                       contract_description,
                       contract_type,
                       idproject_employee,
                       ideor_employee,
                       eor_employee_last_name,
                       eor_employee_first_name,
                       eor_employee_middle_initial,
                       eor_employee_ssn,
                       eor_loan_out_corp_name,
                       eor_loan_out_corp_fed_id,
                       am_employee_num,
                       pay_card_is_corp,
                       ideor,
                       eor_corp_code,
                       eor_corp_name,
                       idoffice,
                       idoffice_invoice,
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
                       idcost_group,
                       idproject,
                       proj_name,
                       job_number,
                       idclient_prod_job_num,
                       client_prod_job_num,
                       client_prod_job_description,
                       idsignatory,
                       signatory_number,
                       signatory_name,
                       is_fringeable,
                       is_checks_printed,
                       is_sent_to_accounting,
                       invoice_group_finalized_date)
          SELECT tcg.timecard_gross_id AS pay_card_gross_id,
                 tc_timecard_header.Timecard_header_id as Pay_card_id,
                 -- pc_pay_card.is_negative_adjustment,
				 0 AS is_negative_adjustment,
                 pa_batch.Batch_id,
                 pr_invoice.Invoice_id,
                 pa_batch.Batch_Type,
                 pr_invoice.invoice_num,
                 pr_invoice_group.pay_date AS invoice_date,
                 pr_invoice_group.Invoice_group_Id,
                 -- pc_pay_card.Timecard_header_Id,
				 tc_timecard_header.Timecard_header_Id,
                 tcg.Timecard_day_id,
                 ps_pay_sheet.Pay_sheet_Id,
                 ps_pay_sheet.pay_date AS pay_sheet_pay_date,
                 tcg.tk1_val,
                 tcg.tk2_val,
                 tcg.tk3_val,
                 tcg.tk4_val,
                 tcg.tk5_val,
                 tcg.tk6_val,
                 tcg.tk7_val,
                 tcg.tk8_val,
                 tcg.tk9_val,
                 tcg.tk10_val,
                 tcg.G_Mult AS multiplier,
                 tcg.G_Calc_Pay_Rate AS calc_rate,
                 tcg.hourly_scale_rate,
                 tcg.g_hours as pay_units,
                 tcg.g_gross as pay_amount,
                 (CASE
                    WHEN pr_pay_type.is_regular_pay = 1
                         AND isnull(pr_pay_type.is_vacation, 0) <> 1
                         AND isnull(pr_pay_type.is_holiday, 0) <> 1 THEN
                      g_hours
                    ELSE
                      0
                  END) AS regular_hours,
                 (CASE
                    WHEN pr_pay_type.is_regular_pay = 1
                         AND isnull(pr_pay_type.is_vacation, 0) <> 1
                         AND isnull(pr_pay_type.is_holiday, 0) <> 1 THEN
                      tcg.g_gross
                    ELSE
                      0
                  END) AS regular_earnings,
                 (CASE
                    WHEN pr_pay_type.is_overtime_pay = 1
                         AND isnull(pr_pay_type.is_vacation, 0) <> 1
                         AND isnull(pr_pay_type.is_holiday, 0) <> 1 THEN
                      g_hours
                    ELSE
                      0
                  END) AS overtime_hours,
                 (CASE
                    WHEN pr_pay_type.is_overtime_pay = 1
                         AND isnull(pr_pay_type.is_vacation, 0) <> 1
                         AND isnull(pr_pay_type.is_holiday, 0) <> 1 THEN
                      tcg.g_gross
                    ELSE
                      0
                  END) AS overtime_earnings,
                 (CASE
                    WHEN pr_pay_type.is_vacation = 1 THEN
                      g_hours
                    ELSE
                      0
                  END) AS vacation_hours,
                 (CASE
                    WHEN pr_pay_type.is_vacation = 1 THEN
                      tcg.g_gross
                    ELSE
                      0
                  END) AS vacation_earnings,
                 (CASE
                    WHEN pr_pay_type.is_holiday = 1 THEN
                      g_hours
                    ELSE
                      0
                  END) AS holiday_hours,
                 (CASE
                    WHEN pr_pay_type.is_holiday = 1 THEN
                      tcg.g_gross
                    ELSE
                      0
                  END) AS holiday_earnings,
                 tcg.G_Pension_Hours AS pension_hours,
                 pr_invoice_group.pay_date AS invoice_group_pay_date,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tcg.work_state,
                 tcg.Schedule_Occupation_Id,
                 hg_schedule_occupation.occ_code,
                 hg_schedule_occupation.description AS occ_description,
                 tcg.Pay_type_Id,
                 pr_pay_type.pay_type,
                 pr_pay_type.description AS pay_type_description,
                 pr_pay_type.scale AS pay_type_scale,
                 pr_pay_type.is_taxable AS pay_type_is_taxable,
                 pr_pay_type.is_fringeable AS pay_type_is_fringeable,
                 pr_pay_type.is_regular_pay AS pay_type_is_regular_pay,
                 pr_pay_type.is_overtime_pay AS pay_type_is_overtime_pay,
                 pr_pay_type.is_vacation AS pay_type_is_vacation,
                 pr_pay_type.is_holiday AS pay_type_is_holiday,
                 pr_pay_type.is_expense AS pay_type_is_expense,
                 -- pr_pay_type.is_session AS pay_type_is_session,
				 0 AS pay_type_is_session,
                 tcg.Union_local_id,
                 ax_union_local.union_id,
                 ax_union_local.description AS union_description,
                 tcg.Contract_id,
                 hg_contract.contract_name,
                 hg_contract.description AS contract_description,
                 -- hg_contract.contract_type,
				 hg_contract.contract_type_id,
                 tc_timecard_header.Project_employee_id,
                 tc_timecard_header.eor_employee_id,
                 eo_eor_employee_master.last_name AS eor_employee_last_name,
                 eo_eor_employee_master.first_name AS eor_employee_first_name,
                 eo_eor_employee_master.middle_initial AS eor_employee_middle_initial,
                 eo_eor_employee_master.SSN AS eor_employee_ssn,
                 eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
                 eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
                 em_employee.am_employee_num AS am_employee_num,
                 -- pc_pay_card.is_corp AS pay_card_is_corp,
				 em_employee.is_corp_ind AS pay_card_is_corp,
                 pr_invoice_group.eor_id,
                 aa_eor.corp_code AS eor_corp_code,
                 aa_eor.corp_name AS eor_corp_name,
                 pr_invoice_group.Office_id,
                 pr_invoice_group.Office_id,
                 ax_office.Process_Center_Name AS office_process_center_name,
                 ax_office.Addr_Line_1 AS office_addr_line_1,
                 ax_office.Addr_Line_2 AS office_addr_line_2,
                 ax_office.Addr_City AS office_addr_city,
                 ax_office.Addr_State AS office_addr_state,
                 ax_office.Addr_Zip AS office_addr_zip,
                 ax_office.Addr_Country AS office_addr_country,
                 ax_office.phone AS office_phone,
                 pr_invoice_group.Client_id as idClient,
                 cl_client.client_name,
                 COALESCE(cl_project.cost_group_id, cl_client.cost_group_id) AS idcost_group,
                 pr_invoice_group.Project_Id as idProject,
                 cl_project.proj_name,
                 cl_project.job_number,
                 cl_client_prod_job_num.client_prod_job_num_id AS idclient_prod_job_num,
                 cl_client_prod_job_num.prod_job_num AS client_prod_job_num,
                 cl_client_prod_job_num.description AS client_prod_job_description,
                 aa_signatory.signatory_id,
                 aa_signatory.signatory_number,
                 aa_signatory.signatory_name,
                 -- tcg.is_fringeable,
				 pr_pay_type.is_fringeable,
                 pr_invoice_group.is_checks_printed,
                 pr_invoice_group.is_sent_to_accounting,
                 pr_invoice_group.finalized_date
          FROM   [CapsPay].tc_timecard_header 
                 INNER JOIN [CapsPay].pa_batch ON tc_timecard_header.Batch_Id = pa_batch.Batch_Id
                                        AND tc_timecard_header.Is_Deleted = 0
                                        AND pa_batch.Is_Deleted = 0
                 INNER JOIN [CapsPay].cl_project ON pa_batch.Project_Id = cl_project.Project_Id
                 INNER JOIN [CapsPay].cl_client ON cl_project.Client_Id = cl_client.Client_Id
                 INNER JOIN [CapsPay].pr_invoice ON pa_batch.Invoice_Id = pr_invoice.Invoice_Id
                                          AND pr_invoice.Is_deleted = 0
                 INNER JOIN [CapsPay].pr_invoice_group ON pr_invoice.Invoice_group_Id = pr_invoice_group.Invoice_group_Id
                                                AND pr_invoice_group.Is_Deleted = 0
				 INNER JOIN [Capspay].Tc_Timecard_Day tcd ON tcd.timecard_header_id = tc_timecard_header.timecard_header_id
																AND tcd.is_deleted = 0
				 INNER JOIN [Capspay].Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tc_timecard_header.timecard_header_id
																  AND tcg.timecard_day_id = tcd.timecard_day_id
																  AND tcg.is_deleted = 0
                 INNER JOIN [CapsPay].ps_pay_sheet ON tc_timecard_header.pay_sheet_Id = ps_pay_sheet.pay_sheet_Id
                                            AND ps_pay_sheet.Is_Deleted = 0
                 --INNER JOIN [CapsPay].tc_timecard_gross ON pc_pay_card.Pay_card_Id = tc_timecard_gross.Pay_card_Id
                 --                                AND tc_timecard_gross.Is_Deleted = 0
                 INNER JOIN [CapsPay].pr_pay_type ON tcg.Pay_type_Id = pr_pay_type.Pay_type_Id
                 INNER JOIN [CapsPay].aa_eor ON pr_invoice_group.eor_Id = aa_eor.eor_Id
                 LEFT JOIN [CapsPay].ax_union_local ON ax_union_local.Union_Local_Id = tcg.Union_local_Id
                 LEFT JOIN [CapsPay].hg_contract ON hg_contract.Contract_Id = tcg.Contract_Id
                 LEFT JOIN [CapsPay].ax_office ON ax_office.Office_Id = COALESCE(pr_invoice_group.Office_Id, pa_batch.Office_Id)
                 LEFT JOIN [CapsPay].hg_schedule_occupation ON hg_schedule_occupation.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                 LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_Id = IIF(isnull(tcg.client_prod_job_num_Id,0)<>0 , tcg.client_prod_job_num_Id,
																									IIF(isnull(pa_batch.client_prod_job_num_Id,0)<>0 , pa_batch.client_prod_job_num_Id,
																									IIF(isnull(cl_project.client_prod_job_num_Id,0)<>0 , cl_project.client_prod_job_num_Id, NULL)))
                 LEFT JOIN [CapsPay].aa_signatory ON aa_signatory.signatory_number = cl_project.signatory_number
                                           AND aa_signatory.eor_id = pr_invoice_group.eor_id
                                           AND aa_signatory.Is_Deleted = 0
                 LEFT JOIN [CapsPay].eo_eor_employee ON eo_eor_employee.eor_employee_id = tc_timecard_header.eor_employee_id
				 LEFT JOIN [CapsPay].eo_eor_employee_master ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.eor_employee_master_id
                 LEFT JOIN [CapsPay].eo_eor_loan_out_corp ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ps_pay_sheet.eor_loan_out_corp_id
                 LEFT JOIN [CapsPay].em_project_employee ON em_project_employee.project_employee_id = tcg.Project_employee_id
                 LEFT JOIN [CapsPay].em_employee ON em_employee.Employee_id = em_project_employee.Employee_id
          WHERE  (aa_eor.eor_id = @P_eor)
                 AND (@P_invoice_group_from IS NULL
                       OR (pr_invoice_group.Invoice_group_Id >= @P_invoice_group_from
                           AND pr_invoice_group.Invoice_group_Id <= @P_invoice_group_to))
                 AND (@P_invoice_from IS NULL
                       OR (pr_invoice.Invoice_Id >= @P_invoice_from
                           AND pr_invoice.Invoice_Id <= @P_invoice_to))
                 AND (@P_invoice_number_from IS NULL
                       OR (pr_invoice.invoice_num >= @P_invoice_number_from
                           AND pr_invoice.invoice_num <= @P_invoice_number_to))
                 AND (@P_batch_from IS NULL
                       OR (pa_batch.Batch_Id >= @P_batch_from
                           AND pa_batch.Batch_Id <= @P_batch_to))
                 AND (@P_client_name_from IS NULL
                       OR (cl_client.am_customer_num >= @P_client_name_from
                           AND cl_client.am_customer_num <= @P_client_name_to))
                 AND (@P_proj_name_from IS NULL
                       OR (cl_project.proj_name >= @P_proj_name_from
                           AND cl_project.proj_name <= @P_proj_name_to))
                 AND (@P_invoicedate_from IS NULL
                       OR (pr_invoice_group.pay_date >= @P_invoicedate_from
                           AND pr_invoice_group.pay_date <= @P_invoicedate_to))
                 AND (@P_office_from IS NULL
                       OR (pr_invoice_group.Office_Id >= @P_office_from
                           AND pr_invoice_group.Office_Id <= @P_office_to))
                 AND (@P_process_center_name_from IS NULL
                       OR (ax_office.Process_Center_Name >= @P_process_center_name_from
                           AND ax_office.Process_Center_Name <= @P_process_center_name_to))
                 AND (@P_client_from IS NULL
                       OR (pr_invoice_group.Client_Id >= @P_client_from
                           AND pr_invoice_group.Client_Id <= @P_client_to))
                 AND (@P_project_from IS NULL
                       OR (pr_invoice_group.Project_Id >= @P_project_from
                           AND pr_invoice_group.Project_Id <= @P_project_to))
                 AND (@P_unionlocal_from IS NULL
                       OR (tcg.Union_local_id >= @P_unionlocal_from
                           AND tcg.Union_local_id <= @P_unionlocal_to))
                 AND (@P_union_id_from IS NULL
                       OR (ax_union_local.union_id >= @P_union_id_from
                           AND ax_union_local.union_id <= @P_union_id_to))
                 AND (@P_contract_from IS NULL
                       OR (tcg.Contract_id >= @P_contract_from
                           AND tcg.Contract_id <= @P_contract_to))
                 AND (@P_contract_name_from IS NULL
                       OR (hg_contract.contract_name >= @P_contract_name_from
                           AND hg_contract.contract_name <= @P_contract_name_to))
                 AND (@P_checkdate_from IS NULL
                       OR (ps_pay_sheet.pay_date >= @P_checkdate_from
                           AND ps_pay_sheet.pay_date <= @P_checkdate_to))
                 AND (@P_workstartdate_from IS NULL
                       OR (tcg.work_start_date >= @P_workstartdate_from
                           AND tcg.work_start_date <= @P_workstartdate_to))
                 AND (@P_workstate_from IS NULL
                       OR (tcg.work_state >= @P_workstate_from
                           AND tcg.work_state <= @P_workstate_to))
                 AND (pr_invoice_group.is_sent_to_accounting = 1
                       OR ((@P_invoice_group_from IS NOT NULL
                            AND @P_invoice_group_from = @P_invoice_group_to)
                            OR (@P_invoice_number_from IS NOT NULL
                                AND @P_invoice_number_from = @P_invoice_number_to)
                            OR (@P_batch_from IS NOT NULL
                                AND @P_batch_from = @P_batch_to)))
      END TRY
	  /*
	  select * from information_schema.columns where column_name like '%negative%' and table_name not like 'zzz%';
	  select * from information_schema.columns where column_name like '%SESSION%' and table_name not like 'zzz%';
	  select * from information_schema.columns where column_name like 'TIMECARD_HEADER_ADJUSTMENT_ID'
	  select * from information_schema.columns where column_name like 'TIMECARD_HEADER_ID'
	  select * from information_schema.columns where column_name like '%FRINGEABLE%'
	  select * from information_schema.columns where column_name like '%is_corp%'

	  */
      BEGIN CATCH
          SELECT error_number() AS ErrorNumber,
                 error_severity() AS ErrorSeverity,
                 error_state() AS ErrorState,
                 error_procedure() AS ErrorProcedure,
                 error_line() AS ErrorLine,
                 error_message() AS ErrorMessage;
      END CATCH
  END 
