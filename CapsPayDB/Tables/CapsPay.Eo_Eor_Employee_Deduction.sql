CREATE TABLE [CapsPay].[Eo_Eor_Employee_Deduction]
(
[Eor_Employee_Deduction_Id] [int] NOT NULL IDENTITY(27447, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Deduction_Type_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Description] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Billable_Deduction] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Is_Billable_Deduction] DEFAULT ((0)),
[Client_Id] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_On] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_Rate] [decimal] (16, 6) NULL,
[Pay_Cycle] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Cap_Lifetime_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Cap_Lifetime_Amt] DEFAULT ((0.00)),
[Cap_Ytd_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Cap_Ytd_Amt] DEFAULT ((0.00)),
[Cap_Work_Period_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Cap_Work_Period_Amt] DEFAULT ((0.00)),
[Cap_Month_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Cap_Month_Amt] DEFAULT ((0.00)),
[Cap_Check_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Cap_Check_Amt] DEFAULT ((0.00)),
[Pr_Vendor_Id] [int] NULL,
[Bank_Route] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Net_Check_Min] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Net_Check_Min] DEFAULT ((0.00)),
[Inactive_Reason] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Priority] [smallint] NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Priority] DEFAULT ((10)),
[Effective_Date] [datetime] NULL,
[Cap_Ytd_Catchup_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Cap_Ytd_Catchup_Amt] DEFAULT ((0.00)),
[Is_Zero_Net] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Zero_Net] DEFAULT ((0)),
[Emp_Match_Pct] [decimal] (16, 4) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Emp_Match_Pct] DEFAULT ((0.0000)),
[Emp_Match_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Emp_Match_Amt] DEFAULT ((0.00)),
[Is_Active] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Is_Active] DEFAULT ((1)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Deduction_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Restrict_To_Client_Parent] [bit] NOT NULL CONSTRAINT [DF__Eo_Eor_Em__Is_Re__114F5774] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Last_Payroll_Input_Id] [bigint] NULL,
[Wire_Template_Id] varchar(10) NULL
CONSTRAINT [PK_Eo_Eor_Employee_Deduction] PRIMARY KEY CLUSTERED
(
	[Eor_Employee_Deduction_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Deduction])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Calc_By_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Calc_By], [Is_Deleted]) INCLUDE ([Client_Id], [Deduction_Type_Id], [Description], [Effective_Date], [Eor_Employee_Id], [Invoice_Group_Id], [Pay_Cycle], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Deduction_Type_Id_Is_Active_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Deduction_Type_Id], [Is_Active], [Is_Deleted]) INCLUDE ([Eor_Employee_Id], [Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Calc_By], [Calc_On], [Calc_Rate], [Cap_Check_Amt], [Cap_Lifetime_Amt], [Cap_Month_Amt], [Cap_Work_Period_Amt], [Cap_Ytd_Amt], [Cap_Ytd_Catchup_Amt], [Client_Id], [Deduction_Type_Id], [Description], [Effective_Date], [Emp_Match_Amt], [Emp_Match_Pct], [Inactive_Reason], [Invoice_Group_Id], [Is_Active], [Is_Zero_Net], [Net_Check_Min], [Pay_Cycle], [Pr_Vendor_Id], [Priority], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Deduction_Type_Id], [Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Is_Deleted_Eor_Employee_Id_Deduction_Type_Id] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Invoice_Group_Id], [Is_Deleted], [Eor_Employee_Id], [Deduction_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Is_Active_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Is_Active], [Is_Deleted]) INCLUDE ([Client_Id], [Deduction_Type_Id], [Effective_Date], [Eor_Employee_Deduction_Id], [Eor_Employee_Id], [Invoice_Group_Id], [Pay_Cycle], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Deduction_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Deduction] ([Is_Deleted]) INCLUDE ([Calc_By], [Cap_Check_Amt], [Cap_Lifetime_Amt], [Cap_Ytd_Amt], [Client_Id], [Deduction_Type_Id], [Description], [Effective_Date], [Eor_Employee_Deduction_Id], [Eor_Employee_Id], [Invoice_Group_Id], [Pay_Cycle], [Pr_Vendor_Id], [Union_Local_Id],[Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Deduction_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Deduction]
ON [CapsPay].[Eo_Eor_Employee_Deduction]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Deduction
    (
        Eor_Employee_Deduction_Id,
        Eor_Employee_Id,
        Deduction_Type_Id,
        Union_Contract_Id,
        Union_Local_Id,
        Description,
        Is_Billable_Deduction,
        Client_Id,
        Invoice_Group_Id,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val,
        Calc_By,
        Calc_On,
        Calc_Rate,
        Pay_Cycle,
        Cap_Lifetime_Amt,
        Cap_Ytd_Amt,
        Cap_Work_Period_Amt,
        Cap_Month_Amt,
        Cap_Check_Amt,
        Pr_Vendor_Id,
        Bank_Route,
        Net_Check_Min,
        Inactive_Reason,
        Priority,
        Effective_Date,
        Cap_Ytd_Catchup_Amt,
        Is_Zero_Net,
        Emp_Match_Pct,
        Emp_Match_Amt,
        Is_Active,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Restrict_To_Client_Parent,
        Last_Payroll_Input_Id,
		Wire_Template_Id
    )
    SELECT dd.Eor_Employee_Deduction_Id,
           dd.Eor_Employee_Id,
           dd.Deduction_Type_Id,
           dd.Union_Contract_Id,
           dd.Union_Local_Id,
           dd.Description,
           dd.Is_Billable_Deduction,
           dd.Client_Id,
           dd.Invoice_Group_Id,
           dd.Tk1_Val,
           dd.Tk2_Val,
           dd.Tk3_Val,
           dd.Tk4_Val,
           dd.Tk5_Val,
           dd.Tk6_Val,
           dd.Tk7_Val,
           dd.Tk8_Val,
           dd.Tk9_Val,
           dd.Tk10_Val,
           dd.Calc_By,
           dd.Calc_On,
           dd.Calc_Rate,
           dd.Pay_Cycle,
           dd.Cap_Lifetime_Amt,
           dd.Cap_Ytd_Amt,
           dd.Cap_Work_Period_Amt,
           dd.Cap_Month_Amt,
           dd.Cap_Check_Amt,
           dd.Pr_Vendor_Id,
           dd.Bank_Route,
           dd.Net_Check_Min,
           dd.Inactive_Reason,
           dd.Priority,
           dd.Effective_Date,
           dd.Cap_Ytd_Catchup_Amt,
           dd.Is_Zero_Net,
           dd.Emp_Match_Pct,
           dd.Emp_Match_Amt,
           dd.Is_Active,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Restrict_To_Client_Parent,
           dd.Last_Payroll_Input_Id,
		   dd.Wire_Template_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Deduction_Id = dd.Eor_Employee_Deduction_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Deduction_Type_Id, 0) != ISNULL(dd.Deduction_Type_Id, 0)
              OR ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Billable_Deduction, 0) != ISNULL(dd.Is_Billable_Deduction, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
              OR ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
              OR ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
              OR ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
              OR ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
              OR ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
              OR ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
              OR ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
              OR ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
              OR ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
              OR ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
              OR ISNULL(id.Calc_On, '') != ISNULL(dd.Calc_On, '')
              OR ISNULL(id.Calc_Rate, 0) != ISNULL(dd.Calc_Rate, 0)
              OR ISNULL(id.Pay_Cycle, '') != ISNULL(dd.Pay_Cycle, '')
              OR ISNULL(id.Cap_Lifetime_Amt, 0) != ISNULL(dd.Cap_Lifetime_Amt, 0)
              OR ISNULL(id.Cap_Ytd_Amt, 0) != ISNULL(dd.Cap_Ytd_Amt, 0)
              OR ISNULL(id.Cap_Work_Period_Amt, 0) != ISNULL(dd.Cap_Work_Period_Amt, 0)
              OR ISNULL(id.Cap_Month_Amt, 0) != ISNULL(dd.Cap_Month_Amt, 0)
              OR ISNULL(id.Cap_Check_Amt, 0) != ISNULL(dd.Cap_Check_Amt, 0)
              OR ISNULL(id.Pr_Vendor_Id, 0) != ISNULL(dd.Pr_Vendor_Id, 0)
              OR ISNULL(id.Bank_Route, '') != ISNULL(dd.Bank_Route, '')
              OR ISNULL(id.Net_Check_Min, 0) != ISNULL(dd.Net_Check_Min, 0)
              OR ISNULL(id.Inactive_Reason, '') != ISNULL(dd.Inactive_Reason, '')
              OR ISNULL(id.Priority, 0) != ISNULL(dd.Priority, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Cap_Ytd_Catchup_Amt, 0) != ISNULL(dd.Cap_Ytd_Catchup_Amt, 0)
              OR ISNULL(id.Is_Zero_Net, 0) != ISNULL(dd.Is_Zero_Net, 0)
              OR ISNULL(id.Emp_Match_Pct, 0) != ISNULL(dd.Emp_Match_Pct, 0)
              OR ISNULL(id.Emp_Match_Amt, 0) != ISNULL(dd.Emp_Match_Amt, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Restrict_To_Client_Parent, 0) != ISNULL(dd.Is_Restrict_To_Client_Parent, 0)
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
			  OR ISNULL(id.Wire_Template_Id, '') != ISNULL(dd.Wire_Template_Id, '')
		  
          );
END;

GO