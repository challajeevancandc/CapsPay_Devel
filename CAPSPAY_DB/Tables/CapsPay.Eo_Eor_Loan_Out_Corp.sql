CREATE TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp]
(
[Eor_Loan_Out_Corp_Id] [int] NOT NULL IDENTITY(12437, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Corp_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fed_Id] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp] ADD CONSTRAINT [PK_Eo_Eor_Loan_Out_Corp] PRIMARY KEY CLUSTERED  ([Eor_Loan_Out_Corp_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Corp_Name] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Corp_Name]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Country], [Eor_Id], [Eor_Loan_Out_Corp_Id], [Fed_Id], [Is_Active], [Is_Deleted], [State], [Update_Count], [Updated_By], [Updated_On], [Zip])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Id], [Is_Deleted]) INCLUDE ([Eor_Loan_Out_Corp_Id], [Fed_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Fed_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Fed_Id], [Is_Deleted])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([State])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Loan_Out_Corp_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
