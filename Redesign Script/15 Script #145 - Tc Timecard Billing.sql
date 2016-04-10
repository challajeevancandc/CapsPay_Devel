CREATE TABLE dbo.[Tc_Timecard_Billing_Fringe](
	[Timecard_Billing_Fringe_Id] [BIGINT] IDENTITY(1,1) PRIMARY KEY,
	[Timecard_Header_Id] [BIGINT] NULL,
	[Fr_Fringe_Line_Id] [INT] SPARSE  NULL,
	[Schedule_Occupation_Id] [INT] NULL,
	[Work_Date] [DATE] NULL,
	[Work_State] [VARCHAR](2) NULL,
	[Is_Flat] [BIT] NULL,
	[Amount_Billed_On] [DECIMAL](18, 2) NULL,
	[Taxable_Amount] [DECIMAL](18, 2) NULL,
	[Tax_Rate] [DECIMAL](16, 6) NULL,
	[Calc_By] [VARCHAR](5) NULL,
	[Amount] [DECIMAL](18, 2) NULL,
	[Description] [VARCHAR](50) NULL,
	[Country] [VARCHAR](2) NULL,
	[State] [VARCHAR](2) NULL,
	[Client_Prod_Job_Num_Id] [INT] SPARSE  NULL,
	[Tk1_Val_Fringe] [VARCHAR](20) NULL,
	[Tk1_Val] [VARCHAR](20) SPARSE  NULL,
	[Tk2_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk3_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk4_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk5_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk6_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk7_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk8_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk9_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk10_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk_Work_State] [VARCHAR](2) NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Created_On] [DATETIME] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	Temp_Id BIGINT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fringe] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Is_Flat]  DEFAULT ((0)) FOR [Is_Flat]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fringe] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Country]  DEFAULT ('US') FOR [Country]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fringe] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fringe] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Fringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Billing_Fringe_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
--REFERENCES dbo.[Tc_Timecard_Header] ([Timecard_Header_Id])
--GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Fringe] CHECK CONSTRAINT [FK_Tc_Timecard_Billing_Fringe_Timecard_Header_Id_Tc_Timecard_Header]
--GO


CREATE TABLE dbo.[Tc_Timecard_Billing_Tax](
	[Timecard_Billing_Tax_Id] [BIGINT] IDENTITY(1,1) PRIMARY KEY,
	[Timecard_Header_Id] [BIGINT] NULL,
	[Tax_Type_Id] [INT] SPARSE  NULL,
	[Schedule_Occupation_Id] [INT] NULL,
	[Work_Date] [DATE] NULL,
	[Work_State] [VARCHAR](2) NULL,
	[Is_Flat] [BIT] NULL,
	[Amount_Billed_On] [DECIMAL](18, 2) NULL,
	[Taxable_Amount] [DECIMAL](18, 2) NULL,
	[Tax_Rate] [DECIMAL](16, 6) NULL,
	[Calc_By] [VARCHAR](5) NULL,
	[Amount] [DECIMAL](18, 2) NULL,
	[Description] [VARCHAR](50) NULL,
	[Country] [VARCHAR](2) NULL,
	[State] [VARCHAR](2) NULL,
	[Client_Prod_Job_Num_Id] [INT] SPARSE  NULL,
	[Tk1_Val_Fringe] [VARCHAR](20) NULL,
	[Tk1_Val] [VARCHAR](20) SPARSE  NULL,
	[Tk2_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk3_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk4_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk5_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk6_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk7_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk8_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk9_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk10_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk_Work_State] [VARCHAR](2) NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Created_On] [DATETIME] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	Temp_Id BIGINT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Tax] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Flat]  DEFAULT ((0)) FOR [Is_Flat]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Tax] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Country]  DEFAULT ('US') FOR [Country]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Tax] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Tax] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Tax]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
--REFERENCES dbo.[Tc_Timecard_Header] ([Timecard_Header_Id])
--GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Tax] CHECK CONSTRAINT [FK_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tc_Timecard_Header]
--GO

CREATE TABLE dbo.[Tc_Timecard_Billing_Workers_Comp](
	[Timecard_Billing_Workers_Comp_Id] [BIGINT] IDENTITY(1,1) PRIMARY KEY,
	[Timecard_Header_Id] [BIGINT] NULL,
	[Wc_Code_Id] [INT] SPARSE  NULL,
	[Schedule_Occupation_Id] [INT] NULL,
	[Work_Date] [DATE] NULL,
	[Work_State] [VARCHAR](2) NULL,
	[Is_Flat] [BIT] NULL,
	[Amount_Billed_On] [DECIMAL](18, 2) NULL,
	[Taxable_Amount] [DECIMAL](18, 2) NULL,
	[Tax_Rate] [DECIMAL](16, 6) NULL,
	[Calc_By] [VARCHAR](5) NULL,
	[Amount] [DECIMAL](18, 2) NULL,
	[Description] [VARCHAR](50) NULL,
	[Country] [VARCHAR](2) NULL,
	[State] [VARCHAR](2) NULL,
	[Client_Prod_Job_Num_Id] [INT] SPARSE  NULL,
	[Tk1_Val_Fringe] [VARCHAR](20) NULL,
	[Tk1_Val] [VARCHAR](20) SPARSE  NULL,
	[Tk2_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk3_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk4_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk5_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk6_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk7_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk8_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk9_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk10_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk_Work_State] [VARCHAR](2) NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Created_On] [DATETIME] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	Temp_Id BIGINT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Workers_Comp] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Is_Flat]  DEFAULT ((0)) FOR [Is_Flat]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Workers_Comp] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Country]  DEFAULT ('US') FOR [Country]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Workers_Comp] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Workers_Comp] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Workers_Comp]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
