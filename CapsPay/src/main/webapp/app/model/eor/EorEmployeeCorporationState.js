/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeCorporationState', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeCorporationStateId',
	fields : [{
		name : 'eorEmployeeCorporationStateId',
		type : 'int'
	}, {
		name : 'eorEmployeeCorporationId',
		type : 'int'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'stateRegistrationId',
		type : 'string'
	}, {
		name : 'status',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'eddRegistrationNumber',
		type : 'string'
	}, {
		name : 'verificationEffectiveDate',
		type : 'string'
	}, {
		name : 'verificationExpiryDate',
		type : 'string'
	}]
});