CREATE TABLE [CapsPay].[Pr_Garnishment_Type]
(
[Garnishment_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Garnishment_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Garnishment_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
CONSTRAINT [PK_Pr_Garnishment_Type] PRIMARY KEY CLUSTERED 
(
	[Garnishment_Type_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Garnishment_Type] )
--)
--GO

--ALTER TABLE [CapsPay].[Pr_Garnishment_Type] ADD CONSTRAINT [PK__Pr_Garni__69C1F90DE9BB5263] PRIMARY KEY CLUSTERED  ([Garnishment_Type_Id]) ON [PRIMARY]
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Garnishment_Type]
ON [CapsPay].[Pr_Garnishment_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Garnishment_Type
    (
        Garnishment_Type_Id,
        Garnishment_Type,
        Garnishment_Type_Description,
        Value_Number,
        Gl_Acct,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Garnishment_Type_Id,
           dd.Garnishment_Type,
           dd.Garnishment_Type_Description,
           dd.Value_Number,
           dd.Gl_Acct,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Garnishment_Type_Id = dd.Garnishment_Type_Id
    WHERE (
              ISNULL(id.Garnishment_Type, '') != ISNULL(dd.Garnishment_Type, '')
              OR ISNULL(id.Garnishment_Type_Description, '') != ISNULL(dd.Garnishment_Type_Description, '')
              OR ISNULL(id.Value_Number, 0) != ISNULL(dd.Value_Number, 0)
              OR ISNULL(id.Gl_Acct, '') != ISNULL(dd.Gl_Acct, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO