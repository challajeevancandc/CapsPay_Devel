CREATE TABLE [CapsPay].[Vi_Interface_Batch]
(
[Interface_Batch_Id] [bigint] NOT NULL IDENTITY(11512, 1) NOT FOR REPLICATION,
[File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Batch_Id] [bigint] NULL,
[Client_Id] [int] NOT NULL,
[Project_Id] [int] NOT NULL,
[Status] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NOT NULL CONSTRAINT [DF__vi_interf__Delet__78DED853] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [DF__vi_interf__updat__79D2FC8C] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Batch_Created_On] DEFAULT (GETDATE()),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Batch_Updated_On] DEFAULT (GETDATE()),
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] ADD CONSTRAINT [PK__Vi_Inter__B12D12BAD05605E4] PRIMARY KEY CLUSTERED  ([Interface_Batch_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Vi_Interface_Batch]
ON [CapsPay].[Vi_Interface_Batch]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vi_Interface_Batch (Interface_Batch_Id,
                                                                  File_Name,
                                                                  Description,
                                                                  Batch_Id,
                                                                  Client_Id,
                                                                  Project_Id,
                                                                  Status,
                                                                  Msg,
                                                                  Is_Deleted,
                                                                  Update_Count,
                                                                  Created_On,
                                                                  Updated_On,
                                                                  Updated_By)
    SELECT      dd.Interface_Batch_Id,
                dd.File_Name,
                dd.Description,
                dd.Batch_Id,
                dd.Client_Id,
                dd.Project_Id,
                dd.Status,
                dd.Msg,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Created_On,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Interface_Batch_Id = dd.Interface_Batch_Id
     WHERE      (   ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
               OR   ISNULL(id.Description, '') != ISNULL(dd.Description, '')
               OR   ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
               OR   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
               OR   ISNULL(id.Status, '') != ISNULL(dd.Status, '')
               OR   ISNULL(id.Msg, '') != ISNULL(dd.Msg, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Batch_Id] ON [CapsPay].[Vi_Interface_Batch] ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Interface_Batch_Id] ON [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Interface_Batch_Id_Is_Deleted] ON [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Batch_Interface_Batch_Id_Status] ON [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id], [Status]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Batch_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Batch_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Batch_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
