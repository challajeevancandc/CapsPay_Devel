/**
 * Main->Eor-PreInvoice/audit model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.PreInvoice', {
	extend : 'Ext.data.Model',
	idProperty : 'preInvoiceId',
	fields : [
			{
				name : 'preInvoiceId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'officeName',
				type : 'string'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'invoiceGroupId',
				type : 'int'
			},
			{
				name : 'invoiceList',
				type : 'string'
			},
			{
				name : 'batchList',
				type : 'string'
			},
			{
				name : 'invoiceGroupStatus',
				type : 'string'
			},
			{
				name : 'dueDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.dueDate), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'payDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.payDate), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'noOfInvoices',
				type : 'int'
			},
			{
				name : 'noOfTimecards',
				type : 'int'
			},
			{
				name : 'notes',
				type : 'string'
			},
			{
				name : 'officeId',
				type : 'int'
			},
			{
				name : 'adjustment',
				type : 'int'
			},
			{
				name : 'error',
				type : 'int'
			},
			{
				name : 'warning',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});