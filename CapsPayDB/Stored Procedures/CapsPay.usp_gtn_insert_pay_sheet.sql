SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

-- =============================================
-- Author:		Patil
-- Create date: <4/27/2016
-- Description:	Insert PS_PAY_SHEET AND PR_INVOICE_SHEET
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_gtn_insert_pay_sheet]
  -- Add the parameters for the stored procedure here
  @P_Invoice_Group_Id BIGINT,
  @P_Pay_Date         DATE,
  @P_User_Id          INT
AS
  BEGIN
      SET NOCOUNT ON;
	  
	  If exists(
		SELECT   1
		FROM     CapsPay.Pa_Batch pb
					INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
																AND tch.Is_Deleted = 0
					INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
														AND proj.Is_Deleted = 0
					INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
															AND emp.Is_Deleted = 0
					INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
					LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
					join capspay.pr_invoice inv on inv.invoice_id=pb.invoice_id and inv.is_deleted=0
		WHERE    inv.invoice_group_id=@P_Invoice_Group_Id
		AND pb.Is_Deleted=0 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
		--AND ISNULL(pb.Batch_Type,'') IN ('Adjustment','Reissue-Checks')
		GROUP BY empm.SSN ,
					empm.First_Name ,
					empm.Last_Name ,
					emp.Eor_Employee_Id
		HAVING   COUNT(DISTINCT
							COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = ''  or tch.pay_freq='0.00',
										NULL ,
										tch.Pay_Freq), proj.Pay_Frequency, emp.Pay_Frequency)
						) > 1)
		Begin
			Return;
		END

		IF OBJECT_ID('tempdb..#tmp_employee_pf') IS NOT NULL
			DROP TABLE #tmp_employee_pf;

		CREATE TABLE #tmp_employee_pf
			(
				Eor_Employee_Id BIGINT PRIMARY KEY ,
				Pay_Frequency VARCHAR(20) NULL
			);

		INSERT INTO #tmp_employee_pf
            SELECT DISTINCT emp.Eor_Employee_Id ,
                   COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = '' or tch.pay_freq='0.00',
                                NULL ,
                                tch.Pay_Freq), proj.Pay_Frequency, emp.Pay_Frequency) AS Pay_Frequency
            FROM   CapsPay.Pr_Invoice_Group ig
                   JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                  AND inv.Is_Deleted = 0
                   JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                               AND pb.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                   AND pb.Is_Deleted = 0
                   JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                          AND tch.Is_Deleted = 0
                   JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                                       AND emp.Is_Deleted = 0
                   LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                           AND tcha.Is_Deleted = 0
            WHERE  ig.Is_Deleted = 0
                   AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
                   AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0;

		INSERT INTO #tmp_employee_pf
		SELECT distinct tch.Eor_Employee_Id,NULL
		FROM   CapsPay.Pr_Invoice_Group ig
				JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
												AND inv.Is_Deleted = 0
				JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
											AND pb.Is_Deleted = 0
				JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
														AND tch.Is_Deleted = 0
				LEFT JOIN #tmp_employee_pf empf ON empf.Eor_Employee_Id = tch.Eor_Employee_Id
				WHERE empf.Eor_Employee_Id IS NULL AND ig.Is_Deleted=0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id;

		UPDATE pf SET pf.Pay_Frequency=COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = ''  or tch.pay_freq='0.00',
										NULL ,
										tch.Pay_Freq), proj.Pay_Frequency, emp.Pay_Frequency)
		FROM CapsPay.Pr_Invoice_Group ig
		JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
		JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
		JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
		JOIN #tmp_employee_pf pf ON pf.Eor_Employee_Id = tch.Eor_Employee_Id
		JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
		JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id AND emp.Is_Deleted=0
		WHERE pf.Pay_Frequency IS NULL AND ig.Invoice_Group_Id=@P_Invoice_Group_Id

		IF OBJECT_ID('tempdb..#emp_fed_id') IS NOT NULL
		DROP TABLE #emp_fed_id

		CREATE TABLE #emp_fed_id
		(Eor_Employee_W4_Fed_Id BIGINT,
		 Eor_Employee_Id BIGINT,
		 Effective_DATE DATE);

		INSERT INTO #emp_fed_id(Eor_Employee_W4_Fed_Id,Eor_Employee_Id, Effective_DATE)
		EXEC CapsPay.usp_eor_employee_w4_fed_details @P_Invoice_Group_Id,NULL,NULL,@P_Pay_Date;

      INSERT INTO Capspay.Ps_Pay_Sheet
                  (invoice_group_id,
                   eor_employee_id,
                   employee_type_id,
                   pay_date,
                   state_w4_effective_date,
                   pay_year,
                   pay_year_month,
                   pay_period_d,
                   pay_period_w,
                   pay_period_bw,
                   pay_period_sm,
                   pay_period_m,
                   pay_period_q,
                   pay_period_sa,
                   project_employee_id,
                   ssn,
                   eor_loan_out_corp_id,
                   is_pay_to_agent,
                   agent_id,
                   pay_frequency,
                   last_name,
                   first_name,
                   middle_initial,
                   payee,
                   eor_employee_address_res_id,
                   eor_employee_address_mail_id,
                   eor_employee_w4_fed_id,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by,
                   is_paper_less,
                   check_memo)
      SELECT     DISTINCT
                 ig.invoice_group_id AS invoiceGroupId,
                 tch.eor_employee_id AS eorEmployeeId,
                 emp.employee_type_id,
                 @P_Pay_Date,
                 emp_w4_fed.effective_date,
                 DATEPART(Yyyy, @P_Pay_Date) AS pay_year,
                 concat(DATEPART(Yyyy, @P_Pay_Date), format(DATEPART(MONTH, @P_Pay_Date), '00')) AS payYearMonth,
                 DATEPART(Yyyy, @P_Pay_Date) * 1000 + DATEPART(Dd, @P_Pay_Date) AS payPeriodDay,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Wk, @P_Pay_Date) AS payPeriodWeek,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + FLOOR(DATEPART(Wk, @P_Pay_Date) / 2) + DATEPART(Wk, @P_Pay_Date) % 2 AS payPeriodBw,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                       WHEN DATEPART(Dd, @P_Pay_Date) <= 15 THEN
                                                         ((DATEPART(Mm, @P_Pay_Date) * 2) - 1)
                                                       ELSE
                                                         (DATEPART(Mm, @P_Pay_Date) * 2)
                                                     END AS payPeriodSm,
                 concat(DATEPART(Yyyy, @P_Pay_Date), DATEPART(MONTH, @P_Pay_Date)) AS payPeriodMonth,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + DATEPART(Qq, @P_Pay_Date) AS payPeriodQ,
                 DATEPART(Yyyy, @P_Pay_Date) * 100 + CASE
                                                       WHEN DATEPART(Mm, @P_Pay_Date) < 7 THEN
                                                         1
                                                       ELSE
                                                         2
                                                     END AS payPeriodSa,
                 NULL AS projectEmployeeId,
                 emp_m.ssn,
                 emp.eor_loan_out_corp_id,
                 emp.is_pay_to_agent,
                 emp.agent_id,

                 CASE
                   WHEN bat.batch_type = 'Extras' THEN
                     emppf.Pay_Frequency
                   ELSE
                      (CASE
                        WHEN emppf.Pay_Frequency = 'Bi-Weekly' THEN
                          'BW'
                        WHEN emppf.Pay_Frequency = 'Monthly' THEN
                          'M'
                        WHEN emppf.Pay_Frequency = 'Semi-Mthly' THEN
                          'SM'
                        WHEN emppf.Pay_Frequency = 'Weekly'
                              OR emppf.Pay_Frequency = 'W' THEN
                          'W'
                        ELSE
                          emppf.Pay_Frequency
                      END)
                 END,
                 emp_m.last_name,
                 emp_m.first_name,
                 emp_m.middle_initial,
                 iif(emp.employee_type_id = 2, concat(isnull(Loc_corp.corp_name, ''), ' /FSO ', emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name),
                 concat(emp_m.first_name, ' ', emp_m.middle_initial, ' ', emp_m.last_name)) AS payee,
                 emp_addr_res.eor_employee_address_id,
                 emp_addr_mail.eor_employee_address_id,
                 emp_w4_fed.eor_employee_w4_fed_id,
                 0,
                 0,
                 GETDATE(),
                 GETDATE(),
                 @P_User_Id,
                 0,
                 emp.check_memo
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
	  INNER JOIN  Capspay.Cl_Project proj ON bat.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr_res ON emp_addr_res.eor_employee_id = emp.eor_employee_id
                                                                 AND emp_addr_res.addr_type = 'P'
                                                                 AND emp_addr_res.is_latest = 1
                                                                 AND emp_addr_res.is_deleted = 0
                                                                 AND emp_addr_res.effective_date = (SELECT MAX(addr1.effective_date)
                                                                                                    FROM   Capspay.Eo_Eor_Employee_Address addr1
                                                                                                    WHERE  addr1.is_latest = 1
                                                                                                           AND addr1.addr_type = 'P'
                                                                                                           AND addr1.eor_employee_id = emp.eor_employee_id)
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr_mail ON emp_addr_mail.eor_employee_id = emp.eor_employee_id
                                                                  AND emp_addr_mail.addr_type = 'M'
                                                                  AND emp_addr_mail.is_latest = 1
                                                                  AND emp_addr_mail.is_mailing_active = 1
                                                                  AND emp_addr_mail.is_deleted = 0
                                                                  AND emp_addr_mail.effective_date = (SELECT MAX(addr2.effective_date)
                                                                                                      FROM   Capspay.Eo_Eor_Employee_Address addr2
                                                                                                      WHERE  addr2.is_latest = 1
                                                                                                             AND addr2.addr_type = 'M'
                                                                                                             AND addr2.eor_employee_id = emp.eor_employee_id)
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc_corp ON loc_corp.eor_loan_out_corp_id = emp.eor_loan_out_corp_id
                                                          AND loc_corp.is_deleted = 0
      LEFT JOIN  #emp_fed_id emp_w4_fed ON emp_w4_fed.eor_employee_id = emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0		
      INNER JOIN #tmp_employee_pf emppf ON emppf.Eor_Employee_Id = emp.Eor_Employee_Id
	  WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                 AND ig.is_deleted = 0
                 AND tch.eor_employee_id IS NOT NULL

      -- Insert PR_INVOICE_SHEET
      INSERT INTO Capspay.Pr_Invoice_Sheet
                  (invoice_id,
                   pay_date,
                   pay_year,
                   pay_year_month,
                   project_employee_id,
                   eor_employee_id,
                   is_error,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     inv.invoice_id AS invoiceId,
                 @P_Pay_Date,
                 DATEPART(Yyyy, @P_Pay_Date) AS pay_year,
                 concat(DATEPART(Yyyy, @P_Pay_Date), format(DATEPART(MONTH, @P_Pay_Date), '00')) AS payYearMonth,
                 tch.project_employee_id AS projectEmployeeId,
                 COALESCE(tch.eor_employee_id, em.eor_employee_id) AS eorEmployeeId,
                 0,
                 0,
                 0,
                 GETDATE(),
                 GETDATE(),
                 @P_User_Id
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                         AND bat.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
                                                    AND epe.is_deleted = 0
      INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
                                           AND em.is_deleted = 0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                 AND em.eor_employee_id IS NOT NULL
      GROUP      BY
        inv.invoice_id,
        tch.project_employee_id,
        COALESCE(tch.eor_employee_id, em.eor_employee_id)

      -- Update TC_HEADER TABLE 
      UPDATE Capspay.Tc_Timecard_Header
      SET    pay_sheet_id = sheet.pay_sheet_id
      FROM   Capspay.Pr_Invoice_Group ig
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                          AND tch.eor_employee_id = sheet.eor_employee_id
      -- INNER JOIN Capspay.Em_Project_Employee epe ON epe.project_employee_id = tch.project_employee_id
      -- INNER JOIN Capspay.Em_Employee em ON em.employee_id = epe.employee_id
      WHERE  ig.is_deleted = 0
             AND sheet.is_deleted = 0
             AND inv.is_deleted = 0
             AND pb.is_deleted = 0
             AND tch.is_deleted = 0
             -- AND epe.is_deleted = 0
             -- AND em.is_deleted = 0
             AND ig.invoice_group_id = @P_Invoice_Group_Id
			 
    	INSERT CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State
		   (eor_employee_w4_state_id,
			pay_sheet_id,
			eor_employee_id,
			state,
			effective_date,
			internal_param_name,
			value,
			Is_Deleted)
	SELECT     estate.eor_employee_w4_state_id,
			   sheet.pay_sheet_id,
			   sheet.eor_employee_id,
			   estate.state,
			   estate.Effective_Date,
			   estate.internal_param_name,
			   estate.value,
			   0
	FROM       Capspay.Pr_Invoice_Group ig
	INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
	INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
	INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
	INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
												 AND tch.eor_employee_id = sheet.eor_employee_id
	LEFT JOIN Capspay.Eo_Eor_Employee_W4_State estate ON estate.eor_employee_id = sheet.eor_employee_id
														  AND estate.is_deleted = 0
	WHERE      ig.is_deleted = 0
			   AND sheet.is_deleted = 0
			   AND inv.is_deleted = 0
			   AND pb.is_deleted = 0
			   AND tch.is_deleted = 0
			   AND ig.invoice_group_id = @P_Invoice_Group_Id 

	UPDATE ps SET ps.State_W4_Effective_Date=w4ps.Effective_Date
	FROM CapsPay.Ps_Pay_Sheet ps
	JOIN CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State w4ps ON w4ps.Pay_sheet_id = ps.Pay_Sheet_Id AND w4ps.Is_Deleted=0
	WHERE ps.Invoice_Group_Id=@P_Invoice_Group_Id;

      --Update tc_expense pay_type flags;
      UPDATE Capspay.Tc_Expense
      SET    is_vacation = Pt.is_vacation,
             is_taxable = Pt.is_taxable,
             is_expense = Pt.is_expense,
             is_multiple = Pt.is_multiple,
             is_holiday = Pt.is_holiday,
             is_fringeable = Pt.is_fringeable,
             is_compable = Pt.is_compable,
             is_usage = Pt.is_usage,
             is_misc = Pt.is_misc,
             is_feesable = Pt.is_feesable,
             is_commissionable = Pt.is_commissionable,
             is_supplemental_pay = Pt.is_supplemental_pay,
             exp_mask = Pt.exp_mask,
             exp_mask_corp = Pt.exp_mask_corp,
             rev_mask = Pt.rev_mask,
             rev_mask_corp = Pt.rev_mask_corp,
             pay_type_id = pt.pay_type_id
      FROM   Capspay.Pr_Invoice_Group ig
             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
             INNER JOIN Capspay.Tc_Expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
                                                  AND Tce.is_deleted = 0
             INNER JOIN Capspay.As_Expense_Definition expense_def ON Tce.expense_definition_id = Expense_def.expense_definition_id
                                                                     AND Expense_def.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
                                                  AND Pt.is_deleted = 0
      WHERE  ig.is_deleted = 0
             AND ig.invoice_group_id = @P_Invoice_Group_Id

      --Update tc_otherpay pay_type flags;
      UPDATE Capspay.Tc_Other_Pay
      SET    is_vacation = Pt.is_vacation,
             is_taxable = Pt.is_taxable,
             is_expense = Pt.is_expense,
             is_multiple = Pt.is_multiple,
             is_holiday = Pt.is_holiday,
             is_fringeable = Pt.is_fringeable,
             is_compable = Pt.is_compable,
             is_usage = Pt.is_usage,
             is_misc = Pt.is_misc,
             is_feesable = Pt.is_feesable,
             is_commissionable = Pt.is_commissionable,
             is_supplemental_pay = Pt.is_supplemental_pay,
             exp_mask = Pt.exp_mask,
             exp_mask_corp = Pt.exp_mask_corp,
             rev_mask = Pt.rev_mask,
             rev_mask_corp = Pt.rev_mask_corp,
             pay_type_id = pt.pay_type_id
      FROM   Capspay.Pr_Invoice_Group ig
             INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
             INNER JOIN Capspay.Tc_Other_Pay tco ON Tch.timecard_header_id = tco.timecard_header_id
                                                    AND tco.is_deleted = 0
             INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON tco.other_pay_definition_id = other_pay_def.other_pay_definition_id
                                                                         AND other_pay_def.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type pt ON other_pay_def.am_pay_code = Pt.pay_type
                                                  AND Pt.is_deleted = 0
      WHERE  ig.is_deleted = 0
             AND ig.invoice_group_id = @P_Invoice_Group_Id
  END