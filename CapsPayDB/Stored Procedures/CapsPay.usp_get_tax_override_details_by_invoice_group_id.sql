SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_tax_override_details_by_invoice_group_id @P_Invoice_Group_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

    DROP TABLE IF EXISTS #distinctKeys;

    SELECT DISTINCT
           ps.Invoice_Group_Id AS invoiceGroupId,
           ps.Eor_Employee_Id AS eorEmployeeId,
           tch.Timecard_Header_Id AS timecardHeaderId,
           CASE
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'D' THEN
                   tch.Work_Period_D
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'W' THEN
                   tch.Work_Period_W
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'BW' THEN
                   tch.Work_Period_Bw
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'SM' THEN
                   tch.Work_Period_Sm
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'M' THEN
                   tch.Work_Period_M
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'Q' THEN
                   tch.Work_Period_Q
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'SA' THEN
                   tch.Work_Period_Sa
               WHEN COALESCE(
                                IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                emp.Pay_Frequency
                            ) = 'A' THEN
                   tch.Work_Period_A
               ELSE
                   tch.Work_Period_W
           END AS workPeriod,
           CONVERT(BIGINT, NULL) AS maxTimecardHeaderId
    INTO #distinctKeys
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0;
    WITH maxTch
    AS (SELECT d.invoiceGroupId,
               d.eorEmployeeId,
               d.workPeriod,
               MAX(d.timecardHeaderId) AS timecardHeaderId
        FROM #distinctKeys d
        GROUP BY d.invoiceGroupId,
                 d.eorEmployeeId,
                 d.workPeriod)
    UPDATE d
    SET d.maxTimecardHeaderId = mt.timecardHeaderId
    FROM #distinctKeys d
        JOIN maxTch mt
            ON mt.eorEmployeeId = d.eorEmployeeId
               AND mt.invoiceGroupId = d.invoiceGroupId
               AND mt.workPeriod = d.workPeriod;

    DROP TABLE IF EXISTS #tmp;

    SELECT d.invoiceGroupId,
           d.eorEmployeeId,
           d.maxTimecardHeaderId AS timecardHeaderId,
           MAX(tax_override.Tc_Tax_Override_Id) AS tcTaxOverrideId,
           tax_override.Tax_Type_Id AS taxTypeId,
           pt.Tax_Type AS taxType,
           SUM(tax_override.Tax_Override_Amount) AS taxOverrideAmount,
           d.workPeriod AS workPeriod
    INTO #tmp
    FROM #distinctKeys d
        JOIN CapsPay.Tc_Tax_Override tax_override
            ON tax_override.Timecard_Header_Id = d.timecardHeaderId
               AND tax_override.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type pt
            ON pt.Tax_Type_Id = tax_override.Tax_Type_Id
               AND pt.Is_Deleted = 0
    GROUP BY d.invoiceGroupId,
             d.eorEmployeeId,
             d.maxTimecardHeaderId,
             tax_override.Tax_Type_Id,
             pt.Tax_Type,
             d.workPeriod;

    SELECT t.invoiceGroupId,
           t.eorEmployeeId,
           t.timecardHeaderId,
           t.tcTaxOverrideId,
           t.taxTypeId,
           t.taxType,
           t.taxOverrideAmount,
           t.workPeriod
    FROM #tmp t
    ORDER BY t.taxTypeId;



END;