/**
 * Pool Employee Sick Time Accrual model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.PoolEmployeeSickTimeAccrual', {
	extend : 'Ext.data.Model',
	idProperty : 'poolEmployeeSickTimeAccrualId',
	fields : [{
		name : 'poolEmployeeSickTimeAccrualId',
		type : 'int'
	}, {
		name : 'clientSickTimePoolId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'sickTimeAccrualRuleId',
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
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'maximumAccrualPerYear',
		type : 'int'
	}, {
		name : 'isApplySickTime',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'availableBalanceCap',
		type : 'int'
	}, {
		name : 'isForceEligibility',
		type : 'int'
	}, {
		name : 'frontLoadHours',
		type : 'int'
	}, {
		name : 'updateUser',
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
	}]
});