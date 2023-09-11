CREATE PROCEDURE [dbo].[usp_ssn_data_scrubbing_Test]
WITH RECOMPILE
AS
BEGIN


    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    /**********************************************Queries*************************************************************/
    --SELECT DISTINCT FLOOR(RAND()*(999999999-RAND())+empm.SSN),RIGHT(empm.SSN,4),empm.SSN--,emp.Eor_Employee_Id  
    --FROM CapsPay.Eo_Eor_Employee_Master empm  
    --JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0  
    --WHERE empm.Is_Deleted=0  
    --AND RIGHT(empm.SSN,4) IN ('6515','6510','6547','6569','6500','6111','6888')  
    --AND empm.Last_Name IN ('TESTONE','TESTONEPAI','TESTTHREE','TESTFOUR','TESTFIVE','TESTSIX','TESTSEVEN')  

    --SELECT SCHEMA_NAME(t.schema_id),t.name,c.name  
    --FROM sys.tables t  
    --JOIN sys.columns c ON c.object_id = t.object_id  
    --WHERE c.name='SSN'  
    --ORDER BY 1  

    /**********************************************Queries*************************************************************/


    BEGIN TRY

        --BEGIN TRAN  


        DROP TABLE IF EXISTS #EmployeeDetails;
        CREATE TABLE #EmployeeDetails
        (
            [SSN] VARCHAR(20),
            [First_Name] VARCHAR(500),
            [Last_Name] VARCHAR(500),
            [Random_SSN] VARCHAR(20),
            [Random_First_Name] VARCHAR(500),
            [Random_Last_Name] VARCHAR(500),
            [Created_On] DATETIME
        );

        CREATE INDEX ix_ssn_#EmployeeDetails
        ON #EmployeeDetails (SSN)
        INCLUDE (
                    First_Name,
                    Last_Name,
                    Random_SSN,
                    Random_First_Name,
                    Random_Last_Name
                );

        INSERT INTO #EmployeeDetails
        (
            SSN,
            First_Name,
            Last_Name,
            Random_SSN,
            Random_First_Name,
            Random_Last_Name,
            Created_On
        )
        SELECT DISTINCT
               empm.SSN,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(
                                     BIGINT,
                                     RAND()
                                     * (IIF(emp.Employee_Type_Id = 1, 899999999, 999999999)
                                        - IIF(ISNUMERIC(empm.SSN) = 0, 123456789, empm.SSN)
                                       )
                                     + IIF(ISNUMERIC(empm.SSN) = 0, 123456789, empm.SSN)
                                 )
                      ) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Eo_Eor_Employee_Master empm
            JOIN Caps_Pay_Payroll_Test.CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
        WHERE ISNULL(empm.SSN, '') != ''
              AND NOT EXISTS
        (
            SELECT 1 FROM #EmployeeDetails empd WHERE empm.SSN = empd.SSN
        )
              AND ISNULL(empm.SSN, '') NOT IN ( '987654321', '123121234' )
              AND ISNULL(empm.Last_Name, '') != 'test';
        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(
                                     BIGINT,
                                     RAND() * (IIF(empm.Employee_Type_Id = 1, 899999999, 999999999) - empm.Ssn) + empm.Ssn
                                 )
                      ) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Ps_Pay_Sheet empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(BIGINT, RAND() * (IIF(empm.Is_Corp_Ind = 0, 899999999, 999999999) - empm.Ssn) + empm.Ssn)
                      ) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Em_Employee_History empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(BIGINT, RAND() * (IIF(empm.Is_Corp_Ind = 0, 899999999, 999999999) - empm.Ssn) + empm.Ssn)
                      ) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Em_Employee empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(
                                     BIGINT,
                                     FLOOR(RAND() * (899999999 - CONVERT(BIGINT, empm.Ssn)) + CONVERT(BIGINT, empm.Ssn))
                                 )
                      ) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Vi_Interface_Timecard empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.ssn,
               empm.first_name,
               empm.last_name,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.ssn) + empm.ssn)) AS RandomSSN,
               LAG(empm.first_name) OVER (ORDER BY empm.first_name) AS Random_First_Name,
               LAG(empm.last_name) OVER (ORDER BY empm.first_name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.w2_static_2016 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               'Caps' AS First_Name,
               'Test' AS Last_Name,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.Ssn) + empm.Ssn)) AS RandomSSN,
               'Caps' AS Random_First_Name,
               'Test' AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Vi_Interface_Timecard_Deduction empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(
                                     BIGINT,
                                     RAND() * (IIF(empm.Employee_Type = 'W2', 899999999, 999999999) - empm.Ssn) + empm.Ssn
                                 )
                      ) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Vi_Interface_Employee empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               'Caps' AS First_Name,
               'Test' AS Last_Name,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               'Caps' AS Random_First_Name,
               'Test' AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Tc_Timecard_Msgs empm
        WHERE ISNUMERIC(empm.SSN) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.Ssn,
               empm.First_Name,
               empm.Last_Name,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.Ssn) + empm.Ssn)) AS RandomSSN,
               LAG(empm.First_Name) OVER (ORDER BY empm.First_Name) AS Random_First_Name,
               LAG(empm.Last_Name) OVER (ORDER BY empm.First_Name) AS Random_Last_Name,
               GETDATE()
        FROM Caps_Pay_Payroll_Test.CapsPay.Rp_Acaquery empm
        WHERE ISNUMERIC(empm.Ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeMaineW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeMarylandW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeMichiganW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeMississippiW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeMissouriW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeNorthCarolinaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeOhioW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.EmployeeName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.EmployeeName) OVER (ORDER BY empm.EmployeeName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeePuertoRicoW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  
        -------------------------------------------------------  
        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.Name,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.Name) OVER (ORDER BY empm.Name) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeVirginiaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.Name,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.Name) OVER (ORDER BY empm.Name) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.IndemnificationLetter empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeAlabamaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeArizonaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeConnecticutW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeConnecticutW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.EmployeeName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.EmployeeName) OVER (ORDER BY empm.EmployeeName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.KrusEmployeeAcknowledgment empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeFederalW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeHawaiiW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeI9 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               'Test',
               'ETC' AS LastName,
               CONVERT(
                          VARCHAR(10),
                          CONVERT(
                                     BIGINT,
                                     FLOOR(RAND() * (899999999 - CONVERT(BIGINT, empm.SSN)) + CONVERT(BIGINT, empm.SSN))
                                 )
                      ) AS RandomSSN,
               'Test' AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.AttemptedRegistrationLog empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeIndianaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeIowaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeKansasW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FullName,
               'ETC' AS LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FullName) OVER (ORDER BY empm.FullName) AS Random_First_Name,
               'ETC' AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeKentuckyW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               empm.SSN,
               empm.FirstName,
               empm.LastName,
               CONVERT(VARCHAR(10), CONVERT(BIGINT, RAND() * (899999999 - empm.SSN) + empm.SSN)) AS RandomSSN,
               LAG(empm.FirstName) OVER (ORDER BY empm.FirstName) AS Random_First_Name,
               LAG(empm.LastName) OVER (ORDER BY empm.FirstName) AS Random_Last_Name,
               GETDATE()
        FROM ETC.dbo.EmployeeLouisianaW4 empm
        WHERE ISNUMERIC(empm.ssn) = 1;
        --AND NOT EXISTS(SELECT 1 FROM #EmployeeDetails empd WHERE empm.Ssn=empd.SSN);  

        DROP TABLE IF EXISTS #EmployeeDetails2;

        SELECT *
        INTO #EmployeeDetails2
        FROM #EmployeeDetails;

        TRUNCATE TABLE #EmployeeDetails;

        INSERT INTO #EmployeeDetails
        (
            [SSN],
            [First_Name],
            [Last_Name],
            [Random_SSN],
            [Random_First_Name],
            [Random_Last_Name],
            [Created_On]
        )
        SELECT DISTINCT
               [SSN],
               [First_Name],
               [Last_Name],
               [Random_SSN],
               [Random_First_Name],
               [Random_Last_Name],
               [Created_On]
        FROM #EmployeeDetails2;

        -----------------------------------------------------------------------------------------------------------------------  
        UPDATE tmp
        SET tmp.Random_SSN = COALESCE(tmp.Random_SSN, ''),
            tmp.Random_First_Name = COALESCE(Random_First_Name, ''),
            tmp.Random_Last_Name = COALESCE(Random_Last_Name, '')
        FROM #EmployeeDetails tmp;

        --Eo_Eor_Employee_Master  
        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = empm.Random_First_Name,
            ps.Last_Name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.Eo_Eor_Employee_Master ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        --Eo_Eor_Employee_Master_History
        BEGIN
            ALTER TABLE Caps_Pay_Payroll_Test.HIST.Eo_Eor_Employee_Master SET (SYSTEM_VERSIONING = OFF);
            UPDATE ps
            SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
                ps.First_Name = empm.Random_First_Name,
                ps.Last_Name = empm.Random_Last_Name
            FROM Caps_Pay_Payroll_Test.HIST.Eo_Eor_Employee_Master ps
                JOIN #EmployeeDetails empm
                    ON empm.SSN = ps.SSN;
            ALTER TABLE Caps_Pay_Payroll_Test.HIST.Eo_Eor_Employee_Master SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE=HIST.Eo_Eor_Employee_Master, DATA_CONSISTENCY_CHECK=ON));
        END;

        --Ps_Pay_Sheet  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = empm.Random_First_Name,
            ps.Last_Name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.Ps_Pay_Sheet ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        --Em_Employee_History  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = empm.Random_First_Name,
            ps.Last_Name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.Em_Employee_History ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        --Em_Employee  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = empm.Random_First_Name,
            ps.Last_Name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.Em_Employee ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        --Em_Employee_Temporal_History   
        IF OBJECT_ID(N'Caps_Pay_Payroll_Test.HIST.Em_Employee') IS NOT NULL
        BEGIN
            ALTER TABLE Caps_Pay_Payroll_Test.HIST.Em_Employee SET (SYSTEM_VERSIONING = OFF);
            UPDATE ps
            SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
                ps.First_Name = empm.Random_First_Name,
                ps.Last_Name = empm.Random_Last_Name
            FROM Caps_Pay_Payroll_Test.HIST.Em_Employee ps
                JOIN #EmployeeDetails empm
                    ON empm.SSN = ps.Ssn;
            ALTER TABLE Caps_Pay_Payroll_Test.HIST.Em_Employee SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE=HIST.Em_Employee, DATA_CONSISTENCY_CHECK=ON));
        END;

        --Vi_Interface_Timecard  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = empm.Random_First_Name,
            ps.Last_Name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.Vi_Interface_Timecard ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        --w2_static_2016  
        UPDATE ps
        SET ps.ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.first_name = empm.Random_First_Name,
            ps.last_name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.w2_static_2016 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.ssn;

        --Vi_Interface_Timecard_Deduction  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN) --,ps.First_Name=empm.Random_First_Name,ps.Last_Name=empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Test.CapsPay.Vi_Interface_Timecard_Deduction ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        --Vi_Interface_Employee  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = ISNULL(LEFT(empm.Random_First_Name, 20), ''),
            ps.Last_Name = ISNULL(LEFT(empm.Random_Last_Name, 20), '')
        FROM Caps_Pay_Payroll_Test.CapsPay.Vi_Interface_Employee ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        --Tc_Timecard_Msgs  
        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN) --,ps.First_Name=empm.Random_First_Name,ps.Last_Name=empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Test.CapsPay.Tc_Timecard_Msgs ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        --Rp_Acaquery  
        UPDATE ps
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.First_Name = empm.Random_First_Name,
            ps.Last_Name = empm.Random_Last_Name
        FROM Caps_Pay_Payroll_Test.CapsPay.Rp_Acaquery ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.Ssn;

        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zz_adjustment_tax_pay_year_month;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zzz_treport;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.bmp_payroll_deductions_2017;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.bmp_payroll_deductions_2017_2;
        --truncate table Caps_Pay_Payroll_Test.dbo.vi_incoming_interface_alternate_scale_rates  
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zzz_ssnvs_results;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zzz_rp_deduction_liability;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zzz_adjustment_employee_w2;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.Zzz_Treport0;
        --truncate table Caps_Pay_Payroll_Test.dbo.etc_temp_employee_all_eor  
        --truncate table Caps_Pay_Payroll_Test.dbo.etc_temp_employee  
        --truncate table Caps_Pay_Payroll_Test.dbo.etc_temp_project_employee  
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.w2_static_data;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zz_eor_employee_gender;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.w2_external_reporting_item;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zz_adjustment_tax_pay_year_month_004a;
        --truncate table Caps_Pay_Payroll_Test.dbo.vi_interface_employee  
        --truncate table Caps_Pay_Payroll_Test.dbo.vi_interface_timecard_deduction  
        --truncate table Caps_Pay_Payroll_Test.dbo.vi_interface_timecard  
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zzz_rp_state_deposit;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.dbo.zzz_rp_federal_tax_deposit;

        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.sui_stats;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.local_stats;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.fui_stats;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.sui_wages;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.ny_sui_wages_ytd;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.sui_601;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.sui_600;
        TRUNCATE TABLE Caps_Pay_Payroll_Test.zz_tables.sui_wages_ytd;

        ----------------------------------------------------------------------------------------------------  
        -------------------------------------ETC Tables-----------------------------------------------------  
        ----------------------------------------------------------------------------------------------------  
        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = empm.Random_First_Name,
            ps.LastName = empm.Random_Last_Name
        FROM ETC.dbo.EmployeeMaineW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeMarylandW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = empm.Random_First_Name,
            ps.LastName = empm.Random_Last_Name
        FROM ETC.dbo.EmployeeMichiganW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeMississippiW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeMissouriW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = empm.Random_First_Name,
            ps.LastName = empm.Random_Last_Name
        FROM ETC.dbo.EmployeeNorthCarolinaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeOhioW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.EmployeeName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeePuertoRicoW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.Name = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeVirginiaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.Name = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.IndemnificationLetter ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeAlabamaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeArizonaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = empm.Random_First_Name,
            ps.LastName = empm.Random_Last_Name
        FROM ETC.dbo.EmployeeConnecticutW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = empm.Random_First_Name,
            ps.LastName = empm.Random_Last_Name
        FROM ETC.dbo.EmployeeDcW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.EmployeeName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.KrusEmployeeAcknowledgment ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = ISNULL(empm.Random_First_Name, ''),
            ps.LastName = ISNULL(empm.Random_Last_Name, '')
        FROM ETC.dbo.EmployeeFederalW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeHawaiiW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = ISNULL(empm.Random_First_Name, ''),
            ps.LastName = ISNULL(empm.Random_Last_Name, '')
        FROM ETC.dbo.EmployeeI9 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.Name = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)
        FROM ETC.dbo.EmployeeIllinoisW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN)
        FROM ETC.dbo.AttemptedRegistrationLog ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = ISNULL(LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45), '')
        FROM ETC.dbo.EmployeeIndianaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = ISNULL(LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45), '')
        FROM ETC.dbo.EmployeeIowaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = ISNULL(empm.Random_First_Name, ''),
            ps.LastName = ISNULL(empm.Random_Last_Name, '')
        FROM ETC.dbo.EmployeeKansasW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FullName = ISNULL(LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45), '')
        FROM ETC.dbo.EmployeeKentuckyW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;

        UPDATE ps
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),
            ps.FirstName = ISNULL(empm.Random_First_Name, ''),
            ps.LastName = ISNULL(empm.Random_Last_Name, '')
        FROM ETC.dbo.EmployeeLouisianaW4 ps
            JOIN #EmployeeDetails empm
                ON empm.SSN = ps.SSN;
        ----------------------------------------------------------------------------------------------------  
        -------------------------------------ETC Tables-----------------------------------------------------  
        ----------------------------------------------------------------------------------------------------  
        TRUNCATE TABLE #EmployeeDetails;
        DROP TABLE IF EXISTS #EmployeeDetails;
    --COMMIT TRAN;  

    END TRY
    BEGIN CATCH
        TRUNCATE TABLE #EmployeeDetails;
        DROP TABLE IF EXISTS #EmployeeDetails;
    --ROLLBACK TRAN;  
    END CATCH;

END;