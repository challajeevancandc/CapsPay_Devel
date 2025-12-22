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

) ON [PRIMARY]

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Master] ADD CONSTRAINT [PK__Eo_Eor_E__99FEC4EBBC07177A] PRIMARY KEY CLUSTERED  ([Eor_Employee_Master_Id]) ON [PRIMARY]
--GO

CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Master]
ON [CapsPay].[Eo_Eor_Employee_Master]
AFTER UPDATE
AS
BEGIN

    INSERT INTO HIST.Eo_Eor_Employee_Master
    (
        Eor_Employee_Master_Id,
        Last_Name,
        First_Name,
        Middle_Initial,
        SSN,
        Gender,
        Ethnicity,
        Citizen_Status,
        Birth_Date,
        Email,
        Phone1,
        Phone2,
        Home_Venue,
        Home_Division,
        Home_Department,
        Is_Ssn_Verified,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Alternate_Employee_Id,
        Paystub_Notification_Opt_In,
        Is_Paperless_W2_Opt_In,
        Last_Payroll_Input_Id,
        Is_Non_Binary,
        Valid_From,
        Valid_To
    )
    SELECT
        dd.Eor_Employee_Master_Id,
        dd.Last_Name,
        dd.First_Name,
        dd.Middle_Initial,
        dd.SSN,
        dd.Gender,
        dd.Ethnicity,
        dd.Citizen_Status,
        dd.Birth_Date,
        dd.Email,
        dd.Phone1,
        dd.Phone2,
        dd.Home_Venue,
        dd.Home_Division,
        dd.Home_Department,
        dd.Is_Ssn_Verified,
        dd.Is_Deleted,
        dd.Update_Count,
        dd.Created_On,
        dd.Updated_On,
        dd.Updated_By,
        dd.Alternate_Employee_Id,
        dd.Paystub_Notification_Opt_In,
        dd.Is_Paperless_W2_Opt_In,
        dd.Last_Payroll_Input_Id,
        dd.Is_Non_Binary,
        dd.Valid_From,
        dd.Valid_To
    FROM Inserted i
    INNER JOIN Deleted dd
        ON i.Eor_Employee_Master_Id = dd.Eor_Employee_Master_Id
    WHERE
        ISNULL(i.Last_Name,'')                <> ISNULL(dd.Last_Name,'') OR
        ISNULL(i.First_Name,'')               <> ISNULL(dd.First_Name,'') OR
        ISNULL(i.Middle_Initial,'')           <> ISNULL(dd.Middle_Initial,'') OR
        ISNULL(i.SSN,'')                      <> ISNULL(dd.SSN,'') OR
        ISNULL(i.Gender,'')                   <> ISNULL(dd.Gender,'') OR
        ISNULL(i.Ethnicity,'')                <> ISNULL(dd.Ethnicity,'') OR
        ISNULL(i.Citizen_Status,'')           <> ISNULL(dd.Citizen_Status,'') OR
        ISNULL(i.Birth_Date,'')               <> ISNULL(dd.Birth_Date,'') OR
        ISNULL(i.Email,'')                    <> ISNULL(dd.Email,'') OR
        ISNULL(i.Phone1,'')                   <> ISNULL(dd.Phone1,'') OR
        ISNULL(i.Phone2,'')                   <> ISNULL(dd.Phone2,'') OR
        ISNULL(i.Home_Venue,'')               <> ISNULL(dd.Home_Venue,'') OR
        ISNULL(i.Home_Division,'')            <> ISNULL(dd.Home_Division,'') OR
        ISNULL(i.Home_Department,'')          <> ISNULL(dd.Home_Department,'') OR
        ISNULL(i.Is_Ssn_Verified,0)           <> ISNULL(dd.Is_Ssn_Verified,0) OR
        ISNULL(i.Is_Deleted,0)                <> ISNULL(dd.Is_Deleted,0) OR
        ISNULL(i.Update_Count,0)              <> ISNULL(dd.Update_Count,0) OR
        ISNULL(i.Created_On,'')               <> ISNULL(dd.Created_On,'') OR
        ISNULL(i.Updated_On,'')               <> ISNULL(dd.Updated_On,'') OR
        ISNULL(i.Updated_By,0)                <> ISNULL(dd.Updated_By,0) OR
        ISNULL(i.Alternate_Employee_Id,'')    <> ISNULL(dd.Alternate_Employee_Id,'') OR
        ISNULL(i.Paystub_Notification_Opt_In,0) <> ISNULL(dd.Paystub_Notification_Opt_In,0) OR
        ISNULL(i.Is_Paperless_W2_Opt_In,0)      <> ISNULL(dd.Is_Paperless_W2_Opt_In,0) OR
        ISNULL(i.Last_Payroll_Input_Id,0)       <> ISNULL(dd.Last_Payroll_Input_Id,0) OR
        ISNULL(i.Is_Non_Binary,0)               <> ISNULL(dd.Is_Non_Binary,0) 
END;
GO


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
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_SSN] ON [CapsPay].[Eo_Eor_Employee_Master] ([SSN]) INCLUDE([Paystub_Notification_Opt_In], Is_Deleted,Last_Name,First_Name) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Is_Deleted_Is_Ssn_Verified] ON [CapsPay].[Eo_Eor_Employee_Master] ([Is_Deleted],[Is_Ssn_Verified]) INCLUDE ([SSN])
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Master_Is_Deleted_Last_Name_First_Name] ON [CapsPay].[Eo_Eor_Employee_Master] ([Is_Deleted],[Last_Name], [First_Name]) INCLUDE ([Middle_Initial], [SSN], [Gender], [Birth_Date], [Is_Ssn_Verified]) ON [PRIMARY]
GO


