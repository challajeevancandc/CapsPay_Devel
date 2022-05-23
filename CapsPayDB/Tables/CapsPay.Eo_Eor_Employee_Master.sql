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
[Home_Venue] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Division] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Home_Department] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ssn_Verified] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Alternate_Employee_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Eo_Eor_Employee_Master_Alternate_Employee_Id] DEFAULT (NULL),
[Paystub_Notification_Opt_In] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Master_Paystub_Notification_Opt_In] DEFAULT ((0)),
[Valid_From] [DATETIME2] GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [DATETIME2] GENERATED ALWAYS AS ROW END NOT NULL,
PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON (HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Master])
)
ALter table [capspay].[eo_eor_employee_master] add constraint [pk__eo_eor_e__99fec4ebbc07177a] primary key clustered  ([eor_employee_master_id]) on [primary]
go
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Email_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Master] ([Email], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_First_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([First_Name]) INCLUDE ([Eor_Employee_Master_Id], [Last_Name], [Phone1], [Phone2], [SSN]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Master] ([Is_Deleted]) INCLUDE ([Eor_Employee_Master_Id], [First_Name], [Last_Name], [SSN], [Middle_Initial], [Home_Venue]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Last_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([Last_Name]) INCLUDE ([Eor_Employee_Master_Id], [First_Name], [Phone1], [Phone2], [SSN]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Last_Name_First_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([Last_Name], [First_Name]) INCLUDE ([Eor_Employee_Master_Id], [Phone1], [Phone2], [SSN]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_SSN] ON [CapsPay].[Eo_Eor_Employee_Master] ([SSN]) INCLUDE([Paystub_Notification_Opt_In]) ON [PRIMARY]
GO
