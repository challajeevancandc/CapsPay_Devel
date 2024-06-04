SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_new] @P_Eor_Id                   TINYINT,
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
                                            @P_Client_Id                VARCHAR(MAX),
                                            @P_Project_Id               VARCHAR(MAX),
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
                                            @P_Work_State_To            VARCHAR(20),
                                            @P_Is_Gtn_Process           BIT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Is_Gtn_Process IS NULL
            SET @P_Is_Gtn_Process = 0

          DECLARE @Sql NVARCHAR(MAX);

          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          IF (ISNULL(@P_Is_Gtn_Process, 0) = 0 AND @P_Project_Id IS NOT NULL)
		  BEGIN
			insert into #stt_earnings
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
		SELECT     Tcg.timecard_gross_id AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       isnull(tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                       pb.batch_id,
                       inv.invoice_id,
                       TRIM(pb.batch_type),
                       inv.invoice_num,
                       ig.pay_date AS Invoice_date,
                       ig.invoice_group_id,
                       tch.timecard_header_id,
                       Tcg.timecard_day_id,
                       ps.pay_sheet_id,
                       ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(Tcg.tk1_val),
                       TRIM(Tcg.tk2_val),
                       TRIM(Tcg.tk3_val),
                       TRIM(Tcg.tk4_val),
                       TRIM(Tcg.tk5_val),
                       TRIM(Tcg.tk6_val),
                       TRIM(Tcg.tk7_val),
                       TRIM(Tcg.tk8_val),
                       TRIM(Tcg.tk9_val),
                       TRIM(Tcg.tk10_val),
                       Tcg.g_mult AS Multiplier,
                       Tcg.g_calc_pay_rate AS Calc_rate,
                       Tcg.hourly_scale_rate,
                       Tcg.g_hours AS Pay_units,
                       Tcg.g_gross AS Pay_amount,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       Tcg.g_pension_hours AS Pension_hours,
                       ig.pay_date AS Invoice_group_pay_date,
                       Tcg.work_start_date,
                       Tcg.work_end_date,
                       TRIM(Tcg.work_state),
                       Tcg.schedule_occupation_id,
                       TRIM(schedocc.occ_code),
                       TRIM(schedocc.description) AS Occ_description,
                       Tcg.pay_type_id,
                       TRIM(pt.pay_type),
                       TRIM(pt.description) AS Pay_type_description,
                       pt.scale AS Pay_type_scale,
                       pt.is_taxable AS Pay_type_is_taxable,
                       pt.is_fringeable AS Pay_type_is_fringeable,
                       pt.is_regular_pay AS Pay_type_is_regular_pay,
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       pt.is_vacation AS Pay_type_is_vacation,
                       pt.is_holiday AS Pay_type_is_holiday,
                       pt.is_expense AS Pay_type_is_expense,
                       pt.is_other_pay AS pay_type_is_session,
                       Tcg.union_local_id,
                       unlocal.union_id,
                       TRIM(unlocal.description) AS Union_description,
                       Tcg.contract_id,
                       TRIM(cont.contract_name),
                       TRIM(cont.description) AS Contract_description,
                       cont.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(empm.last_name) AS Eor_employee_last_name,
                       TRIM(empm.first_name) AS Eor_employee_first_name,
                       TRIM(empm.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(empm.ssn) AS Eor_employee_ssn,
                       TRIM(loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(clemp.am_employee_num) AS Am_employee_num,
                       clemp.is_corp_ind AS Pay_card_is_corp,
                       ig.eor_id,
                       TRIM(eor.corp_code) AS Eor_corp_code,
                       TRIM(eor.corp_name) AS Eor_corp_name,
                       ig.office_id,
                       ig.office_id,
                       TRIM(ofc.process_center_name) AS Office_process_center_name,
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(ofc.addr_city) AS Office_addr_city,
                       TRIM(ofc.addr_state) AS Office_addr_state,
                       TRIM(ofc.addr_zip) AS Office_addr_zip,
                       TRIM(ofc.addr_country) AS Office_addr_country,
                       TRIM(ofc.phone) AS Office_phone,
                       ig.client_id AS Idclient,
                       TRIM(cl.client_name),
                       COALESCE(proj.cost_group_id, cl.cost_group_id) AS Idcost_group,
                       ig.project_id AS Idproject,
                       TRIM(proj.proj_name),
                       TRIM(proj.job_number),
                       prodjobnum.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(prodjobnum.prod_job_num) AS Client_prod_job_num,
                       TRIM(prodjobnum.description) AS Client_prod_job_description,
                       signt.signatory_id,
                       TRIM(signt.signatory_number),
                       TRIM(signt.signatory_name),
                       pt.is_fringeable,
                       ig.is_checks_printed,
                       ig.is_sent_to_accounting,
                       ig.finalized_date
            FROM       #tmp_client_id tcl
			INNER JOIN CapsPay.Cl_Project proj ON proj.Client_Id = tcl.client_id AND proj.Is_Deleted=0
			INNER JOIN #tmp_project_id tproj ON tproj.project_id = proj.Project_Id
			
            INNER JOIN [CapsPay].Pa_Batch pb ON pb.Project_Id = tproj.Project_Id AND pb.is_deleted = 0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                             AND tch.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND ig.is_deleted = 0
            INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcd.timecard_header_id = tch.timecard_header_id
                                                        AND Tcd.is_deleted = 0
            INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id
                                                          AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                          AND Tcg.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id
            INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
            LEFT JOIN  [CapsPay].Ax_Union_Local unlocal ON unlocal.union_local_id = Tcg.union_local_id
            LEFT JOIN  [CapsPay].Hg_Contract cont ON cont.contract_id = Tcg.contract_id
            LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = Tcg.schedule_occupation_id
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num prodjobnum ON prodjobnum.client_prod_job_num_id = iif(isnull(Tcg.client_prod_job_num_id, 0) <> 0, Tcg.client_prod_job_num_id,
                                                                                                           iif(isnull(pb.client_prod_job_num_id, 0) <> 0,
            pb.client_prod_job_num_id, iif(isnull(
                                                                                                           proj.client_prod_job_num_id, 0) <> 0, proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signt ON signt.signatory_number = proj.signatory_number
                                                 AND signt.eor_id = ig.eor_id
                                                 AND signt.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee projemp ON projemp.project_employee_id = Tcg.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee clemp ON clemp.employee_id = projemp.employee_id
            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            WHERE      (eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (inv.invoice_id >= @P_Invoice_Id_From
                                 AND inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (pb.batch_id >= @P_Batch_Id_From
                                 AND pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (ig.pay_date >= @P_Invoice_Date_From
                                 AND ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (ig.office_id >= @P_Office_Id_From
                                 AND ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND ofc.process_center_name <= @P_Process_Center_Name_To))
                       --AND (@P_Client_Id IS NULL
                       --      OR (cl.client_id IN (SELECT *
                       --                                  FROM   #tmp_client_id)))
                       --AND (@P_Project_Id IS NULL
                       --      OR (proj.project_id IN (SELECT *
                       --                                    FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tcg.union_local_id >= @P_Union_Local_Id_From
                                 AND Tcg.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (unlocal.union_id >= @P_Union_Id_From
                                 AND unlocal.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tcg.contract_id >= @P_Contract_Id_From
                                 AND Tcg.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (cont.contract_name >= @P_Contract_Name_From
                                 AND cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (ps.pay_date >= @P_Check_Date_From
                                 AND ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (Tcg.work_start_date >= @P_Work_Start_Date_From
                                 AND Tcg.work_start_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Tcg.work_state >= @P_Work_State_From
                                 AND Tcg.work_state <= @P_Work_State_To))
                       AND (ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     Tcg.timecard_gross_id AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       pb.batch_id,
                       inv.invoice_id,
                       TRIM(pb.batch_type),
                       inv.invoice_num,
                       ig.pay_date AS Invoice_date,
                       ig.invoice_group_id,
                       tch.timecard_header_id,
                       Tcg.timecard_day_id,
                       ps.pay_sheet_id,
                       ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(Tcg.tk1_val),
                       TRIM(Tcg.tk2_val),
                       TRIM(Tcg.tk3_val),
                       TRIM(Tcg.tk4_val),
                       TRIM(Tcg.tk5_val),
                       TRIM(Tcg.tk6_val),
                       TRIM(Tcg.tk7_val),
                       TRIM(Tcg.tk8_val),
                       TRIM(Tcg.tk9_val),
                       TRIM(Tcg.tk10_val),
                       Tcg.g_mult AS Multiplier,
                       Tcg.g_calc_pay_rate AS Calc_rate,
                       Tcg.hourly_scale_rate,
                       Tcg.g_hours AS Pay_units,
                       Tcg.g_gross AS Pay_amount,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       Tcg.g_pension_hours AS Pension_hours,
                       ig.pay_date AS Invoice_group_pay_date,
                       Tcg.work_start_date,
                       Tcg.work_end_date,
                       TRIM(Tcg.work_state),
                       Tcg.schedule_occupation_id,
                       TRIM(schedocc.occ_code),
                       TRIM(schedocc.description) AS Occ_description,
                       Tcg.pay_type_id,
                       TRIM(pt.pay_type),
                       TRIM(pt.description) AS Pay_type_description,
                       pt.scale AS Pay_type_scale,
                       pt.is_taxable AS Pay_type_is_taxable,
                       pt.is_fringeable AS Pay_type_is_fringeable,
                       pt.is_regular_pay AS Pay_type_is_regular_pay,
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       pt.is_vacation AS Pay_type_is_vacation,
                       pt.is_holiday AS Pay_type_is_holiday,
                       pt.is_expense AS Pay_type_is_expense,
                       -- pt.is_session AS pay_type_is_session,
                       0 AS Pay_type_is_session,
                       Tcg.union_local_id,
                       unlocal.union_id,
                       TRIM(unlocal.description) AS Union_description,
                       Tcg.contract_id,
                       TRIM(cont.contract_name),
                       TRIM(cont.description) AS Contract_description,
                       cont.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(empm.last_name) AS Eor_employee_last_name,
                       TRIM(empm.first_name) AS Eor_employee_first_name,
                       TRIM(empm.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(empm.ssn) AS Eor_employee_ssn,
                       TRIM(loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(clemp.am_employee_num) AS Am_employee_num,
                       clemp.is_corp_ind AS Pay_card_is_corp,
                       ig.eor_id,
                       TRIM(eor.corp_code) AS Eor_corp_code,
                       TRIM(eor.corp_name) AS Eor_corp_name,
                       ig.office_id,
                       ig.office_id,
                       TRIM(ofc.process_center_name) AS Office_process_center_name,
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(ofc.addr_city) AS Office_addr_city,
                       TRIM(ofc.addr_state) AS Office_addr_state,
                       TRIM(ofc.addr_zip) AS Office_addr_zip,
                       TRIM(ofc.addr_country) AS Office_addr_country,
                       TRIM(ofc.phone) AS Office_phone,
                       ig.client_id AS Idclient,
                       TRIM(cl.client_name),
                       COALESCE(proj.cost_group_id, cl.cost_group_id) AS Idcost_group,
                       ig.project_id AS Idproject,
                       TRIM(proj.proj_name),
                       TRIM(proj.job_number),
                       prodjobnum.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(prodjobnum.prod_job_num) AS Client_prod_job_num,
                       TRIM(prodjobnum.description) AS Client_prod_job_description,
                       signt.signatory_id,
                       TRIM(signt.signatory_number),
                       TRIM(signt.signatory_name),
                       pt.is_fringeable,
                       ig.is_checks_printed,
                       ig.is_sent_to_accounting,
                       ig.finalized_date
            FROM       #tmp_client_id tcl
			INNER JOIN CapsPay.Cl_Project proj ON proj.Client_Id = tcl.client_id AND proj.Is_Deleted=0
			INNER JOIN #tmp_project_id tproj ON tproj.project_id = proj.Project_Id
			
            INNER JOIN [CapsPay].Pa_Batch pb ON pb.Project_Id = tproj.Project_Id AND pb.is_deleted = 0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                             AND tch.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND ig.is_deleted = 0
            INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id
                                                          AND Tcg.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id
            INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
            LEFT JOIN  [CapsPay].Ax_Union_Local unlocal ON unlocal.union_local_id = Tcg.union_local_id
            LEFT JOIN  [CapsPay].Hg_Contract cont ON cont.contract_id = Tcg.contract_id
            LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = Tcg.schedule_occupation_id
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num prodjobnum ON prodjobnum.client_prod_job_num_id = iif(isnull(Tcg.client_prod_job_num_id, 0) <> 0, Tcg.client_prod_job_num_id,
                                                                                                           iif(isnull(pb.client_prod_job_num_id, 0) <> 0,
            pb.client_prod_job_num_id, iif(isnull(
                                                                                                           proj.client_prod_job_num_id, 0) <> 0, proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signt ON signt.signatory_number = proj.signatory_number
                                                 AND signt.eor_id = ig.eor_id
                                                 AND signt.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee projemp ON projemp.project_employee_id = Tcg.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee clemp ON clemp.employee_id = projemp.employee_id
            WHERE      Tcg.timecard_day_id IS NULL
                       AND (eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (inv.invoice_id >= @P_Invoice_Id_From
                                 AND inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (pb.batch_id >= @P_Batch_Id_From
                                 AND pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (ig.pay_date >= @P_Invoice_Date_From
                                 AND ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (ig.office_id >= @P_Office_Id_From
                                 AND ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND ofc.process_center_name <= @P_Process_Center_Name_To))
                       --AND (@P_Client_Id IS NULL
                       --      OR (cl.client_id IN (SELECT *
                       --                                  FROM   #tmp_client_id)))
                       --AND (@P_Project_Id IS NULL
                       --      OR (proj.project_id IN (SELECT *
                       --                                    FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tcg.union_local_id >= @P_Union_Local_Id_From
                                 AND Tcg.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (unlocal.union_id >= @P_Union_Id_From
                                 AND unlocal.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tcg.contract_id >= @P_Contract_Id_From
                                 AND Tcg.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (cont.contract_name >= @P_Contract_Name_From
                                 AND cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (ps.pay_date >= @P_Check_Date_From
                                 AND ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (Tcg.work_start_date >= @P_Work_Start_Date_From
                                 AND Tcg.work_start_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Tcg.work_state >= @P_Work_State_From
                                 AND Tcg.work_state <= @P_Work_State_To))
                       AND (ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     NULL AS Pay_card_gross_id,
                       Tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       Pb.batch_id,
                       Inv.invoice_id,
                       TRIM(Pb.batch_type),
                       Inv.invoice_num,
                       Ig.pay_date AS Invoice_date,
                       Ig.invoice_group_id,
                       Tch.timecard_header_id,
                       NULL Timecard_day_id,
                       Ps.pay_sheet_id,
                       Ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(Tce.tk1_val),
                       TRIM(Tce.tk2_val),
                       TRIM(Tce.tk3_val),
                       TRIM(Tce.tk4_val),
                       TRIM(Tce.tk5_val),
                       TRIM(Tce.tk6_val),
                       TRIM(Tce.tk7_val),
                       TRIM(Tce.tk8_val),
                       TRIM(Tce.tk9_val),
                       TRIM(Tce.tk10_val),
                       100 AS Multiplier,
                       Tce.expense_rate AS Calc_rate,
                       0 AS Hourly_scale_rate,
                       Tce.expense_quantity AS Pay_units,
                       Tce.expense_amount AS Pay_amount,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       iif(Tce.is_fringeable = 1, iif(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,
                       Ig.pay_date AS Invoice_group_pay_date,
                       Tce.expense_date AS Work_start_date,
                       Tce.expense_date AS Work_end_date,
                       TRIM(Loc.loc_state) AS Work_state,
                       Occ.schedule_occupation_id,
                       TRIM(Sched_occ.occ_code),
                       TRIM(Sched_occ.description) AS Occ_description,
                       Tce.pay_type_id,
                       TRIM(Pt.pay_type),
                       TRIM(Pt.description) AS Pay_type_description,
                       Pt.scale AS Pay_type_scale,
                       Pt.is_taxable AS Pay_type_is_taxable,
                       Pt.is_fringeable AS Pay_type_is_fringeable,
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       Pt.is_vacation AS Pay_type_is_vacation,
                       Pt.is_holiday AS Pay_type_is_holiday,
                       Pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       Tch.union_local_id,
                       Un.union_id,
                       TRIM(Un.description) AS Union_description,
                       Tch.contract_id,
                       TRIM(Cont.contract_name),
                       TRIM(Cont.description) AS Contract_description,
                       Cont.contract_type_id,
                       Tch.project_employee_id,
                       Tch.eor_employee_id,
                       TRIM(Emp_m.last_name) AS Eor_employee_last_name,
                       TRIM(Emp_m.first_name) AS Eor_employee_first_name,
                       TRIM(Emp_m.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(Emp_m.ssn) AS Eor_employee_ssn,
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,
                       Eor_loc.fed_id AS Eor_loan_out_corp_fed_id,
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,
                       -- pc_pay_card.is_corp AS pay_card_is_corp,
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,
                       Ig.eor_id,
                       TRIM(Eor.corp_code) AS Eor_corp_code,
                       TRIM(Eor.corp_name) AS Eor_corp_name,
                       Ig.office_id,
                       Ig.office_id,
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(Ofc.addr_city) AS Office_addr_city,
                       TRIM(Ofc.addr_state) AS Office_addr_state,
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,
                       TRIM(Ofc.addr_country) AS Office_addr_country,
                       TRIM(Ofc.phone) AS Office_phone,
                       Ig.client_id AS Idclient,
                       TRIM(Cl.client_name),
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,
                       Ig.project_id AS Idproject,
                       TRIM(Proj.proj_name),
                       TRIM(Proj.job_number),
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(Cpjn.description) AS Client_prod_job_description,
                       Signatory.signatory_id,
                       TRIM(Signatory.signatory_number),
                       TRIM(Signatory.signatory_name),
                       Pt.is_fringeable,
                       Ig.is_checks_printed,
                       Ig.is_sent_to_accounting,
                       Ig.finalized_date
            FROM       #tmp_client_id tcl
			INNER JOIN CapsPay.Cl_Project proj ON proj.Client_Id = tcl.client_id AND proj.Is_Deleted=0
			INNER JOIN #tmp_project_id tproj ON tproj.project_id = proj.Project_Id
			
            INNER JOIN [CapsPay].Pa_Batch pb ON pb.Project_Id = tproj.Project_Id AND pb.is_deleted = 0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                             AND tch.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cl ON Proj.client_id = Cl.client_id
                                                 AND Cl.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                   AND Inv.is_deleted = 0
                                                   AND Inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                        AND Ig.is_deleted = 0
            INNER JOIN [Capspay].Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                   AND Tce.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tce.pay_type_id = Pt.pay_type_id
                                                   AND Pt.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                               AND Eor.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                      AND Un.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = Tch.contract_id
                                                     AND Cont.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(Ig.invoice_office_id, Pb.invoice_office_id)
            LEFT JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                    AND Occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                     AND Sched_occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(Tce.client_prod_job_num_id, 0) <> 0, Tce.client_prod_job_num_id, iif(
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
                                                                Proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number
                                                           AND Signatory.eor_id = Ig.eor_id
                                                           AND Signatory.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = isnull(Tce.location_id, Tch.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      Tch.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (Ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND Ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (Pb.batch_id >= @P_Batch_Id_From
                                 AND Pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (Ig.pay_date >= @P_Invoice_Date_From
                                 AND Ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (Ig.office_id >= @P_Office_Id_From
                                 AND Ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (Ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND Ofc.process_center_name <= @P_Process_Center_Name_To))
                       --AND (@P_Client_Id IS NULL
                       --      OR (cl.client_id IN (SELECT *
                       --                           FROM   #tmp_client_id)))
                       --AND (@P_Project_Id IS NULL
                       --      OR (proj.project_id IN (SELECT *
                       --                              FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tch.union_local_id >= @P_Union_Local_Id_From
                                 AND Tch.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (Un.union_id >= @P_Union_Id_From
                                 AND Un.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tch.contract_id >= @P_Contract_Id_From
                                 AND Tch.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (Ps.pay_date >= @P_Check_Date_From
                                 AND Ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (Tce.expense_date >= @P_Work_Start_Date_From
                                 AND Tce.expense_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Loc.loc_state >= @P_Work_State_From
                                 AND Loc.loc_state <= @P_Work_State_To))
                       AND (Ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     NULL AS Pay_card_gross_id,
                       Tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       Pb.batch_id,
                       Inv.invoice_id,
                       TRIM(Pb.batch_type),
                       Inv.invoice_num,
                       Ig.pay_date AS Invoice_date,
                       Ig.invoice_group_id,
                       Tch.timecard_header_id,
                       NULL Timecard_day_id,
                       Ps.pay_sheet_id,
                       Ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(tco.tk1_val),
                       TRIM(tco.tk2_val),
                       TRIM(tco.tk3_val),
                       TRIM(tco.tk4_val),
                       TRIM(tco.tk5_val),
                       TRIM(tco.tk6_val),
                       TRIM(tco.tk7_val),
                       TRIM(tco.tk8_val),
                       TRIM(tco.tk9_val),
                       TRIM(tco.tk10_val),
                       100 AS Multiplier,
                       tco.other_pay_rate AS Calc_rate,
                       0 AS Hourly_scale_rate,
                       tco.other_pay_quantity AS Pay_units,
                       tco.other_pay_total_gross AS Pay_amount,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS Pension_hours,
                       Ig.pay_date AS Invoice_group_pay_date,
                       tco.other_pay_date AS Work_start_date,
                       tco.other_pay_date AS Work_end_date,
                       TRIM(Loc.loc_state) AS Work_state,
                       Occ.schedule_occupation_id,
                       TRIM(Sched_occ.occ_code),
                       TRIM(Sched_occ.description) AS Occ_description,
                       tco.pay_type_id,
                       TRIM(Pt.pay_type),
                       TRIM(Pt.description) AS Pay_type_description,
                       Pt.scale AS Pay_type_scale,
                       Pt.is_taxable AS Pay_type_is_taxable,
                       Pt.is_fringeable AS Pay_type_is_fringeable,
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       Pt.is_vacation AS Pay_type_is_vacation,
                       Pt.is_holiday AS Pay_type_is_holiday,
                       Pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       Tch.union_local_id,
                       Un.union_id,
                       TRIM(Un.description) AS Union_description,
                       Tch.contract_id,
                       TRIM(Cont.contract_name),
                       TRIM(Cont.description) AS Contract_description,
                       Cont.contract_type_id,
                       Tch.project_employee_id,
                       Tch.eor_employee_id,
                       TRIM(Emp_m.last_name) AS Eor_employee_last_name,
                       TRIM(Emp_m.first_name) AS Eor_employee_first_name,
                       TRIM(Emp_m.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(Emp_m.ssn) AS Eor_employee_ssn,
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(Eor_loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,
                       Ig.eor_id,
                       TRIM(Eor.corp_code) AS Eor_corp_code,
                       TRIM(Eor.corp_name) AS Eor_corp_name,
                       Ig.office_id,
                       Ig.office_id,
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(Ofc.addr_city) AS Office_addr_city,
                       TRIM(Ofc.addr_state) AS Office_addr_state,
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,
                       TRIM(Ofc.addr_country) AS Office_addr_country,
                       TRIM(Ofc.phone) AS Office_phone,
                       Ig.client_id AS Idclient,
                       TRIM(Cl.client_name),
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,
                       Ig.project_id AS Idproject,
                       TRIM(Proj.proj_name),
                       TRIM(Proj.job_number),
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(Cpjn.description) AS Client_prod_job_description,
                       Signatory.signatory_id,
                       TRIM(Signatory.signatory_number),
                       TRIM(Signatory.signatory_name),
                       Pt.is_fringeable,
                       Ig.is_checks_printed,
                       Ig.is_sent_to_accounting,
                       Ig.finalized_date
            FROM       #tmp_client_id tcl
			INNER JOIN CapsPay.Cl_Project proj ON proj.Client_Id = tcl.client_id AND proj.Is_Deleted=0
			INNER JOIN #tmp_project_id tproj ON tproj.project_id = proj.Project_Id
			
            INNER JOIN [CapsPay].Pa_Batch pb ON pb.Project_Id = tproj.Project_Id AND pb.is_deleted = 0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                             AND tch.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cl ON Proj.client_id = Cl.client_id
                                                 AND Cl.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                   AND Inv.is_deleted = 0
                                                   AND Inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                        AND Ig.is_deleted = 0
            INNER JOIN [Capspay].Tc_Other_Pay tco ON tco.timecard_header_id = Tch.timecard_header_id
                                                     AND tco.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tco.pay_type_id = Pt.pay_type_id
                                                   AND Pt.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                               AND Eor.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                      AND Un.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = Tch.contract_id
                                                     AND Cont.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(Ig.invoice_office_id, Pb.invoice_office_id)
            LEFT JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                    AND Occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                     AND Sched_occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(tch.client_prod_job_num_id, 0) <> 0, tch.client_prod_job_num_id, iif(
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
                                                                Proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number
                                                           AND Signatory.eor_id = Ig.eor_id
                                                           AND Signatory.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = Tch.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      Tch.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (Ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND Ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (Pb.batch_id >= @P_Batch_Id_From
                                 AND Pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (Ig.pay_date >= @P_Invoice_Date_From
                                 AND Ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (Ig.office_id >= @P_Office_Id_From
                                 AND Ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (Ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND Ofc.process_center_name <= @P_Process_Center_Name_To))
                       --AND (@P_Client_Id IS NULL
                       --      OR (cl.client_id IN (SELECT *
                       --                           FROM   #tmp_client_id)))
                       --AND (@P_Project_Id IS NULL
                       --      OR (proj.project_id IN (SELECT *
                       --                              FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tch.union_local_id >= @P_Union_Local_Id_From
                                 AND Tch.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (Un.union_id >= @P_Union_Id_From
                                 AND Un.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tch.contract_id >= @P_Contract_Id_From
                                 AND Tch.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (Ps.pay_date >= @P_Check_Date_From
                                 AND Ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (tco.other_pay_date >= @P_Work_Start_Date_From
                                 AND tco.other_pay_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Loc.loc_state >= @P_Work_State_From
                                 AND Loc.loc_state <= @P_Work_State_To))
                       AND (Ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
			END
		  ELSE IF ISNULL(@P_Is_Gtn_Process,0)=0
		  BEGIN
			insert into #stt_earnings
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
		SELECT     Tcg.timecard_gross_id AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       isnull(tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                       pb.batch_id,
                       inv.invoice_id,
                       TRIM(pb.batch_type),
                       inv.invoice_num,
                       ig.pay_date AS Invoice_date,
                       ig.invoice_group_id,
                       tch.timecard_header_id,
                       Tcg.timecard_day_id,
                       ps.pay_sheet_id,
                       ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(Tcg.tk1_val),
                       TRIM(Tcg.tk2_val),
                       TRIM(Tcg.tk3_val),
                       TRIM(Tcg.tk4_val),
                       TRIM(Tcg.tk5_val),
                       TRIM(Tcg.tk6_val),
                       TRIM(Tcg.tk7_val),
                       TRIM(Tcg.tk8_val),
                       TRIM(Tcg.tk9_val),
                       TRIM(Tcg.tk10_val),
                       Tcg.g_mult AS Multiplier,
                       Tcg.g_calc_pay_rate AS Calc_rate,
                       Tcg.hourly_scale_rate,
                       Tcg.g_hours AS Pay_units,
                       Tcg.g_gross AS Pay_amount,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       Tcg.g_pension_hours AS Pension_hours,
                       ig.pay_date AS Invoice_group_pay_date,
                       Tcg.work_start_date,
                       Tcg.work_end_date,
                       TRIM(Tcg.work_state),
                       Tcg.schedule_occupation_id,
                       TRIM(schedocc.occ_code),
                       TRIM(schedocc.description) AS Occ_description,
                       Tcg.pay_type_id,
                       TRIM(pt.pay_type),
                       TRIM(pt.description) AS Pay_type_description,
                       pt.scale AS Pay_type_scale,
                       pt.is_taxable AS Pay_type_is_taxable,
                       pt.is_fringeable AS Pay_type_is_fringeable,
                       pt.is_regular_pay AS Pay_type_is_regular_pay,
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       pt.is_vacation AS Pay_type_is_vacation,
                       pt.is_holiday AS Pay_type_is_holiday,
                       pt.is_expense AS Pay_type_is_expense,
                       pt.is_other_pay AS pay_type_is_session,
                       Tcg.union_local_id,
                       unlocal.union_id,
                       TRIM(unlocal.description) AS Union_description,
                       Tcg.contract_id,
                       TRIM(cont.contract_name),
                       TRIM(cont.description) AS Contract_description,
                       cont.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(empm.last_name) AS Eor_employee_last_name,
                       TRIM(empm.first_name) AS Eor_employee_first_name,
                       TRIM(empm.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(empm.ssn) AS Eor_employee_ssn,
                       TRIM(loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(clemp.am_employee_num) AS Am_employee_num,
                       clemp.is_corp_ind AS Pay_card_is_corp,
                       ig.eor_id,
                       TRIM(eor.corp_code) AS Eor_corp_code,
                       TRIM(eor.corp_name) AS Eor_corp_name,
                       ig.office_id,
                       ig.office_id,
                       TRIM(ofc.process_center_name) AS Office_process_center_name,
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(ofc.addr_city) AS Office_addr_city,
                       TRIM(ofc.addr_state) AS Office_addr_state,
                       TRIM(ofc.addr_zip) AS Office_addr_zip,
                       TRIM(ofc.addr_country) AS Office_addr_country,
                       TRIM(ofc.phone) AS Office_phone,
                       ig.client_id AS Idclient,
                       TRIM(cl.client_name),
                       COALESCE(proj.cost_group_id, cl.cost_group_id) AS Idcost_group,
                       ig.project_id AS Idproject,
                       TRIM(proj.proj_name),
                       TRIM(proj.job_number),
                       prodjobnum.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(prodjobnum.prod_job_num) AS Client_prod_job_num,
                       TRIM(prodjobnum.description) AS Client_prod_job_description,
                       signt.signatory_id,
                       TRIM(signt.signatory_number),
                       TRIM(signt.signatory_name),
                       pt.is_fringeable,
                       ig.is_checks_printed,
                       ig.is_sent_to_accounting,
                       ig.finalized_date
            FROM       [CapsPay].Tc_Timecard_Header tch
            INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id
                                             AND tch.is_deleted = 0
                                             AND pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND ig.is_deleted = 0
            INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcd.timecard_header_id = tch.timecard_header_id
                                                        AND Tcd.is_deleted = 0
            INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id
                                                          AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                          AND Tcg.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id
            INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
            LEFT JOIN  [CapsPay].Ax_Union_Local unlocal ON unlocal.union_local_id = Tcg.union_local_id
            LEFT JOIN  [CapsPay].Hg_Contract cont ON cont.contract_id = Tcg.contract_id
            LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = Tcg.schedule_occupation_id
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num prodjobnum ON prodjobnum.client_prod_job_num_id = iif(isnull(Tcg.client_prod_job_num_id, 0) <> 0, Tcg.client_prod_job_num_id,
                                                                                                           iif(isnull(pb.client_prod_job_num_id, 0) <> 0,
            pb.client_prod_job_num_id, iif(isnull(
                                                                                                           proj.client_prod_job_num_id, 0) <> 0, proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signt ON signt.signatory_number = proj.signatory_number
                                                 AND signt.eor_id = ig.eor_id
                                                 AND signt.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee projemp ON projemp.project_employee_id = Tcg.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee clemp ON clemp.employee_id = projemp.employee_id
            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            WHERE      (eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (inv.invoice_id >= @P_Invoice_Id_From
                                 AND inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (pb.batch_id >= @P_Batch_Id_From
                                 AND pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (ig.pay_date >= @P_Invoice_Date_From
                                 AND ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (ig.office_id >= @P_Office_Id_From
                                 AND ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND ofc.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cl.client_id IN (SELECT *
                                                         FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                           FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tcg.union_local_id >= @P_Union_Local_Id_From
                                 AND Tcg.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (unlocal.union_id >= @P_Union_Id_From
                                 AND unlocal.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tcg.contract_id >= @P_Contract_Id_From
                                 AND Tcg.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (cont.contract_name >= @P_Contract_Name_From
                                 AND cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (ps.pay_date >= @P_Check_Date_From
                                 AND ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (Tcg.work_start_date >= @P_Work_Start_Date_From
                                 AND Tcg.work_start_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Tcg.work_state >= @P_Work_State_From
                                 AND Tcg.work_state <= @P_Work_State_To))
                       AND (ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     Tcg.timecard_gross_id AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       pb.batch_id,
                       inv.invoice_id,
                       TRIM(pb.batch_type),
                       inv.invoice_num,
                       ig.pay_date AS Invoice_date,
                       ig.invoice_group_id,
                       tch.timecard_header_id,
                       Tcg.timecard_day_id,
                       ps.pay_sheet_id,
                       ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(Tcg.tk1_val),
                       TRIM(Tcg.tk2_val),
                       TRIM(Tcg.tk3_val),
                       TRIM(Tcg.tk4_val),
                       TRIM(Tcg.tk5_val),
                       TRIM(Tcg.tk6_val),
                       TRIM(Tcg.tk7_val),
                       TRIM(Tcg.tk8_val),
                       TRIM(Tcg.tk9_val),
                       TRIM(Tcg.tk10_val),
                       Tcg.g_mult AS Multiplier,
                       Tcg.g_calc_pay_rate AS Calc_rate,
                       Tcg.hourly_scale_rate,
                       Tcg.g_hours AS Pay_units,
                       Tcg.g_gross AS Pay_amount,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            Tcg.g_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       Tcg.g_pension_hours AS Pension_hours,
                       ig.pay_date AS Invoice_group_pay_date,
                       Tcg.work_start_date,
                       Tcg.work_end_date,
                       TRIM(Tcg.work_state),
                       Tcg.schedule_occupation_id,
                       TRIM(schedocc.occ_code),
                       TRIM(schedocc.description) AS Occ_description,
                       Tcg.pay_type_id,
                       TRIM(pt.pay_type),
                       TRIM(pt.description) AS Pay_type_description,
                       pt.scale AS Pay_type_scale,
                       pt.is_taxable AS Pay_type_is_taxable,
                       pt.is_fringeable AS Pay_type_is_fringeable,
                       pt.is_regular_pay AS Pay_type_is_regular_pay,
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       pt.is_vacation AS Pay_type_is_vacation,
                       pt.is_holiday AS Pay_type_is_holiday,
                       pt.is_expense AS Pay_type_is_expense,
                       -- pt.is_session AS pay_type_is_session,
                       0 AS Pay_type_is_session,
                       Tcg.union_local_id,
                       unlocal.union_id,
                       TRIM(unlocal.description) AS Union_description,
                       Tcg.contract_id,
                       TRIM(cont.contract_name),
                       TRIM(cont.description) AS Contract_description,
                       cont.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(empm.last_name) AS Eor_employee_last_name,
                       TRIM(empm.first_name) AS Eor_employee_first_name,
                       TRIM(empm.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(empm.ssn) AS Eor_employee_ssn,
                       TRIM(loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(clemp.am_employee_num) AS Am_employee_num,
                       clemp.is_corp_ind AS Pay_card_is_corp,
                       ig.eor_id,
                       TRIM(eor.corp_code) AS Eor_corp_code,
                       TRIM(eor.corp_name) AS Eor_corp_name,
                       ig.office_id,
                       ig.office_id,
                       TRIM(ofc.process_center_name) AS Office_process_center_name,
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(ofc.addr_city) AS Office_addr_city,
                       TRIM(ofc.addr_state) AS Office_addr_state,
                       TRIM(ofc.addr_zip) AS Office_addr_zip,
                       TRIM(ofc.addr_country) AS Office_addr_country,
                       TRIM(ofc.phone) AS Office_phone,
                       ig.client_id AS Idclient,
                       TRIM(cl.client_name),
                       COALESCE(proj.cost_group_id, cl.cost_group_id) AS Idcost_group,
                       ig.project_id AS Idproject,
                       TRIM(proj.proj_name),
                       TRIM(proj.job_number),
                       prodjobnum.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(prodjobnum.prod_job_num) AS Client_prod_job_num,
                       TRIM(prodjobnum.description) AS Client_prod_job_description,
                       signt.signatory_id,
                       TRIM(signt.signatory_number),
                       TRIM(signt.signatory_name),
                       pt.is_fringeable,
                       ig.is_checks_printed,
                       ig.is_sent_to_accounting,
                       ig.finalized_date
            FROM       [CapsPay].Tc_Timecard_Header tch
            INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id
                                             AND tch.is_deleted = 0
                                             AND pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND ig.is_deleted = 0
            INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id
                                                          AND Tcg.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id
            INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
            LEFT JOIN  [CapsPay].Ax_Union_Local unlocal ON unlocal.union_local_id = Tcg.union_local_id
            LEFT JOIN  [CapsPay].Hg_Contract cont ON cont.contract_id = Tcg.contract_id
            LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = Tcg.schedule_occupation_id
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num prodjobnum ON prodjobnum.client_prod_job_num_id = iif(isnull(Tcg.client_prod_job_num_id, 0) <> 0, Tcg.client_prod_job_num_id,
                                                                                                           iif(isnull(pb.client_prod_job_num_id, 0) <> 0,
            pb.client_prod_job_num_id, iif(isnull(
                                                                                                           proj.client_prod_job_num_id, 0) <> 0, proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signt ON signt.signatory_number = proj.signatory_number
                                                 AND signt.eor_id = ig.eor_id
                                                 AND signt.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee projemp ON projemp.project_employee_id = Tcg.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee clemp ON clemp.employee_id = projemp.employee_id
            WHERE      Tcg.timecard_day_id IS NULL
                       AND (eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (inv.invoice_id >= @P_Invoice_Id_From
                                 AND inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (pb.batch_id >= @P_Batch_Id_From
                                 AND pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (ig.pay_date >= @P_Invoice_Date_From
                                 AND ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (ig.office_id >= @P_Office_Id_From
                                 AND ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND ofc.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cl.client_id IN (SELECT *
                                                         FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                           FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tcg.union_local_id >= @P_Union_Local_Id_From
                                 AND Tcg.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (unlocal.union_id >= @P_Union_Id_From
                                 AND unlocal.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tcg.contract_id >= @P_Contract_Id_From
                                 AND Tcg.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (cont.contract_name >= @P_Contract_Name_From
                                 AND cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (ps.pay_date >= @P_Check_Date_From
                                 AND ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (Tcg.work_start_date >= @P_Work_Start_Date_From
                                 AND Tcg.work_start_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Tcg.work_state >= @P_Work_State_From
                                 AND Tcg.work_state <= @P_Work_State_To))
                       AND (ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     NULL AS Pay_card_gross_id,
                       Tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       Pb.batch_id,
                       Inv.invoice_id,
                       TRIM(Pb.batch_type),
                       Inv.invoice_num,
                       Ig.pay_date AS Invoice_date,
                       Ig.invoice_group_id,
                       Tch.timecard_header_id,
                       NULL Timecard_day_id,
                       Ps.pay_sheet_id,
                       Ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(Tce.tk1_val),
                       TRIM(Tce.tk2_val),
                       TRIM(Tce.tk3_val),
                       TRIM(Tce.tk4_val),
                       TRIM(Tce.tk5_val),
                       TRIM(Tce.tk6_val),
                       TRIM(Tce.tk7_val),
                       TRIM(Tce.tk8_val),
                       TRIM(Tce.tk9_val),
                       TRIM(Tce.tk10_val),
                       100 AS Multiplier,
                       Tce.expense_rate AS Calc_rate,
                       0 AS Hourly_scale_rate,
                       Tce.expense_quantity AS Pay_units,
                       Tce.expense_amount AS Pay_amount,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            Tce.expense_quantity
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            Tce.expense_amount
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       iif(Tce.is_fringeable = 1, iif(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,
                       Ig.pay_date AS Invoice_group_pay_date,
                       Tce.expense_date AS Work_start_date,
                       Tce.expense_date AS Work_end_date,
                       TRIM(Loc.loc_state) AS Work_state,
                       Occ.schedule_occupation_id,
                       TRIM(Sched_occ.occ_code),
                       TRIM(Sched_occ.description) AS Occ_description,
                       Tce.pay_type_id,
                       TRIM(Pt.pay_type),
                       TRIM(Pt.description) AS Pay_type_description,
                       Pt.scale AS Pay_type_scale,
                       Pt.is_taxable AS Pay_type_is_taxable,
                       Pt.is_fringeable AS Pay_type_is_fringeable,
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       Pt.is_vacation AS Pay_type_is_vacation,
                       Pt.is_holiday AS Pay_type_is_holiday,
                       Pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       Tch.union_local_id,
                       Un.union_id,
                       TRIM(Un.description) AS Union_description,
                       Tch.contract_id,
                       TRIM(Cont.contract_name),
                       TRIM(Cont.description) AS Contract_description,
                       Cont.contract_type_id,
                       Tch.project_employee_id,
                       Tch.eor_employee_id,
                       TRIM(Emp_m.last_name) AS Eor_employee_last_name,
                       TRIM(Emp_m.first_name) AS Eor_employee_first_name,
                       TRIM(Emp_m.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(Emp_m.ssn) AS Eor_employee_ssn,
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,
                       Eor_loc.fed_id AS Eor_loan_out_corp_fed_id,
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,
                       -- pc_pay_card.is_corp AS pay_card_is_corp,
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,
                       Ig.eor_id,
                       TRIM(Eor.corp_code) AS Eor_corp_code,
                       TRIM(Eor.corp_name) AS Eor_corp_name,
                       Ig.office_id,
                       Ig.office_id,
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(Ofc.addr_city) AS Office_addr_city,
                       TRIM(Ofc.addr_state) AS Office_addr_state,
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,
                       TRIM(Ofc.addr_country) AS Office_addr_country,
                       TRIM(Ofc.phone) AS Office_phone,
                       Ig.client_id AS Idclient,
                       TRIM(Cl.client_name),
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,
                       Ig.project_id AS Idproject,
                       TRIM(Proj.proj_name),
                       TRIM(Proj.job_number),
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(Cpjn.description) AS Client_prod_job_description,
                       Signatory.signatory_id,
                       TRIM(Signatory.signatory_number),
                       TRIM(Signatory.signatory_name),
                       Pt.is_fringeable,
                       Ig.is_checks_printed,
                       Ig.is_sent_to_accounting,
                       Ig.finalized_date
            FROM       [CapsPay].Tc_Timecard_Header tch
            INNER JOIN [CapsPay].Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                AND Pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON Pb.project_id = Proj.project_id
                                                    AND Proj.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cl ON Proj.client_id = Cl.client_id
                                                 AND Cl.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                   AND Inv.is_deleted = 0
                                                   AND Inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                        AND Ig.is_deleted = 0
            INNER JOIN [Capspay].Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                   AND Tce.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tce.pay_type_id = Pt.pay_type_id
                                                   AND Pt.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                               AND Eor.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                      AND Un.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = Tch.contract_id
                                                     AND Cont.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(Ig.invoice_office_id, Pb.invoice_office_id)
            LEFT JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                    AND Occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                     AND Sched_occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(Tce.client_prod_job_num_id, 0) <> 0, Tce.client_prod_job_num_id, iif(
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
                                                                Proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number
                                                           AND Signatory.eor_id = Ig.eor_id
                                                           AND Signatory.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = isnull(Tce.location_id, Tch.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      Tch.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (Ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND Ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (Pb.batch_id >= @P_Batch_Id_From
                                 AND Pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (Ig.pay_date >= @P_Invoice_Date_From
                                 AND Ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (Ig.office_id >= @P_Office_Id_From
                                 AND Ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (Ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND Ofc.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cl.client_id IN (SELECT *
                                                  FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tch.union_local_id >= @P_Union_Local_Id_From
                                 AND Tch.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (Un.union_id >= @P_Union_Id_From
                                 AND Un.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tch.contract_id >= @P_Contract_Id_From
                                 AND Tch.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (Ps.pay_date >= @P_Check_Date_From
                                 AND Ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (Tce.expense_date >= @P_Work_Start_Date_From
                                 AND Tce.expense_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Loc.loc_state >= @P_Work_State_From
                                 AND Loc.loc_state <= @P_Work_State_To))
                       AND (Ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     NULL AS Pay_card_gross_id,
                       Tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       Pb.batch_id,
                       Inv.invoice_id,
                       TRIM(Pb.batch_type),
                       Inv.invoice_num,
                       Ig.pay_date AS Invoice_date,
                       Ig.invoice_group_id,
                       Tch.timecard_header_id,
                       NULL Timecard_day_id,
                       Ps.pay_sheet_id,
                       Ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(tco.tk1_val),
                       TRIM(tco.tk2_val),
                       TRIM(tco.tk3_val),
                       TRIM(tco.tk4_val),
                       TRIM(tco.tk5_val),
                       TRIM(tco.tk6_val),
                       TRIM(tco.tk7_val),
                       TRIM(tco.tk8_val),
                       TRIM(tco.tk9_val),
                       TRIM(tco.tk10_val),
                       100 AS Multiplier,
                       tco.other_pay_rate AS Calc_rate,
                       0 AS Hourly_scale_rate,
                       tco.other_pay_quantity AS Pay_units,
                       tco.other_pay_total_gross AS Pay_amount,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS Pension_hours,
                       Ig.pay_date AS Invoice_group_pay_date,
                       tco.other_pay_date AS Work_start_date,
                       tco.other_pay_date AS Work_end_date,
                       TRIM(Loc.loc_state) AS Work_state,
                       Occ.schedule_occupation_id,
                       TRIM(Sched_occ.occ_code),
                       TRIM(Sched_occ.description) AS Occ_description,
                       tco.pay_type_id,
                       TRIM(Pt.pay_type),
                       TRIM(Pt.description) AS Pay_type_description,
                       Pt.scale AS Pay_type_scale,
                       Pt.is_taxable AS Pay_type_is_taxable,
                       Pt.is_fringeable AS Pay_type_is_fringeable,
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       Pt.is_vacation AS Pay_type_is_vacation,
                       Pt.is_holiday AS Pay_type_is_holiday,
                       Pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       Tch.union_local_id,
                       Un.union_id,
                       TRIM(Un.description) AS Union_description,
                       Tch.contract_id,
                       TRIM(Cont.contract_name),
                       TRIM(Cont.description) AS Contract_description,
                       Cont.contract_type_id,
                       Tch.project_employee_id,
                       Tch.eor_employee_id,
                       TRIM(Emp_m.last_name) AS Eor_employee_last_name,
                       TRIM(Emp_m.first_name) AS Eor_employee_first_name,
                       TRIM(Emp_m.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(Emp_m.ssn) AS Eor_employee_ssn,
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(Eor_loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,
                       Ig.eor_id,
                       TRIM(Eor.corp_code) AS Eor_corp_code,
                       TRIM(Eor.corp_name) AS Eor_corp_name,
                       Ig.office_id,
                       Ig.office_id,
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(Ofc.addr_city) AS Office_addr_city,
                       TRIM(Ofc.addr_state) AS Office_addr_state,
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,
                       TRIM(Ofc.addr_country) AS Office_addr_country,
                       TRIM(Ofc.phone) AS Office_phone,
                       Ig.client_id AS Idclient,
                       TRIM(Cl.client_name),
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,
                       Ig.project_id AS Idproject,
                       TRIM(Proj.proj_name),
                       TRIM(Proj.job_number),
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(Cpjn.description) AS Client_prod_job_description,
                       Signatory.signatory_id,
                       TRIM(Signatory.signatory_number),
                       TRIM(Signatory.signatory_name),
                       Pt.is_fringeable,
                       Ig.is_checks_printed,
                       Ig.is_sent_to_accounting,
                       Ig.finalized_date
            FROM       [CapsPay].Tc_Timecard_Header tch
            INNER JOIN [CapsPay].Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                AND Pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON Pb.project_id = Proj.project_id
                                                    AND Proj.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cl ON Proj.client_id = Cl.client_id
                                                 AND Cl.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                   AND Inv.is_deleted = 0
                                                   AND Inv.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                        AND Ig.is_deleted = 0
            INNER JOIN [Capspay].Tc_Other_Pay tco ON tco.timecard_header_id = Tch.timecard_header_id
                                                     AND tco.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tco.pay_type_id = Pt.pay_type_id
                                                   AND Pt.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                               AND Eor.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                      AND Un.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = Tch.contract_id
                                                     AND Cont.is_deleted = 0
            LEFT JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(Ig.invoice_office_id, Pb.invoice_office_id)
            LEFT JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                    AND Occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                     AND Sched_occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(tch.client_prod_job_num_id, 0) <> 0, tch.client_prod_job_num_id, iif(
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
                                                                Proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number
                                                           AND Signatory.eor_id = Ig.eor_id
                                                           AND Signatory.is_deleted = 0
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id
            LEFT JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
            LEFT JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = Tch.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      Tch.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (Ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND Ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (Pb.batch_id >= @P_Batch_Id_From
                                 AND Pb.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (Ig.pay_date >= @P_Invoice_Date_From
                                 AND Ig.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (Ig.office_id >= @P_Office_Id_From
                                 AND Ig.office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (Ofc.process_center_name >= @P_Process_Center_Name_From
                                 AND Ofc.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cl.client_id IN (SELECT *
                                                  FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (Tch.union_local_id >= @P_Union_Local_Id_From
                                 AND Tch.union_local_id <= @P_Union_Local_Id_To))
                       AND (@P_Union_Id_From IS NULL
                             OR (Un.union_id >= @P_Union_Id_From
                                 AND Un.union_id <= @P_Union_Id_To))
                       AND (@P_Contract_Id_From IS NULL
                             OR (Tch.contract_id >= @P_Contract_Id_From
                                 AND Tch.contract_id <= @P_Contract_Id_To))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (Ps.pay_date >= @P_Check_Date_From
                                 AND Ps.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (tco.other_pay_date >= @P_Work_Start_Date_From
                                 AND tco.other_pay_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (Loc.loc_state >= @P_Work_State_From
                                 AND Loc.loc_state <= @P_Work_State_To))
                       AND (Ig.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
			END
          ELSE
		  BEGIN
			insert into #stt_earnings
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
            SELECT     tcg.timecard_gross_id AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       isnull(tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                       pb.batch_id,
                       inv.invoice_id,
                       TRIM(pb.batch_type),
                       inv.invoice_num,
                       invg.pay_date AS Invoice_date,
                       invg.invoice_group_id,
                       tch.timecard_header_id,
                       tcg.timecard_day_id,
                       ps.pay_sheet_id,
                       ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(tcg.tk1_val),
                       TRIM(tcg.tk2_val),
                       TRIM(tcg.tk3_val),
                       TRIM(tcg.tk4_val),
                       TRIM(tcg.tk5_val),
                       TRIM(tcg.tk6_val),
                       TRIM(tcg.tk7_val),
                       TRIM(tcg.tk8_val),
                       TRIM(tcg.tk9_val),
                       TRIM(tcg.tk10_val),
                       tcg.g_mult AS Multiplier,
                       tcg.g_calc_pay_rate AS Calc_rate,
                       tcg.hourly_scale_rate,
                       tcg.g_hours AS Pay_units,
                       tcg.g_gross AS Pay_amount,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       tcg.g_pension_hours AS Pension_hours,
                       invg.pay_date AS Invoice_group_pay_date,
                       tcg.work_start_date,
                       tcg.work_end_date,
                       TRIM(tcg.work_state),
                       tcg.schedule_occupation_id,
                       TRIM(schOcc.occ_code),
                       TRIM(schOcc.description) AS Occ_description,
                       tcg.pay_type_id,
                       TRIM(pt.pay_type),
                       TRIM(pt.description) AS Pay_type_description,
                       pt.scale AS Pay_type_scale,
                       pt.is_taxable AS Pay_type_is_taxable,
                       pt.is_fringeable AS Pay_type_is_fringeable,
                       pt.is_regular_pay AS Pay_type_is_regular_pay,
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       pt.is_vacation AS Pay_type_is_vacation,
                       pt.is_holiday AS Pay_type_is_holiday,
                       pt.is_expense AS Pay_type_is_expense,
                       pt.is_other_pay AS pay_type_is_session,
                       tcg.union_local_id,
                       unLoc.union_id,
                       TRIM(unLoc.description) AS Union_description,
                       tcg.contract_id,
                       TRIM(con.contract_name),
                       TRIM(con.description) AS Contract_description,
                       con.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(emp_mstr.last_name) AS Eor_employee_last_name,
                       TRIM(emp_mstr.first_name) AS Eor_employee_first_name,
                       TRIM(emp_mstr.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(emp_mstr.ssn) AS Eor_employee_ssn,
                       TRIM(empCorp.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(empCorp.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(clEmp.am_employee_num) AS Am_employee_num,
                       clEmp.is_corp_ind AS Pay_card_is_corp,
                       invg.eor_id,
                       TRIM(eor.corp_code) AS Eor_corp_code,
                       TRIM(eor.corp_name) AS Eor_corp_name,
                       invg.office_id,
                       invg.office_id,
                       TRIM(ofc.process_center_name) AS Office_process_center_name,
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(ofc.addr_city) AS Office_addr_city,
                       TRIM(ofc.addr_state) AS Office_addr_state,
                       TRIM(ofc.addr_zip) AS Office_addr_zip,
                       TRIM(ofc.addr_country) AS Office_addr_country,
                       TRIM(ofc.phone) AS Office_phone,
                       invg.client_id AS Idclient,
                       TRIM(cc.client_name),
                       COALESCE(cp.cost_group_id, cc.cost_group_id) AS Idcost_group,
                       invg.project_id AS Idproject,
                       TRIM(cp.proj_name),
                       TRIM(cp.job_number),
                       cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(cpjn.description) AS Client_prod_job_description,
                       signtry.signatory_id,
                       TRIM(signtry.signatory_number),
                       TRIM(signtry.signatory_name),
                       pt.is_fringeable,
                       invg.is_checks_printed,
                       invg.is_sent_to_accounting,
                       invg.finalized_date
            FROM       [CapsPay].Pr_Invoice_Group invg
			INNER JOIN CapsPay.Pr_Invoice inv on invg.Invoice_group_id = inv.Invoice_Group_Id and inv.is_deleted=0
			INNER JOIN CapsPay.Pa_Batch pb on pb.invoice_id = inv.Invoice_id and pb.is_deleted=0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch on tch.Batch_Id=pb.batch_id and tch.Is_Deleted=0
            --INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id
            --                                    AND tch.is_deleted = 0
            --                                    AND pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project cp ON pb.project_id = cp.project_id
            INNER JOIN [CapsPay].Cl_Client cc ON cp.client_id = cc.client_id
            --INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
            --                                       AND inv.is_deleted = 0
            --INNER JOIN [CapsPay].Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
            --                                              AND invg.is_deleted = 0
            INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcd.timecard_header_id = tch.timecard_header_id
                                                        AND Tcd.is_deleted = 0
            INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.timecard_day_id = Tcd.timecard_day_id
                                                          AND tcg.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
            INNER JOIN [CapsPay].Aa_Eor eor ON invg.eor_id = eor.eor_id
            INNER JOIN  [CapsPay].Ax_Union_Local unLoc ON unLoc.union_local_id = tcg.union_local_id
            INNER JOIN  [CapsPay].Hg_Contract con ON con.contract_id = tcg.contract_id
            INNER JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(invg.invoice_office_id, pb.invoice_office_id)
            INNER JOIN  [CapsPay].Hg_Schedule_Occupation schOcc ON schOcc.schedule_occupation_id = tcg.schedule_occupation_id
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = iif(isnull(tcg.client_prod_job_num_id, 0) <> 0, tcg.client_prod_job_num_id, iif(
                                                                                              isnull(pb.client_prod_job_num_id, 0) <> 0, pb.client_prod_job_num_id,
                                                                iif(isnull(cp.client_prod_job_num_id, 0) <> 0,
                                                                cp.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signtry ON signtry.signatory_number = cp.signatory_number
                                                         AND signtry.eor_id = invg.eor_id
                                                         AND signtry.is_deleted = 0
            INNER JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            INNER JOIN  [CapsPay].Eo_Eor_Employee_Master emp_mstr ON emp.eor_employee_master_id = emp_mstr.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp empCorp ON empCorp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
            INNER JOIN  [CapsPay].Em_Project_Employee prjEmp ON prjEmp.project_employee_id = tcg.project_employee_id
            INNER JOIN  [CapsPay].Em_Employee clEmp ON clEmp.employee_id = prjEmp.employee_id
            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            WHERE      tch.is_deleted = 0
                       AND eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL OR invg.invoice_group_id = @P_Invoice_Group_Id_From)                      
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     tcg.timecard_gross_id AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       pb.batch_id,
                       inv.invoice_id,
                       pb.batch_type,
                       inv.invoice_num,
                       invg.pay_date AS Invoice_date,
                       invg.invoice_group_id,
                       tch.timecard_header_id,
                       tcg.timecard_day_id,
                       ps.pay_sheet_id,
                       ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(tcg.tk1_val),
                       TRIM(tcg.tk2_val),
                       TRIM(tcg.tk3_val),
                       TRIM(tcg.tk4_val),
                       TRIM(tcg.tk5_val),
                       TRIM(tcg.tk6_val),
                       TRIM(tcg.tk7_val),
                       TRIM(tcg.tk8_val),
                       TRIM(tcg.tk9_val),
                       TRIM(tcg.tk10_val),
                       tcg.g_mult AS Multiplier,
                       tcg.g_calc_pay_rate AS Calc_rate,
                       tcg.hourly_scale_rate,
                       tcg.g_hours AS Pay_units,
                       tcg.g_gross AS Pay_amount,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN pt.is_regular_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN pt.is_overtime_pay = 1
                               AND isnull(pt.is_vacation, 0) <> 1
                               AND isnull(pt.is_holiday, 0) <> 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN pt.is_vacation = 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            g_hours
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN pt.is_holiday = 1 THEN
                            tcg.g_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       tcg.g_pension_hours AS Pension_hours,
                       invg.pay_date AS Invoice_group_pay_date,
                       tcg.work_start_date,
                       tcg.work_end_date,
                       TRIM(tcg.work_state),
                       tcg.schedule_occupation_id,
                       TRIM(schOcc.occ_code),
                       TRIM(schOcc.description) AS Occ_description,
                       tcg.pay_type_id,
                       TRIM(pt.pay_type),
                       TRIM(pt.description) AS Pay_type_description,
                       pt.scale AS Pay_type_scale,
                       pt.is_taxable AS Pay_type_is_taxable,
                       pt.is_fringeable AS Pay_type_is_fringeable,
                       pt.is_regular_pay AS Pay_type_is_regular_pay,
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       pt.is_vacation AS Pay_type_is_vacation,
                       pt.is_holiday AS Pay_type_is_holiday,
                       pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       tcg.union_local_id,
                       unLoc.union_id,
                       TRIM(unLoc.description) AS Union_description,
                       tcg.contract_id,
                       TRIM(con.contract_name),
                       TRIM(con.description) AS Contract_description,
                       con.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(emp_mstr.last_name) AS Eor_employee_last_name,
                       TRIM(emp_mstr.first_name) AS Eor_employee_first_name,
                       TRIM(emp_mstr.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(emp_mstr.ssn) AS Eor_employee_ssn,
                       TRIM(empCorp.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(empCorp.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(clEmp.am_employee_num) AS Am_employee_num,
                       clEmp.is_corp_ind AS Pay_card_is_corp,
                       invg.eor_id,
                       TRIM(eor.corp_code) AS Eor_corp_code,
                       TRIM(eor.corp_name) AS Eor_corp_name,
                       invg.office_id,
                       invg.office_id,
                       TRIM(ofc.process_center_name) AS Office_process_center_name,
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(ofc.addr_city) AS Office_addr_city,
                       TRIM(ofc.addr_state) AS Office_addr_state,
                       TRIM(ofc.addr_zip) AS Office_addr_zip,
                       TRIM(ofc.addr_country) AS Office_addr_country,
                       TRIM(ofc.phone) AS Office_phone,
                       invg.client_id AS Idclient,
                       TRIM(cc.client_name),
                       COALESCE(cp.cost_group_id, cc.cost_group_id) AS Idcost_group,
                       invg.project_id AS Idproject,
                       TRIM(cp.proj_name),
                       TRIM(cp.job_number),
                       cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(cpjn.description) AS Client_prod_job_description,
                       signtry.signatory_id,
                       TRIM(signtry.signatory_number),
                       TRIM(signtry.signatory_name),
                       pt.is_fringeable,
                       invg.is_checks_printed,
                       invg.is_sent_to_accounting,
                       invg.finalized_date
            FROM       [CapsPay].Pr_Invoice_Group invg
			INNER JOIN CapsPay.Pr_Invoice inv on invg.Invoice_group_id = inv.Invoice_Group_Id and inv.is_deleted=0
			INNER JOIN CapsPay.Pa_Batch pb on pb.invoice_id = inv.Invoice_id and pb.is_deleted=0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch on tch.Batch_Id=pb.batch_id and tch.Is_Deleted=0
            --INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id
            --                                    AND tch.is_deleted = 0
            --                                    AND pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project cp ON pb.project_id = cp.project_id
            INNER JOIN [CapsPay].Cl_Client cc ON cp.client_id = cc.client_id
            --INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
            --                                       AND inv.is_deleted = 0
            --INNER JOIN [CapsPay].Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
            --                                              AND invg.is_deleted = 0
            INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
            INNER JOIN [CapsPay].Aa_Eor eor ON invg.eor_id = eor.eor_id
            INNER JOIN  [CapsPay].Ax_Union_Local unLoc ON unLoc.union_local_id = tcg.union_local_id
            INNER JOIN  [CapsPay].Hg_Contract con ON con.contract_id = tcg.contract_id
            INNER JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(invg.invoice_office_id, pb.invoice_office_id)
            INNER JOIN  [CapsPay].Hg_Schedule_Occupation schOcc ON schOcc.schedule_occupation_id = tcg.schedule_occupation_id
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = iif(isnull(tcg.client_prod_job_num_id, 0) <> 0, tcg.client_prod_job_num_id, iif(
                                                                                              isnull(pb.client_prod_job_num_id, 0) <> 0, pb.client_prod_job_num_id,
                                                                iif(isnull(cp.client_prod_job_num_id, 0) <> 0,
                                                                cp.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signtry ON signtry.signatory_number = cp.signatory_number
                                                         AND signtry.eor_id = invg.eor_id
                                                         AND signtry.is_deleted = 0
            INNER JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            INNER JOIN  [CapsPay].Eo_Eor_Employee_Master emp_mstr ON emp.eor_employee_master_id = emp_mstr.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp empCorp ON empCorp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
            INNER JOIN  [CapsPay].Em_Project_Employee prjEmp ON prjEmp.project_employee_id = tcg.project_employee_id
            INNER JOIN  [CapsPay].Em_Employee clEmp ON clEmp.employee_id = prjEmp.employee_id
            WHERE      tcg.timecard_day_id IS NULL
                       AND tch.is_deleted = 0
                       AND eor.eor_id = @P_Eor_Id
				   AND (@P_Invoice_Group_Id_From IS NULL OR invg.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       
  --          UNION ALL
			insert into #stt_earnings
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
            SELECT     NULL AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       Pb.batch_id,
                       Inv.invoice_id,
                       TRIM(Pb.batch_type),
                       Inv.invoice_num,
                       invg.pay_date AS Invoice_date,
                       invg.invoice_group_id,
                       tch.timecard_header_id,
                       NULL Timecard_day_id,
                       Ps.pay_sheet_id,
                       Ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(tce.tk1_val),
                       TRIM(tce.tk2_val),
                       TRIM(tce.tk3_val),
                       TRIM(tce.tk4_val),
                       TRIM(tce.tk5_val),
                       TRIM(tce.tk6_val),
                       TRIM(tce.tk7_val),
                       TRIM(tce.tk8_val),
                       TRIM(tce.tk9_val),
                       TRIM(tce.tk10_val),
                       100 AS Multiplier,
                       tce.expense_rate AS Calc_rate,
                       0 AS Hourly_scale_rate,
                       tce.expense_quantity AS Pay_units,
                       tce.expense_amount AS Pay_amount,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tce.expense_quantity
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tce.expense_amount
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tce.expense_quantity
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tce.expense_amount
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tce.expense_quantity
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tce.expense_amount
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tce.expense_quantity
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tce.expense_amount
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS Pension_hours,
                       invg.pay_date AS Invoice_group_pay_date,
                       tce.expense_date AS Work_start_date,
                       tce.expense_date AS Work_end_date,
                       TRIM(loc.loc_state) AS Work_state,
                       Occ.schedule_occupation_id,
                       TRIM(Sched_occ.occ_code),
                       TRIM(Sched_occ.description) AS Occ_description,
                       tce.pay_type_id,
                       TRIM(Pt.pay_type),
                       TRIM(Pt.description) AS Pay_type_description,
                       Pt.scale AS Pay_type_scale,
                       Pt.is_taxable AS Pay_type_is_taxable,
                       Pt.is_fringeable AS Pay_type_is_fringeable,
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       Pt.is_vacation AS Pay_type_is_vacation,
                       Pt.is_holiday AS Pay_type_is_holiday,
                       Pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       tch.union_local_id,
                       Un.union_id,
                       TRIM(Un.description) AS Union_description,
                       tch.contract_id,
                       TRIM(Cont.contract_name),
                       TRIM(Cont.description) AS Contract_description,
                       Cont.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(emp_m.last_name) AS Eor_employee_last_name,
                       TRIM(emp_m.first_name) AS Eor_employee_first_name,
                       TRIM(emp_m.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(emp_m.ssn) AS Eor_employee_ssn,
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(Eor_loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,
                       invg.eor_id,
                       TRIM(Eor.corp_code) AS Eor_corp_code,
                       TRIM(Eor.corp_name) AS Eor_corp_name,
                       invg.office_id,
                       invg.office_id,
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(Ofc.addr_city) AS Office_addr_city,
                       TRIM(Ofc.addr_state) AS Office_addr_state,
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,
                       TRIM(Ofc.addr_country) AS Office_addr_country,
                       TRIM(Ofc.phone) AS Office_phone,
                       invg.client_id AS Idclient,
                       TRIM(Cl.client_name),
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,
                       invg.project_id AS Idproject,
                       TRIM(Proj.proj_name),
                       TRIM(Proj.job_number),
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(Cpjn.description) AS Client_prod_job_description,
                       Signatory.signatory_id,
                       TRIM(Signatory.signatory_number),
                       TRIM(Signatory.signatory_name),
                       Pt.is_fringeable,
                       invg.is_checks_printed,
                       invg.is_sent_to_accounting,
                       invg.finalized_date
            FROM       [CapsPay].Pr_Invoice_Group invg
			INNER JOIN CapsPay.Pr_Invoice inv on invg.Invoice_group_id = inv.Invoice_Group_Id and inv.is_deleted=0
			INNER JOIN CapsPay.Pa_Batch pb on pb.invoice_id = inv.Invoice_id and pb.is_deleted=0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch on tch.Batch_Id=pb.batch_id and tch.Is_Deleted=0
            --INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id
            --                                    AND tch.is_deleted = 0
            --                                    AND pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id
            --INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
            --                                       AND inv.is_deleted = 0
            --INNER JOIN [CapsPay].Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
            --                                              AND invg.is_deleted = 0
            INNER JOIN [Capspay].Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                   AND tce.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tce.pay_type_id = Pt.pay_type_id
                                                   AND Pt.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Eor eor ON invg.eor_id = Eor.eor_id
                                               AND Eor.is_deleted = 0
            INNER JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = tch.union_local_id
                                                      AND Un.is_deleted = 0
            INNER JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = tch.contract_id
                                                     AND Cont.is_deleted = 0
            INNER JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(invg.invoice_office_id, Pb.invoice_office_id)
            INNER JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = tch.occupation_id
                                                    AND Occ.is_deleted = 0
            INNER JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                     AND Sched_occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(tce.client_prod_job_num_id, 0) <> 0, tce.client_prod_job_num_id, iif(
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
                                                                Proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number
                                                           AND Signatory.eor_id = invg.eor_id
                                                           AND Signatory.is_deleted = 0
            INNER JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            INNER JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON emp.eor_employee_master_id = emp_m.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id
            INNER JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = tch.project_employee_id
            INNER JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
            LEFT JOIN  Capspay.Su_Location loc ON loc.location_id = isnull(tce.location_id, tch.location_id)
                                                  AND loc.is_deleted = 0
            WHERE      tch.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL OR invg.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
                       
--            UNION ALL
			insert into #stt_earnings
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
            SELECT     NULL AS Pay_card_gross_id,
                       tch.timecard_header_id AS Pay_card_id,
                       0 AS Is_negative_adjustment,
                       Pb.batch_id,
                       Inv.invoice_id,
                       Pb.batch_type,
                       Inv.invoice_num,
                       invg.pay_date AS Invoice_date,
                       invg.invoice_group_id,
                       tch.timecard_header_id,
                       NULL Timecard_day_id,
                       Ps.pay_sheet_id,
                       Ps.pay_date AS Pay_sheet_pay_date,
                       TRIM(tco.tk1_val),
                       TRIM(tco.tk2_val),
                       TRIM(tco.tk3_val),
                       TRIM(tco.tk4_val),
                       TRIM(tco.tk5_val),
                       TRIM(tco.tk6_val),
                       TRIM(tco.tk7_val),
                       TRIM(tco.tk8_val),
                       TRIM(tco.tk9_val),
                       TRIM(tco.tk10_val),
                       100 AS Multiplier,
                       tco.other_pay_rate AS Calc_rate,
                       0 AS Hourly_scale_rate,
                       tco.other_pay_quantity AS Pay_units,
                       tco.other_pay_total_gross AS Pay_amount,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Regular_hours,
                       (CASE
                          WHEN Pt.is_regular_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Regular_earnings,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Overtime_hours,
                       (CASE
                          WHEN Pt.is_overtime_pay = 1
                               AND isnull(Pt.is_vacation, 0) <> 1
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Overtime_earnings,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Vacation_hours,
                       (CASE
                          WHEN Pt.is_vacation = 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Vacation_earnings,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tco.other_pay_quantity
                          ELSE
                            0
                        END) AS Holiday_hours,
                       (CASE
                          WHEN Pt.is_holiday = 1 THEN
                            tco.other_pay_total_gross
                          ELSE
                            0
                        END) AS Holiday_earnings,
                       iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS Pension_hours,
                       invg.pay_date AS Invoice_group_pay_date,
                       tco.other_pay_date AS Work_start_date,
                       tco.other_pay_date AS Work_end_date,
                       TRIM(loc.loc_state) AS Work_state,
                       Occ.schedule_occupation_id,
                       TRIM(Sched_occ.occ_code),
                       TRIM(Sched_occ.description) AS Occ_description,
                       tco.pay_type_id,
                       TRIM(Pt.pay_type),
                       TRIM(Pt.description) AS Pay_type_description,
                       Pt.scale AS Pay_type_scale,
                       Pt.is_taxable AS Pay_type_is_taxable,
                       Pt.is_fringeable AS Pay_type_is_fringeable,
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,
                       Pt.is_vacation AS Pay_type_is_vacation,
                       Pt.is_holiday AS Pay_type_is_holiday,
                       Pt.is_expense AS Pay_type_is_expense,
                       0 AS Pay_type_is_session,
                       tch.union_local_id,
                       Un.union_id,
                       TRIM(Un.description) AS Union_description,
                       tch.contract_id,
                       TRIM(Cont.contract_name),
                       TRIM(Cont.description) AS Contract_description,
                       Cont.contract_type_id,
                       tch.project_employee_id,
                       tch.eor_employee_id,
                       TRIM(emp_m.last_name) AS Eor_employee_last_name,
                       TRIM(emp_m.first_name) AS Eor_employee_first_name,
                       TRIM(emp_m.middle_initial) AS Eor_employee_middle_initial,
                       TRIM(emp_m.ssn) AS Eor_employee_ssn,
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,
                       TRIM(Eor_loc.fed_id) AS Eor_loan_out_corp_fed_id,
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,
                       invg.eor_id,
                       TRIM(Eor.corp_code) AS Eor_corp_code,
                       TRIM(Eor.corp_name) AS Eor_corp_name,
                       invg.office_id,
                       invg.office_id,
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,
                       TRIM(Ofc.addr_city) AS Office_addr_city,
                       TRIM(Ofc.addr_state) AS Office_addr_state,
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,
                       TRIM(Ofc.addr_country) AS Office_addr_country,
                       TRIM(Ofc.phone) AS Office_phone,
                       invg.client_id AS Idclient,
                       TRIM(Cl.client_name),
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,
                       invg.project_id AS Idproject,
                       TRIM(Proj.proj_name),
                       TRIM(Proj.job_number),
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,
                       TRIM(Cpjn.description) AS Client_prod_job_description,
                       Signatory.signatory_id,
                       TRIM(Signatory.signatory_number),
                       TRIM(Signatory.signatory_name),
                       Pt.is_fringeable,
                       invg.is_checks_printed,
                       invg.is_sent_to_accounting,
                       invg.finalized_date
            FROM       [CapsPay].Pr_Invoice_Group invg
			INNER JOIN CapsPay.Pr_Invoice inv on invg.Invoice_group_id = inv.Invoice_Group_Id and inv.is_deleted=0
			INNER JOIN CapsPay.Pa_Batch pb on pb.invoice_id = inv.Invoice_id and pb.is_deleted=0
			INNER JOIN [CapsPay].Tc_Timecard_Header tch on tch.Batch_Id=pb.batch_id and tch.Is_Deleted=0
            --INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id
            --                                    AND tch.is_deleted = 0
            --                                    AND pb.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN [CapsPay].Cl_Client cl ON cl.client_id = proj.client_id
            --INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
            --                                       AND inv.is_deleted = 0
            --INNER JOIN [CapsPay].Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
            --                                              AND invg.is_deleted = 0
            INNER JOIN [Capspay].Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                     AND tco.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tco.pay_type_id = Pt.pay_type_id
                                                   AND Pt.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Eor eor ON invg.eor_id = Eor.eor_id
                                               AND Eor.is_deleted = 0
            INNER JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = tch.union_local_id
                                                      AND Un.is_deleted = 0
            INNER JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = tch.contract_id
                                                     AND Cont.is_deleted = 0
            INNER JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(invg.invoice_office_id, Pb.invoice_office_id)
            INNER JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = tch.occupation_id
                                                    AND Occ.is_deleted = 0
            INNER JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                     AND Sched_occ.is_deleted = 0
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(tch.client_prod_job_num_id, 0) <> 0, tch.client_prod_job_num_id, iif(
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
                                                                Proj.client_prod_job_num_id, NULL)))
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number
                                                           AND Signatory.eor_id = invg.eor_id
                                                           AND Signatory.is_deleted = 0
            INNER JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
            INNER JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON emp.eor_employee_master_id = emp_m.eor_employee_master_id
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id
            INNER JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = tch.project_employee_id
            INNER JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
            LEFT JOIN  Capspay.Su_Location loc ON loc.location_id = tch.location_id
                                                  AND loc.is_deleted = 0
            WHERE      tch.is_deleted = 0
                       AND eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL OR invg.invoice_group_id = @P_Invoice_Group_Id_From)                       
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From
                                 AND inv.invoice_num <= @P_Invoice_Number_To))
			END                      
      END TRY

      BEGIN CATCH
          SELECT error_number() AS Errornumber,
                 error_severity() AS Errorseverity,
                 error_state() AS Errorstate,
                 error_procedure() AS Errorprocedure,
                 error_line() AS Errorline,
                 error_message() AS Errormessage;
      END CATCH
  END 
