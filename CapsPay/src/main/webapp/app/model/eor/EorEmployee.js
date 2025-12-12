/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployee', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeId',
	fields : [{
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
		name : 'alternateEmployeeID',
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
	}, {
		name :'agentName',
		type :'string'
	}, {
		name: 'agentAddress',
		type: 'string'
	}, {
		name: 'clientEmployeeAlternateID',
		type: 'int'
	}, {
		name:'clientNumber',
		type:'string'
	}, {
		name: 'fedId',
		type: 'string'
	}]
});