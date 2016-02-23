/**
 * inquiry - Batch model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.Batch', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'batchId',
				type : 'int'
				
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'officeId',
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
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
				name : 'batchStatus',
				type : 'string'
			},
			{
				name : 'batchCreated',
				type : 'string'
			},
			{
				name : 'invoiceDate',
				type : 'string'
			},
			{
				name : 'dueDate',
				type : 'string'
			},
			{
				name : 'amCustomerNum',
				type : 'string'
			},
			{
				name : 'invoiceNum',
				type : 'string'
			},
			{
				name : 'prTotal',
				type : 'int'
			},
			{
				name : 'invoiceTotal',
				type : 'int'
			},
			{
				name : 'amountPaid',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'jobProduct',
				type : 'string'
			},
			{
				name : 'productionCompany',
				type : 'string'
			},
/*			{
				name : 'signatory',
				type : 'int'
			},*/
			{
				name : 'company',
				type : 'int'
			},
			{
				name : 'taxableWages',
				type : 'int'
			},
			{
				name : 'nonTaxableWages',
				type : 'int'
			},
			{
				name : 'corporateWages',
				type : 'int'
			},
			{
				name : 'firstWorkDate',
				type : 'string'
			},
			{
				name : 'lastWorkDate',
				type : 'string'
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}]

});