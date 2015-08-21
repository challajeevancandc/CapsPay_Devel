/**
 * Sick Time Accrual Rules model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.SickTimeAccrualRules', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'ruleName',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'city',
				type : 'string'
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
				name : 'employeeMinWorkHours',
				type : 'int'
			}, {
				name : 'employeeMinWorkDays',
				type : 'int'
			}, {
				name : 'employeeMinWeeklyWorkHours',
				type : 'int'
			}, {
				name : 'minEmployeesCount',
				type : 'int'
			}, {
				name : 'maxEmployeeCount',
				type : 'int'
			}, {
				name : 'accrualMinHours',
				type : 'int'
			}, {
				name : 'accrualRate',
				type : 'int'
			}, {
				name : 'maxAccrualPerYear',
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
				name : 'rehiredMonths',
				type : 'int'
			}, {
				name : 'waitPeriodDays',
				type : 'int'
			}, {
				name : 'ruleOrder',
				type : 'int'
			}, {
				name : 'isActive',
				type : 'int'
			}, {
				name : 'deleted',
				type : 'int'
			} ]
});