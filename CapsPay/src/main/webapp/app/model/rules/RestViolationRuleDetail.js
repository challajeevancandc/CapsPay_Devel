Ext.define('CapsPay.model.rules.RestViolationRuleDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'restViolationRuleDetailId',
	fields : [
	/* Rest Violation Rules details model for grid store */
	{
		name : 'restViolationRuleDetailId',
		type : 'int'
	}, {
		name : 'restViolationRuleId',
		type : 'int'
	}, {
		name : 'band1Daily',
		type : 'float'
	}, {
		name : 'interval',
		type : 'int'
	}, {
		name : 'band2Daily',
		type : 'float'
	}, {
		name : 'band3Daily',
		type : 'float'
	}, {
		name : 'rule1PaymentDaily',
		type : 'string'
	}, {
		name : 'rule1DurationDaily',
		type : 'string'
	}, {
		name : 'flat1',
		type : 'float'
	},{
		name : 'rule2PaymentDaily',
		type : 'string'
	},{
		name : 'flat2',
		type : 'float'
	}, {
		name : 'rule2DurationDaily',
		type : 'string'
	}, {
		name : 'flat3',
		type : 'float'
	},{
		name : 'rule3PaymentDaily',
		type : 'string'
	}, {
		name : 'rule3DurationDaily',
		type : 'string'
	}, {
		name : 'weeklyDay1StartTime',
		type : 'float'
	}, {
		name : 'weekly5DayPaymentBand1',
		type : 'string'
	}, {
		name : 'weekly5DayDurationBand1',
		type : 'string'
	}, {
		name : 'weekly5Day1RestPeriod',
		type : 'float'
	}, {
		name : 'weekly5DayPaymentBand2',
		type : 'string'
	}, {
		name : 'weekly5DayDurationBand2',
		type : 'string'
	}, {
		name : 'weekly5Day2RestPeriod',
		type : 'float'
	}, {
		name : 'weekly6DayPayment',
		type : 'string'
	}, {
		name : 'weekly6DayDuration',
		type : 'string'
	}, {
		name : 'weekly6DayRestPeriod',
		type : 'float'
	}, {
		name : 'weekly7DayPayment',
		type : 'string'
	}, {
		name : 'weekly7DayDuration',
		type : 'string'
	}, {
		name : 'weekly7DayRestPeriod',
		type : 'float'
	}, {
		name : 'rvTotalCap',
		type : 'float'
	}, {
		name : 'rvMultiplierCap',
		type : 'int'
	}, {
		name : 'amAdjustmentHours',
		type : 'float'
	}, {
		name : 'pmAdjustmentHours',
		type : 'float'
	}, {
		name : 'portalToPortal',
		type : 'int'
	}, {
		name : 'isMultiBand',
		type : 'int'
	}, {
		name : 'includeTravelAm',
		type : 'int'
	}, {
		name : 'includeTravelPm',
		type : 'int'
	}, {
		name : 'includeMakeupAm',
		type : 'int'
	}, {
		name : 'includeMakeupPm',
		type : 'int'
	}, {
		name : 'allowOverrides',
		type : 'int'
	}, {
		name : 'calcOnElapsed',
		type : 'int'
	}, {
		name : 'effectiveDate',
		type : 'string'/*
						 * , convert : function(v, record) { return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat()); }
						 */
	}, {
		name : 'deleted',
		type : 'int'
	},{
		name : 'isInterval1',
		type : 'int'
	},{
		name : 'isInterval2',
		type : 'int'
	},{
		name : 'isInterval3',
		type : 'int'
	},{
		name : 'interval1',
		type : 'int'
	},{
		name : 'interval2',
		type : 'int'
	},{
		name : 'interval3',
		type : 'int'
	},{
		name : 'restPeriod1',
		type : 'float'
	},{
		name : 'restPeriod2',
		type : 'float'
	},{
		name : 'restPeriod3',
		type : 'float'
	}, {
		name : 'weekly5Day1PenaltyDur',
		type : 'string'
	}, {
		name : 'weekly5Day2PenaltyDur',
		type : 'string'
	}, {
		name : 'weekly6DayPenaltyDur',
		type : 'string'
	}, {
		name : 'weekly7DayPenaltyDur',
		type : 'string'
	}

	]

});