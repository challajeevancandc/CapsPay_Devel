CREATE PROCEDURE CapsPay.usp_process_payroll_timecards
(@P_Payroll_Input_Id BIGINT,
 @P_Batch_Id BIGINT)
 AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN TRY
BEGIN TRAN
declare @json varchar(max)=(Select payroll_input From CapsPay.Payroll_Input where payroll_input_id=@P_Payroll_Input_Id);

declare @packageTrackingId varchar(200);

Select @packageTrackingId=PackageTrackingId
From openjson(@json, '$.PackageHeader')
WITH (PackageTrackingId varchar(200) '$.PackageTrackingId')

update capspay.payroll_input
set [Package_Tracking_Id]=@packageTrackingId
Where payroll_input_id=@P_Payroll_Input_Id;

if Object_id('tempdb..#timecard_details') is not null
drop table #timecard_details;

Create table #timecard_details
(id int identity(1,1)
,eorId tinyint
,timecardHeaderId BIGINT
,timecardDayId BIGINT
,timecardTypeId tinyint
,timecardType varchar(30)
,startOfWeek date
,ssn varchar(20)
,eorEmployeeId int
,employeeId int
,firstName varchar(200)
,lastName varchar(200)
,batchId bigint
,batchStatus varchar(50)
,batchType varchar(50)
,clientId int
,clientType varchar(300)
,projectId int
,projectLocationID int
,locationId int
,workState varchar(30)
,geocode varchar(200)
,locationCode varchar(10)
,unionLocalId int
,unionId varchar(100)
,contractType varchar(300)
,occupationCode varchar(300)
,updateUser int
,isClientUser bit not null default ((0))
,hireLocationId int null
,negotiationRate decimal(32,6)
,rateUnit varchar(1)
,guaranteeHours decimal(18,6)
,guaranteeDays int
,hourlyPayRate decimal(1,1)
,scaleOtRate decimal(1,1)
,hourlyOTRate decimal(1,1)
,IsForcePremOtBasedOn10 bit not null default ((0))
,isPayPremiumOt bit not null default ((0))
,isAllowPartialWorkWeek bit not null default ((0))
,isAllowPayBelowScale bit not null default ((0))
,dayOverride int null
,isOnProducerWeek bit not null default ((0))
,prodFeeCap decimal(1,1) not null default((0))
,distantProdFeeCap decimal(1,1) not null default((0))
,isCfwtExempt bit not null default ((0))
,isSickTimeAccrual bit not null default ((0))
,isDeductionCalculated bit not null default ((0))
,isForceNoFringeCalc bit not null default ((0))
,estimatedGross decimal(32,2) not null default((0))
,isStartOfWeekChanged bit not null default ((0))

,contractId int
,gridDate date
,gridIndex tinyint
,dayLocationCode varchar(10) null
,timeIn decimal(4,2) null
,timeOut decimal(4,2) null
,AICPCode varchar(20)
,GlCCode varchar(20)
,isHourcardDay bit not null default ((0))
,isNdb bit not null default ((0))
,isHalfDay bit not null default ((0))
,NDBTimeOut  decimal(4,2) null
,NDBTimeIn  decimal(4,2) null
,meal1TimeOut decimal(4,2) null
,meal1TimeIn  decimal(4,2) null
,meal2TimeOut  decimal(4,2) null
,meal2TimeIn  decimal(4,2) null
,isApplyGracePeriod1 bit not null default ((0))
,isApplyGracePeriod2 bit not null default ((0))
,isApplyWrapPeriod bit not null default ((0))
,isAutoApplyWrapGrace bit not null default ((0))
,isWalkingMeal1 bit not null default ((0))
,isWalkingMeal2 bit not null default ((0))
,isWork bit not null default ((0))
,isProduction bit not null default ((0))
,isIdle bit not null default ((0))
,isHoliday bit not null default ((0))
,isTravel bit not null default ((0))
,isWaiveMp1 bit not null default ((0))
,isWaiveMp2 bit not null default ((0))
,isWet bit not null default ((0))
,isSmoke bit not null default ((0))
,isDust bit not null default ((0))
,isSnow bit not null default ((0))
,isWig bit not null default ((0))
,isMakeup bit not null default ((0))
,isAdditionalSpot bit not null default ((0))
,isPhotoDouble bit not null default ((0))
,isIntegration bit not null default ((0))
,isForeignUse bit not null default ((0))
,bump tinyint not null default((0))
,prodFee tinyint not null default ((0))
,dayProdFeeCap  tinyint not null default ((0))
,distantProdFee  tinyint not null default ((0))
,dayDistantProdFeeCap  tinyint not null default ((0))
,stuntAdjustment  tinyint not null default ((0))
,isDayEndedInGold bit not null default ((0))
,isCalcProdFee bit not null default ((0))
,isWorkTotalIncludeTravel bit not null default ((0))
,isTruckLoadingBump bit not null default ((0))
,isVenueMealPaid bit not null default ((0))
,otRuleId int not null default((0))
,mpRuleId int not null default((0))
,cdRuleId int not null default((0))
,codRuleId int not null default((0))
,rvRuleId int not null default((0))
,npRuleId int not null default((0))
,isCalcError bit not null default ((0))
,mpAmount decimal(1,1) not null default((0))
,meal1Units decimal(1,1) not null default((0))
,meal2Units decimal(1,1) not null default((0))
,npAmount decimal(1,1) not null default((0))
,np1xAmount decimal(1,1) not null default((0))
,longDayAmount decimal(1,1) not null default((0))
,rvCalculatedGross decimal(1,1) not null default((0))
,rvCalculatedHours decimal(1,1) not null default((0))
,isContractUnionHoliday bit not null default ((0))
,minimumCallHours decimal(1,1) not null default((0))
,dayWorkState varchar(50) null
,isPayProdFee bit not null default ((0))
,lastUsedMultiplier decimal(1,1) not null default((0))
,lastUsedRate decimal(1,1) not null default((0))
,elapsedHours decimal(1,1) not null default((0))
,deficitHours decimal(1,1) not null default((0))
,actaulHours decimal(1,1) not null default((0))
,totalGross decimal(1,1) not null default((0))
,isCodRuleChangeDay bit not null default ((0))
,isCodRuleChangeStartDay bit not null default ((0))
,priorityDay int null
,isDisallowInOutTimes bit not null default ((0))
,isdeleted bit not null default ((0))
,updateCount smallint not null default((0))
,updatedOn datetime not null default((getdate()))
,updatedBy int
,timecardTrackingId varchar(300) not null
,zipCode varchar(50) null
,tcDocumentPageNumbers varchar(100)
,defaultMsgs varchar(8000) not null default((''))
,isErrored bit not null default((0))
,projectEmployeeId int null
,occupationId int null
,contractUnionScheduleOccupationId int null
,jobTitle varchar(500) null
,employeeName Varchar(500) null
);

Insert Into #timecard_details
(timecardTypeId
,timecardType
,startOfWeek
,ssn
,eorEmployeeId
,employeeId
,firstName
,lastName
,batchId
,batchStatus
,batchType
,clientId
,clientType
,projectId
,projectLocationID
,locationId
,workState
,geocode
,locationCode
,unionlocalId
,unionId
,contractType
,occupationCode
,updateUser
,isClientUser
,hireLocationId
,negotiationRate
,rateUnit
,guaranteeHours
,guaranteeDays
,hourlyPayRate
,scaleOtRate
,hourlyOTRate
,IsForcePremOtBasedOn10
,isPayPremiumOt
,isAllowPartialWorkWeek
,isAllowPayBelowScale
,dayOverride
,isOnProducerWeek
,prodFeeCap
,distantProdFeeCap
,isCfwtExempt
,isSickTimeAccrual
,isDeductionCalculated
,isForceNoFringeCalc
,estimatedGross
,isStartOfWeekChanged
,contractId
,gridDate
,gridIndex
,daylocationCode
,timeIn
,timeOut
,AICPCode
,GlCCode
,isHourcardDay
,isNdb
,isHalfDay
,NDBTimeOut 
,NDBTimeIn 
,meal1TimeOut  
,meal1TimeIn 
,meal2TimeOut 
,meal2TimeIn 
,isApplyGracePeriod1
,isApplyGracePeriod2
,isApplyWrapPeriod
,isAutoApplyWrapGrace
,isWalkingMeal1
,isWalkingMeal2
,isWork
,isProduction
,isIdle
,isHoliday
,isTravel
,isWaiveMp1
,isWaiveMp2
,isWet
,isSmoke
,isDust
,isSnow
,isWig
,isMakeup
,isAdditionalSpot
,isPhotoDouble
,isIntegration
,isForeignUse
,bump
,prodFee
,dayprodFeeCap
,distantProdFee
,daydistantProdFeeCap
,stuntAdjustment
,isDayEndedInGold
,isCalcProdFee
,isWorkTotalIncludeTravel
,isTruckLoadingBump
,isVenueMealPaid
,otRuleId
,mpRuleId
,cdRuleId
,codRuleId
,rvRuleId
,npRuleId
,isCalcError
,mpAmount
,meal1Units
,meal2Units
,npAmount
,np1xAmount
,longDayAmount
,rvCalculatedGross
,rvCalculatedHours
,isContractUnionHoliday
,minimumCallHours
,dayWorkState
,isPayProdFee
,lastUsedMultiplier
,lastUsedRate
,elapsedHours
,deficitHours
,actaulHours
,totalGross
,isCodRuleChangeDay
,isCodRuleChangeStartDay
,priorityDay
,isDisallowInOutTimes
,isdeleted
,updateCount
,updatedOn
,updatedBy
,timecardTrackingId
,zipCode
,tcDocumentPageNumbers
,employeeName
)
Select distinct
3 as timecardTypeId,
--timecardheaderId=-1,
'CREW' as timecardType,
dateadd(day,-6,weekEndingDate) as startOfWeek,
replace(ssn,'-','') as ssn,
null as eorEmployeeId,
null as employeeId,
null as firstName,
null as lastName,
@P_Batch_Id as batchId,
null as batchStatus,
null as batchType,
productionCompany as clientId,
null as clientType,
project as projectId,
null as projectLocationID,
null as locationId,
null as workState,
null as geocode,
null as locationCode,
null as unionlocalId,
unionId as unionId,
null as contractType,
occCode as occupationCode,
10347 updateUser,
0 as isClientUser,
null as hireLocationId,
dmRate as negotiationRate,
'H' as rateUnit,
dmGuaranteedHours as guaranteeHours,
dmGuaranteedDays as guaranteeDays,
0 as hourlyPayRate,
0 as scaleOtRate,
0 as hourlyOTRate,
0 as IsForcePremOtBasedOn10,
0 as isPayPremiumOt,
0 as isAllowPartialWorkWeek,
0 as isAllowPayBelowScale,
0 as dayOverride,
0 as isOnProducerWeek,
0 as prodFeeCap,
0 as distantProdFeeCap,
0 as isCfwtExempt,
0 as isSickTimeAccrual,
0 as isDeductionCalculated,
0 as isForceNoFringeCalc,
0 as estimatedGross,
0 as isStartOfWeekChanged,

--null as timeCardDayId=0
null as contractId,
timecardDetailsEarnedDate as gridDate,
0 as gridIndex,
null as daylocationCode,
timecardDetailsCallTime as timeIn,
timecardDetailsWrapTime as [timeOut],
null as AICPCode,
null as GlCCode,
0 as isHourcardDay,
0 as isNdb,
0 as isHalfDay,
null as NDBOut,
timecardDetailsNdbIn as NDBIn,
timecardDetailsMeal1Out as meal1Out,
timecardDetailsMeal1In as meal1In,
timecardDetailsMeal2Out as meal2Out,
timecardDetailsMeal2In as meal2In,
0 as isApplyGracePeriod1,
0 as isApplyGracePeriod2,
0 as isApplyWrapPeriod,
0 as isAutoApplyWrapGrace,
0 as isWalkingMeal1,
0 as isWalkingMeal2,
0 as isWork,
0 as isProduction,
0 as isIdle,
0 as isHoliday,
0 as isTravel,
0 as isWaiveMp1,
0 as isWaiveMp2,
0 as isWet,
0 as isSmoke,
0 as isDust,
0 as isSnow,
0 as isWig,
0 as isMakeup,
0 as isAdditionalSpot,
0 as isPhotoDouble,
0 as isIntegration,
0 as isForeignUse,
0 as bump,
0 as prodFee,
0 as prodFeeCap,
0 as distantProdFee,
0 as distantProdFeeCap,
0 as stuntAdjustment,
0 as isDayEndedInGold,
0 as isCalcProdFee,
0 as isWorkTotalIncludeTravel,
0 as isTruckLoadingBump,
0 as isVenueMealPaid,
0 as otRuleId,
0 as mpRuleId,
0 as cdRuleId,
0 as codRuleId,
0 as rvRuleId,
0 as npRuleId,
0 as isCalcError,
0 as mpAmount,
0 as meal1Units,
0 as meal2Units,
0 as npAmount,
0 as np1xAmount,
0 as longDayAmount,
0 as rvCalculatedGross,
0 as rvCalculatedHours,
0 as isContractUnionHoliday,
0 as minimumCallHours,
null as dayworkState,
0 as isPayProdFee,
0 as lastUsedMultiplier,
0 as lastUsedRate,
0 as elapsedHours,
0 as deficitHours,
0 as actaulHours,
0 as totalGross,
0 as isCodRuleChangeDay,
0 as isCodRuleChangeStartDay,
0 as priorityDay,
0 as isDisallowInOutTimes,
0 as isdeleted,
0 as updateCount,
getdate() as updatedOn,
10347 as updatedBy,
timecardTrackingId,
timecardDetailsWorkState as zipCode,
tcDocumentPageNumbers,
employeeName
/*,timecardVendorTrackingId
,tcDocumentPageNumbers
,interventionRequired
,interventionDescription
,replace(ssn,'-','') as ssn

,null as firstName
,null as lastName
,taxId
,loanOutCorporation
, null as batchId
,null as batchStatus
,null as BatchType
--,dateadd(day,-7,weekEndingDate) as startOfWeek
,productionCompany
,project
, 3 as timecardTypeId
, 'CREW' as timecardType
,unionId
,occCode
,jobTitle
,schedule
,[contract]
,dmGuaranteedGross
,dmFrequency
,dmRate
,dmGuaranteedHours
,dmGuaranteedDays
,comment
,expectedTotal
--,seq
,timecardDetailsEarnedDate
,timecardDetailsWeekday
,timecardDetailsOccupation
,timecardDetailsLocationType
,timecardDetailsOnProduction
,timecardDetailsDayType
,timecardDetailsCallTime
,timecardDetailsMeal1Out
,timecardDetailsMeal1In
,timecardDetailsLastManIn
,timecardDetailsMeal2Out
,timecardDetailsMeal2In
,timecardDetailsMeal3Out
,timecardDetailsMeal3In
,timecardDetailsWrapTime
,timecardDetailsNdbIn
,timecardDetailsGrace1
,timecardDetailsWrapProvision
,timecardDetailsRate
,timecardDetailsAccountCode
,timecardDetailsSubAccountCode
,timecardDetailsEpisode
,timecardDetailsLocation
,timecardDetailsSeries
,timecardDetailsInsurance
,timecardDetailsSet
,timecardDetailsWorkState
,timecardDetailsWorkCity
,timecardDetailsFreeField1
,timecardDetailsFreeField2
,timecardDetailsFreeField3
,timecardDetailsFreeField4
, allowEarnedDate
, allowDocumentTrackingId
, allowRate
, allowUnits
, allowPayCode
, allowOccupaton
, allowLocationType
, allowDayType
, allowTk1accountCode
, allowTk2subAccountCode
, allowTk3episode
, allowTk4location
, allowTk5series
, allowTk6insurance
, allowTk7Set
, allowWorkState
, allowWorkCity
, allowFreeField1
, allowFreeField2
, allowFreeField3
, allowFreeField4
*/
From
   openjson(@json, '$.Timecards') 
   WITH ( timecardTrackingId varchar(100) '$.TimecardTrackingId'
        , timecardVendorTrackingId int '$.TimecardVendorTrackingId'
		, tcDocumentPageNumbers nvarchar(10) '$.TcDocumentPageNumbers'
		, interventionRequired varchar(10) '$.InterventionRequired'
		, interventionDescription varchar(500) '$.InterventionDescription'
		, employee nvarchar(max) '$.Employee' as json
		, weekEndingDate date '$.WeekEndingDate'
		, productionCompany int '$.ProductionCompany'
		, project int '$.Project'
		, unionId varchar(100) '$.Union'
		, occupation nvarchar(max) '$.Occupation' as json
		, schedule varchar(200) '$.Schedule'
		, contract varchar(200) '$.Contract'
		, dealmemo nvarchar(max) '$.DealMemo' as json
		, comment varchar(1000) '$.Comment'
		, expectedTotal decimal(32, 6) '$.ExpectedTotal'		
		--, seq smallint '$.Sequence'
		, timecardDetails nvarchar(max) '$.TimecardDetails' as json
		--, allowances nvarchar(max) '$.Allowances' as json 
		--, expenses nvarchar(max) '$.Reimbursements' as json
		)    
   cross apply openjson(employee) 
   WITH ( ssn varchar(20) '$.Code'
        , employeeName varchar(200) '$.Name' 
		, taxId varchar(50) '$.TaxId'
		, loanOutCorporation varchar(200) '$.LoanOut')
   
   cross apply openjson(occupation) 
   WITH ( occCode varchar(200) '$.Code'
        , jobtitle varchar(500) '$.Name' ) 
   
   cross apply openjson(dealmemo) 
   WITH ( dmGuaranteedGross decimal(32, 6) '$.GuaranteedGross'
        , dmFrequency varchar(20) '$.Frequency'
		, dmRate decimal(18, 6) '$.Rate'
		, dmGuaranteedHours decimal(18, 6) '$.GuaranteedHours'
		, dmGuaranteedDays int '$.GuaranteedDays') 
   cross apply openjson(timecardDetails) 
   WITH ( timecardDetailsEarnedDate date '$.EarnedDate'
        , timecardDetailsWeekday varchar(3) '$.Weekday'
		, timecardDetailsOccupation varchar(200) '$.Occupation'
		, timecardDetailsLocationType varchar(3) '$.LocationType'
		, timecardDetailsOnProduction varchar(10) '$.OnProduction'
		, timecardDetailsDayType varchar(50) '$.DayType'
		, timecardDetailsCallTime decimal(18,2) '$.CallTime'
		, timecardDetailsMeal1Out decimal(18,2) '$.Meal1Out'
		, timecardDetailsMeal1In decimal(18,2) '$.Meal1In'
		, timecardDetailsLastManIn decimal(18,2) '$.LastManIn'
		, timecardDetailsMeal2Out decimal(18,2) '$.Meal2Out'
		, timecardDetailsMeal2In decimal(18,2) '$.Meal2In'
		, timecardDetailsMeal3Out decimal(18,2) '$.Meal3Out'
		, timecardDetailsMeal3In decimal(18,2) '$.Meal3In'
		, timecardDetailsWrapTime decimal(18,2) '$.WrapTime'
		, timecardDetailsNdbIn decimal(18,2) '$.NdbIn'
		, timecardDetailsGrace1 varchar(10) '$.grace1'
		, timecardDetailsWrapProvision varchar(10) '$.WrapProvision'
		, timecardDetailsRate decimal(18,6) '$.Rate'
		, timecardDetailsAccountCode varchar(50) '$.accountCode'
		, timecardDetailsSubAccountCode varchar(50) '$.SubAccountCode'
		, timecardDetailsEpisode varchar(50) '$.episode'
		, timecardDetailsLocation varchar(50) '$.Location'
		, timecardDetailsSeries varchar(50) '$.Series'
		, timecardDetailsInsurance varchar(50) '$.Insurance'
		, timecardDetailsSet Varchar(50) '$.Set'
		, timecardDetailsWorkState varchar(10) '$.WorkState'
		, timecardDetailsWorkCity varchar(100) '$.WorkCity'
		, timecardDetailsFreeField1 varchar(100) '$.FreeField1'
		, timecardDetailsFreeField2 varchar(100) '$.FreeField2'
		, timecardDetailsFreeField3 varchar(100) '$.FreeField3'
		, timecardDetailsFreeField4 varchar(100) '$.FreeField4') 
