Ext.define('CapsPay.model.rules.MPRules', {
	extend : 'Ext.data.Model',
	idProperty : 'mpRuleId',
	fields : [
			{
				name : 'mpRuleId',
				type : 'int'
			},
			{
				name : 'mpRuleNum',
				type : 'int'
			},
			{
				name : 'mpName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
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
			},{
				name : 'userId',
				type : 'string'
			} ],
	hasMany : 'CapsPay.model.rules.MPRuleDetail'
});