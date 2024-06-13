CREATE TABLE [CapsPay].[Aa_Ach_Entry_Detail_Individual_Id]
(
[Ach_Entry_Detail_Individual_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Column_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_En__Colum__5CA6850B] DEFAULT (''),
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_En__Descr__5D9AA944] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Ach_Entry_Detail_Individual_Id] ADD CONSTRAINT [PK_Aa_Ach_Entry_Detail_Individual_Id] PRIMARY KEY CLUSTERED  ([Ach_Entry_Detail_Individual_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Ach_Entry_Detail_Individual_Id]
ON [CapsPay].[Aa_Ach_Entry_Detail_Individual_Id]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Ach_Entry_Detail_Individual_Id
    (
        Ach_Entry_Detail_Individual_Id,
        Column_Name,
        Description
    )
    SELECT dd.Ach_Entry_Detail_Individual_Id,
           dd.Column_Name,
           dd.Description
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ach_Entry_Detail_Individual_Id = dd.Ach_Entry_Detail_Individual_Id
    WHERE (
              ISNULL(id.Column_Name, '') != ISNULL(dd.Column_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
          );
END;
GO