CREATE TABLE [CapsPay].[Pr_Pay_Type]
(
[Pay_Type_Id] [int] NOT NULL IDENTITY(2530, 1) NOT FOR REPLICATION,
[Pay_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [smallint] NULL CONSTRAINT [DF_Pr_Pay_Type_Sort_Order] DEFAULT ((0)),
[Is_Multiple] [bit] NULL,
[Is_Usage] [bit] NULL,
[Is_Other_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Other_Pay] DEFAULT ((0)),
[Scale] [decimal] (16, 4) NULL CONSTRAINT [DF_Pr_Pay_Type_Scale] DEFAULT ((1.0000)),
[Is_Vacation] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Vacation] DEFAULT ((0)),
[Is_Holiday] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Holiday] DEFAULT ((0)),
[Is_Misc] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Misc] DEFAULT ((0)),
[Is_Expense] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Expense] DEFAULT ((0)),
[Is_Taxable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Taxable] DEFAULT ((0)),
[Is_Compable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Compable] DEFAULT ((0)),
[Is_Fringeable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Fringeable] DEFAULT ((0)),
[Is_Commissionable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Commissionable] DEFAULT ((0)),
[Is_Feesable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Feesable] DEFAULT ((0)),
[Is_Regular_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Regular_Pay] DEFAULT ((0)),
[Is_Overtime_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Overtime_Pay] DEFAULT ((0)),
[Is_Supplemental_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Supplemental_Pay] DEFAULT ((0)),
[Rev_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Pr_Pay_Type_Status] DEFAULT ('A'),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Pay_Type_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Pr_Pay_Type_Updated_By] DEFAULT ((0)),
[Is_Artist] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Artist] DEFAULT ((0)),
[Is_Show_Hours] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Show_Hours] DEFAULT ((0)),
[Is_Show_Location] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Show_Location] DEFAULT ((0)),
[Is_Sicktime_Accrual] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Sicktime_Accrual] DEFAULT ((0)),
[is_worked_hours] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Ty_Is_Worked_Hours] DEFAULT ((0)) ,
[Is_Pt_Worked_Hours] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Pt_Worked_Hours] DEFAULT ((0)),
[Is_Pt_Non_Worked_Hours] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Pt_Non_Worked_Hours] DEFAULT ((0)),
[Is_Fica_And_Med_Exempt] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Fica_And_Med_Exempt] DEFAULT ((0)),
[Is_SDI_Exempt] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_SDI_Exempt] DEFAULT ((0)),
[Is_Sick_Pay] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Sick_Pay] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Meal_Penalty] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Meal_Penalty] DEFAULT ((0)),
[Is_Nondiscretionary] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Nondiscretionary] DEFAULT ((0))
CONSTRAINT [PK_Pr_Pay_Type] PRIMARY KEY CLUSTERED
(
	[Pay_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Pay_Type])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Pay_Type]
ON [CapsPay].[Pr_Pay_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Pay_Type
    (
        Pay_Type_Id,
        Pay_Type,
        Description,
        Sort_Order,
        Is_Multiple,
        Is_Usage,
        Is_Other_Pay,
        Scale,
        Is_Vacation,
        Is_Holiday,
        Is_Misc,
        Is_Expense,
        Is_Taxable,
        Is_Compable,
        Is_Fringeable,
        Is_Commissionable,
        Is_Feesable,
        Is_Regular_Pay,
        Is_Overtime_Pay,
        Is_Supplemental_Pay,
        Rev_Mask,
        Exp_Mask,
        Rev_Mask_Corp,
        Exp_Mask_Corp,
        Status,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Artist,
        Is_Show_Hours,
        Is_Show_Location,
        Is_Sicktime_Accrual,
        is_worked_hours,
        Is_Pt_Worked_Hours,
        Is_Pt_Non_Worked_Hours,
        Is_Fica_And_Med_Exempt,
        Is_SDI_Exempt,
        Is_Sick_Pay,
        Is_Meal_Penalty,
        Is_Nondiscretionary
    )
    SELECT dd.Pay_Type_Id,
           dd.Pay_Type,
           dd.Description,
           dd.Sort_Order,
           dd.Is_Multiple,
           dd.Is_Usage,
           dd.Is_Other_Pay,
           dd.Scale,
           dd.Is_Vacation,
           dd.Is_Holiday,
           dd.Is_Misc,
           dd.Is_Expense,
           dd.Is_Taxable,
           dd.Is_Compable,
           dd.Is_Fringeable,
           dd.Is_Commissionable,
           dd.Is_Feesable,
           dd.Is_Regular_Pay,
           dd.Is_Overtime_Pay,
           dd.Is_Supplemental_Pay,
           dd.Rev_Mask,
           dd.Exp_Mask,
           dd.Rev_Mask_Corp,
           dd.Exp_Mask_Corp,
           dd.Status,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Artist,
           dd.Is_Show_Hours,
           dd.Is_Show_Location,
           dd.Is_Sicktime_Accrual,
           dd.is_worked_hours,
           dd.Is_Pt_Worked_Hours,
           dd.Is_Pt_Non_Worked_Hours,
           dd.Is_Fica_And_Med_Exempt,
           dd.Is_SDI_Exempt,
           dd.Is_Sick_Pay,
           dd.Is_Meal_Penalty,
           dd.Is_Nondiscretionary
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pay_Type_Id = dd.Pay_Type_Id
    WHERE (
              ISNULL(id.Pay_Type, '') != ISNULL(dd.Pay_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
              OR ISNULL(id.Is_Multiple, 0) != ISNULL(dd.Is_Multiple, 0)
              OR ISNULL(id.Is_Usage, 0) != ISNULL(dd.Is_Usage, 0)
              OR ISNULL(id.Is_Other_Pay, 0) != ISNULL(dd.Is_Other_Pay, 0)
              OR ISNULL(id.Scale, 0) != ISNULL(dd.Scale, 0)
              OR ISNULL(id.Is_Vacation, 0) != ISNULL(dd.Is_Vacation, 0)
              OR ISNULL(id.Is_Holiday, 0) != ISNULL(dd.Is_Holiday, 0)
              OR ISNULL(id.Is_Misc, 0) != ISNULL(dd.Is_Misc, 0)
              OR ISNULL(id.Is_Expense, 0) != ISNULL(dd.Is_Expense, 0)
              OR ISNULL(id.Is_Taxable, 0) != ISNULL(dd.Is_Taxable, 0)
              OR ISNULL(id.Is_Compable, 0) != ISNULL(dd.Is_Compable, 0)
              OR ISNULL(id.Is_Fringeable, 0) != ISNULL(dd.Is_Fringeable, 0)
              OR ISNULL(id.Is_Commissionable, 0) != ISNULL(dd.Is_Commissionable, 0)
              OR ISNULL(id.Is_Feesable, 0) != ISNULL(dd.Is_Feesable, 0)
              OR ISNULL(id.Is_Regular_Pay, 0) != ISNULL(dd.Is_Regular_Pay, 0)
              OR ISNULL(id.Is_Overtime_Pay, 0) != ISNULL(dd.Is_Overtime_Pay, 0)
              OR ISNULL(id.Is_Supplemental_Pay, 0) != ISNULL(dd.Is_Supplemental_Pay, 0)
              OR ISNULL(id.Rev_Mask, '') != ISNULL(dd.Rev_Mask, '')
              OR ISNULL(id.Exp_Mask, '') != ISNULL(dd.Exp_Mask, '')
              OR ISNULL(id.Rev_Mask_Corp, '') != ISNULL(dd.Rev_Mask_Corp, '')
              OR ISNULL(id.Exp_Mask_Corp, '') != ISNULL(dd.Exp_Mask_Corp, '')
              OR ISNULL(id.Status, '') != ISNULL(dd.Status, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Artist, 0) != ISNULL(dd.Is_Artist, 0)
              OR ISNULL(id.Is_Show_Hours, 0) != ISNULL(dd.Is_Show_Hours, 0)
              OR ISNULL(id.Is_Show_Location, 0) != ISNULL(dd.Is_Show_Location, 0)
              OR ISNULL(id.Is_Sicktime_Accrual, 0) != ISNULL(dd.Is_Sicktime_Accrual, 0)
              OR ISNULL(id.is_worked_hours, 0) != ISNULL(dd.is_worked_hours, 0)
              OR ISNULL(id.Is_Pt_Worked_Hours, 0) != ISNULL(dd.Is_Pt_Worked_Hours, 0)
              OR ISNULL(id.Is_Pt_Non_Worked_Hours, 0) != ISNULL(dd.Is_Pt_Non_Worked_Hours, 0)
              OR ISNULL(id.Is_Fica_And_Med_Exempt, 0) != ISNULL(dd.Is_Fica_And_Med_Exempt, 0)
              OR ISNULL(id.Is_SDI_Exempt, 0) != ISNULL(dd.Is_SDI_Exempt, 0)
              OR ISNULL(id.Is_Sick_Pay, 0) != ISNULL(dd.Is_Sick_Pay, 0)
              OR ISNULL(id.Is_Meal_Penalty, 0) != ISNULL(dd.Is_Meal_Penalty, 0)
              OR ISNULL(id.Is_Nondiscretionary, 0) != ISNULL(dd.Is_Nondiscretionary, 0)
          );
END;
GO

