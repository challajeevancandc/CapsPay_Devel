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
[Batch_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Batch_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Batch_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pre_Consol_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Date] [date] NULL,
[Due_Date] [date] NULL,
[Work_Start_Date] [date] NULL,
[Is_Use_French_Hours] [bit] NULL,
[Is_Allow_Walking_Meals] [bit] NULL,
[Is_Waive_Mp] [bit] NULL,
[Is_Ignore_Premium_Ot] [bit] NULL,
[Is_Allow_Premium_Ot] [bit] NULL CONSTRAINT [DF_Pa_Batch_Is_Allow_Premium_Ot] DEFAULT ((0)),
[Is_Travel_At_Ot_Prem_Rate] [bit] NULL CONSTRAINT [DF_Pa_Batch_Is_Travel_At_Ot_Prem_Rate] DEFAULT ((0)),
[Is_Ignore_Producers_Week] [bit] NULL CONSTRAINT [DF_Pa_Batch_Is_Ignore_Producers_Week] DEFAULT ((0)),
[Am_Transaction_Num] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[French_Hours_Day_1] [date] NULL,
[French_Hours_Day_2] [date] NULL,
[French_Hours_Day_3] [date] NULL,
[French_Hours_Day_4] [date] NULL,
[French_Hours_Day_5] [date] NULL,
[French_Hours_Day_6] [date] NULL,
[French_Hours_Day_7] [date] NULL,
[Is_Suppress_Reg_Pay] [bit] NULL CONSTRAINT [DF_Pa_Batch_Suppress_Reg_Pay] DEFAULT ((0)),
[Default_Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_On_Prod] [bit] NULL,
[Process_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Memo] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Pay_Period_Override] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Internal_Use] [bit] NULL,
[Is_Rxd_From_Client] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Created_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Etc_Batch] [bit] NULL CONSTRAINT [DF_Pa_Batch_Is_Etc_Batch] DEFAULT ((0)),
[Is_Reviewed] [bit] NULL CONSTRAINT [DF_Pa_Batch_Is_Reviewed] DEFAULT ((0)),
[Is_Cfwt_Exempt] [bit] NULL CONSTRAINT [DF_Pa_Batch_Is_Cfwt_Exempt] DEFAULT ((0)),
[Project_Special_Rule_Id] [smallint] NULL,
[Source] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Arrival_Date_Time] [datetime] NULL CONSTRAINT [DF__Pa_Batch__Arriva__472C4538] DEFAULT (NULL),
[Submitted_Date_Time] [datetime] NULL CONSTRAINT [DF__Pa_Batch__Submit__48206971] DEFAULT (NULL),
[Created_By] [int] NULL CONSTRAINT [DF__Pa_Batch__Create__6A758175] DEFAULT (NULL),
[First_PreInvoiced_Date_Time] [datetime] NULL,
[Payroll_Soruce_Id] [tinyint] NULL,
[Is_Do_Not_Display_Checks] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Do_Not_Display_Checks] DEFAULT ((0)),
ECAD DATE NULL,
[Is_Master_Filed] [bit] NULL,
[Master_Filed_Updated_By] [int] NULL,
[Is_Checked_Keyed] [bit] NULL,
[Checked_Keyed_Updated_By] [int] NULL,
[Is_Audit_Sent] [bit] NULL,
[Audit_Sent] [date] NULL,
[Is_Followed_Up] [bit] NULL,
[Followed_Up] [date] NULL,
[Notes] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_QC_QA] [bit] NULL,
[QC_QA_Updated_By] [int] NULL,
[QC_QA_Updated_On] [datetime] NULL,
[Master_Filed_Updated_On] [datetime] NULL,
[Checked_Keyed_Updated_On] [datetime] NULL,
[Audit_Sent_Updated_On] [datetime] NULL,
[Followed_Up_Updated_On] [datetime] NULL,
[Notes_Updated_On] [datetime] NULL,
[Is_Live_Checks_Only] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Live_Checks_Only] DEFAULT ((0)),
[Is_Client_Approved] [bit] NULL,
[Client_Approved_On] [date] NULL,
[Client_Approved_Updated_On] [datetime] NULL,
[Runner] [varchar] (5) NULL,
[WC_Type] [varchar] (100) NULL,
[Duplicate_Check] [varchar] (10) NULL,
[Is_Questions_Sent] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Questions_Sent] DEFAULT ((0)),
[Invoice_Sent] [datetime] NULL,
[Cover_Sheet_Notes] [varchar] (500) NULL,
[Is_Checks_Return_To_Coordinator] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Checks_Return_To_Coordinator] DEFAULT ((0)),
[Is_Check_Copies] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Check_Copies] DEFAULT ((0)),
[Is_Invoice_Only] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Invoice_Only] DEFAULT ((0)),
[Cover_Sheet_Contract_Type] [VARCHAR] (10) NULL,
[Is_Mail_Checks] [bit] NOT NULL CONSTRAINT [DF_Pa_Batch_Is_Mail_Checks] DEFAULT ((0)),
[Batch_Cover_Sheet_Updated_By] [int] NULL,
[Is_Mail_Checks_Except_For_These_Names] [bit] NULL,
[Arrival_Time] [varchar] (10) NULL,
[Audit_Sent_Time] [varchar] (10) NULL,
[Payroll_Input_Id] BIGINT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pa_Batch] ADD CONSTRAINT [PK_Pa_Batch] PRIMARY KEY CLUSTERED  ([Batch_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [CapsPay].[utrig_Work_List_History]
ON [CapsPay].[Pa_Batch]
AFTER UPDATE
AS
  BEGIN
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
	  WHERE     (ISNULL(dd.Is_Master_Filed,0)!=ISNULL(id.Is_Master_Filed,0) OR
				ISNULL(dd.Master_Filed_Updated_By,0)!=ISNULL(id.Master_Filed_Updated_By,0) OR
				ISNULL(dd.Master_Filed_Updated_On,0)!=ISNULL(id.Master_Filed_Updated_On,0) OR
				ISNULL(dd.Is_Checked_Keyed,0)!=ISNULL(id.Is_Checked_Keyed,0) OR
				ISNULL(dd.Checked_Keyed_Updated_By,0)!=ISNULL(id.Checked_Keyed_Updated_By,0) OR
				ISNULL(dd.Checked_Keyed_Updated_On,0)!=ISNULL(id.Checked_Keyed_Updated_On,0) OR
				ISNULL(dd.Is_Audit_Sent,0)!=ISNULL(id.Is_Audit_Sent,0) OR
				ISNULL(dd.Audit_Sent,'')!=ISNULL(id.Audit_Sent,'') OR
				ISNULL(dd.Audit_Sent_Updated_On,'')!=ISNULL(id.Audit_Sent_Updated_On,'') OR
				ISNULL(dd.Is_Followed_Up,0)!=ISNULL(id.Is_Followed_Up,0) OR
				ISNULL(dd.Followed_Up,'')!=ISNULL(id.Followed_Up,'') OR
				ISNULL(dd.Followed_Up_Updated_On,'')!=ISNULL(id.Followed_Up_Updated_On,'') OR
				ISNULL(dd.Notes,'')!=ISNULL(id.Notes,'') OR
				ISNULL(dd.Notes_Updated_On,'')!=ISNULL(id.Notes_Updated_On,'') OR
				ISNULL(dd.Is_QC_QA,0)!=ISNULL(id.Is_QC_QA,0) OR
				ISNULL(dd.QC_QA_Updated_By,0)!=ISNULL(id.QC_QA_Updated_By,0) OR
				ISNULL(dd.QC_QA_Updated_On,0)!=ISNULL(id.QC_QA_Updated_On,0) OR
				ISNULL(dd.Is_Client_Approved,0)!=ISNULL(id.Is_Client_Approved,0) OR
				ISNULL(dd.Client_Approved_On,'')!=ISNULL(id.Client_Approved_On,'') OR
				ISNULL(dd.Client_Approved_Updated_On,'')!=ISNULL(id.Client_Approved_Updated_On,'') OR
				ISNULL(dd.Audit_Sent_Time,'')!=ISNULL(id.Audit_Sent_Time,''))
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
CREATE NONCLUSTERED INDEX [IX_Pa_Batch_Is_Deleted_Batch_Type] ON [CapsPay].[Pa_Batch] ([Is_Deleted], [Batch_Type]) INCLUDE ([Batch_Id], [Batch_Status], [Project_Id], [Is_Etc_Batch], [Is_Reviewed], [Is_Cfwt_Exempt], [Project_Special_Rule_Id], [Check_Pay_Period_Override], [Is_Internal_Use], [Update_Count], [Updated_On], [Created_On], [Updated_By], [French_Hours_Day_6], [French_Hours_Day_7], [Is_Suppress_Reg_Pay], [Default_Work_Zone], [Is_Default_On_Prod], [Check_Memo], [Is_Ignore_Producers_Week], [French_Hours_Day_1], [French_Hours_Day_2], [French_Hours_Day_3], [French_Hours_Day_4], [French_Hours_Day_5], [Is_Use_French_Hours], [Is_Allow_Walking_Meals], [Is_Waive_Mp], [Is_Ignore_Premium_Ot], [Is_Allow_Premium_Ot], [Is_Travel_At_Ot_Prem_Rate], [Signatory_Number], [Signatory_Account], [Batch_Description], [Pay_Date], [Due_Date], [Work_Start_Date], [Office_Id], [Invoice_Office_Id], [Location_Id], [Project_Location_Id], [Client_Prod_Job_Num_Id], [Invoice_Id],[Project_Id], [Arrival_Date_Time], [Is_Master_Filed], [Master_Filed_Updated_By], [Is_Checked_Keyed], [Checked_Keyed_Updated_By], [Is_Audit_Sent], [Audit_Sent], [Is_Followed_Up], [Followed_Up], [Notes], [Is_QC_QA], [QC_QA_Updated_By], [QC_QA_Updated_On], [Master_Filed_Updated_On], [Checked_Keyed_Updated_On], [Audit_Sent_Updated_On], [Followed_Up_Updated_On], [Notes_Updated_On], [Is_Client_Approved], [Client_Approved_On], [Client_Approved_Updated_On], [Arrival_Time], [Audit_Sent_Time]) ON [PRIMARY]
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
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Invoice_Id_Pr_Invoice] FOREIGN KEY ([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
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
