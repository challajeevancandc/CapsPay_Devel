CREATE TABLE [CapsPay].[Aa_Eor_Sui]
(
[Eor_Sui_Id] [int] NOT NULL IDENTITY(648, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (11, 6) NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Aa_Eor_Sui_Effective_Date] DEFAULT ('2001-01-01'),
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Aa_Eor_Sui_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Aa_Eor_Sui_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Eor_Sui] PRIMARY KEY CLUSTERED 
(
	[Eor_Sui_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Eor_Sui] )
--)
--GO
ALTER TABLE [CapsPay].[Aa_Eor_Sui] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_Sui_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Eor_Sui]
ON [CapsPay].[Aa_Eor_Sui]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Eor_Sui
    (
        Eor_Sui_Id,
        Eor_Id,
        State,
        Year,
        Rate,
        Effective_Date,
        Import_Datetime,
        Import_File_Name,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Eor_Sui_Id,
           dd.Eor_Id,
           dd.State,
           dd.Year,
           dd.Rate,
           dd.Effective_Date,
           dd.Import_Datetime,
           dd.Import_File_Name,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Sui_Id = dd.Eor_Sui_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Year, 0) != ISNULL(dd.Year, 0)
              OR ISNULL(id.Rate, 0) != ISNULL(dd.Rate, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Import_Datetime, '') != ISNULL(dd.Import_Datetime, '')
              OR ISNULL(id.Import_File_Name, '') != ISNULL(dd.Import_File_Name, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO