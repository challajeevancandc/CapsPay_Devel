/**
 * CrewTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.TimecardDay', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'timecardDayId',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'gridIndex',
		type : 'int'
	}, {
		name : 'locationId',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'locationCode',
		type : 'string'
	}, {
		name : 'projectLocationId',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'clientProductionJobNumberId',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'occupationCode',
		type : 'string'
	}, {
		name : 'occupationId',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'contractUnionScheduleOccupationId',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'jobTitle',
		type : 'string'
	}, {
		name : 'gridDate',
		type : 'string'
	}, {
		name : 'gridDayNumber',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'gridConsecutiveDay',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	},
	/*
	 * { name : 'workStatusId', convert : function(value) { return (value == null || value == 0) ? "" : value; }, type : 'int' },
	 */
	{
		name : 'workStatus',
		type : 'string'
	}, {
		name : 'workStatusDescription',
		type : 'string'
	}, {
		name : 'workZone',
		type : 'string'
	}, {
		name : 'workZoneDescription',
		type : 'string'
	}, {
		name : 'payRate',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.000000");
		},
		type : 'float'
	}, {
		name : 'scaleOtRate',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'hourlyPayRate',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'hourlyScaleRate',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'hourlyOtRate',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'otPremiumBasedOn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		},
		type : 'int'
	}, {
		name : 'guaranteeHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isWaiveMp1',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isWaiveMp2',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	},/*
		 * { name : 'isWaiveNp', convert : function(value) { return (value == null || value == 0) ? false : true; }, type : 'int' }, { name : 'isWaive150', convert : function(value) { return (value == null || value == 0) ? false : true; }, type : 'int' },
		 */

	{
		name : 'isApplyGracePeriod1',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isApplyGracePeriod2',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isApplyWrapPeriod',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isWork',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isProduction',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isIdle',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isHoliday',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isTravel',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	},
	/*
	 * { name : 'isWorkZone', convert : function(value) { return (value == null || value == 0) ? false : true; }, type : 'int' }, { name : 'isTravelToLeave', convert : function(value) { return (value == null || value == 0) ? false : true; }, type : 'int' },
	 */

	{
		name : 'travelToLeave',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	},
	/*
	 * { name : 'isTravelToArrive', convert : function(value) { return (value == null || value == 0) ? false : true; }, type : 'int' },
	 */

	{
		name : 'travelToArrive',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	},
	/*
	 * { name : 'isUnPaidTravelHoursTo', convert : function(value) { return (value == null || value == 0) ? false : true; }, type : 'int' },
	 */
	{
		name : 'unPaidTravelHoursTo',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagMakeUpWardToIn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagMakeUpWardToOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagMakeUpWardFromIn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagMakeUpWardFromOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'timeIn',
		convert : Helper.timecardInputConverter,
		type : 'float'
	}, {
		name : 'isNdb',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isHalfDay',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'ndbTimeIn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'ndbTimeOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'meal1TimeOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'meal1TimeIn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isWalkingMeal1',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'meal2TimeOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'meal2TimeIn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isWalkingMeal2',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'timeSetDismissal',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'timeOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'travelHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'unPaidTravelHoursFrom',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'travelFromLeave',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'travelFromArrive',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagWardrobe',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagStuntAdjustment',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagSmokePay',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagWetPay',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'sagNudePay',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'rvHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'rvHoursOverride',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isWet',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isSmoke',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isDust',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isSnow',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isWig',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isMakeup',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isAdditionalSpot',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isPhotoDouble',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'isIntegration',
		type : 'int'
	}, {
		name : 'isForeignUse',
		type : 'int'
	}, {
		name : 'bump',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'allowance',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'otherAdjustment',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	},
	/*
	 * { name : 'isStuntAdjustment', type : 'int' },
	 */

	{
		name : 'isDayEndedInGold',
		type : 'int'
	}, {
		name : 'pensionHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'actualUnPaidTravelHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isCalcProdFee',
		type : 'int'
	}, {
		name : 'unWorkedPaidHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isWorkTotalIncludeTravel',
		type : 'int'
	}, {
		name : 'venueHighHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueHighMaintenance',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueConstructHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueConstructMaintenance',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueRiggingHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueRiggingMaintenance',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueLoading100',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	},

	{
		name : 'venueLoading150',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueLoading200',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isTruckLoadingBump',
		type : 'int'
	}, {
		name : 'job100',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'job150',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'job200',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'punchTimeIn',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'punchTimeMeal1Out',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'punchTimeMeal1In',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'punchTimeOut',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'isVenueMealPaid',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	}, {
		name : 'venueBaseMaintenance100',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueBaseMaintenance150',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'venueBaseMaintenance200',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'worked1xHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'workedAllHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'paid1xHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'paidAllHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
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
	}, {
		name : 'updatedBy',
		type : 'string'
	}, {
		name : 'sickOrVacation',
		type : 'string'
	}, {
		name : 'sickOrVacationHours',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'otRuleId',
		type : 'int'
	}, {
		name : 'mpRuleId',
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
		type : 'string'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'pensionGross',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	}, {
		name : 'pensionUnits',
		convert : function(value) {
			return (value == null || value == 0) ? "" : Ext.util.Format.number(value, "0.00");
		},
		type : 'float'
	},{
		name : 'crewCallTime',
		type : 'float'
	}, {
		name : 'is111MpApproved',
		convert : function(value) {
			return (value == null || value == 0) ? false : true;
		},
		type : 'int'
	},{
		name : '_mpInitDone',
		type : 'int'
	}],
	convertOnSet: false
});