CREATE TABLE [CapsPay].[Pr_Tax_Limits]
(
[Tax_Limit_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [int] NULL,
[Tax_Limit_Amount] [decimal] (18, 2) NULL,
[Tax_Limit_Frequency] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[City_Tax_Type_Id] [int] NULL,
[City_Tax_Rates] [decimal] (16, 6) NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Limits] PRIMARY KEY CLUSTERED
(
	[Tax_Limit_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Limits])
--)
--GO
ALTER TABLE [CapsPay].[Pr_Tax_Limits] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Limits_City_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([City_Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Limits] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Limits_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Limits] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Limits_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_Limits]
ON [CapsPay].[Pr_Tax_Limits]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_Limits
    (
        Tax_Limit_Id,
        Tax_Type_Id,
        Tax_Limit_Amount,
        Tax_Limit_Frequency,
        Location_Id,
        City_Tax_Type_Id,
        City_Tax_Rates,
        Is_Deleted,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Tax_Limit_Id,
           dd.Tax_Type_Id,
           dd.Tax_Limit_Amount,
           dd.Tax_Limit_Frequency,
           dd.Location_Id,
           dd.City_Tax_Type_Id,
           dd.City_Tax_Rates,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_Limit_Id = dd.Tax_Limit_Id
    WHERE (
              ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
              OR ISNULL(id.Tax_Limit_Amount, 0) != ISNULL(dd.Tax_Limit_Amount, 0)
              OR ISNULL(id.Tax_Limit_Frequency, '') != ISNULL(dd.Tax_Limit_Frequency, '')
              OR ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
              OR ISNULL(id.City_Tax_Type_Id, 0) != ISNULL(dd.City_Tax_Type_Id, 0)
              OR ISNULL(id.City_Tax_Rates, 0) != ISNULL(dd.City_Tax_Rates, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO