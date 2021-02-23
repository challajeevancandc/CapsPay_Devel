CREATE TABLE [CapsPay].[Rp_Report_Audit_Pt]
(
[Report_Audit_Id] [int] NOT NULL IDENTITY(7731459, 1) NOT FOR REPLICATION,
[File_Name] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Ext] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Id] [int] NULL,
[Report_Name_Id] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_User_Id] [int] NULL,
[Eor_Id] [tinyint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Report_Params] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Rp_Report_Audit_Created_On_Pt] DEFAULT ((1990-01-01)),
[Report_Complete_Datetime] [datetime] NULL,
[Build_Elap_Time] [time] NULL,
[Report_Submit_Type] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Crystal] [bit] NULL,
[Is_Pdf_Only] [bit] NULL,
[Is_User_Viewable] [bit] NULL,
[Viewed_Datetime] [datetime] NULL,
[Viewer_Id] [int] NULL,
[Viewed_Count] [smallint] NULL CONSTRAINT [DF_Rp_Report_Audit_Viewed_Count_Pt] DEFAULT ((0)),
[Remove_Datetime] [datetime] NULL,
[Report_Group_Id] [smallint] NULL,
[Project_Id] [int] NULL,
[Batch_Id] [bigint] NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Rp_Report_Audit_Is_Error_Pt] DEFAULT ((0))
 CONSTRAINT [PK_Rp_Report_Audit_Pt] PRIMARY KEY NONCLUSTERED 
(
	[Report_Audit_Id] ASC,[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Created_On])
GO


