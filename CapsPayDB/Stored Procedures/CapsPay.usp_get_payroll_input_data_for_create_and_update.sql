SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_payroll_input_data_for_create_and_update]
    @P_Batch_Id BIGINT,
    @P_Package_Tracking_Id VARCHAR(200),
    @P_Payroll_Input_Type VARCHAR(200)
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @P_Batch_Id IS NOT NULL
    BEGIN
        SELECT cpinp.Payroll_Input_Id AS payrollInputId,
               cpinp.Payroll_Input AS payrollInput
        FROM CapsPay.Pa_Batch pb
            JOIN CapsPay.Payroll_Input pinp
                ON pinp.Payroll_Input_Id = pb.Payroll_Input_Id
                   AND pinp.Is_Deleted = 0
            JOIN CapsPay.Payroll_Input cpinp
                ON cpinp.Package_Tracking_Id = pinp.Package_Tracking_Id
                   AND cpinp.Child_Package_Tracking_Id IS NOT NULL
        WHERE pb.Batch_Id = @P_Batch_Id
              AND cpinp.Payroll_Input_Type = @P_Payroll_Input_Type;
    END;
    ELSE
    BEGIN
        SELECT pinp.Payroll_Input_Id AS payrollInputId,
               pinp.Payroll_Input AS payrollInput
        FROM CapsPay.Payroll_Input pinp
        WHERE pinp.Package_Tracking_Id = @P_Package_Tracking_Id
			  AND pinp.Payroll_Input_Type = @P_Payroll_Input_Type
              AND pinp.Is_Deleted = 0;
              
    END;
END;