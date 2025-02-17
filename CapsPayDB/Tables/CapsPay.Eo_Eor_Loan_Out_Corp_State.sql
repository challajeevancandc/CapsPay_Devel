CREATE TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp_State]
(
[Eor_Loan_Out_Corp_State_Id] [int] NOT NULL IDENTITY(4641, 1) NOT FOR REPLICATION,
[Eor_Loan_Out_Corp_Id] [int] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Registration_Id] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_State_Status] DEFAULT ('ACT'),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Last_Payroll_Input_Id] [bigint] NULL,
[Valid_From] [datetime2](7) NULL, -- GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) NULL, -- GENERATED ALWAYS AS ROW END NOT NULL,
[EDD_Registration_Number] [varchar] (10) NULL
CONSTRAINT [PK_Eo_Eor_Loan_Out_Corp_State] PRIMARY KEY CLUSTERED
(
	[Eor_Loan_Out_Corp_State_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]/*,
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])*/
) ON [PRIMARY]
/*WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Loan_Out_Corp_State])
)
GO
*/
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State] ([Eor_Loan_Out_Corp_Id], [Is_Deleted]) INCLUDE ([State], [Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State_State] ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State] ([State]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp_State] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp] FOREIGN KEY ([Eor_Loan_Out_Corp_Id]) REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id])
GO
