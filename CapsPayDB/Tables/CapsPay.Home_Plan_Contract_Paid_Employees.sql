SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE CapsPay.Home_Plan_Contract_Paid_Employees
    (
        Home_Plan_Contract_Paid_Employee_Id INT      IDENTITY(1, 1) NOT FOR REPLICATION,
        Eor_Employee_Id                     INT      NOT NULL,
        Union_Local_Id                      INT      NOT NULL,
        Contract_Id                         INT      NOT NULL,
        Is_Deleted                          BIT      NOT NULL
            CONSTRAINT DF_Home_Plan_Contract_Paid_Employees_Is_Deleted
                DEFAULT ((0)),
        Created_On                          DATETIME NOT NULL
            CONSTRAINT DF_Home_Plan_Contract_Paid_Employees_Created_On
                DEFAULT ((GETDATE())),
        Created_By                          INT      NOT NULL,
        Updated_On                          DATETIME NULL,
        Updated_By                          INT
            CONSTRAINT PK_Home_Plan_Contract_Paid_Employees
            PRIMARY KEY (Home_Plan_Contract_Paid_Employee_Id) ON [PRIMARY]
    );
GO

CREATE INDEX IX_Home_Plan_Contract_Paid_Employees_Eor_Employee_Id_Union_Local_Id_Is_Deleted
    ON CapsPay.Home_Plan_Contract_Paid_Employees (Eor_Employee_Id, Union_Local_Id, Is_Deleted);
GO


