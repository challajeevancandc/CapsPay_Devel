CREATE TABLE [CapsPay].[Pr_Gl_Acct]
(
[Glacct_Id] [int] NOT NULL IDENTITY(4741, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL CONSTRAINT [DF_Pr_Gl_Acct_Eor_Id] DEFAULT ((1)),
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Overhead_Type_Id] [smallint] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Gl_Acct_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Gl_Acct_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Oracle_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Oracle_Extras_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Gl_Acct] PRIMARY KEY CLUSTERED
(
	[Glacct_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Gl_Acct] )
--)
ALTER TABLE [CapsPay].[Pr_Gl_Acct] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Gl_Acct_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Gl_Acct] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Gl_Acct_Overhead_Type_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Gl_Acct]
ON [CapsPay].[Pr_Gl_Acct]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Gl_Acct
    (
        Glacct_Id,
        Eor_Id,
        Gl_Acct,
        Description,
        Overhead_Type_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Oracle_Gl_Acct,
        Oracle_Extras_Gl_Acct
    )
    SELECT dd.Glacct_Id,
           dd.Eor_Id,
           dd.Gl_Acct,
           dd.Description,
           dd.Overhead_Type_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Oracle_Gl_Acct,
           dd.Oracle_Extras_Gl_Acct
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Glacct_Id = dd.Glacct_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Gl_Acct, '') != ISNULL(dd.Gl_Acct, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Overhead_Type_Id, 0) != ISNULL(dd.Overhead_Type_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Oracle_Gl_Acct, '') != ISNULL(dd.Oracle_Gl_Acct, '')
              OR ISNULL(id.Oracle_Extras_Gl_Acct, '') != ISNULL(dd.Oracle_Extras_Gl_Acct, '')
          );
END;

GO