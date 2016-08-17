CREATE TABLE [CapsPay].[Cl_Project_Payfreq_Override]
(
[Project_Id] [int] NULL,
[Pay_Freq] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Project_Payfreq_Override_Is_Deleted] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[Cl_Project_Payfreq_Override] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Payfreq_Override_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
