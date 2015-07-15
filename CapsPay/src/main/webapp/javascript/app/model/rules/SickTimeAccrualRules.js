/**
 * Sick Time Accrual Rules model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.SickTimeAccrualRules', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'ruleName'
			},
			{
				name : 'state'
			},
			{
				name : 'city'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			}, {
				name : 'employeeMinWorkHours'
			}, {
				name : 'employeeMinWorkDays'
			}, {
				name : 'employeeMinWeeklyWorkHours'
			}, {
				name : 'minEmployeesCount'
			}, {
				name : 'maxEmployeeCount'
			}, {
				name : 'accrualMinHours'
			}, {
				name : 'accrualRate'
			}, {
				name : 'maxAccrualPerYear'
			}, {
				name : 'isBalanceCarryOver'
			}, {
				name : 'isPayout'
			}, {
				name : 'isCarryOnRehire'
			}, {
				name : 'rehiredMonths'
			}, {
				name : 'waitPeriodDays'
			}, {
				name : 'ruleOrder'
			}, {
				name : 'isActive'
			}, {
				name : 'deleted'
			} ]
});