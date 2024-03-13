SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_insert_fee_batch]
    @P_Batch_Id INT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @P_Batch_Id IS NULL
            RETURN;

        BEGIN TRANSACTION;

        --  copy project batch fees to batch fee table
        IF OBJECT_ID('tempdb..#tmp_batch_fees') IS NOT NULL
            DROP TABLE #tmp_batch_fees;

        SELECT Batch_Id,
               Fee_Type_Id,
               Is_Flat_Fee_For_Batch,
               Is_Default,
               Rate,
               Amount,
               Min_Invoice_Amt,
               Min_Person_Invoice_Amt,
               Cap_Person_Invoice_Amt,
               Min_Person_Day_Invoice_Amt,
               Cap_Person_Day_Invoice_Amt,
               Min_Person_Period_Invoice_Amt,
               Cap_Person_Period_Invoice_Amt,
               Cap_Total_Invoice_Amt,
               Tk1_Val,
               Tk2_Val,
               Tk3_Val,
               Tk4_Val,
               Tk5_Val,
               Tk6_Val,
               Tk7_Val,
               Tk8_Val,
               Tk9_Val,
               Tk10_Val,
               0 AS Deleted,
               0 AS update_count,
               GETDATE() AS create_datetime,
               GETDATE() AS update_datetime,
               @P_User_Id AS update_user
        INTO #tmp_batch_fees
        FROM CapsPay.Cl_Project_Batch_Fee pbf
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Project_Id = pbf.Project_Id
                   AND pbf.Is_Deleted = 0
                   AND pbf.Effective_Date =
                   (
                       SELECT MAX(fee.Effective_Date)
                       FROM CapsPay.Cl_Project_Batch_Fee fee
                       WHERE pbf.Project_Batch_Fee_Id = fee.Project_Batch_Fee_Id
                             AND fee.Is_Deleted = 0
                             AND fee.Effective_Date <= pb.Pay_Date
                             AND (CASE
                                      WHEN fee.Expiry_Date IS NOT NULL THEN
                                          fee.Expiry_Date
                                      ELSE
                                          DATEADD(DAY, 1, pb.Pay_Date)
                                  END
                                 ) > pb.Pay_Date
                   )
        WHERE pb.Batch_Id = @P_Batch_Id;

        CREATE INDEX Ix_tmp_batch_fees_batch_id_fee_type_id
        ON #tmp_batch_fees (
                               Batch_Id,
                               Fee_Type_Id
                           );

        INSERT INTO CapsPay.Pa_Batch_Fee
        (
            Batch_Id,
            Fee_Type_Id,
            Is_Flat_Fee_For_Batch,
            Is_Default,
            Rate,
            Amount,
            Min_Invoice_Amt,
            Min_Person_Invoice_Amt,
            Cap_Person_Invoice_Amt,
            Min_Person_Day_Invoice_Amt,
            Cap_Person_Day_Invoice_Amt,
            Min_Person_Period_Invoice_Amt,
            Cap_Person_Period_Invoice_Amt,
            Cap_Total_Invoice_Amt,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By
        )
        SELECT Batch_Id,
               Fee_Type_Id,
               Is_Flat_Fee_For_Batch,
               Is_Default,
               Rate,
               Amount,
               Min_Invoice_Amt,
               Min_Person_Invoice_Amt,
               Cap_Person_Invoice_Amt,
               Min_Person_Day_Invoice_Amt,
               Cap_Person_Day_Invoice_Amt,
               Min_Person_Period_Invoice_Amt,
               Cap_Person_Period_Invoice_Amt,
               Cap_Total_Invoice_Amt,
               Tk1_Val,
               Tk2_Val,
               Tk3_Val,
               Tk4_Val,
               Tk5_Val,
               Tk6_Val,
               Tk7_Val,
               Tk8_Val,
               Tk9_Val,
               Tk10_Val,
               0 AS Deleted,
               0 AS update_count,
               GETDATE() AS create_datetime,
               GETDATE() AS update_datetime,
               update_user
        FROM #tmp_batch_fees;

        IF OBJECT_ID('tempdb..#tmp_batch_fees') IS NOT NULL
            DROP TABLE #tmp_batch_fees;

        COMMIT;
    END TRY
    BEGIN CATCH
        ROLLBACK;

        THROW;
    END CATCH;
END;

GO
