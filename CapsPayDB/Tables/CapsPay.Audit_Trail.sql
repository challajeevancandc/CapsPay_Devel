CREATE TABLE [CapsPay].[Audit_Trail]
(
[Audit_ID] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Table_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[PrimaryKey_Field] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[PrimaryKey_Value] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Field_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Old_Value] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[New_Value] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Updated_Date] [datetime] NULL CONSTRAINT [DF__Audit_Tra__Updat__053E864A] DEFAULT (getdate()),
[User_Id] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Audit_Trail] ADD CONSTRAINT [PK__Audit_Trail] PRIMARY KEY CLUSTERED  ([Audit_ID]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Audit_Trail]
ON [CapsPay].[Audit_Trail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Audit_Trail
    (
        Audit_ID,
        Type,
        Table_Name,
        PrimaryKey_Field,
        PrimaryKey_Value,
        Field_Name,
        Old_Value,
        New_Value,
        Updated_Date,
        User_Id
    )
    SELECT dd.Audit_ID,
           dd.Type,
           dd.Table_Name,
           dd.PrimaryKey_Field,
           dd.PrimaryKey_Value,
           dd.Field_Name,
           dd.Old_Value,
           dd.New_Value,
           dd.Updated_Date,
           dd.User_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Audit_ID = dd.Audit_ID
    WHERE (
              ISNULL(id.Type, '') != ISNULL(dd.Type, '')
              OR ISNULL(id.Table_Name, '') != ISNULL(dd.Table_Name, '')
              OR ISNULL(id.PrimaryKey_Field, '') != ISNULL(dd.PrimaryKey_Field, '')
              OR ISNULL(id.PrimaryKey_Value, '') != ISNULL(dd.PrimaryKey_Value, '')
              OR ISNULL(id.Field_Name, '') != ISNULL(dd.Field_Name, '')
              OR ISNULL(id.Old_Value, '') != ISNULL(dd.Old_Value, '')
              OR ISNULL(id.New_Value, '') != ISNULL(dd.New_Value, '')
              OR ISNULL(id.Updated_Date, '') != ISNULL(dd.Updated_Date, '')
              OR ISNULL(id.User_Id, '') != ISNULL(dd.User_Id, '')
          );
END;
GO