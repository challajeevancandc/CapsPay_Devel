Ext.define('CapsPay.model.system.TaxStates', {
	extend : 'Ext.data.Model',
	idProperty : 'taxStateId',
	fields : [{
		name : 'taxStateId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'name',
		type : 'string'
	}, {
		name : 'stateNum',
		type : 'string'
	}, {
		name : 'isDefaultFedW4',
		type : 'int'
	}, {
		name : 'isNondiscretionary',
		type : 'int'
	}, {
		name : 'isAffectsMpRule',
		type : 'int'
	}, {
		name : 'isAffectsOtRule',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]

});