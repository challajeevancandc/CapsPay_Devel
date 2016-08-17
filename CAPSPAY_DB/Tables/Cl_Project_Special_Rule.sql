CREATE TABLE [CapsPay].[Cl_Project_Special_Rule]
(
[Project_Special_Rule_Id] [smallint] NOT NULL IDENTITY(1, 1),
[Project_Special_Rule] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Special_Rule_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Cl_Project_Special_Rule] ADD CONSTRAINT [PK__Cl_Proje__2279AAAEEF54E8F6] PRIMARY KEY CLUSTERED  ([Project_Special_Rule_Id])
GO
