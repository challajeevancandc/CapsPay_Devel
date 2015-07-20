Ext.define('CapsPay.model.rules.ConsecDayRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* consec day rule model for grid store */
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
				name : 'any2IdleDaysBreakWk'
			},
			{
				name : 'mustWorkBefore'
			},
			{
				name : 'mustWorkAfter'
			},
			{
				name : 'idleBeforeAfterOK'
			},
			{
				name : 'mustBeDay15'
			},
			{
				name : 'roundingMins'
			},
			{
				name : 'isWork'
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
			
			
			/* consec day rules details model for grid store */
			{
				name:'dayType'
			},
			{
				name:'countsToConsec'
			},
			{
				name:'countsToWorkweek'
			},
			{
				name:'countsTo2ConsecIdle'
			},
			{
				name:'includeInWklyOtTotal'
			},
			{
				name:'includeDayInWklyGuar'
			},
			{
				name:'payCode'
			},
			{
				name:'payRateSrc'
			},
			{
				name:'idconsecDayPayBand'
			},
			{
				name:'payHours'
			},
			{
				name:'otPremium'
			},
			{
				name:'pensionCode'
			},
			{
				name:'pensionHours'
			},
			{
				name:'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			}
			
			]

});