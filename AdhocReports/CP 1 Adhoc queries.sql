------------------payroll details------------
SELECT TOP 20 --297972
       *
FROM CapsPay.Payroll_Input
WHERE Is_Deleted = 0
      AND Payroll_Input_Type = 'SaveTimecard'
ORDER BY 1 DESC;

SELECT TOP 20
       *
FROM CapsPay.Payroll_Input
WHERE Is_Deleted = 0
      AND Payroll_Input LIKE '%1636513%'
ORDER BY 1 DESC;

SELECT TOP 20
       *
FROM CapsPay.Payroll_Input
WHERE Is_Deleted = 0
      AND Payroll_Input_Sent LIKE '%%'
ORDER BY 1 DESC;


DECLARE @P_Payroll_Input_Id INT = 298069;
SELECT Payroll_Input,
       ISNULL(JSON_VALUE(Payroll_Input, '$.batchId'), 0) AS batchId,
       JSON_VALUE(Payroll_Input, '$.tcPayrollInput.timecards[0].projectId') AS projectId,
       Payroll_Input_Type,
       @P_Payroll_Input_Id AS Payroll_Input_Id
FROM CapsPay.Payroll_Input
WHERE Payroll_Input_Id = @P_Payroll_Input_Id;


--validation CHECK SP---------
--	CapsPay.usp_process_payroll_validation_timecards 83542,null,null  
---CapsPay.usp_process_payroll_timecards_new 83542,null,null 

------------------------timecard header details---------------

SELECT TOP 222
       *
FROM CapsPay.Cl_Client
WHERE project_id = 123
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Cl_Project
WHERE Project_Id = 123
      AND Is_Deleted = 0;

SELECT TOP 222
       *
FROM CapsPay.Pa_Batch
WHERE Is_Deleted = 0
      AND Batch_Id = 123;

SELECT Batch_Id,
       *
FROM CapsPay.Tc_Timecard_Header
WHERE Timecard_Header_Id = 10390011
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Tc_Timecard_Day
WHERE Timecard_Header_Id = 10390011
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Tc_Timecard_Gross
WHERE Timecard_Header_Id = 10390011
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Tc_Expense
WHERE Timecard_Header_Id = 10390011
      AND Is_Deleted = 0;

-----------------eor empoloyee quries---------------

SELECT *
FROM CapsPay.Eo_Eor_Employee
WHERE Eor_Employee_Id = 1959065
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Em_Employee
WHERE Eor_Employee_Id = 1959065
      AND Is_Deleted = 0;


SELECT *
FROM CapsPay.Em_Project_Employee
WHERE Employee_Id = 2415124
      AND Is_Deleted = 0
      AND Project_Employee_Id IN ( 4170845, 4170445 );

---------------------------------------occupdation details-------------------------


SELECT *
FROM CapsPay.Em_Occupation
WHERE Occupation_Id = 4663330
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Ax_Union_Local
WHERE Union_Id = 123
      AND Is_Deleted = 0;

SELECT TOP 222
       *
FROM CapsPay.Hg_Schedule_Occupation
WHERE Description = 'FOREIGN'
      AND Is_Deleted = 0;

---------------------------------------location details-------------------------


SELECT TOP 222
       Is_Hide_On_External,
       *
FROM CapsPay.Su_Location
WHERE Location_Id = 30
      AND Is_Deleted = 0;

SELECT *
FROM CapsPay.Cl_Project_Location
WHERE Project_Location_Id = 123
      AND Is_Deleted = 0;
