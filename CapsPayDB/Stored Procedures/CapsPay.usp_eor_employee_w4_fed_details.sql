CREATE PROCEDURE CapsPay.usp_eor_employee_w4_fed_details
    (
      @P_Invoice_Group_Id BIGINT ,
	  @P_Batch_Id BIGINT,
      @P_Eor_Employee_Id BIGINT ,
      @P_Pay_Date DATE
    )
AS
    BEGIN
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET NOCOUNT ON;
        BEGIN TRY
            IF ( @P_Invoice_Group_Id IS NULL
                 AND @P_Eor_Employee_Id IS NOT NULL
               )
                BEGIN
                    WITH    eor_employee_w4_fed
                              AS ( SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id
                                   FROM     CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                                   WHERE    iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) < 2020
                                            AND NOT EXISTS ( SELECT
                                                              1
                                                             FROM
                                                              CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                             WHERE
                                                              ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                                              AND ifed.Is_Current_W4_Federal = 1
                                                              AND ifed.Is_Deleted = 0 )
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                   UNION
                                   SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id
                                   FROM     CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                                   WHERE    iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) < 2020
                                            AND iemp_w4_fed.Is_Current_W4_Federal = 0
											AND iemp_w4_fed.Is_Latest = 1
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                   UNION
                                   SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id
                                   FROM     CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                                   WHERE    iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) >= 2020
                                            AND iemp_w4_fed.Is_Current_W4_Federal = 1
											AND iemp_w4_fed.Is_Latest = 1
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                   UNION
                                   SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id
                                   FROM     CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                                   WHERE    iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) >= 2020
                                            AND NOT EXISTS ( SELECT
                                                              1
                                                             FROM
                                                              CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                             WHERE
                                                              ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                                              AND ifed.Is_Current_W4_Federal = 1
                                                              AND ifed.Is_Deleted = 0 )
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                 )
                        SELECT  *
                        FROM    eor_employee_w4_fed;
                END;

            IF ( @P_Invoice_Group_Id IS NOT NULL  OR @P_Batch_Id IS NOT NULL)
                BEGIN
;
                    WITH    eor_employee_w4_fed_ig
                              AS ( SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id,iemp_w4_fed.Eor_Employee_Id,iemp_w4_fed.Effective_Date
                                   FROM     CapsPay.Pr_Invoice_Group ig
                                            JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                              AND inv.Is_Deleted = 0
                                            JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                                              AND pb.Is_Deleted = 0
                                            JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                              AND tch.Is_Deleted = 0
                                            JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                                   WHERE    ( @P_Eor_Employee_Id IS NULL
                                              OR iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            )
                                            AND (@P_Invoice_Group_Id IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id)
											AND (@P_Batch_Id IS NULL OR pb.Batch_Id = @P_Batch_Id)
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) < 2020
                                            AND NOT EXISTS ( SELECT
                                                              1
                                                             FROM
                                                              CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                             WHERE
                                                              ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                                              AND ifed.Is_Current_W4_Federal = 1
                                                              AND ifed.Is_Deleted = 0 )
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                   UNION
                                   SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id,iemp_w4_fed.Eor_Employee_Id,iemp_w4_fed.Effective_Date
                                   FROM     CapsPay.Pr_Invoice_Group ig
                                            JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                              AND inv.Is_Deleted = 0
                                            JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                                              AND pb.Is_Deleted = 0
                                            JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                              AND tch.Is_Deleted = 0
                                            JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                                   WHERE    ( @P_Eor_Employee_Id IS NULL
                                              OR iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            )
                                            AND (@P_Invoice_Group_Id IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id)
											AND (@P_Batch_Id IS NULL OR pb.Batch_Id = @P_Batch_Id)
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) < 2020
                                            AND iemp_w4_fed.Is_Current_W4_Federal = 0
											AND iemp_w4_fed.Is_Latest = 1
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                   UNION
                                   SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id,iemp_w4_fed.Eor_Employee_Id,iemp_w4_fed.Effective_Date
                                   FROM     CapsPay.Pr_Invoice_Group ig
                                            JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                              AND inv.Is_Deleted = 0
                                            JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                                              AND pb.Is_Deleted = 0
                                            JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                              AND tch.Is_Deleted = 0
                                            JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                                   WHERE    ( @P_Eor_Employee_Id IS NULL
                                              OR iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            )
                                            AND (@P_Invoice_Group_Id IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id)
											AND (@P_Batch_Id IS NULL OR pb.Batch_Id = @P_Batch_Id)
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) >= 2020
                                            AND iemp_w4_fed.Is_Current_W4_Federal = 1
											AND iemp_w4_fed.Is_Latest = 1
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                   UNION
                                   SELECT TOP ( 1 )
                                            iemp_w4_fed.Eor_Employee_W4_Fed_Id,iemp_w4_fed.Eor_Employee_Id,iemp_w4_fed.Effective_Date
                                   FROM     CapsPay.Pr_Invoice_Group ig
                                            JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                              AND inv.Is_Deleted = 0
                                            JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                                              AND pb.Is_Deleted = 0
                                            JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                              AND tch.Is_Deleted = 0
                                            JOIN CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.Eor_Employee_Id = tch.Eor_Employee_Id
                                   WHERE    ( @P_Eor_Employee_Id IS NULL
                                              OR iemp_w4_fed.Eor_Employee_Id = @P_Eor_Employee_Id
                                            )
                                            AND (@P_Invoice_Group_Id IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id)
											AND (@P_Batch_Id IS NULL OR pb.Batch_Id = @P_Batch_Id)
                                            AND iemp_w4_fed.Is_Deleted = 0
                                            AND CAST(iemp_w4_fed.Effective_Date AS DATE) <= @P_Pay_Date
                                            AND YEAR(@P_Pay_Date) >= 2020
                                            AND NOT EXISTS ( SELECT
                                                              1
                                                             FROM
                                                              CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                             WHERE
                                                              ifed.Eor_Employee_Id = iemp_w4_fed.Eor_Employee_Id
                                                              AND ifed.Is_Current_W4_Federal = 1
                                                              AND ifed.Is_Deleted = 0 )
                                   ORDER BY iemp_w4_fed.Effective_Date DESC
                                 )
                        SELECT  *
                        FROM    eor_employee_w4_fed_ig;
                END;
                     
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;