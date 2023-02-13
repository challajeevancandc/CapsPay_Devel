SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_ftv_cpas] @P_Eor_Id                    INT,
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
                                                  @P_Client_Id_From            BIGINT,
                                                  @P_Client_Id_To              BIGINT,
                                                  @P_Client_Name_From         VARCHAR(100),
                                                  @P_Client_Name_To           VARCHAR(100),
                                                  @P_Project_Id_From           BIGINT,
                                                  @P_Project_Id_To             BIGINT,
                                                  @P_Proj_Name_From           VARCHAR(50),
                                                  @P_Proj_Name_To             VARCHAR(50),
                                                  @P_Union_Local_Id_From        BIGINT,
                                                  @P_Union_Local_Id_To          BIGINT,
                                                  @P_Union_Id_From            BIGINT,
                                                  @P_Union_Id_To              BIGINT,
                                                  @P_Contract_Id_From          BIGINT,
                                                  @P_Contract_Id_To            BIGINT,
                                                  @P_Contract_Name_From       VARCHAR(50),
                                                  @P_Contract_Name_To         VARCHAR(50),
                                                  @P_Invoice_Date_From         DATE,
                                                  @P_Invoice_Date_To           DATE,
                                                  @P_Check_Date_From           DATE,
                                                  @P_Check_Date_To             DATE,
                                                  @P_Work_Start_Date_From       DATE,
                                                  @P_Work_Start_Date_To         DATE,
                                                  @P_Work_State_From           VARCHAR(50),
                                                  @P_Work_State_To             VARCHAR(50)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      /*
      EXEC rp_stt_earnings_v2(
      	1,NULL,NULL,NULL,NULL,
      	NULL, NULL, NULL, NULL,NULL,NULL,
      	NULL,NULL,NULL,NULL,'SUPPLY & DEMAND, INC.', 'SUPPLY & DEMAND, INC.',
      	NULL,NULL,'SPORTS AUTHORITY --14007','SPORTS AUTHORITY --14007',NULL,NULL,
      	NULL,NULL,NULL,NULL,NULL,NULL,
      	'2014-01-01','2014-03-20',NULL,NULL,NULL,NULL,
      	NULL,NULL);
      
      
      

      
      
      
      exec [dbo].[rp_stt_earnings_v2] @P_Eor_Id                    = null,
                                               @P_Invoice_Group_Id_From     = null,
                                               @P_Invoice_Group_Id_To       = null,
                                               @P_Invoice_Id_From           = '1000565531',
                                               @P_Invoice_Id_To             = '1000565531',
                                               @P_Invoice_Number_From      = null,
                                               @P_Invoice_Number_To        = null,
                                               @P_Batch_Id_From             = null,
                                               @P_Batch_Id_To               = null,
                                               @P_Office_Id_From            = null,
                                               @P_Office_Id_To              = null,
                                               @P_Process_Center_Name_From = null,
                                               @P_Process_Center_Name_To   = null,
                                               @P_Client_Id_From            = null,
                                               @P_Client_Id_To              = null,
                                               @P_Client_Name_From         = null,
                                               @P_Client_Name_To           = null,
                                               @P_Project_Id_From           = null,
                                               @P_Project_Id_To             = null,
                                               @P_Proj_Name_From           = null,
                                               @P_Proj_Name_To             = null,
                                               @P_Union_Local_Id_From        = null,
                                               @P_Union_Local_Id_To          = null,
                                               @P_Union_Id_From            = null,
                                               @P_Union_Id_To              = null,
                                               @P_Contract_Id_From          = null,
                                               @P_Contract_Id_To            = null,
                                               @P_Contract_Name_From       = null,
                                               @P_Contract_Name_To         = null,
                                               @P_Invoice_Date_From         = null,
                                               @P_Invoice_Date_To           = null,
                                               @P_Check_Date_From           = null,
                                               @P_Check_Date_To             = null,
                                               @P_Work_Start_Date_From       = null,
                                               @P_Work_Start_Date_To         = null,
                                               @P_Work_State_From           = null,
                                               @P_Work_State_To             = null
      
      
      
      
      
      
      
      
      */
      BEGIN Try
          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;
		

          SELECT *,
                 CAST(0 AS BIGINT) AS idtimecard_gross
          INTO   #stt_earnings_clone1
          FROM   #stt_earnings
          WHERE  1 = 2;

          INSERT INTO #stt_earnings_clone1
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       batch_type,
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
                       invoice_group_finalized_date,
                       idtimecard_gross)
          SELECT     tcgross.Timecard_Gross_id as idpay_card_gross,
                     tched.Timecard_Header_Id AS idpay_card,
                     tcadj.is_negative_adjustment,
                     batch.Batch_Id as idbatch,
                     pri.Invoice_Id as idinvoice,
                     batch.batch_type,
                     pri.invoice_num,
                     prgroup.pay_date AS invoice_date,
                     pri.Invoice_Group_Id as idinvoice_group,
                     tched.Timecard_Header_Id AS idtimecard_header,
                     tcGross.Timecard_Day_Id AS idtimecard_day,
                     tcHed.Pay_Sheet_Id as idpay_sheet,
                     paysht.pay_date AS pay_sheet_pay_date,
                     tcGross.tk1_val,
                     tcGross.tk2_val,
                     tcGross.tk3_val,
                     tcGross.tk4_val,
                     tcGross.tk5_val,
                     tcGross.tk6_val,
                     tcGross.tk7_val,
                     tcGross.tk8_val,
                     tcGross.tk9_val,
                     tcGross.tk10_val,
                     tcGross.G_Mult AS multiplier,
                     tcGross.G_Calc_Pay_Rate AS calc_rate,
                     tcGross.hourly_scale_rate,
                     tcGross.G_Hours AS pay_units,
                     TcGross.G_Gross as pay_amount,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          tcGross.G_Hours
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          G_Hours
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          tcGross.G_Hours
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          tcGross.G_Hours
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS holiday_earnings,
                     tcGross.G_Pension_Hours,
                     prgroup.pay_date AS invoice_group_pay_date,
                     tcGross.work_start_date,
                     tcGross.work_end_date,
                     tcGross.work_state,
                     tcGross.Schedule_Occupation_Id AS idscheduleoccupation,
                     hgo.occ_code,
                     hgo.description AS occ_description,
                     tcGross.Pay_Type_Id AS idpay_type,
                     payType.pay_type,
                     payType.description AS pay_type_description,
                     payType.scale AS pay_type_scale,
                     payType.is_taxable AS pay_type_is_taxable,
                     payType.is_fringeable AS pay_type_is_fringeable,
                     payType.is_regular_pay AS pay_type_is_regular_pay,
                     payType.is_overtime_pay AS pay_type_is_overtime_pay,
                     payType.is_vacation AS pay_type_is_vacation,
                     payType.is_holiday AS pay_type_is_holiday,
                     payType.is_expense AS pay_type_is_expense,
                     0 AS pay_type_is_session,
                     tcHed.Union_Local_Id,
                     unloc.union_id,
                     unloc.description AS union_description,
                     tcHed.Contract_Id AS idcontract,
                     Hg.contract_name,
                     Hg.description AS contract_description,
                     htype.contract_type,
                     tched.Project_Employee_Id AS idproject_employee,
                     tched.Eor_Employee_Id as ideor_employee,
                     eomast.last_name AS eor_employee_last_name,
                     eomast.first_name AS eor_employee_first_name,
                     eomast.middle_initial AS eor_employee_middle_initial,
                     eomast.ssn AS eor_employee_ssn,
                     loan.corp_name AS eor_loan_out_corp_name,
                     loan.fed_id AS eor_loan_out_corp_fed_id,
                     em.am_employee_num AS am_employee_num,
                     Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                     prgroup.Eor_Id AS ideor,
                     Aeor.corp_code AS eor_corp_code,
                     Aeor.corp_name AS eor_corp_name,
                     prgroup.Office_Id AS idoffice,
                     prgroup.Invoice_Office_Id ASidoffice_invoice,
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
                     COALESCE(proj.Cost_Group_Id, clc.Cost_Group_Id) AS idcost_group,
                     prgroup.Project_Id,
                     proj.proj_name,
                     proj.job_number,
                     clProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
                     clProd.prod_job_num AS client_prod_job_num,
                     clProd.description AS client_prod_job_description,
                     sig.Signatory_Id AS idsignatory,
                     sig.signatory_number,
                     sig.signatory_name,
                     payType.is_fringeable,
                     prgroup.is_checks_printed,
                     prgroup.is_sent_to_accounting,
                     prgroup.finalized_date,
                     tcGross.Timecard_Gross_Id as idtimecard_gross
          FROM       CapsPay.Pa_Batch batch
          INNER JOIN CapsPay.Cl_Project proj ON batch.Project_id = proj.Project_Id
											and batch.is_Deleted = 0
          INNER JOIN CapsPay.Cl_Client clc ON proj.Client_Id = clc.Client_Id
          INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
                                   AND pri.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND prgroup.Is_Deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tched	on batch.Batch_id = tched.Batch_id
                                           AND tched.Is_Deleted = 0
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj	on tched.Timecard_Header_Id = tcadj.Timecard_Header_Id
																and tcadj.Is_Deleted = 0
          INNER JOIN CapsPay.Ps_Pay_Sheet paysht	on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
                                     AND paysht.Is_Deleted = 0
          INNER JOIN CapsPay.vw_tc_timecard_gross tcGross	on tched.Timecard_Header_Id = tcGross.Timecard_Header_Id
                                          AND tcGross.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Pay_Type payType	on tcGross.Pay_Type_Id = payType.Pay_Type_Id
          INNER JOIN CapsPay.Aa_Eor aeor		on prgroup.Eor_Id = aeor.Eor_Id
          LEFT JOIN  CapsPay.Ax_Union_Local unloc	on tcHed.Union_Local_Id = unloc.Union_Local_Id
          LEFT JOIN  CapsPay.Hg_Contract hg ON Hg.Contract_Id = tched.Contract_Id
		  INNER JOIN CapsPay.Hg_Contract_Type htype		on hg.Contract_Type_Id = htype.Contract_Type_Id
          LEFT JOIN  CapsPay.Ax_Office axo ON Axo.Office_Id = COALESCE(prgroup.Invoice_Office_Id, batch.Invoice_Office_Id)
          LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgo ON hgo.Schedule_Occupation_Id = tcGross.Schedule_Occupation_Id
          LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num clProd ON clProd.Client_Prod_Job_Num_Id = iif(isnull(tcGross.Client_Prod_Job_Num_Id, 0) <> 0, tcGross.Client_Prod_Job_Num_Id,
                                                                                              iif(isnull(batch.Client_Prod_Job_Num_Id, 0) <> 0,
          batch.Client_Prod_Job_Num_Id,
                                                                                              iif(isnull(proj.Client_Prod_Job_Num_Id, 0) <> 0, proj.Client_Prod_Job_Num_Id, NULL)))
          LEFT JOIN  CapsPay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                     AND sig.Eor_Id = prgroup.Eor_Id
                                     AND sig.Is_Deleted = 0
          LEFT JOIN  CapsPay.Eo_Eor_Employee eor on paysht.Eor_Employee_Id = eor.Eor_Employee_Id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
          LEFT JOIN  CapsPay.Em_Project_Employee emproj ON tched.Project_Employee_Id = emproj.Project_Employee_Id
          LEFT JOIN  CapsPay.Em_Employee em ON emproj.Employee_Id = em.Employee_Id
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
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tched.Union_Local_Id >= @P_Union_Local_Id_From
                               AND tched.Union_Local_Id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (unloc.union_id >= @P_Union_Id_From
                               AND unloc.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tched.Contract_Id >= @P_Contract_Id_From
                               AND tched.Contract_Id<= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (hg.contract_name >= @P_Contract_Name_From
                               AND hg.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (paysht.pay_date >= @P_Check_Date_From
                               AND paysht.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (tcGross.work_start_date >= @P_Work_Start_Date_From
                               AND tcGross.work_start_date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (tcGross.work_state >= @P_Work_State_From
                               AND tcGross.work_state <= @P_Work_State_To))
                     AND (prgroup.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))

--Expense--

          INSERT INTO #stt_earnings_clone1
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       batch_type,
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
                       invoice_group_finalized_date,
                       idtimecard_gross)
          SELECT     NULL as idpay_card_gross,
                     tched.Timecard_Header_Id AS idpay_card,
                     tcadj.is_negative_adjustment,
                     batch.Batch_Id as idbatch,
                     pri.Invoice_Id as idinvoice,
                     batch.batch_type,
                     pri.invoice_num,
                     prgroup.pay_date AS invoice_date,
                     pri.Invoice_Group_Id as idinvoice_group,
                     tched.Timecard_Header_Id AS idtimecard_header,
                     NULL AS idtimecard_day,
                     tcHed.Pay_Sheet_Id as idpay_sheet,
                     paysht.pay_date AS pay_sheet_pay_date,
                     expense.tk1_val,
                     expense.tk2_val,
                     expense.tk3_val,
                     expense.tk4_val,
                     expense.tk5_val,
                     expense.tk6_val,
                     expense.tk7_val,
                     expense.tk8_val,
                     expense.tk9_val,
                     expense.tk10_val,
                     100 AS multiplier,
                     expense.expense_rate AS calc_rate,
                     0 AS hourly_scale_rate,
                     expense.expense_quantity AS pay_units,
                     expense.expense_amount as pay_amount,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS holiday_earnings,
                     iif(expense.is_fringeable = 1, iif(expense.expense_quantity = 0, 1.0, expense.expense_quantity), 0) AS Pension_Hours,
                     prgroup.pay_date AS invoice_group_pay_date,
                     expense.expense_date AS work_start_date,
                     expense.expense_date AS work_end_date,
                     loc.loc_state AS work_state,
                     occ.Schedule_Occupation_Id AS idscheduleoccupation,
                     hgo.occ_code,
                     hgo.description AS occ_description,
                     expense.Pay_Type_Id AS idpay_type,
                     payType.pay_type,
                     payType.description AS pay_type_description,
                     payType.scale AS pay_type_scale,
                     payType.is_taxable AS pay_type_is_taxable,
                     payType.is_fringeable AS pay_type_is_fringeable,
                     payType.is_regular_pay AS pay_type_is_regular_pay,
                     payType.is_overtime_pay AS pay_type_is_overtime_pay,
                     payType.is_vacation AS pay_type_is_vacation,
                     payType.is_holiday AS pay_type_is_holiday,
                     payType.is_expense AS pay_type_is_expense,
                     expense.Is_session AS pay_type_is_session,
                     tcHed.Union_Local_Id,
                     unloc.union_id,
                     unloc.description AS union_description,
                     tcHed.Contract_Id AS idcontract,
                     Hg.contract_name,
                     Hg.description AS contract_description,
                     htype.contract_type,
                     tched.Project_Employee_Id AS idproject_employee,
                     tched.Eor_Employee_Id as ideor_employee,
                     eomast.last_name AS eor_employee_last_name,
                     eomast.first_name AS eor_employee_first_name,
                     eomast.middle_initial AS eor_employee_middle_initial,
                     eomast.ssn AS eor_employee_ssn,
                     loan.corp_name AS eor_loan_out_corp_name,
                     loan.fed_id AS eor_loan_out_corp_fed_id,
                     em.am_employee_num AS am_employee_num,
                     Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                     prgroup.Eor_Id AS ideor,
                     Aeor.corp_code AS eor_corp_code,
                     Aeor.corp_name AS eor_corp_name,
                     prgroup.Office_Id AS idoffice,
                     prgroup.Invoice_Office_Id ASidoffice_invoice,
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
                     COALESCE(proj.Cost_Group_Id, clc.Cost_Group_Id) AS idcost_group,
                     prgroup.Project_Id,
                     proj.proj_name,
                     proj.job_number,
                     clProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
                     clProd.prod_job_num AS client_prod_job_num,
                     clProd.description AS client_prod_job_description,
                     sig.Signatory_Id AS idsignatory,
                     sig.signatory_number,
                     sig.signatory_name,
                     payType.is_fringeable,
                     prgroup.is_checks_printed,
                     prgroup.is_sent_to_accounting,
                     prgroup.finalized_date,
                     null as idtimecard_gross
          FROM       CapsPay.Pa_Batch batch
          INNER JOIN CapsPay.Cl_Project proj ON batch.Project_id = proj.Project_Id
											and batch.is_Deleted = 0
          INNER JOIN CapsPay.Cl_Client clc ON proj.Client_Id = clc.Client_Id
          INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
                                   AND pri.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND prgroup.Is_Deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tched	on batch.Batch_id = tched.Batch_id
                                           AND tched.Is_Deleted = 0
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj	on tched.Timecard_Header_Id = tcadj.Timecard_Header_Id
																and tcadj.Is_Deleted = 0
          INNER JOIN CapsPay.Ps_Pay_Sheet paysht	on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
                                     AND paysht.Is_Deleted = 0
          INNER JOIN CapsPay.vw_tc_expense expense	on tched.Timecard_Header_Id = expense.Timecard_Header_Id
                                          AND expense.Is_Deleted = 0
		INNER JOIN CapsPay.Su_Location loc	on expense.Location_Id = loc.Location_id
          INNER JOIN CapsPay.Pr_Pay_Type payType	on expense.Pay_Type_Id = payType.Pay_Type_Id
          INNER JOIN CapsPay.Aa_Eor aeor		on prgroup.Eor_Id = aeor.Eor_Id
          LEFT JOIN  CapsPay.Ax_Union_Local unloc	on tcHed.Union_Local_Id = unloc.Union_Local_Id
          LEFT JOIN  CapsPay.Hg_Contract hg ON Hg.Contract_Id = tched.Contract_Id
		  INNER JOIN CapsPay.Hg_Contract_Type htype		on hg.Contract_Type_Id = htype.Contract_Type_Id
          LEFT JOIN  CapsPay.Ax_Office axo ON Axo.Office_Id = COALESCE(prgroup.Invoice_Office_Id, batch.Invoice_Office_Id)
          LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num clProd ON clProd.Client_Prod_Job_Num_Id = iif(isnull(expense.Client_Prod_Job_Num_Id, 0) <> 0, expense.Client_Prod_Job_Num_Id,
                                                                                              iif(isnull(batch.Client_Prod_Job_Num_Id, 0) <> 0,
          batch.Client_Prod_Job_Num_Id,
                                                                                              iif(isnull(proj.Client_Prod_Job_Num_Id, 0) <> 0, proj.Client_Prod_Job_Num_Id, NULL)))
          LEFT JOIN  CapsPay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                     AND sig.Eor_Id = prgroup.Eor_Id
                                     AND sig.Is_Deleted = 0
          LEFT JOIN  CapsPay.Eo_Eor_Employee eor on paysht.Eor_Employee_Id = eor.Eor_Employee_Id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
          LEFT JOIN  CapsPay.Em_Project_Employee emproj ON tched.Project_Employee_Id = emproj.Project_Employee_Id
          LEFT JOIN  CapsPay.Em_Employee em ON emproj.Employee_Id = em.Employee_Id
		  LEFT JOIN CapsPay.Em_Occupation occ	on tcHed.Occupation_Id = occ.Occupation_Id
		  LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgo ON hgo.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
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
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tched.Union_Local_Id >= @P_Union_Local_Id_From
                               AND tched.Union_Local_Id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (unloc.union_id >= @P_Union_Id_From
                               AND unloc.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tched.Contract_Id >= @P_Contract_Id_From
                               AND tched.Contract_Id<= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (hg.contract_name >= @P_Contract_Name_From
                               AND hg.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (paysht.pay_date >= @P_Check_Date_From
                               AND paysht.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (expense.expense_date >= @P_Work_Start_Date_From
                               AND expense.expense_date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (loc.state >= @P_Work_State_From
                               AND loc.state <= @P_Work_State_To))
                     AND (prgroup.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))


--Other Pay--
         INSERT INTO #stt_earnings_clone1
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       batch_type,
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
                       invoice_group_finalized_date,
                       idtimecard_gross)
          SELECT     NULL as idpay_card_gross,
                     tched.Timecard_Header_Id AS idpay_card,
                     tcadj.is_negative_adjustment,
                     batch.Batch_Id as idbatch,
                     pri.Invoice_Id as idinvoice,
                     batch.batch_type,
                     pri.invoice_num,
                     prgroup.pay_date AS invoice_date,
                     pri.Invoice_Group_Id as idinvoice_group,
                     tched.Timecard_Header_Id AS idtimecard_header,
                     NULL AS idtimecard_day,
                     tcHed.Pay_Sheet_Id as idpay_sheet,
                     paysht.pay_date AS pay_sheet_pay_date,
                     other.tk1_val,
                     other.tk2_val,
                     other.tk3_val,
                     other.tk4_val,
                     other.tk5_val,
                     other.tk6_val,
                     other.tk7_val,
                     other.tk8_val,
                     other.tk9_val,
                     other.tk10_val,
                     100 AS multiplier,
                     other.other_pay_rate AS calc_rate,
                     0 AS hourly_scale_rate,
                     other.Other_Pay_Quantity AS pay_units,
                     other.Other_Pay_Total_Gross as pay_amount,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS holiday_earnings,
                     iif(other.is_fringeable = 1, iif(other.other_pay_quantity = 0, 1.0, other.other_pay_quantity), 0) AS Pension_Hours,
                     prgroup.pay_date AS invoice_group_pay_date,
                     other.Other_Pay_Date AS work_start_date,
                     other.Other_Pay_Date AS work_end_date,
                     loc.loc_state AS work_state,
                     occ.Schedule_Occupation_Id AS idscheduleoccupation,
                     hgo.occ_code,
                     hgo.description AS occ_description,
                     other.Pay_Type_Id AS idpay_type,
                     payType.pay_type,
                     payType.description AS pay_type_description,
                     payType.scale AS pay_type_scale,
                     payType.is_taxable AS pay_type_is_taxable,
                     payType.is_fringeable AS pay_type_is_fringeable,
                     payType.is_regular_pay AS pay_type_is_regular_pay,
                     payType.is_overtime_pay AS pay_type_is_overtime_pay,
                     payType.is_vacation AS pay_type_is_vacation,
                     payType.is_holiday AS pay_type_is_holiday,
                     payType.is_expense AS pay_type_is_expense,
                     other.Is_session AS pay_type_is_session,
                     tcHed.Union_Local_Id,
                     unloc.union_id,
                     unloc.description AS union_description,
                     tcHed.Contract_Id AS idcontract,
                     Hg.contract_name,
                     Hg.description AS contract_description,
                     htype.contract_type,
                     tched.Project_Employee_Id AS idproject_employee,
                     tched.Eor_Employee_Id as ideor_employee,
                     eomast.last_name AS eor_employee_last_name,
                     eomast.first_name AS eor_employee_first_name,
                     eomast.middle_initial AS eor_employee_middle_initial,
                     eomast.ssn AS eor_employee_ssn,
                     loan.corp_name AS eor_loan_out_corp_name,
                     loan.fed_id AS eor_loan_out_corp_fed_id,
                     em.am_employee_num AS am_employee_num,
                     Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                     prgroup.Eor_Id AS ideor,
                     Aeor.corp_code AS eor_corp_code,
                     Aeor.corp_name AS eor_corp_name,
                     prgroup.Office_Id AS idoffice,
                     prgroup.Invoice_Office_Id ASidoffice_invoice,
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
                     COALESCE(proj.Cost_Group_Id, clc.Cost_Group_Id) AS idcost_group,
                     prgroup.Project_Id,
                     proj.proj_name,
                     proj.job_number,
                     clProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
                     clProd.prod_job_num AS client_prod_job_num,
                     clProd.description AS client_prod_job_description,
                     sig.Signatory_Id AS idsignatory,
                     sig.signatory_number,
                     sig.signatory_name,
                     payType.is_fringeable,
                     prgroup.is_checks_printed,
                     prgroup.is_sent_to_accounting,
                     prgroup.finalized_date,
                     null as idtimecard_gross
          FROM       CapsPay.Pa_Batch batch
          INNER JOIN CapsPay.Cl_Project proj ON batch.Project_id = proj.Project_Id
											and batch.is_Deleted = 0
          INNER JOIN CapsPay.Cl_Client clc ON proj.Client_Id = clc.Client_Id
          INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
                                   AND pri.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND prgroup.Is_Deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tched	on batch.Batch_id = tched.Batch_id
                                           AND tched.Is_Deleted = 0
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj	on tched.Timecard_Header_Id = tcadj.Timecard_Header_Id
																and tcadj.Is_Deleted = 0
          INNER JOIN CapsPay.Ps_Pay_Sheet paysht	on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
                                     AND paysht.Is_Deleted = 0
          INNER JOIN CapsPay.vw_Tc_Other_Pay other	on tched.Timecard_Header_Id = other.Timecard_Header_Id
                                          AND other.Is_Deleted = 0
		INNER JOIN CapsPay.Su_Location loc	on tched.Location_Id = loc.Location_id
          INNER JOIN CapsPay.Pr_Pay_Type payType	on other.Pay_Type_Id = payType.Pay_Type_Id
          INNER JOIN CapsPay.Aa_Eor aeor		on prgroup.Eor_Id = aeor.Eor_Id
          LEFT JOIN  CapsPay.Ax_Union_Local unloc	on tcHed.Union_Local_Id = unloc.Union_Local_Id
          LEFT JOIN  CapsPay.Hg_Contract hg ON Hg.Contract_Id = tched.Contract_Id
		  INNER JOIN CapsPay.Hg_Contract_Type htype		on hg.Contract_Type_Id = htype.Contract_Type_Id
          LEFT JOIN  CapsPay.Ax_Office axo ON Axo.Office_Id = COALESCE(prgroup.Invoice_Office_Id, batch.Invoice_Office_Id)
          LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num clProd ON clProd.Client_Prod_Job_Num_Id = iif(isnull(tched.Client_Prod_Job_Num_Id, 0) <> 0, tched.Client_Prod_Job_Num_Id,
                                                                                              iif(isnull(batch.Client_Prod_Job_Num_Id, 0) <> 0,
          batch.Client_Prod_Job_Num_Id,
                                                                                              iif(isnull(proj.Client_Prod_Job_Num_Id, 0) <> 0, proj.Client_Prod_Job_Num_Id, NULL)))
          LEFT JOIN  CapsPay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                     AND sig.Eor_Id = prgroup.Eor_Id
                                     AND sig.Is_Deleted = 0
          LEFT JOIN  CapsPay.Eo_Eor_Employee eor on paysht.Eor_Employee_Id = eor.Eor_Employee_Id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
          LEFT JOIN  CapsPay.Em_Project_Employee emproj ON tched.Project_Employee_Id = emproj.Project_Employee_Id
          LEFT JOIN  CapsPay.Em_Employee em ON emproj.Employee_Id = em.Employee_Id
		  LEFT JOIN CapsPay.Em_Occupation occ	on tcHed.Occupation_Id = occ.Occupation_Id
		  LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgo ON occ.Schedule_Occupation_Id = hgo.Schedule_Occupation_Id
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
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tched.Union_Local_Id >= @P_Union_Local_Id_From
                               AND tched.Union_Local_Id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (unloc.union_id >= @P_Union_Id_From
                               AND unloc.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tched.Contract_Id >= @P_Contract_Id_From
                               AND tched.Contract_Id<= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (hg.contract_name >= @P_Contract_Name_From
                               AND hg.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (paysht.pay_date >= @P_Check_Date_From
                               AND paysht.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (other.Other_Pay_Date >= @P_Work_Start_Date_From
                               AND other.Other_Pay_Date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (loc.state >= @P_Work_State_From
                               AND loc.state <= @P_Work_State_To))
                     AND (prgroup.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone

          SELECT    idpay_card_gross,
                    idpay_card,
                    is_negative_adjustment,
                    idbatch,
                    idinvoice,
                    batch_type,
                    invoice_num,
                    invoice_date,
                    idinvoice_group,
                    idtimecard_header,
                    idtimecard_day,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    isnull(tcga.tk1_val, e.tk1_val) AS tk1_val,
                    isnull(tcga.tk2_val, e.tk2_val) AS tk2_val,
                    isnull(tcga.tk3_val, e.tk3_val) AS tk3_val,
                    isnull(tcga.tk4_val, e.tk4_val) AS tk4_val,
                    isnull(tcga.tk5_val, e.tk5_val) AS tk5_val,
                    isnull(tcga.tk6_val, e.tk6_val) AS tk6_val,
                    isnull(tcga.tk7_val, e.tk7_val) AS tk7_val,
                    isnull(tcga.tk8_val, e.tk8_val) AS tk8_val,
                    isnull(tcga.tk9_val, e.tk9_val) AS tk9_val,
                    isnull(tcga.tk10_val, e.tk10_val) AS tk10_val,
                    pay_multiplier,
                    calc_rate,
                    hourly_scale_rate,
					COALESCE(tcga.split_hours, e.pay_units, 0) AS pay_units,
                    COALESCE(tcga.split_gross, e.pay_amount, 0) AS pay_amount,
                    CASE
                      WHEN pay_type_is_regular_pay = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS regular_hours,
                    CASE
                      WHEN pay_type_is_regular_pay = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS regular_earnings,
                    CASE
                      WHEN pay_type_is_overtime_pay = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS overtime_hours,
                    CASE
                      WHEN pay_type_is_overtime_pay = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS overtime_earnings,
                    CASE
                      WHEN pay_type_is_vacation = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS vacation_hours,
                    CASE
                      WHEN pay_type_is_vacation = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS vacation_earnings,
                    CASE
                      WHEN pay_type_is_holiday = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS holiday_hours,
                    CASE
                      WHEN pay_type_is_holiday = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS holiday_earnings,
                    COALESCE(tcga.split_hours, e.pay_units, 0) AS pension_hours,
                    invoice_group_pay_date,
                    work_start_date,
                    work_end_date,
                    work_state,
                    idscheduleoccupation,
                    occ_code,
                    occ_description,
                    e.idpay_type,
                    e.pay_type,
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
                    e.is_fringeable,
                    is_checks_printed,
                    is_sent_to_accounting,
                    invoice_group_finalized_date,
                    idtimecard_gross
          INTO      #stt_earnings_clone
          FROM      #stt_earnings_clone1 e
          JOIN      CapsPay.Pr_Pay_Type payType ON e.idpay_type = payType.Pay_Type_Id
                                           AND payType.Is_Deleted = 0
          LEFT JOIN CapsPay.vw_tc_timecard_gross_Alloc tcga ON tcga.Timecard_Gross_Id = e.idtimecard_gross
                                                        AND tcga.Is_Deleted = 0;

          TRUNCATE TABLE #stt_earnings;

          ALTER TABLE #stt_earnings_clone1
            DROP COLUMN idtimecard_gross;

          ALTER TABLE #stt_earnings_clone
            DROP COLUMN idtimecard_gross;

          INSERT INTO #stt_earnings
          SELECT *
          FROM   #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;
      END Try

      BEGIN Catch
          SELECT error_number() AS ErrorNumber,
                 error_severity() AS ErrorSeverity,
                 error_state() AS ErrorState,
                 error_procedure() AS ErrorProcedure,
                 error_line() AS ErrorLine,
                 error_message() AS ErrorMessage;
      END Catch
  END 
GO
