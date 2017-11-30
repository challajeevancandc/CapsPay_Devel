CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Eor_Employee_Id_Is_Deleted] ON CapsPay.[Ps_Pay_Sheet] (  Eor_Employee_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Invoice_Group_Id , Net_Amount , Pay_Date , Pay_Period_Bw , Pay_Period_M , Pay_Period_Sa , Pay_Period_Sm , Pay_Period_W , Pay_Sheet_Id , Pay_Year , Pay_Year_Month,Agent_Id,Check_Number )  With Drop_Existing 
GO
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'Ix_tc_timecard_header_is_deleted' AND object_ID = OBJECT_ID('[Caps_Pay_Payroll_Dev_Redesign].[CapsPay].[Tc_Timecard_Header]'))
BEGIN
 DROP INDEX [Ix_tc_timecard_header_is_deleted] ON [Caps_Pay_Payroll_Dev_Redesign].[CapsPay].[Tc_Timecard_Header]
END
GO

CREATE INDEX [Ix_tc_timecard_header_is_deleted] ON [Caps_Pay_Payroll_Dev_Redesign].[CapsPay].[Tc_Timecard_Header]
([Is_Deleted] ASC)
INCLUDE ([Batch_Id], [Client_Prod_Job_Num_Id], [Eor_Employee_Id], [Hire_Location_Id], [Is_Cfwt_Exempt], [Is_No_Pension], [Location_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Employee_Id], [Project_Location_Id], [Resident_Geocode], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Type_Id], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [contract_id], [union_local_id])
GO