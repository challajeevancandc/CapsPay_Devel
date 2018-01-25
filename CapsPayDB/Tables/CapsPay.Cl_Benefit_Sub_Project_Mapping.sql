CREATE TABLE [CapsPay].[Cl_Benefit_Sub_Project_Mapping]
(
[Benefit_Sub_Project_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Benefit_Sub_Project] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit_SubProject_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Benefit_Sub_Project_Mapping] ADD CONSTRAINT [PK__Cl_Benef__586B9C1C3D42D758] PRIMARY KEY CLUSTERED  ([Benefit_Sub_Project_Id]) ON [PRIMARY]
GO
