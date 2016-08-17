CREATE TABLE [CapsPay].[Vi_Incoming_Interface]
(
[Incoming_Interface_Id] [char] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Description] [char] (240) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [char] (24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Union_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__59351B83] DEFAULT ('NON'),
[Default_AM_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__5A293FBC] DEFAULT (''),
[Default_File_Location] [varchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__5B1D63F5] DEFAULT (''),
[Default_Timecard_File_Format] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__5C11882E] DEFAULT ('*.xls'),
[Default_Employee_File_Format] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__5D05AC67] DEFAULT ('*.csv'),
[Use_Employee_Home_Location_For_Work_Location] [smallint] NULL CONSTRAINT [DF__Vi_Incomi__Use_E__5DF9D0A0] DEFAULT ((0)),
[Default_Work_Location] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__5EEDF4D9] DEFAULT (''),
[Default_Prod_Job_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Vi_Incomi__Defau__5FE21912] DEFAULT ('')
)
GO
ALTER TABLE [CapsPay].[Vi_Incoming_Interface] ADD CONSTRAINT [PK__Vi_Incom__B5486DB78C1808AC] PRIMARY KEY CLUSTERED  ([Incoming_Interface_Id])
GO
