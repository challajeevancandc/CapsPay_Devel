/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeMatch', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeMasterId',
	fields : [{
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'eorEmployeeMasterId',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'termDate',
		type : 'string'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'middleInitial',
		type : 'string'
	}, {
		name : 'gender',
		type : 'string'
	}, {
		name : 'citizenStatus',
		type : 'string'
	}, {
		name : 'employeeTypeId',
		type : 'int'
	}, {
		name : 'employeeType',
		type : 'string'
	}, {
		name : 'eorLoanOutCorpId',
		type : 'int'
	}, {
		name : 'birthDate',
		type : 'string'
	}, {
		name : 'eorHireDate',
		type : 'string'
	}, {
		name : 'ethnicity',
		type : 'string'
	}, {
		name : 'email',
		type : 'string'
	}, {
		name : 'phone1',
		type : 'string'
	}, {
		name : 'phone2',
		type : 'string'
	}, {
		name : 'payFrequency',
		type : 'string'
	}, {
		name : 'homeVenue',
		type : 'string'
	}, {
		name : 'homeDivision',
		type : 'string'
	}, {
		name : 'homeDepartment',
		type : 'string'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'fullAddress',
		type : 'string'
	}, {
		name : 'city',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'country',
		type : 'string'
	}, {
		name : 'zip',
		type : 'string'
	}, {
		name : 'geocode',
		type : 'string'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'alternateEmployeeId',
		type : 'int'
	}]
});