--REFERENCES dbo.[Tc_Timecard_Header] ([Timecard_Header_Id])
--GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Workers_Comp] CHECK CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Tc_Timecard_Header]
--GO

CREATE TABLE dbo.[Tc_Timecard_Billing_Fee](
	[Timecard_Billing_Fee_Id] [BIGINT] IDENTITY(1,1) PRIMARY KEY,
	[Timecard_Header_Id] [BIGINT] NULL,
	[Fee_Type_Id] [INT] SPARSE  NULL,
	[Schedule_Occupation_Id] [INT] NULL,
	[Work_Date] [DATE] NULL,
	[Work_State] [VARCHAR](2) NULL,
	[Is_Flat] [BIT] NULL,
	[Amount_Billed_On] [DECIMAL](18, 2) NULL,
	[Taxable_Amount] [DECIMAL](18, 2) NULL,
	[Tax_Rate] [DECIMAL](16, 6) NULL,
	[Calc_By] [VARCHAR](5) NULL,
	[Amount] [DECIMAL](18, 2) NULL,
	[Description] [VARCHAR](50) NULL,
	[Country] [VARCHAR](2) NULL,
	[State] [VARCHAR](2) NULL,
	[Client_Prod_Job_Num_Id] [INT] SPARSE  NULL,
	[Tk1_Val_Fringe] [VARCHAR](20) NULL,
	[Tk1_Val] [VARCHAR](20) SPARSE  NULL,
	[Tk2_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk3_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk4_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk5_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk6_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk7_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk8_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk9_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk10_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk_Work_State] [VARCHAR](2) NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Created_On] [DATETIME] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	Temp_Id BIGINT NULL
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Flat]  DEFAULT ((0)) FOR [Is_Flat]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Country]  DEFAULT ('US') FOR [Country]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Fee]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
--REFERENCES dbo.[Tc_Timecard_Header] ([Timecard_Header_Id])
--GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Fee] CHECK CONSTRAINT [FK_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Tc_Timecard_Header]
--GO

CREATE TABLE dbo.[Tc_Timecard_Billing_Deduction](
	[Timecard_Billing_Deduction_Id] [BIGINT] IDENTITY(1,1) PRIMARY KEY,
	[Timecard_Header_Id] [BIGINT] NULL,
	[Deduction_Type_Id] [INT] SPARSE  NULL,
	[Schedule_Occupation_Id] [INT] NULL,
	[Work_Date] [DATE] NULL,
	[Work_State] [VARCHAR](2) NULL,
	[Is_Flat] [BIT] NULL,
	[Amount_Billed_On] [DECIMAL](18, 2) NULL,
	[Taxable_Amount] [DECIMAL](18, 2) NULL,
	[Tax_Rate] [DECIMAL](16, 6) NULL,
	[Calc_By] [VARCHAR](5) NULL,
	[Amount] [DECIMAL](18, 2) NULL,
	[Description] [VARCHAR](50) NULL,
	[Country] [VARCHAR](2) NULL,
	[State] [VARCHAR](2) NULL,
	[Client_Prod_Job_Num_Id] [INT] SPARSE  NULL,
	[Tk1_Val_Fringe] [VARCHAR](20) NULL,
	[Tk1_Val] [VARCHAR](20) SPARSE  NULL,
	[Tk2_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk3_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk4_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk5_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk6_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk7_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk8_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk9_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk10_Val] [VARCHAR](15) SPARSE  NULL,
	[Tk_Work_State] [VARCHAR](2) NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Created_On] [DATETIME] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	Temp_Id BIGINT NULL
) ON [PRIMARY]

SET ANSI_PADDING OFF
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Deduction] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Is_Flat]  DEFAULT ((0)) FOR [Is_Flat]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Deduction] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Country]  DEFAULT ('US') FOR [Country]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Deduction] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE dbo.[Tc_Timecard_Billing_Deduction] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Deduction]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
--REFERENCES dbo.[Tc_Timecard_Header] ([Timecard_Header_Id])
--GO

--ALTER TABLE dbo.[Tc_Timecard_Billing_Deduction] CHECK CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Tc_Timecard_Header]
--GO




