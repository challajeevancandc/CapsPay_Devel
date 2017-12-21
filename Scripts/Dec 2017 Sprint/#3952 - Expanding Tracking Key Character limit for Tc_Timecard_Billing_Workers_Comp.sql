Drop Index [IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp] 
GO
Drop Index [IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted_Wc_Code_Id] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp]
GO
Drop Index [Ix_tc_timecard_billing_workers_comp_timecard_header_id_is_deleted] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp]
GO
Drop Index [IX_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Work_Date_Is_Deleted_Wc_Code_Id] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp]
GO

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk1_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk2_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk3_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk4_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk5_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk6_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk7_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk8_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk9_Val VARCHAR(20)

ALTER TABLE CapsPay.Tc_Timecard_Billing_Workers_Comp ALTER COLUMN Tk10_Val VARCHAR(20)


CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp] (  Is_Deleted ASC  )
INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , 
State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Workers_Comp_Id , Timecard_Header_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , 
Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )  With DROP_EXISTING
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted_Wc_Code_Id] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp] (  Is_Deleted ASC  , Wc_Code_Id ASC  )   INCLUDE ( Amount , Amount_Billed_On , Schedule_Occupation_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Work_Date )  With DROP_EXISTING
GO

CREATE NONCLUSTERED INDEX [Ix_tc_timecard_billing_workers_comp_timecard_header_id_is_deleted] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp] (  Timecard_Header_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Amount , Amount_Billed_On , Calc_By , Client_Prod_Job_Num_Id , Country , Created_On , Description , Is_Flat , Schedule_Occupation_Id , State , Tax_Rate , Taxable_Amount , Temp_Id , Timecard_Billing_Workers_Comp_Id , Tk_Work_State , Tk1_Val , Tk1_Val_Fringe , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val , Update_Count , Updated_By , Updated_On , Wc_Code_Id , Wc_State_Id , Work_Date , Work_State )  With DROP_EXISTING
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Work_Date_Is_Deleted_Wc_Code_Id] ON CapsPay.[Tc_Timecard_Billing_Workers_Comp] (  Timecard_Header_Id ASC  , Work_Date ASC  , Is_Deleted ASC  , Wc_Code_Id ASC  )   INCLUDE ( Amount , Amount_Billed_On , Schedule_Occupation_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val )  With DROP_EXISTING
GO
