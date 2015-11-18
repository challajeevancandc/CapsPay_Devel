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
				name : 'consecutiveDayRuleName',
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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}		
			]

});