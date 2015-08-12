/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.common.EmployeeType', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'employeeType'
	}, {
		name : 'description'
	}, {
		name : 'isCorp'
	}, {
		name : 'exemptFwt'
	}, {
		name : 'exemptSwt'
	}, {
		name : 'exemptLwt'
	}, {
		name : 'exemptFica'
	}, {
		name : 'exemptMedi'
	}, {
		name : 'exemptFuta'
	}, {
		name : 'exemptSuta'
	}, {
		name : 'exemptSdi'
	}, {
		name : 'symmetryNra'
	}, {
		name : 'allowFedW4Override'
	}, {
		name : 'displayOrder'
	}, {
		name : 'deleted'
	}, {
		name : 'updateCount'
	}, {
		name : 'createDatetime'
	}, {
		name : 'updateDatetime'
	}, {
		name : 'updateUser'
	} ]
});