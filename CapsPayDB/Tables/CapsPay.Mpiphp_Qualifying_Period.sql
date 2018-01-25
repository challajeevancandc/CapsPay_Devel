CREATE TABLE [CapsPay].[Mpiphp_Qualifying_Period]
(
[Qualifying_Period_Id] [smallint] NOT NULL IDENTITY(37, 1) NOT FOR REPLICATION,
[Qualifying_Period_Start_Date] [datetime] NULL,
[Qualifying_Period_End_Date] [datetime] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Mpiphp_Qualifying_Period] ADD CONSTRAINT [PK_Mpiphp_Qualifying_Period] PRIMARY KEY CLUSTERED  ([Qualifying_Period_Id]) ON [PRIMARY]
GO
