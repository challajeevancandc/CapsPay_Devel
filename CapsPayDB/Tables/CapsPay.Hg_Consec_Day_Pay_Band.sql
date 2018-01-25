CREATE TABLE [CapsPay].[Hg_Consec_Day_Pay_Band]
(
[Consec_Day_Pay_Band_Id] [int] NOT NULL IDENTITY(15, 1) NOT FOR REPLICATION,
[Pay_Band_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Pay_Band] ADD CONSTRAINT [PK_Hg_Consec_Day_Pay_Band] PRIMARY KEY CLUSTERED  ([Consec_Day_Pay_Band_Id]) ON [PRIMARY]
GO
