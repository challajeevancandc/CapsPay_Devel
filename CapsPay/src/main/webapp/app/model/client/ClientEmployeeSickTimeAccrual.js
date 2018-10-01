/**
 * Client Employee Sick Time Accrual model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientEmployeeSickTimeAccrual', {
	extend : 'Ext.data.Model',
	idProperty : 'clientEmployeeSickTimeAccrualId',
	fields : [{
		name : 'clientEmployeeSickTimeAccrualId',
		type : 'int'
	},{
		name : 'sickTimeAccrualRuleId',
		type : 'int'
	},{
		name : 'clientId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'ruleName',
		type : 'string'
	}, {
		name : 'maximumAccrualPerYear',
		type : 'int'
	}, {
		name : 'isApplySickTime',
		type : 'int'
	}, {
		name : 'availableBalanceCap',
		type : 'int'
	}, {
		name : 'frontLoadHours',
		type : 'int'
	}, {
		name : 'isForceEligibility',
		type : 'int'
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