CREATE TABLE CapsPay.Pa_Batch_History
(
    [Batch_History_Id] [BIGINT] NOT NULL IDENTITY(1, 1)NOT FOR REPLICATION,
    [Batch_Id] [BIGINT] NOT NULL,
    [Project_Id] [INT] NULL,
    [Office_Id] [TINYINT] NULL,
    [Invoice_Office_Id] [TINYINT] NULL,
    [Location_Id] [SMALLINT] NULL,
    [Project_Location_Id] [INT] NULL,
    [Client_Prod_Job_Num_Id] [INT] NULL,
    [Invoice_Id] [BIGINT] NULL,
    [Signatory_Number] [VARCHAR](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Signatory_Account] [VARCHAR](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Batch_Type] [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Batch_Description] [VARCHAR](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Batch_Status] [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Pre_Consol_Status] [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Pay_Date] [DATE] NULL,
    [Due_Date] [DATE] NULL,
    [Work_Start_Date] [DATE] NULL,
    [Is_Use_French_Hours] [BIT] NULL,
    [Is_Allow_Walking_Meals] [BIT] NULL,
    [Is_Waive_Mp] [BIT] NULL,
    [Is_Ignore_Premium_Ot] [BIT] NULL,
    [Is_Allow_Premium_Ot] [BIT] NULL
        DEFAULT ((0)),
    [Is_Travel_At_Ot_Prem_Rate] [BIT] NULL
        DEFAULT ((0)),
    [Is_Ignore_Producers_Week] [BIT] NULL
        DEFAULT ((0)),
    [Am_Transaction_Num] [VARCHAR](5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [French_Hours_Day_1] [DATE] NULL,
    [French_Hours_Day_2] [DATE] NULL,
    [French_Hours_Day_3] [DATE] NULL,
    [French_Hours_Day_4] [DATE] NULL,
    [French_Hours_Day_5] [DATE] NULL,
    [French_Hours_Day_6] [DATE] NULL,
    [French_Hours_Day_7] [DATE] NULL,
    [Is_Suppress_Reg_Pay] [BIT] NULL
        DEFAULT ((0)),
    [Default_Work_Zone] [VARCHAR](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Is_Default_On_Prod] [BIT] NULL,
    [Process_Status] [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Check_Memo] [VARCHAR](45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Check_Pay_Period_Override] [VARCHAR](25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Is_Internal_Use] [BIT] NULL,
    [Is_Rxd_From_Client] [BIT] NULL,
    [Is_Deleted] [BIT] NULL,
    [Update_Count] [INT] NULL,
    [Updated_On] [DATETIME] NULL,
    [Created_On] [DATETIME] NULL,
    [Updated_By] [INT] NULL,
    [Is_Etc_Batch] [BIT] NULL
        DEFAULT ((0)),
    [Is_Reviewed] [BIT] NULL
        DEFAULT ((0)),
    [Is_Cfwt_Exempt] [BIT] NULL
        DEFAULT ((0)),
    [Project_Special_Rule_Id] [SMALLINT] NULL,
    [Source] [VARCHAR](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Arrival_Date_Time] [DATETIME] NULL
        DEFAULT (NULL),
    [Submitted_Date_Time] [DATETIME] NULL
        DEFAULT (NULL),
    [Created_By] [INT] NULL
        DEFAULT (NULL),
    [First_PreInvoiced_Date_Time] [DATETIME] NULL,
    [Payroll_Soruce_Id] [TINYINT] NULL,
    [Is_Do_Not_Display_Checks] [BIT] NOT NULL
        DEFAULT ((0)),
    ECAD DATE NULL,
    [Is_Master_Filed] [BIT] NULL,
    [Master_Filed_Updated_By] [INT] NULL,
    [Is_Checked_Keyed] [BIT] NULL,
    [Checked_Keyed_Updated_By] [INT] NULL,
    [Is_Audit_Sent] [BIT] NULL,
    [Audit_Sent] [DATE] NULL,
    [Is_Followed_Up] [BIT] NULL,
    [Followed_Up] [DATE] NULL,
    [Notes] [VARCHAR](200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Is_QC_QA] [BIT] NULL,
    [QC_QA_Updated_By] [INT] NULL,
    [QC_QA_Updated_On] [DATETIME] NULL,
    [Master_Filed_Updated_On] [DATETIME] NULL,
    [Checked_Keyed_Updated_On] [DATETIME] NULL,
    [Audit_Sent_Updated_On] [DATETIME] NULL,
    [Followed_Up_Updated_On] [DATETIME] NULL,
    [Notes_Updated_On] [DATETIME] NULL,
    [Is_Live_Checks_Only] [BIT] NOT NULL
        DEFAULT ((0)),
    [Is_Client_Approved] [BIT] NULL,
    [Client_Approved_On] [DATE] NULL,
    [Client_Approved_Updated_On] [DATETIME] NULL,
    [Runner] [VARCHAR](5) NULL,
    [WC_Type] [VARCHAR](100) NULL,
    [Duplicate_Check] [VARCHAR](10) NULL,
    [Is_Questions_Sent] [BIT] NOT NULL
        DEFAULT ((0)),
    [Invoice_Sent] [DATETIME] NULL,
    [Cover_Sheet_Notes] [VARCHAR](1000) NULL,
    [Is_Checks_Return_To_Coordinator] [BIT] NOT NULL
        DEFAULT ((0)),
    [Is_Check_Copies] [BIT] NOT NULL
        DEFAULT ((0)),
    [Is_Invoice_Only] [BIT] NOT NULL
        DEFAULT ((0)),
    [Cover_Sheet_Contract_Type] [VARCHAR](10) NULL,
    [Is_Mail_Checks] [BIT] NOT NULL
        DEFAULT ((0)),
    [Batch_Cover_Sheet_Updated_By] [INT] NULL,
    [Is_Mail_Checks_Except_For_These_Names] [BIT] NULL,
    [Arrival_Time] [VARCHAR](10) NULL,
    [Audit_Sent_Time] [VARCHAR](10) NULL,
    [Payroll_Input_Id] BIGINT NULL
) ON [PRIMARY];
GO
ALTER TABLE [CapsPay].[Pa_Batch_History]
ADD CONSTRAINT [PK_Pa_Batch_History]
    PRIMARY KEY CLUSTERED ([Batch_History_Id]) ON [PRIMARY];
GO