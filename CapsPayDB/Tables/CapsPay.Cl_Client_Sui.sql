CREATE TABLE [CapsPay].[Cl_Client_Sui]
(
[Client_Sui_Id] [int] NOT NULL IDENTITY(1992, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Client_Id] [int] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (11, 6) NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Cl_Client_Sui_Effective_Date] DEFAULT ('2001-01-01'),
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Sui_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Sui_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Sui] PRIMARY KEY CLUSTERED 
(
	[Client_Sui_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Sui] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Sui] ADD CONSTRAINT [PK_Cl_Client_Sui] PRIMARY KEY CLUSTERED  ([Client_Sui_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Sui_Eor_Id_Client_Id_State_Year_Is_Deleted] ON [CapsPay].[Cl_Client_Sui] ([Eor_Id], [Client_Id], [State], [Year], [Is_Deleted]) INCLUDE ([Effective_Date], [Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Sui_Eor_Id_Client_Id_Year_Is_Deleted_Effective_Date] ON [CapsPay].[Cl_Client_Sui] ([Eor_Id], [Client_Id], [Year], [Is_Deleted], [Effective_Date]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Sui] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Sui_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Sui] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Sui_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Sui]
ON [CapsPay].[Cl_Client_Sui]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Sui
    (
        Client_Sui_Id,
        Eor_Id,
        Client_Id,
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
    SELECT dd.Client_Sui_Id,
           dd.Eor_Id,
           dd.Client_Id,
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
            ON id.Client_Sui_Id = dd.Client_Sui_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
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
