CREATE TABLE [CapsPay].[Sys_Security_Role_Securable]
(
[Sys_Security_Role_Securable_Id] [int] NOT NULL IDENTITY(2615, 1) NOT FOR REPLICATION,
[Security_Role_Id] [smallint] NULL,
[Security_Securable_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_Role_Securable] PRIMARY KEY CLUSTERED
(
	[Sys_Security_Role_Securable_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_Role_Securable])
--)
--GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_Role_Securable_Security_Role_Id_Sys_Security_Role] FOREIGN KEY ([Security_Role_Id]) REFERENCES [CapsPay].[Sys_Security_Role] ([Security_Role_Id])
GO
ALTER TABLE [CapsPay].[Sys_Security_Role_Securable] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Security_Role_Securable_Security_Securable_Id_Sys_Security_Securable] FOREIGN KEY ([Security_Securable_Id]) REFERENCES [CapsPay].[Sys_Security_Securable] ([Security_Securable_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_Role_Securable]
ON [CapsPay].[Sys_Security_Role_Securable]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_Role_Securable (Sys_Security_Role_Securable_Id,
                                                                           Security_Role_Id,
                                                                           Security_Securable_Id,
                                                                           Is_Deleted,
                                                                           Update_Count,
                                                                           Updated_On,
                                                                           Updated_By)
    SELECT      dd.Sys_Security_Role_Securable_Id,
                dd.Security_Role_Id,
                dd.Security_Securable_Id,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Sys_Security_Role_Securable_Id = dd.Sys_Security_Role_Securable_Id
     WHERE      (   ISNULL(id.Security_Role_Id, 0) != ISNULL(dd.Security_Role_Id, 0)
               OR   ISNULL(id.Security_Securable_Id, 0) != ISNULL(dd.Security_Securable_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO