/****** Object:  StoredProcedure [CapsPay].[usp_get_void_adjustment_list]    Script Date: 1/22/2016 6:46:46 PM ******/
DROP PROCEDURE [CapsPay].[usp_get_void_adjustment_list]
GO

/****** Object:  StoredProcedure [CapsPay].[usp_get_void_adjustment_list]    Script Date: 1/22/2016 6:46:46 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_get_void_adjustment_list] (@p_SSN                   VARCHAR(10),
                                                           @p_eor_employee_id       INT,
                                                           @p_client_id             INT,
                                                           @p_project_id            INT,
                                                           @p_office_id             INT,
                                                           @p_bank_id               VARCHAR(10),
                                                           @p_invoice_group_id_from INT,
                                                           @p_invoice_group_id_to   INT,
                                                           @p_batch_id_from         INT,
                                                           @p_batch_id_to           INT,
                                                           @p_chk_num_from          INT,
                                                           @p_chk_num_To            INT,
                                                           @p_pay_date_from         VARCHAR(12),
                                                           @p_pay_date_to           VARCHAR(12),
                                                           @p_PageOffset            INT,
                                                           @p_PageLimit             INT,
                                                           @p_reissue_Chk           INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
            IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_pay_sheets
		  CREATE TABLE #tmp_pay_sheets
		  (pay_sheet_Id INT)

		  CREATE INDEX IX_tmp_pay_sheets_pay_sheet_id
            ON #tmp_pay_sheets (pay_sheet_id)

      BEGIN TRY
	     INSERT INTO       #tmp_pay_sheets
          SELECT     DISTINCT
                     ps.pay_sheet_id
          
          FROM       CapsPay.ps_pay_sheet ps
          INNER JOIN capspay.eo_eor_employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN capspay.ps_payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                              AND pp.is_deleted = 0
          INNER JOIN capspay.pr_invoice_group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN capspay.cl_project proj ON proj.project_id = pb.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN CapsPay.cl_client cl ON cl.client_id = proj.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          WHERE      (@p_SSN IS NULL
                       OR emp_m.ssn = @p_SSN)
                     AND (@p_eor_employee_id IS NULL
                           OR emp.eor_employee_id = @p_eor_employee_id)
                     AND (@p_client_id IS NULL
                           OR cl.client_id = @p_client_id)
                     AND (@p_project_id IS NULL
                           OR proj.project_id = @p_project_id)
                     AND (@p_office_id IS NULL
                           OR ig.office_id = @p_office_id)
                     AND (@p_bank_id IS NULL
                           OR ig.bank_id = @p_bank_id)
                     AND (@p_invoice_group_id_from IS NULL
                           OR ps.invoice_group_id BETWEEN @p_invoice_group_id_from AND @p_invoice_group_id_to)
                     AND (@p_batch_id_from IS NULL
                           OR pb.batch_id BETWEEN @p_batch_id_from AND @p_batch_id_to)
                     AND (@p_chk_num_from IS NULL
                           OR pp.check_number BETWEEN @p_chk_num_from AND @p_chk_num_To)
                     AND (@p_pay_date_from IS NULL
                           OR ig.pay_date BETWEEN @p_pay_date_from AND ig.pay_date)



          SELECT TOP(@p_PageLimit) *
          FROM   (SELECT     bat.project_id AS projectId,
                             ps.pay_sheet_id AS paysheetId,
                             bank.bank_no AS bankNumber,
                             bank.bank_name AS bankName,
                             pmt.min_check_number AS checkNumbersMinimum,
                             pmt.max_check_number AS checkNumbersMaximum,
                             CASE
                               WHEN (pmt.payment_type = 'D'
                                      OR ps.net_amount = 0) THEN
                                 'C'
                               ELSE
                                 RTRIM(LTRIM(pmt.payment_status))
                             END AS paymentStatus,
                             pmt.payment_type AS paymentType,
                             emp_m.ssn AS ssn,
                             emp_m.last_name AS lastName,
                             emp_m.first_name AS firstName,
                             ig.pay_date AS payDate,
                             bat.client_name AS clientName,
                             bat.proj_name AS projectName,
                             bat.min_idbatch AS batchId,
                             bat.max_idbatch AS maxBatchId,
                             bat.batch_type AS batchType,
                             ps.net_amount AS paymentAmount,
                             'PensionAdjustments' AS eorStatus,
                             row_number()
                               OVER(
                                 ORDER BY bank.bank_name, pmt.max_check_number) r_num
                  FROM       CapsPay.ps_pay_sheet ps
                  INNER JOIN #tmp_pay_sheets zz ON ps.Pay_Sheet_Id = zz.Pay_Sheet_Id
                  INNER JOIN CapsPay.pr_invoice_group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                            AND ig.Is_Deleted = 0
                  INNER JOIN CapsPay.eo_eor_employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
			   INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND emp_m.Is_Deleted=0
                  INNER JOIN CapsPay.aa_bank bank ON bank.Bank_Id = ig.Bank_Id
                  INNER JOIN(SELECT     pp.pay_sheet_id,
                                        MIN(check_number) AS min_check_number,
                                        MAX(check_number) AS max_check_number,
                                        payment_status AS payment_status,
                                        payment_type AS payment_type
                             FROM       CapsPay.ps_payment pp
                             INNER JOIN #tmp_pay_sheets zz ON zz.pay_sheet_id = pp.pay_sheet_id
                             WHERE      pp.is_deleted = 0
                                        AND pp.payment_status != 'V'
                             GROUP      BY
                              pp.pay_sheet_id,
                              payment_status,
                              payment_type) pmt ON pmt.pay_sheet_id = ps.pay_sheet_id
                                                   AND ps.is_deleted = 0
                  INNER JOIN(SELECT          tch.pay_sheet_id,
                                             MIN(tch.batch_id) AS min_idbatch,
                                             MAX(tch.batch_id) AS max_idbatch,
                                             pb.batch_type batch_type,
                                             cl.client_name AS Client_Name,
                                             proj.project_id AS project_id,
                                             proj.proj_name AS proj_name
                             FROM            CapsPay.tc_timecard_header tch
                             INNER JOIN      #tmp_pay_sheets zz ON zz.pay_sheet_id = tch.pay_sheet_id
                             INNER JOIN      CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                           AND tcha.is_negative_adjustment = 0
                                                                                           AND tcha.is_deleted = 0
                             INNER JOIN      CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                                                                    AND pb.batch_status != 'open'
                             INNER JOIN      CapsPay.cl_project proj ON proj.project_id = pb.project_id
                             INNER JOIN      CapsPay.cl_client cl ON cl.client_id = proj.client_id
                             LEFT OUTER JOIN CapsPay.tc_timecard_header tch_adj ON tch_adj.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                   AND tch_adj.is_deleted = 0
                             INNER JOIN      CapsPay.tc_timecard_header_adjustment tcha_adj ON tcha_adj.timecard_header_adjustment_id = tch_adj.timecard_header_id
                                                                                               AND tcha_adj.is_deleted = 0
                                                                                               AND tcha_adj.void_type = 'Void'
                             WHERE           (tch_adj.timecard_header_id IS NULL
                                               OR 1 = @p_reissue_Chk)
                             GROUP           BY
                              tch.pay_sheet_id,
                              pb.batch_type,
                              cl.client_name,
                              proj.project_id,
                              proj.proj_name) bat ON bat.pay_sheet_id = ps.pay_sheet_id
                  INNER JOIN CapsPay.aa_eor_status eor_status ON eor_status.eor_id = ig.eor_id
                                                                 AND eor_status.eor_year = YEAR(ig.pay_date)
                  WHERE      ps.is_deleted = 0
                             AND ps.net_amount >= 0) SWT_ALIAS
          WHERE  r_num > @p_pageOffset
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
          IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_pay_sheets
  END


GO


