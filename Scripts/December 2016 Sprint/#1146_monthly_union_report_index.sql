CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Pensionable_Is_Deleted
ON [CapsPay].[Tc_Timecard_Gross] ([Is_Pensionable],[Is_Deleted])
INCLUDE ([Timecard_Header_Id],[Timecard_Day_Id],[G_Hours],[G_Gross],[G_Pension_Hours],[Schedule_Occupation_Id],[Pay_Type_Id],[Work_State],[Work_Start_Date],[Work_End_Date],[Contract_Id],[Union_Local_Id],[Occupation_Id])
GO