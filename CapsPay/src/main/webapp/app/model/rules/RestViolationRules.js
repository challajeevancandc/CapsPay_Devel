Ext.define('CapsPay.model.rules.RestViolationRules', {
	extend : 'Ext.data.Model',
	idProperty : 'restViolationRuleId',
	fields : [
			/* Rest Violation Rules model for grid store */
			{
				name : 'restViolationRuleId',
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
	],
	hasMany : 'CapsPay.model.rules.RestViolationRuleDetail'

});