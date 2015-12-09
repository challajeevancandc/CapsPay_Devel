/**
 * Main's Project - ProjectBatchFee model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectBatchFee', {
	extend : 'Ext.data.Model',
	idProperty : 'projectBatchFeeId', 
	fields : [
			{
				name : 'projectBatchFeeId',
				type : 'int'
			},
			{
				name : 'projectId',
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
				type : 'float'
			},
			{
				name : 'amount',
				type : 'float'
			},
			{
				name : 'minimumInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonDayInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonDayInvoiceAmount',
				type : 'float'
			},
			{
				name : 'minimumPersonPeriodInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capPersonPeriodInvoiceAmount',
				type : 'float'
			},
			{
				name : 'capTotalInvoiceAmount',
				type : 'float'
			},
			{
				name : 'createDatetime',
				type : 'date'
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
				name : 'userId',
				type : 'string'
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
			} ]
});