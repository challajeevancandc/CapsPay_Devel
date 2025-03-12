/*
1941
*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30

SELECT 'external(payroll input)' AS category,Payroll_Input_Source,Payroll_Input_Type,Exception,COUNT(*) AS c
FROM capspay.payroll_input
WHERE Exception IS NOT NULL
AND Exception NOT LIKE '%Invalid%SSN%'
AND Exception NOT LIKE '%Invalid User%'
AND Exception NOT LIKE '%already used%'
AND Exception NOT LIKE '%Unauthorized%'
AND Exception NOT LIKE '%is not matching%'
AND Exception NOT LIKE '%location is used%'
AND Exception NOT LIKE '%Client is Inactive%'
AND Exception NOT LIKE '%is a required field%'
AND Exception NOT LIKE '%Invalid Client User%'
AND Exception NOT LIKE '%no timecards were found%'
AND Exception NOT LIKE '%Invalid Project Location %'
AND Exception NOT LIKE '%Batch is not in Open status%'
AND Exception NOT LIKE '%Not able to geocode address%'
AND Exception NOT LIKE '%Invalid bank routing number%'
AND Exception NOT LIKE '%BankAccount Number is Invalid%'
AND Exception NOT LIKE '%Job number cannot be duplicated%'
AND Exception NOT LIKE '%does not contain all the timecards%'
AND Exception NOT LIKE '%Only 4 Project Locations are allowed%'
AND Exception NOT LIKE '%An error occurred. Please see details%'
AND Exception NOT LIKE '%employeeTypeId is invalid/not existing%'
AND Exception NOT LIKE '%project name has been used on another row%'
AND Exception NOT LIKE '%Percentage Amount should be greater than 0%'
AND Exception NOT LIKE '%should not contain 000/666 at 1-3 position%'
AND Exception NOT LIKE '%''lastName'' can accept only characters A-Z %'
AND Exception  NOT LIKE '%Fail, Employee with SSN ___________ not found%'
and Exception not like '%Employee cannot be saved with SSN starts with 9%'
and Exception not like '%can not allow to save more than 3 order of payments'
and Exception not like '%Job Number can not accept these special characters%'
and Exception not like '%Please make sure the percentage amounts add up to 100%'
AND Exception NOT LIKE '%{"isSuccess":0,"message":"Cannot delete project - it is in use"}%'
and Exception not like '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
AND Exception NOT LIKE '%Either ''clientId'' is invalid or User is not authorised to create Project%'
AND Exception NOT LIKE '%saveOrUpdateEorEmployeeData:More than one Corporation was found for TIN/EIN%'
AND Exception NOT LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
AND Exception NOT LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
AND Exception NOT LIKE '%Invalid Project%'
AND Exception NOT LIKE '%does not exist in capspay, with out that eor id can not be retrieved%'
AND Exception NOT LIKE '%User is not associated with the given client%'
AND Exception NOT LIKE '%UserId is null or zero%'
AND Exception NOT LIKE '%State must not be blank%'
AND Exception NOT LIKE '%Zip Code must not be blank%'
AND Exception NOT LIKE '%Some other user modified the data, Please refresh and save again.%'
AND Exception NOT LIKE '%ContractId is not valid for the given ClientId%'
AND Exception NOT LIKE '%Can not create Inactive Project%'
AND Exception NOT LIKE '%Zip code should be at least of 5 digits%'
AND Exception NOT LIKE '%Rate units must be Hourly when Guaranteed hours is less than%'
AND Exception NOT LIKE '%Rate units cannot be Weekly when Guaranteed hours are less than%'
AND Exception NOT LIKE '%Source can not be empty or null%'
AND Exception NOT LIKE '%Location already exists%'
AND Exception NOT LIKE '%Cannot change project type and save Project - Batches are processed and sent to GL%'
AND Exception NOT LIKE '%Error: The project employee with SSN : ___________,already exists as:%'
and Exception NOT LIKE '%You must provide PayPremiumOTBasedOn value when Pay Premium OT is %'
AND Exception NOT LIKE '%You must not provide PayPremiumOTBasedOn value when Pay Premium OT is%'
AND Exception NOT LIKE '%Gender cannot be empty%'
AND Exception NOT LIKE '%Found empty Project Coordinators request%'
AND Exception NOT LIKE '%Invalid Contract Type%'
AND Exception NOT LIKE '%Invalid ''citizenStatus''%'
AND Exception NOT LIKE '%Payment Error, The last payment must accept the available balance. Please indicate%'
AND Exception NOT LIKE '%Work Start Date should only be on SUNDAY%'
AND EXCEPTION NOT LIKE '%Corporation type is required for Loan Outs%'
AND Exception NOT LIKE '%Country must not be blank%'
AND Exception NOT LIKE '%Country must be of 2 digits%'
AND Exception NOT LIKE '%Zip code should not be more than 10 digits%'
and Exception NOT LIKE '%Employee Already Exists%'
and Exception NOT LIKE '%should not contain 00 at 4-5 position%'
AND Exception NOT LIKE '%''Bank Account'' should not exceed 17 digits%'

AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
GROUP BY Exception,Payroll_Input_Source,Payroll_Input_Type
order by 2,3, 5 desc;


/*
1941
1868
*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'automation' AS category,Method_Name,Step, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND step!='PayrollNotifications Exception'
AND (Step LIKE '%create_EMPLOYEE_%' or Step LIKE '%UPDATE_EMPLOYEE_%')
GROUP BY Msg,Method_Name,Step
ORDER BY 5 DESC




SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'all other(excl hae)' AS category,Method_Name,Step, COUNT(*) AS c
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'
AND Msg NOT LIKE '%PRE GTN Error%'
AND Msg NOT LIKE '%No enum constant%'
AND Msg NOT LIKE '%POST GTN Error%'
AND Msg NOT LIKE '%Cannot construct instance of `com.capspay.dto.common.MessageDto`%'
AND Msg NOT LIKE '%copyTo:Could not parse mail%'
AND Msg NOT LIKE '%FringeDaoImpl.java:101%'
AND Msg NOT LIKE '%Duplicate Check Number assigned for SSN %'
AND Msg NOT LIKE '%Connection has already been closed%'
AND Msg NOT LIKE '%is in Running%'
AND Msg NOT LIKE '%Proration billing Error%'
AND Msg NOT LIKE '%File not avaliable in IPCP%'
AND Msg NOT LIKE '%cannot be processed because no timecards were found in the staging tables%'
AND Msg NOT LIKE '%RedisDAOImpl.java:65%'
AND Msg NOT LIKE '%NullPointerException%'
AND Msg NOT LIKE '%ExpiredJwtException: JWT expired at%'
AND Msg NOT LIKE '%Address Validation error: the Location is for the state of%'
AND Msg NOT LIKE '%ArrayIndexOutOfBoundsException%'
AND Msg NOT LIKE '%Client is neither Onboarded to Studio+ nor Enabled for Automation for project id%'
AND Msg NOT LIKE '%cannot be processed because no timecards were found in the staging tables.%'
AND MSG NOT LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
AND MSG NOT LIKE '%Client number already exists. Please enter another Client%'
AND Step NOT LIKE '%%UPDATE_EMPLOYEE_%%'
and Msg NOT LIKE '%truncated in table%'
and msg NOT LIKE '%capspay.usp_htg_idle_day_fringes%'
AND msg NOT LIKE '%No batch status found for this batchId%'
--AND Msg LIKE '%java.lang.Exception: Timecard Header Id is required for calculating fringes%'
AND msg NOT LIKE '%organization details mismatch%'
GROUP BY Method_Name,Step
ORDER BY  c DESC


/*
1907 - Exception in HTGPAIDGROSS queue process for id timecardHeaderId:0 due to : nulljava.lang.NumberFormatException

? - Exception Occured due to : Procedure or function rp_cost_code_export has too many arguments specified.

saveOrUpdateTimecardHeader	TIMECARD	Exception Message : [Ljava.lang.StackTraceElement;@74f1182f

*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'all other(excl hae)' AS category,Method_Name,Step, Msg,COUNT(*) AS c
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'
AND Msg NOT LIKE '%PRE GTN Error%'
AND Msg NOT LIKE '%No enum constant%'
AND Msg NOT LIKE '%POST GTN Error%'
AND Msg NOT LIKE '%Cannot construct instance of `com.capspay.dto.common.MessageDto`%'
AND Msg NOT LIKE '%copyTo:Could not parse mail%'
AND Msg NOT LIKE '%FringeDaoImpl.java:101%'
AND Msg NOT LIKE '%Duplicate Check Number assigned for SSN %'
AND Msg NOT LIKE '%Connection has already been closed%'
AND Msg NOT LIKE '%is in Running%'
AND Msg NOT LIKE '%Proration billing Error%'
AND Msg NOT LIKE '%File not avaliable in IPCP%'
AND Msg NOT LIKE '%cannot be processed because no timecards were found in the staging tables%'
AND Msg NOT LIKE '%RedisDAOImpl.java:65%'
AND Msg NOT LIKE '%NullPointerException%'
AND Msg NOT LIKE '%ExpiredJwtException: JWT expired at%'
AND Msg NOT LIKE '%Address Validation error: the Location is for the state of%'
AND Msg NOT LIKE '%ArrayIndexOutOfBoundsException%'
AND Msg NOT LIKE '%Client is neither Onboarded to Studio+ nor Enabled for Automation for project id%'
AND Msg NOT LIKE '%cannot be processed because no timecards were found in the staging tables.%'
AND MSG NOT LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
AND MSG NOT LIKE '%Client number already exists. Please enter another Client%'
AND Step NOT LIKE '%%UPDATE_EMPLOYEE_%%'
and Msg NOT LIKE '%truncated in table%'
and msg NOT LIKE '%capspay.usp_htg_idle_day_fringes%'
AND msg NOT LIKE '%No batch status found for this batchId%'
--AND Msg LIKE '%java.lang.Exception: Timecard Header Id is required for calculating fringes%'
AND msg NOT LIKE '%organization details mismatch%'
GROUP BY Msg,Method_Name,Step
ORDER BY Method_Name,Step, c DESC


SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'Symmetry service is down' AS category,Created_On, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND Msg LIKE '%Symmetry service is down%'
GROUP BY Msg,Created_On
ORDER BY 3 DESC

/*
2012
*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'ArrayIndexOutOfBoundsException' AS category,Method_Name,Step, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND Msg LIKE '%ArrayIndexOutOfBoundsException%'
GROUP BY Msg,Method_Name,Step
ORDER BY 3 DESC

/*
1892 - in stage
*/
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'StringIndexOutOfBoundsException' AS category,Method_Name,Step, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND Msg LIKE '%StringIndexOutOfBoundsException%'
GROUP BY Msg,Method_Name,Step
ORDER BY 3 DESC


SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'Expired tokens' AS category,Method_Name,Step, LEFT(Msg,87) AS msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND Msg LIKE '%ExpiredJwtException: JWT expired at%'
GROUP BY Method_Name,Step,LEFT(Msg,87) 
ORDER BY 3 DESC



/*
1942
*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'truncated' AS category,Method_Name,Step, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND Msg LIKE '%truncated%'
GROUP BY Msg,Method_Name,Step
ORDER BY 3 DESC


/*
1952
*/
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30

SELECT 'TooManyResultsException' AS category,Method_Name,Step, Msg,Created_On,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND Msg LIKE '%TooManyResultsException%'
GROUP BY Msg,Method_Name,Step,Created_On
ORDER BY Created_On DESC


SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @datetime DATETIME='01/30/2025 22:00:00'
DECLARE @enddatetime DATETIME='03/13/2025 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30
SELECT 'organization details mismatch' AS category,Method_Name,Step, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND (@enddatetime IS NULL OR Created_On<=@enddatetime)
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'
AND Msg LIKE '%due to organization details mismatch%'
GROUP BY Msg,Method_Name,Step
ORDER BY 5 DESC