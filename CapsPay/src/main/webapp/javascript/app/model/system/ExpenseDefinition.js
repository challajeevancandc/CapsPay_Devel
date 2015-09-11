/**
 * This is ExpDefinition model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.ExpenseDefinition', {
	extend : 'Ext.data.Model',
	idProperty : 'expenseDefinitionId',
	fields : [
			{
				name : 'expenseDefinitionId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'expenseCode',
				type : 'string'
			},
			{
				name : 'expenseName',
				type : 'string'
			},
			{
				name : 'expenseDescription',
				type : 'string'
			},
			{
				name : 'amPayCode',
				type : 'string'
			},
			{
				name : 'scaleRate',
				type : 'float'
			},
			{
				name : 'taxable',
				type : 'int'
			},
			{
				name : 'fringeable',
				type : 'int'
			},
			{
				name : 'canPayExpenseOnSeparateCheck',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			/* Expense Scale Rate Details */
			{
				name : 'contractId',
				type : 'int'
			}, {
				name : 'contractScaleRate',
				type : 'float'
			} ]
});