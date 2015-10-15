Ext.define('CapsPay.model.rules.ConsecDayRules', {
	extend : 'Ext.data.Model',
	idProperty : 'consecutiveDayRuleId',
	fields : [
			/* consec day rule model for grid store */
			{
				name : 'consecutiveDayRuleId',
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
				name : 'any2IdleDaysBreakWk',
				type : 'int'
			},
			{
				name : 'mustWorkBefore',
				type : 'int'
			},
			{
				name : 'mustWorkAfter',
				type : 'int'
			},
			{
				name : 'idleBeforeAfterOk',
				type : 'int'
			},
			{
				name : 'mustBeDay15',
				type : 'int'
			},
			{
				name : 'roundingMins',
				type : 'int'
			},
			{
				name : 'isWork',
				type : 'int'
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			/* consec day rules details model for grid store */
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
				name:'idconsecDayPayBand',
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
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
			}
			
			]

});