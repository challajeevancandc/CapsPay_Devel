Ext.define('CapsPay.model.rules.ConsecDayRuleDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'consecutiveDayRuleDetailId',
	fields : [
			/* consec day rules details model  */
			{
				name:'consecutiveDayRuleDetailId',
				type : 'int'
			},
			{
				name:'consecutiveDayRuleId',
				type : 'int'
			},
			{
				name:'dayType',
				type : 'int'
			},
			{
				name:'countsToConsec',
				type : 'int'
			},
			{
				name:'countsToWorkweek',
				type : 'int'
			},
			{
				name:'countsTo2ConsecIdle',
				type : 'int'
			},
			{
				name:'includeInWklyOtTotal',
				type : 'int'
			},
			{
				name:'includeDayInWklyGuar',
				type : 'int'
			},
			{
				name:'payCode',
				type : 'string'
			},
			{
				name:'payRateSrc',
				type : 'string'
			},
			{
				name:'consecutiveDayPayBandId',
				type : 'int'
			},
			{
				name:'payHours',
				type : 'float'
			},
			{
				name:'otPremium',
				type : 'float'
			},
			{
				name:'pensionCode',
				type : 'string'
			},
			{
				name:'pensionHours',
				type : 'float'
			},
			{
				name:'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			}
			
			]

});