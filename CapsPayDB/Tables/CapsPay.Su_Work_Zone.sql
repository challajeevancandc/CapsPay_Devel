CREATE TABLE [CapsPay].[Su_Work_Zone]
(
[Work_Zone_Id] [smallint] NOT NULL IDENTITY(64, 1) NOT FOR REPLICATION,
[Union_Local_Id] [int] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone_Order] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Work_Zone] PRIMARY KEY CLUSTERED
(
	[Work_Zone_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Work_Zone])
--)
--GO
ALTER TABLE [CapsPay].[Su_Work_Zone] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Zone_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Su_Work_Zone] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Zone_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Work_Zone]
ON [CapsPay].[Su_Work_Zone]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Work_Zone (Work_Zone_Id,
                                                            Union_Local_Id,
                                                            Work_Zone,
                                                            Work_Zone_Desc,
                                                            Work_Zone_Order,
                                                            Is_Deleted,
                                                            Update_Count,
                                                            Updated_On,
                                                            Updated_By,
                                                            Contract_Type_Id)
    SELECT      dd.Work_Zone_Id,
                dd.Union_Local_Id,
                dd.Work_Zone,
                dd.Work_Zone_Desc,
                dd.Work_Zone_Order,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Contract_Type_Id
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Work_Zone_Id = dd.Work_Zone_Id
     WHERE      (   ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
               OR   ISNULL(id.Work_Zone, '') != ISNULL(dd.Work_Zone, '')
               OR   ISNULL(id.Work_Zone_Desc, '') != ISNULL(dd.Work_Zone_Desc, '')
               OR   ISNULL(id.Work_Zone_Order, 0) != ISNULL(dd.Work_Zone_Order, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0));
END;

GO