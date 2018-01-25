CREATE TABLE [CapsPay].[Cl_Benefit_Project_Mapping]
(
[Benefit_Project_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Benefit_Project] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit_Project_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Benefit_Project_Mapping] ADD CONSTRAINT [PK__Cl_Benef__41A0B145D1A23FFC] PRIMARY KEY CLUSTERED  ([Benefit_Project_Id]) ON [PRIMARY]
GO
