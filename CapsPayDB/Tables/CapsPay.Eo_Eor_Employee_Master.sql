CREATE TABLE [CapsPay].[Eo_Eor_Employee_Master]
(
[Eor_Employee_Master_Id] [int] NOT NULL IDENTITY(1526263, 1) NOT FOR REPLICATION,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Middle_Initial] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SSN] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gender] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ethnicity] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Citizen_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Birth_Date] [date] NULL,
[Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Venue] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Division] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Department] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ssn_Verified] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Alternate_Employee_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Eo_Eor_Employee_Master_Alternate_Employee_Id] DEFAULT (NULL),
[Paystub_Notification_Opt_In] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Master_Paystub_Notification_Opt_In] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Paperless_W2_Opt_In] [bit] NULL  DEFAULT ((0)),
[Last_Payroll_Input_Id] [bigint] NULL,
[Is_Non_Binary] [BIT] NULL CONSTRAINT [DF_Eo_Eor_Employee_Master_Is_Non_Binary] DEFAULT ((0))
 CONSTRAINT [PK__Eo_Eor_E__99FEC4EBBC07177A] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Master_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])

) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Master] )
)
GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Master] ADD CONSTRAINT [PK__Eo_Eor_E__99FEC4EBBC07177A] PRIMARY KEY CLUSTERED  ([Eor_Employee_Master_Id]) ON [PRIMARY]
--GO

CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Email_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Master] ([Email], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Is_Deleted_alternate_employee_id] ON [CapsPay].[Eo_Eor_Employee_Master] (  Is_Deleted ASC  , alternate_employee_id ASC  )   WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_First_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([First_Name]) INCLUDE ([Eor_Employee_Master_Id], [Last_Name], [Phone1], [Phone2], [SSN]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Master_Is_Deleted ON CapsPay.Eo_Eor_Employee_Master (  Is_Deleted ) INCLUDE ( alternate_employee_id , Eor_Employee_Master_Id , First_Name , Home_Venue , Last_Name , Middle_Initial , SSN, Update_Count, [Paystub_Notification_Opt_In] ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Last_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([Last_Name]) INCLUDE ([Eor_Employee_Master_Id], [First_Name], [Phone1], [Phone2], [SSN]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Last_Name_First_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([Last_Name], [First_Name]) INCLUDE ([Eor_Employee_Master_Id], [Phone1], [Phone2], [SSN],[alternate_employee_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_SSN] ON [CapsPay].[Eo_Eor_Employee_Master] ([SSN]) INCLUDE([Paystub_Notification_Opt_In]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Is_Deleted_Is_Ssn_Verified] ON [CapsPay].[Eo_Eor_Employee_Master] ([Is_Deleted],[Is_Ssn_Verified]) INCLUDE ([SSN])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([Is_Deleted],[Last_Name], [First_Name]) INCLUDE ([Middle_Initial], [SSN], [Gender], [Birth_Date], [Is_Ssn_Verified]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_SSN] ON [CapsPay].[Eo_Eor_Employee_Master] ([SSN]) INCLUDE([Paystub_Notification_Opt_In], Is_Deleted,Last_Name,First_Name) ON [PRIMARY]
GO


