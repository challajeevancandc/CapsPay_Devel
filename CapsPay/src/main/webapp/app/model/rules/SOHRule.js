Ext.define('CapsPay.model.rules.SOHRule', {
	extend : 'Ext.data.Model',
	idProperty : 'sohRuleId',
	fields : [{
		name : 'sohRuleId',
		type : 'int'
	}, {
		name : 'ruleName',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'workState',
		type : 'string'
	}, {
		name : 'locationId',
		type : 'int'
	}]
});