INSERT INTO dbo.[Tc_Timecard_Billing_Fringe]
SELECT 
idTimecard_header,idFr_fringe_line,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='R'
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Fee]
SELECT  
idTimecard_header,idFee_type,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='F'
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Tax]
SELECT  
idTimecard_header,idTax_type,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='T'
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Workers_Comp]
SELECT  
idTimecard_header,idWc_code,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='W'
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Deduction]
SELECT  
idTimecard_header,idDeduction_type,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='D'
GO

----View Vw_Timecard_Billing
--CREATE VIEW dbo.Vw_Timecard_Billing
--AS
--  SELECT timecard_header_id,
--         deduction_type_id AS Line_Type_Id,
--         schedule_occupation_id,
--         work_date,
--         work_state,
--         is_flat,
--         amount_billed_on,
--         taxable_amount,
--         tax_rate,
--         calc_by,
--         amount,
--         description,
--         country,
--         state,
--         client_prod_job_num_id,
--         tk1_val_fringe,
--         tk1_val,
--         tk2_val,
--         tk3_val,
--         tk4_val,
--         tk5_val,
--         tk6_val,
--         tk7_val,
--         tk8_val,
--         tk9_val,
--         tk10_val,
--         tk_work_state,
--         is_deleted,
--         update_count,
--         created_on,
--         updated_on,
--         updated_by,
--         'D' AS Line_Type
--  FROM   dbo.tc_timecard_billing_deduction
--  UNION ALL
--  SELECT timecard_header_id,
--         fee_type_id AS Line_Type_Id,
--         schedule_occupation_id,
--         work_date,
--         work_state,
--         is_flat,
--         amount_billed_on,
--         taxable_amount,
--         tax_rate,
--         calc_by,
--         amount,
--         description,
--         country,
--         state,
--         client_prod_job_num_id,
--         tk1_val_fringe,
--         tk1_val,
--         tk2_val,
--         tk3_val,
--         tk4_val,
--         tk5_val,
--         tk6_val,
--         tk7_val,
--         tk8_val,
--         tk9_val,
--         tk10_val,
--         tk_work_state,
--         is_deleted,
--         update_count,
--         created_on,
--         updated_on,
--         updated_by,
--         'F' AS Line_Type
--  FROM   dbo.tc_timecard_billing_fee
--  UNION ALL
--  SELECT timecard_header_id,
--         fr_fringe_line_id AS Line_Type_Id,
--         schedule_occupation_id,
--         work_date,
--         work_state,
--         is_flat,
--         amount_billed_on,
--         taxable_amount,
--         tax_rate,
--         calc_by,
--         amount,
--         description,
--         country,
--         state,
--         client_prod_job_num_id,
--         tk1_val_fringe,
--         tk1_val,
--         tk2_val,
--         tk3_val,
--         tk4_val,
--         tk5_val,
--         tk6_val,
--         tk7_val,
--         tk8_val,
--         tk9_val,
--         tk10_val,
--         tk_work_state,
--         is_deleted,
--         update_count,
--         created_on,
--         updated_on,
--         updated_by,
--         'R' AS Line_Type
--  FROM   dbo.tc_timecard_billing_fringe
--  UNION ALL
--  SELECT timecard_header_id,
--         tax_type_id AS Line_Type_Id,
--         schedule_occupation_id,
--         work_date,
--         work_state,
--         is_flat,
--         amount_billed_on,
--         taxable_amount,
--         tax_rate,
--         calc_by,
--         amount,
--         description,
--         country,
--         state,
--         client_prod_job_num_id,
--         tk1_val_fringe,
--         tk1_val,
--         tk2_val,
--         tk3_val,
--         tk4_val,
--         tk5_val,
--         tk6_val,
--         tk7_val,
--         tk8_val,
--         tk9_val,
--         tk10_val,
--         tk_work_state,
--         is_deleted,
--         update_count,
--         created_on,
--         updated_on,
--         updated_by,
--         'T' AS Line_Type
--  FROM   dbo.tc_timecard_billing_tax
--  UNION ALL
--  SELECT timecard_header_id,
--         wc_code_id AS Line_Type_Id,
--         schedule_occupation_id,
--         work_date,
--         work_state,
--         is_flat,
--         amount_billed_on,
--         taxable_amount,
--         tax_rate,
--         calc_by,
--         amount,
--         description,
--         country,
--         state,
--         client_prod_job_num_id,
--         tk1_val_fringe,
--         tk1_val,
--         tk2_val,
--         tk3_val,
--         tk4_val,
--         tk5_val,
--         tk6_val,
--         tk7_val,
--         tk8_val,
--         tk9_val,
--         tk10_val,
--         tk_work_state,
--         is_deleted,
--         update_count,
--         created_on,
--         updated_on,
--         updated_by,
--         'W' AS Line_Type
--  FROM   dbo.tc_timecard_billing_workers_comp