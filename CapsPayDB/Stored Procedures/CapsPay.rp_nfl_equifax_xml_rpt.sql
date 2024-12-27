SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [Capspay].[rp_nfl_equifax_xml_rpt]
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

-- PAYROLL/EMPLOYEE INFORMATION

--exec [Capspay].[rp_nfl_equifax_xml_rpt]

--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#payrolldata') IS NOT NULL
DROP TABLE #payrolldata
IF OBJECT_ID('tempdb..#employeedata') IS NOT NULL
DROP TABLE #employeedata
IF OBJECT_ID('tempdb..#finaldata') IS NOT NULL
DROP TABLE #finaldata

create table #payrolldata
(
	COCODE varchar(20)
	,SSN varchar(20)
	,FEIN varchar(20)
	,PayrollSystemID  varchar(20)
	,PayDate date
	,PayPeriodStartDate date
	,PayPeriodEndDate date
	,PayRate decimal(18,2)
	,PayType varchar(20)
	,PayCycleFrequency varchar(20)
	,CompensationType varchar(20)
	,AdjustmentKey varchar(20)
	,HoursWorked varchar(20)
	,GrossPay decimal(18,2)
	,NetPay decimal(18,2)
	,Invoice varchar(20)
)

create table #employeedata
(
	COCODE varchar(20)
	,SSN varchar(20)
	,FEIN varchar(20)
	,EmployeeID varchar(10)
	,CurrentStatus varchar(20)
	,OriginalHireDate varchar(10)
	,MostRecentHireDate varchar(10)
	,MostRecentStartDate varchar(10)
	,TerminationDate varchar(10)
	,FirstName varchar(100)
	,LastName varchar(100)
	,MiddleName varchar(100)
	,PayRate decimal(18,2)
	,PayType varchar(20)
	,PayCycleFrequency varchar(20)
	,HomeAddressLine1 varchar(100)
	,HomeAddressLine2 varchar(100)
	,HomeAddressCity varchar(100)
	,HomeAddressState varchar(100)
	,HomeAddressZIP varchar(100)
	,HomeAddressCountry varchar(100)
	,NotificationEmail varchar(100)
	,DateOfBirth varchar(10)
	,Gender varchar(20)
	,UnionAffiliation varchar(20)
	,EmployeeClassCode varchar(20)
	,EmployeeClassLabel varchar(20)
	,ACAEmployeeDesignationCode varchar(20)
	,ACAEmployeeCategoryCode varchar(20)
	,ACAPayTypeClassificationCode varchar(20)
	,JobTitle varchar(100)
)

insert into #payrolldata (
	COCODE
	,SSN
	,FEIN
	,PayrollSystemID
	,PayDate
	,PayPeriodStartDate
	,PayPeriodEndDate
	,PayRate
	,PayType
	,PayCycleFrequency
	,CompensationType
	,AdjustmentKey
	,HoursWorked
	,GrossPay
	,NetPay
	,Invoice 
)
exec [Capspay].[rp_nfl_equifax_payroll_rpt]

insert into #employeedata (
	COCODE
	,SSN
	,FEIN
	,EmployeeID
	,CurrentStatus
	,OriginalHireDate
	,MostRecentHireDate
	,MostRecentStartDate
	,TerminationDate
	,FirstName
	,LastName
	,MiddleName
	,PayRate
	,PayType
	,PayCycleFrequency
	,HomeAddressLine1
	,HomeAddressLine2
	,HomeAddressCity
	,HomeAddressState
	,HomeAddressZIP
	,HomeAddressCountry
	,NotificationEmail
	,DateOfBirth
	,Gender
	,UnionAffiliation
	,EmployeeClassCode
	,EmployeeClassLabel
	,ACAEmployeeDesignationCode
	,ACAEmployeeCategoryCode
	,ACAPayTypeClassificationCode
	,JobTitle 
)
exec [Capspay].[rp_nfl_equifax_employee_rpt]

--testing
select * from #payrolldata
select * from #employeedata


-- FINAL QUERY

SELECT
	payroll.Invoice
	,payroll.PayDate
	,emp.LastName +  ', ' + emp.FirstName + ' ' + emp.MiddleName as 'Employee Name'
	,emp.HomeAddressLine1 as 'Employee Address'
	,emp.HomeAddressLine2 as 'Address Line 2'
	,emp.HomeAddressCity as 'City'
	,emp.HomeAddressState as 'Ste'
	,emp.HomeAddressZIP as 'Zip Code'
	,emp.ssn as 'SSN'
	,emp.PayType
	,emp.PayRate
--INTO #finaldata
FROM
	#employeedata emp
JOIN #payrolldata payroll ON emp.SSN = payroll.SSN



--Droping Temp Tabels 
IF OBJECT_ID('tempdb..#payrolldata') IS NOT NULL
DROP TABLE #payrolldata
IF OBJECT_ID('tempdb..#employeedata') IS NOT NULL
DROP TABLE #employeedata
IF OBJECT_ID('tempdb..#finaldata') IS NOT NULL
DROP TABLE #finaldata


End