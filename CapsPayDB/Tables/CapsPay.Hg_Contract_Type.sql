CREATE TABLE [CapsPay].[Hg_Contract_Type]
(
[Contract_Type_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Contract_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contract_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Contract_Type] PRIMARY KEY CLUSTERED 
(
	[Contract_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Contract_Type] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Contract_Type]
ON [CapsPay].[Hg_Contract_Type]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Contract_Type
    (
        Contract_Type_Id,
        Contract_Type,
        Contract_Type_Description,
        Value_Number,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Contract_Type_Id,
           dd.Contract_Type,
           dd.Contract_Type_Description,
           dd.Value_Number,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Contract_Type_Id = dd.Contract_Type_Id
    WHERE (
              ISNULL(id.Contract_Type, '') != ISNULL(dd.Contract_Type, '')
              OR ISNULL(id.Contract_Type_Description, '') != ISNULL(dd.Contract_Type_Description, '')
              OR ISNULL(id.Value_Number, 0) != ISNULL(dd.Value_Number, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
