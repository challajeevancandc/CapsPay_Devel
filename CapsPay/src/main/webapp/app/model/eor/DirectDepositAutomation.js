/**
 * Main->Eor-DD model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.DirectDepositAutomation', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'invoiceIds',
		type : 'string'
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
		name : 'empName',
		type : 'string'
	}, {
		name : 'amCustomerNumber',
		type : 'string'
	}, {
		name : 'checkNumber',
		type : 'string'
	}, {
		name : 'batchIds',
		type : 'string'
	}, {
		name : 'checkAmount',
		type : 'string'
	}, {
		name : 'isSent',
		type : 'int'
	}, {
		name : 'checkDate',
		type : 'string'
	}, {
		name : 'ddEffectiveDate',
		type : 'string'
	},{
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'psPaymentId',
		type : 'int'
	}, {
		name : 'unmaskedSSN',
		type : 'string'
	}]
});