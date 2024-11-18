SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_gtn_get_invoice_amount_work_location_wise_for_HI_GET @P_Invoice_Group_Id BIGINT
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DROP TABLE IF EXISTS #tmp_invoice_group_id;
    CREATE TABLE #tmp_invoice_group_id
    (
        Invoice_Group_Id BIGINT,
        Work_State VARCHAR(15),
        G_Gross DECIMAL(20, 2)
    );

    INSERT INTO #tmp_invoice_group_id
    (
        Invoice_Group_Id,
        Work_State,
        G_Gross
    )
    SELECT ps.Invoice_Group_Id,
           tcg.Work_State,
           tcg.G_Gross AS gross
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0;

    INSERT INTO #tmp_invoice_group_id
    (
        Invoice_Group_Id,
        Work_State,
        G_Gross
    )
    SELECT ps.Invoice_Group_Id,
           tcg.Work_State,
           tcg.Expense_Amount AS gross
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.vw_Tc_Expense tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0;

    INSERT INTO #tmp_invoice_group_id
    (
        Invoice_Group_Id,
        Work_State,
        G_Gross
    )
    SELECT ps.Invoice_Group_Id,
           tcg.Work_State,
           tcg.Other_Pay_Total_Gross AS gross
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.vw_Tc_Other_Pay tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0;

    -- Execute only usp_update_invoice_total when 'HI' is not present

    IF NOT EXISTS (SELECT 1 FROM #tmp_invoice_group_id WHERE Work_State = 'HI')
    BEGIN
        EXEC CapsPay.usp_get_all_invoice_total @P_Invoice_Group_Id = @P_Invoice_Group_Id,@P_Details = null;
        --SELECT 0 AS invoiceAmount;
    END;

    -- Execute both procedures when 'HI' and other states are present

    ELSE IF EXISTS (SELECT 1 FROM #tmp_invoice_group_id WHERE Work_State = 'HI')
            AND EXISTS
         (
             SELECT 1
             FROM #tmp_invoice_group_id
             WHERE Work_State != 'HI'
         )
    BEGIN

        --EXEC CapsPay.usp_get_all_invoice_total @P_Invoice_Group_Id = @P_Invoice_Group_Id;
        --EXEC CapsPay.usp_update_invoice_total_for_HI_GET @P_Invoice_Group_Id = @P_Invoice_Group_Id;
        SELECT 0 AS invoiceAmount;
    END;

    -- Execute only usp_update_invoice_total_for_HI_GET when no 'HI' is present

    ELSE
    BEGIN
        EXEC CapsPay.usp_get_all_invoice_total @P_Invoice_Group_Id = @P_Invoice_Group_Id,@P_Details = null;

        --SELECT 0 AS invoiceAmount;
    END;
END;
