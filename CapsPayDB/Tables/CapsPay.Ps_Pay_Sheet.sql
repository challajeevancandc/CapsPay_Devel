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
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Error_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Error], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Eor_Employee_Id], [Employee_Type_Id], [Pay_Sheet_Reprint_Id], [Project_Employee_Id], [Eor_Loan_Out_Corp_Id], [Agent_Id], [Eor_Employee_Address_Res_Id], [Eor_Employee_Address_Mail_Id], [Eor_Employee_W4_Fed_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Employee_Type_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Employee_Type_Id], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Eor_Loan_Out_Corp_Id_Is_Deleted_Pay_date] on [CapsPay].[Ps_Pay_Sheet] ([Eor_Loan_Out_Corp_Id], [Is_Deleted],[Pay_Date])  INCLUDE ([Invoice_Group_id], [Eor_Employee_Id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date_Check_Number] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted],[Pay_Date],[Check_Number]) INCLUDE ([Invoice_Group_Id],[Eor_Employee_Id],[Ssn],[Last_Name],[First_Name],[Net_Amount],[Updated_By],[Is_Do_Not_Display_Checks],[ECAD],[File_Reference_Id],[Fms_File_Uploaded_On],[Is_Override]) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Pay_Sheet_Id_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id],[Invoice_Group_Id],[Is_Deleted]) INCLUDE ([State_W4_Effective_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_ps_pay_sheet_is_deleted_Invoice_Group_Id] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Is_Deleted]) ON [PRIMARY]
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
CREATE TRIGGER [CapsPay].[utrig_ps_pay_sheet]
ON [CapsPay].[Ps_Pay_Sheet]
AFTER UPDATE
AS
BEGIN
    INSERT INTO [HIST].[Ps_Pay_Sheet]
    (
        Pay_Sheet_Id,
        Invoice_Group_Id,
        Eor_Employee_Id,
        Employee_Type_Id,
        Pay_Sheet_Reprint_Id,
        Pay_Date,
        State_W4_Effective_Date,
        Pay_Year,
        Pay_Year_Month,
        Pay_Period_D,
        Pay_Period_W,
        Pay_Period_Bw,
        Pay_Period_Sm,
        Pay_Period_M,
        Pay_Period_Q,
        Pay_Period_Sa,
        Project_Employee_Id,
        Ssn,
        Eor_Loan_Out_Corp_Id,
        Is_Pay_To_Agent,
        Agent_Id,
        Pay_Frequency,
        Last_Name,
        First_Name,
        Middle_Initial,
        Payee,
        Eor_Employee_Address_Res_Id,
        Eor_Employee_Address_Mail_Id,
        Eor_Employee_W4_Fed_Id,
        Net_Amount,
        Expense_Check_Number,
        Check_Number,
        Is_Error,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Is_Paper_Less,
        Check_Memo,
        Is_Do_Not_Display_Checks,
        ECAD,
        File_Reference_Id,
        Fms_File_Uploaded_On,
        Is_Override,
        FMS_Upload_Initiated_On,
        Report_Id,
        Report_Group_Id
    )
    SELECT dd.Pay_Sheet_Id,
           dd.Invoice_Group_Id,
           dd.Eor_Employee_Id,
           dd.Employee_Type_Id,
           dd.Pay_Sheet_Reprint_Id,
           dd.Pay_Date,
           dd.State_W4_Effective_Date,
           dd.Pay_Year,
           dd.Pay_Year_Month,
           dd.Pay_Period_D,
           dd.Pay_Period_W,
           dd.Pay_Period_Bw,
           dd.Pay_Period_Sm,
           dd.Pay_Period_M,
           dd.Pay_Period_Q,
           dd.Pay_Period_Sa,
           dd.Project_Employee_Id,
           dd.Ssn,
           dd.Eor_Loan_Out_Corp_Id,
           dd.Is_Pay_To_Agent,
           dd.Agent_Id,
           dd.Pay_Frequency,
           dd.Last_Name,
           dd.First_Name,
           dd.Middle_Initial,
           dd.Payee,
           dd.Eor_Employee_Address_Res_Id,
           dd.Eor_Employee_Address_Mail_Id,
           dd.Eor_Employee_W4_Fed_Id,
           dd.Net_Amount,
           dd.Expense_Check_Number,
           dd.Check_Number,
           dd.Is_Error,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Paper_Less,
           dd.Check_Memo,
           dd.Is_Do_Not_Display_Checks,
           dd.ECAD,
           dd.File_Reference_Id,
           dd.Fms_File_Uploaded_On,
           dd.Is_Override,
           dd.FMS_Upload_Initiated_On,
           dd.Report_Id,
           dd.Report_Group_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pay_Sheet_Id = dd.Pay_Sheet_Id
    WHERE (
              ISNULL(dd.Invoice_Group_Id, 0) != ISNULL(id.Invoice_Group_Id, 0)
              OR ISNULL(dd.Eor_Employee_Id, 0) != ISNULL(id.Eor_Employee_Id, 0)
              OR ISNULL(dd.Employee_Type_Id, 0) != ISNULL(id.Employee_Type_Id, 0)
              OR ISNULL(dd.Pay_Sheet_Reprint_Id, 0) != ISNULL(id.Pay_Sheet_Reprint_Id, 0)
              OR ISNULL(dd.Pay_Date, '') != ISNULL(id.Pay_Date, '')
              OR ISNULL(dd.State_W4_Effective_Date, '') != ISNULL(id.State_W4_Effective_Date, '')
              OR ISNULL(dd.Pay_Year, 0) != ISNULL(id.Pay_Year, 0)
              OR ISNULL(dd.Pay_Year_Month, 0) != ISNULL(id.Pay_Year_Month, 0)
              OR ISNULL(dd.Pay_Period_D, 0) != ISNULL(id.Pay_Period_D, 0)
              OR ISNULL(dd.Pay_Period_W, 0) != ISNULL(id.Pay_Period_W, 0)
              OR ISNULL(dd.Pay_Period_Bw, 0) != ISNULL(id.Pay_Period_Bw, 0)
              OR ISNULL(dd.Pay_Period_Sm, 0) != ISNULL(id.Pay_Period_Sm, 0)
              OR ISNULL(dd.Pay_Period_M, 0) != ISNULL(id.Pay_Period_M, 0)
              OR ISNULL(dd.Pay_Period_Q, 0) != ISNULL(id.Pay_Period_Q, 0)
              OR ISNULL(dd.Pay_Period_Sa, 0) != ISNULL(id.Pay_Period_Sa, 0)
              OR ISNULL(dd.Project_Employee_Id, 0) != ISNULL(id.Project_Employee_Id, 0)
              OR ISNULL(dd.Ssn, '') != ISNULL(id.Ssn, '')
              OR ISNULL(dd.Eor_Loan_Out_Corp_Id, 0) != ISNULL(id.Eor_Loan_Out_Corp_Id, 0)
              OR ISNULL(dd.Is_Pay_To_Agent, 0) != ISNULL(id.Is_Pay_To_Agent, 0)
              OR ISNULL(dd.Agent_Id, 0) != ISNULL(id.Agent_Id, 0)
              OR ISNULL(dd.Pay_Frequency, '') != ISNULL(id.Pay_Frequency, '')
              OR ISNULL(dd.Last_Name, '') != ISNULL(id.Last_Name, '')
              OR ISNULL(dd.First_Name, '') != ISNULL(id.First_Name, '')
              OR ISNULL(dd.Middle_Initial, '') != ISNULL(id.Middle_Initial, '')
              OR ISNULL(dd.Payee, '') != ISNULL(id.Payee, '')
              OR ISNULL(dd.Eor_Employee_Address_Res_Id, 0) != ISNULL(id.Eor_Employee_Address_Res_Id, 0)
              OR ISNULL(dd.Eor_Employee_Address_Mail_Id, 0) != ISNULL(id.Eor_Employee_Address_Mail_Id, 0)
              OR ISNULL(dd.Eor_Employee_W4_Fed_Id, 0) != ISNULL(id.Eor_Employee_W4_Fed_Id, 0)
              OR ISNULL(dd.Net_Amount, 0) != ISNULL(id.Net_Amount, 0)
              OR ISNULL(dd.Expense_Check_Number, 0) != ISNULL(id.Expense_Check_Number, 0)
              OR ISNULL(dd.Check_Number, 0) != ISNULL(id.Check_Number, 0)
              OR ISNULL(dd.Is_Error, 0) != ISNULL(id.Is_Error, 0)
              OR ISNULL(dd.Is_Deleted, 0) != ISNULL(id.Is_Deleted, 0)
              OR ISNULL(dd.Update_Count, 0) != ISNULL(id.Update_Count, 0)
              OR ISNULL(dd.Created_On, '') != ISNULL(id.Created_On, '')
              OR ISNULL(dd.Updated_On, '') != ISNULL(id.Updated_On, '')
              OR ISNULL(dd.Updated_By, 0) != ISNULL(id.Updated_By, 0)
              OR ISNULL(dd.Is_Paper_Less, 0) != ISNULL(id.Is_Paper_Less, 0)
              OR ISNULL(dd.Check_Memo, '') != ISNULL(id.Check_Memo, '')
              OR ISNULL(dd.Is_Do_Not_Display_Checks, 0) != ISNULL(id.Is_Do_Not_Display_Checks, 0)
              OR ISNULL(dd.ECAD, '') != ISNULL(id.ECAD, '')
              OR ISNULL(dd.File_Reference_Id, 0) != ISNULL(id.File_Reference_Id, 0)
              OR ISNULL(dd.Fms_File_Uploaded_On, '') != ISNULL(id.Fms_File_Uploaded_On, '')
              OR ISNULL(dd.Is_Override, 0) != ISNULL(id.Is_Override, 0)
              OR ISNULL(dd.FMS_Upload_Initiated_On, '') != ISNULL(id.FMS_Upload_Initiated_On, '')
              OR ISNULL(dd.Report_Id, 0) != ISNULL(id.Report_Id, 0)
              OR ISNULL(dd.Report_Group_Id, 0) != ISNULL(id.Report_Group_Id, 0)
          );