Order By startOfWeek;

;with gridIndex
AS
(Select ssn,timecardTrackingId,startOfWeek,row_number()over(Partition by ssn,timecardTrackingId,startOfWeek Order by gridDate) as gridIndex,lag(gridDate)over(Partition by ssn,timecardTrackingId,startOfWeek Order by gridDate) as prevgridDate,gridDate
From #timecard_details)

Update tc set tc.gridIndex=IIF(prevgridDate is null,gi.gridIndex-1,gi.gridindex-(datediff(day,gi.prevgridDate,gi.griddate)+1))
From #timecard_details tc
join gridIndex gi on tc.ssn=gi.ssn
and tc.timecardtrackingid=gi.timecardtrackingid
and tc.startofweek=gi.startofweek
and tc.gridDate=gi.gridDate;

update tc
set defaultMsgs=concat('xxx-xx-',right(tc.ssn,4),' ',tc.employeeName,' : ')
From #timecard_details tc;

/*****eor id mapping******************************************************/
update tc set tc.eorId=cl.eor_id
From #timecard_details tc
join capspay.cl_client cl on tc.clientId=cl.client_id and cl.is_deleted=0

/*****union local id mapping******************************************************/
Update tc set tc.unionLocalId=un.union_local_id
From #timecard_details tc
join CapsPay.Ax_Union_Local un on tc.unionId=un.union_id
where tc.unionId is not null;

update tc set tc.contractType=conttype.Contract_Type
From CapsPay.cl_project proj
join #timecard_details tc on proj.project_id = tc.projectid
join capspay.hg_contract_type conttype on conttype.contract_type_id = proj.contract_type_id
where tc.contractType is null

update tc set tc.clientType=cltype.client_type
From CapsPay.Cl_Client cl
join #timecard_details tc on cl.client_id = tc.clientid
join capspay.cl_client_type cltype on cltype.client_type_id = cl.client_type_id

Update tc set tc.batchstatus=pb.batch_status,tc.batchtype=pb.batch_type
From #timecard_details tc
join capspay.pa_batch pb on tc.batchid=pb.batch_id

update tc set tc.projectlocationid=projloc.project_location_id,tc.locationid=projloc.location_id,tc.workstate=loc.Loc_Code,tc.geocode=projloc.geocode,tc.locationcode=loc.loc_code
From #timecard_details tc
join CapsPay.Cl_Project_Location projloc on tc.projectId=projloc.project_id and projloc.is_deleted=0
join CapsPay.Su_Location loc on loc.location_id=projloc.location_id and loc.is_deleted=0
Where projloc.zip=tc.zipcode;

update tc set tc.batchStatus=pb.Batch_Status,tc.batchType=pb.Batch_Type
From #timecard_details tc
join CapsPay.Pa_Batch pb on tc.batchId=pb.Batch_Id

;with minProjectLocation
AS(
Select tc.timecardTrackingId,min(projloc.project_location_id) as project_location_id
From #timecard_details tc
join CapsPay.Cl_Project_Location projloc on tc.projectId=projloc.project_id and projloc.is_deleted=0
group by tc.timecardTrackingId),
defaultLocationDetails
AS
(Select mprojloc.timecardTrackingId,mprojloc.project_location_id,projloc.Location_Id,loc.Loc_State,loc.Loc_Code,projloc.Geocode
 From minProjectLocation mprojloc
 join CapsPay.Cl_Project_Location projloc on mprojloc.project_location_id=projloc.Project_Location_Id and projloc.Is_Deleted=0
 join CapsPay.Su_Location loc on projloc.Location_Id=loc.Location_Id and loc.Is_Deleted=0)

 update tc set isErrored=1,tc.projectLocationID=defloc.project_location_id,
 tc.locationId=defloc.Location_Id,tc.workState=defloc.Loc_State,tc.geocode=defloc.Geocode,tc.locationCode=defloc.Loc_Code,
 tc.defaultMsgs = 'Location details defaulted, please fix and re-compute the timecard'
 From #timecard_details tc
 join defaultLocationDetails defloc on tc.timecardTrackingId=defloc.timecardTrackingId
 where tc.projectLocationID is null;

drop table if exists #defaultUnions;

SELECT DISTINCT
		t2.Union_Id AS unionId ,
		t2.Description AS description ,
		t2.Union_Local_Id AS unionLocalId ,
		t2.Is_Non_Union AS isNonUnion ,
		t2.Is_Allow_Ot_Premium AS isAllowOtPremium ,
		co.Is_Hide_Drive_Time AS isHideDriveTime,
		co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
		tc.projectlocationId,
		s.Schedule_Id,
		s.Union_Contract_Id,
		tc.timecardTrackingId
		into #defaultUnions
	FROM   #timecard_details tc
		INNER JOIN CapsPay.cl_project_location projloc on tc.zipCode=projloc.zip and tc.projectId=projloc.Project_Id and projloc.is_deleted=0
		INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc  WITH (NOLOCK) on projloc.location_id=contworkloc.location_id and contworkloc.is_deleted=0		 
		INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK) on contworkloc.contract_id=t1.contract_id and t1.is_deleted=0
		INNER JOIN CapsPay.Ax_Union_Local t2  WITH (NOLOCK) ON t1.Union_Local_Id = t2.Union_Local_Id AND t2.Is_Deleted = 0
		--INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0
		INNER JOIN CapsPay.Hg_Contract co  WITH (NOLOCK) ON co.Contract_Id = t1.Contract_Id AND co.Is_Deleted = 0
		INNER JOIN CapsPay.Hg_Schedule s  WITH (NOLOCK) ON s.Union_Contract_Id = t1.Union_Contract_Id AND s.Is_Deleted = 0
		LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc  WITH (NOLOCK) ON cc.Contract_Id = t1.Contract_Id AND cc.Is_Deleted = 0 AND cc.Client_Id = tc.clientId
		LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc  WITH (NOLOCK) ON prc.Contract_Id = t1.Contract_Id AND prc.Is_Deleted = 0 AND prc.Project_Id = tc.projectId
		INNER JOIN CapsPay.Hg_Contract_Type cont_type  WITH (NOLOCK) ON cont_type.Contract_Type_Id = co.Contract_Type_Id
		INNER JOIN CapsPay.Tc_Timecard_Type tc_type  WITH (NOLOCK) ON tc_type.Timecard_Type_Id = s.Timecard_Type_Id
	WHERE  t1.Is_Deleted = 0
		AND cont_type.Contract_Type = tc.contractType
		AND ( cc.Contract_Id IS NOT NULL OR prc.Contract_Id IS NOT NULL )
		AND ( s.timecard_type_id != 5)
	ORDER BY t2.Union_Id ,
		t2.Description

