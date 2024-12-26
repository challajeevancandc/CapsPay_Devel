CREATE TABLE [CapsPay].[Rp_Report_Group_Detail_Project]
(
[Report_Group_Detail_Project_Id] [smallint] NOT NULL IDENTITY(33, 1) NOT FOR REPLICATION,
[Report_Group_Id] [smallint] NULL,
[Project_Id] [int] NULL,
[Report_Id] [int] NULL,
[Report_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Project_Report_Order] DEFAULT ((0)),
[Is_Break_Cost_Code] [smallint] NULL,
[Is_Edit_Copies] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Project_Is_Edit_Copies] DEFAULT ((0)),
[Invoice_Copies] [smallint] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Project_Invoice_Copies] DEFAULT ((0)),
[Is_Batch_Copies] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Project_Is_Batch_Copies] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Project_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Project_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Group_Project] PRIMARY KEY CLUSTERED

([Report_Group_Detail_Project_Id] ASC)

WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Group_Detail_Project] )
--)
--GO
--ALTER TABLE [CapsPay].[Rp_Report_Group_Detail_Project] ADD CONSTRAINT [PK_Rp_Report_Group_Detail_Project] PRIMARY KEY CLUSTERED  ([Report_Group_Detail_Project_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Rp_Report_Group_Detail_Project] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Group_Detail_Project_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Group_Detail_Project] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Group_Detail_Project_Report_Group_Id_Rp_Report_Group] FOREIGN KEY ([Report_Group_Id]) REFERENCES [CapsPay].[Rp_Report_Group] ([Report_Group_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Group_Detail_Project] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Group_Detail_Project_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
