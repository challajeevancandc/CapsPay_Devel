CREATE TABLE CapsPay.Vacation_Accrual_Employee
    (
        Vacation_Accrual_Employee_Id INT            IDENTITY(1, 1) PRIMARY KEY,
        Eor_Employee_Id              INT            NOT NULL,
        Client_Id                    INT            NOT NULL,
        Last_Paysheet_Id             BIGINT         NOT NULL,
        Client_Date_Of_Joining       DATE           NOT NULL,
        Current_Hours                DECIMAL(18, 6) NOT NULL CONSTRAINT DF_Vacation_Accrual_Employee_Current_Hours DEFAULT ((0.00)),
        Current_Accrued              DECIMAL(18, 6) NOT NULL CONSTRAINT DF_Vacation_Accrual_Employee_Current_Accrued DEFAULT ((0.00)),
        Current_Taken                DECIMAL(18, 6) NOT NULL CONSTRAINT DF_Vacation_Accrual_Employee_Current_Taken DEFAULT ((0.00)),		
        Previous_Balance             DECIMAL (18, 6) NOT NULL CONSTRAINT DF_Vacation_Accrual_Employee_Previous_Balance DEFAULT ((0.00)),
        Is_Eligible                  BIT            NOT NULL  CONSTRAINT DF_Vacation_Accrual_Employee_Is_Eligible DEFAULT ((0.00)),
        Is_Deleted                   BIT            NOT NULL  CONSTRAINT DF_Vacation_Accrual_Employee_Is_Deleted DEFAULT ((0)),
        Updated_By                   INT            NOT NULL,
        Updated_On                   DATETIME       NOT NULL CONSTRAINT DF_Vacation_Accrual_Employee_Updated_On DEFAULT ((GETDATE()))
    );

SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TRIGGER [CapsPay].[Vacation_Accrual_History]
ON CapsPay.Vacation_Accrual_Employee
AFTER UPDATE
AS
    BEGIN
        INSERT INTO HIST.Vacation_Accrual_Employee
            (
                Vacation_Accrual_Employee_Id,
                Eor_Employee_Id,
                Client_Id,
                Last_Paysheet_Id,
                Client_Date_Of_Joining,
                Current_Hours,
                Current_Accrued,
                Current_Taken,
				Previous_Balance,
                Is_Eligible,
                Is_Deleted,
                Updated_By,
                Updated_On
            )
                    SELECT
                            dd.Vacation_Accrual_Employee_Id,
                            dd.Eor_Employee_Id,
                            dd.Client_Id,
                            dd.Last_Paysheet_Id,
                            dd.Client_Date_Of_Joining,
                            dd.Current_Hours,
                            dd.Current_Accrued,
                            dd.Current_Taken,
							dd.Previous_Balance,
                            dd.Is_Eligible,
                            dd.Is_Deleted,
                            dd.Updated_By,
                            dd.Updated_On
                    FROM
                            Inserted id
                        INNER JOIN
                            Deleted  dd
                                ON dd.Vacation_Accrual_Employee_Id = id.Vacation_Accrual_Employee_Id
                    WHERE
                            (
                                ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
                                OR  ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
                                OR  ISNULL(id.Last_Paysheet_Id, 0) != ISNULL(dd.Last_Paysheet_Id, 0)
                                OR  ISNULL(id.Client_Date_Of_Joining, '') != ISNULL(dd.Client_Date_Of_Joining, '')
                                OR  ISNULL(id.Current_Hours, 0) != ISNULL(dd.Current_Hours, 0)
                                OR  ISNULL(id.Current_Accrued, 0) != ISNULL(dd.Current_Accrued, 0)
                                OR  ISNULL(id.Current_Taken, 0) != ISNULL(dd.Current_Taken, 0)
                                OR  ISNULL(id.Previous_Balance, 0) != ISNULL(dd.Previous_Balance, 0)
                                OR  ISNULL(id.Is_Eligible, 0) != ISNULL(dd.Is_Eligible, 0)
                                OR  ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
                                OR  ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
                                OR  ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, 0)
                            );
    END;


