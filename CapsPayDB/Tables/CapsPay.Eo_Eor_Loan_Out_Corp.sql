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
[Is_Active] BIT NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Same_As_Permanent_Address] [bit] NULL CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_Is_Same_As_Permanent_Address] DEFAULT ((0)),
[Is_Same_As_Mailing_Address] [bit] NULL CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_Is_Same_As_Mailing_Address] DEFAULT ((0)),
[Last_Payroll_Input_Id] [bigint] NULL,
[Valid_From] [datetime2](7) NULL, -- GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) NULL,-- GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Eo_Eor_Loan_Out_Corp] PRIMARY KEY CLUSTERED
(
	[Eor_Loan_Out_Corp_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]/*,
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])*/
) ON [PRIMARY]
/*WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Loan_Out_Corp])
)
GO*/
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Corp_Name] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Corp_Name]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Country], [Eor_Id], [Eor_Loan_Out_Corp_Id], [Fed_Id], [Is_Active], [Is_Deleted], [State], [Update_Count], [Updated_By], [Updated_On], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Fed_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Fed_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Is_Deleted]) INCLUDE ([Corp_Name], [Fed_Id], [Addr_Line_1], [Addr_Line_2], [City], [State], [Zip], [Country], [Is_Active]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_Eor_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Is_Deleted], [Eor_Id]) INCLUDE ([Corp_Name], [Fed_Id], [Eor_Loan_Out_Corp_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Loan_Out_Corp_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
