CREATE TABLE [CapsPay].[Vi_Incoming_Interface](
	[Incoming_Interface_Id] [char](30) NOT NULL,
	[Description] [char](240) NULL,
	[Sort_Order] [char](24) NULL,
	[Default_Union_Code] [varchar](10) NULL DEFAULT ('NON'),
	[Default_AM_Customer_Num] [varchar](15) NULL DEFAULT (''),
	[Default_File_Location] [varchar](250) NULL DEFAULT (''),
	[Default_Timecard_File_Format] [varchar](30) NULL DEFAULT ('*.xls'),
	[Default_Employee_File_Format] [varchar](30) NULL DEFAULT ('*.csv'),
	[Use_Employee_Home_Location_For_Work_Location] [smallint] NULL DEFAULT ((0)),
	[Default_Work_Location] [char](10) NULL DEFAULT (''),
	[Default_Prod_Job_Num] [varchar](15) NULL DEFAULT (''),
PRIMARY KEY CLUSTERED 
(
	[Incoming_Interface_Id] ASC
) 
) ON [PRIMARY]

GO
