CREATE TABLE [CapsPay].[Office_Bank_Mapping]
(
[Office_Bank_Mapping_Id] [int] NOT NULL IDENTITY(10912, 1) NOT FOR REPLICATION,
[Office_Id] [tinyint],
[Bank_Id] [tinyint],
[Eor_Id] [tinyint],
[Is_Deleted] [int],
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Office_Bank_Mapping_Created_On] DEFAULT ((getdate())),
[Created_By] [int],
[Updated_On] [datetime] NULL,
[Updated_By] [INT]
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Office_Bank_Mapping] PRIMARY KEY CLUSTERED
(
	[Office_Bank_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Office_Bank_Mapping] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Office_Bank_Mapping]
ON [CapsPay].[Office_Bank_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Office_Bank_Mapping
    (
        Office_Bank_Mapping_Id,
        Office_Id,
        Bank_Id,
        Eor_Id,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    SELECT dd.Office_Bank_Mapping_Id,
           dd.Office_Id,
           dd.Bank_Id,
           dd.Eor_Id,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Office_Bank_Mapping_Id = dd.Office_Bank_Mapping_Id
    WHERE (
              ISNULL(id.Office_Id, 0) != ISNULL(dd.Office_Id, 0)
              OR ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Office_Bank_Mapping_Office_Id_Bank_Id_Eor_Id_Is_Deleted] ON [CapsPay].[Office_Bank_Mapping] ([Office_Id], [Bank_Id], [Eor_Id]) INCLUDE ( [Created_On], [Updated_On], [Created_By], [Updated_By]) ON [PRIMARY]
GO