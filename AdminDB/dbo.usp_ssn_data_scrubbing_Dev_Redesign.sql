USE ADMINDB
GO
CREATE PROCEDURE [dbo].[usp_ssn_data_scrubbing_Dev_Redesign]  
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Master empm  
            JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee emp  
                ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id  
        WHERE ISNULL(empm.SSN, '') != ''  
              AND NOT EXISTS  
        (  
            SELECT 1 FROM #EmployeeDetails empd WHERE empm.SSN = empd.SSN  
        )  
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet empm  
  
    
  IF OBJECT_ID('Caps_Pay_Payroll_Dev_Redesign.HIST.Ps_Pay_Sheet') IS NOT NULL  
  BEGIN  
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.HIST.Ps_Pay_Sheet empm  
  END  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Em_Employee_History empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Em_Employee empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.w2_static_2016 empm  
          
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
               empm.First_Name AS First_Name,  
               empm.Last_Name AS Last_Name,  
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
            '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Employee empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Msgs empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Rp_Acaquery empm  
          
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
               empm.Fed_Id,  
               empm.Corp_Name AS First_Name,  
               '' AS Last_Name,  
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Loan_Out_Corp empm  
        WHERE ISNUMERIC(empm.Fed_Id) = 1;  
  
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeMaineW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeMarylandW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
      '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeMichiganW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeMississippiW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeMissouriW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeNorthCarolinaW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeOhioW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeePuertoRicoW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeVirginiaW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.IndemnificationLetter empm  
          
  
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
               empm.TIN,  
               empm.Name,  
               'ETC' AS LastName,  
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.IndemnificationLetter empm  
        WHERE ISNUMERIC(empm.TIN) = 1;  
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeAlabamaW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeArizonaW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeConnecticutW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeConnecticutW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.KrusEmployeeAcknowledgment empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeFederalW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeHawaiiW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeI9 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.AttemptedRegistrationLog empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeIndianaW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeIowaW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeKansasW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeKentuckyW4 empm  
          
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
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.EmployeeLouisianaW4 empm  
          
  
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
               '' AS SSN,  
               empm.FirstName,  
               empm.LastName,  
               '' AS RandomSSN,  
               '' AS Random_First_Name,  
               '' AS Random_Last_Name,  
               GETDATE()  
        FROM ETC.dbo.Employee empm  
  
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
               getdate() as [Created_On]  
        FROM #EmployeeDetails2;  
  
  UPDATE tmp  
  SET tmp.SSN = TRY_CONVERT(INT, tmp.SSN)  
  FROM #EmployeeDetails tmp  
  WHERE TRY_CONVERT(INT, tmp.SSN) IS NOT NULL;  
  
  UPDATE tmp  
  SET tmp.SSN = 123456789  
  FROM #EmployeeDetails tmp  
  WHERE TRY_CONVERT(INT, tmp.SSN) IS NULL;  
  
        -----------------------------------------------------------------------------------------------------------------------      
          UPDATE tmp
        SET tmp.Random_SSN = CONVERT(varchar(10),convert(bigint,RAND()*(899999999-IIF(ISNUMERIC(tmp.ssn)=0,123456789,tmp.SSN))+IIF(ISNUMERIC(tmp.ssn)=0,123456789,tmp.SSN))),
            tmp.Random_First_Name = COALESCE(dbo.ufn_rand_string(IIF(LEN(First_Name)=0,10,LEN(First_Name))), dbo.ufn_rand_string(10)),
            tmp.Random_Last_Name = COALESCE(dbo.ufn_rand_string(IIF(LEN(Last_Name)=0,10,LEN(Last_Name))), dbo.ufn_rand_string(10))
        FROM #EmployeeDetails tmp
 
		UPDATE tmp
        SET tmp.Random_SSN = (convert(bigint,RAND()*(999999999-IIF(LEN(Random_SSN)=0,123456789,Random_SSN)))+IIF(LEN(Random_SSN)=0,123456789,Random_SSN))
        FROM #EmployeeDetails tmp
		WHERE LEN(Random_SSN)<9
 
		UPDATE tmp
        SET tmp.Random_First_Name=dbo.ufn_rand_string(10)
        FROM #EmployeeDetails tmp
		WHERE LEN(Random_First_Name)=0
 
		UPDATE tmp
        SET tmp.Random_Last_Name=dbo.ufn_rand_string(10)
        FROM #EmployeeDetails tmp
		WHERE LEN(Random_Last_Name)=0

		UPDATE empm  
		SET empm.Fed_Id='999999999'  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Loan_Out_Corp empm  
        WHERE ISNUMERIC(empm.Fed_Id) = 0;  
  
        --Eo_Eor_Employee_Master    
        UPDATE ps  
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Employee_Master ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.SSN;  
  
        UPDATE ps  
        SET ps.Fed_Id = CONVERT(VARCHAR(10), empm.Random_SSN),  
			ps.Corp_Name=Random_First_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Eo_Eor_Loan_Out_Corp ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Fed_Id;  
  
  
  
     
        --Ps_Pay_Sheet    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name,  
   ps.Payee=empm.Random_First_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Ps_Pay_Sheet ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
    --Ps_Pay_Sheet_History(Triggers)  
   IF OBJECT_ID('Caps_Pay_Payroll_Dev_Redesign.HIST.Ps_Pay_Sheet') IS NOT NULL  
   BEGIN  
       UPDATE ps  
       SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
           ps.First_Name = empm.Random_First_Name,  
           ps.Last_Name = empm.Random_Last_Name,  
           ps.Payee = empm.Random_First_Name  
       FROM Caps_Pay_Payroll_Dev_Redesign.HIST.Ps_Pay_Sheet ps  
           JOIN #EmployeeDetails empm  
               ON empm.SSN = ps.Ssn;  
   END;  
  
        --Em_Employee_History    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
   ps.Am_Employee_Num  = TRY_CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Em_Employee_History ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        --Em_Employee    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
   ps.Am_Employee_Num  = TRY_CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Em_Employee ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
  
  
        --Vi_Interface_Timecard    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        --w2_static_2016    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.w2_static_2016 ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        --Vi_Interface_Timecard_Deduction    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN) --,ps.First_Name=empm.Random_First_Name,ps.Last_Name=empm.Random_Last_Name    
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Timecard_Deduction ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        --Vi_Interface_Employee    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = ISNULL(LEFT(empm.Random_First_Name, 20), ''),  
            ps.Last_Name = ISNULL(LEFT(empm.Random_Last_Name, 20), '')  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Vi_Interface_Employee ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        --Tc_Timecard_Msgs    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN) --,ps.First_Name=empm.Random_First_Name,ps.Last_Name=empm.Random_Last_Name    
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Tc_Timecard_Msgs ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        --Rp_Acaquery    
        UPDATE ps  
        SET ps.Ssn = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.First_Name = empm.Random_First_Name,  
            ps.Last_Name = empm.Random_Last_Name  
        FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Rp_Acaquery ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.Ssn;  
  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zz_adjustment_tax_pay_year_month;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zzz_treport;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.bmp_payroll_deductions_2017;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.bmp_payroll_deductions_2017_2;  
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.vi_incoming_interface_alternate_scale_rates    
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zzz_ssnvs_results;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zzz_rp_deduction_liability;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zzz_adjustment_employee_w2;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.Zzz_Treport0;  
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.etc_temp_employee_all_eor    
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.etc_temp_employee    
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.etc_temp_project_employee    
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.w2_static_data;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zz_eor_employee_gender;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.w2_external_reporting_item;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zz_adjustment_tax_pay_year_month_004a;  
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.vi_interface_employee    
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.vi_interface_timecard_deduction    
        --truncate table Caps_Pay_Payroll_Dev_Redesign.dbo.vi_interface_timecard    
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zzz_rp_state_deposit;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.dbo.zzz_rp_federal_tax_deposit;  
  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.sui_stats;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.local_stats;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.fui_stats;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.sui_wages;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.ny_sui_wages_ytd;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.sui_601;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.sui_600;  
        TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.zz_tables.sui_wages_ytd;  
  
  
  ---Truncating Temporal Table data--  
   DROP TABLE IF EXISTS #temporal_tables;  
   CREATE TABLE #temporal_tables  
   (  
       id INT IDENTITY(1, 1),  
       name VARCHAR(1000)  
   );  
     
   INSERT INTO #temporal_tables  
   (  
       name  
   )  
   SELECT DISTINCT  
          t.name AS name  
   FROM Caps_Pay_Payroll_Dev_Redesign.sys.tables t  
       JOIN Caps_Pay_Payroll_Dev_Redesign.sys.columns c  
           ON c.object_id = t.object_id  
   WHERE t.history_table_id IS NOT NULL  
         AND c.name = 'ssn';  
     
   DECLARE @total_count INT =  
           (  
               SELECT COUNT(*)FROM #temporal_tables  
           );  
   DECLARE @i INT = 1;  
   DECLARE @name VARCHAR(300);  
   DECLARE @sql NVARCHAR(MAX);  
     
   BEGIN TRY  
       BEGIN TRAN temp;  
     
       WHILE (@i <= @total_count)  
       BEGIN  
     
           SELECT @name = name  
           FROM #temporal_tables  
           WHERE id = @i;  
     
           SET @sql = N'ALTER TABLE Caps_Pay_Payroll_Dev_Redesign.CapsPay.' + @name + N' SET (SYSTEM_VERSIONING = Off)';  
           EXEC sp_executesql @sql;  
     
           SET @sql = N'TRUNCATE TABLE  Caps_Pay_Payroll_Dev_Redesign.HIST.' + @name;  
           EXEC sp_executesql @sql;  
     
           SET @sql  
               = N'ALTER TABLE Caps_Pay_Payroll_Dev_Redesign.CapsPay.' + @name + N' SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE=HIST.' + @name  
                 + N', DATA_CONSISTENCY_CHECK=ON))';  
           EXEC sp_executesql @sql;  
     
     
           SET @i = @i + 1;  
       END;  
     
       COMMIT TRAN temp;  
   END TRY  
   BEGIN CATCH  
       ROLLBACK TRAN temp;  
       THROW;  
   END CATCH;  

					--Truncating Payroll Input Table--
     
	ALTER TABLE [Caps_Pay_Payroll_Dev_Redesign].[CapsPay].[Pa_Batch] DROP CONSTRAINT [FK_Pa_Batch_Payroll_Input_Id_Payroll_Input]

	TRUNCATE TABLE Caps_Pay_Payroll_Dev_Redesign.CapsPay.payroll_input

	ALTER TABLE [Caps_Pay_Payroll_Dev_Redesign].[CapsPay].[Pa_Batch] WITH NOCHECK ADD CONSTRAINT [FK_Pa_Batch_Payroll_Input_Id_Payroll_Input] FOREIGN KEY ([Payroll_Input_Id]) REFERENCES [Caps_Pay_Payroll_Dev_Redesign].[CapsPay].[Payroll_Input] ([Payroll_Input_Id])
     
  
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
            ps.NAME = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)  
        FROM ETC.dbo.EmployeeVirginiaW4 ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.SSN;  
  
        UPDATE ps  
        SET ps.SSN = CONVERT(VARCHAR(10), empm.Random_SSN),  
            ps.NAME = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)  
        FROM ETC.dbo.IndemnificationLetter ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.SSN;  
  
        UPDATE ps  
        SET ps.tin = CONVERT(VARCHAR(10), empm.Random_SSN)  
        FROM ETC.dbo.IndemnificationLetter ps  
            JOIN #EmployeeDetails empm  
                ON empm.SSN = ps.tin;  
  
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
            ps.NAME = LEFT(CONCAT(empm.Random_First_Name, ', ', empm.Random_Last_Name), 45)  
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
  
        UPDATE ps  
        SET ps.FirstName = ISNULL(empm.Random_First_Name, '')  
        FROM ETC.dbo.Employee ps  
            JOIN #EmployeeDetails empm  
                ON empm.First_Name = ps.FirstName;  
  
        UPDATE ps  
        SET ps.LastName = ISNULL(empm.Random_Last_Name, '')  
        FROM ETC.dbo.Employee ps  
            JOIN #EmployeeDetails empm  
                ON empm.Last_Name = ps.LastName;  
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
 THROW;  
    END CATCH;  
  
END;