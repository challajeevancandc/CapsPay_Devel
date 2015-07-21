/**
 * This is ExpDefinition model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.ExpDefinition', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'expenseCode'
	}, {
		name : 'expenseName'
	}, {
		name : 'expenseDescription'
	}, {
		name : 'amPayCode'
	}, {
		name : 'scaleRate'
	}, {
		name : 'taxable'
	}, {
		name : 'fringeable'
	}, {
		name : 'paySepCheck'
	}, {
		name : 'deleted'
	}, {
		name : 'updateCount'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(
					record.data.updateDatetime), Helper
					.getDefaultDateTimeFormat());
		}
	},
	/*Expense Scale Rate Details*/
	{
		name : 'idcontract'
	}, {
		name : 'contractScaleRate'
	} ]
});