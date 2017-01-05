/**
 * Main->Eor-DD model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.DirectDepositAutomation', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'invoiceId',
		type : 'int'
	}, {
		name : 'invoiceGroupId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'employeeName',
		type : 'string'
	}, {
		name : 'customerNumber',
		type : 'string'
	}, {
		name : 'checkNumber',
		type : 'string'
	}, {
		name : 'batchId',
		type : 'int'
	}, {
		name : 'checkAmount',
		type : 'string'
	}, {
		name : 'effectiveDate',
		type : 'string'/*,
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
		}*/
	}, {
		name : 'isSent',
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
	}]
});