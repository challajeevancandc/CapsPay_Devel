SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Eo_Eor_Employee_Deduction]
AS
  SELECT empd.Eor_Employee_Deduction_Id,empd.Is_Deleted,empd.Updated_On AS Last_Updated_On
  FROM   CapsPay.Eo_Eor_Employee_Deduction empd WITH (NOLOCK)
  WHERE  empd.is_deleted >= 1
         AND NOT EXISTS(SELECT 1
                        FROM   CapsPay.Tc_Timecard_Deduction tcd WITH (NOLOCK)
                        WHERE  tcd.eor_employee_deduction_id = empd.eor_employee_deduction_id)

GO