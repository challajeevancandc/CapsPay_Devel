CREATE TABLE [CapsPay].[User_Preference_Page_View]
(
[User_Preference_Page_View_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Updated_By] [int] NULL,
[Is_Default] [bit] NULL CONSTRAINT [User_Preference_Page_View_Is_Default] DEFAULT ((0)),
[View_Name] VARCHAR(100) NULL,
[Page_View_Type] VARCHAR(100) NULL,
[Page_View_Columns] VARCHAR(3000) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_User_Preference_Page_View] PRIMARY KEY CLUSTERED
(
	[User_Preference_Page_View_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[User_Preference_Page_View])
--)
--GO
ALTER TABLE [CapsPay].[User_Preference_Page_View] WITH NOCHECK ADD CONSTRAINT [FK_User_Preference_Page_View_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
