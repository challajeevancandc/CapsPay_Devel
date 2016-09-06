SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

ALTER PROCEDURE [CapsPay].[usp_adjustment_wage_move_timecards] (@P_Original_Pay_Sheet_Id VARCHAR(Max),
                                                                @P_User_Id               INT,
                                                                @P_Batch_Notes           VARCHAR(255),
                                                                @P_Customer_Notes        VARCHAR(255),
                                                                @P_Eor_Employee_Id_To    INT)
AS
    SET Nocount ON;

  BEGIN
      DECLARE @V_Client_Id INT=(SELECT TOP 1 client_id
        FROM   Capspay.Pr_Invoice_Group ig
        JOIN   Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                          AND Ps.is_deleted = 0
        WHERE  Ps.pay_sheet_id = @P_Original_Pay_Sheet_Id)
      DECLARE @V_Project_Id INT = (SELECT DISTINCT
                project_id
         FROM   Capspay.Pa_Batch pb
         JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                  AND tch.is_deleted = 0
         WHERE  tch.pay_sheet_id = @P_Original_Pay_Sheet_Id
                AND pb.is_deleted = 0)
      DECLARE @V_Client_Employee_Id INT
      DECLARE @V_Project_Employee_Id INT
      DECLARE @V_Eor_Employee_Id_From INT=(SELECT eor_employee_id
        FROM   Capspay.Ps_Pay_Sheet
        WHERE  pay_sheet_id = @P_Original_Pay_Sheet_Id)
      DECLARE @V_Tbl_Project_Employee_Id_From TABLE
        (
           project_employee_id INT
        )

      INSERT INTO @V_Tbl_Project_Employee_Id_From
      SELECT DISTINCT
             tch.project_employee_id
      FROM   Capspay.Tc_Timecard_Header tch
      WHERE  tch.pay_sheet_id = @P_Original_Pay_Sheet_Id
      UNION
      SELECT     DISTINCT
                 tcg.project_employee_id
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
      WHERE      tch.pay_sheet_id = @P_Original_Pay_Sheet_Id

      --Loading pay_sheet parameters into table to query further
      DECLARE @Sql NVARCHAR(Max);

      CREATE TABLE #tmp_pay_sheet_id
        (
           pay_sheet_id INT
        )

      SET @Sql='INSERT INTO #tmp_pay_sheet_id Select '
               + REPLACE(@P_Original_Pay_Sheet_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF EXISTS(SELECT 1
                FROM   Capspay.Em_Employee
                WHERE  is_deleted = 0
                       AND client_id = @V_Client_Id
                       AND eor_employee_id = @P_Eor_Employee_Id_To)
         AND NOT EXISTS(SELECT     1
                        FROM       Capspay.Em_Project_Employee proj_emp
                        INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                                 AND Cl_emp.is_deleted = 0
                        WHERE      Proj_emp.is_deleted = 0
                                   AND Cl_emp.client_id = @V_Client_Id
                                   AND Proj_emp.project_id = @V_Project_Id
                                   AND Cl_emp.eor_employee_id = @P_Eor_Employee_Id_To)
        BEGIN
            SET @V_Client_Employee_Id =(SELECT employee_id
                                        FROM   Capspay.Em_Employee
                                        WHERE  eor_employee_id = @P_Eor_Employee_Id_To
                                               AND client_id = @V_Client_Id
                                               AND is_deleted = 0)

            INSERT INTO Capspay.Em_Project_Employee
                        (project_id,
                         employee_id,
                         contract_id,
                         union_contract_id,
                         schedule_id,
                         hire_location_id,
                         wcomp_type_code,
                         is_on_producer_week,
                         is_overtime_exempt,
                         is_restrict_to_8_per_day,
                         is_allow_pay_below_scale,
                         accrual_paid_unworked_hol,
                         card_number,
                         is_active,
                         is_pay_expense_sep_check,
                         is_deleted,
                         update_count,
                         updated_on,
                         updated_by,
                         department_id)
            SELECT     DISTINCT
                       proj_emp.project_id,
                       @V_Client_Employee_Id AS Employee_id,
                       proj_emp.contract_id,
                       proj_emp.union_contract_id,
                       proj_emp.schedule_id,
                       proj_emp.hire_location_id,
                       proj_emp.wcomp_type_code,
                       proj_emp.is_on_producer_week,
                       proj_emp.is_overtime_exempt,
                       proj_emp.is_restrict_to_8_per_day,
                       proj_emp.is_allow_pay_below_scale,
                       proj_emp.accrual_paid_unworked_hol,
                       proj_emp.card_number,
                       proj_emp.is_active,
                       proj_emp.is_pay_expense_sep_check,
                       0 AS Is_deleted,
                       0 AS Update_count,
                       GETDATE() AS Updated_on,
                       @P_User_Id AS Updated_by,
                       proj_emp.department_id
            FROM       Capspay.Em_Project_Employee proj_emp
            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                         AND Tch.is_deleted = 0
            INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
            WHERE      Proj_emp.is_deleted = 0

            SET @V_Project_Employee_Id=(SELECT project_employee_id
                                        FROM   Capspay.Em_Project_Employee proj_emp
                                        WHERE  employee_id = @V_Client_Employee_Id
                                               AND proj_emp.project_id = @V_Project_Id
                                               AND Proj_emp.is_deleted = 0)

            INSERT INTO Capspay.Em_Occupation
                        (project_employee_id,
                         schedule_occupation_id,
                         effective_date,
                         pay_rate,
                         distant_pay_rate,
                         rate_units,
                         hourly_pay_rate,
                         distant_hourly_pay_rate,
                         is_pay_premium_ot,
                         ot_premium_based_on,
                         distant_ot_premium_based_on,
                         hourly_ot_rate,
                         distant_hourly_ot_rate,
                         min_call_hrs,
                         guarantee_hours,
                         distant_guarantee_hours,
                         guarantee_days,
                         distant_guarantee_days,
                         prod_fee,
                         distant_prod_fee,
                         prod_fee_cap,
                         distant_prod_fee_cap,
                         prod_fee_units,
                         tk1_default,
                         tk2_default,
                         tk3_default,
                         tk4_default,
                         tk5_default,
                         tk6_default,
                         tk7_default,
                         tk8_default,
                         tk9_default,
                         tk10_default,
                         distant_tk1_default,
                         distant_tk2_default,
                         distant_tk3_default,
                         distant_tk4_default,
                         distant_tk5_default,
                         distant_tk6_default,
                         distant_tk7_default,
                         distant_tk8_default,
                         distant_tk9_default,
                         distant_tk10_default,
                         is_deleted,
                         update_count,
                         updated_on,
                         updated_by)
            SELECT     DISTINCT
                       @V_Project_Employee_Id AS project_employee_id,
                       occ.schedule_occupation_id,
                       occ.effective_date,
                       occ.pay_rate,
                       occ.distant_pay_rate,
                       occ.rate_units,
                       occ.hourly_pay_rate,
                       occ.distant_hourly_pay_rate,
                       occ.is_pay_premium_ot,
                       occ.ot_premium_based_on,
                       occ.distant_ot_premium_based_on,
                       occ.hourly_ot_rate,
                       occ.distant_hourly_ot_rate,
                       occ.min_call_hrs,
                       occ.guarantee_hours,
                       occ.distant_guarantee_hours,
                       occ.guarantee_days,
                       occ.distant_guarantee_days,
                       occ.prod_fee,
                       occ.distant_prod_fee,
                       occ.prod_fee_cap,
                       occ.distant_prod_fee_cap,
                       occ.prod_fee_units,
                       occ.tk1_default,
                       occ.tk2_default,
                       occ.tk3_default,
                       occ.tk4_default,
                       occ.tk5_default,
                       occ.tk6_default,
                       occ.tk7_default,
                       occ.tk8_default,
                       occ.tk9_default,
                       occ.tk10_default,
                       occ.distant_tk1_default,
                       occ.distant_tk2_default,
                       occ.distant_tk3_default,
                       occ.distant_tk4_default,
                       occ.distant_tk5_default,
                       occ.distant_tk6_default,
                       occ.distant_tk7_default,
                       occ.distant_tk8_default,
                       occ.distant_tk9_default,
                       occ.distant_tk10_default,
                       0 AS Is_deleted,
                       0 AS Update_count,
                       GETDATE() AS Updated_on,
                       @P_User_Id AS Updated_by
            FROM       Capspay.Em_Occupation occ
            INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = occ.project_employee_id
                                                               AND proj_emp.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                         AND Tch.is_deleted = 0
            INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
            WHERE      occ.is_deleted = 0
        END
      ELSE IF NOT EXISTS(SELECT 1
                    FROM   Capspay.Em_Employee
                    WHERE  is_deleted = 0
                           AND client_id = @V_Client_Id
                           AND eor_employee_id = @P_Eor_Employee_Id_To)
         AND NOT EXISTS(SELECT     1
                        FROM       Capspay.Em_Project_Employee proj_emp
                        INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                                 AND Cl_emp.is_deleted = 0
                        WHERE      Proj_emp.is_deleted = 0
                                   AND Cl_emp.client_id = @V_Client_Id
                                   AND Proj_emp.project_id = @V_Project_Id
                                   AND Cl_emp.eor_employee_id = @P_Eor_Employee_Id_To)
        BEGIN
            INSERT INTO Capspay.Em_Employee
                        (client_id,
                         last_name,
                         first_name,
                         ssn,
                         wcomp_type_code,
                         am_employee_num,
                         email,
                         suta_state,
                         is_corp_ind,
                         is_deleted,
                         update_count,
                         updated_on,
                         updated_by,
                         eor_employee_id)
            SELECT     DISTINCT
                       @V_Client_Id,
                       Emp_m.last_name AS Last_name,
                       Emp_m.first_name AS First_name,
                       Emp_m.ssn AS Ssn,
                       'CREW' AS Wcomp_type_code,
                       Emp_m.ssn AS Am_employee_num,
                       Emp_m.email AS Email,
                       NULL AS Suta_state,
                       iif(employee_type_id = 2, 1, 0) AS Is_corp_ind,
                       0 AS Is_deleted,
                       0 AS Update_count,
                       GETDATE() AS Updated_on,
                       @P_User_Id AS Updated_by,
                       @P_Eor_Employee_Id_To AS Eor_employee_id
            FROM       Capspay.Eo_Eor_Employee emp
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                               AND Emp_m.is_deleted = 0
            WHERE      Emp.eor_employee_id = @P_Eor_Employee_Id_To
                       AND Emp.is_deleted = 0

            SET @V_Client_Employee_Id =(SELECT employee_id
                                        FROM   Capspay.Em_Employee
                                        WHERE  eor_employee_id = @P_Eor_Employee_Id_To
                                               AND client_id = @V_Client_Id
                                               AND is_deleted = 0)
            SET @V_Client_Employee_Id =(SELECT employee_id
                                        FROM   Capspay.Em_Employee
                                        WHERE  eor_employee_id = @P_Eor_Employee_Id_To
                                               AND client_id = @V_Client_Id
                                               AND is_deleted = 0)

            INSERT INTO Capspay.Em_Project_Employee
                        (project_id,
                         employee_id,
                         contract_id,
                         union_contract_id,
                         schedule_id,
                         hire_location_id,
                         wcomp_type_code,
                         is_on_producer_week,
                         is_overtime_exempt,
                         is_restrict_to_8_per_day,
                         is_allow_pay_below_scale,
                         accrual_paid_unworked_hol,
                         card_number,
                         is_active,
                         is_pay_expense_sep_check,
                         is_deleted,
                         update_count,
                         updated_on,
                         updated_by,
                         department_id)
            SELECT     DISTINCT
                       proj_emp.project_id,
                       @V_Client_Employee_Id AS Employee_id,
                       proj_emp.contract_id,
                       proj_emp.union_contract_id,
                       proj_emp.schedule_id,
                       proj_emp.hire_location_id,
                       proj_emp.wcomp_type_code,
                       proj_emp.is_on_producer_week,
                       proj_emp.is_overtime_exempt,
                       proj_emp.is_restrict_to_8_per_day,
                       proj_emp.is_allow_pay_below_scale,
                       proj_emp.accrual_paid_unworked_hol,
                       proj_emp.card_number,
                       proj_emp.is_active,
                       proj_emp.is_pay_expense_sep_check,
                       0 AS Is_deleted,
                       0 AS Update_count,
                       GETDATE() AS Updated_on,
                       @P_User_Id AS Updated_by,
                       department_id
            FROM       Capspay.Em_Project_Employee proj_emp
            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                         AND Tch.is_deleted = 0
            INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
            WHERE      Proj_emp.is_deleted = 0

            SET @V_Project_Employee_Id=(SELECT project_employee_id
                                        FROM   Capspay.Em_Project_Employee proj_emp
                                        WHERE  employee_id = @V_Client_Employee_Id
                                               AND proj_emp.project_id = @V_Project_Id
                                               AND Proj_emp.is_deleted = 0)

            INSERT INTO Capspay.Em_Occupation
                        (project_employee_id,
                         schedule_occupation_id,
                         effective_date,
                         pay_rate,
                         distant_pay_rate,
                         rate_units,
                         hourly_pay_rate,
                         distant_hourly_pay_rate,
                         is_pay_premium_ot,
                         ot_premium_based_on,
                         distant_ot_premium_based_on,
                         hourly_ot_rate,
                         distant_hourly_ot_rate,
                         min_call_hrs,
                         guarantee_hours,
                         distant_guarantee_hours,
                         guarantee_days,
                         distant_guarantee_days,
                         prod_fee,
                         distant_prod_fee,
                         prod_fee_cap,
                         distant_prod_fee_cap,
                         prod_fee_units,
                         tk1_default,
                         tk2_default,
                         tk3_default,
                         tk4_default,
                         tk5_default,
                         tk6_default,
                         tk7_default,
                         tk8_default,
                         tk9_default,
                         tk10_default,
                         distant_tk1_default,
                         distant_tk2_default,
                         distant_tk3_default,
                         distant_tk4_default,
                         distant_tk5_default,
                         distant_tk6_default,
                         distant_tk7_default,
                         distant_tk8_default,
                         distant_tk9_default,
                         distant_tk10_default,
                         is_deleted,
                         update_count,
                         updated_on,
                         updated_by)
            SELECT     DISTINCT
                       @V_Project_Employee_Id AS project_employee_id,
                       occ.schedule_occupation_id,
                       occ.effective_date,
                       occ.pay_rate,
                       occ.distant_pay_rate,
                       occ.rate_units,
                       occ.hourly_pay_rate,
                       occ.distant_hourly_pay_rate,
                       occ.is_pay_premium_ot,
                       occ.ot_premium_based_on,
                       occ.distant_ot_premium_based_on,
                       occ.hourly_ot_rate,
                       occ.distant_hourly_ot_rate,
                       occ.min_call_hrs,
                       occ.guarantee_hours,
                       occ.distant_guarantee_hours,
                       occ.guarantee_days,
                       occ.distant_guarantee_days,
                       occ.prod_fee,
                       occ.distant_prod_fee,
                       occ.prod_fee_cap,
                       occ.distant_prod_fee_cap,
                       occ.prod_fee_units,
                       occ.tk1_default,
                       occ.tk2_default,
                       occ.tk3_default,
                       occ.tk4_default,
                       occ.tk5_default,
                       occ.tk6_default,
                       occ.tk7_default,
                       occ.tk8_default,
                       occ.tk9_default,
                       occ.tk10_default,
                       occ.distant_tk1_default,
                       occ.distant_tk2_default,
                       occ.distant_tk3_default,
                       occ.distant_tk4_default,
                       occ.distant_tk5_default,
                       occ.distant_tk6_default,
                       occ.distant_tk7_default,
                       occ.distant_tk8_default,
                       occ.distant_tk9_default,
                       occ.distant_tk10_default,
                       0 AS Is_deleted,
                       0 AS Update_count,
                       GETDATE() AS Updated_on,
                       @P_User_Id AS Updated_by
            FROM       Capspay.Em_Occupation occ
            INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = occ.project_employee_id
                                                               AND proj_emp.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                         AND Tch.is_deleted = 0
            INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
            WHERE      occ.is_deleted = 0
        END

      SET @V_Client_Employee_Id =(SELECT employee_id
                                  FROM   Capspay.Em_Employee
                                  WHERE  eor_employee_id = @P_Eor_Employee_Id_To
                                         AND client_id = @V_Client_Id
                                         AND is_deleted = 0)
      SET @V_Project_Employee_Id=(SELECT project_employee_id
                                  FROM   Capspay.Em_Project_Employee proj_emp
                                  WHERE  employee_id = @V_Client_Employee_Id
                                         AND proj_emp.project_id = @V_Project_Id
                                         AND Proj_emp.is_deleted = 0)

      IF NOT EXISTS(SELECT 1
                    FROM   Capspay.Em_Occupation occ
                    WHERE  occ.is_deleted = 0
                           AND occ.project_employee_id = @V_Project_Employee_Id)
        BEGIN
            INSERT INTO Capspay.Em_Occupation
                        (project_employee_id,
                         schedule_occupation_id,
                         effective_date,
                         pay_rate,
                         distant_pay_rate,
                         rate_units,
                         hourly_pay_rate,
                         distant_hourly_pay_rate,
                         is_pay_premium_ot,
                         ot_premium_based_on,
                         distant_ot_premium_based_on,
                         hourly_ot_rate,
                         distant_hourly_ot_rate,
                         min_call_hrs,
                         guarantee_hours,
                         distant_guarantee_hours,
                         guarantee_days,
                         distant_guarantee_days,
                         prod_fee,
                         distant_prod_fee,
                         prod_fee_cap,
                         distant_prod_fee_cap,
                         prod_fee_units,
                         tk1_default,
                         tk2_default,
                         tk3_default,
                         tk4_default,
                         tk5_default,
                         tk6_default,
                         tk7_default,
                         tk8_default,
                         tk9_default,
                         tk10_default,
                         distant_tk1_default,
                         distant_tk2_default,
                         distant_tk3_default,
                         distant_tk4_default,
                         distant_tk5_default,
                         distant_tk6_default,
                         distant_tk7_default,
                         distant_tk8_default,
                         distant_tk9_default,
                         distant_tk10_default,
                         is_deleted,
                         update_count,
                         updated_on,
                         updated_by)
            SELECT     DISTINCT
                       @V_Project_Employee_Id AS project_employee_id,
                       occ.schedule_occupation_id,
                       occ.effective_date,
                       occ.pay_rate,
                       occ.distant_pay_rate,
                       occ.rate_units,
                       occ.hourly_pay_rate,
                       occ.distant_hourly_pay_rate,
                       occ.is_pay_premium_ot,
                       occ.ot_premium_based_on,
                       occ.distant_ot_premium_based_on,
                       occ.hourly_ot_rate,
                       occ.distant_hourly_ot_rate,
                       occ.min_call_hrs,
                       occ.guarantee_hours,
                       occ.distant_guarantee_hours,
                       occ.guarantee_days,
                       occ.distant_guarantee_days,
                       occ.prod_fee,
                       occ.distant_prod_fee,
                       occ.prod_fee_cap,
                       occ.distant_prod_fee_cap,
                       occ.prod_fee_units,
                       occ.tk1_default,
                       occ.tk2_default,
                       occ.tk3_default,
                       occ.tk4_default,
                       occ.tk5_default,
                       occ.tk6_default,
                       occ.tk7_default,
                       occ.tk8_default,
                       occ.tk9_default,
                       occ.tk10_default,
                       occ.distant_tk1_default,
                       occ.distant_tk2_default,
                       occ.distant_tk3_default,
                       occ.distant_tk4_default,
                       occ.distant_tk5_default,
                       occ.distant_tk6_default,
                       occ.distant_tk7_default,
                       occ.distant_tk8_default,
                       occ.distant_tk9_default,
                       occ.distant_tk10_default,
                       0 AS Is_deleted,
                       0 AS Update_count,
                       GETDATE() AS Updated_on,
                       @P_User_Id AS Updated_by
            FROM       Capspay.Em_Occupation occ
            INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = occ.project_employee_id
                                                               AND proj_emp.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                         AND Tch.is_deleted = 0
            INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
            WHERE      occ.is_deleted = 0
        END

      SELECT     DISTINCT
                 pay_sheet_id,
                 Cl_emp.eor_employee_id,
                 Proj_emp.project_employee_id
      INTO       #tmp_new_eor_project_employee_id
      FROM       Capspay.Em_Project_Employee proj_emp
      INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                               AND Cl_emp.is_deleted = 0
      INNER JOIN #tmp_pay_sheet_id ON 1 = 1
      WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id_To
                 AND Proj_emp.is_deleted = 0
                 AND Cl_emp.client_id = @V_Client_Id
                 AND Proj_emp.project_id = @V_Project_Id

      SELECT     Tch.timecard_header_id,
                 Occ.schedule_occupation_id
      INTO       #tmp_tch_schedule_occupation_id
      FROM       Capspay.Em_Occupation occ
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.occupation_id = Occ.occupation_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
      WHERE      Occ.is_deleted = 0

      --Insert Batch Notes for the void batch
      INSERT INTO Capspay.Su_Text
                  (parent_table,
                   parent_key,
                   updated_on,
                   comment,
                   is_show_on_invoice,
                   is_deleted,
                   update_count,
                   updated_by)
      SELECT 'VABN' AS Parent_table,
             0 AS Parent_key,
             GETDATE() AS Updated_on,
             @P_Batch_Notes AS Comment,
             0 AS Is_show_on_invoice,
             0 AS Is_deleted,
             0 AS Update_count,
             @P_User_Id AS Updated_by

      --Insert Customer Notes for the void batch
      INSERT INTO Capspay.Su_Text
                  (parent_table,
                   parent_key,
                   updated_on,
                   comment,
                   is_show_on_invoice,
                   is_deleted,
                   update_count,
                   updated_by)
      SELECT 'VABN' AS Parent_table,
             0 AS Parent_key,
             GETDATE() AS Updated_on,
             @P_Customer_Notes AS Comment,
             1 AS Is_show_on_invoice,
             0 AS Is_deleted,
             0 AS Update_count,
             @P_User_Id AS Updated_by
      WHERE  @P_Customer_Notes IS NOT NULL

      UPDATE tch
      SET    occupation_id = Occ.occupation_id,
             Update_count = tch.update_count + 1,
             Updated_on = GETDATE(),
             Updated_by = @P_User_Id,
             Project_employee_id = @V_Project_Employee_Id,
             Eor_employee_id = @P_Eor_Employee_Id_To,
             Tch.Temp_Id = tch.timecard_header_id
      FROM   Capspay.Tc_Timecard_Header Tch
             INNER JOIN #tmp_new_eor_project_employee_id ON #tmp_New_Eor_Project_Employee_Id.pay_sheet_id = Tch.pay_sheet_id
             LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcha.is_deleted = 0
             INNER JOIN #tmp_tch_schedule_occupation_id ON #tmp_Tch_Schedule_Occupation_Id.timecard_header_id = Tch.timecard_header_id
             INNER JOIN Capspay.Em_Occupation occ ON Occ.project_employee_id = #tmp_New_Eor_Project_Employee_Id.project_employee_id
                                                     AND Occ.schedule_occupation_id = #tmp_Tch_Schedule_Occupation_Id.schedule_occupation_id
                                                     AND Occ.is_deleted = 0
      WHERE  Tch.is_deleted = 0
             AND isnull(Tcha.is_negative_adjustment, 0) = 0

      UPDATE tcd
      SET    occupation_id = Occ.occupation_id,
             Is_deleted = 0,
             Update_count = tcd.update_count + 1,
             Updated_on = GETDATE(),
             Updated_by = @P_User_Id,
             Tcd.Temp_Id = tcd.timecard_day_id
      FROM   Capspay.Tc_Timecard_Day tcd
             INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                          AND Tch.is_deleted = 0
             INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                              AND Tch_new.is_deleted = 0
             LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcha.is_deleted = 0
             INNER JOIN Capspay.Em_Occupation occ ON Occ.project_employee_id = Tch_new.project_employee_id
                                                     AND Occ.schedule_occupation_id = Tcd.schedule_occupation_id
                                                     AND Occ.is_deleted = 0
      WHERE  Tcd.is_deleted = 0
             AND isnull(Tcha.is_negative_adjustment, 0) = 0

      UPDATE tcg
      SET    schedule_occupation_id = Occ.schedule_occupation_id,
             Is_deleted = 0,
             Update_count = tcg.update_count + 1,
             Updated_on = GETDATE(),
             Updated_by = @P_User_Id,
             Temp_id = Tcg.timecard_gross_id,
             project_employee_id = Tch_new.project_employee_id,
             occupation_id = Occ.occupation_id
      FROM   Capspay.Tc_Timecard_Gross tcg
             INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND Tch.is_deleted = 0
             INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
             LEFT JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                      AND Tcd.is_deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                              AND Tch_new.is_deleted = 0
             LEFT JOIN Capspay.Tc_Timecard_Day tcd_new ON Tcd_new.temp_id = Tcd.timecard_day_id
                                                          AND Tcd_new.is_deleted = 0
             LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcha.is_deleted = 0
             INNER JOIN Capspay.Em_Occupation occ ON Occ.project_employee_id = Tch_new.project_employee_id
                                                     AND Occ.schedule_occupation_id = Tcg.schedule_occupation_id
                                                     AND Occ.is_deleted = 0
      WHERE  Tcg.is_deleted = 0
             AND isnull(Tcha.is_negative_adjustment, 0) = 0

      UPDATE Capspay.Pr_Invoice_Sheet
      SET    eor_employee_id = @P_Eor_Employee_Id_To,
             project_employee_id = @V_Project_Employee_Id,
             update_count = ivs.update_count + 1
      FROM   #tmp_pay_sheet_id
	 INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = #tmp_pay_sheet_id.pay_sheet_id AND ps.Is_Deleted=0
	 INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id=ps.Invoice_Group_Id
	 INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON ivs.Invoice_Id = inv.Invoice_Id AND ivs.Project_Employee_Id=@V_Eor_Employee_Id_From
      WHERE  ivs.is_deleted = 0

      UPDATE ps
      SET    eor_employee_id = @P_Eor_Employee_Id_To,
             Ps.Employee_Type_Id = emp.employee_type_id,
             Ps.Payee = concat(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),
             Ps.State_W4_Effective_Date = emp_w4_fed.effective_date,
             ssn = emp_m.ssn,
             Ps.Eor_Loan_Out_Corp_Id = emp.eor_loan_out_corp_id,
             Ps.Is_Pay_To_Agent = emp.is_pay_to_agent,
             Ps.Agent_Id = emp.agent_id,
             Ps.Pay_Frequency = emp.pay_frequency,
             Ps.Last_Name = emp_m.last_name,
             Ps.First_Name = emp_m.first_name,
             Ps.Middle_Initial = emp_m.middle_initial,
             Ps.Eor_Employee_Address_Res_Id = emp_addr_res.eor_employee_address_id,
             Ps.Eor_Employee_Address_Mail_Id = emp_addr_mail.eor_employee_address_id,
             Ps.Eor_Employee_W4_Fed_Id = emp_w4_fed.eor_employee_w4_fed_id,
             Ps.Update_Count = emp.update_count + 1
      FROM   Capspay.Ps_Pay_Sheet ps
             INNER JOIN #tmp_pay_sheet_id zz ON ps.pay_sheet_id = zz.pay_sheet_id
             INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = @P_Eor_Employee_Id_To
                                                       AND emp.is_deleted = 0
             INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                AND emp_m.is_deleted = 0
             LEFT JOIN Capspay.Eo_Eor_Employee_Address emp_addr_res ON emp_addr_res.eor_employee_id = emp.eor_employee_id
                                                                       AND emp_addr_res.addr_type = 'P'
                                                                       AND emp_addr_res.is_latest = 1
                                                                       AND emp_addr_res.is_deleted = 0
             LEFT JOIN Capspay.Eo_Eor_Employee_Address emp_addr_mail ON emp_addr_mail.eor_employee_id = emp.eor_employee_id
                                                                        AND emp_addr_mail.addr_type = 'M'
                                                                        AND emp_addr_mail.is_latest = 1
                                                                        AND emp_addr_mail.is_mailing_active = 1
                                                                        AND emp_addr_mail.is_deleted = 0
             LEFT JOIN Capspay.Eo_Eor_Employee_W4_Fed emp_w4_fed ON emp_w4_fed.eor_employee_id = emp.eor_employee_id
                                                                    AND emp_w4_fed.is_latest = 1
                                                                    AND emp_w4_fed.is_deleted = 0
      WHERE  ps.is_deleted = 0

      --Updating temp id null for reuse
      UPDATE Capspay.Tc_Timecard_Header
      SET    temp_id = NULL
      FROM   Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_pay_sheet_id ps ON ps.pay_sheet_id = tch.pay_sheet_id

      UPDATE Capspay.Tc_Timecard_Day
      SET    temp_id = NULL
      FROM   Capspay.Tc_Timecard_Day Tcd
             INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                          AND Tch.is_deleted = 0
             INNER JOIN #tmp_pay_sheet_id ps ON ps.pay_sheet_id = tch.pay_sheet_id

      UPDATE Capspay.Tc_Timecard_Gross
      SET    temp_id = NULL
      FROM   Capspay.Tc_Timecard_Gross tcg
             INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND Tch.is_deleted = 0
             INNER JOIN #tmp_pay_sheet_id ps ON ps.pay_sheet_id = tch.pay_sheet_id
  END

Go 
