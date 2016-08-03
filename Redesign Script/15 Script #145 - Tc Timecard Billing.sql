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
	[Is_Deleted] SMALLINT NULL,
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
	Tax_Type VARCHAR(50),
	[Is_Deleted] SMALLINT NULL,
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
	[Wc_Code_Id] [SMALLINT] SPARSE  NULL,
	 Wc_State_Id INT SPARSE NULL,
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
	[Is_Deleted] SMALLINT NULL,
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
     Wc_Code_Id SMALLINT NULL,
     Wc_State_Id INT NULL,
     Fr_Fringe_Line_Id INT NULL,
     Line_Type VARCHAR(1),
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
	[Is_Deleted] SMALLINT NULL,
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
	[Is_Deleted] SMALLINT NULL,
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




INSERT INTO dbo.[Tc_Timecard_Billing_Fee]
SELECT  
idTimecard_header,idFee_type,idWc_code,NULL AS Wc_State_Id,idFr_fringe_line,Line_Type,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type IN ('F','R')
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Tax]
SELECT  
idTimecard_header,idTax_type,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,tax_type,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='T'
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Workers_Comp]
SELECT  
idTimecard_header,idWc_code,NULL AS Wc_State_Id,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='W'
GO
INSERT INTO dbo.[Tc_Timecard_Billing_Deduction]
SELECT  
idTimecard_header,idDeduction_type,idScheduleOccupation,Work_Date,Work_State,Is_Flat,billed_on,Taxable,Tax_Rate,Calc_By,Amount,Description,Country,State,idclient_prod_job_num,Tk1_Val_Fringe,Tk1_Val,Tk2_Val,Tk3_Val,Tk4_Val,Tk5_Val,Tk6_Val,Tk7_Val,Tk8_Val,Tk9_Val,Tk10_Val,Tk_Work_State,Deleted,Update_Count,create_datetime,update_datetime,update_user,NULL AS temp_id
FROM dbo.Tc_Timecard_Billing WHERE Line_Type='D'
GO