SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_adjustment_wrong_employee_move_timecards] (@P_Cred_Debt_Batch_Id         BIGINT,
                                                                           @P_Original_Pay_Sheet_Id      VARCHAR(MAX),
                                                                           @P_User_Id                    INT,
                                                                           @P_Is_Neg_Only                BIT,
                                                                           @P_Neg_Type                   VARCHAR(10),
                                                                           @P_Adj_Type                   VARCHAR(20),
                                                                           @P_Is_Adj_Billing             BIT,
                                                                           @P_Adj_Eor                    BIT,
                                                                           @P_Use_Orig_Res_Geocode       BIT,
                                                                           @P_Use_Orig_Fed_State_W4      BIT,
                                                                           @P_Refund_Orig_Fees           BIT,
                                                                           @P_Force_Mtf_Refund           BIT,
                                                                           @P_Force_Garnishments_Refund  BIT,
                                                                           @P_Reduce_Fwt_To_Avoid_Recoup BIT,
                                                                           @P_Reduce_Swt_To_Avoid_Recoup BIT,
                                                                           @P_Net_Returned               BIT,
                                                                           @P_Void_Type                  VARCHAR(20),
                                                                           @P_Batch_Notes                VARCHAR(255),
                                                                           @P_Customer_Notes             VARCHAR(255),
                                                                           @P_Eor_Employee_Id_To         INT,
                                                                           @P_Is_Pension_Adjustment      BIT,
																		   @P_Adj_Reason                 VARCHAR(20))
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          IF NOT EXISTS(SELECT 1
                        FROM   Capspay.Pa_Batch
                        WHERE  Pa_Batch.batch_id = @P_Cred_Debt_Batch_Id
                               AND Pa_Batch.batch_type = 'Adjustment')
            RETURN;

          --Loading pay_sheet parameters into table to query further
          DECLARE @Sql NVARCHAR(MAX);

          CREATE TABLE #tmp_pay_sheet_id
            (
               pay_sheet_id INT
            )

          SET @Sql='INSERT INTO #tmp_pay_sheet_id Select '
                   + REPLACE(@P_Original_Pay_Sheet_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          DECLARE @V_Client_Id INT=(SELECT     TOP 1 ig.client_id
            FROM       Capspay.Pr_Invoice_Group ig
            JOIN       Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                  AND Ps.is_deleted = 0
            INNER JOIN #tmp_pay_sheet_id ON #tmp_Pay_Sheet_Id.pay_sheet_id = ps.pay_sheet_id)
          DECLARE @V_Project_Id INT = (SELECT Pa_Batch.project_id
             FROM   Capspay.Pa_Batch
             WHERE  Pa_Batch.batch_id = @P_Cred_Debt_Batch_Id
                    AND Pa_Batch.is_deleted = 0)
          DECLARE @V_Client_Employee_Id INT
          DECLARE @V_Project_Employee_Id TABLE
            (
               project_employee_id INT,
               project_id          INT,
               contract_id         INT,
               union_contract_id   INT,
               schedule_id         INT
            )

          IF EXISTS(SELECT 1
                    FROM   Capspay.Em_Employee
                    WHERE  Em_Employee.is_deleted = 0
                           AND Em_Employee.client_id = @V_Client_Id
                           AND Em_Employee.eor_employee_id = @P_Eor_Employee_Id_To)
             AND EXISTS(SELECT     1
                        FROM       Capspay.Em_Project_Employee proj_emp
                        INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.project_employee_id = proj_emp.project_employee_id
                                                                    AND tcg.is_deleted = 0
                        INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = tcg.timecard_header_id
                                                                     AND Tch.is_deleted = 0
                        INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
                        INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                                 AND cl_emp.is_deleted = 0
                        LEFT JOIN  Capspay.Em_Employee cl_emp_old ON cl_emp_old.client_id = cl_emp.client_id
                                                                     AND cl_emp_old.is_deleted = 0
                                                                     AND cl_emp_old.eor_employee_id = @P_Eor_Employee_Id_To
                                                                     AND cl_emp_old.client_id = @V_Client_Id
                        LEFT JOIN  Capspay.Em_Project_Employee proj_emp_old ON proj_emp_old.employee_id = cl_emp_old.employee_id
                                                                               AND proj_emp_old.is_deleted = 0
                                                                               AND ISNULL(proj_emp_old.project_id, '') = @V_Project_Id
                                                                               AND ISNULL(proj_emp_old.project_id, '') = ISNULL(proj_emp.project_id, '')
                                                                               AND ISNULL(proj_emp_old.contract_id, '') = ISNULL(proj_emp.contract_id, '')
                                                                               AND ISNULL(proj_emp_old.union_contract_id, '') = ISNULL(proj_emp.union_contract_id, '')
                                                                               AND ISNULL(proj_emp_old.schedule_id, '') = ISNULL(proj_emp.schedule_id, '')
                        WHERE      Proj_emp.is_deleted = 0
                                   AND proj_emp_old.project_employee_id IS NULL)
            BEGIN
                SET @V_Client_Employee_Id =(SELECT TOP 1 Em_Employee.employee_id
                                            FROM   Capspay.Em_Employee
                                            WHERE  Em_Employee.eor_employee_id = @P_Eor_Employee_Id_To
                                                   AND Em_Employee.client_id = @V_Client_Id
                                                   AND Em_Employee.is_deleted = 0)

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
                             department_id,
                             source)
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
                           proj_emp.department_id,
                           @P_Adj_Type
                FROM       Capspay.Em_Project_Employee proj_emp
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.project_employee_id = proj_emp.project_employee_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = tcg.timecard_header_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
                INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                         AND cl_emp.is_deleted = 0
                LEFT JOIN  Capspay.Em_Employee cl_emp_old ON cl_emp_old.client_id = cl_emp.client_id
                                                             AND cl_emp_old.is_deleted = 0
                                                             AND cl_emp_old.eor_employee_id = @P_Eor_Employee_Id_To
                                                             AND cl_emp_old.client_id = @V_Client_Id
                LEFT JOIN  Capspay.Em_Project_Employee proj_emp_old ON proj_emp_old.employee_id = cl_emp_old.employee_id
                                                                       AND proj_emp_old.is_deleted = 0
                                                                       AND ISNULL(proj_emp_old.project_id, '') = @V_Project_Id
                                                                       AND ISNULL(proj_emp_old.project_id, '') = ISNULL(proj_emp.project_id, '')
                                                                       AND ISNULL(proj_emp_old.contract_id, '') = ISNULL(proj_emp.contract_id, '')
                                                                       AND ISNULL(proj_emp_old.union_contract_id, '') = ISNULL(proj_emp.union_contract_id, '')
                                                                       AND ISNULL(proj_emp_old.schedule_id, '') = ISNULL(proj_emp.schedule_id, '')
                WHERE      Proj_emp.is_deleted = 0
                           AND proj_emp_old.project_employee_id IS NULL

                INSERT INTO @V_Project_Employee_Id
                SELECT proj_emp.project_employee_id,
                       proj_emp.project_id,
                       proj_emp.contract_id,
                       proj_emp.union_contract_id,
                       proj_emp.schedule_id
                FROM   Capspay.Em_Project_Employee proj_emp
                WHERE  proj_emp.employee_id = @V_Client_Employee_Id
                       AND proj_emp.project_id = @V_Project_Id
                       AND Proj_emp.is_deleted = 0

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
                           vproj_emp.project_employee_id AS project_employee_id,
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
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.project_employee_id = proj_emp.project_employee_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = tcg.timecard_header_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
                INNER JOIN @V_Project_Employee_Id vproj_emp ON vproj_emp.project_id = proj_emp.project_id
                                                               AND vproj_emp.contract_id = proj_emp.contract_id
                                                               AND vproj_emp.union_contract_id = proj_emp.union_contract_id
                                                               AND vproj_emp.schedule_id = proj_emp.schedule_id
                WHERE      occ.is_deleted = 0
            END
          ELSE IF NOT EXISTS(SELECT 1
                        FROM   Capspay.Em_Employee
                        WHERE  Em_Employee.is_deleted = 0
                               AND Em_Employee.client_id = @V_Client_Id
                               AND Em_Employee.eor_employee_id = @P_Eor_Employee_Id_To)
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
                             eor_employee_id,
                             source,
                             client_employee_alternate_id)
                SELECT     DISTINCT
                           @V_Client_Id,
                           Emp_m.last_name AS Last_name,
                           Emp_m.first_name AS First_name,
                           Emp_m.ssn AS Ssn,
                           'CREW' AS Wcomp_type_code,
                           Emp_m.ssn AS Am_employee_num,
                           Emp_m.email AS Email,
                           NULL AS Suta_state,
                           IIF(emp.employee_type_id = 2, 1, 0) AS Is_corp_ind,
                           0 AS Is_deleted,
                           0 AS Update_count,
                           GETDATE() AS Updated_on,
                           @P_User_Id AS Updated_by,
                           @P_Eor_Employee_Id_To AS Eor_employee_id,
                           @P_Adj_Type,
                           eec.client_employee_alternate_id

                FROM       Capspay.Eo_Eor_Employee emp
                INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                   AND Emp_m.is_deleted = 0
                LEFT join capspay.Eo_Eor_Employee_Client eec on eec.eor_employee_id=emp.eor_employee_id
				                                                       and eec.client_id= @V_Client_Id
				                                                       and eec.is_deleted=0                                               
                WHERE      Emp.eor_employee_id = @P_Eor_Employee_Id_To
                           AND Emp.is_deleted = 0

                SET @V_Client_Employee_Id =(SELECT Em_Employee.employee_id
                                            FROM   Capspay.Em_Employee
                                            WHERE  Em_Employee.eor_employee_id = @P_Eor_Employee_Id_To
                                                   AND Em_Employee.client_id = @V_Client_Id
                                                   AND Em_Employee.is_deleted = 0)
                SET @V_Client_Employee_Id =(SELECT Em_Employee.employee_id
                                            FROM   Capspay.Em_Employee
                                            WHERE  Em_Employee.eor_employee_id = @P_Eor_Employee_Id_To
                                                   AND Em_Employee.client_id = @V_Client_Id
                                                   AND Em_Employee.is_deleted = 0)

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
                             department_id,
                             source)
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
                           proj_emp.department_id,
                           @P_Adj_Type
                FROM       Capspay.Em_Project_Employee proj_emp
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.project_employee_id = proj_emp.project_employee_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = tcg.timecard_header_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
                WHERE      Proj_emp.is_deleted = 0

                INSERT INTO @V_Project_Employee_Id
                SELECT proj_emp.project_employee_id,
                       proj_emp.project_id,
                       proj_emp.contract_id,
                       proj_emp.union_contract_id,
                       proj_emp.schedule_id
                FROM   Capspay.Em_Project_Employee proj_emp
                WHERE  proj_emp.employee_id = @V_Client_Employee_Id
                       AND proj_emp.project_id = @V_Project_Id
                       AND Proj_emp.is_deleted = 0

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
                           vproj_emp.project_employee_id AS project_employee_id,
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
                INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.project_employee_id = proj_emp.project_employee_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = tcg.timecard_header_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
                INNER JOIN @V_Project_Employee_Id vproj_emp ON vproj_emp.project_id = proj_emp.project_id
                                                               AND vproj_emp.contract_id = proj_emp.contract_id
                                                               AND vproj_emp.union_contract_id = proj_emp.union_contract_id
                                                               AND vproj_emp.schedule_id = proj_emp.schedule_id
                WHERE      occ.is_deleted = 0
            END

          SET @V_Client_Employee_Id =(SELECT TOP 1 Em_Employee.employee_id
                                      FROM   Capspay.Em_Employee
                                      WHERE  Em_Employee.eor_employee_id = @P_Eor_Employee_Id_To
                                             AND Em_Employee.client_id = @V_Client_Id
                                             AND Em_Employee.is_deleted = 0)

          INSERT INTO @V_Project_Employee_Id
          SELECT proj_emp.project_employee_id,
                 proj_emp.project_id,
                 proj_emp.contract_id,
                 proj_emp.union_contract_id,
                 proj_emp.schedule_id
          FROM   Capspay.Em_Project_Employee proj_emp
          WHERE  proj_emp.employee_id = @V_Client_Employee_Id
                 AND proj_emp.project_id = @V_Project_Id
                 AND Proj_emp.is_deleted = 0

          SELECT     DISTINCT
                     #tmp_Pay_Sheet_Id.pay_sheet_id,
                     Cl_emp.eor_employee_id,
                     Proj_emp.project_employee_id,
                     NULL project_employee_id_old
          INTO       #tmp_new_eor_project_employee_id2
          FROM       Capspay.Em_Project_Employee proj_emp
          INNER JOIN Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                   AND Cl_emp.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON 1 = 1
          WHERE      Cl_emp.eor_employee_id = @P_Eor_Employee_Id_To
                     AND Proj_emp.is_deleted = 0
                     AND Cl_emp.client_id = @V_Client_Id
                     AND Proj_emp.project_id = @V_Project_Id

          SELECT DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 MAX(ps.project_employee_id) AS Project_Employee_Id,
                 tcg.project_employee_id AS project_employee_id_old,
                 tcg.schedule_occupation_id,
                 tcg.occupation_id
          INTO   Capspay.#tmp_New_Eor_Project_Employee_Id
          FROM   Capspay.#tmp_New_Eor_Project_Employee_Id2 ps
          JOIN   Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
          JOIN   CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
          JOIN   Capspay.Em_Project_Employee proj_emp_old ON proj_emp_old.project_employee_id = tcg.project_employee_id
                                                             AND proj_emp_old.is_deleted = 0
          JOIN   Capspay.Em_Project_Employee proj_emp ON proj_emp_old.project_id = proj_emp.project_id
                                                         AND proj_emp_old.is_deleted = 0
                                                         AND ISNULL(proj_emp_old.contract_id, 0) = ISNULL(proj_emp.contract_id, 0)
                                                         AND ISNULL(proj_emp_old.union_contract_id, 0) = ISNULL(proj_emp.union_contract_id, 0)
                                                         AND ISNULL(proj_emp_old.schedule_id, 0) = ISNULL(proj_emp.schedule_id, 0)
          GROUP  BY
            ps.pay_sheet_id,
            ps.eor_employee_id,
            tcg.project_employee_id,
            tcg.schedule_occupation_id,
            tcg.occupation_id

          IF EXISTS(SELECT     1
                    FROM       Capspay.Em_Occupation occ
                    INNER JOIN Capspay.#tmp_New_Eor_Project_Employee_Id ON #tmp_New_Eor_Project_Employee_Id.project_employee_id_old = occ.project_employee_id
                    LEFT JOIN  Capspay.Em_Occupation occ_new ON occ_new.project_employee_id = #tmp_New_Eor_Project_Employee_Id.project_employee_id
                                                                AND occ.schedule_occupation_id = occ_new.schedule_occupation_id
                                                                AND occ_new.rate_units = occ.rate_units
                                                                AND occ_new.is_deleted = 0
                    WHERE      occ.is_deleted = 0
                               AND occ_new.occupation_id IS NULL)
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
                           #tmp_New_Eor_Project_Employee_Id.project_employee_id AS project_employee_id,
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
                INNER JOIN Capspay.#tmp_New_Eor_Project_Employee_Id ON #tmp_New_Eor_Project_Employee_Id.project_employee_id_old = occ.project_employee_id
                LEFT JOIN  Capspay.Em_Occupation occ_new ON occ_new.project_employee_id = #tmp_New_Eor_Project_Employee_Id.project_employee_id
                                                            AND occ.schedule_occupation_id = occ_new.schedule_occupation_id
                                                            AND occ.rate_units = occ_new.rate_units
                                                            AND occ_new.is_deleted = 0
                WHERE      occ.is_deleted = 0
                           AND occ_new.occupation_id IS NULL
            END

          SELECT DISTINCT
                 occupation_id_old,
                 occupation_id_new,
                 schedule_occupation_id,
                 project_employee_id,
                 project_employee_id_old
          INTO   #tmp_tch_occupation_id
          FROM   (SELECT     DISTINCT
                             MAX(occ.occupation_id) Occupation_Id_old,
                             MAX(occ_new.occupation_id) AS Occupation_Id_new,
                             occ_new.schedule_occupation_id,
                             MAX(occ_new.project_employee_id) AS project_employee_id,
                             occ.project_employee_id project_employee_id_Old,
                             occ_new.rate_units
                  FROM       Capspay.Em_Occupation occ
                  INNER JOIN Capspay.#tmp_New_Eor_Project_Employee_Id ON #tmp_New_Eor_Project_Employee_Id.project_employee_id_old = occ.project_employee_id
                  LEFT JOIN  Capspay.Em_Occupation occ_new ON occ_new.project_employee_id = #tmp_New_Eor_Project_Employee_Id.project_employee_id
                                                              AND occ.schedule_occupation_id = occ_new.schedule_occupation_id
                                                              AND occ_new.rate_units = occ.rate_units
                                                              AND occ_new.is_deleted = 0
                  WHERE      occ_new.occupation_id IS NOT NULL
                  GROUP      BY
                   occ_new.schedule_occupation_id,
                   occ.project_employee_id,
                   occ_new.rate_units) AS a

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
                 @P_Cred_Debt_Batch_Id AS Parent_key,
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
                 @P_Cred_Debt_Batch_Id AS Parent_key,
                 GETDATE() AS Updated_on,
                 @P_Customer_Notes AS Comment,
                 1 AS Is_show_on_invoice,
                 0 AS Is_deleted,
                 0 AS Update_count,
                 @P_User_Id AS Updated_by
          WHERE  @P_Customer_Notes IS NOT NULL

          --Positive timecards
          INSERT INTO Capspay.Tc_Timecard_Header
                      (location_id,
                       project_location_id,
                       client_prod_job_num_id,
                       created_by,
                       start_of_week,
                       contract_id,
                       is_no_pension,
                       occupation_id,
                       pay_rate,
                       rate_units,
                       hourly_pay_rate,
                       is_pay_premium_ot,
                       ot_premium_based_on,
                       hourly_ot_rate,
                       prior_period_work_days,
                       is_override_consec_days,
                       guarantee_hours,
                       guarantee_days,
                       min_call_hrs,
                       is_payout_holiday,
                       is_payout_vacation,
                       is_payout_ot_only,
                       is_payout_st_only,
                       total_gross,
                       total_expenses,
                       total_otherpay,
                       estimated_gross,
                       pay_freq,
                       voucher_number,
                       is_new_commercial,
                       hire_location_id,
                       is_allow_partial_work_week,
                       pay_sheet_id,
                       is_deductions_calced,
                       is_fringes_calced,
                       temp_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       batch_id,
                       project_employee_id,
                       eor_employee_id,
                       timecard_header_adjusted_from_id,
                       is_reduce_fwt_to_avoid_recoup,
                       is_reduce_swt_to_avoid_recoup,
                       resident_geocode,
                       work_period_d,
                       work_period_w,
                       work_period_bw,
                       work_period_sm,
                       work_period_m,
                       work_period_q,
                       work_period_sa,
                       work_period_a,
                       check_memo,
                       is_flagged,
                       is_cfwt_exempt,
                       is_sick_time_accrual,
                       union_local_id,
                       timecard_type_id,
                       prev_timecard_type_id,
                       is_calc_error,
					   Rounded_Gross)
          SELECT     DISTINCT
                     tch.location_id,
                     tch.project_location_id,
                     tch.client_prod_job_num_id,
                     @P_User_Id AS created_by,
                     tch.start_of_week,
                     tch.contract_id,
                     tch.is_no_pension,
                     tch_project_employee_id.occupation_id_new,
                     tch.pay_rate,
                     tch.rate_units,
                     tch.hourly_pay_rate,
                     tch.is_pay_premium_ot,
                     tch.ot_premium_based_on,
                     tch.hourly_ot_rate,
                     tch.prior_period_work_days,
                     tch.is_override_consec_days,
                     tch.guarantee_hours,
                     tch.guarantee_days,
                     tch.min_call_hrs,
                     tch.is_payout_holiday,
                     tch.is_payout_vacation,
                     tch.is_payout_ot_only,
                     tch.is_payout_st_only,
                     tch.total_gross,
                     tch.total_expenses,
                     tch.total_otherpay,
                     tch.estimated_gross,
                     tch.pay_freq,
                     tch.voucher_number,
                     tch.is_new_commercial,
                     tch.hire_location_id,
                     tch.is_allow_partial_work_week,
                     NULL AS Pay_sheet_id,
                     tch.is_deductions_calced,
                     tch.is_fringes_calced,
                     Tch.timecard_header_id AS Temp_id,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Created_on,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     @P_Cred_Debt_Batch_Id,
                     tch_project_employee_id.project_employee_id AS Project_employee_id,
                     @P_Eor_Employee_Id_To AS Eor_employee_id,
                     Tch.timecard_header_id AS Timecard_header_adjusted_from_id,
                     @P_Reduce_Fwt_To_Avoid_Recoup AS Is_reduce_fwt_to_avoid_recoup,
                     @P_Reduce_Swt_To_Avoid_Recoup AS Is_reduce_swt_to_avoid_recoup,
                     tch.resident_geocode,
                     tch.work_period_d,
                     tch.work_period_w,
                     tch.work_period_bw,
                     tch.work_period_sm,
                     tch.work_period_m,
                     tch.work_period_q,
                     tch.work_period_sa,
                     tch.work_period_a,
                     tch.check_memo,
                     tch.is_flagged,
                     tch.is_cfwt_exempt,
                     tch.is_sick_time_accrual,
                     tch.union_local_id,
                     tch.timecard_type_id,
                     tch.prev_timecard_type_id,
                     tch.is_calc_error,
					 Tch.Rounded_Gross
          FROM       Capspay.Tc_Timecard_Header Tch
          INNER JOIN Capspay.#tmp_New_Eor_Project_Employee_Id ON #tmp_New_Eor_Project_Employee_Id.pay_sheet_id = Tch.pay_sheet_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          LEFT JOIN  #tmp_tch_occupation_id AS tch_project_employee_id ON tch_project_employee_id.project_employee_id_old = tch.project_employee_id
                                                                          AND tch.occupation_id = tch_project_employee_id.occupation_id_old
          WHERE      Tch.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Timecard_Header_Tk
                      (timecard_header_id,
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
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     tch_tk.tk1_val,
                     tch_tk.tk2_val,
                     tch_tk.tk3_val,
                     tch_tk.tk4_val,
                     tch_tk.tk5_val,
                     tch_tk.tk6_val,
                     tch_tk.tk7_val,
                     tch_tk.tk8_val,
                     tch_tk.tk9_val,
                     tch_tk.tk10_val,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON Tch.timecard_header_id = Tch_tk.timecard_header_id
                                                             AND Tch_tk.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tch.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Timecard_Header_Adjustment
                      (timecard_header_id,
                       is_negative_adjustment,
                       is_adjust_billing,
                       is_adjust_eor,
                       is_void_check,
                       is_net_returned,
                       is_adjust_orig_geocode,
                       is_adjust_orig_fed_state_w4,
                       is_adjust_pending_eor_tax,
                       is_check_reissue,
                       is_force_mtf_refund,
                       is_force_garnishments_refund,
                       adjustment_type,
                       void_type,
                       is_deleted,
                       update_count,
                       created_by,
                       created_on,
                       updated_by,
                       updated_on,
                       is_pension_adjustment,
					   Adjustment_Reason)
          SELECT     DISTINCT
                     Tch.timecard_header_id AS Timecard_header_id,
                     0 AS Is_negative_adjustment,
                     1 AS Is_adjust_billing,
                     1 AS Is_adjust_eor,
                     0 AS Is_void_check,
                     @P_Net_Returned AS Is_net_returned,
                     @P_Use_Orig_Res_Geocode AS Is_adjust_orig_geocode,
                     @P_Use_Orig_Fed_State_W4 AS Is_adjust_orig_fed_state_w4,
                     @P_Adj_Eor AS Is_adjust_pending_eor_tax,
                     0 AS Is_check_reissue,
                     @P_Force_Mtf_Refund AS Is_force_mtf_refund,
                     @P_Force_Garnishments_Refund AS Is_force_garnishments_refund,
                     'WRONG_EMPLOYEE' AS Adjustment_type,
                     @P_Void_Type AS Void_type,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     @P_User_Id AS Created_by,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Updated_by,
                     GETDATE() AS Updated_on,
                     @P_Is_Pension_Adjustment,
					 @P_Adj_Reason
          FROM       Capspay.Tc_Timecard_Header tch
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                           AND tch_old.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = tch_old.pay_sheet_id
          WHERE      tch.batch_id = @P_Cred_Debt_Batch_Id
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                     AND Tch.is_deleted = 0

          INSERT INTO Capspay.Tc_Timecard_Day
                      (timecard_header_id,
                       g_grid_index,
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
                       location_id,
                       project_location_id,
                       client_prod_job_num_id,
                       occupation_id,
                       schedule_occupation_id,
                       g_date,
                       g_day_of_week,
                       g_work_day_num,
                       work_status,
                       pay_rate,
                       hourly_pay_rate,
                       ot_premium_based_on,
                       hourly_ot_rate,
                       g_guarantee_hours,
                       g_is_waive_mp1,
                       g_is_waive_mp2,
                       g_is_apply_grace_period_1,
                       g_is_apply_grace_period_2,
                       g_is_apply_wrap_period,
                       g_is_work,
                       g_is_on_prod,
                       g_is_idle,
                       g_is_holiday,
                       g_is_travel,
                       g_work_zone,
                       travel_to_leave,
                       travel_to_arrive,
                       g_unpaid_travel_hours_to,
                       sag_makeup_ward_to_in,
                       sag_makeup_ward_to_out,
                       g_time_in,
                       g_is_ndb,
                       g_is_half_day,
                       g_time_ndb_in,
                       g_time_ndb_out,
                       g_time_m1_out,
                       g_time_m1_in,
                       g_is_walking_m1,
                       g_time_m2_out,
                       g_time_m2_in,
                       g_is_walking_m2,
                       g_time_set_dismissal,
                       g_time_out,
                       g_travel_hours,
                       g_unpaid_travel_hours_from,
                       sag_makeup_ward_from_in,
                       sag_makeup_ward_from_out,
                       travel_from_leave,
                       travel_from_arrive,
                       sag_wardrobe,
                       sag_stunt_adj,
                       sag_smoke_pay,
                       sag_wet_pay,
                       sag_nude_pay,
                       ot_rule_name,
                       mp_rule_name,
                       cd_rule_name,
                       rv_rule_name,
                       cod_rule_name,
                       rv_hours,
                       rv_hours_override,
                       np_rule_name,
                       g_is_wet,
                       g_is_smoke,
                       g_is_dust,
                       g_is_snow,
                       g_is_wig,
                       g_is_makeup,
                       g_is_additional_spot,
                       g_is_photodouble,
                       g_is_integration,
                       g_is_foreign_use,
                       g_bump,
                       g_allowance,
                       g_other_adjustment,
                       g_stunt_adjustment,
                       is_day_ended_in_gold,
                       g_pension_hours,
                       actual_unpaid_travel_hours,
                       g_is_calc_prod_fee,
                       unworked_paid_hrs,
                       is_wk_tot_include_travel,
                       venue_high_hours,
                       venue_high_maint,
                       venue_construct_hours,
                       venue_construct_maint,
                       venue_rigging_hours,
                       venue_rigging_maint,
                       venue_loading_100,
                       venue_loading_150,
                       venue_loading_200,
                       is_truck_loading_bump,
                       job_100,
                       job_150,
                       job_200,
                       g_punch_time_in,
                       g_punch_time_m1_out,
                       g_punch_time_m1_in,
                       g_punch_time_out,
                       is_venue_meal_paid,
                       venue_base_maint_100,
                       venue_base_maint_150,
                       venue_base_maint_200,
                       worked_1x_hours,
                       worked_all_hours,
                       paid_1x_hours,
                       paid_all_hours,
                       is_hourcard_day,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       sick_or_vacation,
                       sick_or_vacation_hrs,
                       ot_rule_id,
                       meal_penalty_id,
                       hg_consec_day_rule_id,
                       hg_change_of_day_rule_id,
                       hg_rest_violation_rule_id,
                       night_premium_id,
					   g_pension_gross,
					   g_pension_units,
					   is_disallow_inout_times)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     Tcd.g_grid_index,
                     Tcd.tk1_val,
                     Tcd.tk2_val,
                     Tcd.tk3_val,
                     Tcd.tk4_val,
                     Tcd.tk5_val,
                     Tcd.tk6_val,
                     Tcd.tk7_val,
                     Tcd.tk8_val,
                     Tcd.tk9_val,
                     Tcd.tk10_val,
                     Tcd.location_id,
                     Tcd.project_location_id,
                     Tcd.client_prod_job_num_id,
                     Occ.occupation_id_new,
                     Tcd.schedule_occupation_id,
                     Tcd.g_date,
                     Tcd.g_day_of_week,
                     Tcd.g_work_day_num,
                     Tcd.work_status,
                     Tcd.pay_rate,
                     Tcd.hourly_pay_rate,
                     Tcd.ot_premium_based_on,
                     Tcd.hourly_ot_rate,
                     Tcd.g_guarantee_hours,
                     Tcd.g_is_waive_mp1,
                     Tcd.g_is_waive_mp2,
                     Tcd.g_is_apply_grace_period_1,
                     Tcd.g_is_apply_grace_period_2,
                     Tcd.g_is_apply_wrap_period,
                     Tcd.g_is_work,
                     Tcd.g_is_on_prod,
                     Tcd.g_is_idle,
                     Tcd.g_is_holiday,
                     Tcd.g_is_travel,
                     Tcd.g_work_zone,
                     Tcd.travel_to_leave,
                     Tcd.travel_to_arrive,
                     Tcd.g_unpaid_travel_hours_to,
                     Tcd.sag_makeup_ward_to_in,
                     Tcd.sag_makeup_ward_to_out,
                     Tcd.g_time_in,
                     Tcd.g_is_ndb,
                     Tcd.g_is_half_day,
                     Tcd.g_time_ndb_in,
                     Tcd.g_time_ndb_out,
                     Tcd.g_time_m1_out,
                     Tcd.g_time_m1_in,
                     Tcd.g_is_walking_m1,
                     Tcd.g_time_m2_out,
                     Tcd.g_time_m2_in,
                     Tcd.g_is_walking_m2,
                     Tcd.g_time_set_dismissal,
                     Tcd.g_time_out,
                     Tcd.g_travel_hours,
                     Tcd.g_unpaid_travel_hours_from,
                     Tcd.sag_makeup_ward_from_in,
                     Tcd.sag_makeup_ward_from_out,
                     Tcd.travel_from_leave,
                     Tcd.travel_from_arrive,
                     Tcd.sag_wardrobe,
                     Tcd.sag_stunt_adj,
                     Tcd.sag_smoke_pay,
                     Tcd.sag_wet_pay,
                     Tcd.sag_nude_pay,
                     Tcd.ot_rule_name,
                     Tcd.mp_rule_name,
                     Tcd.cd_rule_name,
                     Tcd.rv_rule_name,
                     Tcd.cod_rule_name,
                     Tcd.rv_hours,
                     Tcd.rv_hours_override,
                     Tcd.np_rule_name,
                     Tcd.g_is_wet,
                     Tcd.g_is_smoke,
                     Tcd.g_is_dust,
                     Tcd.g_is_snow,
                     Tcd.g_is_wig,
                     Tcd.g_is_makeup,
                     Tcd.g_is_additional_spot,
                     Tcd.g_is_photodouble,
                     Tcd.g_is_integration,
                     Tcd.g_is_foreign_use,
                     Tcd.g_bump,
                     Tcd.g_allowance,
                     Tcd.g_other_adjustment,
                     Tcd.g_stunt_adjustment,
                     Tcd.is_day_ended_in_gold,
                     Tcd.g_pension_hours,
                     Tcd.actual_unpaid_travel_hours,
                     tcd.g_is_calc_prod_fee,
                     tcd.unworked_paid_hrs,
                     tcd.is_wk_tot_include_travel,
                     tcd.venue_high_hours,
                     tcd.venue_high_maint,
                     tcd.venue_construct_hours,
                     tcd.venue_construct_maint,
                     tcd.venue_rigging_hours,
                     tcd.venue_rigging_maint,
                     tcd.venue_loading_100,
                     tcd.venue_loading_150,
                     tcd.venue_loading_200,
                     tcd.is_truck_loading_bump,
                     tcd.job_100,
                     tcd.job_150,
                     tcd.job_200,
                     tcd.g_punch_time_in,
                     tcd.g_punch_time_m1_out,
                     tcd.g_punch_time_m1_in,
                     tcd.g_punch_time_out,
                     tcd.is_venue_meal_paid,
                     tcd.venue_base_maint_100,
                     tcd.venue_base_maint_150,
                     tcd.venue_base_maint_200,
                     tcd.worked_1x_hours,
                     tcd.worked_all_hours,
                     tcd.paid_1x_hours,
                     tcd.paid_all_hours,
                     tcd.is_hourcard_day,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tcd.timecard_day_id AS Temp_id,
                     tcd.sick_or_vacation,
                     tcd.sick_or_vacation_hrs,
                     tcd.ot_rule_id,
                     tcd.meal_penalty_id,
                     tcd.hg_consec_day_rule_id,
                     tcd.hg_change_of_day_rule_id,
                     tcd.hg_rest_violation_rule_id,
                     tcd.night_premium_id,
					 tcd.g_pension_gross,
					 tcd.g_pension_units,
					 tcd.is_disallow_inout_times
          FROM       Capspay.Tc_Timecard_Day tcd
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          LEFT JOIN  Capspay.#tmp_Tch_Occupation_Id occ ON Occ.occupation_id_old = tcd.occupation_id
          WHERE      Tcd.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                     AND Tch_new.batch_id = @P_Cred_Debt_Batch_Id

          INSERT INTO Capspay.Tc_Timecard_Gross
                      (timecard_header_id,
                       timecard_day_id,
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
                       pay_type_code,
                       pay_type,
                       g_mp1units,
                       g_mp2units,
                       g_is_force,
                       g_calc_pay_rate,
                       g_mult,
                       g_hours,
                       g_gross,
                       is_actual_work,
                       is_pensionable,
                       is_compable,
                       is_billable,
                       is_holidayable,
                       is_vacationable,
                       is_taxable,
                       g_pension_hours,
                       is_from_calc,
                       schedule_occupation_id,
                       tc_fringe_payout_id,
                       tc_timecard_day_hnw_payout_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       hourly_scale_rate,
                       benefit_hourly_scale_rate,
                       pay_type_id,
                       scale,
                       job_gl,
                       proj_gl,
                       work_div,
                       work_dept,
                       is_hide_rate,
                       is_override_sick_time_hours,
                       sick_time_hours,
                       is_override_pay_amount,
                       work_state,
                       actual_work_hours,
                       sort_order,
                       is_multiple,
                       is_usage,
                       exp_mask,
                       exp_mask_corp,
                       is_commissionable,
                       is_expense,
                       is_feesable,
                       is_misc,
                       is_other_pay,
                       is_supplemental_pay,
                       rev_mask,
                       rev_mask_corp,
                       client_prod_job_num_id,
                       voucher_number,
                       work_zone,
                       work_status,
                       work_day_num,
                       is_on_prod,
                       work_start_date,
                       work_end_date,
                       pay_rate,
                       hourly_pay_rate,
                       hourly_ot_rate,
                       geocode,
                       project_employee_id,
                       contract_id,
                       union_local_id,
                       union_id,
                       project_location_id,
                       expense_location,
                       occupation_id,
                       location_id,
                       is_split,
					   g_pension_gross,
					   g_pension_units,
					   is_cfwt_exempt,
					   Is_Sick_Pay,
					   Is_Meal_Penalty)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     Tcd_new.timecard_day_id,
                     Tcg.tk1_val,
                     Tcg.tk2_val,
                     Tcg.tk3_val,
                     Tcg.tk4_val,
                     Tcg.tk5_val,
                     Tcg.tk6_val,
                     Tcg.tk7_val,
                     Tcg.tk8_val,
                     Tcg.tk9_val,
                     Tcg.tk10_val,
                     Tcg.pay_type_code,
                     Tcg.pay_type,
                     Tcg.g_mp1units,
                     Tcg.g_mp2units,
                     Tcg.g_is_force,
                     Tcg.g_calc_pay_rate,
                     Tcg.g_mult,
                     Tcg.g_hours,
                     Tcg.g_gross,
                     Tcg.is_actual_work,
                     Tcg.is_pensionable,
                     Tcg.is_compable,
                     Tcg.is_billable,
                     Tcg.is_holidayable,
                     Tcg.is_vacationable,
                     Tcg.is_taxable,
                     Tcg.g_pension_hours,
                     Tcg.is_from_calc,
                     proj_mapping.schedule_occupation_id,
                     NULL AS Tc_fringe_payout_id,
                     NULL AS Tc_timecard_day_hnw_payout_id,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tcg.timecard_gross_id AS Temp_id,
                     Tcg.hourly_scale_rate,
                     Tcg.benefit_hourly_scale_rate,
                     Tcg.pay_type_id,
                     Tcg.scale,
                     Tcg.job_gl,
                     Tcg.proj_gl,
                     Tcg.work_div,
                     Tcg.work_dept,
                     Tcg.is_hide_rate,
                     Tcg.is_override_sick_time_hours,
                     Tcg.sick_time_hours,
                     Tcg.is_override_pay_amount,
                     Tcg.work_state,
                     Tcg.actual_work_hours,
                     Tcg.sort_order,
                     Tcg.is_multiple,
                     Tcg.is_usage,
                     Tcg.exp_mask,
                     Tcg.exp_mask_corp,
                     Tcg.is_commissionable,
                     Tcg.is_expense,
                     Tcg.is_feesable,
                     Tcg.is_misc,
                     Tcg.is_other_pay,
                     Tcg.is_supplemental_pay,
                     Tcg.rev_mask,
                     Tcg.rev_mask_corp,
                     Tcg.client_prod_job_num_id,
                     Tcg.voucher_number,
                     Tcg.work_zone,
                     Tcg.work_status,
                     Tcg.work_day_num,
                     Tcg.is_on_prod,
                     Tcg.work_start_date,
                     Tcg.work_end_date,
                     Tcg.pay_rate,
                     Tcg.hourly_pay_rate,
                     Tcg.hourly_ot_rate,
                     Tcg.geocode,
                     proj_mapping.project_employee_id,
                     Tcg.contract_id,
                     Tcg.union_local_id,
                     ax.union_id,
                     Tcg.project_location_id,
                     Tcg.expense_location,
                     proj_mapping.occupation_id_new,
                     Tcg.location_id,
                     0 AS is_split,
					 tcg.g_pension_gross,
					 tcg.g_pension_units,
					 tcg.is_cfwt_exempt AS is_cfwt_exempt,
					 tcg.Is_Sick_Pay,
					 tcg.Is_Meal_Penalty
          FROM       CapsPay.tc_timecard_gross tcg
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN #tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN #tmp_tch_occupation_id proj_mapping ON proj_mapping.project_employee_id_old = tcg.project_employee_id
                                                            AND proj_mapping.schedule_occupation_id = tcg.schedule_occupation_id
                                                            AND proj_mapping.occupation_id_old = COALESCE(tcg.occupation_id, tch.occupation_id)
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                    AND Tcd.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd_new ON Tcd_new.temp_id = Tcd.timecard_day_id
                                                        AND Tcd_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
		  INNER JOIN  CapsPay.Ax_Union_Local ax ON ax.Union_Local_Id = ISNULL(tcg.Union_Local_Id,tch.Union_Local_Id)
													AND ax.Is_Deleted=0
          WHERE      Tcg.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Fringe
                      (fr_fringe_line_id,
                       timecard_header_id,
                       timecard_day_id,
                       schedule_occupation_id,
                       multiplier_code,
                       fringe_rate,
                       calc_by,
                       fringe_quantity,
                       fringe_amount,
                       client_prod_job_num_id,
                       tk1_val_fringe,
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
                       is_payout_pending,
                       fringe_effective_date,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     DISTINCT
                     Tcf.fr_fringe_line_id,
                     Tch_new.timecard_header_id,
                     Tcd_new.timecard_day_id,
                     Tcf.schedule_occupation_id,
                     Tcf.multiplier_code,
                     Tcf.fringe_rate,
                     Tcf.calc_by,
                     Tcf.fringe_quantity,
                     Tcf.fringe_amount,
                     Tcf.client_prod_job_num_id,
                     Tcf.tk1_val_fringe,
                     Tcf.tk1_val,
                     Tcf.tk2_val,
                     Tcf.tk3_val,
                     Tcf.tk4_val,
                     Tcf.tk5_val,
                     Tcf.tk6_val,
                     Tcf.tk7_val,
                     Tcf.tk8_val,
                     Tcf.tk9_val,
                     Tcf.tk10_val,
                     Tcf.is_payout_pending,
                     Tcf.fringe_effective_date,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     0 AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tcf.tc_fringe_id AS Temp_id
          FROM       Capspay.Tc_Fringe tcf
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcf.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcf.timecard_day_id
                                                    AND Tcd.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd_new ON Tcd_new.temp_id = Tcd.timecard_day_id
                                                        AND Tcd_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tcf.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO CapsPay.tc_expense
                      (expense_definition_id,
                       timecard_header_id,
                       client_prod_job_num_id,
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
                       expense_date,
                       expense_rate,
                       location_id,
                       expense_quantity,
                       expense_amount,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       expense_location,
                       project_location_id,
                       is_split,
                       sort_order,
                       is_multiple,
                       is_usage,
                       is_session,
                       scale,
                       is_vacation,
                       is_holiday,
                       is_misc,
                       is_expense,
                       is_taxable,
                       is_compable,
                       is_fringeable,
                       is_commissionable,
                       is_feesable,
                       rev_mask,
                       exp_mask,
                       rev_mask_corp,
                       exp_mask_corp,
                       is_supplemental_pay,
                       pay_type_id,
					   Project_Employee_Expense_Id,
					   is_worked_hours,
					   Is_Nondiscretionary,
					   Expense_Tracking_Id,
					   Rental_Days)
          SELECT     DISTINCT
                     tce.expense_definition_id,
                     Tch_new.timecard_header_id,
                     Tce.client_prod_job_num_id,
                     Tce.tk1_val,
                     Tce.tk2_val,
                     Tce.tk3_val,
                     Tce.tk4_val,
                     Tce.tk5_val,
                     Tce.tk6_val,
                     Tce.tk7_val,
                     Tce.tk8_val,
                     Tce.tk9_val,
                     Tce.tk10_val,
                     Tce.expense_date,
                     Tce.expense_rate,
                     Tce.location_id,
                     Tce.expense_quantity,
                     Tce.expense_amount,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tce.timecard_expense_id AS Temp_id,
                     Tce.expense_location,
                     Tce.project_location_id,
                     Tce.is_split,
                     Tce.sort_order,
                     Tce.is_multiple,
                     Tce.is_usage,
                     Tce.is_session,
                     Tce.scale,
                     Tce.is_vacation,
                     Tce.is_holiday,
                     Tce.is_misc,
                     Tce.is_expense,
                     Tce.is_taxable,
                     Tce.is_compable,
                     Tce.is_fringeable,
                     Tce.is_commissionable,
                     Tce.is_feesable,
                     Tce.rev_mask,
                     Tce.exp_mask,
                     Tce.rev_mask_corp,
                     Tce.exp_mask_corp,
                     Tce.is_supplemental_pay,
                     Tce.pay_type_id,
					 Tce.Project_Employee_Expense_Id,
					 Tce.Is_worked_hours,
					 Tce.Is_Nondiscretionary,
					 Tce.Expense_Tracking_Id,
					 Tce.Rental_Days
          FROM       CapsPay.tc_expense tce
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tce.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tce.is_deleted = 0
					 AND tce.expense_definition_id != 7
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO CapsPay.Tc_Other_Pay
                      (other_pay_definition_id,
                       timecard_header_id,
                       timecard_day_id,
                       other_pay_date,
                       other_pay_rate,
                       other_pay_quantity,
                       other_pay_total_gross,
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
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       sort_order,
                       is_multiple,
                       is_usage,
                       is_session,
                       scale,
                       is_vacation,
                       is_holiday,
                       is_misc,
                       is_expense,
                       is_taxable,
                       is_compable,
                       is_fringeable,
                       is_commissionable,
                       is_feesable,
                       rev_mask,
                       exp_mask,
                       rev_mask_corp,
                       exp_mask_corp,
                       is_supplemental_pay,
                       pay_type_id)
          SELECT     DISTINCT
                     tco.other_pay_definition_id,
                     Tch_new.timecard_header_id,
                     tco.timecard_day_id,
                     tco.other_pay_date,
                     tco.other_pay_rate,
                     tco.other_pay_quantity,
                     tco.other_pay_total_gross,
                     tco.tk1_val,
                     tco.tk2_val,
                     tco.tk3_val,
                     tco.tk4_val,
                     tco.tk5_val,
                     tco.tk6_val,
                     tco.tk7_val,
                     tco.tk8_val,
                     tco.tk9_val,
                     tco.tk10_val,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tco.timecard_other_pay_id AS Temp_id,
                     tco.sort_order,
                     tco.is_multiple,
                     tco.is_usage,
                     tco.is_session,
                     tco.scale,
                     tco.is_vacation,
                     tco.is_holiday,
                     tco.is_misc,
                     tco.is_expense,
                     tco.is_taxable,
                     tco.is_compable,
                     tco.is_fringeable,
                     tco.is_commissionable,
                     tco.is_feesable,
                     tco.rev_mask,
                     tco.exp_mask,
                     tco.rev_mask_corp,
                     tco.exp_mask_corp,
                     tco.is_supplemental_pay,
                     tco.pay_type_id
          FROM       CapsPay.Tc_Other_Pay tco
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tco.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tco.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Timecard_Deduction
                      (timecard_header_id,
                       deduction_type_id,
                       eor_employee_deduction_id,
                       union_contract_deduction_id,
                       batch_deduction_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       client_prod_job_num_id,
                       deduction_date,
                       amount,
                       amount_calculated_on,
                       is_not_taken,
                       is_one_time_deduction,
                       is_zero_net,
                       calc_by,
                       calc_rate,
                       pr_vendor_id,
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
                       note,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       is_split,
			 Wire_Template_Id)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     Tc_ded.deduction_type_id,
                     Tc_ded.eor_employee_deduction_id,
                     Tc_ded.union_contract_deduction_id,
                     Tc_ded.batch_deduction_id,
                     Tc_ded.eor_employee_garnishment_id,
                     Tc_ded.eor_employee_minor_trust_fund_id,
                     Tc_ded.client_prod_job_num_id,
                     Tc_ded.deduction_date,
                     Tc_ded.amount,
                     Tc_ded.amount_calculated_on,
                     Tc_ded.is_not_taken,
                     Tc_ded.is_one_time_deduction,
                     Tc_ded.is_zero_net,
                     Tc_ded.calc_by,
                     Tc_ded.calc_rate,
                     Tc_ded.pr_vendor_id,
                     Tc_ded.tk1_val,
                     Tc_ded.tk2_val,
                     Tc_ded.tk3_val,
                     Tc_ded.tk4_val,
                     Tc_ded.tk5_val,
                     Tc_ded.tk6_val,
                     Tc_ded.tk7_val,
                     Tc_ded.tk8_val,
                     Tc_ded.tk9_val,
                     Tc_ded.tk10_val,
                     Tc_ded.note,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Created_on,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     0 AS Is_split,
		      emp_ded.Wire_Template_Id
          FROM       Capspay.Tc_Timecard_Deduction tc_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tc_ded.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
         LEFT JOIN CapsPay.Eo_Eor_Employee_Deduction emp_ded ON emp_ded.Eor_Employee_Deduction_Id = tc_ded.Eor_Employee_Deduction_Id
								     AND emp_ded.Is_Deleted =0 AND emp_ded.Is_Active =1
          WHERE      Tc_ded.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          --Updating temp id null for reuse
          UPDATE Capspay.Tc_Timecard_Header
          SET    Tc_timecard_header.temp_id = NULL
          WHERE  Tc_Timecard_Header.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE Capspay.Tc_Timecard_Day
          SET    temp_id = NULL
          FROM   Capspay.Tc_Timecard_Day Tcd
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE Capspay.Tc_Timecard_Gross
          SET    temp_id = NULL
          FROM   CapsPay.tc_timecard_gross tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE Capspay.Tc_Fringe
          SET    temp_id = NULL
          FROM   Capspay.Tc_Fringe tcf
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcf.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE CapsPay.tc_expense
          SET    temp_id = NULL
          FROM   CapsPay.tc_expense tce
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tce.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE CapsPay.Tc_Other_Pay
          SET    temp_id = NULL
          FROM   CapsPay.Tc_Other_Pay tco
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tco.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          --Negative timecards
          INSERT INTO Capspay.Tc_Timecard_Header
                      (location_id,
                       project_location_id,
                       client_prod_job_num_id,
                       created_by,
                       start_of_week,
                       contract_id,
                       is_no_pension,
                       occupation_id,
                       pay_rate,
                       rate_units,
                       hourly_pay_rate,
                       is_pay_premium_ot,
                       ot_premium_based_on,
                       hourly_ot_rate,
                       prior_period_work_days,
                       is_override_consec_days,
                       guarantee_hours,
                       guarantee_days,
                       min_call_hrs,
                       is_payout_holiday,
                       is_payout_vacation,
                       is_payout_ot_only,
                       is_payout_st_only,
                       total_gross,
                       total_expenses,
                       total_otherpay,
                       estimated_gross,
                       pay_freq,
                       voucher_number,
                       is_new_commercial,
                       hire_location_id,
                       is_allow_partial_work_week,
                       pay_sheet_id,
                       is_deductions_calced,
                       is_fringes_calced,
                       temp_id,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       batch_id,
                       project_employee_id,
                       eor_employee_id,
                       timecard_header_adjusted_from_id,
                       is_reduce_fwt_to_avoid_recoup,
                       is_reduce_swt_to_avoid_recoup,
                       resident_geocode,
                       work_period_d,
                       work_period_w,
                       work_period_bw,
                       work_period_sm,
                       work_period_m,
                       work_period_q,
                       work_period_sa,
                       work_period_a,
                       check_memo,
                       is_flagged,
                       is_cfwt_exempt,
                       is_sick_time_accrual,
                       union_local_id,
                       timecard_type_id,
                       prev_timecard_type_id,
                       is_calc_error,
					   Rounded_Gross)
          SELECT     DISTINCT
                     tch.location_id,
                     tch.project_location_id,
                     tch.client_prod_job_num_id,
                     @P_User_Id AS created_by,
                     tch.start_of_week,
                     tch.contract_id,
                     tch.is_no_pension,
                     tch.occupation_id,
                     -tch.pay_rate,
                     tch.rate_units,
                     -tch.hourly_pay_rate,
                     tch.is_pay_premium_ot,
                     tch.ot_premium_based_on,
                     -tch.hourly_ot_rate,
                     tch.prior_period_work_days,
                     tch.is_override_consec_days,
                     -tch.guarantee_hours,
                     -tch.guarantee_days,
                     -tch.min_call_hrs,
                     tch.is_payout_holiday,
                     tch.is_payout_vacation,
                     tch.is_payout_ot_only,
                     tch.is_payout_st_only,
                     -tch.total_gross,
                     -tch.total_expenses,
                     -tch.total_otherpay,
                     -tch.estimated_gross,
                     tch.pay_freq,
                     tch.voucher_number,
                     tch.is_new_commercial,
                     tch.hire_location_id,
                     tch.is_allow_partial_work_week,
                     Tch.pay_sheet_id,
                     tch.is_deductions_calced,
                     tch.is_fringes_calced,
                     Tch.timecard_header_id AS Temp_id,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Created_on,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     @P_Cred_Debt_Batch_Id,
                     tch.project_employee_id,
                     tch.eor_employee_id,
                     Tch.timecard_header_id Timecard_header_adjusted_from_id,
                     @P_Reduce_Fwt_To_Avoid_Recoup AS Is_reduce_fwt_to_avoid_recoup,
                     @P_Reduce_Swt_To_Avoid_Recoup AS Is_reduce_swt_to_avoid_recoup,
                     tch.resident_geocode,
                     tch.work_period_d,
                     tch.work_period_w,
                     tch.work_period_bw,
                     tch.work_period_sm,
                     tch.work_period_m,
                     tch.work_period_q,
                     tch.work_period_sa,
                     tch.work_period_a,
                     tch.check_memo,
                     tch.is_flagged,
                     tch.is_cfwt_exempt,
                     tch.is_sick_time_accrual,
                     tch.union_local_id,
                     tch.timecard_type_id,
                     tch.prev_timecard_type_id,
                     tch.is_calc_error,
					 tch.Rounded_Gross
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tch.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Timecard_Header_Tk
                      (timecard_header_id,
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
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     tch_tk.tk1_val,
                     tch_tk.tk2_val,
                     tch_tk.tk3_val,
                     tch_tk.tk4_val,
                     tch_tk.tk5_val,
                     tch_tk.tk6_val,
                     tch_tk.tk7_val,
                     tch_tk.tk8_val,
                     tch_tk.tk9_val,
                     tch_tk.tk10_val,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON Tch.timecard_header_id = Tch_tk.timecard_header_id
                                                             AND Tch_tk.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tch.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Timecard_Header_Adjustment
                      (timecard_header_id,
                       is_negative_adjustment,
                       is_adjust_billing,
                       is_adjust_eor,
                       is_void_check,
                       is_net_returned,
                       is_adjust_orig_geocode,
                       is_adjust_orig_fed_state_w4,
                       is_adjust_pending_eor_tax,
                       is_check_reissue,
                       is_force_mtf_refund,
                       is_force_garnishments_refund,
                       adjustment_type,
                       void_type,
                       is_deleted,
                       update_count,
                       created_by,
                       created_on,
                       updated_by,
                       updated_on,
                       is_pension_adjustment,
					   Adjustment_Reason)
          SELECT     DISTINCT
                     Tch.timecard_header_id AS Timecard_header_id,
                     @P_Is_Neg_Only AS Is_negative_adjustment,
                     1 AS Is_adjust_billing,
                     1 AS Is_adjust_eor,
                     IIF(@P_Void_Type = 'Void', 1, 0) AS Is_void_check,
                     @P_Net_Returned AS Is_net_returned,
                     @P_Use_Orig_Res_Geocode AS Is_adjust_orig_geocode,
                     @P_Use_Orig_Fed_State_W4 AS Is_adjust_orig_fed_state_w4,
                     @P_Adj_Eor AS Is_adjust_pending_eor_tax,
                     0 AS Is_check_reissue,
                     @P_Force_Mtf_Refund AS Is_force_mtf_refund,
                     @P_Force_Garnishments_Refund AS Is_force_garnishments_refund,
                     'WRONG_EMPLOYEE' AS Adjustment_type,
                     @P_Void_Type AS Void_type,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     @P_User_Id AS Created_by,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Updated_by,
                     GETDATE() AS Updated_on,
                     @P_Is_Pension_Adjustment,
					 @P_Adj_Reason
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      tch.batch_id = @P_Cred_Debt_Batch_Id
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                     AND tch.is_deleted = 0

          INSERT INTO Capspay.Tc_Timecard_Day
                      (timecard_header_id,
                       g_grid_index,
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
                       location_id,
                       project_location_id,
                       client_prod_job_num_id,
                       occupation_id,
                       schedule_occupation_id,
                       g_date,
                       g_day_of_week,
                       g_work_day_num,
                       work_status,
                       pay_rate,
                       hourly_pay_rate,
                       ot_premium_based_on,
                       hourly_ot_rate,
                       g_guarantee_hours,
                       g_is_waive_mp1,
                       g_is_waive_mp2,
                       g_is_apply_grace_period_1,
                       g_is_apply_grace_period_2,
                       g_is_apply_wrap_period,
                       g_is_work,
                       g_is_on_prod,
                       g_is_idle,
                       g_is_holiday,
                       g_is_travel,
                       g_work_zone,
                       travel_to_leave,
                       travel_to_arrive,
                       g_unpaid_travel_hours_to,
                       sag_makeup_ward_to_in,
                       sag_makeup_ward_to_out,
                       g_time_in,
                       g_is_ndb,
                       g_is_half_day,
                       g_time_ndb_in,
                       g_time_ndb_out,
                       g_time_m1_out,
                       g_time_m1_in,
                       g_is_walking_m1,
                       g_time_m2_out,
                       g_time_m2_in,
                       g_is_walking_m2,
                       g_time_set_dismissal,
                       g_time_out,
                       g_travel_hours,
                       g_unpaid_travel_hours_from,
                       sag_makeup_ward_from_in,
                       sag_makeup_ward_from_out,
                       travel_from_leave,
                       travel_from_arrive,
                       sag_wardrobe,
                       sag_stunt_adj,
                       sag_smoke_pay,
                       sag_wet_pay,
                       sag_nude_pay,
                       ot_rule_name,
                       mp_rule_name,
                       cd_rule_name,
                       rv_rule_name,
                       cod_rule_name,
                       rv_hours,
                       rv_hours_override,
                       np_rule_name,
                       g_is_wet,
                       g_is_smoke,
                       g_is_dust,
                       g_is_snow,
                       g_is_wig,
                       g_is_makeup,
                       g_is_additional_spot,
                       g_is_photodouble,
                       g_is_integration,
                       g_is_foreign_use,
                       g_bump,
                       g_allowance,
                       g_other_adjustment,
                       g_stunt_adjustment,
                       is_day_ended_in_gold,
                       g_pension_hours,
                       actual_unpaid_travel_hours,
                       g_is_calc_prod_fee,
                       unworked_paid_hrs,
                       is_wk_tot_include_travel,
                       venue_high_hours,
                       venue_high_maint,
                       venue_construct_hours,
                       venue_construct_maint,
                       venue_rigging_hours,
                       venue_rigging_maint,
                       venue_loading_100,
                       venue_loading_150,
                       venue_loading_200,
                       is_truck_loading_bump,
                       job_100,
                       job_150,
                       job_200,
                       g_punch_time_in,
                       g_punch_time_m1_out,
                       g_punch_time_m1_in,
                       g_punch_time_out,
                       is_venue_meal_paid,
                       venue_base_maint_100,
                       venue_base_maint_150,
                       venue_base_maint_200,
                       worked_1x_hours,
                       worked_all_hours,
                       paid_1x_hours,
                       paid_all_hours,
                       is_hourcard_day,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       sick_or_vacation,
                       sick_or_vacation_hrs,
                       ot_rule_id,
                       meal_penalty_id,
                       hg_consec_day_rule_id,
                       hg_change_of_day_rule_id,
                       hg_rest_violation_rule_id,
                       night_premium_id,
					   g_pension_gross,
					   g_pension_units,
					   is_disallow_inout_times)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     Tcd.g_grid_index,
                     Tcd.tk1_val,
                     Tcd.tk2_val,
                     Tcd.tk3_val,
                     Tcd.tk4_val,
                     Tcd.tk5_val,
                     Tcd.tk6_val,
                     Tcd.tk7_val,
                     Tcd.tk8_val,
                     Tcd.tk9_val,
                     Tcd.tk10_val,
                     Tcd.location_id,
                     Tcd.project_location_id,
                     Tcd.client_prod_job_num_id,
                     Tcd.occupation_id,
                     Tcd.schedule_occupation_id,
                     Tcd.g_date,
                     Tcd.g_day_of_week,
                     Tcd.g_work_day_num,
                     Tcd.work_status,
                     -Tcd.pay_rate,
                     -Tcd.hourly_pay_rate,
                     Tcd.ot_premium_based_on,
                     -Tcd.hourly_ot_rate,
                     -Tcd.g_guarantee_hours,
                     Tcd.g_is_waive_mp1,
                     Tcd.g_is_waive_mp2,
                     Tcd.g_is_apply_grace_period_1,
                     Tcd.g_is_apply_grace_period_2,
                     Tcd.g_is_apply_wrap_period,
                     Tcd.g_is_work,
                     Tcd.g_is_on_prod,
                     Tcd.g_is_idle,
                     Tcd.g_is_holiday,
                     Tcd.g_is_travel,
                     Tcd.g_work_zone,
                     Tcd.travel_to_leave,
                     Tcd.travel_to_arrive,
                     Tcd.g_unpaid_travel_hours_to,
                     Tcd.sag_makeup_ward_to_in,
                     Tcd.sag_makeup_ward_to_out,
                     Tcd.g_time_in,
                     Tcd.g_is_ndb,
                     Tcd.g_is_half_day,
                     Tcd.g_time_ndb_in,
                     Tcd.g_time_ndb_out,
                     Tcd.g_time_m1_out,
                     Tcd.g_time_m1_in,
                     Tcd.g_is_walking_m1,
                     Tcd.g_time_m2_out,
                     Tcd.g_time_m2_in,
                     Tcd.g_is_walking_m2,
                     Tcd.g_time_set_dismissal,
                     Tcd.g_time_out,
                     Tcd.g_travel_hours,
                     Tcd.g_unpaid_travel_hours_from,
                     Tcd.sag_makeup_ward_from_in,
                     Tcd.sag_makeup_ward_from_out,
                     Tcd.travel_from_leave,
                     Tcd.travel_from_arrive,
                     Tcd.sag_wardrobe,
                     Tcd.sag_stunt_adj,
                     Tcd.sag_smoke_pay,
                     Tcd.sag_wet_pay,
                     Tcd.sag_nude_pay,
                     Tcd.ot_rule_name,
                     Tcd.mp_rule_name,
                     Tcd.cd_rule_name,
                     Tcd.rv_rule_name,
                     Tcd.cod_rule_name,
                     Tcd.rv_hours,
                     Tcd.rv_hours_override,
                     Tcd.np_rule_name,
                     Tcd.g_is_wet,
                     Tcd.g_is_smoke,
                     Tcd.g_is_dust,
                     Tcd.g_is_snow,
                     Tcd.g_is_wig,
                     Tcd.g_is_makeup,
                     Tcd.g_is_additional_spot,
                     Tcd.g_is_photodouble,
                     Tcd.g_is_integration,
                     Tcd.g_is_foreign_use,
                     Tcd.g_bump,
                     Tcd.g_allowance,
                     Tcd.g_other_adjustment,
                     Tcd.g_stunt_adjustment,
                     Tcd.is_day_ended_in_gold,
                     -Tcd.g_pension_hours,
                     -Tcd.actual_unpaid_travel_hours,
                     tcd.g_is_calc_prod_fee,
                     -tcd.unworked_paid_hrs,
                     tcd.is_wk_tot_include_travel,
                     -tcd.venue_high_hours,
                     tcd.venue_high_maint,
                     -tcd.venue_construct_hours,
                     tcd.venue_construct_maint,
                     -tcd.venue_rigging_hours,
                     tcd.venue_rigging_maint,
                     tcd.venue_loading_100,
                     tcd.venue_loading_150,
                     tcd.venue_loading_200,
                     tcd.is_truck_loading_bump,
                     tcd.job_100,
                     tcd.job_150,
                     tcd.job_200,
                     tcd.g_punch_time_in,
                     tcd.g_punch_time_m1_out,
                     tcd.g_punch_time_m1_in,
                     tcd.g_punch_time_out,
                     tcd.is_venue_meal_paid,
                     tcd.venue_base_maint_100,
                     tcd.venue_base_maint_150,
                     tcd.venue_base_maint_200,
                     -tcd.worked_1x_hours,
                     -tcd.worked_all_hours,
                     -tcd.paid_1x_hours,
                     -tcd.paid_all_hours,
                     tcd.is_hourcard_day,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tcd.timecard_day_id AS Temp_id,
                     tcd.sick_or_vacation,
                     -tcd.sick_or_vacation_hrs,
                     tcd.ot_rule_id,
                     tcd.meal_penalty_id,
                     tcd.hg_consec_day_rule_id,
                     tcd.hg_change_of_day_rule_id,
                     tcd.hg_rest_violation_rule_id,
                     tcd.night_premium_id,
					 tcd.g_pension_gross,
					 tcd.g_pension_units,
					 tcd.is_disallow_inout_times
          FROM       Capspay.Tc_Timecard_Day tcd
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tcd.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0
                     AND Tch_new.batch_id = @P_Cred_Debt_Batch_Id

          INSERT INTO Capspay.Tc_Timecard_Gross
                      (timecard_header_id,
                       timecard_day_id,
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
                       pay_type_code,
                       pay_type,
                       g_mp1units,
                       g_mp2units,
                       g_is_force,
                       g_calc_pay_rate,
                       g_mult,
                       g_hours,
                       g_gross,
                       is_actual_work,
                       is_pensionable,
                       is_compable,
                       is_billable,
                       is_holidayable,
                       is_vacationable,
                       is_taxable,
                       g_pension_hours,
                       is_from_calc,
                       schedule_occupation_id,
                       tc_fringe_payout_id,
                       tc_timecard_day_hnw_payout_id,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       hourly_scale_rate,
                       benefit_hourly_scale_rate,
                       pay_type_id,
                       scale,
                       job_gl,
                       proj_gl,
                       work_div,
                       work_dept,
                       is_hide_rate,
                       is_override_sick_time_hours,
                       sick_time_hours,
                       is_override_pay_amount,
                       work_state,
                       actual_work_hours,
                       sort_order,
                       is_multiple,
                       is_usage,
                       exp_mask,
                       exp_mask_corp,
                       is_commissionable,
                       is_expense,
                       is_feesable,
                       is_misc,
                       is_other_pay,
                       is_supplemental_pay,
                       rev_mask,
                       rev_mask_corp,
                       client_prod_job_num_id,
                       voucher_number,
                       work_zone,
                       work_status,
                       work_day_num,
                       is_on_prod,
                       work_start_date,
                       work_end_date,
                       pay_rate,
                       hourly_pay_rate,
                       hourly_ot_rate,
                       geocode,
                       project_employee_id,
                       contract_id,
                       union_local_id,
                       union_id,
                       project_location_id,
                       expense_location,
                       occupation_id,
                       location_id,
					   g_pension_gross,
					   g_pension_units,
					   is_cfwt_exempt,
					   Created_On,
					   Is_Sick_Pay,
					   Is_Meal_Penalty)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     Tcd_new.timecard_day_id,
                     Tcg.tk1_val,
                     Tcg.tk2_val,
                     Tcg.tk3_val,
                     Tcg.tk4_val,
                     Tcg.tk5_val,
                     Tcg.tk6_val,
                     Tcg.tk7_val,
                     Tcg.tk8_val,
                     Tcg.tk9_val,
                     Tcg.tk10_val,
                     Tcg.pay_type_code,
                     Tcg.pay_type,
                     -Tcg.g_mp1units,
                     -Tcg.g_mp2units,
                     Tcg.g_is_force,
                     -Tcg.g_calc_pay_rate,
                     Tcg.g_mult,
                     -Tcg.g_hours,
                     -Tcg.g_gross,
                     Tcg.is_actual_work,
                     Tcg.is_pensionable,
                     Tcg.is_compable,
                     Tcg.is_billable,
                     Tcg.is_holidayable,
                     Tcg.is_vacationable,
                     Tcg.is_taxable,
                     -Tcg.g_pension_hours,
                     Tcg.is_from_calc,
                     Tcg.schedule_occupation_id,
                     NULL AS Tc_fringe_payout_id,
                     NULL AS Tc_timecard_day_hnw_payout_id,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tcg.timecard_gross_id AS Temp_id,
                     Tcg.hourly_scale_rate,
                     Tcg.benefit_hourly_scale_rate,
                     Tcg.pay_type_id,
                     Tcg.scale,
                     Tcg.job_gl,
                     Tcg.proj_gl,
                     Tcg.work_div,
                     Tcg.work_dept,
                     Tcg.is_hide_rate,
                     Tcg.is_override_sick_time_hours,
                     -Tcg.sick_time_hours,
                     Tcg.is_override_pay_amount,
                     Tcg.work_state,
                     -Tcg.actual_work_hours,
                     Tcg.sort_order,
                     Tcg.is_multiple,
                     Tcg.is_usage,
                     Tcg.exp_mask,
                     Tcg.exp_mask_corp,
                     Tcg.is_commissionable,
                     Tcg.is_expense,
                     Tcg.is_feesable,
                     Tcg.is_misc,
                     Tcg.is_other_pay,
                     Tcg.is_supplemental_pay,
                     Tcg.rev_mask,
                     Tcg.rev_mask_corp,
                     Tcg.client_prod_job_num_id,
                     Tcg.voucher_number,
                     Tcg.work_zone,
                     Tcg.work_status,
                     Tcg.work_day_num,
                     Tcg.is_on_prod,
                     Tcg.work_start_date,
                     Tcg.work_end_date,
                     -Tcg.pay_rate,
                     -Tcg.hourly_pay_rate,
                     -Tcg.hourly_ot_rate,
                     Tcg.geocode,
                     Tcg.project_employee_id,
                     Tcg.contract_id,
                     Tcg.union_local_id,
                     ax.union_id,
                     Tcg.project_location_id,
                     Tcg.expense_location,
                     Tcg.occupation_id,
                     Tcg.location_id,
					 tcg.g_pension_gross,
					 tcg.g_pension_units,
					 tcg.is_cfwt_exempt AS is_cfwt_exempt,
					 tcg.Created_On,
					 tcg.Is_Sick_Pay,
					 tcg.Is_Meal_Penalty
          FROM       CapsPay.tc_timecard_gross tcg
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                    AND Tcd.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd_new ON Tcd_new.temp_id = Tcd.timecard_day_id
                                                        AND Tcd_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
		  INNER JOIN CapsPay.Ax_Union_Local ax ON ax.Union_Local_Id = ISNULL(tcg.Union_Local_Id,tch.Union_Local_Id)
													AND ax.Is_Deleted=0
          WHERE      Tcg.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Fringe
                      (fr_fringe_line_id,
                       timecard_header_id,
                       timecard_day_id,
                       schedule_occupation_id,
                       multiplier_code,
                       fringe_rate,
                       calc_by,
                       fringe_quantity,
                       fringe_amount,
                       client_prod_job_num_id,
                       tk1_val_fringe,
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
                       is_payout_pending,
                       fringe_effective_date,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id)
          SELECT     DISTINCT
                     Tcf.fr_fringe_line_id,
                     Tch_new.timecard_header_id,
                     Tcd_new.timecard_day_id,
                     Tcf.schedule_occupation_id,
                     Tcf.multiplier_code,
                     Tcf.fringe_rate,
                     Tcf.calc_by,
                     -Tcf.fringe_quantity,
                     -Tcf.fringe_amount,
                     Tcf.client_prod_job_num_id,
                     Tcf.tk1_val_fringe,
                     Tcf.tk1_val,
                     Tcf.tk2_val,
                     Tcf.tk3_val,
                     Tcf.tk4_val,
                     Tcf.tk5_val,
                     Tcf.tk6_val,
                     Tcf.tk7_val,
                     Tcf.tk8_val,
                     Tcf.tk9_val,
                     Tcf.tk10_val,
                     Tcf.is_payout_pending,
                     Tcf.fringe_effective_date,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     0 AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tcf.tc_fringe_id AS Temp_id
          FROM       Capspay.Tc_Fringe tcf
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcf.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = Tcf.timecard_day_id
                                                    AND Tcd.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Day tcd_new ON Tcd_new.temp_id = Tcd.timecard_day_id
                                                        AND Tcd_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tcf.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO CapsPay.tc_expense
                      (expense_definition_id,
                       timecard_header_id,
                       client_prod_job_num_id,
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
                       expense_date,
                       expense_rate,
                       location_id,
                       expense_quantity,
                       expense_amount,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       expense_location,
                       project_location_id,
                       is_split,
                       sort_order,
                       is_multiple,
                       is_usage,
                       is_session,
                       scale,
                       is_vacation,
                       is_holiday,
                       is_misc,
                       is_expense,
                       is_taxable,
                       is_compable,
                       is_fringeable,
                       is_commissionable,
                       is_feesable,
                       rev_mask,
                       exp_mask,
                       rev_mask_corp,
                       exp_mask_corp,
                       is_supplemental_pay,
                       pay_type_id,
					   Project_Employee_Expense_Id,
					   Is_worked_hours,
					   Is_Nondiscretionary,
					   Expense_Tracking_Id,
					   Rental_Days)
          SELECT     DISTINCT
                     tce.expense_definition_id,
                     Tch_new.timecard_header_id,
                     Tce.client_prod_job_num_id,
                     Tce.tk1_val,
                     Tce.tk2_val,
                     Tce.tk3_val,
                     Tce.tk4_val,
                     Tce.tk5_val,
                     Tce.tk6_val,
                     Tce.tk7_val,
                     Tce.tk8_val,
                     Tce.tk9_val,
                     Tce.tk10_val,
                     Tce.expense_date,
                     -Tce.expense_rate,
                     Tce.location_id,
                     -Tce.expense_quantity,
                     -Tce.expense_amount,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tce.timecard_expense_id AS Temp_id,
                     Tce.expense_location,
                     Tce.project_location_id,
                     Tce.is_split,
                     Tce.sort_order,
                     Tce.is_multiple,
                     Tce.is_usage,
                     Tce.is_session,
                     Tce.scale,
                     Tce.is_vacation,
                     Tce.is_holiday,
                     Tce.is_misc,
                     Tce.is_expense,
                     Tce.is_taxable,
                     Tce.is_compable,
                     Tce.is_fringeable,
                     Tce.is_commissionable,
                     Tce.is_feesable,
                     Tce.rev_mask,
                     Tce.exp_mask,
                     Tce.rev_mask_corp,
                     Tce.exp_mask_corp,
                     Tce.is_supplemental_pay,
                     Tce.pay_type_id,
					 Tce.Project_Employee_Expense_Id,
					 Tce.Is_worked_hours,
					 Tce.Is_Nondiscretionary,
					 Tce.Expense_Tracking_Id,
					 Tce.Rental_Days
          FROM       CapsPay.tc_expense tce
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tce.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tce.is_deleted = 0
					 AND tce.expense_definition_id != 7
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO CapsPay.Tc_Other_Pay
                      (other_pay_definition_id,
                       timecard_header_id,
                       timecard_day_id,
                       other_pay_date,
                       other_pay_rate,
                       other_pay_quantity,
                       other_pay_total_gross,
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
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
                       temp_id,
                       sort_order,
                       is_multiple,
                       is_usage,
                       is_session,
                       scale,
                       is_vacation,
                       is_holiday,
                       is_misc,
                       is_expense,
                       is_taxable,
                       is_compable,
                       is_fringeable,
                       is_commissionable,
                       is_feesable,
                       rev_mask,
                       exp_mask,
                       rev_mask_corp,
                       exp_mask_corp,
                       is_supplemental_pay,
                       pay_type_id)
          SELECT     DISTINCT
                     tco.other_pay_definition_id,
                     Tch_new.timecard_header_id,
                     tco.timecard_day_id,
                     tco.other_pay_date,
                     -tco.other_pay_rate,
                     -tco.other_pay_quantity,
                     -tco.other_pay_total_gross,
                     tco.tk1_val,
                     tco.tk2_val,
                     tco.tk3_val,
                     tco.tk4_val,
                     tco.tk5_val,
                     tco.tk6_val,
                     tco.tk7_val,
                     tco.tk8_val,
                     tco.tk9_val,
                     tco.tk10_val,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     Tco.timecard_other_pay_id AS Temp_id,
                     tco.sort_order,
                     tco.is_multiple,
                     tco.is_usage,
                     tco.is_session,
                     tco.scale,
                     tco.is_vacation,
                     tco.is_holiday,
                     tco.is_misc,
                     tco.is_expense,
                     tco.is_taxable,
                     tco.is_compable,
                     tco.is_fringeable,
                     tco.is_commissionable,
                     tco.is_feesable,
                     tco.rev_mask,
                     tco.exp_mask,
                     tco.rev_mask_corp,
                     tco.exp_mask_corp,
                     tco.is_supplemental_pay,
                     tco.pay_type_id
          FROM       CapsPay.Tc_Other_Pay tco
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tco.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tco.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          INSERT INTO Capspay.Tc_Timecard_Deduction
                      (timecard_header_id,
                       deduction_type_id,
                       eor_employee_deduction_id,
                       union_contract_deduction_id,
                       batch_deduction_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       client_prod_job_num_id,
                       deduction_date,
                       amount,
                       amount_calculated_on,
                       is_not_taken,
                       is_one_time_deduction,
                       is_zero_net,
                       calc_by,
                       calc_rate,
                       pr_vendor_id,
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
                       note,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by,
                       is_split,
			 Wire_Template_Id)
          SELECT     DISTINCT
                     Tch_new.timecard_header_id,
                     Tc_ded.deduction_type_id,
                     Tc_ded.eor_employee_deduction_id,
                     Tc_ded.union_contract_deduction_id,
                     Tc_ded.batch_deduction_id,
                     Tc_ded.eor_employee_garnishment_id,
                     Tc_ded.eor_employee_minor_trust_fund_id,
                     Tc_ded.client_prod_job_num_id,
                     Tc_ded.deduction_date,
                     -Tc_ded.amount,
                     -Tc_ded.amount_calculated_on,
                     Tc_ded.is_not_taken,
                     Tc_ded.is_one_time_deduction,
                     Tc_ded.is_zero_net,
                     Tc_ded.calc_by,
                     -Tc_ded.calc_rate,
                     Tc_ded.pr_vendor_id,
                     Tc_ded.tk1_val,
                     Tc_ded.tk2_val,
                     Tc_ded.tk3_val,
                     Tc_ded.tk4_val,
                     Tc_ded.tk5_val,
                     Tc_ded.tk6_val,
                     Tc_ded.tk7_val,
                     Tc_ded.tk8_val,
                     Tc_ded.tk9_val,
                     Tc_ded.tk10_val,
                     Tc_ded.note,
                     0 AS Is_deleted,
                     0 AS Update_count,
                     GETDATE() AS Created_on,
                     GETDATE() AS Updated_on,
                     @P_User_Id AS Updated_by,
                     0 AS Is_split,
			tc_ded. Wire_Template_Id
          FROM       Capspay.Tc_Timecard_Deduction tc_ded
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tc_ded.timecard_header_id
                                                       AND Tch.is_deleted = 0
          INNER JOIN Capspay.#tmp_Pay_Sheet_Id ON #tmp_Pay_Sheet_Id.pay_sheet_id = Tch.pay_sheet_id
          INNER JOIN Capspay.Tc_Timecard_Header tch_new ON Tch_new.temp_id = Tch.timecard_header_id
                                                           AND Tch_new.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcha.is_deleted = 0
          WHERE      Tc_ded.is_deleted = 0
                     AND ISNULL(Tcha.is_negative_adjustment, 0) = 0

          --Updating temp id null for reuse
          UPDATE Capspay.Tc_Timecard_Header
          SET    Tc_timecard_header.temp_id = NULL,
                 pay_sheet_id = NULL
          WHERE  Tc_Timecard_Header.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE Capspay.Tc_Timecard_Day
          SET    temp_id = NULL
          FROM   Capspay.Tc_Timecard_Day tcd
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE Capspay.Tc_Timecard_Gross
          SET    temp_id = NULL
          FROM   CapsPay.tc_timecard_gross tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE Capspay.Tc_Fringe
          SET    temp_id = NULL
          FROM   Capspay.Tc_Fringe tcf
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcf.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE CapsPay.tc_expense
          SET    temp_id = NULL
          FROM   CapsPay.tc_expense tce
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tce.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id

          UPDATE CapsPay.Tc_Other_Pay
          SET    temp_id = NULL
          FROM   CapsPay.Tc_Other_Pay tco
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tco.timecard_header_id
                                                              AND Tch.is_deleted = 0
          WHERE  Tch.batch_id = @P_Cred_Debt_Batch_Id
      END TRY

      BEGIN CATCH
           DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
      END CATCH
  END 
