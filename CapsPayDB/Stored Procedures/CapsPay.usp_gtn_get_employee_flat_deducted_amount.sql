SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_gtn_get_employee_flat_deducted_amount
(
    @P_Invoice_Group_Id BIGINT,
    @P_Eor_Employee_Id INT,
    @P_Eor_Employee_Deduction_Id INT,
    @P_Pay_Period_Start_Date DATE,
    @P_Pay_Period_End_Date DATE,
    @P_Client_Id INT,
	@P_Is_Restrict_To_Client_Parent INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        BEGIN
            IF @P_Eor_Employee_Id IS NULL
               OR @P_Eor_Employee_Deduction_Id IS NULL
               OR @P_Pay_Period_Start_Date IS NULL
               OR @P_Pay_Period_End_Date IS NULL
                RETURN;
			
			IF @P_Is_Restrict_To_Client_Parent = 0
			BEGIN
					SELECT SUM(DISTINCT tc_ded.Amount) AS deductedAmount
					FROM CapsPay.Pr_Invoice_Group ig
						INNER JOIN CapsPay.Ps_Pay_Sheet ps
							ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
							   AND ps.Is_Deleted = 0
						INNER JOIN CapsPay.Tc_Timecard_Header tch
							ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
							   AND tch.Is_Deleted = 0
							   AND ps.Eor_Employee_Id = tch.Eor_Employee_Id
							   AND tch.Eor_Employee_Id = @P_Eor_Employee_Id
						INNER JOIN CapsPay.Tc_Timecard_Gross tcg
							ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
							   AND tcg.Is_Deleted = 0
						INNER JOIN CapsPay.Pa_Batch pb
							ON pb.Batch_Id = tch.Batch_Id
							   AND pb.Is_Deleted = 0
						INNER JOIN CapsPay.Cl_Project proj
							ON proj.Project_Id = pb.Project_Id
							   AND proj.Is_Deleted = 0
						INNER JOIN CapsPay.Cl_Client cl
							ON cl.Client_Id = proj.Client_Id
							   AND cl.Is_Deleted = 0
						INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded
							ON tc_ded.Timecard_Header_Id = tch.Timecard_Header_Id
							   AND tc_ded.Eor_Employee_Deduction_Id = @P_Eor_Employee_Deduction_Id
							   AND tc_ded.Is_Deleted = 0
							   AND tc_ded.Is_Not_Taken = 0
						INNER JOIN CapsPay.Eo_Eor_Employee emp
							ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
							   AND ig.Eor_Id = emp.Eor_Id
					WHERE ig.Is_Deleted = 0
						  AND
						  (
							  ISNULL(@P_Client_Id, 0) = 0
							  OR cl.Client_Id = @P_Client_Id
						  )
						  AND
						  (
							  ig.Is_Finalized = 1
							  OR ig.Invoice_Group_Id = @P_Invoice_Group_Id
						  )
						  AND tcg.Work_Start_Date >= @P_Pay_Period_Start_Date
						  AND tcg.Work_End_Date <= @P_Pay_Period_End_Date
						  AND tc_ded.Is_Not_Taken = 0;
				END

				ELSE
				BEGIN 
					SELECT SUM(DISTINCT tc_ded.Amount) AS deductedAmount,
							1 as isRestrictToClientParent
					FROM CapsPay.Pr_Invoice_Group ig
						INNER JOIN CapsPay.Ps_Pay_Sheet ps
							ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
							   AND ps.Is_Deleted = 0
						INNER JOIN CapsPay.Tc_Timecard_Header tch
							ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
							   AND tch.Is_Deleted = 0
							   AND ps.Eor_Employee_Id = tch.Eor_Employee_Id
							   AND tch.Eor_Employee_Id = @P_Eor_Employee_Id
						INNER JOIN CapsPay.Tc_Timecard_Gross tcg
							ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
							   AND tcg.Is_Deleted = 0
						INNER JOIN CapsPay.Pa_Batch pb
							ON pb.Batch_Id = tch.Batch_Id
							   AND pb.Is_Deleted = 0
						INNER JOIN CapsPay.Cl_Project proj
							ON proj.Project_Id = pb.Project_Id
							   AND proj.Is_Deleted = 0
						INNER JOIN CapsPay.Cl_Client cl
							ON cl.Client_Id = proj.Client_Id
							   AND cl.Is_Deleted = 0
						INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded
							ON tc_ded.Timecard_Header_Id = tch.Timecard_Header_Id
							   AND tc_ded.Eor_Employee_Deduction_Id = @P_Eor_Employee_Deduction_Id
							   AND tc_ded.Is_Deleted = 0
							   AND tc_ded.Is_Not_Taken = 0
						INNER JOIN CapsPay.Eo_Eor_Employee emp
							ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
							   AND ig.Eor_Id = emp.Eor_Id
					WHERE ig.Is_Deleted = 0
						  AND
						  (
							  ISNULL(@P_Client_Id, 0) = 0
							  OR cl.Client_Id in ( select distinct Client_Id from capsPay.Cl_Client where  Client_parent_Id = @P_Client_Id)
						  )
						  AND
						  (
							  ig.Is_Finalized = 1
							  OR ig.Invoice_Group_Id = @P_Invoice_Group_Id
						  )
						 AND tcg.Work_Start_Date >= @P_Pay_Period_Start_Date
						  AND tcg.Work_End_Date <= @P_Pay_Period_End_Date
						  AND tc_ded.Is_Not_Taken = 0;
			END			
        END;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;
        SET @ErrorMessage
            = CONCAT(
                        'Error occured in procedure ',
                        ISNULL(ERROR_PROCEDURE(), 'no sproc'),
                        ' at line number ',
                        ISNULL(ERROR_NUMBER(), '0'),
                        ' and error message is ',
                        ERROR_MESSAGE()
                    );
        SET @ErrorSeverity = ERROR_SEVERITY();
        SET @ErrorState = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH;
END;