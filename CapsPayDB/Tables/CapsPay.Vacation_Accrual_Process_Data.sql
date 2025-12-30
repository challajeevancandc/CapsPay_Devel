CREATE TABLE [CapsPay].[Vacation_Accrual_Process_Data]
(
[Vacation_Accrual_Processed_Data_Id] INT            NOT NULL IDENTITY(1, 1),
[Vacation_Accrual_Employee_Id]       INT            NULL,
[Pay_Sheet_Id]                       BIGINT         NOT NULL,
[Vacation_Accrual_Processed_Data_Void_From_Id]		
									 INT         NULL,
[Calc_Rate]                          DECIMAL(18, 6) NULL,
[Band]                               TINYINT        NULL,
[Cap_Hours]                          SMALLINT       NULL,
[Flat_Units]                         DECIMAL(18, 6) NULL,
[Vacation_Balance]					 DECIMAL(18,6)  NOT NULL CONSTRAINT [DF_Vacation_Accrual_Process_Data_Vacation_Balance]	DEFAULT (0.00),
[Is_Eligible]                        BIT            NOT NULL CONSTRAINT [DF_Vacation_Accrual_Process_Data_Is_Eligible]	DEFAULT (0),
[Is_Deleted]                         BIT            NOT NULL CONSTRAINT [DF_Vacation_Accrual_Process_Data_Is_Deleted] DEFAULT (0),
[Created_By]                         INT            NULL,
[Created_On]                         DATETIME       NULL,
[Updated_By]                         INT            NULL,
[Updated_On]                         DATETIME       NULL,
CONSTRAINT [PK_Vacation_Accrual_Process_Data] PRIMARY KEY CLUSTERED ([Vacation_Accrual_Processed_Data_Id] ASC)         
) ON [PRIMARY];
GO

ALTER TABLE [CapsPay].[Vacation_Accrual_Process_Data]
ADD CONSTRAINT [FK_Vacation_Accrual_Process_Data_Vacation_Accrual_Employee_Id_Vacation_Accrual_Employee]
FOREIGN KEY ([Vacation_Accrual_Employee_Id]) REFERENCES [CapsPay].[Vacation_Accrual_Employee] ([Vacation_Accrual_Employee_Id]);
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
			Vacation_Accrual_Processed_Data_Void_From_Id,
            Calc_Rate,
            Band,
            Cap_Hours,
            Flat_Units,
			Vacation_Balance,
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
			dd.Vacation_Accrual_Processed_Data_Void_From_Id,
            dd.Calc_Rate,
            dd.Band,
            dd.Cap_Hours,
            dd.Flat_Units,
			dd.Vacation_Balance,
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
					OR ISNULL(id.Vacation_Accrual_Processed_Data_Void_From_Id, 0) != ISNULL(dd.Vacation_Accrual_Processed_Data_Void_From_Id, 0)
                    OR ISNULL(id.Calc_Rate, 0) != ISNULL(dd.Calc_Rate, 0)
                    OR ISNULL(id.Band, 0) != ISNULL(dd.Band, 0)
                    OR ISNULL(id.Cap_Hours, 0) != ISNULL(dd.Cap_Hours, 0)
                    OR ISNULL(id.Flat_Units, 0) != ISNULL(dd.Flat_Units, 0)
					OR ISNULL(id.Vacation_Balance, 0) != ISNULL(dd.Vacation_Balance, 0)
                    OR ISNULL(id.Is_Eligible, 0) != ISNULL(dd.Is_Eligible, 0)
                    OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
                    OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
                    OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
                    OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
                    OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
                );
    END;
GO