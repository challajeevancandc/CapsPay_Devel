/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeExternal', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'employeeType',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'phone',
		type : 'string'
	}, {
		name : 'corporationName',
		type : 'string'
	}, {
		name : 'fullAddress',
		type : 'string'
	}
	]
});