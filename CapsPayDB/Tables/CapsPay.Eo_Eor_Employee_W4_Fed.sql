CREATE TABLE [CapsPay].[Eo_Eor_Employee_W4_Fed]
(
[Eor_Employee_W4_Fed_Id] [bigint] NOT NULL IDENTITY(1537113, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Effective_Date] [datetime] NULL,
[Filing_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Num_Allowances] [smallint] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Num_Allowances] DEFAULT ((0)),
[Additional_Wh] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Additional_Wh] DEFAULT ((0.00)),
[Is_Fwt_Exempt] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Fwt_Exempt] DEFAULT ((0)),
[Exempt_Expiry] [date] NULL,
[Is_Sui_Res_State] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Sui_Res_State] DEFAULT ((0)),
[Is_Specify_Sui_State] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Specify_Sui_State] DEFAULT ((0)),
[Res_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sui_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Irs_Status_Lock] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Irs_Status_Lock] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Latest] [bit] NULL CONSTRAINT [DF__eo_eor_em__Is_La__02EB5E2D] DEFAULT ((1)),
[Is_Multiple_Jobs] [bit] NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Multiple_Jobs] DEFAULT ((0)),
[Dependent_Amounts] [decimal] (16, 2) NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Dependent_Amounts] DEFAULT ((0.00)),
[Other_Income] [decimal] (16, 2) NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Other_Income] DEFAULT ((0.00)),
[Deductions] [decimal] (16, 2) NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Deductions] DEFAULT ((0.00)),
[Is_Current_W4_Federal] [bit] NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Is_Current_W4_Federal_In_Use] DEFAULT ((0)),
[Include_GTL_Income_In_FIT] [bit]  NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Include_GTL_Income_In_FIT] DEFAULT ((0)),
[Job_Pension_Total] [decimal] (16, 2)  NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_Fed_Job_Pension_Total] DEFAULT ((0.00)),
[Last_Payroll_Input_Id] [bigint] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_W4_Fed] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_W4_Fed_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_W4_Fed] )
)
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_W4_Fed] ADD CONSTRAINT [PK_Eo_Eor_Employee_W4_Fed] PRIMARY KEY CLUSTERED  ([Eor_Employee_W4_Fed_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Sui_State ON CapsPay.Eo_Eor_Employee_W4_Fed ( Is_Deleted ASC )   INCLUDE ( Eor_Employee_Id , Is_Specify_Sui_State , Sui_State)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Created_On] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Created_On]) INCLUDE ([Eor_Employee_W4_Fed_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Effective_Date] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Effective_Date]) INCLUDE ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Additional_Wh], [Effective_Date], [Exempt_Expiry], [Filing_Status], [Is_Fwt_Exempt], [Is_Irs_Status_Lock], [Is_Latest], [Is_Specify_Sui_State], [Is_Sui_Res_State], [Num_Allowances], [Res_State], [Sui_State], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Is_Deleted]) INCLUDE ([Additional_Wh], [Effective_Date], [Eor_Employee_Id], [Filing_Status], [Is_Latest], [Num_Allowances], [Res_State],[Is_Specify_Sui_State], [Sui_State]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_W4_Fed] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
