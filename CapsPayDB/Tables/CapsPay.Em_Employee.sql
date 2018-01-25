CREATE TABLE [CapsPay].[Em_Employee]
(
[Employee_Id] [int] NOT NULL IDENTITY(819933, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ssn] [varchar] (9) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Employee_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Suta_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Corp_Ind] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Eor_Employee_Id] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Employee] ADD CONSTRAINT [PK_Em_Employee] PRIMARY KEY CLUSTERED  ([Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Client_Id], [Eor_Employee_Id]) INCLUDE ([Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Is_Deleted] ON [CapsPay].[Em_Employee] ([Client_Id], [Is_Deleted]) INCLUDE ([Am_Employee_Num], [Email], [Employee_Id], [Eor_Employee_Id], [First_Name], [Is_Corp_Ind], [Last_Name], [Ssn], [Suta_State], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Client_Id_Last_Name_Ssn_Am_Employee_Num_Is_Deleted] ON [CapsPay].[Em_Employee] ([Client_Id], [Last_Name], [Ssn], [Am_Employee_Num], [Is_Deleted]) INCLUDE ([Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Is_Corp_Ind_Eor_Employee_Id] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Is_Corp_Ind], [Eor_Employee_Id]) INCLUDE ([Client_Id], [Employee_Id], [First_Name], [Last_Name], [Ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Last_Name], [First_Name]) INCLUDE ([Employee_Id], [Eor_Employee_Id], [Ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Is_Deleted_Updated_By] ON [CapsPay].[Em_Employee] ([Is_Deleted], [Updated_By]) INCLUDE ([Am_Employee_Num], [Client_Id], [Email], [Employee_Id], [Eor_Employee_Id], [First_Name], [Is_Corp_Ind], [Last_Name], [Ssn], [Suta_State], [Update_Count], [Updated_On], [Wcomp_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Employee_Ssn_Is_Deleted] ON [CapsPay].[Em_Employee] ([Ssn], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Employee_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Em_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Employee_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
