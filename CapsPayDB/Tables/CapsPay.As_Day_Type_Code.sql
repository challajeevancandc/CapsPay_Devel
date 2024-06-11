CREATE TABLE [CapsPay].[As_Day_Type_Code]
(
[Day_Type_Code_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Day_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Type_Group] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__As_Day_Ty__Is_De__51B3F54C] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_As_Day_Type_Code] PRIMARY KEY CLUSTERED 
(
	[Day_Type_Code_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[As_Day_Type_Code] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_As_Day_Type_Code
ON CapsPay.As_Day_Type_Code
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.As_Day_Type_Code
    (
        Day_Type_Code_Id,
        Day_Type_Code,
        Description,
        Day_Type_Group,
        Sort_Order,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By,
        Valid_From,
        Valid_To
    )
    SELECT dd.Day_Type_Code_Id,
           dd.Day_Type_Code,
           dd.Description,
           dd.Day_Type_Group,
           dd.Sort_Order,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By,
           dd.Valid_From,
           dd.Valid_To
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Day_Type_Code_Id = dd.Day_Type_Code_Id
    WHERE (
              ISNULL(id.Day_Type_Code, '') != ISNULL(dd.Day_Type_Code, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Day_Type_Group, '') != ISNULL(dd.Day_Type_Group, '')
              OR ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Valid_From, '') != ISNULL(dd.Valid_From, '')
              OR ISNULL(id.Valid_To, '') != ISNULL(dd.Valid_To, '')
          );
END;
GO