Update tc set tc.contractUnionScheduleOccupationId=schedocc.Schedule_Occupation_Id,tc.jobTitle=schedocc.description
From #timecard_details tc
join #defaultUnions def on tc.timecardTrackingId=def.timecardTrackingId
join CapsPay.Hg_Schedule_Occupation schedocc on schedocc.Schedule_Id=def.schedule_id and schedocc.Is_Deleted=0
Where tc.occupationCode=schedocc.Occ_Code and tc.unionLocalId=def.unionLocalId

update tc set tc.employeeid=clemp.employee_id,tc.firstname=clemp.first_name,tc.lastName=clemp.Last_Name,tc.projectEmployeeId=projemp.Project_Employee_Id
From #timecard_details tc
join CapsPay.Em_Employee clemp on tc.clientid=clemp.client_id
and tc.ssn=clemp.ssn and clemp.is_deleted=0
join capspay.em_project_employee projemp on clemp.employee_id=projemp.Employee_Id and projemp.project_id=tc.projectId and projemp.is_deleted=0

update tc set tc.firstname=clemp.first_name,tc.lastName=clemp.Last_Name,tc.employeeId=clemp.Employee_Id
From #timecard_details tc
join CapsPay.Em_Employee clemp on tc.ssn=clemp.ssn and clemp.is_deleted=0
where tc.clientId=clemp.Client_Id
and tc.employeeId is null

update tc set tc.firstname=empm.first_name,tc.lastName=empm.Last_Name
From #timecard_details tc
join CapsPay.Eo_Eor_Employee_Master empm on tc.ssn=empm.ssn and empm.is_deleted=0

update tc set tc.iserrored=1,tc.defaultMsgs=concat(defaultMsgs,'|','Union details defaulted, please fix and re-compute the timecard'),
tc.unionlocalId=defunion.unionLocalId,tc.unionId=defunion.unionId
From #timecard_details tc
join #defaultUnions defunion on tc.timecardTrackingId=defunion.timecardTrackingId
and tc.projectlocationId=defunion.projectlocationId
where tc.unionid is null

update tc set tc.iserrored=1,tc.defaultMsgs=concat(defaultMsgs,'|','Union details defaulted, please fix and re-compute the timecard'),
tc.unionlocalId=defunion.unionLocalId,tc.unionId=defunion.unionId
From #timecard_details tc
join #defaultUnions defunion on tc.timecardTrackingId=defunion.timecardTrackingId
and tc.projectlocationId=defunion.projectlocationId
where tc.unionid!=defunion.unionId and tc.unionId is null

update tc set tc.occupationId=occ.occupation_id
From #timecard_details tc
join CapsPay.Em_Occupation occ on tc.projectemployeeid=occ.project_employee_id and tc.contractUnionScheduleOccupationId =occ.schedule_occupation_id and occ.is_deleted=0


;with distinctOccupationCodes
AS
(Select distinct occ_code,description as occDescription
From CapsPay.hg_schedule_occupation schedocc)

update tc set tc.isErrored=iif(defschedocc.Occ_Code is null,1,isErrored),tc.defaultMsgs=concat(defaultMsgs,'|','Occupation details not matching, please fix and re-compute the timecard')
From #timecard_details tc
left join distinctOccupationCodes defschedocc on tc.occupationcode=defschedocc.occ_code
Where contractunionscheduleoccupationid is null;

update tc set tc.isErrored=1,tc.defaultMsgs=concat(defaultMsgs,'|','There is no occupation mapping for given project employee and occupation code, please fix and re-compute the timecard')
From #timecard_details tc
Where tc.occupationId is null;

Insert Into CapsPay.Tc_Timecard_Header
(Location_Id
,Project_Location_Id
,Client_Prod_Job_Num_Id
,Created_By
,Start_Of_Week
,Contract_Id
,Is_No_Pension
,Occupation_Id
,Pay_Rate
,Rate_Units
,Hourly_Pay_Rate
,Is_Pay_Premium_Ot
,Ot_Premium_Based_On
,Hourly_Ot_Rate
,Prior_Period_Work_Days
,Is_Override_Consec_Days
,Guarantee_Hours
,Guarantee_Days
,Min_Call_Hrs
,Is_Payout_Holiday
,Is_Payout_Vacation
,Is_Payout_Ot_Only
,Is_Payout_St_Only
,Total_Gross
,Total_Expenses
,Total_Otherpay
,Estimated_Gross
,Pay_Freq
,Voucher_Number
,Is_New_Commercial
,Hire_Location_Id
,Is_Allow_Partial_Work_Week
,Pay_Sheet_Id
,Is_Deductions_Calced
,Is_Fringes_Calced
,Temp_Id
,Is_Deleted
,Update_Count
,Updated_On
,Updated_By
,Batch_Id
,Project_Employee_Id
,Eor_Employee_Id
,Timecard_Header_Adjusted_From_Id
,Is_Reduce_Fwt_To_Avoid_Recoup
,Is_Reduce_Swt_To_Avoid_Recoup
,Resident_Geocode
,Work_Period_D
,Work_Period_W
,Work_Period_Bw
,Work_Period_Sm
,Work_Period_M
,Work_Period_Q
,Work_Period_Sa
,Work_Period_A
,Check_Memo
,Is_Flagged
,Is_Cfwt_Exempt
,Is_Sick_Time_Accrual
,Union_Local_Id
,Timecard_Type_Id
,Prev_Timecard_Type_Id
,Is_Calc_Error
,Timecard_Header_Overriden_From_Id
,Is_Sick_Time_Processed
,Created_On
,Is_Auto
,Tc_Automation_Tracking_Id
,Tc_Doc_Page_Num)
Select distinct locationId as Location_Id
,projectlocationId asProject_Location_Id
,null as Client_Prod_Job_Num_Id
,updatedBy Created_By
,startofWeek as Start_Of_Week
,null as Contract_Id
,0 as Is_No_Pension
,occupationId as Occupation_Id
,negotiationRate as Pay_Rate
,'H' as Rate_Units
,hourlyPayRate as Hourly_Pay_Rate
,isPayPremiumOt as Is_Pay_Premium_Ot
,0 as Ot_Premium_Based_On
,0 as Hourly_Ot_Rate
,null as Prior_Period_Work_Days
,0 as Is_Override_Consec_Days
,guaranteeHours as Guarantee_Hours
,guaranteeDays as Guarantee_Days
,minimumCallHours Min_Call_Hrs
,0 as Is_Payout_Holiday
,0 as Is_Payout_Vacation
,0 as Is_Payout_Ot_Only
,0 as Is_Payout_St_Only
,totalGross as Total_Gross
,0 as Total_Expenses
,0 as Total_Otherpay
,estimatedGross as Estimated_Gross
,NULL as Pay_Freq
,null as Voucher_Number
,0 as Is_New_Commercial
,hireLocationId as Hire_Location_Id
,isAllowPartialWorkWeek as Is_Allow_Partial_Work_Week
,null as Pay_Sheet_Id
,isDeductionCalculated as Is_Deductions_Calced
,0 as Is_Fringes_Calced
,null as Temp_Id
,isdeleted as Is_Deleted
,updateCount as Update_Count
,updatedOn as Updated_On
,updatedBy as Updated_By
,batchId as Batch_Id
,projectEmployeeId as Project_Employee_Id
,eorEmployeeId as Eor_Employee_Id
,null as Timecard_Header_Adjusted_From_Id
,0 as Is_Reduce_Fwt_To_Avoid_Recoup
,0 as Is_Reduce_Swt_To_Avoid_Recoup
,null as Resident_Geocode
,null as Work_Period_D
,null as Work_Period_W
,null as Work_Period_Bw
,null as Work_Period_Sm
,null as Work_Period_M
,null as Work_Period_Q
,null as Work_Period_Sa
,null as Work_Period_A
,null as Check_Memo
,0 as Is_Flagged
,0 as Is_Cfwt_Exempt
,0 as Is_Sick_Time_Accrual
,unionlocalId as Union_Local_Id
,timecardTypeId as Timecard_Type_Id
,null as Prev_Timecard_Type_Id
,isErrored as Is_Calc_Error
,null as Timecard_Header_Overriden_From_Id
,0 as Is_Sick_Time_Processed
,updatedOn as Created_On
,0 as Is_Auto
,timecardTrackingId as Tc_Automation_Tracking_Id
,tcDocumentPageNumbers as Tc_Doc_Page_Num 
From #timecard_details tc
Order By eorEmployeeId,projectEmployeeId,startOfWeek

Insert Into CapsPay.Tc_Timecard_Day
(
Timecard_Header_Id
,G_Grid_Index
,Tk1_Val
,Tk2_Val
,Tk3_Val
,Tk4_Val
,Tk5_Val
,Tk6_Val
,Tk7_Val
,Tk8_Val
,Tk9_Val
,Tk10_Val
,Location_Id
,Project_Location_Id
,Client_Prod_Job_Num_Id
,Occupation_Id
,Schedule_Occupation_Id
,G_Date
,G_Day_Of_Week
,G_Work_Day_Num
,Work_Status
,Pay_Rate
,Hourly_Pay_Rate
,Ot_Premium_Based_On
,Hourly_Ot_Rate
,G_Guarantee_Hours
,G_Is_Waive_Mp1
,G_Is_Waive_Mp2
,G_Is_Apply_Grace_Period_1
,G_Is_Apply_Grace_Period_2
,G_Is_Apply_Wrap_Period
,G_Is_Work
,G_Is_On_Prod
,G_Is_Idle
,G_Is_Holiday
,G_Is_Travel
,G_Work_Zone
,Travel_To_Leave
,Travel_To_Arrive
,G_Unpaid_Travel_Hours_To
,Sag_Makeup_Ward_To_In
,Sag_Makeup_Ward_To_Out
,G_Time_In
,G_Is_Ndb
,G_Is_Half_Day
,G_Time_Ndb_In
,G_Time_Ndb_Out
,G_Time_M1_Out
,G_Time_M1_In
,G_Is_Walking_M1
,G_Time_M2_Out
,G_Time_M2_In
,G_Is_Walking_M2
,G_Time_Set_Dismissal
,G_Time_Out
,G_Travel_Hours
,G_Unpaid_Travel_Hours_From
,Sag_Makeup_Ward_From_In
,Sag_Makeup_Ward_From_Out
,Travel_From_Leave
,Travel_From_Arrive
,Sag_Wardrobe
,Sag_Stunt_Adj
,Sag_Smoke_Pay
,Sag_Wet_Pay
,Sag_Nude_Pay
,OT_rule_name
,MP_rule_name
,CD_rule_name
,RV_rule_name
,COD_rule_name
,Rv_Hours
,Rv_Hours_Override
,NP_rule_name
,G_Is_Wet
,G_Is_Smoke
,G_Is_Dust
,G_Is_Snow
,G_Is_Wig
,G_Is_Makeup
,G_Is_Additional_Spot
,G_Is_Photodouble
,G_Is_Integration
,G_Is_Foreign_Use
,G_Bump
,G_Allowance
,G_Other_Adjustment
,G_Stunt_Adjustment
,Is_Day_Ended_In_Gold
,G_Pension_Hours
,Actual_Unpaid_Travel_Hours
,G_Is_Calc_Prod_Fee
,Unworked_Paid_Hrs
,Is_Wk_Tot_Include_Travel
,Venue_High_Hours
,Venue_High_Maint
,Venue_Construct_Hours
,Venue_Construct_Maint
,Venue_Rigging_Hours
,Venue_Rigging_Maint
,Venue_Loading_100
,Venue_Loading_150
,Venue_Loading_200
,Is_Truck_Loading_Bump
,Job_100
,Job_150
,Job_200
,G_Punch_Time_In
,G_Punch_Time_M1_Out
,G_Punch_Time_M1_In
,G_Punch_Time_Out
,Is_Venue_Meal_Paid
,Venue_Base_Maint_100
,Venue_Base_Maint_150
,Venue_Base_Maint_200
,Worked_1X_Hours
,Worked_All_Hours
,Paid_1X_Hours
,Paid_All_Hours
,Is_Hourcard_Day
,Is_Deleted
,Update_Count
,Updated_On
,Updated_By
,Temp_Id
,Sick_Or_Vacation
,Sick_Or_Vacation_Hrs
,Ot_Rule_Id
,Meal_Penalty_Id
,Hg_Consec_Day_Rule_Id
,Hg_Change_Of_Day_Rule_Id
,Hg_Rest_Violation_Rule_Id
,Night_Premium_Id
,G_Pension_Gross
,G_Pension_Units
,Is_Disallow_InOut_Times
,Spread_Of_Hours_Rule_Id
,SOH_Rule_Name
)
Select distinct
 tch.Timecard_Header_Id as Timecard_Header_Id
