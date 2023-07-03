SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO
Create PROCEDURE [CapsPay].[usp_Insert_Data_Eor_Tax] @P_Invoice_Group_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
            RETURN;

        BEGIN TRANSACTION; 
        
        INSERT INTO CapsPay.Ps_Eor_Tax
        (
            Timecard_Header_Id,
            Tax_Type_Id,
            State_W4_Effective_Date,
            Is_Employee_Tax,
            Is_Supplemental_Pay,
            Is_Pending,
            Country,
            State,
            Amount,
            Amount_Calculated_On,
            Taxable_Amount,
            Tax_Rate,
            Geocode,
            Pay_Year_Month,
            Orig_Pay_Year_Month,
            Tax_Type,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By,
            Timecard_Header_Void_Id,
            Is_Courtesy_Tax,
            Is_Tax_Relief
        )
        SELECT tch.Timecard_Header_Id,
               tbt.Tax_Type_Id,
               ps.State_W4_Effective_Date,
               0 AS Is_Employee_Tax,
               0 AS Is_Supplemental_Pay,
               0 AS Is_Pending,
               tbt.Country,
               tbt.Work_State,
               tbt.Amount,
               tbt.Amount_Billed_On AS Amount_Calculated_On,
               tbt.Taxable_Amount,
               tbt.Tax_Rate,
               NULL AS Geocode,
               ps.Pay_Year_Month,
               NULL AS Orig_Pay_Year_Month,
               tbt.Tax_Type,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Created_On,
               GETDATE() AS Updated_On,
               tbt.Updated_By,
               tch.Timecard_Header_Adjusted_From_Id AS Timecard_Header_Void_Id,
               0 AS Is_Courtesy_Tax,
               0 AS Is_Tax_Relief
        FROM CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
            INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tbt WITH (NOLOCK)
                ON tch.Timecard_Header_Id = tbt.Timecard_Header_Id
                   AND tbt.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
			AND tcha.Is_Deleted=0
        WHERE tbt.Tax_Type = '36-000-0000-ER_POP-008'
		AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
              AND ps.Invoice_Group_Id = @P_Invoice_Group_Id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
