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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[User_Preference_Page_View] ADD CONSTRAINT [PK_User_Preference_Page_View] PRIMARY KEY CLUSTERED  ([User_Preference_Page_View_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[User_Preference_Page_View] WITH NOCHECK ADD CONSTRAINT [FK_User_Preference_Page_View_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO