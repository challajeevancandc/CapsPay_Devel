CREATE TABLE [CapsPay].[Cl_Client_Sick_Time_Pool]
(
[Client_Sick_Time_Pool_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NOT NULL,
[Pool_Name] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NOT NULL CONSTRAINT [DF__Cl_Client__Is_Ac__6A40774B] DEFAULT ((1)),
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__Cl_Client__Is_De__6B349B84] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF__Cl_Client__Updat__6C28BFBD] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Sick_Time_Pool] PRIMARY KEY CLUSTERED 
(
	[Client_Sick_Time_Pool_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Sick_Time_Pool] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Sick_Time_Pool] ADD CONSTRAINT [PK_Cl_Client_Sick_Time_Pool_Client_Sick_Time_Pool_Id] PRIMARY KEY CLUSTERED ([Client_Sick_Time_Pool_Id]) ON [PRIMARY]
--GO 
-- Foreign Keys
ALTER TABLE [CapsPay].[Cl_Client_Sick_Time_Pool] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Sick_Time_Pool_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
