SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_update_onboarding_review_flags
(
    @P_SSN VARCHAR(10),
    @P_Batch_Id BIGINT,
    @P_User_Id INT,
	@P_File_Ref_Id VARCHAR(200)
)
AS
BEGIN
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;
    UPDATE tch
    SET tch.Is_Calc_Error = 1
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Em_Project_Employee projemp
            ON projemp.Project_Employee_Id = tch.Project_Employee_Id
               AND projemp.Is_Deleted = 0
        JOIN CapsPay.Em_Employee clemp
            ON clemp.Employee_Id = projemp.Employee_Id
               AND clemp.Is_Deleted = 0
    WHERE clemp.Ssn = @P_SSN
          AND tch.Is_Deleted = 0
          AND tch.Batch_Id = @P_Batch_Id;


/*
    INSERT INTO CapsPay.Tc_Timecard_Msgs
    (
        Batch_Id,
        Timecard_Header_Id,
        SSN,
        Created_On,
        Process_Type,
        Severity,
        Compute_Msg,
        Is_Deleted,
        Updated_By
    )
    SELECT @P_Batch_Id,
           tch.Timecard_Header_Id AS Timecard_Header_Id,
           @P_SSN AS ssn,
           GETDATE() AS Created_On,
           'TCH' AS Process_Type,
           'W',
           'Timecard Review Notes: Onboarding employee has skipped/review required.' AS Compute_Msg,
           0 AS Is_Deleted,
           @P_User_Id Updated_By
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Em_Project_Employee projemp
            ON projemp.Project_Employee_Id = tch.Project_Employee_Id
               AND projemp.Is_Deleted = 0
        JOIN CapsPay.Em_Employee clemp
            ON clemp.Employee_Id = projemp.Employee_Id
               AND clemp.Is_Deleted = 0
    WHERE clemp.Ssn = @P_SSN
          AND tch.Is_Deleted = 0
          AND tch.Batch_Id = @P_Batch_Id;
		  */
END;