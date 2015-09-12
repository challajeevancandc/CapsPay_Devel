/**
 * Main->Eor-Invoice model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Invoice', {
	extend : 'Ext.data.Model',
	idProperty : 'invoiceId',
	fields : [
			{
				name : 'invoiceId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'officeName',
				type  : 'string'
			},
			{
				name : 'clientName',
				type  : 'string'
			},
			{
				name : 'clientId',
				type  : 'string'
			},
			{
				name : 'projectName',
				type  : 'string'
			},
			{
				name : 'projectId',
				type  : 'int'
			},
			{
				name : 'invoiceGroupId',
				type  : 'int'
			},
			{
				name : 'invoiceList',
				type  : 'string'
			},
			{
				name : 'batchList',
				type  : 'string'
			},
			{
				name : 'invoiceGroupStatus',
				type  : 'string'
			},
			{
				name : 'dueDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.dueDate),Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'payDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.payDate),Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'noOfInvoices',
				type  : 'int'
			},
			{
				name : 'noOfTimecards',
				type  : 'int'
			},
			{
				name : 'notes',
				type  : 'string'
			},
			{
				name : 'officeId',
				type  : 'int'
			},
			{
				name : 'bankNo',
				type  : 'string'
			},
			{
				name : 'fromCheckNum',
				type  : 'string'
			},
			{
				name : 'toCheckNum',
				type  : 'string'
			},
			{
				name : 'netAmount',
				type  : 'float'
			},
			{
				name : 'checkNumbersAssigned',
				type  : 'string'
			},
			{
				name : 'checksPrinted',
				type  : 'string'
			},
			{
				name : 'sentToAccounting',
				type  : 'string'
			},
			{
				name : 'adjustment',
				type  : 'string'
			},
			{
				name : 'checkReissue',
				type  : 'string'
			},
			{
				name : 'error',
				type  : 'int'
			},
			{
				name : 'warning',
				type  : 'int'
			},
			{
				name : 'onHold',
				type  : 'string'
			},
			{
				name : 'isExecutivePay',
				type  : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type  : 'int'
			}, {
				name : 'updateUser',
				type  : 'int'
			} ]
});