SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_adjust_wage_move] @P_Pay_Sheet_Id           INT,
                                                  @P_Batch_Id_New           BIGINT,
                                                  @P_User_Id                INT,
                                                  @P_Adjustment_Type        VARCHAR(20),
                                                  @P_Target_Eor_Employee_Id INT,
                                                  @P_Message                VARCHAR(255) OUTPUT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Error INT
      DECLARE @V_Error_Msg NVARCHAR(4000)
      DECLARE @V_Eor_Employee_Id INT
      DECLARE @V_Client_Id INT
      DECLARE @V_Project_Id INT

      BEGIN TRY
          IF @P_Adjustment_Type != 'WAGE_MOVE'
            BEGIN
                SET @P_Message = 'Wrong adjustment-type - nothing done!'

                RETURN
            END

          IF @P_Target_Eor_Employee_Id = 0
            BEGIN
                SET @P_Message = 'No target eor-employee given - nothing done!'

                RETURN
            END

          --Current Eor Employee ID
          SELECT @V_Eor_Employee_Id = eor_employee_id
          FROM   Capspay.Ps_Pay_Sheet
          WHERE  pay_sheet_id = @P_Pay_Sheet_Id

          --Client Id of new/target eor employee id
          SELECT     @V_Client_Id = proj.client_id,
                     @V_Project_Id = proj.project_id
          FROM       Capspay.Pa_Batch pb
          INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                AND proj.is_deleted = 0
          WHERE      pb.batch_id = @P_Batch_Id_New

          IF @V_Eor_Employee_Id = 0
              OR @P_Target_Eor_Employee_Id = 0
            BEGIN
                SET @P_Message = 'Original eor-emplyee cannot be determined - nothing done!'

                RETURN
            END

          IF OBJECT_ID('tempdb..#tmp_move_timecards') IS NOT NULL
            DROP TABLE #tmp_move_timecards

          SELECT     DISTINCT
                     tch.timecard_header_id,
                     tch.pay_sheet_id,
                     ps.eor_employee_id,
                     ivs.invoice_sheet_id
          INTO       #tmp_move_timecards
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND ps.eor_employee_id = @V_Eor_Employee_Id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON ivs.invoice_id = inv.invoice_id
                                                     AND ivs.eor_employee_id = ps.eor_employee_id
                                                     AND ivs.is_deleted = 0

          CREATE INDEX Ix_zz_move_timecards
            ON #tmp_move_timecards (timecard_header_id)

          CREATE INDEX Ix2_zz_move_timecards
            ON #tmp_move_timecards (pay_sheet_id)

          /*create new client employee id, if client employee id not exists for target employee id
          create new project employee id, if project employee id not exists for target employee id*/
          IF NOT EXISTS(SELECT 1
                        FROM   Capspay.Em_Employee
                        WHERE  eor_employee_id = @P_Target_Eor_Employee_Id)
            BEGIN
                --Create Client Employee ID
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
							 Client_Employee_Alternate_Id)
                SELECT @V_Client_Id,
                       emp_m.last_name,
                       emp_m.first_name,
                       emp_m.ssn,
                       wcomp_type_code,
                       emp_m.ssn AS Am_Employee_Num,
                       emp_m.email,
                       suta_state,
                       IIF(emp.employee_type_id = 2, 1, 0) AS Is_Corp_Ind,
                       0 AS Is_Deleted,
                       0 AS Update_Count,
                       GETDATE() AS updated_on,
                       @P_User_Id AS Updated_By,
                       @P_Target_Eor_Employee_Id AS Eor_Employee_Id,
                       @P_Adjustment_Type,
			  isnull(cl_emp.Client_Employee_Alternate_Id,eec.Client_Employee_Alternate_Id) AS Client_Employee_Alternate_Id
                FROM   Capspay.Em_Employee cl_emp
                JOIN   Capspay.Eo_Eor_Employee emp ON 1 = 1
                                                      AND emp.eor_employee_id = @P_Target_Eor_Employee_Id
                JOIN   Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                               AND emp_m.is_deleted = 0
                left  JOIN    capspay.Eo_Eor_Employee_Client eec on eec.eor_employee_id=cl_emp.eor_employee_id
			                                                       AND eec.client_id=cl_emp.client_id
				                                                   and eec.is_deleted=0
																   

                WHERE  cl_emp.eor_employee_id = @V_Eor_Employee_Id

                --Create Project Employee ID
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
                SELECT          @V_Project_Id AS Project_Id,
                                cl_emp.employee_id,
                                sel.contract_id,
                                sel.union_contract_id,
                                sel.schedule_id,
                                sel.hire_location_id,
                                sel.wcomp_type_code,
                                sel.is_on_producer_week,
                                sel.is_overtime_exempt,
                                sel.is_restrict_to_8_per_day,
                                sel.is_allow_pay_below_scale,
                                sel.accrual_paid_unworked_hol,
                                sel.card_number,
                                1 AS is_active,
                                sel.is_pay_expense_sep_check,
                                0 AS Deleted,
                                0 AS update_count,
                                GETDATE() AS update_datetime,
                                @P_User_Id AS update_user,
                                sel.department_id,
                                @P_Adjustment_Type
                FROM            Capspay.Eo_Eor_Employee emp
                INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                              AND cl_emp.client_id = @V_Client_Id
                                                              AND cl_emp.is_deleted = 0
                INNER JOIN      (SELECT     DISTINCT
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
                                            proj_emp.department_id,
                                            proj_emp.card_number,
                                            proj_emp.is_pay_expense_sep_check
                                 FROM       Capspay.Tc_Timecard_Header tch
                                 INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                                    AND proj_emp.is_deleted = 0
                                 WHERE      tch.pay_sheet_id = @P_Pay_Sheet_Id
                                            AND tch.is_deleted = 0) sel ON 1 = 1
                LEFT OUTER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                                        AND proj_emp.is_deleted = 0
                WHERE           emp.eor_employee_id = @P_Target_Eor_Employee_Id
                                AND proj_emp.project_employee_id IS NULL
                                AND @P_Target_Eor_Employee_Id IS NOT NULL
            END

          UPDATE Capspay.Tc_Timecard_Header
          SET    eor_employee_id = @P_Target_Eor_Employee_Id,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_move_timecards zz ON ivs.Timecard_header_id = zz.timecard_header_id
          WHERE  ivs.Is_deleted = 0
                 AND ivs.Eor_employee_id = @V_Eor_Employee_Id

          UPDATE Capspay.Tc_Timecard_Header
          SET    project_employee_id = new_proj_emp.project_employee_id,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_move_timecards zz ON ivs.Timecard_header_id = zz.timecard_header_id
                 INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                 INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.eor_employee_id = tch.eor_employee_id
                                                          AND cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Em_Project_Employee new_proj_emp ON new_proj_emp.employee_id = cl_emp.employee_id
                                                                        AND new_proj_emp.employee_id = 0
                                                                        AND new_proj_emp.project_id = proj_emp.project_id
                                                                        AND new_proj_emp.contract_id = proj_emp.contract_id
                                                                        AND new_proj_emp.union_contract_id = proj_emp.union_contract_id
                                                                        AND new_proj_emp.schedule_id = proj_emp.schedule_id
                                                                        AND new_proj_emp.hire_location_id = proj_emp.hire_location_id
                                                                        AND new_proj_emp.wcomp_type_code = proj_emp.wcomp_type_code
                                                                        AND new_proj_emp.department_id = proj_emp.department_id
          WHERE  tch.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Gross
          SET    project_employee_id = new_proj_emp.project_employee_id
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_move_timecards zz ON ivs.Timecard_header_id = zz.timecard_header_id
                 INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                             AND tcg.is_deleted = 0
                 INNER JOIN Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tcg.project_employee_id
                 INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.eor_employee_id = tch.eor_employee_id
                                                          AND cl_emp.is_deleted = 0
                 INNER JOIN Capspay.Em_Project_Employee new_proj_emp ON new_proj_emp.employee_id = cl_emp.employee_id
                                                                        AND new_proj_emp.employee_id = 0
                                                                        AND new_proj_emp.project_id = proj_emp.project_id
                                                                        AND new_proj_emp.contract_id = proj_emp.contract_id
                                                                        AND new_proj_emp.union_contract_id = proj_emp.union_contract_id
                                                                        AND new_proj_emp.schedule_id = proj_emp.schedule_id
                                                                        AND new_proj_emp.hire_location_id = proj_emp.hire_location_id
                                                                        AND new_proj_emp.wcomp_type_code = proj_emp.wcomp_type_code
                                                                        AND new_proj_emp.department_id = proj_emp.department_id
          WHERE  tch.is_deleted = 0

          UPDATE Capspay.Pr_Invoice_Sheet
          SET    eor_employee_id = @P_Target_Eor_Employee_Id
          FROM   Capspay.Pr_Invoice_Sheet ivs
                 INNER JOIN #tmp_move_timecards zz ON ivs.invoice_sheet_id = zz.invoice_sheet_id
          WHERE  ivs.is_deleted = 0
                 AND ivs.eor_employee_id = @V_Eor_Employee_Id

          UPDATE Capspay.Ps_Pay_Sheet
          SET    eor_employee_id = @P_Target_Eor_Employee_Id
          FROM   Capspay.Ps_Pay_Sheet ps
                 INNER JOIN #tmp_move_timecards zz ON ps.idpay_sheet = zz.idpay_sheet
          WHERE  ps.is_deleted = 0
                 AND ps.eor_employee_id = @V_Eor_Employee_Id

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

GO 
