CREATE TABLE [CapsPay].[Cl_Client_Whitelisted_Job_Titles]
(
[Contract_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Union_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Contract_Id] [int]  NULL,
[Schedule_Id] [int] NULL,
[Is_Not_Allowed_For_Corp] [bit] NULL CONSTRAINT [DF_Cl_Client_Whitelisted_Job_Titles_Is_Not_Allowed_For_Corp] DEFAULT ((0)),
[Created_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL,
[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cl_Client_Whitelisted_Job_Titles] PRIMARY KEY CLUSTERED
(
	[Contract_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Whitelisted_Job_Titles] )
)
GO
