CREATE TABLE [CapsPay].[Vacation_Accrual_Process_Data]
    (
        [Vacation_Accrual_Processed_Data_Id] INT            NOT NULL IDENTITY(1, 1),
        Vacation_Accrual_Employee_Id       INT            NULL,
        [Pay_Sheet_Id]                       BIGINT         NOT NULL,
        [Pay_Sheet_Hours]                    DECIMAL(18, 6) NOT NULL
            CONSTRAINT [DF_Vacation_Accrual_Process_Data_Paysheet_Hours]
                DEFAULT (0.00),
        [Pay_Sheet_Accrued]                  DECIMAL(18, 6) NOT NULL
            CONSTRAINT [DF_Vacation_Accrual_Process_Data_Paysheet_Accrued]
                DEFAULT (0.00),
        [Pay_Sheet_Taken]                    DECIMAL(18, 6) NOT NULL
            CONSTRAINT [DF_Vacation_Accrual_Process_Data_Paysheet_Taken]
                DEFAULT (0.00),
        [Calc_Rate]                          DECIMAL(18, 6) NULL,
        [Band]                               TINYINT        NULL,
        [Cap_Hours]                          SMALLINT       NULL,
        [Flat_Units]                         DECIMAL(18, 6) NULL,
        [Pay_Period]                         INT            NULL,
        [Is_Eligible]                        BIT            NOT NULL
            CONSTRAINT [DF_Vacation_Accrual_Process_Data_Is_Eligible]
                DEFAULT (0),
        [Is_Deleted]                         BIT            NOT NULL
            CONSTRAINT [DF_Vacation_Accrual_Process_Data_Is_Deleted]
                DEFAULT (0),
        [Created_By]                         INT            NULL,
        [Created_On]                         DATETIME       NULL,
        [Updated_By]                         INT            NOT NULL,
        [Updated_On]                         DATETIME       NOT NULL
            CONSTRAINT [DF_Vacation_Accrual_Process_Data_Updated_On]
                DEFAULT (GETDATE()),
        CONSTRAINT [PK_Vacation_Accrual_Process_Data]
            PRIMARY KEY CLUSTERED ([Vacation_Accrual_Processed_Data_Id] ASC)
            WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
                  ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
                 ) ON [PRIMARY]
    ) ON [PRIMARY];
GO

ALTER TABLE [CapsPay].[Vacation_Accrual_Process_Data]
ADD
    CONSTRAINT [FK_Vacation_Accrual_Process_Data_Vacation_Accrual_Employee_Id_Vacation_Accrual_Process_Data]
    FOREIGN KEY ([Vacation_Accrual_Employee_Id])
    REFERENCES [CapsPay].[Vacation_Accrual_Employee] ([Vacation_Accrual_Employee_Id]);
GO
GO

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TRIGGER [CapsPay].[utrig_vacation_process_data]
ON [CapsPay].[Vacation_Accrual_Process_Data]
AFTER UPDATE
AS
    BEGIN
        SET NOCOUNT ON;
        INSERT INTO HIST.Vacation_Accrual_Process_Data
            (
                Vacation_Accrual_Processed_Data_Id,
                Vacation_Accrual_Employee_Id,
                Pay_Sheet_Id,
                Pay_Sheet_Hours,
                Pay_Sheet_Accrued,
                Pay_Sheet_Taken,
                Calc_Rate,
                Band,
                Cap_Hours,
                Flat_Units,
                Pay_Period,
                Is_Eligible,
                Is_Deleted,
                Created_By,
                Created_On,
                Updated_By,
                Updated_On
            )
                    SELECT
                            dd.Vacation_Accrual_Processed_Data_Id,
                            dd.Vacation_Accrual_Employee_Id,
                            dd.Pay_Sheet_Id,
                            dd.Pay_Sheet_Hours,
                            dd.Pay_Sheet_Accrued,
                            dd.Pay_Sheet_Taken,
                            dd.Calc_Rate,
                            dd.Band,
                            dd.Cap_Hours,
                            dd.Flat_Units,
                            dd.Pay_Period,
                            dd.Is_Eligible,
                            dd.Is_Deleted,
                            dd.Created_By,
                            dd.Created_On,
                            dd.Updated_By,
                            dd.Updated_On
                    FROM
                            Inserted id
                        INNER JOIN
                            Deleted  dd
                                ON id.Vacation_Accrual_Processed_Data_Id = dd.Vacation_Accrual_Processed_Data_Id
                    WHERE
                            (
                                ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
                                OR ISNULL(id.Pay_Sheet_Hours, 0) != ISNULL(dd.Pay_Sheet_Hours, 0)
                                OR ISNULL(id.Pay_Sheet_Accrued, 0) != ISNULL(dd.Pay_Sheet_Accrued, 0)
                                OR ISNULL(id.Pay_Sheet_Taken, '') != ISNULL(dd.Pay_Sheet_Taken, '')
                                OR ISNULL(id.Calc_Rate, 0) != ISNULL(dd.Calc_Rate, 0)
                                OR ISNULL(id.Band, 0) != ISNULL(dd.Band, 0)
                                OR ISNULL(id.Cap_Hours, 0) != ISNULL(dd.Cap_Hours, 0)
                                OR ISNULL(id.Flat_Units, 0) != ISNULL(dd.Flat_Units, 0)
                                OR ISNULL(id.Pay_Period, 0) != ISNULL(dd.Pay_Period, 0)
                                OR ISNULL(id.Is_Eligible, 0) != ISNULL(dd.Is_Eligible, 0)
                                OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
                                OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
                                OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
                                OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
                                OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
                            );
    END;
GO