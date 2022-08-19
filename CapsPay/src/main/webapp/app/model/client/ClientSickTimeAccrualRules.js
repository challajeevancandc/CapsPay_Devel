/**
 * Client Sick Time Accrual Rules model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientSickTimeAccrualRules', {
	extend : 'Ext.data.Model',
	idProperty : 'clientSickTimeAccrualRuleId',
	fields : [{
		name : 'clientSickTimeAccrualRuleId',
		type : 'int'
	},{
		name : 'sickTimeAccrualRuleId',
		type : 'int'
	},{
		name : 'clientId',
		type : 'int'
	}, {
		name : 'ruleName',
		type : 'string'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'employeeMinimumWorkHours',
		type : 'int'
	}, {
		name : 'employeeMinimumWorkDays',
		type : 'int'
	}, {
		name : 'employeeMinimumWeeklyWorkHours',
		type : 'int'
	}, {
		name : 'minimumEmployeeCount',
		type : 'int'
	}, {
		name : 'maximumEmployeeCount',
		type : 'int'
	}, {
		name : 'accrualMinimumHours',
		type : 'int'
	}, {
		name : 'accrualRate',
		type : 'float'
	}, {
		name : 'maximumAccrualPerYear',
		type : 'int'
	}, {
		name : 'isBalanceCarryOver',
		type : 'int'
	}, {
		name : 'isPayout',
		type : 'int'
	}, {
		name : 'isCarryOnRehire',
		type : 'int'
	}, {
		name : 'rehiredDays',
		type : 'int'
	}, {
		name : 'waitPeriodDays',
		type : 'int'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'balanceCarryOverCap',
		type : 'int'
	}, {
		name : 'availableBalanceCap',
		type : 'int'
	}, {
		name : 'isShowOnCheckStub',
		type : 'int'
	}, {
		name : 'isForceEligibility',
		type : 'int'
	}, {
		name : 'frontLoadAllEmployees',
		type : 'int'
	}, {
		name : 'isShowLastPayPeriodBalance',
		type : 'int'
	}, {
		name : 'isDisplayYTDSickTime',
		type : 'int'
	},{
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateCount',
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