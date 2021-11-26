SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_payroll_input_batch_details]
(
@Payroll_Input_Id BIGINT
)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
declare @json varchar(max)=(Select payroll_input From CapsPay.Payroll_Input WITH (NOLOCK) Where payroll_input_id=@Payroll_Input_Id);
--declare @clientId INT;
declare @Project_Id INT;
declare @Project_Loc_Id INT;
declare @Loc_Id INT;

if ISNULL(@json,'')=''
Begin
	Select NULL as batchdescription
		 , NULL as payrollSource
		 , NULL as workStartDate
		 , NULL as arrivalDate
		 , NULL as arrivalTime
		 , NULL as projectLocationId
		 , NULL as processingOffice
		 , NULL as officeId
		 , NULL batchType
		 , NULL as isAllowWalkingMeals
		 , NULL as isInternalUse
		 , NULL as projectId
		 , NULL as payrollInputId
	     ,'Empty or No JSON found for given payroll input id '+convert(varchar,@Payroll_Input_Id) as errorMessage
		 , NULL as locationId;

	Return;
END

Select /*@clientId=(SUBSTRING(
		SUBSTRING(orgCode,CHARINDEX('|',orgCode,1)+1,len(orgCode))
			,1,CHARINDEX('|',
				SUBSTRING(orgCode,CHARINDEX('|',orgCode,1)+1,len(orgCode))
					,1)-1)),*/
	@Project_Id=(SUBSTRING(
		SUBSTRING(orgCode,CHARINDEX('|',orgCode,1)+1,len(orgCode)),
		CHARINDEX('|',
			SUBSTRING(orgCode,CHARINDEX('|',orgCode,1)+1,len(orgCode))
				,1)+1,LEN(orgCode)))
From
   openjson(@json, '$.PackageHeader') 
   WITH (orgCode Varchar(100) '$.Project');

SELECT top 1 @Project_Loc_Id=t1.project_location_id, @Loc_Id =t1.Location_Id
FROM    capspay.cl_project_location t1 WITH (NOLOCK) 
INNER JOIN capspay.su_location t2 WITH (NOLOCK) ON t1.location_id = t2.location_id
WHERE   t1.is_deleted = 0 AND t1.project_id = @Project_Id
ORDER BY t2.loc_code, t2.loc_name;

Select --distinct
top 1
'Batch Created by Automaton process' as batchdescription
, 10 as payrollSourceId
, dateadd(DAY,-7,weekEndingDate) as workStartDate
--, null as dueDate
, convert(date,getdate()) as arrivalDate
, format(getdate(),'hh:mm') as arrivalTime
, @Project_Loc_Id as projectLocationId
, 1 as processingOffice
, 1 as officeId
, 'CREW' batchType
, 0 as isAllowWalkingMeals
, 0 as isInternalUse
, @Project_Id as projectId
, @Payroll_Input_Id as payrollInputId
, '' as errorMessage
, @Loc_Id as locationId
From
   openjson(@json, '$.Timecards') 
   WITH ( weekEndingDate date '$.WeekEndingDate'
		, productionCompany int '$.ProductionCompany'
		--, project int '$.Project'
		, timecardDetails nvarchar(max) '$.TimecardDetails' as json
		) 
   cross apply openjson(timecardDetails) 
   WITH ( timecardDetailsEarnedDate date '$.EarnedDate'
		, timecardDetailsWorkState varchar(10) '$.WorkState'
		, timecardDetailsWorkCity varchar(100) '$.WorkCity')
END