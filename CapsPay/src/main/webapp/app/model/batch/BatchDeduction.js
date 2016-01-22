/**
 * Batch - Batch Deduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.BatchDeduction', {
	extend : 'Ext.data.Model',
	idProperty : 'batchDeductionId',
	fields : [
			{
				name : 'batchDeductionId',
				type : 'int'
			},
			{
				name : 'deductionDate',
				type : 'string'
				/*convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.deductionDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'deductionType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'calculateBy',
				type : 'string'
			},
			{
				name : 'vendorNumber',
				type : 'string'
			},
			{
				name : 'vendorName',
				type : 'string'
			},
			{
				name : 'calculateRate',
				type : 'float'
			},
			{
				name : 'note',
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
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'batchStatus',
				type : 'string'
			}]

});