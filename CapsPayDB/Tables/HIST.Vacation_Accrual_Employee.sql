CREATE TABLE HIST.Vacation_Accrual_Employee
    (
        Vacation_Accrual_Employee_Id INT            IDENTITY(1, 1) PRIMARY KEY,
        Eor_Employee_Id              INT            NOT NULL,
        Client_Id                    INT            NOT NULL,
        Last_Paysheet_Id             BIGINT         NOT NULL,
        Client_Date_Of_Joining       DATE           NOT NULL,
        Current_Hours                DECIMAL(18, 6) NOT NULL
            DEFAULT ((0.00)),
        Current_Accrued              DECIMAL(18, 6) NOT NULL,
        Current_Taken                DECIMAL(18, 6) NOT NULL,
		Previous_Balance             DECIMAL(18, 6) NOT NULL,
        Is_Eligible                  BIT            NOT NULL
            DEFAULT ((0)),
        Is_Deleted                   BIT            NOT NULL
          CONSTRAINT DF_Vacation_Accrual_Employee_Is_Deleted  DEFAULT ((0)),
        Updated_By                   INT            NOT NULL,
        Updated_On                   DATETIME       NOT NULL
            DEFAULT ((GETDATE())),
        Record_Inserted_Date       DATETIME     NOT NULL
            CONSTRAINT DF_Vacation_Accrual_Employee_Record_Inserted_Date
                DEFAULT ((GETDATE()))
    );
