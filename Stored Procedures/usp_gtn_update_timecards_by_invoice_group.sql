DROP PROCEDURE [CapsPay].[usp_gtn_update_timecards_by_invoice_group]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_update_timecards_by_invoice_group] @P_Invoice_Group_Id BIGINT,
                                                                      @P_User_Id          INT
AS
  BEGIN
      SET Nocount ON;
      --SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Due_Date DATE

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_User_Id IS NULL
            RETURN;

          --
          --
          SET @V_Due_Date = format(GETDATE(), 'yyyy-MM-dd')

          SELECT     @V_Due_Date = MAX(pb.Due_date)
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.Invoice_id
                                             AND inv.is_deleted = 0
                                             AND pb.Is_deleted = 0
                                             AND inv.invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Pr_Invoice_Group
          SET    due_date = COALESCE(@V_Due_Date, format(GETDATE(), 'yyyy-MM-dd'))
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          --
          UPDATE Capspay.Tc_Timecard_Header
          SET    resident_geocode = addr.Addr_Geocode,
                 updated_on = GETDATE(),
                 update_count = tch.update_count + 1,
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Header tch,
                 Capspay.Em_Project_Employee proj_emp,
                 Capspay.Em_Employee cl_emp,
                 Capspay.Eo_Eor_Employee_Address addr,
                 Capspay.Ps_Pay_Sheet ps
          WHERE  tch.project_employee_id = proj_emp.project_employee_id
                 AND tch.is_deleted = 0
                 AND proj_emp.employee_id = cl_emp.employee_id
                 AND cl_emp.eor_employee_id = addr.eor_employee_id
                 AND ps.eor_employee_id = cl_emp.eor_employee_id
                 AND addr.Addr_Type = 'P'
                 AND addr.is_deleted = 0
                 AND tch.resident_geocode IS NULL
                 AND tch.pay_sheet_id = ps.pay_sheet_id
                 AND ps.invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Ps_Pay_Sheet
          SET    pay_date = COALESCE(invg.pay_date, invg.due_date),
                 pay_year = format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'),
                 pay_year_month = format(COALESCE(invg.pay_date, invg.due_date), 'yyyyMM'),
                 pay_period_d = concat(format(COALESCE(invg.pay_date, invg.due_date), 'yyyyMM'), DATEPART(Day, COALESCE(invg.pay_date, invg.due_date))),
                 pay_period_w = concat(format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'), RIGHT('0'
                                                                                                     + CAST(DATEPART(Week, COALESCE(invg.pay_date, invg.due_date)) AS VARCHAR), 2)),
                 pay_period_bw = concat(format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'), RIGHT('0'
                                                                                                      + CAST(FLOOR(DATEPART(Week, COALESCE(invg.pay_date, invg.due_date))/2) + DATEPART(Week,
                                                                                                      COALESCE(invg.pay_date,
                                                                                                      invg.due_date)) % 2
                                                                                                                      AS VARCHAR), 2)),
                 pay_period_sm = concat(format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'), RIGHT('0' + CAST (CASE WHEN DATEPART(Day, COALESCE(invg.pay_date, invg.due_date)) <= 15
                                                                                                      THEN((MONTH(COALESCE(invg.pay_date,
                                                                                                                      invg.due_date))*2) -1) ELSE(MONTH(COALESCE(invg.pay_date, invg.due_date))*2)
                                                                                                                                                                                     END
                                                                                                                                                                                     AS VARCHAR), 2)),
                 pay_period_m = format(COALESCE(invg.pay_date, invg.due_date), 'yyyyMM'),
                 pay_period_q = concat(format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'), RIGHT('0'
                                                                                                     + CAST(DATEPART(Quarter, COALESCE(invg.pay_date, invg.due_date)) AS VARCHAR), 2)),
                 pay_period_sa = concat(format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'), RIGHT('0' + (CASE
                                                                                                               WHEN MONTH(COALESCE(invg.pay_date, invg.due_date)) < 7 THEN
                                                                                                                 1
                                                                                                               ELSE
                                                                                                                 2
                                                                                                             END), 2))
          FROM   Capspay.Ps_Pay_Sheet ps,
                 Capspay.Pr_Invoice_Group invg
          WHERE  ps.invoice_group_id = invg.invoice_group_id
                 AND ps.invoice_group_id = @P_Invoice_Group_Id

          --Updating paper less flag for pay sheets
          UPDATE Capspay.Ps_Pay_Sheet
          SET    is_paper_less = 1
          FROM   Capspay.Ps_Pay_Sheet ps
                 JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                     AND emp.is_deleted = 0
                 JOIN Capspay.Eo_Eor_Employee_Payment emp_p ON emp_p.eor_employee_id = emp.eor_employee_id
                                                               AND emp_p.is_deleted = 0
          WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                 AND emp.is_direct_deposit = 1
                 AND emp_p.is_paperless_check_stub = 1

          UPDATE Capspay.Pr_Invoice_Sheet
          SET    pay_date = COALESCE(invg.pay_date, invg.due_date),
                 pay_year = format(COALESCE(invg.pay_date, invg.due_date), 'yyyy'),
                 pay_year_month = format(COALESCE(invg.pay_date, invg.due_date), 'yyyyMM')
          FROM   Capspay.Pr_Invoice_Sheet ins,
                 Capspay.Pr_Invoice inv,
                 Capspay.Pr_Invoice_Group invg
          WHERE  ins.invoice_id = inv.invoice_id
                 AND inv.invoice_group_id = invg.invoice_group_id
                 AND invg.invoice_group_id = @P_Invoice_Group_Id

          --
          IF OBJECT_ID('tempdb..#tmp_tc_timecard_header_ids') IS NOT NULL
            DROP TABLE #tmp_tc_timecard_header_ids;

          SELECT DISTINCT
                 tch.Timecard_Header_Id,
                 ps.Pay_Sheet_Id
          INTO   #tmp_tc_timecard_header_ids
          FROM   Capspay.Pr_Invoice_Group ig,
                 Capspay.Ps_Pay_Sheet ps,
                 Capspay.Pr_Invoice inv,
                 Capspay.Pa_Batch pb,
                 Capspay.Em_Project_Employee proj_emp,
                 Capspay.Em_Employee cl_emp,
                 Capspay.Tc_Timecard_Header tch,
                 Capspay.Tc_Timecard_Gross tcg
          WHERE  ig.invoice_group_id = ps.invoice_group_id
                 AND ps.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND ig.invoice_group_id = inv.invoice_group_id
                 AND inv.is_deleted = 0
                 AND pb.invoice_id = inv.invoice_id
                 AND pb.is_deleted = 0
                 AND tch.batch_id = pb.batch_id
                 AND tch.is_deleted = 0
                 AND proj_emp.project_employee_id = tch.project_employee_id --AND proj_emp.Is_Deleted = 0
                 AND proj_emp.employee_id = cl_emp.employee_id
                 AND cl_emp.eor_employee_id = ps.eor_employee_id
                 AND cl_emp.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tch.timecard_header_id = tcg.timecard_header_id
                 AND tcg.is_deleted = 0
                 AND ig.invoice_group_id = @P_Invoice_Group_Id
                 AND COALESCE(tch.pay_sheet_id, 0) != ps.Pay_Sheet_Id

          UPDATE Capspay.Tc_Timecard_Header
          SET    pay_sheet_id = zz.pay_sheet_id
          FROM   Capspay.Tc_Timecard_Header tch,
                 #tmp_tc_timecard_header_ids zz
          WHERE  tch.timecard_header_id = zz.timecard_header_id

          --UPDATE Capspay.Tc_Timecard_Gross
          --SET    pay_sheet_id = zz.pay_sheet_id
          --FROM   Tc_Timecard_Gross tcg,
          --       #tmp_tc_timecard_header_ids zz
          --WHERE  tcg.timecard_header_id = zz.timecard_header_id
          --       AND tcg.is_deleted = 0

          IF OBJECT_ID('tempdb..#tmp_tc_timecard_header_ids') IS NOT NULL
            DROP TABLE #tmp_tc_timecard_header_ids;

          IF OBJECT_ID('tempdb..#zz_pay_card_employees') IS NOT NULL
            DROP TABLE #zz_pay_card_employees;

          --SELECT DISTINCT
          --       tcg.timecard_header_id,
          --       cl_emp.eor_employee_id AS eor_employee_id
          --INTO   #zz_pay_card_employees
          --FROM   CapsPay.Pr_Invoice inv
          --       INNER JOIN CapsPay.Pa_Batch pb ON inv.Invoice_Id = pb.Invoice_Id
          --                                  AND inv.Is_Deleted = 0
          --                                  AND pb.Is_Deleted = 0
          --                                  AND inv.Invoice_Group_Id = @P_Invoice_Group_Id
          --       INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.Batch_Id = tch.Batch_Id
          --                                    AND tch.Is_Deleted = 0
          --       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
          --                                           AND tcg.Is_Deleted = 0
          --       INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tcg.Project_Employee_Id
          --                                            AND proj_emp.Is_Deleted = 0
          --       INNER JOIN CapsPay.Em_Employee cl_emp ON proj_emp.Employee_Id = cl_emp.Employee_Id
          --                                    AND cl_emp.Is_Deleted = 0
          --                                    AND cl_emp.eor_employee_id IS NOT NULL
          --WHERE  COALESCE(tcg.eor_employee_id, 0) != COALESCE(tch.eor_employee_id, cl_emp.eor_employee_id)
          ----
          --UPDATE pc_pay_card_gross
          --SET    eor_employee_id = zz.eor_employee_id
          --FROM   pc_pay_card_gross pcg,
          --       #zz_pay_card_employees zz
          --WHERE  tcg.idPay_card = zz.idPay_card
          --       AND COALESCE(tcg.eor_employee_id, 0) != zz.eor_employee_id
          --       AND tcg.Is_Deleted = 0
          --     
          IF OBJECT_ID('tempdb..#zz_pay_card_employees') IS NOT NULL
            DROP TABLE #zz_pay_card_employees;

          IF OBJECT_ID('tempdb..#zz_pay_card_gl') IS NOT NULL
            DROP TABLE #zz_pay_card_gl;

          SELECT          ps.invoice_group_id,
                          tcg.timecard_gross_id,
                          tch.Timecard_Header_Id,
                          ps.pay_sheet_id,
                          et.employee_type,
                          IIF(et.Employee_Type_Id=2,1,0) AS is_corp,
                          tcg.rev_mask AS pcg_rev_mask,
                          tcg.exp_mask AS pcg_exp_mask,
                          CASE
                            WHEN et.Employee_Type_Id<>2 THEN
                              pt.rev_mask
                            ELSE
                              pt.rev_mask_corp
                          END AS pt_rev_mask,
                          CASE
                            WHEN et.Employee_Type_Id<>2 THEN
                              pt.exp_mask
                            ELSE
                              pt.exp_mask_corp
                          END AS pt_exp_mask
          INTO            #zz_pay_card_gl
          FROM            Capspay.Ps_Pay_Sheet ps
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.invoice_group_id = @P_Invoice_Group_Id
                                                            AND ps.is_deleted = 0
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.Timecard_Header_Id
                                                                        AND tcha.is_deleted = 0
                                                                        AND ISNULL(tcha.is_negative_adjustment,0) = 0
                                                                        AND tcha.is_check_reissue = 0
          INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tcg.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = ps.eor_employee_id
          INNER JOIN      Capspay.Aa_Employee_Type et ON eo.employee_type_id = et.employee_type_id
          INNER JOIN      Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
          WHERE           COALESCE(tcg.rev_mask, '') != CASE
                                                          WHEN et.Employee_Type_Id<>2 THEN
                                                            pt.rev_mask
                                                          ELSE
                                                            pt.rev_mask_corp
                                                        END
                           OR COALESCE(tcg.exp_mask, '') != CASE
                                                              WHEN et.Employee_Type_Id<>2 THEN
                                                                pt.exp_mask
                                                              ELSE
                                                                pt.exp_mask_corp
                                                            END

          --
          UPDATE Capspay.Tc_Timecard_Gross
          SET    rev_mask = zz.pt_rev_mask,
                 exp_mask = zz.pt_exp_mask
          FROM   Capspay.Tc_Timecard_Gross pcg,
                 #zz_pay_card_gl zz
          WHERE  tcg.Timecard_gross_id = zz.timecard_gross_id

          --UPDATE pc_pay_card
          --SET    is_corp = zz.is_corp
          --FROM   pc_pay_card pc,
          --       #zz_pay_card_gl zz
          --WHERE  tch.idPay_Card = zz.idPay_card
          IF OBJECT_ID('tempdb..#zz_pay_card_gl') IS NOT NULL
            DROP TABLE #zz_pay_card_gl;
      END Try

      BEGIN Catch
          THROW;
      END Catch

      --     
      --	
      --	
      IF OBJECT_ID('tempdb..#tmp_tc_timecard_header_ids') IS NOT NULL
        DROP TABLE #tmp_tc_timecard_header_ids;

      IF OBJECT_ID('tempdb..#zz_pay_card_employees') IS NOT NULL
        DROP TABLE #zz_pay_card_employees;

      IF OBJECT_ID('tempdb..#zz_pay_card_gl') IS NOT NULL
        DROP TABLE #zz_pay_card_gl;
  END

Go