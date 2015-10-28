/**
 * inquiry - Batch model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.Batch', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idClient'
			},
			{
				name : 'idOffice'
			},
			{
				name : 'idProject'
			},
			{
				name : 'projectName'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'batchStatus'
			},
			{
				name : 'batchCreated'
			},
			{
				name : 'invoiceDate'
			},
			{
				name : 'dueDate'
			},
			{
				name : 'amCustomerNum'
			},
			{
				name : 'invoiceNum'
			},
			{
				name : 'prTotal'
			},
			{
				name : 'invoiceTotal'
			},
			{
				name : 'amountPaid'
			},
			{
				name : 'clientName'
			},
			{
				name : 'jobProduct'
			},
			{
				name : 'productionCompany'
			},
			{
				name : 'signatory'
			},
			{
				name : 'company'
			},
			{
				name : 'taxableWages'
			},
			{
				name : 'nonTaxableWages'
			},
			{
				name : 'corporateWages'
			},
			{
				name : 'firstWorkDate'
			},
			{
				name : 'lastWorkDate'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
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