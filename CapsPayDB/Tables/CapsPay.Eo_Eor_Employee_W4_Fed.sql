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
[Last_Payroll_Input_Id] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_W4_Fed] ADD CONSTRAINT [PK_Eo_Eor_Employee_W4_Fed] PRIMARY KEY CLUSTERED  ([Eor_Employee_W4_Fed_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_W4_Fed_Sui_State ON CapsPay.Eo_Eor_Employee_W4_Fed ( Is_Deleted ASC )   INCLUDE ( Eor_Employee_Id , Is_Specify_Sui_State , Sui_State)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Created_On] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Created_On]) INCLUDE ([Eor_Employee_W4_Fed_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Effective_Date] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Effective_Date]) INCLUDE ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Additional_Wh], [Effective_Date], [Exempt_Expiry], [Filing_Status], [Is_Fwt_Exempt], [Is_Irs_Status_Lock], [Is_Latest], [Is_Specify_Sui_State], [Is_Sui_Res_State], [Num_Allowances], [Res_State], [Sui_State], [Update_Count], [Updated_By], [Updated_On], Is_Current_W4_Federal)  ON [PRIMARY]
GO
CREATE INDEX IX_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Effective_Date_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_Fed(Eor_Employee_Id,Effective_Date,Is_Deleted) INCLUDE(Eor_Employee_W4_Fed_Id) ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Is_Deleted]) INCLUDE ([Additional_Wh], [Effective_Date], [Eor_Employee_Id], [Filing_Status], [Is_Latest], [Num_Allowances], [Res_State],[Is_Specify_Sui_State], [Sui_State],[Is_Current_W4_Federal]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_Fed_Is_Sui_Res_State_Is_Deleted_Is_Latest] ON [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Is_Latest], [Is_Sui_Res_State], [Is_Deleted]) INCLUDE ([Res_State], [Eor_Employee_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_W4_Fed] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_W4_Fed_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_W4_Fed]
ON [CapsPay].[Eo_Eor_Employee_W4_Fed]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_W4_Fed
    (
        Eor_Employee_W4_Fed_Id,
        Eor_Employee_Id,
        Effective_Date,
        Filing_Status,
        Num_Allowances,
        Additional_Wh,
        Is_Fwt_Exempt,
        Exempt_Expiry,
        Is_Sui_Res_State,
        Is_Specify_Sui_State,
        Res_State,
        Sui_State,
        Is_Irs_Status_Lock,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Latest,
        Is_Multiple_Jobs,
        Dependent_Amounts,
        Other_Income,
        Deductions,
        Is_Current_W4_Federal,
        Include_GTL_Income_In_FIT,
        Job_Pension_Total,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Employee_W4_Fed_Id,
           dd.Eor_Employee_Id,
           dd.Effective_Date,
           dd.Filing_Status,
           dd.Num_Allowances,
           dd.Additional_Wh,
           dd.Is_Fwt_Exempt,
           dd.Exempt_Expiry,
           dd.Is_Sui_Res_State,
           dd.Is_Specify_Sui_State,
           dd.Res_State,
           dd.Sui_State,
           dd.Is_Irs_Status_Lock,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Latest,
           dd.Is_Multiple_Jobs,
           dd.Dependent_Amounts,
           dd.Other_Income,
           dd.Deductions,
           dd.Is_Current_W4_Federal,
           dd.Include_GTL_Income_In_FIT,
           dd.Job_Pension_Total,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_W4_Fed_Id = dd.Eor_Employee_W4_Fed_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Filing_Status, '') != ISNULL(dd.Filing_Status, '')
              OR ISNULL(id.Num_Allowances, 0) != ISNULL(dd.Num_Allowances, 0)
              OR ISNULL(id.Additional_Wh, 0) != ISNULL(dd.Additional_Wh, 0)
              OR ISNULL(id.Is_Fwt_Exempt, 0) != ISNULL(dd.Is_Fwt_Exempt, 0)
              OR ISNULL(id.Exempt_Expiry, '') != ISNULL(dd.Exempt_Expiry, '')
              OR ISNULL(id.Is_Sui_Res_State, 0) != ISNULL(dd.Is_Sui_Res_State, 0)
              OR ISNULL(id.Is_Specify_Sui_State, 0) != ISNULL(dd.Is_Specify_Sui_State, 0)
              OR ISNULL(id.Res_State, '') != ISNULL(dd.Res_State, '')
              OR ISNULL(id.Sui_State, '') != ISNULL(dd.Sui_State, '')
              OR ISNULL(id.Is_Irs_Status_Lock, 0) != ISNULL(dd.Is_Irs_Status_Lock, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Latest, 0) != ISNULL(dd.Is_Latest, 0)
              OR ISNULL(id.Is_Multiple_Jobs, 0) != ISNULL(dd.Is_Multiple_Jobs, 0)
              OR ISNULL(id.Dependent_Amounts, 0) != ISNULL(dd.Dependent_Amounts, 0)
              OR ISNULL(id.Other_Income, 0) != ISNULL(dd.Other_Income, 0)
              OR ISNULL(id.Deductions, 0) != ISNULL(dd.Deductions, 0)
              OR ISNULL(id.Is_Current_W4_Federal, 0) != ISNULL(dd.Is_Current_W4_Federal, 0)
              OR ISNULL(id.Include_GTL_Income_In_FIT, 0) != ISNULL(dd.Include_GTL_Income_In_FIT, 0)
              OR ISNULL(id.Job_Pension_Total, 0) != ISNULL(dd.Job_Pension_Total, 0)
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO