CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted]
  ON CapsPay.[Tc_Timecard_Gross] ( is_deleted ASC )
  INCLUDE ( Client_Prod_Job_Num_Id, Contract_Id, Exp_Mask, G_Calc_Pay_Rate, G_Gross, G_Hours, G_Pension_Hours, Hourly_Scale_Rate, Is_Expense, Is_Taxable, Occupation_Id, Pay_Rate, Pay_Type, Pay_Type_Id
, Project_Employee_Id, Project_Location_Id, Rev_Mask, Schedule_Occupation_Id, Tc_Timecard_Day_Hnw_Payout_Id, Timecard_Day_Id, Timecard_Gross_Id, Timecard_Header_Id, Tk1_Val, Union_Local_Id,
Work_End_Date, Work_Start_Date, Work_State, Pay_Type_Code, Actual_Work_Hours, Sick_Time_Hours, Location_Id) WITH DROP_EXISTING

CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date
  ON [CapsPay].[Ps_Pay_Sheet] ([is_deleted], [pay_date])
  INCLUDE ([Pay_Sheet_Id], [Invoice_Group_Id], [Eor_Employee_Id])

GO

CREATE NONCLUSTERED INDEX Ix_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted
  ON [CapsPay].[Pr_Invoice_Group] ([is_sent_to_accounting], [is_deleted])
  INCLUDE ([Invoice_Group_Id], [Eor_Id]) WITH DROP_EXISTING

GO

GO
CREATE NONCLUSTERED INDEX Ix_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id
ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted],[Pay_Type_Id])
INCLUDE ([Timecard_Header_Id],[Pay_Type_Code],[Schedule_Occupation_Id],[Sick_Time_Hours],[Work_State],[Actual_Work_Hours],[Work_Start_Date],[Work_End_Date],[Union_Local_Id],[Project_Location_Id],[Location_Id])
GO

CREATE NONCLUSTERED INDEX Ix_Sick_Time_Accrual_Processed_Data_Last_Run_Date_Is_Deleted
  ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([last_run_date], [is_deleted])
  INCLUDE ([Employee_Accrual_Id],[Client_Id], [Eor_Employee_Id], [Work_State], [City], [Total_Worked_Hours], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Last_Worked_Date], [Last_Paid_Date], [Rehire_Date],
[Num_Worked_Days], [Is_Eligible], [prev_year_sick_time_available], [partial_hours], [rule_id])

GO 