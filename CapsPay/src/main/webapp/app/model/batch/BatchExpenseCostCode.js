/**
 * Batch - Batch Expense Cost Code model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.batch.BatchExpenseCostCode', {
	extend : 'Ext.data.Model',
	idProperty : 'batchExpenseCostCodeId',
	fields : [
			{
				name : 'batchExpenseCostCodeId',
				type : 'int'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'expenseDefinitionId',
				type : 'int'
			},
			{  
				name : 'effectiveDate',
				type : 'string'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'hireLocationId',
				type : 'int'
			},
			{
				name : 'unionId',
				type : 'string'
			},
			{
				name : 'scheduleName',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'budget',
				type : 'string'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'expenseDefinitionId',
				type : 'int'
			},
			{
				name : 'expenseCode',
				type : 'string'
			},
			{
				name : 'tk1Value',
				type : 'string'
			},
			{
				name : 'tk2Value',
				type : 'string'
			},
			{
				name : 'tk3Value',
				type : 'string'
			},
			{
				name : 'tk4Value',
				type : 'string'
			},
			{
				name : 'tk5Value',
				type : 'string'
			},
			{
				name : 'tk6Value',
				type : 'string'
			},
			{
				name : 'tk7Value',
				type : 'string'
			},
			{
				name : 'tk8Value',
				type : 'string'
			},
			{
				name : 'tk9Value',
				type : 'string'
			},
			{
				name : 'tk10Value',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			}]
});