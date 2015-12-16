/**
 * Main's Batch - BatchFee model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.batch.BatchFee', {
	extend : 'Ext.data.Model',
	idProperty : 'batchFeeId',
	fields : [
			{
				name : 'batchFeeId',
				type : 'int'
			},
			{
				name : 'feeTypeId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'unionLocalId',
				type : 'int'
			},
			{
				name : 'isFlatFeeForBatch',
				type : 'int'
			},
			{
				name : 'isDefault',
				type : 'int'
			},
			{
				name : 'rate',
				type : 'int'
			},
			{
				name : 'amount',
				type : 'float'
			},
			{
				name : 'minimumBatchAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonBatchAmount',
				type : 'float'
			},
			{
				name : 'capPersonBatchAmount',
				type : 'float'
			},
			{
				name : 'capPersonDayBatchAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonDayBatchAmount',
				type : 'float'
			},
			{
				name : 'capPersonPeriodBatchAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonPeriodBatchAmount',
				type : 'float'
			},
			{
				name : 'capTotalBatchAmount',
				type : 'float'
			},
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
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
				name : 'userId',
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