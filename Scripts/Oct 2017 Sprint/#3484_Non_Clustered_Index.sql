CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted]
  ON CapsPay.[Tc_Timecard_Gross] ( is_deleted ASC )
  INCLUDE ( Client_Prod_Job_Num_Id, Contract_Id, Exp_Mask, G_Calc_Pay_Rate, G_Gross, G_Hours, G_Pension_Hours, Hourly_Scale_Rate, Is_Expense, Is_Taxable, Occupation_Id, Pay_Rate, Pay_Type, Pay_Type_Id
, Project_Employee_Id, Project_Location_Id, Rev_Mask, Schedule_Occupation_Id, Tc_Timecard_Day_Hnw_Payout_Id, Timecard_Day_Id, Timecard_Gross_Id, Timecard_Header_Id, Tk1_Val, Union_Local_Id,
Work_End_Date, Work_Start_Date, Work_State, Pay_Type_Code, Actual_Work_Hours, Sick_Time_Hours, Location_Id) WITH DROP_EXISTING

CREATE NONCLUSTERED INDEX IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date
  ON [CapsPay].[Ps_Pay_Sheet] ([is_deleted], [pay_date])
  INCLUDE ([Pay_Sheet_Id], [Invoice_Group_Id], [Eor_Employee_Id]) WITH DROP_EXISTING

GO 
