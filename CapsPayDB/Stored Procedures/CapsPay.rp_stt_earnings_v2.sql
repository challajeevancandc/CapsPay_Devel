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
                                                @P_Client_Id                VARCHAR(MAX),
                                                @P_Project_Id               VARCHAR(MAX),
                                                @P_Union_Local_Id_From      VARCHAR(MAX),
                                                @P_Union_Local_Id_To        VARCHAR(MAX),
                                                @P_Union_Id_From            VARCHAR(MAX),
                                                @P_Union_Id_To              VARCHAR(MAX),
                                                @P_Contract_Id_From         VARCHAR(MAX),
                                                @P_Contract_Id_To           VARCHAR(MAX),
                                                @P_Contract_Name_From       VARCHAR(MAX),
                                                @P_Contract_Name_To         VARCHAR(MAX),
                                                @P_Invoice_Date_From        DATE,
                                                @P_Invoice_Date_To          DATE,
                                                @P_Check_Date_From          DATE,
                                                @P_Check_Date_To            DATE,
                                                @P_Work_Start_Date_From     DATE,
                                                @P_Work_Start_Date_To       DATE,
                                                @P_Work_State_From          VARCHAR(MAX),
                                                @P_Work_State_To            VARCHAR(MAX),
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

          IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NULL
            BEGIN
                IF @P_Work_State_from IS NOT NULL
                  SET @P_Work_State_from = ''''
                                           + REPLACE(@P_Work_State_from, ',', ''',''')
                                           + ''''

                CREATE TABLE #tmp_work_state_id
                  (
                     work_state_id VARCHAR(5)
                  )

                SET @Sql='INSERT INTO #tmp_work_state_id Select '
                         + REPLACE(@P_Work_State_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NULL
            BEGIN
                CREATE TABLE #tmp_union_local_id
                  (
                     union_local_id INT
                  )

                SET @Sql='INSERT INTO #tmp_union_local_id Select '
                         + REPLACE(@P_Union_Id_From, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF OBJECT_ID('tempdb..#tmp_contract_id') IS NULL
            BEGIN
                CREATE TABLE #tmp_contract_id
                  (
                     contract_id INT
                  )

                SET @Sql='INSERT INTO #tmp_contract_id Select '
                         + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF @P_Invoice_Group_Id_To IS NULL
            SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;

          IF @P_Invoice_Number_To IS NULL
            SET @P_Invoice_Number_To = @P_Invoice_Number_From;

          IF @P_Batch_Id_To IS NULL
            SET @P_Batch_Id_To = @P_Batch_Id_From;

          ----------------
          --Gross Amounts
          ----------------
          IF @P_Is_Gtn_Process = 0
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
            SELECT     gross.timecard_gross_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       gross.timecard_day_id AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       gross.tk1_val,
                       gross.tk2_val,
                       gross.tk3_val,
                       gross.tk4_val,
                       gross.tk5_val,
                       gross.tk6_val,
                       gross.tk7_val,
                       gross.tk8_val,
                       gross.tk9_val,
                       gross.tk10_val,
                       gross.g_mult AS multiplier,
                       gross.g_calc_pay_rate AS calc_rate,
                       gross.hourly_scale_rate,
                       gross.g_hours AS pay_units,
                       gross.g_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       gross.work_start_date,
                       gross.work_end_date,
                       gross.work_state,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       gross.pay_type_id AS idpay_type,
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
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       gross.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                          AND gross.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON COALESCE(gross.contract_id, tcHed.contract_id) = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
            IIF(ISNULL(gross.client_prod_job_num_id, 0) <> 0, gross.client_prod_job_num_id,
            IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(
            ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (batch.batch_id >= @P_Batch_Id_From
                                 AND batch.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                 AND inv_grp.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (inv_grp.invoice_office_id >= @P_Office_Id_From
                                 AND inv_grp.invoice_office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (gross.work_start_date >= @P_Work_Start_Date_From
                                 AND gross.work_start_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (gross.work_state IN (SELECT work_state_id
                                                      FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
            UNION ALL
            SELECT     expense.timecard_expense_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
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
                       '100' AS multiplier,
                       expense.expense_rate AS calc_rate,
                       expense.expense_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       Expense.expense_amount AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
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
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       expense.expense_date AS Work_Start_Date,
                       expense.expense_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       expense.pay_type_id AS idpay_type,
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
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                     AND expense.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON IIF(ISNULL(expense.client_prod_job_num_id, 0) <> 0, expense.client_prod_job_num_id,
                                                                 IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(
                                                                 ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (batch.batch_id >= @P_Batch_Id_From
                                 AND batch.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                 AND inv_grp.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (inv_grp.invoice_office_id >= @P_Office_Id_From
                                 AND inv_grp.invoice_office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (tched.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (expense.expense_date >= @P_Work_Start_Date_From
                                 AND expense.expense_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (loc.loc_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
            UNION ALL
            SELECT     other.timecard_other_pay_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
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
                       '100' AS multiplier,
                       other.other_pay_rate AS calc_rate,
                       other.other_pay_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       other.other_pay_total_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       other.other_pay_date AS Work_Start_Date,
                       other.other_pay_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       other.pay_type_id AS idpay_type,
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
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                     AND other.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
            IIF(ISNULL(tched.client_prod_job_num_id, 0) <> 0, tched.client_prod_job_num_id,
            IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(
            ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (batch.batch_id >= @P_Batch_Id_From
                                 AND batch.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                 AND inv_grp.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (inv_grp.invoice_office_id >= @P_Office_Id_From
                                 AND inv_grp.invoice_office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (tched.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (other.Other_Pay_Date >= @P_Work_Start_Date_From
                                 AND other.Other_Pay_Date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (loc.loc_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
          ELSE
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
            SELECT     gross.timecard_gross_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       gross.timecard_day_id AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       gross.tk1_val,
                       gross.tk2_val,
                       gross.tk3_val,
                       gross.tk4_val,
                       gross.tk5_val,
                       gross.tk6_val,
                       gross.tk7_val,
                       gross.tk8_val,
                       gross.tk9_val,
                       gross.tk10_val,
                       gross.g_mult AS multiplier,
                       gross.g_calc_pay_rate AS calc_rate,
                       gross.hourly_scale_rate,
                       gross.g_hours AS pay_units,
                       gross.g_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       gross.work_start_date,
                       gross.work_end_date,
                       gross.work_state,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       gross.pay_type_id AS idpay_type,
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
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       gross.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                          AND gross.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON COALESCE(gross.contract_id, tcHed.contract_id) = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
            IIF(ISNULL(gross.client_prod_job_num_id, 0) <> 0, gross.client_prod_job_num_id,
            IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(
            ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR inv_grp.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
            UNION ALL
            SELECT     expense.timecard_expense_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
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
                       '100' AS multiplier,
                       expense.expense_rate AS calc_rate,
                       expense.expense_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       Expense.expense_amount AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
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
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       expense.expense_date AS Work_Start_Date,
                       expense.expense_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       expense.pay_type_id AS idpay_type,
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
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                     AND expense.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON IIF(ISNULL(expense.client_prod_job_num_id, 0) <> 0, expense.client_prod_job_num_id,
                                                                 IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(
                                                                 ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR inv_grp.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
            UNION ALL
            SELECT     other.timecard_other_pay_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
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
                       '100' AS multiplier,
                       other.other_pay_rate AS calc_rate,
                       other.other_pay_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       other.other_pay_total_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       other.other_pay_date AS Work_Start_Date,
                       other.other_pay_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       other.pay_type_id AS idpay_type,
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
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                     AND other.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
            IIF(ISNULL(tched.client_prod_job_num_id, 0) <> 0, tched.client_prod_job_num_id,
            IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(
            ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR inv_grp.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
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

GO 
