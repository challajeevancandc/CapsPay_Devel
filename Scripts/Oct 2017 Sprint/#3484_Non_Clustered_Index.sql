CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted]
  ON CapsPay.[Tc_Timecard_Gross] ( is_deleted ASC )
  INCLUDE ( Client_Prod_Job_Num_Id, Contract_Id, Exp_Mask, G_Calc_Pay_Rate, G_Gross, G_Hours, G_Pension_Hours, Hourly_Scale_Rate, Is_Expense, Is_Taxable, Occupation_Id, Pay_Rate, Pay_Type, Pay_Type_Id
, Project_Employee_Id, Project_Location_Id, Rev_Mask, Schedule_Occupation_Id, Tc_Timecard_Day_Hnw_Payout_Id, Timecard_Day_Id, Timecard_Gross_Id, Timecard_Header_Id, Tk1_Val, Union_Local_Id,
Work_End_Date, Work_Start_Date, Work_State, Pay_Type_Code, Actual_Work_Hours, Sick_Time_Hours, Location_Id) WITH DROP_EXISTING

GO

CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date
  ON [CapsPay].[Ps_Pay_Sheet] ([is_deleted], [pay_date])
  INCLUDE ([Pay_Sheet_Id], [Invoice_Group_Id], [Eor_Employee_Id])

GO

CREATE NONCLUSTERED INDEX Ix_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted
  ON [CapsPay].[Pr_Invoice_Group] ([is_sent_to_accounting], [is_deleted])
  INCLUDE ([Invoice_Group_Id], [Eor_Id]) WITH DROP_EXISTING

GO

CREATE NONCLUSTERED INDEX Ix_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id
  ON [CapsPay].[Tc_Timecard_Gross] ([is_deleted], [pay_type_id])
  INCLUDE ([Timecard_Header_Id], [Pay_Type_Code], [Schedule_Occupation_Id], [Sick_Time_Hours], [Work_State], [Actual_Work_Hours], [Work_Start_Date], [Work_End_Date], [Union_Local_Id],
[Project_Location_Id], [Location_Id])

GO

CREATE NONCLUSTERED INDEX Ix_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Is_Sick_Time_Processed
  ON [CapsPay].[Tc_Timecard_Header] ([is_deleted], [timecard_type_id], [is_sick_time_processed])
  INCLUDE ([Timecard_Header_Id], [Location_Id], [Project_Location_Id], [Occupation_Id], [Pay_Sheet_Id], [Batch_Id], [Project_Employee_Id], [Rate_Units])

GO

CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_Work_State]
  ON CapsPay.[Sick_Time_Accrual_Processed_Data] ( client_id ASC, eor_employee_id ASC, work_state ASC )
  INCLUDE ( Employee_Accrual_Id, Last_Worked_Date, partial_hours, prev_year_sick_time_available, Total_Sick_Time_Availble, Total_Sick_Time_Taken, Total_Worked_Hours, Last_Run_Date, is_deleted, City,
Last_Paid_Date, Rehire_Date, Num_Worked_Days, Is_Eligible, rule_id, tmp_id ) WITH DROP_EXISTING

GO

CREATE NONCLUSTERED INDEX Ix_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed_Is_Deleted
  ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([is_processed], [is_deleted])
  INCLUDE ([Client_Id], [Eor_Employee_Id], [Work_State], [City], [Worked_Hours], [Sick_Time_Applied_Hours], [Last_Worked_Date], [Hire_Date], [Rehire_Date], [Last_Paid_Date], [Client_Employee_Count],
[Employee_Work_Days], [first_worked_date], [Processed_Week_Number])

GO 
