/**
 * Main->Eor-Invoice model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Invoice', {
	extend : 'Ext.data.Model',
	idProperty : 'invoiceGroupId',
	fields : [{
		name : 'invoiceId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'officeName',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientId',
		type : 'string'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'projectId',
		type : 'string'
	}, {
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'invoiceList',
		type : 'string'
	}, {
		name : 'batchList',
		type : 'string'
	}, {
		name : 'invoiceGroupStatus',
		type : 'string'
	}, {
		name : 'dueDate',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.dueDate), Helper.getDefaultDateFormat());
		}
	}, {
		name : 'payDate',
		type : 'string'
	}, {
		name : 'approvalStatus',
		type : 'string'
	}, {
		name : 'checkPrintDate',
		type : 'string'
	}, {
		name : 'isAutoMode',
		type : 'string'
	}, {
		name : 'numberOfInvoices',
		type : 'int'
	}, {
		name : 'numberOfTimecards',
		type : 'int'
	}, {
		name : 'notes',
		type : 'string'
	}, {
		name : 'officeId',
		type : 'int'
	}, {
		name : 'bankNumber',
		type : 'string'
	}, {
		name : 'fromCheckNumber',
		type : 'string'
	}, {
		name : 'toCheckNumber',
		type : 'string'
	}, {
		name : 'netAmount',
		type : 'float'
	}, {
		name : 'isCheckNumbersAssigned',
		type : 'int'
	}, {
		name : 'isChecksPrinted',
		type : 'int'
	}, {
		name : 'isSentToAccounting',
		type : 'int'
	}, {
		name : 'isAdjustment',
		type : 'int'
	}, {
		name : 'isCheckReIssue',
		type : 'int'
	}, {
		name : 'errors',
		type : 'int'
	}, {
		name : 'warnings',
		type : 'int'
	},  {
		name : 'creditTerms',
		type : 'string'
	}, {
		name : 'isOnHold',
		type : 'int'
	}, {
		name : 'isExecutivePay',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'isAchDebit',
		type : 'int'
	}, {
		name : 'isCodAchClient',
		type : 'int'
	}, {
		name : 'isAchDebitApproved',
		type : 'int'
	}, {
		name : 'achDebitApprovedDate',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.achDebitApprovedDate), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'achDebitApprovedBy',
		type : 'int'
	}, {
		name : 'achDebitApprovedByUser ',
		type : 'string'
	}, {
		name : 'achDebitNotes ',
		type : 'int'
	},
	{
		name : 'datePrinted ',
		type : 'string'
	},
	{
		name : 'timePrinted ',
		type : 'string'
	},
	{
		name : 'clientCoordinatorName ',
		type : 'string'
	},
	{	
		name : 'isReadyToPrint',
		type : 'int'
	}]
});