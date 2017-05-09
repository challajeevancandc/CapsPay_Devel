/**
 * Main->Eor-InvoiceBalance model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.InvoiceBalance', {
	extend : 'Ext.data.Model',
	idProperty : 'invoiceId',
	fields : [{
		name : 'invoiceId',
		type : 'int'
	},{
		name : 'invoiceBalance',
		type : 'float'
	}, {
		name : 'isPaymentOnHold',
		type : 'int'
	}, {
		name : 'updatedOn',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updatedOn), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updatedBy',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}]
});