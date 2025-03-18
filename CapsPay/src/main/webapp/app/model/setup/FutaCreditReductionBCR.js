
Ext.define('CapsPay.model.setup.FutaCreditReductionBCR', {
	extend : 'Ext.data.Model',
	idProperty : 'futaCreditReductionBCRBillingId',
	fields : [{
		name : 'futaCreditReductionBCRBillingId',
		type : 'int'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'year',
		type : 'int'
	}, {
		name : 'rate',
		type : 'float'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'createdUser',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});