select DISTINCT Exception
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
order by 1 desc;


SELECT Msg,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE  Created_On>='11/07/2024 22:00:00'
AND step!='PayrollNotifications Exception'
--AND Method_Name!='handleAllException'
AND Msg LIKE '%NullPointerException%'
GROUP BY Msg

 
SELECT Method_Name,Step,COUNT(*)
FROM CapsPay.API_Log WITH (NOLOCK)
WHERE (Method_Name='handleAllException' OR Msg LIKE '%Exception%')
AND Created_On>='11/07/2024 22:00:00'
AND step!='PayrollNotifications Exception'
AND Method_Name!='handleAllException'