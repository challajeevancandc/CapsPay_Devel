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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Vi_Incoming_Interface]
ON [CapsPay].[Vi_Incoming_Interface]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vi_Incoming_Interface (Incoming_Interface_Id,
                                                                     DESCRIPTION,
                                                                     Sort_Order,
                                                                     Default_Union_Code,
                                                                     Default_AM_Customer_Num,
                                                                     Default_File_Location,
                                                                     Default_Timecard_File_Format,
                                                                     Default_Employee_File_Format,
                                                                     Use_Employee_Home_Location_For_Work_Location,
                                                                     Default_Work_Location,
                                                                     Default_Prod_Job_Num)
    SELECT      dd.Incoming_Interface_Id,
                dd.Description,
                dd.Sort_Order,
                dd.Default_Union_Code,
                dd.Default_AM_Customer_Num,
                dd.Default_File_Location,
                dd.Default_Timecard_File_Format,
                dd.Default_Employee_File_Format,
                dd.Use_Employee_Home_Location_For_Work_Location,
                dd.Default_Work_Location,
                dd.Default_Prod_Job_Num
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Incoming_Interface_Id = dd.Incoming_Interface_Id
     WHERE      (   ISNULL(id.Description, '') != ISNULL(dd.Description, '')
               OR   ISNULL(id.Sort_Order, '') != ISNULL(dd.Sort_Order, '')
               OR   ISNULL(id.Default_Union_Code, '') != ISNULL(dd.Default_Union_Code, '')
               OR   ISNULL(id.Default_AM_Customer_Num, '') != ISNULL(dd.Default_AM_Customer_Num, '')
               OR   ISNULL(id.Default_File_Location, '') != ISNULL(dd.Default_File_Location, '')
               OR   ISNULL(id.Default_Timecard_File_Format, '') != ISNULL(dd.Default_Timecard_File_Format, '')
               OR   ISNULL(id.Default_Employee_File_Format, '') != ISNULL(dd.Default_Employee_File_Format, '')
               OR   ISNULL(id.Use_Employee_Home_Location_For_Work_Location, 0) != ISNULL(
                                                                                      dd.Use_Employee_Home_Location_For_Work_Location,
                                                                                      0)
               OR   ISNULL(id.Default_Work_Location, '') != ISNULL(dd.Default_Work_Location, '')
               OR   ISNULL(id.Default_Prod_Job_Num, '') != ISNULL(dd.Default_Prod_Job_Num, ''));
END;

GO