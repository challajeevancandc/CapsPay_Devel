/**
 * Client - EorClientEmployee model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.EorClientEmployee', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'clientEmployeeId',
		convert : function(value) {
			return (value == null || value == 0) ? null : value;
		},
		type : 'int'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'sscn',
		type : 'string'
	}, {
		name : 'employeeType',
		type : 'string'
	}, {
		name : 'employeeTypeId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}]
});