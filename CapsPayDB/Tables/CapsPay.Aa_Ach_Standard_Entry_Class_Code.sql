CREATE TABLE [CapsPay].[Aa_Ach_Standard_Entry_Class_Code]
(
[Ach_Standard_Entry_Class_Code_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Standard_Entry_Class_Code] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_St__Stand__58D5F427] DEFAULT (''),
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_St__Descr__59CA1860] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Ach_Standard_Entry_Class_Code] ADD CONSTRAINT [PK_Aa_Ach_Standard_Entry_Class_Code] PRIMARY KEY CLUSTERED  ([Ach_Standard_Entry_Class_Code_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Ach_Standard_Entry_Class_Code]
ON [CapsPay].[Aa_Ach_Standard_Entry_Class_Code]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Ach_Standard_Entry_Class_Code
    (
        Ach_Standard_Entry_Class_Code_Id,
        Standard_Entry_Class_Code,
        Description
    )
    SELECT dd.Ach_Standard_Entry_Class_Code_Id,
           dd.Standard_Entry_Class_Code,
           dd.Description
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ach_Standard_Entry_Class_Code_Id = dd.Ach_Standard_Entry_Class_Code_Id
    WHERE (
              ISNULL(id.Standard_Entry_Class_Code, '') != ISNULL(dd.Standard_Entry_Class_Code, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
          );
END;
GO