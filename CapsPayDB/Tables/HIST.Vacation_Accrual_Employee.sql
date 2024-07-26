CREATE TABLE HIST.Vacation_Accrual_Employee
    (
        Vacation_Accrual_Employee_Id INT,
        Eor_Employee_Id              INT            NOT NULL,
        Client_Id                    INT            NOT NULL,
        Last_Paysheet_Id             BIGINT         NOT NULL,
        Hire_Date       DATE           NOT NULL,
        Worked_Hours                 DECIMAL(18, 6) NOT NULL
            DEFAULT ((0.00)),
        Vacation_Accrued             DECIMAL(18, 6) NOT NULL,
        Vacation_Taken               DECIMAL(18, 6) NOT NULL,
        Paysheet_Hours               DECIMAL(18, 2) NOT NULL,
        Paysheet_Accrued             DECIMAL(18, 2) NOT NULL,
        Paysheet_Taken               DECIMAL(18, 2) NOT NULL,
        Is_Eligible                  BIT            NOT NULL
            DEFAULT ((0)),
        Is_Deleted                   BIT            NOT NULL,
        Updated_By                   INT            NOT NULL,
        Updated_On                   DATETIME       NOT NULL
            DEFAULT ((GETDATE())),
        Record_Inserted_Date         DATETIME       NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Record_Inserted_Date
                DEFAULT ((GETDATE())),
		Is_Exclude_From_Calculation BIT NOT NULL  CONSTRAINT DF_Vacation_Accrual_Employee_Is_Exclude_From_Calculation DEFAULT((0))
    );



