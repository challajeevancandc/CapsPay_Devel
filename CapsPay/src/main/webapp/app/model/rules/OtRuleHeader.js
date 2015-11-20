Ext.define('CapsPay.model.rules.OtRuleHeader', {
	extend : 'Ext.data.Model',
	idProperty : 'otRuleHeaderId',
	fields : [
		{
			name : 'otRuleHeaderId',
			type : 'int'
		}, {
			name : 'otRuleId',
			type : 'int'
		}, {
			name : 'otRuleLongDayId',
			type : 'int'
		}, {
			name : 'effectiveDate',
			type : 'string'/*,
			convert : function(v, record) {
				return Ext.util.Format.date(new Date(
						record.data.effectiveDate), Helper
						.getDefaultDateFormat());
			}*/
		}, {
			name : 'workTotal1x',
			type : 'float'
		}, {
			name : 'workTotalCalcMethod',
			type : 'string'
		}, {
			name : 'ruleCalcMethod',
			type : 'string'
		}, {
			name : 'otCalcElapsed',
			type : 'int'
		}, {
			name : 'goldCalcElapsed',
			type : 'int'
		}, {
			name : 'previousWorkConsecutiveDays',
			type : 'int'
		}, {
			name : 'workTotalDaysToCount',
			type : 'int'
		}, {
			name : 'workTotalIncludeTravel',
			type : 'int'
		}, {
			name : 'dailyUnpaidTravel',
			type : 'float'
		}, {
			name : 'default100x',
			type : 'float'
		}, {
			name : 'default150x',
			type : 'float'
		}, {
			name : 'default200x',
			type : 'float'
		}, {
			name : 'deleted',
			type : 'int'
		}, {
			name : 'updateCount',
			type : 'int'
		}, {
			name : 'updateUser',
			type : 'int'
		} 
	],
	hasMany : 'CapsPay.model.rules.OtRuleDetail'

});