END;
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
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Error_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Error], [Is_Deleted]) INCLUDE ([Invoice_Group_Id], [Eor_Employee_Id], [Employee_Type_Id], [Pay_Sheet_Reprint_Id], [Project_Employee_Id], [Eor_Loan_Out_Corp_Id], [Agent_Id], [Eor_Employee_Address_Res_Id], [Eor_Employee_Address_Mail_Id], [Eor_Employee_W4_Fed_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Eor_Loan_Out_Corp_Id_Is_Deleted_Pay_date] on [CapsPay].[Ps_Pay_Sheet] ([Eor_Loan_Out_Corp_Id], [Is_Deleted],[Pay_Date])  INCLUDE ([Invoice_Group_id], [Eor_Employee_Id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date_Check_Number] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted],[Pay_Date],[Check_Number]) INCLUDE ([Invoice_Group_Id],[Eor_Employee_Id],[Ssn],[Last_Name],[First_Name],[Net_Amount],[Updated_By],[Is_Do_Not_Display_Checks],[ECAD],[File_Reference_Id],[Fms_File_Uploaded_On],[Is_Override]) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Pay_Sheet_Id_Invoice_Group_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id],[Invoice_Group_Id],[Is_Deleted]) INCLUDE ([State_W4_Effective_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_ps_pay_sheet_is_deleted_Invoice_Group_Id] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Error_Is_Deleted_Invoice_Group_Id] ON [CapsPay].[Ps_Pay_Sheet] ([Invoice_Group_Id], [Is_Error], [Is_Deleted]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Employee_Type_Id_Is_Deleted] ON [CapsPay].[Ps_Pay_Sheet] ([Employee_Type_Id], [Is_Deleted]) INCLUDE ([Check_Number], [Eor_Employee_Id], [Pay_Sheet_Reprint_Id], [Pay_Date], [Invoice_Group_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Pay_Sheet_Is_Deleted_Pay_Date] ON [CapsPay].[Ps_Pay_Sheet] ([Is_Deleted], [Pay_Date]) INCLUDE ([Invoice_Group_Id], [Eor_Employee_Id], [Employee_Type_Id], [Pay_Sheet_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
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