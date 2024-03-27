CREATE TABLE [CapsPay].[Vacation_Accural]
(
[Vacation_Accural_Id] [INT] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [INT] NOT NULL,
[Wait_Period] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accural_Wait_Period] DEFAULT ((0)),
[Band] [TINYINT] NOT NULL CONSTRAINT [DF_Vacation_Accural_Band] DEFAULT ((1)),
[Duration] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accural_Duration] DEFAULT ((0)),
[Accural_Hours] [SMALLINT] NOT NULL CONSTRAINT [DF_Vacation_Accural_Accural_Hours] DEFAULT ((0)),
[Max_Accural_Hours] [SMALLINT] NOT  NULL CONSTRAINT [DF_Vacation_Accural_Max_Accural_Hours] DEFAULT ((0)),
[Is_Deleted] [BIT] NOT NULL CONSTRAINT [DF_Vacation_Accural_Is_Deleted] DEFAULT ((0)),
[Updated_By] [INT] NULL CONSTRAINT [DF_Vacation_Accural_Updated_By] DEFAULT ((0)),
[Update_Count] [INT] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Vacation_Accural] PRIMARY KEY CLUSTERED 
(
	[Vacation_Accural_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Vacation_Accural] )
)
GO

ALTER TABLE [CapsPay].[Vacation_Accural] WITH NOCHECK ADD CONSTRAINT FK_Vacation_Accural_Updated_By FOREIGN KEY (Updated_By) REFERENCES CapsPay.Sys_Security_User(Security_User_Id)
GO
