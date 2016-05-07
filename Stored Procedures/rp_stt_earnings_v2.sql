SET Ansi_nulls ON

Go

SET Quoted_identifier OFF

Go

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_v2] @P_Eor_Id                   TINYINT,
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
                                                @P_Client_Id_From           INT,
                                                @P_Client_Id_To             INT,
                                                @P_Client_Name_From         VARCHAR(100),
                                                @P_Client_Name_To           VARCHAR(100),
                                                @P_Project_Id_From          INT,
                                                @P_Project_Id_To            INT,
                                                @P_Proj_Name_From           VARCHAR(45),
                                                @P_Proj_Name_To             VARCHAR(45),
                                                @P_Union_Local_Id_From      INT,
                                                @P_Union_Local_Id_To        INT,
                                                @P_Union_Id_From            VARCHAR(20),
                                                @P_Union_Id_To              VARCHAR(20),
                                                @P_Contract_Id_From         INT,
                                                @P_Contract_Id_To           INT,
                                                @P_Contract_Name_From       VARCHAR(128),
                                                @P_Contract_Name_To         VARCHAR(128),
                                                @P_Invoice_Date_From        DATE,
                                                @P_Invoice_Date_To          DATE,
                                                @P_Check_Date_From          DATE,
                                                @P_Check_Date_To            DATE,
                                                @P_Work_Start_Date_From     DATE,
                                                @P_Work_Start_Date_To       DATE,
                                                @P_Work_State_From          VARCHAR(20),
                                                @P_Work_State_To            VARCHAR(20)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          INSERT INTO #stt_earnings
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
                       invoice_group_finalized_date)
          SELECT     tcg.timecard_gross_id AS pay_card_gross_id,
                     Tc_Timecard_Header.timecard_header_id AS Pay_card_id,
                     -- pc_pay_card.is_negative_adjustment,
                     0 AS is_negative_adjustment,
                     Pa_Batch.batch_id,
                     Pr_Invoice.invoice_id,
                     Pa_Batch.batch_type,
                     Pr_Invoice.invoice_num,
                     Pr_Invoice_Group.pay_date AS invoice_date,
                     Pr_Invoice_Group.invoice_group_id,
                     -- pc_pay_card.Timecard_header_Id,
                     Tc_Timecard_Header.timecard_header_id,
                     tcg.timecard_day_id,
                     Ps_Pay_Sheet.pay_sheet_id,
                     Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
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
                     tcg.g_mult AS multiplier,
                     tcg.g_calc_pay_rate AS calc_rate,
                     tcg.hourly_scale_rate,
                     tcg.g_hours AS pay_units,
                     tcg.g_gross AS pay_amount,
                     (CASE
                        WHEN Pr_Pay_Type.is_regular_pay = 1
                             AND isnull(Pr_Pay_Type.is_vacation, 0) <> 1
                             AND isnull(Pr_Pay_Type.is_holiday, 0) <> 1 THEN
                          g_hours
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN Pr_Pay_Type.is_regular_pay = 1
                             AND isnull(Pr_Pay_Type.is_vacation, 0) <> 1
                             AND isnull(Pr_Pay_Type.is_holiday, 0) <> 1 THEN
                          tcg.g_gross
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN Pr_Pay_Type.is_overtime_pay = 1
                             AND isnull(Pr_Pay_Type.is_vacation, 0) <> 1
                             AND isnull(Pr_Pay_Type.is_holiday, 0) <> 1 THEN
                          g_hours
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN Pr_Pay_Type.is_overtime_pay = 1
                             AND isnull(Pr_Pay_Type.is_vacation, 0) <> 1
                             AND isnull(Pr_Pay_Type.is_holiday, 0) <> 1 THEN
                          tcg.g_gross
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN Pr_Pay_Type.is_vacation = 1 THEN
                          g_hours
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN Pr_Pay_Type.is_vacation = 1 THEN
                          tcg.g_gross
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN Pr_Pay_Type.is_holiday = 1 THEN
                          g_hours
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN Pr_Pay_Type.is_holiday = 1 THEN
                          tcg.g_gross
                        ELSE
                          0
                      END) AS holiday_earnings,
                     tcg.g_pension_hours AS pension_hours,
                     Pr_Invoice_Group.pay_date AS invoice_group_pay_date,
                     tcg.work_start_date,
                     tcg.work_end_date,
                     tcg.work_state,
                     tcg.schedule_occupation_id,
                     Hg_Schedule_Occupation.occ_code,
                     Hg_Schedule_Occupation.description AS occ_description,
                     tcg.pay_type_id,
                     Pr_Pay_Type.pay_type,
                     Pr_Pay_Type.description AS pay_type_description,
                     Pr_Pay_Type.scale AS pay_type_scale,
                     Pr_Pay_Type.is_taxable AS pay_type_is_taxable,
                     Pr_Pay_Type.is_fringeable AS pay_type_is_fringeable,
                     Pr_Pay_Type.is_regular_pay AS pay_type_is_regular_pay,
                     Pr_Pay_Type.is_overtime_pay AS pay_type_is_overtime_pay,
                     Pr_Pay_Type.is_vacation AS pay_type_is_vacation,
                     Pr_Pay_Type.is_holiday AS pay_type_is_holiday,
                     Pr_Pay_Type.is_expense AS pay_type_is_expense,
                     -- pr_pay_type.is_session AS pay_type_is_session,
                     0 AS pay_type_is_session,
                     tcg.union_local_id,
                     Ax_Union_Local.union_id,
                     Ax_Union_Local.description AS union_description,
                     tcg.contract_id,
                     Hg_Contract.contract_name,
                     Hg_Contract.description AS contract_description,
                     -- hg_contract.contract_type,
                     Hg_Contract.contract_type_id,
                     Tc_Timecard_Header.project_employee_id,
                     Tc_Timecard_Header.eor_employee_id,
                     Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                     Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                     Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                     Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                     Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                     Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                     Em_Employee.am_employee_num AS am_employee_num,
                     -- pc_pay_card.is_corp AS pay_card_is_corp,
                     Em_Employee.is_corp_ind AS pay_card_is_corp,
                     Pr_Invoice_Group.eor_id,
                     Aa_Eor.corp_code AS eor_corp_code,
                     Aa_Eor.corp_name AS eor_corp_name,
                     Pr_Invoice_Group.office_id,
                     Pr_Invoice_Group.office_id,
                     Ax_Office.process_center_name AS office_process_center_name,
                     Ax_Office.addr_line_1 AS office_addr_line_1,
                     Ax_Office.addr_line_2 AS office_addr_line_2,
                     Ax_Office.addr_city AS office_addr_city,
                     Ax_Office.addr_state AS office_addr_state,
                     Ax_Office.addr_zip AS office_addr_zip,
                     Ax_Office.addr_country AS office_addr_country,
                     Ax_Office.phone AS office_phone,
                     Pr_Invoice_Group.client_id AS idClient,
                     Cl_Client.client_name,
                     COALESCE(Cl_Project.cost_group_id, Cl_Client.cost_group_id) AS idcost_group,
                     Pr_Invoice_Group.project_id AS idProject,
                     Cl_Project.proj_name,
                     Cl_Project.job_number,
                     Cl_Client_Prod_Job_Num.client_prod_job_num_id AS idclient_prod_job_num,
                     Cl_Client_Prod_Job_Num.prod_job_num AS client_prod_job_num,
                     Cl_Client_Prod_Job_Num.description AS client_prod_job_description,
                     Aa_Signatory.signatory_id,
                     Aa_Signatory.signatory_number,
                     Aa_Signatory.signatory_name,
                     Pr_Pay_Type.is_fringeable,
                     Pr_Invoice_Group.is_checks_printed,
                     Pr_Invoice_Group.is_sent_to_accounting,
                     Pr_Invoice_Group.finalized_date
          FROM       [CapsPay].Tc_Timecard_Header
          INNER JOIN [CapsPay].Pa_Batch ON Tc_Timecard_Header.batch_id = Pa_Batch.batch_id
                                           AND Tc_Timecard_Header.is_deleted = 0
                                           AND Pa_Batch.is_deleted = 0
          INNER JOIN [CapsPay].Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
          INNER JOIN [CapsPay].Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
          INNER JOIN [CapsPay].Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                                             AND Pr_Invoice.is_deleted = 0
          INNER JOIN [CapsPay].Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                                   AND Pr_Invoice_Group.is_deleted = 0
          INNER JOIN [Capspay].Tc_Timecard_Day tcd ON tcd.timecard_header_id = Tc_Timecard_Header.timecard_header_id
                                                      AND tcd.is_deleted = 0
          INNER JOIN [Capspay].Tc_Timecard_Gross tcg ON tcg.timecard_header_id = Tc_Timecard_Header.timecard_header_id
                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                        AND tcg.is_deleted = 0
          INNER JOIN [CapsPay].Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                               AND Ps_Pay_Sheet.is_deleted = 0
          --INNER JOIN [CapsPay].tc_timecard_gross ON pc_pay_card.Pay_card_Id = tc_timecard_gross.Pay_card_Id
          --                                AND tc_timecard_gross.Is_Deleted = 0
          INNER JOIN [CapsPay].Pr_Pay_Type ON tcg.pay_type_id = Pr_Pay_Type.pay_type_id
          INNER JOIN [CapsPay].Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
          LEFT JOIN  [CapsPay].Ax_Union_Local ON Ax_Union_Local.union_local_id = tcg.union_local_id
          LEFT JOIN  [CapsPay].Hg_Contract ON Hg_Contract.contract_id = tcg.contract_id
          LEFT JOIN  [CapsPay].Ax_Office ON Ax_Office.office_id = COALESCE(Pr_Invoice_Group.office_id, Pa_Batch.office_id)
          LEFT JOIN  [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcg.schedule_occupation_id
          LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = iif(isnull(tcg.client_prod_job_num_id, 0) <> 0, tcg.client_prod_job_num_id,
                                                                                                         iif(isnull(Pa_Batch.client_prod_job_num_id, 0) <> 0,
          Pa_Batch.client_prod_job_num_id,
                                                                                                         iif(isnull(
                                                                                                         Cl_Project.client_prod_job_num_id, 0) <> 0, Cl_Project.client_prod_job_num_id, NULL)))
          LEFT JOIN  [CapsPay].Aa_Signatory ON Aa_Signatory.signatory_number = Cl_Project.signatory_number
                                               AND Aa_Signatory.eor_id = Pr_Invoice_Group.eor_id
                                               AND Aa_Signatory.is_deleted = 0
          LEFT JOIN  [CapsPay].Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = Tc_Timecard_Header.eor_employee_id
          LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
          LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp ON Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id = Ps_Pay_Sheet.eor_loan_out_corp_id
          LEFT JOIN  [CapsPay].Em_Project_Employee ON Em_Project_Employee.project_employee_id = tcg.project_employee_id
          LEFT JOIN  [CapsPay].Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
          WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                     AND (@P_Invoice_Group_Id_From IS NULL
                           OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                     AND (@P_Invoice_Id_From IS NULL
                           OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                               AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                     AND (@P_Invoice_Number_From IS NULL
                           OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                               AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                     AND (@P_Batch_Id_From IS NULL
                           OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                               AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                     AND (@P_Client_Name_From IS NULL
                           OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                               AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                     AND (@P_Proj_Name_From IS NULL
                           OR (Cl_Project.proj_name >= @P_Proj_Name_From
                               AND Cl_Project.proj_name <= @P_Proj_Name_To))
                     AND (@P_Invoice_Date_From IS NULL
                           OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                               AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                     AND (@P_Office_Id_From IS NULL
                           OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                               AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                     AND (@P_Process_Center_Name_From IS NULL
                           OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                               AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                     AND (@P_Client_Id_From IS NULL
                           OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                               AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                     AND (@P_Project_Id_From IS NULL
                           OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                               AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tcg.union_local_id >= @P_Union_Local_Id_From
                               AND tcg.union_local_id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                               AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tcg.contract_id >= @P_Contract_Id_From
                               AND tcg.contract_id <= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                               AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                               AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (tcg.work_start_date >= @P_Work_Start_Date_From
                               AND tcg.work_start_date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (tcg.work_state >= @P_Work_State_From
                               AND tcg.work_state <= @P_Work_State_To))
                     AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))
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

Go

GRANT EXECUTE ON [CapsPay].[rp_stt_earnings_v2] TO [db_executor]

Go 
