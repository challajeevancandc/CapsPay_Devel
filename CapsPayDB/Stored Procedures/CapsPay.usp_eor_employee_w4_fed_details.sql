SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[usp_eor_employee_w4_fed_details] (@P_Invoice_Group_Id BIGINT,
                                                              @P_Batch_Id         BIGINT,
                                                              @P_Eor_Employee_Id  BIGINT,
                                                              @P_Pay_Date         DATE)
WITH RECOMPILE
AS
BEGIN
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;

    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
            AND @P_Eor_Employee_Id IS NOT NULL
        BEGIN
            SELECT TOP (1)
                iemp_w4_fed.Eor_Employee_W4_Fed_Id
            FROM CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
            WHERE iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                AND iemp_w4_fed.Is_Deleted = 0
               AND DATEADD(DAY,0, DATEDIFF(DAY, 0, iemp_w4_fed.effective_date )) <= @P_Pay_Date
                AND (
                        (YEAR(@P_Pay_Date) < 2020 AND iemp_w4_fed.Is_Current_W4_Federal = 0 AND iemp_w4_fed.Is_Latest = 1)
                        OR (YEAR(@P_Pay_Date) >= 2020 AND iemp_w4_fed.Is_Current_W4_Federal = 1 AND iemp_w4_fed.Is_Latest = 1)
                        OR (YEAR(@P_Pay_Date) >= 2020 AND iemp_w4_fed.Is_Current_W4_Federal = 0
                            AND NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                            WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                            AND ifed.Is_Current_W4_Federal = 1
                            AND ifed.Is_Deleted = 0))
                    )
            ORDER BY iemp_w4_fed.Effective_Date DESC;
        END;

        IF @P_Invoice_Group_Id IS NOT NULL
            AND @P_Batch_Id IS NOT NULL
        BEGIN
            ;WITH batchDetails AS (
                SELECT DISTINCT
                    tch.Eor_Employee_Id
                FROM CapsPay.Pr_Invoice_Group ig
                JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
                JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted = 0
                WHERE @P_Eor_Employee_Id IS NULL
                    AND ig.Is_Deleted = 0
                    AND (ig.Invoice_Group_Id = @P_Invoice_Group_Id)
                    AND (pb.Batch_Id = @P_Batch_Id)
            ),
            eor_employee_max_effectivedate AS (
                SELECT
                    iemp_w4_fed.Eor_Employee_Id,
                    MAX(iemp_w4_fed.Effective_Date) AS effective_date
                FROM batchDetails tch
                JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed WITH(INDEX(IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Is_Deleted)) ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                WHERE iemp_w4_fed.Is_Deleted = 0
                    AND DATEADD(DAY,0, DATEDIFF(DAY, 0, iemp_w4_fed.effective_date )) <= @P_Pay_Date
                    AND (
                            (YEAR(@P_Pay_Date) < 2020
                            AND (iemp_w4_fed.Is_Current_W4_Federal = 0 AND iemp_w4_fed.Is_Latest = 1
                                OR NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                AND ifed.Is_Current_W4_Federal = 1
                                AND ifed.Is_Deleted = 0)))
                            OR (YEAR(@P_Pay_Date) >= 2020
                            AND ((iemp_w4_fed.Is_Current_W4_Federal = 1 AND iemp_w4_fed.Is_Latest = 1)
                                OR NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                AND ifed.Is_Current_W4_Federal = 1
                                AND ifed.Is_Deleted = 0)))
                        )
                GROUP BY iemp_w4_fed.Eor_Employee_Id
            )


			
            SELECT
                fed.Eor_Employee_W4_Fed_Id,
                fed.Eor_Employee_Id,
                fed.Effective_Date
            FROM CapsPay.Eo_Eor_Employee_W4_Fed fed  WITH(INDEX(IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Effective_Date_Is_Deleted))
            JOIN eor_employee_max_effectivedate AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id
                AND maxeff.effective_date = fed.Effective_Date
            WHERE fed.Is_Deleted = 0;
        END;

        IF @P_Invoice_Group_Id IS NULL
            and @P_Batch_Id IS NOT NULL
        BEGIN
            ;WITH batchDetails AS (
                SELECT DISTINCT
                    tch.Eor_Employee_Id
                FROM CapsPay.Pr_Invoice_Group ig
                JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
                JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted = 0
                WHERE @P_Eor_Employee_Id IS NULL
                    AND ig.Is_Deleted = 0
                    AND (@P_Invoice_Group_Id IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id)
                    AND (@P_Batch_Id IS NULL OR pb.Batch_Id = @P_Batch_Id)
            ),
            eor_employee_max_effectivedate AS (
                SELECT
                    iemp_w4_fed.Eor_Employee_Id,
                    MAX(iemp_w4_fed.Effective_Date) AS effective_date
                FROM batchDetails tch
                JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                WHERE iemp_w4_fed.Is_Deleted = 0
                    AND DATEADD(DAY,0, DATEDIFF(DAY, 0, iemp_w4_fed.effective_date )) <= @P_Pay_Date
                    AND (
                            (YEAR(@P_Pay_Date) < 2020
                            AND (iemp_w4_fed.Is_Current_W4_Federal = 0 AND iemp_w4_fed.Is_Latest = 1
                                OR NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                AND ifed.Is_Current_W4_Federal = 1
                                AND ifed.Is_Deleted = 0)))
                            OR (YEAR(@P_Pay_Date) >= 2020
                            AND ((iemp_w4_fed.Is_Current_W4_Federal = 1 AND iemp_w4_fed.Is_Latest = 1)
                                OR NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                AND ifed.Is_Current_W4_Federal = 1
                                AND ifed.Is_Deleted = 0)))
                        )
                GROUP BY iemp_w4_fed.Eor_Employee_Id
            )
            SELECT
                fed.Eor_Employee_W4_Fed_Id,
                fed.Eor_Employee_Id,
                fed.Effective_Date
            FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
            JOIN eor_employee_max_effectivedate AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id
                AND maxeff.effective_date = fed.Effective_Date
            WHERE fed.Is_Deleted = 0;
        END;

        IF @P_Invoice_Group_Id IS NOT NULL
            AND @P_Batch_Id IS NULL
            AND @P_Eor_Employee_Id IS NULL
        BEGIN
            ;WITH batchDetails AS (
                SELECT DISTINCT
                    tch.Eor_Employee_Id
                FROM CapsPay.Pr_Invoice_Group ig
                JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted = 0
                JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted = 0
                WHERE ig.Is_Deleted = 0
                    AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
            ),
            eor_employee_max_effectivedate AS (
                SELECT
                    iemp_w4_fed.Eor_Employee_Id,
                    MAX(iemp_w4_fed.Effective_Date) AS effective_date
                FROM batchDetails tch
                JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                WHERE iemp_w4_fed.Is_Deleted = 0
                    AND DATEADD(DAY,0, DATEDIFF(DAY, 0, iemp_w4_fed.effective_date )) <= @P_Pay_Date
                    AND (
                            (YEAR(@P_Pay_Date) < 2020
                            AND (iemp_w4_fed.Is_Current_W4_Federal = 0 AND iemp_w4_fed.Is_Latest = 1
                                OR NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                AND ifed.Is_Current_W4_Federal = 1
                                AND ifed.Is_Deleted = 0)))
                            OR (YEAR(@P_Pay_Date) >= 2020
                            AND ((iemp_w4_fed.Is_Current_W4_Federal = 1 AND iemp_w4_fed.Is_Latest = 1)
                                OR NOT EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                WHERE ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                AND ifed.Is_Current_W4_Federal = 1
                                AND ifed.Is_Deleted = 0)))
                        )
                GROUP BY iemp_w4_fed.Eor_Employee_Id
            )
            SELECT
                fed.Eor_Employee_W4_Fed_Id,
                fed.Eor_Employee_Id,
                fed.Effective_Date
            FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
            JOIN eor_employee_max_effectivedate AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id
                AND maxeff.effective_date = fed.Effective_Date
            WHERE fed.Is_Deleted = 0;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;