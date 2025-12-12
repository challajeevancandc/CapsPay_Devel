CREATE TABLE [CapsPay].[Pa_Batch]
(
[Batch_Id] [bigint] NOT NULL IDENTITY(250990, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Office_Id] [tinyint] NULL,
[Invoice_Office_Id] [tinyint] NULL,
[Location_Id] [smallint] NULL,
[Project_Location_Id] [int] NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Invoice_Id] [bigint] NULL,
[Signatory_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Signatory_Account] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Batch_Type] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Batch_Description] [VARCHAR] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Batch_Status] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pre_Consol_Status] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Date] [DATE] NULL,
[Due_Date] [DATE] NULL,
[Work_Start_Date] [DATE] NULL,
[Is_Use_French_Hours] [BIT] NULL,
[Is_Allow_Walking_Meals] [BIT] NULL,
[Is_Waive_Mp] [BIT] NULL,
[Is_Ignore_Premium_Ot] [BIT] NULL,
[Is_Allow_Premium_Ot] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Is_Allow_Premium_Ot] DEFAULT ((0)),
[Is_Travel_At_Ot_Prem_Rate] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Is_Travel_At_Ot_Prem_Rate] DEFAULT ((0)),
[Is_Ignore_Producers_Week] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Is_Ignore_Producers_Week] DEFAULT ((0)),
[Am_Transaction_Num] [VARCHAR] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[French_Hours_Day_1] [DATE] NULL,
[French_Hours_Day_2] [DATE] NULL,
[French_Hours_Day_3] [DATE] NULL,
[French_Hours_Day_4] [DATE] NULL,
[French_Hours_Day_5] [DATE] NULL,
[French_Hours_Day_6] [DATE] NULL,
[French_Hours_Day_7] [DATE] NULL,
[Is_Suppress_Reg_Pay] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Suppress_Reg_Pay] DEFAULT ((0)),
[Default_Work_Zone] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_On_Prod] [BIT] NULL,
[Process_Status] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Memo] [VARCHAR] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Pay_Period_Override] [VARCHAR] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Internal_Use] [BIT] NULL,
[Is_Rxd_From_Client] [BIT] NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL,
[Updated_On] [DATETIME] NULL,
[Created_On] [DATETIME] NULL,
[Updated_By] [INT] NULL,
[Is_Etc_Batch] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Is_Etc_Batch] DEFAULT ((0)),
[Is_Reviewed] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Is_Reviewed] DEFAULT ((0)),
[Is_Cfwt_Exempt] [BIT] NULL CONSTRAINT [DF_Pa_Batch_Is_Cfwt_Exempt] DEFAULT ((0)),
[Project_Special_Rule_Id] [SMALLINT] NULL,
[Source] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Arrival_Date_Time] [DATETIME] NULL CONSTRAINT [DF_Pa_Batch_Arrival_Date_Time] DEFAULT (NULL),
[Submitted_Date_Time] [DATETIME] NULL CONSTRAINT [DF_Pa_Batch_Submitted_Date_Time] DEFAULT (NULL),
[Created_By] [INT] NULL CONSTRAINT [DF_Pa_Batch_Created_By] DEFAULT (NULL),
[First_PreInvoiced_Date_Time] [DATETIME] NULL,
[Payroll_Soruce_Id] [TINYINT] NULL,
[Is_Do_Not_Display_Checks] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Do_Not_Display_Checks] DEFAULT ((0)),
ECAD DATE NULL,
[Is_Master_Filed] [BIT] NULL,
[Master_Filed_Updated_By] [INT] NULL,
[Is_Checked_Keyed] [BIT] NULL,
[Checked_Keyed_Updated_By] [INT] NULL,
[Is_Audit_Sent] [BIT] NULL,
[Audit_Sent] [DATE] NULL,
[Is_Followed_Up] [BIT] NULL,
[Followed_Up] [DATE] NULL,
[Notes] [VARCHAR] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_QC_QA] [BIT] NULL,
[QC_QA_Updated_By] [INT] NULL,
[QC_QA_Updated_On] [DATETIME] NULL,
[Master_Filed_Updated_On] [DATETIME] NULL,
[Checked_Keyed_Updated_On] [DATETIME] NULL,
[Audit_Sent_Updated_On] [DATETIME] NULL,
[Followed_Up_Updated_On] [DATETIME] NULL,
[Notes_Updated_On] [DATETIME] NULL,
[Is_Live_Checks_Only] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Live_Checks_Only] DEFAULT ((0)),
[Is_Client_Approved] [BIT] NULL,
[Client_Approved_On] [DATE] NULL,
[Client_Approved_Updated_On] [DATETIME] NULL,
[Runner] [VARCHAR] (5) NULL,
[WC_Type] [VARCHAR] (100) NULL,
[Duplicate_Check] [VARCHAR] (10) NULL,
[Is_Questions_Sent] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Questions_Sent] DEFAULT ((0)),
[Invoice_Sent] [DATETIME] NULL,
[Cover_Sheet_Notes] [VARCHAR] (1000) NULL,
[Is_Checks_Return_To_Coordinator] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Checks_Return_To_Coordinator] DEFAULT ((0)),
[Is_Check_Copies] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Check_Copies] DEFAULT ((0)),
[Is_Invoice_Only] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Invoice_Only] DEFAULT ((0)),
[Cover_Sheet_Contract_Type] [VARCHAR] (10) NULL,
[Is_Mail_Checks] [BIT] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Mail_Checks] DEFAULT ((0)),
[Batch_Cover_Sheet_Updated_By] [INT] NULL,
[Is_Mail_Checks_Except_For_These_Names] [BIT] NULL,
[Arrival_Time] [VARCHAR] (10) NULL,
[Audit_Sent_Time] [VARCHAR] (10) NULL,
[Payroll_Input_Id] BIGINT NULL,
[Report_Group_Id] [smallint] NULL,
[Work_End_Date] [DATE] NULL,
[Is_Exclude_Weekends] BIT  NULL CONSTRAINT [DF_Pa_Batch_Is_Exclude _Weekends] DEFAULT ((0)),
[Is_Combine_To_One_Line]BIT NULL CONSTRAINT [DF_Pa_Batch_Is_Combine_To_One_Line] DEFAULT ((0)),
[Is_Pay_Sheet_Per_Timecard] [BIT] NULL,
[Arrival_Method_Id] [TINYINT] NULL,
[Check_Print_Date] [DATE] NULL,
[Direct_Deposit_Date] [DATE] NULL,
[Tax_Frequency] [VARCHAR] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Requested_CheckPrint_Date] [DATE] NULL,
[Is_Standard_Time] [bit] NULL,
[Estimated_Gross] [decimal] (20, 2) NULL CONSTRAINT [DF_Pa_Batch_Estimated_Gross] DEFAULT ((0.00)),
[Expected_Timecard_Count]INT NULL CONSTRAINT [DF_Pa_Batch_Expected_Timecard_Count] DEFAULT ((0)),
[Is_111_Line_Producer_OT_Approved] [bit] NULL,
[Is_111_MP_Approved] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch] ADD CONSTRAINT [PK_Pa_Batch] PRIMARY KEY CLUSTERED  ([Batch_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE TRIGGER [CapsPay].[utrig_work_list_history]
ON [CapsPay].[Pa_Batch]
AFTER UPDATE
AS
  BEGIN
  SET NOCOUNT ON
      INSERT INTO CapsPay.Work_List_History
                  (batch_Id,
                   Is_Master_Filed,
				   Master_Filed_Updated_By,
				   Master_Filed_Updated_On,
				   Is_Checked_Keyed,
				   Checked_Keyed_Updated_By,
				   Checked_Keyed_Updated_On,
				   Is_Audit_Sent,
				   Audit_Sent,
				   Audit_Sent_Updated_On,
				   Is_Followed_Up,
				   Followed_Up,
				   Followed_Up_Updated_On,
				   Notes,
				   Notes_Updated_On,
				   Is_QC_QA,
				   QC_QA_Updated_By,
				   QC_QA_Updated_On,
				   Is_Deleted,
				   Created_On,
				   Created_By,
				   Updated_On, 
				   Updated_By,
				   Is_Client_Approved,
				   Client_Approved_On,
				   Client_Approved_Updated_On,
				   Audit_Sent_Time)
      SELECT     dd.Batch_Id,
				 dd.Is_Master_Filed,
				 dd.Master_Filed_Updated_By,
				 dd.Master_Filed_Updated_On,
				 dd.Is_Checked_Keyed,
				 dd.Checked_Keyed_Updated_By,
				 dd.Checked_Keyed_Updated_On,
				 dd.Is_Audit_Sent,
				 dd.Audit_Sent,
				 dd.Audit_Sent_Updated_On,
				 dd.Is_Followed_Up,
				 dd.Followed_Up,
				 dd.Followed_Up_Updated_On,
				 dd.Notes,
				 dd.Notes_Updated_On,
				 dd.Is_QC_QA,
				 dd.QC_QA_Updated_By,
				 dd.QC_QA_Updated_On,
				 dd.Is_Deleted,
				 dd.Created_On,
				 dd.Created_By,
				 dd.Updated_On, 
				 dd.Updated_By,
				 dd.Is_Client_Approved,
				 dd.Client_Approved_On,
				 dd.Client_Approved_Updated_On,
				 dd.Audit_Sent_Time
      FROM       Inserted id
      INNER JOIN Deleted dd ON id.Batch_Id = dd.Batch_Id
	  WHERE (
              ISNULL(dd.Is_Master_Filed, 0) != ISNULL(id.Is_Master_Filed, 0)
              OR ISNULL(dd.Master_Filed_Updated_By, 0) != ISNULL(id.Master_Filed_Updated_By, 0)
              OR ISNULL(dd.Master_Filed_Updated_On, '') != ISNULL(id.Master_Filed_Updated_On, '')
              OR ISNULL(dd.Is_Checked_Keyed, 0) != ISNULL(id.Is_Checked_Keyed, 0)
              OR ISNULL(dd.Checked_Keyed_Updated_By, 0) != ISNULL(id.Checked_Keyed_Updated_By, 0)
              OR ISNULL(dd.Checked_Keyed_Updated_On, '') != ISNULL(id.Checked_Keyed_Updated_On, '')
              OR ISNULL(dd.Is_Audit_Sent, 0) != ISNULL(id.Is_Audit_Sent, 0)
              OR ISNULL(dd.Audit_Sent, '') != ISNULL(id.Audit_Sent, '')
              OR ISNULL(dd.Audit_Sent_Updated_On, '') != ISNULL(id.Audit_Sent_Updated_On, '')
              OR ISNULL(dd.Is_Followed_Up, 0) != ISNULL(id.Is_Followed_Up, 0)
              OR ISNULL(dd.Followed_Up, '') != ISNULL(id.Followed_Up, '')
              OR ISNULL(dd.Followed_Up_Updated_On, '') != ISNULL(id.Followed_Up_Updated_On, '')
              OR ISNULL(dd.Notes, '') != ISNULL(id.Notes, '')
              OR ISNULL(dd.Notes_Updated_On, '') != ISNULL(id.Notes_Updated_On, '')
              OR ISNULL(dd.Is_QC_QA, 0) != ISNULL(id.Is_QC_QA, 0)
              OR ISNULL(dd.QC_QA_Updated_By, 0) != ISNULL(id.QC_QA_Updated_By, 0)
              OR ISNULL(dd.QC_QA_Updated_On, '') != ISNULL(id.QC_QA_Updated_On, '')
              OR ISNULL(dd.Is_Client_Approved, 0) != ISNULL(id.Is_Client_Approved, 0)
              OR ISNULL(dd.Client_Approved_On, '') != ISNULL(id.Client_Approved_On, '')
              OR ISNULL(dd.Client_Approved_Updated_On, '') != ISNULL(id.Client_Approved_Updated_On, '')
              OR ISNULL(dd.Audit_Sent_Time, '') != ISNULL(id.Audit_Sent_Time, '')
          );
		   INSERT INTO HIST.Pa_Batch
    (
        Batch_Id,
        Project_Id,
        Office_Id,
        Invoice_Office_Id,
        Location_Id,
        Project_Location_Id,
        Client_Prod_Job_Num_Id,
        Invoice_Id,
        Signatory_Number,
        Signatory_Account,
        Batch_Type,
        Batch_Description,
        Batch_Status,
        Pre_Consol_Status,
        Pay_Date,
        Due_Date,
        Work_Start_Date,
        Is_Use_French_Hours,
        Is_Allow_Walking_Meals,
        Is_Waive_Mp,
        Is_Ignore_Premium_Ot,
        Is_Allow_Premium_Ot,
        Is_Travel_At_Ot_Prem_Rate,
        Is_Ignore_Producers_Week,
        Am_Transaction_Num,
        French_Hours_Day_1,
        French_Hours_Day_2,
        French_Hours_Day_3,
        French_Hours_Day_4,
        French_Hours_Day_5,
        French_Hours_Day_6,
        French_Hours_Day_7,
        Is_Suppress_Reg_Pay,
        Default_Work_Zone,
        Is_Default_On_Prod,
        Process_Status,
        Check_Memo,
        Check_Pay_Period_Override,
        Is_Internal_Use,
        Is_Rxd_From_Client,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Created_On,
        Updated_By,
        Is_Etc_Batch,
        Is_Reviewed,
        Is_Cfwt_Exempt,
        Project_Special_Rule_Id,
        Source,
        Arrival_Date_Time,
        Submitted_Date_Time,
        Created_By,
        First_PreInvoiced_Date_Time,
        Payroll_Soruce_Id,
        Is_Do_Not_Display_Checks,
        ECAD,
        Is_Master_Filed,
        Master_Filed_Updated_By,
        Is_Checked_Keyed,
        Checked_Keyed_Updated_By,
        Is_Audit_Sent,
        Audit_Sent,
        Is_Followed_Up,
        Followed_Up,
        Notes,
        Is_QC_QA,
        QC_QA_Updated_By,
        QC_QA_Updated_On,
        Master_Filed_Updated_On,
        Checked_Keyed_Updated_On,
        Audit_Sent_Updated_On,
        Followed_Up_Updated_On,
        Notes_Updated_On,
        Is_Live_Checks_Only,
        Is_Client_Approved,
        Client_Approved_On,
        Client_Approved_Updated_On,
        Runner,
        WC_Type,
        Duplicate_Check,
        Is_Questions_Sent,
        Invoice_Sent,
        Cover_Sheet_Notes,
        Is_Checks_Return_To_Coordinator,
        Is_Check_Copies,
        Is_Invoice_Only,
        Cover_Sheet_Contract_Type,
        Is_Mail_Checks,
        Batch_Cover_Sheet_Updated_By,
        Is_Mail_Checks_Except_For_These_Names,
        Arrival_Time,
        Audit_Sent_Time,
        Payroll_Input_Id,
		Report_Group_Id,
		Work_End_Date,
        Is_Exclude_Weekends,
        Is_Combine_To_One_Line,
		Is_Pay_Sheet_Per_Timecard,
        Arrival_Method_Id,
        Check_Print_Date,
		Direct_Deposit_Date,
		Tax_Frequency,
		Client_Requested_CheckPrint_Date,
		Is_Standard_Time,
		Estimated_Gross,
		Expected_Timecard_Count,
		Is_111_Line_Producer_OT_Approved,
		Is_111_MP_Approved
    )
    SELECT dd.Batch_Id,
           dd.Project_Id,
           dd.Office_Id,
           dd.Invoice_Office_Id,
           dd.Location_Id,
           dd.Project_Location_Id,
           dd.Client_Prod_Job_Num_Id,
           dd.Invoice_Id,
           dd.Signatory_Number,
           dd.Signatory_Account,
           dd.Batch_Type,
           dd.Batch_Description,
           dd.Batch_Status,
           dd.Pre_Consol_Status,
           dd.Pay_Date,
           dd.Due_Date,
           dd.Work_Start_Date,
           dd.Is_Use_French_Hours,
           dd.Is_Allow_Walking_Meals,
           dd.Is_Waive_Mp,
           dd.Is_Ignore_Premium_Ot,
           dd.Is_Allow_Premium_Ot,
           dd.Is_Travel_At_Ot_Prem_Rate,
           dd.Is_Ignore_Producers_Week,
           dd.Am_Transaction_Num,
           dd.French_Hours_Day_1,
           dd.French_Hours_Day_2,
           dd.French_Hours_Day_3,
           dd.French_Hours_Day_4,
           dd.French_Hours_Day_5,
           dd.French_Hours_Day_6,
           dd.French_Hours_Day_7,
           dd.Is_Suppress_Reg_Pay,
           dd.Default_Work_Zone,
           dd.Is_Default_On_Prod,
           dd.Process_Status,
           dd.Check_Memo,
           dd.Check_Pay_Period_Override,
           dd.Is_Internal_Use,
           dd.Is_Rxd_From_Client,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Created_On,
           dd.Updated_By,
           dd.Is_Etc_Batch,
           dd.Is_Reviewed,
           dd.Is_Cfwt_Exempt,
           dd.Project_Special_Rule_Id,
           dd.Source,
           dd.Arrival_Date_Time,
           dd.Submitted_Date_Time,
           dd.Created_By,
           dd.First_PreInvoiced_Date_Time,
           dd.Payroll_Soruce_Id,
           dd.Is_Do_Not_Display_Checks,
           dd.ECAD,
           dd.Is_Master_Filed,
           dd.Master_Filed_Updated_By,
           dd.Is_Checked_Keyed,
           dd.Checked_Keyed_Updated_By,
           dd.Is_Audit_Sent,
           dd.Audit_Sent,
           dd.Is_Followed_Up,
           dd.Followed_Up,
           dd.Notes,
           dd.Is_QC_QA,
           dd.QC_QA_Updated_By,
           dd.QC_QA_Updated_On,
           dd.Master_Filed_Updated_On,
           dd.Checked_Keyed_Updated_On,
           dd.Audit_Sent_Updated_On,
           dd.Followed_Up_Updated_On,
           dd.Notes_Updated_On,
           dd.Is_Live_Checks_Only,
           dd.Is_Client_Approved,
           dd.Client_Approved_On,
           dd.Client_Approved_Updated_On,
           dd.Runner,
           dd.WC_Type,
           dd.Duplicate_Check,
           dd.Is_Questions_Sent,
           dd.Invoice_Sent,
           dd.Cover_Sheet_Notes,
           dd.Is_Checks_Return_To_Coordinator,
           dd.Is_Check_Copies,
           dd.Is_Invoice_Only,
           dd.Cover_Sheet_Contract_Type,
           dd.Is_Mail_Checks,
           dd.Batch_Cover_Sheet_Updated_By,
           dd.Is_Mail_Checks_Except_For_These_Names,
           dd.Arrival_Time,
           dd.Audit_Sent_Time,
           dd.Payroll_Input_Id,
		   dd.Report_Group_Id,
		   dd.Work_End_Date,
           dd.Is_Exclude_Weekends,
           dd.Is_Combine_To_One_Line,
		   dd.Is_Pay_Sheet_Per_Timecard,
           dd.Arrival_Method_Id,
           dd.Check_Print_Date,
		   dd.Direct_Deposit_Date,
		   dd.Tax_Frequency,
		   dd.Client_Requested_CheckPrint_Date,
		   dd.Is_Standard_Time,
		   dd.Estimated_Gross,
		   dd.Expected_Timecard_Count,
		   dd.Is_111_Line_Producer_OT_Approved,
		   dd.Is_111_MP_Approved
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Batch_Id = dd.Batch_Id
    WHERE (
              ISNULL(dd.Project_Id, 0) != ISNULL(id.Project_Id, 0)
              OR ISNULL(dd.Office_Id, 0) != ISNULL(id.Office_Id, 0)
              OR ISNULL(dd.Invoice_Office_Id, 0) != ISNULL(id.Invoice_Office_Id, 0)
              OR ISNULL(dd.Location_Id, 0) != ISNULL(id.Location_Id, 0)
              OR ISNULL(dd.Project_Location_Id, 0) != ISNULL(id.Project_Location_Id, 0)
              OR ISNULL(dd.Client_Prod_Job_Num_Id, 0) != ISNULL(id.Client_Prod_Job_Num_Id, 0)
              OR ISNULL(dd.Invoice_Id, 0) != ISNULL(id.Invoice_Id, 0)
              OR ISNULL(dd.Signatory_Number, '') != ISNULL(id.Signatory_Number, '')
              OR ISNULL(dd.Signatory_Account, '') != ISNULL(id.Signatory_Account, '')
              OR ISNULL(dd.Batch_Type, '') != ISNULL(id.Batch_Type, '')
              OR ISNULL(dd.Batch_Description, '') != ISNULL(id.Batch_Description, '')
              OR ISNULL(dd.Batch_Status, '') != ISNULL(id.Batch_Status, '')
              OR ISNULL(dd.Pre_Consol_Status, '') != ISNULL(id.Pre_Consol_Status, '')
              OR ISNULL(dd.Pay_Date, '') != ISNULL(id.Pay_Date, '')
              OR ISNULL(dd.Due_Date, '') != ISNULL(id.Due_Date, '')
              OR ISNULL(dd.Work_Start_Date, '') != ISNULL(id.Work_Start_Date, '')
              OR ISNULL(dd.Is_Use_French_Hours, 0) != ISNULL(id.Is_Use_French_Hours, 0)
              OR ISNULL(dd.Is_Allow_Walking_Meals, 0) != ISNULL(id.Is_Allow_Walking_Meals, 0)
              OR ISNULL(dd.Is_Waive_Mp, 0) != ISNULL(id.Is_Waive_Mp, 0)
              OR ISNULL(dd.Is_Ignore_Premium_Ot, 0) != ISNULL(id.Is_Ignore_Premium_Ot, 0)
              OR ISNULL(dd.Is_Allow_Premium_Ot, 0) != ISNULL(id.Is_Allow_Premium_Ot, 0)
			  
              OR ISNULL(dd.Is_Travel_At_Ot_Prem_Rate, 0) != ISNULL(id.Is_Travel_At_Ot_Prem_Rate, 0)
              OR ISNULL(dd.Is_Ignore_Producers_Week, 0) != ISNULL(id.Is_Ignore_Producers_Week, 0)
              OR ISNULL(dd.Am_Transaction_Num, '') != ISNULL(id.Am_Transaction_Num, '')
              OR ISNULL(dd.French_Hours_Day_1, '') != ISNULL(id.French_Hours_Day_1, '')
              OR ISNULL(dd.French_Hours_Day_2, '') != ISNULL(id.French_Hours_Day_2, '')
              OR ISNULL(dd.French_Hours_Day_3, '') != ISNULL(id.French_Hours_Day_3, '')
              OR ISNULL(dd.French_Hours_Day_4, '') != ISNULL(id.French_Hours_Day_4, '')
              OR ISNULL(dd.French_Hours_Day_5, '') != ISNULL(id.French_Hours_Day_5, '')
              OR ISNULL(dd.French_Hours_Day_6, '') != ISNULL(id.French_Hours_Day_6, '')
              OR ISNULL(dd.French_Hours_Day_7, '') != ISNULL(id.French_Hours_Day_7, '')
              OR ISNULL(dd.Is_Suppress_Reg_Pay, 0) != ISNULL(id.Is_Suppress_Reg_Pay, 0)
              OR ISNULL(dd.Default_Work_Zone, '') != ISNULL(id.Default_Work_Zone, '')
              OR ISNULL(dd.Is_Default_On_Prod, 0) != ISNULL(id.Is_Default_On_Prod, 0)
              OR ISNULL(dd.Process_Status, '') != ISNULL(id.Process_Status, '')
              OR ISNULL(dd.Check_Memo, '') != ISNULL(id.Check_Memo, '')
              OR ISNULL(dd.Check_Pay_Period_Override, '') != ISNULL(id.Check_Pay_Period_Override, '')
              OR ISNULL(dd.Is_Internal_Use, 0) != ISNULL(id.Is_Internal_Use, 0)
              OR ISNULL(dd.Is_Rxd_From_Client, 0) != ISNULL(id.Is_Rxd_From_Client, 0)
              OR ISNULL(dd.Is_Deleted, 0) != ISNULL(id.Is_Deleted, 0)
              OR ISNULL(dd.Update_Count, 0) != ISNULL(id.Update_Count, 0)
              OR ISNULL(dd.Updated_On, '') != ISNULL(id.Updated_On, '')
              OR ISNULL(dd.Created_On, '') != ISNULL(id.Created_On, '')
              OR ISNULL(dd.Updated_By, 0) != ISNULL(id.Updated_By, 0)
              OR ISNULL(dd.Is_Etc_Batch, 0) != ISNULL(id.Is_Etc_Batch, 0)
              OR ISNULL(dd.Is_Reviewed, 0) != ISNULL(id.Is_Reviewed, 0)
              OR ISNULL(dd.Is_Cfwt_Exempt, 0) != ISNULL(id.Is_Cfwt_Exempt, 0)
              OR ISNULL(dd.Project_Special_Rule_Id, 0) != ISNULL(id.Project_Special_Rule_Id, 0)
              OR ISNULL(dd.Source, '') != ISNULL(id.Source, '')
              OR ISNULL(dd.Arrival_Date_Time, '') != ISNULL(id.Arrival_Date_Time, '')
              OR ISNULL(dd.Submitted_Date_Time, '') != ISNULL(id.Submitted_Date_Time, '')
              OR ISNULL(dd.Created_By, 0) != ISNULL(id.Created_By, 0)
		  
              OR ISNULL(dd.First_PreInvoiced_Date_Time, '') != ISNULL(id.First_PreInvoiced_Date_Time, '')
              OR ISNULL(dd.Payroll_Soruce_Id, 0) != ISNULL(id.Payroll_Soruce_Id, 0)
              OR ISNULL(dd.Is_Do_Not_Display_Checks, 0) != ISNULL(id.Is_Do_Not_Display_Checks, 0)
              OR ISNULL(dd.ECAD, '') != ISNULL(id.ECAD, '')
              OR ISNULL(dd.Is_Master_Filed, 0) != ISNULL(id.Is_Master_Filed, 0)
              OR ISNULL(dd.Master_Filed_Updated_By, 0) != ISNULL(id.Master_Filed_Updated_By, 0)
              OR ISNULL(dd.Is_Checked_Keyed, 0) != ISNULL(id.Is_Checked_Keyed, 0)
              OR ISNULL(dd.Checked_Keyed_Updated_By, 0) != ISNULL(id.Checked_Keyed_Updated_By, 0)
              OR ISNULL(dd.Is_Audit_Sent, 0) != ISNULL(id.Is_Audit_Sent, 0)
              OR ISNULL(dd.Audit_Sent, '') != ISNULL(id.Audit_Sent, '')
              OR ISNULL(dd.Is_Followed_Up,'') != ISNULL(id.Is_Followed_Up, '')
              OR ISNULL(dd.Followed_Up, '') != ISNULL(id.Followed_Up, '')
              OR ISNULL(dd.Notes, '') != ISNULL(id.Notes, '')
			 
              OR ISNULL(dd.Is_QC_QA, 0) != ISNULL(id.Is_QC_QA, 0)
              OR ISNULL(dd.QC_QA_Updated_By, 0) != ISNULL(id.QC_QA_Updated_By, 0)
              OR ISNULL(dd.QC_QA_Updated_On, '') != ISNULL(id.QC_QA_Updated_On, '')
              OR ISNULL(dd.Master_Filed_Updated_On, '') != ISNULL(id.Master_Filed_Updated_On, '')
              OR ISNULL(dd.Checked_Keyed_Updated_On, '') != ISNULL(id.Checked_Keyed_Updated_On, '')
			  
              OR ISNULL(dd.Audit_Sent_Updated_On, '') != ISNULL(id.Audit_Sent_Updated_On, '')
              OR ISNULL(dd.Followed_Up_Updated_On, '') != ISNULL(id.Followed_Up_Updated_On, '')
              OR ISNULL(dd.Notes_Updated_On, '') != ISNULL(id.Notes_Updated_On, '')
              OR ISNULL(dd.Is_Live_Checks_Only, 0) != ISNULL(id.Is_Live_Checks_Only, 0)
              OR ISNULL(dd.Is_Client_Approved, 0) != ISNULL(id.Is_Client_Approved, 0)
              OR ISNULL(dd.Client_Approved_On, '') != ISNULL(id.Client_Approved_On, '')
              OR ISNULL(dd.Client_Approved_Updated_On, '') != ISNULL(id.Client_Approved_Updated_On, '')
              OR ISNULL(dd.Runner, '') != ISNULL(id.Runner, '')
              OR ISNULL(dd.WC_Type, '') != ISNULL(id.WC_Type, '')
              OR ISNULL(dd.Duplicate_Check, '') != ISNULL(id.Duplicate_Check, '')
              OR ISNULL(dd.Is_Questions_Sent, 0) != ISNULL(id.Is_Questions_Sent, 0)
              OR ISNULL(dd.Invoice_Sent, '') != ISNULL(id.Invoice_Sent, '')
              OR ISNULL(dd.Cover_Sheet_Notes, '') != ISNULL(id.Cover_Sheet_Notes, '')
              OR ISNULL(dd.Is_Checks_Return_To_Coordinator, 0) != ISNULL(id.Is_Checks_Return_To_Coordinator, 0)
              OR ISNULL(dd.Is_Check_Copies, 0) != ISNULL(id.Is_Check_Copies, 0)
              OR ISNULL(dd.Is_Invoice_Only, 0) != ISNULL(id.Is_Invoice_Only, 0)
              OR ISNULL(dd.Cover_Sheet_Contract_Type, '') != ISNULL(id.Cover_Sheet_Contract_Type, '')
              OR ISNULL(dd.Is_Mail_Checks, 0) != ISNULL(id.Is_Mail_Checks, 0)
              OR ISNULL(dd.Batch_Cover_Sheet_Updated_By, 0) != ISNULL(id.Batch_Cover_Sheet_Updated_By, 0)
              OR ISNULL(dd.Is_Mail_Checks_Except_For_These_Names, 0) != ISNULL(
                                                                                  id.Is_Mail_Checks_Except_For_These_Names,
                                                                                  0
                                                                              )
              OR ISNULL(dd.Arrival_Time, '') != ISNULL(id.Arrival_Time, '')
              OR ISNULL(dd.Audit_Sent_Time, '') != ISNULL(id.Audit_Sent_Time, '')
              OR ISNULL(dd.Payroll_Input_Id, 0) != ISNULL(id.Payroll_Input_Id, 0)
			  OR ISNULL(dd.Report_Group_Id, 0) != ISNULL(id.Report_Group_Id, 0)

			  OR ISNULL(dd.Work_End_Date, '') != ISNULL(id.Work_End_Date, '')
              OR ISNULL(dd.Is_Exclude_Weekends, 0) != ISNULL(id.Is_Exclude_Weekends, 0)
			  OR ISNULL(dd.Is_Combine_To_One_Line, 0) != ISNULL(id.Is_Combine_To_One_Line, 0)
			  OR ISNULL(dd.Is_Pay_Sheet_Per_Timecard, 0) != ISNULL(id.Is_Pay_Sheet_Per_Timecard, 0)
              OR ISNULL(dd.Arrival_Method_Id, 0) != ISNULL(id.Arrival_Method_Id, 0)
			  OR ISNULL(dd.Check_Print_Date,'') != ISNULL(id.Check_Print_Date, '')
			  OR ISNULL(dd.Direct_Deposit_Date,'') != ISNULL(id.Direct_Deposit_Date, '')
			  OR ISNULL(dd.Tax_Frequency, '') != ISNULL(id.Tax_Frequency, '')
			  OR ISNULL(dd.Client_Requested_CheckPrint_Date, '') != ISNULL(id.Client_Requested_CheckPrint_Date, '')
			  OR ISNULL(dd.Is_Standard_Time, '') != ISNULL(id.Is_Standard_Time, '')
			  OR ISNULL(dd.Estimated_Gross, 0.00) != ISNULL(id.Estimated_Gross, 0.00)
			  OR ISNULL(dd.Expected_Timecard_Count, 0) != ISNULL(id.Expected_Timecard_Count, 0)
			  OR ISNULL(dd.Is_111_Line_Producer_OT_Approved, 0) != ISNULL(id.Is_111_Line_Producer_OT_Approved, 0)
			  OR ISNULL(dd.Is_111_MP_Approved, 0) != ISNULL(id.Is_111_MP_Approved, 0) 
          );
  END 

GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Batch_Status_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Batch_Status], [Is_Deleted]) INCLUDE ([Batch_Description], [Batch_Id], [Batch_Type], [Due_Date], [Invoice_Office_Id], [Office_Id], [Project_Id], [Update_Count], [Updated_By], [Work_Start_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Batch_Status_Is_Deleted_Is_Etc_Batch] ON [CapsPay].[Pa_Batch] ([Batch_Status], [Is_Deleted], [Is_Etc_Batch]) INCLUDE ([Am_Transaction_Num], [Batch_Description], [Batch_Id], [Updated_On], [Work_Start_Date], [Project_Special_Rule_Id], [Signatory_Account], [Signatory_Number], [Source], [Update_Count], [Updated_By], [Office_Id], [Pay_Date], [Pre_Consol_Status], [Process_Status], [Project_Id], [Project_Location_Id], [Is_Rxd_From_Client], [Is_Suppress_Reg_Pay], [Is_Travel_At_Ot_Prem_Rate], [Is_Use_French_Hours], [Is_Waive_Mp], [Location_Id], [Is_Cfwt_Exempt], [Is_Default_On_Prod], [Is_Ignore_Premium_Ot], [Is_Ignore_Producers_Week], [Is_Internal_Use], [Is_Reviewed], [French_Hours_Day_6], [French_Hours_Day_7], [Invoice_Id], [Invoice_Office_Id], [Is_Allow_Premium_Ot], [Is_Allow_Walking_Meals], [Due_Date], [French_Hours_Day_1], [French_Hours_Day_2], [French_Hours_Day_3], [French_Hours_Day_4], [French_Hours_Day_5], [Batch_Type], [Check_Memo], [Check_Pay_Period_Override], [Client_Prod_Job_Num_Id], [Created_On], [Default_Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Batch_Type_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Batch_Type], [Is_Deleted]) INCLUDE ([Batch_Id], [Project_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Invoice_Id_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Invoice_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Batch_Status], [Batch_Type], [Work_Start_Date], [Client_Prod_Job_Num_Id], [Due_Date], [Invoice_Office_Id], [Office_Id], [Pay_Date], [Project_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Is_Deleted]) INCLUDE ([Batch_Description], [Batch_Id], [Batch_Status], [Batch_Type], [Check_Memo], [Updated_By], [Updated_On], [Work_Start_Date], [Project_Id], [Project_Location_Id], [Project_Special_Rule_Id], [Signatory_Account], [Signatory_Number], [Update_Count], [Is_Travel_At_Ot_Prem_Rate], [Is_Use_French_Hours], [Is_Waive_Mp], [Location_Id], [Office_Id], [Pay_Date], [Is_Etc_Batch], [Is_Ignore_Premium_Ot], [Is_Ignore_Producers_Week], [Is_Internal_Use], [Is_Reviewed], [Is_Suppress_Reg_Pay], [Invoice_Id], [Invoice_Office_Id], [Is_Allow_Premium_Ot], [Is_Allow_Walking_Meals], [Is_Cfwt_Exempt], [Is_Default_On_Prod], [French_Hours_Day_2], [French_Hours_Day_3], [French_Hours_Day_4], [French_Hours_Day_5], [French_Hours_Day_6], [French_Hours_Day_7], [Check_Pay_Period_Override], [Client_Prod_Job_Num_Id], [Created_On], [Default_Work_Zone], [Due_Date], [French_Hours_Day_1,[Payroll_Input_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Batch_Status] ON [CapsPay].[Pa_Batch] ([Is_Deleted], [Batch_Status]) INCLUDE ([Batch_Id], [Batch_Type], [Invoice_Id], [Project_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Batch_Type] ON [CapsPay].[Pa_Batch] ([Is_Deleted], [Batch_Type]) INCLUDE ([Batch_Id], [Batch_Status], [Project_Id], [Is_Etc_Batch], [Is_Reviewed], [Is_Cfwt_Exempt], [Project_Special_Rule_Id], [Check_Pay_Period_Override], [Is_Internal_Use], [Update_Count], [Updated_On], [Created_On], [Updated_By], [French_Hours_Day_6], [French_Hours_Day_7], [Is_Suppress_Reg_Pay], [Default_Work_Zone], [Is_Default_On_Prod], [Check_Memo], [Is_Ignore_Producers_Week], [French_Hours_Day_1], [French_Hours_Day_2], [French_Hours_Day_3], [French_Hours_Day_4], [French_Hours_Day_5], [Is_Use_French_Hours], [Is_Allow_Walking_Meals], [Is_Waive_Mp], [Is_Ignore_Premium_Ot], [Is_Allow_Premium_Ot], [Is_Travel_At_Ot_Prem_Rate], [Signatory_Number], [Signatory_Account], [Batch_Description], [Pay_Date], [Due_Date], [Work_Start_Date], [Office_Id], [Invoice_Office_Id], [Location_Id], [Project_Location_Id], [Client_Prod_Job_Num_Id], [Invoice_Id], [Arrival_Date_Time], [Is_Master_Filed], [Master_Filed_Updated_By], [Is_Checked_Keyed], [Checked_Keyed_Updated_By], [Is_Audit_Sent], [Audit_Sent], [Is_Followed_Up], [Followed_Up], [Notes], [Is_QC_QA], [QC_QA_Updated_By], [QC_QA_Updated_On], [Master_Filed_Updated_On], [Checked_Keyed_Updated_On], [Audit_Sent_Updated_On], [Followed_Up_Updated_On], [Notes_Updated_On], [Is_Client_Approved], [Client_Approved_On], [Client_Approved_Updated_On], [Arrival_Time], [Audit_Sent_Time]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Pa_Batch_Is_Deleted_Updated_By ON [CapsPay].[Pa_Batch] ([Is_Deleted],[Updated_By]) INCLUDE ([Project_Id],[Invoice_Id],[Batch_Type],[Batch_Status],[Is_Internal_Use],[Is_Etc_Batch])
GO
CREATE NONCLUSTERED INDEX [ix_pa_batch_is_etc_batch_updated_on] ON [CapsPay].[Pa_Batch] ([Is_Etc_Batch], [Updated_On]) INCLUDE ([Invoice_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Location_Id_Batch_Type_Work_Start_Date_Is_Internal_Use_Is_Deleted_Batch_Status] ON [CapsPay].[Pa_Batch] ([Location_Id], [Batch_Type], [Work_Start_Date], [Is_Internal_Use], [Is_Deleted], [Batch_Status]) INCLUDE ([Updated_By], [Batch_Description], [Batch_Id], [Project_Id], [Update_Count]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Project_Id_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Project_Id], [Is_Deleted]) INCLUDE ([Batch_Description], [Batch_Id], [Batch_Status], [Update_Count], [Updated_By], [Updated_On], [Work_Start_Date], [Office_Id], [Pay_Date], [Project_Location_Id], [Project_Special_Rule_Id], [Signatory_Account], [Signatory_Number], [Is_Reviewed], [Is_Suppress_Reg_Pay], [Is_Travel_At_Ot_Prem_Rate], [Is_Use_French_Hours], [Is_Waive_Mp], [Location_Id], [Is_Cfwt_Exempt], [Is_Default_On_Prod], [Is_Etc_Batch], [Is_Ignore_Premium_Ot], [Is_Ignore_Producers_Week], [Is_Internal_Use], [French_Hours_Day_6], [French_Hours_Day_7], [Invoice_Id], [Invoice_Office_Id], [Is_Allow_Premium_Ot], [Is_Allow_Walking_Meals], [Due_Date], [French_Hours_Day_1], [French_Hours_Day_2], [French_Hours_Day_3], [French_Hours_Day_4], [French_Hours_Day_5], [Batch_Type], [Check_Memo], [Check_Pay_Period_Override], [Client_Prod_Job_Num_Id], [Created_On], [Default_Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Project_Location_Id] ON [CapsPay].[Pa_Batch] ([Project_Location_Id]) INCLUDE ([Batch_Id], [Invoice_Id], [Project_Id], [Work_Start_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Payroll_Input_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Pa_Batch] ([Is_Deleted], [Payroll_Input_Id])
GO	    
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Payroll_Input_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Pa_Batch] ([Payroll_Input_Id]) INCLUDE ([Project_Id], [Office_Id], [Invoice_Office_Id], [Location_Id], [Project_Location_Id], [Client_Prod_Job_Num_Id], [Invoice_Id], [Signatory_Number], [Signatory_Account], [Batch_Type], [Batch_Description], [Batch_Status], [Pre_Consol_Status], [Pay_Date], [Due_Date], [Work_Start_Date], [Is_Use_French_Hours], [Is_Allow_Walking_Meals], [Is_Waive_Mp], [Is_Ignore_Premium_Ot], [Is_Allow_Premium_Ot], [Is_Travel_At_Ot_Prem_Rate], [Is_Ignore_Producers_Week], [Am_Transaction_Num], [French_Hours_Day_1], [French_Hours_Day_2], [French_Hours_Day_3], [French_Hours_Day_4], [French_Hours_Day_5], [French_Hours_Day_6], [French_Hours_Day_7], [Is_Suppress_Reg_Pay], [Default_Work_Zone], [Is_Default_On_Prod], [Process_Status], [Check_Memo], [Check_Pay_Period_Override], [Is_Internal_Use], [Is_Rxd_From_Client], [Is_Deleted], [Update_Count], [Updated_On], [Created_On], [Updated_By], [Is_Etc_Batch], [Is_Reviewed], [Is_Cfwt_Exempt], [Project_Special_Rule_Id], [Source], [Arrival_Date_Time], [Submitted_Date_Time], [Created_By], [First_PreInvoiced_Date_Time], [Payroll_Soruce_Id], [Is_Do_Not_Display_Checks], [ECAD], [Is_Master_Filed], [Master_Filed_Updated_By], [Is_Checked_Keyed], [Checked_Keyed_Updated_By], [Is_Audit_Sent], [Audit_Sent], [Is_Followed_Up], [Followed_Up], [Notes], [Is_QC_QA], [QC_QA_Updated_By], [QC_QA_Updated_On], [Master_Filed_Updated_On], [Checked_Keyed_Updated_On], [Audit_Sent_Updated_On], [Followed_Up_Updated_On], [Notes_Updated_On], [Is_Live_Checks_Only], [Is_Client_Approved], [Client_Approved_On], [Client_Approved_Updated_On], [Runner], [WC_Type], [Duplicate_Check], [Is_Questions_Sent], [Invoice_Sent], [Cover_Sheet_Notes], [Is_Checks_Return_To_Coordinator], [Is_Check_Copies], [Is_Invoice_Only], [Cover_Sheet_Contract_Type], [Is_Mail_Checks], [Batch_Cover_Sheet_Updated_By], [Is_Mail_Checks_Except_For_These_Names], [Arrival_Time], [Audit_Sent_Time])
GO	    
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Payroll_Soruce_Id] ON [Caps_Pay_Payroll_Test].[CapsPay].[Pa_Batch] ([Payroll_Soruce_Id]) INCLUDE ([Project_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Created_On] ON [CapsPay].[Pa_Batch] ([Is_Deleted],[Created_On]) INCLUDE ([Project_Id], [Office_Id], [Batch_Type], [Due_Date], [Updated_By], [Arrival_Date_Time], [Submitted_Date_Time]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Batch_Description_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Batch_Description], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Batch_Type] ON [CapsPay].[Pa_Batch] ([Batch_Type]) INCLUDE ([Project_Id], [Office_Id], [Invoice_Id], [Arrival_Date_Time], [First_PreInvoiced_Date_Time], [Arrival_Time])
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Created_On] ON [CapsPay].[Pa_Batch] ([Created_On]) INCLUDE ([Invoice_Id], [Batch_Status], [Is_Rxd_From_Client]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Office_Id_Is_Deleted] ON [CapsPay].[Pa_Batch] ([Office_Id], [Is_Deleted]) INCLUDE ([Project_Id], [Invoice_Id], [Batch_Type], [Batch_Status], [Due_Date], [Work_Start_Date], [Is_Internal_Use], [Created_On], [Updated_By], [Is_Etc_Batch], [Arrival_Date_Time], [Is_Master_Filed], [Master_Filed_Updated_By], [Is_Checked_Keyed], [Checked_Keyed_Updated_By], [Is_Audit_Sent], [Audit_Sent], [Is_Followed_Up], [Followed_Up], [Notes], [Is_QC_QA], [QC_QA_Updated_By], [QC_QA_Updated_On], [Master_Filed_Updated_On], [Checked_Keyed_Updated_On], [Audit_Sent_Updated_On], [Followed_Up_Updated_On], [Notes_Updated_On], [Is_Client_Approved], [Client_Approved_On], [Client_Approved_Updated_On], [Arrival_Time], [Audit_Sent_Time]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Project_Id_Is_Deleted_Batch_Status] ON [CapsPay].[Pa_Batch] ([Project_Id], [Is_Deleted],[Batch_Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Due_Date] ON [CapsPay].[Pa_Batch] ([Is_Deleted],[Due_Date]) INCLUDE(Invoice_Id) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Batch_Type_Is_Deleted_Created_On] ON [CapsPay].[Pa_Batch] ([Batch_Type], [Is_Deleted],[Created_On]) INCLUDE ([Project_Id], [Office_Id], [Invoice_Id], [Batch_Status], [Due_Date], [Is_Rxd_From_Client], [Updated_By], [Created_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Batch_Type_Created_On] ON [CapsPay].[Pa_Batch] ([Created_On], [Batch_Type], [Is_Deleted]) INCLUDE ([Created_By], [Arrival_Date_Time], [Due_Date], [Project_Id], [Office_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_First_PreInvoiced_Date_Time] ON [CapsPay].[Pa_Batch] ([Is_Deleted], [First_PreInvoiced_Date_Time]) INCLUDE ([Invoice_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Invoice_Id_Pr_Invoice] FOREIGN KEY ([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Report_Group_Id_Rp_Report_Group] FOREIGN KEY ([Report_Group_Id]) REFERENCES [CapsPay].[Rp_Report_Group] ([Report_Group_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Invoice_Office_Id_Ax_Office] FOREIGN KEY ([Invoice_Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Project_Location_Id_Cl_Project_Location] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Project_Special_Rule_Id_Cl_Project_Special_Rule] FOREIGN KEY ([Project_Special_Rule_Id]) REFERENCES [CapsPay].[Cl_Project_Special_Rule] ([Project_Special_Rule_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Payroll_Input_Id_Payroll_Input] FOREIGN KEY ([Payroll_Input_Id]) REFERENCES [CapsPay].[Payroll_Input] ([Payroll_Input_Id])
GO