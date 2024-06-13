CREATE TABLE [CapsPay].[Cl_Client_Not_Allowed_Title]
(
[Client_Not_Allowed_Title_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NOT NULL,
[Union_Contract_Id] [int] NOT NULL,
[Schedule_Id] [int] NOT NULL,
[Schedule_Occupation_Id] [int] NOT NULL,
[Is_Allowed_For_Corp] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Not_Allowed_Title_Is_Allowed_For_Corp] DEFAULT ((0)),
[Is_Deleted] [int] NOT NULL CONSTRAINT [DF_Cl_Client_Not_Allowed_Title_Is_Deleted] DEFAULT ((0)),
[Created_By] [int] NOT NULL,
[Created_On] [datetime] NOT NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL,
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Update_Count] [INT] NULL
CONSTRAINT [PK_Cl_Client_Not_Allowed_Title] PRIMARY KEY CLUSTERED
(
	[Client_Not_Allowed_Title_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Not_Allowed_Title] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Not_Allowed_Title]
ON [CapsPay].[Cl_Client_Not_Allowed_Title]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Not_Allowed_Title
    (
        Client_Not_Allowed_Title_Id,
        Client_Id,
        Union_Contract_Id,
        Schedule_Id,
        Schedule_Occupation_Id,
        Is_Allowed_For_Corp,
        Is_Deleted,
        Created_By,
        Created_On,
        Updated_By,
        Updated_On,
        Update_Count
    )
    SELECT dd.Client_Not_Allowed_Title_Id,
           dd.Client_Id,
           dd.Union_Contract_Id,
           dd.Schedule_Id,
           dd.Schedule_Occupation_Id,
           dd.Is_Allowed_For_Corp,
           dd.Is_Deleted,
           dd.Created_By,
           dd.Created_On,
           dd.Updated_By,
           dd.Updated_On,
           dd.Update_Count
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Not_Allowed_Title_Id = dd.Client_Not_Allowed_Title_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
              OR ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
              OR ISNULL(id.Is_Allowed_For_Corp, 0) != ISNULL(dd.Is_Allowed_For_Corp, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
          );
END;

GO
