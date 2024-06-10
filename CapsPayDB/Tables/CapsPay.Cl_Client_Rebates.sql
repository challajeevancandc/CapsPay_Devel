CREATE TABLE [CapsPay].[Cl_Client_Rebates]
(
[client_rebates_id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[client_id] [int] NULL,
[rate] [decimal] (4, 2) NULL,
[effective_date] [date] NULL,
[updated_on] [datetime] NULL CONSTRAINT [DF__Cl_Client__updat__3913300B] DEFAULT (getdate()),
[updated_by] [int] NULL,
[update_count] [int] NOT NULL CONSTRAINT [DF__Cl_Client__updat__3A075444] DEFAULT ((0)),
[is_deleted] [bit] NOT NULL CONSTRAINT [DF__Cl_Client__is_de__3AFB787D] DEFAULT ((0)),
[Rebate_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gl_Acct_Debit] [varchar] (30) NULL,
[Gl_Acct_Credit] [VARCHAR] (30) NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Rebates] PRIMARY KEY CLUSTERED 
(
	[client_rebates_id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Rebates] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Rebates] ADD CONSTRAINT [PK_Cl_Client_Rebates] PRIMARY KEY CLUSTERED  ([client_rebates_id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Cl_Client_Rebates] ADD CONSTRAINT [FK_Cl_Client_Rebates_Client_Id_Cl_Client] FOREIGN KEY ([client_id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
