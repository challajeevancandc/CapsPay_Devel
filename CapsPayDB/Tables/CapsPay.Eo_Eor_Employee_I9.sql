CREATE TABLE [CapsPay].[Eo_Eor_Employee_I9]
(
[Eor_Employee_I9_Id] [bigint] NOT NULL IDENTITY(2302133, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[A_Document] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[A_Issuing_Authority] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[A_Document_Num] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[A_Expiry_Date] [date] NULL,
[B_Document] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[B_Issuing_Authority] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[B_Document_Num] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[B_Expiry_Date] [date] NULL,
[C_Document] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[C_Issuing_Authority] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[C_Document_Num] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[C_Expiry_Date] [date] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_I9_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_I9_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_I9] ADD CONSTRAINT [PK_Eo_Eor_Employee_I9] PRIMARY KEY CLUSTERED  ([Eor_Employee_I9_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_I9_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_I9] ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_I9_Is_Deleted_Updated_By] ON [CapsPay].[Eo_Eor_Employee_I9] ([Is_Deleted], [Updated_By]) INCLUDE ([A_Document], [A_Document_Num], [A_Expiry_Date], [A_Issuing_Authority], [B_Document], [B_Document_Num], [B_Expiry_Date], [B_Issuing_Authority], [C_Document], [C_Document_Num], [C_Expiry_Date], [C_Issuing_Authority], [Created_On], [Eor_Employee_I9_Id], [Eor_Employee_Id], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_I9] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_I9_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_I9]
ON [CapsPay].[Eo_Eor_Employee_I9]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_I9
    (
        Eor_Employee_I9_Id,
        Eor_Employee_Id,
        A_Document,
        A_Issuing_Authority,
        A_Document_Num,
        A_Expiry_Date,
        B_Document,
        B_Issuing_Authority,
        B_Document_Num,
        B_Expiry_Date,
        C_Document,
        C_Issuing_Authority,
        C_Document_Num,
        C_Expiry_Date,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Eor_Employee_I9_Id,
           dd.Eor_Employee_Id,
           dd.A_Document,
           dd.A_Issuing_Authority,
           dd.A_Document_Num,
           dd.A_Expiry_Date,
           dd.B_Document,
           dd.B_Issuing_Authority,
           dd.B_Document_Num,
           dd.B_Expiry_Date,
           dd.C_Document,
           dd.C_Issuing_Authority,
           dd.C_Document_Num,
           dd.C_Expiry_Date,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_I9_Id = dd.Eor_Employee_I9_Id
    WHERE (
              ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.A_Document, '') != ISNULL(dd.A_Document, '')
              OR ISNULL(id.A_Issuing_Authority, '') != ISNULL(dd.A_Issuing_Authority, '')
              OR ISNULL(id.A_Document_Num, '') != ISNULL(dd.A_Document_Num, '')
              OR ISNULL(id.A_Expiry_Date, '') != ISNULL(dd.A_Expiry_Date, '')
              OR ISNULL(id.B_Document, '') != ISNULL(dd.B_Document, '')
              OR ISNULL(id.B_Issuing_Authority, '') != ISNULL(dd.B_Issuing_Authority, '')
              OR ISNULL(id.B_Document_Num, '') != ISNULL(dd.B_Document_Num, '')
              OR ISNULL(id.B_Expiry_Date, '') != ISNULL(dd.B_Expiry_Date, '')
              OR ISNULL(id.C_Document, '') != ISNULL(dd.C_Document, '')
              OR ISNULL(id.C_Issuing_Authority, '') != ISNULL(dd.C_Issuing_Authority, '')
              OR ISNULL(id.C_Document_Num, '') != ISNULL(dd.C_Document_Num, '')
              OR ISNULL(id.C_Expiry_Date, '') != ISNULL(dd.C_Expiry_Date, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO