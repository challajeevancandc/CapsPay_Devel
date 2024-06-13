CREATE TABLE [CapsPay].[As_Expense_Definition]
(
[Expense_Definition_Id] [smallint] NOT NULL IDENTITY(92, 1) NOT FOR REPLICATION,
[Expense_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Expense_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Expense_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Is_Taxable] [bit] NULL CONSTRAINT [DF_As_Expense_Definition_Is_Taxable] DEFAULT ((0)),
[Is_Fringeable] [bit] NULL CONSTRAINT [DF_As_Expense_Definition_Is_Fringeable] DEFAULT ((0)),
[Is_Allow_Pay_Sep_Check] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_As_Expense_Definition_Is_Active] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_As_Expense_Definition] PRIMARY KEY CLUSTERED 
(
	[Expense_Definition_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[As_Expense_Definition] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_As_Expense_Definition]
ON [CapsPay].[As_Expense_Definition]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.As_Expense_Definition
    (
        Expense_Definition_Id,
        Expense_Code,
        Expense_Name,
        Expense_Description,
        Am_Pay_Code,
        Scale_Rate,
        Is_Taxable,
        Is_Fringeable,
        Is_Allow_Pay_Sep_Check,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Active
    )
    SELECT dd.Expense_Definition_Id,
           dd.Expense_Code,
           dd.Expense_Name,
           dd.Expense_Description,
           dd.Am_Pay_Code,
           dd.Scale_Rate,
           dd.Is_Taxable,
           dd.Is_Fringeable,
           dd.Is_Allow_Pay_Sep_Check,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Active
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Expense_Definition_Id = dd.Expense_Definition_Id
    WHERE (
              ISNULL(id.Expense_Code, '') != ISNULL(dd.Expense_Code, '')
              OR ISNULL(id.Expense_Name, '') != ISNULL(dd.Expense_Name, '')
              OR ISNULL(id.Expense_Description, '') != ISNULL(dd.Expense_Description, '')
              OR ISNULL(id.Am_Pay_Code, '') != ISNULL(dd.Am_Pay_Code, '')
              OR ISNULL(id.Scale_Rate, 0) != ISNULL(dd.Scale_Rate, 0)
              OR ISNULL(id.Is_Taxable, 0) != ISNULL(dd.Is_Taxable, 0)
              OR ISNULL(id.Is_Fringeable, 0) != ISNULL(dd.Is_Fringeable, 0)
              OR ISNULL(id.Is_Allow_Pay_Sep_Check, 0) != ISNULL(dd.Is_Allow_Pay_Sep_Check, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
             
          );
END;
GO