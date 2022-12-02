SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_w2_paperless_optin_by_ssn
(@p_SSN VARCHAR(20))
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT DISTINCT
           SSN AS SSN,
           ISNULL(Is_Paperless_W2_Opt_In,0) AS isPaperlessW2OptIn
    FROM CapsPay.Eo_Eor_Employee_Master
    WHERE Is_Deleted = 0
          AND SSN = @p_SSN;

END;
GO
