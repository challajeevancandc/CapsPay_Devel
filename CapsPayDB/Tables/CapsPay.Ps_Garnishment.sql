CREATE TABLE [CapsPay].[Ps_Garnishment]
(
[Ps_Garnishment_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Pay_Sheet_Id] [bigint] NULL,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Garnishment_Date] [date] NULL,
[Amount] [decimal] (18, 2) NULL,
[Amount_Calculated_On] [decimal] (18, 2) NULL,
[Is_Not_Taken] [bit] NULL CONSTRAINT [DF_Ps_Garnishment_Is_Not_Taken] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Garnishment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ps_Garnishment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Garnishment] ADD CONSTRAINT [PK_Ps_Garnishment] PRIMARY KEY CLUSTERED  ([Ps_Garnishment_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Garnishment_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
ALTER TABLE [CapsPay].[Ps_Garnishment] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Garnishment_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
