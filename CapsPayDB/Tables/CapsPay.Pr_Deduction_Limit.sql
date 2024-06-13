CREATE TABLE [CapsPay].[Pr_Deduction_Limit]
(
[Deduction_Limit_Id] [tinyint] NOT NULL IDENTITY(15, 1) NOT FOR REPLICATION,
[Symmetry_Tax_Id] [int] NULL,
[Year] [int] NULL,
[Ytd_Limit] [decimal] (16, 2) NULL,
[Min_Age_For_Top_Up] [int] NULL,
[Top_Up_Limit] [decimal] (16, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Deduction_Limit_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Deduction_Limit] PRIMARY KEY CLUSTERED
(
	[Deduction_Limit_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Deduction_Limit] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Deduction_Limit]
ON [CapsPay].[Pr_Deduction_Limit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Deduction_Limit
    (
        Deduction_Limit_Id,
        Symmetry_Tax_Id,
        Year,
        Ytd_Limit,
        Min_Age_For_Top_Up,
        Top_Up_Limit,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Deduction_Limit_Id,
           dd.Symmetry_Tax_Id,
           dd.Year,
           dd.Ytd_Limit,
           dd.Min_Age_For_Top_Up,
           dd.Top_Up_Limit,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Deduction_Limit_Id = dd.Deduction_Limit_Id
    WHERE (
              ISNULL(id.Symmetry_Tax_Id, 0) != ISNULL(dd.Symmetry_Tax_Id, 0)
              OR ISNULL(id.Year, 0) != ISNULL(dd.Year, 0)
              OR ISNULL(id.Ytd_Limit, 0) != ISNULL(dd.Ytd_Limit, 0)
              OR ISNULL(id.Min_Age_For_Top_Up, 0) != ISNULL(dd.Min_Age_For_Top_Up, 0)
              OR ISNULL(id.Top_Up_Limit, 0) != ISNULL(dd.Top_Up_Limit, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO