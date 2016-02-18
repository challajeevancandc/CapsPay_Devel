/**
 * CrewTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.TimecardDay', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'timecardDayId',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'grindIndex',
		type : 'int'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'occupationId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int'
	}, {
		name : 'gridDate',
		type : 'string'
	}, {
		name : 'gridDayOfWeek',
		type : 'string'
	}, {
		name : 'gridDayNumber',
		type : 'int'
	}, {
		name : 'workStatusId',
		type : 'int'
	}, {
		name : 'workStatus',
		type : 'string'
	}, {
		name : 'payRate',
		type : 'float'
	}, {
		name : 'hourlyPayRate',
		type : 'float'
	}, {
		name : 'otPremiumBasedOn',
		type : 'int'
	}, {
		name : 'guaranteeHours',
		type : 'float'
	}, {
		name : 'isWaiveMp1',
		type : 'int'
	}, {
		name : 'isWaiveMp2',
		type : 'int'
	}, {
		name : 'isApplyGracePeriod1',
		type : 'int'
	}, {
		name : 'isApplyGracePeriod2',
		type : 'int'
	}, {
		name : 'isApplyWrapPeriod',
		type : 'int'
	}, {
		name : 'isWork',
		type : 'int'
	}, {
		name : 'isOnProd',
		type : 'int'
	}, {
		name : 'isIdle',
		type : 'int'
	}, {
		name : 'isHoliday',
		type : 'int'
	}, {
		name : 'isTravel',
		type : 'int'
	}, {
		name : 'isWorkZone',
		type : 'int'
	}, {
		name : 'isTravelToLeave',
		type : 'int'
	}, {
		name : 'isTravelToArrive',
		type : 'int'
	}, {
		name : 'isUnPaidTravelHoursTo',
		type : 'int'
	}, {
		name : 'sagMakeUpWardToIn',
		type : 'float'
	}, {
		name : 'sagMakeUpWardToOut',
		type : 'float'
	}, {
		name : 'sagMakeUpWardFromIn',
		type : 'float'
	}, {
		name : 'sagMakeUpWardFromOut',
		type : 'float'
	}, {
		name : 'timeIn',
		type : 'float'
	}, {
		name : 'isNdb',
		type : 'int'
	}, {
		name : 'isHalfDay',
		type : 'int'
	}, {
		name : 'ndbTimeIn',
		type : 'float'
	}, {
		name : 'ndbTimeOut',
		type : 'float'
	}, {
		name : 'meal1TimeOut',
		type : 'float'
	}, {
		name : 'meal1TimeIn',
		type : 'float'
	}, {
		name : 'isWalkingMeal1',
		type : 'int'
	}, {
		name : 'meal2TimeOut',
		type : 'float'
	}, {
		name : 'meal2TimeIn',
		type : 'float'
	}, {
		name : 'isWalkingMeal2',
		type : 'int'
	}, {
		name : 'timeSetDismissal',
		type : 'float'
	}, {
		name : 'timeOut',
		type : 'float'
	}, {
		name : 'travelHours',
		type : 'float'
	}, {
		name : 'unPaidTravelHoursFrom',
		type : 'float'
	}, {
		name : 'travelFromLeave',
		type : 'float'
	}, {
		name : 'travelFromArrive',
		type : 'float'
	}, {
		name : 'sagWardrobe',
		type : 'float'
	}, {
		name : 'sagStuntAdjustment',
		type : 'float'
	}, {
		name : 'sagSmokePay',
		type : 'float'
	}, {
		name : 'sagWetPay',
		type : 'float'
	}, {
		name : 'sagNudePay',
		type : 'float'
	},{
		name : 'rvHours',
		type : 'float'
	}, {
		name : 'rvHoursOverride',
		type : 'float'
	}, {
		name : 'isWet',
		type : 'int'
	}, {
		name : 'isSmoke',
		type : 'int'
	}, {
		name : 'isDust',
		type : 'int'
	}, {
		name : 'isSnow',
		type : 'int'
	}, {
		name : 'isWig',
		type : 'int'
	}, {
		name : 'isMakeup',
		type : 'int'
	}, {
		name : 'isAdditionalSpot',
		type : 'int'
	}, {
		name : 'isPhotoDouble',
		type : 'int'
	}, {
		name : 'isIntegration',
		type : 'int'
	}, {
		name : 'isForeignUse',
		type : 'int'
	}, {
		name : 'isBump',
		type : 'int'
	}, {
		name : 'isAllowance',
		type : 'int'
	}, {
		name : 'isOtherAdjustment',
		type : 'int'
	}, {
		name : 'isStuntAdjustment',
		type : 'int'
	}, {
		name : 'isDayEndedInGold',
		type : 'int'
	}, {
		name : 'pensionHours',
		type : 'float'
	},{
		name : 'actualUnPaidTravelHours',
		type : 'float'
	}, {
		name : 'isCalcProdFee',
		type : 'int'
	}, {
		name : 'unWorkedPaidHours',
		type : 'float'
	}, {
		name : 'isWorkTotalIncludeTravel',
		type : 'int'
	}, {
		name : 'venueHighHours',
		type : 'float'
	}, {
		name : 'venueHighMaintenance',
		type : 'float'
	}, {
		name : 'venueConstructHours',
		type : 'float'
	}, {
		name : 'venueConstructMaintenance',
		type : 'float'
	}, {
		name : 'venueRiggingHours',
		type : 'float'
	}, {
		name : 'venueRiggingMaintenance',
		type : 'float'
	}, {
		name : 'venueLoading100',
		type : 'float'
	},

	{
		name : 'venueLoading150',
		type : 'float'
	}, {
		name : 'venueLoading200',
		type : 'float'
	}, {
		name : 'isTruckLoadingBump',
		type : 'int'
	}, {
		name : 'job100',
		type : 'float'
	}, {
		name : 'job150',
		type : 'float'
	}, {
		name : 'job200',
		type : 'float'
	}, {
		name : 'punchTimeIn',
		type : 'float'
	}, {
		name : 'punchTimeMeal1Out',
		type : 'float'
	}, {
		name : 'punchTimeMeal1In',
		type : 'float'
	}, {
		name : 'punchTimeOut',
		type : 'float'
	}, {
		name : 'isVenueMealPaid',
		type : 'int'
	},

	{
		name : 'venueBaseMaintenance100',
		type : 'float'
	}, {
		name : 'venueBaseMaintenance150',
		type : 'float'
	}, {
		name : 'venueBaseMaintenance200',
		type : 'float'
	}, {
		name : 'worked1xHours',
		type : 'float'
	}, {
		name : 'workedAllHours',
		type : 'float'
	}, {
		name : 'paid1xHours',
		type : 'float'
	}, {
		name : 'paidAllHours',
		type : 'float'
	}, {
		name : 'isHourcardDay',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updatedOn',
		type : 'string'
	},

	{
		name : 'updatedBy',
		type : 'string'
	}, {
		name : 'sickOrVacation',
		type : 'string'
	}, {
		name : 'sickOrVacationHours',
		type : 'float'
	}, {
		name : 'otRuleId',
		type : 'int'
	}, {
		name : 'mPRuleId',
		type : 'int'
	}, {
		name : 'cdRuleId',
		type : 'int'
	}, {
		name : 'rvRuleId',
		type : 'int'
	}, {
		name : 'npRuleId',
		type : 'int'
	}, {
		name : 'tk1Value',
		type : 'string'
	}, {
		name : 'tk2Value',
		type : 'string'
	}, {
		name : 'tk3Value',
		type : 'string'
	}, {
		name : 'tk4Value',
		type : 'string'
	}, {
		name : 'tk5Value',
		type : 'string'
	}, {
		name : 'tk6Value',
		type : 'string'
	}, {
		name : 'tk7Value',
		type : 'string'
	}, {
		name : 'tk8Value',
		type : 'string'
	}, {
		name : 'tk9Value',
		type : 'string'
	}, {
		name : 'tk10Value',
		type : 'string'
	}, {
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'workEndDate',
		type : 'string'
	}, {
		name : 'unionId',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	} ]

});