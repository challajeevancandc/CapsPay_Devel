/**
 * This is State Minimum Call model
 * 
 * @author varun.malempati
 */

Ext.define('CapsPay.model.setup.StateMinCall', {
	extend : 'Ext.data.Model',
	idProperty : 'stateMinCallId',
	fields : [{
		name : 'stateMinCallId',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'unionId',
		type : 'string'
	}, {
		name : 'stateCode',
		type : 'string'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'locationCode',
		type : 'string'
	}, {
		name : 'minCall',
		type : 'float'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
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