,gridIndex as G_Grid_Index
,AICPCode as Tk1_Val
,null as Tk2_Val
,null as Tk3_Val
,null as Tk4_Val
,null as Tk5_Val
,null as Tk6_Val
,null as Tk7_Val
,null as Tk8_Val
,null as Tk9_Val
,null as Tk10_Val
,Location_Id as Location_Id
,Project_Location_Id as Project_Location_Id
,null as Client_Prod_Job_Num_Id
,Occupation_Id as Occupation_Id
,null as Schedule_Occupation_Id
,gridDate as G_Date
,tc.gridIndex as G_Day_Of_Week
,null as G_Work_Day_Num
,'Work' as Work_Status
,negotiationRate as Pay_Rate
,hourlyPayRate as Hourly_Pay_Rate
,null as Ot_Premium_Based_On
,hourlyOTRate as Hourly_Ot_Rate
,guaranteeHours as G_Guarantee_Hours
,0 as G_Is_Waive_Mp1
,0 as G_Is_Waive_Mp2
,0 as G_Is_Apply_Grace_Period_1
,0 as G_Is_Apply_Grace_Period_2
,0 as G_Is_Apply_Wrap_Period
,1 as G_Is_Work
,0 as G_Is_On_Prod
,0 as G_Is_Idle
,0 as G_Is_Holiday
,0 as G_Is_Travel
,null as G_Work_Zone
,null as Travel_To_Leave
,null as Travel_To_Arrive
,null as G_Unpaid_Travel_Hours_To
,null as Sag_Makeup_Ward_To_In
,null as Sag_Makeup_Ward_To_Out
,timeIn as G_Time_In
,isNdb as G_Is_Ndb
,null as G_Is_Half_Day
,NDBTimeIn  as G_Time_Ndb_In
,NDBTimeOut  as G_Time_Ndb_Out
,meal1TimeOut  as G_Time_M1_Out
,meal1TimeIn  as G_Time_M1_In
,null as G_Is_Walking_M1
,meal2TimeOut  as G_Time_M2_Out
,meal2TimeIn  as G_Time_M2_In
,0 as G_Is_Walking_M2
,null as G_Time_Set_Dismissal
,timeOut as G_Time_Out
,null as G_Travel_Hours
,null as G_Unpaid_Travel_Hours_From
,null as Sag_Makeup_Ward_From_In
,null as Sag_Makeup_Ward_From_Out
,null as Travel_From_Leave
,null as Travel_From_Arrive
,null as Sag_Wardrobe
,null as Sag_Stunt_Adj
,null as Sag_Smoke_Pay
,null as Sag_Wet_Pay
,null as Sag_Nude_Pay
,null as OT_rule_name
,null as MP_rule_name
,null as CD_rule_name
,null as RV_rule_name
,null as COD_rule_name
,null as Rv_Hours
,null as Rv_Hours_Override
,null as NP_rule_name
,0 as G_Is_Wet
,0 as G_Is_Smoke
,0 as G_Is_Dust
,0 as G_Is_Snow
,0 as G_Is_Wig
,0 as G_Is_Makeup
,0 as G_Is_Additional_Spot
,0 as G_Is_Photodouble
,0 as G_Is_Integration
,0 as G_Is_Foreign_Use
,0 as G_Bump
,0 as G_Allowance
,0 as G_Other_Adjustment
,0 as G_Stunt_Adjustment
,0 as Is_Day_Ended_In_Gold
,0 as G_Pension_Hours
,0 as Actual_Unpaid_Travel_Hours
,0 as G_Is_Calc_Prod_Fee
,0 as Unworked_Paid_Hrs
,0 as Is_Wk_Tot_Include_Travel
,0 as Venue_High_Hours
,0 as Venue_High_Maint
,0 as Venue_Construct_Hours
,0 as Venue_Construct_Maint
,0 as Venue_Rigging_Hours
,0 as Venue_Rigging_Maint
,0 as Venue_Loading_100
,0 as Venue_Loading_150
,0 as Venue_Loading_200
,0 as Is_Truck_Loading_Bump
,0 as Job_100
,0 as Job_150
,0 as Job_200
,0 as G_Punch_Time_In
,0 as G_Punch_Time_M1_Out
,0 as G_Punch_Time_M1_In
,0 as G_Punch_Time_Out
,0 as Is_Venue_Meal_Paid
,0 as Venue_Base_Maint_100
,0 as Venue_Base_Maint_150
,0 as Venue_Base_Maint_200
,0 as Worked_1X_Hours
,0 as Worked_All_Hours
,0 as Paid_1X_Hours
,0 as Paid_All_Hours
,0 as Is_Hourcard_Day
,0 as Is_Deleted
,updateCount as Update_Count
,updatedOn as Updated_On
,updatedBy as Updated_By
,null as Temp_Id
,0 as Sick_Or_Vacation
,0 as Sick_Or_Vacation_Hrs
,null as Ot_Rule_Id
,null as Meal_Penalty_Id
,null as Hg_Consec_Day_Rule_Id
,null as Hg_Change_Of_Day_Rule_Id
,null as Hg_Rest_Violation_Rule_Id
,null as Night_Premium_Id
,0 as G_Pension_Gross
,0 as G_Pension_Units
,0 as Is_Disallow_InOut_Times
,null as Spread_Of_Hours_Rule_Id
,null as SOH_Rule_Name
From #timecard_details tc
join CapsPay.tc_timecard_header tch on tc.timecardTrackingId =tch.Tc_Automation_Tracking_Id and tch.Is_Deleted=0
and tch.batch_id=@P_Batch_Id

update tc set tc.timecardHeaderId=tch.Timecard_Header_Id
From #timecard_details tc
join CapsPay.Tc_Timecard_Header tch on tc.timecardTrackingId=tch.Tc_Automation_Tracking_Id and tch.Is_Deleted=0
where tch.batch_id=@P_Batch_Id

update tc set tc.timecardDayId=tcd.Timecard_Day_Id
From #timecard_details tc
join CapsPay.Tc_Timecard_Day tcd on tc.timecardHeaderId=tcd.Timecard_Header_Id 
and tc.gridDate=tcd.G_Date
and tcd.Is_Deleted=0

--Select top 10 * From CapsPay.tc_expense

--Insert Into CapsPay.tc_expense
--(Expense_Definition_Id
--,Timecard_Header_Id
--,Client_Prod_Job_Num_Id
--,Tk1_Val
--,Tk2_Val
--,Tk3_Val
--,Tk4_Val
--,Tk5_Val
--,Tk6_Val
--,Tk7_Val
--,Tk8_Val
--,Tk9_Val
--,Tk10_Val
--,Expense_Date
--,Expense_Rate
--,Location_Id
--,Expense_Quantity
--,Expense_Amount
--,Is_Deleted
--,Update_Count
--,Updated_On
--,Updated_By
--,Temp_Id
--,Expense_Location
--,Project_Location_Id
--,Is_Split
--,Schedule_Occupation_Id
--,Work_State
--,Sort_Order
--,Is_Multiple
--,Is_Usage
--,Is_Session
--,Scale
--,Is_Vacation
--,Is_Holiday
--,Is_Misc
--,Is_Expense
--,Is_Taxable
--,Is_Compable
--,Is_Fringeable
--,Is_Commissionable
--,Is_Feesable
--,Rev_Mask
--,Exp_Mask
--,Rev_Mask_Corp
--,Exp_Mask_Corp
--,Is_Supplemental_Pay
--,Pay_Type_Id
--,is_worked_hours
--,project_employee_expense_id)

Insert Into CapsPay.tc_timecard_msgs
(Batch_Id
,Timecard_Header_Id
,SSN
,Created_On
,Process_Type
,Severity
,Compute_Msg
,Is_Deleted
,Updated_By)
Select distinct tc.batchId
,tc.timecardHeaderId Timecard_Header_Id
,tc.ssn SSN
,getdate() as Created_On
,'AutoImportDefaults' as Process_Type
,'E' as Severity
,tc.defaultMsgs as Compute_Msg
,0 as Is_Deleted
,10347 as Updated_By
From #timecard_details tc
where isErrored=1;

Select *
From #timecard_details tc
where isErrored=0
COMMIT TRAN;
END TRY
BEGIN CATCH
ROLLBACK TRAN;
THROW;
END CATCH
END