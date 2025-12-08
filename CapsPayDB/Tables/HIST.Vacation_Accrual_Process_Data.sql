CREATE TABLE [HIST].[Vacation_Accrual_Process_Data]
    (
        [Vacation_Accrual_Processed_Data_Id] INT            NULL,
        [Vacation_Accrual_Employee_Id]       INT            NULL,
        [Pay_Sheet_Id]                       BIGINT         NULL,
        [Pay_Sheet_Hours]                    DECIMAL(18, 6) NULL,
        [Pay_Sheet_Accrued]                  DECIMAL(18, 6) NULL,
        [Pay_Sheet_Taken]                    DECIMAL(18, 6) NULL,
        [Calc_Rate]                          DECIMAL(18, 6) NULL,
        [Band]                               TINYINT        NULL,
        [Cap_Hours]                          SMALLINT       NULL,
        [Flat_Units]                         DECIMAL(18, 6) NULL,
        [Pay_Period]                         INT            NULL,
        [Is_Eligible]                        BIT            NULL,
        [Is_Deleted]                         BIT            NULL,
        [Created_By]                         INT            NULL,
        [Created_On]                         DATETIME       NULL,
        [Updated_By]                         INT            NULL,
        [Updated_On]                         DATETIME       NULL,
        [Record_Inserted_Date]               [DATETIME]     NOT NULL
            CONSTRAINT [DF_Hist_Vacation_Accrual_Process_Data_Record_Inserted_Date]
                DEFAULT (GETDATE()),
    ) ON [PRIMARY];
GO