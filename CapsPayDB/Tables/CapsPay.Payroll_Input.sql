CREATE TABLE [CapsPay].[Payroll_Input](
	[Payroll_Input_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Payroll_Input] [varchar](max) NULL,
	[Payroll_Input_Type] [varchar](100) NULL,
	[Payroll_Input_Source] [varchar](50) NULL,
	[Package_Tracking_Id] [VARCHAR] (200) NULL,
	[Is_Deleted] [bit] NULL,
	[Created_On] [datetime] NULL,
	[Created_by] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Is_Errored] [bit] NOT NULL CONSTRAINT DF_Payroll_Input_Is_Errored DEFAULT ((0)),
	[Is_Processed] [bit] NOT NULL CONSTRAINT DF_Payroll_Input_Is_Processed DEFAULT ((0)),
	[Payroll_Input_Sent]  [varchar](MAX) NULL,
	[Child_Package_Tracking_Id] [varchar](200) NULL,
	Exception varchar(max) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Payroll_Input] ADD CONSTRAINT [PK_Payroll_Input] PRIMARY KEY CLUSTERED  ([Payroll_Input_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Payroll_Input]
ON [CapsPay].[Payroll_Input]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Payroll_Input
    (
        Payroll_Input_Id,
        Payroll_Input,
        Payroll_Input_Type,
        Payroll_Input_Source,
        Package_Tracking_Id,
        Is_Deleted,
        Created_On,
        Created_by,
        Is_Errored,
        Is_Processed,
        Updated_On,
        Updated_By,
        Payroll_Input_Sent,
        Child_Package_Tracking_Id,
        Exception
    )
    SELECT dd.Payroll_Input_Id,
           dd.Payroll_Input,
           dd.Payroll_Input_Type,
           dd.Payroll_Input_Source,
           dd.Package_Tracking_Id,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_by,
           dd.Is_Errored,
           dd.Is_Processed,
           dd.Updated_On,
           dd.Updated_By,
           dd.Payroll_Input_Sent,
           dd.Child_Package_Tracking_Id,
           dd.Exception
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Payroll_Input_Id = dd.Payroll_Input_Id
    WHERE (
              ISNULL(id.Payroll_Input, '') != ISNULL(dd.Payroll_Input, '')
              OR ISNULL(id.Payroll_Input_Type, '') != ISNULL(dd.Payroll_Input_Type, '')
              OR ISNULL(id.Payroll_Input_Source, '') != ISNULL(dd.Payroll_Input_Source, '')
              OR ISNULL(id.Package_Tracking_Id, '') != ISNULL(dd.Package_Tracking_Id, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_by, 0) != ISNULL(dd.Created_by, 0)
              OR ISNULL(id.Is_Errored, 0) != ISNULL(dd.Is_Errored, 0)
              OR ISNULL(id.Is_Processed, 0) != ISNULL(dd.Is_Processed, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Payroll_Input_Sent, '') != ISNULL(dd.Payroll_Input_Sent, '')
              OR ISNULL(id.Child_Package_Tracking_Id, '') != ISNULL(dd.Child_Package_Tracking_Id, '')
              OR ISNULL(id.Exception, '') != ISNULL(dd.Exception, '')
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Payroll_Input_Type_Package_Tracking_Id_Child_Package_Tracking_Id] ON [CapsPay].[Payroll_Input] ([Payroll_Input_Type], [Package_Tracking_Id],[Child_Package_Tracking_Id]) INCLUDE ([Payroll_Input]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Payroll_Input_Type_Child_Package_Tracking_Id] ON [CapsPay].[Payroll_Input] ([Payroll_Input_Type],[Child_Package_Tracking_Id]) INCLUDE ([Payroll_Input], [Package_Tracking_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Payroll_Input_Type_Is_Errored_Is_Processed] ON [CapsPay].[Payroll_Input] ([Payroll_Input_Type], [Is_Errored], [Is_Processed]) INCLUDE ([Package_Tracking_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Package_Tracking_Id_Child_Package_Tracking_Id] ON [CapsPay].[Payroll_Input] ([Package_Tracking_Id],[Child_Package_Tracking_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Child_Package_Tracking_Id] ON [CapsPay].[Payroll_Input] ([Child_Package_Tracking_Id]) INCLUDE ([Package_Tracking_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Is_Deleted] ON [CapsPay].[Payroll_Input] ([Is_Deleted]) INCLUDE ([Package_Tracking_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Payroll_Input_Package_Tracking_Id] ON [CapsPay].[Payroll_Input] ([Package_Tracking_Id]) INCLUDE ([Payroll_Input], [Payroll_Input_Sent], [Payroll_Input_Source], [Payroll_Input_Type], [Is_Processed], [Is_Errored], [Is_Deleted], [Exception], [Child_Package_Tracking_Id], [Created_by], [Created_On], [Updated_On], [Updated_By]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO