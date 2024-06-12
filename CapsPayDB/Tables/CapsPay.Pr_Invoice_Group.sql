CREATE TABLE [CapsPay].[Pr_Invoice_Group]
(
[Invoice_Group_Id] [BIGINT] NOT NULL IDENTITY(153450, 1) NOT FOR REPLICATION,
[Eor_Id] [TINYINT] NULL,
[Client_Id] [INT] NULL,
[Project_Id] [INT] NULL,
[Office_Id] [TINYINT] NULL,
[Invoice_Office_Id] [TINYINT] NULL,
[Wc_Group_Id] [INT] NULL,
[Due_Date] [DATE] NULL,
[Pay_Date] [DATE] NULL,
[Status] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Gtn_Ran] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Gtn_Ran] DEFAULT ((0)),
[Is_Error] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Error] DEFAULT ((0)),
[Is_Finalized] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Finalized] DEFAULT ((0)),
[Is_Check_Reissue] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Check_Reissue] DEFAULT ((0)),
[Is_Check_Numbers_Assigned] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Check_Numbers_Assigned] DEFAULT ((0)),
[Is_Checks_Printed] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Checks_Printed] DEFAULT ((0)),
[Is_Dd_Created] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Dd_Created] DEFAULT ((0)),
[Is_Sent_To_Accounting] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Sent_To_Accounting] DEFAULT ((0)),
[Is_On_Hold] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_On_Hold] DEFAULT ((1)),
[Is_Deleted] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [INT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Update_Count] DEFAULT ((0)),
[Created_On] [DATETIME] NULL,
[Finalized_Date] [DATETIME] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL ,
[Bank_Id] [TINYINT] NULL,
[Bank_Dd_Id] [TINYINT] NULL,
[Is_Executive_Pay] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Executive_Pay] DEFAULT ((0)),
[Is_Prior_Year_W2] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Prior_Year_W2] DEFAULT ((0)),
[Is_Adjusted_Pre_Close_W2] [BIT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Adjusted_Pre_Close_W2] DEFAULT ((0)),
[Is_ACH_Debit] [BIT] NOT NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_ACH_Debit] DEFAULT ((0)),
[Is_ACH_Debit_Approved] [BIT] NOT NULL CONSTRAINT [DF_Pr_Invoice_Group_] DEFAULT ((0)),
[ACH_Debit_Approve_Date] [DATETIME] NULL,
[ACH_Debit_Approve_By] [INT] NULL,
[Net_Amount] [DECIMAL] (18, 2) NOT NULL CONSTRAINT [DF_Pr_Invoice_Group_Net_Amount] DEFAULT ((0)),
[Invoice_Amount] [DECIMAL] (18, 2) NOT NULL CONSTRAINT [DF_Pr_Invoice_Group_Invoice_Amount] DEFAULT ((0)),
[Check_Count] [INT] NOT NULL CONSTRAINT [DF_Pr_Invoice_Group_Check_Count] DEFAULT ((0)),
[Sent_To_GL] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Sent_To_GL] DEFAULT (NULL),
[Hold_Release_On] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Hold_Release_On] DEFAULT (NULL),
[Posted_To_AR] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Posted_To_AR] DEFAULT (NULL),
[Posted_To_AP] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Posted_To_AP] DEFAULT (NULL),
[Posted_To_IPR] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Posted_To_IPR] DEFAULT (NULL),
[ACH_Debit_Date] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_ACH_Debit_Date] DEFAULT (NULL),
[Checks_Printed_On] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Checks_Printed_On] DEFAULT (NULL),
[Dd_Effective_Date] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Dd_Effective_Date] DEFAULT (NULL),
[Is_Invoice_Locked_For_ACH_Debit] [BIT] NOT NULL CONSTRAINT [DF__Pr_Invoice_Group_Is_Invoice_Locked_For_ACH] DEFAULT ((0)),
[Invoice_Locked_Date] [DATETIME] NULL CONSTRAINT [DF__Pr_Invoice_Group_Invoice_Locked_Date] DEFAULT (NULL),
[File_Reference_Id] VARCHAR(200)  CONSTRAINT [DF_Pr_Invoice_Group_File_Reference_Id] DEFAULT(NULL),
[Fms_File_Uploaded_On] [DATETIME] NULL CONSTRAINT [DF_Pr_Invoice_Group_Fms_File_Uploaded_On] DEFAULT (NULL),
[Is_Ready_To_Push_Fms] [INT] NULL CONSTRAINT [DF_Pr_Invoice_Group_Is_Ready_To_Push_Fms] DEFAULT (NULL),
[Invoice_Rpt_Name] VARCHAR(300) CONSTRAINT [DF_Pr_Invoice_Group_Invoice_Rpt_Name] DEFAULT (NULL),
[Cl_Batch_Entry_Rpt_Name] VARCHAR(300) CONSTRAINT [DF_Pr_Invoice_Group_Cl_Batch_Entry_Rpt_Name] DEFAULT (NULL),
[Batch_Entry_Rpt_Name] VARCHAR(300) CONSTRAINT [DF_Pr_Invoice_Group_Batch_Entry_Rpt_Name] DEFAULT (NULL),
[Batch_Entry_File_Reference_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Batch_Entry_File_Reference_Id] DEFAULT (NULL),
[Process_Status] [int] NULL CONSTRAINT [DF_Pr_Invoice_Group_Process_Status] DEFAULT (NULL),
[First_CBEA_Uploaded_On] [datetime] NULL,
[Client_Batch_Entry_File_Reference_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Client_Batch_Entry_File_Reference_Id] DEFAULT (NULL),
[First_Pre_Invoice_Uploaded_On] [datetime] NULL,
[Cost_Code_File_Reference_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Cost_Code_File_Reference_Id] DEFAULT (NULL),
[Pre_Invoice_File_Reference_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Pre_Invoice_File_Reference_Id] DEFAULT (NULL),
[Pre_Invoice_File_Version_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Pre_Invoice_File_Version_Id] DEFAULT (NULL) ,
[Invoice_File_Version_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Invoice_File_Version_Id] DEFAULT (NULL),
[Cl_Batch_Entry_File_Version_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Cl_Batch_Entry_File_Version_Id] DEFAULT (NULL),
[Cost_Code_File_Version_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Cost_Code_File_Version_Id] DEFAULT (NULL),
[Approval_Status] [tinyint] NULL,
[Check_Print_Date] [Date] NULL,
[Is_Auto_Mode] [Bit] NULL,
[Auto_Fields_Updated_On] DateTime NULL,
[Auto_Fields_Updated_By] int NULL,
[Is_Ready_To_Print] BIT NULL,
[Std_Pls_Inv_Fl_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Std_Pls_Inv_Fl_Id] DEFAULT (NULL),
[Std_Pls_Cbea_Fl_Id] VARCHAR(200) CONSTRAINT [DF_Pr_Invoice_Group_Std_Pls_Cbea_Fl_Id] DEFAULT (NULL),
[Is_Auto_Invoice_Report_Sent] [BIT] NULL,
[FR_First_Followed_Up_On] [DATETIME] NULL,
[FR_Followed_Up_Count] [SMALLINT] NULL,
[Printed_Checks_File_Reference_Id] VARCHAR(200)  CONSTRAINT [DF_Pr_Invoice_Group_Printed_Checks_File_Reference_Id] DEFAULT(NULL),
[Printed_Checks_FMS_Uploaded_On] DATETIME DEFAULT NULL,
[Auto_Invoice_Report_Sent_On] DATETIME NULL ,
[Is_Net_Calc_Error] BIT NULL,
[Is_Invoice_Total_Mismatch] BIT NULL,
[Is_Approved] BIT NULL DEFAULT((0)),
[Approved_By] INT ,
[Approved_on] DATETIME  NULL DEFAULT((GETDATE()))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] ADD CONSTRAINT [PK_Pr_Invoice_Group] PRIMARY KEY CLUSTERED  ([Invoice_Group_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Pr_Invoice_Group
ON CapsPay.Pr_Invoice_Group
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Invoice_Group
    (
        Invoice_Group_Id,
        Eor_Id,
        Client_Id,
        Project_Id,
        Office_Id,
        Invoice_Office_Id,
        Wc_Group_Id,
        Due_Date,
        Pay_Date,
        Status,
        Is_Gtn_Ran,
        Is_Error,
        Is_Finalized,
        Is_Check_Reissue,
        Is_Check_Numbers_Assigned,
        Is_Checks_Printed,
        Is_Dd_Created,
        Is_Sent_To_Accounting,
        Is_On_Hold,
        Is_Deleted,
        Update_Count,
        Created_On,
        Finalized_Date,
        Updated_On,
        Updated_By,
        Bank_Id,
        Bank_Dd_Id,
        Is_Executive_Pay,
        Is_Prior_Year_W2,
        Is_Adjusted_Pre_Close_W2,
        Is_ACH_Debit,
        Is_ACH_Debit_Approved,
        ACH_Debit_Approve_Date,
        ACH_Debit_Approve_By,
        Net_Amount,
        Invoice_Amount,
        Check_Count,
        Sent_To_GL,
        Hold_Release_On,
        Posted_To_AR,
        Posted_To_AP,
        Posted_To_IPR,
        ACH_Debit_Date,
        Checks_Printed_On,
        Dd_Effective_Date,
        Is_Invoice_Locked_For_ACH_Debit,
        Invoice_Locked_Date,
        File_Reference_Id,
        Fms_File_Uploaded_On,
        Is_Ready_To_Push_Fms,
        Batch_Entry_File_Reference_Id,
        Invoice_Rpt_Name,
        Cl_Batch_Entry_Rpt_Name,
        Batch_Entry_Rpt_Name,
        Process_Status,
        Approval_Status,
        Check_Print_Date,
        Is_Auto_Mode,
        Auto_Fields_Updated_On,
        Auto_Fields_Updated_By,
        Is_Ready_To_Print,
        First_CBEA_Uploaded_On,
        Client_Batch_Entry_File_Reference_Id,
        First_Pre_Invoice_Uploaded_On,
        Cost_Code_File_Reference_Id,
        Pre_Invoice_File_Reference_Id,
        Pre_Invoice_File_Version_Id,
        Invoice_File_Version_Id,
        Cl_Batch_Entry_File_Version_Id,
        Cost_Code_File_Version_Id,
        Std_Pls_Inv_Fl_Id,
        Std_Pls_Cbea_Fl_Id,
        Is_Auto_Invoice_Report_Sent,
        FR_First_Followed_Up_On,
        FR_Followed_Up_Count,
        Printed_Checks_File_Reference_Id,
        Printed_Checks_FMS_Uploaded_On,
        Auto_Invoice_Report_Sent_On,
        Is_Net_Calc_Error,
        Is_Invoice_Total_Mismatch,
        Is_Approved,
        Approved_By,
        Approved_on
    )
    SELECT dd.Invoice_Group_Id,
           dd.Eor_Id,
           dd.Client_Id,
           dd.Project_Id,
           dd.Office_Id,
           dd.Invoice_Office_Id,
           dd.Wc_Group_Id,
           dd.Due_Date,
           dd.Pay_Date,
           dd.Status,
           dd.Is_Gtn_Ran,
           dd.Is_Error,
           dd.Is_Finalized,
           dd.Is_Check_Reissue,
           dd.Is_Check_Numbers_Assigned,
           dd.Is_Checks_Printed,
           dd.Is_Dd_Created,
           dd.Is_Sent_To_Accounting,
           dd.Is_On_Hold,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Finalized_Date,
           dd.Updated_On,
           dd.Updated_By,
           dd.Bank_Id,
           dd.Bank_Dd_Id,
           dd.Is_Executive_Pay,
           dd.Is_Prior_Year_W2,
           dd.Is_Adjusted_Pre_Close_W2,
           dd.Is_ACH_Debit,
           dd.Is_ACH_Debit_Approved,
           dd.ACH_Debit_Approve_Date,
           dd.ACH_Debit_Approve_By,
           dd.Net_Amount,
           dd.Invoice_Amount,
           dd.Check_Count,
           dd.Sent_To_GL,
           dd.Hold_Release_On,
           dd.Posted_To_AR,
           dd.Posted_To_AP,
           dd.Posted_To_IPR,
           dd.ACH_Debit_Date,
           dd.Checks_Printed_On,
           dd.Dd_Effective_Date,
           dd.Is_Invoice_Locked_For_ACH_Debit,
           dd.Invoice_Locked_Date,
           dd.File_Reference_Id,
           dd.Fms_File_Uploaded_On,
           dd.Is_Ready_To_Push_Fms,
           dd.Batch_Entry_File_Reference_Id,
           dd.Invoice_Rpt_Name,
           dd.Cl_Batch_Entry_Rpt_Name,
           dd.Batch_Entry_Rpt_Name,
           dd.Process_Status,
           dd.Approval_Status,
           dd.Check_Print_Date,
           dd.Is_Auto_Mode,
           dd.Auto_Fields_Updated_On,
           dd.Auto_Fields_Updated_By,
           dd.Is_Ready_To_Print,
           dd.First_CBEA_Uploaded_On,
           dd.Client_Batch_Entry_File_Reference_Id,
           dd.First_Pre_Invoice_Uploaded_On,
           dd.Cost_Code_File_Reference_Id,
           dd.Pre_Invoice_File_Reference_Id,
           dd.Pre_Invoice_File_Version_Id,
           dd.Invoice_File_Version_Id,
           dd.Cl_Batch_Entry_File_Version_Id,
           dd.Cost_Code_File_Version_Id,
           dd.Std_Pls_Inv_Fl_Id,
           dd.Std_Pls_Cbea_Fl_Id,
           dd.Is_Auto_Invoice_Report_Sent,
           dd.FR_First_Followed_Up_On,
           dd.FR_Followed_Up_Count,
           dd.Printed_Checks_File_Reference_Id,
           dd.Printed_Checks_FMS_Uploaded_On,
           dd.Auto_Invoice_Report_Sent_On,
           dd.Is_Net_Calc_Error,
           dd.Is_Invoice_Total_Mismatch,
           dd.Is_Approved,
           dd.Approved_By,
           dd.Approved_on
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Group_Id = dd.Invoice_Group_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Office_Id, 0) != ISNULL(dd.Office_Id, 0)
              OR ISNULL(id.Invoice_Office_Id, 0) != ISNULL(dd.Invoice_Office_Id, 0)
              OR ISNULL(id.Wc_Group_Id, 0) != ISNULL(dd.Wc_Group_Id, 0)
              OR ISNULL(id.Due_Date, '') != ISNULL(dd.Due_Date, '')
              OR ISNULL(id.Pay_Date, '') != ISNULL(dd.Pay_Date, '')
              OR ISNULL(id.Status, '') != ISNULL(dd.Status, '')
              OR ISNULL(id.Is_Gtn_Ran, 0) != ISNULL(dd.Is_Gtn_Ran, 0)
              OR ISNULL(id.Is_Error, 0) != ISNULL(dd.Is_Error, 0)
              OR ISNULL(id.Is_Finalized, 0) != ISNULL(dd.Is_Finalized, 0)
              OR ISNULL(id.Is_Check_Reissue, 0) != ISNULL(dd.Is_Check_Reissue, 0)
              OR ISNULL(id.Is_Check_Numbers_Assigned, 0) != ISNULL(dd.Is_Check_Numbers_Assigned, 0)
              OR ISNULL(id.Is_Checks_Printed, 0) != ISNULL(dd.Is_Checks_Printed, 0)
              OR ISNULL(id.Is_Dd_Created, 0) != ISNULL(dd.Is_Dd_Created, 0)
              OR ISNULL(id.Is_Sent_To_Accounting, 0) != ISNULL(dd.Is_Sent_To_Accounting, 0)
              OR ISNULL(id.Is_On_Hold, 0) != ISNULL(dd.Is_On_Hold, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Finalized_Date, '') != ISNULL(dd.Finalized_Date, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Bank_Id, 0) != ISNULL(dd.Bank_Id, 0)
              OR ISNULL(id.Bank_Dd_Id, 0) != ISNULL(dd.Bank_Dd_Id, 0)
              OR ISNULL(id.Is_Executive_Pay, 0) != ISNULL(dd.Is_Executive_Pay, 0)
              OR ISNULL(id.Is_Prior_Year_W2, 0) != ISNULL(dd.Is_Prior_Year_W2, 0)
              OR ISNULL(id.Is_Adjusted_Pre_Close_W2, 0) != ISNULL(dd.Is_Adjusted_Pre_Close_W2, 0)
              OR ISNULL(id.Is_ACH_Debit, 0) != ISNULL(dd.Is_ACH_Debit, 0)
              OR ISNULL(id.Is_ACH_Debit_Approved, 0) != ISNULL(dd.Is_ACH_Debit_Approved, 0)
              OR ISNULL(id.ACH_Debit_Approve_Date, '') != ISNULL(dd.ACH_Debit_Approve_Date, '')
              OR ISNULL(id.ACH_Debit_Approve_By, 0) != ISNULL(dd.ACH_Debit_Approve_By, 0)
              OR ISNULL(id.Net_Amount, 0) != ISNULL(dd.Net_Amount, 0)
              OR ISNULL(id.Invoice_Amount, 0) != ISNULL(dd.Invoice_Amount, 0)
              OR ISNULL(id.Check_Count, 0) != ISNULL(dd.Check_Count, 0)
              OR ISNULL(id.Sent_To_GL, '') != ISNULL(dd.Sent_To_GL, '')
              OR ISNULL(id.Hold_Release_On, '') != ISNULL(dd.Hold_Release_On, '')
              OR ISNULL(id.Posted_To_AR, '') != ISNULL(dd.Posted_To_AR, '')
              OR ISNULL(id.Posted_To_AP, '') != ISNULL(dd.Posted_To_AP, '')
              OR ISNULL(id.Posted_To_IPR, '') != ISNULL(dd.Posted_To_IPR, '')
              OR ISNULL(id.ACH_Debit_Date, '') != ISNULL(dd.ACH_Debit_Date, '')
              OR ISNULL(id.Checks_Printed_On, '') != ISNULL(dd.Checks_Printed_On, '')
              OR ISNULL(id.Dd_Effective_Date, '') != ISNULL(dd.Dd_Effective_Date, '')
              OR ISNULL(id.Is_Invoice_Locked_For_ACH_Debit, 0) != ISNULL(dd.Is_Invoice_Locked_For_ACH_Debit, 0)
              OR ISNULL(id.Invoice_Locked_Date, '') != ISNULL(dd.Invoice_Locked_Date, '')
              OR ISNULL(id.File_Reference_Id, '') != ISNULL(dd.File_Reference_Id, '')
              OR ISNULL(id.Fms_File_Uploaded_On, '') != ISNULL(dd.Fms_File_Uploaded_On, '')
              OR ISNULL(id.Is_Ready_To_Push_Fms, 0) != ISNULL(dd.Is_Ready_To_Push_Fms, 0)
              OR ISNULL(id.Batch_Entry_File_Reference_Id, '') != ISNULL(dd.Batch_Entry_File_Reference_Id, '')
              OR ISNULL(id.Invoice_Rpt_Name, '') != ISNULL(dd.Invoice_Rpt_Name, '')
              OR ISNULL(id.Cl_Batch_Entry_Rpt_Name, '') != ISNULL(dd.Cl_Batch_Entry_Rpt_Name, '')
              OR ISNULL(id.Batch_Entry_Rpt_Name, '') != ISNULL(dd.Batch_Entry_Rpt_Name, '')
              OR ISNULL(id.Process_Status, 0) != ISNULL(dd.Process_Status, 0)
              OR ISNULL(id.Approval_Status, 0) != ISNULL(dd.Approval_Status, 0)
              OR ISNULL(id.Check_Print_Date, '') != ISNULL(dd.Check_Print_Date, '')
              OR ISNULL(id.Is_Auto_Mode, 0) != ISNULL(dd.Is_Auto_Mode, 0)
              OR ISNULL(id.Auto_Fields_Updated_On, '') != ISNULL(dd.Auto_Fields_Updated_On, '')
              OR ISNULL(id.Auto_Fields_Updated_By, 0) != ISNULL(dd.Auto_Fields_Updated_By, 0)
              OR ISNULL(id.Is_Ready_To_Print, 0) != ISNULL(dd.Is_Ready_To_Print, 0)
              OR ISNULL(id.First_CBEA_Uploaded_On, '') != ISNULL(dd.First_CBEA_Uploaded_On, '')
              OR ISNULL(id.Client_Batch_Entry_File_Reference_Id, '') != ISNULL(
                                                                                  dd.Client_Batch_Entry_File_Reference_Id,
                                                                                  ''
                                                                              )
              OR ISNULL(id.First_Pre_Invoice_Uploaded_On, '') != ISNULL(dd.First_Pre_Invoice_Uploaded_On, '')
              OR ISNULL(id.Cost_Code_File_Reference_Id, '') != ISNULL(dd.Cost_Code_File_Reference_Id, '')
              OR ISNULL(id.Pre_Invoice_File_Reference_Id, '') != ISNULL(dd.Pre_Invoice_File_Reference_Id, '')
              OR ISNULL(id.Pre_Invoice_File_Version_Id, '') != ISNULL(dd.Pre_Invoice_File_Version_Id, '')
              OR ISNULL(id.Invoice_File_Version_Id, '') != ISNULL(dd.Invoice_File_Version_Id, '')
              OR ISNULL(id.Cl_Batch_Entry_File_Version_Id, '') != ISNULL(dd.Cl_Batch_Entry_File_Version_Id, '')
              OR ISNULL(id.Cost_Code_File_Version_Id, '') != ISNULL(dd.Cost_Code_File_Version_Id, '')
              OR ISNULL(id.Std_Pls_Inv_Fl_Id, '') != ISNULL(dd.Std_Pls_Inv_Fl_Id, '')
              OR ISNULL(id.Std_Pls_Cbea_Fl_Id, '') != ISNULL(dd.Std_Pls_Cbea_Fl_Id, '')
              OR ISNULL(id.Is_Auto_Invoice_Report_Sent, 0) != ISNULL(dd.Is_Auto_Invoice_Report_Sent, 0)
              OR ISNULL(id.FR_First_Followed_Up_On, '') != ISNULL(dd.FR_First_Followed_Up_On, '')
              OR ISNULL(id.FR_Followed_Up_Count, 0) != ISNULL(dd.FR_Followed_Up_Count, 0)
              OR ISNULL(id.Printed_Checks_File_Reference_Id, '') != ISNULL(dd.Printed_Checks_File_Reference_Id, '')
              OR ISNULL(id.Printed_Checks_FMS_Uploaded_On, '') != ISNULL(dd.Printed_Checks_FMS_Uploaded_On, '')
              OR ISNULL(id.Auto_Invoice_Report_Sent_On, '') != ISNULL(dd.Auto_Invoice_Report_Sent_On, '')
              OR ISNULL(id.Is_Net_Calc_Error, 0) != ISNULL(dd.Is_Net_Calc_Error, 0)
              OR ISNULL(id.Is_Invoice_Total_Mismatch, 0) != ISNULL(dd.Is_Invoice_Total_Mismatch, 0)
              OR ISNULL(id.Is_Approved, 0) != ISNULL(dd.Is_Approved, 0)
              OR ISNULL(id.Approved_By, 0) != ISNULL(dd.Approved_By, 0)
              OR ISNULL(id.Approved_on, '') != ISNULL(dd.Approved_on, '')
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Client_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] (  Client_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Eor_Id , Invoice_Office_Id , Pay_Date )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Status_Check_Print_Date_Is_Auto_Mode ON [CapsPay].[Pr_Invoice_Group] ([Status],[Check_Print_Date],[Is_Auto_Mode]) INCLUDE ([Eor_Id],[Client_Id],[Project_Id],[Office_Id],[Pay_Date],[Is_Finalized],[Is_Checks_Printed],[Is_ACH_Debit],[Is_ACH_Debit_Approved],[Approval_Status],[Is_Ready_To_Print])  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Group] (  Is_Deleted ASC  , Pay_Date ASC  )   INCLUDE ( Is_Sent_To_Accounting , Status )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Client_Id_Is_Finalized_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Client_Id], [Is_Finalized], [Is_Deleted]) INCLUDE ([Eor_Id], [Is_Executive_Pay], [Pay_Date], [Project_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Client_Id_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Client_Id], [Is_Sent_To_Accounting], [Is_Deleted]) INCLUDE ([Invoice_Office_Id], [Pay_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Created_On] ON [CapsPay].[Pr_Invoice_Group] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Eor_Id_Is_Checks_Printed_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Eor_Id], [Is_Checks_Printed], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Is_Finalized], [Is_Sent_To_Accounting], [Office_Id], [Pay_Date], [Bank_Id], [Finalized_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Eor_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Eor_Id], [Is_Deleted]) INCLUDE ([Bank_Id], [Client_Id], [Finalized_Date], [Invoice_Group_Id], [Invoice_Office_Id], [Is_Checks_Printed], [Is_Finalized], [Is_Sent_To_Accounting], [Office_Id], [Pay_Date], [Project_Id], [Is_ACH_Debit]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Eor_Id_Is_Finalized_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Eor_Id], [Is_Finalized], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Pay_Date], [Client_Id], [Invoice_Office_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Eor_Id_Is_Finalized_Is_Sent_To_Accounting_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Group] ([Eor_Id], [Is_Finalized], [Is_Sent_To_Accounting], [Is_Deleted], [Pay_Date]) INCLUDE ([Invoice_Group_Id], [Client_Id], [Invoice_Office_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Checks_Printed] ON [CapsPay].[Pr_Invoice_Group] ([Is_Checks_Printed]) INCLUDE ([Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Deleted]) INCLUDE ([Status], [Is_Finalized], [Is_Check_Numbers_Assigned], [Is_Sent_To_Accounting], [Checks_Printed_On], [Approval_Status], [Check_Print_Date])
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Error_Is_Sent_To_Accounting_Is_Deleted_Project_Id] ON [CapsPay].[Pr_Invoice_Group] ([Is_Error], [Is_Sent_To_Accounting], [Is_Deleted], [Project_Id]) INCLUDE ([Pay_Date], [Status], [Update_Count], [Updated_By], [Updated_On], [Wc_Group_Id], [Is_Executive_Pay], [Is_Finalized], [Is_Gtn_Ran], [Is_On_Hold], [Is_Prior_Year_W2], [Office_Id], [Invoice_Office_Id], [Is_Adjusted_Pre_Close_W2], [Is_Check_Numbers_Assigned], [Is_Check_Reissue], [Is_Checks_Printed], [Is_Dd_Created], [Client_Id], [Created_On], [Due_Date], [Eor_Id], [Finalized_Date], [Invoice_Group_Id], [Bank_Dd_Id], [Bank_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Eor_Id_Status_Is_Deleted_Invoice_Group_Id] ON [CapsPay].[Pr_Invoice_Group] ([Eor_Id], [Status], [Is_Deleted], [Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Finalized_Is_Checks_Printed_Is_Sent_To_Accounting_Is_On_Hold_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Finalized], [Is_Checks_Printed], [Is_Sent_To_Accounting], [Is_On_Hold], [Is_Deleted]) INCLUDE ([Eor_Id], [Status], [Finalized_Date], [Updated_On], [Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_pr_invoice_group_is_finalized_is_deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Finalized], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Project_Id], [Finalized_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Finalized_Is_Deleted_Finalized_Date] ON [CapsPay].[Pr_Invoice_Group] ([Is_Finalized], [Is_Deleted], [Finalized_Date]) INCLUDE ([Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pr_Invoice_Group_Is_Finalized_Is_Deleted_Is_Sent_To_Accounting ON CapsPay.Pr_Invoice_Group (Is_Finalized , Is_Deleted , Is_Sent_To_Accounting )   INCLUDE ( Invoice_Group_Id , Invoice_Office_Id , Is_Auto_Mode , Is_Checks_Printed , Is_On_Hold , Is_Ready_To_Print , Office_Id , Pay_Date , Status , Updated_By) ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Finalized_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Finalized], [Is_Sent_To_Accounting], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Invoice_Office_Id], [Office_Id], [Pay_Date], [Status], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Pr_Invoice_Group_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Eor_Id], [Client_Id], [Invoice_Office_Id], [Pay_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Pay_Date_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Pay_Date], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Eor_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Pay_Date_Is_Sent_To_Accounting_Is_Deleted] ON [CapsPay].[Pr_Invoice_Group] ([Pay_Date], [Is_Sent_To_Accounting], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Eor_Id], [Bank_Id],[Status], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Status_Is_Sent_To_Accounting] ON [CapsPay].[Pr_Invoice_Group]  ([Status],[Is_Sent_To_Accounting],[Is_Deleted],[Is_ACH_Debit],[Is_Invoice_Locked_For_ACH_Debit]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Group_Is_Finalized_Is_Checks_Printed_Is_Deleted] on [CapsPay].[Pr_Invoice_Group] ([Is_Finalized], [Is_Checks_Printed], [Is_Deleted])  INCLUDE ([Finalized_Date]) with (sort_in_tempdb = on, online = off, drop_existing = off) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [nc_pr_invoice] ON [CapsPay].[Pr_Invoice_Group] ([Is_Sent_To_Accounting], [Is_Deleted], [Is_Ready_To_Push_Fms]) INCLUDE ([Status]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Bank_Dd_Id_Aa_Bank] FOREIGN KEY ([Bank_Dd_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Invoice_Office_Id_Ax_Office] FOREIGN KEY ([Invoice_Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Group_Wc_Group_Id_Cf_Wc_Group] FOREIGN KEY ([Wc_Group_Id]) REFERENCES [CapsPay].[Cf_Wc_Group] ([Wc_Group_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Group] WITH NOCHECK ADD CONSTRAINT FK_Pr_Invoice_Group_Updated_By FOREIGN KEY (Updated_By) REFERENCES CapsPay.Sys_Security_User(Security_User_Id)
GO

CREATE TRIGGER [CapsPay].[utrig_pr_invoice_group]
ON [CapsPay].[Pr_Invoice_Group]
AFTER UPDATE
AS
  BEGIN

INSERT INTO HIST.Pr_Invoice_Group
(
    Invoice_Group_Id,
    Eor_Id,
    Client_Id,
    Project_Id,
    Office_Id,
    Invoice_Office_Id,
    Wc_Group_Id,
    Due_Date,
    Pay_Date,
    Status,
    Is_Gtn_Ran,
    Is_Error,
    Is_Finalized,
    Is_Check_Reissue,
    Is_Check_Numbers_Assigned,
    Is_Checks_Printed,
    Is_Dd_Created,
    Is_Sent_To_Accounting,
    Is_On_Hold,
    Is_Deleted,
    Update_Count,
    Created_On,
    Finalized_Date,
    Updated_On,
    Updated_By,
    Bank_Id,
    Bank_Dd_Id,
    Is_Executive_Pay,
    Is_Prior_Year_W2,
    Is_Adjusted_Pre_Close_W2,
    Is_ACH_Debit,
    Is_ACH_Debit_Approved,
    ACH_Debit_Approve_Date,
    ACH_Debit_Approve_By,
    Net_Amount,
    Invoice_Amount,
    Check_Count,
    Sent_To_GL,
    Hold_Release_On,
    Posted_To_AR,
    Posted_To_AP,
    Posted_To_IPR,
    ACH_Debit_Date,
    Checks_Printed_On,
    Dd_Effective_Date,
    Is_Invoice_Locked_For_ACH_Debit,
    Invoice_Locked_Date,
    File_Reference_Id,
    Fms_File_Uploaded_On,
    Is_Ready_To_Push_Fms,
    Invoice_Rpt_Name,
    Cl_Batch_Entry_Rpt_Name,
    Batch_Entry_Rpt_Name,
    Batch_Entry_File_Reference_Id,
    Process_Status,
    First_CBEA_Uploaded_On,
    Client_Batch_Entry_File_Reference_Id,
    First_Pre_Invoice_Uploaded_On,
    Cost_Code_File_Reference_Id,
    Pre_Invoice_File_Reference_Id,
    Pre_Invoice_File_Version_Id,
    Invoice_File_Version_Id,
    Cl_Batch_Entry_File_Version_Id,
    Cost_Code_File_Version_Id,
    Approval_Status,
    Check_Print_Date,
    Is_Auto_Mode,
    Auto_Fields_Updated_On,
    Auto_Fields_Updated_By,
    Is_Ready_To_Print,
    Std_Pls_Inv_Fl_Id,
    Std_Pls_Cbea_Fl_Id,
    Is_Auto_Invoice_Report_Sent,
    FR_First_Followed_Up_On,
    FR_Followed_Up_Count,
    Printed_Checks_File_Reference_Id,
    Printed_Checks_FMS_Uploaded_On,
    Auto_Invoice_Report_Sent_On,
    Is_Net_Calc_Error,
    Is_Invoice_Total_Mismatch,
    Is_Approved,
    Approved_By,
    Approved_on
)
SELECT dd.Invoice_Group_Id,
    dd.Eor_Id,
    dd.Client_Id,
    dd.Project_Id,
    dd.Office_Id,
    dd.Invoice_Office_Id,
    dd.Wc_Group_Id,
    dd.Due_Date,
    dd.Pay_Date,
    dd.Status,
    dd.Is_Gtn_Ran,
    dd.Is_Error,
    dd.Is_Finalized,
    dd.Is_Check_Reissue,
    dd.Is_Check_Numbers_Assigned,
    dd.Is_Checks_Printed,
    dd.Is_Dd_Created,
    dd.Is_Sent_To_Accounting,
    dd.Is_On_Hold,
    dd.Is_Deleted,
    dd.Update_Count,
    dd.Created_On,
    dd.Finalized_Date,
    dd.Updated_On,
    dd.Updated_By,
    dd.Bank_Id,
    dd.Bank_Dd_Id,
    dd.Is_Executive_Pay,
    dd.Is_Prior_Year_W2,
    dd.Is_Adjusted_Pre_Close_W2,
    dd.Is_ACH_Debit,
    dd.Is_ACH_Debit_Approved,
    dd.ACH_Debit_Approve_Date,
    dd.ACH_Debit_Approve_By,
    dd.Net_Amount,
    dd.Invoice_Amount,
    dd.Check_Count,
    dd.Sent_To_GL,
    dd.Hold_Release_On,
    dd.Posted_To_AR,
    dd.Posted_To_AP,
    dd.Posted_To_IPR,
    dd.ACH_Debit_Date,
    dd.Checks_Printed_On,
    dd.Dd_Effective_Date,
    dd.Is_Invoice_Locked_For_ACH_Debit,
    dd.Invoice_Locked_Date,
    dd.File_Reference_Id,
    dd.Fms_File_Uploaded_On,
    dd.Is_Ready_To_Push_Fms,
    dd.Invoice_Rpt_Name,
    dd.Cl_Batch_Entry_Rpt_Name,
    dd.Batch_Entry_Rpt_Name,
    dd.Batch_Entry_File_Reference_Id,
    dd.Process_Status,
    dd.First_CBEA_Uploaded_On,
    dd.Client_Batch_Entry_File_Reference_Id,
    dd.First_Pre_Invoice_Uploaded_On,
    dd.Cost_Code_File_Reference_Id,
    dd.Pre_Invoice_File_Reference_Id,
    dd.Pre_Invoice_File_Version_Id,
    dd.Invoice_File_Version_Id,
    dd.Cl_Batch_Entry_File_Version_Id,
    dd.Cost_Code_File_Version_Id,
    dd.Approval_Status,
    dd.Check_Print_Date,
    dd.Is_Auto_Mode,
    dd.Auto_Fields_Updated_On,
    dd.Auto_Fields_Updated_By,
    dd.Is_Ready_To_Print,
    dd.Std_Pls_Inv_Fl_Id,
    dd.Std_Pls_Cbea_Fl_Id,
    dd.Is_Auto_Invoice_Report_Sent,
    dd.FR_First_Followed_Up_On,
    dd.FR_Followed_Up_Count,
    dd.Printed_Checks_File_Reference_Id,
    dd.Printed_Checks_FMS_Uploaded_On,
    dd.Auto_Invoice_Report_Sent_On,
    dd.Is_Net_Calc_Error,
    dd.Is_Invoice_Total_Mismatch,
    dd.Is_Approved,
    dd.Approved_By,
    dd.Approved_on
	FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Group_Id = dd.Invoice_Group_Id
    WHERE (ISNULL(dd.Invoice_Group_Id,0)					!=ISNULL(id.Invoice_Group_Id,0)
	OR ISNULL(id.Eor_Id,0)									!=ISNULL(dd.Eor_Id,0)
    OR ISNULL(id.Client_Id,0)								!=ISNULL(dd.Client_Id,0)
    OR ISNULL(id.Project_Id,0)								!=ISNULL(dd.Project_Id,0)
    OR ISNULL(id.Office_Id,0)								!=ISNULL(dd.Office_Id,0)
    OR ISNULL(id.Invoice_Office_Id,0)						!=ISNULL(dd.Invoice_Office_Id,0)
    OR ISNULL(id.Wc_Group_Id,0)								!=ISNULL(dd.Wc_Group_Id,0)
    OR ISNULL(id.Due_Date,'')								!=ISNULL(dd.Due_Date,'')
    OR ISNULL(id.Pay_Date,'')								!=ISNULL(dd.Pay_Date,'')
    OR ISNULL(id.Status,'')									!=ISNULL(dd.Status,0)
    OR ISNULL(id.Is_Gtn_Ran,0)								!=ISNULL(dd.Is_Gtn_Ran,0)
    OR ISNULL(id.Is_Error,0)								!=ISNULL(dd.Is_Error,0)
    OR ISNULL(id.Is_Finalized,0)							!=ISNULL(dd.Is_Finalized,0)
    OR ISNULL(id.Is_Check_Reissue,0)						!=ISNULL(dd.Is_Check_Reissue,0)
    OR ISNULL(id.Is_Check_Numbers_Assigned,0)				!=ISNULL(dd.Is_Check_Numbers_Assigned,0)
    OR ISNULL(id.Is_Checks_Printed,0)						!=ISNULL(dd.Is_Checks_Printed,0)
    OR ISNULL(id.Is_Dd_Created,0)							!=ISNULL(dd.Is_Dd_Created,0)
    OR ISNULL(id.Is_Sent_To_Accounting,0)					!=ISNULL(dd.Is_Sent_To_Accounting,0)
    OR ISNULL(id.Is_On_Hold,0)								!=ISNULL(dd.Is_On_Hold,0)
    OR ISNULL(id.Is_Deleted,0)								!=ISNULL(dd.Is_Deleted,0)
    OR ISNULL(id.Update_Count,0)							!=ISNULL(dd.Update_Count,0)
    OR ISNULL(id.Created_On,'')								!=ISNULL(dd.Created_On,'')
    OR ISNULL(id.Finalized_Date,'')							!=ISNULL(dd.Finalized_Date,'')
    OR ISNULL(id.Updated_On,'')								!=ISNULL(dd.Updated_On,'')
    OR ISNULL(id.Updated_By,0)								!=ISNULL(dd.Updated_By,0)
    OR ISNULL(id.Bank_Id,0)									!=ISNULL(dd.Bank_Id,0)
    OR ISNULL(id.Bank_Dd_Id,0)								!=ISNULL(dd.Bank_Dd_Id,0)
    OR ISNULL(id.Is_Executive_Pay,0)						!=ISNULL(dd.Is_Executive_Pay,0)
    OR ISNULL(id.Is_Prior_Year_W2,0)						!=ISNULL(dd.Is_Prior_Year_W2,0)
    OR ISNULL(id.Is_Adjusted_Pre_Close_W2,0)				!=ISNULL(dd.Is_Adjusted_Pre_Close_W2,0)
    OR ISNULL(id.Is_ACH_Debit,0)							!=ISNULL(dd.Is_ACH_Debit,0)
    OR ISNULL(id.Is_ACH_Debit_Approved,0)					!=ISNULL(dd.Is_ACH_Debit_Approved,0)
    OR ISNULL(id.ACH_Debit_Approve_Date,'')					!=ISNULL(dd.ACH_Debit_Approve_Date,'')
    OR ISNULL(id.ACH_Debit_Approve_By,0)					!=ISNULL(dd.ACH_Debit_Approve_By,0)
    OR ISNULL(id.Net_Amount,0)								!=ISNULL(dd.Net_Amount,0)
    OR ISNULL(id.Invoice_Amount,0)							!=ISNULL(dd.Invoice_Amount,0)
    OR ISNULL(id.Check_Count,0)								!=ISNULL(dd.Check_Count,0)
    OR ISNULL(id.Sent_To_GL,'')								!=ISNULL(dd.Sent_To_GL,'')
    OR ISNULL(id.Hold_Release_On,'')						!=ISNULL(dd.Hold_Release_On,'')
    OR ISNULL(id.Posted_To_AR,'')							!=ISNULL(dd.Posted_To_AR,'')
    OR ISNULL(id.Posted_To_AP,'')							!=ISNULL(dd.Posted_To_AP,'')
    OR ISNULL(id.Posted_To_IPR,'')							!=ISNULL(dd.Posted_To_IPR,'')
    OR ISNULL(id.ACH_Debit_Date,'')							!=ISNULL(dd.ACH_Debit_Date,'')
    OR ISNULL(id.Checks_Printed_On,'')						!=ISNULL(dd.Checks_Printed_On,'')
    OR ISNULL(id.Dd_Effective_Date,'')						!=ISNULL(dd.Dd_Effective_Date,'')
    OR ISNULL(id.Is_Invoice_Locked_For_ACH_Debit,0)			!=ISNULL(dd.Is_Invoice_Locked_For_ACH_Debit,0)
    OR ISNULL(id.Invoice_Locked_Date,'')					!=ISNULL(dd.Invoice_Locked_Date,'')
    OR ISNULL(id.File_Reference_Id,'')						!=ISNULL(dd.File_Reference_Id,'')
    OR ISNULL(id.Fms_File_Uploaded_On,'')					!=ISNULL(dd.Fms_File_Uploaded_On,'')
    OR ISNULL(id.Is_Ready_To_Push_Fms,0)					!=ISNULL(dd.Is_Ready_To_Push_Fms,0)
    OR ISNULL(id.Invoice_Rpt_Name,'')						!=ISNULL(dd.Invoice_Rpt_Name,'')
    OR ISNULL(id.Cl_Batch_Entry_Rpt_Name,'')				!=ISNULL(dd.Cl_Batch_Entry_Rpt_Name,'')
    OR ISNULL(id.Batch_Entry_Rpt_Name,'')					!=ISNULL(dd.Batch_Entry_Rpt_Name,'')
    OR ISNULL(id.Batch_Entry_File_Reference_Id,'')			!=ISNULL(dd.Batch_Entry_File_Reference_Id,'')
    OR ISNULL(id.Process_Status,0)							!=ISNULL(dd.Process_Status,0)
    OR ISNULL(id.First_CBEA_Uploaded_On,'')					!=ISNULL(dd.First_CBEA_Uploaded_On,'')
    OR ISNULL(id.Client_Batch_Entry_File_Reference_Id,'')	!=ISNULL(dd.Client_Batch_Entry_File_Reference_Id,'')
    OR ISNULL(id.First_Pre_Invoice_Uploaded_On,'')			!=ISNULL(dd.First_Pre_Invoice_Uploaded_On,'')
    OR ISNULL(id.Cost_Code_File_Reference_Id,'')			!=ISNULL(dd.Cost_Code_File_Reference_Id,'')
    OR ISNULL(id.Pre_Invoice_File_Reference_Id,'')			!=ISNULL(dd.Pre_Invoice_File_Reference_Id,'')
    OR ISNULL(id.Pre_Invoice_File_Version_Id,'')			!=ISNULL(dd.Pre_Invoice_File_Version_Id,'')
    OR ISNULL(id.Invoice_File_Version_Id,'')				!=ISNULL(dd.Invoice_File_Version_Id,'')
    OR ISNULL(id.Cl_Batch_Entry_File_Version_Id,'')			!=ISNULL(dd.Cl_Batch_Entry_File_Version_Id,'')
    OR ISNULL(id.Cost_Code_File_Version_Id,'')				!=ISNULL(dd.Cost_Code_File_Version_Id,'')
    OR ISNULL(id.Approval_Status,0)							!=ISNULL(dd.Approval_Status,0)
    OR ISNULL(id.Check_Print_Date,'')						!=ISNULL(dd.Check_Print_Date,'')
    OR ISNULL(id.Is_Auto_Mode,0)							!=ISNULL(dd.Is_Auto_Mode,0)
    OR ISNULL(id.Auto_Fields_Updated_On,'')					!=ISNULL(dd.Auto_Fields_Updated_On,'')
    OR ISNULL(id.Auto_Fields_Updated_By,'')					!=ISNULL(dd.Auto_Fields_Updated_By,'')
    OR ISNULL(id.Is_Ready_To_Print,0)						!=ISNULL(dd.Is_Ready_To_Print,0)
    OR ISNULL(id.Std_Pls_Inv_Fl_Id,'')						!=ISNULL(dd.Std_Pls_Inv_Fl_Id,'')
    OR ISNULL(id.Std_Pls_Cbea_Fl_Id,'')						!=ISNULL(dd.Std_Pls_Cbea_Fl_Id,'')
    OR ISNULL(id.Is_Auto_Invoice_Report_Sent,'')			!=ISNULL(dd.Is_Auto_Invoice_Report_Sent,'')
    OR ISNULL(id.FR_First_Followed_Up_On,'')				!=ISNULL(dd.FR_First_Followed_Up_On,'')
    OR ISNULL(id.FR_Followed_Up_Count,0)					!=ISNULL(dd.FR_Followed_Up_Count,0)
    OR ISNULL(id.Printed_Checks_File_Reference_Id,'')		!=ISNULL(dd.Printed_Checks_File_Reference_Id,'')
    OR ISNULL(id.Printed_Checks_FMS_Uploaded_On,'')			!=ISNULL(dd.Printed_Checks_FMS_Uploaded_On,'')
    OR ISNULL(id.Auto_Invoice_Report_Sent_On,'')			!=ISNULL(dd.Auto_Invoice_Report_Sent_On,'')
    OR ISNULL(id.Is_Net_Calc_Error,0)						!=ISNULL(dd.Is_Net_Calc_Error,0)
    OR ISNULL(id.Is_Invoice_Total_Mismatch,0)				!=ISNULL(dd.Is_Invoice_Total_Mismatch,0)
    OR ISNULL(id.Is_Approved,0)								!=ISNULL(dd.Is_Approved,0)
    OR ISNULL(id.Approved_By,0)								!=ISNULL(dd.Approved_By,0)
    OR ISNULL(id.Approved_on,'')							!=ISNULL(dd.Approved_on,''))

END;