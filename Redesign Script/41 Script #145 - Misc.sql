ALTER TABLE CapsPay.Eo_Eor_Employee ADD Source Varchar(10)
GO
Alter TABLE CapsPay.Pa_Batch ADD Source Varchar(10)
GO

UPDATE CapsPay.Pr_Tax_States
SET State_Name = REPLACE(State_Name,' ','')


CREATE TABLE [CapsPay].[Rp_Submit_Report_Audit](
	[Report_Audit_Id] [INT] IDENTITY(7731459,1) PRIMARY KEY,
	[File_Name] [VARCHAR](128) NULL,
	[File_Ext] [VARCHAR](8) NULL,
	[Report_Id] [INT] NULL,
	[Report_Name_Id] [VARCHAR](100) NULL,
	[Security_User_Id] [INT] NULL,
	[Eor_Id] [TINYINT] NULL,
	[Invoice_Group_Id] [BIGINT] NULL,
	[Report_Params] [VARCHAR](4000) NULL,
	[Created_On] [DATETIME] NULL,
	[Report_Complete_Datetime] [DATETIME] NULL,
	[Build_Elap_Time] [TIME](7) NULL,
	[Report_Submit_Type] [VARCHAR](45) NULL,
	[Is_Crystal] [BIT] NULL,
	[Is_Pdf_Only] [BIT] NULL,
	[Is_User_Viewable] [BIT] NULL,
	[Viewed_Datetime] [DATETIME] NULL,
	[Viewer_Id] [INT] NULL,
	[Viewed_Count] [SMALLINT] NULL,
	[Remove_Datetime] [DATETIME] NULL,
	[Report_Group_Id] [SMALLINT] NULL,
	[Project_Id] [INT] NULL,
	[Batch_Id] [BIGINT] NULL,
	[Is_Error] [BIT] NULL
) ON [PRIMARY]


UPDATE CapsPay.Cl_Client
SET Start_Of_Producers_Week=NULL
WHERE YEAR(Start_Of_Producers_Week)<1970