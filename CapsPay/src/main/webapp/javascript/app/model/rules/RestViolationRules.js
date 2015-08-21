Ext.define('CapsPay.model.rules.RestViolationRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* Rest Violation Rules model for grid store */
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'ruleName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},

			/* Rest Violation Rules details model for grid store */
			{
				name : 'band1Daily',
				type : 'float'
			},
			{
				name : 'interval',
				type : 'int'
			},
			{
				name : 'band2Daily',
				type : 'float'
			},
			{
				name : 'band3Daily',
				type : 'float'
			},
			{
				name : 'rule1PaymentDaily',
				type : 'string'
			},
			{
				name : 'rule1DurationDaily',
				type : 'string'
			},
			{
				name : 'rule2PaymentDaily',
				type : 'string'
			},
			{
				name : 'rule2DurationDaily',
				type : 'string'
			},
			{
				name : 'rule3PaymentDaily',
				type : 'string'
			},
			{
				name : 'rule3DurationDaily',
				type : 'string'
			},
			{
				name : 'weeklyDay1StartTime',
				type : 'float'
			},
			{
				name : 'weekly5dayPaymentBand1',
				type : 'string'
			},
			{
				name : 'weekly5dayDurationBand1',
				type : 'string'
			},
			{
				name : 'weekly5dayWeekendLenBand1',
				type : 'float'
			},
			{
				name : 'weekly5dayPaymentBand2',
				type : 'string'
			},
			{
				name : 'weekly5dayDurationBand2',
				type : 'string'
			},
			{
				name : 'weekly5dayWeekendLenBand2',
				type : 'float'
			},
			{
				name : 'weekly6dayPayment',
				type : 'string'
			},
			{
				name : 'weekly6dayDuration',
				type : 'string'
			},
			{
				name : 'weekly6dayWeekendLen',
				type : 'float'
			},
			{
				name : 'weekly7dayPayment',
				type : 'string'
			},
			{
				name : 'weekly7dayDuration',
				type : 'string'
			},
			{
				name : 'weekly7dayWeekendLen',
				type : 'float'
			},
			{
				name : 'rvTotalCap',
				type : 'float'
			},
			{
				name : 'rvMultiplierCap',
				type : 'int'
			},
			{
				name : 'amAdjustmentHrs',
				type : 'float'
			},
			{
				name : 'pmAdjustmentHrs',
				type : 'float'
			},
			{
				name : 'portalToPortal',
				type : 'int'
			},
			{
				name : 'multiBand',
				type : 'int'
			},
			{
				name : 'inclTravelAM',
				type : 'int'
			},
			{
				name : 'inclTravelPM',
				type : 'int'
			},
			{
				name : 'inclMkupAM',
				type : 'int'
			},
			{
				name : 'inclMkupPM',
				type : 'int'
			},
			{
				name : 'allowOverrides',
				type : 'int'
			},
			{
				name : 'calcOnElapsed',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			}

	]

});