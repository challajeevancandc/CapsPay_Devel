CREATE TABLE [CapsPay].[Eo_Eor_Employee_I9_Document_Check_List]
(
[Eor_Employee_I9_Document_Check_List_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Document_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Document_Description] [varchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Mandatory] [bit] NULL,
[List_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Updated_By] [int] NULL,
[Updated_ON] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_I9_Document_Check_List] ADD CONSTRAINT [PK__Eo_Eor_E__0D7BA485B271DCDA] PRIMARY KEY CLUSTERED  ([Eor_Employee_I9_Document_Check_List_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_I9_Document_Check_List]
ON [CapsPay].[Eo_Eor_Employee_I9_Document_Check_List]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_I9_Document_Check_List
    (
        Eor_Employee_I9_Document_Check_List_Id,
        Document_Id,
        Document_Description,
        Is_Mandatory,
        List_Type,
        Is_Deleted,
        Updated_By,
        Updated_ON
    )
    SELECT dd.Eor_Employee_I9_Document_Check_List_Id,
           dd.Document_Id,
           dd.Document_Description,
           dd.Is_Mandatory,
           dd.List_Type,
           dd.Is_Deleted,
           dd.Updated_By,
           dd.Updated_ON
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_I9_Document_Check_List_Id = dd.Eor_Employee_I9_Document_Check_List_Id
    WHERE (
              ISNULL(id.Document_Id, '') != ISNULL(dd.Document_Id, '')
              OR ISNULL(id.Document_Description, '') != ISNULL(dd.Document_Description, '')
              OR ISNULL(id.Is_Mandatory, 0) != ISNULL(dd.Is_Mandatory, 0)
              OR ISNULL(id.List_Type, '') != ISNULL(dd.List_Type, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Updated_ON, '') != ISNULL(dd.Updated_ON, '')
          );
END;

GO