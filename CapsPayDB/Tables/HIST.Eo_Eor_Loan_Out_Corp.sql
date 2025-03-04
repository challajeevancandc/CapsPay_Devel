SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE [HIST].[Eo_Eor_Loan_Out_Corp]
    (
        [Eor_Loan_Out_Corp_Id]         [INT]         NULL,
        [Eor_Id]                       [TINYINT]     NULL,
        [Corp_Name]                    [VARCHAR](45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Fed_Id]                       [VARCHAR](11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Addr_Line_1]                  [VARCHAR](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Addr_Line_2]                  [VARCHAR](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [City]                         [VARCHAR](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [State]                        [VARCHAR](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Zip]                          [VARCHAR](10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Country]                      [VARCHAR](25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
        [Is_Active]                    BIT           NULL,
        [Is_Deleted]                   [BIT]         NULL,
        [Update_Count]                 [INT]         NULL,
        [Updated_On]                   [DATETIME]    NULL,
        [Updated_By]                   [INT]         NULL,
        [Is_Same_As_Permanent_Address] [BIT]         NULL,
        [Is_Same_As_Mailing_Address]   [BIT]         NULL,
        [Last_Payroll_Input_Id]        [BIGINT]      NULL,
        [Record_Inserted_Date]         [DATETIME]    NOT NULL
            CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_Record_Inserted_Date]
                DEFAULT (GETDATE())
    ) ON [PRIMARY];
GO
