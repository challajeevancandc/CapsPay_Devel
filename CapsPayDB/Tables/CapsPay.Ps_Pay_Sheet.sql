CREATE TABLE [CapsPay].[Ps_Pay_Sheet]
(
[Pay_Sheet_Id] [bigint] NOT NULL IDENTITY(1929624, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Eor_Employee_Id] [int] NULL,
[Employee_Type_Id] [smallint] NULL,
[Pay_Sheet_Reprint_Id] [bigint] NULL,
[Pay_Date] [date] NULL,
[State_W4_Effective_Date] [date] NULL,
[Pay_Year] [int] NULL,
[Pay_Year_Month] [int] NULL,
[Pay_Period_D] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_D] DEFAULT ((0)),
[Pay_Period_W] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_W] DEFAULT ((0)),
[Pay_Period_Bw] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Bw] DEFAULT ((0)),
[Pay_Period_Sm] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Sm] DEFAULT ((0)),
[Pay_Period_M] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_M] DEFAULT ((0)),
[Pay_Period_Q] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Q] DEFAULT ((0)),
[Pay_Period_Sa] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Sa] DEFAULT ((0)),
[Project_Employee_Id] [int] NULL,
[Ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Eor_Loan_Out_Corp_Id] [int] NULL,
[Is_Pay_To_Agent] [bit] NULL,
[Agent_Id] [int] NULL,
[Pay_Frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Middle_Initial] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Payee] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Eor_Employee_Address_Res_Id] [bigint] NULL,
[Eor_Employee_Address_Mail_Id] [bigint] NULL,
[Eor_Employee_W4_Fed_Id] [bigint] NULL,
[Net_Amount] [decimal] (18, 2) NULL CONSTRAINT [DF_Ps_Pay_Sheet_Net_Amount] DEFAULT ((0.00)),
[Expense_Check_Number] [int] NULL,
[Check_Number] [int] NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Is_Error] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Paper_Less] [tinyint] NULL,
[Check_Memo] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Do_Not_Display_Checks] [bit] NOT NULL CONSTRAINT [DF_Ps_Pay_Sheet_Is_Do_Not_Display_Checks] DEFAULT ((0)),
[ECAD] [DATE] NULL,
[File_Reference_Id] VARCHAR(200) CONSTRAINT [DF_Ps_Pay_Sheet_File_Reference_Id] DEFAULT NULL,
[Fms_File_Uploaded_On] [datetime] NULL ,
[Is_Override] [bit] NULL CONSTRAINT [DF_Ps_Pay_Sheet_Is_Override] DEFAULT ((0)),
[FMS_Upload_Initiated_On]  [datetime] NULL,
[Report_Id] [int] NULL,
[Report_Group_Id] [smallint]  NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD CONSTRAINT [PK_Ps_Pay_Sheet] PRIMARY KEY CLUSTERED  ([Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Pay_Year_Is_Deleted_Pay_Date] ON [CapsPay].[Ps_Pay_Sheet] (  Pay_Year ASC  , Is_Deleted ASC  , Pay_Date ASC  )   INCLUDE ( Eor_Employee_Id , Invoice_Group_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Check_Number_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Check_Number], [Is_Deleted]) INCLUDE ([Eor_Employee_Id], [State_W4_Effective_Date], [Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Eor_Employee_Id_Is_Error_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] (  Eor_Employee_Id ASC  , Is_Error ASC  , Is_Deleted ASC  )   WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Agent_Id], [Check_Number], [Invoice_Group_Id], [Net_Amount], [Pay_Date], [Pay_Period_Bw], [Pay_Period_M], [Pay_Period_Sa], [Pay_Period_Sm], [Pay_Period_W], [Pay_Sheet_Id], [Pay_Year], [Pay_Year_Month]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_ps_pay_sheet_invoice_group_id_employee_type_id_is_deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Employee_Type_Id], [Is_Deleted]) INCLUDE ([Pay_Sheet_Id], [Pay_Sheet_Reprint_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Invoice_Group_Id_Eor_Employee_Id] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Eor_Employee_Id]) INCLUDE ([First_Name], [Last_Name], [Ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_ps_pay_sheet_invoice_group_id_is_deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Is_Deleted]) INCLUDE ([Employee_Type_Id], [Eor_Employee_Address_Res_Id], [Eor_Employee_Id], [Eor_Employee_W4_Fed_Id], [Is_Pay_To_Agent], [Net_Amount], [Pay_Date], [Pay_Period_Bw], [Pay_Period_D], [Pay_Period_M], [Pay_Period_Q], [Pay_Period_Sa], [Pay_Period_Sm], [Pay_Period_W], [Pay_Year], [Pay_Year_Month], [Payee], [Ssn], [State_W4_Effective_Date], [Pay_Frequency], [Last_Name], [First_Name], [Middle_Initial]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted]) INCLUDE ([Agent_Id], [Check_Number], [Employee_Type_Id], [Eor_Employee_Address_Mail_Id], [Eor_Employee_Address_Res_Id], [Eor_Employee_Id], [Eor_Employee_W4_Fed_Id], [Eor_Loan_Out_Corp_Id], [First_Name], [Invoice_Group_Id], [Is_Pay_To_Agent], [Last_Name], [Middle_Initial], [Pay_Date], [Pay_Frequency], [Pay_Period_Bw], [Pay_Period_D], [Pay_Period_Q], [Pay_Period_Sa], [Pay_Period_Sm], [Pay_Period_W], [Pay_Sheet_Id], [Pay_Sheet_Reprint_Id], [Pay_Year], [Pay_Year_Month], [Payee], [Project_Employee_Id], [Ssn],[Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Net_Amount] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted], [Net_Amount]) INCLUDE ([Check_Number], [Eor_Employee_Id], [Invoice_Group_Id], [Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted], [Pay_Date]) INCLUDE ([Eor_Employee_Id], [Invoice_Group_Id], [Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Pay_Date_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Pay_Date], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Pay_Sheet_Reprint_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Reprint_Id], [Is_Deleted]) INCLUDE ([Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Payee_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Payee], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Ssn_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Ssn], [Is_Deleted]) INCLUDE ([Employee_Type_Id], [Eor_Employee_Id], [Invoice_Group_Id], [Net_Amount], [Check_Number], [Pay_Date], [File_Reference_Id], [Is_Do_Not_Display_Checks], [ECAD], [Payee]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_File_Reference_Id] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted],[File_Reference_Id]) INCLUDE ([Pay_Sheet_Id],[Invoice_Group_Id],[Eor_Employee_Id],[Pay_Date],[Ssn],[Last_Name],[First_Name],[Net_Amount],[Check_Number],[Updated_By])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_File_Reference_Id_Pay_Date_Check_Number] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted],[File_Reference_Id],[Pay_Date],[Check_Number])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Error_Is_Deleted] on [CapsPay].[Ps_Pay_Sheet] ([Is_Error], [Is_Deleted])  INCLUDE ([Invoice_Group_Id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]

CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Eor_Loan_Out_Corp_Id_Is_Deleted_Pay_date] on [CapsPay].[Ps_Pay_Sheet] ([Eor_Loan_Out_Corp_Id], [Is_Deleted],[Pay_Date])  INCLUDE ([Invoice_Group_id], [Eor_Employee_Id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date_Check_Number] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted],[Pay_Date],[Check_Number]) INCLUDE ([Invoice_Group_Id],[Eor_Employee_Id],[Ssn],[Last_Name],[First_Name],[Net_Amount],[Updated_By],[Is_Do_Not_Display_Checks],[ECAD],[File_Reference_Id],[Fms_File_Uploaded_On],[Is_Override]) on [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Agent_Id_Ax_Agent] FOREIGN KEY ([Agent_Id]) REFERENCES [CapsPay].[Ax_Agent] ([Agent_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Employee_Type_Id_Aa_Employee_Type] FOREIGN KEY ([Employee_Type_Id]) REFERENCES [CapsPay].[Aa_Employee_Type] ([Employee_Type_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Address_Mail_Id_Eo_Eor_Employee_Address] FOREIGN KEY ([Eor_Employee_Address_Mail_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Address] ([Eor_Employee_Address_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Address_Res_Id_Eo_Eor_Employee_Address] FOREIGN KEY ([Eor_Employee_Address_Res_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Address] ([Eor_Employee_Address_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_W4_Fed_Id_Eo_Eor_Employee_W4_Fed] FOREIGN KEY ([Eor_Employee_W4_Fed_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Eor_Employee_W4_Fed_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp] FOREIGN KEY ([Eor_Loan_Out_Corp_Id]) REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Pay_Sheet_Reprint_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Reprint_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
ALTER TABLE [CapsPay].[Ps_Pay_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Pay_Sheet_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO