CREATE TABLE [HIST].[Eo_Eor_Employee_Master]
(
    [Eor_Employee_Master_Id]      INT           NOT NULL,
    [Last_Name]                   VARCHAR(50)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [First_Name]                  VARCHAR(50)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Middle_Initial]              VARCHAR(2)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [SSN]                         VARCHAR(10)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Gender]                      VARCHAR(1)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Ethnicity]                   VARCHAR(1)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Citizen_Status]              VARCHAR(2)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Birth_Date]                  DATE          NULL,
    [Email]                       VARCHAR(100)  COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Phone1]                      VARCHAR(20)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Phone2]                      VARCHAR(20)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Home_Venue]                  VARCHAR(10)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Home_Division]               VARCHAR(10)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Home_Department]             VARCHAR(10)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Is_Ssn_Verified]             BIT           NULL,
    [Is_Deleted]                  BIT           NULL,
    [Update_Count]                INT           NULL,
    [Created_On]                  DATETIME      NULL,
    [Updated_On]                  DATETIME      NULL,
    [Updated_By]                  INT           NULL,
    [Alternate_Employee_Id]       VARCHAR(20)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Paystub_Notification_Opt_In] BIT           NULL,
    [Is_Paperless_W2_Opt_In]      BIT           NULL,
    [Last_Payroll_Input_Id]       BIGINT        NULL,
    [Is_Non_Binary]               BIT           NULL,
    [Valid_From]                  DATETIME2(7)  NULL,
    [Valid_To]                    DATETIME2(7)  NULL,

    [Record_Inserted_Date]        DATETIME NOT NULL 
        CONSTRAINT [DF_HIST_Eo_Eor_Employee_Master_Record_Inserted_Date] DEFAULT (GETDATE())
);
GO
