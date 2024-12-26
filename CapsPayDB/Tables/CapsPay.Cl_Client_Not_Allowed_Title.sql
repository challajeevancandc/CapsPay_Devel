CREATE TABLE [CapsPay].[Cl_Client_Not_Allowed_Title]
(
[Client_Not_Allowed_Title_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NOT NULL,
[Union_Contract_Id] [int] NOT NULL,
[Schedule_Id] [int] NOT NULL,
[Schedule_Occupation_Id] [int] NOT NULL,
[Is_Allowed_For_Corp] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Not_Allowed_Title_Is_Allowed_For_Corp] DEFAULT ((0)),
[Is_Deleted] [int] NOT NULL CONSTRAINT [DF_Cl_Client_Not_Allowed_Title_Is_Deleted] DEFAULT ((0)),
[Created_By] [int] NOT NULL,
[Created_On] [datetime] NOT NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL,
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Update_Count] [INT] NULL
CONSTRAINT [PK_Cl_Client_Not_Allowed_Title] PRIMARY KEY CLUSTERED
(
	[Client_Not_Allowed_Title_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Not_Allowed_Title] )
--)
--GO
