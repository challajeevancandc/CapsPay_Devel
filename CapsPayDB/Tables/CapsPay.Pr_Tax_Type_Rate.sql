CREATE TABLE [CapsPay].[Pr_Tax_Type_Rate]
(
[Tax_Type_Rates_Id] [smallint] NOT NULL IDENTITY(197, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Tax_Res_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Pr_Tax_Type_Rate_Tax_Res_Rate] DEFAULT ((0.000000)),
[Tax_Nonres_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Pr_Tax_Type_Rate_Tax_Nonres_Rate] DEFAULT ((0.000000)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Rate_Is_Deleted] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Type_Rate] PRIMARY KEY CLUSTERED
(
	[Tax_Type_Rates_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Type_Rate])
--)
--GO
ALTER TABLE [CapsPay].[Pr_Tax_Type_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Type_Rate_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_Type_Rate]
ON [CapsPay].[Pr_Tax_Type_Rate]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_Type_Rate
    (
        Tax_Type_Rates_Id,
        Tax_Type_Id,
        Effective_Date,
        Tax_Res_Rate,
        Tax_Nonres_Rate,
        Is_Deleted,
        Updated_On,
        Updated_By
    )
    SELECT dd.Tax_Type_Rates_Id,
           dd.Tax_Type_Id,
           dd.Effective_Date,
           dd.Tax_Res_Rate,
           dd.Tax_Nonres_Rate,
           dd.Is_Deleted,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_Type_Rates_Id = dd.Tax_Type_Rates_Id
    WHERE (
              ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Tax_Res_Rate, 0) != ISNULL(dd.Tax_Res_Rate, 0)
              OR ISNULL(id.Tax_Nonres_Rate, 0) != ISNULL(dd.Tax_Nonres_Rate, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO