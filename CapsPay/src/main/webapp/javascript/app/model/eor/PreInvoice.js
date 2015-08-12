/**
 * Main->Eor-PreInvoice/audit model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.PreInvoice', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'officeName'
			},
			{
				name : 'clientName'
			},
			{
				name : 'idClient'
			},
			{
				name : 'projectName'
			},
			{
				name : 'idProject'
			},
			{
				name : 'idInvoiceGroup'
			},
			{
				name : 'invoiceList'
			},
			{
				name : 'batchList'
			},
			{
				name : 'invoiceGroupStatus'
			},
			{
				name : 'dueDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.dueDate), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'payDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.payDate), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'noOfInvoices'
			},
			{
				name : 'noOfTimecards'
			},
			{
				name : 'notes'
			},
			{
				name : 'idOffice'
			},
			{
				name : 'adjustment'
			},
			{
				name : 'error'
			},
			{
				name : 'warning'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});