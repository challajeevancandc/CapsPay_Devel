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

if ISNULL(@json,'')=''
Begin
	Select NULL as batchdescription
		 , NULL as payrollSource
		 , NULL as workStartDate
		 , NULL as arrivalDate
		 , NULL as arrivalTime
		 , NULL as location
		 , NULL as processingOffice
		 , NULL as officeForInvoice
		 , NULL batchType
		 , NULL as allowWalkingMeals
		 , NULL as internalUseOnly
		 , NULL as projectId
		 , NULL as payrollInputId
	     ,'Empty or No JSON found for given payroll input id '+convert(varchar,@Payroll_Input_Id) as errorMessage;

	Return;
END

Select distinct
'Batch Created by Automaton process' as batchdescription
, 'Automation' as payrollSource
, '08/01/2021' as workStartDate
--, null as dueDate
, convert(date,getdate()) as arrivalDate
, '12:30' as arrivalTime
, 1 as location
, 1 as processingOffice
, 1 as officeForInvoice
, 'CREW' batchType
, 0 as allowWalkingMeals
, 0 as internalUseOnly
, 81606 as projectId
, @Payroll_Input_Id as payrollInputId
, '' as errorMessage
From
   openjson(@json, '$.Timecards') 
   WITH ( weekEndingDate date '$.WeekEndingDate'
		, productionCompany int '$.ProductionCompany'
		, project int '$.Project'
		, timecardDetails nvarchar(max) '$.TimecardDetails' as json
		) 
   cross apply openjson(timecardDetails) 
   WITH ( timecardDetailsEarnedDate date '$.EarnedDate'
		, timecardDetailsWorkState varchar(10) '$.WorkState'
		, timecardDetailsWorkCity varchar(100) '$.WorkCity')
END