SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_eor_tax_get_net_and_recoup]
    @P_Invoice_Group_Id BIGINT,
    @P_Pay_Sheet_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      --
      -- Description: Returns a single row with the net amount and recoup amount (if any)
      --              created in the current invoice group for a single pay-sheet.  
      --              Also returns the ids of the employee deduction and offsetting timecard 
      --              deduction for the recoup (if any). 
      --
      -- --------------------------------------------------------------------------------
      --
        SELECT  TOP 1 
			 psps.pay_sheet_id AS paySheetId,
                psps.invoice_group_id AS invoiceGroupId,
                psps.net_amount AS netAmount,
                COALESCE(recDed.amount, 0) AS recoupAmount,
                COALESCE(recDed.eor_employee_deduction_id, NULL) AS eorEmployeeDeductionId,
                COALESCE(recDed.timecard_deduction_id, 0) AS timecardDeductionId,
                COALESCE(td1.timecard_header_id, tch1.timecard_header_id, 0) AS timecardHeaderId,
                tch1.isAdjustmentBatch AS isAdjustmentBatch
        FROM    Capspay.Ps_Pay_Sheet psps
                INNER JOIN Capspay.Pr_Invoice_Group ig ON psps.invoice_group_id = ig.invoice_group_id
                                                          AND ig.is_finalized = 1
                                                          AND ig.is_sent_to_accounting = 0
                                                          AND psps.is_deleted = 0
                                                          AND ig.is_deleted = 0
                                                          AND psps.pay_sheet_id = @P_Pay_Sheet_Id
                LEFT OUTER JOIN ( SELECT    ps.pay_sheet_id,
                                            tch.timecard_header_id AS timecard_header_id,
                                            IIF(ba.batch_type = 'Adjustment', 1, 0) AS isAdjustmentBatch
                                  FROM      Capspay.Ps_Pay_Sheet ps
                                            INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                              AND ps.pay_sheet_id = @P_Pay_Sheet_Id
                                                              AND ps.is_deleted = 0
                                                              AND tch.is_deleted = 0
                                            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                              AND tcha.is_deleted = 0
                                                              AND ISNULL(tcha.is_negative_adjustment,
                                                              0) = 0
                                            INNER JOIN Capspay.Pa_Batch ba ON tch.batch_id = ba.batch_id
                                                              AND ba.is_deleted = 0
                                  WHERE     ps.invoice_group_id = @P_Invoice_Group_Id
                                  GROUP BY  ps.pay_sheet_id,
                                            tch.timecard_header_id,
                                            IIF(ba.batch_type = 'Adjustment', 1, 0)
                                ) tch1 ON psps.pay_sheet_id = tch1.pay_sheet_id
                LEFT OUTER JOIN ( SELECT    ps.pay_sheet_id,
                                            SUM(ed.cap_lifetime_amt) AS amount,
                                            ed.eor_employee_deduction_id AS eor_employee_deduction_id,
                                            td.timecard_deduction_id AS timecard_deduction_id
                                  FROM      Capspay.Ps_Pay_Sheet ps
                                            INNER JOIN Capspay.Eo_Eor_Employee_Deduction ed ON ps.eor_employee_id = ed.eor_employee_id
                                                              AND ps.pay_sheet_id = @P_Pay_Sheet_Id
                                                              AND ed.is_deleted = 0
                                                              AND ISNULL(ed.is_active, 0) = 0
                                                              AND ed.invoice_group_id = ps.invoice_group_id
                                            INNER JOIN Capspay.Pr_Deduction_Type dte ON ed.deduction_type_id = dte.deduction_type_id
                                                              AND dte.Is_Active = 1
															  AND dte.is_deleted = 0
                                                              AND dte.deduction_type IN (
                                                              'REC' )
                                            INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                              AND ps.is_deleted = 0
                                                              AND tch.is_deleted = 0
                                            INNER JOIN Capspay.Tc_Timecard_Deduction td ON td.timecard_header_id = tch.timecard_header_id
                                                              AND td.is_deleted = 0
                                                              AND td.amount = ed.cap_lifetime_amt
                                                              * -1
                                            INNER JOIN Capspay.Pr_Deduction_Type dt ON td.deduction_type_id = dt.deduction_type_id
                                                              AND dt.Is_Active = 1
															  AND dt.is_deleted = 0
                                                              AND dt.deduction_type IN (
                                                              'OSET' )
                                  WHERE     ps.invoice_group_id = @P_Invoice_Group_Id
                                  GROUP BY  ps.pay_sheet_id,
                                            ed.eor_employee_deduction_id,
                                            td.timecard_deduction_id
                                ) recDed ON psps.pay_sheet_id = recDed.pay_sheet_id
                LEFT OUTER JOIN CapsPay.Tc_Timecard_Deduction td1 ON recDed.timecard_deduction_id = td1.timecard_deduction_id
        WHERE   psps.is_deleted = 0
                AND psps.invoice_group_id = @P_Invoice_Group_Id;
    END;

GO
