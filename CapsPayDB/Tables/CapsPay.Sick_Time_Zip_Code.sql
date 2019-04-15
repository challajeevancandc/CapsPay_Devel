CREATE TABLE [CapsPay].[Sick_Time_Zip_Code]
(
[Sick_Time_Zip_Code_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Sick_Time_Rule_Id] [int] NULL,
[Zip_Code_From] [varchar](10) NULL,
[Zip_Code_To] [varchar](10) NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Zip_Code] ADD CONSTRAINT [PK_Sick_Time_Zip_Code] PRIMARY KEY CLUSTERED ([Sick_Time_Zip_Code_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Zip_Code] ADD CONSTRAINT [FK_Sick_Time_Zip_Code_Sick_Time_Rule_Id_Sick_Time_Accrual_Rule] FOREIGN KEY ([Sick_Time_Rule_Id]) REFERENCES [CapsPay].[Sick_Time_Accrual_Rule] ([Rule_Id])
GO
