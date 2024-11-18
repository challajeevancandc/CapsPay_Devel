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
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @P_Batch_Id IS NULL
        RETURN;

    BEGIN TRY
        BEGIN TRANSACTION;

        ;
        WITH tmp_batch_fees
        AS (SELECT pb.Batch_Id,
                   pbf.Fee_Type_Id,
                   pbf.Is_Flat_Fee_For_Batch,
                   pbf.Is_Default,
                   pbf.Rate,
                   pbf.Amount,
                   pbf.Min_Invoice_Amt,
                   pbf.Min_Person_Invoice_Amt,
                   pbf.Cap_Person_Invoice_Amt,
                   pbf.Min_Person_Day_Invoice_Amt,
                   pbf.Cap_Person_Day_Invoice_Amt,
                   pbf.Min_Person_Period_Invoice_Amt,
                   pbf.Cap_Person_Period_Invoice_Amt,
                   pbf.Cap_Total_Invoice_Amt,
                   pbf.Tk1_Val,
                   pbf.Tk2_Val,
                   pbf.Tk3_Val,
                   pbf.Tk4_Val,
                   pbf.Tk5_Val,
                   pbf.Tk6_Val,
                   pbf.Tk7_Val,
                   pbf.Tk8_Val,
                   pbf.Tk9_Val,
                   pbf.Tk10_Val,
                   0 AS Deleted,
                   0 AS update_count,
                   GETDATE() AS create_datetime,
                   GETDATE() AS update_datetime,
                   @P_User_Id AS update_user
            FROM CapsPay.Cl_Project_Batch_Fee pbf
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Project_Id = pbf.Project_Id
            WHERE pbf.Is_Deleted = 0
                  AND pbf.Effective_Date =
                  (
                      SELECT MAX(fee.Effective_Date)
                      FROM CapsPay.Cl_Project_Batch_Fee fee
                      WHERE pbf.Fee_Type_Id = fee.Fee_Type_Id
                            AND fee.Is_Deleted = 0
                            AND fee.Effective_Date <= pb.Pay_Date
                            AND ISNULL(fee.Expiry_Date, DATEADD(DAY, 1, pb.Pay_Date)) >= pb.Pay_Date
                  )
                  AND pb.Batch_Id = @P_Batch_Id)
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
               Deleted,
               update_count,
               create_datetime,
               update_datetime,
               update_user
        FROM tmp_batch_fees;

        COMMIT;
    END TRY
    BEGIN CATCH
        ROLLBACK;

        THROW;
    END CATCH;
END;
GO
