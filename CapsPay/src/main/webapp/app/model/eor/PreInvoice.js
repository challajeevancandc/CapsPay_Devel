/**
 * Main->Eor-PreInvoice/audit model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.PreInvoice', {
	extend : 'Ext.data.Model',
	idProperty : 'invoiceGroupId',
	fields : [{
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'officeName',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'projectId',
		type : 'int'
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
		name : 'isReadyToPrint',
		type : 'int'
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
		name : 'isAdjustment',
		type : 'int'
	}, {
		name : 'errors',
		type : 'int'
	}, {
		name : 'warnings',
		type : 'int'
	}, {
		name : 'creditTerms',
		type : 'string'
	}, {
		name : 'invoiceTotal',
		type : 'float'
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
		name : 'userId',
		type : 'string'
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
	}, {
		name : 'isInvoiceLockedForACHDebit',
		type : 'int'
	}, {
		name : 'batchListType',
		type : 'string'
	}, {
		name : 'isNetCalcError',
		type : 'int'
	},{
		name : 'isInvoiceTotalMismatch',
		type : 'int'
	}]
});