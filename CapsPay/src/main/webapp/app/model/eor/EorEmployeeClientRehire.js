/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeClientRehire', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeClientRehireId',
	fields : [ {
		name : 'eorEmployeeClientRehireId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientHireDate',
		type : 'string'
	}, {
		name : 'rehireDate',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}
	]
});