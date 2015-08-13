/**
 * Main->Eor-Invoice model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Invoice', {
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
					return Ext.util.Format.date(new Date(record.data.dueDate),
							Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'payDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.payDate),
							Helper.getDefaultDateTimeFormat());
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
				name : 'bankNo'
			},
			{
				name : 'fromCheckNum'
			},
			{
				name : 'toCheckNum'
			},
			{
				name : 'netAmount'
			},
			{
				name : 'checkNumbersAssigned'
			},
			{
				name : 'checksPrinted'
			},
			{
				name : 'sentToAccounting'
			},
			{
				name : 'adjustment'
			},
			{
				name : 'checkReissue'
			},
			{
				name : 'error'
			},
			{
				name : 'warning'
			},
			{
				name : 'onHold'
			},
			{
				name : 'isExecutivePay'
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