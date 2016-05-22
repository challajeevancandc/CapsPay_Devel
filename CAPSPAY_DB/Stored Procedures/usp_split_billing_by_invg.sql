SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_split_billing_by_invg] @P_Invoice_Group_Id  BIGINT,
                                                       @P_Is_Recalc_Billing BIT,
                                                       @P_User_Id           INT,
                                                       @P_Return_Code       INT Output,
                                                       @P_Error_Employees   VARCHAR(200) Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Cl_Cost_Group_Count INT=0
      DECLARE @V_Invoice_Count INT
      DECLARE @V_Duplicate_Tch_Count INT;
      DECLARE @V_Cpjn_Count INT;
      DECLARE @V_New_Amt DECIMAL(18, 2)
      DECLARE @V_Old_Amt DECIMAL(18, 2)
      DECLARE @V_Error_Employees VARCHAR(8000)

      SET @P_Return_Code = 0
      SET @P_Error_Employees = ''
	 end
GO
