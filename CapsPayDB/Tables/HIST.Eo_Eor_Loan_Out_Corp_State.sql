SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [HIST].[Eo_Eor_Loan_Out_Corp_State]
    (
        [Eor_Loan_Out_Corp_State_Id] [INT]          NULL,
        [Eor_Loan_Out_Corp_Id]       [INT]          NULL,
        [State]                      [VARCHAR](2)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [State_Registration_Id]      [VARCHAR](45)  COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Status]                     [VARCHAR](3)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Is_Deleted]                 [BIT]          NULL,
        [Update_Count]               [INT]          NULL,
        [Updated_On]                 [DATETIME]     NULL,
        [Updated_By]                 [INT]          NULL,
        [Last_Payroll_Input_Id]      [BIGINT]       NULL,
        [Valid_From]                 [DATETIME2](7) NULL, 
        [Valid_To]                   [DATETIME2](7) NULL, 
        [EDD_Registration_Number]    [VARCHAR](10)  NULL,
		[Verification_Effective_Date] [DATE] NULL,
		[Verification_Expiry_Date] [DATE] NULL,
        [Record_Inserted_Date]       [DATETIME]     NOT NULL
            CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_State_Record_Inserted_Date]
                DEFAULT (GETDATE())
    ) ON [PRIMARY];
GO
