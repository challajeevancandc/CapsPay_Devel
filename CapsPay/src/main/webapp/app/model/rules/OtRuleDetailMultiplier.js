Ext.define('CapsPay.model.rules.OtRuleDetailMultiplier', {
	extend : 'Ext.data.Model',
	idProperty : 'ruleMultiplierDetailId',
	fields : [{
		name : 'otRuleDetailId',
		type : 'int'
	}, {
		name : 'ruleMultiplierDetailId',
		type : 'int'
	}, {
		name : 'ruleMultiplier',
		type : 'float'
	}, {
		name : 'ruleHours',
		type : 'float'
	}, {
		name : 'ruleSortIndex',
		type : 'int'
	}]
});