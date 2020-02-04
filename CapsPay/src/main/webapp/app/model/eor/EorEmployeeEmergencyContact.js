/**
 * EorEmployeeEmergencyContact model
 * 
 * @author ktonduru
 */

Ext.define('CapsPay.model.eor.EorEmployeeEmergencyContact', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeEmergencyContactId',
	fields : [{
		name : 'eorEmployeeEmergencyContactId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'middleInitial',
		type : 'string'
	},{
		name : 'address1',
		type : 'string'
	}, {
		name : 'address2',
		type : 'string'
	}, {
		name : 'city',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'zip',
		type : 'string'
	}, {
		name : 'country',
		type : 'string'
	}, {
		name : 'relationship',
		type : 'string'
	}, {
		name : 'homephone',
		type : 'string'
	},{
		name : 'dayphone',
		type : 'string'
	},{
		name : 'mobilephone',
		type : 'string'
	},{
		name : 'deleted',
		type : 'int'
	},  {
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
		name : 'userId',
		type : 'string'
	}]
});