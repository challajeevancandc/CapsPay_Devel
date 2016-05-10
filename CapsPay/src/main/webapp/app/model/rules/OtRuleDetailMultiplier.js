Ext.define('CapsPay.model.rules.OtRuleDetailMultiplier', {
	extend : 'Ext.data.Model',
	idProperty : 'ruleMultiplierDetailId',
	fields: [
        {
        	name : 'otRuleDetailId',
			type : 'int'
		}, {
			name : 'ruleMultiplierDetailId',
			type : 'int'
		}, {
			name: 'ruleMultiplier',
			type: 'int'
		}, {
			name: 'ruleHours',
			type: 'float'
		}, {
			name: 'ruleSortIndex',
			type: 'int'
		}, {
			name: 'editable',
			type: 'boolean',
			defaultValue: false
		}
    ]
});