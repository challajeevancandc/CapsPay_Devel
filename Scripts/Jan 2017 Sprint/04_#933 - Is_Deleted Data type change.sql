--SELECT t.name,tp.name,c.name,'Alter table capspay.'+t.name+' Alter column is_deleted smallint' FROM sys.columns c
--JOIN sys.tables t ON t.object_id = c.object_id
--JOIN sys.types tp ON tp.user_type_id=c.user_type_id --AND tp.schema_id = t.schema_id
--WHERE c.name='is_deleted'
--AND t.name LIKE 'T%'
--AND tp.name='bit'



Drop Index IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted ON CapsPay.Tc_Timecard_Gross
GO
Drop Index Ix_tc_timecard_gross_is_deleted ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Pay_Type ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Pay_Type_Location_Id ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross
GO
Drop Index Ix_tc_timecard_gross_timecard_header_id ON CapsPay.Tc_Timecard_Gross
GO
Drop Index Ix_tc_timecard_gross_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross
GO
Drop Index IX_Tc_Timecard_Header_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index Ix_tc_timecard_header_is_deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index Ix_tc_timecard_header_is_deleted_eor_employee_id ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Is_Deleted_Is_Calc_Error ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Is_Deleted_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Pay_Sheet_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index Ix_tc_timecard_header_timecard_header_adjusted_from_id_is_deleted ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Updated_By ON CapsPay.Tc_Timecard_Header
GO
Drop Index IX_Tc_Timecard_Header_Tk_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk
GO
Drop Index IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk
GO
Drop Index IX_Tc_Expense_Expense_Date_Is_Deleted ON CapsPay.Tc_Expense
GO
Drop Index IX_Tc_Expense_Is_Deleted ON CapsPay.Tc_Expense
GO
Drop Index IX_Tc_Expense_Is_Deleted_Expense_Date ON CapsPay.Tc_Expense
GO
Drop Index IX_Tc_Expense_Is_Deleted_Is_Misc_Is_Taxable ON CapsPay.Tc_Expense
GO
Drop Index IX_Tc_Expense_Location_Id_Is_Deleted ON CapsPay.Tc_Expense
GO
Drop Index IX_Tc_Expense_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Expense
GO
Drop Index IX_Tc_Other_Pay_Is_Deleted ON CapsPay.Tc_Other_Pay
GO
Drop Index IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable ON CapsPay.Tc_Other_Pay
GO
Drop Index IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date ON CapsPay.Tc_Other_Pay
GO
Drop Index IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted ON CapsPay.Tc_Other_Pay
GO
Drop Index IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Other_Pay
GO
Drop Index IX_Tc_Timecard_Day_Is_Deleted ON CapsPay.Tc_Timecard_Day
GO
Drop Index IX_Tc_Timecard_Day_Is_Deleted_Temp_Id ON CapsPay.Tc_Timecard_Day
GO
Drop Index IX_Tc_Timecard_Day_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day
GO
Drop Index IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day
GO
Drop Index IX_Tc_Timecard_Header_Adjustment_Is_Check_Reissue_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment
GO
Drop Index Ix_tc_timecard_header_adjustment_is_deleted ON CapsPay.Tc_Timecard_Header_Adjustment
GO
Drop Index IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment
GO
Drop Index IX_Tc_Timecard_Header_Adjustment_Void_Type_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment
GO
Drop Index IX_Tc_Timecard_Deduction_Batch_Deduction_Id_Is_Deleted_Update_Count ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Not_Taken_Is_Deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index Ix_tc_timecard_deduction_is_deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index Ix_tc_timecard_deduction_is_not_taken_is_deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction
GO
Drop Index IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Deduction
GO

DECLARE 
@SQL NVARCHAR(1000)
BEGIN
SELECT TOP 1 @SQL='ALTER TABLE CapsPay.Tc_Timecard_Header_Adjustment DROP CONSTRAINT '+name
FROM sys.default_constraints WHERE OBJECT_NAME(parent_object_id)='Tc_Timecard_Header_Adjustment'
AND COL_NAME(parent_object_id,parent_column_id)='Is_deleted'
EXEC @SQL
END


ALTER TABLE CapsPay.Tc_Timecard_Deduction DROP CONSTRAINT DF_Tc_Timecard_Deduction_Is_Deleted
GO


Alter table capspay.Tc_Timecard_Gross Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Header Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Header_Tk Alter column is_deleted smallint
GO
Alter table capspay.Tc_Expense Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Other_Pay Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Day Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Header_Adjustment Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Deduction Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Deduction_Alloc Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Expense_Alloc Alter column is_deleted smallint
GO
ALTER table capspay.Tc_Timecard_Gross_Alloc Alter column is_deleted SMALLINT
GO

ALTER TABLE CapsPay.Tc_Timecard_Header_Adjustment ADD CONSTRAINT DF_Tc_Timecard_Header_Adjustment_Is_Deleted DEFAULT ((0)) FOR Is_Deleted
GO
ALTER TABLE CapsPay.Tc_Timecard_Deduction ADD CONSTRAINT DF_Tc_Timecard_Deduction_Is_Deleted DEFAULT ((0)) FOR Is_Deleted
GO

CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted ON CapsPay.Tc_Timecard_Gross (  Is_Compable ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Mult , Geocode , Pay_Type , Project_Location_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Start_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_is_deleted ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Pension_Hours , Hourly_Scale_Rate , Is_Expense , Is_Taxable , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Id , Project_Employee_Id , Project_Location_Id , Rev_Mask , Schedule_Occupation_Id , Tc_Timecard_Day_Hnw_Payout_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Union_Local_Id , Work_End_Date , Work_Start_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  , Pay_Type_Code ASC  , G_Gross ASC  )   INCLUDE ( Timecard_Day_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date ON CapsPay.Tc_Timecard_Gross (  Is_Deleted ASC  , Work_Start_Date ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Calc_Pay_Rate , G_Gross , G_Hours , Pay_Type , Pay_Type_Id , Schedule_Occupation_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc ON CapsPay.Tc_Timecard_Gross (  Is_Taxable ASC  , Is_Deleted ASC  , Is_Misc ASC  )   INCLUDE ( G_Gross , Pay_Type_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Pay_Type ON CapsPay.Tc_Timecard_Gross (  Pay_Type ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Is_Force , G_Mp1units , G_Mp2units , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Actual_Work , Is_Billable , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_On_Prod , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Location_Id , Occupation_Id , Pay_Rate , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Tc_Timecard_Day_Hnw_Payout_Id , Temp_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Day_Num , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status , Work_Zone )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Pay_Type_Location_Id ON CapsPay.Tc_Timecard_Gross (  Pay_Type ASC  , Location_Id ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Is_Force , G_Mp1units , G_Mp2units , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Actual_Work , Is_Billable , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_On_Prod , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Occupation_Id , Pay_Rate , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Tc_Timecard_Day_Hnw_Payout_Id , Temp_Id , Timecard_Day_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Day_Num , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status , Work_Zone )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross (  Timecard_Day_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Timecard_Day_Hnw_Payout_Id , Timecard_Gross_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Local_Id , Voucher_Number , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id ON CapsPay.Tc_Timecard_Gross (  Timecard_Header_Id ASC  )   INCLUDE ( Exp_Mask , Exp_Mask_Corp , Is_Commissionable , Is_Compable , Is_Deleted , Is_Expense , Is_Feesable , Is_From_Calc , Is_Holidayable , Is_Misc , Is_Multiple , Is_Other_Pay , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Pay_Type , Pay_Type_Code , Pay_Type_Id , Rev_Mask , Rev_Mask_Corp , Timecard_Gross_Id , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_gross_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Gross (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Actual_Work_Hours , Benefit_Hourly_Scale_Rate , Client_Prod_Job_Num_Id , Contract_Id , Exp_Mask , Exp_Mask_Corp , Expense_Location , G_Calc_Pay_Rate , G_Gross , G_Hours , G_Mult , G_Pension_Hours , Geocode , Hourly_Ot_Rate , Hourly_Pay_Rate , Hourly_Scale_Rate , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Hide_Rate , Is_Holidayable , Is_Misc , Is_Multiple , Is_Other_Pay , Is_Override_Pay_Amount , Is_Override_Sick_Time_Hours , Is_Pensionable , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacationable , Job_Gl , Location_Id , Occupation_Id , Pay_Rate , Pay_Type , Pay_Type_Code , Pay_Type_Id , Proj_Gl , Project_Employee_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sick_Time_Hours , Sort_Order , Tc_Fringe_Payout_Id , Timecard_Day_Id , Timecard_Gross_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Id , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Dept , Work_Div , Work_End_Date , Work_Start_Date , Work_State , Work_Status )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Batch_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Batch_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Eor_Employee_Id , Estimated_Gross , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Calc_Error , Is_Flagged , Location_Id , Occupation_Id , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Project_Employee_Id , Project_Location_Id , Rate_Units , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_is_deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Eor_Employee_Id , Hire_Location_Id , Is_Cfwt_Exempt , Is_No_Pension , Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Project_Location_Id , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_is_deleted_eor_employee_id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Eor_Employee_Id ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Eor_Employee_Id ASC  , Pay_Sheet_Id ASC  , Start_Of_Week ASC  , Batch_Id ASC  , Project_Employee_Id ASC  , Timecard_Header_Adjusted_From_Id ASC  , Work_Period_D ASC  , Work_Period_W ASC  , Work_Period_Bw ASC  , Work_Period_Sm ASC  , Work_Period_M ASC  , Work_Period_Q ASC  , Work_Period_Sa ASC  , Work_Period_A ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Is_Calc_Error ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Is_Calc_Error ASC  )   INCLUDE ( Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Prev_Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Contract_Id , Eor_Employee_Id , Location_Id , Occupation_Id , Pay_Sheet_Id , Project_Employee_Id , Timecard_Header_Id , Union_Local_Id , Voucher_Number )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Prev_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Timecard_Type_Id ASC  , Prev_Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Hourly_Pay_Rate , Is_Cfwt_Exempt , Is_Flagged , Is_Sick_Time_Accrual , Location_Id , Pay_Rate , Prev_Timecard_Type_Id , Project_Employee_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Update_Count , Updated_By , Updated_On , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Pay_Sheet_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Pay_Sheet_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Contract_Id , Eor_Employee_Id , Is_Cfwt_Exempt , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Location_Id , Occupation_Id , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Gross , Union_Local_Id , Update_Count , Updated_By , Updated_On , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Is_Deleted ASC  , Project_Employee_Id ASC  )   INCLUDE ( Batch_Id , Client_Prod_Job_Num_Id , Contract_Id , Eor_Employee_Id , Location_Id , Occupation_Id , Pay_Rate , Pay_Sheet_Id , Start_Of_Week , Union_Local_Id , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header (  Project_Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_timecard_header_adjusted_from_id_is_deleted ON CapsPay.Tc_Timecard_Header (  Timecard_Header_Adjusted_From_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Timecard_Type_Id ON CapsPay.Tc_Timecard_Header (  Timecard_Type_Id ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Eor_Employee_Id , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Deleted , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_By , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Updated_By ON CapsPay.Tc_Timecard_Header (  Updated_By ASC  )   INCLUDE ( Batch_Id , Check_Memo , Client_Prod_Job_Num_Id , Contract_Id , Created_By , Eor_Employee_Id , Estimated_Gross , Guarantee_Days , Guarantee_Hours , Hire_Location_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Allow_Partial_Work_Week , Is_Calc_Error , Is_Cfwt_Exempt , Is_Deductions_Calced , Is_Deleted , Is_Flagged , Is_Fringes_Calced , Is_New_Commercial , Is_No_Pension , Is_Override_Consec_Days , Is_Pay_Premium_Ot , Is_Payout_Holiday , Is_Payout_Ot_Only , Is_Payout_St_Only , Is_Payout_Vacation , Is_Reduce_Fwt_To_Avoid_Recoup , Is_Reduce_Swt_To_Avoid_Recoup , Is_Sick_Time_Accrual , Location_Id , Min_Call_Hrs , Occupation_Id , Ot_Premium_Based_On , Pay_Freq , Pay_Rate , Pay_Sheet_Id , Prev_Timecard_Type_Id , Prior_Period_Work_Days , Project_Employee_Id , Project_Location_Id , Rate_Units , Resident_Geocode , Start_Of_Week , Temp_Id , Timecard_Header_Adjusted_From_Id , Timecard_Header_Id , Timecard_Type_Id , Total_Expenses , Total_Gross , Total_Otherpay , Union_Local_Id , Update_Count , Updated_On , Voucher_Number , Work_Period_A , Work_Period_Bw , Work_Period_D , Work_Period_M , Work_Period_Q , Work_Period_Sa , Work_Period_Sm , Work_Period_W )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Tk_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk (  Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id , Tk2_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Tk_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Tk (  Timecard_Header_Id ASC  , Is_Deleted ASC  , Tk1_Val ASC  , Tk2_Val ASC  , Tk3_Val ASC  , Tk4_Val ASC  , Tk5_Val ASC  , Tk6_Val ASC  , Tk7_Val ASC  , Tk8_Val ASC  , Tk9_Val ASC  , Tk10_Val ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Expense_Date_Is_Deleted ON CapsPay.Tc_Expense (  Expense_Date ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Pay_Type_Id , Timecard_Expense_Id , Timecard_Header_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted ON CapsPay.Tc_Expense (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Expense_Amount , Expense_Date , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Pay_Type_Id , Timecard_Expense_Id , Timecard_Header_Id , Tk1_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Expense_Date ON CapsPay.Tc_Expense (  Is_Deleted ASC  , Expense_Date ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Location_Id , Timecard_Expense_Id , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Is_Misc_Is_Taxable ON CapsPay.Tc_Expense (  Is_Deleted ASC  , Is_Misc ASC  , Is_Taxable ASC  )   INCLUDE ( Expense_Amount , Expense_Definition_Id , Is_Holiday , Is_Vacation , Pay_Type_Id , Sort_Order , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Location_Id_Is_Deleted ON CapsPay.Tc_Expense (  Location_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Expense (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , Exp_Mask , Exp_Mask_Corp , Expense_Amount , Expense_Date , Expense_Definition_Id , Expense_Quantity , Expense_Rate , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Fringeable , Is_Holiday , Is_Misc , Is_Multiple , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacation , Location_Id , Pay_Type_Id , Project_Location_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sort_Order , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  )   INCLUDE ( Is_Holiday , Is_Taxable , Is_Vacation , Other_Pay_Date , Other_Pay_Total_Gross , Timecard_Header_Id , Tk2_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  , Is_Misc ASC  , Is_Taxable ASC  )   INCLUDE ( Other_Pay_Definition_Id , Other_Pay_Total_Gross , Sort_Order , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date ON CapsPay.Tc_Other_Pay (  Is_Deleted ASC  , Other_Pay_Date ASC  )   INCLUDE ( Other_Pay_Definition_Id , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Timecard_Header_Id , Timecard_Other_Pay_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Other_Pay_Definition_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Exp_Mask , Exp_Mask_Corp , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Fringeable , Is_Holiday , Is_Misc , Is_Multiple , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacation , Other_Pay_Date , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Pay_Type_Id , Rev_Mask , Rev_Mask_Corp , Scale , Sort_Order , Timecard_Header_Id , Timecard_Other_Pay_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Other_Pay (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Exp_Mask , Exp_Mask_Corp , Is_Commissionable , Is_Compable , Is_Expense , Is_Feesable , Is_Fringeable , Is_Holiday , Is_Misc , Is_Multiple , Is_Supplemental_Pay , Is_Taxable , Is_Usage , Is_Vacation , Other_Pay_Date , Other_Pay_Definition_Id , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Pay_Type_Id , Rev_Mask , Rev_Mask_Corp , Scale , Schedule_Occupation_Id , Sort_Order , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  )   INCLUDE ( Client_Prod_Job_Num_Id , G_Date , Hourly_Ot_Rate , Hourly_Pay_Rate , Location_Id , Occupation_Id , Pay_Rate , Project_Location_Id , Schedule_Occupation_Id , Temp_Id , Timecard_Day_Id , Timecard_Header_Id , Tk2_Val )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted_Temp_Id ON CapsPay.Tc_Timecard_Day (  Is_Deleted ASC  , Temp_Id ASC  )   INCLUDE ( Timecard_Day_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Schedule_Occupation_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Schedule_Occupation_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Day (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Actual_Unpaid_Travel_Hours , CD_rule_name , Client_Prod_Job_Num_Id , COD_rule_name , G_Allowance , G_Bump , G_Date , G_Day_Of_Week , G_Grid_Index , G_Guarantee_Hours , G_Is_Additional_Spot , G_Is_Apply_Grace_Period_1 , G_Is_Apply_Grace_Period_2 , G_Is_Apply_Wrap_Period , G_Is_Dust , G_Is_Foreign_Use , G_Is_Half_Day , G_Is_Holiday , G_Is_Idle , G_Is_Integration , G_Is_Makeup , G_Is_Ndb , G_Is_On_Prod , G_Is_Photodouble , G_Is_Smoke , G_Is_Snow , G_Is_Travel , G_Is_Waive_Mp1 , G_Is_Waive_Mp2 , G_Is_Walking_M1 , G_Is_Walking_M2 , G_Is_Wet , G_Is_Wig , G_Is_Work , G_Other_Adjustment , G_Pension_Hours , G_Punch_Time_In , G_Punch_Time_M1_In , G_Punch_Time_M1_Out , G_Punch_Time_Out , G_Stunt_Adjustment , G_Time_In , G_Time_M1_In , G_Time_M1_Out , G_Time_M2_In , G_Time_M2_Out , G_Time_Ndb_In , G_Time_Ndb_Out , G_Time_Out , G_Time_Set_Dismissal , G_Travel_Hours , G_Unpaid_Travel_Hours_From , G_Unpaid_Travel_Hours_To , G_Work_Day_Num , G_Work_Zone , Hg_Change_Of_Day_Rule_Id , Hg_Consec_Day_Rule_Id , Hg_Rest_Violation_Rule_Id , Hourly_Ot_Rate , Hourly_Pay_Rate , Is_Day_Ended_In_Gold , Is_Venue_Meal_Paid , Is_Wk_Tot_Include_Travel , Job_100 , Job_150 , Job_200 , Location_Id , Meal_Penalty_Id , MP_rule_name , Night_Premium_Id , NP_rule_name , Occupation_Id , Ot_Premium_Based_On , Ot_Rule_Id , OT_rule_name , Paid_1X_Hours , Paid_All_Hours , Pay_Rate , Project_Location_Id , Rv_Hours , Rv_Hours_Override , RV_rule_name , Sag_Makeup_Ward_From_In , Sag_Makeup_Ward_From_Out , Sag_Makeup_Ward_To_In , Sag_Makeup_Ward_To_Out , Sag_Nude_Pay , Sag_Smoke_Pay , Sag_Stunt_Adj , Sag_Wardrobe , Sag_Wet_Pay , Schedule_Occupation_Id , Sick_Or_Vacation , Sick_Or_Vacation_Hrs , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Travel_From_Arrive , Travel_From_Leave , Travel_To_Arrive , Travel_To_Leave , Unworked_Paid_Hrs , Update_Count , Updated_By , Updated_On , Venue_Base_Maint_100 , Venue_Base_Maint_150 , Venue_Base_Maint_200 , Venue_Construct_Hours , Venue_Construct_Maint , Venue_High_Hours , Venue_High_Maint , Venue_Loading_100 , Venue_Loading_150 , Venue_Loading_200 , Venue_Rigging_Hours , Venue_Rigging_Maint , Work_Status , Worked_1X_Hours , Worked_All_Hours )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Is_Check_Reissue_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Check_Reissue ASC  , Is_Deleted ASC  )   INCLUDE ( Is_Negative_Adjustment , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_header_adjustment_is_deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Negative_Adjustment , Is_Void_Check , Timecard_Header_Id , Void_Type )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Adjust_Billing , Is_Adjust_EOR , Is_Adjust_Orig_Fed_State_W4 , Is_Adjust_Orig_Geocode , Is_Check_Reissue , Is_Force_Mtf_Refund , Is_Negative_Adjustment , Is_Net_Returned , Is_Void_Check , Void_Type )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Adjustment_Void_Type_Is_Deleted ON CapsPay.Tc_Timecard_Header_Adjustment (  Void_Type ASC  , Is_Deleted ASC  )   INCLUDE ( Adjustment_Type , Is_Negative_Adjustment , Is_Void_Check , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Batch_Deduction_Id_Is_Deleted_Update_Count ON CapsPay.Tc_Timecard_Deduction (  Batch_Deduction_Id ASC  , Is_Deleted ASC  , Update_Count ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Deduction_Date , Deduction_Type_Id , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Deduction_Type_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Not_Taken_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Deduction_Type_Id ASC  , Is_Not_Taken ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Eor_Employee_Deduction_Id ASC  , Union_Contract_Deduction_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Calc_By , Calc_Rate , Client_Prod_Job_Num_Id , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Split , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_deduction_is_deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  )   INCLUDE ( Amount , Batch_Deduction_Id , Deduction_Type_Id , Eor_Employee_Deduction_Id , Is_One_Time_Deduction , Timecard_Deduction_Id , Timecard_Header_Id , Union_Contract_Deduction_Id , Update_Count )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id ON CapsPay.Tc_Timecard_Deduction (  Is_Deleted ASC  , Union_Contract_Deduction_Id ASC  )   With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX Ix_tc_timecard_deduction_is_not_taken_is_deleted ON CapsPay.Tc_Timecard_Deduction (  Is_Not_Taken ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Deduction_Type_Id , Is_Zero_Net , Timecard_Header_Id )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Calculated_On , Batch_Deduction_Id , Calc_By , Calc_Rate , Created_On , Deduction_Date , Deduction_Type_Id , Eor_Employee_Deduction_Id , Eor_Employee_Garnishment_Id , Eor_Employee_Minor_Trust_Fund_Id , Is_Not_Taken , Is_One_Time_Deduction , Is_Zero_Net , Note , Pr_Vendor_Id , Timecard_Deduction_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Union_Contract_Deduction_Id , Update_Count , Updated_By , Updated_On )  With Drop_Existing 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Deduction (  Union_Contract_Deduction_Id ASC  , Is_One_Time_Deduction ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  With Drop_Existing 
GO