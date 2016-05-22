CREATE TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire]
(
[Eor_Employee_Client_Rehire_Id] [int] NOT NULL IDENTITY(2375, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Client_Id] [int] NULL,
[Rehire_Date] [date] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Client_Rehire_Is_Deleted] DEFAULT ((0)),
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Client_Hire_Date] [date] NULL
)
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire] ADD CONSTRAINT [PK_Eo_Eor_Employee_Client_Rehire] PRIMARY KEY CLUSTERED  ([Eor_Employee_Client_Rehire_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Client_Rehire] ([Eor_Employee_Id], [Is_Deleted])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Client_Rehire_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client_Rehire] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Client_Rehire_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
