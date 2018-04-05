DROP INDEX IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Tax

DROP INDEX IX_Tc_Timecard_Billing_Deduction_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction

DROP INDEX IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Deduction

DROP INDEX IX_Tc_Timecard_Billing_Fee_Is_Deleted ON CapsPay.Tc_Timecard_Billing_Fee

DROP INDEX Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted ON CapsPay.Tc_Timecard_Billing_Fee 


ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Gross ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Em_Project_Employee_Expense ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Em_Project_Employee_Expense ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Em_Project_Employee_Expense ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Em_Project_Employee_Expense ALTER COLUMN Tk5_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Tax ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Expense ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Expense ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Expense ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Expense ALTER COLUMN Tk5_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Fee ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Fr_Fringe_Mapping ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Fr_Fringe_Mapping ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Fr_Fringe_Mapping ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Fr_Fringe_Mapping ALTER COLUMN Tk5_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Tc_Timecard_Billing_Deduction ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Deduction ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Cl_Project_Batch_Fee ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk2_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk3_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk4_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk5_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Fee ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Pa_Batch_Expense_Costcode_Mapping ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Expense_Costcode_Mapping ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Expense_Costcode_Mapping ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Expense_Costcode_Mapping ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Expense_Costcode_Mapping ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Pa_Batch_Gross_Costcode_Mapping ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Gross_Costcode_Mapping ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Gross_Costcode_Mapping ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Gross_Costcode_Mapping ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Gross_Costcode_Mapping ALTER COLUMN Tk10_Val VARCHAR(20)

ALTER TABLE CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ALTER COLUMN Tk6_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ALTER COLUMN Tk7_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ALTER COLUMN Tk8_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ALTER COLUMN Tk9_Val VARCHAR(20)
ALTER TABLE CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping ALTER COLUMN Tk10_Val VARCHAR(20)


CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted]
  ON CapsPay.[Tc_Timecard_Billing_Tax] ( timecard_header_id ASC, is_deleted ASC )
  INCLUDE ( Amount, Amount_Billed_On, Calc_By, Client_Prod_Job_Num_Id, Country, Created_On, Description, Is_Flat, Schedule_Occupation_Id, State, Tax_Rate, Tax_Type_Id, Taxable_Amount, Temp_Id,
Timecard_Billing_Tax_Id, Tk_Work_State, Tk1_Val, Tk1_Val_Fringe, Tk10_Val, Tk2_Val, Tk3_Val, Tk4_Val, Tk5_Val, Tk6_Val, Tk7_Val, Tk8_Val, Tk9_Val, Update_Count, Updated_By, Updated_On, Work_Date,
Work_State )

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fee_Is_Deleted]
  ON CapsPay.[Tc_Timecard_Billing_Fee] ( is_deleted ASC )
  INCLUDE ( Amount, Amount_Billed_On, Calc_By, Client_Prod_Job_Num_Id, Country, Created_On, Description, Fee_Type_Id, Fr_Fringe_Line_Id, Is_Flat, Line_Type, Schedule_Occupation_Id, State, Tax_Rate,
Taxable_Amount, Temp_Id, Timecard_Billing_Fee_Id, Timecard_Header_Id, Tk_Work_State, Tk1_Val, Tk1_Val_Fringe, Tk10_Val, Tk2_Val, Tk3_Val, Tk4_Val, Tk5_Val, Tk6_Val, Tk7_Val, Tk8_Val, Tk9_Val,
Update_Count, Updated_By, Updated_On, Wc_Code_Id, Wc_State_Id, Work_Date, Work_State )

CREATE NONCLUSTERED INDEX [Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted]
  ON CapsPay.[Tc_Timecard_Billing_Fee] ( timecard_header_id ASC, is_deleted ASC )
  INCLUDE ( Amount, Amount_Billed_On, Calc_By, Client_Prod_Job_Num_Id, Country, Created_On, Description, Fee_Type_Id, Fr_Fringe_Line_Id, Is_Flat, Line_Type, Schedule_Occupation_Id, State, Tax_Rate,
Taxable_Amount, Temp_Id, Timecard_Billing_Fee_Id, Tk_Work_State, Tk1_Val, Tk1_Val_Fringe, Tk10_Val, Tk2_Val, Tk3_Val, Tk4_Val, Tk5_Val, Tk6_Val, Tk7_Val, Tk8_Val, Tk9_Val, Update_Count, Updated_By,
Updated_On, Wc_Code_Id, Work_Date, Work_State )

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Is_Deleted]
  ON CapsPay.[Tc_Timecard_Billing_Deduction] ( is_deleted ASC )
  INCLUDE ( Amount, Amount_Billed_On, Client_Prod_Job_Num_Id, Deduction_Type_Id, Description, Schedule_Occupation_Id, Timecard_Billing_Deduction_Id, Timecard_Header_Id, Tk1_Val, Tk1_Val_Fringe,
Tk10_Val, Tk2_Val, Tk3_Val, Tk4_Val, Tk5_Val, Tk6_Val, Tk7_Val, Tk8_Val, Tk9_Val, Work_Date, Work_State ) WITH Drop_Existing

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_State]
  ON CapsPay.[Tc_Timecard_Billing_Deduction] ( state ASC )

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted]
  ON CapsPay.[Tc_Timecard_Billing_Deduction] ( timecard_header_id ASC, is_deleted ASC )
  INCLUDE ( Amount, Amount_Billed_On, Calc_By, Client_Prod_Job_Num_Id, Deduction_Type_Id, Description, Schedule_Occupation_Id, State, Tax_Rate, Taxable_Amount, Tk_Work_State, Tk1_Val, Tk1_Val_Fringe,
Tk10_Val, Tk2_Val, Tk3_Val, Tk4_Val, Tk5_Val, Tk6_Val, Tk7_Val, Tk8_Val, Tk9_Val, Update_Count, Work_Date, Work_State ) 
