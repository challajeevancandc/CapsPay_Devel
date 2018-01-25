CREATE TABLE [CapsPay].[Su_Hire_Location]
(
[Hire_Location_Id] [smallint] NOT NULL IDENTITY(95, 1) NOT FOR REPLICATION,
[Hire_Location_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hire_Location_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Hire_Location] ADD CONSTRAINT [PK_Su_Hire_Location] PRIMARY KEY CLUSTERED  ([Hire_Location_Id]) ON [PRIMARY]
GO
