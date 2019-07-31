CREATE PROCEDURE CapsPay.usp_checkstub_employee_details_fms
@P_Check_Number BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

    CREATE TABLE #tmp_results
        (
            checkNumber BIGINT ,
            eorId TINYINT ,
            ssn VARCHAR(15) ,
            payDate DATE ,
            clientId INT ,
            projectId INT ,
            updatedBy BIGINT ,
            firstName VARCHAR(50) ,
            lastName VARCHAR(50) ,
            workStartDate DATE ,
            workEndDate DATE ,
            taxYear SMALLINT ,
            checkAmount DECIMAL(18, 2) ,
            isVoided VARCHAR(10) ,
            employeeId BIGINT ,
            paySheetId BIGINT
        );


    IF ( @P_Check_Number IS NOT NULL )
        BEGIN
            INSERT INTO #tmp_results
                        SELECT   ps.Check_Number AS checkNumber ,
                                 ig.Eor_Id AS eorId ,
                                 ps.Ssn AS ssn ,
                                 ps.Pay_Date AS payDate ,
                                 ig.Client_Id AS clientId ,
                                 ig.Project_Id AS projectId ,
                                 ps.Updated_By AS updatedBy ,
                                 ps.First_Name AS firstName ,
                                 ps.Last_Name AS lastName ,
                                 MIN(tcg.Work_Start_Date) AS workStartDate ,
                                 MAX(tcg.Work_End_Date) AS workEndDate ,
                                 YEAR(ps.Pay_Date) AS taxYear ,
                                 ps.Net_Amount AS checkAmount ,
                                 IIF(pp.Payment_Status = 'V', 'true', 'false') AS isVoided ,
                                 ps.Eor_Employee_Id AS employeeId ,
                                 ps.Pay_Sheet_Id AS paySheetId
                        FROM     CapsPay.Pr_Invoice_Group ig
                                 INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                 INNER JOIN CapsPay.Tc_Timecard_Header AS tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                 INNER JOIN CapsPay.Tc_Timecard_Gross AS tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                 INNER JOIN CapsPay.Ps_Payment pp ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                        WHERE    ps.file_reference_id IS NULL
                                 AND ig.Is_Checks_Printed = 1
                                 AND ps.Is_Deleted = 0
                                 AND ig.Is_Deleted = 0
                                 AND tch.Is_Deleted = 0
                                 AND tcg.Is_Deleted = 0
                                 AND pp.Is_Deleted = 0
                                 AND ps.Check_Number = @P_Check_Number
                        GROUP BY ps.Check_Number ,
                                 ig.Eor_Id ,
                                 ps.Ssn ,
                                 ps.Pay_Date ,
                                 ig.Client_Id ,
                                 ig.Project_Id ,
                                 ps.Updated_By ,
                                 ps.First_Name ,
                                 ps.Last_Name ,
                                 YEAR(ps.Pay_Date) ,
                                 ps.Net_Amount ,
                                 IIF(pp.Payment_Status = 'V', 'true', 'false') ,
                                 ps.Eor_Employee_Id ,
                                 ps.Pay_Sheet_Id;
        END;
    ELSE
        BEGIN
            INSERT INTO #tmp_results
                        SELECT DISTINCT TOP 10000 ps.Check_Number AS checkNumber ,
                               ig.Eor_Id AS eorId ,
                               ps.Ssn AS ssn ,
                               ps.Pay_Date AS payDate ,
                               ig.Client_Id AS clientId ,
                               ig.Project_Id AS projectId ,
                               ps.Updated_By AS updatedBy ,
                               ps.First_Name AS firstName ,
                               ps.Last_Name AS lastName ,
                               CONVERT(DATE, NULL) AS workStartDate ,
                               CONVERT(DATE, NULL) AS workEndDate ,
                               YEAR(ps.Pay_Date) AS taxYear ,
                               ps.Net_Amount AS checkAmount ,
                               IIF(pp.Payment_Status = 'V', 'true', 'false') AS isVoided ,
                               ps.Eor_Employee_Id AS employeeId ,
                               ps.Pay_Sheet_Id AS paySheetId
                        FROM   CapsPay.Pr_Invoice_Group ig
                               INNER JOIN CapsPay.Ps_Pay_Sheet AS ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                               INNER JOIN CapsPay.Ps_Payment pp ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                        WHERE  ps.file_reference_id IS NULL
                               AND ig.Is_Checks_Printed = 1
                               AND ps.Is_Deleted = 0
                               AND ig.Is_Deleted = 0
                               AND pp.Is_Deleted = 0;

            UPDATE rs
            SET    rs.workStartDate = a.Work_Start_Date ,
                   rs.workEndDate = a.Work_End_Date
            FROM   #tmp_results rs
                   JOIN (   SELECT   res.paySheetId ,
                                     MIN(tcg.Work_Start_Date) AS Work_Start_Date ,
                                     MAX(tcg.Work_End_Date) AS Work_End_Date
                            FROM     #tmp_results res
                                     JOIN CapsPay.Tc_Timecard_Header tch ON res.paySheetId = tch.Pay_Sheet_Id
                                                                            AND tch.Is_Deleted = 0
                                     JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                           AND tcg.Is_Deleted = 0
                            GROUP BY res.paySheetId
                        ) AS a ON a.paySheetId = rs.paySheetId;

        END;

		SELECT * FROM #tmp_results

    IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;
END;