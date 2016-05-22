CREATE TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit]
(
[Eor_Employee_Garnishment_Credit_Id] [int] NOT NULL IDENTITY(638, 1) NOT FOR REPLICATION,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Timecard_Deduction_Id] [bigint] NULL,
[Amount] [decimal] (18, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Credit_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Credit_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] ADD CONSTRAINT [PK_Eo_Eor_Employee_Garnishment_Credit] PRIMARY KEY CLUSTERED  ([Eor_Employee_Garnishment_Credit_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
