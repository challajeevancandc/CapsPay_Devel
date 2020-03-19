CREATE PROCEDURE [CapsPay].[usp_get_day_fringe_data] @P_Timecard_Header_Id BIGINT,
                                                     @P_WorkDate           DATE,
                                                     @P_Client_Id          INT,
                                                     @P_Fringe_Line_Id     INT
AS
  BEGIN
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;

      SELECT    tcd.g_date AS workDate,
                SUM(tcf.fringe_amount) AS fringeAmount,
                tcf.multiplier_code,
				tcf.fr_fringe_line_id,
                tch.timecard_header_id AS timecardHeaderId
      FROM      CapsPay.Tc_Fringe tcf
      JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcf.timecard_header_id
                                                  AND tch.is_deleted = 0
      JOIN      CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                               AND tcd.is_deleted = 0
      JOIN      CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                           AND ps.is_deleted = 0
      JOIN      CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                 AND invg.is_deleted = 0
      JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                       AND pb.is_deleted = 0
      JOIN      CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                           AND proj.is_deleted = 0
      JOIN      CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                        AND cl.is_deleted = 0
      JOIN      CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                               AND emp.is_deleted = 0
      LEFT JOIN CapsPay.Tc_Timecard_Header tchadj ON tchadj.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                     AND tchadj.is_deleted = 0
      LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                              AND tcha.is_deleted = 0
      WHERE     tcf.is_deleted = 0
                AND (invg.is_checks_printed = 1)
                AND tcd.g_date = @P_WorkDate
                AND tch.eor_employee_id = (SELECT TOP 1 eor_employee_id
                                           FROM   CapsPay.Tc_Timecard_Header
                                           WHERE  timecard_header_id = @P_Timecard_Header_Id)
                AND cl.client_id = @P_Client_Id
                AND tcf.fr_fringe_line_id = @P_Fringe_Line_Id
                AND tch.timecard_header_id != @P_Timecard_Header_Id
                AND tchadj.timecard_header_id IS NULL
                AND isnull(tcha.is_negative_adjustment, 0) = 0
      GROUP     BY
        tcd.g_date,
        tcf.multiplier_code,
		tcf.fr_fringe_line_id,
        tch.timecard_header_id
  END

GO 
