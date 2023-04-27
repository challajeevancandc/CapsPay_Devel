SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_update_onboarding_review_flags
(
    @P_SSN VARCHAR(10),
    @P_Batch_Id BIGINT,
    @P_User_Id INT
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



    INSERT INTO CapsPay.Su_Text
    (
        Parent_Table,
        Parent_Key,
        Updated_On,
        Comment,
        Is_Show_On_Invoice,
        Is_Deleted,
        Update_Count,
        Updated_By
    )
    SELECT DISTINCT
           'TCH' AS Parent_Table,
           tch.Timecard_Header_Id AS Parent_Key,
           GETDATE() AS Updated_On,
           'Timecard Review Notes: Onboarding employee has skipped/review required.' AS Comment,
           0 AS Is_Show_On_Invoice,
           0 AS Is_Deleted,
           0 AS Update_Count,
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



END;