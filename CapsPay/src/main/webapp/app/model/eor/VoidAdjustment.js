/**
 * Main->Eor- Void/Adjustment model
 * 
 * @author apuppala
 */
Ext.define('CapsPay.model.eor.VoidAdjustment', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'bankName',
				type : 'string'
			},
			{
				name : 'checkNumbers',
				type : 'int'
			},
			{
				name : 'ssn',
				type : 'string'
			},
			{
				name : 'firstName',
				type : 'string'
			},
			{
				name : 'lastName',
				type : 'string'
			},
			{
				name : 'payDate',
				type : 'date'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'batchType',
				type : 'string'
			},
			{
				name : 'paymentType',
				type : 'string'
			},
			{
				name : 'paymentStatus',
				type : 'string'
			},
			{
				name : 'eorStatus',
				type : 'string'
			},
			{
				name : 'paymentAmount',
				type : 'float'
			}
			 ]
});