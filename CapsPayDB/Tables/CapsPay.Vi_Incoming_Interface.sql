CREATE TABLE [CapsPay].[Vi_Incoming_Interface]
(
[Incoming_Interface_Id] [CHAR] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Description] [CHAR] (240) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [CHAR] (24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Union_Code] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__61EA5D15] DEFAULT ('NON'),
[Default_AM_Customer_Num] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__62DE814E] DEFAULT (''),
[Default_File_Location] [VARCHAR] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__63D2A587] DEFAULT (''),
[Default_Timecard_File_Format] [VARCHAR] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__64C6C9C0] DEFAULT ('*.xls'),
[Default_Employee_File_Format] [VARCHAR] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__65BAEDF9] DEFAULT ('*.csv'),
[Use_Employee_Home_Location_For_Work_Location] [SMALLINT] NULL CONSTRAINT [DF__Vi_Incomi__Use_E__66AF1232] DEFAULT ((0)),
[Default_Work_Location] [CHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__67A3366B] DEFAULT (''),
[Default_Prod_Job_Num] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__68975AA4] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Incoming_Interface] ADD CONSTRAINT [PK__Vi_Incom__B5486DB766FBC9B7] PRIMARY KEY CLUSTERED  ([Incoming_Interface_Id]) ON [PRIMARY]
GO
