--"Total Worked Hours: "27.000000
 UPDATE sp SET sp.Total_Worked_Hours=48.000000, last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id=11712 AND Eor_Employee_Id=1634193 AND rule_id=1
GO

--"Total Accrued Hours: "0.900000
 UPDATE sp SET sp.Total_Sick_Time_Availble=1.60, last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id=11712 AND Eor_Employee_Id=1634193 AND rule_id=1
GO

