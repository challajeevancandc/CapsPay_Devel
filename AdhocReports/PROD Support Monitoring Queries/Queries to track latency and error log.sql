DECLARE @datetime DATETIME='11/21/2024 22:00:00'
DECLARE @lastHowManyMonths INT=3
DECLARE @latencyCriteria INT=30

SELECT 'external(payroll input)' AS category,Exception,COUNT(*) AS c
from capspay.payroll_input
where Exception is not null
and Exception not like '%Invalid%SSN%'
and Exception not like '%Invalid User%'
and Exception not like '%already used%'
and Exception not like '%Unauthorized%'
and Exception not like '%is not matching%'
and Exception not like '%location is used%'
and Exception not like '%Client is Inactive%'
and Exception not like '%is a required field%'
and Exception not like '%Invalid Client User%'
and Exception not like '%no timecards were found%'
AND Exception NOT LIKE '%Invalid Project Location %'
AND Exception NOT LIKE '%Batch is not in Open status%'
and Exception not like '%Not able to geocode address%'
and Exception not like '%Invalid bank routing number%'
and Exception not like '%BankAccount Number is Invalid%'
and Exception not like '%Job number cannot be duplicated%'
and Exception not like '%does not contain all the timecards%'
and Exception not like '%Only 4 Project Locations are allowed%'
and Exception not like '%An error occurred. Please see details%'
AND Exception NOT LIKE '%employeeTypeId is invalid/not existing%'
and Exception not like '%project name has been used on another row%'
and Exception not like '%Percentage Amount should be greater than 0%'
and Exception not like '%should not contain 000/666 at 1-3 position%'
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
AND Created_On>=@datetime
GROUP BY Exception
order by 2 desc;

SELECT 'null pointer' AS category,Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE  Created_On>=@datetime
AND step!='PayrollNotifications Exception'
--AND Method_Name!='handleAllException'
AND Msg LIKE '%NullPointerException%'
GROUP BY Msg
ORDER BY 3 DESC

 
SELECT 'all other' AS category,Method_Name,Step,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE  Msg LIKE '%Exception%'
AND Created_On>=@datetime
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'
GROUP BY Method_Name,Step
ORDER BY 4 DESC


SELECT 'all other' AS category, Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Msg LIKE '%Exception%'
AND Created_On>=@datetime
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
and Msg NOT LIKE '%cannot be processed because no timecards were found in the staging tables%'
AND Msg NOT LIKE '%RedisDAOImpl.java:65%'
AND Msg NOT LIKE '%NullPointerException%'
GROUP BY Msg
ORDER BY 3 DESC


--Connection has already been closed
--copyTo:Could not parse mail
--Cannot construct instance of `com.capspay.dto.common.MessageDto`

SELECT 'No enum constant' AS category,Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE (Method_Name='handleAllException' OR Msg LIKE '%Exception%')
AND Created_On>=@datetime
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'
AND Msg LIKE '%No enum constant%'
AND Msg NOT LIKE '%NullPointerException%'
GROUP BY Msg
ORDER BY 3 DESC


SELECT 'RedisDAOImpl' AS category,Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE Created_On>='11/07/2024 22:00:00'
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'
AND Msg LIKE '%RedisDAOImpl%'
GROUP BY Msg
ORDER BY 3 DESC

SELECT 'last 3 months requests with latency(PIP) summary' AS category, pinp.Payroll_Input_Type,pinp.Payroll_Input_Source,AVG(DATEDIFF(SECOND,pinp.Created_On,pinp.Updated_On)) AS avgElapsedTime,COUNT(*) AS c
FROM CapsPay.Payroll_Input pinp
WHERE pinp.Created_On>=DATEADD(MONTH,-@lastHowManyMonths,GETDATE())
AND DATEDIFF(SECOND,pinp.Created_On,pinp.Updated_On)>=@latencyCriteria
AND pinp.Payroll_Input_Source NOT IN ('IPCP','40299')
AND pinp.Payroll_Input_Type!='TIMECARD_REVIEW'
GROUP BY pinp.Payroll_Input_Type,pinp.Payroll_Input_Source
ORDER BY c DESC



SELECT 'last 3 months requests with latency(PIP)' AS category,  pinp.Payroll_Input_Type,pinp.Payroll_Input_Source,pinp.Created_On,pinp.Updated_On,DATEDIFF(SECOND,pinp.Created_On,pinp.Updated_On) AS elapsedtimeinsec,DATEDIFF(MINUTE,pinp.Created_On,pinp.Updated_On) AS elapsedtimeinmin
FROM CapsPay.Payroll_Input pinp
WHERE pinp.Created_On>=DATEADD(MONTH,-@lastHowManyMonths,GETDATE())
AND DATEDIFF(SECOND,pinp.Created_On,pinp.Updated_On)>=@latencyCriteria
AND pinp.Payroll_Input_Source NOT IN ('IPCP','40299')
AND pinp.Payroll_Input_Type!='TIMECARD_REVIEW'
ORDER BY pinp.Payroll_Input_Type,pinp.Payroll_Input_Source ASC, elapsedtimeinsec DESC