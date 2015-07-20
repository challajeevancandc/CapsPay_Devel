Ext.define('CapsPay.model.rules.RestViolationRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* Rest Violation Rules model for grid store */
			{
				name : 'id'
			},
			{
				name : 'ruleName'
			},
			{
				name : 'description'
			},
			{
				name : 'isActive'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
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
				name : 'band1Daily'
			},
			{
				name : 'interval'
			},
			{
				name : 'band2Daily'
			},
			{
				name : 'band3Daily'
			},
			{
				name : 'rule1PaymentDaily'
			},
			{
				name : 'rule1DurationDaily'
			},
			{
				name : 'rule2PaymentDaily'
			},
			{
				name : 'rule2DurationDaily'
			},
			{
				name : 'rule3PaymentDaily'
			},
			{
				name : 'rule3DurationDaily'
			},
			{
				name : 'weeklyDay1StartTime'
			},
			{
				name : 'weekly5dayPaymentBand1'
			},
			{
				name : 'weekly5dayDurationBand1'
			},
			{
				name : 'weekly5dayWeekendLenBand1'
			},
			{
				name : 'weekly5dayPaymentBand2'
			},
			{
				name : 'weekly5dayDurationBand2'
			},
			{
				name : 'weekly5dayWeekendLenBand2'
			},
			{
				name : 'weekly6dayPayment'
			},
			{
				name : 'weekly6dayDuration'
			},
			{
				name : 'weekly6dayWeekendLen'
			},
			{
				name : 'weekly7dayPayment'
			},
			{
				name : 'weekly7dayDuration'
			},
			{
				name : 'weekly7dayWeekendLen'
			},
			{
				name : 'rvTotalCap'
			},
			{
				name : 'rvMultiplierCap'
			},
			{
				name : 'amAdjustmentHrs'
			},
			{
				name : 'pmAdjustmentHrs'
			},
			{
				name : 'portalToPortal'
			},
			{
				name : 'multiBand'
			},
			{
				name : 'inclTravelAM'
			},
			{
				name : 'inclTravelPM'
			},
			{
				name : 'inclMkupAM'
			},
			{
				name : 'inclMkupPM'
			},
			{
				name : 'allowOverrides'
			},
			{
				name : 'calcOnElapsed'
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