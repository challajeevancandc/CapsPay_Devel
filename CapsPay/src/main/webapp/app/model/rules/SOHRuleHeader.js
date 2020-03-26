Ext.define('CapsPay.model.rules.SOHRuleHeader', {
	extend : 'Ext.data.Model',
	idProperty : 'sohRuleHeaderId',
	fields : [{
		name : 'sohRuleHeaderId',
		type : 'int'
	}, {
		name : 'sohRuleId',
		type : 'int'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'elapsedHours',
		type : 'float'
	}, {
		name : 'minimumWage',
		type : 'float'
	}, {
		name : 'deleted',
		type : 'int'
	}]
});